import 'package:flutter/material.dart';

import '../../app/theme/colors.dart';

/// Logo « K-pièce » dessiné en vectoriel (aucune image à charger).
class KaisaLogo extends StatelessWidget {
  const KaisaLogo({super.key, this.size = 36, this.inverse = false});

  final double size;

  /// Version claire posée sur un aplat baobab.
  final bool inverse;

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Kaïsa',
        image: true,
        child: CustomPaint(
          size: Size.square(size),
          painter: _LogoPainter(
            tile: inverse ? KColors.sable : KColors.baobab,
            ink: inverse ? KColors.baobab : KColors.sable,
          ),
        ),
      );
}

class _LogoPainter extends CustomPainter {
  const _LogoPainter({required this.tile, required this.ink});

  final Color tile;
  final Color ink;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 64, size.height / 64);
    final paint = Paint()..isAntiAlias = true;

    paint.color = tile;
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(0, 0, 64, 64), const Radius.circular(16)),
      paint,
    );

    paint.color = ink;
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(14, 13, 9, 38), const Radius.circular(4.5)),
      paint,
    );

    // Quart de pièce ocre (haut) et quart de pièce clair (bas).
    paint.color = KColors.ocre;
    canvas.drawPath(
      Path()
        ..moveTo(50, 13)
        ..lineTo(50, 31)
        ..arcToPoint(const Offset(32, 13), radius: const Radius.circular(18))
        ..close(),
      paint,
    );

    paint.color = ink;
    canvas.drawPath(
      Path()
        ..moveTo(50, 51)
        ..lineTo(32, 51)
        ..arcToPoint(const Offset(50, 33), radius: const Radius.circular(18))
        ..close(),
      paint,
    );
  }

  @override
  bool shouldRepaint(_LogoPainter old) => old.tile != tile || old.ink != ink;
}
