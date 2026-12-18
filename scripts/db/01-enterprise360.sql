-- Run as postgres superuser:
--   psql -U postgres -v password=your-secret -f 01-enterprise360.sql
--
-- Idempotent: safe to re-run; existing objects are left untouched.

\set ON_ERROR_STOP on

-- Create user only if it does not exist
SELECT format(
    'CREATE USER enterprise360 WITH LOGIN PASSWORD %L',
    :'password'
)
WHERE NOT EXISTS (
    SELECT FROM pg_roles WHERE rolname = 'enterprise360'
)
\gexec

-- Create database only if it does not exist
SELECT 'CREATE DATABASE enterprise360 OWNER enterprise360'
WHERE NOT EXISTS (
    SELECT FROM pg_database WHERE datname = 'enterprise360'
)
\gexec

\c enterprise360

GRANT ALL PRIVILEGES ON SCHEMA public TO enterprise360;

ALTER ROLE enterprise360
    IN DATABASE enterprise360
    SET search_path TO public;
