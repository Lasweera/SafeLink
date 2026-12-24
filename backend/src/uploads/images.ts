/** Checks the real content of an upload and drops metadata such as location. */
const MAX_SIDE = 8000;

export interface Image {
  data: Buffer;
  width: number;
  height: number;
}

export function cleanImage(mime: string, data: Buffer): Image | null {
  const image = mime === 'image/png' ? png(data) : mime === 'image/jpeg' ? jpeg(data) : null;
  if (!image || !image.width || !image.height || image.width > MAX_SIDE || image.height > MAX_SIDE) return null;
  return image;
}

function png(data: Buffer): Image | null {
  if (data.length < 45 || data.toString('hex', 0, 8) !== '89504e470d0a1a0a') return null;
  const parts = [data.subarray(0, 8)];
  let width = 0;
  let height = 0;
  for (let at = 8; at + 12 <= data.length; ) {
    const end = at + 12 + data.readUInt32BE(at);
    if (end > data.length) return null;
    const type = data.toString('latin1', at + 4, at + 8);
    if (type === 'IHDR') {
      width = data.readUInt32BE(at + 8);
      height = data.readUInt32BE(at + 12);
    }
    // Only what is needed to draw the picture is kept.
    if (['IHDR', 'PLTE', 'tRNS', 'IDAT', 'IEND', 'sRGB', 'gAMA'].includes(type)) parts.push(data.subarray(at, end));
    if (type === 'IEND') return { data: Buffer.concat(parts), width, height };
    at = end;
  }
  return null;
}

function jpeg(data: Buffer): Image | null {
  if (data.length < 4 || data.readUInt16BE(0) !== 0xffd8) return null;
  const parts = [data.subarray(0, 2)];
  let width = 0;
  let height = 0;
  for (let at = 2; at + 4 <= data.length; ) {
    if (data[at] !== 0xff) return null;
    const marker = data[at + 1];
    const end = at + 2 + data.readUInt16BE(at + 2);
    if (end > data.length) return null;
    if (marker >= 0xc0 && marker <= 0xcf && ![0xc4, 0xc8, 0xcc].includes(marker)) {
      height = data.readUInt16BE(at + 5);
      width = data.readUInt16BE(at + 7);
    }
    // Picture data follows the scan header; anything appended after its end is cut.
    if (marker === 0xda) {
      const last = data.lastIndexOf(Buffer.from([0xff, 0xd9]));
      if (last < end) return null;
      parts.push(data.subarray(at, last + 2));
      return { data: Buffer.concat(parts), width, height };
    }
    // APP1-APP15 and comments carry EXIF, location and thumbnails.
    if (!(marker >= 0xe1 && marker <= 0xef) && marker !== 0xfe) parts.push(data.subarray(at, end));
    at = end;
  }
  return null;
}
