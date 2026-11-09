-- Runs only inside the disposable phase1_sandbox container at first init.
-- These are NOLOGIN group roles; no real application/database credential is reused.
CREATE ROLE crm_owner NOLOGIN NOINHERIT;
CREATE ROLE crm_migrator NOLOGIN NOINHERIT;
CREATE ROLE crm_runtime NOLOGIN NOINHERIT;

-- The migrator can SET ROLE to the non-login schema owner for controlled migrations.
GRANT crm_owner TO crm_migrator;

ALTER DATABASE phase1_sandbox OWNER TO crm_owner;
