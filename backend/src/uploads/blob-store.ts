import { mkdir, readdir, readFile, rm, stat, writeFile } from 'fs/promises';
import { join, resolve } from 'path';

/** Where uploaded bytes live. Implement this to move them to object storage. */
export interface BlobStore {
  put(id: string, data: Buffer): Promise<void>;
  get(id: string): Promise<Buffer>;
  delete(id: string): Promise<void>;
  list(): Promise<{ id: string; modifiedAt: number }[]>;
}

export class LocalBlobStore implements BlobStore {
  constructor(private readonly folder = resolve(process.env.UPLOAD_DIR ?? 'uploads')) {}

  async put(id: string, data: Buffer) {
    await mkdir(this.folder, { recursive: true });
    await writeFile(join(this.folder, id), data);
  }

  get(id: string) {
    return readFile(join(this.folder, id));
  }

  delete(id: string) {
    return rm(join(this.folder, id), { force: true });
  }

  async list() {
    const names = await readdir(this.folder).catch(() => [] as string[]);
    return Promise.all(names.map(async (id) => ({ id, modifiedAt: (await stat(join(this.folder, id))).mtimeMs })));
  }
}
