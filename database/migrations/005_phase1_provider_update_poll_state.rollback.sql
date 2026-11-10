-- Rollback for 005_phase1_provider_update_poll_state
-- Read-only API only; no provider cursor, journal, batch or account data is changed.
-- Stop the poller before removing this API. No table privileges were added.

BEGIN;
SET LOCAL ROLE crm_owner;

DROP FUNCTION IF EXISTS crm_runtime.read_provider_update_poll_state(text,text,text);

DELETE FROM crm_control.schema_migrations
WHERE migration_id='005_phase1_provider_update_poll_state';

COMMIT;
