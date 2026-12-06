import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/router.dart';
import '../../app/theme/colors.dart';
import '../../app/theme/typography.dart';
import '../../core/dates.dart';
import '../../core/money.dart';
import '../../domain/models.dart';
import '../../shared/ui_mappings.dart';
import '../../shared/widgets/buttons.dart';
import '../../shared/widgets/common.dart';
import '../session/session_controller.dart';

/// Reçu après encaissement, prêt à partir sur WhatsApp.
class ReceiptScreen extends ConsumerWidget {
  const ReceiptScreen({super.key, required this.operationId});

  final String operationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final op = ref.watch(operationByIdProvider(operationId));
    final profile = ref.watch(sessionControllerProvider.select((s) => s.profile));

    if (op == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final declared = op.status == OperationStatus.aConfirmer;
    final from = op.counterparty != null ? 'de ${op.counterparty} · ' : '';
    final reference = op.providerReference != null ? ' · ${op.providerReference}' : '';

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            KHeader(
              title: '',
              closeIcon: true,
              onBack: () => context.go(Routes.home),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                children: [
                  Center(
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: declared ? KColors.ocreClair : KColors.entreeClair,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        declared ? Icons.schedule_rounded : Icons.check_rounded,
                        size: 34,
                        color: declared ? KColors.encre : KColors.entree,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    declared ? 'Paiement déclaré' : 'Paiement reçu',
                    textAlign: TextAlign.center,
                    style: KText.titre2.copyWith(color: KColors.encre),
                  ),
                  const SizedBox(height: 4),
                  Semantics(
                    label: 'Entrée de ${formatFcfa(op.amount)}',
                    excludeSemantics: true,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(op.arrowIcon, color: KColors.entree, size: 26),
                        const SizedBox(width: 4),
                        Text(op.signedLabel, style: KText.display(34, color: KColors.entree)),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$from${op.method.label} · ${formatTime(op.createdAt)}',
                    textAlign: TextAlign.center,
                    style: KText.sans(14, color: KColors.encreDouce),
                  ),
                  if (declared || !op.synced) ...[
                    const SizedBox(height: 10),
                    Center(
                      child: KBadge(
                        text: !op.synced ? 'Envoi au retour du réseau' : 'À confirmer au rapprochement',
                        background: KColors.ocreClair,
                        foreground: KColors.encre,
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  KCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Reçu n° ${op.receiptNumber ?? '—'}',
                                style: KText.sans(15, weight: 800, color: KColors.encre),
                              ),
                            ),
                            Text(formatShortDate(op.createdAt), style: KText.sans(13, color: KColors.encreDouce)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(profile?.structureName ?? '', style: KText.sans(14, weight: 700, color: KColors.encre)),
                        Text(
                          [
                            if (profile?.city != null) profile!.city!,
                            if (profile?.ninea != null) 'NINEA ${profile!.ninea}',
                          ].join(' · '),
                          style: KText.sans(12, color: KColors.encreDouce),
                        ),
                        const SizedBox(height: 8),
                        KInfoRow(label: 'Objet', value: op.incomeType?.label ?? op.title),
                        KInfoRow(label: 'Moyen', value: '${op.method.label}$reference'),
                        KInfoRow(label: 'Date', value: '${formatShortDate(op.createdAt)} à ${formatTime(op.createdAt)}'),
                        KInfoRow(label: 'Total payé', value: formatFcfa(op.amount), bold: true, divider: false),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                children: [
                  KButton(
                    label: 'Envoyer le reçu sur WhatsApp',
                    icon: Icons.send_rounded,
                    onPressed: () => showKSnack(context, 'Reçu envoyé sur WhatsApp (démo)'),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: KButton(
                          label: 'Imprimer',
                          icon: Icons.print_outlined,
                          variant: KButtonVariant.secondary,
                          height: 48,
                          onPressed: () => showKSnack(context, 'Impression Bluetooth : prochain lot'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: KButton(
                          label: 'PDF',
                          icon: Icons.ios_share_rounded,
                          variant: KButtonVariant.secondary,
                          height: 48,
                          onPressed: () => showKSnack(context, 'Partage du PDF : prochain lot'),
                        ),
                      ),
                    ],
                  ),
                  KButton(
                    label: '+ Nouvel encaissement',
                    variant: KButtonVariant.ghost,
                    height: 48,
                    onPressed: () => context.pushReplacement(Routes.cashIn),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
