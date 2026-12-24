import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api.dart';
import '../../core/providers.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import 'result.dart';

/// Sends a saved draft for analysis and shows the result. Opened from the
/// question flow it sends at once; reopened later it asks first (spec 15.1).
class AssessmentScreen extends ConsumerStatefulWidget {
  const AssessmentScreen({
    super.key,
    required this.action,
    required this.sendNow,
  });

  final String action;
  final bool sendNow;

  @override
  ConsumerState<AssessmentScreen> createState() => _AssessmentState();
}

class _AssessmentState extends ConsumerState<AssessmentScreen> {
  Map<String, dynamic>? _result;
  Object? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    if (widget.sendNow) Future.microtask(_send);
  }

  Future<void> _send() async {
    final draft = ref
        .read(draftsProvider)
        .where((d) => d.action == widget.action)
        .firstOrNull;
    if (draft == null || _busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final protocols = await ref.read(protocolsProvider.future);
      final result = await ref
          .read(apiProvider)
          .analyse(
            action: draft.action,
            protocolVersion: protocols
                .firstWhere((p) => p.action == draft.action)
                .version,
            answers: draft.answers,
            language: ref.read(languageProvider),
          );
      if (!mounted) return;
      await ref.read(draftsProvider.notifier).remove(draft.action);
      if (mounted) setState(() => _result = result);
    } catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final result = _result;
    if (result != null) return ResultScreen(result: result);

    final error = _error;
    return Scaffold(
      appBar: AppBar(title: Text(l.drafts)),
      body: PageBody(
        children: [
          if (_busy)
            const Center(child: CircularProgressIndicator())
          else ...[
            Text(l.draftBody, style: Theme.of(context).textTheme.titleMedium),
            const Gap(),
            if (error != null) ...[
              Semantics(
                liveRegion: true,
                child: Text(switch (error) {
                  SignedOutException() => l.signInToAnalyse,
                  OutdatedException() => l.errorOutdated,
                  DioException() => l.errorFields,
                  _ => l.errorOffline,
                }),
              ),
              const Gap(),
            ],
            if (error is SignedOutException)
              FilledButton(
                onPressed: () async {
                  await context.push('/sign-in');
                  if (mounted) await _send();
                },
                child: Text(l.signIn),
              )
            else
              FilledButton(onPressed: _send, child: Text(l.analyseNow)),
            const Gap(8),
            TextButton(
              onPressed: () async {
                await ref.read(draftsProvider.notifier).remove(widget.action);
                if (context.mounted) context.go('/home');
              },
              child: Text(l.deleteLabel),
            ),
          ],
        ],
      ),
    );
  }
}
