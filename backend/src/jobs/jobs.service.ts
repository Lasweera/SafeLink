import { Injectable, Logger, OnModuleDestroy, OnModuleInit } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';

const TICK_MS = 60_000;
/** A job still locked after this is taken to have died with its process. */
const LEASE_MS = 10 * 60_000;

/**
 * Scheduled work, claimed through the database so that several API processes run each job once.
 * Replace with a queue service if jobs grow beyond a few periodic tasks.
 */
@Injectable()
export class JobsService implements OnModuleInit, OnModuleDestroy {
  private readonly logger = new Logger('Jobs');
  private readonly jobs = new Map<string, { everyMs: number; run: () => Promise<unknown> }>();
  private timer?: NodeJS.Timeout;

  constructor(private readonly db: PrismaService) {}

  register(name: string, everyMs: number, run: () => Promise<unknown>) {
    this.jobs.set(name, { everyMs, run });
  }

  onModuleInit() {
    this.timer = setInterval(() => void this.tick().catch(() => this.logger.error('Job check failed')), TICK_MS);
    this.timer.unref();
  }

  onModuleDestroy() {
    clearInterval(this.timer);
  }

  async tick(now = new Date()) {
    for (const [name, job] of this.jobs) {
      await this.db.jobRun.createMany({ data: [{ name, nextRunAt: now }], skipDuplicates: true });
      const claimed = await this.db.jobRun.updateMany({
        where: { name, nextRunAt: { lte: now }, OR: [{ lockedUntil: null }, { lockedUntil: { lt: now } }] },
        data: { lockedUntil: new Date(now.getTime() + LEASE_MS) },
      });
      if (claimed.count !== 1) continue;
      let lastError: string | null = null;
      try {
        await job.run();
      } catch (error) {
        lastError = (error as Error)?.name ?? 'Error';
        this.logger.error(`${name} failed: ${lastError}`);
      }
      await this.db.jobRun.update({
        where: { name },
        data: { lockedUntil: null, lastRunAt: now, lastError, nextRunAt: new Date(now.getTime() + job.everyMs) },
      });
    }
  }
}
