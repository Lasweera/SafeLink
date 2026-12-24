import 'dotenv/config';
import { INestApplication } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import { ThrottlerStorage } from '@nestjs/throttler';
import { randomUUID } from 'crypto';
import request from 'supertest';
import { AppModule } from '../src/app.module';
import { CodeSender } from '../src/auth/code-sender';
import { PrismaService } from '../src/prisma/prisma.service';
import { configure } from '../src/setup';

/** Needs the local database, like api.spec.ts. */
describe('Evidence, excerpts, recovery help, preferences and hardening', () => {
  let app: INestApplication;
  let db: PrismaService;
  const codes = new Map<string, string>();
  const emails: string[] = [];
  const run = Date.now();
  const password = 'a-long-test-password';

  const http = () => request(app.getHttpServer());
  const bearer = (token: string) => ({ Authorization: `Bearer ${token}` });
  const login = (email: string, pass = password) => http().post('/api/v1/auth/login').send({ email, password: pass });

  async function signUp(name: string) {
    const email = `${name}-${run}@example.test`;
    emails.push(email);
    await http().post('/api/v1/auth/register').send({ email, password }).expect(202);
    await http().post('/api/v1/auth/verify').send({ email, password, code: codes.get(email) }).expect(204);
    const user = await db.user.findUniqueOrThrow({ where: { email } });
    return { email, id: user.id, token: (await login(email).expect(200)).body.accessToken as string };
  }

  beforeAll(async () => {
    const module = await Test.createTestingModule({ imports: [AppModule] })
      .overrideProvider(CodeSender)
      .useValue({ send: async (email: string, code: string) => void codes.set(email, code) })
      .overrideProvider(ThrottlerStorage)
      .useValue({ increment: async () => ({ totalHits: 1, timeToExpire: 60, isBlocked: false, timeToBlockExpire: 0 }) })
      .compile();
    app = module.createNestApplication();
    configure(app);
    await app.init();
    db = app.get(PrismaService);
  });

  afterAll(async () => {
    await db?.trustedCircle.deleteMany({ where: { name: `gaps-${run}` } });
    await db?.user.deleteMany({ where: { email: { in: emails } } });
    await app?.close();
  });

  it('reports health and gives errors one shape with a request id', async () => {
    await http().get('/api/v1/health').expect(200, { status: 'ok' });
    const missing = await http().get('/api/v1/users/me').expect(401);
    expect(missing.body).toEqual({ statusCode: 401, message: expect.anything(), requestId: missing.headers['x-request-id'] });
    await http().post('/api/v1/auth/login').set('Content-Type', 'application/json').send('{bad').expect(400);
  });

  it('lets evidence raise a result, never lower it', async () => {
    const user = await signUp('evidence');
    const check = await http().post('/api/v1/assessments').set(bearer(user.token)).send({ action: 'share_code' }).expect(201);
    const id = check.body.id;
    const analyse = async (text: string) =>
      (await http().post('/api/v1/threat-analysis/text').set(bearer(user.token)).send({ text }).expect(200)).body.id;
    const add = (analysisId: string) => http().post(`/api/v1/assessments/${id}/evidence`).set(bearer(user.token)).send({ analysisId });

    const benign = await analyse('See you at the office for lunch tomorrow');
    await add(benign).expect(409);
    await http().post(`/api/v1/assessments/${id}/evaluate`).set(bearer(user.token)).expect(200);
    const raised = await add(await analyse('Send your OTP to me now')).expect(200);
    expect(raised.body.result.band).toBe('critical');
    expect(raised.body.result.limitations[0]).toContain('the message or link you added');
    expect((await add(benign).expect(200)).body.result.band).toBe('critical');

    const other = await signUp('evidence-other');
    await http().post(`/api/v1/assessments/${id}/evidence`).set(bearer(other.token)).send({ analysisId: benign }).expect(404);
  });

  it('shares an excerpt and a recovery case only as previewed, and honours muting', async () => {
    const owner = await signUp('owner');
    const helper = await signUp('helper');
    const circle = await http().post('/api/v1/circles').set(bearer(owner.token)).send({ name: `gaps-${run}`, displayName: 'O' }).expect(201);
    const invite = await http().post(`/api/v1/circles/${circle.body.id}/invitations`).set(bearer(owner.token)).expect(201);
    await http().post(`/api/v1/invitations/${invite.body.code}/accept`).set(bearer(helper.token)).send({ displayName: 'H' }).expect(204);
    await http().patch('/api/v1/users/me').set(bearer(helper.token)).send({ mutedNotifications: ['review_waiting'] }).expect(200);

    const share = { circleId: circle.body.id, recipientIds: [helper.id], scope: 'summary', expiresInHours: 1 };
    const send = async (path: string, body: object) =>
      http().post(path).set({ ...bearer(owner.token), 'Idempotency-Key': randomUUID() }).send(body);
    const seen = async (id: string) => (await http().get(`/api/v1/reviews/${id}`).set(bearer(helper.token)).expect(200)).body.content;

    const analysis = await http().post('/api/v1/threat-analysis/text').set(bearer(owner.token)).send({ text: 'Send your OTP 123456 now' }).expect(200);
    const excerpt = await send(`/api/v1/threat-analysis/${analysis.body.id}/share-review`, { ...share, excerpt: 'Send your OTP 123456' });
    expect((await seen(excerpt.body.id)).excerpt).toBe('Send your OTP ••••');

    expect((await send('/api/v1/recovery/nonsense/share-review', share)).status).toBe(404);
    expect((await send('/api/v1/recovery/sent_money/share-review', { ...share, excerpt: 'x' })).status).toBe(400);
    const recovery = await send('/api/v1/recovery/sent_money/share-review', share);
    expect(await seen(recovery.body.id)).toMatchObject({ action: 'I sent money to a scammer', label: 'Asking for help' });

    const notices = await http().get('/api/v1/notifications').set(bearer(helper.token)).expect(200);
    expect(notices.body).toEqual([]);
  });

  it('locks an account after repeated wrong passwords, with the same answer', async () => {
    const user = await signUp('lock');
    for (let i = 0; i < 8; i++) await login(user.email, 'wrong-password-here').expect(401);
    await login(user.email).expect(401);
    await db.user.update({ where: { id: user.id }, data: { lockedUntil: new Date(Date.now() - 1000) } });
    await login(user.email).expect(200);
  });
});
