// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Sinhala Sinhalese (`si`).
class AppLocalizationsSi extends AppLocalizations {
  AppLocalizationsSi([String locale = 'si']) : super(locale);

  @override
  String get appName => 'SafeLink';

  @override
  String get tagline =>
      'කාව විශ්වාස කළ යුතුද, කවදා නැවතිය යුතුද, කුමක් කළ යුතුද දැනගන්න.';

  @override
  String get welcomeBody =>
      'මුදල් යැවීමට, කේතයක් බෙදා ගැනීමට හෝ කෙනෙකුට ප්‍රවේශය දීමට පෙර නැවතී පරීක්ෂා කිරීමට SafeLink උදව් කරයි. එයට වංචා අවහිර කිරීමට හෝ කිසිවක් ආරක්ෂිත බව සහතික කිරීමට නොහැක.';

  @override
  String get getStarted => 'ආරම්භ කරන්න';

  @override
  String get chooseLanguage => 'ඔබේ භාෂාව තෝරන්න';

  @override
  String get continueLabel => 'ඉදිරියට';

  @override
  String get tabHome => 'මුල් පිටුව';

  @override
  String get tabCheck => 'පරීක්ෂා';

  @override
  String get tabCircle => 'කවය';

  @override
  String get tabLearn => 'ඉගෙනීම';

  @override
  String get tabProfile => 'පැතිකඩ';

  @override
  String get prompt => 'ඔබ කරන්නට යන්නේ කුමක්ද?';

  @override
  String get capabilityTitle => 'මෙම උපාංගයේ SafeLink කළ හැකි දේ';

  @override
  String get capabilityActive =>
      'ඇත: මඟ පෙන්වන ආරක්ෂක පරීක්ෂා, පණිවිඩ, ලින්ක් සහ තිරරූ පරීක්ෂා, විශ්වාසවන්ත කවය, පාඩම් සහ නොබැඳි ප්‍රතිසාධන පියවර.';

  @override
  String get capabilityInactive =>
      'ලබා ගත නොහැක: ඇමතුම් හෝ SMS ආරක්ෂාව. SafeLink ඔබේ ඇමතුම්, පණිවිඩ හෝ වෙනත් යෙදුම් නිරීක්ෂණය නොකරයි.';

  @override
  String get somethingHappened => 'දැනටමත් යමක් සිදු වී තිබේද?';

  @override
  String get getRecoverySteps => 'ප්‍රතිසාධන පියවර බලන්න';

  @override
  String get drafts => 'තවම විශ්ලේෂණය කර නැත';

  @override
  String get draftBody =>
      'මෙම පරීක්ෂාව ඔබේ දුරකථනයේ සුරැකී ඇති අතර විශ්ලේෂණය කර නැත. එතෙක් කිසිදු කේතයක් බෙදා නොගන්න, මුදල් නොයවන්න, තිරය බෙදා නොගන්න, ඉල්ලූ කිසිවක් ස්ථාපනය නොකරන්න.';

  @override
  String get analyseNow => 'යවා විශ්ලේෂණය කරන්න';

  @override
  String get deleteLabel => 'මකන්න';

  @override
  String questionProgress(int current, int total) {
    return 'ප්‍රශ්නය $current / $total';
  }

  @override
  String get back => 'ආපසු';

  @override
  String get resultWhy => 'ඇයි';

  @override
  String get resultNow => 'දැන් කළ යුතු දේ';

  @override
  String get resultDoNot => 'නොකළ යුතු දේ';

  @override
  String get resultVerify => 'පරීක්ෂා කරන ආකාරය';

  @override
  String get resultLimits => 'මෙම ප්‍රතිඵලයෙන් කිව නොහැකි දේ';

  @override
  String get done => 'අවසන්';

  @override
  String get signIn => 'පිවිසෙන්න';

  @override
  String get createAccount => 'ගිණුමක් සාදන්න';

  @override
  String get signOut => 'පිටවෙන්න';

  @override
  String get signInToAnalyse =>
      'ඔබේ පිළිතුරු විශ්ලේෂණයට පිවිසෙන්න. ඔබේ පරීක්ෂාව සුරැකී ඇත.';

  @override
  String get email => 'ඊමේල් ලිපිනය හෝ ජංගම දුරකථන අංකය';

  @override
  String get password => 'මුරපදය (අවම වශයෙන් අක්ෂර 10)';

  @override
  String get verificationCode => 'අප එවූ ඉලක්කම් 6 කේතය';

  @override
  String get verify => 'තහවුරු කරන්න';

