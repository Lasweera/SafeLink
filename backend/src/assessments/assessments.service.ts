import { BadRequestException, ConflictException, Injectable, NotFoundException } from '@nestjs/common';
import { Assessment } from '@prisma/client';
import { Language } from '../common/i18n';
import { PrismaService } from '../prisma/prisma.service';
import { AlertsService } from '../circles/alerts';
import { findProtocol, PROTOCOL_VERSION } from '../protocols/protocols';
import type { FindingId } from '../threat-analysis/findings';
import { addEvidence, Band, evaluate, Evaluation, explain } from '../risk-engine/risk-engine';
import { AnswerDto } from './assessments.dto';

/** Every query is scoped by owner, so another user's id behaves like a missing one. */
@Injectable()
export class AssessmentsService {
  constructor(private readonly db: PrismaService, private readonly alerts: AlertsService) {}

  create(ownerId: string, action: string) {
    return this.db.assessment.create({
      data: { ownerId, action, protocolVersion: PROTOCOL_VERSION },
      select: { id: true, action: true, protocolVersion: true },
    });
  }

  async saveAnswers(ownerId: string, id: string, answers: AnswerDto[]) {
    const assessment = await this.owned(ownerId, id);
    if (assessment.evaluatedAt) throw new ConflictException('This assessment is already complete');
    const protocol = this.protocolFor(assessment);
    for (const answer of answers) {
      const question = protocol.questions.find((q) => q.id === answer.questionId);
      if (!question?.options.some((o) => o.id === answer.optionId)) {
        throw new BadRequestException('Unknown question or option');
      }
    }
    await this.db.$transaction(
      answers.map(({ questionId, optionId }) =>
        this.db.assessmentAnswer.upsert({
          where: { assessmentId_questionId: { assessmentId: id, questionId } },
          create: { assessmentId: id, questionId, optionId },
          update: { optionId },
        }),
      ),
    );
  }

  /** A completed assessment keeps its original result, so past decisions stay reproducible. */
  async evaluate(ownerId: string, id: string, language: Language) {
    const assessment = await this.owned(ownerId, id);
    if (assessment.result) return this.view(assessment, language);
    const protocol = this.protocolFor(assessment);
    const rows = await this.db.assessmentAnswer.findMany({ where: { assessmentId: id } });
    const result: Evaluation = {
      ...evaluate(protocol, Object.fromEntries(rows.map((r) => [r.questionId, r.optionId]))),
      protocolVersion: assessment.protocolVersion,
    };
    const saved = await this.db.assessment.update({
      where: { id },
      data: { result: { ...result }, band: result.band, engineVersion: result.engineVersion, evaluatedAt: new Date() },
    });
    await this.alert(ownerId, id, result.band);
    return this.view(saved, language);
  }

  async attachEvidence(ownerId: string, id: string, analysisId: string, language: Language) {
    const assessment = await this.owned(ownerId, id);
    if (!assessment.result) throw new ConflictException('Finish the check first');
    const analysis = await this.db.threatAnalysis.findFirst({ where: { id: analysisId, ownerId } });
    if (!analysis) throw new NotFoundException();
    const result = addEvidence(assessment.result as unknown as Evaluation, analysis.band as Band, analysis.findings as FindingId[]);
    const saved = await this.db.assessment.update({ where: { id }, data: { result: { ...result }, band: result.band } });
    await this.alert(ownerId, id, result.band);
    return this.view(saved, language);
  }

  private async alert(ownerId: string, id: string, band: Band) {
    if (band === 'high' || band === 'critical') await this.alerts.highRisk(ownerId, id);
  }

  async read(ownerId: string, id: string, language: Language) {
    return this.view(await this.owned(ownerId, id), language);
  }

  recent(ownerId: string) {
    return this.db.assessment.findMany({
      where: { ownerId, evaluatedAt: { not: null } },
      orderBy: { createdAt: 'desc' },
      select: { id: true, action: true, band: true, evaluatedAt: true },
      take: 20,
    });
  }

  async remove(ownerId: string, id: string) {
    const { count } = await this.db.assessment.deleteMany({ where: { id, ownerId } });
    if (count !== 1) throw new NotFoundException();
  }

  private async owned(ownerId: string, id: string) {
    const assessment = await this.db.assessment.findFirst({ where: { id, ownerId } });
    if (!assessment) throw new NotFoundException();
    return assessment;
  }

  private protocolFor(assessment: Assessment) {
    const protocol = findProtocol(assessment.action);
    if (!protocol || assessment.protocolVersion !== PROTOCOL_VERSION) {
      throw new ConflictException('These questions have changed. Please start a new check.');
    }
    return protocol;
  }

  private view(assessment: Assessment, language: Language) {
    return {
      id: assessment.id,
      action: assessment.action,
      result: assessment.result ? explain(assessment.result as unknown as Evaluation, language) : null,
    };
  }
}
