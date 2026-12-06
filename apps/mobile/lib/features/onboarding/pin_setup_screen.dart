import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../app/theme/colors.dart';
import '../../app/theme/typography.dart';
import '../../shared/widgets/buttons.dart';
import '../../shared/widgets/common.dart';
import '../../shared/widgets/keypad.dart';
import '../session/session_controller.dart';

/// Création du code secret (4 chiffres), saisi deux fois.
class PinSetupScreen extends ConsumerStatefulWidget {
  const PinSetupScreen({super.key});

  @override
  ConsumerState<PinSetupScreen> createState() => _PinSetupScreenState();
}

class _PinSetupScreenState extends ConsumerState<PinSetupScreen> {
  static const _length = 4;
  static const _weakPins = {'0000', '1111', '1234', '4321', '2222', '9999'};

  String _pin = '';
  String? _first;
  String? _message;
  bool _biometrics = true;

  void _onDigit(String d) {
    if (_pin.length >= _length) return;
    setState(() {
      _pin += d;
      _message = null;
    });
    if (_pin.length < _length) return;

    if (_first == null) {
      if (_weakPins.contains(_pin)) {
        setState(() {
          _message = 'Code trop facile à deviner. Choisissez-en un autre.';
          _pin = '';
        });
        return;
      }
      setState(() {
        _first = _pin;
        _pin = '';
      });
    } else if (_pin != _first) {
      setState(() {
        _message = 'Les deux codes ne correspondent pas. Recommencez.';
        _first = null;
        _pin = '';
      });
    }
  }

  void _finish() {
    ref.read(sessionControllerProvider.notifier).completeOnboarding(
          pin: _pin,
          biometrics: _biometrics,
        );
    context.go(Routes.home);
  }

  @override
  Widget build(BuildContext context) {
    final confirmed = _first != null && _pin == _first;
    final compact = MediaQuery.sizeOf(context).height < 700;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            KHeader(title: '', onBack: () => context.go(Routes.structure)),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    Text(
                      _first == null ? 'Créez votre code secret' : 'Confirmez votre code',
                      textAlign: TextAlign.center,
                      style: KText.titre1.copyWith(color: KColors.encre),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '4 chiffres. Il protège votre caisse si on vous prend le téléphone.',
                      textAlign: TextAlign.center,
                      style: KText.sans(15, color: KColors.encreDouce),
                    ),
                    const SizedBox(height: 28),
                    PinDots(filled: _pin.length),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 40,
                      child: _message == null
                          ? null
                          : Semantics(
                              liveRegion: true,
                              child: Text(
                                _message!,
                                textAlign: TextAlign.center,
                                style: KText.sans(14, weight: 600, color: KColors.sortie),
                              ),
                            ),
                    ),
                    SwitchListTile(
                      value: _biometrics,
                      onChanged: (v) => setState(() => _biometrics = v),
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'Déverrouiller avec mon empreinte',
                        style: KText.sans(15, weight: 600, color: KColors.encre),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Keypad(
                keyHeight: compact ? 48 : 56,
                onDigit: _onDigit,
                onDelete: () {
                  if (_pin.isNotEmpty) setState(() => _pin = _pin.substring(0, _pin.length - 1));
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: KButton(label: 'Continuer', onPressed: confirmed ? _finish : null),
            ),
          ],
        ),
      ),
    );
  }
}
