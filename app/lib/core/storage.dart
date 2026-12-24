import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// A check that was answered but not analysed. Holds option ids only.
class Draft {
  Draft({required this.action, required this.answers, required this.savedAt});

  factory Draft.fromJson(Map<String, dynamic> json) => Draft(
    action: json['action'] as String,
    answers: Map<String, String>.from(json['answers'] as Map),
    savedAt: DateTime.parse(json['savedAt'] as String),
  );

  final String action;
  final Map<String, String> answers;
  final DateTime savedAt;

  Map<String, dynamic> toJson() => {
    'action': action,
    'answers': answers,
    'savedAt': savedAt.toIso8601String(),
  };
}

/// Non-secret local data. Tokens never go here.
class LocalStore {
  LocalStore(this._prefs);

  final SharedPreferences _prefs;

  String? get language => _prefs.getString('language');
  Future<void> setLanguage(String value) => _prefs.setString('language', value);

  /// One draft per action: a newer one replaces the older.
  List<Draft> get drafts => [
    for (final raw in _prefs.getStringList('drafts') ?? const <String>[])
      Draft.fromJson(jsonDecode(raw) as Map<String, dynamic>),
  ];

  Future<void> saveDraft(Draft draft) =>
      _writeDrafts([...drafts.where((d) => d.action != draft.action), draft]);

  Future<void> removeDraft(String action) =>
      _writeDrafts(drafts.where((d) => d.action != action).toList());

  Future<void> _writeDrafts(List<Draft> list) => _prefs.setStringList(
    'drafts',
    [for (final d in list) jsonEncode(d.toJson())],
  );

  bool get appLock => _prefs.getBool('appLock') ?? false;
  Future<void> setAppLock(bool value) => _prefs.setBool('appLock', value);

  bool get lockOffered => _prefs.getBool('lockOffered') ?? false;
  Future<void> setLockOffered() => _prefs.setBool('lockOffered', true);

  /// Off unless the owner switches it on, and off again after each sign-in,
  /// so one account never receives another's progress.
  bool get backup => _prefs.getBool('backup') ?? false;
  Future<void> setBackup(bool value) => _prefs.setBool('backup', value);

  Set<String> get doneLessons =>
      (_prefs.getStringList('lessons') ?? const []).toSet();
  Future<void> completeLesson(String id) =>
      _prefs.setStringList('lessons', {...doneLessons, id}.toList());

  /// Removes what belongs to a deleted account. The language stays.
  Future<void> clearPersonal() async {
    for (final key in _prefs.getKeys().toList()) {
      if (key != 'language') await _prefs.remove(key);
    }
  }

  Set<String> doneSteps(String guide) =>
      (_prefs.getStringList('recovery.$guide') ?? const []).toSet();

  Future<void> setDoneSteps(String guide, Set<String> steps) =>
      _prefs.setStringList('recovery.$guide', steps.toList());
}
