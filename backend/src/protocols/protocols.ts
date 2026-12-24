import { Text, t } from '../common/i18n';
import type { SignalId } from '../risk-engine/signals';

export const PROTOCOL_VERSION = '1.1.0';

export interface Option {
  id: string;
  label: Text;
  signals: SignalId[];
  /** The user does not know. Counted as missing evidence, never as reassurance. */
  unsure?: boolean;
}
export interface Question {
  id: string;
  text: Text;
  options: Option[];
}
export interface Protocol {
  action: ActionId;
  title: Text;
  questions: Question[];
}

export const ACTIONS = [
  'send_money',
  'share_code',
  'install_app',
  'share_screen',
  'share_details',
  'something_else',
  // For businesses; the app lists it apart from the six everyday actions.
  'payment_change',
] as const;
export type ActionId = (typeof ACTIONS)[number];

const opt = (id: string, label: Text, ...signals: SignalId[]): Option => ({ id, label, signals });
const yes = t('Yes', 'ඔව්', 'ஆம்');
const no = t('No', 'නැහැ', 'இல்லை');
const notSure: Option = {
  id: 'not_sure',
  label: t('I am not sure', 'මට විශ්වාස නැහැ', 'எனக்குத் தெரியவில்லை'),
  signals: [],
  unsure: true,
};
const yesNo = (id: string, text: Text, ...signals: SignalId[]): Question => ({
  id,
  text,
  options: [opt('yes', yes, ...signals), opt('no', no), notSure],
});

const initiator: Question = {
  id: 'initiator',
  text: t('Who started this?', 'මෙය ආරම්භ කළේ කවුද?', 'இதைத் தொடங்கியது யார்?'),
  options: [
    opt('me', t('I did, and I expected it', 'මම, මම එය බලාපොරොත්තු වුණා', 'நான், இதை எதிர்பார்த்தேன்')),
    opt(
      'them',
      t('Someone contacted me unexpectedly', 'කෙනෙක් අනපේක්ෂිතව මාව සම්බන්ධ කරගත්තා', 'ஒருவர் எதிர்பாராமல் என்னைத் தொடர்பு கொண்டார்'),
      'unexpected_contact',
    ),
    notSure,
  ],
};
const urgency = yesNo(
  'urgency',
  t('Are you being rushed, threatened or told it must happen now?', 'ඔබව ඉක්මන් කරනවාද, තර්ජනය කරනවාද, නැතිනම් දැන්ම කළ යුතු යැයි කියනවාද?', 'உங்களை அவசரப்படுத்துகிறார்களா, மிரட்டுகிறார்களா அல்லது இப்போதே செய்ய வேண்டும் என்கிறார்களா?'),
  'urgency',
);
const secrecy = yesNo(
  'secrecy',
  t('Were you asked to keep it secret?', 'එය රහසක් ලෙස තබා ගන්නා ලෙස කීවාද?', 'இதை இரகசியமாக வைக்கச் சொன்னார்களா?'),
  'secrecy',
);
const verification: Question = {
  id: 'verification',
  text: t(
    'Have you checked using a number or website you already had?',
    'ඔබ සතුව කලින් තිබූ අංකයක් හෝ වෙබ් අඩවියක් භාවිත කර පරීක්ෂා කළාද?',
    'ஏற்கனவே உங்களிடம் இருந்த எண் அல்லது இணையதளம் மூலம் சரிபார்த்தீர்களா?',
  ),
  options: [
    opt('confirmed', t('Yes, and it was confirmed', 'ඔව්, තහවුරු වුණා', 'ஆம், உறுதிப்படுத்தப்பட்டது'), 'independently_verified'),
    opt('mismatch', t('Yes, but something did not match', 'ඔව්, නමුත් යමක් නොගැළපුණා', 'ஆம், ஆனால் ஏதோ பொருந்தவில்லை'), 'identity_mismatch'),
    opt('no', t('No, or only using details they gave me', 'නැහැ, නැතිනම් ඔවුන් දුන් විස්තර පමණයි', 'இல்லை, அல்லது அவர்கள் தந்த விவரங்கள் மட்டும்'), 'unverified_identity'),
    notSure,
  ],
};
const askedForCode = yesNo(
  'asked_for_code',
  t('Have they also asked for an OTP, PIN or password?', 'ඔවුන් OTP, PIN හෝ මුරපදයක්ද ඉල්ලුවාද?', 'OTP, PIN அல்லது கடவுச்சொல்லையும் கேட்டார்களா?'),
  'code_disclosure',
);

