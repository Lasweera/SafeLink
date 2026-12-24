import { Body, Controller, Get, HttpCode, NotFoundException, Param, ParseUUIDPipe, Post, UseGuards } from '@nestjs/common';
import { Throttle } from '@nestjs/throttler';
import { IsIn, IsString, Length } from 'class-validator';
import { AuthGuard, CurrentUser, Principal } from '../auth/auth.guard';
import { Notifier } from '../push/notifier';
import { RoleGuard } from '../common/roles';
import { PrismaService } from '../prisma/prisma.service';

export class SupportDto {
  @IsIn(['account', 'privacy', 'safety', 'problem', 'other']) topic: string;
  @IsString() @Length(5, 1000) message: string;
}
export class ReplyDto {
  @IsString() @Length(1, 1000) reply: string;
}

const hideNumbers = (text: string) => text.replace(/\d(?:[ -]?\d){3,}/g, '••••');

@Controller('support')
@UseGuards(AuthGuard)
export class SupportController {
  constructor(private readonly db: PrismaService) {}

  @Post()
  @Throttle({ default: { limit: 5, ttl: 60_000 } })
  async create(@CurrentUser() user: Principal, @Body() dto: SupportDto) {
    const { id } = await this.db.supportRequest.create({
      data: { ownerId: user.userId, topic: dto.topic, message: hideNumbers(dto.message) },
    });
    return { id };
  }

  @Get('mine')
  mine(@CurrentUser() user: Principal) {
    return this.db.supportRequest.findMany({
      where: { ownerId: user.userId },
      orderBy: { createdAt: 'desc' },
      select: { id: true, topic: true, message: true, reply: true, createdAt: true },
      take: 50,
    });
  }
}

/** Support sees the request and nothing else about the person: replies go to the app. */
@Controller('admin/support')
@UseGuards(AuthGuard, RoleGuard('support'))
export class SupportDeskController {
  constructor(private readonly db: PrismaService, private readonly notifier: Notifier) {}

  @Get()
  open() {
    return this.db.supportRequest.findMany({
      where: { answeredAt: null },
      orderBy: { createdAt: 'asc' },
      select: { id: true, topic: true, message: true, createdAt: true },
      take: 100,
    });
  }

  @Post(':id/reply')
  @HttpCode(204)
  async reply(@CurrentUser() user: Principal, @Param('id', ParseUUIDPipe) id: string, @Body() dto: ReplyDto) {
    const request = await this.db.supportRequest.findFirst({ where: { id, answeredAt: null } });
    if (!request) throw new NotFoundException();
    await this.db.$transaction([
      this.db.supportRequest.update({ where: { id }, data: { reply: dto.reply, answeredAt: new Date() } }),
      this.db.auditEvent.create({ data: { actorId: user.userId, type: 'support.answered', subjectId: id } }),
    ]);
    await this.notifier.notify([request.ownerId], 'support_answered', id);
  }
}
