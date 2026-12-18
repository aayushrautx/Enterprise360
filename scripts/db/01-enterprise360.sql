-- Run as postgres superuser:
--   psql -U postgres -v password=your-secret -f 01-enterprise360.sql
--
-- Idempotent: safe to re-run; existing objects are left untouched.

\set ON_ERROR_STOP on

DO $$
BEGIN
  IF NOT EXISTS (SELECT FROM pg_roles WHERE rolname = 'enterprise360') THEN
    EXECUTE format(
      'CREATE USER enterprise360 WITH LOGIN PASSWORD %L',
      :'password'
    );
    RAISE NOTICE 'Created role enterprise360';
  ELSE
    RAISE NOTICE 'Role enterprise360 already exists, skipping';
  END IF;
END;
$$;

SELECT 'CREATE DATABASE'
WHERE NOT EXISTS (SELECT FROM pg_database WHERE datname = 'enterprise360') \gexec

-- Only runs when the database was just created above; harmless if skipped.
DO $$
BEGIN
  IF EXISTS (SELECT FROM pg_database WHERE datname = 'enterprise360') THEN
    PERFORM pg_catalog.set_config('search_path', '', false);
  END IF;
END;
$$;

-- Must connect before granting schema-level privileges
\c enterprise360

GRANT ALL PRIVILEGES ON SCHEMA public TO enterprise360;

ALTER ROLE enterprise360
    IN DATABASE enterprise360
    SET search_path TO public;
