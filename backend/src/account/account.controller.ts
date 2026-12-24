import { Body, Controller, ForbiddenException, Get, HttpCode, Patch, Post, UseGuards } from '@nestjs/common';
import { Throttle } from '@nestjs/throttler';
import { ArrayUnique, IsArray, IsBoolean, IsIn, IsOptional, IsString, Length } from 'class-validator';
import { AuthGuard, CurrentUser, Principal } from '../auth/auth.guard';
import { AuthService } from '../auth/auth.service';
import { Language, LANGUAGES } from '../common/i18n';
import { PrismaService } from '../prisma/prisma.service';

export class UpdateMeDto {
  @IsOptional() @IsIn(LANGUAGES) language?: Language;
  @IsOptional() @IsBoolean() historyEnabled?: boolean;
  @IsOptional() @IsArray() @ArrayUnique() @IsIn(['review_waiting', 'review_answered', 'high_risk_alert'], { each: true })
  mutedNotifications?: string[];
  @IsOptional() @IsString() @Length(1, 40) displayName?: string;
}
export class DeleteAccountDto {
  @IsString() @Length(1, 128) password: string;
}

const profile = { email: true, language: true, displayName: true, historyEnabled: true, mutedNotifications: true, role: true } as const;

@Controller()
@UseGuards(AuthGuard)
export class AccountController {
  constructor(private readonly db: PrismaService, private readonly auth: AuthService) {}

  @Get('users/me')
  me(@CurrentUser() user: Principal) {
    return this.db.user.findUniqueOrThrow({ where: { id: user.userId }, select: profile });
  }

  @Patch('users/me')
  async update(@CurrentUser() user: Principal, @Body() dto: UpdateMeDto) {
    if (dto.historyEnabled !== undefined) {
      await this.db.auditEvent.create({ data: { actorId: user.userId, type: 'consent.history_changed', subjectId: user.userId } });
    }
    return this.db.user.update({ where: { id: user.userId }, data: { ...dto }, select: profile });
  }

  @Get('security/events')
  events(@CurrentUser() user: Principal) {
    return this.db.sessionEvent.findMany({
      where: { userId: user.userId },
      orderBy: { createdAt: 'desc' },
      select: { type: true, createdAt: true },
      take: 30,
    });
  }

  @Post('security/sign-out-others')
  @HttpCode(204)
  signOutOthers(@CurrentUser() user: Principal) {
    return this.auth.revokeOthers(user.userId, user.sessionId);
  }
}

@Controller('privacy')
@UseGuards(AuthGuard)
@Throttle({ default: { limit: 5, ttl: 60_000 } })
export class PrivacyController {
  constructor(private readonly db: PrismaService, private readonly auth: AuthService) {}

  /** Everything held about this user, without secrets or other people's data. */
  @Post('export')
  @HttpCode(200)
  async export(@CurrentUser() { userId }: Principal) {
    const [account, devices, securityEvents, assessments, messageChecks, circles, shares, advice, reports, recoveryCases, lessons, support, alerts, attachments, phones, twoStep] = await Promise.all([
      this.db.user.findUniqueOrThrow({ where: { id: userId }, select: { ...profile, createdAt: true } }),
      this.db.session.findMany({ where: { userId }, select: { deviceName: true, createdAt: true, lastUsedAt: true, revokedAt: true } }),
      this.db.sessionEvent.findMany({ where: { userId }, select: { type: true, createdAt: true } }),
      this.db.assessment.findMany({
        where: { ownerId: userId },
        select: { action: true, band: true, result: true, createdAt: true, answers: { select: { questionId: true, optionId: true } } },
      }),
      this.db.threatAnalysis.findMany({ where: { ownerId: userId }, select: { kind: true, band: true, findings: true, feedback: true, createdAt: true } }),
      this.db.circleMembership.findMany({ where: { userId }, select: { role: true, joinedAt: true, circle: { select: { name: true } } } }),
      this.db.sharedReview.findMany({ where: { ownerId: userId }, select: { scope: true, content: true, createdAt: true, expiresAt: true, revokedAt: true } }),
      this.db.reviewResponse.findMany({ where: { authorId: userId }, select: { verdict: true, message: true, createdAt: true } }),
      this.db.threatReport.findMany({ where: { reporterId: userId }, select: { hostname: true, category: true, note: true, status: true, createdAt: true } }),
      this.db.recoveryCase.findMany({ where: { ownerId: userId }, select: { guideId: true, doneSteps: true, updatedAt: true } }),
      this.db.learningProgress.findMany({ where: { userId }, select: { lessonId: true, completedAt: true } }),
      this.db.supportRequest.findMany({ where: { ownerId: userId }, select: { topic: true, message: true, reply: true, createdAt: true } }),
      this.db.circleAlert.findMany({ where: { ownerId: userId }, select: { circleId: true, recipientId: true } }),
      this.db.attachment.findMany({ where: { ownerId: userId }, select: { mime: true, size: true, createdAt: true } }),
      this.db.pushDevice.findMany({ where: { session: { userId } }, select: { language: true, quietFrom: true, quietTo: true, updatedAt: true } }),
      this.db.twoStep.findUnique({ where: { userId }, select: { enabledAt: true } }),
    ]);
    return { exportedAt: new Date(), account, devices, securityEvents, assessments, messageChecks, circles, shares, advice, reports, recoveryCases, lessons, support, alerts, attachments, phones, twoStep };
  }

  /** Deletes the account at once. Circles this user organizes are deleted with it. */
  @Post('deletion')
  @HttpCode(204)
  async remove(@CurrentUser() { userId }: Principal, @Body() dto: DeleteAccountDto) {
    if (!(await this.auth.checkPassword(userId, dto.password))) throw new ForbiddenException('Wrong password');
    await this.db.$transaction([
      this.db.trustedCircle.deleteMany({ where: { members: { some: { userId, role: 'organizer' } } } }),
      this.db.user.delete({ where: { id: userId } }),
      this.db.auditEvent.create({ data: { actorId: userId, type: 'account.deleted', subjectId: userId } }),
    ]);
  }
}
