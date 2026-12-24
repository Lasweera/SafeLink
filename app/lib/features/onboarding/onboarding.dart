import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';

/// Language names are shown in their own script.
const languageNames = {'en': 'English', 'si': 'සිංහල', 'ta': 'தமிழ்'};

class LanguagePicker extends ConsumerWidget {
  const LanguagePicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => RadioGroup<String>(
    groupValue: ref.watch(languageProvider),
    onChanged: (v) => ref.read(languageProvider.notifier).set(v!),
    child: Column(
      children: [
        for (final e in languageNames.entries)
          RadioListTile<String>(value: e.key, title: Text(e.value)),
      ],
    ),
  );
}

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context).textTheme;
    return Scaffold(
      body: PageBody(
        children: [
          const Gap(24),
          Text(l.appName, style: theme.displaySmall),
          const Gap(8),
          Text(l.tagline, style: theme.titleMedium),
          const Gap(),
          Text(l.welcomeBody),
          const Gap(),
          Text(l.howTitle, style: theme.titleMedium),
          for (final (icon, text) in [
            (Icons.fact_check_outlined, l.howChecks),
            (Icons.search, l.howAnalysis),
            (Icons.group_outlined, l.howHelp),
            (Icons.healing_outlined, l.howRecovery),
          ])
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Icon(icon),
              title: Text(text),
            ),
          const Gap(24),
          Text(l.chooseLanguage, style: theme.titleMedium),
          const LanguagePicker(),
          // A sample of the safety wording in the chosen language.
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.lightbulb_outline),
            title: Text(l.tip),
          ),
          const Gap(24),
          FilledButton(
            onPressed: () async {
              // Saving the choice marks onboarding as done.
              await ref
                  .read(languageProvider.notifier)
                  .set(ref.read(languageProvider));
              if (context.mounted) context.go('/home');
            },
            child: Text(l.getStarted),
          ),
          TextButton(
            onPressed: () async {
              await ref
                  .read(languageProvider.notifier)
                  .set(ref.read(languageProvider));
              if (!context.mounted) return;
              context.go('/home');
              context.push('/sign-in');
            },
            child: Text(l.alreadyHaveAccount),
          ),
        ],
      ),
    );
  }
}
