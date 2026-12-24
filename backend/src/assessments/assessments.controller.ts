import { Body, Controller, Delete, Get, HttpCode, Param, ParseUUIDPipe, Post, Query, UseGuards } from '@nestjs/common';
import { AuthGuard, CurrentUser, Principal } from '../auth/auth.guard';
import { toLanguage } from '../common/i18n';
import { CreateAssessmentDto, EvidenceDto, SaveAnswersDto } from './assessments.dto';
import { AssessmentsService } from './assessments.service';

@Controller('assessments')
@UseGuards(AuthGuard)
export class AssessmentsController {
  constructor(private readonly assessments: AssessmentsService) {}

  @Post()
  create(@CurrentUser() user: Principal, @Body() dto: CreateAssessmentDto) {
    return this.assessments.create(user.userId, dto.action);
  }

  @Get()
  recent(@CurrentUser() user: Principal) {
    return this.assessments.recent(user.userId);
  }

  @Post(':id/answers')
  @HttpCode(204)
  answers(@CurrentUser() user: Principal, @Param('id', ParseUUIDPipe) id: string, @Body() dto: SaveAnswersDto) {
    return this.assessments.saveAnswers(user.userId, id, dto.answers);
  }

  @Post(':id/evaluate')
  @HttpCode(200)
  evaluate(@CurrentUser() user: Principal, @Param('id', ParseUUIDPipe) id: string, @Query('lang') lang?: string) {
    return this.assessments.evaluate(user.userId, id, toLanguage(lang));
  }

  @Post(':id/evidence')
  @HttpCode(200)
  evidence(@CurrentUser() user: Principal, @Param('id', ParseUUIDPipe) id: string, @Body() dto: EvidenceDto, @Query('lang') lang?: string) {
    return this.assessments.attachEvidence(user.userId, id, dto.analysisId, toLanguage(lang));
  }

  @Get(':id')
  read(@CurrentUser() user: Principal, @Param('id', ParseUUIDPipe) id: string, @Query('lang') lang?: string) {
    return this.assessments.read(user.userId, id, toLanguage(lang));
  }

  @Delete(':id')
  @HttpCode(204)
  remove(@CurrentUser() user: Principal, @Param('id', ParseUUIDPipe) id: string) {
    return this.assessments.remove(user.userId, id);
  }
}
