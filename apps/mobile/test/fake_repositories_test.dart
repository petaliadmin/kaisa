import 'package:flutter_test/flutter_test.dart';
import 'package:kaisa_mobile/data/fake/fake_operations_repository.dart';
import 'package:kaisa_mobile/data/fake/fake_payment_gateway.dart';
import 'package:kaisa_mobile/data/fake/seed.dart';
import 'package:kaisa_mobile/domain/models.dart';
import 'package:kaisa_mobile/domain/summaries.dart';

FakeOperationsRepository _repo({List<Operation> seed = const []}) => FakeOperationsRepository(
      seed: seed,
      latency: Duration.zero,
      syncDelay: Duration.zero,
      clock: () => DateTime(2026, 12, 6, 15),
    );

void main() {
  group('Encaissement', () {
    test('espèces : confirmé, avec numéro de reçu', () async {
      final repo = _repo();
      final op = await repo.recordCashIn(
        const CashInDraft(amount: 15000, method: PaymentMethod.especes),
        idempotencyKey: 'k1',
      );
      expect(op.kind, OperationKind.entree);
      expect(op.status, OperationStatus.confirmee);
      expect(op.receiptNumber, isNotNull);
      expect(op.title, 'Vente comptoir');
      expect(op.accountingLabel, 'Ventes de marchandises');
    });

    test('idempotent : un double appui ne crée qu’une opération', () async {
      final repo = _repo();
      const draft = CashInDraft(amount: 5000, method: PaymentMethod.especes);
      final results = await Future.wait([
        repo.recordCashIn(draft, idempotencyKey: 'same'),
        repo.recordCashIn(draft, idempotencyKey: 'same'),
      ]);
      expect(results[0].id, results[1].id);
      final ops = await repo.watchOperations().first;
      expect(ops, hasLength(1));
    });

    test('carte et virement restent « à confirmer »', () async {
      final repo = _repo();
      final op = await repo.recordCashIn(
        const CashInDraft(amount: 20000, method: PaymentMethod.virement),
        idempotencyKey: 'k2',
      );
      expect(op.status, OperationStatus.aConfirmer);
    });
  });

  group('Dépense', () {
    test('au-delà de 50 000 F : à valider, hors solde', () async {
      final repo = _repo();
      final op = await repo.recordCashOut(
        const CashOutDraft(amount: 65000, method: PaymentMethod.especes, category: ExpenseCategory.autre),
        idempotencyKey: 'd1',
      );
      expect(op.status, OperationStatus.aValider);
      expect(op.countsInBalance, isFalse);
    });

    test('50 000 F pile : enregistrée directement', () async {
      final repo = _repo();
      final op = await repo.recordCashOut(
        const CashOutDraft(amount: 50000, method: PaymentMethod.wave, category: ExpenseCategory.marchandise),
        idempotencyKey: 'd2',
      );
      expect(op.status, OperationStatus.confirmee);
    });
  });

  group('Grand livre immuable', () {
    test("l'annulation crée une opération inverse sans toucher l'originale", () async {
      final repo = _repo();
      final original = await repo.recordCashIn(
        const CashInDraft(amount: 15000, method: PaymentMethod.especes),
        idempotencyKey: 'a',
      );
      final reversal = await repo.reverse(original.id, reason: 'Erreur de saisie', idempotencyKey: 'r');

      expect(reversal.kind, OperationKind.sortie);
      expect(reversal.amount, 15000);
      expect(reversal.reversalOfId, original.id);
      expect(reversal.note, 'Erreur de saisie');

      final ops = await repo.watchOperations().first;
      expect(ops, hasLength(2));
      final stillThere = ops.firstWhere((o) => o.id == original.id);
      expect(stillThere.amount, 15000);
      expect(totalsForDay(ops, DateTime(2026, 12, 6)).net, 0);
    });

    test('on ne peut annuler ni deux fois, ni une annulation', () async {
      final repo = _repo();
      final original = await repo.recordCashIn(
        const CashInDraft(amount: 1000, method: PaymentMethod.especes),
        idempotencyKey: 'a',
      );
      final reversal = await repo.reverse(original.id, reason: 'x', idempotencyKey: 'r1');
      expect(
        () => repo.reverse(original.id, reason: 'x', idempotencyKey: 'r2'),
        throwsA(isA<ReversalNotAllowed>()),
      );
      expect(
        () => repo.reverse(reversal.id, reason: 'x', idempotencyKey: 'r3'),
        throwsA(isA<ReversalNotAllowed>()),
      );
    });
  });

  group('Hors connexion', () {
    test('les opérations attendent le réseau puis partent', () async {
      final repo = _repo();
      await repo.setOnline(false);
      final op = await repo.recordCashIn(
        const CashInDraft(amount: 3000, method: PaymentMethod.especes),
        idempotencyKey: 'off',
      );
      expect(op.synced, isFalse);

      await repo.setOnline(true);
      final ops = await repo.watchOperations().first;
      expect(ops.single.synced, isTrue);
    });
  });

  group('Paiement mobile money', () {
    test('le paiement automatique et la déclaration ne créent qu’un encaissement', () async {
      final repo = _repo();
      final gateway = FakePaymentGateway(repo, autoPayAfter: const Duration(hours: 1));
      final request = await gateway.createRequest(
        amount: 15000,
        method: PaymentMethod.wave,
        incomeType: IncomeType.vente,
      );
      final declared = await gateway.declarePaid(request.id);
      final again = await gateway.declarePaid(request.id);

      expect(declared.state, PaymentRequestState.payee);
      expect(again.operationId, declared.operationId);
      final ops = await repo.watchOperations().first;
      expect(ops, hasLength(1));
      expect(ops.single.status, OperationStatus.aConfirmer);
      gateway.dispose();
    });
  });

  group('Données de démonstration', () {
    test("reprennent les totaux de la maquette d'accueil", () {
      final now = DateTime(2026, 12, 6, 20);
      final ops = buildSeedOperations(now);
      final today = totalsForDay(ops, now);
      expect(today.entrees, 312000);
      expect(today.sorties, 63500, reason: 'la dépense à valider ne compte pas');
      expect(today.net, 248500);
      final yesterday = totalsForDay(ops, DateTime(2026, 12, 5));
      expect(yesterday.net, 197000);
    });

    test('rapport de la semaine : 7 barres et dépenses classées', () {
      final now = DateTime(2026, 12, 6, 20);
      final report = buildReport(buildSeedOperations(now), ReportPeriod.semaine, now);
      expect(report.lastSevenDays, hasLength(7));
      expect(report.topExpenses.first.label, 'Marchandise');
      expect(report.topExpenses.first.ratio, 1.0);
    });
  });
}
