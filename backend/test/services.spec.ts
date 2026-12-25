import 'dotenv/config';
import { INestApplication } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import { ThrottlerStorage } from '@nestjs/throttler';
import request from 'supertest';
import { AppModule } from '../src/app.module';
import { CodeSender } from '../src/auth/code-sender';
import { JobsService } from '../src/jobs/jobs.service';
import { PrismaService } from '../src/prisma/prisma.service';
import { configure } from '../src/setup';
import { readFeed, ThreatFeedService } from '../src/threat-feed/threat-feed.service';
import { join } from 'path';

/** Needs the local database, like api.spec.ts. */
describe('Phone sign-up, jobs, threat feed and crash reports', () => {
  let app: INestApplication;
  let db: PrismaService;
  const codes = new Map<string, string>();
  const run = Date.now();
  const phone = `+9477${String(run).slice(-7)}`;
  const source = `Test feed ${run}`;
  const job = `test-job-${run}`;
  const http = () => request(app.getHttpServer());

  beforeAll(async () => {
    const module = await Test.createTestingModule({ imports: [AppModule] })
      .overrideProvider(CodeSender)
      .useValue({ send: async (address: string, code: string) => void codes.set(address, code) })
      .overrideProvider(ThrottlerStorage)
      .useValue({ increment: async () => ({ totalHits: 1, timeToExpire: 60, isBlocked: false, timeToBlockExpire: 0 }) })
      .compile();
    app = module.createNestApplication();
    configure(app);
    await app.init();
    db = app.get(PrismaService);
  });

  afterAll(async () => {
    await db.user.deleteMany({ where: { email: phone } });
    await db.threatSource.deleteMany({ where: { name: source } });
    await db.jobRun.deleteMany({ where: { name: job } });
    await db.crashReport.deleteMany({ where: { appVersion: `0.0.${run % 100000}` } });
    await app.close();
  });

  it('registers and signs in with a mobile number typed either way', async () => {
    const password = 'a-long-test-password';
    const local = `0${phone.slice(3)}`;
    await http().post('/api/v1/auth/register').send({ email: local, password }).expect(202);
    await http().post('/api/v1/auth/verify').send({ email: phone, password, code: codes.get(phone) }).expect(204);
    await http().post('/api/v1/auth/login').send({ email: local, password }).expect(200);
    await http().post('/api/v1/auth/register').send({ email: '12345', password }).expect(400);
  });

  it('runs a due job once, however many processes ask', async () => {
    let runs = 0;
    const first = new JobsService(db);
    const second = new JobsService(db);
    for (const service of [first, second]) service.register(job, 60_000, async () => void runs++);
    const now = new Date();
    await Promise.all([first.tick(now), second.tick(now)]);
    expect(runs).toBe(1);
    await first.tick(new Date(now.getTime() + 61_000));
    expect(runs).toBe(2);
  });

  it('copies a feed into indicators, leaving out listed official sites', async () => {
    const feeds = app.get(ThreatFeedService);
    const sample = await readFeed(join(__dirname, '../data/sample-threat-feed.json'));
    expect(sample.indicators.length).toBeGreaterThan(0);
    const listed = [{ hostname: `bad-${run}.example.test` }, { hostname: 'www.cbsl.gov.lk' }, { hostname: 'not a host' }];
    expect(await feeds.apply({ source, indicators: listed })).toBe(1);
    expect(await feeds.apply({ source, indicators: [] })).toBe(0);
    expect(await db.threatIndicator.count({ where: { source: { name: source } } })).toBe(1);
    await expect(feeds.apply({ source: 'SafeLink moderators', indicators: [] })).rejects.toThrow();
  });

  it('keeps only code locations from a crash report', async () => {
    const appVersion = `0.0.${run % 100000}`;
    const frame = '#0      main (package:safelink/main.dart:9:3)';
    await http()
      .post('/api/v1/crash-reports')
      .send({ error: 'StateError', frames: [frame, 'typed text'], appVersion, platform: 'android' })
      .expect(204);
    await http().post('/api/v1/crash-reports').send({ error: 'has spaces in it', frames: [], appVersion, platform: 'android' }).expect(400);
    expect((await db.crashReport.findFirstOrThrow({ where: { appVersion } })).stack).toBe(frame);
    await http().get('/api/v1/admin/crash-reports').expect(401);
  });
});
