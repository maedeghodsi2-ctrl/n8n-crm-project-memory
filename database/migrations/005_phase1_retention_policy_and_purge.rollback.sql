-- Guarded rollback for 005_phase1_retention_policy_and_purge.
-- Disposable PostgreSQL 17 sandbox only. This file never rolls back 004a or legacy unmanifested 005.
BEGIN;
SET LOCAL ROLE crm_owner;

DO $guard$
DECLARE v_rows bigint:=0; v_assigned bigint:=0;
BEGIN
 IF NOT EXISTS(SELECT 1 FROM crm_control.schema_migrations WHERE migration_id='005_phase1_retention_policy_and_purge') THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='M005 ledger row is missing; inspect the target before rollback';
 END IF;
 SELECT
  (SELECT count(*) FROM crm_control.retention_policies) +
  (SELECT count(*) FROM crm_control.platform_retention_policies) +
  (SELECT count(*) FROM crm_control.retention_governance_audit) +
  (SELECT count(*) FROM crm_control.business_lifecycle_events) +
  (SELECT count(*) FROM crm_control.retention_holds) +
  (SELECT count(*) FROM crm_control.retention_purge_runs)
 INTO v_rows;
 IF v_rows<>0 THEN
  RAISE EXCEPTION USING ERRCODE='55000',
   MESSAGE='M005 rollback blocked: retained policies, governance, lifecycle, hold or purge records exist',
   DETAIL=pg_catalog.jsonb_build_object('durable_m005_rows',v_rows)::text;
 END IF;
 SELECT
  (SELECT count(*) FROM crm_runtime.inbound_messages WHERE retention_policy_id IS NOT NULL) +
  (SELECT count(*) FROM crm_runtime.inbound_conflicts WHERE retention_policy_id IS NOT NULL) +
  (SELECT count(*) FROM crm_runtime.response_results WHERE retention_policy_id IS NOT NULL) +
  (SELECT count(*) FROM crm_runtime.response_result_conflicts WHERE retention_policy_id IS NOT NULL) +
  (SELECT count(*) FROM crm_runtime.outbound_outbox WHERE retention_policy_id IS NOT NULL) +
  (SELECT count(*) FROM crm_runtime.outbound_delivery_receipts WHERE retention_policy_id IS NOT NULL) +
  (SELECT count(*) FROM crm_runtime.customer_state_events WHERE retention_policy_id IS NOT NULL) +
  (SELECT count(*) FROM crm_runtime.customer_state_event_conflicts WHERE retention_policy_id IS NOT NULL) +
  (SELECT count(*) FROM crm_runtime.provider_update_journal WHERE retention_policy_id IS NOT NULL) +
  (SELECT count(*) FROM crm_runtime.provider_update_conflicts WHERE retention_policy_id IS NOT NULL) +
  (SELECT count(*) FROM crm_runtime.provider_update_operations WHERE retention_policy_id IS NOT NULL) +
  (SELECT count(*) FROM crm_identity.customer_channel_identities WHERE retention_policy_id IS NOT NULL) +
  (SELECT count(*) FROM crm_identity.identity_operations WHERE retention_policy_id IS NOT NULL)
 INTO v_assigned;
 IF v_assigned<>0 THEN
  RAISE EXCEPTION USING ERRCODE='55000',
   MESSAGE='M005 rollback blocked: existing content rows carry retention assignments',
   DETAIL=pg_catalog.jsonb_build_object('assigned_content_rows',v_assigned)::text;
 END IF;
END;
$guard$;

