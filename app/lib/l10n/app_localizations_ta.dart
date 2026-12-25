// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Tamil (`ta`).
class AppLocalizationsTa extends AppLocalizations {
  AppLocalizationsTa([String locale = 'ta']) : super(locale);

  @override
  String get appName => 'SafeLink';

  @override
  String get tagline =>
      'யாரை நம்புவது, எப்போது நிறுத்துவது, என்ன செய்வது என்று அறியுங்கள்.';

  @override
  String get welcomeBody =>
      'பணம் அனுப்பும், குறியீட்டைப் பகிரும் அல்லது அணுகல் தரும் முன் நின்று சரிபார்க்க SafeLink உதவுகிறது. இது மோசடிகளைத் தடுக்கவோ எதுவும் பாதுகாப்பானது என உறுதி செய்யவோ முடியாது.';

  @override
  String get getStarted => 'தொடங்குங்கள்';

  @override
  String get chooseLanguage => 'உங்கள் மொழியைத் தேர்ந்தெடுங்கள்';

  @override
  String get continueLabel => 'தொடரவும்';

  @override
  String get tabHome => 'முகப்பு';

  @override
  String get tabCheck => 'சரிபார்';

  @override
  String get tabCircle => 'வட்டம்';

  @override
  String get tabLearn => 'கற்றல்';

  @override
  String get tabProfile => 'சுயவிவரம்';

  @override
  String get prompt => 'நீங்கள் என்ன செய்யப் போகிறீர்கள்?';

  @override
  String get capabilityTitle => 'இந்தச் சாதனத்தில் SafeLink செய்யக்கூடியவை';

  @override
  String get capabilityActive =>
      'உள்ளவை: வழிகாட்டப்பட்ட பாதுகாப்புச் சோதனைகள், செய்தி, இணைப்பு, திரைப்பிடிப்புச் சோதனைகள், நம்பிக்கை வட்டம், பாடங்கள், இணையமின்றி மீட்புப் படிகள்.';

  @override
  String get capabilityInactive =>
      'கிடைக்காதவை: அழைப்பு அல்லது SMS பாதுகாப்பு. SafeLink உங்கள் அழைப்புகள், செய்திகள் அல்லது பிற செயலிகளைக் கண்காணிப்பதில்லை.';

  @override
  String get somethingHappened => 'ஏற்கனவே ஏதாவது நடந்துவிட்டதா?';

  @override
  String get getRecoverySteps => 'மீட்புப் படிகளைப் பெறுங்கள்';

  @override
  String get drafts => 'இன்னும் பகுப்பாய்வு செய்யப்படவில்லை';

  @override
  String get draftBody =>
      'இந்தச் சோதனை உங்கள் தொலைபேசியில் சேமிக்கப்பட்டுள்ளது, இன்னும் பகுப்பாய்வு செய்யப்படவில்லை. அதுவரை எந்தக் குறியீட்டையும் பகிரவோ, பணம் அனுப்பவோ, திரையைப் பகிரவோ, கேட்கப்பட்ட எதையும் நிறுவவோ வேண்டாம்.';

  @override
  String get analyseNow => 'அனுப்பிப் பகுப்பாய்வு செய்';

  @override
  String get deleteLabel => 'நீக்கு';

  @override
  String questionProgress(int current, int total) {
    return 'கேள்வி $current / $total';
  }

  @override
  String get back => 'பின்செல்';

  @override
  String get resultWhy => 'ஏன்';

  @override
  String get resultNow => 'இப்போது செய்ய வேண்டியது';

  @override
  String get resultDoNot => 'செய்யக்கூடாதவை';

  @override
  String get resultVerify => 'எப்படிச் சரிபார்ப்பது';

  @override
  String get resultLimits => 'இந்த முடிவால் சொல்ல முடியாதவை';

  @override
  String get done => 'முடிந்தது';

  @override
  String get signIn => 'உள்நுழை';

  @override
  String get createAccount => 'கணக்கை உருவாக்கு';

  @override
  String get signOut => 'வெளியேறு';

  @override
  String get signInToAnalyse =>
      'உங்கள் பதில்களைப் பகுப்பாய்வு செய்ய உள்நுழையுங்கள். உங்கள் சோதனை சேமிக்கப்பட்டுள்ளது.';

  @override
  String get email => 'மின்னஞ்சல் அல்லது கைப்பேசி எண்';

  @override
  String get password => 'கடவுச்சொல் (குறைந்தது 10 எழுத்துகள்)';

  @override
  String get verificationCode => 'நாங்கள் அனுப்பிய 6 இலக்கக் குறியீடு';

  @override
  String get verify => 'சரிபார்';

