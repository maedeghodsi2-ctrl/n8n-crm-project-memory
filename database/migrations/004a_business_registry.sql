-- Phase 1 additive Business Registry prerequisite
-- Migration: 004a_business_registry. Validate only in isolated PostgreSQL 17.11 sandbox.
-- M005 owns retained lifecycle events, retention bootstrap and ordinary lifecycle APIs.
-- Never apply to live crm_state. The legacy 005 provider-poll prototype is excluded.
BEGIN;
SET LOCAL ROLE crm_owner;
DO $preflight$
BEGIN
 IF to_regclass('crm_control.schema_migrations') IS NULL
 OR to_regclass('crm_control.channel_accounts') IS NULL
 OR to_regclass('crm_runtime.customer_state') IS NULL
 OR to_regclass('crm_identity.customer_channel_identities') IS NULL
 OR to_regclass('crm_identity.identity_operations') IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='55000', MESSAGE='004a requires complete frozen migrations 001-004';
 END IF;
 IF to_regclass('crm_control.business_registry') IS NOT NULL THEN
  RAISE EXCEPTION USING ERRCODE='42P07', MESSAGE='Business Registry already exists; inspect target';
 END IF;
END;
$preflight$;
CREATE TABLE crm_control.business_registry (
 business_id text PRIMARY KEY,
 business_status text NOT NULL DEFAULT 'REGISTERED'
  CHECK (business_status IN ('REGISTERED','ACTIVE','SUSPENDED','OFFBOARDING','TERMINATED')),
 lifecycle_version bigint NOT NULL DEFAULT 1 CHECK (lifecycle_version>=1),
 created_at timestamptz NOT NULL DEFAULT pg_catalog.clock_timestamp(),
 updated_at timestamptz NOT NULL DEFAULT pg_catalog.clock_timestamp(),
 lifecycle_changed_at timestamptz NOT NULL DEFAULT pg_catalog.clock_timestamp(),
 creation_reference text NOT NULL CHECK (pg_catalog.btrim(creation_reference)<>''),
 CHECK (business_id<>'' AND business_id !~ '^[[:space:]]*$'
        AND business_id !~ '^[[:space:]]|[[:space:]]$')
);
COMMENT ON TABLE crm_control.business_registry IS
 'Canonical immutable Business_ID root. Retained lifecycle events and normal write APIs are introduced by M005.';
COMMENT ON COLUMN crm_control.business_registry.business_id IS
 'Opaque immutable TEXT authority; never derive from name, customer, message, Sheet row or model output.';
CREATE FUNCTION crm_control.reject_business_registry_identity_mutation()
RETURNS trigger LANGUAGE plpgsql SET search_path=pg_catalog,crm_control
AS $function$
BEGIN
 IF TG_OP='DELETE' THEN
  RAISE EXCEPTION USING ERRCODE='55000', MESSAGE='Business_ID registry rows cannot be deleted';
 END IF;
 IF NEW.business_id IS DISTINCT FROM OLD.business_id THEN
  RAISE EXCEPTION USING ERRCODE='55000', MESSAGE='Business_ID is immutable';
 END IF;
 RETURN NEW;
END;
$function$;
CREATE TRIGGER business_registry_identity_immutable
BEFORE UPDATE OR DELETE ON crm_control.business_registry
FOR EACH ROW EXECUTE FUNCTION crm_control.reject_business_registry_identity_mutation();
CREATE FUNCTION crm_control.enforce_active_business_for_channel_account()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_business_status text;
BEGIN
 IF NOT NEW.enabled THEN RETURN NEW; END IF;
 SELECT br.business_status INTO v_business_status
 FROM crm_control.business_registry br WHERE br.business_id=NEW.business_id FOR SHARE;
 IF NOT FOUND THEN
  RAISE EXCEPTION USING ERRCODE='23503', MESSAGE='cannot enable channel for unregistered Business_ID';
 END IF;
 IF v_business_status<>'ACTIVE' THEN
  RAISE EXCEPTION USING ERRCODE='23514', MESSAGE='channel enablement requires Business_Status ACTIVE';
 END IF;
 RETURN NEW;
END;
$function$;
CREATE TRIGGER channel_accounts_business_active_enable_guard
BEFORE INSERT OR UPDATE ON crm_control.channel_accounts
FOR EACH ROW EXECUTE FUNCTION crm_control.enforce_active_business_for_channel_account();
CREATE FUNCTION crm_control.enforce_business_channel_fence()
RETURNS trigger LANGUAGE plpgsql SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_enabled_accounts bigint;
BEGIN
 IF NEW.business_status IS DISTINCT FROM OLD.business_status AND NEW.business_status<>'ACTIVE' THEN
  SELECT count(*) INTO v_enabled_accounts FROM crm_control.channel_accounts ca
  WHERE ca.business_id=OLD.business_id AND ca.enabled;
  IF v_enabled_accounts>0 THEN
   RAISE EXCEPTION USING ERRCODE='23514', MESSAGE='disable all enabled channels before leaving ACTIVE';
  END IF;
 END IF;
 RETURN NEW;
