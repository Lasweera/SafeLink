import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:local_auth/local_auth.dart';

import '../l10n/app_localizations.dart';
import 'providers.dart';

abstract interface class Authenticator {
  Future<bool> authenticate(String reason);
}

/// Fingerprint, face or the device's screen lock.
class DeviceAuthenticator implements Authenticator {
  @override
  Future<bool> authenticate(String reason) async {
    try {
      return await LocalAuthentication().authenticate(localizedReason: reason);
    } catch (_) {
      return false;
    }
  }
}

final authenticatorProvider = Provider<Authenticator>(
  (ref) => DeviceAuthenticator(),
);

/// Covers the app until the device owner unlocks it. A local convenience,
/// not a replacement for server authentication (spec 9.2).
class LockGate extends ConsumerStatefulWidget {
  const LockGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<LockGate> createState() => _LockGateState();
}

class _LockGateState extends ConsumerState<LockGate>
    with WidgetsBindingObserver {
  /// Short trips, such as choosing a screenshot, do not lock the app.
  static const _grace = Duration(minutes: 1);

  late bool _locked = ref.read(storeProvider).appLock;
  DateTime? _leftAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _leftAt = DateTime.now();
    } else if (state == AppLifecycleState.resumed) {
      final left = _leftAt;
      _leftAt = null;
      if (left != null &&
          ref.read(storeProvider).appLock &&
          DateTime.now().difference(left) > _grace) {
        setState(() => _locked = true);
      }
    }
  }

  Future<void> _unlock() async {
    final reason = AppLocalizations.of(context).unlock;
    if (await ref.read(authenticatorProvider).authenticate(reason) && mounted) {
      setState(() => _locked = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Stack(
      children: [
        // Kept alive underneath so nothing typed is lost.
        ExcludeSemantics(excluding: _locked, child: widget.child),
        if (_locked)
          Positioned.fill(
            child: Material(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.lock_outline, size: 48),
                    const SizedBox(height: 16),
                    Text(l.locked),
                    const SizedBox(height: 16),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        minimumSize: const Size(200, 52),
                      ),
                      onPressed: _unlock,
                      child: Text(l.unlock),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
