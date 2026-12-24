import { CanActivate, ExecutionContext, ForbiddenException, Injectable, mixin } from '@nestjs/common';
import type { Principal } from '../auth/auth.guard';
import { PrismaService } from '../prisma/prisma.service';

/** Read from the database on every request, so removing a role takes effect at once. */
export function RoleGuard(role: 'moderator' | 'support' | 'admin') {
  @Injectable()
  class Guard implements CanActivate {
    constructor(readonly db: PrismaService) {}

    async canActivate(context: ExecutionContext) {
      const { userId } = context.switchToHttp().getRequest().principal as Principal;
      const user = await this.db.user.findUnique({ where: { id: userId }, select: { role: true } });
      if (user?.role !== role) throw new ForbiddenException();
      return true;
    }
  }
  return mixin(Guard);
}
