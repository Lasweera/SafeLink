import { Language, t } from '../common/i18n';
import { Band, BAND_LABEL } from '../risk-engine/risk-engine';
import { extractLinks, inspectLink, inspectText, isReadable, Link } from './detectors';
import { FindingDefinition, FindingId, FINDINGS } from './findings';

export const ANALYSIS_VERSION = '1.2.0';

export type Input = { kind: 'text'; text: string } | { kind: 'url'; link: Link };

export function analyse(input: Input, knownHost: boolean) {
  const links = input.kind === 'url' ? [input.link] : extractLinks(input.text);
  const found = new Set<FindingId>(links.flatMap(inspectLink));
  if (input.kind === 'text') inspectText(input.text).forEach((f) => found.add(f));
  if (knownHost) found.add('known_indicator');

  const defs = [...found].map((id) => FINDINGS[id] as FindingDefinition);
  const sum = defs.reduce((total, d) => total + d.weight, 0);
  const score = Math.min(100, defs.some((d) => d.critical) ? Math.max(75, sum) : sum);

  let band: Band;
  if (score >= 75) band = 'critical';
  else if (score >= 50) band = 'high';
  else if (score >= 25) band = 'suspicious';
  else if (input.kind === 'text' && !links.length && !isReadable(input.text)) band = 'unable_to_assess';
  else band = 'no_major_signs';

  const findings = [...found].sort((a, b) => FINDINGS[b].weight - FINDINGS[a].weight);
  return { band, findings, hasLinks: links.length > 0 };
}

const ADVICE = {
  caution: t('Do not click, reply, download or give any details until you have verified this yourself.', 'ඔබම තහවුරු කරන තුරු ක්ලික් කිරීම, පිළිතුරු දීම, බාගත කිරීම හෝ විස්තර දීම නොකරන්න.', 'நீங்களே சரிபார்க்கும் வரை சொடுக்கவோ, பதிலளிக்கவோ, பதிவிறக்கவோ, விவரங்கள் தரவோ வேண்டாம்.'),
  none: t('No known warning signs were found. This does not mean it is safe.', 'දන්නා අනතුරු ලකුණු හමු නොවීය. එයින් එය ආරක්ෂිත බව අදහස් නොවේ.', 'அறியப்பட்ட எச்சரிக்கை அறிகுறிகள் காணப்படவில்லை. அதனால் இது பாதுகாப்பானது என்று அர்த்தமல்ல.'),
  unable: t('SafeLink could not read enough of this to judge it. Treat it with caution.', 'මෙය විනිශ්චය කිරීමට තරම් SafeLink හට කියවිය නොහැකි විය. ප්‍රවේශම් වන්න.', 'இதை மதிப்பிடும் அளவுக்கு SafeLink-ஆல் படிக்க முடியவில்லை. எச்சரிக்கையாக இருங்கள்.'),
};
const UNKNOWN_SENDER = t('SafeLink cannot tell who sent this.', 'මෙය එවූයේ කවුදැයි SafeLink හට කිව නොහැක.', 'இதை அனுப்பியவர் யார் என்று SafeLink-ஆல் சொல்ல முடியாது.');
const UNKNOWN_LINK = t('Links were not opened, so the page behind them was not checked.', 'ලින්ක් විවෘත නොකළ බැවින් ඒවා පිටුපස ඇති පිටුව පරීක්ෂා කර නැත.', 'இணைப்புகள் திறக்கப்படவில்லை, எனவே அவற்றின் பக்கம் சரிபார்க்கப்படவில்லை.');
const UNKNOWN_NO_LIST = t('No list of known harmful sites is connected yet.', 'දන්නා හානිකර අඩවි ලැයිස්තුවක් තවම සම්බන්ධ කර නැත.', 'அறியப்பட்ட தீங்கான தளங்களின் பட்டியல் இன்னும் இணைக்கப்படவில்லை.');
const UNKNOWN_WORDING = t('Wording checks are simple patterns and can miss scams or flag genuine messages.', 'වචන පරීක්ෂාව සරල රටා මත වන බැවින් වංචා මඟහැරීමට හෝ සැබෑ පණිවිඩ සලකුණු කිරීමට හැක.', 'சொல் சோதனை எளிய வடிவங்களை அடிப்படையாகக் கொண்டது; மோசடிகளைத் தவறவிடலாம் அல்லது உண்மையான செய்திகளைக் குறிக்கலாம்.');

export interface Match {
  hostname: string;
  source: string;
  verifiedAt: Date;
}

export function explainAnalysis(
  result: ReturnType<typeof analyse>,
  kind: Input['kind'],
  matches: Match[],
  listConnected: boolean,
  language: Language,
) {
  const { band, findings } = result;
  const unknowns = [UNKNOWN_SENDER];
  if (result.hasLinks) unknowns.push(UNKNOWN_LINK);
  if (kind === 'text') unknowns.push(UNKNOWN_WORDING);
  if (!listConnected) unknowns.push(UNKNOWN_NO_LIST);
  const advice = band === 'no_major_signs' ? ADVICE.none : band === 'unable_to_assess' ? ADVICE.unable : ADVICE.caution;

  return {
    band,
    label: BAND_LABEL[band][language],
    advice: advice[language],
    confirmed: matches.map((m) => ({
      reason: FINDINGS.known_indicator.reason[language],
      hostname: m.hostname,
      source: m.source,
      verifiedAt: m.verifiedAt.toISOString().slice(0, 10),
    })),
    suspicious: findings.filter((f) => f !== 'known_indicator').map((f) => FINDINGS[f].reason[language]),
    unknowns: unknowns.map((u) => u[language]),
    suggestedAction: findings.map((f) => (FINDINGS[f] as FindingDefinition).action).find(Boolean) ?? null,
  };
}
