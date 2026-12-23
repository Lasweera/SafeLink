import { Text, t } from '../common/i18n';

export interface SignalDefinition {
  weight: number;
  /** A mandatory override: the result is critical whatever else was answered. */
  critical?: boolean;
  reason: Text;
}

// Weights are hypotheses to calibrate against a reviewed scenario corpus (spec 10.3).
export const SIGNALS = {
  code_disclosure: {
    weight: 80,
    critical: true,
    reason: t(
      'You are being asked for an OTP, PIN or password. These must never be given to another person.',
      'ඔබෙන් OTP, PIN හෝ මුරපදයක් ඉල්ලයි. මේවා වෙන කිසිවෙකුට නොදිය යුතුය.',
      'உங்களிடம் OTP, PIN அல்லது கடவுச்சொல் கேட்கப்படுகிறது. இவற்றை வேறு எவருக்கும் கொடுக்கக்கூடாது.',
    ),
  },
  coercive_remote_access: {
    weight: 80,
    critical: true,
    reason: t(
      'Someone who approached you wants to see or control your device.',
      'ඔබව සම්බන්ධ කරගත් කෙනෙකුට ඔබේ උපාංගය බැලීමට හෝ පාලනය කිරීමට අවශ්‍යයි.',
      'உங்களைத் தொடர்பு கொண்ட ஒருவர் உங்கள் சாதனத்தைப் பார்க்க அல்லது கட்டுப்படுத்த விரும்புகிறார்.',
    ),
  },
  remote_access: {
    weight: 40,
    reason: t(
      'Screen sharing or remote access can expose your accounts and messages.',
      'තිරය බෙදා ගැනීම හෝ දුරස්ථ ප්‍රවේශය ඔබේ ගිණුම් සහ පණිවිඩ හෙළි කළ හැක.',
      'திரைப் பகிர்வு அல்லது தொலை அணுகல் உங்கள் கணக்குகளையும் செய்திகளையும் வெளிப்படுத்தலாம்.',
    ),
  },
  changed_payment_details: {
    weight: 40,
    reason: t(
      'The payment details have changed. This is a common way to redirect money.',
      'ගෙවීම් විස්තර වෙනස් වී ඇත. මුදල් වෙනත් තැනකට හැරවීමට මෙය බහුලව භාවිත වේ.',
      'கட்டண விவரங்கள் மாறியுள்ளன. பணத்தைத் திசைதிருப்ப இது பொதுவான வழி.',
    ),
  },
  urgency: {
    weight: 30,
    reason: t(
      'You are being rushed or pressured. Pressure stops people from checking.',
      'ඔබව ඉක්මන් කරවයි හෝ පීඩනයට ලක් කරයි. පීඩනය නිසා පරීක්ෂා කිරීම මඟහැරේ.',
      'உங்களை அவசரப்படுத்துகிறார்கள். அழுத்தம் சரிபார்ப்பதைத் தடுக்கிறது.',
    ),
  },
  secrecy: {
    weight: 30,
    reason: t(
      'You were asked to keep this secret. This is a strong sign of manipulation.',
      'මෙය රහසක් ලෙස තබා ගන්නා ලෙස ඔබට කියා ඇත. මෙය රැවටීමේ ප්‍රබල ලකුණකි.',
      'இதை இரகசியமாக வைக்கச் சொல்லப்பட்டுள்ளது. இது ஏமாற்றுதலின் வலுவான அறிகுறி.',
    ),
  },
  sensitive_details: {
    weight: 30,
    reason: t(
      'The information requested could be used to impersonate you or take your money.',
      'ඉල්ලන තොරතුරු ඔබ ලෙස පෙනී සිටීමට හෝ ඔබේ මුදල් ගැනීමට භාවිත කළ හැක.',
      'கேட்கப்படும் தகவல் உங்களைப் போல நடிக்க அல்லது பணத்தை எடுக்கப் பயன்படலாம்.',
    ),
  },
  unexpected_contact: {
    weight: 20,
    reason: t(
      'You did not expect this request.',
      'මෙම ඉල්ලීම ඔබ බලාපොරොත්තු වූවක් නොවේ.',
      'இந்தக் கோரிக்கையை நீங்கள் எதிர்பார்க்கவில்லை.',
    ),
  },
  unverified_identity: {
    weight: 15,
    reason: t(
      'You have not checked who is asking through a contact you already trusted.',
      'ඔබ කලින් විශ්වාස කළ සම්බන්ධතාවක් හරහා ඉල්ලන්නා කවුදැයි තහවුරු කර නැත.',
      'நீங்கள் ஏற்கனவே நம்பும் தொடர்பு மூலம் கேட்பவர் யார் என்று சரிபார்க்கவில்லை.',
    ),
  },
  identity_mismatch: {
    weight: 40,
    reason: t(
      'When you checked, the details did not match.',
      'ඔබ පරීක්ෂා කළ විට විස්තර නොගැළපුණි.',
      'நீங்கள் சரிபார்த்தபோது விவரங்கள் பொருந்தவில்லை.',
    ),
  },
  independently_verified: {
    // Lowers the score but is never proof of safety.
    weight: -15,
    reason: t(
      'You checked through a contact you already had. This helps, but does not guarantee safety.',
      'ඔබ සතුව තිබූ සම්බන්ධතාවක් හරහා පරීක්ෂා කළා. මෙය උපකාරී වුවත් ආරක්ෂාව සහතික නොකරයි.',
      'ஏற்கனவே இருந்த தொடர்பு மூலம் சரிபார்த்தீர்கள். இது உதவும், ஆனால் பாதுகாப்பை உறுதி செய்யாது.',
    ),
  },
} satisfies Record<string, SignalDefinition>;

export type SignalId = keyof typeof SIGNALS;
