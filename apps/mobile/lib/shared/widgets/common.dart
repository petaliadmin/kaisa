import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/theme/colors.dart';
import '../../app/theme/typography.dart';
import '../../domain/models.dart';
import '../ui_mappings.dart';

/// En-tête d'écran : retour (44 px), titre, action à droite.
class KHeader extends StatelessWidget {
  const KHeader({
    super.key,
    required this.title,
    this.trailing,
    this.onBack,
    this.showBack = true,
    this.closeIcon = false,
  });

  final String title;
  final Widget? trailing;
  final VoidCallback? onBack;
  final bool showBack;
  final bool closeIcon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(showBack ? 4 : 16, 8, 12, 4),
      child: Row(
        children: [
          if (showBack)
            IconButton(
              tooltip: closeIcon ? 'Fermer' : 'Retour',
              constraints: const BoxConstraints.tightFor(width: 48, height: 48),
              icon: Icon(
                closeIcon ? Icons.close_rounded : Icons.arrow_back_rounded,
                color: KColors.encre,
              ),
              onPressed: onBack ??
                  () => context.canPop() ? context.pop() : context.go('/home'),
            ),
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: KText.titreEcran.copyWith(color: KColors.encre),
              ),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

class KCard extends StatelessWidget {
  const KCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color = KColors.surface,
    this.radius = 14,
    this.border = true,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  final double radius;
  final bool border;

  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(radius),
          border: border ? Border.all(color: KColors.ligne) : null,
        ),
        child: child,
      );
}

class KBadge extends StatelessWidget {
  const KBadge({
    super.key,
    required this.text,
    required this.background,
    required this.foreground,
  });

  final String text;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(text, style: KText.sans(12, weight: 600, color: foreground)),
      );
}

class KSectionTitle extends StatelessWidget {
  const KSectionTitle(this.text, {super.key, this.trailing});

  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(text, style: KText.sans(13, weight: 700, color: KColors.encre)),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      );
}

/// Ligne d'opération : avatar, libellé, moyen et heure, montant signé + flèche.
class OperationTile extends StatelessWidget {
  const OperationTile({
    super.key,
    required this.operation,
    required this.reversed,
    this.onTap,
    this.showStatusText = false,
    this.divider = true,
  });

  final Operation operation;
  final bool reversed;
  final VoidCallback? onTap;
  final bool showStatusText;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final op = operation;
    final badge = op.badge(reversed: reversed);
    final amountStyle = KText.sans(15, weight: 700, color: op.amountColor, tabular: true)
        .copyWith(decoration: reversed ? TextDecoration.lineThrough : null);

    return Semantics(
      button: onTap != null,
      label: '${op.semanticLabel}${badge != null ? ', ${badge.text}' : ''}',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            border: divider
                ? const Border(bottom: BorderSide(color: KColors.ligneDouce))
                : null,
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: op.softColor, shape: BoxShape.circle),
                child: Text(
                  op.initials,
                  style: KText.sans(15, weight: 700, color: op.amountColor),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      op.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: KText.sans(15, weight: 600, color: KColors.encre),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            op.meta,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: KText.sans(12, color: KColors.encreDouce),
                          ),
                        ),
                        if (badge != null) ...[
                          const SizedBox(width: 6),
                          KBadge(
                            text: badge.text,
                            background: badge.background,
                            foreground: badge.foreground,
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(op.arrowIcon, size: 14, color: op.amountColor),
                      const SizedBox(width: 2),
                      Text(op.signedLabel, style: amountStyle),
                    ],
                  ),
                  if (showStatusText && op.hasProofPhoto)
                    Text('Photo jointe', style: KText.sans(11, color: KColors.encreDouce)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bandeau hors connexion / synchronisation en cours.
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key, required this.online, required this.pending});

  final bool online;
  final int pending;

  @override
  Widget build(BuildContext context) {
    if (online && pending == 0) return const SizedBox.shrink();
    final operations = pending > 1 ? 'opérations' : 'opération';
    final text = online
        ? 'Envoi de $pending $operations…'
        : pending == 0
            ? 'Hors connexion · tout continue de fonctionner'
            : 'Hors connexion · $pending $operations partiront au retour du réseau';
    return Semantics(
      liveRegion: true,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: KColors.ocreClair,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(
              online ? Icons.sync_rounded : Icons.cloud_off_rounded,
              size: 18,
              color: KColors.encre,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(text, style: KText.sans(13, weight: 600, color: KColors.encre)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Points du code secret.
class PinDots extends StatelessWidget {
  const PinDots({
    super.key,
    required this.filled,
    this.length = 4,
    this.dark = false,
  });

  final int filled;
  final int length;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final color = dark ? KColors.sable : KColors.baobab;
    return Semantics(
      label: '$filled chiffres sur $length',
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < length; i++) ...[
            if (i > 0) const SizedBox(width: 18),
            AnimatedContainer(
              duration: const Duration(milliseconds: 120),
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: i < filled ? color : Colors.transparent,
                border: Border.all(color: color, width: 2),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Lignes « libellé : valeur » d'un reçu ou d'un détail.
class KInfoRow extends StatelessWidget {
  const KInfoRow({
    super.key,
    required this.label,
    required this.value,
    this.divider = true,
    this.bold = false,
  });

  final String label;
  final String value;
  final bool divider;
  final bool bold;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          border: divider
              ? const Border(bottom: BorderSide(color: KColors.ligneDouce))
              : null,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 2,
              child: Text(label, style: KText.sans(14, color: KColors.encreDouce)),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 3,
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: KText.sans(14, weight: bold ? 800 : 600, color: KColors.encre, tabular: true),
              ),
            ),
          ],
        ),
      );
}

void showKSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
