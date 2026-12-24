import { BadRequestException, Injectable, NotFoundException } from '@nestjs/common';
import { Prisma } from '@prisma/client';
import { Language } from '../common/i18n';
import { PrismaService } from '../prisma/prisma.service';
import { Evaluation } from '../risk-engine/risk-engine';
import { RespondDto, ShareDto } from './circles.dto';
import { CirclesService } from './circles.service';
import { UploadsService } from '../uploads/uploads.service';
import { person, personSelect } from './people';
import { buildAnalysisContent, buildContent, buildRecoveryContent, isRecoveryGuide, renderContent, ShareContent } from './share-content';

const include = {
  owner: { select: personSelect },
  recipients: { include: { user: { select: personSelect } } },
  attachments: { where: { uploadedAt: { not: null } } },
  responses: { include: { author: { select: personSelect } }, orderBy: { createdAt: 'asc' } },
} satisfies Prisma.SharedReviewInclude;

export type Subject = { assessmentId: string } | { analysisId: string } | { guideId: string };

type Review = Prisma.SharedReviewGetPayload<{ include: typeof include }>;

/** Hides long numbers, so a code typed into a reply is not kept. */
const hideNumbers = (text: string) => text.replace(/\d(?:[ -]?\d){3,}/g, '••••');

@Injectable()
export class ReviewsService {
  constructor(
    private readonly db: PrismaService,
    private readonly circles: CirclesService,
    private readonly uploads: UploadsService,
  ) {}

  async preview(ownerId: string, subject: Subject, dto: ShareDto, language: Language) {
    const { content, recipients } = await this.prepare(ownerId, subject, dto);
    return {
      to: recipients.map(person),
      expiresInHours: dto.expiresInHours,
      content: renderContent(content, language),
      ...(dto.attachmentId ? { attachmentUrl: this.uploads.link(dto.attachmentId, 'get') } : {}),
    };
  }

  /** The request key makes a retried share return the first one instead of a copy. */
  async share(ownerId: string, subject: Subject, dto: ShareDto, requestKey: string) {
    const where = { ownerId_requestKey: { ownerId, requestKey } };
    const earlier = await this.db.sharedReview.findUnique({ where });
    if (earlier) return { id: earlier.id };

    const { content, recipients } = await this.prepare(ownerId, subject, dto);
    const review = await this.db.sharedReview.upsert({
      where,
      update: {},
      create: {
        ownerId,
        requestKey,
        ...('guideId' in subject ? {} : subject),
        circleId: dto.circleId,
        scope: dto.scope,
        content: { ...content },
        expiresAt: new Date(Date.now() + dto.expiresInHours * 60 * 60_000),
        recipients: { create: recipients.map((r) => ({ userId: r.id })) },
      },
    });
    if (dto.attachmentId) {
      await this.db.attachment.updateMany({ where: { id: dto.attachmentId, ownerId, reviewId: null }, data: { reviewId: review.id } });
    }
    await this.notify(recipients.map((r) => r.id), 'review_waiting', review.id);
    await this.audit(ownerId, 'share.created', review.id);
    return { id: review.id };
  }

  async inbox(userId: string, language: Language) {
    const reviews = await this.db.sharedReview.findMany({
      where: { recipients: { some: { userId } }, revokedAt: null, expiresAt: { gt: new Date() } },
      include,
      orderBy: { createdAt: 'desc' },
      take: 50,
    });
    return reviews.map((r) => this.view(r, userId, language));
  }

  async outbox(ownerId: string, language: Language) {
    const reviews = await this.db.sharedReview.findMany({
      where: { ownerId },
      include,
      orderBy: { createdAt: 'desc' },
      take: 50,
    });
    return reviews.map((r) => this.view(r, ownerId, language));
  }

  async read(userId: string, id: string, language: Language) {
    const review = await this.visible(userId, id);
    if (review.ownerId !== userId) await this.audit(userId, 'share.accessed', id);
    return this.view(review, userId, language);
  }

  async respond(userId: string, id: string, dto: RespondDto, requestKey: string) {
    const review = await this.visible(userId, id);
    // Only a named recipient of a live share can respond.
    if (review.ownerId === userId) throw new BadRequestException('Only a helper can respond');
    await this.db.reviewResponse.upsert({
      where: { authorId_requestKey: { authorId: userId, requestKey } },
      update: {},
      create: { reviewId: id, authorId: userId, requestKey, verdict: dto.verdict, message: hideNumbers(dto.message) },
    });
    await this.notify([review.ownerId], 'review_answered', id);
    await this.audit(userId, 'share.responded', id);
  }

