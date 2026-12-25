import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'core/app_lock.dart';
import 'core/providers.dart';
import 'core/push.dart';
import 'core/share.dart';
import 'core/theme.dart';
import 'features/admin/crash_reports.dart';
import 'features/analysis/analyse.dart';
import 'features/auth/sign_in.dart';
import 'features/check/assessment.dart';
import 'features/check/question_flow.dart';
import 'features/circle/circle.dart';
import 'features/circle/join.dart';
import 'features/circle/review.dart';
import 'features/circle/share.dart';
import 'features/home/home.dart';
import 'features/learning/learning.dart';
import 'features/moderation/moderation.dart';
import 'features/notifications/notifications.dart';
import 'features/privacy/privacy.dart';
import 'features/reports/report.dart';
import 'features/security/security.dart';
import 'features/security/two_step.dart';
import 'features/settings/settings.dart';
import 'features/support/support.dart';
import 'features/verify/verify.dart';
import 'features/onboarding/onboarding.dart';
import 'features/profile/profile.dart';
import 'features/recovery/recovery.dart';
import 'l10n/app_localizations.dart';

GoRouter _router(bool onboarded) {
  StatefulShellBranch tab(String path, WidgetBuilder build) =>
      StatefulShellBranch(
        routes: [GoRoute(path: path, builder: (context, _) => build(context))],
      );

  return GoRouter(
    initialLocation: onboarded ? '/home' : '/welcome',
    routes: [
      GoRoute(path: '/welcome', builder: (_, _) => const WelcomeScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, _, shell) => _Tabs(shell: shell),
        branches: [
          tab('/home', (_) => const HomeScreen()),
          tab('/check', (_) => const CheckScreen()),
          tab('/circle', (_) => const CircleScreen()),
          tab('/learn', (_) => const LearnScreen()),
          tab('/profile', (_) => const ProfileScreen()),
        ],
      ),
      GoRoute(
        path: '/check/:action',
        builder: (_, s) =>
            QuestionFlowScreen(action: s.pathParameters['action']!),
      ),
      GoRoute(
        path: '/draft/:action',
        builder: (_, s) => AssessmentScreen(
          action: s.pathParameters['action']!,
          sendNow: s.uri.queryParameters['send'] == '1',
        ),
      ),
      GoRoute(path: '/recovery', builder: (_, _) => const RecoveryScreen()),
      GoRoute(
        path: '/recovery/:id',
        builder: (_, s) => ChecklistScreen(guideId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/analyse',
        builder: (_, s) =>
            AnalyseScreen(checkId: s.uri.queryParameters['check']),
      ),
      GoRoute(path: '/join', builder: (_, _) => const JoinScreen()),
      GoRoute(
        path: '/share/:id',
        builder: (_, s) => ShareScreen(
          subjectId: s.pathParameters['id']!,
          type: s.uri.queryParameters['type'],
        ),
      ),
      GoRoute(
        path: '/review/:id',
        builder: (_, s) => ReviewScreen(reviewId: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/notifications',
        builder: (_, _) => const NotificationsScreen(),
      ),
      GoRoute(path: '/security', builder: (_, _) => const SecurityScreen()),
      GoRoute(path: '/privacy', builder: (_, _) => const PrivacyScreen()),
      GoRoute(
        path: '/delete-account',
        builder: (_, _) => const DeleteAccountScreen(),
      ),
      GoRoute(path: '/report', builder: (_, _) => const ReportScreen()),
      GoRoute(path: '/moderation', builder: (_, _) => const ModerationScreen()),
      GoRoute(
        path: '/crash-reports',
        builder: (_, _) => const CrashReportsScreen(),
      ),
      GoRoute(path: '/two-step', builder: (_, _) => const TwoStepScreen()),
      GoRoute(path: '/settings', builder: (_, _) => const SettingsScreen()),
      GoRoute(path: '/support', builder: (_, _) => const SupportScreen()),
      GoRoute(path: '/verify', builder: (_, _) => const VerifyScreen()),
      GoRoute(
        path: '/reset-password',
        builder: (_, _) => const ResetPasswordScreen(),
      ),
      GoRoute(
        path: '/result/:id',
        builder: (_, s) => PastResultScreen(id: s.pathParameters['id']!),
      ),
      GoRoute(
        path: '/lesson/:id',
        builder: (_, s) => LessonScreen(id: s.pathParameters['id']!),
      ),
      GoRoute(path: '/sign-in', builder: (_, _) => const SignInScreen()),
    ],
  );
}

class _Tabs extends ConsumerWidget {
  const _Tabs({required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (i) {
          // Sharing can change on other people's phones, so fetch it again.
          if (i == 2) ref.invalidate(circleDataProvider);
          if (i == 0) {
            ref.invalidate(notificationsProvider);
            ref.invalidate(historyProvider);
          }
          shell.goBranch(i, initialLocation: i == shell.currentIndex);
        },
        destinations: [
          for (final (icon, label) in [
            (Icons.home_outlined, l.tabHome),
            (Icons.fact_check_outlined, l.tabCheck),
            (Icons.group_outlined, l.tabCircle),
            (Icons.school_outlined, l.tabLearn),
            (Icons.person_outline, l.tabProfile),
          ])
            NavigationDestination(icon: Icon(icon), label: label),
        ],
      ),
    );
  }
}

