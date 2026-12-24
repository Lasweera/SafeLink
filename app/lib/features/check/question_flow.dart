import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/content.dart';
import '../../core/providers.dart';
import '../../core/storage.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';

/// One question per screen, with progress and back (FR-SAP-02).
class QuestionFlowScreen extends ConsumerStatefulWidget {
  const QuestionFlowScreen({super.key, required this.action});

  final String action;

  @override
  ConsumerState<QuestionFlowScreen> createState() => _QuestionFlowState();
}

class _QuestionFlowState extends ConsumerState<QuestionFlowScreen> {
  final _answers = <String, String>{};
  int _index = 0;
  bool _finishing = false;

  Future<void> _choose(Protocol protocol, Question q, Option option) async {
    if (_finishing) return;
    _answers[q.id] = option.id;
    if (_index + 1 < protocol.questions.length) {
      setState(() => _index++);
      return;
    }
    _finishing = true;
    // Saved before anything is sent, so losing the connection loses nothing.
    await ref
        .read(draftsProvider.notifier)
        .save(
          Draft(
            action: widget.action,
            answers: Map.of(_answers),
            savedAt: DateTime.now(),
          ),
        );
    if (mounted) context.pushReplacement('/draft/${widget.action}?send=1');
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final protocol = ref
        .watch(protocolsProvider)
        .value
        ?.where((p) => p.action == widget.action)
        .firstOrNull;
    if (protocol == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    final question = protocol.questions[_index];
    final theme = Theme.of(context).textTheme;
    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _index--);
      },
      child: Scaffold(
        appBar: AppBar(title: Text(protocol.title)),
        body: PageBody(
          children: [
            Text(l.questionProgress(_index + 1, protocol.questions.length)),
            const Gap(8),
            LinearProgressIndicator(
              value: (_index + 1) / protocol.questions.length,
            ),
            const Gap(24),
            Text(question.text, style: theme.headlineSmall),
            const Gap(24),
            for (final option in question.options) ...[
              OutlinedButton(
                onPressed: () => _choose(protocol, question, option),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Text(option.label, textAlign: TextAlign.center),
                ),
              ),
              const Gap(12),
            ],
            if (_index > 0)
              TextButton(
                onPressed: () => setState(() => _index--),
                child: Text(l.back),
              ),
          ],
        ),
      ),
    );
  }
}
