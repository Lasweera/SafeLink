import { IsIn, IsOptional, IsString, Length, Matches } from 'class-validator';
import { IsAddress } from './address';
import { LANGUAGES, Language } from '../common/i18n';

export class RegisterDto {
  @IsAddress() email: string;
  @IsString() @Length(10, 128) password: string;
  @IsOptional() @IsIn(LANGUAGES) language?: Language;
}
export class VerifyDto {
  @IsAddress() email: string;
  @IsString() @Length(10, 128) password: string;
  @Matches(/^\d{6}$/) code: string;
}
export class LoginDto {
  @IsAddress() email: string;
  @IsString() @Length(1, 128) password: string;
  @IsOptional() @IsString() @Length(1, 80) deviceName?: string;
  /** An authenticator or backup code, for accounts with two-step sign-in. */
  @IsOptional() @IsString() @Length(6, 20) code?: string;
}
export class RefreshDto {
  @IsString() @Length(20, 200) refreshToken: string;
}
export class ForgotDto {
  @IsAddress() email: string;
}
export class ResetDto {
  @IsAddress() email: string;
  @Matches(/^\d{6}$/) code: string;
  @IsString() @Length(10, 128) password: string;
}
