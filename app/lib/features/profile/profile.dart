import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/push.dart';
import '../../core/signed_in.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../onboarding/onboarding.dart';

final signedInProvider = FutureProvider.autoDispose((ref) {
  ref.watch(sessionProvider);
  return ref.read(apiProvider).signedIn;
});

/// The server enforces the role; this only decides whether to show the entry.
final roleProvider = FutureProvider.autoDispose((ref) async {
  ref.watch(sessionProvider);
  return (await ref.read(apiProvider).me())['role'] as String?;
}, retry: (_, _) => null);

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return SimplePage(
      title: l.tabProfile,
      children: [
        Heading(l.language),
        const LanguagePicker(),
        const Gap(),
        for (final (icon, title, path) in [
          (Icons.shield_outlined, l.securityCentre, '/security'),
          (Icons.privacy_tip_outlined, l.privacyCentre, '/privacy'),
          (Icons.notifications_outlined, l.notifications, '/notifications'),
          (Icons.person_search_outlined, l.verifyIdentity, '/verify'),
          (Icons.flag_outlined, l.reportThreat, '/report'),
          (Icons.settings_outlined, l.settingsHelp, '/settings'),
          if (ref.watch(roleProvider).value == 'moderator')
            (Icons.gavel_outlined, l.moderation, '/moderation'),
          if (ref.watch(roleProvider).value == 'admin')
            (Icons.bug_report_outlined, l.crashReports, '/crash-reports'),
        ])
          ListTile(
            leading: Icon(icon),
            title: Text(title),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push(path),
          ),
        const Gap(),
        if (ref.watch(signedInProvider).value == true)
          OutlinedButton(
            onPressed: () async {
              await forgetPush(ref.read(storeProvider), ref.read(pushProvider));
              await ref.read(apiProvider).logout();
              ref.read(sessionProvider.notifier).changed();
            },
            child: Text(l.signOut),
          )
        else
          FilledButton(
            onPressed: () => context.push('/sign-in'),
            child: Text(l.signIn),
          ),
      ],
    );
  }
}