class SafeLinkApp extends ConsumerStatefulWidget {
  const SafeLinkApp({super.key});

  @override
  ConsumerState<SafeLinkApp> createState() => _SafeLinkAppState();
}

class _SafeLinkAppState extends ConsumerState<SafeLinkApp> {
  late final _routes = _router(ref.read(storeProvider).language != null);

  @override
  void initState() {
    super.initState();
    listenForSharedText(_receive);
    _startPush();
  }

  /// Only after the user switched it on. Tokens change, so register each start.
  Future<void> _startPush() async {
    final store = ref.read(storeProvider);
    final push = ref.read(pushProvider);
    push.handle(
      () => _routes.push('/notifications'),
      () => ref.invalidate(notificationsProvider),
    );
    if (!store.push || !push.supported) return;
    try {
      await registerPush(
        ref.read(apiProvider),
        store,
        push,
        ref.read(languageProvider),
      );
    } catch (_) {
      // Offline or signed out; tried again next time.
    }
  }

  /// Shared content only fills the input. Nothing is sent without a preview.
  void _receive(String text) {
    if (!mounted) return;
    ref.read(sharedTextProvider.notifier).set(text);
    // Before onboarding it waits until the screen is opened.
    if (ref.read(storeProvider).language != null &&
        _routes.state.uri.path != '/analyse') {
      _routes.push('/analyse');
    }
  }

  @override
  void dispose() {
    _routes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Switching it on, or changing language, starts or refreshes delivery.
    ref.listen(languageProvider, (_, _) => _startPush());
    return _app(context);
  }

  Widget _app(BuildContext context) => MaterialApp.router(
    onGenerateTitle: (context) => AppLocalizations.of(context).appName,
    debugShowCheckedModeBanner: false,
    theme: safeLinkTheme(highContrast: ref.watch(displayProvider).highContrast),
    // Used when the phone itself asks for high contrast.
    highContrastTheme: safeLinkTheme(highContrast: true),
    locale: Locale(ref.watch(languageProvider)),
    // The generated list still points at the Material classes being retired.
    localizationsDelegates: const [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    supportedLocales: AppLocalizations.supportedLocales,
    routerConfig: _routes,
    builder: (context, child) {
      final extra = const [1.0, 1.15, 1.3][ref.watch(displayProvider).textSize];
      final media = MediaQuery.of(context);
      return MediaQuery(
        data: extra == 1
            ? media
            : media.copyWith(
                textScaler: TextScaler.linear(
                  media.textScaler.scale(1) * extra,
                ),
              ),
        child: LockGate(child: child!),
      );
    },
  );
}
