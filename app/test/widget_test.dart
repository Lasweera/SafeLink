import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:safelink/app.dart';
import 'package:safelink/core/api.dart';
import 'package:safelink/core/app_lock.dart';
import 'package:safelink/core/content_safety.dart';
import 'package:safelink/core/providers.dart';
import 'package:safelink/core/push.dart';
import 'package:safelink/core/screenshot.dart';
import 'package:safelink/core/storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeApi extends Api {
  FakeApi(this.failure) : super(_NoTokens());

  Exception? failure;

  final sent = <String>[];
  final shared = <Map<String, Object>>[];
  bool revoked = false;

  /// Set to make sign-in ask for a second code.
  String? secondCode;
  bool twoStepOn = false;

  @override
  Future<List<Map<String, dynamic>>> devices() async => [];

  @override
  Future<List<Map<String, dynamic>>> securityEvents() async => [];

  @override
  Future<bool> login(String email, String password, [String? code]) async {
    if (secondCode != null && code == null) return false;
    if (secondCode != null && code != secondCode) throw Exception('wrong');
    sent.add('login');
    return true;
  }

  @override
  Future<({bool enabled, int backupCodesLeft})> twoStep() async =>
      (enabled: twoStepOn, backupCodesLeft: 8);

  @override
  Future<String> setUpTwoStep(String password) async => 'SETUPKEY234567';

  @override
  Future<List<String>> enableTwoStep(String code) async {
    twoStepOn = true;
    return ['BACKUPCODE'];
  }

  final deleted = <String>[];

  @override
  Future<Map<String, dynamic>> me() async => {
    'historyEnabled': true,
    'mutedNotifications': muted,
    'role': role,
  };

  @override
  Future<List<Map<String, dynamic>>> history() async => [
    if (!deleted.contains('a9'))
      {
        'id': 'a9',
        'action': 'send_money',
        'evaluatedAt': '2026-12-20T10:00:00Z',
      },
  ];

  @override
  Future<void> deleteCheck(String id) async => deleted.add(id);

  @override
  Future<List<Map<String, dynamic>>> notifications() async => [];

  String role = 'user';
  final evidence = <(String, String)>[];
  List<String> muted = [];
  final uploads = <String>[];
  final alerted = <String>[];
  final asked = <(String, String)>[];
  final listed = <String>[];

  @override
  Future<String> upload(Uint8List bytes, String mime) async {
    uploads.add(mime);
    return 'f1';
  }

  @override
  Future<List<String>> alertRecipients(String circleId) async => alerted;

  @override
  Future<void> setAlertRecipients(String circleId, List<String> ids) async =>
      alerted
        ..clear()
        ..addAll(ids);

  @override
  Future<void> askSupport(String topic, String message) async =>
      asked.add((topic, message));

  @override
  Future<List<Map<String, dynamic>>> mySupport() async => [
    for (final a in asked) {'message': a.$2, 'reply': null},
  ];

  final replies = <String>[];
  @override
  Future<List<Map<String, dynamic>>> openSupport() async => [
    {'id': 's1', 'topic': 'problem', 'message': 'No code came'},
  ];

  @override
  Future<void> replySupport(String id, String reply) async =>
      replies.add(reply);

  final phones = <(String, (int, int)?)>[];
  bool phoneRemoved = false;

  @override
  Future<void> registerPush({
    required String token,
    required String language,
    required (int, int)? quiet,
    required int utcOffset,
  }) async => phones.add((token, quiet));

  @override
  Future<void> removePush() async => phoneRemoved = true;

  @override
  Future<void> addIndicator(String url, int days) async => listed.add(url);
  final savedLessons = <String>{'otp'};
  final savedSteps = <int>{};

  @override
  Future<List<Map<String, dynamic>>> recoveryCases() async => [
    {'guideId': 'sent_money', 'doneSteps': savedSteps.toList()},
  ];

  @override
  Future<String> openRecoveryCase(String guideId) async => 'c1';

  @override
  Future<void> setRecoveryStep(String caseId, int step, bool done) async =>
      done ? savedSteps.add(step) : savedSteps.remove(step);

  @override
  Future<List<Map<String, dynamic>>> lessonProgress() async => [
    for (final id in savedLessons) {'lessonId': id},
  ];

  @override
  Future<void> saveLessonProgress(String lessonId) async =>
      savedLessons.add(lessonId);

  @override
  Future<void> deleteProgressBackup() async {
    savedLessons.clear();
    savedSteps.clear();
  }

  @override
  Future<Map<String, dynamic>> addEvidence(
    String assessmentId,
    String analysisId,
    String language,
  ) async {
    evidence.add((assessmentId, analysisId));
    return {};
  }

  @override
  Future<Map<String, dynamic>> pastResult(String id, String language) async => {
    'assessmentId': id,
    'band': 'critical',
    'label': 'Critical risk',
    'immediateAction': 'Stop.',
    'reasons': ['Updated.'],
    'doNot': <String>[],
    'verification': 'Call your bank.',
    'limitations': <String>[],
  };

  @override
  Future<bool> get signedIn async => !signedOut;
  bool signedOut = false;

  @override
  Future<void> setMuted(List<String> types) async => muted = types;

  @override
  Future<Map<String, dynamic>> previewRecoveryShare(
    String guideId,
    Map<String, Object> share,
    String language,
  ) async => previewShare(guideId, share, language);

  @override
  Future<void> shareRecovery(
    String guideId,
    Map<String, Object> share,
    String requestKey,
  ) async => shared.add({...share, 'guideId': guideId});

  final decisions = <(String, bool, int)>[];

  @override
  Future<List<Map<String, dynamic>>> pendingReports() async => [
    if (decisions.isEmpty)
      {'id': 'r9', 'hostname': 'bad.example', 'category': 'job', 'note': ''},
  ];

  @override
  Future<List<Map<String, dynamic>>> indicators() async => [];

  @override
  Future<void> decideReport(String id, bool approve, int days) async =>
      decisions.add((id, approve, days));

  @override
  Future<Map<String, dynamic>> previewAnalysisShare(
    String analysisId,
    Map<String, Object> share,
    String language,
  ) async => previewShare(analysisId, share, language);

  @override
  Future<void> shareAnalysis(
    String analysisId,
    Map<String, Object> share,
    String requestKey,
  ) async => shared.add({...share, 'analysisId': analysisId});

  static const helper = {'id': 'h', 'name': 'Amma', 'email': 'a***@x.test'};
  static const content = {
    'action': 'Share a code',
    'label': 'Critical risk',
    'reasons': ['A code was requested.'],
    'answers': <Object>[],
  };

  @override
  Future<List<Map<String, dynamic>>> circles() async => [
    {
      'id': 'c',
      'name': 'Family',
      'role': 'organizer',
      'members': [
        {...helper, 'id': 'me', 'name': 'Me', 'you': true, 'role': 'organizer'},
        {...helper, 'you': false, 'role': 'member'},
      ],
    },
  ];

  @override
  Future<List<Map<String, dynamic>>> inbox(String language) async => [];

  @override
  Future<List<Map<String, dynamic>>> outbox(String language) async => [];

  @override
  Future<String> assessmentAction(String id) async => 'share_code';

  @override
  Future<Map<String, dynamic>> previewShare(
    String assessmentId,
    Map<String, Object> share,
    String language,
  ) async => {
    'to': [helper],
    'content': content,
  };

  @override
  Future<void> share(
    String assessmentId,
    Map<String, Object> share,
    String requestKey,
  ) async => shared.add(share);

  @override
  Future<Map<String, dynamic>> review(String id, String language) async => {
    'mine': true,
    'status': revoked ? 'revoked' : 'active',
    'from': helper,
    'to': [helper],
    'content': revoked ? null : content,
    'responses': <Object>[],
  };

  @override
  Future<void> revokeShare(String id) async => revoked = true;

  @override
  Future<Map<String, dynamic>> analyseContent(
    String content,
    String language,
  ) async {
    if (failure != null) throw failure!;
    sent.add(content);
    return {
      'id': '1',
      'band': 'critical',
      'label': 'Critical risk',
      'advice': 'Do not reply.',
      'confirmed': <Object>[],
      'suspicious': ['It asks for a code.'],
      'unknowns': ['The sender is unknown.'],
      'suggestedAction': 'share_code',
    };
  }

  @override
  Future<Map<String, dynamic>> analyse({
    required String action,
    required String protocolVersion,
    required Map<String, String> answers,
    required String language,
  }) async {
    if (failure != null) throw failure!;
    return {
      'assessmentId': 'a1',
      'band': 'critical',
      'label': 'Critical risk',
      'immediateAction': 'Stop.',
      'reasons': ['A code was requested.'],
      'doNot': ['Do not share it.'],
      'verification': 'Call your bank.',
      'limitations': ['Based on your answers.'],
    };
  }
}