  @override
  String get privacyNotice =>
      'SafeLink உங்கள் மின்னஞ்சல் முகவரி அல்லது கைப்பேசி எண்ணையும் நீங்கள் அனுப்பும் சோதனைப் பதில்களையும் 90 நாட்கள் வரை சேமிக்கிறது. செய்திகள், இணைப்புகளுக்கு முடிவையும் எச்சரிக்கை அறிகுறிகளையும் மட்டுமே வைத்திருக்கும், உரையை அல்ல. சுயவிவரத்தில் உங்கள் தரவு அல்லது கணக்கை நீக்கலாம்.';

  @override
  String get errorFields => 'விவரங்களைச் சரிபார்த்து மீண்டும் முயலுங்கள்.';

  @override
  String get errorOffline =>
      'SafeLink-ஐத் தொடர்பு கொள்ள முடியவில்லை. இணைப்பைச் சரிபார்த்து மீண்டும் முயலுங்கள்.';

  @override
  String get errorOutdated =>
      'இந்தக் கேள்விகள் மாறியுள்ளன. செயலியைப் புதுப்பிக்கவும்.';

  @override
  String get whatHappened => 'என்ன நடந்தது?';

  @override
  String get recoveryNote =>
      'SafeLink பணம் செலுத்துவதை மீட்கவோ மீட்சியை உறுதியளிக்கவோ முடியாது. காப்புப்பிரதியை இயக்காவிட்டால் உங்கள் முன்னேற்றம் இந்தத் தொலைபேசியிலேயே இருக்கும்.';

  @override
  String get language => 'மொழி';

  @override
  String get devices => 'உள்நுழைந்த சாதனங்கள்';

  @override
  String get thisDevice => 'இந்தச் சாதனம்';

  @override
  String get remove => 'அகற்று';

  @override
  String get confirmRemove => 'இந்தச் சாதனத்தை வெளியேற்றவா?';

  @override
  String get cancel => 'ரத்து';

  @override
  String get checkSuspicious => 'செய்தி அல்லது இணைப்பைச் சரிபார்';

  @override
  String get pasteHere => 'செய்தி அல்லது இணைப்பை இங்கே ஒட்டவும்';

  @override
  String get pasteButton => 'ஒட்டு';

  @override
  String get previewTitle => 'அனுப்பப்படுவது இதுதான்';

  @override
  String get previewNote =>
      'நீண்ட எண்கள் முதலில் மறைக்கப்படும். SafeLink சொற்களையும் இணைப்புகளின் அமைப்பையும் சரிபார்க்கிறது. இணைப்புகளைத் திறக்காது, உரையைச் சேமிக்காது.';

  @override
  String get previewButton => 'முன்னோட்டம்';

  @override
  String get analyseButton => 'பகுப்பாய்வு செய்';

  @override
  String get editButton => 'திருத்து';

  @override
  String get checking => 'சொற்களையும் இணைப்புகளையும் சரிபார்க்கிறது…';

  @override
  String get signInForAnalysis =>
      'இதைப் பகுப்பாய்வு செய்ய உள்நுழையுங்கள். எதுவும் அனுப்பப்படவில்லை.';

  @override
  String get confirmedTitle => 'அச்சுறுத்தல் பட்டியலால் உறுதிசெய்யப்பட்டவை';

  @override
  String get suspiciousTitle => 'எச்சரிக்கை அறிகுறிகள்';

  @override
  String get unknownTitle => 'தெரியாதவை';

  @override
  String listedBy(String source, String date) {
    return '$source, சரிபார்த்தது $date';
  }

  @override
  String get startCheck => 'இதைப் பற்றிய கேள்விகளுக்குப் பதிலளிக்கவும்';

  @override
  String get wasThisHelpful => 'இந்த முடிவு சரியானதா?';

  @override
  String get feedbackYes => 'சரியாகத் தெரிகிறது';

  @override
  String get feedbackNo => 'தவறாகத் தெரிகிறது';

  @override
  String get thanks => 'நன்றி.';

  @override
  String get circleIntro =>
      'உங்கள் வட்டத்தில் உள்ளவர்களால் உங்கள் சோதனைகளைப் பார்க்க முடியாது. முன்னோட்டம் பார்த்த பிறகு நீங்கள் பகிரத் தேர்ந்தெடுப்பதை மட்டுமே பார்ப்பார்கள். எப்போது வேண்டுமானாலும் பகிர்வை நிறுத்தலாம்.';

  @override
  String get signInForCircle =>
      'நம்பிக்கை வட்டத்தைப் பயன்படுத்த உள்நுழையுங்கள்.';

