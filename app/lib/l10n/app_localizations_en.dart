// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'SafeLink';

  @override
  String get tagline =>
      'Know who to trust. Know when to stop. Know what to do.';

  @override
  String get welcomeBody =>
      'SafeLink helps you pause and check before you send money, share a code or give someone access. It cannot block scams or guarantee that anything is safe.';

  @override
  String get getStarted => 'Get started';

  @override
  String get chooseLanguage => 'Choose your language';

  @override
  String get continueLabel => 'Continue';

  @override
  String get tabHome => 'Home';

  @override
  String get tabCheck => 'Check';

  @override
  String get tabCircle => 'Circle';

  @override
  String get tabLearn => 'Learn';

  @override
  String get tabProfile => 'Profile';

  @override
  String get prompt => 'What are you about to do?';

  @override
  String get capabilityTitle => 'What SafeLink can do on this device';

  @override
  String get capabilityActive =>
      'Available: guided safety checks, message, link and screenshot checks, Trusted Circle, lessons and offline recovery steps.';

  @override
  String get capabilityInactive =>
      'Not available: call or SMS protection. SafeLink does not monitor your calls, messages or other apps.';

  @override
  String get somethingHappened => 'Something already happened?';

  @override
  String get getRecoverySteps => 'Get recovery steps';

  @override
  String get drafts => 'Not yet analysed';

  @override
  String get draftBody =>
      'This check is saved on your phone and has not been analysed. Until it is, do not share any code, send money, share your screen or install anything you were asked to.';

  @override
  String get analyseNow => 'Send and analyse';

  @override
  String get deleteLabel => 'Delete';

  @override
  String questionProgress(int current, int total) {
    return 'Question $current of $total';
  }

  @override
  String get back => 'Back';

  @override
  String get resultWhy => 'Why';

  @override
  String get resultNow => 'What to do now';

  @override
  String get resultDoNot => 'Do not';

  @override
  String get resultVerify => 'How to check';

  @override
  String get resultLimits => 'What this result cannot tell you';

  @override
  String get done => 'Done';

  @override
  String get signIn => 'Sign in';

  @override
  String get createAccount => 'Create account';

  @override
  String get signOut => 'Sign out';

  @override
  String get signInToAnalyse =>
      'Sign in to analyse your answers. Your check is saved.';

  @override
  String get email => 'Email or mobile number';

  @override
  String get password => 'Password (at least 10 characters)';

  @override
  String get verificationCode => '6-digit code we sent you';

  @override
  String get verify => 'Verify';

  @override
  String get privacyNotice =>
      'SafeLink stores your email address or mobile number and the answers to checks you send, for up to 90 days. For messages and links it keeps only the result and warning signs, not the text. You can delete your data or account under Profile.';

  @override
  String get errorFields => 'Check the details and try again.';

  @override
  String get errorOffline =>
      'Cannot reach SafeLink. Check your connection and try again.';

  @override
  String get errorOutdated =>
      'These questions have changed. Please update the app.';

  @override
  String get whatHappened => 'What happened?';

  @override
  String get recoveryNote =>
      'SafeLink cannot reverse a payment or guarantee recovery. Your progress stays on this phone unless you switch on backup.';

  @override
  String get language => 'Language';

  @override
  String get devices => 'Signed-in devices';

  @override
  String get thisDevice => 'This device';

  @override
  String get remove => 'Remove';

  @override
  String get confirmRemove => 'Sign this device out?';

  @override
  String get cancel => 'Cancel';

  @override
  String get checkSuspicious => 'Check a message or link';

  @override
  String get pasteHere => 'Paste the message or link here';

  @override
  String get pasteButton => 'Paste';

  @override
  String get previewTitle => 'This is what will be sent';

  @override
  String get previewNote =>
      'Long numbers are hidden first. SafeLink checks the wording and the form of links. It does not open links, and does not keep the text.';

  @override
  String get previewButton => 'Preview';

  @override
  String get analyseButton => 'Analyse';

  @override
  String get editButton => 'Edit';

  @override
  String get checking => 'Checking the wording and links…';

  @override
  String get signInForAnalysis =>
      'Sign in to analyse this. Nothing has been sent.';

  @override
  String get confirmedTitle => 'Confirmed by a threat list';

  @override
  String get suspiciousTitle => 'Warning signs';

  @override
  String get unknownTitle => 'What is not known';

  @override
  String listedBy(String source, String date) {
    return '$source, checked $date';
  }

  @override
  String get startCheck => 'Answer questions about this';

  @override
  String get wasThisHelpful => 'Was this result right?';

  @override
  String get feedbackYes => 'Seems right';

  @override
  String get feedbackNo => 'Seems wrong';

  @override
  String get thanks => 'Thank you.';

  @override
  String get circleIntro =>
      'People in your circle cannot see your checks. They see only what you choose to share, after you preview it, and you can stop sharing at any time.';

  @override
  String get signInForCircle => 'Sign in to use Trusted Circle.';

  @override
  String get sharedWithMe => 'Shared with me';

  @override
  String get sharedByMe => 'Shared by me';

  @override
  String get myCircles => 'My circles';

  @override
  String get createCircle => 'Create a circle';

  @override
  String get joinCircle => 'Join with a code';

  @override
  String get circleName => 'Circle name';

  @override
  String get yourName => 'Your name, as members will see it';

  @override
  String get invite => 'Invite someone';

  @override
  String get inviteExplain =>
      'Give this code only to the person you mean to invite. It works once and expires in 7 days.';

  @override
  String get copy => 'Copy';

  @override
  String get close => 'Close';

  @override
  String get invitationCode => 'Invitation code';

  @override
  String get checkCode => 'Check code';

  @override
  String invitedBy(String name, String email, String circle) {
    return '$name ($email) invited you to “$circle”.';
  }

  @override
  String get joinExplain =>
      'Join only if you know this person. Members see your name and a partly hidden email address. Joining does not let anyone see your checks.';

  @override
  String get accept => 'Join';

  @override
  String get decline => 'Decline';

  @override
  String get codeInvalid => 'This code is not valid. Ask for a new one.';

  @override
  String get organizer => 'Organizer';

  @override
  String get you => 'You';

  @override
  String removeMember(String name) {
    return 'Remove $name? They will lose access to what you shared in this circle.';
  }

  @override
  String get leaveCircle => 'Leave circle';

  @override
  String get deleteCircle => 'Delete circle';

  @override
  String get confirmCircle => 'Sharing in this circle will end. Continue?';

  @override
  String get askSomeone => 'Ask someone I trust';

  @override
  String get needMember =>
      'To share, first create a circle and invite someone in the Circle tab.';

  @override
  String get shareWith => 'Who should see it?';

  @override
  String get shareWhat => 'What should they see?';

  @override
  String get scopeSummary => 'Summary only';

  @override
  String get scopeAnswers => 'Summary and answers I choose';

  @override
  String get scopeFull => 'Full check: all answers and reasons';

  @override
  String get howLong => 'For how long?';

  @override
  String days(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get theyWillSee => 'They will see exactly this:';

  @override
  String get revokeExplain =>
      'You can stop sharing at any time. After that they cannot open it, but they may remember or have copied what they saw.';

  @override
  String get send => 'Share';

  @override
  String get advice => 'Advice';

  @override
  String get verdictStop => 'Do not go ahead';

  @override
  String get verdictVerify => 'Verify first';

  @override
  String get verdictComment => 'Just a comment';

  @override
  String get message => 'Message (optional). Never include codes or passwords.';

  @override
  String get reply => 'Send advice';

  @override
  String get stopSharing => 'Stop sharing';

  @override
  String get statusActive => 'Shared';

  @override
  String get statusRevoked => 'Sharing stopped';

  @override
  String get statusExpired => 'Expired';

  @override
  String get unavailable => 'This is no longer available.';

  @override
  String get nothingHere => 'Nothing here yet.';

  @override
  String get refresh => 'Refresh';

  @override
  String get goToCircle => 'Go to Circle';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get resetPassword => 'Reset password';

  @override
  String get sendCode => 'Send code';

  @override
  String get newPassword => 'New password (at least 10 characters)';

  @override
  String get passwordChanged => 'Password changed. Sign in with the new one.';

  @override
  String get securityCentre => 'Security';

  @override
  String get appLock => 'App lock';

  @override
  String get appLockExplain =>
      'Ask for your fingerprint, face or screen lock to open SafeLink. This protects this phone only and does not replace your password.';

  @override
  String get appLockUnavailable => 'Set up a screen lock on this device first.';

  @override
  String get unlock => 'Unlock';

  @override
  String get locked => 'SafeLink is locked';

  @override
  String get signOutOthers => 'Sign out all other devices';

  @override
  String get recentActivity => 'Recent security activity';

  @override
  String get eventSignedIn => 'Signed in';

  @override
  String get eventReuse =>
      'A used sign-in token was presented again. That device was signed out.';

  @override
  String get eventReset => 'Password reset';

  @override
  String get eventSignedOutOthers => 'Other devices signed out';

  @override
  String get privacyCentre => 'Privacy and data';

  @override
  String get retentionExplain =>
      'Checks are deleted after 90 days. Shared reviews are deleted when they expire, within 7 days. Backups may take longer to clear.';

  @override
  String get keepHistory => 'Keep my history';

  @override
  String get keepHistoryOff => 'When off, checks are deleted after one day.';

  @override
  String get recentChecks => 'Recent checks';

  @override
  String get deleteCheck =>
      'Delete this check? Anything you shared from it is removed too.';

  @override
  String get exportData => 'Copy my data';

  @override
  String get exportDone =>
      'Your data is copied. It is private: paste it only somewhere you trust.';

  @override
  String get deleteAccount => 'Delete my account';

  @override
  String get deleteAccountExplain =>
      'This deletes your account, checks and shares at once. Circles you organize are deleted. It cannot be undone.';

  @override
  String get currentPassword => 'Your password';

  @override
  String get notifications => 'Notifications';

  @override
  String get reviewWaiting => 'Someone asked for your advice';

  @override
  String get reviewAnswered => 'You received advice';

  @override
  String newNotifications(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count new notifications',
      one: '1 new notification',
    );
    return '$_temp0';
  }

  @override
  String get tipTitle => 'Safety tip';

  @override
  String get tip => 'A real bank will never ask you to tell anyone your OTP.';

  @override
  String get reportThreat => 'Report a harmful link';

  @override
  String get reportExplain =>
      'A moderator reviews reports. Only the website name is stored, not the rest of the link. Do not include personal details.';

  @override
  String get linkField => 'Link';

  @override
  String get categoryLabel => 'What kind of scam?';

  @override
  String get catBank => 'Fake bank';

  @override
  String get catDelivery => 'Parcel or delivery';

  @override
  String get catJob => 'Job offer';

  @override
  String get catInvestment => 'Investment or loan';

  @override
  String get catShopping => 'Online shopping';

  @override
  String get catOther => 'Other';

  @override
  String get noteField => 'Note (optional)';

  @override
  String get reportConsent => 'Send this to SafeLink for review';

  @override
  String get submit => 'Submit';

  @override
  String get myReports => 'My reports';

  @override
  String get statusPending => 'Waiting for review';

  @override
  String get statusApproved => 'Accepted';

  @override
  String get statusRejected => 'Not accepted';

  @override
  String get chooseScreenshot => 'Choose a screenshot';

  @override
  String get readText => 'Read the text on this phone';

  @override
  String get screenshotExplain =>
      'The image stays on this phone and is not uploaded. Only English-letter text can be read; Sinhala and Tamil text in images cannot.';

  @override
  String get noTextFound => 'No readable text was found in this image.';

  @override
  String get howTitle => 'How SafeLink works';

  @override
  String get howChecks => 'Answer a few questions before you act.';

  @override
  String get howAnalysis => 'Check a message or link you choose.';

  @override
  String get howHelp => 'Ask someone you trust, only when you choose to.';

  @override
  String get howRecovery => 'Get recovery steps if something happened.';

  @override
  String get lessonDone => 'Completed';

  @override
  String get quizTitle => 'Check your understanding';

  @override
  String get quizRight => 'Correct.';

  @override
  String get quizWrong => 'Not quite. Try again.';

  @override
  String get verifyIdentity => 'Check who is asking';

  @override
  String get verifyExplain =>
      'A caller\'s name, number, photo or voice can be faked. End the conversation, then contact them yourself using a number or website you already had.';

  @override
  String get officialSites => 'Official websites';

  @override
  String get notVerifiedYet =>
      'Source: SafeLink specification, 23 December 2026. Not yet independently verified.';

  @override
  String get familyPhrase => 'Family phrase';

  @override
  String get familyPhraseExplain =>
      'Agree a phrase with your family in person. Ask for it in an emergency call. It is stored only on this phone. Never use a password or PIN.';

  @override
  String get save => 'Save';

  @override
  String get show => 'Show';

  @override
  String get saved => 'Saved.';

  @override
  String get noNotifications =>
      'Your helper is only alerted on their phone if they switched notifications on in Settings. Otherwise they see it when they open SafeLink.';

  @override
  String get moderation => 'Moderation';

  @override
  String get pendingReports => 'Reports waiting for review';

  @override
  String get listFor => 'List this site for';

  @override
  String get approve => 'Approve';

  @override
  String get reject => 'Reject';

  @override
  String get approveConfirm =>
      'Warn everyone that this site is harmful? Approve only what you have checked.';

  @override
  String get listedSites => 'Listed sites';

  @override
  String get removeListing => 'Stop warning about this site?';

  @override
  String get addMessage => 'Add the message or link you received';

  @override
  String get addToCheck => 'Add this to my check';

  @override
  String get excerptField => 'Part of the message to include (optional)';

  @override
  String get excerptNote =>
      'Only what you type here is shared. Long numbers are hidden.';

  @override
  String get evidenceKeep =>
      'Keep evidence: screenshots, messages, transaction references and times. Do not delete them yet.';

  @override
  String get alreadyHaveAccount => 'I already have an account';

  @override
  String get offerLock =>
      'Lock SafeLink with your fingerprint, face or screen lock?';

  @override
  String get turnOn => 'Turn on';

  @override
  String get settingsHelp => 'Settings and help';

  @override
  String get notifyWaiting => 'Tell me when someone asks for advice';

  @override
  String get notifyAnswered => 'Tell me when I receive advice';

  @override
  String get onThisDevice => 'On this device';

  @override
  String get featureShare => 'Share text into SafeLink from other apps';

  @override
  String get featureScreenshot => 'Read text from screenshots';

  @override
  String get featurePush => 'Alerts when the app is closed';

  @override
  String get featureCalls => 'Call or SMS protection';

  @override
  String get stateActive => 'Active';

  @override
  String get stateOff => 'Off';

  @override
  String get stateUnavailable => 'Not available';

  @override
  String get clearPhone => 'Clear data saved on this phone';

  @override
  String get clearPhoneExplain =>
      'This removes drafts, checklist and lesson progress, the family phrase and app lock from this phone. Your account is not changed.';

  @override
  String get legalTitle => 'Privacy and limits';

  @override
  String get legalDraft =>
      'A full privacy policy and terms are not published yet. SafeLink is in testing.';

  @override
  String get limitsText =>
      'SafeLink cannot see your calls or messages, cannot stop or reverse a payment, and cannot promise that something is safe.';

  @override
  String get eventLocked => 'Sign-in paused after repeated wrong passwords';

  @override
  String get backupTitle => 'Back up my progress';

  @override
  String get backupNote =>
      'Saves finished lessons and ticked recovery steps to your account. Switching it off deletes that copy.';

  @override
  String get accessibility => 'Accessibility';

  @override
  String get textSize => 'Text size';

  @override
  String get textNormal => 'Normal';

  @override
  String get textLarge => 'Large';

  @override
  String get textLarger => 'Larger';

  @override
  String get highContrast => 'Higher contrast';

  @override
  String get catAppeal => 'Listed by mistake';

  @override
  String get appealRequest => 'Asks to remove this site from the list';

  @override
  String get appealConfirm => 'Accept and take this site off the list?';

  @override
  String get greeting => 'Hello';

  @override
  String get forBusiness => 'For businesses';

  @override
  String get addPicture => 'Add a screenshot';

  @override
  String get pictureNote =>
      'This picture will be uploaded and shown to the people you choose. It may show names and numbers.';

  @override
  String get removePicture => 'Remove picture';

  @override
  String get alertChoose => 'Alert someone about high-risk checks';

  @override
  String get alertExplain =>
      'They are told only that you had a high-risk check, not what it was. Off until you choose someone.';

  @override
  String highRiskFrom(String name) {
    return '$name had a high-risk check. Consider contacting them.';
  }

  @override
  String get notifyRisk => 'Tell me when someone alerts me about risk';

  @override
  String get support => 'Help and support';

  @override
  String get supportExplain =>
      'Ask a question or report a problem. Do not include codes, passwords or card numbers. Replies appear here.';

  @override
  String get topicAccount => 'Account';

  @override
  String get topicPrivacy => 'Privacy';

  @override
  String get topicSafety => 'Safety';

  @override
  String get topicProblem => 'Something is not working';

  @override
  String get topicOther => 'Other';

  @override
  String get waitingReply => 'Waiting for a reply';

  @override
  String get supportReplied => 'Support has replied';

  @override
  String get supportDesk => 'Open requests';

  @override
  String get addSite => 'List a verified harmful site';

  @override
  String get addSiteConfirm => 'Add this site to the list?';

  @override
  String get sharingHistory => 'What I have shared';

  @override
  String get sendRequest => 'Send request';

  @override
  String get supportMessage => 'Your question or problem';

  @override
  String get replyField => 'Your reply';

  @override
  String get sendReply => 'Send reply';

  @override
  String get pushTitle => 'Notify me on this phone';

  @override
  String get pushNote =>
      'Google delivers these. The message never says who or what it is about.';

  @override
  String get pushDenied =>
      'Notifications could not be switched on. Allow them for SafeLink in the phone’s settings.';

  @override
  String get quietTitle => 'Quiet hours';

  @override
  String get quietFrom => 'From';

  @override
  String get quietTo => 'Until';

  @override
  String get twoStep => 'Two-step sign-in';

  @override
  String get twoStepExplain =>
      'Signing in also asks for a code from an authenticator app, so your password alone is not enough. SafeLink will never call or message you to ask for this code.';

  @override
  String get twoStepOn => 'Two-step sign-in is on';

  @override
  String get setUp => 'Set up';

  @override
  String get turnOff => 'Turn off';

  @override
  String get twoStepAddKey =>
      'In your authenticator app, choose to enter a setup key, paste this key, then type the six-digit code it shows.';

  @override
  String get copyKey => 'Copy key';

  @override
  String get copyCodes => 'Copy codes';

  @override
  String get copied => 'Copied';

  @override
  String get authenticatorCode => 'Code from the authenticator app';

  @override
  String get codeOrBackup => 'Authenticator code or backup code';

  @override
  String get twoStepBackupExplain =>
      'Save these backup codes somewhere safe, not only on this phone. Each works once if you lose the authenticator. They are shown only now.';

  @override
  String get twoStepSaved => 'I have saved them';

  @override
  String get twoStepWrong =>
      'That code did not work. Try the newest code, or a backup code.';

  @override
  String get eventTwoStepOn => 'Two-step sign-in switched on';

  @override
  String get eventTwoStepOff => 'Two-step sign-in switched off';

  @override
  String backupCodesLeft(int count) {
    return 'Backup codes left: $count';
  }

  @override
  String get crashTitle => 'Send crash reports';

  @override
  String get crashNote =>
      'If the app fails, send the kind of error and where in the code it happened. Nothing you typed, and nothing linked to your account.';

  @override
  String verifiedOn(String date) {
    return 'Checked on $date';
  }

  @override
  String get crashReports => 'Crash reports';

  @override
  String get noCrashReports => 'No crash reports yet.';
}
