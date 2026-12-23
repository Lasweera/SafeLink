import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/signed_in.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../onboarding/onboarding.dart';

final signedInProvider = FutureProvider.autoDispose((ref) {
  ref.watch(sessionProvider);
  return ref.read(apiProvider).signedIn;
});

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
