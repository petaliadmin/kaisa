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
import '../../domain/repositories.dart';
import '../../shared/ui_mappings.dart';
import '../../shared/widgets/buttons.dart';
import '../../shared/widgets/common.dart';
import '../../shared/widgets/keypad.dart';

/// Décaisser : montant, catégorie, moyen, justificatif.
class CashOutScreen extends ConsumerStatefulWidget {
  const CashOutScreen({super.key});

  @override
  ConsumerState<CashOutScreen> createState() => _CashOutScreenState();
}

class _CashOutScreenState extends ConsumerState<CashOutScreen> {
  final _payee = TextEditingController();
  final String _idempotencyKey = newUuidV7();

  int _amount = 0;
  ExpenseCategory? _category;
  PaymentMethod _method = PaymentMethod.especes;
  bool _photo = false;
  bool _busy = false;

  static const _methods = [
    (PaymentMethod.especes, 'Caisse'),
    (PaymentMethod.wave, 'Wave'),
    (PaymentMethod.orangeMoney, 'Orange Money'),
  ];

  @override
  void initState() {
    super.initState();
    // Le montant d'abord : le pavé s'ouvre tout seul.
    WidgetsBinding.instance.addPostFrameCallback((_) => _editAmount());
  }

  @override
  void dispose() {
    _payee.dispose();
    super.dispose();
  }

