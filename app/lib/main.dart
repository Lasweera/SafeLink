import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/api.dart';
import 'core/crash.dart';
import 'core/providers.dart';
import 'core/storage.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = LocalStore(await SharedPreferences.getInstance());
  installCrashReporting(store, () => Api(const SecureTokenStore()));
  runApp(
    ProviderScope(
      overrides: [storeProvider.overrideWithValue(store)],
      child: const SafeLinkApp(),
    ),
  );
}
