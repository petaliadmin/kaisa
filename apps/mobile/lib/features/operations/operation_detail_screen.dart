import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/router.dart';
import '../../app/theme/colors.dart';
import '../../app/theme/typography.dart';
import '../../core/dates.dart';
import '../../core/ids.dart';
import '../../core/money.dart';
import '../../domain/models.dart';
import '../../shared/ui_mappings.dart';
import '../../shared/widgets/buttons.dart';
import '../../shared/widgets/common.dart';

class OperationDetailScreen extends ConsumerWidget {
  const OperationDetailScreen({super.key, required this.operationId});

  final String operationId;

  Future<void> _reverse(BuildContext context, WidgetRef ref, Operation op) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (_) => _ReverseDialog(op: op),
    );
    if (reason == null || !context.mounted) return;
    try {
      await ref.read(operationsRepositoryProvider).reverse(
            op.id,
            reason: reason,
            idempotencyKey: newUuidV7(),
          );
      if (context.mounted) {
        showKSnack(context, 'Opération annulée : une opération inverse a été créée.');
      }
    } on ReversalNotAllowed catch (e) {
      if (context.mounted) showKSnack(context, e.message);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final op = ref.watch(operationByIdProvider(operationId));
    final reversedIds = ref.watch(reversedIdsProvider);

    if (op == null) {
      return Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              const KHeader(title: 'Opération'),
              Expanded(
                child: Center(
                  child: Text('Opération introuvable.', style: KText.sans(15, color: KColors.encreDouce)),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final reversed = reversedIds.contains(op.id);
    final original = op.reversalOfId == null ? null : ref.watch(operationByIdProvider(op.reversalOfId!));
    final canReverse = !reversed && !op.isReversal && op.status != OperationStatus.aValider;
    final badge = op.badge(reversed: reversed);

    final statusLine = switch (op) {
      _ when reversed => 'Annulée par une opération inverse',
      _ when op.isReversal => 'Annule « ${original?.title ?? 'une opération'} »',
      _ when !op.synced => 'Enregistrée sur le téléphone · envoi au retour du réseau',
      _ when op.status == OperationStatus.aValider => 'En attente de la validation du gérant',
      _ when op.status == OperationStatus.aConfirmer => 'À confirmer au rapprochement avec le relevé',
      _ when op.providerReference != null => 'Rapproché avec ${op.method.label}',
      _ => 'Confirmée',
    };

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            KHeader(title: op.kind.isEntree ? 'Encaissement' : 'Dépense'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                children: [
                  Center(
                    child: Container(
                      width: 64,
                      height: 64,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: op.softColor, shape: BoxShape.circle),
                      child: Text(op.initials, style: KText.display(22, color: op.amountColor)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Semantics(
                    label: '${op.kind.isEntree ? 'Entrée' : 'Sortie'} de ${formatFcfa(op.amount)}',
                    excludeSemantics: true,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(op.arrowIcon, color: op.amountColor, size: 26),
                        const SizedBox(width: 4),
                        Text(
                          op.signedLabel,
                          style: KText.display(34, color: op.amountColor).copyWith(
                            decoration: reversed ? TextDecoration.lineThrough : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    op.title,
                    textAlign: TextAlign.center,
                    style: KText.sans(16, weight: 700, color: KColors.encre),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    statusLine,
                    textAlign: TextAlign.center,
                    style: KText.sans(13, color: KColors.encreDouce),
                  ),
                  if (badge != null) ...[
                    const SizedBox(height: 8),
                    Center(child: KBadge(text: badge.text, background: badge.background, foreground: badge.foreground)),
                  ],
                  const SizedBox(height: 18),
                  KCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    child: Column(
                      children: [
                        KInfoRow(label: 'Date', value: formatLongDateTime(op.createdAt)),
                        KInfoRow(label: 'Moyen', value: op.method.label),
                        if (op.providerReference != null)
                          KInfoRow(label: 'Référence ${op.method.label}', value: op.providerReference!),
                        if (op.receiptNumber != null) KInfoRow(label: 'Reçu', value: 'N° ${op.receiptNumber}'),
                        if (op.category != null) KInfoRow(label: 'Catégorie', value: op.category!.label),
                        if (op.hasProofPhoto) const KInfoRow(label: 'Justificatif', value: 'Photo jointe'),
                        KInfoRow(label: 'Enregistré par', value: op.recordedBy),
                        if (op.note != null) KInfoRow(label: 'Note', value: op.note!),
                        KInfoRow(label: 'Classé en compta', value: op.accountingLabel, divider: false),
                      ],
                    ),
                  ),
                  if (original != null) ...[
                    const SizedBox(height: 8),
                    KButton(
                      label: "Voir l'opération d'origine",
                      variant: KButtonVariant.ghost,
                      height: 48,
                      onPressed: () => context.push(Routes.operation(original.id)),
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                children: [
                  if (op.kind.isEntree && !op.isReversal) ...[
                    KButton(
                      label: 'Renvoyer le reçu',
                      icon: Icons.send_rounded,
                      variant: KButtonVariant.secondary,
                      height: 52,
                      onPressed: () => showKSnack(context, 'Reçu renvoyé sur WhatsApp (démo)'),
                    ),
                    const SizedBox(height: 8),
                  ],
                  if (canReverse) ...[
                    KButton(
                      label: 'Changer la catégorie',
                      variant: KButtonVariant.secondary,
                      height: 52,
                      onPressed: () => showKSnack(
                        context,
                        'Prochain lot : crée une écriture de reclassement, sans rien effacer.',
                      ),
                    ),
                    const SizedBox(height: 8),
                    KButton(
                      label: 'Annuler cette opération',
                      variant: KButtonVariant.danger,
                      height: 52,
                      onPressed: () => _reverse(context, ref, op),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Rien n'est effacé : l'annulation crée une opération inverse, visible par le gérant.",
                      textAlign: TextAlign.center,
                      style: KText.sans(12, color: KColors.encreDouce, height: 1.4),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReverseDialog extends StatefulWidget {
  const _ReverseDialog({required this.op});

  final Operation op;

  @override
  State<_ReverseDialog> createState() => _ReverseDialogState();
}

class _ReverseDialogState extends State<_ReverseDialog> {
  final _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final valid = _reason.text.trim().length >= 3;
    return AlertDialog(
      title: const Text('Annuler cette opération ?'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Une opération inverse de ${formatFcfa(widget.op.amount)} sera créée. '
            "L'originale reste visible dans l'historique.",
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _reason,
            autofocus: true,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(hintText: 'Motif (obligatoire)'),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('Garder', style: KText.sans(15, weight: 700, color: KColors.encre)),
        ),
        TextButton(
          onPressed: valid ? () => Navigator.of(context).pop(_reason.text.trim()) : null,
          child: Text(
            'Annuler l\'opération',
            style: KText.sans(15, weight: 700, color: valid ? KColors.sortie : KColors.placeholder),
          ),
        ),
      ],
    );
  }
}
