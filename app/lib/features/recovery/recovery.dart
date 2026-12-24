import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/backup.dart';
import '../../core/providers.dart';
import '../../core/signed_in.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../verify/verify.dart';

/// Works offline and without an account (FR-OFF-01).
class RecoveryScreen extends ConsumerWidget {
  const RecoveryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.whatHappened)),
      body: PageBody(
        children: [
          Text(l.recoveryNote),
          const Gap(),
          for (final g in ref.watch(guidesProvider).value ?? const [])
            Card(
              child: ListTile(
                minTileHeight: 64,
                title: Text(g.title),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/recovery/${g.id}'),
              ),
            ),
        ],
      ),
    );
  }
}

class ChecklistScreen extends ConsumerStatefulWidget {
  const ChecklistScreen({super.key, required this.guideId});

  final String guideId;

  @override
  ConsumerState<ChecklistScreen> createState() => _ChecklistState();
}

class _ChecklistState extends ConsumerState<ChecklistScreen> {
  late final Set<String> _done = ref
      .read(storeProvider)
      .doneSteps(widget.guideId);

  @override
  Widget build(BuildContext context) {
    final guide = ref
        .watch(guidesProvider)
        .value
        ?.where((g) => g.id == widget.guideId)
        .firstOrNull;
    return Scaffold(
      appBar: AppBar(),
      body: PageBody(
        children: [
          if (guide != null) ...[
            Text(guide.title, style: Theme.of(context).textTheme.headlineSmall),
            const Gap(),
            for (final (i, step) in guide.steps.indexed)
              CheckboxListTile(
                controlAffinity: ListTileControlAffinity.leading,
                value: _done.contains('$i'),
                title: Text(step),
                onChanged: (checked) {
                  setState(
                    () => checked! ? _done.add('$i') : _done.remove('$i'),
                  );
                  final store = ref.read(storeProvider);
                  store.setDoneSteps(widget.guideId, _done);
                  backUpStep(
                    ref.read(apiProvider),
                    store,
                    widget.guideId,
                    i,
                    checked!,
                  );
                },
              ),
            const Gap(),
            Text(AppLocalizations.of(context).recoveryNote),
            const Gap(),
            Text(AppLocalizations.of(context).evidenceKeep),
            Heading(AppLocalizations.of(context).officialSites),
            for (final site in officialSites.entries)
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(site.key),
                subtitle: SelectableText(site.value),
              ),
            Text(
              AppLocalizations.of(context).notVerifiedYet,
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const Gap(),
            OutlinedButton.icon(
              onPressed: () async {
                if (!await ref.read(apiProvider).signedIn) {
                  if (!context.mounted) return;
                  await context.push('/sign-in');
                  if (!await ref.read(apiProvider).signedIn) return;
                }
                if (context.mounted) {
                  context.push('/share/${widget.guideId}?type=recovery');
                }
              },
              icon: const Icon(Icons.group_outlined),
              label: Text(AppLocalizations.of(context).askSomeone),
            ),
          ],
        ],
      ),
    );
  }
}
