import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/signed_in.dart';
import '../../l10n/app_localizations.dart';

/// In-app only: the server cannot alert a phone without a push provider.
final notificationsProvider = FutureProvider.autoDispose((ref) {
  ref.watch(sessionProvider);
  return ref.read(apiProvider).notifications();
}, retry: (_, _) => null);

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    return SimplePage(
      title: l.notifications,
      children: signedInContent(
        context,
        ref.watch(notificationsProvider),
        (items) => [
          if (items.isEmpty) Text(l.nothingHere),
          for (final n in items)
            Card(
              child: ListTile(
                leading: Icon(
                  n['readAt'] == null
                      ? Icons.mark_email_unread_outlined
                      : Icons.drafts_outlined,
                ),
                title: Text(switch (n['type']) {
                  'review_answered' => l.reviewAnswered,
                  'high_risk_alert' => l.highRiskFrom(
                    n['from'] as String? ?? '?',
                  ),
                  'support_answered' => l.supportReplied,
                  _ => l.reviewWaiting,
                }),
                onTap: () async {
                  try {
                    await ref.read(apiProvider).markRead(n['id'] as String);
                  } catch (_) {
                    // Opening the review matters more than the read mark.
                  }
                  if (!context.mounted) return;
                  await context.push(switch (n['type']) {
                    // An alert carries no content to open.
                    'high_risk_alert' => '/verify',
                    'support_answered' => '/support',
                    _ => '/review/${n['subjectId']}',
                  });
                  ref.invalidate(notificationsProvider);
                },
              ),
            ),
        ],
      ),
    );
  }
}
