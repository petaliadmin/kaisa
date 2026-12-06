import 'dart:async';

import '../../core/ids.dart';
import '../../domain/models.dart';
import '../../domain/repositories.dart';

/// Dépôt d'opérations en mémoire. Reproduit les règles du vrai système :
/// idempotence, grand livre immuable (annulation = opération inverse),
/// validation au-delà du seuil, file d'attente hors connexion.
class FakeOperationsRepository implements OperationsRepository {
  FakeOperationsRepository({
    List<Operation> seed = const [],
    this.currentUser = 'Mariama (caisse 1)',
    Duration latency = const Duration(milliseconds: 250),
    Duration syncDelay = const Duration(milliseconds: 1200),
    DateTime Function()? clock,
    int firstReceiptNumber = 129,
  })  : _ops = [...seed]..sort((a, b) => b.createdAt.compareTo(a.createdAt)),
        _latency = latency,
        _syncDelay = syncDelay,
        _clock = clock ?? DateTime.now,
        _nextReceipt = firstReceiptNumber;

  final String currentUser;
  final List<Operation> _ops;
  final Duration _latency;
  final Duration _syncDelay;
  final DateTime Function() _clock;
  final Map<String, Operation> _byIdempotencyKey = {};
  final StreamController<List<Operation>> _changes =
      StreamController<List<Operation>>.broadcast();
  final StreamController<bool> _onlineChanges =
      StreamController<bool>.broadcast();
  bool _online = true;
  int _nextReceipt;

  List<Operation> get _snapshot => List.unmodifiable(_ops);

  void _emit() {
    if (!_changes.isClosed) _changes.add(_snapshot);
  }

  Future<void> _simulateLatency() =>
      _latency == Duration.zero ? Future.value() : Future.delayed(_latency);

  @override
  Stream<List<Operation>> watchOperations() async* {
    yield _snapshot;
    yield* _changes.stream;
  }

  @override
  Future<Operation?> findById(String id) async {
    for (final op in _ops) {
      if (op.id == id) return op;
    }
    return null;
  }

  @override
  Future<Operation> recordCashIn(
    CashInDraft draft, {
    required String idempotencyKey,
  }) async {
    final known = _byIdempotencyKey[idempotencyKey];
    if (known != null) return known;
    await _simulateLatency();
    // Double appui pendant la latence : on renvoie la première opération.
    final raced = _byIdempotencyKey[idempotencyKey];
    if (raced != null) return raced;

    final confirmed = draft.providerReference != null ||
        (draft.method == PaymentMethod.especes && !draft.declared);
    final customer = draft.customerName?.trim();
    final title = (customer != null && customer.isNotEmpty)
        ? '$customer · ${draft.incomeType.label}'
        : (draft.incomeType == IncomeType.vente
            ? 'Vente comptoir'
            : draft.incomeType.label);

    final op = Operation(
      id: newUuidV7(),
      kind: OperationKind.entree,
      amount: draft.amount,
      method: draft.method,
      title: title,
      counterparty: (customer?.isEmpty ?? true) ? null : customer,
      createdAt: _clock(),
      status: confirmed ? OperationStatus.confirmee : OperationStatus.aConfirmer,
      recordedBy: currentUser,
      accountingLabel: draft.incomeType.accountingLabel,
      incomeType: draft.incomeType,
      receiptNumber: (_nextReceipt++).toString().padLeft(5, '0'),
      providerReference: draft.providerReference,
      synced: _online,
    );
    return _store(op, idempotencyKey);
  }

  @override
  Future<Operation> recordCashOut(
    CashOutDraft draft, {
    required String idempotencyKey,
  }) async {
    final known = _byIdempotencyKey[idempotencyKey];
    if (known != null) return known;
    await _simulateLatency();
    final raced = _byIdempotencyKey[idempotencyKey];
    if (raced != null) return raced;

    final payee = draft.payee?.trim();
    final op = Operation(
      id: newUuidV7(),
      kind: OperationKind.sortie,
      amount: draft.amount,
      method: draft.method,
      title: (payee != null && payee.isNotEmpty)
          ? '${draft.category.label} · $payee'
          : draft.category.label,
      counterparty: (payee?.isEmpty ?? true) ? null : payee,
      createdAt: _clock(),
      status: draft.amount > BusinessRules.expenseValidationThreshold
          ? OperationStatus.aValider
          : OperationStatus.confirmee,
      recordedBy: currentUser,
      accountingLabel: draft.category.accountingLabel,
      category: draft.category,
      hasProofPhoto: draft.hasProofPhoto,
      synced: _online,
    );
    return _store(op, idempotencyKey);
  }

  @override
  Future<Operation> reverse(
    String operationId, {
    required String reason,
    required String idempotencyKey,
  }) async {
    final known = _byIdempotencyKey[idempotencyKey];
    if (known != null) return known;

    final original = await findById(operationId);
    if (original == null) throw OperationNotFound(operationId);
    if (original.isReversal) {
      throw const ReversalNotAllowed("Une annulation ne s'annule pas.");
    }
    if (original.status == OperationStatus.aValider) {
      throw const ReversalNotAllowed(
        'Cette dépense attend la validation du gérant : il peut la refuser.',
      );
    }
    if (_ops.any((o) => o.reversalOfId == operationId)) {
      throw const ReversalNotAllowed('Cette opération est déjà annulée.');
    }
    await _simulateLatency();
    final raced = _byIdempotencyKey[idempotencyKey];
    if (raced != null) return raced;

    final op = Operation(
      id: newUuidV7(),
      kind: original.kind.inverse,
      amount: original.amount,
      method: original.method,
      title: 'Annulation · ${original.title}',
      counterparty: original.counterparty,
      createdAt: _clock(),
      status: OperationStatus.confirmee,
      recordedBy: currentUser,
      accountingLabel: original.accountingLabel,
      category: original.category,
      incomeType: original.incomeType,
      reversalOfId: original.id,
      note: reason,
      synced: _online,
    );
    return _store(op, idempotencyKey);
  }

  Operation _store(Operation op, String idempotencyKey) {
    _ops.insert(0, op);
    _byIdempotencyKey[idempotencyKey] = op;
    _emit();
    return op;
  }

  @override
  bool get isOnline => _online;

  @override
  Stream<bool> watchOnline() => _onlineChanges.stream;

  @override
  Future<void> setOnline(bool online) async {
    if (_online == online) return;
    _online = online;
    if (!_onlineChanges.isClosed) _onlineChanges.add(online);
    if (!online) return;
    // Retour du réseau : envoi de la file d'attente, dans l'ordre.
    await Future<void>.delayed(_syncDelay);
    if (!_online) return;
    for (var i = 0; i < _ops.length; i++) {
      if (!_ops[i].synced) _ops[i] = _ops[i].markSynced();
    }
    _emit();
  }

  void dispose() {
    _changes.close();
    _onlineChanges.close();
  }
}
