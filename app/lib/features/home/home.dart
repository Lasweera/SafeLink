import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/providers.dart';
import '../../core/theme.dart';
import '../../core/signed_in.dart';
import '../../core/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../notifications/notifications.dart';
import '../privacy/privacy.dart';

const actionIcons = {
  'send_money': Icons.payments_outlined,
  'share_code': Icons.pin_outlined,
  'install_app': Icons.install_mobile_outlined,
  'share_screen': Icons.screen_share_outlined,
  'share_details': Icons.badge_outlined,
  'something_else': Icons.help_outline,
};

class ActionCards extends ConsumerWidget {
  const ActionCards({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final protocols = ref.watch(protocolsProvider).value ?? const [];
    return Column(
      children: [
        // The business check is offered on the Check tab only.
        for (final p in protocols.where((p) => p.action != 'payment_change'))
          Card(
            child: ListTile(
              minTileHeight: 64,
              leading: Icon(actionIcons[p.action]),
              title: Text(p.title),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/check/${p.action}'),
            ),
          ),
      ],
    );
  }
}

class AnalyseButton extends StatelessWidget {
  const AnalyseButton({super.key});

  @override
  Widget build(BuildContext context) => FilledButton.icon(
    onPressed: () => context.push('/analyse'),
    icon: const Icon(Icons.search),
    label: Text(AppLocalizations.of(context).checkSuspicious),
  );
}

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context).textTheme;
    final drafts = ref.watch(draftsProvider);
    // Both stay empty when signed out or offline.
    final unread =
        ref
            .watch(notificationsProvider)
            .value
            ?.where((n) => n['readAt'] == null)
            .length ??
        0;
    final recent =
        ref.watch(historyProvider).value?.checks.take(3).toList() ?? const [];
    final titles = {
      for (final p in ref.watch(protocolsProvider).value ?? const [])
        p.action: p.title,
    };
    return Scaffold(
      appBar: AppBar(
        title: Text(l.appName),
        actions: [
          IconButton(
            tooltip: l.notifications,
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => context.push('/notifications'),
          ),
          IconButton(
            tooltip: l.securityCentre,
            icon: const Icon(Icons.shield_outlined),
            onPressed: () => context.push('/security'),
          ),
        ],
      ),
      body: PageBody(
        children: [
          if (unread > 0) ...[
            Card(
              child: ListTile(
                leading: const Icon(Icons.mark_email_unread_outlined),
                title: Text(l.newNotifications(unread)),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/notifications'),
              ),
            ),
            const Gap(),
          ],
          Text(l.greeting),
          Text(l.prompt, style: theme.headlineSmall),
          const Gap(12),
          const ActionCards(),
          const Gap(8),
          const AnalyseButton(),
          const Gap(),
          if (drafts.isNotEmpty) ...[
            Text(l.drafts, style: theme.titleMedium),
            for (final d in drafts)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.schedule),
                  title: Text(titles[d.action] ?? d.action),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/draft/${d.action}'),
                ),
              ),
            const Gap(),
          ],
          if (recent.isNotEmpty) ...[
            Text(l.recentChecks, style: theme.titleMedium),
            for (final c in recent)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.history),
                  title: Text(titles[c['action']] ?? c['action'] as String),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/result/${c['id']}'),
                ),
              ),
            const Gap(),
          ],
          Text(l.somethingHappened, style: theme.titleMedium),
          const Gap(8),
          OutlinedButton.icon(
            onPressed: () => context.push('/recovery'),
            icon: const Icon(Icons.healing_outlined),
            label: Text(l.getRecoverySteps),
          ),
          const Gap(),
          Card(
            child: ListTile(
              leading: const Icon(Icons.lightbulb_outline),
              title: Text(l.tipTitle),
              subtitle: Text(l.tip),
            ),
          ),
          Card(
            color: Tokens.lilac,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.capabilityTitle, style: theme.titleSmall),
                  const Gap(8),
                  Text(l.capabilityActive),
                  const Gap(8),
                  Text(l.capabilityInactive),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CheckScreen extends StatelessWidget {
  const CheckScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.tabCheck)),
      body: PageBody(
        children: [
          Text(l.prompt, style: Theme.of(context).textTheme.headlineSmall),
          const Gap(12),
          const ActionCards(),
          const Gap(),
          const AnalyseButton(),
          Heading(l.forBusiness),
          Card(
            child: Consumer(
              builder: (context, ref, _) => ListTile(
                minTileHeight: 64,
                leading: const Icon(Icons.receipt_long_outlined),
                title: Text(
                  ref
                          .watch(protocolsProvider)
                          .value
                          ?.where((p) => p.action == 'payment_change')
                          .firstOrNull
                          ?.title ??
                      '',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => context.push('/check/payment_change'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
