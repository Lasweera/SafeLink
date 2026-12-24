import { Body, Controller, Get, HttpCode, Post, UseGuards } from '@nestjs/common';
import { Throttle } from '@nestjs/throttler';
import { IsString, Length } from 'class-validator';
import { AuthGuard, CurrentUser, Principal } from './auth.guard';
import { AuthService } from './auth.service';

export class PasswordDto {
  @IsString() @Length(1, 128) password: string;
}
export class CodeDto {
  @IsString() @Length(6, 20) code: string;
}
export class DisableDto extends PasswordDto {
  @IsString() @Length(6, 20) code: string;
}

@Controller('security/two-step')
@UseGuards(AuthGuard)
@Throttle({ default: { limit: 10, ttl: 60_000 } })
export class TwoStepController {
  constructor(private readonly auth: AuthService) {}

  @Get()
  status(@CurrentUser() { userId }: Principal) {
    return this.auth.twoStepStatus(userId);
  }

  @Post('setup')
  @HttpCode(200)
  setup(@CurrentUser() { userId }: Principal, @Body() dto: PasswordDto) {
    return this.auth.twoStepSetup(userId, dto.password);
  }

  @Post('enable')
  @HttpCode(200)
  enable(@CurrentUser() user: Principal, @Body() dto: CodeDto) {
    return this.auth.twoStepEnable(user.userId, user.sessionId, dto.code);
  }

  @Post('disable')
  @HttpCode(204)
  disable(@CurrentUser() { userId }: Principal, @Body() dto: DisableDto) {
    return this.auth.twoStepDisable(userId, dto.password, dto.code);
  }
}
