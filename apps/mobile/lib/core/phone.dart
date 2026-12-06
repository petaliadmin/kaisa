/// Numéros mobiles sénégalais (+221), 9 chiffres.
abstract final class SenegalPhone {
  static const countryCode = '+221';

  /// Préfixes mobiles : Expresso (70), Promobile (75), Free (76),
  /// Orange (77, 78).
  static const mobilePrefixes = {'70', '75', '76', '77', '78'};

  static bool isValidLocal(String digits) =>
      RegExp(r'^\d{9}$').hasMatch(digits) &&
      mobilePrefixes.contains(digits.substring(0, 2));

  /// « 774121245 » → « 77 412 12 45 » (fonctionne aussi en cours de saisie).
  static String formatLocal(String digits) {
    final parts = <String>[];
    const cuts = [2, 5, 7, 9];
    var start = 0;
    for (final end in cuts) {
      if (start >= digits.length) break;
      parts.add(digits.substring(start, end > digits.length ? digits.length : end));
      start = end;
    }
    return parts.join(' ');
  }

  static String toE164(String digits) => '$countryCode$digits';

  /// « 77 ••• 12 45 » : affichage masqué d'un bénéficiaire.
  static String masked(String digits) => digits.length == 9
      ? '${digits.substring(0, 2)} ••• ${digits.substring(5, 7)} ${digits.substring(7)}'
      : digits;
}
