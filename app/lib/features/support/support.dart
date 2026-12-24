import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/signed_in.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';

final supportProvider = FutureProvider.autoDispose((ref) async {
  ref.watch(sessionProvider);
  final api = ref.read(apiProvider);
  final mine = await api.mySupport();
  final desk = (await api.me())['role'] == 'support';
  return (mine: mine, open: desk ? await api.openSupport() : null);
}, retry: (_, _) => null);

/// Questions and problem reports, answered inside the app (PROF-01).
class SupportScreen extends ConsumerStatefulWidget {
  const SupportScreen({super.key});

  @override
  ConsumerState<SupportScreen> createState() => _SupportState();
}

class _SupportState extends ConsumerState<SupportScreen> {
  final _message = TextEditingController();
  String _topic = 'problem';

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _message.text.trim();
    if (text.length < 5) return;
    final done = await attempt(
      context,
      () => ref.read(apiProvider).askSupport(_topic, text),
    );
    if (!done || !mounted) return;
    _message.clear();
    ref.invalidate(supportProvider);
  }

  Future<void> _reply(String id) async {
    final l = AppLocalizations.of(context);
    var reply = '';
    final send = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: TextField(
          onChanged: (v) => reply = v,
          maxLength: 1000,
          maxLines: 5,
          decoration: InputDecoration(labelText: l.replyField),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.sendReply),
          ),
        ],
      ),
    );
    if (send != true || reply.trim().isEmpty || !mounted) return;
    await attempt(
      context,
      () => ref.read(apiProvider).replySupport(id, reply.trim()),
    );
    ref.invalidate(supportProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final topics = {
      'account': l.topicAccount,
      'privacy': l.topicPrivacy,
      'safety': l.topicSafety,
      'problem': l.topicProblem,
      'other': l.topicOther,
    };
    return SimplePage(
      title: l.support,
      children: [
        Text(l.supportExplain),
        ...signedInContent(
          context,
          ref.watch(supportProvider),
          (data) => [
            const Gap(),
            Wrap(
              spacing: 8,
              children: [
                for (final t in topics.entries)
                  ChoiceChip(
                    label: Text(t.value),
                    selected: _topic == t.key,
                    onSelected: (_) => setState(() => _topic = t.key),
                  ),
              ],
            ),
            const Gap(),
            TextField(
              controller: _message,
              maxLength: 1000,
              minLines: 3,
              maxLines: 8,
              decoration: InputDecoration(labelText: l.supportMessage),
            ),
            FilledButton(onPressed: _send, child: Text(l.sendRequest)),
            const Gap(),
            for (final r in data.mine)
              Card(
                child: ListTile(
                  title: Text(r['message'] as String),
                  subtitle: Text(r['reply'] as String? ?? l.waitingReply),
                ),
              ),
            if (data.open case final open?) ...[
              Heading(l.supportDesk),
              if (open.isEmpty) Text(l.nothingHere),
              for (final r in open)
                Card(
                  child: ListTile(
                    title: Text(r['message'] as String),
                    subtitle: Text(topics[r['topic']] ?? ''),
                    trailing: const Icon(Icons.reply),
                    onTap: () => _reply(r['id'] as String),
                  ),
                ),
            ],
          ],
        ),
      ],
    );
  }
}
