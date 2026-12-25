import { BadRequestException, ConflictException, ForbiddenException, Injectable, UnauthorizedException } from '@nestjs/common';
import { JwtService } from '@nestjs/jwt';
import * as argon2 from 'argon2';
import { createHash, randomBytes, randomInt } from 'crypto';
import { PrismaService } from '../prisma/prisma.service';
import { LoginDto, RegisterDto, ResetDto, VerifyDto } from './auth.dto';
import { canSendTo, CodeSender } from './code-sender';
import { base32, matchingStep, open, seal } from './totp';

const CODE_TTL_MS = 10 * 60_000;
const REFRESH_TTL_MS = 30 * 24 * 60 * 60_000;
const MAX_CODE_ATTEMPTS = 5;

const sha256 = (value: string) => createHash('sha256').update(value).digest('hex');
const MAX_LOGIN_FAILURES = 8;
const LOCK_MS = 15 * 60_000;
const BACKUP_CODES = 8;

/** Backup codes are typed by hand, so spaces, dashes and case do not matter. */
const tidy = (code: string) => code.replace(/[\s-]/g, '').toUpperCase();

@Injectable()
export class AuthService {
  // Compared against when the account does not exist, so timing does not reveal it.
  private readonly dummyHash = argon2.hash(randomBytes(32));

  constructor(
    private readonly db: PrismaService,
    private readonly jwt: JwtService,
    private readonly sender: CodeSender,
  ) {}

  /** Answers the same way whether or not the address is already registered. */
  async register(dto: RegisterDto): Promise<void> {
    const email = dto.email.toLowerCase();
    if (!canSendTo(email)) throw new BadRequestException('Accounts cannot be created with this kind of address yet');
    const passwordHash = await argon2.hash(dto.password, { type: argon2.argon2id });
    const existing = await this.db.user.findUnique({ where: { email }, include: { verification: true } });
    if (existing?.verifiedAt) return;
    // Do not let a second registration replace a pending one that is still valid.
    if (existing?.verification && existing.verification.expiresAt > new Date()) return;

    const code = randomInt(0, 1_000_000).toString().padStart(6, '0');
    const verification = { codeHash: sha256(code), attempts: 0, expiresAt: new Date(Date.now() + CODE_TTL_MS) };
    await this.db.user.upsert({
      where: { email },
      create: { email, passwordHash, language: dto.language ?? 'en', verification: { create: verification } },
      update: { passwordHash, verification: { upsert: { create: verification, update: verification } } },
    });
    await this.sender.send(email, code);
  }

  async verify(dto: VerifyDto): Promise<void> {
    const invalid = new BadRequestException('Invalid or expired code');
    const user = await this.db.user.findUnique({
      where: { email: dto.email.toLowerCase() },
      include: { verification: true },
    });
    if (!user?.verification) throw invalid;

    // Count the attempt first so parallel guesses cannot exceed the limit.
    const counted = await this.db.verificationCode.updateMany({
      where: { userId: user.id, attempts: { lt: MAX_CODE_ATTEMPTS }, expiresAt: { gt: new Date() } },
      data: { attempts: { increment: 1 } },
    });
    // The password must match too, so a code never activates someone else's password.
    if (
      counted.count !== 1 ||
      user.verification.codeHash !== sha256(dto.code) ||
      !(await argon2.verify(user.passwordHash, dto.password))
    ) {
      throw invalid;
    }
    await this.db.$transaction([
      this.db.user.update({ where: { id: user.id }, data: { verifiedAt: new Date() } }),
      this.db.verificationCode.delete({ where: { userId: user.id } }),
    ]);
  }

  async login(dto: LoginDto) {
    const user = await this.db.user.findUnique({
      where: { email: dto.email.toLowerCase() },
      include: { twoStep: true },
    });
    const ok = await argon2.verify(user?.passwordHash ?? (await this.dummyHash), dto.password);
    // The same answer for a wrong password, an unknown address and a locked account.
    const denied = new UnauthorizedException('Invalid email or password');
    if (user?.lockedUntil && user.lockedUntil > new Date()) throw denied;
    if (!user || !ok || !user.verifiedAt) {
      if (user && !ok) await this.countFailure(user.id);
      throw denied;
    }
    if (user.twoStep?.enabledAt) {
      // Only someone with the right password learns this. The failure count stays until the code is right.
      if (!dto.code) return { twoStepRequired: true as const };
      if (!(await this.useCode(user.id, dto.code))) {
        await this.countFailure(user.id);
        throw new UnauthorizedException('Invalid code');
      }
    }
    if (user.failedLogins) await this.db.user.update({ where: { id: user.id }, data: { failedLogins: 0, lockedUntil: null } });

    const session = await this.db.session.create({
      data: { userId: user.id, deviceName: dto.deviceName ?? 'Unknown device' },
    });
    await this.event(user.id, 'signed_in');
    return this.issue(user.id, session.id);
  }

