import 'dart:async';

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

class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key});

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> {
  static const _length = 6;
  static const _resendDelay = 45;

  String _code = '';
  bool _busy = false;
  bool _error = false;
  int _secondsLeft = _resendDelay;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _startCountdown();
  }

  void _startCountdown() {
    _ticker?.cancel();
    setState(() => _secondsLeft = _resendDelay);
    _ticker = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      if (_secondsLeft <= 1) t.cancel();
      setState(() => _secondsLeft--);
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _resend(OtpChannel channel) async {
    final digits = ref.read(sessionControllerProvider).draft.phoneDigits;
    await ref.read(sessionControllerProvider.notifier).requestOtp(digits, channel);
    if (!mounted) return;
    _startCountdown();
    showKSnack(
      context,
      channel == OtpChannel.whatsapp ? 'Code envoyé sur WhatsApp' : 'Nouveau code envoyé par SMS',
    );
  }

  Future<void> _verify() async {
    setState(() {
      _busy = true;
      _error = false;
    });
    final ok = await ref.read(sessionControllerProvider.notifier).verifyOtp(_code);
    if (!mounted) return;
    if (ok) {
      context.go(Routes.structure);
    } else {
      setState(() {
        _busy = false;
        _error = true;
        _code = '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final draft = ref.watch(sessionControllerProvider.select((s) => s.draft));
    final compact = MediaQuery.sizeOf(context).height < 700;
    final channelLabel = draft.channel == OtpChannel.whatsapp ? 'WhatsApp' : 'SMS';
    final timer = '0:${_secondsLeft.clamp(0, 59).toString().padLeft(2, '0')}';

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            KHeader(title: '', onBack: () => context.go(Routes.phone)),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Entrez le code reçu', style: KText.titre1.copyWith(color: KColors.encre)),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            'Envoyé par $channelLabel au +221 ${SenegalPhone.formatLocal(draft.phoneDigits)}.',
                            style: KText.sans(15, color: KColors.encreDouce),
                          ),
                        ),
                        TextButton(
                          onPressed: () => context.go(Routes.phone),
                          child: Text('Modifier', style: KText.sans(15, weight: 700, color: KColors.baobab)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Semantics(
                      label: '${_code.length} chiffres saisis sur $_length',
                      excludeSemantics: true,
                      child: Row(
                        children: [
                          for (var i = 0; i < _length; i++) ...[
                            if (i > 0) const SizedBox(width: 8),
                            Expanded(
                              child: Container(
                                height: 56,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: KColors.surface,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: _error
                                        ? KColors.sortie
                                        : (i <= _code.length ? KColors.baobab : KColors.champ),
                                    width: i == _code.length ? 2 : 1,
                                  ),
                                ),
                                child: Text(
                                  i < _code.length ? _code[i] : '',
                                  style: KText.display(24, weight: 700, color: KColors.encre),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (_error)
                      Text(
                        'Code incorrect. Vérifiez le dernier code reçu.',
                        style: KText.sans(13, weight: 600, color: KColors.sortie),
                      )
                    else
                      Text(
                        'Démo : n\'importe quel code à 6 chiffres (sauf 000000).',
                        style: KText.sans(13, color: KColors.encreDouce),
                      ),
                    const SizedBox(height: 12),
                    Wrap(
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text('Pas reçu ? ', style: KText.sans(14, color: KColors.encreDouce)),
                        if (_secondsLeft > 0)
                          Text('Renvoyer dans $timer', style: KText.sans(14, weight: 600, color: KColors.encreDouce))
                        else
                          TextButton(
                            onPressed: () => _resend(draft.channel),
                            child: Text('Renvoyer', style: KText.sans(14, weight: 700, color: KColors.baobab)),
                          ),
                        if (draft.channel == OtpChannel.sms)
                          TextButton(
                            onPressed: () => _resend(OtpChannel.whatsapp),
                            child: Text(
                              'Recevoir par WhatsApp',
                              style: KText.sans(14, weight: 700, color: KColors.baobab),
                            ),
                          ),
                      ],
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
                  if (_code.length < _length) {
                    setState(() {
                      _code += d;
                      _error = false;
                    });
                  }
                },
                onDelete: () {
                  if (_code.isNotEmpty) {
                    setState(() => _code = _code.substring(0, _code.length - 1));
                  }
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: KButton(
                label: 'Vérifier',
                busy: _busy,
                onPressed: _code.length == _length ? _verify : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
