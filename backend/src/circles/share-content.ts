import { Language, t } from '../common/i18n';
import { findProtocol } from '../protocols/protocols';
import { BAND_LABEL, Band, Evaluation } from '../risk-engine/risk-engine';
import { SignalId, SIGNALS } from '../risk-engine/signals';
import { FindingId, FINDINGS } from '../threat-analysis/findings';
import type { Scope } from './circles.dto';

/** Stored as ids, so each reader sees it in their own language. */
export interface ShareContent {
  /** A protocol action, or ANALYSIS_TITLES key for a message or link check. */
  action: string;
  band: Band;
  signals: string[];
  answers: { questionId: string; optionId: string }[];
}

const ANALYSIS_TITLES = {
  text_check: t('Message check', 'පණිවිඩ පරීක්ෂාව', 'செய்திச் சோதனை'),
  url_check: t('Link check', 'ලින්ක් පරීක්ෂාව', 'இணைப்புச் சோதனை'),
};

/** Warning signs only: the message or link itself is never stored, so never shared. */
export function buildAnalysisContent(kind: string, band: string, findings: string[], scope: Scope): ShareContent {
  return {
    action: kind === 'url' ? 'url_check' : 'text_check',
    band: band as Band,
    signals: scope === 'full' ? findings : findings.slice(0, 1),
    answers: [],
  };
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
  const title = ANALYSIS_TITLES[content.action as keyof typeof ANALYSIS_TITLES];
  return {
    action: (title ?? protocol?.title)?.[language] ?? content.action,
    band: content.band,
    label: BAND_LABEL[content.band][language],
    reasons: content.signals.map((id) =>
      title ? FINDINGS[id as FindingId].reason[language] : SIGNALS[id as SignalId].reason[language],
    ),
    answers: content.answers.flatMap((a) => {
      const question = protocol?.questions.find((q) => q.id === a.questionId);
      const option = question?.options.find((o) => o.id === a.optionId);
      return question && option ? [{ question: question.text[language], answer: option.label[language] }] : [];
    }),
  };
}
