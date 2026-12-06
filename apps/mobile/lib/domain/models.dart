/// Modèles métier de Kaïsa : purs, sans dépendance Flutter.
library;

enum OperationKind {
  entree,
  sortie;

  bool get isEntree => this == entree;
  OperationKind get inverse => isEntree ? sortie : entree;
}

enum PaymentMethod {
  especes('Espèces'),
  wave('Wave'),
  orangeMoney('Orange Money'),
  freeMoney('Free Money'),
  carte('Carte'),
  virement('Virement');

  const PaymentMethod(this.label);
  final String label;

  /// Paiement initié chez un opérateur (QR / lien) et confirmé par webhook.
  bool get isMobileMoney =>
      this == wave || this == orangeMoney || this == freeMoney;
}

/// Statut métier d'une opération. La synchronisation est suivie à part
/// ([Operation.synced]) : une opération confirmée peut attendre le réseau.
enum OperationStatus {
  confirmee('Confirmée'),
  aConfirmer('À confirmer'),
  aValider('À valider par le gérant');

  const OperationStatus(this.label);
  final String label;
}

enum IncomeType {
  vente('Vente', 'Ventes de marchandises'),
  acompte('Acompte', 'Avances reçues des clients'),
  facture('Facture', 'Règlements clients'),
  cotisation('Cotisation', 'Cotisations reçues'),
  autre('Autre', 'Autres produits');

  const IncomeType(this.label, this.accountingLabel);
  final String label;
  final String accountingLabel;
}

enum ExpenseCategory {
  transport('Transport', 'Transports'),
  marchandise('Marchandise', 'Achats de marchandises'),
  salaire('Salaire', 'Rémunérations du personnel'),
  loyer('Loyer', 'Locations'),
  energie('Senelec, eau', 'Eau et électricité'),
  credit('Crédit tél.', 'Frais de télécommunications'),
  fournitures('Fournitures', 'Fournitures'),
  autre('Autre', 'Autres charges');

  const ExpenseCategory(this.label, this.accountingLabel);
  final String label;
  final String accountingLabel;
}

/// Une opération de caisse. Immuable : une correction se fait par une
/// opération inverse ([reversalOfId]), jamais par modification.
class Operation {
  const Operation({
    required this.id,
    required this.kind,
    required this.amount,
    required this.method,
    required this.title,
    required this.createdAt,
    required this.status,
    required this.recordedBy,
    required this.accountingLabel,
    this.synced = true,
    this.counterparty,
    this.category,
    this.incomeType,
    this.receiptNumber,
    this.providerReference,
    this.reversalOfId,
    this.hasProofPhoto = false,
    this.note,
  }) : assert(amount > 0, 'Un montant est toujours positif ; le sens est porté par kind.');

  final String id;
  final OperationKind kind;

  /// En francs CFA, toujours > 0.
  final int amount;
  final PaymentMethod method;
  final String title;
  final DateTime createdAt;
  final OperationStatus status;
  final String recordedBy;
  final String accountingLabel;

  /// Faux tant que l'opération n'a pas été envoyée au serveur.
  final bool synced;
  final String? counterparty;
  final ExpenseCategory? category;
  final IncomeType? incomeType;
  final String? receiptNumber;
  final String? providerReference;
  final String? reversalOfId;
  final bool hasProofPhoto;
  final String? note;

  bool get isReversal => reversalOfId != null;

  /// Montant signé : positif pour une entrée, négatif pour une sortie.
  int get signedAmount => kind.isEntree ? amount : -amount;

  /// Compte dans les soldes : une dépense en attente de validation n'est pas
  /// encore sortie de la caisse.
  bool get countsInBalance => status != OperationStatus.aValider;

  Operation markSynced() => Operation(
        id: id,
        kind: kind,
        amount: amount,
        method: method,
        title: title,
        createdAt: createdAt,
        status: status,
        recordedBy: recordedBy,
        accountingLabel: accountingLabel,
        synced: true,
        counterparty: counterparty,
        category: category,
        incomeType: incomeType,
        receiptNumber: receiptNumber,
        providerReference: providerReference,
        reversalOfId: reversalOfId,
        hasProofPhoto: hasProofPhoto,
        note: note,
      );
}

