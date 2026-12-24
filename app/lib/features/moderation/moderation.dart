import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/signed_in.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../circle/common.dart';

final moderationProvider = FutureProvider.autoDispose((ref) async {
  ref.watch(sessionProvider);
  final api = ref.read(apiProvider);
  return (
    reports: await api.pendingReports(),
    indicators: await api.indicators(),
  );
}, retry: (_, _) => null);

/// Report review for moderators. It shows no private checks (spec 4).
class ModerationScreen extends ConsumerStatefulWidget {
  const ModerationScreen({super.key});

  @override
  ConsumerState<ModerationScreen> createState() => _ModerationState();
}

class _ModerationState extends ConsumerState<ModerationScreen> {
  int _days = 30;
  final _site = TextEditingController();

  @override
  void dispose() {
    _site.dispose();
    super.dispose();
  }

  Future<void> _change(Future<void> Function() action) async {
    await attempt(context, action);
    ref.invalidate(moderationProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final material = MaterialLocalizations.of(context);
    final api = ref.read(apiProvider);
    return SimplePage(
      title: l.moderation,
      children: signedInContent(context, ref.watch(moderationProvider), (data) {
        return [
          Text(l.listFor),
          Wrap(
            spacing: 8,
            children: [
              for (final days in [7, 30, 90])
                ChoiceChip(
                  label: Text(l.days(days)),
                  selected: _days == days,
                  onSelected: (_) => setState(() => _days = days),
                ),
            ],
          ),
          Heading(l.pendingReports),
          if (data.reports.isEmpty) Text(l.nothingHere),
          for (final r in data.reports)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Plain text, so the address cannot be opened by mistake.
                    Text(
                      r['hostname'] as String,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    if (r['category'] == 'appeal') Text(l.appealRequest),
                    if ((r['note'] as String).isNotEmpty)
                      Text(r['note'] as String),
                    const Gap(8),
                    FilledButton(
                      onPressed: () async {
                        if (!await confirm(
                          context,
                          r['category'] == 'appeal'
                              ? l.appealConfirm
                              : l.approveConfirm,
                          l.approve,
                        )) {
                          return;
                        }
                        await _change(
                          () =>
                              api.decideReport(r['id'] as String, true, _days),
                        );
                      },
                      child: Text(l.approve),
                    ),
                    TextButton(
                      onPressed: () => _change(
                        () => api.decideReport(r['id'] as String, false, _days),
                      ),
                      child: Text(l.reject),
                    ),
                  ],
                ),
              ),
            ),
          Heading(l.addSite),
          TextField(
            controller: _site,
            keyboardType: TextInputType.url,
            decoration: InputDecoration(labelText: l.linkField),
          ),
          const Gap(8),
          OutlinedButton(
            onPressed: () async {
              final url = _site.text.trim();
              if (url.length < 3) return;
              if (!await confirm(context, l.addSiteConfirm, l.addSite)) return;
              await _change(() async {
                await api.addIndicator(url, _days);
                _site.clear();
              });
            },
            child: Text(l.addSite),
          ),
          Heading(l.listedSites),
          if (data.indicators.isEmpty) Text(l.nothingHere),
          for (final i in data.indicators)
            ListTile(
              title: Text(i['hostname'] as String),
              subtitle: Text(
                '${i['source']} · ${material.formatMediumDate(DateTime.parse(i['expiresAt'] as String).toLocal())}',
              ),
              trailing: IconButton(
                tooltip: l.remove,
                icon: const Icon(Icons.delete_outline),
                onPressed: () async {
                  if (!await confirm(context, l.removeListing, l.remove)) {
                    return;
                  }
                  await _change(() => api.withdrawIndicator(i['id'] as String));
                },
              ),
            ),
        ];
      }),
    );
  }
}
