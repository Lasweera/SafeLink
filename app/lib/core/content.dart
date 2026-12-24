import 'dart:convert';

import 'package:flutter/services.dart';

class Option {
  const Option(this.id, this.label);
  final String id;
  final String label;
}

class Question {
  const Question(this.id, this.text, this.options);
  final String id;
  final String text;
  final List<Option> options;
}

class Protocol {
  const Protocol(this.action, this.title, this.version, this.questions);
  final String action;
  final String title;
  final String version;
  final List<Question> questions;
}

class Guide {
  const Guide(this.id, this.title, this.steps);
  final String id;
  final String title;
  final List<String> steps;
}

/// Exported from the backend (`npm run export:protocols`).
// loadString decodes large files on another isolate; these are small enough not to.
Future<String> _read(AssetBundle bundle, String key) async =>
    utf8.decode(Uint8List.sublistView(await bundle.load(key)));

Future<List<Protocol>> loadProtocols(
  AssetBundle bundle,
  String language,
) async {
  final all =
      jsonDecode(await _read(bundle, 'assets/protocols.json'))
          as Map<String, dynamic>;
  final data = all[language] as Map<String, dynamic>;
  return [
    for (final p in data['protocols'] as List)
      Protocol(
        p['action'] as String,
        p['title'] as String,
        data['version'] as String,
        [
          for (final q in p['questions'] as List)
            Question(q['id'] as String, q['text'] as String, [
              for (final o in q['options'] as List)
                Option(o['id'] as String, o['label'] as String),
            ]),
        ],
      ),
  ];
}

Future<List<Guide>> loadGuides(AssetBundle bundle, String language) async {
  final data = jsonDecode(await _read(bundle, 'assets/recovery.json')) as List;
  return [
    for (final g in data)
      Guide(g['id'] as String, g['title'][language] as String, [
        for (final s in g['steps'] as List) s[language] as String,
      ]),
  ];
}