END;
$function$;
CREATE TRIGGER business_registry_channel_fence
BEFORE UPDATE OF business_status ON crm_control.business_registry
FOR EACH ROW WHEN (OLD.business_status IS DISTINCT FROM NEW.business_status)
EXECUTE FUNCTION crm_control.enforce_business_channel_fence();
ALTER TABLE crm_identity.customer_channel_identities
 ADD CONSTRAINT customer_channel_identities_identity_scope_uq
 UNIQUE(identity_id,business_id,channel,channel_account_id);
-- NOT VALID preserves legacy rows for manifest-backed reconciliation; new/updated rows are enforced.
ALTER TABLE crm_control.channel_accounts
 ADD CONSTRAINT channel_accounts_business_registry_fk FOREIGN KEY(business_id)
 REFERENCES crm_control.business_registry(business_id) ON UPDATE RESTRICT ON DELETE RESTRICT NOT VALID;
ALTER TABLE crm_runtime.customer_state
 ADD CONSTRAINT customer_state_business_registry_fk FOREIGN KEY(business_id)
 REFERENCES crm_control.business_registry(business_id) ON UPDATE RESTRICT ON DELETE RESTRICT NOT VALID;
ALTER TABLE crm_identity.identity_operations
 ADD CONSTRAINT identity_operations_business_registry_fk FOREIGN KEY(business_id)
 REFERENCES crm_control.business_registry(business_id) ON UPDATE RESTRICT ON DELETE RESTRICT NOT VALID;
ALTER TABLE crm_identity.identity_operations
 ADD CONSTRAINT identity_operations_identity_scope_fk
 FOREIGN KEY(identity_id,business_id,channel,channel_account_id)
 REFERENCES crm_identity.customer_channel_identities(identity_id,business_id,channel,channel_account_id)
 ON UPDATE RESTRICT ON DELETE RESTRICT NOT VALID;
-- Count-only reconciliation view; no identifiers or customer/provider content.
CREATE VIEW crm_control.business_registry_fk_preflight AS
SELECT
 (SELECT count(*)::bigint FROM crm_control.channel_accounts ca
  LEFT JOIN crm_control.business_registry br USING(business_id) WHERE br.business_id IS NULL) AS unregistered_channel_accounts,
 (SELECT count(*)::bigint FROM crm_runtime.customer_state cs
  LEFT JOIN crm_control.business_registry br USING(business_id) WHERE br.business_id IS NULL) AS unregistered_customer_states,
 (SELECT count(*)::bigint FROM crm_identity.identity_operations io
  LEFT JOIN crm_control.business_registry br USING(business_id) WHERE br.business_id IS NULL) AS unregistered_identity_operations,
 (SELECT count(*)::bigint FROM crm_identity.identity_operations io
  LEFT JOIN crm_identity.customer_channel_identities ci
   ON ci.identity_id=io.identity_id AND ci.business_id=io.business_id
   AND ci.channel=io.channel AND ci.channel_account_id=io.channel_account_id
  WHERE ci.identity_id IS NULL) AS identity_operation_scope_mismatches;
REVOKE ALL ON TABLE crm_control.business_registry FROM PUBLIC,crm_runtime,crm_migrator;
REVOKE ALL ON TABLE crm_control.business_registry_fk_preflight FROM PUBLIC,crm_runtime,crm_migrator;
REVOKE ALL ON FUNCTION crm_control.reject_business_registry_identity_mutation() FROM PUBLIC,crm_runtime,crm_migrator;
REVOKE ALL ON FUNCTION crm_control.enforce_active_business_for_channel_account() FROM PUBLIC,crm_runtime,crm_migrator;
REVOKE ALL ON FUNCTION crm_control.enforce_business_channel_fence() FROM PUBLIC,crm_runtime,crm_migrator;
INSERT INTO crm_control.schema_migrations(migration_id,description,checksum_sha256)
VALUES('004a_business_registry','Add canonical Business_ID root and tenant/identity scope constraints','01195a1ec9aa86274a4cfbb9d6dc583699f3398c3a5e7a9b31af00e5834a6b8a');
COMMIT;
-- No real Business_ID import occurs here. NOT VALID FKs await authoritative manifest reconciliation.
-- M005 creates the retained lifecycle ledger and API. 005_phase1_provider_update_poll_state.sql is excluded.
