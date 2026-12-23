import { Controller, Delete, Get, HttpCode, NotFoundException, Param, ParseUUIDPipe, UseGuards } from '@nestjs/common';
import { AuthGuard, CurrentUser, Principal } from '../auth/auth.guard';
import { AuthService } from '../auth/auth.service';
import { PrismaService } from '../prisma/prisma.service';

@Controller('devices')
@UseGuards(AuthGuard)
export class DevicesController {
  constructor(private readonly db: PrismaService, private readonly auth: AuthService) {}

  @Get()
  async list(@CurrentUser() user: Principal) {
    const sessions = await this.db.session.findMany({
      where: { userId: user.userId, revokedAt: null },
      orderBy: { lastUsedAt: 'desc' },
      select: { id: true, deviceName: true, createdAt: true, lastUsedAt: true },
      take: 50,
    });
    return sessions.map((s) => ({ ...s, current: s.id === user.sessionId }));
  }

  @Delete(':deviceId')
  @HttpCode(204)
  async revoke(@CurrentUser() user: Principal, @Param('deviceId', ParseUUIDPipe) id: string) {
    if (!(await this.auth.revoke(user.userId, id))) throw new NotFoundException();
  }
}
