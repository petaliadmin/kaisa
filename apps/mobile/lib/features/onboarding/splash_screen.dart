import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../app/theme/colors.dart';
import '../../app/theme/typography.dart';
import '../../shared/widgets/kaisa_logo.dart';
import '../session/session_controller.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bar = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  )..forward();
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 1500), _next);
  }

  void _next() {
    if (!mounted) return;
    final stage = ref.read(sessionControllerProvider).stage;
    context.go(stage == SessionStage.noAccount ? Routes.intro : Routes.unlock);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _bar.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: KColors.baobab,
      body: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: _next,
        child: SafeArea(
          child: SizedBox(
            width: double.infinity,
            child: Column(
              children: [
                const Spacer(),
                const KaisaLogo(size: 104, inverse: true),
                const SizedBox(height: 18),
                Text(
                  'kaïsa',
                  style: KText.display(44, color: KColors.surBaobab, letterSpacing: -1.7),
                ),
                const SizedBox(height: 6),
                Text(
                  'Chaque franc à sa place.',
                  style: KText.sans(15, color: KColors.baobabClair),
                ),
                const SizedBox(height: 40),
                SizedBox(
                  width: 120,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: AnimatedBuilder(
                      animation: _bar,
                      builder: (_, __) => LinearProgressIndicator(
                        value: _bar.value,
                        minHeight: 4,
                        color: KColors.ocre,
                        backgroundColor: KColors.voile18,
                      ),
                    ),
                  ),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.only(bottom: 28),
                  child: Text(
                    'Vos données restent sur votre téléphone\nmême sans connexion · v0.1 démo',
                    textAlign: TextAlign.center,
                    style: KText.sans(12, color: KColors.baobabClair, height: 1.5),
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