  async twoStepStatus(userId: string) {
    const two = await this.db.twoStep.findUnique({ where: { userId } });
    const enabled = !!two?.enabledAt;
    return { enabled, backupCodesLeft: enabled ? two.backupHashes.length : 0 };
  }

  /** Makes a new secret. Nothing changes at sign-in until a code from it is confirmed. */
  async twoStepSetup(userId: string, password: string) {
    const user = await this.db.user.findUniqueOrThrow({ where: { id: userId }, include: { twoStep: true } });
    if (user.twoStep?.enabledAt) throw new ConflictException('Two-step sign-in is already on');
    if (!(await argon2.verify(user.passwordHash, password))) {
      await this.countFailure(userId);
      throw new ForbiddenException('Wrong password');
    }
    const secret = base32(randomBytes(20));
    const data = { secret: seal(secret), lastStep: 0, backupHashes: [] };
    await this.db.twoStep.upsert({ where: { userId }, create: { userId, ...data }, update: data });
    const label = encodeURIComponent(`SafeLink:${user.email}`);
    return { secret, uri: `otpauth://totp/${label}?secret=${secret}&issuer=SafeLink` };
  }

  /** Switches it on, signs other devices out and returns the backup codes, shown this once. */
  async twoStepEnable(userId: string, sessionId: string, code: string) {
    const two = await this.db.twoStep.findUnique({ where: { userId } });
    const step = two && !two.enabledAt ? matchingStep(open(two.secret), tidy(code)) : null;
    if (step === null) throw new BadRequestException('Invalid code');
    const backupCodes = Array.from({ length: BACKUP_CODES }, () => base32(randomBytes(7)).slice(0, 10));
    await this.db.twoStep.update({
      where: { userId },
      data: { enabledAt: new Date(), lastStep: step, backupHashes: backupCodes.map(sha256) },
    });
    await this.revokeOthers(userId, sessionId);
    await this.event(userId, 'two_step_on');
    return { backupCodes };
  }

  async twoStepDisable(userId: string, password: string, code: string) {
    const user = await this.db.user.findUniqueOrThrow({ where: { id: userId } });
    const denied = new ForbiddenException('Wrong password or code');
    if (user.lockedUntil && user.lockedUntil > new Date()) throw denied;
    if (!(await argon2.verify(user.passwordHash, password)) || !(await this.useCode(userId, code))) {
      await this.countFailure(userId);
      throw denied;
    }
    await this.db.twoStep.delete({ where: { userId } });
    await this.event(userId, 'two_step_off');
  }

  /** Accepts each authenticator code and each backup code once, even if sent twice at once. */
  private async useCode(userId: string, code: string): Promise<boolean> {
    const two = await this.db.twoStep.findUnique({ where: { userId } });
    if (!two?.enabledAt) return false;
    const typed = tidy(code);
    if (/^\d{6}$/.test(typed)) {
      const step = matchingStep(open(two.secret), typed);
      if (step === null) return false;
      const used = await this.db.twoStep.updateMany({ where: { userId, lastStep: { lt: step } }, data: { lastStep: step } });
      return used.count === 1;
    }
    const hash = sha256(typed);
    const removed = await this.db.$executeRaw`
      UPDATE "TwoStep" SET "backupHashes" = array_remove("backupHashes", ${hash})
      WHERE "userId" = ${userId}::uuid AND ${hash} = ANY("backupHashes")`;
    return removed === 1;
  }

  private async countFailure(userId: string) {
    const { failedLogins } = await this.db.user.update({
      where: { id: userId },
      data: { failedLogins: { increment: 1 } },
      select: { failedLogins: true },
    });
    if (failedLogins < MAX_LOGIN_FAILURES) return;
    await this.db.user.update({ where: { id: userId }, data: { failedLogins: 0, lockedUntil: new Date(Date.now() + LOCK_MS) } });
    await this.event(userId, 'sign_in_locked');
  }

