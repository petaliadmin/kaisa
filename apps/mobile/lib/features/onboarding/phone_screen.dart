import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../app/theme/colors.dart';
import '../../app/theme/typography.dart';
import '../../core/phone.dart';
import '../../domain/models.dart';
import '../../shared/widgets/buttons.dart';
import '../../shared/widgets/common.dart';
import '../../shared/widgets/keypad.dart';
import '../session/session_controller.dart';

class PhoneScreen extends ConsumerStatefulWidget {
  const PhoneScreen({super.key});

  @override
  ConsumerState<PhoneScreen> createState() => _PhoneScreenState();
}

class _PhoneScreenState extends ConsumerState<PhoneScreen> {
  String _digits = '';
  OtpChannel _channel = OtpChannel.sms;
  bool _busy = false;

  bool get _complete => _digits.length == 9;
  bool get _valid => SenegalPhone.isValidLocal(_digits);

  Future<void> _submit() async {
    setState(() => _busy = true);
    try {
      await ref.read(sessionControllerProvider.notifier).requestOtp(_digits, _channel);
      if (mounted) context.go(Routes.otp);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).height < 700;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            KHeader(title: '', onBack: () => context.go(Routes.structureType)),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Votre numéro de téléphone', style: KText.titre1.copyWith(color: KColors.encre)),
                    const SizedBox(height: 6),
                    Text(
                      'Il sert à vous connecter. Pas de mot de passe à retenir.',
                      style: KText.sans(15, color: KColors.encreDouce),
                    ),
                    const SizedBox(height: 20),
                    Semantics(
                      label: 'Numéro saisi : ${_digits.isEmpty ? 'aucun' : SenegalPhone.formatLocal(_digits)}',
                      excludeSemantics: true,
                      child: Container(
                        height: 60,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: KColors.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: _complete && !_valid ? KColors.sortie : KColors.baobab,
                            width: 2,
                          ),
                        ),
                        child: Row(
                          children: [
                            Text('+221', style: KText.display(20, weight: 700, color: KColors.encreDouce)),
                            const SizedBox(width: 12),
                            Container(width: 1, height: 28, color: KColors.ligne),
                            const SizedBox(width: 12),
                            Text(
                              _digits.isEmpty ? '77 000 00 00' : SenegalPhone.formatLocal(_digits),
                              style: KText.display(
                                22,
                                weight: 700,
                                color: _digits.isEmpty ? KColors.placeholder : KColors.encre,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    if (_complete && !_valid) ...[
                      const SizedBox(height: 6),
                      Text(
                        'Un numéro mobile commence par 70, 75, 76, 77 ou 78.',
                        style: KText.sans(13, weight: 600, color: KColors.sortie),
                      ),
                    ],
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: KChoice(
                            label: 'Par SMS',
                            icon: Icons.sms_outlined,
                            selected: _channel == OtpChannel.sms,
                            onTap: () => setState(() => _channel = OtpChannel.sms),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: KChoice(
                            label: 'Par WhatsApp',
                            icon: Icons.chat_outlined,
                            selected: _channel == OtpChannel.whatsapp,
                            onTap: () => setState(() => _channel = OtpChannel.whatsapp),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'En continuant, vous acceptez les conditions et la politique de confidentialité.',
                      style: KText.sans(12, color: KColors.encreDouce),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Keypad(
                keyHeight: compact ? 48 : 56,
                onDigit: (d) {
                  if (_digits.length < 9) setState(() => _digits += d);
                },
                onDelete: () {
                  if (_digits.isNotEmpty) {
                    setState(() => _digits = _digits.substring(0, _digits.length - 1));
                  }
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: KButton(
                label: 'Recevoir le code',
                busy: _busy,
                onPressed: _valid ? _submit : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
