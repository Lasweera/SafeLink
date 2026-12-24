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

  async run(now = new Date()) {
    const ago = (days: number) => new Date(now.getTime() - days * DAY);
    const expired = await this.db.sharedReview.findMany({ where: { expiresAt: { lt: now } }, select: { id: true, ownerId: true } });
    await this.db.auditEvent.createMany({
      data: expired.map((r) => ({ actorId: r.ownerId, type: 'share.expired', subjectId: r.id })),
    });
    const results = await this.db.$transaction([
      this.db.sharedReview.deleteMany({ where: { expiresAt: { lt: now } } }),
      this.db.assessment.deleteMany({
        where: { OR: [{ createdAt: { lt: ago(90) } }, { createdAt: { lt: ago(1) }, owner: { historyEnabled: false } }] },
      }),
      this.db.threatAnalysis.deleteMany({
        where: { OR: [{ createdAt: { lt: ago(90) } }, { createdAt: { lt: ago(1) }, owner: { historyEnabled: false } }] },
      }),
      this.db.circleInvitation.deleteMany({ where: { expiresAt: { lt: now } } }),
      this.db.verificationCode.deleteMany({ where: { expiresAt: { lt: ago(1) } } }),
      this.db.user.deleteMany({ where: { verifiedAt: null, createdAt: { lt: ago(7) } } }),
      this.db.passwordReset.deleteMany({ where: { expiresAt: { lt: now } } }),
      this.db.refreshToken.deleteMany({ where: { expiresAt: { lt: now } } }),
      this.db.notification.deleteMany({ where: { createdAt: { lt: ago(30) } } }),
      this.db.sessionEvent.deleteMany({ where: { createdAt: { lt: ago(365) } } }),
      this.db.auditEvent.deleteMany({ where: { createdAt: { lt: ago(365) } } }),
    ]);
    const total = results.reduce((sum, r) => sum + r.count, 0);
    if (total) this.logger.log(`Removed ${total} expired records`);
    return total;
  }
}
