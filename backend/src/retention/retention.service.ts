import { Injectable, Logger, OnModuleDestroy, OnModuleInit } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';

const DAY = 24 * 60 * 60_000;

/**
 * Purges data past its proposed retention (spec 13.3; confirm with counsel).
 * Runs in the API process. Deleting twice is harmless, so several instances are safe.
 */
@Injectable()
export class RetentionService implements OnModuleInit, OnModuleDestroy {
  private readonly logger = new Logger('Retention');
  private timer?: NodeJS.Timeout;

  constructor(private readonly db: PrismaService) {}

  onModuleInit() {
    this.timer = setInterval(() => void this.run().catch(() => this.logger.error('Cleanup failed')), 60 * 60_000);
    this.timer.unref();
  }

  onModuleDestroy() {
    clearInterval(this.timer);
  }

  /** With dryRun the same deletions are counted and then rolled back. */
  async run(now = new Date(), { dryRun = false } = {}) {
    const ago = (days: number) => new Date(now.getTime() - days * DAY);
    // A legal hold keeps that person's records until it is lifted.
    const free = { owner: { legalHold: false } };
    const old = [{ createdAt: { lt: ago(90) } }, { createdAt: { lt: ago(1) }, owner: { historyEnabled: false } }];
    const counts: Record<string, number> = {};
    const undo = new Error('dry run');
    try {
      await this.db.$transaction(async (tx) => {
        const expired = await tx.sharedReview.findMany({
          where: { expiresAt: { lt: now }, ...free },
          select: { id: true, ownerId: true },
        });
        await tx.auditEvent.createMany({
          data: expired.map((r) => ({ actorId: r.ownerId, type: 'share.expired', subjectId: r.id })),
        });
        const jobs = {
          shares: () => tx.sharedReview.deleteMany({ where: { expiresAt: { lt: now }, ...free } }),
          assessments: () => tx.assessment.deleteMany({ where: { OR: old, ...free } }),
          messageChecks: () => tx.threatAnalysis.deleteMany({ where: { OR: old, ...free } }),
          invitations: () => tx.circleInvitation.deleteMany({ where: { expiresAt: { lt: now } } }),
          codes: () => tx.verificationCode.deleteMany({ where: { expiresAt: { lt: ago(1) } } }),
          unverified: () => tx.user.deleteMany({ where: { verifiedAt: null, createdAt: { lt: ago(7) } } }),
          resets: () => tx.passwordReset.deleteMany({ where: { expiresAt: { lt: now } } }),
          tokens: () => tx.refreshToken.deleteMany({ where: { expiresAt: { lt: now } } }),
          notifications: () => tx.notification.deleteMany({ where: { createdAt: { lt: ago(30) } } }),
          support: () => tx.supportRequest.deleteMany({ where: { answeredAt: { lt: ago(90) }, ...free } }),
          sessionEvents: () => tx.sessionEvent.deleteMany({ where: { createdAt: { lt: ago(365) } } }),
          audit: () => tx.auditEvent.deleteMany({ where: { createdAt: { lt: ago(365) } } }),
        };
        for (const [name, job] of Object.entries(jobs)) counts[name] = (await job()).count;
        if (dryRun) throw undo;
      });
    } catch (error) {
      if (error !== undo) throw error;
    }
    const total = Object.values(counts).reduce((sum, n) => sum + n, 0);
    if (total && !dryRun) this.logger.log(`Removed ${total} expired records`);
    return { total, counts };
  }
}
