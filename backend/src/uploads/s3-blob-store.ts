import { DeleteObjectCommand, GetObjectCommand, ListObjectsV2Command, PutObjectCommand, S3Client } from '@aws-sdk/client-s3';
import type { BlobStore } from './blob-store';

/**
 * A private bucket on Amazon S3 or anything that speaks its API (set S3_ENDPOINT for those).
 * Keys come from the usual AWS settings, such as AWS_ACCESS_KEY_ID and AWS_SECRET_ACCESS_KEY.
 *
 * Cleanup deletes files under the prefix that this database has no record of, so never
 * let two environments share a bucket and prefix.
 */
export class S3BlobStore implements BlobStore {
  private readonly client: S3Client;

  constructor(
    private readonly bucket: string,
    private readonly prefix = process.env.S3_PREFIX || 'uploads/',
    endpoint = process.env.S3_ENDPOINT || undefined,
  ) {
    this.client = new S3Client({
      region: process.env.S3_REGION || 'us-east-1',
      endpoint,
      // Most S3-compatible servers expect the bucket in the path.
      forcePathStyle: !!endpoint,
      requestChecksumCalculation: 'WHEN_REQUIRED',
      responseChecksumValidation: 'WHEN_REQUIRED',
    });
  }

  async put(id: string, data: Buffer) {
    await this.client.send(new PutObjectCommand({ Bucket: this.bucket, Key: this.prefix + id, Body: data }));
  }

  async get(id: string) {
    const { Body } = await this.client.send(new GetObjectCommand({ Bucket: this.bucket, Key: this.prefix + id }));
    return Buffer.from(await Body!.transformToByteArray());
  }

  async delete(id: string) {
    await this.client.send(new DeleteObjectCommand({ Bucket: this.bucket, Key: this.prefix + id }));
  }

  async list() {
    const files: { id: string; modifiedAt: number }[] = [];
    let token: string | undefined;
    do {
      const page = await this.client.send(
        new ListObjectsV2Command({ Bucket: this.bucket, Prefix: this.prefix, ContinuationToken: token }),
      );
      for (const object of page.Contents ?? []) {
        const id = object.Key!.slice(this.prefix.length);
        // Anything that is not one of our ids was put there by someone else and is left alone.
        if (/^[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}$/.test(id)) {
          files.push({ id, modifiedAt: object.LastModified?.getTime() ?? Date.now() });
        }
      }
      token = page.IsTruncated ? page.NextContinuationToken : undefined;
    } while (token);
    return files;
  }
}
