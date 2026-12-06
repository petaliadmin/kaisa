import 'package:flutter/material.dart';

import '../../app/theme/colors.dart';
import '../../app/theme/typography.dart';

enum KButtonVariant { primary, secondary, onBaobab, danger, ghost }

/// Bouton de la charte : 58 px de haut par défaut, rayon 14.
class KButton extends StatelessWidget {
  const KButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = KButtonVariant.primary,
    this.icon,
    this.height = 58,
    this.expand = true,
    this.busy = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final KButtonVariant variant;
  final IconData? icon;
  final double height;
  final bool expand;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null && !busy;
    final (Color bg, Color fg, BorderSide side) = switch (variant) {
      KButtonVariant.primary => (
          enabled ? KColors.baobab : KColors.baobabInactif,
          KColors.surBaobab,
          BorderSide.none,
        ),
      KButtonVariant.secondary => (
          KColors.surface,
          enabled ? KColors.encre : KColors.placeholder,
          const BorderSide(color: KColors.ligne, width: 1.5),
        ),
      KButtonVariant.onBaobab => (KColors.sable, KColors.baobab, BorderSide.none),
      KButtonVariant.danger => (
          KColors.surface,
          KColors.sortie,
          const BorderSide(color: KColors.sortieClair, width: 1.5),
        ),
      KButtonVariant.ghost => (Colors.transparent, KColors.baobab, BorderSide.none),
    };
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: side,
    );

    return Semantics(
      button: true,
      enabled: enabled,
      child: Material(
        color: bg,
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: enabled ? onPressed : null,
          child: SizedBox(
            height: height,
            width: expand ? double.infinity : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (busy)
                    SizedBox.square(
                      dimension: 20,
                      child: CircularProgressIndicator(strokeWidth: 2.5, color: fg),
                    )
                  else if (icon != null)
                    Icon(icon, color: fg, size: 22),
                  if (busy || icon != null) const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: KText.sans(height >= 52 ? 17 : 15, weight: 700, color: fg),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Choix dans une grille (moyen de paiement, fréquence, canal…).
class KChoice extends StatelessWidget {
  const KChoice({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.dotColor,
    this.icon,
    this.height = 48,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? dotColor;
  final IconData? icon;
  final double height;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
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
          child: SizedBox(
            height: height,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (dotColor != null) ...[
                    Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 6),
                  ],
                  if (icon != null) ...[
                    Icon(icon, size: 18, color: KColors.baobab),
                    const SizedBox(width: 6),
                  ],
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: KText.sans(14, weight: 700, color: KColors.encre),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Pastille de filtre ou de choix multiple.
class KPill extends StatelessWidget {
  const KPill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final shape = StadiumBorder(
      side: BorderSide(color: selected ? KColors.baobab : KColors.champ),
    );
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: selected ? KColors.baobab : KColors.surface,
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 40),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              child: Text(
                label,
                style: KText.sans(14, weight: 700, color: selected ? KColors.surBaobab : KColors.encre),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
