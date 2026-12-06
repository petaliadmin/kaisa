/// Montants en francs CFA (XOF) : toujours des entiers, jamais de décimales.
library;

/// Espace insécable : un montant ne se coupe jamais en fin de ligne.
const String kNbsp = ' ';

/// Vrai signe moins (U+2212), plus lisible que le tiret.
const String kMinus = '−';

/// Plafond de saisie : 999 999 999 F.
const int kMaxAmountDigits = 9;

/// « 15000 » → « 15 000 » (séparateur : espace insécable).
String groupDigits(int value) {
  final digits = value.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(kNbsp);
    buffer.write(digits[i]);
  }
  return buffer.toString();
}

/// « 15000 » → « 15 000 F » ; « -8000 » → « − 8 000 F ».
String formatFcfa(int amount) {
  final sign = amount < 0 ? '$kMinus$kNbsp' : '';
  return '$sign${groupDigits(amount)}${kNbsp}F';
}

/// Montant signé d'une entrée (+) ou d'une sortie (−).
String formatSigned(int amount, {required bool isEntry}) =>
    '${isEntry ? '+' : kMinus}$kNbsp${formatFcfa(amount.abs())}';

/// Ajoute un chiffre (ou « 000 ») à une saisie au pavé numérique.
/// Renvoie la saisie inchangée si le plafond serait dépassé.
String appendDigits(String current, String key) {
  final base = current == '0' ? '' : current;
  final next = '$base$key';
  if (next.length > kMaxAmountDigits) return current;
  final trimmed = next.replaceFirst(RegExp(r'^0+'), '');
  return trimmed.isEmpty ? '0' : trimmed;
}

/// Retire le dernier chiffre d'une saisie.
String removeLastDigit(String current) =>
    current.length <= 1 ? '0' : current.substring(0, current.length - 1);

int parseAmount(String digits) => int.tryParse(digits) ?? 0;
