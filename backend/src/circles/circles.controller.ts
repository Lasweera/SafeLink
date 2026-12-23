import { Body, Controller, Delete, Get, HttpCode, Param, ParseUUIDPipe, Post, UseGuards } from '@nestjs/common';
import { Throttle } from '@nestjs/throttler';
import { AuthGuard, CurrentUser, Principal } from '../auth/auth.guard';
import { AcceptDto, CreateCircleDto } from './circles.dto';
import { CirclesService } from './circles.service';

@Controller('circles')
@UseGuards(AuthGuard)
export class CirclesController {
  constructor(private readonly circles: CirclesService) {}

  @Post()
  create(@CurrentUser() user: Principal, @Body() dto: CreateCircleDto) {
    return this.circles.create(user.userId, dto.name, dto.displayName);
  }

  @Get()
  mine(@CurrentUser() user: Principal) {
    return this.circles.mine(user.userId);
  }

  @Get(':id/members')
  members(@CurrentUser() user: Principal, @Param('id', ParseUUIDPipe) id: string) {
    return this.circles.members(user.userId, id);
  }

  @Post(':id/invitations')
  @Throttle({ default: { limit: 10, ttl: 60_000 } })
  invite(@CurrentUser() user: Principal, @Param('id', ParseUUIDPipe) id: string) {
    return this.circles.invite(user.userId, id);
  }

  @Delete(':id/members/:userId')
  @HttpCode(204)
  removeMember(@CurrentUser() user: Principal, @Param('id', ParseUUIDPipe) id: string, @Param('userId', ParseUUIDPipe) memberId: string) {
    return this.circles.removeMember(user.userId, id, memberId);
  }

  @Delete(':id')
  @HttpCode(204)
  remove(@CurrentUser() user: Principal, @Param('id', ParseUUIDPipe) id: string) {
    return this.circles.remove(user.userId, id);
  }
}

@Controller('invitations')
@UseGuards(AuthGuard)
@Throttle({ default: { limit: 10, ttl: 60_000 } })
export class InvitationsController {
  constructor(private readonly circles: CirclesService) {}

  @Get(':token')
  read(@Param('token') token: string) {
    return this.circles.invitation(token);
  }

  @Post(':token/accept')
  @HttpCode(204)
  accept(@CurrentUser() user: Principal, @Param('token') token: string, @Body() dto: AcceptDto) {
    return this.circles.accept(user.userId, token, dto.displayName);
  }

  @Post(':token/decline')
  @HttpCode(204)
  decline(@CurrentUser() user: Principal, @Param('token') token: string) {
    return this.circles.decline(user.userId, token);
  }
}
