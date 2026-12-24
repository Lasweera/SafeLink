import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/push.dart';
import '../../core/signed_in.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../check/result.dart';
import '../circle/common.dart';

final historyProvider = FutureProvider.autoDispose((ref) async {
  ref.watch(sessionProvider);
  final api = ref.read(apiProvider);
  final me = await api.me();
  return (keep: me['historyEnabled'] as bool, checks: await api.history());
}, retry: (_, _) => null);

/// What is kept, for how long, and how to remove it (PRIV-01).
class PrivacyScreen extends ConsumerWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final titles = {
      for (final p in ref.watch(protocolsProvider).value ?? const [])
        p.action: p.title,
    };
    final material = MaterialLocalizations.of(context);

    return SimplePage(
      title: l.privacyCentre,
      children: [
        Text(l.retentionExplain),
        ...signedInContent(
          context,
          ref.watch(historyProvider),
          (data) => [
            SwitchListTile(
              title: Text(l.keepHistory),
              subtitle: Text(l.keepHistoryOff),
              value: data.keep,
              onChanged: (value) async {
                await attempt(
                  context,
                  () => ref.read(apiProvider).setHistory(value),
                );
                ref.invalidate(historyProvider);
              },
            ),
            Heading(l.recentChecks),
            if (data.checks.isEmpty) Text(l.nothingHere),
            for (final c in data.checks)
              ListTile(
                title: Text(titles[c['action']] ?? c['action'] as String),
                subtitle: Text(
                  material.formatMediumDate(
                    DateTime.parse(c['evaluatedAt'] as String).toLocal(),
                  ),
                ),
                onTap: () => context.push('/result/${c['id']}'),
                trailing: IconButton(
                  tooltip: l.deleteLabel,
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    if (!await confirm(context, l.deleteCheck, l.deleteLabel)) {
                      return;
                    }
                    if (!context.mounted) return;
                    await attempt(
                      context,
                      () =>
                          ref.read(apiProvider).deleteCheck(c['id'] as String),
                    );
                    ref.invalidate(historyProvider);
                  },
                ),
              ),
            const Gap(24),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.group_outlined),
              title: Text(l.sharingHistory),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.go('/circle'),
            ),
            OutlinedButton(
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                await attempt(context, () async {
                  final data = await ref.read(apiProvider).exportData();
                  await Clipboard.setData(
                    ClipboardData(
                      text: const JsonEncoder.withIndent('  ').convert(data),
                    ),
                  );
                  messenger.showSnackBar(SnackBar(content: Text(l.exportDone)));
                });
              },
              child: Text(l.exportData),
            ),
            const Gap(8),
            TextButton(
              onPressed: () => context.push('/delete-account'),
              child: Text(l.deleteAccount),
            ),
          ],
        ),
      ],
    );
  }
}

class PastResultScreen extends ConsumerWidget {
  const PastResultScreen({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      FutureBuilder<Map<String, dynamic>>(
        future: ref
            .read(apiProvider)
            .pastResult(id, ref.watch(languageProvider)),
        builder: (context, snapshot) {
          if (snapshot.data case final result?) {
            return ResultScreen(result: result);
          }
          return Scaffold(
            appBar: AppBar(),
            body: Center(
              child: snapshot.hasError
                  ? Text(AppLocalizations.of(context).unavailable)
                  : const CircularProgressIndicator(),
            ),
          );
        },
      );
}

class DeleteAccountScreen extends ConsumerStatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  ConsumerState<DeleteAccountScreen> createState() => _DeleteAccountState();
}

class _DeleteAccountState extends ConsumerState<DeleteAccountScreen> {
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return SimplePage(
      title: l.deleteAccount,
      children: [
        Text(l.deleteAccountExplain),
        const Gap(),
        TextField(
          controller: _password,
          obscureText: true,
          decoration: InputDecoration(labelText: l.currentPassword),
        ),
        const Gap(),
        FilledButton(
          onPressed: () async {
            if (_password.text.isEmpty) return;
            if (!await confirm(
              context,
              l.deleteAccountExplain,
              l.deleteAccount,
            )) {
              return;
            }
            if (!context.mounted) return;
            final done = await attempt(
              context,
              () => ref.read(apiProvider).deleteAccount(_password.text),
            );
            if (!done) return;
            await forgetPush(ref.read(storeProvider), ref.read(pushProvider));
            await ref.read(storeProvider).clearPersonal();
            await ref.read(secretsProvider).write('familyPhrase', null);
            ref.invalidate(draftsProvider);
            ref.read(sessionProvider.notifier).changed();
            if (context.mounted) context.go('/home');
          },
          child: Text(l.deleteAccount),
        ),
      ],
    );
  }
}
