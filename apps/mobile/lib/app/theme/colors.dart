import 'package:flutter/painting.dart';

/// Couleurs de la charte Kaïsa (thème clair).
///
/// Règle de la charte : une entrée ou une sortie s'affiche toujours avec son
/// signe et sa flèche, jamais par la couleur seule.
abstract final class KColors {
  static const sable = Color(0xFFF7F2E8);
  static const surface = Color(0xFFFFFDF8);
  static const ligne = Color(0xFFE2D8C8);
  static const ligneDouce = Color(0xFFEFE8DC);
  static const champ = Color(0xFFCFC4B2);
  static const encre = Color(0xFF1E2321);
  static const encreDouce = Color(0xFF5B5F58);
  static const placeholder = Color(0xFFA89C88);

  static const baobab = Color(0xFF1F5C45);
  static const baobabClair = Color(0xFFDCEBE2);
  static const baobabInactif = Color(0xFF8FA79B);
  static const surBaobab = Color(0xFFFFFFFF);

  static const ocre = Color(0xFFC9962B);
  static const ocreClair = Color(0xFFF4E6C4);

  static const entree = Color(0xFF1A6E44);
  static const entreeClair = Color(0xFFDDEFE3);
  static const sortie = Color(0xFFA33D24);
  static const sortieClair = Color(0xFFF6DDD4);
  static const indigo = Color(0xFF3B4C8A);
  static const indigoClair = Color(0xFFE1E5F2);

  // Voiles blancs posés sur un aplat baobab.
  static const voile10 = Color(0x1AFFFFFF);
  static const voile12 = Color(0x1FFFFFFF);
  static const voile18 = Color(0x2EFFFFFF);

  // Couleurs des opérateurs (pastilles uniquement, jamais pour du texte).
  static const wave = Color(0xFF3B9BE0);
  static const orangeMoney = Color(0xFFE8730C);
  static const freeMoney = Color(0xFFC0262D);
  static const gris = Color(0xFF5B5F58);

  static const ombreCarte = [
    BoxShadow(color: Color(0x0F1E2321), offset: Offset(0, 1), blurRadius: 2),
    BoxShadow(color: Color(0x0F1E2321), offset: Offset(0, 4), blurRadius: 12),
  ];
}
