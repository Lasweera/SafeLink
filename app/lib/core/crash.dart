import 'package:flutter/foundation.dart';

import 'api.dart';
import 'storage.dart';

const appVersion = '1.0.0';

/// The error's type and code locations. Never its message, which could quote
/// something the person typed.
Map<String, Object> crashReport(Object error, StackTrace? stack) => {
  'error': error.runtimeType.toString().replaceAll(RegExp(r'[^\w<>]'), ''),
  'frames': (stack?.toString() ?? '')
      .split('\n')
      .where((line) => line.startsWith('#'))
      .take(30)
      .toList(),
  'appVersion': appVersion,
  'platform': switch (defaultTargetPlatform) {
    TargetPlatform.android => 'android',
    TargetPlatform.iOS => 'ios',
    _ => 'other',
  },
};

/// Sends unexpected errors, only while the person has this switched on.
void installCrashReporting(LocalStore store, Api Function() api) {
  var left = 3;
  Future<void> send(Object error, StackTrace? stack) async {
    if (!store.crashReports || left == 0) return;
    left--;
    try {
      await api().reportCrash(crashReport(error, stack));
    } catch (_) {
      // Reporting a problem must never cause another.
    }
  }

  final show = FlutterError.onError;
  FlutterError.onError = (details) {
    show?.call(details);
    send(details.exception, details.stack);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    send(error, stack);
    return false;
  };
}
