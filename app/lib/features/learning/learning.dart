import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/backup.dart';
import '../../core/providers.dart';
import '../../core/signed_in.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';

/// Bundled, so lessons work offline and signed out.
final lessonsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  final language = ref.watch(languageProvider);
  final data =
      jsonDecode(await rootBundle.loadString('assets/lessons.json')) as List;
  return [
    for (final lesson in data)
      {
        'id': lesson['id'],
        'answer': lesson['answer'],
        for (final key in ['title', 'scenario', 'explanation', 'question'])
          key: lesson[key][language],
        'options': [for (final o in lesson['options'] as List) o[language]],
      },
  ];
});

class LearnScreen extends ConsumerStatefulWidget {
  const LearnScreen({super.key});

  @override
  ConsumerState<LearnScreen> createState() => _LearnState();
}

class _LearnState extends ConsumerState<LearnScreen> {
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final done = ref.read(storeProvider).doneLessons;
    return SimplePage(
      title: l.tabLearn,
      children: [
        for (final lesson in ref.watch(lessonsProvider).value ?? const [])
          Card(
            child: ListTile(
              minTileHeight: 64,
              title: Text(lesson['title'] as String),
              subtitle: done.contains(lesson['id']) ? Text(l.lessonDone) : null,
              trailing: Icon(
                done.contains(lesson['id'])
                    ? Icons.check_circle_outline
                    : Icons.chevron_right,
              ),
              onTap: () async {
                await context.push('/lesson/${lesson['id']}');
                if (mounted) setState(() {});
              },
            ),
          ),
      ],
    );
  }
}

class LessonScreen extends ConsumerStatefulWidget {
  const LessonScreen({super.key, required this.id});

  final String id;

  @override
  ConsumerState<LessonScreen> createState() => _LessonState();
}

class _LessonState extends ConsumerState<LessonScreen> {
  int? _chosen;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context).textTheme;
    final lesson = ref
        .watch(lessonsProvider)
        .value
        ?.where((x) => x['id'] == widget.id)
        .firstOrNull;
    return Scaffold(
      appBar: AppBar(),
      body: PageBody(
        children: [
          if (lesson != null) ...[
            Text(lesson['title'] as String, style: theme.headlineSmall),
            const Gap(),
            Text(lesson['scenario'] as String, style: theme.titleMedium),
            const Gap(),
            Text(lesson['explanation'] as String),
            Heading(l.quizTitle),
            Text(lesson['question'] as String),
            const Gap(8),
            RadioGroup<int>(
              groupValue: _chosen,
              onChanged: (v) {
                setState(() => _chosen = v);
                if (v == lesson['answer']) {
                  final store = ref.read(storeProvider);
                  store.completeLesson(widget.id);
                  backUpLesson(ref.read(apiProvider), store, widget.id);
                }
              },
              child: Column(
                children: [
                  for (final (i, option) in (lesson['options'] as List).indexed)
                    RadioListTile<int>(value: i, title: Text(option as String)),
                ],
              ),
            ),
            if (_chosen != null)
              Semantics(
                liveRegion: true,
                child: Text(
                  _chosen == lesson['answer'] ? l.quizRight : l.quizWrong,
                  style: theme.titleMedium,
                ),
              ),
          ],
        ],
      ),
    );
  }
}
