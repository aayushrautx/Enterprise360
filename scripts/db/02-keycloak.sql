-- Run as postgres superuser:
--   psql -U postgres -v password=your-secret -f 02-keycloak.sql
--
-- Keycloak manages its own DDL (tables, indices, sequences).
-- All we need: a user and an empty database it owns.
-- Idempotent: safe to re-run.

\set ON_ERROR_STOP on

DO $$
BEGIN
  IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'keycloak_user') THEN
    EXECUTE format(
      'CREATE USER keycloak_user WITH LOGIN PASSWORD %L',
      :'password'
    );
    RAISE NOTICE 'Created role keycloak_user';
  ELSE
    RAISE NOTICE 'Role keycloak_user already exists, skipping';
  END IF;
END;
$$;

SELECT 'CREATE DATABASE keycloak OWNER keycloak_user'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'keycloak') \gexec

\c keycloak

ALTER ROLE keycloak_user
    IN DATABASE keycloak
    SET search_path TO public;