  @override
  String get privacyNotice =>
      'SafeLink ඔබේ ඊමේල් ලිපිනය හෝ දුරකථන අංකය සහ ඔබ යවන පරීක්ෂා පිළිතුරු දින 90ක් දක්වා ගබඩා කරයි. පණිවිඩ සහ ලින්ක් සඳහා ප්‍රතිඵලය සහ අනතුරු ලකුණු පමණක් තබා ගනී, පෙළ නොවේ. පැතිකඩ යටතේ ඔබේ දත්ත හෝ ගිණුම මැකිය හැක.';

  @override
  String get errorFields => 'විස්තර පරීක්ෂා කර නැවත උත්සාහ කරන්න.';

  @override
  String get errorOffline =>
      'SafeLink වෙත සම්බන්ධ විය නොහැක. සම්බන්ධතාව පරීක්ෂා කර නැවත උත්සාහ කරන්න.';

  @override
  String get errorOutdated =>
      'මෙම ප්‍රශ්න වෙනස් වී ඇත. යෙදුම යාවත්කාලීන කරන්න.';

  @override
  String get whatHappened => 'සිදු වූයේ කුමක්ද?';

  @override
  String get recoveryNote =>
      'SafeLink හට ගෙවීමක් ආපසු හැරවීමට හෝ ප්‍රතිසාධනය සහතික කිරීමට නොහැක. ඔබ උපස්ථය ක්‍රියාත්මක නොකළහොත් ඔබේ ප්‍රගතිය මෙම දුරකථනයේ පමණක් රැඳේ.';

  @override
  String get language => 'භාෂාව';

  @override
  String get devices => 'පිවිසී ඇති උපාංග';

  @override
  String get thisDevice => 'මෙම උපාංගය';

  @override
  String get remove => 'ඉවත් කරන්න';

  @override
  String get confirmRemove => 'මෙම උපාංගය පිටවිය යුතුද?';

  @override
  String get cancel => 'අවලංගු කරන්න';

  @override
  String get checkSuspicious => 'පණිවිඩයක් හෝ ලින්ක් එකක් පරීක්ෂා කරන්න';

  @override
  String get pasteHere => 'පණිවිඩය හෝ ලින්ක් එක මෙහි අලවන්න';

  @override
  String get pasteButton => 'අලවන්න';

  @override
  String get previewTitle => 'යවන්නේ මෙයයි';

  @override
  String get previewNote =>
      'දිගු අංක මුලින්ම සඟවනු ලැබේ. SafeLink වචන සහ ලින්ක් වල ස්වභාවය පරීක්ෂා කරයි. එය ලින්ක් විවෘත නොකරයි, පෙළ තබා නොගනී.';

  @override
  String get previewButton => 'පෙරදසුන';

  @override
  String get analyseButton => 'විශ්ලේෂණය කරන්න';

  @override
  String get editButton => 'සංස්කරණය';

  @override
  String get checking => 'වචන සහ ලින්ක් පරීක්ෂා කරමින්…';

  @override
  String get signInForAnalysis => 'මෙය විශ්ලේෂණයට පිවිසෙන්න. කිසිවක් යවා නැත.';

  @override
  String get confirmedTitle => 'තර්ජන ලැයිස්තුවකින් තහවුරු වූ';

  @override
  String get suspiciousTitle => 'අනතුරු ලකුණු';

  @override
  String get unknownTitle => 'නොදන්නා දේ';

  @override
  String listedBy(String source, String date) {
    return '$source, පරීක්ෂා කළේ $date';
  }

  @override
  String get startCheck => 'මේ ගැන ප්‍රශ්න වලට පිළිතුරු දෙන්න';

  @override
  String get wasThisHelpful => 'මෙම ප්‍රතිඵලය නිවැරදිද?';

  @override
  String get feedbackYes => 'නිවැරදියි වගේ';

  @override
  String get feedbackNo => 'වැරදියි වගේ';

  @override
  String get thanks => 'ස්තුතියි.';

  @override
  String get circleIntro =>
      'ඔබේ කවයේ අයට ඔබේ පරීක්ෂා නොපෙනේ. ඔවුන්ට පෙනෙන්නේ ඔබ පෙරදසුනෙන් පසු බෙදා ගැනීමට තෝරන දේ පමණි. ඕනෑම වේලාවක බෙදා ගැනීම නැවැත්විය හැක.';

  @override
  String get signInForCircle => 'විශ්වාසවන්ත කවය භාවිතයට පිවිසෙන්න.';

  @override
  String get sharedWithMe => 'මා සමඟ බෙදාගත්';

  @override
  String get sharedByMe => 'මා බෙදාගත්';

