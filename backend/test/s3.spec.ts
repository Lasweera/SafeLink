import { randomUUID } from 'crypto';
import { createServer, Server } from 'http';
import type { AddressInfo } from 'net';
import { S3BlobStore } from '../src/uploads/s3-blob-store';

/** A stand-in that speaks just enough of the S3 API. */
describe('S3 upload storage', () => {
  const objects = new Map<string, Buffer>();
  const signed: boolean[] = [];
  let server: Server;
  let store: S3BlobStore;

  beforeAll(async () => {
    process.env.AWS_ACCESS_KEY_ID = 'test';
    process.env.AWS_SECRET_ACCESS_KEY = 'test';
    server = createServer((req, res) => {
      const url = new URL(req.url!, 'http://localhost');
      const key = decodeURIComponent(url.pathname.replace(/^\/bucket\/?/, ''));
      signed.push(!!req.headers.authorization?.startsWith('AWS4-HMAC-SHA256'));
      const body: Buffer[] = [];
      req.on('data', (c: Buffer) => body.push(c));
      req.on('end', () => {
        if (req.method === 'PUT') objects.set(key, Buffer.concat(body));
        else if (req.method === 'DELETE') objects.delete(key);
        else if (url.searchParams.get('list-type') === '2') {
          // One key a page, to exercise paging.
          const keys = [...objects.keys()].filter((k) => k.startsWith(url.searchParams.get('prefix')!)).sort();
          const at = Number(url.searchParams.get('continuation-token') ?? 0);
          const more = at + 1 < keys.length;
          res.setHeader('Content-Type', 'application/xml');
          return res.end(
            `<ListBucketResult><IsTruncated>${more}</IsTruncated>` +
              (more ? `<NextContinuationToken>${at + 1}</NextContinuationToken>` : '') +
              (keys[at] ? `<Contents><Key>${keys[at]}</Key><LastModified>2026-01-01T00:00:00Z</LastModified></Contents>` : '') +
              '</ListBucketResult>',
          );
        } else return res.end(objects.get(key));
        res.statusCode = req.method === 'DELETE' ? 204 : 200;
        res.end();
      });
    });
    await new Promise<void>((done) => server.listen(0, '127.0.0.1', done));
    store = new S3BlobStore('bucket', 'uploads/', `http://127.0.0.1:${(server.address() as AddressInfo).port}`);
  });

  afterAll(() => void server.close());

  it('stores, reads, lists and deletes only its own files', async () => {
    const first = randomUUID();
    const second = randomUUID();
    objects.set('uploads/readme.txt', Buffer.from('not ours'));
    await store.put(first, Buffer.from('one'));
    await store.put(second, Buffer.from('two'));
    expect((await store.get(first)).toString()).toBe('one');
    expect((await store.list()).map((f) => f.id).sort()).toEqual([first, second].sort());
    await store.delete(first);
    expect([...objects.keys()].sort()).toEqual([`uploads/${second}`, 'uploads/readme.txt'].sort());
    expect(signed.every(Boolean)).toBe(true);
  });
});
