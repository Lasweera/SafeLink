import { Language, t, Text } from '../common/i18n';
import { FindingId, FINDINGS } from '../threat-analysis/findings';
import type { Protocol } from '../protocols/protocols';
import { SignalDefinition, SignalId, SIGNALS } from './signals';

export const ENGINE_VERSION = '1.0.0';

export type Band = 'no_major_signs' | 'suspicious' | 'high' | 'critical' | 'unable_to_assess';

export interface Evaluation {
  engineVersion: string;
  protocolVersion?: string;
  band: Band;
  /** Internal only: never the primary user-facing message (spec 7.5). */
  score: number;
  signals: SignalId[];
  incomplete: boolean;
  /** Warning signs from a message or link check the user added. */
  evidence?: FindingId[];
}

/** Deterministic: the same protocol and answers always give the same result. */
export function evaluate(protocol: Protocol, answers: Record<string, string>): Evaluation {
  const found = new Set<SignalId>();
  let missing = 0;

  for (const question of protocol.questions) {
    const option = question.options.find((o) => o.id === answers[question.id]);
    if (!option) {
      missing++;
      continue;
    }
    if (option.unsure) missing++;
    option.signals.forEach((s) => found.add(s));
  }

  const defs = [...found].map((id) => SIGNALS[id] as SignalDefinition);
  const sum = defs.reduce((total, d) => total + d.weight, 0);
  const critical = defs.some((d) => d.critical);
  // A critical override cannot be diluted by reassuring answers (spec 10.3).
  const score = critical ? Math.max(75, Math.min(100, sum)) : Math.max(0, Math.min(100, sum));

  let band: Band;
  if (score >= 75) band = 'critical';
  else if (score >= 50) band = 'high';
  else if (score >= 25) band = 'suspicious';
  // Too little information must not read as reassurance.
  else if (missing >= 2) band = 'unable_to_assess';
  else band = 'no_major_signs';

  const signals = [...found].sort((a, b) => SIGNALS[b].weight - SIGNALS[a].weight);
  return { engineVersion: ENGINE_VERSION, band, score, signals, incomplete: missing > 0 };
}

const RANK: Record<Band, number> = { no_major_signs: 0, unable_to_assess: 1, suspicious: 2, high: 3, critical: 4 };

export function addEvidence(evaluation: Evaluation, band: Band, findings: FindingId[]): Evaluation {
  return {
    ...evaluation,
    band: RANK[band] > RANK[evaluation.band] ? band : evaluation.band,
    evidence: [...new Set([...(evaluation.evidence ?? []), ...findings])],
  };
}

export const BAND_LABEL: Record<Band, Text> = {
  critical: t('Critical risk', 'අතිශය අවදානම්', 'மிக அதிக ஆபத்து'),
  high: t('High risk', 'ඉහළ අවදානමක්', 'அதிக ஆபத்து'),
  suspicious: t('Suspicious', 'සැක සහිතයි', 'சந்தேகத்திற்குரியது'),
  no_major_signs: t('No known threat detected', 'දන්නා තර්ජනයක් හමු නොවීය', 'அறியப்பட்ட அச்சுறுத்தல் எதுவும் கண்டறியப்படவில்லை'),
  unable_to_assess: t('Unable to assess', 'තක්සේරු කළ නොහැක', 'மதிப்பிட முடியவில்லை'),
};

const ACTION_CRITICAL = t('Stop. Do not do what is being asked.', 'නවතින්න. ඉල්ලන දේ නොකරන්න.', 'நிறுத்துங்கள். கேட்பதைச் செய்ய வேண்டாம்.');
const IMMEDIATE: Record<Band, Text> = {
  critical: ACTION_CRITICAL,
  high: t('Pause. Do not proceed until you have verified this.', 'නවතින්න. තහවුරු කරන තුරු ඉදිරියට නොයන්න.', 'இடைநிறுத்துங்கள். சரிபார்க்கும் வரை தொடர வேண்டாம்.'),
  suspicious: t('Verify independently before you act.', 'ක්‍රියා කිරීමට පෙර ස්වාධීනව තහවුරු කරන්න.', 'செயல்படும் முன் தனியாகச் சரிபார்க்கவும்.'),
  no_major_signs: t('No major warning signs in your answers. This does not mean it is safe.', 'ඔබේ පිළිතුරුවල ප්‍රධාන අනතුරු ලකුණු නැත. එයින් එය ආරක්ෂිත බව අදහස් නොවේ.', 'உங்கள் பதில்களில் பெரிய எச்சரிக்கை அறிகுறிகள் இல்லை. அதனால் இது பாதுகாப்பானது என்று அர்த்தமல்ல.'),
  unable_to_assess: t('Wait. There is not enough information to judge this.', 'රැඳී සිටින්න. මෙය විනිශ්චය කිරීමට තොරතුරු ප්‍රමාණවත් නොවේ.', 'காத்திருங்கள். இதை மதிப்பிட போதுமான தகவல் இல்லை.'),
};