  @override
  String get sharedWithMe => 'என்னுடன் பகிரப்பட்டவை';

  @override
  String get sharedByMe => 'நான் பகிர்ந்தவை';

  @override
  String get myCircles => 'என் வட்டங்கள்';

  @override
  String get createCircle => 'வட்டத்தை உருவாக்கு';

  @override
  String get joinCircle => 'குறியீட்டுடன் சேர்';

  @override
  String get circleName => 'வட்டத்தின் பெயர்';

  @override
  String get yourName => 'உறுப்பினர்கள் பார்க்கும் உங்கள் பெயர்';

  @override
  String get invite => 'ஒருவரை அழைக்கவும்';

  @override
  String get inviteExplain =>
      'நீங்கள் அழைக்க நினைப்பவருக்கு மட்டும் இந்தக் குறியீட்டைக் கொடுங்கள். ஒருமுறை மட்டுமே செயல்படும், 7 நாட்களில் காலாவதியாகும்.';

  @override
  String get copy => 'நகலெடு';

  @override
  String get close => 'மூடு';

  @override
  String get invitationCode => 'அழைப்புக் குறியீடு';

  @override
  String get checkCode => 'குறியீட்டைச் சரிபார்';

  @override
  String invitedBy(String name, String email, String circle) {
    return '$name ($email) உங்களை “$circle” வட்டத்திற்கு அழைத்துள்ளார்.';
  }

  @override
  String get joinExplain =>
      'இவரைத் தெரிந்தால் மட்டுமே சேருங்கள். உறுப்பினர்கள் உங்கள் பெயரையும் பகுதி மறைக்கப்பட்ட மின்னஞ்சலையும் பார்ப்பார்கள். சேர்வதால் யாரும் உங்கள் சோதனைகளைப் பார்க்க முடியாது.';

  @override
  String get accept => 'சேர்';

  @override
  String get decline => 'நிராகரி';

  @override
  String get codeInvalid => 'இந்தக் குறியீடு செல்லாது. புதியதைக் கேளுங்கள்.';

  @override
  String get organizer => 'ஒருங்கிணைப்பாளர்';

  @override
  String get you => 'நீங்கள்';

  @override
  String removeMember(String name) {
    return '$name ஐ அகற்றவா? இந்த வட்டத்தில் பகிர்ந்தவற்றுக்கான அணுகலை அவர் இழப்பார்.';
  }

  @override
  String get leaveCircle => 'வட்டத்திலிருந்து வெளியேறு';

  @override
  String get deleteCircle => 'வட்டத்தை நீக்கு';

  @override
  String get confirmCircle => 'இந்த வட்டத்தில் பகிர்வு முடிவடையும். தொடரவா?';

  @override
  String get askSomeone => 'நான் நம்பும் ஒருவரிடம் கேள்';

  @override
  String get needMember =>
      'பகிர, முதலில் வட்டம் தாவலில் ஒரு வட்டத்தை உருவாக்கி ஒருவரை அழைக்கவும்.';

  @override
  String get shareWith => 'யார் பார்க்க வேண்டும்?';

  @override
  String get shareWhat => 'அவர்கள் என்ன பார்க்க வேண்டும்?';

  @override
  String get scopeSummary => 'சுருக்கம் மட்டும்';

  @override
  String get scopeAnswers => 'சுருக்கமும் நான் தேர்ந்தெடுக்கும் பதில்களும்';

  @override
  String get scopeFull => 'முழுச் சோதனை: எல்லாப் பதில்களும் காரணங்களும்';

