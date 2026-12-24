import { Injectable, Logger, OnModuleDestroy, OnModuleInit } from '@nestjs/common';
import { createHmac, timingSafeEqual } from 'crypto';
import { mkdir, readdir, readFile, rm, stat, writeFile } from 'fs/promises';
import { join, resolve } from 'path';
import { PrismaService } from '../prisma/prisma.service';

export const MAX_BYTES = 5 * 1024 * 1024;
const LINK_SECONDS = 5 * 60;
/** An upload nobody attached to a share is removed after this long (spec 13.3). */
const UNUSED_MS = 15 * 60_000;

/**
 * Private local disk. Swap for object storage by replacing path(), save(), load() and sweep().
 * Every link is signed and short lived, and a download also needs the share to be live.
 */
@Injectable()
export class UploadsService implements OnModuleInit, OnModuleDestroy {
  private readonly logger = new Logger('Uploads');
  private readonly folder = resolve(process.env.UPLOAD_DIR ?? 'uploads');
  private timer?: NodeJS.Timeout;

  constructor(private readonly db: PrismaService) {}

  onModuleInit() {
    this.timer = setInterval(() => void this.sweep().catch(() => this.logger.error('Upload cleanup failed')), 5 * 60_000);
    this.timer.unref();
  }

  onModuleDestroy() {
    clearInterval(this.timer);
  }

  link(id: string, use: 'put' | 'get', now = Date.now()) {
    const expires = Math.floor(now / 1000) + LINK_SECONDS;
    return `/uploads/${id}?expires=${expires}&signature=${this.sign(id, use, expires)}`;
  }

  verify(id: string, use: 'put' | 'get', expires: string, signature: string) {
    if (!/^\d+$/.test(expires) || Number(expires) * 1000 < Date.now()) return false;
    const expected = Buffer.from(this.sign(id, use, Number(expires)));
    const given = Buffer.from(String(signature));
    return given.length === expected.length && timingSafeEqual(given, expected);
  }

  path(id: string) {
    return join(this.folder, id);
  }

  async save(id: string, data: Buffer) {
    await mkdir(this.folder, { recursive: true });
    await writeFile(this.path(id), data);
  }

  load(id: string) {
    return readFile(this.path(id));
  }

  remove(id: string) {
    return rm(this.path(id), { force: true });
  }

  /** Removes unused and expired uploads, then any file that no longer has a record. */
  async sweep(now = new Date()) {
    await this.db.attachment.deleteMany({
      where: {
        OR: [
          { reviewId: null, createdAt: { lt: new Date(now.getTime() - UNUSED_MS) } },
          { review: { OR: [{ revokedAt: { not: null } }, { expiresAt: { lt: now } }] } },
        ],
      },
    });
    const names = await readdir(this.folder).catch(() => [] as string[]);
    if (!names.length) return;
    const kept = new Set((await this.db.attachment.findMany({ select: { id: true } })).map((a) => a.id));
    for (const name of names) {
      if (kept.has(name)) continue;
      // A file written a moment ago may belong to a record this query did not see yet.
      const age = now.getTime() - (await stat(this.path(name))).mtimeMs;
      if (age > 60_000) await this.remove(name);
    }
  }

  private sign(id: string, use: string, expires: number) {
    return createHmac('sha256', process.env.JWT_SECRET as string).update(`upload:${use}:${id}:${expires}`).digest('base64url');
  }
}
