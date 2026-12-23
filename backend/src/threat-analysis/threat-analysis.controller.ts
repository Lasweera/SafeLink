import { BadRequestException, Body, Controller, HttpCode, Injectable, NotFoundException, Param, ParseUUIDPipe, Post, Query, UseGuards } from '@nestjs/common';
import { Throttle } from '@nestjs/throttler';
import { IsIn, IsString, Length } from 'class-validator';
import { AuthGuard, CurrentUser, Principal } from '../auth/auth.guard';
import { Language, toLanguage } from '../common/i18n';
import { PrismaService } from '../prisma/prisma.service';
import { analyse, ANALYSIS_VERSION, explainAnalysis, Input, Match } from './analyse';
import { extractLinks, hostnameOf, parseLink } from './detectors';

export class TextDto {
  @IsString() @Length(1, 5000) text: string;
}
export class UrlDto {
  @IsString() @Length(3, 2048) url: string;
}
export class FeedbackDto {
  @IsIn(['helpful', 'wrong']) verdict: 'helpful' | 'wrong';
}

/** Submitted content is analysed in memory and never stored or logged. */
@Injectable()
export class ThreatAnalysisService {
  constructor(private readonly db: PrismaService) {}

  async run(ownerId: string, input: Input, language: Language) {
    const links = input.kind === 'url' ? [input.link] : extractLinks(input.text);
    const matches = await this.matches([...new Set(links.map(hostnameOf))]);
    const listConnected = (await this.db.threatIndicator.count({ where: { expiresAt: { gt: new Date() } } })) > 0;
    const result = analyse(input, matches.length > 0);
    const { id } = await this.db.threatAnalysis.create({
      data: { ownerId, kind: input.kind, band: result.band, findings: result.findings, engineVersion: ANALYSIS_VERSION },
    });
    return { id, ...explainAnalysis(result, input.kind, matches, listConnected, language) };
  }

  async feedback(ownerId: string, id: string, verdict: string) {
    const { count } = await this.db.threatAnalysis.updateMany({ where: { id, ownerId }, data: { feedback: verdict } });
    if (count !== 1) throw new NotFoundException();
  }

  private async matches(hostnames: string[]): Promise<Match[]> {
    if (!hostnames.length) return [];
    const rows = await this.db.threatIndicator.findMany({
      where: { hostname: { in: hostnames }, expiresAt: { gt: new Date() } },
      include: { source: true },
    });
    return rows.map((r) => ({ hostname: r.hostname, source: r.source.name, verifiedAt: r.verifiedAt }));
  }
}

@Controller('threat-analysis')
@UseGuards(AuthGuard)
@Throttle({ default: { limit: 30, ttl: 60_000 } })
export class ThreatAnalysisController {
  constructor(private readonly service: ThreatAnalysisService) {}

  @Post('text')
  @HttpCode(200)
  text(@CurrentUser() user: Principal, @Body() dto: TextDto, @Query('lang') lang?: string) {
    return this.service.run(user.userId, { kind: 'text', text: dto.text }, toLanguage(lang));
  }

  @Post('url')
  @HttpCode(200)
  url(@CurrentUser() user: Principal, @Body() dto: UrlDto, @Query('lang') lang?: string) {
    const link = parseLink(dto.url);
    if (!link) throw new BadRequestException('Not a web link');
    return this.service.run(user.userId, { kind: 'url', link }, toLanguage(lang));
  }

  @Post(':id/feedback')
  @HttpCode(204)
  feedback(@CurrentUser() user: Principal, @Param('id', ParseUUIDPipe) id: string, @Body() dto: FeedbackDto) {
    return this.service.feedback(user.userId, id, dto.verdict);
  }
}
