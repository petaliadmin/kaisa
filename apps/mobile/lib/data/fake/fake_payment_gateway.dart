import 'dart:async';

import '../../core/ids.dart';
import '../../domain/models.dart';
import '../../domain/repositories.dart';

/// Simule Wave / l'agrégateur : la demande est « payée » automatiquement après
/// [autoPayAfter], comme si le webhook de l'opérateur arrivait.
class FakePaymentGateway implements PaymentGateway {
  FakePaymentGateway(
    this._operations, {
    this.autoPayAfter = const Duration(seconds: 7),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final OperationsRepository _operations;
  final Duration autoPayAfter;
  final DateTime Function() _clock;
  final Map<String, PaymentRequest> _requests = {};
  final Map<String, Timer> _timers = {};
  final StreamController<PaymentRequest> _updates =
      StreamController<PaymentRequest>.broadcast();
  int _counter = 128;

  @override
  Future<PaymentRequest> createRequest({
    required int amount,
    required PaymentMethod method,
    required IncomeType incomeType,
    String? customerName,
  }) async {
    assert(method.isMobileMoney, 'Seul le mobile money passe par une demande.');
    final now = _clock();
    final request = PaymentRequest(
      id: newUuidV7(),
      reference: 'KS-${now.day.toString().padLeft(2, '0')}'
          '${now.month.toString().padLeft(2, '0')}-${(_counter++).toString().padLeft(4, '0')}',
      amount: amount,
      method: method,
      incomeType: incomeType,
      customerName: customerName,
      link: 'kaisa.money/p/${shortCode(4)}',
      createdAt: now,
    );
    _requests[request.id] = request;
    if (_operations.isOnline) {
      _timers[request.id] = Timer(autoPayAfter, () => _markPaid(request.id));
    }
    return request;
  }

  @override
  PaymentRequest? findById(String id) => _requests[id];

  @override
  Stream<PaymentRequest> watch(String id) async* {
    final current = _requests[id];
    if (current != null) yield current;
    yield* _updates.stream.where((r) => r.id == id);
  }

  @override
  Future<void> cancel(String id) async {
    _timers.remove(id)?.cancel();
    final request = _requests[id];
    if (request == null || request.state != PaymentRequestState.enAttente) {
      return;
    }
    _update(request.copyWith(state: PaymentRequestState.annulee));
  }

  @override
  Future<PaymentRequest> declarePaid(String id) async {
    _timers.remove(id)?.cancel();
    final request = _requests[id];
    if (request == null) throw OperationNotFound(id);
    if (request.state == PaymentRequestState.payee) return request;
    final op = await _operations.recordCashIn(
      CashInDraft(
        amount: request.amount,
        method: request.method,
        incomeType: request.incomeType,
        customerName: request.customerName,
        declared: true,
      ),
      // Même clé que le paiement automatique : jamais deux encaissements.
      idempotencyKey: 'payreq-$id',
    );
    return _update(
      request.copyWith(state: PaymentRequestState.payee, operationId: op.id),
    );
  }

  Future<void> _markPaid(String id) async {
    _timers.remove(id);
    final request = _requests[id];
    if (request == null || request.state != PaymentRequestState.enAttente) {
      return;
    }
    final op = await _operations.recordCashIn(
      CashInDraft(
        amount: request.amount,
        method: request.method,
        incomeType: request.incomeType,
        customerName: request.customerName,
        providerReference: 'T_${shortCode(10)}',
      ),
      idempotencyKey: 'payreq-$id',
    );
    _update(
      request.copyWith(state: PaymentRequestState.payee, operationId: op.id),
    );
  }

  PaymentRequest _update(PaymentRequest request) {
    _requests[request.id] = request;
    if (!_updates.isClosed) _updates.add(request);
    return request;
  }

  void dispose() {
    for (final t in _timers.values) {
      t.cancel();
    }
    _updates.close();
  }
}
