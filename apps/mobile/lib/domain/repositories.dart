import 'models.dart';

/// Contrats des sources de données. L'app ne connaît que ces interfaces :
/// aujourd'hui des implémentations fictives en mémoire, demain la base locale
/// (Drift) synchronisée avec l'API Kaïsa.
abstract interface class OperationsRepository {
  /// Émet la liste complète, la plus récente en premier, à chaque changement.
  Stream<List<Operation>> watchOperations();

  Future<Operation?> findById(String id);

  /// Idempotent : la même [idempotencyKey] renvoie la même opération.
  Future<Operation> recordCashIn(
    CashInDraft draft, {
    required String idempotencyKey,
  });

  /// Au-delà du seuil de validation, la dépense part en « À valider ».
  Future<Operation> recordCashOut(
    CashOutDraft draft, {
    required String idempotencyKey,
  });

  /// Crée l'opération inverse. L'opération d'origine n'est jamais modifiée.
  Future<Operation> reverse(
    String operationId, {
    required String reason,
    required String idempotencyKey,
  });

  bool get isOnline;
  Stream<bool> watchOnline();

  /// Simule la perte / le retour du réseau (démo hors connexion).
  Future<void> setOnline(bool online);
}

abstract interface class PaymentGateway {
  Future<PaymentRequest> createRequest({
    required int amount,
    required PaymentMethod method,
    required IncomeType incomeType,
    String? customerName,
  });

  PaymentRequest? findById(String id);
  Stream<PaymentRequest> watch(String id);
  Future<void> cancel(String id);

  /// Le client a payé sur le numéro du marchand : opération « à confirmer ».
  Future<PaymentRequest> declarePaid(String id);
}

abstract interface class AuthRepository {
  Future<void> requestOtp(String phoneE164, OtpChannel channel);
  Future<bool> verifyOtp(String phoneE164, String code);
}

abstract final class BusinessRules {
  /// Au-delà, une dépense doit être validée par le gérant.
  static const int expenseValidationThreshold = 50000;
}
