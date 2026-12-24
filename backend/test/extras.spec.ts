import 'dotenv/config';
import { INestApplication } from '@nestjs/common';
import { Test } from '@nestjs/testing';
import { DocumentBuilder, SwaggerModule } from '@nestjs/swagger';
import { ThrottlerStorage } from '@nestjs/throttler';
import { randomUUID } from 'crypto';
import { existsSync, mkdtempSync, readFileSync, rmSync } from 'fs';
import { tmpdir } from 'os';
import { join } from 'path';
import request from 'supertest';
import { AppModule } from '../src/app.module';
import { withheld } from '../src/admin/metrics.controller';
import { CodeSender } from '../src/auth/code-sender';
import { PrismaService } from '../src/prisma/prisma.service';
import { RetentionService } from '../src/retention/retention.service';
import { configure } from '../src/setup';
import { isQuiet, Notifier } from '../src/push/notifier';
import { PushSender, Target } from '../src/push/push-sender';
import { cleanImage } from '../src/uploads/images';
import { UploadsService } from '../src/uploads/uploads.service';

const chunk = (type: string, body: Buffer) => {
  const head = Buffer.alloc(8);
  head.writeUInt32BE(body.length);
  head.write(type, 4, 'latin1');
  return Buffer.concat([head, body, Buffer.alloc(4)]);
};
const size = Buffer.alloc(13);
size.writeUInt32BE(2);
size.writeUInt32BE(3, 4);
const PNG = Buffer.concat([
  Buffer.from('89504e470d0a1a0a', 'hex'),
  chunk('IHDR', size),
  chunk('tEXt', Buffer.from('GPS secret-location')),
  chunk('IDAT', Buffer.from('pixels')),
  chunk('IEND', Buffer.alloc(0)),
]);

