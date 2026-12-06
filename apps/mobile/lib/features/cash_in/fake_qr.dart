import 'package:flutter/material.dart';

import '../../app/theme/colors.dart';

/// Faux QR code (démo) : motif stable dérivé du texte, avec les trois repères
/// d'angle. En production, le QR vient de l'API Wave / de l'agrégateur.
class FakeQr extends StatelessWidget {
  const FakeQr({super.key, required this.data, this.size = 220});

  final String data;
  final double size;

  @override
  Widget build(BuildContext context) => Semantics(
        label: 'Code QR de paiement (démonstration)',
        image: true,
        child: CustomPaint(size: Size.square(size), painter: _QrPainter(data)),
      );
}

class _QrPainter extends CustomPainter {
  _QrPainter(this.data);

  final String data;
  static const _cells = 25;

  bool _bit(int x, int y) {
    var h = 0x811C9DC5;
    for (final c in '$data:$x:$y'.codeUnits) {
      h = ((h ^ c) * 0x01000193) & 0xFFFFFFFF;
    }
    return h & 1 == 1;
  }

  bool _inFinder(int x, int y) {
    bool box(int ox, int oy) => x >= ox && x < ox + 7 && y >= oy && y < oy + 7;
    return box(0, 0) || box(_cells - 7, 0) || box(0, _cells - 7);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / _cells;
    final ink = Paint()..color = KColors.encre;

    for (var y = 0; y < _cells; y++) {
      for (var x = 0; x < _cells; x++) {
        if (_inFinder(x, y)) continue;
        if (_bit(x, y)) {
          canvas.drawRect(Rect.fromLTWH(x * cell, y * cell, cell, cell), ink);
        }
      }
    }

    void finder(int ox, int oy) {
      final outer = Rect.fromLTWH(ox * cell, oy * cell, 7 * cell, 7 * cell);
      canvas.drawRect(outer, ink);
      canvas.drawRect(outer.deflate(cell), Paint()..color = KColors.surface);
      canvas.drawRect(outer.deflate(cell * 2), ink);
    }

    finder(0, 0);
    finder(_cells - 7, 0);
    finder(0, _cells - 7);

    // Logo Kaïsa au centre, comme sur les QR marchands.
    final center = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: cell * 5,
      height: cell * 5,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(center.inflate(cell * 0.5), Radius.circular(cell)),
      Paint()..color = KColors.surface,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(center, Radius.circular(cell)),
      Paint()..color = KColors.baobab,
    );
  }

  @override
  bool shouldRepaint(_QrPainter old) => old.data != data;
}
