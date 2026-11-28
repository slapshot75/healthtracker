#!/bin/sh
# Läuft beim ersten Start der Datenbank (leeres Volume), vor den SQL-Dateien.
# Legt die Rollen an, die PostgREST, GoTrue und die RLS-Policies erwarten.
set -e
psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname postgres \
  -v rest_pw="$REST_DB_PASSWORD" -v auth_pw="$AUTH_DB_PASSWORD" <<'EOSQL'
DO $$ BEGIN
  IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'anon') THEN
    CREATE ROLE anon NOLOGIN NOINHERIT;
  END IF;
  IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'authenticated') THEN
    CREATE ROLE authenticated NOLOGIN NOINHERIT;
  END IF;
  IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'service_role') THEN
    CREATE ROLE service_role NOLOGIN NOINHERIT BYPASSRLS;
  END IF;
  IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'authenticator') THEN
    CREATE ROLE authenticator LOGIN NOINHERIT;
  END IF;
  IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'supabase_auth_admin') THEN
    CREATE ROLE supabase_auth_admin LOGIN NOINHERIT CREATEROLE;
  END IF;
END $$;
GRANT anon, authenticated, service_role TO authenticator;
CREATE SCHEMA IF NOT EXISTS auth AUTHORIZATION supabase_auth_admin;
GRANT USAGE ON SCHEMA public TO anon, authenticated, service_role;
-- GoTrue legt seine Tabellen im Schema auth an (nicht in public)
ALTER ROLE supabase_auth_admin SET search_path TO auth;
-- Tabellen/Sequenzen, die später angelegt werden, bekommen die Rechte automatisch.
-- Zugriff regelt RLS (nur "authenticated" hat Policies).
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON TABLES TO anon, authenticated, service_role;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON SEQUENCES TO anon, authenticated, service_role;
EOSQL

# Passwörter separat setzen (Variablen aus der Umgebung, nicht in SQL-Text)
psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname postgres \
  -v rest_pw="$REST_DB_PASSWORD" -v auth_pw="$AUTH_DB_PASSWORD" <<'EOSQL'
ALTER ROLE authenticator WITH PASSWORD :'rest_pw';
ALTER ROLE supabase_auth_admin WITH PASSWORD :'auth_pw';
EOSQL
