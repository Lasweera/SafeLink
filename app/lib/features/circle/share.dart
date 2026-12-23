import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api.dart';
import '../../core/content.dart';
import '../../core/providers.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import 'circle.dart';
import 'common.dart';

/// Choose, preview, then share. Nothing leaves without the preview (CIR-03).
class ShareScreen extends ConsumerStatefulWidget {
  const ShareScreen({
    super.key,
    required this.subjectId,
    this.analysis = false,
  });

  /// A guided check, or with [analysis] a message or link check.
  final String subjectId;
  final bool analysis;

  @override
  ConsumerState<ShareScreen> createState() => _ShareState();
}

class _ShareState extends ConsumerState<ShareScreen> {
  String? _circleId;
  final _recipients = <String>{};
  final _questions = <String>{};
  String _scope = 'summary';
  int _days = 1;
  Map<String, dynamic>? _preview;
  Map<String, Object>? _request;
  String _requestKey = '';
  String? _action;
  String? _error;
  bool _busy = false;

  Future<void> _run(Future<void> Function(Api) work) async {
    final l = AppLocalizations.of(context);
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await work(ref.read(apiProvider));
    } on OfflineException {
      if (mounted) setState(() => _error = l.errorOffline);
    } catch (_) {
      if (mounted) setState(() => _error = l.errorFields);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _makePreview() async {
    if (_recipients.isEmpty) return;
    if (_scope == 'selected_answers' && _questions.isEmpty) return;
    final request = <String, Object>{
      'circleId': _circleId!,
      'recipientIds': _recipients.toList(),
      'scope': _scope,
      if (_scope == 'selected_answers') 'questionIds': _questions.toList(),
      'expiresInHours': _days * 24,
    };
    await _run((api) async {
      final send = widget.analysis
          ? api.previewAnalysisShare
          : api.previewShare;
      final preview = await send(
        widget.subjectId,
        request,
        ref.read(languageProvider),
      );
      if (!mounted) return;
      setState(() {
        _preview = preview;
        _request = request;
        _requestKey = newRequestKey();
      });
    });
  }

  @override
  void initState() {
    super.initState();
    if (widget.analysis) return;
    // The questions of this check, for choosing which answers to include.
    Future.microtask(() async {
      try {
        final api = ref.read(apiProvider);
        final action = await api.assessmentAction(widget.subjectId);
        if (mounted) setState(() => _action = action);
      } catch (_) {
        // Summary and full sharing still work without the question list.
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context).textTheme;
    final preview = _preview;
    final data = ref.watch(circleDataProvider);
    final circles = [
      for (final c in data.value?.circles ?? const <Map<String, dynamic>>[])
        if ((c['members'] as List).length > 1) c,
    ];
    final Protocol? protocol = ref
        .watch(protocolsProvider)
        .value
        ?.where((p) => p.action == _action)
        .firstOrNull;

    List<Widget> choose() {
      if (data.isLoading) {
        return const [Center(child: CircularProgressIndicator())];
      }
      if (data.hasError) return [Text(l.errorOffline)];
      if (circles.isEmpty) {
        return [
          Text(l.needMember),
          const Gap(),
          FilledButton(
            onPressed: () {
              ref.invalidate(circleDataProvider);
              context.go('/circle');
            },
            child: Text(l.goToCircle),
          ),
        ];
      }
      return [
        Text(l.shareWith, style: theme.titleMedium),
        for (final c in circles) ...[
          Text(c['name'] as String),
          for (final m in c['members'] as List)
            if (m['you'] != true)
              CheckboxListTile(
                title: Text(personLabel(m)),
                value: _circleId == c['id'] && _recipients.contains(m['id']),
                onChanged: (checked) => setState(() {
                  // One share goes to people in one circle.
                  if (_circleId != c['id']) _recipients.clear();
                  _circleId = c['id'] as String;
                  checked!
                      ? _recipients.add(m['id'] as String)
                      : _recipients.remove(m['id']);
                }),
              ),
        ],
        const Gap(),
        Text(l.shareWhat, style: theme.titleMedium),
        RadioGroup<String>(
          groupValue: _scope,
          onChanged: (v) => setState(() => _scope = v!),
          child: Column(
            children: [
              RadioListTile(value: 'summary', title: Text(l.scopeSummary)),
              if (protocol != null)
                RadioListTile(
                  value: 'selected_answers',
                  title: Text(l.scopeAnswers),
                ),
              RadioListTile(value: 'full', title: Text(l.scopeFull)),
            ],
          ),
        ),
        if (_scope == 'selected_answers' && protocol != null)
          for (final q in protocol.questions)
            CheckboxListTile(
              title: Text(q.text),
              value: _questions.contains(q.id),
              onChanged: (checked) => setState(
                () => checked! ? _questions.add(q.id) : _questions.remove(q.id),
              ),
            ),
        const Gap(),
        Text(l.howLong, style: theme.titleMedium),
        Wrap(
          spacing: 8,
          children: [
            for (final days in [1, 3, 7])
              ChoiceChip(
                label: Text(l.days(days)),
                selected: _days == days,
                onSelected: (_) => setState(() => _days = days),
              ),
          ],
        ),
        const Gap(),
        FilledButton(onPressed: _makePreview, child: Text(l.previewButton)),
      ];
    }

    return Scaffold(
      appBar: AppBar(title: Text(l.askSomeone)),
      body: PageBody(
        children: [
          if (_error != null) ...[Text(_error!), const Gap()],
          if (preview == null)
            ...choose()
          else ...[
            Text(l.theyWillSee, style: theme.titleMedium),
            SharedContent(content: preview['content'] as Map<String, dynamic>),
            Text((preview['to'] as List).map(personLabel).join(', ')),
            Text(l.days(_days)),
            const Gap(),
            Text(l.revokeExplain),
            const Gap(),
            FilledButton(
              onPressed: _busy
                  ? null
                  : () => _run((api) async {
                      final send = widget.analysis
                          ? api.shareAnalysis
                          : api.share;
                      await send(widget.subjectId, _request!, _requestKey);
                      ref.invalidate(circleDataProvider);
                      if (context.mounted) context.go('/circle');
                    }),
              child: Text(l.send),
            ),
            TextButton(
              onPressed: () => setState(() => _preview = null),
              child: Text(l.editButton),
            ),
          ],
        ],
      ),
    );
  }
}
