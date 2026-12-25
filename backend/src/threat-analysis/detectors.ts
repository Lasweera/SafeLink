import { isIP } from 'net';
import type { FindingId } from './findings';
import { imitatesOfficial } from './lookalike';

export interface Link {
  url: URL;
  /** Whether the writer typed http:// themselves. */
  explicitHttp: boolean;
}

const SHORTENERS = new Set([
  'bit.ly', 'tinyurl.com', 't.co', 'goo.gl', 'is.gd', 'ow.ly', 'rb.gy', 'cutt.ly', 'rebrand.ly', 'shorturl.at', 't.ly', 's.id',
]);

const LINK = /(?<![@\w.-])(?:https?:\/\/[^\s<>"']+|(?:[a-z0-9-]+\.)+(?:com|lk|net|org|info|xyz|top|me|ly|gl|gd|co|io|id|at|gy|link|click|online|site|app)(?![a-z0-9-])(?:[/?#][^\s<>"']*)?)/gi;

/** Parses only. Submitted links are never requested, resolved or opened. */
export function parseLink(raw: string): Link | null {
  const value = raw.trim().replace(/[.,;:!?)\]]+$/, '');
  const scheme = /^([a-z][a-z0-9+.-]*):\/\//i.exec(value)?.[1]?.toLowerCase();
  if (scheme && scheme !== 'http' && scheme !== 'https') return null;
  try {
    const url = new URL(scheme ? value : `https://${value}`);
    return url.hostname.includes('.') || url.hostname.startsWith('[')
      ? { url, explicitHttp: scheme === 'http' }
      : null;
  } catch {
    return null;
  }
}

export const extractLinks = (text: string): Link[] =>
  (text.match(LINK) ?? []).slice(0, 20).map(parseLink).filter((l): l is Link => l !== null);

export const hostnameOf = (link: Link): string => link.url.hostname.replace(/\.$/, '');

export function inspectLink(link: Link): FindingId[] {
  const { url } = link;
  const host = hostnameOf(link);
  const found: FindingId[] = [];
  if (url.username || url.password || host.split('.').some((part) => part.startsWith('xn--'))) found.push('disguised_link');
  if (isIP(host.replace(/^\[|\]$/g, ''))) found.push('numeric_address');
  if (SHORTENERS.has(host.replace(/^www\./, ''))) found.push('shortened_link');
  if (/\.(apk|exe|msi|scr|bat|cmd|jar|dmg)$/i.test(url.pathname)) found.push('app_download');
  if (link.explicitHttp) found.push('insecure_link');
  if (!isIP(host) && imitatesOfficial(host)) found.push('lookalike_domain');
  return found;
}

