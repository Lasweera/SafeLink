import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/signed_in.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../check/result.dart';

/// Keeps confirmed indicators, warning signs and unknowns apart (THR-03).
class FindingsView extends ConsumerStatefulWidget {
  const FindingsView({super.key, required this.result, this.checkId});

  final Map<String, dynamic> result;
  final String? checkId;

  @override
  ConsumerState<FindingsView> createState() => _FindingsState();
}

class _FindingsState extends ConsumerState<FindingsView> {
  bool _thanked = false;

  Future<void> _addToCheck(String checkId) async {
    final done = await attempt(
      context,
      () => ref
          .read(apiProvider)
          .addEvidence(
            checkId,
            widget.result['id'] as String,
            ref.read(languageProvider),
          ),
    );
    if (!done || !mounted) return;
    // Leaves no older copy of the result to go back to.
    context.go('/home');
    context.push('/result/$checkId');
  }

  Future<void> _feedback(bool right) async {
    try {
      await ref
          .read(apiProvider)
          .sendFeedback(widget.result['id'] as String, right: right);
      if (mounted) setState(() => _thanked = true);
    } catch (_) {
      // Optional feedback: a failure leaves the buttons to try again.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context).textTheme;
    final result = widget.result;
    final (background, foreground, icon) = bandStyle(result['band'] as String);
    final suggested = result['suggestedAction'] as String?;
    final confirmed = [
      for (final c in result['confirmed'] as List)
        '${c['reason']}\n${c['hostname']} — ${l.listedBy(c['source'] as String, c['verifiedAt'] as String)}',
    ];

    List<Widget> section(String title, List<String> items) => [
      if (items.isNotEmpty) ...[
        const Gap(24),
        Text(title, style: theme.titleMedium),
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text('•  $item'),
          ),
      ],
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card(
          color: background,
          child: ListTile(
            leading: Icon(icon, color: foreground, size: 32),
            title: Text(
              result['label'] as String,
              style: theme.titleLarge?.copyWith(color: foreground),
            ),
          ),
        ),
        const Gap(),
        Text(result['advice'] as String, style: theme.headlineSmall),
        ...section(l.confirmedTitle, confirmed),
        ...section(
          l.suspiciousTitle,
          List<String>.from(result['suspicious'] as List),
        ),
        ...section(
          l.unknownTitle,
          List<String>.from(result['unknowns'] as List),
        ),
        const Gap(24),
        if (widget.checkId case final checkId?) ...[
          FilledButton(
            onPressed: () => _addToCheck(checkId),
            child: Text(l.addToCheck),
          ),
          const Gap(8),
        ] else if (suggested != null) ...[
          FilledButton(
            onPressed: () => context.push('/check/$suggested'),
            child: Text(l.startCheck),
          ),
          const Gap(8),
        ],
        OutlinedButton.icon(
          onPressed: () => context.push('/share/${result['id']}?type=analysis'),
          icon: const Icon(Icons.group_outlined),
          label: Text(l.askSomeone),
        ),
        const Gap(8),
        TextButton(
          onPressed: () => context.push('/report'),
          child: Text(l.reportThreat),
        ),
        const Gap(8),
        OutlinedButton(
          onPressed: () => context.go('/home'),
          child: Text(l.done),
        ),
        const Gap(24),
        if (_thanked)
          Text(l.thanks)
        else ...[
          Text(l.wasThisHelpful),
          Wrap(
            children: [
              TextButton(
                onPressed: () => _feedback(true),
                child: Text(l.feedbackYes),
              ),
              TextButton(
                onPressed: () => _feedback(false),
                child: Text(l.feedbackNo),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