  async refresh(refreshToken: string) {
    const invalid = new UnauthorizedException('Invalid refresh token');
    const token = await this.db.refreshToken.findUnique({
      where: { tokenHash: sha256(refreshToken) },
      include: { session: true },
    });
    if (!token || token.session.revokedAt || token.expiresAt <= new Date()) throw invalid;

    // Atomic claim: of two uses of the same token, only one can win.
    const claimed = await this.db.refreshToken.updateMany({
      where: { id: token.id, usedAt: null },
      data: { usedAt: new Date() },
    });
    if (claimed.count !== 1) {
      await this.revoke(token.session.userId, token.sessionId);
      await this.event(token.session.userId, 'refresh_token_reuse');
      throw invalid;
    }
    await this.db.session.update({ where: { id: token.sessionId }, data: { lastUsedAt: new Date() } });
    return this.issue(token.session.userId, token.sessionId);
  }

  /** Answers the same way for unknown addresses. A valid pending code is not replaced. */
  async forgot(address: string): Promise<void> {
    const user = await this.db.user.findUnique({
      where: { email: address.toLowerCase() },
      include: { passwordReset: true },
    });
    if (!user?.verifiedAt) return;
    if (user.passwordReset && user.passwordReset.expiresAt > new Date()) return;
    const code = randomInt(0, 1_000_000).toString().padStart(6, '0');
    const data = { codeHash: sha256(code), attempts: 0, expiresAt: new Date(Date.now() + CODE_TTL_MS) };
    await this.db.passwordReset.upsert({ where: { userId: user.id }, create: { userId: user.id, ...data }, update: data });
    await this.sender.send(user.email, code, 'reset');
  }

  /** Sets a new password and signs every device out. */
  async reset(dto: ResetDto): Promise<void> {
    const invalid = new BadRequestException('Invalid or expired code');
    const user = await this.db.user.findUnique({
      where: { email: dto.email.toLowerCase() },
      include: { passwordReset: true },
    });
    if (!user?.passwordReset) throw invalid;
    const counted = await this.db.passwordReset.updateMany({
      where: { userId: user.id, attempts: { lt: MAX_CODE_ATTEMPTS }, expiresAt: { gt: new Date() } },
      data: { attempts: { increment: 1 } },
    });
    if (counted.count !== 1 || user.passwordReset.codeHash !== sha256(dto.code)) throw invalid;
    const passwordHash = await argon2.hash(dto.password, { type: argon2.argon2id });
    await this.db.$transaction([
      this.db.user.update({ where: { id: user.id }, data: { passwordHash, failedLogins: 0, lockedUntil: null } }),
      this.db.passwordReset.delete({ where: { userId: user.id } }),
      this.db.session.updateMany({ where: { userId: user.id, revokedAt: null }, data: { revokedAt: new Date() } }),
    ]);
    await this.event(user.id, 'password_reset');
  }

  async checkPassword(userId: string, password: string): Promise<boolean> {
    const user = await this.db.user.findUnique({ where: { id: userId } });
    return !!user && argon2.verify(user.passwordHash, password);
  }

  async revokeOthers(userId: string, keepSessionId: string) {
    await this.db.session.updateMany({
      where: { userId, revokedAt: null, id: { not: keepSessionId } },
      data: { revokedAt: new Date() },
    });
    await this.event(userId, 'signed_out_other_devices');
  }

  private event(userId: string, type: string) {
    return this.db.sessionEvent.create({ data: { userId, type } });
  }

  /** Revokes one session of this user. Returns false if it is not theirs. */
  async revoke(userId: string, sessionId: string): Promise<boolean> {
    const result = await this.db.session.updateMany({
      where: { id: sessionId, userId, revokedAt: null },
      data: { revokedAt: new Date() },
    });
    return result.count === 1;
  }

  private async issue(userId: string, sessionId: string) {
    const refreshToken = randomBytes(48).toString('base64url');
    await this.db.refreshToken.create({
      data: { sessionId, tokenHash: sha256(refreshToken), expiresAt: new Date(Date.now() + REFRESH_TTL_MS) },
    });
    const accessToken = await this.jwt.signAsync({ sub: userId, sid: sessionId });
    return { accessToken, refreshToken };
  }
}
