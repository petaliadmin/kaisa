import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/router.dart';
import '../../app/theme/colors.dart';
import '../../app/theme/typography.dart';
import '../../core/dates.dart';
import '../../domain/models.dart';
import '../../shared/widgets/common.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  static (IconData, Color, Color) _style(NotificationKind kind) => switch (kind) {
        NotificationKind.validation => (Icons.lock_outline_rounded, KColors.ocreClair, KColors.encre),
        NotificationKind.retard => (Icons.description_outlined, KColors.sortieClair, KColors.sortie),
        NotificationKind.paiementRecu => (Icons.south_west_rounded, KColors.entreeClair, KColors.entree),
        NotificationKind.programme => (Icons.event_available_rounded, KColors.baobabClair, KColors.baobab),
        NotificationKind.synchro => (Icons.sync_rounded, KColors.indigoClair, KColors.indigo),
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(notificationsProvider);
    final controller = ref.read(notificationsProvider.notifier);
    final now = DateTime.now();

    final groups = <(String, List<AppNotification>)>[
      ('À faire', items.where((n) => n.actionRequired).toList()),
      ("Aujourd'hui", items.where((n) => !n.actionRequired && isSameDay(n.createdAt, now)).toList()),
      ('Plus tôt', items.where((n) => !n.actionRequired && !isSameDay(n.createdAt, now)).toList()),
    ].where((g) => g.$2.isNotEmpty).toList();

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            KHeader(
              title: 'Notifications',
              trailing: TextButton(
                onPressed: items.any((n) => n.unread) ? controller.markAllRead : null,
                child: Text('Tout lu', style: KText.sans(14, weight: 700, color: KColors.baobab)),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                children: [
                  for (final (title, list) in groups) ...[
                    Padding(
                      padding: const EdgeInsets.only(top: 12, bottom: 8),
                      child: KSectionTitle(title),
                    ),
                    for (final n in list) ...[
                      _NotificationCard(
                        notification: n,
                        style: _style(n.kind),
                        when: formatRelative(n.createdAt, now),
                        onTap: () {
                          controller.markRead(n.id);
                          // Un onglet s'ouvre avec go, un écran de détail avec push.
                          n.route == Routes.operations ? context.go(n.route) : context.push(n.route);
                        },
                      ),
                      const SizedBox(height: 8),
                    ],
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.notification,
    required this.style,
    required this.when,
    required this.onTap,
  });

  final AppNotification notification;
  final (IconData, Color, Color) style;
  final String when;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (icon, bg, fg) = style;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: const BorderSide(color: KColors.ligne),
    );
    return Semantics(
      button: true,
      label: '${notification.unread ? 'Non lue. ' : ''}${notification.title}. ${notification.text}. $when',
      excludeSemantics: true,
      child: Material(
        color: notification.unread ? KColors.sable : KColors.surface,
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
                  child: Icon(icon, size: 20, color: fg),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              notification.title,
                              style: KText.sans(15, weight: 700, color: KColors.encre),
                            ),
                          ),
                          if (notification.unread)
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(color: KColors.ocre, shape: BoxShape.circle),
                            ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(notification.text, style: KText.sans(14, color: KColors.encre, height: 1.4)),
                      const SizedBox(height: 4),
                      Text(when, style: KText.sans(12, color: KColors.encreDouce)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
