import { Text, t } from '../common/i18n';

export interface FindingDefinition {
  weight: number;
  critical?: boolean;
  reason: Text;
  /** The Safe Action check that matches this kind of request. */
  action?: string;
}

// Weights are unvalidated hypotheses, like the protocol signal weights.
export const FINDINGS = {
  code_request: {
    weight: 80, critical: true, action: 'share_code',
    reason: t('It asks you to give an OTP, PIN or password.', 'එය ඔබෙන් OTP, PIN හෝ මුරපදයක් ඉල්ලයි.', 'இது உங்களிடம் OTP, PIN அல்லது கடவுச்சொல்லைக் கேட்கிறது.'),
  },
  known_indicator: {
    weight: 60,
    reason: t('The link is on a list of known harmful sites.', 'ලින්ක් එක දන්නා හානිකර අඩවි ලැයිස්තුවක ඇත.', 'இந்த இணைப்பு அறியப்பட்ட தீங்கான தளங்களின் பட்டியலில் உள்ளது.'),
  },
  remote_access_app: {
    weight: 50, action: 'share_screen',
    reason: t('It mentions screen sharing or a remote-control app.', 'එහි තිරය බෙදා ගැනීම හෝ දුරස්ථ පාලන යෙදුමක් සඳහන් වේ.', 'இது திரைப் பகிர்வு அல்லது தொலைக் கட்டுப்பாட்டுச் செயலியைக் குறிப்பிடுகிறது.'),
  },
  app_download: {
    weight: 50, action: 'install_app',
    reason: t('The link downloads an app or program directly.', 'ලින්ක් එක යෙදුමක් හෝ වැඩසටහනක් කෙලින්ම බාගත කරයි.', 'இந்த இணைப்பு ஒரு செயலி அல்லது நிரலை நேரடியாகப் பதிவிறக்குகிறது.'),
  },
  disguised_link: {
    weight: 40,
    reason: t('The link address is disguised, so it may not go where it appears to.', 'ලින්ක් ලිපිනය වෙස්වළාගෙන ඇති බැවින් එය පෙනෙන තැනට නොයා හැක.', 'இணைப்பு முகவரி மறைக்கப்பட்டுள்ளது, அது தோன்றும் இடத்திற்குச் செல்லாமல் இருக்கலாம்.'),
  },
  numeric_address: {
    weight: 40,
    reason: t('The link uses a number instead of a website name.', 'ලින්ක් එක වෙබ් අඩවි නමක් වෙනුවට අංකයක් භාවිත කරයි.', 'இணைப்பு இணையதளப் பெயருக்குப் பதிலாக எண்ணைப் பயன்படுத்துகிறது.'),
  },
  secrecy: {
    weight: 30,
    reason: t('It asks you to keep this secret.', 'එය රහසක් ලෙස තබා ගන්නා ලෙස ඉල්ලයි.', 'இதை இரகசியமாக வைக்கச் சொல்கிறது.'),
  },
  payment_request: {
    weight: 30, action: 'send_money',
    reason: t('It asks you to pay or send money.', 'එය මුදල් ගෙවීමට හෝ යැවීමට ඉල්ලයි.', 'இது பணம் செலுத்த அல்லது அனுப்பக் கேட்கிறது.'),
  },
  changed_account: {
    weight: 40, action: 'send_money',
    reason: t('It says payment or account details have changed.', 'ගෙවීම් හෝ ගිණුම් විස්තර වෙනස් වූ බව එහි කියයි.', 'கட்டணம் அல்லது கணக்கு விவரங்கள் மாறியதாகக் கூறுகிறது.'),
  },
  details_request: {
    weight: 40, action: 'share_details',
    reason: t('It asks for your card, bank or identity details.', 'එය ඔබේ කාඩ්පත්, බැංකු හෝ හැඳුනුම් විස්තර ඉල්ලයි.', 'இது உங்கள் அட்டை, வங்கி அல்லது அடையாள விவரங்களைக் கேட்கிறது.'),
  },
  too_good_offer: {
    weight: 30,
    reason: t('It offers a prize, easy job or guaranteed earnings.', 'එය ත්‍යාගයක්, පහසු රැකියාවක් හෝ සහතික ආදායමක් පොරොන්දු වේ.', 'பரிசு, எளிதான வேலை அல்லது உறுதியான வருமானம் தருவதாகக் கூறுகிறது.'),
  },
  lookalike_domain: {
    weight: 50,
    reason: t('The website name looks like a well-known organisation, but it is not an address we know for it.', 'වෙබ් අඩවි නම ප්‍රසිද්ධ ආයතනයක නමට සමානය, නමුත් එය අප දන්නා එම ආයතනයේ ලිපිනයක් නොවේ.', 'இணையதளப் பெயர் நன்கு அறியப்பட்ட நிறுவனத்தைப் போலத் தெரிகிறது, ஆனால் அது அந்நிறுவனத்தின் நாங்கள் அறிந்த முகவரி அல்ல.'),
  },
  urgency: {
    weight: 30,
    reason: t('It pressures you to act quickly.', 'ඉක්මනින් ක්‍රියා කිරීමට එය ඔබට පීඩනය කරයි.', 'விரைவாகச் செயல்பட உங்களை அழுத்துகிறது.'),
  },
  shortened_link: {
    weight: 25,
    reason: t('A shortened link hides where it really goes.', 'කෙටි කළ ලින්ක් එකක් එය සැබවින්ම යන තැන සඟවයි.', 'சுருக்கப்பட்ட இணைப்பு அது உண்மையில் செல்லும் இடத்தை மறைக்கிறது.'),
  },
  insecure_link: {
    weight: 15,
    reason: t('The link does not use a secure (https) connection.', 'ලින්ක් එක ආරක්ෂිත (https) සම්බන්ධතාවක් භාවිත නොකරයි.', 'இணைப்பு பாதுகாப்பான (https) தொடர்பைப் பயன்படுத்தவில்லை.'),
  },
} satisfies Record<string, FindingDefinition>;

export type FindingId = keyof typeof FINDINGS;
