import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/router.dart';
import '../../app/theme/colors.dart';
import '../../app/theme/typography.dart';
import '../../core/money.dart';
import '../../domain/models.dart';
import '../../shared/widgets/buttons.dart';
import '../../shared/widgets/common.dart';
import '../session/session_controller.dart';
import 'fake_qr.dart';

/// Paiement mobile money : QR + lien. La confirmation arrive toute seule
/// (webhook de l'opérateur) ; le caissier peut aussi déclarer le paiement.
class PaymentRequestScreen extends ConsumerStatefulWidget {
  const PaymentRequestScreen({super.key, required this.requestId});

  final String requestId;

  @override
  ConsumerState<PaymentRequestScreen> createState() => _PaymentRequestScreenState();
}

class _PaymentRequestScreenState extends ConsumerState<PaymentRequestScreen> {
  StreamSubscription<PaymentRequest>? _sub;
  PaymentRequest? _request;
  bool _declaring = false;

  @override
  void initState() {
    super.initState();
    final gateway = ref.read(paymentGatewayProvider);
    _request = gateway.findById(widget.requestId);
    _sub = gateway.watch(widget.requestId).listen((r) {
      if (!mounted) return;
      setState(() => _request = r);
      if (r.state == PaymentRequestState.payee && r.operationId != null) {
        context.go(Routes.receipt(r.operationId!));
      }
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> _cancel() async {
    await ref.read(paymentGatewayProvider).cancel(widget.requestId);
    if (!mounted) return;
    context.canPop() ? context.pop() : context.go(Routes.home);
  }

  Future<void> _declare() async {
    setState(() => _declaring = true);
    await ref.read(paymentGatewayProvider).declarePaid(widget.requestId);
    // La navigation vers le reçu se fait dans l'écoute du flux.
  }

  Future<void> _shareLink(PaymentRequest r) async {
    await Clipboard.setData(ClipboardData(text: 'https://${r.link}'));
    if (!mounted) return;
    showKSnack(context, 'Lien copié : collez-le dans WhatsApp (démo)');
  }

  @override
  Widget build(BuildContext context) {
    final r = _request;
    final online = ref.watch(isOnlineProvider).valueOrNull ?? true;
    final structure = ref.watch(sessionControllerProvider.select((s) => s.profile?.structureName)) ?? '';

    if (r == null) {
      return Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              const KHeader(title: 'Paiement'),
              Expanded(
                child: Center(
                  child: Text('Demande introuvable.', style: KText.sans(15, color: KColors.encreDouce)),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final operator = r.method.label;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            KHeader(
              title: 'Paiement $operator',
              showBack: false,
              trailing: TextButton(
                onPressed: _cancel,
                child: Text('Annuler', style: KText.sans(15, weight: 700, color: KColors.sortie)),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                children: [
                  if (online) ...[
                    Text(
                      'Le client scanne ce code avec $operator',
                      textAlign: TextAlign.center,
                      style: KText.sans(15, weight: 600, color: KColors.encreDouce),
                    ),
                    const SizedBox(height: 14),
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: KColors.surface,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: KColors.ligne),
                        ),
                        child: FakeQr(data: r.link, size: 220),
                      ),
                    ),
                  ] else
                    KCard(
                      color: KColors.ocreClair,
                      border: false,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.cloud_off_rounded, color: KColors.encre),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Pas de réseau : pas de QR. Demandez au client de payer '
                              'sur votre numéro $operator, puis déclarez le paiement. '
                              'Il sera rapproché au retour du réseau.',
                              style: KText.sans(14, color: KColors.encre, height: 1.45),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 18),
                  Text(
                    formatFcfa(r.amount),
                    textAlign: TextAlign.center,
                    style: KText.display(34, color: KColors.encre),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$structure · Réf. ${r.reference}',
                    textAlign: TextAlign.center,
                    style: KText.sans(13, color: KColors.encreDouce),
                  ),
                  if (online) ...[
                    const SizedBox(height: 18),
                    Semantics(
                      liveRegion: true,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2.5),
                          ),
                          const SizedBox(width: 10),
                          Text(
                            r.state == PaymentRequestState.payee ? 'Paiement reçu !' : 'En attente du paiement…',
                            style: KText.sans(15, weight: 700, color: KColors.encre),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Confirmation automatique dès que $operator valide',
                      textAlign: TextAlign.center,
                      style: KText.sans(13, color: KColors.encreDouce),
                    ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                children: [
                  if (online)
                    KButton(
                      label: 'Envoyer le lien sur WhatsApp',
                      icon: Icons.send_rounded,
                      onPressed: () => _shareLink(r),
                    ),
                  const SizedBox(height: 8),
                  KButton(
                    label: online ? 'Payé sur mon numéro $operator ? Déclarer' : 'Déclarer le paiement reçu',
                    variant: online ? KButtonVariant.ghost : KButtonVariant.primary,
                    busy: _declaring,
                    height: online ? 48 : 58,
                    onPressed: _declare,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "Un paiement déclaré reste « à confirmer » jusqu'au rapprochement avec votre relevé $operator.",
                    textAlign: TextAlign.center,
                    style: KText.sans(12, color: KColors.encreDouce, height: 1.4),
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
