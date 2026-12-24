import 'dotenv/config';
import { INestApplication } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import { ThrottlerStorage } from '@nestjs/throttler';
import request from 'supertest';
import { AppModule } from '../src/app.module';
import { CodeSender } from '../src/auth/code-sender';
import { currentStep, totp } from '../src/auth/totp';
import { PrismaService } from '../src/prisma/prisma.service';
import { configure } from '../src/setup';

/** Needs the local database, like api.spec.ts. */
describe('Two-step sign-in', () => {
  let app: INestApplication;
  let db: PrismaService;
  const codes = new Map<string, string>();
  const email = `two-step-${Date.now()}@example.test`;
  const password = 'a-long-test-password';

  const http = () => request(app.getHttpServer());
  const login = (code?: string) => http().post('/api/v1/auth/login').send({ email, password, code });

  beforeAll(async () => {
    const module = await Test.createTestingModule({ imports: [AppModule] })
      .overrideProvider(CodeSender)
      .useValue({ send: async (to: string, code: string) => void codes.set(to, code) })
      .overrideProvider(ThrottlerStorage)
      .useValue({ increment: async () => ({ totalHits: 1, timeToExpire: 60, isBlocked: false, timeToBlockExpire: 0 }) })
      .compile();
    app = module.createNestApplication();
    configure(app);
    await app.init();
    db = app.get(PrismaService);
    await http().post('/api/v1/auth/register').send({ email, password }).expect(202);
    await http().post('/api/v1/auth/verify').send({ email, password, code: codes.get(email) }).expect(204);
  });

  afterAll(async () => {
    await db?.user.deleteMany({ where: { email } });
    await app?.close();
  });

  it('asks for a code once on, accepts each code once, and can be switched off', async () => {
    const other = (await login().expect(200)).body.accessToken as string;
    const token = (await login().expect(200)).body.accessToken as string;
    const auth = { Authorization: `Bearer ${token}` };
    const post = (path: string, body: object) => http().post(`/api/v1/security/two-step/${path}`).set(auth).send(body);

    await post('setup', { password: 'not-the-password' }).expect(403);
    const { secret } = (await post('setup', { password }).expect(200)).body;
    // Setting up alone changes nothing at sign-in.
    expect((await login().expect(200)).body.accessToken).toBeDefined();

    await post('enable', { code: '000000x' }).expect(400);
    const step = currentStep();
    const { backupCodes } = (await post('enable', { code: totp(secret, step) }).expect(200)).body;
    expect(backupCodes).toHaveLength(8);
    await http().get('/api/v1/users/me').set({ Authorization: `Bearer ${other}` }).expect(401);

    expect((await login().expect(200)).body).toEqual({ twoStepRequired: true });
    // The code used to switch it on cannot be used again.
    await login(totp(secret, step)).expect(401);
    expect((await login(totp(secret, step + 1)).expect(200)).body.accessToken).toBeDefined();
    await login(totp(secret, step + 1)).expect(401);

    const typed = `${backupCodes[0].slice(0, 5)}-${backupCodes[0].slice(5)}`.toLowerCase();
    expect((await login(typed).expect(200)).body.accessToken).toBeDefined();
    await login(backupCodes[0]).expect(401);
    const status = await http().get('/api/v1/security/two-step').set(auth).expect(200);
    expect(status.body).toEqual({ enabled: true, backupCodesLeft: 7 });

    await post('disable', { password, code: backupCodes[0] }).expect(403);
    await post('disable', { password, code: backupCodes[1] }).expect(204);
    expect((await login().expect(200)).body.accessToken).toBeDefined();
  });

  it('pauses sign-in after repeated wrong codes', async () => {
    const token = (await login().expect(200)).body.accessToken as string;
    const auth = { Authorization: `Bearer ${token}` };
    const { secret } = (await http().post('/api/v1/security/two-step/setup').set(auth).send({ password }).expect(200)).body;
    await http().post('/api/v1/security/two-step/enable').set(auth).send({ code: totp(secret, currentStep()) }).expect(200);
    for (let i = 0; i < 8; i++) await login('AAAAAAAAAA').expect(401);
    await login(totp(secret, currentStep() + 1)).expect(401);
  });
});