  async revoke(ownerId: string, id: string) {
    const { count } = await this.db.sharedReview.updateMany({
      where: { id, ownerId, revokedAt: null },
      data: { revokedAt: new Date(), content: {} },
    });
    if (count !== 1) throw new NotFoundException();
    const files = await this.db.attachment.findMany({ where: { reviewId: id }, select: { id: true } });
    await this.db.attachment.deleteMany({ where: { reviewId: id } });
    for (const file of files) await this.uploads.remove(file.id);
    await this.audit(ownerId, 'share.revoked', id);
  }

  private async prepare(ownerId: string, subject: Subject, dto: ShareDto) {
    const content = await this.content(ownerId, subject, dto);
    if (dto.attachmentId) {
      const file = await this.db.attachment.findFirst({
        where: { id: dto.attachmentId, ownerId, reviewId: null, uploadedAt: { not: null } },
      });
      if (!file) throw new NotFoundException();
    }
    await this.circles.membership(ownerId, dto.circleId);
    const members = await this.db.circleMembership.findMany({
      where: { circleId: dto.circleId, userId: { in: dto.recipientIds, not: ownerId } },
      include: { user: { select: personSelect } },
    });
    if (members.length !== dto.recipientIds.length) throw new BadRequestException('Choose people in this circle');
    return { content, recipients: members.map((m) => m.user) };
  }

  private async content(ownerId: string, subject: Subject, dto: ShareDto): Promise<ShareContent> {
    if (dto.excerpt && !('analysisId' in subject)) throw new BadRequestException('An excerpt can only go with a message check');
    if ('guideId' in subject) {
      if (!isRecoveryGuide(subject.guideId)) throw new NotFoundException();
      return buildRecoveryContent(subject.guideId);
    }
    if ('analysisId' in subject) {
      const analysis = await this.db.threatAnalysis.findFirst({ where: { id: subject.analysisId, ownerId } });
      if (!analysis) throw new NotFoundException();
      if (dto.scope === 'selected_answers') throw new BadRequestException('This check has no answers to choose');
      return buildAnalysisContent(analysis.kind, analysis.band, analysis.findings, dto.scope, dto.excerpt && hideNumbers(dto.excerpt));
    }
    const assessment = await this.db.assessment.findFirst({
      where: { id: subject.assessmentId, ownerId },
      include: { answers: true },
    });
    if (!assessment) throw new NotFoundException();
    if (!assessment.result) throw new BadRequestException('Finish the check before sharing it');
    return buildContent(assessment.action, assessment.result as unknown as Evaluation, assessment.answers, dto.scope, dto.questionIds);
  }

  /** The owner always; a recipient only while the share is live. Everyone else: not found. */
  private async visible(userId: string, id: string): Promise<Review> {
    const review = await this.db.sharedReview.findFirst({
      where: {
        id,
        OR: [
          { ownerId: userId },
          { revokedAt: null, expiresAt: { gt: new Date() }, recipients: { some: { userId } } },
        ],
      },
      include,
    });
    if (!review) throw new NotFoundException();
    return review;
  }

  private view(review: Review, viewerId: string, language: Language) {
    const mine = review.ownerId === viewerId;
    return {
      id: review.id,
      mine,
      status: review.revokedAt ? 'revoked' : review.expiresAt <= new Date() ? 'expired' : 'active',
      expiresAt: review.expiresAt,
      from: person(review.owner),
      // A helper does not learn who else was asked.
      to: mine ? review.recipients.map((r) => person(r.user)) : [],
      content: review.revokedAt ? null : renderContent(review.content as unknown as ShareContent, language),
      attachmentUrl:
        !review.revokedAt && review.expiresAt > new Date() && review.attachments.length
          ? this.uploads.link(review.attachments[0].id, 'get')
          : null,
      responses: review.responses
        .filter((r) => mine || r.authorId === viewerId)
        .map((r) => ({ from: person(r.author), verdict: r.verdict, message: r.message })),
    };
  }

  /** People who switched a category off still see the review in their Circle. */
  private async notify(userIds: string[], type: string, subjectId: string) {
    const wanted = await this.db.user.findMany({
      where: { id: { in: userIds }, NOT: { mutedNotifications: { has: type } } },
      select: { id: true },
    });
    await this.db.notification.createMany({ data: wanted.map((u) => ({ userId: u.id, type, subjectId })) });
  }

  private audit(actorId: string, type: string, subjectId: string) {
    return this.db.auditEvent.create({ data: { actorId, type, subjectId } });
  }
}
