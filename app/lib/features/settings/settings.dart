import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/backup.dart';
import '../../core/providers.dart';
import '../../core/signed_in.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../circle/common.dart';

final mutedProvider = FutureProvider.autoDispose((ref) async {
  ref.watch(sessionProvider);
  final me = await ref.read(apiProvider).me();
  return List<String>.from(me['mutedNotifications'] as List? ?? const []);
}, retry: (_, _) => null);

/// Notification choices, what works on this phone, local data and limits
/// (PROF-01, spec 11.3 and 15).
class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsState();
}

class _SettingsState extends ConsumerState<SettingsScreen> {
  Future<void> _toggle(List<String> muted, String type, bool wanted) async {
    final next = [...muted.where((t) => t != type), if (!wanted) type];
    await attempt(context, () => ref.read(apiProvider).setMuted(next));
    ref.invalidate(mutedProvider);
  }

  Future<void> _backup(bool on) async {
    final api = ref.read(apiProvider);
    final store = ref.read(storeProvider);
    final done = await attempt(context, () async {
      if (on) {
        final guides = await ref.read(guidesProvider.future);
        await mergeProgress(api, store, [for (final g in guides) g.id]);
      } else {
        await api.deleteProgressBackup();
      }
    });
    if (done) await store.setBackup(on);
    if (mounted) setState(() {});
  }

  Future<void> _clear() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    if (!await confirm(context, l.clearPhoneExplain, l.clearPhone)) return;
    await ref.read(storeProvider).clearPersonal();
    await ref.read(secretsProvider).write('familyPhrase', null);
    ref.invalidate(draftsProvider);
    messenger.showSnackBar(SnackBar(content: Text(l.saved)));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final screenshots = ref.read(screenshotReaderProvider).supported;
    final features = [
      (l.featureShare, Platform.isAndroid ? l.stateActive : l.stateUnavailable),
      (l.featureScreenshot, screenshots ? l.stateActive : l.stateUnavailable),
      (l.appLock, ref.read(storeProvider).appLock ? l.stateActive : l.stateOff),
      (l.featurePush, l.stateUnavailable),
      (l.featureCalls, l.stateUnavailable),
    ];
    final display = ref.watch(displayProvider);
    return SimplePage(
      title: l.settingsHelp,
      children: [
        Heading(l.accessibility),
        Text(l.textSize),
        RadioGroup<int>(
          groupValue: display.textSize,
          onChanged: (v) => ref.read(displayProvider.notifier).set(textSize: v),
          child: Column(
            children: [
              for (final (i, label) in [
                l.textNormal,
                l.textLarge,
                l.textLarger,
              ].indexed)
                RadioListTile<int>(value: i, title: Text(label)),
            ],
          ),
        ),
        SwitchListTile(
          title: Text(l.highContrast),
          value: display.highContrast,
          onChanged: (v) =>
              ref.read(displayProvider.notifier).set(highContrast: v),
        ),
        Heading(l.notifications),
        ...signedInContent(
          context,
          ref.watch(mutedProvider),
          (muted) => [
            for (final (type, label) in [
              ('review_waiting', l.notifyWaiting),
              ('review_answered', l.notifyAnswered),
              ('high_risk_alert', l.notifyRisk),
            ])
              SwitchListTile(
                title: Text(label),
                value: !muted.contains(type),
                onChanged: (wanted) => _toggle(muted, type, wanted),
              ),
          ],
        ),
        SwitchListTile(
          title: Text(l.backupTitle),
          subtitle: Text(l.backupNote),
          value: ref.read(storeProvider).backup,
          onChanged: _backup,
        ),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.support_agent),
          title: Text(l.support),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => context.push('/support'),
        ),
        Heading(l.onThisDevice),
        for (final (name, state) in features)
          ListTile(dense: true, title: Text(name), trailing: Text(state)),
        Heading(l.legalTitle),
        Text(l.limitsText),
        const Gap(8),
        Text(l.privacyNotice),
        const Gap(8),
        Text(l.legalDraft),
        const Gap(24),
        OutlinedButton(onPressed: _clear, child: Text(l.clearPhone)),
      ],
    );
  }
}
