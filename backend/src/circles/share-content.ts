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
  excerpt?: string;
}

const RECOVERY_TITLES = {
  shared_code: t('I shared an OTP or password', 'මම OTP හෝ මුරපදයක් බෙදා ගත්තා', 'OTP அல்லது கடவுச்சொல்லைப் பகிர்ந்தேன்'),
  installed_app: t('I installed a suspicious app', 'මම සැක සහිත යෙදුමක් ස්ථාපනය කළා', 'சந்தேகத்திற்குரிய செயலியை நிறுவினேன்'),
  remote_access: t('Someone accessed my screen', 'කෙනෙක් මගේ තිරයට ප්‍රවේශ වුණා', 'ஒருவர் என் திரையை அணுகினார்'),
  account_takeover: t('Someone took over my account', 'කෙනෙක් මගේ ගිණුම අත්පත් කරගත්තා', 'ஒருவர் என் கணக்கைக் கைப்பற்றினார்'),
  sent_money: t('I sent money to a scammer', 'මම වංචාකාරයෙකුට මුදල් යැව්වා', 'மோசடியாளருக்குப் பணம் அனுப்பினேன்'),
  shared_details: t('I shared personal details', 'මම පෞද්ගලික විස්තර බෙදා ගත්තා', 'தனிப்பட்ட விவரங்களைப் பகிர்ந்தேன்'),
};
const NEEDS_HELP = t('Asking for help', 'උදව් ඉල්ලයි', 'உதவி கேட்கிறார்');

export const isRecoveryGuide = (id: string) => Object.prototype.hasOwnProperty.call(RECOVERY_TITLES, id);

export function buildRecoveryContent(guideId: string): ShareContent {
  return { action: `recovery:${guideId}`, band: 'suspicious', signals: [], answers: [] };
}

const ANALYSIS_TITLES = {
  text_check: t('Message check', 'පණිවිඩ පරීක්ෂාව', 'செய்திச் சோதனை'),
  url_check: t('Link check', 'ලින්ක් පරීක්ෂාව', 'இணைப்புச் சோதனை'),
};

/** Warning signs only: the message or link itself is never stored, so never shared. */
export function buildAnalysisContent(kind: string, band: string, findings: string[], scope: Scope, excerpt?: string): ShareContent {
  return {
    action: kind === 'url' ? 'url_check' : 'text_check',
    band: band as Band,
    signals: scope === 'full' ? findings : findings.slice(0, 1),
    answers: [],
    ...(excerpt ? { excerpt } : {}),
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
    signals: (() => {
      const all = [...evaluation.signals, ...(evaluation.evidence ?? []).map((id) => `finding:${id}`)];
      return scope === 'full' ? all : all.slice(0, 1);
    })(),
    answers: chosen.map(({ questionId, optionId }) => ({ questionId, optionId })),
  };
}

export function renderContent(content: ShareContent, language: Language) {
  if (content.action.startsWith('recovery:')) {
    const guide = content.action.slice('recovery:'.length) as keyof typeof RECOVERY_TITLES;
    return {
      action: RECOVERY_TITLES[guide]?.[language] ?? guide,
      band: content.band,
      label: NEEDS_HELP[language],
      reasons: [],
      answers: [],
    };
  }
  const protocol = findProtocol(content.action);
  const title = ANALYSIS_TITLES[content.action as keyof typeof ANALYSIS_TITLES];
  return {
    action: (title ?? protocol?.title)?.[language] ?? content.action,
    band: content.band,
    label: BAND_LABEL[content.band][language],
    reasons: content.signals.map((id) => {
      if (id.startsWith('finding:')) return FINDINGS[id.slice('finding:'.length) as FindingId].reason[language];
      return title ? FINDINGS[id as FindingId].reason[language] : SIGNALS[id as SignalId].reason[language];
    }),
    ...(content.excerpt ? { excerpt: content.excerpt } : {}),
    answers: content.answers.flatMap((a) => {
      const question = protocol?.questions.find((q) => q.id === a.questionId);
      const option = question?.options.find((o) => o.id === a.optionId);
      return question && option ? [{ question: question.text[language], answer: option.label[language] }] : [];
    }),
  };
}
