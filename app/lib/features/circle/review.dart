import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api.dart';
import '../../core/providers.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import 'attach.dart';
import 'circle.dart';
import 'common.dart';

/// Fetched each time it is opened and never stored on the phone.
final reviewProvider = FutureProvider.autoDispose
    .family<Map<String, dynamic>, String>((ref, id) {
      ref.watch(sessionProvider);
      return ref.read(apiProvider).review(id, ref.watch(languageProvider));
    }, retry: (_, _) => null);

class ReviewScreen extends ConsumerStatefulWidget {
  const ReviewScreen({super.key, required this.reviewId});

  final String reviewId;

  @override
  ConsumerState<ReviewScreen> createState() => _ReviewState();
}

class _ReviewState extends ConsumerState<ReviewScreen> {
  final _message = TextEditingController();
  String _verdict = 'verify_first';
  String _requestKey = newRequestKey();
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _message.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function(Api) work) async {
    final l = AppLocalizations.of(context);
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await work(ref.read(apiProvider));
      ref.invalidate(reviewProvider(widget.reviewId));
    } on OfflineException {
      if (mounted) setState(() => _error = l.errorOffline);
    } catch (_) {
      if (mounted) setState(() => _error = l.unavailable);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context).textTheme;
    final verdicts = {
      'stop': l.verdictStop,
      'verify_first': l.verdictVerify,
      'comment': l.verdictComment,
    };

    List<Widget> body(Map<String, dynamic> review) {
      final mine = review['mine'] == true;
      return [
        if (!mine) Text(personLabel(review['from'])),
        if (mine) Text(statusText(l, review['status'])),
        if (mine) Text((review['to'] as List).map(personLabel).join(', ')),
        if (review['content'] case final Map<String, dynamic> content)
          SharedContent(content: content),
        if (review['attachmentUrl'] case final String url)
          SharedPicture(path: url),
        const Gap(),
        Text(l.advice, style: theme.titleMedium),
        if ((review['responses'] as List).isEmpty) Text(l.nothingHere),
        for (final r in review['responses'] as List)
          Card(
            child: ListTile(
              title: Text(verdicts[r['verdict']] ?? ''),
              subtitle: Text(
                [
                  if ((r['message'] as String).isNotEmpty) r['message'],
                  personLabel(r['from']),
                ].join('\n'),
              ),
            ),
          ),
        const Gap(),
        if (_error != null) ...[Text(_error!), const Gap()],
        if (!mine) ...[
          Wrap(
            spacing: 8,
            children: [
              for (final e in verdicts.entries)
                ChoiceChip(
                  label: Text(e.value),
                  selected: _verdict == e.key,
                  onSelected: (_) => setState(() => _verdict = e.key),
                ),
            ],
          ),
          const Gap(),
          TextField(
            controller: _message,
            maxLength: 500,
            minLines: 2,
            maxLines: 5,
            decoration: InputDecoration(
              labelText: l.message,
              helperMaxLines: 3,
            ),
          ),
          FilledButton(
            onPressed: _busy
                ? null
                : () => _run((api) async {
                    await api.respond(
                      widget.reviewId,
                      _verdict,
                      _message.text.trim(),
                      _requestKey,
                    );
                    _message.clear();
                    _requestKey = newRequestKey();
                  }),
            child: Text(l.reply),
          ),
        ] else if (review['status'] == 'active')
          OutlinedButton(
            onPressed: () async {
              if (!await confirm(context, l.revokeExplain, l.stopSharing)) {
                return;
              }
              await _run((api) => api.revokeShare(widget.reviewId));
            },
            child: Text(l.stopSharing),
          ),
      ];
    }

    return Scaffold(
      appBar: AppBar(),
      body: PageBody(
        children: ref
            .watch(reviewProvider(widget.reviewId))
            .when(
              loading: () => const [Center(child: CircularProgressIndicator())],
              error: (e, _) => [
                Text(e is OfflineException ? l.errorOffline : l.unavailable),
              ],
              data: body,
            ),
      ),
    );
  }
}
