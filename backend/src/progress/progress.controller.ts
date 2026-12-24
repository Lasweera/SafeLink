import { BadRequestException, Body, Controller, Delete, Get, HttpCode, NotFoundException, Param, ParseIntPipe, ParseUUIDPipe, Patch, Post, Query, UseGuards } from '@nestjs/common';
import { IsBoolean, IsIn } from 'class-validator';
import { AuthGuard, CurrentUser, Principal } from '../auth/auth.guard';
import { toLanguage } from '../common/i18n';
import { PrismaService } from '../prisma/prisma.service';
import { findGuide, GUIDES, guidesView, LESSONS, lessonsView } from './content';

export class CaseDto {
  @IsIn(GUIDES.map((g) => g.id)) guideId: string;
}
export class StepDto {
  @IsBoolean() done: boolean;
}
export class LessonDto {
  @IsIn(LESSONS.map((l) => l.id)) lessonId: string;
}

const caseFields = { id: true, guideId: true, doneSteps: true } as const;

/** The text is public: recovery help must not depend on signing in. */
@Controller()
export class ContentController {
  @Get('recovery/guides')
  guides(@Query('lang') lang?: string) {
    return guidesView(toLanguage(lang));
  }

  @Get('learning/lessons')
  lessons(@Query('lang') lang?: string) {
    return lessonsView(toLanguage(lang));
  }
}

/** Held only for people who switched progress backup on (spec 13.3). */
@Controller()
@UseGuards(AuthGuard)
export class ProgressController {
  constructor(private readonly db: PrismaService) {}

  @Get('recovery/cases')
  cases(@CurrentUser() { userId }: Principal) {
    return this.db.recoveryCase.findMany({ where: { ownerId: userId }, select: caseFields });
  }

  @Post('recovery/cases')
  @HttpCode(200)
  open(@CurrentUser() { userId }: Principal, @Body() dto: CaseDto) {
    return this.db.recoveryCase.upsert({
      where: { ownerId_guideId: { ownerId: userId, guideId: dto.guideId } },
      create: { ownerId: userId, guideId: dto.guideId },
      update: {},
      select: caseFields,
    });
  }

  @Patch('recovery/cases/:id/steps/:stepId')
  @HttpCode(204)
  async step(
    @CurrentUser() { userId }: Principal,
    @Param('id', ParseUUIDPipe) id: string,
    @Param('stepId', ParseIntPipe) step: number,
    @Body() dto: StepDto,
  ) {
    // Locked, so two quick ticks cannot overwrite each other.
    await this.db.$transaction(async (tx) => {
      await tx.$queryRaw`SELECT id FROM "RecoveryCase" WHERE id = ${id}::uuid FOR UPDATE`;
      const found = await tx.recoveryCase.findFirst({ where: { id, ownerId: userId } });
      if (!found) throw new NotFoundException();
      if (step < 0 || step >= (findGuide(found.guideId)?.steps.length ?? 0)) throw new BadRequestException('Unknown step');
      const done = new Set(found.doneSteps);
      if (dto.done) done.add(step);
      else done.delete(step);
      await tx.recoveryCase.update({ where: { id }, data: { doneSteps: [...done].sort((a, b) => a - b) } });
    });
  }

  @Delete('recovery/cases')
  @HttpCode(204)
  async clearCases(@CurrentUser() { userId }: Principal) {
    await this.db.recoveryCase.deleteMany({ where: { ownerId: userId } });
  }

  @Get('learning/progress')
  async progress(@CurrentUser() { userId }: Principal) {
    const rows = await this.db.learningProgress.findMany({ where: { userId } });
    return rows.map((r) => ({ lessonId: r.lessonId, completedAt: r.completedAt }));
  }

  @Post('learning/progress')
  @HttpCode(204)
  async complete(@CurrentUser() { userId }: Principal, @Body() dto: LessonDto) {
    await this.db.learningProgress.upsert({
      where: { userId_lessonId: { userId, lessonId: dto.lessonId } },
      create: { userId, lessonId: dto.lessonId },
      update: {},
    });
  }

  @Delete('learning/progress')
  @HttpCode(204)
  async clearProgress(@CurrentUser() { userId }: Principal) {
    await this.db.learningProgress.deleteMany({ where: { userId } });
  }
}
