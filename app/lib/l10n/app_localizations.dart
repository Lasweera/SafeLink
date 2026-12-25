import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_si.dart';
import 'app_localizations_ta.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('si'),
    Locale('ta'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'SafeLink'**
  String get appName;

  /// No description provided for @tagline.
  ///
  /// In en, this message translates to:
  /// **'Know who to trust. Know when to stop. Know what to do.'**
  String get tagline;

  /// No description provided for @welcomeBody.
  ///
  /// In en, this message translates to:
  /// **'SafeLink helps you pause and check before you send money, share a code or give someone access. It cannot block scams or guarantee that anything is safe.'**
  String get welcomeBody;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get started'**
  String get getStarted;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get chooseLanguage;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @tabHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get tabHome;

  /// No description provided for @tabCheck.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get tabCheck;

  /// No description provided for @tabCircle.
  ///
  /// In en, this message translates to:
  /// **'Circle'**
  String get tabCircle;

  /// No description provided for @tabLearn.
  ///
  /// In en, this message translates to:
  /// **'Learn'**
  String get tabLearn;

  /// No description provided for @tabProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get tabProfile;

  /// No description provided for @prompt.
  ///
  /// In en, this message translates to:
  /// **'What are you about to do?'**
  String get prompt;

  /// No description provided for @capabilityTitle.
  ///
  /// In en, this message translates to:
  /// **'What SafeLink can do on this device'**
  String get capabilityTitle;

  /// No description provided for @capabilityActive.
  ///
  /// In en, this message translates to:
  /// **'Available: guided safety checks, message, link and screenshot checks, Trusted Circle, lessons and offline recovery steps.'**
  String get capabilityActive;

  /// No description provided for @capabilityInactive.
  ///
  /// In en, this message translates to:
  /// **'Not available: call or SMS protection. SafeLink does not monitor your calls, messages or other apps.'**
  String get capabilityInactive;

  /// No description provided for @somethingHappened.
  ///
  /// In en, this message translates to:
  /// **'Something already happened?'**
  String get somethingHappened;

  /// No description provided for @getRecoverySteps.
  ///
  /// In en, this message translates to:
  /// **'Get recovery steps'**
  String get getRecoverySteps;

  /// No description provided for @drafts.
  ///
  /// In en, this message translates to:
  /// **'Not yet analysed'**
  String get drafts;

  /// No description provided for @draftBody.
  ///
  /// In en, this message translates to:
  /// **'This check is saved on your phone and has not been analysed. Until it is, do not share any code, send money, share your screen or install anything you were asked to.'**
  String get draftBody;

  /// No description provided for @analyseNow.
  ///
  /// In en, this message translates to:
  /// **'Send and analyse'**
  String get analyseNow;

  /// No description provided for @deleteLabel.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteLabel;

  /// No description provided for @questionProgress.
  ///
  /// In en, this message translates to:
  /// **'Question {current} of {total}'**
  String questionProgress(int current, int total);

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @resultWhy.
  ///
  /// In en, this message translates to:
  /// **'Why'**
  String get resultWhy;

  /// No description provided for @resultNow.
  ///
  /// In en, this message translates to:
  /// **'What to do now'**
  String get resultNow;

  /// No description provided for @resultDoNot.
  ///
  /// In en, this message translates to:
  /// **'Do not'**
  String get resultDoNot;

  /// No description provided for @resultVerify.
  ///
  /// In en, this message translates to:
  /// **'How to check'**
  String get resultVerify;

  /// No description provided for @resultLimits.
  ///
  /// In en, this message translates to:
  /// **'What this result cannot tell you'**
  String get resultLimits;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signInToAnalyse.
  ///
  /// In en, this message translates to:
  /// **'Sign in to analyse your answers. Your check is saved.'**
  String get signInToAnalyse;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email or mobile number'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password (at least 10 characters)'**
  String get password;

  /// No description provided for @verificationCode.
  ///
  /// In en, this message translates to:
  /// **'6-digit code we sent you'**
  String get verificationCode;

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verify;

  /// No description provided for @privacyNotice.
  ///
  /// In en, this message translates to:
  /// **'SafeLink stores your email address or mobile number and the answers to checks you send, for up to 90 days. For messages and links it keeps only the result and warning signs, not the text. You can delete your data or account under Profile.'**
  String get privacyNotice;

  /// No description provided for @errorFields.
  ///
  /// In en, this message translates to:
  /// **'Check the details and try again.'**
  String get errorFields;

  /// No description provided for @errorOffline.
  ///
  /// In en, this message translates to:
  /// **'Cannot reach SafeLink. Check your connection and try again.'**
  String get errorOffline;

  /// No description provided for @errorOutdated.
  ///
  /// In en, this message translates to:
  /// **'These questions have changed. Please update the app.'**
  String get errorOutdated;

  /// No description provided for @whatHappened.
  ///
  /// In en, this message translates to:
  /// **'What happened?'**
  String get whatHappened;

  /// No description provided for @recoveryNote.
  ///
  /// In en, this message translates to:
  /// **'SafeLink cannot reverse a payment or guarantee recovery. Your progress stays on this phone unless you switch on backup.'**
  String get recoveryNote;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @devices.
  ///
  /// In en, this message translates to:
  /// **'Signed-in devices'**
  String get devices;

  /// No description provided for @thisDevice.
  ///
  /// In en, this message translates to:
  /// **'This device'**
  String get thisDevice;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @confirmRemove.
  ///
  /// In en, this message translates to:
  /// **'Sign this device out?'**
  String get confirmRemove;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @checkSuspicious.
  ///
  /// In en, this message translates to:
  /// **'Check a message or link'**
  String get checkSuspicious;

  /// No description provided for @pasteHere.
  ///
  /// In en, this message translates to:
  /// **'Paste the message or link here'**
  String get pasteHere;

  /// No description provided for @pasteButton.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get pasteButton;

  /// No description provided for @previewTitle.
  ///
  /// In en, this message translates to:
  /// **'This is what will be sent'**
  String get previewTitle;

  /// No description provided for @previewNote.
  ///
  /// In en, this message translates to:
  /// **'Long numbers are hidden first. SafeLink checks the wording and the form of links. It does not open links, and does not keep the text.'**
  String get previewNote;

  /// No description provided for @previewButton.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get previewButton;

  /// No description provided for @analyseButton.
  ///
  /// In en, this message translates to:
  /// **'Analyse'**
  String get analyseButton;

  /// No description provided for @editButton.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editButton;

  /// No description provided for @checking.
  ///
  /// In en, this message translates to:
  /// **'Checking the wording and links…'**
  String get checking;

  /// No description provided for @signInForAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Sign in to analyse this. Nothing has been sent.'**
  String get signInForAnalysis;

  /// No description provided for @confirmedTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirmed by a threat list'**
  String get confirmedTitle;

  /// No description provided for @suspiciousTitle.
  ///
  /// In en, this message translates to:
  /// **'Warning signs'**
  String get suspiciousTitle;

  /// No description provided for @unknownTitle.
  ///
  /// In en, this message translates to:
  /// **'What is not known'**
  String get unknownTitle;

  /// No description provided for @listedBy.
  ///
  /// In en, this message translates to:
  /// **'{source}, checked {date}'**
  String listedBy(String source, String date);

  /// No description provided for @startCheck.
  ///
  /// In en, this message translates to:
  /// **'Answer questions about this'**
  String get startCheck;

  /// No description provided for @wasThisHelpful.
  ///
  /// In en, this message translates to:
  /// **'Was this result right?'**
  String get wasThisHelpful;

  /// No description provided for @feedbackYes.
  ///
  /// In en, this message translates to:
  /// **'Seems right'**
  String get feedbackYes;

  /// No description provided for @feedbackNo.
  ///
  /// In en, this message translates to:
  /// **'Seems wrong'**
  String get feedbackNo;

  /// No description provided for @thanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you.'**
  String get thanks;

  /// No description provided for @circleIntro.
  ///
  /// In en, this message translates to:
  /// **'People in your circle cannot see your checks. They see only what you choose to share, after you preview it, and you can stop sharing at any time.'**
  String get circleIntro;

  /// No description provided for @signInForCircle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to use Trusted Circle.'**
  String get signInForCircle;

  /// No description provided for @sharedWithMe.
  ///
  /// In en, this message translates to:
  /// **'Shared with me'**
  String get sharedWithMe;

  /// No description provided for @sharedByMe.
  ///
  /// In en, this message translates to:
  /// **'Shared by me'**
  String get sharedByMe;

  /// No description provided for @myCircles.
  ///
  /// In en, this message translates to:
  /// **'My circles'**
  String get myCircles;

  /// No description provided for @createCircle.
  ///
  /// In en, this message translates to:
  /// **'Create a circle'**
  String get createCircle;

  /// No description provided for @joinCircle.
  ///
  /// In en, this message translates to:
  /// **'Join with a code'**
  String get joinCircle;

  /// No description provided for @circleName.
  ///
  /// In en, this message translates to:
  /// **'Circle name'**
  String get circleName;

  /// No description provided for @yourName.
  ///
  /// In en, this message translates to:
  /// **'Your name, as members will see it'**
  String get yourName;

  /// No description provided for @invite.
  ///
  /// In en, this message translates to:
  /// **'Invite someone'**
  String get invite;

  /// No description provided for @inviteExplain.
  ///
  /// In en, this message translates to:
  /// **'Give this code only to the person you mean to invite. It works once and expires in 7 days.'**
  String get inviteExplain;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @invitationCode.
  ///
  /// In en, this message translates to:
  /// **'Invitation code'**
  String get invitationCode;

  /// No description provided for @checkCode.
  ///
  /// In en, this message translates to:
  /// **'Check code'**
  String get checkCode;

  /// No description provided for @invitedBy.
  ///
  /// In en, this message translates to:
  /// **'{name} ({email}) invited you to “{circle}”.'**
  String invitedBy(String name, String email, String circle);

  /// No description provided for @joinExplain.
  ///
  /// In en, this message translates to:
  /// **'Join only if you know this person. Members see your name and a partly hidden email address. Joining does not let anyone see your checks.'**
  String get joinExplain;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get accept;

  /// No description provided for @decline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get decline;

  /// No description provided for @codeInvalid.
  ///
  /// In en, this message translates to:
  /// **'This code is not valid. Ask for a new one.'**
  String get codeInvalid;

  /// No description provided for @organizer.
  ///
  /// In en, this message translates to:
  /// **'Organizer'**
  String get organizer;

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you;

  /// No description provided for @removeMember.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}? They will lose access to what you shared in this circle.'**
  String removeMember(String name);

  /// No description provided for @leaveCircle.
  ///
  /// In en, this message translates to:
  /// **'Leave circle'**
  String get leaveCircle;

  /// No description provided for @deleteCircle.
  ///
  /// In en, this message translates to:
  /// **'Delete circle'**
  String get deleteCircle;

  /// No description provided for @confirmCircle.
  ///
  /// In en, this message translates to:
  /// **'Sharing in this circle will end. Continue?'**
  String get confirmCircle;

  /// No description provided for @askSomeone.
  ///
  /// In en, this message translates to:
  /// **'Ask someone I trust'**
  String get askSomeone;

  /// No description provided for @needMember.
  ///
  /// In en, this message translates to:
  /// **'To share, first create a circle and invite someone in the Circle tab.'**
  String get needMember;

  /// No description provided for @shareWith.
  ///
  /// In en, this message translates to:
  /// **'Who should see it?'**
  String get shareWith;

  /// No description provided for @shareWhat.
  ///
  /// In en, this message translates to:
  /// **'What should they see?'**
  String get shareWhat;

  /// No description provided for @scopeSummary.
  ///
  /// In en, this message translates to:
  /// **'Summary only'**
  String get scopeSummary;

  /// No description provided for @scopeAnswers.
  ///
  /// In en, this message translates to:
  /// **'Summary and answers I choose'**
  String get scopeAnswers;

  /// No description provided for @scopeFull.
  ///
  /// In en, this message translates to:
  /// **'Full check: all answers and reasons'**
  String get scopeFull;

  /// No description provided for @howLong.
  ///
  /// In en, this message translates to:
  /// **'For how long?'**
  String get howLong;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String days(int count);

  /// No description provided for @theyWillSee.
  ///
  /// In en, this message translates to:
  /// **'They will see exactly this:'**
  String get theyWillSee;

  /// No description provided for @revokeExplain.
  ///
  /// In en, this message translates to:
  /// **'You can stop sharing at any time. After that they cannot open it, but they may remember or have copied what they saw.'**
  String get revokeExplain;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get send;

  /// No description provided for @advice.
  ///
  /// In en, this message translates to:
  /// **'Advice'**
  String get advice;

  /// No description provided for @verdictStop.
  ///
  /// In en, this message translates to:
  /// **'Do not go ahead'**
  String get verdictStop;

  /// No description provided for @verdictVerify.
  ///
  /// In en, this message translates to:
  /// **'Verify first'**
  String get verdictVerify;

  /// No description provided for @verdictComment.
  ///
  /// In en, this message translates to:
  /// **'Just a comment'**
  String get verdictComment;

  /// No description provided for @message.
  ///
  /// In en, this message translates to:
  /// **'Message (optional). Never include codes or passwords.'**
  String get message;

  /// No description provided for @reply.
  ///
  /// In en, this message translates to:
  /// **'Send advice'**
  String get reply;

  /// No description provided for @stopSharing.
  ///
  /// In en, this message translates to:
  /// **'Stop sharing'**
  String get stopSharing;

  /// No description provided for @statusActive.
  ///
  /// In en, this message translates to:
  /// **'Shared'**
  String get statusActive;

  /// No description provided for @statusRevoked.
  ///
  /// In en, this message translates to:
  /// **'Sharing stopped'**
  String get statusRevoked;

  /// No description provided for @statusExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get statusExpired;

  /// No description provided for @unavailable.
  ///
  /// In en, this message translates to:
  /// **'This is no longer available.'**
  String get unavailable;

  /// No description provided for @nothingHere.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet.'**
  String get nothingHere;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @goToCircle.
  ///
  /// In en, this message translates to:
  /// **'Go to Circle'**
  String get goToCircle;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get resetPassword;

  /// No description provided for @sendCode.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get sendCode;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password (at least 10 characters)'**
  String get newPassword;

  /// No description provided for @passwordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed. Sign in with the new one.'**
  String get passwordChanged;

  /// No description provided for @securityCentre.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get securityCentre;

  /// No description provided for @appLock.
  ///
  /// In en, this message translates to:
  /// **'App lock'**
  String get appLock;

  /// No description provided for @appLockExplain.
  ///
  /// In en, this message translates to:
  /// **'Ask for your fingerprint, face or screen lock to open SafeLink. This protects this phone only and does not replace your password.'**
  String get appLockExplain;

  /// No description provided for @appLockUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Set up a screen lock on this device first.'**
  String get appLockUnavailable;

  /// No description provided for @unlock.
  ///
  /// In en, this message translates to:
  /// **'Unlock'**
  String get unlock;

  /// No description provided for @locked.
  ///
  /// In en, this message translates to:
  /// **'SafeLink is locked'**
  String get locked;

  /// No description provided for @signOutOthers.
  ///
  /// In en, this message translates to:
  /// **'Sign out all other devices'**
  String get signOutOthers;

  /// No description provided for @recentActivity.
  ///
  /// In en, this message translates to:
  /// **'Recent security activity'**
  String get recentActivity;

  /// No description provided for @eventSignedIn.
  ///
  /// In en, this message translates to:
  /// **'Signed in'**
  String get eventSignedIn;

  /// No description provided for @eventReuse.
  ///
  /// In en, this message translates to:
  /// **'A used sign-in token was presented again. That device was signed out.'**
  String get eventReuse;

  /// No description provided for @eventReset.
  ///
  /// In en, this message translates to:
  /// **'Password reset'**
  String get eventReset;

  /// No description provided for @eventSignedOutOthers.
  ///
  /// In en, this message translates to:
  /// **'Other devices signed out'**
  String get eventSignedOutOthers;

  /// No description provided for @privacyCentre.
  ///
  /// In en, this message translates to:
  /// **'Privacy and data'**
  String get privacyCentre;

  /// No description provided for @retentionExplain.
  ///
  /// In en, this message translates to:
  /// **'Checks are deleted after 90 days. Shared reviews are deleted when they expire, within 7 days. Backups may take longer to clear.'**
  String get retentionExplain;

  /// No description provided for @keepHistory.
  ///
  /// In en, this message translates to:
  /// **'Keep my history'**
  String get keepHistory;

  /// No description provided for @keepHistoryOff.
  ///
  /// In en, this message translates to:
  /// **'When off, checks are deleted after one day.'**
  String get keepHistoryOff;

  /// No description provided for @recentChecks.
  ///
  /// In en, this message translates to:
  /// **'Recent checks'**
  String get recentChecks;

  /// No description provided for @deleteCheck.
  ///
  /// In en, this message translates to:
  /// **'Delete this check? Anything you shared from it is removed too.'**
  String get deleteCheck;

  /// No description provided for @exportData.
  ///
  /// In en, this message translates to:
  /// **'Copy my data'**
  String get exportData;

  /// No description provided for @exportDone.
  ///
  /// In en, this message translates to:
  /// **'Your data is copied. It is private: paste it only somewhere you trust.'**
  String get exportDone;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete my account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountExplain.
  ///
  /// In en, this message translates to:
  /// **'This deletes your account, checks and shares at once. Circles you organize are deleted. It cannot be undone.'**
  String get deleteAccountExplain;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Your password'**
  String get currentPassword;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @reviewWaiting.
  ///
  /// In en, this message translates to:
  /// **'Someone asked for your advice'**
  String get reviewWaiting;

  /// No description provided for @reviewAnswered.
  ///
  /// In en, this message translates to:
  /// **'You received advice'**
  String get reviewAnswered;

  /// No description provided for @newNotifications.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 new notification} other{{count} new notifications}}'**
  String newNotifications(int count);

  /// No description provided for @tipTitle.
  ///
  /// In en, this message translates to:
  /// **'Safety tip'**
  String get tipTitle;

  /// No description provided for @tip.
  ///
  /// In en, this message translates to:
  /// **'A real bank will never ask you to tell anyone your OTP.'**
  String get tip;

  /// No description provided for @reportThreat.
  ///
  /// In en, this message translates to:
  /// **'Report a harmful link'**
  String get reportThreat;

  /// No description provided for @reportExplain.
  ///
  /// In en, this message translates to:
  /// **'A moderator reviews reports. Only the website name is stored, not the rest of the link. Do not include personal details.'**
  String get reportExplain;

  /// No description provided for @linkField.
  ///
  /// In en, this message translates to:
  /// **'Link'**
  String get linkField;

  /// No description provided for @categoryLabel.
  ///
  /// In en, this message translates to:
  /// **'What kind of scam?'**
  String get categoryLabel;

  /// No description provided for @catBank.
  ///
  /// In en, this message translates to:
  /// **'Fake bank'**
  String get catBank;

  /// No description provided for @catDelivery.
  ///
  /// In en, this message translates to:
  /// **'Parcel or delivery'**
  String get catDelivery;

  /// No description provided for @catJob.
  ///
  /// In en, this message translates to:
  /// **'Job offer'**
  String get catJob;

  /// No description provided for @catInvestment.
  ///
  /// In en, this message translates to:
  /// **'Investment or loan'**
  String get catInvestment;

  /// No description provided for @catShopping.
  ///
  /// In en, this message translates to:
  /// **'Online shopping'**
  String get catShopping;

  /// No description provided for @catOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get catOther;

  /// No description provided for @noteField.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteField;

  /// No description provided for @reportConsent.
  ///
  /// In en, this message translates to:
  /// **'Send this to SafeLink for review'**
  String get reportConsent;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @myReports.
  ///
  /// In en, this message translates to:
  /// **'My reports'**
  String get myReports;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for review'**
  String get statusPending;

  /// No description provided for @statusApproved.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get statusApproved;

  /// No description provided for @statusRejected.
  ///
  /// In en, this message translates to:
  /// **'Not accepted'**
  String get statusRejected;

  /// No description provided for @chooseScreenshot.
  ///
  /// In en, this message translates to:
  /// **'Choose a screenshot'**
  String get chooseScreenshot;

  /// No description provided for @readText.
  ///
  /// In en, this message translates to:
  /// **'Read the text on this phone'**
  String get readText;

  /// No description provided for @screenshotExplain.
  ///
  /// In en, this message translates to:
  /// **'The image stays on this phone and is not uploaded. Only English-letter text can be read; Sinhala and Tamil text in images cannot.'**
  String get screenshotExplain;

  /// No description provided for @noTextFound.
  ///
  /// In en, this message translates to:
  /// **'No readable text was found in this image.'**
  String get noTextFound;

  /// No description provided for @howTitle.
  ///
  /// In en, this message translates to:
  /// **'How SafeLink works'**
  String get howTitle;

  /// No description provided for @howChecks.
  ///
  /// In en, this message translates to:
  /// **'Answer a few questions before you act.'**
  String get howChecks;

  /// No description provided for @howAnalysis.
  ///
  /// In en, this message translates to:
  /// **'Check a message or link you choose.'**
  String get howAnalysis;

  /// No description provided for @howHelp.
  ///
  /// In en, this message translates to:
  /// **'Ask someone you trust, only when you choose to.'**
  String get howHelp;

  /// No description provided for @howRecovery.
  ///
  /// In en, this message translates to:
  /// **'Get recovery steps if something happened.'**
  String get howRecovery;

  /// No description provided for @lessonDone.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get lessonDone;

  /// No description provided for @quizTitle.
  ///
  /// In en, this message translates to:
  /// **'Check your understanding'**
  String get quizTitle;

  /// No description provided for @quizRight.
  ///
  /// In en, this message translates to:
  /// **'Correct.'**
  String get quizRight;

  /// No description provided for @quizWrong.
  ///
  /// In en, this message translates to:
  /// **'Not quite. Try again.'**
  String get quizWrong;

  /// No description provided for @verifyIdentity.
  ///
  /// In en, this message translates to:
  /// **'Check who is asking'**
  String get verifyIdentity;

  /// No description provided for @verifyExplain.
  ///
  /// In en, this message translates to:
  /// **'A caller\'s name, number, photo or voice can be faked. End the conversation, then contact them yourself using a number or website you already had.'**
  String get verifyExplain;

  /// No description provided for @officialSites.
  ///
  /// In en, this message translates to:
  /// **'Official websites'**
  String get officialSites;

  /// No description provided for @notVerifiedYet.
  ///
  /// In en, this message translates to:
  /// **'Source: SafeLink specification, 23 December 2026. Not yet independently verified.'**
  String get notVerifiedYet;

  /// No description provided for @familyPhrase.
  ///
  /// In en, this message translates to:
  /// **'Family phrase'**
  String get familyPhrase;

  /// No description provided for @familyPhraseExplain.
  ///
  /// In en, this message translates to:
  /// **'Agree a phrase with your family in person. Ask for it in an emergency call. It is stored only on this phone. Never use a password or PIN.'**
  String get familyPhraseExplain;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @show.
  ///
  /// In en, this message translates to:
  /// **'Show'**
  String get show;

  /// No description provided for @saved.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get saved;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'Your helper is only alerted on their phone if they switched notifications on in Settings. Otherwise they see it when they open SafeLink.'**
  String get noNotifications;

  /// No description provided for @moderation.
  ///
  /// In en, this message translates to:
  /// **'Moderation'**
  String get moderation;

  /// No description provided for @pendingReports.
  ///
  /// In en, this message translates to:
  /// **'Reports waiting for review'**
  String get pendingReports;

  /// No description provided for @listFor.
  ///
  /// In en, this message translates to:
  /// **'List this site for'**
  String get listFor;

  /// No description provided for @approve.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approve;

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reject;

  /// No description provided for @approveConfirm.
  ///
  /// In en, this message translates to:
  /// **'Warn everyone that this site is harmful? Approve only what you have checked.'**
  String get approveConfirm;

  /// No description provided for @listedSites.
  ///
  /// In en, this message translates to:
  /// **'Listed sites'**
  String get listedSites;

  /// No description provided for @removeListing.
  ///
  /// In en, this message translates to:
  /// **'Stop warning about this site?'**
  String get removeListing;

  /// No description provided for @addMessage.
  ///
  /// In en, this message translates to:
  /// **'Add the message or link you received'**
  String get addMessage;

  /// No description provided for @addToCheck.
  ///
  /// In en, this message translates to:
  /// **'Add this to my check'**
  String get addToCheck;

  /// No description provided for @excerptField.
  ///
  /// In en, this message translates to:
  /// **'Part of the message to include (optional)'**
  String get excerptField;

  /// No description provided for @excerptNote.
  ///
  /// In en, this message translates to:
  /// **'Only what you type here is shared. Long numbers are hidden.'**
  String get excerptNote;

  /// No description provided for @evidenceKeep.
  ///
  /// In en, this message translates to:
  /// **'Keep evidence: screenshots, messages, transaction references and times. Do not delete them yet.'**
  String get evidenceKeep;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get alreadyHaveAccount;

  /// No description provided for @offerLock.
  ///
  /// In en, this message translates to:
  /// **'Lock SafeLink with your fingerprint, face or screen lock?'**
  String get offerLock;

  /// No description provided for @turnOn.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get turnOn;

  /// No description provided for @settingsHelp.
  ///
  /// In en, this message translates to:
  /// **'Settings and help'**
  String get settingsHelp;

  /// No description provided for @notifyWaiting.
  ///
  /// In en, this message translates to:
  /// **'Tell me when someone asks for advice'**
  String get notifyWaiting;

  /// No description provided for @notifyAnswered.
  ///
  /// In en, this message translates to:
  /// **'Tell me when I receive advice'**
  String get notifyAnswered;

  /// No description provided for @onThisDevice.
  ///
  /// In en, this message translates to:
  /// **'On this device'**
  String get onThisDevice;

  /// No description provided for @featureShare.
  ///
  /// In en, this message translates to:
  /// **'Share text into SafeLink from other apps'**
  String get featureShare;

  /// No description provided for @featureScreenshot.
  ///
  /// In en, this message translates to:
  /// **'Read text from screenshots'**
  String get featureScreenshot;

  /// No description provided for @featurePush.
  ///
  /// In en, this message translates to:
  /// **'Alerts when the app is closed'**
  String get featurePush;

  /// No description provided for @featureCalls.
  ///
  /// In en, this message translates to:
  /// **'Call or SMS protection'**
  String get featureCalls;

  /// No description provided for @stateActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get stateActive;

  /// No description provided for @stateOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get stateOff;

  /// No description provided for @stateUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get stateUnavailable;

  /// No description provided for @clearPhone.
  ///
  /// In en, this message translates to:
  /// **'Clear data saved on this phone'**
  String get clearPhone;

  /// No description provided for @clearPhoneExplain.
  ///
  /// In en, this message translates to:
  /// **'This removes drafts, checklist and lesson progress, the family phrase and app lock from this phone. Your account is not changed.'**
  String get clearPhoneExplain;

  /// No description provided for @legalTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy and limits'**
  String get legalTitle;

  /// No description provided for @legalDraft.
  ///
  /// In en, this message translates to:
  /// **'A full privacy policy and terms are not published yet. SafeLink is in testing.'**
  String get legalDraft;

  /// No description provided for @limitsText.
  ///
  /// In en, this message translates to:
  /// **'SafeLink cannot see your calls or messages, cannot stop or reverse a payment, and cannot promise that something is safe.'**
  String get limitsText;

  /// No description provided for @eventLocked.
  ///
  /// In en, this message translates to:
  /// **'Sign-in paused after repeated wrong passwords'**
  String get eventLocked;

  /// No description provided for @backupTitle.
  ///
  /// In en, this message translates to:
  /// **'Back up my progress'**
  String get backupTitle;

  /// No description provided for @backupNote.
  ///
  /// In en, this message translates to:
  /// **'Saves finished lessons and ticked recovery steps to your account. Switching it off deletes that copy.'**
  String get backupNote;

  /// No description provided for @accessibility.
  ///
  /// In en, this message translates to:
  /// **'Accessibility'**
  String get accessibility;

  /// No description provided for @textSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get textSize;

  /// No description provided for @textNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get textNormal;

  /// No description provided for @textLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get textLarge;

  /// No description provided for @textLarger.
  ///
  /// In en, this message translates to:
  /// **'Larger'**
  String get textLarger;

  /// No description provided for @highContrast.
  ///
  /// In en, this message translates to:
  /// **'Higher contrast'**
  String get highContrast;

  /// No description provided for @catAppeal.
  ///
  /// In en, this message translates to:
  /// **'Listed by mistake'**
  String get catAppeal;

  /// No description provided for @appealRequest.
  ///
  /// In en, this message translates to:
  /// **'Asks to remove this site from the list'**
  String get appealRequest;

  /// No description provided for @appealConfirm.
  ///
  /// In en, this message translates to:
  /// **'Accept and take this site off the list?'**
  String get appealConfirm;

  /// No description provided for @greeting.
  ///
  /// In en, this message translates to:
  /// **'Hello'**
  String get greeting;

  /// No description provided for @forBusiness.
  ///
  /// In en, this message translates to:
  /// **'For businesses'**
  String get forBusiness;

  /// No description provided for @addPicture.
  ///
  /// In en, this message translates to:
  /// **'Add a screenshot'**
  String get addPicture;

  /// No description provided for @pictureNote.
  ///
  /// In en, this message translates to:
  /// **'This picture will be uploaded and shown to the people you choose. It may show names and numbers.'**
  String get pictureNote;

  /// No description provided for @removePicture.
  ///
  /// In en, this message translates to:
  /// **'Remove picture'**
  String get removePicture;

  /// No description provided for @alertChoose.
  ///
  /// In en, this message translates to:
  /// **'Alert someone about high-risk checks'**
  String get alertChoose;

  /// No description provided for @alertExplain.
  ///
  /// In en, this message translates to:
  /// **'They are told only that you had a high-risk check, not what it was. Off until you choose someone.'**
  String get alertExplain;

  /// No description provided for @highRiskFrom.
  ///
  /// In en, this message translates to:
  /// **'{name} had a high-risk check. Consider contacting them.'**
  String highRiskFrom(String name);

  /// No description provided for @notifyRisk.
  ///
  /// In en, this message translates to:
  /// **'Tell me when someone alerts me about risk'**
  String get notifyRisk;

  /// No description provided for @support.
  ///
  /// In en, this message translates to:
  /// **'Help and support'**
  String get support;

  /// No description provided for @supportExplain.
  ///
  /// In en, this message translates to:
  /// **'Ask a question or report a problem. Do not include codes, passwords or card numbers. Replies appear here.'**
  String get supportExplain;

  /// No description provided for @topicAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get topicAccount;

  /// No description provided for @topicPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get topicPrivacy;

  /// No description provided for @topicSafety.
  ///
  /// In en, this message translates to:
  /// **'Safety'**
  String get topicSafety;

  /// No description provided for @topicProblem.
  ///
  /// In en, this message translates to:
  /// **'Something is not working'**
  String get topicProblem;

  /// No description provided for @topicOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get topicOther;

  /// No description provided for @waitingReply.
  ///
  /// In en, this message translates to:
  /// **'Waiting for a reply'**
  String get waitingReply;

  /// No description provided for @supportReplied.
  ///
  /// In en, this message translates to:
  /// **'Support has replied'**
  String get supportReplied;

  /// No description provided for @supportDesk.
  ///
  /// In en, this message translates to:
  /// **'Open requests'**
  String get supportDesk;

  /// No description provided for @addSite.
  ///
  /// In en, this message translates to:
  /// **'List a verified harmful site'**
  String get addSite;

  /// No description provided for @addSiteConfirm.
  ///
  /// In en, this message translates to:
  /// **'Add this site to the list?'**
  String get addSiteConfirm;

  /// No description provided for @sharingHistory.
  ///
  /// In en, this message translates to:
  /// **'What I have shared'**
  String get sharingHistory;

  /// No description provided for @sendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get sendRequest;

  /// No description provided for @supportMessage.
  ///
  /// In en, this message translates to:
  /// **'Your question or problem'**
  String get supportMessage;

  /// No description provided for @replyField.
  ///
  /// In en, this message translates to:
  /// **'Your reply'**
  String get replyField;

  /// No description provided for @sendReply.
  ///
  /// In en, this message translates to:
  /// **'Send reply'**
  String get sendReply;

  /// No description provided for @pushTitle.
  ///
  /// In en, this message translates to:
  /// **'Notify me on this phone'**
  String get pushTitle;

  /// No description provided for @pushNote.
  ///
  /// In en, this message translates to:
  /// **'Google delivers these. The message never says who or what it is about.'**
  String get pushNote;

  /// No description provided for @pushDenied.
  ///
  /// In en, this message translates to:
  /// **'Notifications could not be switched on. Allow them for SafeLink in the phone’s settings.'**
  String get pushDenied;

  /// No description provided for @quietTitle.
  ///
  /// In en, this message translates to:
  /// **'Quiet hours'**
  String get quietTitle;

  /// No description provided for @quietFrom.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get quietFrom;

  /// No description provided for @quietTo.
  ///
  /// In en, this message translates to:
  /// **'Until'**
  String get quietTo;

  /// No description provided for @twoStep.
  ///
  /// In en, this message translates to:
  /// **'Two-step sign-in'**
  String get twoStep;

  /// No description provided for @twoStepExplain.
  ///
  /// In en, this message translates to:
  /// **'Signing in also asks for a code from an authenticator app, so your password alone is not enough. SafeLink will never call or message you to ask for this code.'**
  String get twoStepExplain;

  /// No description provided for @twoStepOn.
  ///
  /// In en, this message translates to:
  /// **'Two-step sign-in is on'**
  String get twoStepOn;

  /// No description provided for @setUp.
  ///
  /// In en, this message translates to:
  /// **'Set up'**
  String get setUp;

  /// No description provided for @turnOff.
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get turnOff;

  /// No description provided for @twoStepAddKey.
  ///
  /// In en, this message translates to:
  /// **'In your authenticator app, choose to enter a setup key, paste this key, then type the six-digit code it shows.'**
  String get twoStepAddKey;

  /// No description provided for @copyKey.
  ///
  /// In en, this message translates to:
  /// **'Copy key'**
  String get copyKey;

  /// No description provided for @copyCodes.
  ///
  /// In en, this message translates to:
  /// **'Copy codes'**
  String get copyCodes;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @authenticatorCode.
  ///
  /// In en, this message translates to:
  /// **'Code from the authenticator app'**
  String get authenticatorCode;

  /// No description provided for @codeOrBackup.
  ///
  /// In en, this message translates to:
  /// **'Authenticator code or backup code'**
  String get codeOrBackup;

  /// No description provided for @twoStepBackupExplain.
  ///
  /// In en, this message translates to:
  /// **'Save these backup codes somewhere safe, not only on this phone. Each works once if you lose the authenticator. They are shown only now.'**
  String get twoStepBackupExplain;

  /// No description provided for @twoStepSaved.
  ///
  /// In en, this message translates to:
  /// **'I have saved them'**
  String get twoStepSaved;

  /// No description provided for @twoStepWrong.
  ///
  /// In en, this message translates to:
  /// **'That code did not work. Try the newest code, or a backup code.'**
  String get twoStepWrong;

  /// No description provided for @eventTwoStepOn.
  ///
  /// In en, this message translates to:
  /// **'Two-step sign-in switched on'**
  String get eventTwoStepOn;

  /// No description provided for @eventTwoStepOff.
  ///
  /// In en, this message translates to:
  /// **'Two-step sign-in switched off'**
  String get eventTwoStepOff;

  /// No description provided for @backupCodesLeft.
  ///
  /// In en, this message translates to:
  /// **'Backup codes left: {count}'**
  String backupCodesLeft(int count);

  /// No description provided for @crashTitle.
  ///
  /// In en, this message translates to:
  /// **'Send crash reports'**
  String get crashTitle;

  /// No description provided for @crashNote.
  ///
  /// In en, this message translates to:
  /// **'If the app fails, send the kind of error and where in the code it happened. Nothing you typed, and nothing linked to your account.'**
  String get crashNote;

  /// No description provided for @verifiedOn.
  ///
  /// In en, this message translates to:
  /// **'Checked on {date}'**
  String verifiedOn(String date);

  /// No description provided for @crashReports.
  ///
  /// In en, this message translates to:
  /// **'Crash reports'**
  String get crashReports;

  /// No description provided for @noCrashReports.
  ///
  /// In en, this message translates to:
  /// **'No crash reports yet.'**
  String get noCrashReports;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'si', 'ta'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'si':
      return AppLocalizationsSi();
    case 'ta':
      return AppLocalizationsTa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
