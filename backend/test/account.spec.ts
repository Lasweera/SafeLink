import 'dotenv/config';
import { INestApplication } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import { ThrottlerStorage } from '@nestjs/throttler';
import { randomUUID } from 'crypto';
import request from 'supertest';
import { AppModule } from '../src/app.module';
import { CodeSender } from '../src/auth/code-sender';
import { PrismaService } from '../src/prisma/prisma.service';
import { RetentionService } from '../src/retention/retention.service';
import { configure } from '../src/setup';

/** Needs the local database, like api.spec.ts. */
describe('Account, privacy, reports and retention', () => {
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

  const check = async (token: string) =>
    (await http().post('/api/v1/assessments').set(bearer(token)).send({ action: 'share_code' }).expect(201)).body.id as string;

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
    await db?.threatSource.deleteMany({ where: { name: 'SafeLink reviewed reports' } });
    await db?.user.deleteMany({ where: { email: { in: emails } } });
    await app?.close();
  });

  it('resets a password once and signs every device out', async () => {
    const user = await signUp('reset');
    await http().post('/api/v1/auth/password/forgot').send({ email: user.email }).expect(202);
    await http().post('/api/v1/auth/password/forgot').send({ email: `nobody-${run}@example.test` }).expect(202);
    const body = { email: user.email, code: codes.get(user.email), password: 'another-long-password' };
    await http().post('/api/v1/auth/password/reset').send(body).expect(204);
    await http().post('/api/v1/auth/password/reset').send(body).expect(400);
    await http().get('/api/v1/users/me').set(bearer(user.token)).expect(401);
    await login(user.email).expect(401);
    await login(user.email, body.password).expect(200);
  });

  it('exports only the caller\'s data and deletes the account with the password', async () => {
    const user = await signUp('export');
    const other = await signUp('export-other');
    await check(user.token);
    const data = await http().post('/api/v1/privacy/export').set(bearer(user.token)).expect(200);
    expect(data.body.assessments).toHaveLength(1);
    expect(JSON.stringify(data.body)).not.toMatch(/passwordHash|tokenHash/);
    expect(JSON.stringify(data.body)).not.toContain(other.email);

    await http().post('/api/v1/privacy/deletion').set(bearer(user.token)).send({ password: 'wrong-password' }).expect(403);
    await http().post('/api/v1/privacy/deletion').set(bearer(user.token)).send({ password }).expect(204);
    expect(await db.assessment.count({ where: { ownerId: user.id } })).toBe(0);
    await login(user.email).expect(401);
  });

  it('turns a report into an indicator only after a moderator approves it', async () => {
    const reporter = await signUp('reporter');
    const moderator = await signUp('moderator');
    const url = `https://report-${run}.example.com/pay?id=12345`;
    const report = { url, category: 'delivery', note: 'asked for a fee', consent: true };
    await http().post('/api/v1/threat-reports').set(bearer(reporter.token)).send({ ...report, consent: false }).expect(400);
    const created = await http().post('/api/v1/threat-reports').set(bearer(reporter.token)).send(report).expect(201);
    const analyse = () => http().post('/api/v1/threat-analysis/url').set(bearer(reporter.token)).send({ url }).expect(200);
    expect((await analyse()).body.confirmed).toEqual([]);

    const decide = `/api/v1/moderation/reports/${created.body.id}/decision`;
    const approve = { decision: 'approve', expiresInDays: 30 };
    await http().post(decide).set(bearer(reporter.token)).send(approve).expect(403);
    await db.user.update({ where: { id: moderator.id }, data: { role: 'moderator' } });
    await http().post(decide).set(bearer(moderator.token)).send(approve).expect(204);
    expect((await analyse()).body.confirmed).toHaveLength(1);

    const list = await http().get('/api/v1/moderation/indicators').set(bearer(moderator.token)).expect(200);
    const listed = list.body.find((i: { hostname: string }) => i.hostname === `report-${run}.example.com`);
    await http().delete(`/api/v1/moderation/indicators/${listed.id}`).set(bearer(reporter.token)).expect(403);
    await http().delete(`/api/v1/moderation/indicators/${listed.id}`).set(bearer(moderator.token)).expect(204);
    expect((await analyse()).body.confirmed).toEqual([]);
  });

  it('unlists a site when an appeal is accepted', async () => {
    const reporter = await signUp('appeal-reporter');
    const owner = await signUp('appeal-owner');
    const moderator = await signUp('appeal-moderator');
    await db.user.update({ where: { id: moderator.id }, data: { role: 'moderator' } });
    const url = `https://appeal-${run}.example.com/`;
    const send = async (token: string, category: string) =>
      (await http().post('/api/v1/threat-reports').set(bearer(token)).send({ url, category, note: '', consent: true }).expect(201)).body.id;
    const approve = (id: string) =>
      http().post(`/api/v1/moderation/reports/${id}/decision`).set(bearer(moderator.token)).send({ decision: 'approve', expiresInDays: 30 }).expect(204);
    const confirmed = async () =>
      (await http().post('/api/v1/threat-analysis/url').set(bearer(owner.token)).send({ url }).expect(200)).body.confirmed;

    await approve(await send(reporter.token, 'shopping'));
    expect(await confirmed()).toHaveLength(1);
    const appeal = await send(owner.token, 'appeal');
    expect(await confirmed()).toHaveLength(1);
    await approve(appeal);
    expect(await confirmed()).toEqual([]);
  });

  it('notifies a helper and purges data past retention', async () => {
    const owner = await signUp('notify-owner');
    const helper = await signUp('notify-helper');
    const circle = await http().post('/api/v1/circles').set(bearer(owner.token)).send({ name: 'F', displayName: 'O' }).expect(201);
    const invite = await http().post(`/api/v1/circles/${circle.body.id}/invitations`).set(bearer(owner.token)).expect(201);
    await http().post(`/api/v1/invitations/${invite.body.code}/accept`).set(bearer(helper.token)).send({ displayName: 'H' }).expect(204);
    const id = await check(owner.token);
    await http().post(`/api/v1/assessments/${id}/evaluate`).set(bearer(owner.token)).expect(200);
    await http()
      .post(`/api/v1/assessments/${id}/share-review`)
      .set({ ...bearer(owner.token), 'Idempotency-Key': randomUUID() })
      .send({ circleId: circle.body.id, recipientIds: [helper.id], scope: 'summary', expiresInHours: 1 })
      .expect(201);

    const analysis = await http()
      .post('/api/v1/threat-analysis/text')
      .set(bearer(owner.token))
      .send({ text: 'Send your OTP to me now' })
      .expect(200);
    const share = { circleId: circle.body.id, recipientIds: [helper.id], scope: 'full', expiresInHours: 1 };
    const path = `/api/v1/threat-analysis/${analysis.body.id}`;
    await http().post(`${path}/share-preview`).set(bearer(helper.token)).send(share).expect(404);
    await http().post(`${path}/share-preview`).set(bearer(owner.token)).send({ ...share, scope: 'selected_answers', questionIds: ['x'] }).expect(400);
    const shared = await http()
      .post(`${path}/share-review`)
      .set({ ...bearer(owner.token), 'Idempotency-Key': randomUUID() })
      .send(share)
      .expect(201);
    const seen = await http().get(`/api/v1/reviews/${shared.body.id}`).set(bearer(helper.token)).expect(200);
    expect(seen.body.content).toMatchObject({ action: 'Message check', label: expect.any(String), answers: [] });
    expect(seen.body.content.reasons.length).toBeGreaterThan(0);
    expect(JSON.stringify(seen.body)).not.toContain('to me now');
    await db.sharedReview.delete({ where: { id: shared.body.id } });
    await db.notification.deleteMany({ where: { subjectId: shared.body.id } });

    const list = await http().get('/api/v1/notifications').set(bearer(helper.token)).expect(200);
    expect(list.body).toEqual([expect.objectContaining({ type: 'review_waiting' })]);
    await http().post(`/api/v1/notifications/${list.body[0].id}/read`).set(bearer(owner.token)).expect(404);

    await db.assessment.update({ where: { id }, data: { createdAt: new Date(Date.now() - 91 * 24 * 60 * 60_000) } });
    await app.get(RetentionService).run();
    expect(await db.assessment.count({ where: { id } })).toBe(0);

    // Deleting an organizer removes the circle and leaves the helper's account.
    await http().post('/api/v1/privacy/deletion').set(bearer(owner.token)).send({ password }).expect(204);
    expect(await db.trustedCircle.count({ where: { id: circle.body.id } })).toBe(0);
    await http().get('/api/v1/users/me').set(bearer(helper.token)).expect(200);
  });
});
