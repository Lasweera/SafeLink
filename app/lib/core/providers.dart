import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'api.dart';
import 'content.dart';
import 'screenshot.dart';
import 'storage.dart';

/// Overridden in main() once preferences are loaded.
final storeProvider = Provider<LocalStore>((ref) => throw UnimplementedError());

/// Small secrets kept in the Keychain or Keystore.
final secretsProvider = Provider<TokenStore>((ref) => const SecureTokenStore());

final screenshotReaderProvider = Provider((ref) => const ScreenshotReader());

final apiProvider = Provider<Api>((ref) => Api(const SecureTokenStore()));

class LanguageNotifier extends Notifier<String> {
  @override
  String build() => ref.read(storeProvider).language ?? 'en';

  Future<void> set(String value) async {
    await ref.read(storeProvider).setLanguage(value);
    state = value;
  }
}

final languageProvider = NotifierProvider<LanguageNotifier, String>(
  LanguageNotifier.new,
);

typedef Display = ({int textSize, bool highContrast});

class DisplayNotifier extends Notifier<Display> {
  @override
  Display build() {
    final store = ref.read(storeProvider);
    return (textSize: store.textSize, highContrast: store.highContrast);
  }

  Future<void> set({int? textSize, bool? highContrast}) async {
    final store = ref.read(storeProvider);
    if (textSize != null) await store.setTextSize(textSize);
    if (highContrast != null) await store.setHighContrast(highContrast);
    state = build();
  }
}

final displayProvider = NotifierProvider<DisplayNotifier, Display>(
  DisplayNotifier.new,
);

class DraftsNotifier extends Notifier<List<Draft>> {
  @override
  List<Draft> build() => ref.read(storeProvider).drafts;

  Future<void> save(Draft draft) async {
    await ref.read(storeProvider).saveDraft(draft);
    state = ref.read(storeProvider).drafts;
  }

  Future<void> remove(String action) async {
    await ref.read(storeProvider).removeDraft(action);
    state = ref.read(storeProvider).drafts;
  }
}

final draftsProvider = NotifierProvider<DraftsNotifier, List<Draft>>(
  DraftsNotifier.new,
);

/// Text shared into the app from elsewhere, waiting for the user to review it.
class SharedTextNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void set(String? value) => state = value;
}

final sharedTextProvider = NotifierProvider<SharedTextNotifier, String?>(
  SharedTextNotifier.new,
);

/// Changes on sign-in and sign-out, so nothing cached for one account is
/// shown to another.
class SessionNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void changed() => state++;
}

final sessionProvider = NotifierProvider<SessionNotifier, int>(
  SessionNotifier.new,
);

final protocolsProvider = FutureProvider<List<Protocol>>(
  (ref) => loadProtocols(rootBundle, ref.watch(languageProvider)),
);

final guidesProvider = FutureProvider<List<Guide>>(
  (ref) => loadGuides(rootBundle, ref.watch(languageProvider)),
);
