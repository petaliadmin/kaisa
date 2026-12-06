import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../app/theme/colors.dart';
import '../../app/theme/typography.dart';
import '../../domain/models.dart';
import '../../shared/ui_mappings.dart';
import '../../shared/widgets/buttons.dart';
import '../../shared/widgets/common.dart';
import '../session/session_controller.dart';

class StructureSetupScreen extends ConsumerStatefulWidget {
  const StructureSetupScreen({super.key});

  @override
  ConsumerState<StructureSetupScreen> createState() => _StructureSetupScreenState();
}

class _StructureSetupScreenState extends ConsumerState<StructureSetupScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _city;
  late final TextEditingController _ninea;
  late Set<PaymentMethod> _methods;

  static const _choices = [
    PaymentMethod.especes,
    PaymentMethod.wave,
    PaymentMethod.orangeMoney,
    PaymentMethod.freeMoney,
    PaymentMethod.virement,
  ];

  @override
  void initState() {
    super.initState();
    final d = ref.read(sessionControllerProvider).draft;
    _name = TextEditingController(text: d.structureName);
    _city = TextEditingController(text: d.city);
    _ninea = TextEditingController(text: d.ninea);
    _methods = {...d.methods};
  }

  @override
  void dispose() {
    _name.dispose();
    _city.dispose();
    _ninea.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_form.currentState?.validate() ?? false)) return;
    ref.read(sessionControllerProvider.notifier).saveStructure(
          name: _name.text.trim(),
          city: _city.text.trim(),
          ninea: _ninea.text.trim(),
          methods: _methods,
        );
    context.go(Routes.pin);
  }

  @override
  Widget build(BuildContext context) {
    final type = ref.watch(sessionControllerProvider.select((s) => s.draft.structureType));
    final noun = structureNoun(type);

    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
            children: [
              KHeader(title: '', onBack: () => context.go(Routes.otp)),
              Text(noun, style: KText.titre1.copyWith(color: KColors.encre)),
              const SizedBox(height: 6),
              Text(
                'Ces informations apparaissent sur vos reçus.',
                style: KText.sans(15, color: KColors.encreDouce),
              ),
              const SizedBox(height: 20),
              _Label('Nom'),
              TextFormField(
                controller: _name,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(hintText: 'Boutique Ndiaye & Fils'),
                validator: (v) => (v == null || v.trim().length < 2) ? 'Indiquez le nom' : null,
              ),
              const SizedBox(height: 14),
              _Label('Ville ou quartier'),
              TextFormField(
                controller: _city,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(hintText: 'Marché Tilène, Dakar'),
              ),
              const SizedBox(height: 14),
              _Label('NINEA (facultatif)'),
              TextFormField(
                controller: _ninea,
                textInputAction: TextInputAction.done,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(hintText: '00123 4567 2G3'),
              ),
              const SizedBox(height: 22),
              Text(
                'Comment vos clients vous paient-ils ?',
                style: KText.sans(15, weight: 700, color: KColors.encre),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final m in _choices)
                    KPill(
                      label: m == PaymentMethod.virement ? 'Banque' : m.label,
                      selected: _methods.contains(m),
                      onTap: () => setState(() {
                        if (_methods.contains(m)) {
                          if (_methods.length > 1) _methods.remove(m);
                        } else {
                          _methods.add(m);
                        }
                      }),
                    ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Kaïsa crée une caisse par moyen choisi. L\'argent reste sur vos '
                'comptes : Kaïsa ne le détient jamais.',
                style: KText.sans(13, color: KColors.encreDouce, height: 1.4),
              ),
              const SizedBox(height: 24),
              KButton(label: 'Ouvrir ma caisse', onPressed: _submit),
            ],
          ),
        ),
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(text, style: KText.sans(14, weight: 600, color: KColors.encre)),
      );
}
