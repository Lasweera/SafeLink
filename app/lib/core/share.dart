import 'package:flutter/services.dart';

/// Android's share sheet (see MainActivity). Other platforms have no handler.
const _channel = MethodChannel('safelink/share');

Future<void> listenForSharedText(void Function(String) onText) async {
  Future<void> take() async {
    try {
      final text = await _channel.invokeMethod<String>('takeSharedText');
      if (text != null && text.trim().isNotEmpty) onText(text.trim());
    } on MissingPluginException {
      // Sharing is not supported on this platform.
    }
  }

  _channel.setMethodCallHandler((call) async {
    if (call.method == 'shared') await take();
  });
  await take();
}
