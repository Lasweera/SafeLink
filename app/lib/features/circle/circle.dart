import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/api.dart';
import '../../core/providers.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import 'common.dart';

typedef Records = List<Map<String, dynamic>>;

final circleDataProvider =
    FutureProvider<({Records circles, Records inbox, Records outbox})>((
      ref,
    ) async {
      ref.watch(sessionProvider);
      final language = ref.watch(languageProvider);
      final api = ref.read(apiProvider);
      final circles = await api.circles();
      return (
        circles: circles,
        inbox: await api.inbox(language),
        outbox: await api.outbox(language),
      );
    }, retry: (_, _) => null);

String statusText(AppLocalizations l, Object? status) => switch (status) {
  'revoked' => l.statusRevoked,
  'expired' => l.statusExpired,
  _ => l.statusActive,
};

class CircleScreen extends ConsumerStatefulWidget {
  const CircleScreen({super.key});

  @override
  ConsumerState<CircleScreen> createState() => _CircleState();
}

class _CircleState extends ConsumerState<CircleScreen> {
  void _reload() => ref.invalidate(circleDataProvider);

  Future<void> _run(Future<void> Function() action) async {
    final messenger = ScaffoldMessenger.of(context);
    final l = AppLocalizations.of(context);
    try {
      await action();
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(e is OfflineException ? l.errorOffline : l.errorFields),
        ),
      );
    }
    if (mounted) _reload();
  }

  Future<void> _create() async {
    final names = await showDialog<(String, String)>(
      context: context,
      builder: (_) => const _CreateDialog(),
    );
    if (names == null) return;
    await _run(() => ref.read(apiProvider).createCircle(names.$1, names.$2));
  }

  Future<void> _invite(String circleId) => _run(() async {
    final code = await ref.read(apiProvider).invite(circleId);
    if (!mounted) return;
    final l = AppLocalizations.of(context);
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SelectableText(code, style: Theme.of(context).textTheme.titleLarge),
            const Gap(),
            Text(l.inviteExplain),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Clipboard.setData(ClipboardData(text: code)),
            child: Text(l.copy),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l.close),
          ),
        ],
      ),
    );
  });

  Future<void> _alerts(String circleId, List<dynamic> members) => _run(
    () async {
      final api = ref.read(apiProvider);
      final chosen = (await api.alertRecipients(circleId)).toSet();
      if (!mounted) return;
      final l = AppLocalizations.of(context);
      final save = await showDialog<bool>(
        context: context,
        builder: (context) => StatefulBuilder(
          builder: (context, update) => AlertDialog(
            title: Text(l.alertChoose),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(l.alertExplain),
                  for (final m in members)
                    if (m['you'] != true)
                      CheckboxListTile(
                        title: Text(m['name'] as String),
                        value: chosen.contains(m['id']),
                        onChanged: (on) => update(
                          () => on!
                              ? chosen.add(m['id'] as String)
                              : chosen.remove(m['id']),
                        ),
                      ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(l.cancel),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(l.save),
              ),
            ],
          ),
        ),
      );
      if (save == true) await api.setAlertRecipients(circleId, chosen.toList());
    },
  );

  Widget _circle(AppLocalizations l, Map<String, dynamic> circle) {
    final id = circle['id'] as String;
    final organizer = circle['role'] == 'organizer';
    final members = circle['members'] as List;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          children: [
            ListTile(title: Text(circle['name'] as String)),
            for (final m in members)
              ListTile(
                dense: true,
                title: Text(personLabel(m)),
                subtitle: m['you'] == true
                    ? Text(l.you)
                    : m['role'] == 'organizer'
                    ? Text(l.organizer)
                    : null,
                trailing: organizer && m['you'] != true
                    ? IconButton(
                        tooltip: l.remove,
                        icon: const Icon(Icons.person_remove_outlined),
                        onPressed: () async {
                          final question = l.removeMember(m['name'] as String);
                          if (await confirm(context, question, l.remove)) {
                            await _run(
                              () => ref
                                  .read(apiProvider)
                                  .removeMember(id, m['id'] as String),
                            );
                          }
                        },
                      )
                    : null,
              ),
            if (organizer)
              TextButton.icon(
                onPressed: () => _invite(id),
                icon: const Icon(Icons.person_add_outlined),
                label: Text(l.invite),
              ),
            if (members.length > 1)
              TextButton.icon(
                onPressed: () => _alerts(id, members),
                icon: const Icon(Icons.campaign_outlined),
                label: Text(l.alertChoose),
              ),
            TextButton(
              onPressed: () async {
                final label = organizer ? l.deleteCircle : l.leaveCircle;
                if (!await confirm(context, l.confirmCircle, label)) return;
                await _run(() async {
                  final api = ref.read(apiProvider);
                  if (organizer) return api.deleteCircle(id);
                  final me = members.firstWhere((m) => m['you'] == true);
                  return api.removeMember(id, me['id'] as String);
                });
              },
              child: Text(organizer ? l.deleteCircle : l.leaveCircle),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context).textTheme;

    List<Widget> reviews(String title, Records items) => [
      const Gap(),
      Text(title, style: theme.titleMedium),
      if (items.isEmpty) Text(l.nothingHere),
      for (final r in items)
        Card(
          child: ListTile(
            title: Text(
              r['content'] == null
                  ? statusText(l, r['status'])
                  : '${r['content']['action']} — ${r['content']['label']}',
            ),
            subtitle: Text(
              r['mine'] == true
                  // Without content the title already says the status.
                  ? [
                      if (r['content'] != null) statusText(l, r['status']),
                      (r['to'] as List).map(personLabel).join(', '),
                    ].join(': ')
                  : personLabel(r['from']),
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              await context.push('/review/${r['id']}');
              if (mounted) _reload();
            },
          ),
        ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(l.tabCircle),
        actions: [
          IconButton(
            tooltip: l.refresh,
            icon: const Icon(Icons.refresh),
            onPressed: _reload,
          ),
        ],
      ),
      body: PageBody(
        children: [
          Text(l.circleIntro),
          const Gap(),
          ...ref
              .watch(circleDataProvider)
              .when(
                loading: () => const [
                  Center(child: CircularProgressIndicator()),
                ],
                error: (e, _) => [
                  if (e is SignedOutException) ...[
                    Text(l.signInForCircle),
                    const Gap(),
                    FilledButton(
                      onPressed: () => context.push('/sign-in'),
                      child: Text(l.signIn),
                    ),
                  ] else
                    Text(l.errorOffline),
                ],
                data: (data) => [
                  ...reviews(l.sharedWithMe, data.inbox),
                  ...reviews(l.sharedByMe, data.outbox),
                  const Gap(),
                  Text(l.myCircles, style: theme.titleMedium),
                  for (final c in data.circles) _circle(l, c),
                  const Gap(),
                  Text(l.noNotifications),
                  const Gap(),
                  FilledButton(onPressed: _create, child: Text(l.createCircle)),
                  const Gap(8),
                  OutlinedButton(
                    onPressed: () async {
                      await context.push('/join');
                      if (mounted) _reload();
                    },
                    child: Text(l.joinCircle),
                  ),
                ],
              ),
        ],
      ),
    );
  }
}

class _CreateDialog extends StatefulWidget {
  const _CreateDialog();

  @override
  State<_CreateDialog> createState() => _CreateDialogState();
}

class _CreateDialogState extends State<_CreateDialog> {
  final _circle = TextEditingController();
  final _name = TextEditingController();

  @override
  void dispose() {
    _circle.dispose();
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l.createCircle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _circle,
            maxLength: 40,
            decoration: InputDecoration(labelText: l.circleName),
          ),
          TextField(
            controller: _name,
            maxLength: 40,
            decoration: InputDecoration(labelText: l.yourName),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l.cancel),
        ),
        TextButton(
          onPressed: () {
            final circle = _circle.text.trim();
            final name = _name.text.trim();
            if (circle.isNotEmpty && name.isNotEmpty) {
              Navigator.pop(context, (circle, name));
            }
          },
          child: Text(l.createCircle),
        ),
      ],
    );
  }
}
