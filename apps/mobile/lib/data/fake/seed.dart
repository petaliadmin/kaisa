import '../../domain/models.dart';

/// Données de démonstration reprises des maquettes (Boutique Ndiaye & Fils).
/// Les dates sont calculées par rapport à [now] pour que l'app soit toujours
/// « vivante » : opérations d'aujourd'hui, d'hier et de la semaine.
List<Operation> buildSeedOperations(DateTime now) {
  var order = 0;
  var receipt = 100;

  DateTime at(int daysAgo, int hour, int minute) {
    order++;
    final dt = DateTime(now.year, now.month, now.day - daysAgo, hour, minute);
    // Une opération « d'aujourd'hui » ne peut pas être dans le futur.
    return dt.isAfter(now) ? now.subtract(Duration(minutes: 6 * order)) : dt;
  }

  Operation entree(
    String id,
    int daysAgo,
    int hour,
    int minute, {
    required String title,
    required int amount,
    required PaymentMethod method,
    IncomeType type = IncomeType.vente,
    String? counterparty,
    OperationStatus status = OperationStatus.confirmee,
    String? reference,
    String by = 'Mariama (caisse 1)',
    String? receiptNumber,
  }) =>
      Operation(
        id: id,
        kind: OperationKind.entree,
        amount: amount,
        method: method,
        title: title,
        counterparty: counterparty,
        createdAt: at(daysAgo, hour, minute),
        status: status,
        recordedBy: by,
        accountingLabel: type.accountingLabel,
        incomeType: type,
        receiptNumber: receiptNumber ?? (receipt++).toString().padLeft(5, '0'),
        providerReference: reference,
      );

  Operation sortie(
    String id,
    int daysAgo,
    int hour,
    int minute, {
    required String title,
    required int amount,
    required PaymentMethod method,
    required ExpenseCategory category,
    String? counterparty,
    OperationStatus status = OperationStatus.confirmee,
    bool photo = false,
    String by = 'Mariama (caisse 1)',
    String? note,
  }) =>
      Operation(
        id: id,
        kind: OperationKind.sortie,
        amount: amount,
        method: method,
        title: title,
        counterparty: counterparty,
        createdAt: at(daysAgo, hour, minute),
        status: status,
        recordedBy: by,
        accountingLabel: category.accountingLabel,
        category: category,
        hasProofPhoto: photo,
        note: note,
      );

  final ops = <Operation>[
    // Il y a 6 jours → avant-hier : la semaine pour les rapports.
    entree('seed-61', 6, 19, 10, title: 'Ventes comptoir (24)', amount: 160000, method: PaymentMethod.especes),
    entree('seed-62', 6, 15, 2, title: 'Hôtel Teranga · Vente', counterparty: 'Hôtel Teranga', amount: 30000, method: PaymentMethod.wave, reference: 'T_6QW2J8LM0A'),
    sortie('seed-63', 6, 10, 15, title: 'Riz brisé · Sow & Frères', counterparty: 'Sow & Frères', amount: 60000, method: PaymentMethod.orangeMoney, category: ExpenseCategory.marchandise),
    sortie('seed-64', 6, 9, 0, title: 'Woyofal · Senelec', amount: 25000, method: PaymentMethod.orangeMoney, category: ExpenseCategory.energie),
    entree('seed-51', 5, 19, 0, title: 'Ventes comptoir (19)', amount: 150000, method: PaymentMethod.especes),
    sortie('seed-52', 5, 11, 30, title: 'Huile 5 L · Grossiste Tilène', amount: 70000, method: PaymentMethod.especes, category: ExpenseCategory.marchandise, photo: true),
    entree('seed-41', 4, 19, 5, title: 'Ventes comptoir (21)', amount: 140000, method: PaymentMethod.especes),
    entree('seed-42', 4, 12, 40, title: 'Clinique Bel Air · Facture 124', counterparty: 'Clinique Bel Air', amount: 25000, method: PaymentMethod.virement, type: IncomeType.facture),
    sortie('seed-43', 4, 16, 20, title: 'Livraison · Taxi bagages', amount: 15000, method: PaymentMethod.especes, category: ExpenseCategory.transport),
    sortie('seed-44', 4, 9, 45, title: 'Crédit téléphone boutique', amount: 25000, method: PaymentMethod.wave, category: ExpenseCategory.credit),
    entree('seed-31', 3, 18, 50, title: 'Ventes comptoir (15)', amount: 120000, method: PaymentMethod.especes),
    sortie('seed-32', 3, 10, 10, title: 'Sucre et lait · Grossiste', amount: 75000, method: PaymentMethod.especes, category: ExpenseCategory.marchandise),
    sortie('seed-33', 3, 17, 30, title: 'Avance salaire · Khady Diouf', counterparty: 'Khady Diouf', amount: 20000, method: PaymentMethod.freeMoney, category: ExpenseCategory.salaire, note: 'Validé par Ibou'),
    entree('seed-21', 2, 19, 15, title: 'Ventes comptoir (17)', amount: 110000, method: PaymentMethod.especes),
    entree('seed-22', 2, 13, 5, title: 'Sow & Frères · Facture 126', counterparty: 'Sow & Frères', amount: 30000, method: PaymentMethod.wave, type: IncomeType.facture, reference: 'T_2KD9QXW7PM'),
    sortie('seed-23', 2, 9, 30, title: 'Riz brisé · Sow & Frères', counterparty: 'Sow & Frères', amount: 60000, method: PaymentMethod.orangeMoney, category: ExpenseCategory.marchandise),

    // Hier : + 197 000 F (maquette « Opérations »).
    entree('seed-11', 1, 19, 30, title: 'Ventes comptoir (21)', amount: 171500, method: PaymentMethod.especes),
    entree('seed-12', 1, 18, 47, title: 'Fatou Diallo · Acompte', counterparty: 'Fatou Diallo', amount: 30000, method: PaymentMethod.wave, type: IncomeType.acompte, reference: 'T_9ZP3K2MX1Q'),
    sortie('seed-13', 1, 16, 2, title: 'Senelec · Woyofal', amount: 12000, method: PaymentMethod.orangeMoney, category: ExpenseCategory.energie, photo: true),
    entree('seed-14', 1, 11, 20, title: 'Cheikh Ndiaye · Vente', counterparty: 'Cheikh Ndiaye', amount: 7500, method: PaymentMethod.freeMoney, reference: 'FM_77QK2ZP'),

    // Aujourd'hui : entrées + 312 000 F, sorties − 63 500 F (maquette « Accueil »).
    entree('seed-01', 0, 14, 12, title: 'Awa Diop · Vente', counterparty: 'Awa Diop', amount: 15000, method: PaymentMethod.wave, reference: 'T_8F2K1QZ91', receiptNumber: '00128'),
    entree('seed-02', 0, 13, 30, title: 'Facture n° 127 · École Les Pépites', counterparty: 'École Les Pépites', amount: 45000, method: PaymentMethod.orangeMoney, type: IncomeType.facture, status: OperationStatus.aConfirmer),
    sortie('seed-03', 0, 12, 40, title: 'Carburant livraison', amount: 8000, method: PaymentMethod.especes, category: ExpenseCategory.transport, photo: true),
    entree('seed-04', 0, 11, 48, title: 'Restaurant Chez Fatou · Acompte', counterparty: 'Restaurant Chez Fatou', amount: 120000, method: PaymentMethod.wave, type: IncomeType.acompte, reference: 'T_4HN7W2QK8D'),
    entree('seed-05', 0, 11, 0, title: 'Ventes comptoir (12)', amount: 86500, method: PaymentMethod.especes),
    sortie('seed-06', 0, 10, 5, title: 'Avance salaire · Moussa Sarr', counterparty: 'Moussa Sarr', amount: 25000, method: PaymentMethod.wave, category: ExpenseCategory.salaire, note: 'Validé par Ibou'),
    sortie('seed-07', 0, 9, 50, title: 'Réparation frigo · Diallo Froid', counterparty: 'Diallo Froid', amount: 65000, method: PaymentMethod.especes, category: ExpenseCategory.autre, status: OperationStatus.aValider),
    entree('seed-08', 0, 9, 20, title: 'Ventes comptoir (8)', amount: 45500, method: PaymentMethod.especes),
    sortie('seed-09', 0, 8, 45, title: 'Sachets et emballages', amount: 30500, method: PaymentMethod.especes, category: ExpenseCategory.fournitures),
  ];

  ops.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  return ops;
}

