import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/providers.dart';
import '../../app/router.dart';
import '../../app/theme/colors.dart';
import '../../app/theme/typography.dart';
import '../../core/ids.dart';
import '../../core/money.dart';
import '../../domain/models.dart';
import '../../shared/ui_mappings.dart';
import '../../shared/widgets/buttons.dart';
import '../../shared/widgets/common.dart';
import '../../shared/widgets/keypad.dart';

/// Encaisser : montant au pavé, moyen de paiement, un bouton.
/// Espèces = 2 touches depuis l'accueil (Encaisser → montant → Encaisser).
class CashInScreen extends ConsumerStatefulWidget {
  const CashInScreen({super.key});

  @override
  ConsumerState<CashInScreen> createState() => _CashInScreenState();
}

class _CashInScreenState extends ConsumerState<CashInScreen> {
  final _customer = TextEditingController();

  /// Clé d'idempotence de cet encaissement : un double appui ne crée
  /// jamais deux opérations.
  final String _idempotencyKey = newUuidV7();

  String _digits = '0';
  PaymentMethod _method = PaymentMethod.especes;
  IncomeType _type = IncomeType.vente;
  bool _busy = false;

  int get _amount => parseAmount(_digits);

  @override
  void dispose() {
    _customer.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_amount <= 0 || _busy) return;
    setState(() => _busy = true);
    final customer = _customer.text.trim().isEmpty ? null : _customer.text.trim();
    try {
      if (_method.isMobileMoney) {
        final request = await ref.read(paymentGatewayProvider).createRequest(
              amount: _amount,
              method: _method,
              incomeType: _type,
              customerName: customer,
            );
        if (!mounted) return;
        context.pushReplacement(Routes.payment(request.id));
      } else {
        final op = await ref.read(operationsRepositoryProvider).recordCashIn(
              CashInDraft(
                amount: _amount,
                method: _method,
                incomeType: _type,
                customerName: customer,
              ),
              idempotencyKey: _idempotencyKey,
            );
        if (!mounted) return;
        context.go(Routes.receipt(op.id));
      }
    } catch (_) {
      if (mounted) {
        setState(() => _busy = false);
        showKSnack(context, "L'encaissement n'a pas pu être enregistré. Réessayez.");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final online = ref.watch(isOnlineProvider).valueOrNull ?? true;
    final height = MediaQuery.sizeOf(context).height;
    final compact = height < 720;
    final amountLabel = formatFcfa(_amount);
    final cta = _method.isMobileMoney ? 'Demander $amountLabel' : 'Encaisser $amountLabel';

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            KHeader(
              title: 'Encaisser',
              trailing: _StatusPill(online: online),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(height: compact ? 4 : 14),
                    Text(
                      'Montant reçu',
                      textAlign: TextAlign.center,
                      style: KText.sans(13, weight: 600, color: KColors.encreDouce),
                    ),
                    Semantics(
                      liveRegion: true,
                      label: 'Montant : $amountLabel',
                      excludeSemantics: true,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text.rich(
                          TextSpan(
                            text: groupDigits(_amount),
                            style: KText.display(compact ? 44 : 52, color: KColors.encre, letterSpacing: -1.5),
                            children: [
                              TextSpan(
                                text: '${kNbsp}F',
                                style: KText.display(24, color: KColors.encreDouce),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: compact ? 6 : 12),
                    Text('Payé avec', style: KText.sans(13, weight: 700, color: KColors.encre)),
                    const SizedBox(height: 8),
                    _MethodGrid(
                      selected: _method,
                      onSelect: (m) => setState(() => _method = m),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _customer,
                            textCapitalization: TextCapitalization.words,
                            decoration: const InputDecoration(
                              hintText: 'Client (facultatif)',
                              prefixIcon: Icon(Icons.person_outline_rounded, color: KColors.encreDouce),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        PopupMenuButton<IncomeType>(
                          tooltip: "Type d'encaissement",
                          initialValue: _type,
                          onSelected: (t) => setState(() => _type = t),
                          itemBuilder: (_) => [
                            for (final t in IncomeType.values)
                              PopupMenuItem(value: t, child: Text(t.label)),
                          ],
                          child: Container(
                            height: 48,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: KColors.surface,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: KColors.champ),
                            ),
                            child: Text('${_type.label} ▾', style: KText.sans(14, weight: 700, color: KColors.encre)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Keypad(
                keyHeight: compact ? 48 : 58,
                extraKey: '000',
                onDigit: (d) => setState(() => _digits = appendDigits(_digits, d)),
                onDelete: () => setState(() => _digits = removeLastDigit(_digits)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: KButton(
                label: cta,
                busy: _busy,
                onPressed: _amount > 0 ? _submit : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MethodGrid extends StatelessWidget {
  const _MethodGrid({required this.selected, required this.onSelect});

  final PaymentMethod selected;
  final ValueChanged<PaymentMethod> onSelect;

  @override
  Widget build(BuildContext context) {
    const methods = PaymentMethod.values;
    return Semantics(
      label: 'Moyen de paiement',
      child: Column(
        children: [
          for (var row = 0; row < methods.length; row += 3) ...[
            if (row > 0) const SizedBox(height: 8),
            Row(
              children: [
                for (var i = row; i < row + 3 && i < methods.length; i++) ...[
                  if (i > row) const SizedBox(width: 8),
                  Expanded(
                    child: KChoice(
                      label: methods[i].label,
                      dotColor: methods[i].color,
                      selected: methods[i] == selected,
                      onTap: () => onSelect(methods[i]),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.online});

  final bool online;

  @override
  Widget build(BuildContext context) {
    final fg = online ? KColors.entree : KColors.encre;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: online ? KColors.entreeClair : KColors.ocreClair,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(online ? Icons.circle : Icons.cloud_off_rounded, size: online ? 7 : 14, color: fg),
          const SizedBox(width: 6),
          Text(
            online ? 'Caisse ouverte' : 'Hors connexion',
            style: KText.sans(12, weight: 600, color: fg),
          ),
        ],
      ),
    );
  }
}
