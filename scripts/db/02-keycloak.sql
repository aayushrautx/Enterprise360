-- Run as postgres superuser:
--   psql -U postgres -v password=your-secret -f 02-keycloak.sql
--
-- Keycloak manages its own DDL (tables, indices, sequences).
-- All we need: a user and an empty database it owns.
-- Idempotent: safe to re-run.

\set ON_ERROR_STOP on

-- Create user only if it does not exist
SELECT format(
    'CREATE USER keycloak_user WITH LOGIN PASSWORD %L',
    :'password'
)
WHERE NOT EXISTS (
    SELECT FROM pg_roles WHERE rolname = 'keycloak_user'
)
\gexec

-- Create database only if it does not exist
SELECT 'CREATE DATABASE keycloak OWNER keycloak_user'
WHERE NOT EXISTS (
    SELECT FROM pg_database WHERE datname = 'keycloak'
)
\gexec

\c keycloak

ALTER ROLE keycloak_user
    IN DATABASE keycloak
    SET search_path TO public;