class CashInDraft {
  const CashInDraft({
    required this.amount,
    required this.method,
    this.incomeType = IncomeType.vente,
    this.customerName,
    this.providerReference,
    this.declared = false,
  });

  final int amount;
  final PaymentMethod method;
  final IncomeType incomeType;
  final String? customerName;

  /// Référence opérateur reçue par webhook (paiement confirmé).
  final String? providerReference;

  /// Paiement déclaré par le caissier, à rapprocher du relevé.
  final bool declared;
}

class CashOutDraft {
  const CashOutDraft({
    required this.amount,
    required this.method,
    required this.category,
    this.payee,
    this.hasProofPhoto = false,
  });

  final int amount;
  final PaymentMethod method;
  final ExpenseCategory category;
  final String? payee;
  final bool hasProofPhoto;
}

enum StructureType { commerce, pme, association, etablissement }

enum OtpChannel { sms, whatsapp }

enum AppLanguage { fr, wo }

enum TeamRole {
  gerant('Gérant'),
  responsable('Responsable'),
  caissier('Caissier'),
  comptable('Comptable');

  const TeamRole(this.label);
  final String label;
}

class UserProfile {
  const UserProfile({
    required this.phone,
    required this.structureName,
    required this.structureType,
    required this.role,
    this.displayName,
    this.city,
    this.ninea,
    this.paymentMethods = const {PaymentMethod.especes},
  });

  final String? displayName;
  final String phone;
  final String structureName;
  final StructureType structureType;
  final TeamRole role;
  final String? city;
  final String? ninea;
  final Set<PaymentMethod> paymentMethods;

  String get firstName => displayName?.split(' ').first ?? '';
}

enum NotificationKind { validation, retard, paiementRecu, programme, synchro }

class AppNotification {
  const AppNotification({
    required this.id,
    required this.kind,
    required this.title,
    required this.text,
    required this.createdAt,
    required this.route,
    this.unread = false,
    this.actionRequired = false,
  });

  final String id;
  final NotificationKind kind;
  final String title;
  final String text;
  final DateTime createdAt;
  final String route;
  final bool unread;
  final bool actionRequired;

  AppNotification read() => AppNotification(
        id: id,
        kind: kind,
        title: title,
        text: text,
        createdAt: createdAt,
        route: route,
        actionRequired: actionRequired,
      );
}

enum PaymentRequestState { enAttente, payee, annulee }

/// Demande de paiement mobile money (QR + lien). L'argent va directement sur
/// le compte du marchand : Kaïsa ne détient jamais les fonds.
class PaymentRequest {
  const PaymentRequest({
    required this.id,
    required this.reference,
    required this.amount,
    required this.method,
    required this.incomeType,
    required this.link,
    required this.createdAt,
    this.customerName,
    this.state = PaymentRequestState.enAttente,
    this.operationId,
  });

  final String id;
  final String reference;
  final int amount;
  final PaymentMethod method;
  final IncomeType incomeType;
  final String link;
  final DateTime createdAt;
  final String? customerName;
  final PaymentRequestState state;
  final String? operationId;

  PaymentRequest copyWith({PaymentRequestState? state, String? operationId}) =>
      PaymentRequest(
        id: id,
        reference: reference,
        amount: amount,
        method: method,
        incomeType: incomeType,
        link: link,
        createdAt: createdAt,
        customerName: customerName,
        state: state ?? this.state,
        operationId: operationId ?? this.operationId,
      );
}

class OperationNotFound implements Exception {
  const OperationNotFound(this.id);
  final String id;
  @override
  String toString() => 'Opération introuvable : $id';
}

class ReversalNotAllowed implements Exception {
  const ReversalNotAllowed(this.message);
  final String message;
  @override
  String toString() => message;
}
