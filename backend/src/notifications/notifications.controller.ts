import { Controller, Get, HttpCode, NotFoundException, Param, ParseUUIDPipe, Post, UseGuards } from '@nestjs/common';
import { AuthGuard, CurrentUser, Principal } from '../auth/auth.guard';
import { person, personSelect } from '../circles/people';
import { PrismaService } from '../prisma/prisma.service';

@Controller('notifications')
@UseGuards(AuthGuard)
export class NotificationsController {
  constructor(private readonly db: PrismaService) {}

  @Get()
  async list(@CurrentUser() user: Principal) {
    const rows = await this.db.notification.findMany({
      where: { userId: user.userId },
      orderBy: { createdAt: 'desc' },
      select: { id: true, type: true, subjectId: true, readAt: true, createdAt: true },
      take: 50,
    });
    const alerts = rows.filter((n) => n.type === 'high_risk_alert').map((n) => n.subjectId);
    const owners = await this.db.assessment.findMany({
      where: { id: { in: alerts } },
      select: { id: true, owner: { select: personSelect } },
    });
    const names = new Map(owners.map((o) => [o.id, person(o.owner).name]));
    return rows.map((n) => ({
      ...n,
      from: names.get(n.subjectId),
    }));
  }

  @Post(':id/read')
  @HttpCode(204)
  async read(@CurrentUser() user: Principal, @Param('id', ParseUUIDPipe) id: string) {
    const { count } = await this.db.notification.updateMany({ where: { id, userId: user.userId }, data: { readAt: new Date() } });
    if (count !== 1) throw new NotFoundException();
  }
}
