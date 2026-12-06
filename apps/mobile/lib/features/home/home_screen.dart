import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/router.dart';
import '../../app/theme/colors.dart';
import '../../app/theme/typography.dart';
import '../../core/dates.dart';
import '../../core/money.dart';
import '../../domain/summaries.dart';
import '../../shared/widgets/common.dart';
import '../../shared/widgets/kaisa_logo.dart';
import '../session/session_controller.dart';

/// Accueil — caisse du jour. Encaisser en 2 touches depuis ici.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _hidden = false;

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(sessionControllerProvider.select((s) => s.profile));
    final opsAsync = ref.watch(operationsProvider);
    final reversed = ref.watch(reversedIdsProvider);
    final hasUnread = ref.watch(notificationsProvider).any((n) => n.unread);
    final online = ref.watch(isOnlineProvider).valueOrNull ?? true;
    final pending = ref.watch(pendingSyncCountProvider);
    final now = DateTime.now();

    final ops = opsAsync.valueOrNull ?? const [];
    final totals = totalsForDay(ops, now);
    final today = ops.where((o) => isSameDay(o.createdAt, now)).take(6).toList();
    final firstName = profile?.firstName ?? '';

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // En-tête
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Row(
              children: [
                const KaisaLogo(size: 36),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        firstName.isEmpty ? 'Bonjour' : 'Bonjour $firstName',
                        style: KText.sans(12, weight: 500, color: KColors.encreDouce),
                      ),
                      Text(
                        profile?.structureName ?? '',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: KText.sans(16, weight: 700, color: KColors.encre),
                      ),
                    ],
                  ),
                ),
                Semantics(
                  button: true,
                  label: hasUnread ? 'Notifications, non lues' : 'Notifications',
                  excludeSemantics: true,
                  child: Material(
                    color: KColors.surface,
                    shape: const CircleBorder(),
                    child: InkWell(
                      customBorder: const CircleBorder(),
                      onTap: () => context.push(Routes.notifications),
                      child: SizedBox.square(
                        dimension: 44,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            const Icon(Icons.notifications_none_rounded, color: KColors.encre),
                            if (hasUnread)
                              Positioned(
                                top: 10,
                                right: 11,
                                child: Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(color: KColors.ocre, shape: BoxShape.circle),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Caisse du jour
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _BalanceCard(
              totals: totals,
              hidden: _hidden,
              onToggle: () => setState(() => _hidden = !_hidden),
            ),
          ),

          if (!online || pending > 0)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: OfflineBanner(online: online, pending: pending),
            ),

          // Les deux gestes principaux
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(
              children: [
                Expanded(
                  child: _BigAction(
                    label: 'Encaisser',
                    icon: Icons.south_west_rounded,
                    primary: true,
                    onTap: () => context.push(Routes.cashIn),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _BigAction(
                    label: 'Décaisser',
                    icon: Icons.north_east_rounded,
                    primary: false,
                    onTap: () => context.push(Routes.cashOut),
                  ),
                ),
              ],
            ),
          ),

          // Raccourcis
          Padding(
            padding: const EdgeInsets.fromLTRB(8, 18, 8, 4),
            child: Row(
              children: [
                _Shortcut(label: 'Facture', icon: Icons.description_outlined, onTap: () => context.push(Routes.soon('factures'))),
                _Shortcut(label: 'Clôture', icon: Icons.lock_outline_rounded, onTap: () => context.push(Routes.soon('cloture'))),
                _Shortcut(label: 'Rapports', icon: Icons.bar_chart_rounded, onTap: () => context.go(Routes.reports)),
                _Shortcut(label: 'Programmés', icon: Icons.event_repeat_rounded, onTap: () => context.push(Routes.soon('programmes'))),
              ],
            ),
          ),

          // Opérations du jour
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(top: 12),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              decoration: const BoxDecoration(
                color: KColors.surface,
                borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text("Aujourd'hui", style: KText.section.copyWith(color: KColors.encre)),
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.go(Routes.operations),
                        child: Text('Tout voir', style: KText.sans(14, weight: 700, color: KColors.baobab)),
                      ),
                    ],
                  ),
                  Expanded(
                    child: opsAsync.isLoading && ops.isEmpty
                        ? const Center(child: CircularProgressIndicator())
                        : today.isEmpty
                            ? Center(
                                child: Text(
                                  "Aucune opération aujourd'hui.\nTouchez « Encaisser » pour commencer.",
                                  textAlign: TextAlign.center,
                                  style: KText.sans(14, color: KColors.encreDouce, height: 1.5),
                                ),
                              )
                            : ListView.builder(
                                padding: EdgeInsets.zero,
                                itemCount: today.length,
                                itemBuilder: (_, i) => OperationTile(
                                  operation: today[i],
                                  reversed: reversed.contains(today[i].id),
                                  divider: i < today.length - 1,
                                  onTap: () => context.push(Routes.operation(today[i].id)),
                                ),
                              ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.totals, required this.hidden, required this.onToggle});

  final Totals totals;
  final bool hidden;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: KColors.baobab,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  "En caisse aujourd'hui",
                  style: KText.sans(14, weight: 600, color: KColors.baobabClair),
                ),
              ),
              Material(
                color: KColors.voile12,
                shape: const CircleBorder(),
                child: IconButton(
                  tooltip: hidden ? 'Afficher le solde' : 'Masquer le solde',
                  onPressed: onToggle,
                  icon: Icon(
                    hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                    color: KColors.surBaobab,
                    size: 20,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Semantics(
            label: hidden ? 'Solde masqué' : 'Solde du jour ${formatFcfa(totals.net)}',
            excludeSemantics: true,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                hidden ? '••••••${kNbsp}F' : formatFcfa(totals.net),
                style: KText.display(40, color: KColors.surBaobab, height: 44 / 40, letterSpacing: -0.8),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _MiniTotal(
                  label: '↙ Entrées',
                  value: hidden ? '•••' : formatSigned(totals.entrees, isEntry: true),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _MiniTotal(
                  label: '↗ Sorties',
                  value: hidden ? '•••' : formatSigned(totals.sorties, isEntry: false),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniTotal extends StatelessWidget {
  const _MiniTotal({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(color: KColors.voile10, borderRadius: BorderRadius.circular(12)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: KText.sans(12, color: KColors.baobabClair)),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(value, style: KText.sans(15, weight: 700, color: KColors.surBaobab, tabular: true)),
            ),
          ],
        ),
      );
}

class _BigAction extends StatelessWidget {
  const _BigAction({
    required this.label,
    required this.icon,
    required this.primary,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool primary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: primary ? BorderSide.none : const BorderSide(color: KColors.ligne, width: 1.5),
    );
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: primary ? KColors.baobab : KColors.surface,
        shape: shape,
        elevation: primary ? 2 : 0,
        shadowColor: const Color(0x401F5C45),
        child: InkWell(
          customBorder: shape,
          onTap: onTap,
          child: SizedBox(
            height: 64,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 24, color: primary ? KColors.surBaobab : KColors.sortie),
                const SizedBox(width: 10),
                Text(
                  label,
                  style: KText.sans(17, weight: 700, color: primary ? KColors.surBaobab : KColors.encre),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Shortcut extends StatelessWidget {
  const _Shortcut({required this.label, required this.icon, required this.onTap});

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
        child: Semantics(
          button: true,
          label: label,
          excludeSemantics: true,
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Column(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: KColors.surface,
                      shape: BoxShape.circle,
                      border: Border.all(color: KColors.ligne),
                    ),
                    child: Icon(icon, size: 22, color: KColors.baobab),
                  ),
                  const SizedBox(height: 6),
                  Text(label, style: KText.sans(12, weight: 600, color: KColors.encre)),
                ],
              ),
            ),
          ),
        ),
      );
}
