import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_lock.dart';
import '../../core/providers.dart';
import '../../core/signed_in.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../circle/common.dart';

final securityProvider = FutureProvider.autoDispose((ref) async {
  ref.watch(sessionProvider);
  final api = ref.read(apiProvider);
  return (devices: await api.devices(), events: await api.securityEvents());
}, retry: (_, _) => null);

/// Devices, sessions, app lock and security events (SEC-01).
class SecurityScreen extends ConsumerStatefulWidget {
  const SecurityScreen({super.key});

  @override
  ConsumerState<SecurityScreen> createState() => _SecurityState();
}

class _SecurityState extends ConsumerState<SecurityScreen> {
  Future<void> _lock(bool enable) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    // Proving it works first avoids locking the user out.
    final ok = await ref.read(authenticatorProvider).authenticate(l.appLock);
    if (!ok) {
      messenger.showSnackBar(SnackBar(content: Text(l.appLockUnavailable)));
      return;
    }
    await ref.read(storeProvider).setAppLock(enable);
    if (mounted) setState(() {});
  }

  Future<void> _change(Future<void> Function() action) async {
    await attempt(context, action);
    ref.invalidate(securityProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final material = MaterialLocalizations.of(context);
    final events = {
      'signed_in': l.eventSignedIn,
      'refresh_token_reuse': l.eventReuse,
      'password_reset': l.eventReset,
      'signed_out_other_devices': l.eventSignedOutOthers,
      'sign_in_locked': l.eventLocked,
      'two_step_on': l.eventTwoStepOn,
      'two_step_off': l.eventTwoStepOff,
    };
    String when(Object? iso) {
      final time = DateTime.parse(iso as String).toLocal();
      return '${material.formatMediumDate(time)} '
          '${material.formatTimeOfDay(TimeOfDay.fromDateTime(time))}';
    }

    return SimplePage(
      title: l.securityCentre,
      children: [
        SwitchListTile(
          title: Text(l.appLock),
          subtitle: Text(l.appLockExplain),
          value: ref.read(storeProvider).appLock,
          onChanged: _lock,
        ),
        const Gap(),
        ...signedInContent(
          context,
          ref.watch(securityProvider),
          (data) => [
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.password_outlined),
              title: Text(l.twoStep),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/two-step'),
            ),
            Heading(l.devices),
            for (final d in data.devices)
              ListTile(
                title: Text(d['deviceName'] as String),
                subtitle: Text(
                  d['current'] == true ? l.thisDevice : when(d['lastUsedAt']),
                ),
                trailing: d['current'] == true
                    ? null
                    : TextButton(
                        onPressed: () async {
                          if (await confirm(
                            context,
                            l.confirmRemove,
                            l.remove,
                          )) {
                            await _change(
                              () => ref
                                  .read(apiProvider)
                                  .revokeDevice(d['id'] as String),
                            );
                          }
                        },
                        child: Text(l.remove),
                      ),
              ),
            OutlinedButton(
              onPressed: () async {
                if (await confirm(context, l.signOutOthers, l.signOut)) {
                  await _change(ref.read(apiProvider).signOutOthers);
                }
              },
              child: Text(l.signOutOthers),
            ),
            Heading(l.recentActivity),
            for (final e in data.events)
              ListTile(
                dense: true,
                title: Text(events[e['type']] ?? e['type'] as String),
                subtitle: Text(when(e['createdAt'])),
              ),
          ],
        ),
      ],
    );
  }
}
