import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../app/theme/colors.dart';
import '../../app/theme/typography.dart';
import '../../shared/widgets/buttons.dart';
import '../../shared/widgets/common.dart';

/// Écrans déjà maquettés, prévus pour le lot 2.
class ComingSoonScreen extends StatelessWidget {
  const ComingSoonScreen({super.key, required this.feature});

  final String feature;

  static const _features = {
    'factures': ('Factures et devis', Icons.description_outlined,
        'Numérotation automatique, TVA 18 %, lien de paiement Wave et Orange Money, relances WhatsApp.'),
    'programmes': ('Paiements programmés', Icons.event_repeat_rounded,
        'Salaires, loyer, fournisseurs : une fois, chaque semaine ou chaque mois, avec double validation et contrôle du solde 3 jours avant.'),
    'comptes': ('Caisses et comptes', Icons.account_balance_wallet_outlined,
        'Caisses espèces, Wave Business, Orange Money, Free Money et banque réunis, avec rapprochement automatique.'),
    'cloture': ('Clôture de caisse', Icons.lock_outline_rounded,
        'Comptage des billets, écart calculé, explication obligatoire, envoi au gérant.'),
    'equipe': ('Équipe et rôles', Icons.groups_outlined,
        'Gérant, responsable, caissier, comptable : chacun voit et fait seulement ce qui le concerne.'),
    'securite': ('Code secret et empreinte', Icons.fingerprint_rounded,
        'Changer de code secret, activer ou couper l\'empreinte, voir les appareils connectés.'),
    'langue': ('Langue', Icons.language_rounded,
        'Français et wolof (textes wolof en cours de relecture par un locuteur natif).'),
  };

  @override
  Widget build(BuildContext context) {
    final (title, icon, text) = _features[feature] ??
        ('Bientôt disponible', Icons.construction_rounded, 'Cet écran arrive dans un prochain lot.');

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            KHeader(title: title),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 96,
                      height: 96,
                      decoration: BoxDecoration(color: KColors.baobabClair, borderRadius: BorderRadius.circular(28)),
                      child: Icon(icon, size: 44, color: KColors.baobab),
                    ),
                    const SizedBox(height: 20),
                    Text('Prévu pour le lot 2', style: KText.titre2.copyWith(color: KColors.encre)),
                    const SizedBox(height: 8),
                    Text(
                      text,
                      textAlign: TextAlign.center,
                      style: KText.sans(15, color: KColors.encreDouce, height: 1.5),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'La maquette est prête.',
                      style: KText.sans(13, weight: 600, color: KColors.encreDouce),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: KButton(
                label: "Retour à l'accueil",
                variant: KButtonVariant.secondary,
                onPressed: () => context.go(Routes.home),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
