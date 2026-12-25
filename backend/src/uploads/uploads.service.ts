import { Injectable, OnModuleInit, ServiceUnavailableException } from '@nestjs/common';
import { createHmac, timingSafeEqual } from 'crypto';
import { JobsService } from '../jobs/jobs.service';
import { PrismaService } from '../prisma/prisma.service';
import { LocalBlobStore, type BlobStore } from './blob-store';
import { S3BlobStore } from './s3-blob-store';
import { configuredScanner } from './scanner';

export const MAX_BYTES = 5 * 1024 * 1024;
const LINK_SECONDS = 5 * 60;
/** An upload nobody attached to a share is removed after this long (spec 13.3). */
const UNUSED_MS = 15 * 60_000;

/** Private files behind signed, short-lived links; a download also needs the share to be live. */
@Injectable()
export class UploadsService implements OnModuleInit {
  private readonly store: BlobStore = process.env.S3_BUCKET
    ? new S3BlobStore(process.env.S3_BUCKET)
    : new LocalBlobStore();
  private readonly scan = configuredScanner();

  constructor(private readonly db: PrismaService, private readonly jobs: JobsService) {}

  onModuleInit() {
    this.jobs.register('upload-cleanup', 5 * 60_000, () => this.sweep());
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

  /** False when the scanner rejects the file. An unreachable scanner refuses the upload. */
  async save(id: string, data: Buffer): Promise<boolean> {
    let clean: boolean;
    try {
      clean = await this.scan(data);
    } catch {
      throw new ServiceUnavailableException('Uploads are unavailable');
    }
    if (clean) await this.store.put(id, data);
    return clean;
  }

  load(id: string) {
    return this.store.get(id);
  }

  remove(id: string) {
    return this.store.delete(id);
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
    const files = await this.store.list();
    if (!files.length) return;
    const kept = new Set((await this.db.attachment.findMany({ select: { id: true } })).map((a) => a.id));
    for (const file of files) {
      // A file written a moment ago may belong to a record this query did not see yet.
      if (!kept.has(file.id) && now.getTime() - file.modifiedAt > 60_000) await this.remove(file.id);
    }
  }

  private sign(id: string, use: string, expires: number) {
    return createHmac('sha256', process.env.JWT_SECRET as string).update(`upload:${use}:${id}:${expires}`).digest('base64url');
  }
}
