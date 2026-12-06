#!/bin/sh
# Exécuté une seule fois, au premier démarrage du volume Postgres.
# Trois rôles :
#   kaisa_owner    : superutilisateur local (image Docker), jamais utilisé par le code
#   kaisa_migrator : propriétaire des schémas, utilisé uniquement par les migrations
#   kaisa_app      : utilisé par l'API et le worker ; soumis à la RLS, ne peut pas modifier le grand livre
set -eu

psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname "$POSTGRES_DB" <<SQL
CREATE ROLE kaisa_migrator LOGIN PASSWORD '${MIGRATOR_DB_PASSWORD}' NOSUPERUSER NOBYPASSRLS;
CREATE ROLE kaisa_app      LOGIN PASSWORD '${APP_DB_PASSWORD}'      NOSUPERUSER NOBYPASSRLS NOCREATEDB NOCREATEROLE;

REVOKE ALL ON DATABASE ${POSTGRES_DB} FROM PUBLIC;
GRANT CONNECT ON DATABASE ${POSTGRES_DB} TO kaisa_migrator, kaisa_app;
GRANT CREATE  ON DATABASE ${POSTGRES_DB} TO kaisa_migrator;

REVOKE CREATE ON SCHEMA public FROM PUBLIC;

CREATE EXTENSION IF NOT EXISTS pgcrypto;
CREATE EXTENSION IF NOT EXISTS pg_stat_statements;

-- Les droits fins (SELECT/INSERT par schéma, EXECUTE sur ledger.post_entry, etc.)
-- sont accordés par les migrations, pas ici.
SQL
