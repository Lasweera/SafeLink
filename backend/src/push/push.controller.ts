import { Body, Controller, Delete, HttpCode, Put, UseGuards } from '@nestjs/common';
import { IsIn, IsInt, IsOptional, IsString, Length, Max, Min } from 'class-validator';
import { AuthGuard, CurrentUser, Principal } from '../auth/auth.guard';
import { PrismaService } from '../prisma/prisma.service';

export class PushDeviceDto {
  @IsString() @Length(10, 4096) token: string;
  @IsIn(['en', 'si', 'ta']) language: string;
  @IsOptional() @IsInt() @Min(0) @Max(1439) quietFrom?: number;
  @IsOptional() @IsInt() @Min(0) @Max(1439) quietTo?: number;
  @IsInt() @Min(-840) @Max(840) utcOffset: number;
}

@Controller('push/device')
@UseGuards(AuthGuard)
export class PushController {
  constructor(private readonly db: PrismaService) {}

  @Put()
  @HttpCode(204)
  async register(@CurrentUser() { sessionId }: Principal, @Body() dto: PushDeviceDto) {
    const data = {
      token: dto.token,
      language: dto.language,
      quietFrom: dto.quietFrom ?? null,
      quietTo: dto.quietTo ?? null,
      utcOffset: dto.utcOffset,
    };
    await this.db.$transaction([
      // A phone belongs to whoever signed in on it last.
      this.db.pushDevice.deleteMany({ where: { token: dto.token, NOT: { sessionId } } }),
      this.db.pushDevice.upsert({ where: { sessionId }, create: { sessionId, ...data }, update: data }),
    ]);
  }

  @Delete()
  @HttpCode(204)
  async remove(@CurrentUser() { sessionId }: Principal) {
    await this.db.pushDevice.deleteMany({ where: { sessionId } });
  }
}