const NEVER_SHARE = t('Do not share any OTP, PIN or password.', 'කිසිදු OTP, PIN හෝ මුරපදයක් බෙදා නොගන්න.', 'எந்த OTP, PIN அல்லது கடவுச்சொல்லையும் பகிர வேண்டாம்.');
const DO_NOT_THEIR_CONTACT = t('Do not call a number or open a link that they gave you.', 'ඔවුන් දුන් අංකයකට ඇමතීම හෝ ලින්ක් විවෘත කිරීම නොකරන්න.', 'அவர்கள் தந்த எண்ணை அழைக்கவோ இணைப்பைத் திறக்கவோ வேண்டாம்.');
const DO_NOT_REMOTE = t('Do not install anything or share your screen. End the session if it has started.', 'කිසිවක් ස්ථාපනය නොකරන්න, තිරය බෙදා නොගන්න. ආරම්භ වී ඇත්නම් නවත්වන්න.', 'எதையும் நிறுவவோ திரையைப் பகிரவோ வேண்டாம். ஏற்கனவே தொடங்கியிருந்தால் முடிக்கவும்.');
const VERIFY = t(
  'Contact the person or organisation yourself, using a number from your bank card, a bill, their official website or your own contacts.',
  'ඔබේ බැංකු කාඩ්පත, බිල්පතක්, නිල වෙබ් අඩවිය හෝ ඔබේම සම්බන්ධතා ලැයිස්තුවෙන් ගත් අංකයකින් ඔබම එම පුද්ගලයා හෝ ආයතනය සම්බන්ධ කරගන්න.',
  'உங்கள் வங்கி அட்டை, பில், அதிகாரப்பூர்வ இணையதளம் அல்லது உங்கள் தொடர்புகளில் உள்ள எண்ணைப் பயன்படுத்தி நீங்களே அந்த நபரையோ நிறுவனத்தையோ தொடர்பு கொள்ளுங்கள்.',
);
const LIMIT_ANSWERS = t('This result is based only on your answers. SafeLink cannot see your calls, messages or other apps.', 'මෙම ප්‍රතිඵලය ඔබේ පිළිතුරු මත පමණක් පදනම් වේ. SafeLink හට ඔබේ ඇමතුම්, පණිවිඩ හෝ වෙනත් යෙදුම් දැකිය නොහැක.', 'இந்த முடிவு உங்கள் பதில்களை மட்டுமே அடிப்படையாகக் கொண்டது. SafeLink உங்கள் அழைப்புகள், செய்திகள் அல்லது பிற செயலிகளைப் பார்க்க முடியாது.');
const LIMIT_WITH_MESSAGE = t('This result is based on your answers and the message or link you added. SafeLink cannot see your calls or other apps.', 'මෙම ප්‍රතිඵලය ඔබේ පිළිතුරු සහ ඔබ එක් කළ පණිවිඩය හෝ ලින්ක් එක මත පදනම් වේ. SafeLink හට ඔබේ ඇමතුම් හෝ වෙනත් යෙදුම් දැකිය නොහැක.', 'இந்த முடிவு உங்கள் பதில்களையும் நீங்கள் சேர்த்த செய்தி அல்லது இணைப்பையும் அடிப்படையாகக் கொண்டது. SafeLink உங்கள் அழைப்புகளையோ பிற செயலிகளையோ பார்க்க முடியாது.');
const LIMIT_INCOMPLETE = t('Some answers were unknown, so the risk may be higher than shown.', 'සමහර පිළිතුරු නොදන්නා බැවින් අවදානම පෙන්වනවාට වඩා වැඩි විය හැක.', 'சில பதில்கள் தெரியாததால், ஆபத்து காட்டப்படுவதை விட அதிகமாக இருக்கலாம்.');

export function explain(evaluation: Evaluation, language: Language) {
  const has = (...ids: SignalId[]) => ids.some((id) => evaluation.signals.includes(id));
  const doNot = [NEVER_SHARE, DO_NOT_THEIR_CONTACT];
  if (has('remote_access', 'coercive_remote_access')) doNot.push(DO_NOT_REMOTE);
  const limitations = [evaluation.evidence ? LIMIT_WITH_MESSAGE : LIMIT_ANSWERS];
  if (evaluation.incomplete) limitations.push(LIMIT_INCOMPLETE);

  return {
    band: evaluation.band,
    label: BAND_LABEL[evaluation.band][language],
    reasons: [
      ...evaluation.signals.map((id) => SIGNALS[id].reason[language]),
      ...(evaluation.evidence ?? []).map((id) => FINDINGS[id].reason[language]),
    ],
    immediateAction: IMMEDIATE[evaluation.band][language],
    doNot: doNot.map((x) => x[language]),
    verification: VERIFY[language],
    limitations: limitations.map((x) => x[language]),
    engineVersion: evaluation.engineVersion,
    protocolVersion: evaluation.protocolVersion,
  };
}