List<AppNotification> buildSeedNotifications(DateTime now) => [
      AppNotification(
        id: 'n-1',
        kind: NotificationKind.validation,
        title: 'Validation demandée',
        text: 'Mariama a programmé « Loyer boutique » : 150 000 F le 5 janvier.',
        createdAt: now.subtract(const Duration(minutes: 10)),
        route: '/soon/programmes',
        unread: true,
        actionRequired: true,
      ),
      AppNotification(
        id: 'n-2',
        kind: NotificationKind.retard,
        title: 'Facture en retard',
        text: 'École Les Pépites doit 45 000 F depuis 6 jours.',
        createdAt: now.subtract(const Duration(hours: 3)),
        route: '/soon/factures',
        unread: true,
        actionRequired: true,
      ),
      AppNotification(
        id: 'n-3',
        kind: NotificationKind.paiementRecu,
        title: 'Paiement reçu',
        text: '+ 15 000 F de Awa Diop par Wave.',
        createdAt: now.subtract(const Duration(minutes: 40)),
        route: '/operation/seed-01',
      ),
      AppNotification(
        id: 'n-4',
        kind: NotificationKind.programme,
        title: 'Salaires du 28 : tout est prêt',
        text: 'Solde Wave suffisant (1 240 000 F pour 485 000 F à payer).',
        createdAt: now.subtract(const Duration(hours: 5)),
        route: '/soon/programmes',
      ),
      AppNotification(
        id: 'n-5',
        kind: NotificationKind.synchro,
        title: 'Données envoyées',
        text: '3 opérations faites hors connexion ont été synchronisées.',
        createdAt: now.subtract(const Duration(days: 1, hours: 2)),
        route: '/operations',
      ),
    ];
