import 'dotenv/config';
import { INestApplication } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import request from 'supertest';
import { AppModule } from '../src/app.module';
import { CodeSender } from '../src/auth/code-sender';
import { PrismaService } from '../src/prisma/prisma.service';
import { configure } from '../src/setup';
import { ThrottlerStorage } from '@nestjs/throttler';

/** Needs the local database: docker compose up -d && npx prisma migrate deploy */
describe('API', () => {
  let app: INestApplication;
  let db: PrismaService;
  const codes = new Map<string, string>();
  const run = Date.now();
  const emails: string[] = [];
  const password = 'a-long-test-password';

  beforeAll(async () => {
    const module = await Test.createTestingModule({ imports: [AppModule] })
      .overrideProvider(CodeSender)
      .useValue({ send: async (email: string, code: string) => void codes.set(email, code) })
      // Rate limiting is not under test here.
      .overrideProvider(ThrottlerStorage)
      .useValue({ increment: async () => ({ totalHits: 1, timeToExpire: 60, isBlocked: false, timeToBlockExpire: 0 }) })
      .compile();
    app = module.createNestApplication();
    configure(app);
    await app.init();
    db = app.get(PrismaService);
  });

  afterAll(async () => {
    await db?.user.deleteMany({ where: { email: { in: emails } } });
    await app?.close();
  });

  const http = () => request(app.getHttpServer());

  async function signUp(name: string) {
    const email = `${name}-${run}@example.test`;
    emails.push(email);
    await http().post('/api/v1/auth/register').send({ email, password }).expect(202);
    await http().post('/api/v1/auth/verify').send({ email, password, code: codes.get(email) }).expect(204);
    const login = await http().post('/api/v1/auth/login').send({ email, password }).expect(200);
    return { email, ...(login.body as { accessToken: string; refreshToken: string }) };
  }

  it('rotates refresh tokens and revokes the whole family on reuse', async () => {
    const user = await signUp('rotate');
    const next = await http().post('/api/v1/auth/refresh').send({ refreshToken: user.refreshToken }).expect(200);
    await http().post('/api/v1/auth/refresh').send({ refreshToken: user.refreshToken }).expect(401);
    await http().post('/api/v1/auth/refresh').send({ refreshToken: next.body.refreshToken }).expect(401);
    await http().get('/api/v1/devices').auth(next.body.accessToken, { type: 'bearer' }).expect(401);
  });

  it('runs an assessment and keeps it private to its owner', async () => {
    const owner = await signUp('owner');
    const other = await signUp('other');
    const as = (token: string) => ({ Authorization: `Bearer ${token}` });

    const created = await http().post('/api/v1/assessments').set(as(owner.accessToken)).send({ action: 'share_code' }).expect(201);
    const url = `/api/v1/assessments/${created.body.id}`;
    await http().post(`${url}/answers`).set(as(owner.accessToken)).send({ answers: [{ questionId: 'code_type', optionId: 'secret' }] }).expect(204);
    const done = await http().post(`${url}/evaluate`).set(as(owner.accessToken)).expect(200);
    expect(done.body.result.band).toBe('critical');

    await http().get(url).set(as(other.accessToken)).expect(404);
    await http().post(`${url}/evaluate`).set(as(other.accessToken)).expect(404);
    await http().delete(url).set(as(other.accessToken)).expect(404);
    await http().get(url).expect(401);
    await http().delete(url).set(as(owner.accessToken)).expect(204);
  });

  it('rejects unexpected fields and unknown answers', async () => {
    const user = await signUp('strict');
    const auth = { Authorization: `Bearer ${user.accessToken}` };
    await http().post('/api/v1/assessments').set(auth).send({ action: 'share_code', ownerId: 'x' }).expect(400);
    const created = await http().post('/api/v1/assessments').set(auth).send({ action: 'share_code' }).expect(201);
    await http().post(`/api/v1/assessments/${created.body.id}/answers`).set(auth)
      .send({ answers: [{ questionId: 'code_type', optionId: '123456' }] }).expect(400);
  });

  it('analyses submitted content without storing it, using current indicators', async () => {
    const user = await signUp('threat');
    const other = await signUp('threat-other');
    const auth = { Authorization: `Bearer ${user.accessToken}` };
    const host = `bad-${run}.example.com`;
    const day = 24 * 60 * 60_000;
    const source = await db.threatSource.create({
      data: {
        name: `test-${run}`,
        indicators: { create: { hostname: host, verifiedAt: new Date(), expiresAt: new Date(Date.now() + day) } },
      },
    });
    try {
      const listed = await http().post('/api/v1/threat-analysis/url').set(auth).send({ url: `https://${host}/x` }).expect(200);
      expect(listed.body.confirmed).toEqual([expect.objectContaining({ hostname: host, source: `test-${run}` })]);

      const secret = 'Send me the OTP quickly, my-unique-marker';
      const message = await http().post('/api/v1/threat-analysis/text').set(auth).send({ text: secret }).expect(200);
      expect(message.body.band).toBe('critical');
      const stored = await db.threatAnalysis.findUniqueOrThrow({ where: { id: message.body.id } });
      expect(JSON.stringify(stored)).not.toContain('unique-marker');

      const feedback = `/api/v1/threat-analysis/${message.body.id}/feedback`;
      await http().post(feedback).set({ Authorization: `Bearer ${other.accessToken}` }).send({ verdict: 'wrong' }).expect(404);
      await http().post(feedback).set(auth).send({ verdict: 'helpful' }).expect(204);
      await http().post('/api/v1/threat-analysis/url').set(auth).send({ url: 'file:///etc/passwd' }).expect(400);
      await http().post('/api/v1/threat-analysis/text').send({ text: 'hello' }).expect(401);
    } finally {
      await db.threatSource.delete({ where: { id: source.id } });
    }
  });
});