  @override
  String get myCircles => 'මගේ කව';

  @override
  String get createCircle => 'කවයක් සාදන්න';

  @override
  String get joinCircle => 'කේතයකින් එක්වන්න';

  @override
  String get circleName => 'කවයේ නම';

  @override
  String get yourName => 'සාමාජිකයින්ට පෙනෙන ඔබේ නම';

  @override
  String get invite => 'කෙනෙකුට ආරාධනා කරන්න';

  @override
  String get inviteExplain =>
      'ඔබ ආරාධනා කිරීමට අදහස් කරන පුද්ගලයාට පමණක් මෙම කේතය දෙන්න. එය එක් වරක් ක්‍රියා කරයි, දින 7කින් කල් ඉකුත් වේ.';

  @override
  String get copy => 'පිටපත් කරන්න';

  @override
  String get close => 'වසන්න';

  @override
  String get invitationCode => 'ආරාධනා කේතය';

  @override
  String get checkCode => 'කේතය පරීක්ෂා කරන්න';

  @override
  String invitedBy(String name, String email, String circle) {
    return '$name ($email) ඔබට “$circle” වෙත ආරාධනා කර ඇත.';
  }

  @override
  String get joinExplain =>
      'ඔබ මේ පුද්ගලයා දන්නේ නම් පමණක් එක්වන්න. සාමාජිකයින්ට ඔබේ නම සහ කොටසක් සැඟවූ ඊමේල් ලිපිනය පෙනේ. එක්වීමෙන් කිසිවෙකුට ඔබේ පරීක්ෂා නොපෙනේ.';

  @override
  String get accept => 'එක්වන්න';

  @override
  String get decline => 'ප්‍රතික්ෂේප කරන්න';

  @override
  String get codeInvalid => 'මෙම කේතය වලංගු නොවේ. අලුත් එකක් ඉල්ලන්න.';

  @override
  String get organizer => 'සංවිධායක';

  @override
  String get you => 'ඔබ';

  @override
  String removeMember(String name) {
    return '$name ඉවත් කරන්නද? මෙම කවයේ බෙදාගත් දේවලට ඔවුන්ගේ ප්‍රවේශය නැති වේ.';
  }

  @override
  String get leaveCircle => 'කවයෙන් ඉවත් වන්න';

  @override
  String get deleteCircle => 'කවය මකන්න';

  @override
  String get confirmCircle => 'මෙම කවයේ බෙදා ගැනීම අවසන් වේ. ඉදිරියට යන්නද?';

  @override
  String get askSomeone => 'මා විශ්වාස කරන කෙනෙකුගෙන් අසන්න';

  @override
  String get needMember =>
      'බෙදා ගැනීමට පළමුව කවය ටැබ් එකේ කවයක් සාදා කෙනෙකුට ආරාධනා කරන්න.';

  @override
  String get shareWith => 'එය දැකිය යුත්තේ කවුද?';

  @override
  String get shareWhat => 'ඔවුන් දැකිය යුත්තේ කුමක්ද?';

  @override
  String get scopeSummary => 'සාරාංශය පමණයි';

  @override
  String get scopeAnswers => 'සාරාංශය සහ මා තෝරන පිළිතුරු';

  @override
  String get scopeFull => 'සම්පූර්ණ පරීක්ෂාව: සියලු පිළිතුරු සහ හේතු';

