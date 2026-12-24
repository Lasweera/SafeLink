import { BadRequestException, Body, Controller, Delete, Get, Headers, HttpCode, Param, ParseUUIDPipe, Post, Query, UseGuards } from '@nestjs/common';
import { AuthGuard, CurrentUser, Principal } from '../auth/auth.guard';
import { toLanguage } from '../common/i18n';
import { RespondDto, ShareDto } from './circles.dto';
import { ReviewsService } from './reviews.service';

const requestKey = (value: string | undefined) => {
  if (!value || value.length < 8 || value.length > 100) throw new BadRequestException('Idempotency-Key header required');
  return value;
};

@Controller()
@UseGuards(AuthGuard)
export class ReviewsController {
  constructor(private readonly reviews: ReviewsService) {}

  @Post('assessments/:id/share-preview')
  @HttpCode(200)
  preview(@CurrentUser() user: Principal, @Param('id', ParseUUIDPipe) id: string, @Body() dto: ShareDto, @Query('lang') lang?: string) {
    return this.reviews.preview(user.userId, { assessmentId: id }, dto, toLanguage(lang));
  }

  @Post('assessments/:id/share-review')
  share(@CurrentUser() user: Principal, @Param('id', ParseUUIDPipe) id: string, @Body() dto: ShareDto, @Headers('idempotency-key') key?: string) {
    return this.reviews.share(user.userId, { assessmentId: id }, dto, requestKey(key));
  }

  @Post('threat-analysis/:id/share-preview')
  @HttpCode(200)
  previewAnalysis(@CurrentUser() user: Principal, @Param('id', ParseUUIDPipe) id: string, @Body() dto: ShareDto, @Query('lang') lang?: string) {
    return this.reviews.preview(user.userId, { analysisId: id }, dto, toLanguage(lang));
  }

  @Post('threat-analysis/:id/share-review')
  shareAnalysis(@CurrentUser() user: Principal, @Param('id', ParseUUIDPipe) id: string, @Body() dto: ShareDto, @Headers('idempotency-key') key?: string) {
    return this.reviews.share(user.userId, { analysisId: id }, dto, requestKey(key));
  }

  @Post('recovery/:guideId/share-preview')
  @HttpCode(200)
  previewRecovery(@CurrentUser() user: Principal, @Param('guideId') guideId: string, @Body() dto: ShareDto, @Query('lang') lang?: string) {
    return this.reviews.preview(user.userId, { guideId }, dto, toLanguage(lang));
  }

  @Post('recovery/:guideId/share-review')
  shareRecovery(@CurrentUser() user: Principal, @Param('guideId') guideId: string, @Body() dto: ShareDto, @Headers('idempotency-key') key?: string) {
    return this.reviews.share(user.userId, { guideId }, dto, requestKey(key));
  }

  @Get('reviews/inbox')
  inbox(@CurrentUser() user: Principal, @Query('lang') lang?: string) {
    return this.reviews.inbox(user.userId, toLanguage(lang));
  }

  @Get('reviews/outbox')
  outbox(@CurrentUser() user: Principal, @Query('lang') lang?: string) {
    return this.reviews.outbox(user.userId, toLanguage(lang));
  }

  @Get('reviews/:id')
  read(@CurrentUser() user: Principal, @Param('id', ParseUUIDPipe) id: string, @Query('lang') lang?: string) {
    return this.reviews.read(user.userId, id, toLanguage(lang));
  }

  @Post('reviews/:id/responses')
  @HttpCode(204)
  respond(@CurrentUser() user: Principal, @Param('id', ParseUUIDPipe) id: string, @Body() dto: RespondDto, @Headers('idempotency-key') key?: string) {
    return this.reviews.respond(user.userId, id, dto, requestKey(key));
  }

  @Delete('reviews/:id')
  @HttpCode(204)
  revoke(@CurrentUser() user: Principal, @Param('id', ParseUUIDPipe) id: string) {
    return this.reviews.revoke(user.userId, id);
  }
}
