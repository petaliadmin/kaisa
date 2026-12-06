import 'dart:ui' show FontFeature, FontVariation;

import 'package:flutter/painting.dart';

/// Styles de texte de la charte.
///
/// Les polices sont variables : on fixe à la fois [FontWeight] et l'axe `wght`
/// pour que la graisse soit juste sur tous les moteurs de rendu Android.
abstract final class KText {
  static const _display = 'Manrope';
  static const _sans = 'PlusJakartaSans';

  static FontWeight _weight(int w) => FontWeight.values[(w ~/ 100) - 1];

  /// Manrope : titres, montants, logo. Chiffres à chasse fixe.
  static TextStyle display(
    double size, {
    int weight = 800,
    Color? color,
    double? height,
    double? letterSpacing,
  }) =>
      TextStyle(
        fontFamily: _display,
        fontSize: size,
        fontWeight: _weight(weight),
        fontVariations: [FontVariation('wght', weight.toDouble())],
        fontFeatures: const [FontFeature.tabularFigures()],
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );

  /// Plus Jakarta Sans : toute l'interface.
  static TextStyle sans(
    double size, {
    int weight = 400,
    Color? color,
    double? height,
    bool tabular = false,
  }) =>
      TextStyle(
        fontFamily: _sans,
        fontSize: size,
        fontWeight: _weight(weight),
        fontVariations: [FontVariation('wght', weight.toDouble())],
        fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
        color: color,
        height: height,
      );

  static TextStyle get titre1 => display(28, height: 34 / 28);
  static TextStyle get titre2 => display(22, height: 28 / 22);
  static TextStyle get titreEcran => display(20);
  static TextStyle get section => display(18);
  static TextStyle get montantXl => display(34, height: 40 / 34);
  static TextStyle get montant => display(18, height: 24 / 18);
  static TextStyle get corps => sans(16, height: 1.5);
  static TextStyle get libelle => sans(14, weight: 600, height: 20 / 14);
  static TextStyle get legende => sans(13, height: 18 / 13);
}
