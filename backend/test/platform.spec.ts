import { createServer, AddressInfo } from 'net';
import { tidyAddress } from '../src/auth/address';
import { codeFrames } from '../src/crash/crash.controller';
import { clamScanner } from '../src/uploads/scanner';

describe('sign-in addresses', () => {
  it.each([
    ['077 123-4567', '+94771234567'],
    ['+94771234567', '+94771234567'],
    [' Person@Example.TEST ', 'person@example.test'],
  ])('tidies %s', (typed, stored) => expect(tidyAddress(typed)).toBe(stored));
});

describe('crash report frames', () => {
  it('keeps code locations and drops anything else', () => {
    const frame = '#0      _SignInState._submit (package:safelink/features/auth/sign_in.dart:66:9)';
    expect(codeFrames([frame, 'my password is hunter2', '#1 secret (https://evil.example/)'])).toEqual([frame]);
  });
});

describe('upload scanner', () => {
  const scanWith = async (reply: string) => {
    const server = createServer((socket) => socket.once('data', () => socket.end(reply)));
    await new Promise<void>((done) => server.listen(0, '127.0.0.1', done));
    try {
      return await clamScanner('127.0.0.1', (server.address() as AddressInfo).port)(Buffer.from('x'));
    } finally {
      server.close();
    }
  };

  it('accepts a clean file', async () => expect(await scanWith('stream: OK\0')).toBe(true));
  it('rejects an infected file', async () => expect(await scanWith('stream: Test FOUND\0')).toBe(false));
  it('fails closed without a verdict', async () => expect(scanWith('ERROR\0')).rejects.toThrow());
});
