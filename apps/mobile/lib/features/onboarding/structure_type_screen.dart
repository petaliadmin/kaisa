import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../app/theme/colors.dart';
import '../../app/theme/typography.dart';
import '../../domain/models.dart';
import '../../shared/ui_mappings.dart';
import '../../shared/widgets/buttons.dart';
import '../session/session_controller.dart';

/// « Votre structure, c'est plutôt… ? » — un seul moteur, quatre profils.
class StructureTypeScreen extends ConsumerWidget {
  const StructureTypeScreen({super.key});

  static const _icons = {
    StructureType.commerce: Icons.storefront_outlined,
    StructureType.pme: Icons.business_outlined,
    StructureType.association: Icons.groups_outlined,
    StructureType.etablissement: Icons.school_outlined,
  };

  static String _hint(StructureType t, bool wo) => switch (t) {
        StructureType.commerce =>
          wo ? 'Caisse, jaay ak depaas' : 'Caisse, ventes et dépenses du jour',
        StructureType.pme =>
          wo ? 'Faktiir, TVA ak fournisseurs' : 'Devis, factures, TVA, fournisseurs',
        StructureType.association =>
          wo ? 'Cotisations ak projets' : 'Cotisations, projets, bailleurs',
        StructureType.etablissement =>
          wo ? 'Frais yi weer wu nekk' : 'Frais mensuels, échéanciers, relances',
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.watch(sessionControllerProvider.select((s) => s.draft));
    final controller = ref.read(sessionControllerProvider.notifier);
    final wo = draft.language == AppLanguage.wo;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: 'Retour',
                  onPressed: () => context.go(Routes.intro),
                  icon: const Icon(Icons.arrow_back_rounded),
                ),
                const Spacer(),
                for (final lang in AppLanguage.values) ...[
                  const SizedBox(width: 8),
                  KPill(
                    label: lang == AppLanguage.fr ? 'Français' : 'Wolof',
                    selected: draft.language == lang,
                    onTap: () => controller.setLanguage(lang),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 20),
            Text(
              wo ? 'Yow, ana sa liggéey ?' : "Votre structure, c'est plutôt… ?",
              style: KText.titre1.copyWith(color: KColors.encre),
            ),
            const SizedBox(height: 6),
            Text(
              wo ? 'Kaïsa dina defar sa app ci sa liggéey.' : "Kaïsa s'adapte à votre activité.",
              style: KText.sans(15, color: KColors.encreDouce),
            ),
            const SizedBox(height: 20),
            for (final type in StructureType.values) ...[
              _TypeCard(
                icon: _icons[type]!,
                title: structureTypeLabel(type, wolof: wo),
                hint: _hint(type, wo),
                selected: draft.structureType == type,
                onTap: () => controller.chooseStructureType(type),
              ),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 6),
            Text(
              'Vous pourrez tout modifier plus tard. Kaïsa prépare vos caisses, '
              'vos catégories et votre comptabilité selon votre choix.',
              style: KText.sans(13, color: KColors.encreDouce, height: 1.4),
            ),
            if (wo) ...[
              const SizedBox(height: 8),
              Text(
                'Textes wolof provisoires, à faire relire par un locuteur natif.',
                style: KText.sans(12, color: KColors.encreDouce),
              ),
            ],
            const SizedBox(height: 20),
            KButton(
              label: wo ? 'Dem ci kanam' : 'Continuer',
              onPressed: draft.structureType == null ? null : () => context.go(Routes.phone),
            ),
          ],
        ),
      ),
    );
  }
}

class _TypeCard extends StatelessWidget {
  const _TypeCard({
    required this.icon,
    required this.title,
    required this.hint,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String hint;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: BorderSide(
        color: selected ? KColors.baobab : KColors.ligne,
        width: selected ? 2 : 1,
      ),
    );
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      button: true,
      child: Material(
        color: selected ? KColors.baobabClair : KColors.surface,
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: selected ? KColors.baobab : KColors.baobabClair,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: selected ? KColors.surBaobab : KColors.baobab),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: KText.sans(16, weight: 700, color: KColors.encre)),
                      const SizedBox(height: 2),
                      Text(hint, style: KText.sans(13, color: KColors.encreDouce)),
                    ],
                  ),
                ),
                if (selected) const Icon(Icons.check_circle_rounded, color: KColors.baobab),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
