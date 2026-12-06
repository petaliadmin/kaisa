import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/fake/fake_auth_repository.dart';
import '../data/fake/fake_operations_repository.dart';
import '../data/fake/fake_payment_gateway.dart';
import '../data/fake/seed.dart';
import '../domain/models.dart';
import '../domain/repositories.dart';

/// Point unique de branchement des sources de données.
/// Pour passer au vrai back-end : remplacer les implémentations « Fake* »
/// ici (ou via `ProviderScope(overrides: …)`), sans toucher aux écrans.
final operationsRepositoryProvider = Provider<OperationsRepository>((ref) {
  final repo = FakeOperationsRepository(
    seed: buildSeedOperations(DateTime.now()),
  );
  ref.onDispose(repo.dispose);
  return repo;
});

final paymentGatewayProvider = Provider<PaymentGateway>((ref) {
  final gateway = FakePaymentGateway(ref.watch(operationsRepositoryProvider));
  ref.onDispose(gateway.dispose);
  return gateway;
});

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => FakeAuthRepository(),
);

final operationsProvider = StreamProvider<List<Operation>>(
  (ref) => ref.watch(operationsRepositoryProvider).watchOperations(),
);

final isOnlineProvider = StreamProvider<bool>((ref) async* {
  final repo = ref.watch(operationsRepositoryProvider);
  yield repo.isOnline;
  yield* repo.watchOnline();
});

/// Opérations faites hors connexion, pas encore envoyées.
final pendingSyncCountProvider = Provider<int>((ref) {
  final ops = ref.watch(operationsProvider).valueOrNull ?? const [];
  return ops.where((o) => !o.synced).length;
});

final operationByIdProvider = Provider.family<Operation?, String>((ref, id) {
  final ops = ref.watch(operationsProvider).valueOrNull;
  if (ops == null) return null;
  for (final op in ops) {
    if (op.id == id) return op;
  }
  return null;
});

/// Identifiants des opérations déjà annulées par une opération inverse.
final reversedIdsProvider = Provider<Set<String>>((ref) {
  final ops = ref.watch(operationsProvider).valueOrNull ?? const [];
  return {
    for (final op in ops)
      if (op.reversalOfId != null) op.reversalOfId!,
  };
});

class NotificationsController extends Notifier<List<AppNotification>> {
  @override
  List<AppNotification> build() => buildSeedNotifications(DateTime.now());

  void markAllRead() => state = [for (final n in state) n.read()];

  void markRead(String id) =>
      state = [for (final n in state) n.id == id ? n.read() : n];
}

final notificationsProvider =
    NotifierProvider<NotificationsController, List<AppNotification>>(
  NotificationsController.new,
);
