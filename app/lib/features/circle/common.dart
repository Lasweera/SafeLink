import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// Identifies one confirmed action, so retrying it cannot repeat it.
String newRequestKey() {
  final random = Random.secure();
  return List.generate(
    16,
    (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
}

/// Consequential actions are confirmed first (spec 7.5).
Future<bool> confirm(
  BuildContext context,
  String question,
  String action,
) async {
  final l = AppLocalizations.of(context);
  final answer = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      content: Text(question),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(l.cancel),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(action),
        ),
      ],
    ),
  );
  return answer == true;
}

/// The shared snapshot, shown the same way in the preview and to the reader.
class SharedContent extends StatelessWidget {
  const SharedContent({super.key, required this.content});

  final Map<String, dynamic> content;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(content['action'] as String, style: theme.titleLarge),
            Text(content['label'] as String, style: theme.titleMedium),
            for (final reason in content['reasons'] as List)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text('•  $reason'),
              ),
            // Plain text, so a link here cannot be opened by mistake.
            if (content['excerpt'] case final String excerpt)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text('"$excerpt"'),
              ),
            for (final a in content['answers'] as List)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(a['question'] as String, style: theme.bodySmall),
                    Text(a['answer'] as String),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

String personLabel(Object? person) {
  final p = person as Map<String, dynamic>;
  return '${p['name']} (${p['email']})';
}
