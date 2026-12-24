import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api.dart';
import '../../core/providers.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import 'common.dart';

/// Shows who is inviting before anything is accepted (CIR-02).
class JoinScreen extends ConsumerStatefulWidget {
  const JoinScreen({super.key});

  @override
  ConsumerState<JoinScreen> createState() => _JoinState();
}

class _JoinState extends ConsumerState<JoinScreen> {
  final _code = TextEditingController();
  final _name = TextEditingController();
  Map<String, dynamic>? _invitation;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _code.dispose();
    _name.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function(Api, String) action) async {
    final l = AppLocalizations.of(context);
    final code = _code.text.trim();
    if (code.isEmpty || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action(ref.read(apiProvider), code);
    } on OfflineException {
      if (mounted) setState(() => _error = l.errorOffline);
    } catch (_) {
      if (mounted) setState(() => _error = l.codeInvalid);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final invitation = _invitation;
    return Scaffold(
      appBar: AppBar(title: Text(l.joinCircle)),
      body: PageBody(
        children: [
          TextField(
            controller: _code,
            enabled: invitation == null,
            decoration: InputDecoration(labelText: l.invitationCode),
          ),
          const Gap(),
          if (_error != null) ...[Text(_error!), const Gap()],
          if (invitation == null)
            FilledButton(
              onPressed: () => _run((api, code) async {
                final found = await api.invitation(code);
                if (mounted) setState(() => _invitation = found);
              }),
              child: Text(l.checkCode),
            )
          else ...[
            Text(
              l.invitedBy(
                invitation['invitedBy']['name'] as String,
                invitation['invitedBy']['email'] as String,
                invitation['circleName'] as String,
              ),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const Gap(),
            Text(l.joinExplain),
            const Gap(),
            TextField(
              controller: _name,
              maxLength: 40,
              decoration: InputDecoration(labelText: l.yourName),
            ),
            FilledButton(
              onPressed: () {
                final name = _name.text.trim();
                if (name.isEmpty) return;
                _run((api, code) async {
                  await api.accept(code, name);
                  if (context.mounted) context.pop();
                });
              },
              child: Text(l.accept),
            ),
            const Gap(8),
            OutlinedButton(
              onPressed: () async {
                if (!await confirm(context, l.decline, l.decline)) return;
                await _run((api, code) async {
                  await api.decline(code);
                  if (context.mounted) context.pop();
                });
              },
              child: Text(l.decline),
            ),
          ],
        ],
      ),
    );
  }
}
