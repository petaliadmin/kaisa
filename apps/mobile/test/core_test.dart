import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:kaisa_mobile/core/dates.dart';
import 'package:kaisa_mobile/core/ids.dart';
import 'package:kaisa_mobile/core/money.dart';
import 'package:kaisa_mobile/core/phone.dart';

void main() {
  group('Montants', () {
    test('séparateur de milliers insécable et suffixe F', () {
      expect(formatFcfa(15000), '15${kNbsp}000${kNbsp}F');
      expect(formatFcfa(0), '0${kNbsp}F');
      expect(formatFcfa(1240000), '1${kNbsp}240${kNbsp}000${kNbsp}F');
    });

    test('signe moins typographique pour les négatifs', () {
      expect(formatFcfa(-8000), '$kMinus${kNbsp}8${kNbsp}000${kNbsp}F');
    });

    test('montants signés : + pour une entrée, − pour une sortie', () {
      expect(formatSigned(15000, isEntry: true), '+${kNbsp}15${kNbsp}000${kNbsp}F');
      expect(formatSigned(8000, isEntry: false), '$kMinus${kNbsp}8${kNbsp}000${kNbsp}F');
    });

    test('saisie au pavé : zéro initial, 000, plafond de 9 chiffres', () {
      expect(appendDigits('0', '5'), '5');
      expect(appendDigits('0', '000'), '0');
      expect(appendDigits('15', '000'), '15000');
      expect(appendDigits('123456789', '1'), '123456789');
      expect(appendDigits('1234567', '000'), '1234567');
      expect(removeLastDigit('15000'), '1500');
      expect(removeLastDigit('5'), '0');
    });
  });

  group('Téléphone sénégalais', () {
    test('préfixes mobiles valides', () {
      expect(SenegalPhone.isValidLocal('774121245'), isTrue);
      expect(SenegalPhone.isValidLocal('701234567'), isTrue);
      expect(SenegalPhone.isValidLocal('331234567'), isFalse, reason: 'fixe');
      expect(SenegalPhone.isValidLocal('77412124'), isFalse, reason: 'trop court');
      expect(SenegalPhone.isValidLocal('77412124a'), isFalse);
    });

    test('mise en forme 2-3-2-2, y compris en cours de saisie', () {
      expect(SenegalPhone.formatLocal('774121245'), '77 412 12 45');
      expect(SenegalPhone.formatLocal('7741'), '77 41');
      expect(SenegalPhone.toE164('774121245'), '+221774121245');
      expect(SenegalPhone.masked('774121245'), '77 ••• 12 45');
    });
  });

  group('UUIDv7', () {
    test('format, version 7 et variante RFC', () {
      final id = newUuidV7(random: Random(1));
      expect(
        RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-7[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$').hasMatch(id),
        isTrue,
        reason: id,
      );
    });

    test('triés dans le temps', () {
      final a = newUuidV7(now: DateTime(2026, 12, 6, 10));
      final b = newUuidV7(now: DateTime(2026, 12, 6, 11));
      expect(a.compareTo(b), lessThan(0));
    });
  });

  group('Dates', () {
    final now = DateTime(2026, 12, 6, 15, 0); // dimanche
    test("aujourd'hui, hier, puis jour nommé", () {
      expect(formatDayLabel(DateTime(2026, 12, 6, 9), now), "Aujourd'hui");
      expect(formatDayLabel(DateTime(2026, 12, 5, 9), now), 'Hier');
      expect(formatDayLabel(DateTime(2026, 12, 4, 9), now), 'Vendredi 4 déc.');
    });

    test('date longue', () {
      expect(formatLongDateTime(DateTime(2026, 12, 6, 14, 12)), 'Dimanche 6 déc. 2026 à 14:12');
    });
  });
}
