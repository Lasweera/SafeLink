import { connect } from 'net';

/** Returns false for a file the scanner rejects. Throws when it cannot say. */
export type Scanner = (data: Buffer) => Promise<boolean>;

/** ClamAV's daemon over TCP (INSTREAM). */
export const clamScanner =
  (host: string, port: number, timeoutMs = 15_000): Scanner =>
  (data) =>
    new Promise((done, fail) => {
      const socket = connect(port, host);
      let reply = '';
      socket.setTimeout(timeoutMs, () => socket.destroy(new Error('Scanner timed out')));
      socket.on('error', fail);
      socket.on('data', (chunk) => (reply += chunk.toString()));
      socket.on('close', () => {
        if (/\bOK\b/.test(reply)) done(true);
        else if (/\bFOUND\b/.test(reply)) done(false);
        else fail(new Error('Scanner gave no verdict'));
      });
      socket.on('connect', () => {
        const size = Buffer.alloc(4);
        size.writeUInt32BE(data.length);
        socket.write('zINSTREAM\0');
        socket.write(size);
        socket.write(data);
        socket.write(Buffer.alloc(4));
      });
    });

/** Without CLAMAV_HOST nothing is scanned; uploads are still checked and re-encoded as pictures. */
export function configuredScanner(): Scanner {
  const host = process.env.CLAMAV_HOST;
  return host ? clamScanner(host, Number(process.env.CLAMAV_PORT ?? 3310)) : async () => true;
}
