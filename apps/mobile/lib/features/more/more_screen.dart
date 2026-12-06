import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/router.dart';
import '../../app/theme/colors.dart';
import '../../app/theme/typography.dart';
import '../../shared/ui_mappings.dart';
import '../../shared/widgets/buttons.dart';
import '../../shared/widgets/common.dart';
import '../session/session_controller.dart';

class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final pending = ref.read(pendingSyncCountProvider);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Se déconnecter ?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Pour revenir, il faudra votre numéro et un code reçu par SMS.'),
            if (pending > 0) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: KColors.ocreClair, borderRadius: BorderRadius.circular(10)),
                child: Text(
                  '$pending opération${pending > 1 ? 's attendent' : ' attend'} le réseau. '
                  'Elles restent sur ce téléphone et partiront à la prochaine connexion.',
                  style: KText.sans(13, color: KColors.encre),
                ),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text('Rester connecté', style: KText.sans(15, weight: 700, color: KColors.baobab)),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text('Se déconnecter', style: KText.sans(15, weight: 700, color: KColors.sortie)),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      ref.read(sessionControllerProvider.notifier).logout();
      context.go(Routes.phone);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(sessionControllerProvider.select((s) => s.profile));
    final online = ref.watch(isOnlineProvider).valueOrNull ?? true;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          const KHeader(title: 'Plus', showBack: false),
          const SizedBox(height: 6),
          KCard(
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(color: KColors.baobab, shape: BoxShape.circle),
                  child: Text(
                    initialsOf(profile?.displayName ?? profile?.structureName ?? 'K'),
                    style: KText.display(18, color: KColors.surBaobab),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile?.displayName ?? 'Mon compte',
                        style: KText.sans(16, weight: 700, color: KColors.encre),
                      ),
                      Text(
                        '${profile?.role.label ?? ''} · ${profile?.structureName ?? ''}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: KText.sans(13, color: KColors.encreDouce),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          _Group(
            title: 'Gérer',
            items: [
              _Item('Factures et devis', Icons.description_outlined, value: '2 en retard', onTap: () => context.push(Routes.soon('factures'))),
              _Item('Paiements programmés', Icons.event_repeat_rounded, onTap: () => context.push(Routes.soon('programmes'))),
              _Item('Caisses et comptes', Icons.account_balance_wallet_outlined, onTap: () => context.push(Routes.soon('comptes'))),
              _Item('Clôture de caisse', Icons.lock_outline_rounded, onTap: () => context.push(Routes.soon('cloture'))),
              _Item('Équipe et rôles', Icons.groups_outlined, onTap: () => context.push(Routes.soon('equipe'))),
            ],
          ),
          const SizedBox(height: 18),
          _Group(
            title: 'Réglages',
            items: [
              _Item('Code secret et empreinte', Icons.fingerprint_rounded, onTap: () => context.push(Routes.soon('securite'))),
              _Item('Langue', Icons.language_rounded, value: 'Français', onTap: () => context.push(Routes.soon('langue'))),
              _Item(
                'Aide sur WhatsApp',
                Icons.chat_outlined,
                onTap: () => showKSnack(context, "Ouverture de WhatsApp : prochain lot"),
              ),
            ],
          ),
          const SizedBox(height: 18),
          KSectionTitle('Démonstration'),
          const SizedBox(height: 8),
          KCard(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
            child: SwitchListTile(
              value: !online,
              onChanged: (offline) => ref.read(operationsRepositoryProvider).setOnline(!offline),
              title: Text('Simuler une coupure réseau', style: KText.sans(15, weight: 600, color: KColors.encre)),
              subtitle: Text(
                'Les opérations restent sur le téléphone et partent au retour du réseau.',
                style: KText.sans(12, color: KColors.encreDouce),
              ),
            ),
          ),
          const SizedBox(height: 24),
          KButton(
            label: 'Se déconnecter',
            variant: KButtonVariant.danger,
            height: 52,
            onPressed: () => _logout(context, ref),
          ),
          const SizedBox(height: 12),
          Text(
            'Kaïsa v0.1 · données de démonstration',
            textAlign: TextAlign.center,
            style: KText.sans(12, color: KColors.encreDouce),
          ),
        ],
      ),
    );
  }
}

class _Item {
  const _Item(this.label, this.icon, {required this.onTap, this.value});
  final String label;
  final IconData icon;
  final String? value;
  final VoidCallback onTap;
}

class _Group extends StatelessWidget {
  const _Group({required this.title, required this.items});

  final String title;
  final List<_Item> items;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KSectionTitle(title),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: KColors.surface,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: KColors.ligne),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < items.length; i++)
                InkWell(
                  onTap: items[i].onTap,
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 56),
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      border: i < items.length - 1
                          ? const Border(bottom: BorderSide(color: KColors.ligneDouce))
                          : null,
                    ),
                    child: Row(
                      children: [
                        Icon(items[i].icon, color: KColors.baobab, size: 22),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(items[i].label, style: KText.sans(15, weight: 600, color: KColors.encre)),
                        ),
                        if (items[i].value != null)
                          Text(items[i].value!, style: KText.sans(13, weight: 600, color: KColors.encreDouce)),
                        const SizedBox(width: 4),
                        const Icon(Icons.chevron_right_rounded, color: KColors.encreDouce),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
