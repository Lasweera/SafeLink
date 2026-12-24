import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api.dart';
import '../../core/content_safety.dart';
import '../../core/providers.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import 'findings.dart';
import 'screenshot_picker.dart';

/// Paste or share, preview, then analyse. The content is held in memory only.
class AnalyseScreen extends ConsumerStatefulWidget {
  const AnalyseScreen({super.key, this.checkId});

  /// A finished guided check this content belongs to.
  final String? checkId;

  @override
  ConsumerState<AnalyseScreen> createState() => _AnalyseState();
}

class _AnalyseState extends ConsumerState<AnalyseScreen> {
  static const _maxLength = 5000;

  final _input = TextEditingController();
  String? _preview;
  Map<String, dynamic>? _result;
  Object? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => _accept(ref.read(sharedTextProvider)));
  }

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  void _accept(String? shared) {
    if (shared == null || !mounted) return;
    ref.read(sharedTextProvider.notifier).set(null);
    setState(() {
      _input.text = shared.length > _maxLength
          ? shared.substring(0, _maxLength)
          : shared;
      _preview = _result = _error = null;
    });
  }

  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text;
    if (text != null && mounted) {
      _input.text = text.length > _maxLength
          ? text.substring(0, _maxLength)
          : text;
    }
  }

  Future<void> _analyse() async {
    final content = _preview;
    if (content == null || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await ref
          .read(apiProvider)
          .analyseContent(content, ref.read(languageProvider));
      // Ignore a result for content that has since been replaced.
      if (mounted && _preview == content) setState(() => _result = result);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(sharedTextProvider, (_, next) => _accept(next));
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context).textTheme;
    final preview = _preview;
    final result = _result;
    final error = _error;

    return Scaffold(
      appBar: AppBar(title: Text(l.checkSuspicious)),
      body: PageBody(
        children: [
          if (result != null)
            FindingsView(result: result, checkId: widget.checkId)
          else if (_busy) ...[
            const Center(child: CircularProgressIndicator()),
            const Gap(),
            Text(l.checking, textAlign: TextAlign.center),
          ] else if (preview == null) ...[
            TextField(
              controller: _input,
              minLines: 5,
              maxLines: 12,
              maxLength: _maxLength,
              decoration: InputDecoration(
                labelText: l.pasteHere,
                alignLabelWithHint: true,
              ),
            ),
            const Gap(8),
            OutlinedButton.icon(
              onPressed: _paste,
              icon: const Icon(Icons.content_paste),
              label: Text(l.pasteButton),
            ),
            const Gap(8),
            ScreenshotPicker(
              onText: (text) => _input.text = text.length > _maxLength
                  ? text.substring(0, _maxLength)
                  : text,
            ),
            const Gap(8),
            FilledButton(
              onPressed: () {
                final text = _input.text.trim();
                if (text.length >= 3) setState(() => _preview = redact(text));
              },
              child: Text(l.previewButton),
            ),
          ] else ...[
            Text(l.previewTitle, style: theme.titleMedium),
            const Gap(8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                // Plain text, so a link here cannot be opened by mistake.
                child: Text(preview),
              ),
            ),
            const Gap(8),
            Text(l.previewNote),
            const Gap(),
            if (error != null) ...[
              Semantics(
                liveRegion: true,
                child: Text(switch (error) {
                  SignedOutException() => l.signInForAnalysis,
                  OfflineException() => l.errorOffline,
                  _ => l.errorFields,
                }),
              ),
              const Gap(),
            ],
            if (error is SignedOutException)
              FilledButton(
                onPressed: () async {
                  await context.push('/sign-in');
                  if (mounted) setState(() => _error = null);
                },
                child: Text(l.signIn),
              )
            else
              FilledButton(onPressed: _analyse, child: Text(l.analyseButton)),
            TextButton(
              onPressed: () => setState(() => _preview = _error = null),
              child: Text(l.editButton),
            ),
          ],
        ],
      ),
    );
  }
}