DROP TRIGGER IF EXISTS retention_inbound_messages ON crm_runtime.inbound_messages;
DROP TRIGGER IF EXISTS retention_inbound_conflicts ON crm_runtime.inbound_conflicts;
DROP TRIGGER IF EXISTS retention_response_results ON crm_runtime.response_results;
DROP TRIGGER IF EXISTS retention_response_conflicts ON crm_runtime.response_result_conflicts;
DROP TRIGGER IF EXISTS retention_outbound_outbox ON crm_runtime.outbound_outbox;
DROP TRIGGER IF EXISTS retention_outbound_receipts ON crm_runtime.outbound_delivery_receipts;
DROP TRIGGER IF EXISTS retention_state_events ON crm_runtime.customer_state_events;
DROP TRIGGER IF EXISTS retention_state_conflicts ON crm_runtime.customer_state_event_conflicts;
DROP TRIGGER IF EXISTS retention_provider_journal ON crm_runtime.provider_update_journal;
DROP TRIGGER IF EXISTS retention_provider_conflicts ON crm_runtime.provider_update_conflicts;
DROP TRIGGER IF EXISTS retention_provider_operations ON crm_runtime.provider_update_operations;
DROP TRIGGER IF EXISTS retention_identity_history ON crm_identity.customer_channel_identities;
DROP TRIGGER IF EXISTS retention_identity_operations ON crm_identity.identity_operations;
DROP TRIGGER IF EXISTS retention_business_events ON crm_control.business_lifecycle_events;
DROP TRIGGER IF EXISTS retention_purge_runs ON crm_control.retention_purge_runs;
DROP TRIGGER IF EXISTS retention_governance_assignment ON crm_control.retention_governance_audit;
DROP TRIGGER IF EXISTS retention_policies_interval_guard ON crm_control.retention_policies;
DROP TRIGGER IF EXISTS platform_retention_policies_interval_guard ON crm_control.platform_retention_policies;
DROP TRIGGER IF EXISTS retention_class_catalog_immutable ON crm_control.retention_record_class_catalog;
DROP TRIGGER IF EXISTS retention_class_targets_immutable ON crm_control.retention_record_class_targets;
DROP TRIGGER IF EXISTS retention_governance_audit_immutable ON crm_control.retention_governance_audit;
DROP TRIGGER IF EXISTS business_lifecycle_events_immutable ON crm_control.business_lifecycle_events;
DROP TRIGGER IF EXISTS retention_purge_runs_immutable ON crm_control.retention_purge_runs;

DROP FUNCTION IF EXISTS crm_control.purge_expired_business_content(text,text,integer,text);
DROP FUNCTION IF EXISTS crm_control.release_retention_hold(uuid,text,text,text);
DROP FUNCTION IF EXISTS crm_control.place_retention_hold(text,text,text,text,text,text,text,text,text,text);
DROP FUNCTION IF EXISTS crm_control.bootstrap_business(text,text,jsonb,text[],text,text);
DROP FUNCTION IF EXISTS crm_control.seed_platform_retention_policy(integer,text,text,jsonb,boolean,text,timestamptz);
DROP FUNCTION IF EXISTS crm_control.assign_business_retention_policy();
DROP FUNCTION IF EXISTS crm_control.assign_platform_retention_policy();
DROP FUNCTION IF EXISTS crm_control.resolve_business_retention_policy(text,text,timestamptz);
DROP FUNCTION IF EXISTS crm_control.resolve_platform_retention_policy(text,timestamptz);
DROP FUNCTION IF EXISTS crm_control.reject_retained_audit_mutation();
DROP FUNCTION IF EXISTS crm_control.validate_retention_policy_interval();

ALTER TABLE crm_runtime.inbound_messages
 DROP COLUMN IF EXISTS retention_policy_id,
 DROP COLUMN IF EXISTS retention_record_class,
 DROP COLUMN IF EXISTS retention_policy_version,
 DROP COLUMN IF EXISTS retention_clock_start_at,
 DROP COLUMN IF EXISTS content_purged_at;
ALTER TABLE crm_runtime.inbound_conflicts
 DROP COLUMN IF EXISTS retention_business_id,
 DROP COLUMN IF EXISTS retention_policy_id,
 DROP COLUMN IF EXISTS retention_record_class,
 DROP COLUMN IF EXISTS retention_policy_version,
 DROP COLUMN IF EXISTS retention_clock_start_at,
 DROP COLUMN IF EXISTS retention_until,
 DROP COLUMN IF EXISTS content_purged_at,
 DROP COLUMN IF EXISTS disposition_status,
 DROP COLUMN IF EXISTS disposition_at,
 DROP COLUMN IF EXISTS disposition_reason;
ALTER TABLE crm_runtime.response_results
 DROP COLUMN IF EXISTS retention_policy_id,
 DROP COLUMN IF EXISTS retention_record_class,
 DROP COLUMN IF EXISTS retention_policy_version,
 DROP COLUMN IF EXISTS retention_clock_start_at,
 DROP COLUMN IF EXISTS retention_until,
 DROP COLUMN IF EXISTS content_purged_at;
ALTER TABLE crm_runtime.response_result_conflicts
 DROP COLUMN IF EXISTS retention_business_id,
 DROP COLUMN IF EXISTS retention_policy_id,
 DROP COLUMN IF EXISTS retention_record_class,
 DROP COLUMN IF EXISTS retention_policy_version,
 DROP COLUMN IF EXISTS retention_clock_start_at,
 DROP COLUMN IF EXISTS retention_until,
 DROP COLUMN IF EXISTS content_purged_at,
 DROP COLUMN IF EXISTS disposition_status,
 DROP COLUMN IF EXISTS disposition_at,
 DROP COLUMN IF EXISTS disposition_reason;
