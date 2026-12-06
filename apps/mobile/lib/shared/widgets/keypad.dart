import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme/colors.dart';
import '../../app/theme/typography.dart';

/// Pavé numérique de la charte : grosses touches (≥ 48 px), retour haptique.
/// Sert aux montants, au numéro de téléphone, au code SMS et au code secret.
class Keypad extends StatelessWidget {
  const Keypad({
    super.key,
    required this.onDigit,
    required this.onDelete,
    this.extraKey,
    this.bottomLeft,
    this.dark = false,
    this.keyHeight = 58,
    this.gap = 6,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onDelete;

  /// Touche en bas à gauche (« 000 » pour les montants).
  final String? extraKey;

  /// Widget en bas à gauche à la place d'[extraKey] (ex. empreinte).
  final Widget? bottomLeft;

  /// Version sur aplat baobab (déverrouillage).
  final bool dark;
  final double keyHeight;
  final double gap;

  @override
  Widget build(BuildContext context) {
    Widget digit(String d) => _Key(
          label: d,
          semanticLabel: d,
          dark: dark,
          height: keyHeight,
          onTap: () => onDigit(d),
        );

    final left = bottomLeft ??
        (extraKey != null
            ? _Key(
                label: extraKey!,
                semanticLabel: extraKey!,
                dark: dark,
                height: keyHeight,
                onTap: () => onDigit(extraKey!),
              )
            : SizedBox(height: keyHeight));

    final rows = <List<Widget>>[
      [digit('1'), digit('2'), digit('3')],
      [digit('4'), digit('5'), digit('6')],
      [digit('7'), digit('8'), digit('9')],
      [
        left,
        digit('0'),
        _Key(
          icon: Icons.backspace_outlined,
          semanticLabel: 'Effacer',
          dark: dark,
          height: keyHeight,
          transparent: true,
          onTap: onDelete,
        ),
      ],
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var r = 0; r < rows.length; r++) ...[
          if (r > 0) SizedBox(height: gap),
          Row(
            children: [
              for (var c = 0; c < rows[r].length; c++) ...[
                if (c > 0) SizedBox(width: dark ? gap * 3 : gap),
                Expanded(child: rows[r][c]),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({
    required this.semanticLabel,
    required this.dark,
    required this.height,
    required this.onTap,
    this.label,
    this.icon,
    this.transparent = false,
  });

  final String? label;
  final IconData? icon;
  final String semanticLabel;
  final bool dark;
  final double height;
  final VoidCallback onTap;
  final bool transparent;

  @override
  Widget build(BuildContext context) {
    final fg = dark ? KColors.surBaobab : KColors.encre;
    final bg = transparent
        ? Colors.transparent
        : (dark ? KColors.voile10 : KColors.surface);
    final radius = BorderRadius.circular(dark ? 999 : 14);

    return Semantics(
      button: true,
      label: semanticLabel,
      excludeSemantics: true,
      child: Material(
        color: bg,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          child: SizedBox(
            height: height,
            child: Center(
              child: icon != null
                  ? Icon(icon, color: fg, size: 24)
                  : Text(
                      label!,
                      style: KText.display(label!.length > 1 ? 20 : 24, weight: 700, color: fg),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
