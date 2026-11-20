-- Runs only inside the disposable phase1_sandbox container at first init.
-- NOLOGIN capability groups and synthetic principals; no real application credential is reused.
CREATE ROLE crm_owner NOLOGIN NOINHERIT;
CREATE ROLE crm_migrator NOLOGIN NOINHERIT;
CREATE ROLE crm_runtime NOLOGIN NOINHERIT;
CREATE ROLE crm_platform_admin NOLOGIN NOINHERIT;
CREATE ROLE crm_retention_worker NOLOGIN NOINHERIT;

-- Synthetic test principals exercise explicit role membership without any login credentials.
CREATE ROLE phase1_platform_admin_test NOLOGIN INHERIT;
CREATE ROLE phase1_retention_worker_test NOLOGIN INHERIT;
GRANT crm_platform_admin TO phase1_platform_admin_test;
GRANT crm_retention_worker TO phase1_retention_worker_test;

-- The migrator can SET ROLE to the non-login schema owner for controlled migrations.
GRANT crm_owner TO crm_migrator;

ALTER DATABASE phase1_sandbox OWNER TO crm_owner;
