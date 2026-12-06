# Kaïsa — app mobile (Flutter)

Lot 1 : app complète **avec données fictives**, sans back-end. Tous les écrans du lot 1 sont branchés sur des dépôts en mémoire qui reproduisent les vraies règles (idempotence, grand livre immuable, validation au-delà de 50 000 F, hors connexion).

## Lancer l'app

### Windows : en une commande

```powershell
git clone -b feat/app-mobile-lot-1 https://github.com/petaliadmin/kaisa $HOME\source\kaisa
cd $HOME\source\kaisa
powershell -ExecutionPolicy Bypass -File .\scripts\lancer-mobile.ps1
```

Le script vérifie Flutter, prépare `android/` et `web/`, lance les tests, puis démarre l'app sur un téléphone Android branché, sinon un émulateur, sinon Chrome. Options : `-Appareil chrome`, `-SansTests`.

### À la main

Prérequis : Flutter **3.32 ou plus récent** (stable), un Android ou un émulateur.

```bash
cd apps/mobile
# Première fois uniquement : génère les dossiers android/ et ios/ sans toucher à lib/ ni à test/
flutter create . --org sn.kaisa --project-name kaisa_mobile --platforms android,ios
flutter pub get
flutter test
flutter run
```

Puis dans `android/app/src/main/AndroidManifest.xml`, remplacer `android:label="kaisa_mobile"` par `android:label="Kaïsa"`.

## Parcours de démonstration

| Parcours | Comment |
| --- | --- |
| Compte existant | Démarrage → « J'ai déjà un compte » → code secret **1234** (ou l'empreinte, simulée) |
| Inscription | Démarrage → Commencer → type de structure → numéro (77…, 70…, 76…) → n'importe quel code SMS à 6 chiffres (`000000` = erreur) → structure → code secret |
| Encaisser en espèces | Accueil → Encaisser → montant → Encaisser → reçu |
| Encaisser par Wave | Choisir Wave → « Demander » → QR (démo) → paiement confirmé tout seul après 7 s, ou « Déclarer » |
| Décaisser | Accueil → Décaisser → montant → catégorie → enregistrer (au-delà de 50 000 F : « à valider ») |
| Annuler une opération | Opérations → une opération → « Annuler cette opération » → motif → une opération inverse apparaît |
| Hors connexion | Plus → « Simuler une coupure réseau » → encaisser → bandeau « en attente » → rebrancher → envoi |

## Architecture

```text
lib/
├── main.dart · app/            # thème (charte), routeur go_router, providers Riverpod
├── core/                       # montants FCFA, UUIDv7, dates FR, téléphone +221 (sans dépendance)
├── domain/                     # modèles purs, contrats des dépôts, calculs de soldes et rapports
├── data/fake/                  # dépôts fictifs + données des maquettes
├── shared/                     # widgets de la charte (pavé, boutons, ligne d'opération, logo)
└── features/                   # un dossier par parcours : onboarding, home, cash_in, cash_out, …
```

- **Brancher le vrai back-end** : implémenter `OperationsRepository`, `PaymentGateway` et `AuthRepository` (`lib/domain/repositories.dart`) avec Drift (base locale chiffrée) + client API généré depuis l'OpenAPI, puis remplacer les `Fake*` dans `lib/app/providers.dart`. Aucun écran ne change.
- **Dépendances** volontairement réduites : `flutter_riverpod`, `go_router`, `flutter_localizations`. Pas d'`intl`, pas de `google_fonts` : les polices Manrope et Plus Jakarta Sans sont embarquées (licence OFL dans `assets/fonts/`).
- **Charte** : sable, baobab, ocre ; une entrée ou une sortie porte toujours son signe et sa flèche ; zones tactiles ≥ 48 px ; texte système agrandi jusqu'à 130 %.

## Lot 2 (maquettes prêtes, écrans « prévu pour le lot 2 »)

Factures et devis, paiements programmés et validation, bénéficiaires, caisses et comptes, clôture de caisse, équipe et rôles, réglages de sécurité, langue.

## À faire avant la production

- Code secret : dériver la clé de la base locale, stockage Keystore (`flutter_secure_storage`), empreinte réelle (`local_auth`).
- Photo du justificatif (`image_picker` + compression WebP), partage WhatsApp et PDF, impression Bluetooth.
- Textes wolof à faire relire par un locuteur natif.
