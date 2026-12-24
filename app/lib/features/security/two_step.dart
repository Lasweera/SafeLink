import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/signed_in.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';

final twoStepProvider = FutureProvider.autoDispose((ref) async {
  ref.watch(sessionProvider);
  return ref.read(apiProvider).twoStep();
}, retry: (_, _) => null);

/// Optional second sign-in step using an authenticator app (SEC-01).
class TwoStepScreen extends ConsumerStatefulWidget {
  const TwoStepScreen({super.key});

  @override
  ConsumerState<TwoStepScreen> createState() => _TwoStepState();
}

class _TwoStepState extends ConsumerState<TwoStepScreen> {
  final _password = TextEditingController();
  final _code = TextEditingController();
  String? _secret;
  List<String>? _backupCodes;

  @override
  void dispose() {
    _password.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _setUp() async {
    await attempt(context, () async {
      final secret = await ref.read(apiProvider).setUpTwoStep(_password.text);
      _password.clear();
      if (mounted) setState(() => _secret = secret);
    });
  }

  Future<void> _enable() async {
    await attempt(context, () async {
      final codes = await ref
          .read(apiProvider)
          .enableTwoStep(_code.text.trim());
      _code.clear();
      if (mounted) setState(() => _backupCodes = codes);
    });
  }

  Future<void> _disable() async {
    final ok = await attempt(
      context,
      () => ref
          .read(apiProvider)
          .disableTwoStep(_password.text, _code.text.trim()),
    );
    if (!ok || !mounted) return;
    _password.clear();
    _code.clear();
    setState(() => _secret = null);
    ref.invalidate(twoStepProvider);
  }

  Future<void> _copy(String text) async {
    final messenger = ScaffoldMessenger.of(context);
    final copied = AppLocalizations.of(context).copied;
    await Clipboard.setData(ClipboardData(text: text));
    messenger.showSnackBar(SnackBar(content: Text(copied)));
  }

  Widget _passwordField(AppLocalizations l) => TextField(
    controller: _password,
    obscureText: true,
    decoration: InputDecoration(labelText: l.currentPassword),
  );

  Widget _codeField(String label) => TextField(
    controller: _code,
    autocorrect: false,
    decoration: InputDecoration(labelText: label),
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final codes = _backupCodes;
    final secret = _secret;

    return SimplePage(
      title: l.twoStep,
      children: [
        if (codes != null) ...[
          Text(l.twoStepBackupExplain),
          const Gap(),
          SelectableText(codes.join('\n')),
          const Gap(),
          OutlinedButton(
            onPressed: () => _copy(codes.join('\n')),
            child: Text(l.copyCodes),
          ),
          const Gap(8),
          FilledButton(
            onPressed: () {
              setState(() {
                _backupCodes = null;
                _secret = null;
              });
              ref.invalidate(twoStepProvider);
            },
            child: Text(l.twoStepSaved),
          ),
        ] else if (secret != null) ...[
          Text(l.twoStepAddKey),
          const Gap(),
          SelectableText(secret),
          const Gap(),
          OutlinedButton(
            onPressed: () => _copy(secret),
            child: Text(l.copyKey),
          ),
          const Gap(),
          _codeField(l.authenticatorCode),
          const Gap(),
          FilledButton(onPressed: _enable, child: Text(l.turnOn)),
        ] else
          ...signedInContent(
            context,
            ref.watch(twoStepProvider),
            (status) => [
              Text(l.twoStepExplain),
              const Gap(),
              if (status.enabled) ...[
                Heading(l.twoStepOn),
                Text(l.backupCodesLeft(status.backupCodesLeft)),
                const Gap(),
                _passwordField(l),
                const Gap(),
                _codeField(l.codeOrBackup),
                const Gap(),
                OutlinedButton(onPressed: _disable, child: Text(l.turnOff)),
              ] else ...[
                _passwordField(l),
                const Gap(),
                FilledButton(onPressed: _setUp, child: Text(l.setUp)),
              ],
            ],
          ),
      ],
    );
  }
}