// Warnings such as "never share your OTP" are removed before looking for a request.
const WARNINGS = [
  /\b(?:do not|don'?t|never|will never)\s+(?:\w+\s+){0,3}?(?:share|tell|send|give|disclose|ask(?: you)?(?: (?:for|to \w+))?)\b/g,
  /(?:share|tell|send|give)\s+(?:\w+\s+){0,3}?with (?:anyone|no ?one)/g,
  /(?:බෙදා ?නොගන්න|නොකියන්න|නොදෙන්න|නොයවන්න)/g,
  /(?:பகிர|சொல்ல|கொடுக்க|அனுப்ப)\s*வேண்டாம்/g,
];
const CODE_WORD = /\b(?:otp|pin|password|passcode|cvv|verification code|security code|(?:the|that|your) code(?! of\b))\b|මුරපදය|රහස් අංකය|කේතය|கடவுச்சொல்|குறியீடு|ஓடிபி/;
const ASK = /\b(?:send|share|tell|reply|give|enter|provide|confirm|forward|submit|evanna|ewanna|kiyanna|denna|anuppu|anuppunga|sollunga)\b|එවන්න|කියන්න|දෙන්න|ඇතුළත් කරන්න|அனுப்ப|சொல்ல|கொடு|உள்ளிட/;

const PATTERNS: [FindingId, RegExp][] = [
  ['urgency', /\b(?:urgent(?:ly)?|immediately|right now|act now|within \d+ ?(?:minutes?|hours?|hrs?)|expires? (?:today|soon)|last chance|(?:account|card|sim)\b[^.!?\n]{0,30}\b(?:block(?:ed)?|suspend(?:ed)?|clos(?:ed)?|deactivat\w*)|ikmanin|udaney?|seekiram|final (?:notice|warning)|before (?:midnight|it is too late)|or (?:it|your \w+) will be (?:returned|cancelled|canceled|blocked|suspended|closed))\b|\b(?:pay|send|transfer|verify|confirm|update|claim|click)\b[^.!?\n]{0,50}\b(?:today|tonight|now)\b|අදම|இன்றே|දැන්ම|හදිසි|ඉක්මනින්|உடனடியாக|உடனே|அவசர/],
  ['secrecy', /\b(?:do not|don'?t) tell (?:anyone|anybody|your)|\bkeep (?:this|it) (?:a )?secret|\bconfidential between us|කාටවත් කියන්න එපා|රහසක්|யாரிடமும் சொல்ல|இரகசிய|ரகசிய/],
  ['remote_access_app', /\b(?:any ?desk|team ?viewer|quick ?support|rust ?desk|air ?droid|screen[- ]?shar(?:e|ing))\b|තිරය බෙදා|திரைப் பகிர/],
  ['payment_request', /\b(?:send|transfer|deposit|pay)\b[^.!?\n]{0,40}(?:\b(?:money|fee|charge|amount|rs\.?|lkr|rupees|advance)\b|රු)|\b(?:salli|kaasu|panam) (?:evanna|ewanna|danna|anuppu)|මුදල්[^.!?\n]{0,30}(?:එවන්න|ගෙවන්න|දාන්න)|ගාස්තුවක්[^.!?\n]{0,20}ගෙවන්න|பணம்[^.!?\n]{0,30}(?:அனுப்ப|செலுத்த)|கட்டணம்[^.!?\n]{0,20}செலுத்த/],
  ['changed_account', /\b(?:new (?:bank )?account(?: number)?|account (?:number |details )?(?:has |have )?changed|changed (?:our|my) (?:bank )?account)\b|නව ගිණුම් අංක|புதிய கணக்கு எண்/],
  ['too_good_offer', /\b(?:you (?:have )?won|lottery|jackpot|claim your (?:prize|reward)|(?:part[- ]?time|online) job[^.!?\n]{0,50}(?:earn|daily|salary)|earn [^.!?\n]{0,25}(?:per day|daily)|guaranteed (?:returns?|profit|income)|double your money)\b|ඔබ දිනා|ත්‍යාගයක් දිනා|பரிசு வென்ற|நீங்கள் வென்ற/],
];

const DETAILS = /\b(?:send|share|tell|reply|give|enter|provide|confirm|submit|update|verify)\b[^.!?\n]{0,40}\b(?:card (?:number|details)|nic(?: number| copy)?|national id(?:entity)?(?: card)?|bank details|account (?:number|details)|date of birth|login details)\b|(?:කාඩ්පත් විස්තර|ජාතික හැඳුනුම්පත|ගිණුම් විස්තර)[^.!?\n]{0,30}(?:එවන්න|කියන්න|දෙන්න|ඇතුළත් කරන්න)|(?:அட்டை விவரங்கள்|அடையாள அட்டை|கணக்கு விவரங்கள்)[^.!?\n]{0,30}(?:அனுப்ப|சொல்ல|கொடு|உள்ளிட)/;

export function inspectText(text: string): FindingId[] {
  // Zero-width characters are used to slip past matching.
  const clean = text.normalize('NFC').toLowerCase().replace(/\u200b|\u200c|\u200d|\ufeff/g, '');
  const patterns = PATTERNS.map(([id, p]) => [id, new RegExp(p.source.replace(/\u200d/g, ''))] as const);
  const found = new Set<FindingId>(patterns.filter(([, p]) => p.test(clean)).map(([id]) => id));
  const requests = clean
    .split(/[.!?\n]+/)
    .map((sentence) => WARNINGS.reduce((s, w) => s.replace(w, ' '), sentence));
  if (requests.some((sentence) => CODE_WORD.test(sentence) && ASK.test(sentence))) found.add('code_request');
  const details = new RegExp(DETAILS.source.replace(/\u200d/g, ''));
  if (requests.some((sentence) => details.test(sentence))) found.add('details_request');
  return [...found];
}

/** Too short, or mostly in a script the rules cannot read. */
export function isReadable(text: string): boolean {
  const letters = text.match(/\p{L}/gu) ?? [];
  const supported = text.match(/[\p{Script=Latin}\p{Script=Sinhala}\p{Script=Tamil}]/gu)?.filter((c) => /\p{L}/u.test(c)) ?? [];
  return letters.length >= 12 && supported.length / letters.length >= 0.7;
}
