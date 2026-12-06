import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../app/theme/colors.dart';
import '../../app/theme/typography.dart';
import '../../shared/ui_mappings.dart';
import '../../shared/widgets/buttons.dart';
import '../../shared/widgets/common.dart';
import '../../shared/widgets/keypad.dart';
import '../session/session_controller.dart';

class UnlockScreen extends ConsumerStatefulWidget {
  const UnlockScreen({super.key});

  @override
  ConsumerState<UnlockScreen> createState() => _UnlockScreenState();
}

class _UnlockScreenState extends ConsumerState<UnlockScreen> {
  static const _maxAttempts = 5;

  String _pin = '';
  int _failures = 0;
  bool _error = false;

  void _onDigit(String d) {
    if (_pin.length >= 4 || _failures >= _maxAttempts) return;
    setState(() {
      _pin += d;
      _error = false;
    });
    if (_pin.length < 4) return;

    final ok = ref.read(sessionControllerProvider.notifier).unlock(_pin);
    if (ok) {
      context.go(Routes.home);
      return;
    }
    HapticFeedback.heavyImpact();
    setState(() {
      _failures++;
      _error = true;
      _pin = '';
    });
  }

  void _biometrics() {
    final ok = ref.read(sessionControllerProvider.notifier).unlockWithBiometrics();
    if (ok) {
      context.go(Routes.home);
    } else {
      showKSnack(context, "L'empreinte n'est pas activée sur ce compte.");
    }
  }

  void _changeAccount() {
    ref.read(sessionControllerProvider.notifier).logout();
    context.go(Routes.phone);
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionControllerProvider);
    final profile = session.profile;
    final name = profile?.firstName ?? '';
    final blocked = _failures >= _maxAttempts;
    final compact = MediaQuery.sizeOf(context).height < 700;

    final hint = blocked
        ? 'Trop d\'essais. Reconnectez-vous avec un code SMS.'
        : _error
            ? 'Code incorrect · ${_maxAttempts - _failures} essais restants'
            : 'Entrez votre code secret';

    return Scaffold(
      backgroundColor: KColors.baobab,
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(height: compact ? 24 : 56),
            Container(
              width: 72,
              height: 72,
              alignment: Alignment.center,
              decoration: const BoxDecoration(color: KColors.sable, shape: BoxShape.circle),
              child: Text(
                initialsOf(profile?.displayName ?? profile?.structureName ?? 'K'),
                style: KText.display(26, color: KColors.baobab),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              name.isEmpty ? 'Bonjour' : 'Bonjour $name',
              style: KText.display(24, color: KColors.surBaobab),
            ),
            const SizedBox(height: 4),
            Text(
              profile?.structureName ?? '',
              style: KText.sans(14, color: KColors.baobabClair),
            ),
            SizedBox(height: compact ? 20 : 34),
            Semantics(
              liveRegion: true,
              child: Text(
                hint,
                textAlign: TextAlign.center,
                style: KText.sans(15, weight: 600, color: KColors.surBaobab),
              ),
            ),
            const SizedBox(height: 16),
            PinDots(filled: _pin.length, dark: true),
            const SizedBox(height: 8),
            Text('Démo : 1234', style: KText.sans(12, color: KColors.baobabClair)),
            const Spacer(),
            if (blocked)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: KButton(
                  label: 'Recevoir un code SMS',
                  variant: KButtonVariant.onBaobab,
                  onPressed: _changeAccount,
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: Keypad(
                  dark: true,
                  keyHeight: compact ? 54 : 64,
                  gap: compact ? 6 : 10,
                  onDigit: _onDigit,
                  onDelete: () {
                    if (_pin.isNotEmpty) setState(() => _pin = _pin.substring(0, _pin.length - 1));
                  },
                  bottomLeft: Semantics(
                    button: true,
                    label: 'Utiliser mon empreinte',
                    excludeSemantics: true,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(999),
                      onTap: _biometrics,
                      child: SizedBox(
                        height: compact ? 54 : 64,
                        child: const Icon(Icons.fingerprint_rounded, color: KColors.surBaobab, size: 30),
                      ),
                    ),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: _changeAccount,
                    child: Text('Code oublié ?', style: KText.sans(14, weight: 700, color: KColors.sable)),
                  ),
                  TextButton(
                    onPressed: _changeAccount,
                    child: Text('Changer de compte', style: KText.sans(14, weight: 700, color: KColors.sable)),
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