ALTER TABLE crm_runtime.outbound_outbox
 DROP COLUMN IF EXISTS retention_policy_id,
 DROP COLUMN IF EXISTS retention_record_class,
 DROP COLUMN IF EXISTS retention_policy_version,
 DROP COLUMN IF EXISTS retention_clock_start_at,
 DROP COLUMN IF EXISTS retention_until,
 DROP COLUMN IF EXISTS content_purged_at;
ALTER TABLE crm_runtime.outbound_delivery_receipts
 DROP COLUMN IF EXISTS retention_policy_id,
 DROP COLUMN IF EXISTS retention_record_class,
 DROP COLUMN IF EXISTS retention_policy_version,
 DROP COLUMN IF EXISTS retention_clock_start_at,
 DROP COLUMN IF EXISTS retention_until,
 DROP COLUMN IF EXISTS content_purged_at;
ALTER TABLE crm_runtime.customer_state_events
 DROP COLUMN IF EXISTS retention_policy_id,
 DROP COLUMN IF EXISTS retention_record_class,
 DROP COLUMN IF EXISTS retention_policy_version,
 DROP COLUMN IF EXISTS retention_clock_start_at,
 DROP COLUMN IF EXISTS retention_until,
 DROP COLUMN IF EXISTS content_purged_at;
ALTER TABLE crm_runtime.customer_state_event_conflicts
 DROP COLUMN IF EXISTS retention_business_id,
 DROP COLUMN IF EXISTS retention_policy_id,
 DROP COLUMN IF EXISTS retention_record_class,
 DROP COLUMN IF EXISTS retention_policy_version,
 DROP COLUMN IF EXISTS retention_clock_start_at,
 DROP COLUMN IF EXISTS retention_until,
 DROP COLUMN IF EXISTS content_purged_at,
 DROP COLUMN IF EXISTS disposition_status,
 DROP COLUMN IF EXISTS disposition_at,
 DROP COLUMN IF EXISTS disposition_reason;
ALTER TABLE crm_runtime.provider_update_journal
 DROP COLUMN IF EXISTS retention_policy_id,
 DROP COLUMN IF EXISTS retention_record_class,
 DROP COLUMN IF EXISTS retention_policy_version,
 DROP COLUMN IF EXISTS retention_clock_start_at,
 DROP COLUMN IF EXISTS content_purged_at;
ALTER TABLE crm_runtime.provider_update_conflicts
 DROP COLUMN IF EXISTS retention_business_id,
 DROP COLUMN IF EXISTS retention_policy_id,
 DROP COLUMN IF EXISTS retention_record_class,
 DROP COLUMN IF EXISTS retention_policy_version,
 DROP COLUMN IF EXISTS retention_clock_start_at,
 DROP COLUMN IF EXISTS retention_until,
 DROP COLUMN IF EXISTS content_purged_at,
 DROP COLUMN IF EXISTS disposition_status,
 DROP COLUMN IF EXISTS disposition_at,
 DROP COLUMN IF EXISTS disposition_reason;
ALTER TABLE crm_runtime.provider_update_operations
 DROP COLUMN IF EXISTS retention_policy_id,
 DROP COLUMN IF EXISTS retention_record_class,
 DROP COLUMN IF EXISTS retention_policy_version,
 DROP COLUMN IF EXISTS retention_clock_start_at,
 DROP COLUMN IF EXISTS retention_until,
 DROP COLUMN IF EXISTS content_purged_at;
ALTER TABLE crm_identity.customer_channel_identities
 DROP COLUMN IF EXISTS retention_policy_id,
 DROP COLUMN IF EXISTS retention_record_class,
 DROP COLUMN IF EXISTS retention_policy_version,
 DROP COLUMN IF EXISTS retention_clock_start_at,
 DROP COLUMN IF EXISTS retention_until,
 DROP COLUMN IF EXISTS content_purged_at;
ALTER TABLE crm_identity.identity_operations
 DROP COLUMN IF EXISTS retention_policy_id,
 DROP COLUMN IF EXISTS retention_record_class,
 DROP COLUMN IF EXISTS retention_policy_version,
 DROP COLUMN IF EXISTS retention_clock_start_at,
 DROP COLUMN IF EXISTS retention_until,
 DROP COLUMN IF EXISTS content_purged_at;

DROP TABLE crm_control.retention_purge_runs;
DROP TABLE crm_control.retention_holds;
DROP TABLE crm_control.business_lifecycle_events;
DROP TABLE crm_control.retention_governance_audit;
DROP TABLE crm_control.platform_retention_policies;
DROP TABLE crm_control.retention_policies;
DROP TABLE crm_control.retention_record_class_targets;
DROP TABLE crm_control.retention_record_class_catalog;
DELETE FROM crm_control.schema_migrations WHERE migration_id='005_phase1_retention_policy_and_purge';
COMMIT;
