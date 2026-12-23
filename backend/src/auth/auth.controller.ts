import { Body, Controller, HttpCode, Post, UseGuards } from '@nestjs/common';
import { Throttle } from '@nestjs/throttler';
import { ForgotDto, LoginDto, RefreshDto, RegisterDto, ResetDto, VerifyDto } from './auth.dto';
import { AuthGuard, CurrentUser, Principal } from './auth.guard';
import { AuthService } from './auth.service';

@Controller('auth')
@Throttle({ default: { limit: 10, ttl: 60_000 } })
export class AuthController {
  constructor(private readonly auth: AuthService) {}

  @Post('register')
  @HttpCode(202)
  async register(@Body() dto: RegisterDto) {
    await this.auth.register(dto);
    return { message: 'If this address can be registered, a verification code has been sent.' };
  }

  @Post('verify')
  @HttpCode(204)
  verify(@Body() dto: VerifyDto) {
    return this.auth.verify(dto);
  }

  @Post('password/forgot')
  @HttpCode(202)
  async forgot(@Body() dto: ForgotDto) {
    await this.auth.forgot(dto.email);
    return { message: 'If this address has an account, a code has been sent.' };
  }

  @Post('password/reset')
  @HttpCode(204)
  reset(@Body() dto: ResetDto) {
    return this.auth.reset(dto);
  }

  @Post('login')
  @HttpCode(200)
  login(@Body() dto: LoginDto) {
    return this.auth.login(dto);
  }

  @Post('refresh')
  @HttpCode(200)
  refresh(@Body() dto: RefreshDto) {
    return this.auth.refresh(dto.refreshToken);
  }

  @Post('logout')
  @HttpCode(204)
  @UseGuards(AuthGuard)
  async logout(@CurrentUser() user: Principal) {
    await this.auth.revoke(user.userId, user.sessionId);
  }
}