  @override
  String get howLong => 'කොපමණ කාලයකට?';

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'දින $count',
      one: 'දින 1',
    );
    return '$_temp0';
  }

  @override
  String get theyWillSee => 'ඔවුන් දකින්නේ හරියටම මෙයයි:';

  @override
  String get revokeExplain =>
      'ඕනෑම වේලාවක බෙදා ගැනීම නැවැත්විය හැක. ඉන්පසු ඔවුන්ට එය විවෘත කළ නොහැක, නමුත් දුටු දේ මතක තබාගෙන හෝ පිටපත් කරගෙන තිබිය හැක.';

  @override
  String get send => 'බෙදාගන්න';

  @override
  String get advice => 'උපදෙස්';

  @override
  String get verdictStop => 'ඉදිරියට නොයන්න';

  @override
  String get verdictVerify => 'පළමුව තහවුරු කරන්න';

  @override
  String get verdictComment => 'අදහසක් පමණයි';

  @override
  String get message =>
      'පණිවිඩය (අත්‍යවශ්‍ය නොවේ). කේත හෝ මුරපද කිසිවිටෙක ඇතුළත් නොකරන්න.';

  @override
  String get reply => 'උපදෙස් යවන්න';

  @override
  String get stopSharing => 'බෙදා ගැනීම නවත්වන්න';

  @override
  String get statusActive => 'බෙදාගෙන ඇත';

  @override
  String get statusRevoked => 'බෙදා ගැනීම නවත්වා ඇත';

  @override
  String get statusExpired => 'කල් ඉකුත් වී ඇත';

  @override
  String get unavailable => 'මෙය තවදුරටත් නොලැබේ.';

  @override
  String get nothingHere => 'තවම කිසිවක් නැත.';

  @override
  String get refresh => 'නැවුම් කරන්න';

  @override
  String get goToCircle => 'කවය වෙත යන්න';

  @override
  String get forgotPassword => 'මුරපදය අමතකද?';

  @override
  String get resetPassword => 'මුරපදය නැවත සකසන්න';

  @override
  String get sendCode => 'කේතය යවන්න';

  @override
  String get newPassword => 'නව මුරපදය (අවම වශයෙන් අක්ෂර 10)';

  @override
  String get passwordChanged => 'මුරපදය වෙනස් විය. නව මුරපදයෙන් පිවිසෙන්න.';

  @override
  String get securityCentre => 'ආරක්ෂාව';

  @override
  String get appLock => 'යෙදුම් අගුල';

  @override
  String get appLockExplain =>
      'SafeLink විවෘත කිරීමට ඇඟිලි සලකුණ, මුහුණ හෝ තිර අගුල ඉල්ලන්න. මෙය මෙම දුරකථනය පමණක් ආරක්ෂා කරන අතර මුරපදය වෙනුවට නොවේ.';

  @override
  String get appLockUnavailable => 'පළමුව මෙම උපාංගයේ තිර අගුලක් සකසන්න.';

  @override
  String get unlock => 'අගුළු හරින්න';

  @override
  String get locked => 'SafeLink අගුළු දමා ඇත';

  @override
  String get signOutOthers => 'අනෙක් සියලු උපාංග පිටකරන්න';

  @override
  String get recentActivity => 'මෑත ආරක්ෂක ක්‍රියාකාරකම්';

  @override
  String get eventSignedIn => 'පිවිසුණා';

  @override
  String get eventReuse =>
      'භාවිත කළ පිවිසුම් ටෝකනයක් නැවත ඉදිරිපත් විය. එම උපාංගය පිටකරන ලදී.';

  @override
  String get eventReset => 'මුරපදය නැවත සකසන ලදී';

  @override
  String get eventSignedOutOthers => 'අනෙක් උපාංග පිටකරන ලදී';

  @override
  String get privacyCentre => 'පෞද්ගලිකත්වය සහ දත්ත';

  @override
  String get retentionExplain =>
      'පරීක්ෂා දින 90කට පසු මකනු ලැබේ. බෙදාගත් සමාලෝචන දින 7ක් ඇතුළත කල් ඉකුත් වූ විට මකනු ලැබේ. උපස්ථ ඉවත් වීමට වැඩි කාලයක් ගත විය හැක.';

  @override
  String get keepHistory => 'මගේ ඉතිහාසය තබාගන්න';

  @override
  String get keepHistoryOff => 'අක්‍රිය විට, පරීක්ෂා දිනකට පසු මකනු ලැබේ.';

  @override
  String get recentChecks => 'මෑත පරීක්ෂා';

  @override
  String get deleteCheck => 'මෙම පරීක්ෂාව මකන්නද? එයින් බෙදාගත් දේද ඉවත් වේ.';

  @override
  String get exportData => 'මගේ දත්ත පිටපත් කරන්න';

  @override
  String get exportDone =>
      'ඔබේ දත්ත පිටපත් විය. එය පෞද්ගලිකයි: ඔබ විශ්වාස කරන තැනක පමණක් අලවන්න.';

  @override
  String get deleteAccount => 'මගේ ගිණුම මකන්න';

  @override
  String get deleteAccountExplain =>
      'මෙය ඔබේ ගිණුම, පරීක්ෂා සහ බෙදාගැනීම් වහාම මකයි. ඔබ සංවිධානය කරන කව මැකේ. ආපසු හැරවිය නොහැක.';

  @override
  String get currentPassword => 'ඔබේ මුරපදය';

  @override
  String get notifications => 'දැනුම්දීම්';

  @override
  String get reviewWaiting => 'කෙනෙක් ඔබේ උපදෙස් ඉල්ලයි';

  @override
  String get reviewAnswered => 'ඔබට උපදෙස් ලැබී ඇත';

  @override
  String newNotifications(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'නව දැනුම්දීම් $count',
      one: 'නව දැනුම්දීම් 1',
    );
    return '$_temp0';
  }

  @override
  String get tipTitle => 'ආරක්ෂක උපදෙසක්';

  @override
  String get tip =>
      'සැබෑ බැංකුවක් ඔබේ OTP කිසිවෙකුට කියන්නැයි කිසිවිටෙක නොඉල්ලයි.';

  @override
  String get reportThreat => 'හානිකර ලින්ක් එකක් වාර්තා කරන්න';

  @override
  String get reportExplain =>
      'පරිපාලකයෙකු වාර්තා සමාලෝචනය කරයි. වෙබ් අඩවි නම පමණක් ගබඩා වේ. පෞද්ගලික විස්තර ඇතුළත් නොකරන්න.';

  @override
  String get linkField => 'ලින්ක් එක';

  @override
  String get categoryLabel => 'කුමන වර්ගයේ වංචාවක්ද?';

  @override
  String get catBank => 'ව්‍යාජ බැංකුව';

  @override
  String get catDelivery => 'පාර්සල් හෝ බෙදාහැරීම';

  @override
  String get catJob => 'රැකියා අවස්ථාව';

  @override
  String get catInvestment => 'ආයෝජන හෝ ණය';

  @override
  String get catShopping => 'මාර්ගගත සාප්පු සවාරි';

  @override
  String get catOther => 'වෙනත්';

  @override
  String get noteField => 'සටහන (අත්‍යවශ්‍ය නොවේ)';

  @override
  String get reportConsent => 'සමාලෝචනය සඳහා මෙය SafeLink වෙත යවන්න';

  @override
  String get submit => 'යොමු කරන්න';

  @override
  String get myReports => 'මගේ වාර්තා';

  @override
  String get statusPending => 'සමාලෝචනය බලාපොරොත්තුවෙන්';

  @override
  String get statusApproved => 'පිළිගන්නා ලදී';

  @override
  String get statusRejected => 'පිළිගනු නොලැබීය';

  @override
  String get chooseScreenshot => 'තිරරුවක් තෝරන්න';

  @override
  String get readText => 'මෙම දුරකථනයේම පෙළ කියවන්න';

  @override
  String get screenshotExplain =>
      'රූපය මෙම දුරකථනයේම රැඳේ; උඩුගත නොකෙරේ. ඉංග්‍රීසි අකුරු පමණක් කියවිය හැක; රූපවල සිංහල සහ දෙමළ අකුරු කියවිය නොහැක.';

  @override
  String get noTextFound => 'මෙම රූපයේ කියවිය හැකි පෙළක් හමු නොවීය.';

  @override
  String get howTitle => 'SafeLink ක්‍රියා කරන ආකාරය';

  @override
  String get howChecks => 'ක්‍රියා කිරීමට පෙර ප්‍රශ්න කිහිපයකට පිළිතුරු දෙන්න.';

  @override
  String get howAnalysis => 'ඔබ තෝරන පණිවිඩයක් හෝ ලින්ක් එකක් පරීක්ෂා කරන්න.';

  @override
  String get howHelp => 'ඔබ තීරණය කළ විට පමණක් විශ්වාසවන්ත කෙනෙකුගෙන් අසන්න.';

  @override
  String get howRecovery => 'යමක් සිදු වූයේ නම් ප්‍රතිසාධන පියවර ලබාගන්න.';

  @override
  String get lessonDone => 'සම්පූර්ණයි';

  @override
  String get quizTitle => 'ඔබේ අවබෝධය පරීක්ෂා කරන්න';

  @override
  String get quizRight => 'නිවැරදියි.';

  @override
  String get quizWrong => 'නිවැරදි නැත. නැවත උත්සාහ කරන්න.';

  @override
  String get verifyIdentity => 'ඉල්ලන්නේ කවුදැයි තහවුරු කරන්න';

  @override
  String get verifyExplain =>
      'ඇමතුම්කරුවෙකුගේ නම, අංකය, ඡායාරූපය හෝ හඬ ව්‍යාජ විය හැක. සංවාදය අවසන් කර, ඔබ සතුව කලින් තිබූ අංකයකින් හෝ වෙබ් අඩවියකින් ඔබම සම්බන්ධ වන්න.';

  @override
  String get officialSites => 'නිල වෙබ් අඩවි';

  @override
  String get notVerifiedYet =>
      'මූලාශ්‍රය: SafeLink පිරිවිතර, 2026 දෙසැම්බර් 23. තවම ස්වාධීනව තහවුරු කර නැත.';

  @override
  String get familyPhrase => 'පවුලේ රහස් වැකිය';

  @override
  String get familyPhraseExplain =>
      'පවුලේ අය සමඟ මුහුණට මුහුණ වැකියක් තීරණය කරන්න. හදිසි ඇමතුමකදී එය අසන්න. එය මෙම දුරකථනයේ පමණක් ගබඩා වේ. මුරපදයක් හෝ PIN අංකයක් කිසිවිටෙක භාවිත නොකරන්න.';

  @override
  String get save => 'සුරකින්න';

  @override
  String get show => 'පෙන්වන්න';

  @override
  String get saved => 'සුරැකිණි.';

  @override
  String get noNotifications =>
      'ඔබේ සහායකයා සැකසුම් තුළ දැනුම්දීම් සක්‍රිය කර ඇත්නම් පමණක් ඔවුන්ගේ දුරකථනයට දැනුම් දෙනු ලැබේ. නැතිනම් SafeLink විවෘත කළ විට ඔවුන්ට පෙනේ.';

  @override
  String get moderation => 'පරිපාලනය';

  @override
  String get pendingReports => 'සමාලෝචනය බලාපොරොත්තුවෙන් ඇති වාර්තා';

  @override
  String get listFor => 'මෙම අඩවිය ලැයිස්තුගත කරන කාලය';

  @override
  String get approve => 'අනුමත කරන්න';

  @override
  String get reject => 'ප්‍රතික්ෂේප කරන්න';

  @override
  String get approveConfirm =>
      'මෙම අඩවිය හානිකර බව සැමට අනතුරු අඟවන්නද? ඔබ පරීක්ෂා කළ දේ පමණක් අනුමත කරන්න.';

  @override
  String get listedSites => 'ලැයිස්තුගත අඩවි';

  @override
  String get removeListing => 'මෙම අඩවිය ගැන අනතුරු ඇඟවීම නවත්වන්නද?';

  @override
  String get addMessage => 'ඔබට ලැබුණු පණිවිඩය හෝ ලින්ක් එක එක් කරන්න';

  @override
  String get addToCheck => 'මෙය මගේ පරීක්ෂාවට එක් කරන්න';

  @override
  String get excerptField =>
      'ඇතුළත් කිරීමට පණිවිඩයෙන් කොටසක් (අත්‍යවශ්‍ය නොවේ)';

  @override
  String get excerptNote =>
      'ඔබ මෙහි ටයිප් කරන දේ පමණක් බෙදාගැනේ. දිගු අංක සඟවනු ලැබේ.';

  @override
  String get evidenceKeep =>
      'සාක්ෂි තබාගන්න: තිරරූ, පණිවිඩ, ගනුදෙනු යොමු අංක සහ වේලාවන්. තවම මකන්න එපා.';

  @override
  String get alreadyHaveAccount => 'මට දැනටමත් ගිණුමක් ඇත';

  @override
  String get offerLock =>
      'ඇඟිලි සලකුණ, මුහුණ හෝ තිර අගුලෙන් SafeLink අගුළු දමන්නද?';

  @override
  String get turnOn => 'ක්‍රියාත්මක කරන්න';

  @override
  String get settingsHelp => 'සැකසුම් සහ උදව්';

  @override
  String get notifyWaiting => 'කෙනෙක් උපදෙස් ඉල්ලන විට දන්වන්න';

  @override
  String get notifyAnswered => 'මට උපදෙස් ලැබුණු විට දන්වන්න';

  @override
  String get onThisDevice => 'මෙම උපාංගයේ';

  @override
  String get featureShare => 'වෙනත් යෙදුම් වලින් SafeLink වෙත පෙළ බෙදාගැනීම';

  @override
  String get featureScreenshot => 'තිරරූ වලින් පෙළ කියවීම';

  @override
  String get featurePush => 'යෙදුම වසා ඇති විට ඇඟවීම්';

  @override
  String get featureCalls => 'ඇමතුම් හෝ SMS ආරක්ෂාව';

  @override
  String get stateActive => 'ක්‍රියාත්මකයි';

  @override
  String get stateOff => 'අක්‍රියයි';

  @override
  String get stateUnavailable => 'නොමැත';

  @override
  String get clearPhone => 'මෙම දුරකථනයේ සුරැකි දත්ත මකන්න';

  @override
  String get clearPhoneExplain =>
      'මෙය කෙටුම්පත්, පිරික්සුම් ලැයිස්තු සහ පාඩම් ප්‍රගතිය, පවුලේ රහස් වැකිය සහ යෙදුම් අගුල මෙම දුරකථනයෙන් ඉවත් කරයි. ඔබේ ගිණුම වෙනස් නොවේ.';

  @override
  String get legalTitle => 'පෞද්ගලිකත්වය සහ සීමා';

  @override
  String get legalDraft =>
      'සම්පූර්ණ පෞද්ගලිකත්ව ප්‍රතිපත්තියක් සහ නියමයන් තවම ප්‍රකාශයට පත් කර නැත. SafeLink පරීක්ෂණ මට්ටමේ පවතී.';

  @override
  String get limitsText =>
      'SafeLink හට ඔබේ ඇමතුම් හෝ පණිවිඩ දැකිය නොහැක, ගෙවීමක් නැවැත්වීමට හෝ ආපසු හැරවීමට නොහැක, යමක් ආරක්ෂිත යැයි සහතික විය නොහැක.';

  @override
  String get eventLocked => 'වැරදි මුරපද නැවත නැවත යෙදීමෙන් පිවිසීම නවතා ඇත';

  @override
  String get backupTitle => 'මගේ ප්‍රගතිය උපස්ථ කරන්න';

  @override
  String get backupNote =>
      'අවසන් කළ පාඩම් සහ සලකුණු කළ ප්‍රතිසාධන පියවර ඔබේ ගිණුමේ සුරකී. අක්‍රිය කළ විට එම පිටපත මැකේ.';

  @override
  String get accessibility => 'ප්‍රවේශ්‍යතාව';

  @override
  String get textSize => 'අකුරු ප්‍රමාණය';

  @override
  String get textNormal => 'සාමාන්‍ය';

  @override
  String get textLarge => 'විශාල';

  @override
  String get textLarger => 'වඩා විශාල';

  @override
  String get highContrast => 'වැඩි වර්ණ වෙනස';

  @override
  String get catAppeal => 'වැරදීමකින් ලැයිස්තුගත කර ඇත';

  @override
  String get appealRequest => 'මෙම අඩවිය ලැයිස්තුවෙන් ඉවත් කරන ලෙස ඉල්ලයි';

  @override
  String get appealConfirm => 'පිළිගෙන මෙම අඩවිය ලැයිස්තුවෙන් ඉවත් කරන්නද?';

  @override
  String get greeting => 'ආයුබෝවන්';

  @override
  String get forBusiness => 'ව්‍යාපාර සඳහා';

  @override
  String get addPicture => 'තිරරුවක් එක් කරන්න';

  @override
  String get pictureNote =>
      'මෙම පින්තූරය උඩුගත කර ඔබ තෝරන අයට පෙන්වනු ලැබේ. එහි නම් සහ අංක තිබිය හැක.';

  @override
  String get removePicture => 'පින්තූරය ඉවත් කරන්න';

  @override
  String get alertChoose => 'ඉහළ අවදානම් පරීක්ෂා ගැන කෙනෙකුට දන්වන්න';

  @override
  String get alertExplain =>
      'ඔබට ඉහළ අවදානම් පරීක්ෂාවක් තිබුණු බව පමණක් ඔවුන්ට කියනු ලැබේ, එහි අන්තර්ගතය නොවේ. ඔබ කෙනෙකු තෝරන තුරු අක්‍රියයි.';

  @override
  String highRiskFrom(String name) {
    return '$name හට ඉහළ අවදානම් පරීක්ෂාවක් තිබුණි. ඔවුන්ව සම්බන්ධ කරගැනීම සලකා බලන්න.';
  }

  @override
  String get notifyRisk => 'අවදානමක් ගැන කෙනෙක් දන්වන විට මට කියන්න';

  @override
  String get support => 'උදව් සහ සහාය';

  @override
  String get supportExplain =>
      'ප්‍රශ්නයක් අසන්න හෝ ගැටලුවක් වාර්තා කරන්න. කේත, මුරපද හෝ කාඩ්පත් අංක ඇතුළත් නොකරන්න. පිළිතුරු මෙහි දිස්වේ.';

  @override
  String get topicAccount => 'ගිණුම';

  @override
  String get topicPrivacy => 'පෞද්ගලිකත්වය';

  @override
  String get topicSafety => 'ආරක්ෂාව';

  @override
  String get topicProblem => 'යමක් ක්‍රියා නොකරයි';

  @override
  String get topicOther => 'වෙනත්';

  @override
  String get waitingReply => 'පිළිතුරක් බලාපොරොත්තුවෙන්';

  @override
  String get supportReplied => 'සහාය කණ්ඩායම පිළිතුරු දී ඇත';

  @override
  String get supportDesk => 'විවෘත ඉල්ලීම්';

  @override
  String get addSite => 'තහවුරු කළ හානිකර අඩවියක් ලැයිස්තුගත කරන්න';

  @override
  String get addSiteConfirm => 'මෙම අඩවිය ලැයිස්තුවට එක් කරන්නද?';

  @override
  String get sharingHistory => 'මා බෙදා ගත් දේ';

  @override
  String get sendRequest => 'ඉල්ලීම යවන්න';

  @override
  String get supportMessage => 'ඔබේ ප්‍රශ්නය හෝ ගැටලුව';

  @override
  String get replyField => 'ඔබේ පිළිතුර';

  @override
  String get sendReply => 'පිළිතුර යවන්න';

  @override
  String get pushTitle => 'මෙම දුරකථනයට දන්වන්න';

  @override
  String get pushNote =>
      'මේවා Google හරහා ලැබේ. පණිවිඩයේ කවුද හෝ කුමක් ගැනද යන්න කිසිවිට නොකියවේ.';

  @override
  String get pushDenied =>
      'දැනුම්දීම් සක්‍රිය කළ නොහැකි විය. දුරකථන සැකසුම් තුළ SafeLink සඳහා ඒවාට අවසර දෙන්න.';

  @override
  String get quietTitle => 'නිහඬ වේලාව';

  @override
  String get quietFrom => 'සිට';

  @override
  String get quietTo => 'දක්වා';

  @override
  String get twoStep => 'පියවර දෙකේ පිවිසුම';

  @override
  String get twoStepExplain =>
      'පිවිසෙන විට authenticator යෙදුමකින් කේතයක්ද ඉල්ලයි, එබැවින් මුරපදය පමණක් ප්‍රමාණවත් නොවේ. මේ කේතය ඉල්ලා SafeLink කිසි විටක ඔබට ඇමතුමක් හෝ පණිවිඩයක් නොයවයි.';

  @override
  String get twoStepOn => 'පියවර දෙකේ පිවිසුම සක්‍රියයි';

  @override
  String get setUp => 'සකසන්න';

  @override
  String get turnOff => 'අක්‍රිය කරන්න';

  @override
  String get twoStepAddKey =>
      'authenticator යෙදුමේ setup key ඇතුළත් කිරීම තෝරා, මේ යතුර අලවා, එහි පෙන්වන ඉලක්කම් හයේ කේතය ටයිප් කරන්න.';

  @override
  String get copyKey => 'යතුර පිටපත් කරන්න';

  @override
  String get copyCodes => 'කේත පිටපත් කරන්න';

  @override
  String get copied => 'පිටපත් කරන ලදී';

  @override
  String get authenticatorCode => 'authenticator යෙදුමේ කේතය';

  @override
  String get codeOrBackup => 'authenticator කේතය හෝ උපස්ථ කේතය';

  @override
  String get twoStepBackupExplain =>
      'මේ උපස්ථ කේත මේ දුරකථනයේ පමණක් නොව ආරක්ෂිත තැනක තබන්න. authenticator නැති වුවහොත් එක් එක් කේතය එක් වරක් භාවිත කළ හැක. ඒවා පෙන්වන්නේ දැන් පමණි.';

  @override
  String get twoStepSaved => 'මම ඒවා සුරැකුවා';

  @override
  String get twoStepWrong =>
      'එම කේතය ක්‍රියා කළේ නැත. නවතම කේතය හෝ උපස්ථ කේතයක් උත්සාහ කරන්න.';

  @override
  String get eventTwoStepOn => 'පියවර දෙකේ පිවිසුම සක්‍රිය කරන ලදී';

  @override
  String get eventTwoStepOff => 'පියවර දෙකේ පිවිසුම අක්‍රිය කරන ලදී';

  @override
  String backupCodesLeft(int count) {
    return 'ඉතිරි උපස්ථ කේත: $count';
  }

  @override
  String get crashTitle => 'බිඳවැටීම් වාර්තා යවන්න';

  @override
  String get crashNote =>
      'යෙදුම අසාර්ථක වුවහොත්, දෝෂයේ වර්ගය සහ එය කේතයේ සිදු වූ තැන යවයි. ඔබ ටයිප් කළ කිසිවක් හෝ ඔබේ ගිණුමට සම්බන්ධ කිසිවක් නොයවයි.';

  @override
  String verifiedOn(String date) {
    return 'පරීක්ෂා කළ දිනය $date';
  }

  @override
  String get crashReports => 'බිඳවැටීම් වාර්තා';

  @override
  String get noCrashReports => 'තවම බිඳවැටීම් වාර්තා නැත.';
}
