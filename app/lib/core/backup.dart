import 'api.dart';
import 'storage.dart';

/// Merges what is on this phone with the account, keeping everything from both.
Future<void> mergeProgress(
  Api api,
  LocalStore store,
  List<String> guides,
) async {
  final cases = {
    for (final c in await api.recoveryCases())
      c['guideId'] as String: {
        for (final step in c['doneSteps'] as List) '$step',
      },
  };
  for (final guide in guides) {
    final local = store.doneSteps(guide);
    final remote = cases[guide] ?? const <String>{};
    final missing = local.difference(remote);
    if (missing.isNotEmpty) {
      final id = await api.openRecoveryCase(guide);
      for (final step in missing) {
        await api.setRecoveryStep(id, int.parse(step), true);
      }
    }
    if (remote.difference(local).isNotEmpty) {
      await store.setDoneSteps(guide, {...local, ...remote});
    }
  }

  final remote = {
    for (final p in await api.lessonProgress()) p['lessonId'] as String,
  };
  for (final id in store.doneLessons.difference(remote)) {
    await api.saveLessonProgress(id);
  }
  for (final id in remote) {
    await store.completeLesson(id);
  }
}

/// Sends one change. The phone keeps it either way, and the next merge
/// sends anything that was missed while offline.
Future<void> backUpStep(
  Api api,
  LocalStore store,
  String guide,
  int step,
  bool done,
) async {
  if (!store.backup) return;
  try {
    await api.setRecoveryStep(await api.openRecoveryCase(guide), step, done);
  } on Exception {
    // Nothing to do: the local copy is the one the screen shows.
  }
}

Future<void> backUpLesson(Api api, LocalStore store, String id) async {
  if (!store.backup) return;
  try {
    await api.saveLessonProgress(id);
  } on Exception {
    // As above.
  }
}
