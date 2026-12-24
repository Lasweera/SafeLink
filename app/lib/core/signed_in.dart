import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/app_localizations.dart';
import 'api.dart';
import 'widgets.dart';

/// Shows loaded data, or explains why there is none.
List<Widget> signedInContent<T>(
  BuildContext context,
  AsyncValue<T> value,
  List<Widget> Function(T) build,
) {
  final l = AppLocalizations.of(context);
  return value.when(
    loading: () => const [Center(child: CircularProgressIndicator())],
    error: (e, _) => e is SignedOutException
        ? [
            FilledButton(
              onPressed: () => context.push('/sign-in'),
              child: Text(l.signIn),
            ),
          ]
        : [Text(e is OfflineException ? l.errorOffline : l.errorFields)],
    data: build,
  );
}

/// Runs a change and reports failure without leaving the screen.
Future<bool> attempt(
  BuildContext context,
  Future<void> Function() action,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final l = AppLocalizations.of(context);
  try {
    await action();
    return true;
  } catch (e) {
    messenger.showSnackBar(
      SnackBar(
        content: Text(e is OfflineException ? l.errorOffline : l.errorFields),
      ),
    );
    return false;
  }
}

class Heading extends StatelessWidget {
  const Heading(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 8),
    child: Semantics(
      header: true,
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    ),
  );
}

/// A scrolling screen with a title.
class SimplePage extends StatelessWidget {
  const SimplePage({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(title)),
    body: PageBody(children: children),
  );
}
