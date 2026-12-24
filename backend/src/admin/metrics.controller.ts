import { Controller, Get, UseGuards } from '@nestjs/common';
import { AuthGuard } from '../auth/auth.guard';
import { RoleGuard } from '../common/roles';
import { PrismaService } from '../prisma/prisma.service';

/** Smaller groups are withheld, so a count cannot point at a person (spec 15.3). */
export const MIN_COHORT = 5;

export const withheld = (rows: { key: string; count: number }[]) =>
  Object.fromEntries(rows.map((r) => [r.key, r.count < MIN_COHORT ? null : r.count]));

/** Totals over the last 30 days. No content, no identifiers. */
@Controller('admin/metrics')
@UseGuards(AuthGuard, RoleGuard('admin'))
export class MetricsController {
  constructor(private readonly db: PrismaService) {}

  @Get()
  async read() {
    const since = new Date(Date.now() - 30 * 24 * 60 * 60_000);
    const where = { createdAt: { gte: since } };
    const [bands, versions, feedback, checks, events, audits] = await Promise.all([
      this.db.threatAnalysis.groupBy({ by: ['band'], where, _count: true }),
      this.db.threatAnalysis.groupBy({ by: ['engineVersion'], where, _count: true }),
      this.db.threatAnalysis.groupBy({ by: ['feedback'], where, _count: true }),
      this.db.assessment.groupBy({ by: ['band'], where, _count: true }),
      this.db.sessionEvent.groupBy({ by: ['type'], where, _count: true }),
      this.db.auditEvent.groupBy({ by: ['type'], where, _count: true }),
    ]);
    const table = <T extends { _count: number }>(rows: T[], key: (r: T) => string | null) =>
      withheld(rows.map((r) => ({ key: key(r) ?? 'none', count: r._count })));
    return {
      days: 30,
      messageChecksByBand: table(bands, (r) => r.band),
      messageChecksByEngine: table(versions, (r) => r.engineVersion),
      findingFeedback: table(feedback, (r) => r.feedback),
      guidedChecksByBand: table(checks, (r) => r.band),
      securityEvents: table(events, (r) => r.type),
      auditEvents: table(audits, (r) => r.type),
    };
  }
}