  @override
  String get howLong => 'எவ்வளவு காலம்?';

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count நாட்கள்',
      one: '1 நாள்',
    );
    return '$_temp0';
  }

  @override
  String get theyWillSee => 'அவர்கள் பார்ப்பது சரியாக இதுதான்:';

  @override
  String get revokeExplain =>
      'எப்போது வேண்டுமானாலும் பகிர்வை நிறுத்தலாம். பிறகு அவர்களால் திறக்க முடியாது, ஆனால் பார்த்ததை நினைவில் வைத்திருக்கலாம் அல்லது நகலெடுத்திருக்கலாம்.';

  @override
  String get send => 'பகிர்';

  @override
  String get advice => 'ஆலோசனை';

  @override
  String get verdictStop => 'தொடர வேண்டாம்';

  @override
  String get verdictVerify => 'முதலில் சரிபார்';

  @override
  String get verdictComment => 'கருத்து மட்டும்';

  @override
  String get message =>
      'செய்தி (விருப்பம்). குறியீடுகள் அல்லது கடவுச்சொற்களைச் சேர்க்க வேண்டாம்.';

  @override
  String get reply => 'ஆலோசனையை அனுப்பு';

  @override
  String get stopSharing => 'பகிர்வை நிறுத்து';

  @override
  String get statusActive => 'பகிரப்பட்டுள்ளது';

  @override
  String get statusRevoked => 'பகிர்வு நிறுத்தப்பட்டது';

  @override
  String get statusExpired => 'காலாவதியானது';

  @override
  String get unavailable => 'இது இனி கிடைக்காது.';

  @override
  String get nothingHere => 'இன்னும் எதுவும் இல்லை.';

  @override
  String get refresh => 'புதுப்பி';

  @override
  String get goToCircle => 'வட்டத்திற்குச் செல்';

  @override
  String get forgotPassword => 'கடவுச்சொல் மறந்துவிட்டதா?';

  @override
  String get resetPassword => 'கடவுச்சொல்லை மீட்டமை';

  @override
  String get sendCode => 'குறியீட்டை அனுப்பு';

  @override
  String get newPassword => 'புதிய கடவுச்சொல் (குறைந்தது 10 எழுத்துகள்)';

  @override
  String get passwordChanged =>
      'கடவுச்சொல் மாற்றப்பட்டது. புதியதைக் கொண்டு உள்நுழையுங்கள்.';

  @override
  String get securityCentre => 'பாதுகாப்பு';

  @override
  String get appLock => 'செயலிப் பூட்டு';

  @override
  String get appLockExplain =>
      'SafeLink ஐத் திறக்க கைரேகை, முகம் அல்லது திரைப் பூட்டைக் கேள். இது இந்தத் தொலைபேசியை மட்டுமே பாதுகாக்கும்; கடவுச்சொல்லுக்கு மாற்றாகாது.';

  @override
  String get appLockUnavailable =>
      'முதலில் இந்தச் சாதனத்தில் திரைப் பூட்டை அமைக்கவும்.';

  @override
  String get unlock => 'திற';

  @override
  String get locked => 'SafeLink பூட்டப்பட்டுள்ளது';

  @override
  String get signOutOthers => 'பிற சாதனங்கள் அனைத்தையும் வெளியேற்று';

  @override
  String get recentActivity => 'சமீபத்திய பாதுகாப்புச் செயல்பாடு';

  @override
  String get eventSignedIn => 'உள்நுழைவு';

  @override
  String get eventReuse =>
      'பயன்படுத்திய உள்நுழைவு டோக்கன் மீண்டும் வந்தது. அந்தச் சாதனம் வெளியேற்றப்பட்டது.';

  @override
  String get eventReset => 'கடவுச்சொல் மீட்டமைக்கப்பட்டது';

  @override
  String get eventSignedOutOthers => 'பிற சாதனங்கள் வெளியேற்றப்பட்டன';

  @override
  String get privacyCentre => 'தனியுரிமையும் தரவும்';

  @override
  String get retentionExplain =>
      'சோதனைகள் 90 நாட்களுக்குப் பிறகு நீக்கப்படும். பகிர்ந்த மதிப்பாய்வுகள் 7 நாட்களுக்குள் காலாவதியானதும் நீக்கப்படும். காப்புப்பிரதிகள் அழிய அதிக நேரமாகலாம்.';

  @override
  String get keepHistory => 'என் வரலாற்றை வைத்திரு';

  @override
  String get keepHistoryOff =>
      'அணைத்தால், சோதனைகள் ஒரு நாளுக்குப் பிறகு நீக்கப்படும்.';

  @override
  String get recentChecks => 'சமீபத்திய சோதனைகள்';

  @override
  String get deleteCheck =>
      'இந்தச் சோதனையை நீக்கவா? அதிலிருந்து பகிர்ந்தவையும் நீங்கும்.';

  @override
  String get exportData => 'என் தரவை நகலெடு';

  @override
  String get exportDone =>
      'உங்கள் தரவு நகலெடுக்கப்பட்டது. அது தனிப்பட்டது: நம்பும் இடத்தில் மட்டும் ஒட்டவும்.';

  @override
  String get deleteAccount => 'என் கணக்கை நீக்கு';

  @override
  String get deleteAccountExplain =>
      'இது உங்கள் கணக்கு, சோதனைகள், பகிர்வுகளை உடனே நீக்கும். நீங்கள் ஒருங்கிணைக்கும் வட்டங்கள் நீங்கும். மீட்க முடியாது.';

  @override
  String get currentPassword => 'உங்கள் கடவுச்சொல்';

  @override
  String get notifications => 'அறிவிப்புகள்';

  @override
  String get reviewWaiting => 'ஒருவர் உங்கள் ஆலோசனையைக் கேட்கிறார்';

  @override
  String get reviewAnswered => 'உங்களுக்கு ஆலோசனை வந்துள்ளது';

  @override
  String newNotifications(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count புதிய அறிவிப்புகள்',
      one: '1 புதிய அறிவிப்பு',
    );
    return '$_temp0';
  }

  @override
  String get tipTitle => 'பாதுகாப்புக் குறிப்பு';

  @override
  String get tip =>
      'உண்மையான வங்கி உங்கள் OTP ஐ யாரிடமும் சொல்லுமாறு ஒருபோதும் கேட்காது.';

  @override
  String get reportThreat => 'தீங்கான இணைப்பைப் புகாரளி';

  @override
  String get reportExplain =>
      'ஒரு மதிப்பீட்டாளர் புகார்களை ஆய்வு செய்வார். இணையதளப் பெயர் மட்டுமே சேமிக்கப்படும். தனிப்பட்ட விவரங்களைச் சேர்க்க வேண்டாம்.';

  @override
  String get linkField => 'இணைப்பு';

  @override
  String get categoryLabel => 'என்ன வகை மோசடி?';

  @override
  String get catBank => 'போலி வங்கி';

  @override
  String get catDelivery => 'பார்சல் அல்லது விநியோகம்';

  @override
  String get catJob => 'வேலை வாய்ப்பு';

  @override
  String get catInvestment => 'முதலீடு அல்லது கடன்';

  @override
  String get catShopping => 'இணையக் கொள்முதல்';

  @override
  String get catOther => 'மற்றவை';

  @override
  String get noteField => 'குறிப்பு (விருப்பம்)';

  @override
  String get reportConsent => 'ஆய்வுக்காக இதை SafeLink க்கு அனுப்பு';

  @override
  String get submit => 'சமர்ப்பி';

  @override
  String get myReports => 'என் புகார்கள்';

  @override
  String get statusPending => 'ஆய்வுக்காகக் காத்திருக்கிறது';

  @override
  String get statusApproved => 'ஏற்கப்பட்டது';

  @override
  String get statusRejected => 'ஏற்கப்படவில்லை';

  @override
  String get chooseScreenshot => 'திரைப்பிடிப்பைத் தேர்ந்தெடு';

  @override
  String get readText => 'இந்தத் தொலைபேசியிலேயே உரையைப் படி';

  @override
  String get screenshotExplain =>
      'படம் இந்தத் தொலைபேசியிலேயே இருக்கும்; பதிவேற்றப்படாது. ஆங்கில எழுத்துகளை மட்டுமே படிக்க முடியும்; படங்களில் உள்ள சிங்களம், தமிழ் படிக்க முடியாது.';

  @override
  String get noTextFound => 'இந்தப் படத்தில் படிக்கக்கூடிய உரை இல்லை.';

  @override
  String get howTitle => 'SafeLink எப்படிச் செயல்படுகிறது';

  @override
  String get howChecks => 'செயல்படும் முன் சில கேள்விகளுக்குப் பதிலளியுங்கள்.';

  @override
  String get howAnalysis =>
      'நீங்கள் தேர்ந்தெடுக்கும் செய்தி அல்லது இணைப்பைச் சரிபாருங்கள்.';

  @override
  String get howHelp =>
      'நீங்கள் விரும்பும்போது மட்டும் நம்பும் ஒருவரிடம் கேளுங்கள்.';

  @override
  String get howRecovery => 'ஏதாவது நடந்தால் மீட்புப் படிகளைப் பெறுங்கள்.';

  @override
  String get lessonDone => 'முடிந்தது';

  @override
  String get quizTitle => 'உங்கள் புரிதலைச் சரிபாருங்கள்';

  @override
  String get quizRight => 'சரி.';

  @override
  String get quizWrong => 'சரியில்லை. மீண்டும் முயலுங்கள்.';

  @override
  String get verifyIdentity => 'கேட்பவர் யார் என்று சரிபார்';

  @override
  String get verifyExplain =>
      'அழைப்பவரின் பெயர், எண், படம், குரல் போலியாக இருக்கலாம். உரையாடலை முடித்து, ஏற்கனவே உங்களிடம் இருந்த எண் அல்லது இணையதளம் மூலம் நீங்களே தொடர்பு கொள்ளுங்கள்.';

  @override
  String get officialSites => 'அதிகாரப்பூர்வ இணையதளங்கள்';

  @override
  String get notVerifiedYet =>
      'மூலம்: SafeLink விவரக்குறிப்பு, 2026 டிசம்பர் 23. இன்னும் தனியாகச் சரிபார்க்கப்படவில்லை.';

  @override
  String get familyPhrase => 'குடும்பச் சொற்றொடர்';

  @override
  String get familyPhraseExplain =>
      'குடும்பத்தினருடன் நேரில் ஒரு சொற்றொடரை முடிவு செய்யுங்கள். அவசர அழைப்பில் அதைக் கேளுங்கள். அது இந்தத் தொலைபேசியில் மட்டும் சேமிக்கப்படும். கடவுச்சொல் அல்லது PIN ஐப் பயன்படுத்த வேண்டாம்.';

  @override
  String get save => 'சேமி';

  @override
  String get show => 'காட்டு';

  @override
  String get saved => 'சேமிக்கப்பட்டது.';

  @override
  String get noNotifications =>
      'உங்கள் உதவியாளர் அமைப்புகளில் அறிவிப்புகளை இயக்கியிருந்தால் மட்டுமே அவரது தொலைபேசிக்குத் தெரிவிக்கப்படும். இல்லையெனில் SafeLink ஐத் திறக்கும்போது பார்ப்பார்.';

  @override
  String get moderation => 'மதிப்பீடு';

  @override
  String get pendingReports => 'ஆய்வுக்குக் காத்திருக்கும் புகார்கள்';

  @override
  String get listFor => 'இந்தத் தளத்தைப் பட்டியலிடும் காலம்';

  @override
  String get approve => 'அங்கீகரி';

  @override
  String get reject => 'நிராகரி';

  @override
  String get approveConfirm =>
      'இந்தத் தளம் தீங்கானது என அனைவரையும் எச்சரிக்கவா? நீங்கள் சரிபார்த்ததை மட்டுமே அங்கீகரிக்கவும்.';

  @override
  String get listedSites => 'பட்டியலிடப்பட்ட தளங்கள்';

  @override
  String get removeListing => 'இந்தத் தளத்தைப் பற்றிய எச்சரிக்கையை நிறுத்தவா?';

  @override
  String get addMessage =>
      'உங்களுக்கு வந்த செய்தி அல்லது இணைப்பைச் சேர்க்கவும்';

  @override
  String get addToCheck => 'இதை என் சோதனையில் சேர்';

  @override
  String get excerptField => 'சேர்க்க வேண்டிய செய்தியின் பகுதி (விருப்பம்)';

  @override
  String get excerptNote =>
      'நீங்கள் இங்கே தட்டச்சு செய்வது மட்டுமே பகிரப்படும். நீண்ட எண்கள் மறைக்கப்படும்.';

  @override
  String get evidenceKeep =>
      'ஆதாரங்களை வைத்திருங்கள்: திரைப்பிடிப்புகள், செய்திகள், பரிவர்த்தனைக் குறிப்புகள், நேரங்கள். இன்னும் நீக்க வேண்டாம்.';

  @override
  String get alreadyHaveAccount => 'எனக்கு ஏற்கனவே கணக்கு உள்ளது';

  @override
  String get offerLock =>
      'கைரேகை, முகம் அல்லது திரைப் பூட்டால் SafeLink ஐப் பூட்டவா?';

  @override
  String get turnOn => 'இயக்கு';

  @override
  String get settingsHelp => 'அமைப்புகளும் உதவியும்';

  @override
  String get notifyWaiting => 'ஒருவர் ஆலோசனை கேட்கும்போது தெரிவி';

  @override
  String get notifyAnswered => 'எனக்கு ஆலோசனை வரும்போது தெரிவி';

  @override
  String get onThisDevice => 'இந்தச் சாதனத்தில்';

  @override
  String get featureShare =>
      'பிற செயலிகளிலிருந்து SafeLink க்கு உரையைப் பகிர்தல்';

  @override
  String get featureScreenshot => 'திரைப்பிடிப்புகளிலிருந்து உரையைப் படித்தல்';

  @override
  String get featurePush => 'செயலி மூடியிருக்கும்போது எச்சரிக்கைகள்';

  @override
  String get featureCalls => 'அழைப்பு அல்லது SMS பாதுகாப்பு';

  @override
  String get stateActive => 'செயலில்';

  @override
  String get stateOff => 'அணைக்கப்பட்டுள்ளது';

  @override
  String get stateUnavailable => 'கிடைக்கவில்லை';

  @override
  String get clearPhone => 'இந்தத் தொலைபேசியில் சேமித்த தரவை அழி';

  @override
  String get clearPhoneExplain =>
      'இது வரைவுகள், சரிபார்ப்புப் பட்டியல் மற்றும் பாட முன்னேற்றம், குடும்பச் சொற்றொடர், செயலிப் பூட்டை இந்தத் தொலைபேசியிலிருந்து நீக்கும். உங்கள் கணக்கு மாறாது.';

  @override
  String get legalTitle => 'தனியுரிமையும் வரம்புகளும்';

  @override
  String get legalDraft =>
      'முழு தனியுரிமைக் கொள்கையும் விதிமுறைகளும் இன்னும் வெளியிடப்படவில்லை. SafeLink சோதனை நிலையில் உள்ளது.';

  @override
  String get limitsText =>
      'SafeLink உங்கள் அழைப்புகளையோ செய்திகளையோ பார்க்க முடியாது, பணம் செலுத்துவதை நிறுத்தவோ மீட்கவோ முடியாது, ஏதாவது பாதுகாப்பானது என உறுதியளிக்க முடியாது.';

  @override
  String get eventLocked =>
      'தவறான கடவுச்சொற்கள் பலமுறை உள்ளிட்டதால் உள்நுழைவு நிறுத்தப்பட்டது';

  @override
  String get backupTitle => 'என் முன்னேற்றத்தைக் காப்புப்பிரதி எடு';

  @override
  String get backupNote =>
      'முடித்த பாடங்களையும் குறித்த மீட்புப் படிகளையும் உங்கள் கணக்கில் சேமிக்கும். அணைத்தால் அந்தப் பிரதி நீக்கப்படும்.';

  @override
  String get accessibility => 'அணுகல்தன்மை';

  @override
  String get textSize => 'எழுத்து அளவு';

  @override
  String get textNormal => 'இயல்பு';

  @override
  String get textLarge => 'பெரிது';

  @override
  String get textLarger => 'மிகப் பெரிது';

  @override
  String get highContrast => 'அதிக நிற வேறுபாடு';

  @override
  String get catAppeal => 'தவறாகப் பட்டியலிடப்பட்டது';

  @override
  String get appealRequest =>
      'இந்தத் தளத்தைப் பட்டியலிலிருந்து நீக்கக் கோருகிறது';

  @override
  String get appealConfirm => 'ஏற்று இந்தத் தளத்தைப் பட்டியலிலிருந்து நீக்கவா?';

  @override
  String get greeting => 'வணக்கம்';

  @override
  String get forBusiness => 'வணிகங்களுக்கு';

  @override
  String get addPicture => 'திரைப்பிடிப்பைச் சேர்';

  @override
  String get pictureNote =>
      'இந்தப் படம் பதிவேற்றப்பட்டு நீங்கள் தேர்ந்தெடுப்பவர்களுக்குக் காட்டப்படும். அதில் பெயர்களும் எண்களும் இருக்கலாம்.';

  @override
  String get removePicture => 'படத்தை நீக்கு';

  @override
  String get alertChoose => 'அதிக ஆபத்துச் சோதனைகள் பற்றி ஒருவருக்குத் தெரிவி';

  @override
  String get alertExplain =>
      'உங்களுக்கு அதிக ஆபத்துச் சோதனை இருந்தது என்பது மட்டுமே அவர்களுக்குச் சொல்லப்படும். நீங்கள் ஒருவரைத் தேர்ந்தெடுக்கும் வரை அணைந்திருக்கும்.';

  @override
  String highRiskFrom(String name) {
    return '$name என்பவருக்கு அதிக ஆபத்துச் சோதனை இருந்தது. அவரைத் தொடர்பு கொள்ளுங்கள்.';
  }

  @override
  String get notifyRisk => 'ஆபத்து பற்றி ஒருவர் எச்சரிக்கும்போது தெரிவி';

  @override
  String get support => 'உதவியும் ஆதரவும்';

  @override
  String get supportExplain =>
      'கேள்வி கேளுங்கள் அல்லது சிக்கலைப் புகாரளியுங்கள். குறியீடுகள், கடவுச்சொற்கள், அட்டை எண்களைச் சேர்க்க வேண்டாம். பதில்கள் இங்கே தோன்றும்.';

  @override
  String get topicAccount => 'கணக்கு';

  @override
  String get topicPrivacy => 'தனியுரிமை';

  @override
  String get topicSafety => 'பாதுகாப்பு';

  @override
  String get topicProblem => 'ஏதோ வேலை செய்யவில்லை';

  @override
  String get topicOther => 'மற்றவை';

  @override
  String get waitingReply => 'பதிலுக்காகக் காத்திருக்கிறது';

  @override
  String get supportReplied => 'ஆதரவுக் குழு பதிலளித்துள்ளது';

  @override
  String get supportDesk => 'திறந்த கோரிக்கைகள்';

  @override
  String get addSite => 'சரிபார்த்த தீங்கான தளத்தைப் பட்டியலிடு';

  @override
  String get addSiteConfirm => 'இந்தத் தளத்தைப் பட்டியலில் சேர்க்கவா?';

  @override
  String get sharingHistory => 'நான் பகிர்ந்தவை';

  @override
  String get sendRequest => 'கோரிக்கையை அனுப்பு';

  @override
  String get supportMessage => 'உங்கள் கேள்வி அல்லது சிக்கல்';

  @override
  String get replyField => 'உங்கள் பதில்';

  @override
  String get sendReply => 'பதிலை அனுப்பு';

  @override
  String get pushTitle => 'இந்த தொலைபேசியில் தெரிவி';

  @override
  String get pushNote =>
      'இவற்றை Google வழங்குகிறது. அது யாரைப் பற்றி அல்லது எதைப் பற்றி என்று செய்தி ஒருபோதும் சொல்லாது.';

  @override
  String get pushDenied =>
      'அறிவிப்புகளை இயக்க முடியவில்லை. தொலைபேசி அமைப்புகளில் SafeLink க்கு அனுமதி அளியுங்கள்.';

  @override
  String get quietTitle => 'அமைதி நேரம்';

  @override
  String get quietFrom => 'இலிருந்து';

  @override
  String get quietTo => 'வரை';

  @override
  String get twoStep => 'இரு-படி உள்நுழைவு';

  @override
  String get twoStepExplain =>
      'உள்நுழையும்போது அங்கீகரிப்புச் செயலியின் குறியீடும் கேட்கப்படும்; கடவுச்சொல் மட்டும் போதாது. இந்தக் குறியீட்டைக் கேட்டு SafeLink ஒருபோதும் அழைக்காது, செய்தி அனுப்பாது.';

  @override
  String get twoStepOn => 'இரு-படி உள்நுழைவு இயக்கத்தில் உள்ளது';

  @override
  String get setUp => 'அமைக்கவும்';

  @override
  String get turnOff => 'முடக்கவும்';

  @override
  String get twoStepAddKey =>
      'அங்கீகரிப்புச் செயலியில் அமைவுச் சாவியை உள்ளிடுவதைத் தேர்ந்தெடுத்து, இந்தச் சாவியை ஒட்டி, அது காட்டும் ஆறு இலக்கக் குறியீட்டைத் தட்டச்சு செய்யவும்.';

  @override
  String get copyKey => 'சாவியை நகலெடு';

  @override
  String get copyCodes => 'குறியீடுகளை நகலெடு';

  @override
  String get copied => 'நகலெடுக்கப்பட்டது';

  @override
  String get authenticatorCode => 'அங்கீகரிப்புச் செயலியின் குறியீடு';

  @override
  String get codeOrBackup => 'அங்கீகரிப்புக் குறியீடு அல்லது காப்புக் குறியீடு';

  @override
  String get twoStepBackupExplain =>
      'இந்தக் காப்புக் குறியீடுகளைப் பாதுகாப்பான இடத்தில் சேமிக்கவும்; இந்தத் தொலைபேசியில் மட்டும் அல்ல. அங்கீகரிப்புச் செயலியை இழந்தால் ஒவ்வொன்றும் ஒரு முறை பயன்படும். இப்போது மட்டுமே காட்டப்படும்.';

  @override
  String get twoStepSaved => 'சேமித்துவிட்டேன்';

  @override
  String get twoStepWrong =>
      'அந்தக் குறியீடு வேலை செய்யவில்லை. புதிய குறியீட்டை அல்லது காப்புக் குறியீட்டை முயற்சிக்கவும்.';

  @override
  String get eventTwoStepOn => 'இரு-படி உள்நுழைவு இயக்கப்பட்டது';

  @override
  String get eventTwoStepOff => 'இரு-படி உள்நுழைவு முடக்கப்பட்டது';

  @override
  String backupCodesLeft(int count) {
    return 'மீதமுள்ள காப்புக் குறியீடுகள்: $count';
  }

  @override
  String get crashTitle => 'செயலிழப்பு அறிக்கைகளை அனுப்பு';

  @override
  String get crashNote =>
      'செயலி செயலிழந்தால், பிழையின் வகையும் குறியீட்டில் அது நடந்த இடமும் அனுப்பப்படும். நீங்கள் தட்டச்சு செய்த எதுவும், உங்கள் கணக்குடன் இணைந்த எதுவும் அனுப்பப்படாது.';

  @override
  String verifiedOn(String date) {
    return 'சரிபார்த்த தேதி $date';
  }

  @override
  String get crashReports => 'செயலிழப்பு அறிக்கைகள்';

  @override
  String get noCrashReports => 'இன்னும் செயலிழப்பு அறிக்கைகள் இல்லை.';
}