export const PROTOCOLS: Protocol[] = [
  {
    action: 'send_money',
    title: t('Send money', 'මුදල් යැවීම', 'பணம் அனுப்ப'),
    questions: [
      initiator,
      urgency,
      secrecy,
      yesNo('details_changed', t('Have the account or payment details changed?', 'ගිණුම් හෝ ගෙවීම් විස්තර වෙනස් වී තිබේද?', 'கணக்கு அல்லது கட்டண விவரங்கள் மாறியுள்ளனவா?'), 'changed_payment_details'),
      askedForCode,
      verification,
    ],
  },
  {
    action: 'share_code',
    title: t('Share a code', 'කේතයක් බෙදා ගැනීම', 'குறியீட்டைப் பகிர'),
    questions: [
      {
        id: 'code_type',
        // The user names the kind of code only. SafeLink never asks for the code itself.
        text: t('What kind of code is it? Do not type the code here.', 'එය කුමන වර්ගයේ කේතයක්ද? කේතය මෙහි ටයිප් නොකරන්න.', 'இது எந்த வகைக் குறியீடு? குறியீட்டை இங்கே தட்டச்சு செய்ய வேண்டாம்.'),
        options: [
          opt('secret', t('OTP, PIN or password', 'OTP, PIN හෝ මුරපදය', 'OTP, PIN அல்லது கடவுச்சொல்'), 'code_disclosure'),
          opt('other', t('Something else, such as a parcel tracking number', 'පාර්සල් ලුහුබැඳීමේ අංකයක් වැනි වෙනත් දෙයක්', 'பார்சல் கண்காணிப்பு எண் போன்ற வேறொன்று')),
          { ...notSure, signals: ['sensitive_details'] },
        ],
      },
      initiator,
      urgency,
      verification,
    ],
  },
  {
    action: 'install_app',
    title: t('Install an app', 'යෙදුමක් ස්ථාපනය', 'செயலியை நிறுவ'),
    questions: [
      {
        id: 'source',
        text: t('Why are you installing it?', 'ඔබ එය ස්ථාපනය කරන්නේ ඇයි?', 'ஏன் இதை நிறுவுகிறீர்கள்?'),
        options: [
          opt('own_choice', t('My own choice, from the official app store', 'මගේම තීරණයක්, නිල යෙදුම් ගබඩාවෙන්', 'என் சொந்த விருப்பம், அதிகாரப்பூர்வ ஆப் ஸ்டோரிலிருந்து')),
          opt('asked', t('Someone asked me to, or sent me a link or file', 'කෙනෙක් ඉල්ලුවා, නැතිනම් ලින්ක් හෝ ගොනුවක් එව්වා', 'ஒருவர் கேட்டார் அல்லது இணைப்பு அல்லது கோப்பை அனுப்பினார்'), 'unexpected_contact', 'unverified_identity'),
          notSure,
        ],
      },
      yesNo('gives_control', t('Would it let someone else see or control your screen?', 'එමඟින් වෙන කෙනෙකුට ඔබේ තිරය බැලීමට හෝ පාලනය කිරීමට හැකිද?', 'இது வேறொருவர் உங்கள் திரையைப் பார்க்க அல்லது கட்டுப்படுத்த அனுமதிக்குமா?'), 'remote_access'),
      urgency,
      secrecy,
    ],
  },
  {
    action: 'share_screen',
    title: t('Share my screen', 'මගේ තිරය බෙදා ගැනීම', 'என் திரையைப் பகிர'),
    questions: [
      {
        id: 'requester',
        text: t('Who wants to see your screen?', 'ඔබේ තිරය බැලීමට අවශ්‍ය කාටද?', 'உங்கள் திரையைப் பார்க்க விரும்புவது யார்?'),
        options: [
          opt('known', t('Someone I know well and contacted myself', 'මා හොඳින් දන්නා, මා විසින්ම සම්බන්ධ කරගත් කෙනෙක්', 'எனக்கு நன்கு தெரிந்த, நானே தொடர்பு கொண்டவர்'), 'remote_access'),
          opt('approached', t('Someone who contacted me, such as a caller offering help', 'මාව සම්බන්ධ කරගත් කෙනෙක්, උදා. උදව් දෙන්නම් කියා ගත් ඇමතුමක්', 'என்னைத் தொடர்பு கொண்டவர், உதவுவதாக அழைத்தவர் போன்று'), 'coercive_remote_access', 'unexpected_contact'),
          { ...notSure, signals: ['remote_access'] },
        ],
      },
      urgency,
      secrecy,
      verification,
    ],
  },
  {
    action: 'share_details',
    title: t('Share my details', 'මගේ විස්තර බෙදා ගැනීම', 'என் விவரங்களைப் பகிர'),
    questions: [
      {
        id: 'details_type',
        text: t('What are you being asked to share? Do not type it here.', 'ඔබෙන් බෙදා ගැනීමට ඉල්ලන්නේ කුමක්ද? එය මෙහි ටයිප් නොකරන්න.', 'எதைப் பகிரக் கேட்கிறார்கள்? அதை இங்கே தட்டச்சு செய்ய வேண்டாம்.'),
        options: [
          opt('secret', t('OTP, PIN or password', 'OTP, PIN හෝ මුරපදය', 'OTP, PIN அல்லது கடவுச்சொல்'), 'code_disclosure'),
          opt('identity', t('ID card, bank or card details', 'හැඳුනුම්පත, බැංකු හෝ කාඩ්පත් විස්තර', 'அடையாள அட்டை, வங்கி அல்லது அட்டை விவரங்கள்'), 'sensitive_details'),
          opt('basic', t('Only my name or general contact details', 'මගේ නම හෝ සාමාන්‍ය සම්බන්ධතා විස්තර පමණයි', 'என் பெயர் அல்லது பொதுவான தொடர்பு விவரங்கள் மட்டும்')),
          notSure,
        ],
      },
      initiator,
      urgency,
      verification,
    ],
  },
  {
    action: 'something_else',
    title: t('Something else', 'වෙනත් දෙයක්', 'வேறு ஏதாவது'),
    questions: [
      {
        id: 'request',
        text: t('What are you being asked to do?', 'ඔබට කිරීමට කියන්නේ කුමක්ද?', 'என்ன செய்யச் சொல்கிறார்கள்?'),
        options: [
          opt('money', t('Pay or send money', 'මුදල් ගෙවීමට හෝ යැවීමට', 'பணம் செலுத்த அல்லது அனுப்ப')),
          opt('code', t('Give an OTP, PIN or password', 'OTP, PIN හෝ මුරපදයක් දීමට', 'OTP, PIN அல்லது கடவுச்சொல் தர'), 'code_disclosure'),
          opt('remote', t('Let someone into my device', 'මගේ උපාංගයට කෙනෙකුට ඇතුළු වීමට ඉඩ දීමට', 'என் சாதனத்தை ஒருவர் அணுக அனுமதிக்க'), 'remote_access'),
          opt('other', t('Something different', 'වෙනත් දෙයක්', 'வேறொன்று')),
          notSure,
        ],
      },
      initiator,
      urgency,
      secrecy,
      verification,
    ],
  },
  {
    action: 'payment_change',
    title: t('A supplier changed payment details', 'සැපයුම්කරුවෙකු ගෙවීම් විස්තර වෙනස් කළා', 'ஒரு வழங்குநர் கட்டண விவரங்களை மாற்றினார்'),
    questions: [
      yesNo('details_changed', t('Does the invoice or message give a new bank account or payment method?', 'ඉන්වොයිසියේ හෝ පණිවිඩයේ නව බැංකු ගිණුමක් හෝ ගෙවීම් ක්‍රමයක් තිබේද?', 'விலைப்பட்டியல் அல்லது செய்தியில் புதிய வங்கிக் கணக்கு அல்லது கட்டண முறை உள்ளதா?'), 'changed_payment_details'),
      {
        id: 'channel',
        text: t('How did the change reach you?', 'වෙනස ඔබට ලැබුණේ කෙසේද?', 'மாற்றம் உங்களுக்கு எப்படி வந்தது?'),
        options: [
          opt('usual', t('Through the usual contact, as part of normal business', 'සාමාන්‍ය ව්‍යාපාර කටයුතු ලෙස සුපුරුදු සම්බන්ධතාවයෙන්', 'வழக்கமான தொடர்பு மூலம், இயல்பான வணிகத்தில்')),
          opt('new', t('From a new or slightly different email, number or person', 'නව හෝ මඳක් වෙනස් විද්‍යුත් තැපෑලකින්, අංකයකින් හෝ පුද්ගලයෙකුගෙන්', 'புதிய அல்லது சற்று வேறுபட்ட மின்னஞ்சல், எண் அல்லது நபரிடமிருந்து'), 'unexpected_contact', 'identity_mismatch'),
          notSure,
        ],
      },
      urgency,
      secrecy,
      verification,
    ],
  },
];

export const findProtocol = (action: string): Protocol | undefined =>
  PROTOCOLS.find((p) => p.action === action);