  Future<void> _editAmount() async {
    final value = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _AmountSheet(initial: _amount),
    );
    if (value != null && mounted) setState(() => _amount = value);
  }

  Future<void> _submit() async {
    final category = _category;
    if (_amount <= 0 || category == null || _busy) return;
    setState(() => _busy = true);
    try {
      final op = await ref.read(operationsRepositoryProvider).recordCashOut(
            CashOutDraft(
              amount: _amount,
              method: _method,
              category: category,
              payee: _payee.text,
              hasProofPhoto: _photo,
            ),
            idempotencyKey: _idempotencyKey,
          );
      if (!mounted) return;
      showKSnack(
        context,
        op.status == OperationStatus.aValider
            ? 'Dépense envoyée au gérant pour validation'
            : 'Dépense de ${formatFcfa(op.amount)} enregistrée',
      );
      context.go(Routes.home);
    } catch (_) {
      if (mounted) {
        setState(() => _busy = false);
        showKSnack(context, "La dépense n'a pas pu être enregistrée. Réessayez.");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final needsValidation = _amount > BusinessRules.expenseValidationThreshold;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const KHeader(title: 'Décaisser'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                children: [
                  // Montant
                  Semantics(
                    button: true,
                    label: _amount == 0 ? 'Saisir le montant payé' : 'Montant payé ${formatFcfa(_amount)}, modifier',
                    excludeSemantics: true,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: _editAmount,
                      child: KCard(
                        child: Column(
                          children: [
                            Text('Montant payé', style: KText.sans(13, weight: 600, color: KColors.encreDouce)),
                            const SizedBox(height: 4),
                            _amount == 0
                                ? Text('Touchez pour saisir', style: KText.display(24, weight: 700, color: KColors.placeholder))
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(Icons.north_east_rounded, color: KColors.sortie, size: 26),
                                      const SizedBox(width: 4),
                                      Flexible(
                                        child: FittedBox(
                                          child: Text(
                                            formatSigned(_amount, isEntry: false),
                                            style: KText.display(40, color: KColors.sortie),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Catégorie
                  Text('Pour quoi ?', style: KText.sans(13, weight: 700, color: KColors.encre)),
                  const SizedBox(height: 8),
                  _CategoryGrid(
                    selected: _category,
                    onSelect: (c) => setState(() => _category = c),
                  ),
                  const SizedBox(height: 18),

                  // Moyen
                  Text('Payé avec', style: KText.sans(13, weight: 700, color: KColors.encre)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      for (var i = 0; i < _methods.length; i++) ...[
                        if (i > 0) const SizedBox(width: 8),
                        Expanded(
                          child: KChoice(
                            label: _methods[i].$2,
                            dotColor: _methods[i].$1.color,
                            selected: _method == _methods[i].$1,
                            onTap: () => setState(() => _method = _methods[i].$1),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Bénéficiaire
                  Text('Payé à', style: KText.sans(13, weight: 700, color: KColors.encre)),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _payee,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      hintText: 'Nom ou commerce (facultatif)',
                      prefixIcon: Icon(Icons.storefront_outlined, color: KColors.encreDouce),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Justificatif
                  KButton(
                    label: _photo ? 'Photo du reçu jointe' : 'Photographier le reçu',
                    icon: _photo ? Icons.check_circle_rounded : Icons.photo_camera_outlined,
                    variant: KButtonVariant.secondary,
                    height: 52,
                    onPressed: () {
                      setState(() => _photo = !_photo);
                      if (_photo) showKSnack(context, 'Photo simulée (démo) : compressée avant envoi');
                    },
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: needsValidation ? KColors.ocreClair : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.verified_user_outlined,
                          size: 18,
                          color: needsValidation ? KColors.encre : KColors.encreDouce,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Au-delà de ${formatFcfa(BusinessRules.expenseValidationThreshold)}, '
                            'le gérant reçoit une demande de validation.',
                            style: KText.sans(
                              13,
                              weight: needsValidation ? 600 : 400,
                              color: needsValidation ? KColors.encre : KColors.encreDouce,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: KButton(
                label: needsValidation ? 'Demander la validation' : 'Enregistrer la dépense',
                busy: _busy,
                onPressed: (_amount > 0 && _category != null) ? _submit : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid({required this.selected, required this.onSelect});

  final ExpenseCategory? selected;
  final ValueChanged<ExpenseCategory> onSelect;

  @override
  Widget build(BuildContext context) {
    const cats = ExpenseCategory.values;
    return Column(
      children: [
        for (var row = 0; row < cats.length; row += 4) ...[
          if (row > 0) const SizedBox(height: 8),
          Row(
            children: [
              for (var i = row; i < row + 4 && i < cats.length; i++) ...[
                if (i > row) const SizedBox(width: 8),
                Expanded(child: _CategoryTile(category: cats[i], selected: cats[i] == selected, onTap: () => onSelect(cats[i]))),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({required this.category, required this.selected, required this.onTap});

  final ExpenseCategory category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: selected ? BorderSide.none : const BorderSide(color: KColors.ligne),
    );
    return Semantics(
      selected: selected,
      button: true,
      label: category.label,
      excludeSemantics: true,
      child: Material(
        color: selected ? KColors.baobab : KColors.surface,
        shape: shape,
        child: InkWell(
          customBorder: shape,
          onTap: onTap,
          child: SizedBox(
            height: 74,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(category.icon, size: 22, color: selected ? KColors.surBaobab : KColors.baobab),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Text(
                    category.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: KText.sans(12, weight: 600, color: selected ? KColors.surBaobab : KColors.encre),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _AmountSheet extends StatefulWidget {
  const _AmountSheet({required this.initial});

  final int initial;

  @override
  State<_AmountSheet> createState() => _AmountSheetState();
}

class _AmountSheetState extends State<_AmountSheet> {
  late String _digits = widget.initial == 0 ? '0' : widget.initial.toString();

  @override
  Widget build(BuildContext context) {
    final amount = parseAmount(_digits);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Montant payé', style: KText.sans(13, weight: 600, color: KColors.encreDouce)),
            Semantics(
              liveRegion: true,
              child: FittedBox(
                child: Text(
                  formatFcfa(amount),
                  style: KText.display(44, color: amount == 0 ? KColors.placeholder : KColors.sortie),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Keypad(
              extraKey: '000',
              keyHeight: 54,
              onDigit: (d) => setState(() => _digits = appendDigits(_digits, d)),
              onDelete: () => setState(() => _digits = removeLastDigit(_digits)),
            ),
            const SizedBox(height: 12),
            KButton(
              label: 'Valider',
              onPressed: amount > 0 ? () => Navigator.of(context).pop(amount) : null,
            ),
          ],
        ),
      ),
    );
  }
}
