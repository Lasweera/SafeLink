import { Injectable, Logger, OnModuleInit } from '@nestjs/common';
import { readFile } from 'fs/promises';
import { JobsService } from '../jobs/jobs.service';
import { PrismaService } from '../prisma/prisma.service';
import { hostnameOf, parseLink } from '../threat-analysis/detectors';
import { isOfficial } from '../threat-analysis/lookalike';

const DAY = 24 * 60 * 60_000;
const MAX_ENTRIES = 50_000;

export interface Feed {
  source: string;
  url?: string;
  indicators: { hostname: string }[];
}

/** THREAT_FEED is a file path or an https address, set by the operator. */
export async function readFeed(location: string): Promise<Feed> {
  if (/^https:\/\//i.test(location)) {
    const response = await fetch(location, { signal: AbortSignal.timeout(30_000), redirect: 'error' });
    if (!response.ok) throw new Error(`Feed answered ${response.status}`);
    return (await response.json()) as Feed;
  }
  return JSON.parse(await readFile(location, 'utf8')) as Feed;
}

/**
 * Copies an outside list of harmful sites into the indicators. Any provider works if its data
 * is turned into the shape of Feed. Only use a list you have permission to use.
 */
@Injectable()
export class ThreatFeedService implements OnModuleInit {
  private readonly logger = new Logger('ThreatFeed');

  constructor(private readonly db: PrismaService, private readonly jobs: JobsService) {}

  onModuleInit() {
    const location = process.env.THREAT_FEED;
    if (location) this.jobs.register('threat-feed', 6 * 60 * 60_000, async () => this.apply(await readFeed(location)));
  }

  async apply(feed: Feed, now = new Date()) {
    const name = String(feed?.source ?? '').trim();
    // Moderators' own lists are named "SafeLink ..." and a feed must not overwrite them.
    if (!name || name.length > 80 || /^safelink/i.test(name)) throw new Error('Feed needs its own source name');
    if (!Array.isArray(feed.indicators) || feed.indicators.length > MAX_ENTRIES) throw new Error('Feed list is not usable');

    const appealed = await this.db.threatReport.findMany({ where: { category: 'appeal', status: 'approved' }, select: { hostname: true } });
    const skip = new Set(appealed.map((a) => a.hostname));
    const hostnames = new Set<string>();
    for (const entry of feed.indicators) {
      const link = typeof entry?.hostname === 'string' ? parseLink(entry.hostname) : null;
      const host = link ? hostnameOf(link) : null;
      if (host && !skip.has(host) && !isOfficial(host)) hostnames.add(host);
    }

    const url = typeof feed.url === 'string' ? feed.url : null;
    const source = await this.db.threatSource.upsert({ where: { name }, create: { name, url }, update: { url } });
    const dates = { verifiedAt: now, expiresAt: new Date(now.getTime() + Number(process.env.THREAT_FEED_DAYS ?? 7) * DAY) };
    // An empty answer is more likely a fault than a clean world, so old entries are left to expire.
    if (hostnames.size) {
      await this.db.$transaction([
        this.db.threatIndicator.deleteMany({ where: { sourceId: source.id } }),
        this.db.threatIndicator.createMany({ data: [...hostnames].map((hostname) => ({ hostname, sourceId: source.id, ...dates })) }),
      ]);
    }
    this.logger.log(`${name}: ${hostnames.size} indicators`);
    return hostnames.size;
  }
}
