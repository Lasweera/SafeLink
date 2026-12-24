import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/providers.dart';
import '../../core/signed_in.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';

final reportsProvider = FutureProvider.autoDispose((ref) {
  ref.watch(sessionProvider);
  return ref.read(apiProvider).myReports();
}, retry: (_, _) => null);

/// A separate, explicit submission, never made from private checks (spec 9.5).
class ReportScreen extends ConsumerStatefulWidget {
  const ReportScreen({super.key});

  @override
  ConsumerState<ReportScreen> createState() => _ReportState();
}

class _ReportState extends ConsumerState<ReportScreen> {
  final _url = TextEditingController();
  final _note = TextEditingController();
  String _category = 'other';
  bool _consent = false;
  bool _busy = false;

  @override
  void dispose() {
    _url.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || _url.text.trim().length < 3) return;
    setState(() => _busy = true);
    final ok = await attempt(
      context,
      () => ref
          .read(apiProvider)
          .report(_url.text.trim(), _category, _note.text.trim()),
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (ok) {
        _url.clear();
        _note.clear();
        _consent = false;
      }
    });
    ref.invalidate(reportsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final categories = {
      'bank_impersonation': l.catBank,
      'delivery': l.catDelivery,
      'job': l.catJob,
      'investment': l.catInvestment,
      'shopping': l.catShopping,
      'other': l.catOther,
      'appeal': l.catAppeal,
    };
    final statuses = {
      'pending': l.statusPending,
      'approved': l.statusApproved,
      'rejected': l.statusRejected,
    };
    return SimplePage(
      title: l.reportThreat,
      children: [
        Text(l.reportExplain),
        ...signedInContent(
          context,
          ref.watch(reportsProvider),
          (mine) => [
            const Gap(),
            TextField(
              controller: _url,
              keyboardType: TextInputType.url,
              decoration: InputDecoration(labelText: l.linkField),
            ),
            Heading(l.categoryLabel),
            Wrap(
              spacing: 8,
              children: [
                for (final c in categories.entries)
                  ChoiceChip(
                    label: Text(c.value),
                    selected: _category == c.key,
                    onSelected: (_) => setState(() => _category = c.key),
                  ),
              ],
            ),
            const Gap(),
            TextField(
              controller: _note,
              maxLength: 500,
              decoration: InputDecoration(labelText: l.noteField),
            ),
            CheckboxListTile(
              title: Text(l.reportConsent),
              value: _consent,
              onChanged: (v) => setState(() => _consent = v!),
            ),
            FilledButton(
              onPressed: _consent && !_busy ? _submit : null,
              child: Text(l.submit),
            ),
            Heading(l.myReports),
            if (mine.isEmpty) Text(l.nothingHere),
            for (final r in mine)
              ListTile(
                title: Text(r['hostname'] as String),
                subtitle: Text(statuses[r['status']] ?? ''),
              ),
          ],
        ),
      ],
    );
  }
}
