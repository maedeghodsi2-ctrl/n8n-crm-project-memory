-- PHASE 4 — PostgreSQL least-privilege roles
-- STATUS: DESIGN DRAFT ONLY — DO NOT RUN.
-- Review hardening (2026-11-21): preflight both roles and exact target first,
-- then provision roles and grants atomically in a single transaction.
--
-- Live read-only privilege probe showed that the existing n8n credential
-- "CRM PostgreSQL - Local" is SUPERUSER=true and BYPASSRLS=true, owns the
-- Inbox table, and can create roles/databases/schema objects and TRUNCATE.
-- It is too powerful for routine operational workers.
--
-- This draft intentionally contains NO password. Set passwords only through
-- pgAdmin's secure role UI or psql's interactive \password command.
--
-- Preconditions:
--   1. Complete n8n volume/DB backup and isolated restore are proven.
--   2. Use a controlled PostgreSQL administration session.
--   3. Verify role names do not already exist and inspect memberships.
--   4. Create separate n8n credentials after setting passwords out of band.
--   5. Bind runtime credentials only to operational workflows.

BEGIN;

-- Pin execution to the live Phase 4 database, not the separate n8n stage DB.
DO $target_preflight$
BEGIN
  IF current_database() <> 'crm_state' THEN
    RAISE EXCEPTION 'Wrong database: expected crm_state, received %', current_database();
  END IF;
  IF to_regnamespace('phase4_smsir') IS NULL THEN
    RAISE EXCEPTION 'Required schema phase4_smsir does not exist';
  END IF;
  IF to_regclass('phase4_smsir.inbound_receipt_ledger') IS NULL THEN
    RAISE EXCEPTION 'Required table phase4_smsir.inbound_receipt_ledger does not exist';
  END IF;
  IF EXISTS (
    SELECT 1 FROM pg_roles
    WHERE rolname IN ('phase4_smsir_runtime', 'phase4_smsir_audit')
  ) THEN
    RAISE EXCEPTION
      'One or more proposed roles already exist; inspect manually before any role changes';
  END IF;
END
$target_preflight$;

-- A. Runtime role: only DML required by the operational inbound worker.
DO $create_runtime$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'phase4_smsir_runtime') THEN
    RAISE EXCEPTION 'Role phase4_smsir_runtime already exists; inspect it instead of re-creating or altering it';
  END IF;

  CREATE ROLE phase4_smsir_runtime
    LOGIN
    NOSUPERUSER
    NOCREATEDB
    NOCREATEROLE
    NOINHERIT
    NOREPLICATION
    NOBYPASSRLS;
END
$create_runtime$;

-- Set a strong unique password OUT OF BAND:
--   psql interactive: \password phase4_smsir_runtime
--   or pgAdmin: Login/Group Roles -> phase4_smsir_runtime -> Definition -> Password
-- Never place the password in a workflow, SQL node, GitHub, or execution data.
-- Grant CONNECT directly as well as relying on the current PUBLIC default.
-- This survives a future REVOKE CONNECT FROM PUBLIC on this database.
DO $grant_runtime_connect$
BEGIN
  EXECUTE format(
    'GRANT CONNECT ON DATABASE %I TO phase4_smsir_runtime',
    current_database()
  );
END
$grant_runtime_connect$;

GRANT USAGE ON SCHEMA phase4_smsir TO phase4_smsir_runtime;

-- Inbox is needed for Intake INSERT, worker SELECT, and atomic claim/finalize UPDATE.
REVOKE ALL PRIVILEGES ON TABLE phase4_smsir.inbound_receipt_ledger FROM phase4_smsir_runtime;
GRANT SELECT, INSERT, UPDATE
  ON TABLE phase4_smsir.inbound_receipt_ledger
  TO phase4_smsir_runtime;

-- Add this grant only AFTER the reviewed suppression ledger migration is applied:
-- REVOKE ALL PRIVILEGES ON TABLE phase4_smsir.inbound_suppression_ledger FROM phase4_smsir_runtime;
-- GRANT SELECT, INSERT, UPDATE
--   ON TABLE phase4_smsir.inbound_suppression_ledger
--   TO phase4_smsir_runtime;

-- Do not grant DELETE, TRUNCATE, REFERENCES, TRIGGER, CREATE, role management,
-- database creation, replication, table ownership or BYPASSRLS to the runtime role.
-- Do not grant inbound_action_confirmation until a reviewed operational worker
-- proves it needs that table; the only Processor currently using it is synthetic-only.

-- B. Read-only schema audit role.
DO $create_audit$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'phase4_smsir_audit') THEN
    RAISE EXCEPTION 'Role phase4_smsir_audit already exists; inspect it instead of re-creating or altering it';
  END IF;

  CREATE ROLE phase4_smsir_audit
    LOGIN
    NOSUPERUSER
    NOCREATEDB
    NOCREATEROLE
    NOINHERIT
    NOREPLICATION
    NOBYPASSRLS;
END
$create_audit$;

-- Set its password out of band using the same secure method.
DO $grant_audit_connect$
BEGIN
  EXECUTE format(
    'GRANT CONNECT ON DATABASE %I TO phase4_smsir_audit',
    current_database()
  );
END
$grant_audit_connect$;

GRANT USAGE ON SCHEMA phase4_smsir TO phase4_smsir_audit;
GRANT SELECT ON TABLE phase4_smsir.inbound_receipt_ledger TO phase4_smsir_audit;

-- After the suppression ledger exists, grant SELECT:
-- GRANT SELECT ON TABLE phase4_smsir.inbound_suppression_ledger TO phase4_smsir_audit;

-- C. Read-only verification queries (run after role/password setup).
-- SELECT rolname, rolsuper, rolcreatedb, rolcreaterole, rolreplication,
--        rolbypassrls, rolinherit, rolcanlogin
-- FROM pg_roles
-- WHERE rolname IN ('phase4_smsir_runtime', 'phase4_smsir_audit')
-- ORDER BY rolname;
--
-- SELECT
--   has_schema_privilege('phase4_smsir_runtime', 'phase4_smsir', 'USAGE') AS runtime_schema_usage,
--   has_schema_privilege('phase4_smsir_runtime', 'phase4_smsir', 'CREATE') AS runtime_schema_create,
--   has_table_privilege('phase4_smsir_runtime', 'phase4_smsir.inbound_receipt_ledger', 'SELECT') AS runtime_inbox_select,
--   has_table_privilege('phase4_smsir_runtime', 'phase4_smsir.inbound_receipt_ledger', 'INSERT') AS runtime_inbox_insert,
--   has_table_privilege('phase4_smsir_runtime', 'phase4_smsir.inbound_receipt_ledger', 'UPDATE') AS runtime_inbox_update,
--   has_table_privilege('phase4_smsir_runtime', 'phase4_smsir.inbound_receipt_ledger', 'DELETE') AS runtime_inbox_delete,
--   has_table_privilege('phase4_smsir_runtime', 'phase4_smsir.inbound_receipt_ledger', 'TRUNCATE') AS runtime_inbox_truncate,
--   has_table_privilege('phase4_smsir_audit', 'phase4_smsir.inbound_receipt_ledger', 'SELECT') AS audit_inbox_select,
--   has_table_privilege('phase4_smsir_audit', 'phase4_smsir.inbound_receipt_ledger', 'UPDATE') AS audit_inbox_update;
--
-- Expected: runtime SELECT/INSERT/UPDATE=true; DELETE/TRUNCATE/CREATE=false.
-- Audit SELECT=true; INSERT/UPDATE/DELETE/TRUNCATE/CREATE=false.
-- Never select or display password/credential secret values.

COMMIT;
