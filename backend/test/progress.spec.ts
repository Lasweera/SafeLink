import 'dotenv/config';
import { INestApplication } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import { ThrottlerStorage } from '@nestjs/throttler';
import { readFileSync } from 'fs';
import { join } from 'path';
import request from 'supertest';
import { AppModule } from '../src/app.module';
import { CodeSender } from '../src/auth/code-sender';
import { PrismaService } from '../src/prisma/prisma.service';
import { configure } from '../src/setup';

/** Needs the local database, like api.spec.ts. */
describe('Lessons, recovery guides and progress backup', () => {
  let app: INestApplication;
  let db: PrismaService;
  const codes = new Map<string, string>();
  const emails: string[] = [];
  const run = Date.now();
  const password = 'a-long-test-password';

  const http = () => request(app.getHttpServer());
  const bearer = (token: string) => ({ Authorization: `Bearer ${token}` });

  async function signUp(name: string) {
    const email = `${name}-${run}@example.test`;
    emails.push(email);
    await http().post('/api/v1/auth/register').send({ email, password }).expect(202);
    await http().post('/api/v1/auth/verify').send({ email, password, code: codes.get(email) }).expect(204);
    return (await http().post('/api/v1/auth/login').send({ email, password }).expect(200)).body.accessToken as string;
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
    await db?.user.deleteMany({ where: { email: { in: emails } } });
    await app?.close();
  });

  it('the app bundles the same text the server holds', () => {
    for (const name of ['lessons.json', 'recovery.json']) {
      const read = (folder: string) => JSON.parse(readFileSync(join(process.cwd(), folder, name), 'utf8'));
      expect(read('../app/assets')).toEqual(read('content'));
    }
  });

  it('serves guides and lessons without signing in', async () => {
    const guides = await http().get('/api/v1/recovery/guides?lang=si').expect(200);
    expect(guides.body).toHaveLength(7);
    const lessons = await http().get('/api/v1/learning/lessons').expect(200);
    expect(lessons.body[0]).toMatchObject({ id: 'otp', answer: 1 });
  });

  it('keeps progress for its owner only, and deletes it on request', async () => {
    const owner = await signUp('progress');
    const other = await signUp('progress-other');
    await http().get('/api/v1/recovery/cases').expect(401);
    await http().post('/api/v1/recovery/cases').set(bearer(owner)).send({ guideId: 'nope' }).expect(400);
    const opened = await http().post('/api/v1/recovery/cases').set(bearer(owner)).send({ guideId: 'sent_money' }).expect(200);
    const step = (token: string, n: number, done = true) =>
      http().patch(`/api/v1/recovery/cases/${opened.body.id}/steps/${n}`).set(bearer(token)).send({ done });
    await Promise.all([step(owner, 0).expect(204), step(owner, 1).expect(204)]);
    await step(owner, 99).expect(400);
    await step(other, 2).expect(404);
    await step(owner, 0, false).expect(204);
    const cases = await http().get('/api/v1/recovery/cases').set(bearer(owner)).expect(200);
    expect(cases.body[0].doneSteps).toEqual([1]);

    await http().post('/api/v1/learning/progress').set(bearer(owner)).send({ lessonId: 'otp' }).expect(204);
    await http().post('/api/v1/learning/progress').set(bearer(owner)).send({ lessonId: 'otp' }).expect(204);
    expect((await http().get('/api/v1/learning/progress').set(bearer(owner)).expect(200)).body).toHaveLength(1);

    await http().delete('/api/v1/recovery/cases').set(bearer(owner)).expect(204);
    await http().delete('/api/v1/learning/progress').set(bearer(owner)).expect(204);
    expect((await http().get('/api/v1/recovery/cases').set(bearer(owner)).expect(200)).body).toEqual([]);
  });
});
