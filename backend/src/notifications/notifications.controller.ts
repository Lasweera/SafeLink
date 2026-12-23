import { Controller, Get, HttpCode, NotFoundException, Param, ParseUUIDPipe, Post, UseGuards } from '@nestjs/common';
import { AuthGuard, CurrentUser, Principal } from '../auth/auth.guard';
import { PrismaService } from '../prisma/prisma.service';

@Controller('notifications')
@UseGuards(AuthGuard)
export class NotificationsController {
  constructor(private readonly db: PrismaService) {}

  @Get()
  list(@CurrentUser() user: Principal) {
    return this.db.notification.findMany({
      where: { userId: user.userId },
      orderBy: { createdAt: 'desc' },
      select: { id: true, type: true, subjectId: true, readAt: true, createdAt: true },
      take: 50,
    });
  }

  @Post(':id/read')
  @HttpCode(204)
  async read(@CurrentUser() user: Principal, @Param('id', ParseUUIDPipe) id: string) {
    const { count } = await this.db.notification.updateMany({ where: { id, userId: user.userId }, data: { readAt: new Date() } });
    if (count !== 1) throw new NotFoundException();
  }
}
