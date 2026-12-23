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
describe('Trusted Circle authorization', () => {
  let app: INestApplication;
  let db: PrismaService;
  const codes = new Map<string, string>();
  const emails: string[] = [];
  const run = Date.now();
  const password = 'a-long-test-password';

  type User = { id: string; token: string };
  let owner: User, helper: User, bystander: User, stranger: User;
  let circleId: string;

  const http = () => request(app.getHttpServer());
  const get = (u: User, path: string) => http().get(`/api/v1${path}`).auth(u.token, { type: 'bearer' });
  const post = (u: User, path: string) => http().post(`/api/v1${path}`).auth(u.token, { type: 'bearer' });
  const del = (u: User, path: string) => http().delete(`/api/v1${path}`).auth(u.token, { type: 'bearer' });

  async function signUp(name: string): Promise<User> {
    const email = `${name}-${run}@example.test`;
    emails.push(email);
    await http().post('/api/v1/auth/register').send({ email, password }).expect(202);
    await http().post('/api/v1/auth/verify').send({ email, password, code: codes.get(email) }).expect(204);
    const login = await http().post('/api/v1/auth/login').send({ email, password }).expect(200);
    const user = await db.user.findUniqueOrThrow({ where: { email } });
    return { id: user.id, token: login.body.accessToken };
  }

  async function join(user: User, name: string) {
    const invite = await post(owner, `/circles/${circleId}/invitations`).expect(201);
    await post(user, `/invitations/${invite.body.code}/accept`).send({ displayName: name }).expect(204);
    return invite.body.code as string;
  }

  async function finishedCheck(user: User) {
    const created = await post(user, '/assessments').send({ action: 'send_money' }).expect(201);
    const id = created.body.id as string;
    await post(user, `/assessments/${id}/answers`)
      .send({
        answers: [
          { questionId: 'initiator', optionId: 'them' },
          { questionId: 'urgency', optionId: 'yes' },
          { questionId: 'secrecy', optionId: 'yes' },
        ],
      })
      .expect(204);
    await post(user, `/assessments/${id}/evaluate`).expect(200);
    return id;
  }

  const shareBody = (extra: object = {}) => ({ circleId, recipientIds: [helper.id], scope: 'summary', expiresInHours: 24, ...extra });

  async function share(assessmentId: string, extra: object = {}, key = randomUUID()) {
    const response = await post(owner, `/assessments/${assessmentId}/share-review`)
      .set('Idempotency-Key', key)
      .send(shareBody(extra))
      .expect(201);
    return response.body.id as string;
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
    [owner, helper, bystander, stranger] = [await signUp('c-owner'), await signUp('c-helper'), await signUp('c-bystander'), await signUp('c-stranger')];
    circleId = (await post(owner, '/circles').send({ name: 'Family', displayName: 'Owner' }).expect(201)).body.id;
  });

  afterAll(async () => {
    await db?.trustedCircle.deleteMany({ where: { id: circleId } });
    await db?.user.deleteMany({ where: { email: { in: emails } } });
    await app?.close();
  });

  it('uses each invitation once and lets only the organizer invite', async () => {
    const code = await join(helper, 'Helper');
    await post(stranger, `/invitations/${code}/accept`).send({ displayName: 'Intruder' }).expect(404);
    await post(helper, `/circles/${circleId}/invitations`).expect(403);
    await join(bystander, 'Bystander');
    await get(stranger, `/circles/${circleId}/members`).expect(404);
    const members = await get(helper, `/circles/${circleId}/members`).expect(200);
    expect(members.body).toHaveLength(3);
    expect(JSON.stringify(members.body)).not.toContain(`c-owner-${run}@`);
  });

  it('gives circle members, including the organizer, no access to each other\'s checks', async () => {
    const theirs = await finishedCheck(helper);
    await get(owner, `/assessments/${theirs}`).expect(404);
    await post(owner, `/assessments/${theirs}/share-review`).set('Idempotency-Key', randomUUID()).send(shareBody()).expect(404);
  });

  it('shows a helper only what the scope allows, and nobody else anything', async () => {
    const id = await finishedCheck(owner);
    const preview = await post(owner, `/assessments/${id}/share-preview`).send(shareBody()).expect(200);
    const key = randomUUID();
    const review = await share(id, {}, key);
    expect(await share(id, {}, key)).toBe(review);

    const seen = await get(helper, `/reviews/${review}`).expect(200);
    expect(seen.body.content).toEqual(preview.body.content);
    expect(seen.body.content.answers).toEqual([]);
    expect(seen.body.content.reasons).toHaveLength(1);
    await get(helper, `/assessments/${id}`).expect(404);
    await get(bystander, `/reviews/${review}`).expect(404);
    await get(stranger, `/reviews/${review}`).expect(404);
    await del(helper, `/reviews/${review}`).expect(404);

    const some = await share(id, { scope: 'selected_answers', questionIds: ['urgency'] });
    expect((await get(helper, `/reviews/${some}`).expect(200)).body.content.answers).toHaveLength(1);
  });

  it('accepts advice from a recipient and ends access on revocation', async () => {
    const review = await share(await finishedCheck(owner));
    const respond = (user: User) => post(user, `/reviews/${review}/responses`).set('Idempotency-Key', randomUUID());
    await respond(bystander).send({ verdict: 'stop', message: '' }).expect(404);
    await respond(helper).send({ verdict: 'safe', message: '' }).expect(400);
    await respond(helper).send({ verdict: 'stop', message: 'Do not send it. 123456' }).expect(204);
    const mine = await get(owner, `/reviews/${review}`).expect(200);
    expect(mine.body.responses[0].message).toBe('Do not send it. ••••');

    await del(owner, `/reviews/${review}`).expect(204);
    await get(helper, `/reviews/${review}`).expect(404);
    await respond(helper).send({ verdict: 'stop', message: '' }).expect(404);
    const inbox = await get(helper, '/reviews/inbox').expect(200);
    expect(inbox.body.map((r: { id: string }) => r.id)).not.toContain(review);
  });

  it('ends access when the share expires', async () => {
    const review = await share(await finishedCheck(owner));
    await db.sharedReview.update({ where: { id: review }, data: { expiresAt: new Date(Date.now() - 1000) } });
    await get(helper, `/reviews/${review}`).expect(404);
  });

  it('refuses recipients outside the circle and ends access for removed members', async () => {
    const id = await finishedCheck(owner);
    await post(owner, `/assessments/${id}/share-review`)
      .set('Idempotency-Key', randomUUID())
      .send(shareBody({ recipientIds: [stranger.id] }))
      .expect(400);
    const review = await share(id);
    await del(bystander, `/circles/${circleId}/members/${helper.id}`).expect(403);
    await del(owner, `/circles/${circleId}/members/${helper.id}`).expect(204);
    await get(helper, `/reviews/${review}`).expect(404);
    await join(helper, 'Helper');
    // Rejoining does not bring the old share back.
    await get(helper, `/reviews/${review}`).expect(404);
  });
});
