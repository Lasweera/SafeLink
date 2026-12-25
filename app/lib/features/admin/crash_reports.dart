import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/signed_in.dart';
import '../../l10n/app_localizations.dart';

final crashReportsProvider = FutureProvider.autoDispose((ref) {
  ref.watch(sessionProvider);
  return ref.read(apiProvider).crashReports();
}, retry: (_, _) => null);

/// For administrators; the server refuses everyone else.
class CrashReportsScreen extends ConsumerWidget {
  const CrashReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return SimplePage(
      title: l.crashReports,
      children: signedInContent(
        context,
        ref.watch(crashReportsProvider),
        (reports) => [
          if (reports.isEmpty) Text(l.noCrashReports),
          for (final report in reports)
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(report['error'] as String),
              subtitle: Text(
                '${report['platform']} · ${report['appVersion']} · '
                '${(report['createdAt'] as String).split('T').first}',
              ),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [SelectableText(report['stack'] as String)],
            ),
        ],
      ),
    );
  }
}
