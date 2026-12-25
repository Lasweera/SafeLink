import { Body, Controller, Get, HttpCode, Post, UseGuards } from '@nestjs/common';
import { Throttle } from '@nestjs/throttler';
import { ArrayMaxSize, IsArray, IsIn, IsString, Matches } from 'class-validator';
import { AuthGuard } from '../auth/auth.guard';
import { RoleGuard } from '../common/roles';
import { PrismaService } from '../prisma/prisma.service';

export class CrashDto {
  @Matches(/^[A-Za-z_][A-Za-z0-9_<>]{0,80}$/) error: string;
  @IsArray() @ArrayMaxSize(60) @IsString({ each: true }) frames: string[];
  @Matches(/^[0-9A-Za-z.+-]{1,30}$/) appVersion: string;
  @IsIn(['android', 'ios', 'other']) platform: string;
}

/** A code location and nothing else, so that no typed or shared text can ride along. */
const FRAME = /^#\d+\s+[\w.<> ]{1,200}\((?:package|dart):[\w./-]{1,200}(?::\d+){0,2}\)$/;

export const codeFrames = (lines: string[]) => lines.map((l) => l.trim()).filter((l) => FRAME.test(l)).slice(0, 30);

/** Crash reports from phones that opted in. They are not linked to an account. */
@Controller()
export class CrashController {
  constructor(private readonly db: PrismaService) {}

  @Post('crash-reports')
  @HttpCode(204)
  @Throttle({ default: { limit: 5, ttl: 60_000 } })
  async report(@Body() dto: CrashDto) {
    await this.db.crashReport.create({
      data: { error: dto.error, stack: codeFrames(dto.frames).join('\n'), appVersion: dto.appVersion, platform: dto.platform },
    });
  }

  @Get('admin/crash-reports')
  @UseGuards(AuthGuard, RoleGuard('admin'))
  list() {
    return this.db.crashReport.findMany({ orderBy: { createdAt: 'desc' }, take: 100 });
  }
}
