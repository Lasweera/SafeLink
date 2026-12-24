import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';

/// Colour is always paired with an icon and the label text (spec 7.5).
(Color, Color, IconData) bandStyle(String band) => switch (band) {
  'critical' || 'high' => (Tokens.red, Colors.white, Icons.dangerous_outlined),
  'suspicious' => (Tokens.amber, Tokens.text, Icons.warning_amber),
  'unable_to_assess' => (Tokens.amber, Tokens.text, Icons.help_outline),
  _ => (Tokens.lilac, Tokens.text, Icons.info_outline),
};

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key, required this.result});

  final Map<String, dynamic> result;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context).textTheme;
    final (background, foreground, icon) = bandStyle(result['band'] as String);
    List<String> list(String key) => List<String>.from(result[key] as List);

    Widget section(String title, List<String> items) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Gap(24),
        Text(title, style: theme.titleMedium),
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text('•  $item'),
          ),
      ],
    );

    return Scaffold(
      appBar: AppBar(),
      body: PageBody(
        children: [
          Card(
            color: background,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(icon, color: foreground, size: 32),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      result['label'] as String,
                      style: theme.titleLarge?.copyWith(color: foreground),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Gap(),
          Text(l.resultNow, style: theme.titleMedium),
          const Gap(8),
          Text(result['immediateAction'] as String, style: theme.headlineSmall),
          if (list('reasons').isNotEmpty) section(l.resultWhy, list('reasons')),
          section(l.resultDoNot, list('doNot')),
          section(l.resultVerify, [result['verification'] as String]),
          section(l.resultLimits, list('limitations')),
          const Gap(24),
          if (result['assessmentId'] case final String id) ...[
            OutlinedButton.icon(
              onPressed: () => context.push('/analyse?check=$id'),
              icon: const Icon(Icons.add_comment_outlined),
              label: Text(l.addMessage),
            ),
            const Gap(8),
            OutlinedButton.icon(
              onPressed: () => context.push('/share/$id'),
              icon: const Icon(Icons.group_outlined),
              label: Text(l.askSomeone),
            ),
            const Gap(8),
          ],
          FilledButton(
            onPressed: () => context.go('/home'),
            child: Text(l.done),
          ),
        ],
      ),
    );
  }
}
