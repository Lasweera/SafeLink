import { BadRequestException, ConflictException, ForbiddenException, Injectable, NotFoundException } from '@nestjs/common';
import { createHash, randomBytes } from 'crypto';
import { PrismaService } from '../prisma/prisma.service';
import { person, personSelect } from './people';

const INVITATION_TTL_MS = 7 * 24 * 60 * 60_000;
export const MAX_CIRCLES = 5;
export const MAX_MEMBERS = 10;

const hashToken = (token: string) => createHash('sha256').update(token).digest('hex');

@Injectable()
export class CirclesService {
  constructor(private readonly db: PrismaService) {}

  async create(userId: string, name: string, displayName: string) {
    await this.checkRoom(userId);
    await this.db.user.update({ where: { id: userId }, data: { displayName } });
    const circle = await this.db.trustedCircle.create({
      data: { name, members: { create: { userId, role: 'organizer' } } },
    });
    await this.audit(userId, 'circle.created', circle.id);
    return { id: circle.id };
  }

  async mine(userId: string) {
    const rows = await this.db.circleMembership.findMany({
      where: { userId },
      include: { circle: { include: { members: { include: { user: { select: personSelect } }, orderBy: { joinedAt: 'asc' } } } } },
      orderBy: { joinedAt: 'asc' },
    });
    return rows.map(({ circle, role }) => ({
      id: circle.id,
      name: circle.name,
      role,
      members: circle.members.map((m) => ({ ...person(m.user), role: m.role, you: m.userId === userId })),
    }));
  }

  async members(userId: string, circleId: string) {
    await this.membership(userId, circleId);
    return (await this.mine(userId)).find((c) => c.id === circleId)!.members;
  }

  async invite(userId: string, circleId: string) {
    await this.organizer(userId, circleId);
    const token = randomBytes(16).toString('base64url');
    const expiresAt = new Date(Date.now() + INVITATION_TTL_MS);
    await this.db.circleInvitation.create({
      data: { circleId, invitedById: userId, tokenHash: hashToken(token), expiresAt },
    });
    await this.audit(userId, 'circle.invited', circleId);
    return { code: token, expiresAt };
  }

  /** What the invited person sees before deciding. */
  async invitation(token: string) {
    const found = await this.pending(token);
    return { circleName: found.circle.name, invitedBy: person(found.invitedBy) };
  }

  async accept(userId: string, token: string, displayName: string) {
    const invitation = await this.pending(token);
    const { circleId } = invitation;
    if (await this.db.circleMembership.findUnique({ where: { circleId_userId: { circleId, userId } } })) {
      throw new ConflictException('You are already in this circle');
    }
    await this.checkRoom(userId);
    await this.db.$transaction(async (tx) => {
      // Single use: only one acceptance can claim the invitation.
      const claimed = await tx.circleInvitation.updateMany({ where: { id: invitation.id, usedAt: null }, data: { usedAt: new Date() } });
      if (claimed.count !== 1) throw new NotFoundException();
      if ((await tx.circleMembership.count({ where: { circleId } })) >= MAX_MEMBERS) {
        throw new ConflictException('This circle is full');
      }
      await tx.circleMembership.create({ data: { circleId, userId, role: 'member' } });
      await tx.user.update({ where: { id: userId }, data: { displayName } });
    });
    await this.audit(userId, 'circle.joined', circleId);
  }

  async decline(userId: string, token: string) {
    const invitation = await this.pending(token);
    await this.db.circleInvitation.update({ where: { id: invitation.id }, data: { usedAt: new Date() } });
    await this.audit(userId, 'circle.declined', invitation.circleId);
  }

  /** The organizer removes someone, or a member leaves. Sharing with them ends. */
  async removeMember(userId: string, circleId: string, memberId: string) {
    const mine = await this.membership(userId, circleId);
    if (memberId !== userId && mine.role !== 'organizer') throw new ForbiddenException();
    const target = await this.membership(memberId, circleId);
    if (target.role === 'organizer') throw new BadRequestException('The organizer cannot leave. Delete the circle instead.');
    await this.db.$transaction([
      this.db.circleMembership.delete({ where: { circleId_userId: { circleId, userId: memberId } } }),
      this.db.reviewRecipient.deleteMany({ where: { userId: memberId, review: { circleId } } }),
      this.db.sharedReview.updateMany({
        where: { circleId, ownerId: memberId, revokedAt: null },
        data: { revokedAt: new Date(), content: {} },
      }),
    ]);
    await this.audit(userId, 'circle.member_removed', circleId);
  }

  async remove(userId: string, circleId: string) {
    await this.organizer(userId, circleId);
    await this.db.trustedCircle.delete({ where: { id: circleId } });
    await this.audit(userId, 'circle.deleted', circleId);
  }

  /** A circle you are not in behaves like one that does not exist. */
  async membership(userId: string, circleId: string) {
    const found = await this.db.circleMembership.findUnique({ where: { circleId_userId: { circleId, userId } } });
    if (!found) throw new NotFoundException();
    return found;
  }

  private async organizer(userId: string, circleId: string) {
    if ((await this.membership(userId, circleId)).role !== 'organizer') throw new ForbiddenException();
  }

  private async checkRoom(userId: string) {
    if ((await this.db.circleMembership.count({ where: { userId } })) >= MAX_CIRCLES) {
      throw new ConflictException('You are in the maximum number of circles');
    }
  }

  private async pending(token: string) {
    const found = await this.db.circleInvitation.findFirst({
      where: { tokenHash: hashToken(token), usedAt: null, expiresAt: { gt: new Date() } },
      include: { circle: true, invitedBy: { select: personSelect } },
    });
    if (!found) throw new NotFoundException('This invitation is not valid');
    return found;
  }

  private audit(actorId: string, type: string, subjectId: string) {
    return this.db.auditEvent.create({ data: { actorId, type, subjectId } });
  }
}
