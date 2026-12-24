import { BadRequestException, Body, Controller, Delete, Get, HttpCode, NotFoundException, Param, ParseUUIDPipe, Post, UseGuards } from '@nestjs/common';
import { Throttle } from '@nestjs/throttler';
import { Equals, IsIn, IsInt, IsString, Length, Max, Min } from 'class-validator';
import { AuthGuard, CurrentUser, Principal } from '../auth/auth.guard';
import { RoleGuard } from '../common/roles';
import { PrismaService } from '../prisma/prisma.service';
import { hostnameOf, parseLink } from '../threat-analysis/detectors';

export const CATEGORIES = ['bank_impersonation', 'delivery', 'job', 'investment', 'shopping', 'other', 'appeal'] as const;
/** 'appeal' asks for a listed site to be removed. Accepting it unlists the site. */
const SOURCE = 'SafeLink reviewed reports';

export class ReportDto {
  @IsString() @Length(3, 2048) url: string;
  @IsIn(CATEGORIES) category: string;
  @IsString() @Length(0, 500) note: string;
  /** Reporting is a separate, explicit submission (spec 9.5). */
  @Equals(true) consent: boolean;
}
export class DecisionDto {
  @IsIn(['approve', 'reject']) decision: 'approve' | 'reject';
  @IsInt() @Min(1) @Max(365) expiresInDays: number;
}

export class IndicatorDto {
  @IsString() @Length(3, 2048) url: string;
  @IsInt() @Min(1) @Max(365) expiresInDays: number;
}
const MODERATORS = 'SafeLink moderators';

@Controller('threat-reports')
@UseGuards(AuthGuard)
export class ReportsController {
  constructor(private readonly db: PrismaService) {}

  @Post()
  @Throttle({ default: { limit: 5, ttl: 60_000 } })
  async create(@CurrentUser() user: Principal, @Body() dto: ReportDto) {
    const link = parseLink(dto.url);
    if (!link) throw new BadRequestException('Not a web link');
    // Only the site name is kept: paths and queries can carry personal data.
    const report = await this.db.threatReport.create({
      data: {
        reporterId: user.userId,
        hostname: hostnameOf(link),
        category: dto.category,
        note: dto.note.replace(/\d(?:[ -]?\d){3,}/g, '••••'),
      },
    });
    return { id: report.id, status: report.status };
  }

  @Get('mine')
  mine(@CurrentUser() user: Principal) {
    return this.db.threatReport.findMany({
      where: { reporterId: user.userId },
      orderBy: { createdAt: 'desc' },
      select: { id: true, hostname: true, category: true, status: true, createdAt: true },
      take: 50,
    });
  }
}

@Controller('moderation')
@UseGuards(AuthGuard, RoleGuard('moderator'))
export class ModerationController {
  constructor(private readonly db: PrismaService) {}

  @Get('reports')
  pending() {
    return this.db.threatReport.findMany({
      where: { status: 'pending' },
      orderBy: { createdAt: 'asc' },
      select: { id: true, hostname: true, category: true, note: true, createdAt: true },
      take: 100,
    });
  }

  /** Only a moderator's decision turns a report into an indicator, and it expires. */
  @Post('reports/:id/decision')
  @HttpCode(204)
  async decide(@CurrentUser() user: Principal, @Param('id', ParseUUIDPipe) id: string, @Body() dto: DecisionDto) {
    const report = await this.db.threatReport.findFirst({ where: { id, status: 'pending' } });
    if (!report) throw new NotFoundException();
    await this.db.$transaction(async (tx) => {
      await tx.threatReport.update({
        where: { id },
        data: { status: dto.decision === 'approve' ? 'approved' : 'rejected', decidedAt: new Date(), decidedById: user.userId },
      });
      if (dto.decision === 'approve' && report.category === 'appeal') {
        await tx.threatIndicator.deleteMany({ where: { hostname: report.hostname } });
      } else if (dto.decision === 'approve') {
        const source = await tx.threatSource.upsert({ where: { name: SOURCE }, create: { name: SOURCE }, update: {} });
        const dates = { verifiedAt: new Date(), expiresAt: new Date(Date.now() + dto.expiresInDays * 24 * 60 * 60_000) };
        await tx.threatIndicator.upsert({
          where: { hostname_sourceId: { hostname: report.hostname, sourceId: source.id } },
          create: { hostname: report.hostname, sourceId: source.id, ...dates },
          update: dates,
        });
      }
      await tx.auditEvent.create({ data: { actorId: user.userId, type: `${report.category === 'appeal' ? 'appeal' : 'report'}.${dto.decision}`, subjectId: id } });
    });
  }

  @Get('indicators')
  async indicators() {
    const rows = await this.db.threatIndicator.findMany({
      where: { expiresAt: { gt: new Date() } },
      include: { source: true },
      orderBy: { verifiedAt: 'desc' },
      take: 200,
    });
    return rows.map((r) => ({ id: r.id, hostname: r.hostname, source: r.source.name, expiresAt: r.expiresAt }));
  }

  /** For a site a moderator has verified without a user report. */
  @Post('indicators')
  async add(@CurrentUser() user: Principal, @Body() dto: IndicatorDto) {
    const link = parseLink(dto.url);
    if (!link) throw new BadRequestException('Not a web link');
    const source = await this.db.threatSource.upsert({ where: { name: MODERATORS }, create: { name: MODERATORS }, update: {} });
    const hostname = hostnameOf(link);
    const dates = { verifiedAt: new Date(), expiresAt: new Date(Date.now() + dto.expiresInDays * 24 * 60 * 60_000) };
    const { id } = await this.db.threatIndicator.upsert({
      where: { hostname_sourceId: { hostname, sourceId: source.id } },
      create: { hostname, sourceId: source.id, ...dates },
      update: dates,
    });
    await this.db.auditEvent.create({ data: { actorId: user.userId, type: 'indicator.added', subjectId: id } });
    return { id, hostname };
  }

  /** Takes a wrongly listed site off the list at once. */
  @Delete('indicators/:id')
  @HttpCode(204)
  async withdraw(@CurrentUser() user: Principal, @Param('id', ParseUUIDPipe) id: string) {
    const { count } = await this.db.threatIndicator.deleteMany({ where: { id } });
    if (count !== 1) throw new NotFoundException();
    await this.db.auditEvent.create({ data: { actorId: user.userId, type: 'indicator.withdrawn', subjectId: id } });
  }
}
