import 'package:flutter/material.dart';

import '../app/theme/colors.dart';
import '../core/dates.dart';
import '../core/money.dart';
import '../domain/models.dart';

extension PaymentMethodUi on PaymentMethod {
  Color get color => switch (this) {
        PaymentMethod.especes => KColors.baobab,
        PaymentMethod.wave => KColors.wave,
        PaymentMethod.orangeMoney => KColors.orangeMoney,
        PaymentMethod.freeMoney => KColors.freeMoney,
        PaymentMethod.carte => KColors.indigo,
        PaymentMethod.virement => KColors.gris,
      };
}

extension ExpenseCategoryUi on ExpenseCategory {
  IconData get icon => switch (this) {
        ExpenseCategory.transport => Icons.local_shipping_outlined,
        ExpenseCategory.marchandise => Icons.shopping_bag_outlined,
        ExpenseCategory.salaire => Icons.person_add_alt_outlined,
        ExpenseCategory.loyer => Icons.storefront_outlined,
        ExpenseCategory.energie => Icons.bolt_outlined,
        ExpenseCategory.credit => Icons.smartphone_outlined,
        ExpenseCategory.fournitures => Icons.inventory_2_outlined,
        ExpenseCategory.autre => Icons.more_horiz,
      };
}

/// Badge d'état affiché sous une opération.
typedef OperationBadge = ({String text, Color background, Color foreground});

extension OperationUi on Operation {
  Color get amountColor => kind.isEntree ? KColors.entree : KColors.sortie;
  Color get softColor => kind.isEntree ? KColors.entreeClair : KColors.sortieClair;
  IconData get arrowIcon =>
      kind.isEntree ? Icons.south_west_rounded : Icons.north_east_rounded;
  String get signedLabel => formatSigned(amount, isEntry: kind.isEntree);
  String get meta => '${method.label} · ${formatTime(createdAt)}';
  String get initials => initialsOf(counterparty ?? title);

  /// Phrase complète pour les lecteurs d'écran.
  String get semanticLabel =>
      '${kind.isEntree ? 'Entrée' : 'Sortie'} de ${formatFcfa(amount)}, '
      '$title, ${method.label}, ${formatTime(createdAt)}';

  OperationBadge? badge({required bool reversed}) {
    if (reversed) {
      return (
        text: 'Annulée',
        background: KColors.ligneDouce,
        foreground: KColors.encreDouce,
      );
    }
    if (isReversal) {
      return (
        text: 'Opération inverse',
        background: KColors.ligneDouce,
        foreground: KColors.encreDouce,
      );
    }
    if (!synced) {
      return (
        text: 'En attente réseau',
        background: KColors.ocreClair,
        foreground: KColors.encre,
      );
    }
    return switch (status) {
      OperationStatus.aConfirmer => (
          text: 'À confirmer',
          background: KColors.ocreClair,
          foreground: KColors.encre,
        ),
      OperationStatus.aValider => (
          text: 'À valider',
          background: KColors.ocreClair,
          foreground: KColors.encre,
        ),
      OperationStatus.confirmee => null,
    };
  }
}

/// « Awa Diop · Vente » → « AD » ; « Carburant livraison » → « CL ».
String initialsOf(String text) {
  final words = text
      .split(RegExp(r'[\s·\-]+'))
      .where((w) => w.isNotEmpty && RegExp(r'[A-Za-zÀ-ÿ]').hasMatch(w[0]))
      .toList();
  if (words.isEmpty) return '•';
  final first = words.first[0];
  final second = words.length > 1 ? words[1][0] : '';
  return (first + second).toUpperCase();
}

String structureTypeLabel(StructureType type, {bool wolof = false}) =>
    switch (type) {
      StructureType.commerce => wolof ? 'Bitig, njaay' : 'Boutique, commerce',
      StructureType.pme => wolof ? 'Entrepriis, PME' : 'Entreprise, PME',
      StructureType.association =>
        wolof ? 'Mbootaay, dahira, natt' : 'Association, ONG, tontine',
      StructureType.etablissement =>
        wolof ? 'Lekool, klinik' : 'École, clinique, crèche',
    };

String structureNoun(StructureType? type) => switch (type) {
      StructureType.pme => 'Votre entreprise',
      StructureType.association => 'Votre association',
      StructureType.etablissement => 'Votre établissement',
      _ => 'Votre boutique',
    };
