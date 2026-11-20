-- Runs only inside the disposable phase1_sandbox container at first init.
-- These are NOLOGIN group roles; no real application/database credential is reused.
CREATE ROLE crm_owner NOLOGIN NOINHERIT;
CREATE ROLE crm_migrator NOLOGIN NOINHERIT;
CREATE ROLE crm_runtime NOLOGIN NOINHERIT;
CREATE ROLE crm_platform_admin NOLOGIN NOINHERIT;
CREATE ROLE crm_retention_worker NOLOGIN NOINHERIT;

-- Synthetic test principals exercise capability membership without real login credentials.
CREATE ROLE phase1_platform_admin_test NOLOGIN INHERIT;
CREATE ROLE phase1_retention_worker_test NOLOGIN INHERIT;
GRANT crm_platform_admin TO phase1_platform_admin_test;
GRANT crm_retention_worker TO phase1_retention_worker_test;
CREATE ROLE crm_platform_admin NOLOGIN NOINHERIT;
CREATE ROLE crm_retention_worker NOLOGIN NOINHERIT;

-- Synthetic test principals exercise exact capability grants without real login credentials.
CREATE ROLE phase1_platform_admin_test NOLOGIN INHERIT;
CREATE ROLE phase1_retention_worker_test NOLOGIN INHERIT;
GRANT crm_platform_admin TO phase1_platform_admin_test;
GRANT crm_retention_worker TO phase1_retention_worker_test;

-- The migrator can SET ROLE to the non-login schema owner for controlled migrations.
GRANT crm_owner TO crm_migrator;

ALTER DATABASE phase1_sandbox OWNER TO crm_owner;
