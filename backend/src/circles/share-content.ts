import { Language } from '../common/i18n';
import { findProtocol } from '../protocols/protocols';
import { BAND_LABEL, Band, Evaluation } from '../risk-engine/risk-engine';
import { SignalId, SIGNALS } from '../risk-engine/signals';
import type { Scope } from './circles.dto';

/** Stored as ids, so each reader sees it in their own language. */
export interface ShareContent {
  action: string;
  band: Band;
  signals: SignalId[];
  answers: { questionId: string; optionId: string }[];
}

/** Builds exactly what a scope reveals (spec 3.1). Used for both preview and share. */
export function buildContent(
  action: string,
  evaluation: Evaluation,
  answers: { questionId: string; optionId: string }[],
  scope: Scope,
  questionIds: string[] = [],
): ShareContent {
  const chosen = scope === 'full' ? answers : scope === 'selected_answers' ? answers.filter((a) => questionIds.includes(a.questionId)) : [];
  return {
    action,
    band: evaluation.band,
    // A summary carries one short reason; only the full assessment carries them all.
    signals: scope === 'full' ? evaluation.signals : evaluation.signals.slice(0, 1),
    answers: chosen.map(({ questionId, optionId }) => ({ questionId, optionId })),
  };
}

export function renderContent(content: ShareContent, language: Language) {
  const protocol = findProtocol(content.action);
  return {
    action: protocol?.title[language] ?? content.action,
    band: content.band,
    label: BAND_LABEL[content.band][language],
    reasons: content.signals.map((id) => SIGNALS[id].reason[language]),
    answers: content.answers.flatMap((a) => {
      const question = protocol?.questions.find((q) => q.id === a.questionId);
      const option = question?.options.find((o) => o.id === a.optionId);
      return question && option ? [{ question: question.text[language], answer: option.label[language] }] : [];
    }),
  };
}
