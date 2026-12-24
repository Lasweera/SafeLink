import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api.dart';
import 'storage.dart';

/// Push delivery through Firebase. Nothing reaches Google until [enable].
class PushClient {
  bool get supported => Platform.isAndroid;

  Future<FirebaseMessaging> get _messaging async {
    if (Firebase.apps.isEmpty) await Firebase.initializeApp();
    return FirebaseMessaging.instance;
  }

  /// Asks permission and returns the id the server sends to (a Firebase
  /// installation ID), or null if refused or this build has no Firebase settings.
  Future<String?> enable() async {
    try {
      final messaging = await _messaging;
      final asked = await messaging.requestPermission();
      if (asked.authorizationStatus == AuthorizationStatus.denied) return null;
      // Listen first: the id arrives as an event, not as the call's result.
      final id = messaging.onRegistered.first.timeout(
        const Duration(seconds: 20),
      );
      await messaging.register();
      await _attach(messaging);
      return await id;
    } catch (_) {
      return null;
    }
  }

  Future<void> disable() async {
    try {
      await (await _messaging).unregister();
    } catch (_) {
      // The server has already forgotten the phone, or will on its next send.
    }
  }

  void Function()? _open;
  void Function()? _arrived;
  bool _attached = false;

  /// [open] runs when a notification is tapped, [arrived] while the app is
  /// open. Listening starts with the first [enable].
  void handle(void Function() open, void Function() arrived) {
    _open = open;
    _arrived = arrived;
  }

  Future<void> _attach(FirebaseMessaging messaging) async {
    if (_attached) return;
    _attached = true;
    FirebaseMessaging.onMessageOpenedApp.listen((_) => _open?.call());
    FirebaseMessaging.onMessage.listen((_) => _arrived?.call());
    // The tap that started the app.
    if (await messaging.getInitialMessage() != null) _open?.call();
  }
}

final pushProvider = Provider((ref) => PushClient());

/// Tells the server where to reach this phone. False if it could not be set up.
Future<bool> registerPush(
  Api api,
  LocalStore store,
  PushClient push,
  String language,
) async {
  final token = await push.enable();
  if (token == null) return false;
  await api.registerPush(
    token: token,
    language: language,
    quiet: store.quiet ? (store.quietFrom, store.quietTo) : null,
    utcOffset: DateTime.now().timeZoneOffset.inMinutes,
  );
  return true;
}

/// For signing out: the next person on this phone must choose again.
Future<void> forgetPush(LocalStore store, PushClient push) async {
  if (!store.push) return;
  await store.setPush(false);
  await push.disable();
}
