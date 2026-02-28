-- 01_init.sql
-- Runs automatically on first container start.
-- Creates the separate metadata database that Superset needs.

-- Create superset metadata database (the main dataplatform DB is
-- already created by POSTGRES_DB env var).
SELECT 'CREATE DATABASE superset'
  WHERE NOT EXISTS (
    SELECT FROM pg_database WHERE datname = 'superset'
  )\gexec

-- Grant all privileges on both databases to the admin user.
GRANT ALL PRIVILEGES ON DATABASE superset TO :POSTGRES_USER;
GRANT ALL PRIVILEGES ON DATABASE dataplatform TO :POSTGRES_USER;