class FakeAuthenticator implements Authenticator {
  bool allow = false;

  @override
  Future<bool> authenticate(String reason) async => allow;
}

class FakeReader extends ScreenshotReader {
  const FakeReader();

  @override
  bool get supported => true;
  @override
  Future<String?> pick() async => 'missing.png';
  @override
  Future<String> read(String path) async => 'Send your OTP now';
  @override
  Future<void> discard(String path) async {}
  @override
  Future<String?> pickForSharing() async => 'missing.png';
  @override
  Future<Uint8List> bytes(String path) async =>
      Uint8List.fromList([0x89, 0x50, 0x4e, 0x47]);
}

class FakePush extends PushClient {
  String? token = 'phone-token';
  bool disabled = false;

  @override
  bool get supported => true;
  @override
  Future<String?> enable() async => token;
  @override
  Future<void> disable() async => disabled = true;
}

class _NoTokens implements TokenStore {
  @override
  Future<String?> read(String key) async => null;
  @override
  Future<void> write(String key, String? value) async {}
}

void main() {
  late LocalStore store;
  late FakeApi api;
  late FakeAuthenticator authenticator;
  late FakePush push;

  Future<void> pump(
    WidgetTester tester, {
    Exception? failure,
    String? language = 'en',
    bool locked = false,
  }) async {
    // The cached asset future belongs to the previous test's fake clock.
    rootBundle.clear();
    SharedPreferences.setMockInitialValues({
      'language': ?language,
      'appLock': locked,
    });
    store = LocalStore(await SharedPreferences.getInstance());
    // Tall enough that the whole page is built.
    tester.view.physicalSize = const Size(600, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          storeProvider.overrideWithValue(store),
          apiProvider.overrideWithValue(api = FakeApi(failure)),
          authenticatorProvider.overrideWithValue(
            authenticator = FakeAuthenticator(),
          ),
          screenshotReaderProvider.overrideWithValue(const FakeReader()),
          pushProvider.overrideWithValue(push = FakePush()),
        ],
        child: const SafeLinkApp(),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pumpAndSettle();
  }

  Future<void> answerShareCode(WidgetTester tester) async {
    await tap(tester, 'Share a code');
    expect(find.text('Question 1 of 4'), findsOneWidget);
    await tap(tester, 'OTP, PIN or password');
    await tap(tester, 'I did, and I expected it');
    await tap(tester, 'No');
    await tap(tester, 'Yes, and it was confirmed');
  }

  testWidgets('sign-in asks for the second code when the account has one', (
    tester,
  ) async {
    await pump(tester);
    api.secondCode = '123456';
    api.signedOut = true;
    await tap(tester, 'Profile');
    await tap(tester, 'Sign in');
    await tester.enterText(find.byType(TextField).at(0), 'a@x.test');
    await tester.enterText(find.byType(TextField).at(1), 'long-password');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(api.sent, isEmpty);

    await tester.enterText(find.byType(TextField).at(2), '000000');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(find.textContaining('That code did not work'), findsOneWidget);

    await tester.enterText(find.byType(TextField).at(2), '123456');
    await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
    await tester.pumpAndSettle();
    expect(api.sent, ['login']);
  });

  testWidgets('two-step sign-in is set up and shows backup codes once', (
    tester,
  ) async {
    await pump(tester);
    await tap(tester, 'Profile');
    await tap(tester, 'Security');
    await tap(tester, 'Two-step sign-in');
    await tester.enterText(find.byType(TextField), 'long-password');
    await tap(tester, 'Set up');
    expect(find.text('SETUPKEY234567'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '123456');
    await tap(tester, 'Turn on');
    expect(find.text('BACKUPCODE'), findsOneWidget);
    await tap(tester, 'I have saved them');
    expect(find.text('BACKUPCODE'), findsNothing);
    expect(find.text('Two-step sign-in is on'), findsOneWidget);
  });

  for (final language in ['si', 'ta']) {
    testWidgets('system text works in $language', (tester) async {
      await pump(tester, language: language);
      final context = tester.element(find.byType(Scaffold).first);
      final material = MaterialLocalizations.of(context);
      expect(material.backButtonTooltip, isNot('Back'));
      expect(material.formatMediumDate(DateTime(2026, 1, 5)), isNotEmpty);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('first launch asks for a language', (tester) async {
    await pump(tester, language: null);
    await tap(tester, 'தமிழ்');
    await tap(tester, 'தொடங்குங்கள்');
    expect(store.language, 'ta');
    expect(find.text('நீங்கள் என்ன செய்யப் போகிறீர்கள்?'), findsOneWidget);
  });

  testWidgets('a completed check shows the result and clears the draft', (
    tester,
  ) async {
    await pump(tester);
    await answerShareCode(tester);
    expect(find.text('Critical risk'), findsOneWidget);
    expect(find.text('Stop.'), findsOneWidget);
    expect(store.drafts, isEmpty);
  });

  testWidgets('offline keeps a draft labelled as not analysed', (tester) async {
    await pump(tester, failure: OfflineException());
    await answerShareCode(tester);
    expect(find.text('Not yet analysed'), findsOneWidget);
    expect(find.textContaining('Cannot reach SafeLink'), findsOneWidget);
    expect(store.drafts.single.answers['code_type'], 'secret');
  });

  testWidgets('recovery steps work signed out and remember progress', (
    tester,
  ) async {
    await pump(tester);
    await tap(tester, 'Get recovery steps');
    await tap(tester, 'I sent money to a scammer');
    await tester.tap(find.byType(CheckboxListTile).first);
    await tester.pumpAndSettle();
    expect(store.doneSteps('sent_money'), {'0'});
  });

  testWidgets('a message is previewed with numbers hidden before sending', (
    tester,
  ) async {
    await pump(tester);
    await tap(tester, 'Check a message or link');
    await tester.enterText(
      find.byType(TextField),
      'Send OTP 483920 to bit.ly/a12345',
    );
    await tap(tester, 'Preview');
    expect(api.sent, isEmpty);
    await tap(tester, 'Analyse');
    expect(api.sent, ['Send OTP •••• to bit.ly/a12345']);
    expect(find.textContaining('It asks for a code.'), findsOneWidget);
  });

  testWidgets('text shared from another app waits for the user', (
    tester,
  ) async {
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('safelink/share'),
      (_) async => 'You have won a prize',
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        const MethodChannel('safelink/share'),
        null,
      ),
    );
    await pump(tester);
    expect(find.text('You have won a prize'), findsOneWidget);
    expect(api.sent, isEmpty);
  });

  testWidgets('a check is shared only after the preview', (tester) async {
    await pump(tester);
    await answerShareCode(tester);
    await tap(tester, 'Ask someone I trust');
    await tap(tester, 'Amma (a***@x.test)');
    await tap(tester, 'Preview');
    expect(find.text('They will see exactly this:'), findsOneWidget);
    expect(api.shared, isEmpty);
    await tap(tester, 'Share');
    expect(api.shared.single['scope'], 'summary');
    expect(api.shared.single['recipientIds'], ['h']);
  });

  testWidgets('stopping a share asks first and removes the content', (
    tester,
  ) async {
    await pump(tester);
    GoRouter.of(
      tester.element(find.text('What are you about to do?')),
    ).push('/review/r1');
    await tester.pumpAndSettle();
    await tap(tester, 'Stop sharing');
    expect(api.revoked, isFalse);
    await tester.tap(find.text('Stop sharing').last);
    await tester.pumpAndSettle();
    expect(api.revoked, isTrue);
    expect(
      find.text('A code was requested.', findRichText: true),
      findsNothing,
    );
    expect(find.text('Sharing stopped'), findsOneWidget);
  });

  testWidgets('the app lock stays until the owner unlocks', (tester) async {
    await pump(tester, locked: true);
    await tap(tester, 'Unlock');
    expect(find.text('SafeLink is locked'), findsOneWidget);
    authenticator.allow = true;
    await tap(tester, 'Unlock');
    expect(find.text('SafeLink is locked'), findsNothing);
  });

  testWidgets('a screenshot is read only after consent, and not sent', (
    tester,
  ) async {
    await pump(tester);
    await tap(tester, 'Check a message or link');
    await tap(tester, 'Choose a screenshot');
    expect(find.text('Send your OTP now'), findsNothing);
    await tap(tester, 'Read the text on this phone');
    expect(find.text('Send your OTP now'), findsOneWidget);
    expect(api.sent, isEmpty);
  });

  testWidgets('deleting a check from history asks first', (tester) async {
    await pump(tester);
    GoRouter.of(
      tester.element(find.text('What are you about to do?')),
    ).push('/privacy');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Delete'));
    await tester.pumpAndSettle();
    expect(api.deleted, isEmpty);
    await tester.tap(find.text('Delete').last);
    await tester.pumpAndSettle();
    expect(api.deleted, ['a9']);
  });

  testWidgets('a lesson is completed by the right answer, offline', (
    tester,
  ) async {
    await pump(tester, failure: OfflineException());
    await tap(tester, 'Learn');
    await tap(tester, 'The "bank" that needs your OTP');
    await tap(tester, 'Read the code quickly');
    expect(store.doneLessons, isEmpty);
    await tap(tester, 'Hang up and call the number on your card');
    expect(store.doneLessons, {'otp'});
  });

  testWidgets('a message check is shared only after the preview', (
    tester,
  ) async {
    await pump(tester);
    await tap(tester, 'Check a message or link');
    await tester.enterText(find.byType(TextField), 'Send your OTP now');
    await tap(tester, 'Preview');
    await tap(tester, 'Analyse');
    await tap(tester, 'Ask someone I trust');
    await tap(tester, 'Amma (a***@x.test)');
    await tap(tester, 'Preview');
    expect(api.shared, isEmpty);
    await tap(tester, 'Share');
    expect(api.shared.single['analysisId'], '1');
  });

  testWidgets('a moderator approves a report only after confirming', (
    tester,
  ) async {
    await pump(tester);
    api.role = 'moderator';
    await tap(tester, 'Profile');
    await tap(tester, 'Moderation');
    await tap(tester, 'Approve');
    expect(api.decisions, isEmpty);
    await tester.tap(find.text('Approve').last);
    await tester.pumpAndSettle();
    expect(api.decisions, [('r9', true, 30)]);
  });

  testWidgets('a received message can be added to a check', (tester) async {
    await pump(tester);
    await answerShareCode(tester);
    await tap(tester, 'Add the message or link you received');
    await tester.enterText(find.byType(TextField), 'Send your OTP now');
    await tap(tester, 'Preview');
    await tap(tester, 'Analyse');
    await tap(tester, 'Add this to my check');
    expect(api.evidence, [('a1', '1')]);
    expect(find.textContaining('Updated.'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('What are you about to do?'), findsOneWidget);
  });

  testWidgets('help can be asked for from a recovery checklist', (
    tester,
  ) async {
    await pump(tester);
    await tap(tester, 'Get recovery steps');
    await tap(tester, 'I sent money to a scammer');
    await tap(tester, 'Ask someone I trust');
    await tap(tester, 'Amma (a***@x.test)');
    await tap(tester, 'Preview');
    await tap(tester, 'Share');
    expect(api.shared.single['guideId'], 'sent_money');
  });

  testWidgets('notification categories can be switched off', (tester) async {
    await pump(tester);
    await tap(tester, 'Profile');
    await tap(tester, 'Settings and help');
    await tap(tester, 'Tell me when I receive advice');
    expect(api.muted, ['review_answered']);
  });

  testWidgets('progress is backed up only after switching it on', (
    tester,
  ) async {
    await pump(tester);
    await tap(tester, 'Get recovery steps');
    await tap(tester, 'I sent money to a scammer');
    await tester.tap(find.byType(CheckboxListTile).first);
    await tester.pumpAndSettle();
    expect(api.savedSteps, isEmpty);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tap(tester, 'Profile');
    await tap(tester, 'Settings and help');
    await tap(tester, 'Back up my progress');
    expect(api.savedSteps, {0});
    await tap(tester, 'Back up my progress');
    expect(api.savedSteps, isEmpty);
    expect(api.savedLessons, isEmpty);
  });

  testWidgets('larger text and contrast apply without breaking screens', (
    tester,
  ) async {
    await pump(tester);
    await tap(tester, 'Profile');
    await tap(tester, 'Settings and help');
    await tap(tester, 'Larger');
    await tap(tester, 'Higher contrast');
    final context = tester.element(find.text('Higher contrast'));
    expect(MediaQuery.textScalerOf(context).scale(10), closeTo(13, 0.01));
    expect(Theme.of(context).colorScheme.onSurface, Colors.black);
    await tester.pageBack();
    await tester.pumpAndSettle();
    for (final tab in ['Home', 'Learn', 'Profile']) {
      await tester.tap(find.text(tab).last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('a picture is uploaded at the preview, not when chosen', (
    tester,
  ) async {
    await pump(tester);
    await tap(tester, 'Get recovery steps');
    await tap(tester, 'I sent money to a scammer');
    await tap(tester, 'Ask someone I trust');
    await tap(tester, 'Amma (a***@x.test)');
    await tap(tester, 'Add a screenshot');
    expect(api.uploads, isEmpty);
    await tap(tester, 'Preview');
    expect(api.uploads, ['image/png']);
    await tap(tester, 'Share');
    expect(api.shared.single['attachmentId'], 'f1');
  });

  testWidgets('high-risk alerts go only to people who are chosen', (
    tester,
  ) async {
    await pump(tester);
    await tap(tester, 'Circle');
    await tap(tester, 'Alert someone about high-risk checks');
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pumpAndSettle();
    await tap(tester, 'Save');
    expect(api.alerted, hasLength(1));
  });

  testWidgets('a support request is sent from settings', (tester) async {
    await pump(tester);
    await tap(tester, 'Profile');
    await tap(tester, 'Settings and help');
    await tap(tester, 'Help and support');
    await tester.enterText(find.byType(TextField), 'The code never arrived');
    await tap(tester, 'Send request');
    expect(api.asked, [('problem', 'The code never arrived')]);
  });

  testWidgets('push is off until switched on, then quiet hours apply', (
    tester,
  ) async {
    await pump(tester);
    expect(api.phones, isEmpty);
    await tap(tester, 'Profile');
    await tap(tester, 'Settings and help');
    await tap(tester, 'Notify me on this phone');
    expect(api.phones.last, ('phone-token', null));
    await tap(tester, 'Quiet hours');
    expect(api.phones.last.$2, (1320, 420));
    await tap(tester, 'Notify me on this phone');
    expect(api.phoneRemoved, isTrue);
    expect(push.disabled, isTrue);
  });

  testWidgets('a refused permission leaves push off', (tester) async {
    await pump(tester);
    push.token = null;
    await tap(tester, 'Profile');
    await tap(tester, 'Settings and help');
    await tap(tester, 'Notify me on this phone');
    expect(api.phones, isEmpty);
    expect(find.textContaining('could not be switched on'), findsOneWidget);
    expect(store.push, isFalse);
  });

  testWidgets('support staff reply from the desk', (tester) async {
    await pump(tester);
    api.role = 'support';
    await tap(tester, 'Profile');
    await tap(tester, 'Settings and help');
    await tap(tester, 'Help and support');
    await tap(tester, 'No code came');
    await tester.enterText(find.byType(TextField).last, 'Ask for a new one');
    await tap(tester, 'Send reply');
    expect(api.replies, ['Ask for a new one']);
  });

  testWidgets('a moderator lists a site only after confirming', (tester) async {
    await pump(tester);
    api.role = 'moderator';
    await tap(tester, 'Profile');
    await tap(tester, 'Moderation');
    await tester.enterText(find.byType(TextField), 'https://bad.example');
    await tester.tap(
      find.widgetWithText(OutlinedButton, 'List a verified harmful site'),
    );
    await tester.pumpAndSettle();
    expect(api.listed, isEmpty);
    await tester.tap(find.text('List a verified harmful site').last);
    await tester.pumpAndSettle();
    expect(api.listed, ['https://bad.example']);
  });

  testWidgets('the business check is on the Check tab, not Home', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('A supplier changed payment details'), findsNothing);
    await tester.tap(find.text('Check').last);
    await tester.pumpAndSettle();
    await tap(tester, 'A supplier changed payment details');
    expect(find.text('Question 1 of 5'), findsOneWidget);
  });

  testWidgets('main screens meet tap-target and label guidelines', (
    tester,
  ) async {
    await pump(tester);
    final handle = tester.ensureSemantics();
    for (final tab in ['Home', 'Learn', 'Profile']) {
      await tester.tap(find.text(tab).last);
      await tester.pumpAndSettle();
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    }
    handle.dispose();
  });

  test('redaction hides codes and card numbers but keeps links', () {
    expect(
      redact('PIN 1234, card 4111 1111 1111 1111.'),
      'PIN ••••, card ••••.',
    );
    expect(
      redact('see http://10.20.30.40/1234'),
      'see http://10.20.30.40/1234',
    );
    expect(looksLikeLink('https://example.com/a'), isTrue);
    expect(looksLikeLink('open example.com now'), isFalse);
  });
}