/** Needs the local database, like api.spec.ts. */
describe('Attachments, alerts, support, metrics and contracts', () => {
  let app: INestApplication;
  let db: PrismaService;
  const folder = mkdtempSync(join(tmpdir(), 'safelink-uploads-'));
  const codes = new Map<string, string>();
  const emails: string[] = [];
  const run = Date.now();
  const pushed: Target[] = [];
  const dead = new Set<string>();
  const password = 'a-long-test-password';

  const http = () => request(app.getHttpServer());
  const bearer = (token: string) => ({ Authorization: `Bearer ${token}` });

  async function signUp(name: string) {
    const email = `${name}-${run}@example.test`;
    emails.push(email);
    await http().post('/api/v1/auth/register').send({ email, password }).expect(202);
    await http().post('/api/v1/auth/verify').send({ email, password, code: codes.get(email) }).expect(204);
    const user = await db.user.findUniqueOrThrow({ where: { email } });
    const token = (await http().post('/api/v1/auth/login').send({ email, password }).expect(200)).body.accessToken as string;
    return { email, id: user.id, token };
  }

  async function circle(owner: { token: string }, helper: { token: string }) {
    const { body } = await http().post('/api/v1/circles').set(bearer(owner.token)).send({ name: `extras-${run}`, displayName: 'Nimal' }).expect(201);
    const invite = await http().post(`/api/v1/circles/${body.id}/invitations`).set(bearer(owner.token)).expect(201);
    await http().post(`/api/v1/invitations/${invite.body.code}/accept`).set(bearer(helper.token)).send({ displayName: 'H' }).expect(204);
    return body.id as string;
  }

  async function check(token: string, action: string, answers: Record<string, string>) {
    const { body } = await http().post('/api/v1/assessments').set(bearer(token)).send({ action }).expect(201);
    await http()
      .post(`/api/v1/assessments/${body.id}/answers`)
      .set(bearer(token))
      .send({ answers: Object.entries(answers).map(([questionId, optionId]) => ({ questionId, optionId })) })
      .expect(204);
    return (await http().post(`/api/v1/assessments/${body.id}/evaluate`).set(bearer(token)).expect(200)).body;
  }

  beforeAll(async () => {
    process.env.UPLOAD_DIR = folder;
    const module = await Test.createTestingModule({ imports: [AppModule] })
      .overrideProvider(CodeSender)
      .useValue({ send: async (email: string, code: string) => void codes.set(email, code) })
      .overrideProvider(PushSender)
      .useValue({
        send: async (targets: Target[]) => {
          pushed.push(...targets);
          return targets.filter((t) => dead.has(t.token)).map((t) => t.token);
        },
      })
      .overrideProvider(ThrottlerStorage)
      .useValue({ increment: async () => ({ totalHits: 1, timeToExpire: 60, isBlocked: false, timeToBlockExpire: 0 }) })
      .compile();
    app = module.createNestApplication();
    configure(app);
    await app.init();
    db = app.get(PrismaService);
  });

  afterAll(async () => {
    await db?.trustedCircle.deleteMany({ where: { name: `extras-${run}` } });
    await db?.user.deleteMany({ where: { email: { in: emails } } });
    await db?.threatSource.deleteMany({ where: { name: 'SafeLink moderators' } });
    await app?.close();
    rmSync(folder, { recursive: true, force: true });
  });

  it('accepts only real pictures and strips their metadata', () => {
    const image = cleanImage('image/png', PNG)!;
    expect([image.width, image.height]).toEqual([2, 3]);
    expect(image.data.toString()).not.toContain('secret-location');
    expect(cleanImage('image/png', Buffer.from('MZ not a picture at all, just text'.repeat(3)))).toBeNull();
    expect(cleanImage('image/jpeg', PNG)).toBeNull();
  });

  it('shares a picture only with the chosen helper, and only while the share is live', async () => {
    const owner = await signUp('pic-owner');
    const helper = await signUp('pic-helper');
    const circleId = await circle(owner, helper);
    const analysis = await http().post('/api/v1/threat-analysis/text').set(bearer(owner.token)).send({ text: 'Send your OTP now' }).expect(200);

    const ticket = await http().post('/api/v1/uploads/presign').set(bearer(owner.token)).send({ mime: 'image/png', size: PNG.length }).expect(201);
    const path = `/api/v1${ticket.body.uploadUrl}`;
    await http().put(path.replace(/signature=.*/, 'signature=forged')).set('Content-Type', 'image/png').send(PNG).expect(403);
    await http().put(path).set('Content-Type', 'image/png').send(Buffer.from('not a picture')).expect(400);
    await http().put(path).set('Content-Type', 'image/png').send(PNG).expect(204);

    const share = { circleId, recipientIds: [helper.id], scope: 'summary', expiresInHours: 1, attachmentId: ticket.body.id };
    const base = `/api/v1/threat-analysis/${analysis.body.id}`;
    // Someone else's upload cannot be attached.
    const stranger = await signUp('pic-stranger');
    await http().post('/api/v1/uploads/presign').set(bearer(stranger.token)).send({ mime: 'image/gif', size: 10 }).expect(400);
    await http().post(`${base}/share-preview`).set(bearer(owner.token)).send({ ...share, attachmentId: randomUUID() }).expect(404);
    const review = await http()
      .post(`${base}/share-review`)
      .set({ ...bearer(owner.token), 'Idempotency-Key': randomUUID() })
      .send(share)
      .expect(201);

    const seen = await http().get(`/api/v1/reviews/${review.body.id}`).set(bearer(helper.token)).expect(200);
    const file = `/api/v1${seen.body.attachmentUrl}`;
    const got = await http().get(file).expect(200);
    expect(got.headers['content-type']).toBe('image/png');
    expect(got.body.toString()).not.toContain('secret-location');
    await http().get(`/api/v1/reviews/${review.body.id}`).set(bearer(stranger.token)).expect(404);

    await http().delete(`/api/v1/reviews/${review.body.id}`).set(bearer(owner.token)).expect(204);
    await http().get(file).expect(404);
    expect(existsSync(join(folder, ticket.body.id))).toBe(false);
  });

  it('removes an upload that was never shared', async () => {
    const owner = await signUp('pic-unused');
    const ticket = await http().post('/api/v1/uploads/presign').set(bearer(owner.token)).send({ mime: 'image/png', size: PNG.length }).expect(201);
    await http().put(`/api/v1${ticket.body.uploadUrl}`).set('Content-Type', 'image/png').send(PNG).expect(204);
    await app.get(UploadsService).sweep(new Date(Date.now() + 16 * 60_000));
    expect(await db.attachment.count({ where: { id: ticket.body.id } })).toBe(0);
    expect(existsSync(join(folder, ticket.body.id))).toBe(false);
  });

  it('alerts a chosen person about a high-risk check, once, and only if chosen', async () => {
    const owner = await signUp('alert-owner');
    const helper = await signUp('alert-helper');
    const circleId = await circle(owner, helper);
    const risky = { code_type: 'secret', initiator: 'them', urgency: 'yes', verification: 'no' };
    const notices = async () => (await http().get('/api/v1/notifications').set(bearer(helper.token)).expect(200)).body;

    await check(owner.token, 'share_code', risky);
    expect(await notices()).toEqual([]);

    const alerts = `/api/v1/circles/${circleId}/alerts`;
    await http().put(alerts).set(bearer(owner.token)).send({ recipientIds: [randomUUID()] }).expect(400);
    await http().put(alerts).set(bearer(owner.token)).send({ recipientIds: [helper.id] }).expect(204);
    expect((await http().get(alerts).set(bearer(owner.token)).expect(200)).body.recipientIds).toEqual([helper.id]);
    const result = await check(owner.token, 'share_code', risky);
    await http().post(`/api/v1/assessments/${result.id}/evaluate`).set(bearer(owner.token)).expect(200);
    expect(await notices()).toEqual([expect.objectContaining({ type: 'high_risk_alert', from: 'Nimal' })]);
    // The alert gives no access to the check itself.
    await http().get(`/api/v1/assessments/${result.id}`).set(bearer(helper.token)).expect(404);
  });

  it('keeps support and metrics to their own roles', async () => {
    const user = await signUp('support-user');
    const agent = await signUp('support-agent');
    await http().post('/api/v1/support').set(bearer(user.token)).send({ topic: 'account', message: 'My code 123456 did not work' }).expect(201);
    await http().get('/api/v1/admin/support').set(bearer(agent.token)).expect(403);
    await db.user.update({ where: { id: agent.id }, data: { role: 'support' } });
    const open = await http().get('/api/v1/admin/support').set(bearer(agent.token)).expect(200);
    const mine = open.body.find((r: { message: string }) => r.message === 'My code •••• did not work');
    expect(Object.keys(mine).sort()).toEqual(['createdAt', 'id', 'message', 'topic']);
    await http().post(`/api/v1/admin/support/${mine.id}/reply`).set(bearer(agent.token)).send({ reply: 'Ask for a new code.' }).expect(204);
    const answered = await http().get('/api/v1/support/mine').set(bearer(user.token)).expect(200);
    expect(answered.body[0].reply).toBe('Ask for a new code.');

    await http().get('/api/v1/admin/metrics').set(bearer(agent.token)).expect(403);
    await db.user.update({ where: { id: agent.id }, data: { role: 'admin' } });
    const metrics = await http().get('/api/v1/admin/metrics').set(bearer(agent.token)).expect(200);
    expect(JSON.stringify(metrics.body)).not.toContain('@');
    expect(withheld([{ key: 'a', count: 4 }, { key: 'b', count: 5 }])).toEqual({ a: null, b: 5 });
  });

  it('lets a moderator list a site directly', async () => {
    const moderator = await signUp('direct-moderator');
    await db.user.update({ where: { id: moderator.id }, data: { role: 'moderator' } });
    const url = `https://direct-${run}.example.com/x`;
    await http().post('/api/v1/moderation/indicators').set(bearer(moderator.token)).send({ url, expiresInDays: 7 }).expect(201);
    const analysed = await http().post('/api/v1/threat-analysis/url').set(bearer(moderator.token)).send({ url }).expect(200);
    expect(analysed.body.confirmed).toHaveLength(1);
  });

  it('checks a changed supplier account, and reports what cleanup would delete without deleting', async () => {
    const user = await signUp('business');
    const result = await check(user.token, 'payment_change', { details_changed: 'yes', channel: 'new', urgency: 'no', secrecy: 'no', verification: 'no' });
    expect(['high', 'critical']).toContain(result.result.band);

    await db.assessment.update({ where: { id: result.id }, data: { createdAt: new Date(Date.now() - 91 * 86_400_000) } });
    const retention = app.get(RetentionService);
    expect((await retention.run(new Date(), { dryRun: true })).counts.assessments).toBeGreaterThan(0);
    expect(await db.assessment.count({ where: { id: result.id } })).toBe(1);
    await db.user.update({ where: { id: user.id }, data: { legalHold: true } });
    await retention.run();
    expect(await db.assessment.count({ where: { id: result.id } })).toBe(1);
    await db.user.update({ where: { id: user.id }, data: { legalHold: false } });
    await retention.run();
    expect(await db.assessment.count({ where: { id: result.id } })).toBe(0);
  });

  it('pushes only to a signed-in phone that asked, outside quiet hours', async () => {
    const owner = await signUp('push-owner');
    const helper = await signUp('push-helper');
    const circleId = await circle(owner, helper);
    await http().put(`/api/v1/circles/${circleId}/alerts`).set(bearer(owner.token)).send({ recipientIds: [helper.id] }).expect(204);
    const notifier = app.get(Notifier);
    const alert = async () => {
      pushed.length = 0;
      await check(owner.token, 'share_code', { code_type: 'secret', initiator: 'them', urgency: 'yes', verification: 'no' });
      await notifier.delivery;
      return pushed.map((p) => p.token);
    };

    expect(await alert()).toEqual([]);
    const phone = { token: `token-${run}`, language: 'si', utcOffset: 330 };
    const register = (extra = {}) => http().put('/api/v1/push/device').set(bearer(helper.token)).send({ ...phone, ...extra }).expect(204);
    await register();
    expect(await alert()).toEqual([phone.token]);
    const now = new Date();
    const local = (now.getUTCHours() * 60 + now.getUTCMinutes() + 330) % 1440;
    await register({ quietFrom: (local + 1430) % 1440, quietTo: (local + 10) % 1440 });
    expect(await alert()).toEqual([]);
    await register();

    // Firebase no longer knows the phone, so it is forgotten.
    dead.add(phone.token);
    await alert();
    expect(await db.pushDevice.count({ where: { token: phone.token } })).toBe(0);
    dead.clear();

    await register();
    await http().post('/api/v1/auth/logout').set(bearer(helper.token)).expect(204);
    expect(await alert()).toEqual([]);
  });

  it('reads quiet hours across midnight', () => {
    const at = (time: string) => new Date(`2026-01-01T${time}:00Z`);
    expect(isQuiet(1320, 420, 0, at('23:00'))).toBe(true);
    expect(isQuiet(1320, 420, 0, at('06:59'))).toBe(true);
    expect(isQuiet(1320, 420, 0, at('12:00'))).toBe(false);
    expect(isQuiet(1320, 420, 330, at('17:00'))).toBe(true);
    expect(isQuiet(null, null, 0, at('23:00'))).toBe(false);
  });

  it('documents every path the app calls', () => {
    const document = SwaggerModule.createDocument(app, new DocumentBuilder().build());
    // The last pattern is an interpolation that the path regex cut at a space.
    const shape = (path: string) => path.replace(/\{[^}]+\}|\$\{[^}]+\}|\$\{.*$|\$\w+/g, '*');
    const served = Object.keys(document.paths).map(shape);
    const source = readFileSync(join(process.cwd(), '../app/lib/core/api.dart'), 'utf8');
    const called = [...source.matchAll(/'(\/[a-z][^'?\s]*)/g)].map((m) => shape(`/api/v1${m[1]}`));
    expect(called.length).toBeGreaterThan(30);
    // A path ending in a variable can stand for one of several fixed words.
    const known = (path: string) => served.some((s) => new RegExp(`^${path.replace(/\*/g, '[^/]+')}$`).test(s) || s === path);
    expect(called.filter((path) => !known(path))).toEqual([]);
  });
});
