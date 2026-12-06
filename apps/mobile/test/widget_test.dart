import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kaisa_mobile/app/router.dart';
import 'package:kaisa_mobile/features/session/session_controller.dart';
import 'package:kaisa_mobile/shared/widgets/keypad.dart';

void main() {
  group('Pavé numérique', () {
    testWidgets('transmet les chiffres, « 000 » et l’effacement', (tester) async {
      final typed = <String>[];
      var deletes = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Keypad(
              extraKey: '000',
              onDigit: typed.add,
              onDelete: () => deletes++,
            ),
          ),
        ),
      );

      await tester.tap(find.text('7'));
      await tester.tap(find.text('000'));
      await tester.tap(find.bySemanticsLabel('Effacer'));
      await tester.pump();

      expect(typed, ['7', '000']);
      expect(deletes, 1);
    });
  });

  group('Redirections de session', () {
    test('sans compte : seules les pages publiques sont accessibles', () {
      expect(sessionRedirect(SessionStage.noAccount, Routes.home), Routes.intro);
      expect(sessionRedirect(SessionStage.noAccount, Routes.phone), isNull);
      expect(sessionRedirect(SessionStage.noAccount, Routes.unlock), Routes.intro);
    });

    test('verrouillé : tout passe par le code secret, sauf « code oublié »', () {
      expect(sessionRedirect(SessionStage.locked, Routes.home), Routes.unlock);
      expect(sessionRedirect(SessionStage.locked, Routes.cashIn), Routes.unlock);
      expect(sessionRedirect(SessionStage.locked, Routes.unlock), isNull);
      expect(sessionRedirect(SessionStage.locked, Routes.phone), isNull);
    });

    test('déverrouillé : retour à l’accueil depuis les pages publiques', () {
      expect(sessionRedirect(SessionStage.unlocked, Routes.unlock), Routes.home);
      expect(sessionRedirect(SessionStage.unlocked, Routes.intro), Routes.home);
      expect(sessionRedirect(SessionStage.unlocked, Routes.cashIn), isNull);
    });
  });
}
