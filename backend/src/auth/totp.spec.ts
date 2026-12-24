import { base32, matchingStep, open, seal, totp } from './totp';

describe('two-step codes', () => {
  // The SHA-1 test key from RFC 6238, with its published codes cut to six digits.
  const secret = base32(Buffer.from('12345678901234567890'));

  it('matches the published vectors', () => {
    expect(totp(secret, Math.floor(59 / 30))).toBe('287082');
    expect(totp(secret, Math.floor(1111111109 / 30))).toBe('081804');
    expect(totp(secret, Math.floor(2000000000 / 30))).toBe('279037');
  });

  it('allows one step of clock difference and no more', () => {
    const now = 1111111109_000;
    const code = totp(secret, Math.floor(now / 30_000));
    expect(matchingStep(secret, code, now + 30_000)).toBe(Math.floor(now / 30_000));
    expect(matchingStep(secret, code, now + 90_000)).toBeNull();
  });

  it('keeps the stored secret unreadable without the key', () => {
    process.env.JWT_SECRET ??= 'x'.repeat(32);
    const sealed = seal(secret);
    expect(sealed).not.toContain(secret);
    expect(open(sealed)).toBe(secret);
  });
});
