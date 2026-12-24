import { Injectable, Logger } from '@nestjs/common';
import { PrismaService } from '../prisma/prisma.service';
import { PushSender } from './push-sender';

/** Quiet hours may run past midnight. Equal ends mean none. */
export function isQuiet(from: number | null, to: number | null, utcOffset: number, now = new Date()) {
  if (from === null || to === null || from === to) return false;
  const local = (((now.getUTCHours() * 60 + now.getUTCMinutes() + utcOffset) % 1440) + 1440) % 1440;
  return from < to ? local >= from && local < to : local >= from || local < to;
}

/** The one way a notification is made: kept in the app, and pushed to phones that asked. */
@Injectable()
export class Notifier {
  private readonly logger = new Logger('Push');
  /** The latest delivery, which tests wait for. Requests do not. */
  delivery: Promise<void> = Promise.resolve();

  constructor(private readonly db: PrismaService, private readonly sender: PushSender) {}

  async notify(userIds: string[], type: string, subjectId: string) {
    const wanted = await this.db.user.findMany({
      where: { id: { in: userIds }, NOT: { mutedNotifications: { has: type } } },
      select: { id: true },
    });
    const ids = wanted.map((u) => u.id);
    await this.db.notification.createMany({ data: ids.map((userId) => ({ userId, type, subjectId })) });
    // A push failure must never fail the action that caused it.
    this.delivery = this.push(ids).catch((error: Error) => this.logger.error(`Push failed: ${error.name}`));
  }

  private async push(userIds: string[]) {
    const now = new Date();
    const devices = await this.db.pushDevice.findMany({
      where: { session: { userId: { in: userIds }, revokedAt: null, tokens: { some: { expiresAt: { gt: now } } } } },
    });
    const awake = devices.filter((d) => !isQuiet(d.quietFrom, d.quietTo, d.utcOffset, now));
    const gone = await this.sender.send(awake.map(({ token, language }) => ({ token, language })));
    if (gone.length) await this.db.pushDevice.deleteMany({ where: { token: { in: gone } } });
  }
}
