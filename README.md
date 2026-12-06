# Kaïsa

Application sénégalaise pour encaisser, décaisser, programmer des paiements et tenir la comptabilité de toute structure (boutique, PME, association, école). « Chaque franc à sa place. »

## Contenu du dépôt

| Dossier | Contenu | État |
| --- | --- | --- |
| `apps/mobile` | App Flutter (Android d'abord), hors connexion | Lot 1 avec données fictives — voir son README |
| `apps/api` | API NestJS + worker (Docker) | Dockerfile prêt, code à venir |
| `infra/` | Rôles Postgres, compose de production (API, worker, Redis, Caddy) | Prêt |
| `docker-compose.yml` | Environnement local : Postgres 17, Redis, MinIO, API, worker | Prêt |
| `.github/workflows` | CI (tests sur vrai Postgres, image, Trivy, Flutter, gitleaks) et déploiement | Prêt |

## Démarrer

```bash
cp .env.example .env
docker compose up -d postgres redis minio minio-init   # l'API arrive dans un prochain lot
cd apps/mobile && flutter run                         # voir apps/mobile/README.md
```

## Règles du produit

- Kaïsa ne détient jamais les fonds : l'argent va directement sur les comptes Wave / Orange Money / banque des structures.
- Le grand livre est immuable : une correction est une opération inverse.
- Montants en entiers (francs CFA), clés d'idempotence sur toute écriture.
- Android d'entrée de gamme, réseau faible, 7 jours hors connexion.
