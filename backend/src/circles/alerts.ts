import { Body, Controller, Get, HttpCode, Injectable, BadRequestException, Param, ParseUUIDPipe, Put, UseGuards } from '@nestjs/common';
import { ArrayMaxSize, ArrayUnique, IsArray, IsUUID } from 'class-validator';
import { AuthGuard, CurrentUser, Principal } from '../auth/auth.guard';
import { PrismaService } from '../prisma/prisma.service';
import { Notifier } from '../push/notifier';
import { CirclesService } from './circles.service';

export class AlertsDto {
  @IsArray() @ArrayMaxSize(20) @ArrayUnique() @IsUUID('4', { each: true })
  recipientIds: string[];
}

/** Off until the owner picks someone. The message says a check was high risk, nothing about it. */
@Injectable()
export class AlertsService {
  constructor(private readonly db: PrismaService, private readonly notifier: Notifier) {}

  async highRisk(ownerId: string, assessmentId: string) {
    const choices = await this.db.circleAlert.findMany({ where: { ownerId } });
    if (!choices.length) return;
    // Both people must still be in the circle the choice was made in.
    const members = await this.db.circleMembership.findMany({
      where: { circleId: { in: choices.map((c) => c.circleId) } },
      select: { circleId: true, userId: true, user: { select: { mutedNotifications: true } } },
    });
    const member = (circleId: string, userId: string) => members.find((m) => m.circleId === circleId && m.userId === userId);
    const to = new Set<string>();
    for (const c of choices) {
      const recipient = member(c.circleId, c.recipientId);
      if (member(c.circleId, ownerId) && recipient && !recipient.user.mutedNotifications.includes('high_risk_alert')) {
        to.add(c.recipientId);
      }
    }
    const sent = await this.db.notification.findMany({ where: { type: 'high_risk_alert', subjectId: assessmentId } });
    for (const earlier of sent) to.delete(earlier.userId);
    await this.notifier.notify([...to], 'high_risk_alert', assessmentId);
  }
}

@Controller('circles/:id/alerts')
@UseGuards(AuthGuard)
export class AlertsController {
  constructor(private readonly db: PrismaService, private readonly circles: CirclesService) {}

  @Get()
  async list(@CurrentUser() { userId }: Principal, @Param('id', ParseUUIDPipe) circleId: string) {
    await this.circles.membership(userId, circleId);
    const rows = await this.db.circleAlert.findMany({ where: { ownerId: userId, circleId } });
    return { recipientIds: rows.map((r) => r.recipientId) };
  }

  @Put()
  @HttpCode(204)
  async set(@CurrentUser() { userId }: Principal, @Param('id', ParseUUIDPipe) circleId: string, @Body() dto: AlertsDto) {
    await this.circles.membership(userId, circleId);
    const found = await this.db.circleMembership.count({ where: { circleId, userId: { in: dto.recipientIds, not: userId } } });
    if (found !== dto.recipientIds.length) throw new BadRequestException('Choose people in this circle');
    await this.db.$transaction([
      this.db.circleAlert.deleteMany({ where: { ownerId: userId, circleId } }),
      this.db.circleAlert.createMany({ data: dto.recipientIds.map((recipientId) => ({ ownerId: userId, circleId, recipientId })) }),
      this.db.auditEvent.create({ data: { actorId: userId, type: 'consent.alerts_changed', subjectId: circleId } }),
    ]);
  }
}
