import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../app/theme/colors.dart';
import '../../app/theme/typography.dart';
import '../../shared/widgets/buttons.dart';
import '../session/session_controller.dart';

class _Slide {
  const _Slide(this.title, this.text, this.color, this.icon);
  final String title;
  final String text;
  final Color color;
  final IconData icon;
}

const _slides = [
  _Slide(
    'Encaissez comme vous voulez',
    'Espèces, Wave, Orange Money, Free Money, carte ou virement : tout arrive '
        'au même endroit, avec un reçu WhatsApp pour le client.',
    KColors.baobab,
    Icons.south_west_rounded,
  ),
  _Slide(
    "Payez à l'heure, sans y penser",
    'Salaires, loyer, fournisseurs : programmez une fois, validez, Kaïsa paie '
        'à la date prévue.',
    KColors.indigo,
    Icons.event_available_rounded,
  ),
  _Slide(
    'La comptabilité se fait toute seule',
    'Chaque franc est classé pour votre comptable (SYSCOHADA). Vous suivez '
        'votre caisse, Kaïsa tient les comptes.',
    KColors.sortie,
    Icons.menu_book_rounded,
  ),
];

class IntroScreen extends ConsumerStatefulWidget {
  const IntroScreen({super.key});

  @override
  ConsumerState<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends ConsumerState<IntroScreen> {
  final _pages = PageController();
  int _index = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _start() => context.go(Routes.structureType);

  void _existingAccount() {
    ref.read(sessionControllerProvider.notifier).useDemoAccount();
    context.go(Routes.unlock);
  }

  @override
  Widget build(BuildContext context) {
    final last = _index == _slides.length - 1;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: _start,
                child: Text('Passer', style: KText.sans(15, weight: 700, color: KColors.baobab)),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _pages,
                itemCount: _slides.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (_, i) => _SlideView(slide: _slides[i]),
              ),
            ),
            Semantics(
              label: 'Écran ${_index + 1} sur ${_slides.length}',
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var i = 0; i < _slides.length; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: i == _index ? 24 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: i == _index ? KColors.baobab : KColors.champ,
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 28, 16, 8),
              child: KButton(
                label: last ? 'Commencer' : 'Suivant',
                onPressed: last
                    ? _start
                    : () => _pages.nextPage(
                          duration: const Duration(milliseconds: 260),
                          curve: Curves.easeOut,
                        ),
              ),
            ),
            TextButton(
              onPressed: _existingAccount,
              child: Text(
                "J'ai déjà un compte",
                style: KText.sans(15, weight: 700, color: KColors.baobab),
              ),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}

class _SlideView extends StatelessWidget {
  const _SlideView({required this.slide});

  final _Slide slide;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 220,
            height: 220,
            decoration: BoxDecoration(
              color: slide.color,
              borderRadius: BorderRadius.circular(48),
            ),
            child: Icon(slide.icon, size: 96, color: KColors.sable),
          ),
          const SizedBox(height: 36),
          Text(
            slide.title,
            textAlign: TextAlign.center,
            style: KText.titre1.copyWith(color: KColors.encre),
          ),
          const SizedBox(height: 12),
          Text(
            slide.text,
            textAlign: TextAlign.center,
            style: KText.sans(16, color: KColors.encreDouce, height: 1.5),
          ),
        ],
      ),
    );
  }
}
