import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/backup.dart';
import '../../core/providers.dart';
import '../../core/push.dart';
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

  Future<void> _push(bool on) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final store = ref.read(storeProvider);
    final push = ref.read(pushProvider);
    final api = ref.read(apiProvider);
    var allowed = true;
    final done = await attempt(context, () async {
      if (on) {
        allowed = await registerPush(
          api,
          store,
          push,
          ref.read(languageProvider),
        );
      } else {
        await api.removePush();
        await push.disable();
      }
    });
    if (done && allowed) await store.setPush(on);
    if (!allowed) {
      messenger.showSnackBar(SnackBar(content: Text(l.pushDenied)));
    }
    if (mounted) setState(() {});
  }

  Future<void> _quiet({bool? on, int? from, int? to}) async {
    final store = ref.read(storeProvider);
    await store.setQuiet(on: on, from: from, to: to);
    if (!mounted) return;
    await attempt(
      context,
      () => registerPush(
        ref.read(apiProvider),
        store,
        ref.read(pushProvider),
        ref.read(languageProvider),
      ),
    );
    if (mounted) setState(() {});
  }

  Widget _time(String label, int minutes, ValueChanged<int> onPicked) {
    final time = TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
    return ListTile(
      title: Text(label),
      trailing: Text(time.format(context)),
      onTap: () async {
        final picked = await showTimePicker(
          context: context,
          initialTime: time,
        );
        if (picked != null) onPicked(picked.hour * 60 + picked.minute);
      },
    );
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
    final store = ref.read(storeProvider);
    if (store.push) {
      // Signed out or offline: deleting the token below still stops delivery.
      try {
        await ref.read(apiProvider).removePush();
      } catch (_) {}
      await forgetPush(store, ref.read(pushProvider));
    }
    await store.clearPersonal();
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
      (
        l.featurePush,
        !ref.read(pushProvider).supported
            ? l.stateUnavailable
            : ref.read(storeProvider).push
            ? l.stateActive
            : l.stateOff,
      ),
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
            if (ref.read(pushProvider).supported) ...[
              SwitchListTile(
                title: Text(l.pushTitle),
                subtitle: Text(l.pushNote),
                value: ref.read(storeProvider).push,
                onChanged: _push,
              ),
              if (ref.read(storeProvider).push) ...[
                SwitchListTile(
                  title: Text(l.quietTitle),
                  value: ref.read(storeProvider).quiet,
                  onChanged: (v) => _quiet(on: v),
                ),
                if (ref.read(storeProvider).quiet) ...[
                  _time(
                    l.quietFrom,
                    ref.read(storeProvider).quietFrom,
                    (v) => _quiet(from: v),
                  ),
                  _time(
                    l.quietTo,
                    ref.read(storeProvider).quietTo,
                    (v) => _quiet(to: v),
                  ),
                ],
              ],
            ],
          ],
        ),
        SwitchListTile(
          title: Text(l.backupTitle),
          subtitle: Text(l.backupNote),
          value: ref.read(storeProvider).backup,
          onChanged: _backup,
        ),
        SwitchListTile(
          title: Text(l.crashTitle),
          subtitle: Text(l.crashNote),
          value: ref.read(storeProvider).crashReports,
          onChanged: (v) async {
            await ref.read(storeProvider).setCrashReports(v);
            if (mounted) setState(() {});
          },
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
