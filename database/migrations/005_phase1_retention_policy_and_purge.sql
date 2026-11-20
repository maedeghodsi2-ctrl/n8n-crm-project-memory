-- Phase 1 M005: Business/Platform retention policy, Business lifecycle and bounded redaction.
-- Additive migration after 004a_business_registry. PostgreSQL 17.11 disposable CI first.
-- No M006 polling objects are introduced by this migration.
BEGIN;
SET LOCAL ROLE crm_owner;

DO $preflight$
DECLARE v record;
BEGIN
 IF NOT EXISTS (SELECT 1 FROM crm_control.schema_migrations WHERE migration_id='004a_business_registry')
 OR to_regclass('crm_control.business_registry') IS NULL
 OR to_regclass('crm_control.business_registry_fk_preflight') IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='55000', MESSAGE='M005 requires the verified 004a Business Registry';
 END IF;
 IF EXISTS (SELECT 1 FROM crm_control.schema_migrations WHERE migration_id='005_phase1_retention_policy_and_purge') THEN
  RAISE EXCEPTION USING ERRCODE='42P07', MESSAGE='M005 already exists; inspect migration ledger';
 END IF;
 IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='crm_platform_admin')
 OR NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname='crm_retention_worker') THEN
  RAISE EXCEPTION USING ERRCODE='55000', MESSAGE='M005 requires pre-provisioned crm_platform_admin and crm_retention_worker capability roles';
 END IF;
 SELECT * INTO v FROM crm_control.business_registry_fk_preflight;
 IF v.unregistered_channel_accounts<>0 OR v.unregistered_customer_states<>0
 OR v.unregistered_identity_operations<>0 OR v.identity_operation_scope_mismatches<>0 THEN
  RAISE EXCEPTION USING ERRCODE='55000',
   MESSAGE='M005 blocked: every existing tenant root must be reconciled to an authoritative Business Registry row',
   DETAIL=pg_catalog.jsonb_build_object(
    'unregistered_channel_accounts',v.unregistered_channel_accounts,
    'unregistered_customer_states',v.unregistered_customer_states,
    'unregistered_identity_operations',v.unregistered_identity_operations,
    'identity_operation_scope_mismatches',v.identity_operation_scope_mismatches
   )::text;
 END IF;
END;
$preflight$;

CREATE TABLE crm_control.retention_record_class_catalog (
 record_scope text NOT NULL CHECK(record_scope IN ('BUSINESS','PLATFORM')),
 record_class text NOT NULL,
 retention_days integer NOT NULL CHECK(retention_days>0),
 clock_start_rule text NOT NULL,
 expiry_action text NOT NULL CHECK(expiry_action='REDACT_CONTENT'),
 v1_enabled boolean NOT NULL DEFAULT true,
 PRIMARY KEY(record_scope,record_class)
);

INSERT INTO crm_control.retention_record_class_catalog(record_scope,record_class,retention_days,clock_start_rule,expiry_action,v1_enabled) VALUES
 ('BUSINESS','inbound_payload',90,'inbound_processing_completed','REDACT_CONTENT',true),
 ('BUSINESS','inbound_conflict_detail',30,'parent_inbound_processing_completed','REDACT_CONTENT',true),
 ('BUSINESS','provider_update_payload',90,'provider_update_dispatched_or_ignored','REDACT_CONTENT',true),
 ('BUSINESS','provider_update_conflict_detail',30,'parent_provider_update_terminal','REDACT_CONTENT',true),
 ('BUSINESS','response_content',90,'response_rejected_or_linked_outbox_terminal','REDACT_CONTENT',true),
 ('BUSINESS','response_conflict_detail',30,'parent_response_terminal','REDACT_CONTENT',true),
 ('BUSINESS','outbound_message_content',90,'outbox_terminal_accepted_rejected_cancelled','REDACT_CONTENT',true),
 ('BUSINESS','outbound_conflict_detail',30,'parent_outbox_terminal','REDACT_CONTENT',true),
 ('BUSINESS','provider_receipt_detail',30,'receipt_applied','REDACT_CONTENT',true),
 ('BUSINESS','provider_receipt_conflict_detail',30,'parent_receipt_applied','REDACT_CONTENT',true),
 ('BUSINESS','customer_state_delta_detail',90,'state_event_committed_no_change_or_rejected','REDACT_CONTENT',true),
 ('BUSINESS','customer_state_conflict_detail',30,'parent_state_event_terminal','REDACT_CONTENT',true),
 ('BUSINESS','identity_operation_audit',365,'identity_operation_occurred_at','REDACT_CONTENT',true),
 ('BUSINESS','provider_update_operation_audit',365,'provider_operation_occurred_at','REDACT_CONTENT',true),
 ('BUSINESS','coordinator_event_detail',365,'coordinator_event_occurred_at','REDACT_CONTENT',true),
 ('BUSINESS','business_lifecycle_audit',365,'business_lifecycle_event_occurred_at','REDACT_CONTENT',true),
 ('BUSINESS','purge_operation_audit',365,'purge_operation_occurred_at','REDACT_CONTENT',true),
 ('PLATFORM','retention_governance_audit',365,'platform_governance_event_occurred_at','REDACT_CONTENT',true);

CREATE TABLE crm_control.retention_policies (
 policy_id uuid PRIMARY KEY DEFAULT pg_catalog.gen_random_uuid(),
 business_id text NOT NULL REFERENCES crm_control.business_registry(business_id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 record_scope text NOT NULL DEFAULT 'BUSINESS' CHECK(record_scope='BUSINESS'),
 record_class text NOT NULL,
 policy_version integer NOT NULL DEFAULT 1 CHECK(policy_version>0),
 retention_days integer NOT NULL CHECK(retention_days>0),
 policy_status text NOT NULL DEFAULT 'active' CHECK(policy_status IN ('active','retired')),
 effective_from timestamptz NOT NULL DEFAULT pg_catalog.clock_timestamp(),
 created_at timestamptz NOT NULL DEFAULT pg_catalog.clock_timestamp(),
 created_by text NOT NULL,
 evidence_reference text NOT NULL,
 UNIQUE(policy_id,business_id,record_class),
 UNIQUE(business_id,record_class,policy_version),
 FOREIGN KEY(record_scope,record_class)
  REFERENCES crm_control.retention_record_class_catalog(record_scope,record_class)
);
CREATE UNIQUE INDEX retention_policies_one_active_uq
 ON crm_control.retention_policies(business_id,record_class) WHERE policy_status='active';

CREATE TABLE crm_control.platform_retention_policies (
 platform_policy_id uuid PRIMARY KEY DEFAULT pg_catalog.gen_random_uuid(),
 record_scope text NOT NULL DEFAULT 'PLATFORM' CHECK(record_scope='PLATFORM'),
 record_class text NOT NULL,
 policy_version integer NOT NULL DEFAULT 1 CHECK(policy_version>0),
 retention_days integer NOT NULL CHECK(retention_days>0),
 policy_status text NOT NULL DEFAULT 'active' CHECK(policy_status IN ('active','retired')),
 effective_from timestamptz NOT NULL DEFAULT pg_catalog.clock_timestamp(),
 created_at timestamptz NOT NULL DEFAULT pg_catalog.clock_timestamp(),
 created_by text NOT NULL,
 evidence_reference text NOT NULL,
 UNIQUE(platform_policy_id,record_class),
 UNIQUE(record_class,policy_version),
 FOREIGN KEY(record_scope,record_class)
  REFERENCES crm_control.retention_record_class_catalog(record_scope,record_class)
);
CREATE UNIQUE INDEX platform_retention_policies_one_active_uq
 ON crm_control.platform_retention_policies(record_class) WHERE policy_status='active';

CREATE TABLE crm_control.retention_holds (
 hold_id uuid PRIMARY KEY DEFAULT pg_catalog.gen_random_uuid(),
 business_id text NOT NULL,
 record_class text NOT NULL,
 policy_id uuid NOT NULL,
 reason text NOT NULL CHECK(pg_catalog.btrim(reason)<>''),
 evidence_reference text NOT NULL CHECK(pg_catalog.btrim(evidence_reference)<>''),
 placed_by text NOT NULL,
 placed_at timestamptz NOT NULL DEFAULT pg_catalog.clock_timestamp(),
 released_by text,
 released_at timestamptz,
 release_reason text,
 FOREIGN KEY(policy_id,business_id,record_class)
  REFERENCES crm_control.retention_policies(policy_id,business_id,record_class),
 FOREIGN KEY(business_id) REFERENCES crm_control.business_registry(business_id),
 CHECK((released_at IS NULL)=(released_by IS NULL)),
 CHECK(released_at IS NULL OR pg_catalog.btrim(coalesce(release_reason,''))<>'')
);
CREATE UNIQUE INDEX retention_holds_one_active_uq
 ON crm_control.retention_holds(business_id,record_class) WHERE released_at IS NULL;

CREATE TABLE crm_control.platform_retention_holds (
 hold_id uuid PRIMARY KEY DEFAULT pg_catalog.gen_random_uuid(),
 record_class text NOT NULL,
 platform_policy_id uuid NOT NULL,
 reason text NOT NULL CHECK(pg_catalog.btrim(reason)<>''),
 evidence_reference text NOT NULL CHECK(pg_catalog.btrim(evidence_reference)<>''),
 placed_by text NOT NULL,
 placed_at timestamptz NOT NULL DEFAULT pg_catalog.clock_timestamp(),
 released_by text,
 released_at timestamptz,
 release_reason text,
 FOREIGN KEY(platform_policy_id,record_class)
  REFERENCES crm_control.platform_retention_policies(platform_policy_id,record_class),
 CHECK((released_at IS NULL)=(released_by IS NULL)),
 CHECK(released_at IS NULL OR pg_catalog.btrim(coalesce(release_reason,''))<>'')
);
CREATE UNIQUE INDEX platform_retention_holds_one_active_uq
 ON crm_control.platform_retention_holds(record_class) WHERE released_at IS NULL;

CREATE TABLE crm_control.retention_governance_audit (
 audit_id uuid PRIMARY KEY DEFAULT pg_catalog.gen_random_uuid(),
 platform_policy_id uuid NOT NULL,
 record_class text NOT NULL DEFAULT 'retention_governance_audit' CHECK(record_class='retention_governance_audit'),
 affected_business_id text,
 event_type text NOT NULL,
 actor_principal text NOT NULL,
 reason text NOT NULL,
 evidence_reference text NOT NULL,
 event_metadata jsonb NOT NULL DEFAULT '{}'::jsonb,
 occurred_at timestamptz NOT NULL DEFAULT pg_catalog.clock_timestamp(),
 retention_expires_at timestamptz NOT NULL,
 redacted_at timestamptz,
 FOREIGN KEY(platform_policy_id,record_class)
  REFERENCES crm_control.platform_retention_policies(platform_policy_id,record_class)
);

CREATE TABLE crm_control.business_lifecycle_events (
 event_id uuid PRIMARY KEY DEFAULT pg_catalog.gen_random_uuid(),
 business_id text NOT NULL REFERENCES crm_control.business_registry(business_id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 previous_status text,
 new_status text NOT NULL CHECK(new_status IN ('REGISTERED','ACTIVE','SUSPENDED','OFFBOARDING','TERMINATED')),
 event_type text NOT NULL,
 idempotency_key text NOT NULL,
 request_fingerprint text NOT NULL,
 actor_principal text NOT NULL,
 reason text NOT NULL,
 evidence_reference text NOT NULL,
 event_metadata jsonb NOT NULL DEFAULT '{}'::jsonb CHECK(pg_catalog.jsonb_typeof(event_metadata)='object'),
 occurred_at timestamptz NOT NULL DEFAULT pg_catalog.clock_timestamp(),
 retention_policy_id uuid NOT NULL,
 retention_record_class text NOT NULL DEFAULT 'business_lifecycle_audit' CHECK(retention_record_class='business_lifecycle_audit'),
 retention_terminal_at timestamptz,
 retention_expires_at timestamptz,
 retention_redacted_at timestamptz,
 UNIQUE(business_id,idempotency_key),
 FOREIGN KEY(retention_policy_id,business_id,retention_record_class)
  REFERENCES crm_control.retention_policies(policy_id,business_id,record_class)
);

CREATE TABLE crm_control.retention_purge_operations (
 operation_id uuid PRIMARY KEY DEFAULT pg_catalog.gen_random_uuid(),
 business_id text NOT NULL REFERENCES crm_control.business_registry(business_id) ON UPDATE RESTRICT ON DELETE RESTRICT,
 purged_record_class text NOT NULL,
 records_redacted integer NOT NULL CHECK(records_redacted>=0),
 actor_principal text NOT NULL,
 occurred_at timestamptz NOT NULL DEFAULT pg_catalog.clock_timestamp(),
 operation_metadata jsonb NOT NULL DEFAULT '{}'::jsonb,
 retention_policy_id uuid NOT NULL,
 retention_record_class text NOT NULL DEFAULT 'purge_operation_audit' CHECK(retention_record_class='purge_operation_audit'),
 retention_terminal_at timestamptz,
 retention_expires_at timestamptz,
 retention_redacted_at timestamptz,
 FOREIGN KEY(retention_policy_id,business_id,retention_record_class)
  REFERENCES crm_control.retention_policies(policy_id,business_id,record_class)
);

ALTER TABLE crm_control.business_registry
 ADD COLUMN registration_request_key text,
 ADD COLUMN registration_request_fingerprint text;
CREATE UNIQUE INDEX business_registry_registration_request_uq
 ON crm_control.business_registry(registration_request_key) WHERE registration_request_key IS NOT NULL;

-- Seed immutable V1 policy snapshots for already-registered Businesses.
INSERT INTO crm_control.retention_policies(
 business_id,record_class,retention_days,created_by,evidence_reference
)
SELECT br.business_id,cc.record_class,cc.retention_days,'migration:005_phase1_retention_policy_and_purge',
 'schema_migrations:004a_business_registry'
FROM crm_control.business_registry br
CROSS JOIN crm_control.retention_record_class_catalog cc
WHERE cc.record_scope='BUSINESS' AND cc.v1_enabled;

-- Platform bootstrap: this first policy is evidenced by the M005 migration ledger row below.
INSERT INTO crm_control.platform_retention_policies(record_class,retention_days,created_by,evidence_reference)
SELECT record_class,retention_days,'migration:005_phase1_retention_policy_and_purge',
 'bootstrap:005_phase1_retention_policy_and_purge'
FROM crm_control.retention_record_class_catalog
WHERE record_scope='PLATFORM' AND record_class='retention_governance_audit' AND v1_enabled;

-- Add uniform retention columns. Conflict rows receive a denormalized Business_ID from their immutable parent.
ALTER TABLE crm_runtime.inbound_messages
 ADD COLUMN retention_policy_id uuid, ADD COLUMN retention_record_class text,
 ADD COLUMN retention_terminal_at timestamptz, ADD COLUMN retention_expires_at timestamptz, ADD COLUMN retention_redacted_at timestamptz;
ALTER TABLE crm_runtime.inbound_conflicts
 ADD COLUMN business_id text, ADD COLUMN retention_policy_id uuid, ADD COLUMN retention_record_class text,
 ADD COLUMN retention_terminal_at timestamptz, ADD COLUMN retention_expires_at timestamptz, ADD COLUMN retention_redacted_at timestamptz;
ALTER TABLE crm_runtime.provider_update_journal
 ADD COLUMN retention_policy_id uuid, ADD COLUMN retention_record_class text,
 ADD COLUMN retention_terminal_at timestamptz, ADD COLUMN retention_expires_at timestamptz, ADD COLUMN retention_redacted_at timestamptz;
ALTER TABLE crm_runtime.provider_update_conflicts
 ADD COLUMN business_id text, ADD COLUMN retention_policy_id uuid, ADD COLUMN retention_record_class text,
 ADD COLUMN retention_terminal_at timestamptz, ADD COLUMN retention_expires_at timestamptz, ADD COLUMN retention_redacted_at timestamptz;
ALTER TABLE crm_runtime.response_results
 ADD COLUMN retention_policy_id uuid, ADD COLUMN retention_record_class text,
 ADD COLUMN retention_terminal_at timestamptz, ADD COLUMN retention_expires_at timestamptz, ADD COLUMN retention_redacted_at timestamptz;
ALTER TABLE crm_runtime.response_result_conflicts
 ADD COLUMN business_id text, ADD COLUMN retention_policy_id uuid, ADD COLUMN retention_record_class text,
 ADD COLUMN retention_terminal_at timestamptz, ADD COLUMN retention_expires_at timestamptz, ADD COLUMN retention_redacted_at timestamptz;
ALTER TABLE crm_runtime.outbound_outbox
 ADD COLUMN retention_policy_id uuid, ADD COLUMN retention_record_class text,
 ADD COLUMN retention_terminal_at timestamptz, ADD COLUMN retention_expires_at timestamptz, ADD COLUMN retention_redacted_at timestamptz;
ALTER TABLE crm_runtime.outbound_intent_conflicts
 ADD COLUMN business_id text, ADD COLUMN retention_policy_id uuid, ADD COLUMN retention_record_class text,
 ADD COLUMN retention_terminal_at timestamptz, ADD COLUMN retention_expires_at timestamptz, ADD COLUMN retention_redacted_at timestamptz;
ALTER TABLE crm_runtime.outbound_delivery_receipts
 ADD COLUMN retention_policy_id uuid, ADD COLUMN retention_record_class text,
 ADD COLUMN retention_terminal_at timestamptz, ADD COLUMN retention_expires_at timestamptz, ADD COLUMN retention_redacted_at timestamptz;
ALTER TABLE crm_runtime.outbound_receipt_conflicts
 ADD COLUMN business_id text, ADD COLUMN retention_policy_id uuid, ADD COLUMN retention_record_class text,
 ADD COLUMN retention_terminal_at timestamptz, ADD COLUMN retention_expires_at timestamptz, ADD COLUMN retention_redacted_at timestamptz;
ALTER TABLE crm_runtime.customer_state_events
 ADD COLUMN retention_policy_id uuid, ADD COLUMN retention_record_class text,
 ADD COLUMN retention_terminal_at timestamptz, ADD COLUMN retention_expires_at timestamptz, ADD COLUMN retention_redacted_at timestamptz;
ALTER TABLE crm_runtime.customer_state_event_conflicts
 ADD COLUMN business_id text, ADD COLUMN retention_policy_id uuid, ADD COLUMN retention_record_class text,
 ADD COLUMN retention_terminal_at timestamptz, ADD COLUMN retention_expires_at timestamptz, ADD COLUMN retention_redacted_at timestamptz;
ALTER TABLE crm_identity.identity_operations
 ADD COLUMN retention_policy_id uuid, ADD COLUMN retention_record_class text,
 ADD COLUMN retention_terminal_at timestamptz, ADD COLUMN retention_expires_at timestamptz, ADD COLUMN retention_redacted_at timestamptz;
ALTER TABLE crm_runtime.provider_update_operations
 ADD COLUMN retention_policy_id uuid, ADD COLUMN retention_record_class text,
 ADD COLUMN retention_terminal_at timestamptz, ADD COLUMN retention_expires_at timestamptz, ADD COLUMN retention_redacted_at timestamptz;
ALTER TABLE crm_runtime.coordinator_events
 ADD COLUMN retention_policy_id uuid, ADD COLUMN retention_record_class text,
 ADD COLUMN retention_terminal_at timestamptz, ADD COLUMN retention_expires_at timestamptz, ADD COLUMN retention_redacted_at timestamptz;

-- Backfill child Business_ID values from trusted parents before assigning retention policies.
UPDATE crm_runtime.inbound_conflicts c SET business_id=p.business_id
FROM crm_runtime.inbound_messages p WHERE p.inbound_message_id=c.inbound_message_id;
UPDATE crm_runtime.provider_update_conflicts c SET business_id=p.business_id
FROM crm_runtime.provider_update_journal p WHERE p.provider_update_journal_id=c.provider_update_journal_id;
UPDATE crm_runtime.response_result_conflicts c SET business_id=p.business_id
FROM crm_runtime.response_results p WHERE p.response_result_id=c.response_result_id;
UPDATE crm_runtime.outbound_intent_conflicts c SET business_id=p.business_id
FROM crm_runtime.outbound_outbox p WHERE p.outbound_intent_id=c.outbound_intent_id;
UPDATE crm_runtime.outbound_receipt_conflicts c SET business_id=p.business_id
FROM crm_runtime.outbound_delivery_receipts p WHERE p.receipt_id=c.receipt_id;
UPDATE crm_runtime.customer_state_event_conflicts c SET business_id=p.business_id
FROM crm_runtime.customer_state_events p WHERE p.customer_state_event_id=c.customer_state_event_id;

-- Composite parent keys make tenant scope part of every child-conflict relationship.
ALTER TABLE crm_runtime.inbound_messages ADD CONSTRAINT inbound_messages_retention_parent_uq UNIQUE(inbound_message_id,business_id);
ALTER TABLE crm_runtime.provider_update_journal ADD CONSTRAINT provider_update_journal_retention_parent_uq UNIQUE(provider_update_journal_id,business_id);
ALTER TABLE crm_runtime.response_results ADD CONSTRAINT response_results_retention_parent_uq UNIQUE(response_result_id,business_id);
ALTER TABLE crm_runtime.outbound_outbox ADD CONSTRAINT outbound_outbox_retention_parent_uq UNIQUE(outbound_intent_id,business_id);
ALTER TABLE crm_runtime.outbound_delivery_receipts ADD CONSTRAINT outbound_receipts_retention_parent_uq UNIQUE(receipt_id,business_id);
ALTER TABLE crm_runtime.customer_state_events ADD CONSTRAINT customer_state_events_retention_parent_uq UNIQUE(customer_state_event_id,business_id);

ALTER TABLE crm_runtime.inbound_conflicts ADD CONSTRAINT inbound_conflicts_parent_scope_fk
 FOREIGN KEY(inbound_message_id,business_id) REFERENCES crm_runtime.inbound_messages(inbound_message_id,business_id) ON UPDATE RESTRICT ON DELETE RESTRICT;
ALTER TABLE crm_runtime.provider_update_conflicts ADD CONSTRAINT provider_update_conflicts_parent_scope_fk
 FOREIGN KEY(provider_update_journal_id,business_id) REFERENCES crm_runtime.provider_update_journal(provider_update_journal_id,business_id) ON UPDATE RESTRICT ON DELETE RESTRICT;
ALTER TABLE crm_runtime.response_result_conflicts ADD CONSTRAINT response_result_conflicts_parent_scope_fk
 FOREIGN KEY(response_result_id,business_id) REFERENCES crm_runtime.response_results(response_result_id,business_id) ON UPDATE RESTRICT ON DELETE RESTRICT;
ALTER TABLE crm_runtime.outbound_intent_conflicts ADD CONSTRAINT outbound_intent_conflicts_parent_scope_fk
 FOREIGN KEY(outbound_intent_id,business_id) REFERENCES crm_runtime.outbound_outbox(outbound_intent_id,business_id) ON UPDATE RESTRICT ON DELETE RESTRICT;
ALTER TABLE crm_runtime.outbound_receipt_conflicts ADD CONSTRAINT outbound_receipt_conflicts_parent_scope_fk
 FOREIGN KEY(receipt_id,business_id) REFERENCES crm_runtime.outbound_delivery_receipts(receipt_id,business_id) ON UPDATE RESTRICT ON DELETE RESTRICT;
ALTER TABLE crm_runtime.customer_state_event_conflicts ADD CONSTRAINT customer_state_event_conflicts_parent_scope_fk
 FOREIGN KEY(customer_state_event_id,business_id) REFERENCES crm_runtime.customer_state_events(customer_state_event_id,business_id) ON UPDATE RESTRICT ON DELETE RESTRICT;

-- Assign immutable policy snapshots to existing rows. Unresolved rows deliberately have no expiry yet.
UPDATE crm_runtime.inbound_messages t SET retention_record_class='inbound_payload',
 retention_policy_id=p.policy_id,
 retention_terminal_at=CASE WHEN t.processing_status='completed' THEN pg_catalog.clock_timestamp() END
FROM crm_control.retention_policies p WHERE p.business_id=t.business_id AND p.record_class='inbound_payload';
UPDATE crm_runtime.inbound_conflicts t SET retention_record_class='inbound_conflict_detail',
 retention_policy_id=p.policy_id,
 retention_terminal_at=CASE WHEN parent.processing_status='completed' THEN pg_catalog.clock_timestamp() END
FROM crm_control.retention_policies p, crm_runtime.inbound_messages parent
WHERE p.business_id=t.business_id AND p.record_class='inbound_conflict_detail' AND parent.inbound_message_id=t.inbound_message_id;
UPDATE crm_runtime.provider_update_journal t SET retention_record_class='provider_update_payload',
 retention_policy_id=p.policy_id, retention_terminal_at=CASE WHEN t.handling_status IN ('dispatched','ignored') THEN t.handled_at END
FROM crm_control.retention_policies p WHERE p.business_id=t.business_id AND p.record_class='provider_update_payload';
UPDATE crm_runtime.provider_update_conflicts t SET retention_record_class='provider_update_conflict_detail',
 retention_policy_id=p.policy_id, retention_terminal_at=parent.handled_at
FROM crm_control.retention_policies p, crm_runtime.provider_update_journal parent
WHERE p.business_id=t.business_id AND p.record_class='provider_update_conflict_detail' AND parent.provider_update_journal_id=t.provider_update_journal_id
 AND parent.handling_status IN ('dispatched','ignored');
UPDATE crm_runtime.response_results t SET retention_record_class='response_content',
 retention_policy_id=p.policy_id,
 retention_terminal_at=CASE WHEN t.result_status='rejected' THEN pg_catalog.clock_timestamp()
  WHEN EXISTS(SELECT 1 FROM crm_runtime.outbound_outbox o WHERE o.response_result_id=t.response_result_id AND o.send_status IN ('accepted','rejected','cancelled'))
   THEN (SELECT o.updated_at FROM crm_runtime.outbound_outbox o WHERE o.response_result_id=t.response_result_id) END
FROM crm_control.retention_policies p
WHERE p.business_id=t.business_id AND p.record_class='response_content';
UPDATE crm_runtime.response_result_conflicts t SET retention_record_class='response_conflict_detail',
 retention_policy_id=p.policy_id, retention_terminal_at=parent.retention_terminal_at
FROM crm_control.retention_policies p, crm_runtime.response_results parent
WHERE p.business_id=t.business_id AND p.record_class='response_conflict_detail' AND parent.response_result_id=t.response_result_id;
UPDATE crm_runtime.outbound_outbox t SET retention_record_class='outbound_message_content',
 retention_policy_id=p.policy_id,
 retention_terminal_at=CASE WHEN t.send_status IN ('accepted','rejected','cancelled') THEN t.updated_at END
FROM crm_control.retention_policies p WHERE p.business_id=t.business_id AND p.record_class='outbound_message_content';
UPDATE crm_runtime.outbound_intent_conflicts t SET retention_record_class='outbound_conflict_detail',
 retention_policy_id=p.policy_id, retention_terminal_at=parent.retention_terminal_at
FROM crm_control.retention_policies p, crm_runtime.outbound_outbox parent
WHERE p.business_id=t.business_id AND p.record_class='outbound_conflict_detail' AND parent.outbound_intent_id=t.outbound_intent_id;
UPDATE crm_runtime.outbound_delivery_receipts t SET retention_record_class='provider_receipt_detail',
 retention_policy_id=p.policy_id, retention_terminal_at=CASE WHEN t.apply_status='applied' THEN t.applied_at END
FROM crm_control.retention_policies p WHERE p.business_id=t.business_id AND p.record_class='provider_receipt_detail';
UPDATE crm_runtime.outbound_receipt_conflicts t SET retention_record_class='provider_receipt_conflict_detail',
 retention_policy_id=p.policy_id, retention_terminal_at=parent.retention_terminal_at
FROM crm_control.retention_policies p, crm_runtime.outbound_delivery_receipts parent
WHERE p.business_id=t.business_id AND p.record_class='provider_receipt_conflict_detail' AND parent.receipt_id=t.receipt_id;
UPDATE crm_runtime.customer_state_events t SET retention_record_class='customer_state_delta_detail',
 retention_policy_id=p.policy_id,
 retention_terminal_at=CASE WHEN t.merge_status IN ('committed','no_change') THEN t.committed_at
  WHEN t.merge_status='rejected' THEN pg_catalog.clock_timestamp() END
FROM crm_control.retention_policies p WHERE p.business_id=t.business_id AND p.record_class='customer_state_delta_detail';
UPDATE crm_runtime.customer_state_event_conflicts t SET retention_record_class='customer_state_conflict_detail',
 retention_policy_id=p.policy_id, retention_terminal_at=parent.retention_terminal_at
FROM crm_control.retention_policies p, crm_runtime.customer_state_events parent
WHERE p.business_id=t.business_id AND p.record_class='customer_state_conflict_detail' AND parent.customer_state_event_id=t.customer_state_event_id;
UPDATE crm_identity.identity_operations t SET retention_record_class='identity_operation_audit',
 retention_policy_id=p.policy_id, retention_terminal_at=t.occurred_at
FROM crm_control.retention_policies p WHERE p.business_id=t.business_id AND p.record_class='identity_operation_audit';
UPDATE crm_runtime.provider_update_operations t SET retention_record_class='provider_update_operation_audit',
 retention_policy_id=p.policy_id, retention_terminal_at=t.occurred_at
FROM crm_control.retention_policies p WHERE p.business_id=t.business_id AND p.record_class='provider_update_operation_audit';
UPDATE crm_runtime.coordinator_events t SET retention_record_class='coordinator_event_detail',
 retention_policy_id=p.policy_id, retention_terminal_at=t.occurred_at
FROM crm_control.retention_policies p WHERE p.business_id=t.business_id AND p.record_class='coordinator_event_detail';

-- Calculate expiries from the immutable policy snapshot.
DO $expiry_backfill$
DECLARE r record;
BEGIN
 FOR r IN SELECT schemaname,tablename FROM (VALUES
  ('crm_runtime','inbound_messages'),('crm_runtime','inbound_conflicts'),
  ('crm_runtime','provider_update_journal'),('crm_runtime','provider_update_conflicts'),
  ('crm_runtime','response_results'),('crm_runtime','response_result_conflicts'),
  ('crm_runtime','outbound_outbox'),('crm_runtime','outbound_intent_conflicts'),
  ('crm_runtime','outbound_delivery_receipts'),('crm_runtime','outbound_receipt_conflicts'),
  ('crm_runtime','customer_state_events'),('crm_runtime','customer_state_event_conflicts'),
  ('crm_identity','identity_operations'),('crm_runtime','provider_update_operations'),('crm_runtime','coordinator_events')
 ) x(schemaname,tablename)
 LOOP
  EXECUTE pg_catalog.format(
   'UPDATE %I.%I t SET retention_expires_at=t.retention_terminal_at + pg_catalog.make_interval(days=>p.retention_days) FROM crm_control.retention_policies p WHERE p.policy_id=t.retention_policy_id AND t.retention_terminal_at IS NOT NULL',
   r.schemaname,r.tablename
  );
 END LOOP;
END;
$expiry_backfill$;

-- Link every existing retained row to the same-Business/same-class policy.
ALTER TABLE crm_runtime.inbound_messages ALTER COLUMN retention_policy_id SET NOT NULL, ALTER COLUMN retention_record_class SET NOT NULL;
ALTER TABLE crm_runtime.inbound_conflicts ALTER COLUMN business_id SET NOT NULL, ALTER COLUMN retention_policy_id SET NOT NULL, ALTER COLUMN retention_record_class SET NOT NULL;
ALTER TABLE crm_runtime.provider_update_journal ALTER COLUMN retention_policy_id SET NOT NULL, ALTER COLUMN retention_record_class SET NOT NULL;
ALTER TABLE crm_runtime.provider_update_conflicts ALTER COLUMN business_id SET NOT NULL, ALTER COLUMN retention_policy_id SET NOT NULL, ALTER COLUMN retention_record_class SET NOT NULL;
ALTER TABLE crm_runtime.response_results ALTER COLUMN retention_policy_id SET NOT NULL, ALTER COLUMN retention_record_class SET NOT NULL;
ALTER TABLE crm_runtime.response_result_conflicts ALTER COLUMN business_id SET NOT NULL, ALTER COLUMN retention_policy_id SET NOT NULL, ALTER COLUMN retention_record_class SET NOT NULL;
ALTER TABLE crm_runtime.outbound_outbox ALTER COLUMN retention_policy_id SET NOT NULL, ALTER COLUMN retention_record_class SET NOT NULL;
ALTER TABLE crm_runtime.outbound_intent_conflicts ALTER COLUMN business_id SET NOT NULL, ALTER COLUMN retention_policy_id SET NOT NULL, ALTER COLUMN retention_record_class SET NOT NULL;
ALTER TABLE crm_runtime.outbound_delivery_receipts ALTER COLUMN retention_policy_id SET NOT NULL, ALTER COLUMN retention_record_class SET NOT NULL;
ALTER TABLE crm_runtime.outbound_receipt_conflicts ALTER COLUMN business_id SET NOT NULL, ALTER COLUMN retention_policy_id SET NOT NULL, ALTER COLUMN retention_record_class SET NOT NULL;
ALTER TABLE crm_runtime.customer_state_events ALTER COLUMN retention_policy_id SET NOT NULL, ALTER COLUMN retention_record_class SET NOT NULL;
ALTER TABLE crm_runtime.customer_state_event_conflicts ALTER COLUMN business_id SET NOT NULL, ALTER COLUMN retention_policy_id SET NOT NULL, ALTER COLUMN retention_record_class SET NOT NULL;
ALTER TABLE crm_identity.identity_operations ALTER COLUMN retention_policy_id SET NOT NULL, ALTER COLUMN retention_record_class SET NOT NULL;
ALTER TABLE crm_runtime.provider_update_operations ALTER COLUMN retention_policy_id SET NOT NULL, ALTER COLUMN retention_record_class SET NOT NULL;
ALTER TABLE crm_runtime.coordinator_events ALTER COLUMN retention_policy_id SET NOT NULL, ALTER COLUMN retention_record_class SET NOT NULL;

DO $fk$
DECLARE r record;
BEGIN
 FOR r IN SELECT * FROM (VALUES
  ('crm_runtime','inbound_messages','inbound_messages_retention_fk',true),
  ('crm_runtime','inbound_conflicts','inbound_conflicts_retention_fk',true),
  ('crm_runtime','provider_update_journal','provider_update_journal_retention_fk',true),
  ('crm_runtime','provider_update_conflicts','provider_update_conflicts_retention_fk',true),
  ('crm_runtime','response_results','response_results_retention_fk',true),
  ('crm_runtime','response_result_conflicts','response_result_conflicts_retention_fk',true),
  ('crm_runtime','outbound_outbox','outbound_outbox_retention_fk',true),
  ('crm_runtime','outbound_intent_conflicts','outbound_intent_conflicts_retention_fk',true),
  ('crm_runtime','outbound_delivery_receipts','outbound_delivery_receipts_retention_fk',true),
  ('crm_runtime','outbound_receipt_conflicts','outbound_receipt_conflicts_retention_fk',true),
  ('crm_runtime','customer_state_events','customer_state_events_retention_fk',true),
  ('crm_runtime','customer_state_event_conflicts','customer_state_event_conflicts_retention_fk',true),
  ('crm_identity','identity_operations','identity_operations_retention_fk',true),
  ('crm_runtime','provider_update_operations','provider_update_operations_retention_fk',true),
  ('crm_runtime','coordinator_events','coordinator_events_retention_fk',true)
 ) x(s,t,n,enabled)
 LOOP
  EXECUTE pg_catalog.format(
   'ALTER TABLE %I.%I ADD CONSTRAINT %I FOREIGN KEY(retention_policy_id,business_id,retention_record_class) REFERENCES crm_control.retention_policies(policy_id,business_id,record_class) ON UPDATE RESTRICT ON DELETE RESTRICT',
   r.s,r.t,r.n
  );
  IF r.t IN ('inbound_conflicts','provider_update_conflicts','response_result_conflicts','outbound_intent_conflicts','outbound_receipt_conflicts','customer_state_event_conflicts') THEN
   EXECUTE pg_catalog.format('ALTER TABLE %I.%I ADD CONSTRAINT %I FOREIGN KEY(business_id) REFERENCES crm_control.business_registry(business_id) ON UPDATE RESTRICT ON DELETE RESTRICT',r.s,r.t,r.t||'_business_fk');
  END IF;
 END LOOP;
END;
$fk$;

-- Generic assignment/terminal trigger: class and policy are database-owned, never caller-selected.
CREATE FUNCTION crm_control.assign_business_retention_policy()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control,crm_runtime,crm_identity
AS $function$
DECLARE
 v_row jsonb:=pg_catalog.to_jsonb(NEW);
 v_old jsonb;
 v_business_id text;
 v_parent_id uuid;
 v_parent_terminal timestamptz;
 v_policy_id uuid;
 v_days integer;
 v_terminal timestamptz;
 v_class text:=TG_ARGV[0];
 v_parent text:=TG_ARGV[1];
 v_parent_column text:=TG_ARGV[2];
BEGIN
 IF v_parent='direct' THEN
  v_business_id:=v_row->>'business_id';
 ELSE
  v_parent_id:=(v_row->>v_parent_column)::uuid;
  CASE v_parent
   WHEN 'inbound_messages' THEN SELECT business_id,retention_terminal_at INTO v_business_id,v_parent_terminal FROM crm_runtime.inbound_messages WHERE inbound_message_id=v_parent_id;
   WHEN 'provider_update_journal' THEN SELECT business_id,retention_terminal_at INTO v_business_id,v_parent_terminal FROM crm_runtime.provider_update_journal WHERE provider_update_journal_id=v_parent_id;
   WHEN 'response_results' THEN SELECT business_id,retention_terminal_at INTO v_business_id,v_parent_terminal FROM crm_runtime.response_results WHERE response_result_id=v_parent_id;
   WHEN 'outbound_outbox' THEN SELECT business_id,retention_terminal_at INTO v_business_id,v_parent_terminal FROM crm_runtime.outbound_outbox WHERE outbound_intent_id=v_parent_id;
   WHEN 'outbound_delivery_receipts' THEN SELECT business_id,retention_terminal_at INTO v_business_id,v_parent_terminal FROM crm_runtime.outbound_delivery_receipts WHERE receipt_id=v_parent_id;
   WHEN 'customer_state_events' THEN SELECT business_id,retention_terminal_at INTO v_business_id,v_parent_terminal FROM crm_runtime.customer_state_events WHERE customer_state_event_id=v_parent_id;
   ELSE RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='unsupported retention parent map';
  END CASE;
  IF v_business_id IS NULL THEN RAISE EXCEPTION USING ERRCODE='23503',MESSAGE='retention parent scope not found'; END IF;
 END IF;
 IF v_business_id IS NULL OR v_business_id='' THEN
  RAISE EXCEPTION USING ERRCODE='23502',MESSAGE='Business_ID required for retained record';
 END IF;
 IF TG_OP='UPDATE' THEN
  v_old:=pg_catalog.to_jsonb(OLD);
  IF v_old->>'business_id' IS DISTINCT FROM v_business_id
   OR v_old->>'retention_record_class' IS DISTINCT FROM v_class
   OR v_old->>'retention_policy_id' IS NULL THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='retained record scope/class/policy is immutable';
  END IF;
  NEW.business_id:=v_business_id;
  NEW.retention_record_class:=v_class;
  NEW.retention_policy_id:=(v_old->>'retention_policy_id')::uuid;
  -- Lifecycle clocks are database-owned; caller-supplied timestamps never replace them.
  NEW.retention_terminal_at:=OLD.retention_terminal_at;
  NEW.retention_expires_at:=OLD.retention_expires_at;
  IF OLD.retention_redacted_at IS NOT NULL THEN
   NEW.retention_redacted_at:=OLD.retention_redacted_at;
  ELSIF NEW.retention_redacted_at IS NOT NULL THEN
   NEW.retention_redacted_at:=pg_catalog.clock_timestamp();
  ELSE
   NEW.retention_redacted_at:=NULL;
  END IF;
 ELSE
  SELECT policy_id,retention_days INTO v_policy_id,v_days
  FROM crm_control.retention_policies
  WHERE business_id=v_business_id AND record_class=v_class AND policy_status='active'
  FOR SHARE;
  IF NOT FOUND THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='no active retention policy for Business_ID and fixed record class',
    DETAIL=pg_catalog.jsonb_build_object('record_class',v_class)::text;
  END IF;
  NEW.business_id:=v_business_id;
  NEW.retention_record_class:=v_class;
  NEW.retention_policy_id:=v_policy_id;
  NEW.retention_terminal_at:=NULL;
  NEW.retention_expires_at:=NULL;
  NEW.retention_redacted_at:=NULL;
 END IF;
 SELECT retention_days INTO v_days FROM crm_control.retention_policies WHERE policy_id=NEW.retention_policy_id;
 IF NEW.retention_terminal_at IS NOT NULL THEN
  v_terminal:=NEW.retention_terminal_at;
 ELSIF v_parent<>'direct' THEN
  v_terminal:=v_parent_terminal;
 ELSE
  CASE TG_TABLE_NAME
   WHEN 'inbound_messages' THEN IF v_row->>'processing_status'='completed' THEN v_terminal:=pg_catalog.clock_timestamp(); END IF;
   WHEN 'provider_update_journal' THEN IF v_row->>'handling_status' IN ('dispatched','ignored') THEN v_terminal:=COALESCE((v_row->>'handled_at')::timestamptz,pg_catalog.clock_timestamp()); END IF;
   WHEN 'response_results' THEN
    IF v_row->>'result_status'='rejected' THEN v_terminal:=pg_catalog.clock_timestamp();
    ELSIF EXISTS(SELECT 1 FROM crm_runtime.outbound_outbox o WHERE o.response_result_id=(v_row->>'response_result_id')::uuid AND o.send_status IN ('accepted','rejected','cancelled')) THEN
     SELECT updated_at INTO v_terminal FROM crm_runtime.outbound_outbox WHERE response_result_id=(v_row->>'response_result_id')::uuid;
    END IF;
   WHEN 'outbound_outbox' THEN IF v_row->>'send_status' IN ('accepted','rejected','cancelled') THEN v_terminal:=COALESCE((v_row->>'updated_at')::timestamptz,pg_catalog.clock_timestamp()); END IF;
   WHEN 'outbound_delivery_receipts' THEN IF v_row->>'apply_status'='applied' THEN v_terminal:=COALESCE((v_row->>'applied_at')::timestamptz,pg_catalog.clock_timestamp()); END IF;
   WHEN 'customer_state_events' THEN
    IF v_row->>'merge_status' IN ('committed','no_change') THEN v_terminal:=(v_row->>'committed_at')::timestamptz;
    ELSIF v_row->>'merge_status'='rejected' THEN v_terminal:=pg_catalog.clock_timestamp(); END IF;
   WHEN 'identity_operations' THEN v_terminal:=(v_row->>'occurred_at')::timestamptz;
   WHEN 'provider_update_operations' THEN v_terminal:=(v_row->>'occurred_at')::timestamptz;
   WHEN 'coordinator_events' THEN v_terminal:=(v_row->>'occurred_at')::timestamptz;
   WHEN 'business_lifecycle_events' THEN v_terminal:=(v_row->>'occurred_at')::timestamptz;
   WHEN 'retention_purge_operations' THEN v_terminal:=(v_row->>'occurred_at')::timestamptz;
   ELSE NULL;
  END CASE;
 END IF;
 IF NEW.retention_terminal_at IS NULL AND v_terminal IS NOT NULL THEN
  NEW.retention_terminal_at:=v_terminal;
 END IF;
 IF NEW.retention_expires_at IS NULL AND NEW.retention_terminal_at IS NOT NULL THEN
  NEW.retention_expires_at:=NEW.retention_terminal_at + pg_catalog.make_interval(days=>v_days);
 END IF;
 RETURN NEW;
END;
$function$;

-- Add the common assignment trigger to every Business-retained relation.
DO $triggers$
DECLARE r record;
BEGIN
 FOR r IN SELECT * FROM (VALUES
  ('crm_runtime','inbound_messages','inbound_payload','direct',''),
  ('crm_runtime','inbound_conflicts','inbound_conflict_detail','inbound_messages','inbound_message_id'),
  ('crm_runtime','provider_update_journal','provider_update_payload','direct',''),
  ('crm_runtime','provider_update_conflicts','provider_update_conflict_detail','provider_update_journal','provider_update_journal_id'),
  ('crm_runtime','response_results','response_content','direct',''),
  ('crm_runtime','response_result_conflicts','response_conflict_detail','response_results','response_result_id'),
  ('crm_runtime','outbound_outbox','outbound_message_content','direct',''),
  ('crm_runtime','outbound_intent_conflicts','outbound_conflict_detail','outbound_outbox','outbound_intent_id'),
  ('crm_runtime','outbound_delivery_receipts','provider_receipt_detail','direct',''),
  ('crm_runtime','outbound_receipt_conflicts','provider_receipt_conflict_detail','outbound_delivery_receipts','receipt_id'),
  ('crm_runtime','customer_state_events','customer_state_delta_detail','direct',''),
  ('crm_runtime','customer_state_event_conflicts','customer_state_conflict_detail','customer_state_events','customer_state_event_id'),
  ('crm_identity','identity_operations','identity_operation_audit','direct',''),
  ('crm_runtime','provider_update_operations','provider_update_operation_audit','direct',''),
  ('crm_runtime','coordinator_events','coordinator_event_detail','direct',''),
  ('crm_control','business_lifecycle_events','business_lifecycle_audit','direct',''),
  ('crm_control','retention_purge_operations','purge_operation_audit','direct','')
 ) x(s,t,c,p,k)
 LOOP
  EXECUTE pg_catalog.format(
   'CREATE TRIGGER %I BEFORE INSERT OR UPDATE ON %I.%I FOR EACH ROW EXECUTE FUNCTION crm_control.assign_business_retention_policy(%L,%L,%L)',
   r.t||'_retention_assignment',r.s,r.t,r.c,r.p,r.k
  );
 END LOOP;
END;
$triggers$;

-- Existing registry rows are bootstrapped before the future-insert trigger is enabled.
DO $seed_existing$
DECLARE b record; v_platform_policy uuid;
BEGIN
 SELECT platform_policy_id INTO v_platform_policy FROM crm_control.platform_retention_policies
 WHERE record_class='retention_governance_audit' AND policy_status='active';
 FOR b IN SELECT business_id,business_status,creation_reference FROM crm_control.business_registry LOOP
  INSERT INTO crm_control.business_lifecycle_events(
   business_id,previous_status,new_status,event_type,idempotency_key,request_fingerprint,
   actor_principal,reason,evidence_reference
  ) VALUES (
   b.business_id,NULL,b.business_status,'BUSINESS_IMPORTED','registry:'||b.business_id,
   pg_catalog.md5(b.business_id||'|'||b.business_status),
   'migration:005_phase1_retention_policy_and_purge','existing Registry row bootstrapped by M005',
   b.creation_reference
  ) ON CONFLICT(business_id,idempotency_key) DO NOTHING;
  INSERT INTO crm_control.retention_governance_audit(
   platform_policy_id,affected_business_id,event_type,actor_principal,reason,evidence_reference,event_metadata,retention_expires_at
  ) VALUES (
   v_platform_policy,b.business_id,'business_retention_policy_set_seeded',
   'migration:005_phase1_retention_policy_and_purge','initial V1 retention policies seeded',
   'schema_migrations:004a_business_registry',
   pg_catalog.jsonb_build_object('business_policy_count',
    (SELECT count(*) FROM crm_control.retention_policies p WHERE p.business_id=b.business_id)),
   pg_catalog.clock_timestamp()+pg_catalog.make_interval(days=>365)
  );
 END LOOP;
END;
$seed_existing$;

CREATE FUNCTION crm_control.bootstrap_business_retention()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_policy_count integer; v_expected_policy_count integer; v_platform_policy uuid;
BEGIN
 SELECT count(*) INTO v_expected_policy_count FROM crm_control.retention_record_class_catalog WHERE record_scope='BUSINESS' AND v1_enabled;
 INSERT INTO crm_control.retention_policies(business_id,record_class,retention_days,created_by,evidence_reference)
 SELECT NEW.business_id,record_class,retention_days,session_user::text,
  coalesce(NEW.creation_reference,'registry bootstrap')
 FROM crm_control.retention_record_class_catalog
 WHERE record_scope='BUSINESS' AND v1_enabled
 ON CONFLICT(business_id,record_class,policy_version) DO NOTHING;
 GET DIAGNOSTICS v_policy_count=ROW_COUNT;
 IF v_policy_count<>v_expected_policy_count THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Business retention bootstrap did not seed the complete enabled V1 class set';
 END IF;
 SELECT platform_policy_id INTO v_platform_policy FROM crm_control.platform_retention_policies
 WHERE record_class='retention_governance_audit' AND policy_status='active';
 INSERT INTO crm_control.retention_governance_audit(
  platform_policy_id,affected_business_id,event_type,actor_principal,reason,evidence_reference,event_metadata,retention_expires_at
 ) VALUES (
  v_platform_policy,NEW.business_id,'business_retention_policy_set_seeded',session_user::text,
  'initial V1 retention policies seeded',NEW.creation_reference,
  pg_catalog.jsonb_build_object('business_policy_count',v_policy_count),
  pg_catalog.clock_timestamp()+interval '365 days'
 );
 INSERT INTO crm_control.business_lifecycle_events(
  business_id,previous_status,new_status,event_type,idempotency_key,request_fingerprint,
  actor_principal,reason,evidence_reference
 ) VALUES (
  NEW.business_id,NULL,NEW.business_status,'BUSINESS_REGISTERED','registry:'||NEW.business_id,
  pg_catalog.md5(NEW.business_id||'|'||NEW.business_status),
  session_user::text,'Business Registry row created',NEW.creation_reference
 );
 RETURN NEW;
END;
$function$;
CREATE TRIGGER business_registry_retention_bootstrap
AFTER INSERT ON crm_control.business_registry
FOR EACH ROW EXECUTE FUNCTION crm_control.bootstrap_business_retention();

CREATE FUNCTION crm_control.assert_platform_capability(p_role text)
RETURNS void LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog
AS $function$
BEGIN
 IF NOT pg_catalog.pg_has_role(session_user,p_role::name,'MEMBER') THEN
  RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='required platform capability is not held by the authenticated database principal';
 END IF;
END;
$function$;

CREATE FUNCTION crm_control.register_business(p_request_key text,p_creation_reference text)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_existing crm_control.business_registry%ROWTYPE; v_id text; v_fp text;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_platform_admin');
 IF pg_catalog.btrim(coalesce(p_request_key,''))='' OR pg_catalog.length(p_request_key)>200
 OR pg_catalog.btrim(coalesce(p_creation_reference,''))='' OR pg_catalog.length(p_creation_reference)>500 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='request key and creation reference are required and bounded';
 END IF;
 PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtext(p_request_key));
 v_fp:=pg_catalog.md5(p_request_key||'|'||p_creation_reference);
 SELECT * INTO v_existing FROM crm_control.business_registry WHERE registration_request_key=p_request_key FOR UPDATE;
 IF FOUND THEN
  IF v_existing.registration_request_fingerprint<>v_fp THEN
   RETURN pg_catalog.jsonb_build_object('outcome','idempotency_conflict');
  END IF;
  RETURN pg_catalog.jsonb_build_object('outcome','duplicate_noop','business_id',v_existing.business_id,'business_status',v_existing.business_status);
 END IF;
 v_id:=pg_catalog.gen_random_uuid()::text;
 INSERT INTO crm_control.business_registry(
  business_id,business_status,creation_reference,registration_request_key,registration_request_fingerprint
 ) VALUES(v_id,'REGISTERED',p_creation_reference,p_request_key,v_fp);
 RETURN pg_catalog.jsonb_build_object('outcome','registered','business_id',v_id,'business_status','REGISTERED');
END;
$function$;

CREATE FUNCTION crm_control.transition_business_lifecycle(
 p_business_id text,p_new_status text,p_expected_lifecycle_version bigint,
 p_idempotency_key text,p_reason text,p_evidence_reference text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_business crm_control.business_registry%ROWTYPE; v_existing crm_control.business_lifecycle_events%ROWTYPE;
 v_fp text; v_allowed boolean:=false; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_platform_admin');
 IF pg_catalog.btrim(coalesce(p_business_id,''))='' OR pg_catalog.btrim(coalesce(p_new_status,''))=''
 OR pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
 OR pg_catalog.btrim(coalesce(p_reason,''))='' OR pg_catalog.length(p_reason)>500
 OR pg_catalog.btrim(coalesce(p_evidence_reference,''))='' OR pg_catalog.length(p_evidence_reference)>500
 OR p_expected_lifecycle_version IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='required lifecycle inputs missing or exceed limits';
 END IF;
 v_fp:=pg_catalog.md5(p_business_id||'|'||p_new_status||'|'||p_expected_lifecycle_version||'|'||p_reason||'|'||p_evidence_reference);
 SELECT * INTO v_existing FROM crm_control.business_lifecycle_events
 WHERE business_id=p_business_id AND idempotency_key=p_idempotency_key;
 IF FOUND THEN
  IF v_existing.request_fingerprint<>v_fp THEN RETURN pg_catalog.jsonb_build_object('outcome','idempotency_conflict'); END IF;
  RETURN pg_catalog.jsonb_build_object('outcome','duplicate_noop','event_id',v_existing.event_id,'new_status',v_existing.new_status);
 END IF;
 SELECT * INTO v_business FROM crm_control.business_registry WHERE business_id=p_business_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','business_not_found'); END IF;
 -- Re-check the idempotency key after taking the row lock so concurrent exact replay returns the committed event.
 SELECT * INTO v_existing FROM crm_control.business_lifecycle_events
 WHERE business_id=p_business_id AND idempotency_key=p_idempotency_key;
 IF FOUND THEN
  IF v_existing.request_fingerprint<>v_fp THEN RETURN pg_catalog.jsonb_build_object('outcome','idempotency_conflict'); END IF;
  RETURN pg_catalog.jsonb_build_object('outcome','duplicate_noop','event_id',v_existing.event_id,'new_status',v_existing.new_status);
 END IF;
 IF v_business.lifecycle_version<>p_expected_lifecycle_version THEN
  RETURN pg_catalog.jsonb_build_object('outcome','version_conflict','current_version',v_business.lifecycle_version);
 END IF;
 v_allowed:=CASE v_business.business_status
  WHEN 'REGISTERED' THEN p_new_status IN ('ACTIVE','OFFBOARDING')
  WHEN 'ACTIVE' THEN p_new_status IN ('SUSPENDED','OFFBOARDING')
  WHEN 'SUSPENDED' THEN p_new_status IN ('ACTIVE','OFFBOARDING')
  WHEN 'OFFBOARDING' THEN p_new_status='TERMINATED'
  ELSE false END;
 IF NOT v_allowed THEN RETURN pg_catalog.jsonb_build_object('outcome','invalid_transition','current_status',v_business.business_status); END IF;
 IF p_new_status IN ('SUSPENDED','OFFBOARDING') THEN
  UPDATE crm_control.channel_accounts SET enabled=false,updated_at=v_now
  WHERE business_id=p_business_id AND enabled;
 END IF;
 UPDATE crm_control.business_registry SET business_status=p_new_status,
  lifecycle_version=lifecycle_version+1,updated_at=v_now,lifecycle_changed_at=v_now
 WHERE business_id=p_business_id;
 INSERT INTO crm_control.business_lifecycle_events(
  business_id,previous_status,new_status,event_type,idempotency_key,request_fingerprint,
  actor_principal,reason,evidence_reference,occurred_at
 ) VALUES(
  p_business_id,v_business.business_status,p_new_status,'BUSINESS_STATUS_TRANSITION',
  p_idempotency_key,v_fp,session_user::text,p_reason,p_evidence_reference,v_now
 ) RETURNING * INTO v_existing;
 RETURN pg_catalog.jsonb_build_object('outcome','transitioned','event_id',v_existing.event_id,
  'previous_status',v_business.business_status,'new_status',p_new_status,'lifecycle_version',v_business.lifecycle_version+1);
END;
$function$;

CREATE FUNCTION crm_control.place_business_retention_hold(p_business_id text,p_record_class text,p_reason text,p_evidence_reference text)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_policy uuid; v_hold uuid; v_platform uuid;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_platform_admin');
 SELECT policy_id INTO v_policy FROM crm_control.retention_policies
 WHERE business_id=p_business_id AND record_class=p_record_class AND policy_status='active';
 IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='active Business policy not found for hold scope'; END IF;
 SELECT hold_id INTO v_hold FROM crm_control.retention_holds
 WHERE business_id=p_business_id AND record_class=p_record_class AND released_at IS NULL;
 IF FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','duplicate_noop','hold_id',v_hold); END IF;
 INSERT INTO crm_control.retention_holds(business_id,record_class,policy_id,reason,evidence_reference,placed_by)
 VALUES(p_business_id,p_record_class,v_policy,p_reason,p_evidence_reference,session_user::text)
 RETURNING hold_id INTO v_hold;
 SELECT platform_policy_id INTO v_platform FROM crm_control.platform_retention_policies
 WHERE record_class='retention_governance_audit' AND policy_status='active';
 INSERT INTO crm_control.retention_governance_audit(platform_policy_id,affected_business_id,event_type,actor_principal,reason,evidence_reference,event_metadata,retention_expires_at)
 VALUES(v_platform,p_business_id,'business_retention_hold_placed',session_user::text,p_reason,p_evidence_reference,
  pg_catalog.jsonb_build_object('record_class',p_record_class,'hold_id',v_hold),pg_catalog.clock_timestamp()+interval '365 days');
 RETURN pg_catalog.jsonb_build_object('outcome','hold_placed','hold_id',v_hold);
END;
$function$;

CREATE FUNCTION crm_control.release_business_retention_hold(p_hold_id uuid,p_reason text,p_evidence_reference text)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_hold crm_control.retention_holds%ROWTYPE; v_platform uuid;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_platform_admin');
 SELECT * INTO v_hold FROM crm_control.retention_holds WHERE hold_id=p_hold_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','hold_not_found'); END IF;
 IF v_hold.released_at IS NOT NULL THEN RETURN pg_catalog.jsonb_build_object('outcome','duplicate_noop','hold_id',p_hold_id); END IF;
 UPDATE crm_control.retention_holds SET released_by=session_user::text,released_at=pg_catalog.clock_timestamp(),
  release_reason=p_reason WHERE hold_id=p_hold_id;
 SELECT platform_policy_id INTO v_platform FROM crm_control.platform_retention_policies
 WHERE record_class='retention_governance_audit' AND policy_status='active';
 INSERT INTO crm_control.retention_governance_audit(platform_policy_id,affected_business_id,event_type,actor_principal,reason,evidence_reference,event_metadata,retention_expires_at)
 VALUES(v_platform,v_hold.business_id,'business_retention_hold_released',session_user::text,p_reason,p_evidence_reference,
  pg_catalog.jsonb_build_object('record_class',v_hold.record_class,'hold_id',p_hold_id),pg_catalog.clock_timestamp()+interval '365 days');
 RETURN pg_catalog.jsonb_build_object('outcome','hold_released','hold_id',p_hold_id);
END;
$function$;

CREATE FUNCTION crm_control.place_platform_retention_hold(p_reason text,p_evidence_reference text)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_policy uuid; v_hold uuid; v_existing uuid;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_platform_admin');
 SELECT platform_policy_id INTO v_policy FROM crm_control.platform_retention_policies
 WHERE record_class='retention_governance_audit' AND policy_status='active';
 IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='active Platform retention policy not found'; END IF;
 SELECT hold_id INTO v_existing FROM crm_control.platform_retention_holds
 WHERE record_class='retention_governance_audit' AND released_at IS NULL;
 IF FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','duplicate_noop','hold_id',v_existing); END IF;
 INSERT INTO crm_control.platform_retention_holds(record_class,platform_policy_id,reason,evidence_reference,placed_by)
 VALUES('retention_governance_audit',v_policy,p_reason,p_evidence_reference,session_user::text)
 RETURNING hold_id INTO v_hold;
 INSERT INTO crm_control.retention_governance_audit(
  platform_policy_id,event_type,actor_principal,reason,evidence_reference,event_metadata,retention_expires_at
 ) VALUES (
  v_policy,'platform_retention_hold_placed',session_user::text,p_reason,p_evidence_reference,
  pg_catalog.jsonb_build_object('hold_id',v_hold),pg_catalog.clock_timestamp()+interval '365 days'
 );
 RETURN pg_catalog.jsonb_build_object('outcome','hold_placed','hold_id',v_hold);
END;
$function$;

CREATE FUNCTION crm_control.release_platform_retention_hold(p_hold_id uuid,p_reason text,p_evidence_reference text)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_hold crm_control.platform_retention_holds%ROWTYPE;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_platform_admin');
 SELECT * INTO v_hold FROM crm_control.platform_retention_holds WHERE hold_id=p_hold_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','hold_not_found'); END IF;
 IF v_hold.released_at IS NOT NULL THEN RETURN pg_catalog.jsonb_build_object('outcome','duplicate_noop','hold_id',p_hold_id); END IF;
 UPDATE crm_control.platform_retention_holds SET released_by=session_user::text,released_at=pg_catalog.clock_timestamp(),
  release_reason=p_reason WHERE hold_id=p_hold_id;
 INSERT INTO crm_control.retention_governance_audit(
  platform_policy_id,event_type,actor_principal,reason,evidence_reference,event_metadata,retention_expires_at
 ) VALUES (
  v_hold.platform_policy_id,'platform_retention_hold_released',session_user::text,p_reason,p_evidence_reference,
  pg_catalog.jsonb_build_object('hold_id',p_hold_id),pg_catalog.clock_timestamp()+interval '365 days'
 );
 RETURN pg_catalog.jsonb_build_object('outcome','hold_released','hold_id',p_hold_id);
END;
$function$;

CREATE FUNCTION crm_control.purge_business_retention(p_business_id text,p_record_class text,p_limit integer DEFAULT 100)
RETURNS integer LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,crm_control,crm_runtime,crm_identity
AS $function$
DECLARE v_table text; v_set text; v_count integer; v_actor text:=session_user::text;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_retention_worker');
 IF p_limit IS NULL OR p_limit<1 OR p_limit>500 THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='purge batch size must be 1..500'; END IF;
 IF EXISTS(SELECT 1 FROM crm_control.retention_holds WHERE business_id=p_business_id AND record_class=p_record_class AND released_at IS NULL) THEN
  RETURN 0;
 END IF;
 CASE p_record_class
  WHEN 'inbound_payload' THEN v_table:='crm_runtime.inbound_messages'; v_set:='canonical_payload=''{}''::jsonb,payload_reference=NULL';
  WHEN 'inbound_conflict_detail' THEN v_table:='crm_runtime.inbound_conflicts'; v_set:='conflicting_identity=''{}''::jsonb,diagnostic=''{}''::jsonb';
  WHEN 'provider_update_payload' THEN v_table:='crm_runtime.provider_update_journal'; v_set:='canonical_payload=''{}''::jsonb';
  WHEN 'provider_update_conflict_detail' THEN v_table:='crm_runtime.provider_update_conflicts'; v_set:='conflicting_payload=''{}''::jsonb,conflicting_metadata=''{}''::jsonb';
  WHEN 'response_content' THEN v_table:='crm_runtime.response_results'; v_set:='response_text=''[redacted]'',response_payload=''{}''::jsonb,guard_decision=''{}''::jsonb';
  WHEN 'response_conflict_detail' THEN v_table:='crm_runtime.response_result_conflicts'; v_set:='conflicting_response_text=NULL,conflicting_response_payload=''{}''::jsonb,conflicting_guard_decision=''{}''::jsonb';
  WHEN 'outbound_message_content' THEN v_table:='crm_runtime.outbound_outbox'; v_set:='message_payload=''{}''::jsonb,recipient_endpoint_id=''[redacted]''';
  WHEN 'outbound_conflict_detail' THEN v_table:='crm_runtime.outbound_intent_conflicts'; v_set:='conflicting_message_payload=''{}''::jsonb,conflicting_recipient_endpoint_id=''[redacted]''';
  WHEN 'provider_receipt_detail' THEN v_table:='crm_runtime.outbound_delivery_receipts'; v_set:='receipt_payload=''{}''::jsonb';
  WHEN 'provider_receipt_conflict_detail' THEN v_table:='crm_runtime.outbound_receipt_conflicts'; v_set:='conflicting_receipt_payload=''{}''::jsonb,conflicting_provider_message_id=''[redacted]''';
  WHEN 'customer_state_delta_detail' THEN v_table:='crm_runtime.customer_state_events'; v_set:='extraction_delta=''{}''::jsonb,field_provenance=''{}''::jsonb,warnings=''[]''::jsonb';
  WHEN 'customer_state_conflict_detail' THEN v_table:='crm_runtime.customer_state_event_conflicts'; v_set:='conflicting_extraction_delta=''{}''::jsonb,conflicting_field_provenance=''{}''::jsonb,conflicting_warnings=''[]''::jsonb';
  WHEN 'identity_operation_audit' THEN v_table:='crm_identity.identity_operations'; v_set:='request_payload=''{}''::jsonb,result_payload=''{}''::jsonb';
  WHEN 'provider_update_operation_audit' THEN v_table:='crm_runtime.provider_update_operations'; v_set:='operation_metadata=''{}''::jsonb';
  WHEN 'coordinator_event_detail' THEN v_table:='crm_runtime.coordinator_events'; v_set:='event_metadata=''{}''::jsonb';
  WHEN 'business_lifecycle_audit' THEN v_table:='crm_control.business_lifecycle_events'; v_set:='event_metadata=''{}''::jsonb';
  WHEN 'purge_operation_audit' THEN v_table:='crm_control.retention_purge_operations'; v_set:='operation_metadata=''{}''::jsonb';
  ELSE RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='record class is not enabled for Business purge';
 END CASE;
 EXECUTE pg_catalog.format(
  'WITH picked AS (SELECT ctid FROM %s WHERE business_id=$1 AND retention_record_class=$2 AND retention_expires_at<=pg_catalog.clock_timestamp() AND retention_redacted_at IS NULL ORDER BY retention_expires_at LIMIT $3 FOR UPDATE SKIP LOCKED) UPDATE %s t SET %s,retention_redacted_at=pg_catalog.clock_timestamp() FROM picked WHERE t.ctid=picked.ctid',
  v_table,v_table,v_set
 ) USING p_business_id,p_record_class,p_limit;
 GET DIAGNOSTICS v_count=ROW_COUNT;
 INSERT INTO crm_control.retention_purge_operations(business_id,purged_record_class,records_redacted,actor_principal,operation_metadata)
 VALUES(p_business_id,p_record_class,v_count,v_actor,pg_catalog.jsonb_build_object('batch_limit',p_limit));
 RETURN v_count;
END;
$function$;

CREATE FUNCTION crm_control.purge_platform_retention(p_limit integer DEFAULT 100)
RETURNS integer LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_count integer; v_policy uuid;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_retention_worker');
 IF p_limit IS NULL OR p_limit<1 OR p_limit>500 THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='purge batch size must be 1..500'; END IF;
 IF EXISTS(SELECT 1 FROM crm_control.platform_retention_holds WHERE record_class='retention_governance_audit' AND released_at IS NULL) THEN RETURN 0; END IF;
 WITH picked AS (
  SELECT ctid FROM crm_control.retention_governance_audit
  WHERE retention_expires_at<=pg_catalog.clock_timestamp() AND redacted_at IS NULL
  ORDER BY retention_expires_at LIMIT p_limit FOR UPDATE SKIP LOCKED
 )
 UPDATE crm_control.retention_governance_audit a
 SET event_metadata='{}'::jsonb,redacted_at=pg_catalog.clock_timestamp()
 FROM picked WHERE a.ctid=picked.ctid;
 GET DIAGNOSTICS v_count=ROW_COUNT;
 IF v_count>0 THEN
  SELECT platform_policy_id INTO v_policy FROM crm_control.platform_retention_policies
  WHERE record_class='retention_governance_audit' AND policy_status='active';
  INSERT INTO crm_control.retention_governance_audit(
   platform_policy_id,event_type,actor_principal,reason,evidence_reference,event_metadata,retention_expires_at
  ) VALUES (
   v_policy,'platform_retention_purge_executed',session_user::text,'bounded Platform audit redaction',
   'retention_governance_audit',pg_catalog.jsonb_build_object('records_redacted',v_count,'batch_limit',p_limit),
   pg_catalog.clock_timestamp()+interval '365 days'
  );
 END IF;
 RETURN v_count;
END;
$function$;

-- Add terminal-time propagation triggers. The helper updates children only after parent terminality is durable.
CREATE FUNCTION crm_control.propagate_retention_terminal_to_children()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control,crm_runtime,crm_identity
AS $function$
BEGIN
 IF NEW.retention_terminal_at IS NULL OR OLD.retention_terminal_at IS NOT NULL THEN RETURN NEW; END IF;
 CASE TG_TABLE_NAME
  WHEN 'inbound_messages' THEN UPDATE crm_runtime.inbound_conflicts SET retention_terminal_at=NEW.retention_terminal_at WHERE inbound_message_id=NEW.inbound_message_id AND retention_terminal_at IS NULL;
  WHEN 'provider_update_journal' THEN UPDATE crm_runtime.provider_update_conflicts SET retention_terminal_at=NEW.retention_terminal_at WHERE provider_update_journal_id=NEW.provider_update_journal_id AND retention_terminal_at IS NULL;
  WHEN 'response_results' THEN UPDATE crm_runtime.response_result_conflicts SET retention_terminal_at=NEW.retention_terminal_at WHERE response_result_id=NEW.response_result_id AND retention_terminal_at IS NULL;
  WHEN 'outbound_outbox' THEN
   UPDATE crm_runtime.response_results SET retention_terminal_at=NEW.retention_terminal_at WHERE response_result_id=NEW.response_result_id AND retention_terminal_at IS NULL;
   UPDATE crm_runtime.outbound_intent_conflicts SET retention_terminal_at=NEW.retention_terminal_at WHERE outbound_intent_id=NEW.outbound_intent_id AND retention_terminal_at IS NULL;
  WHEN 'outbound_delivery_receipts' THEN UPDATE crm_runtime.outbound_receipt_conflicts SET retention_terminal_at=NEW.retention_terminal_at WHERE receipt_id=NEW.receipt_id AND retention_terminal_at IS NULL;
  WHEN 'customer_state_events' THEN UPDATE crm_runtime.customer_state_event_conflicts SET retention_terminal_at=NEW.retention_terminal_at WHERE customer_state_event_id=NEW.customer_state_event_id AND retention_terminal_at IS NULL;
 END CASE;
 RETURN NEW;
END;
$function$;

CREATE TRIGGER inbound_messages_retention_children AFTER UPDATE ON crm_runtime.inbound_messages
FOR EACH ROW WHEN (OLD.retention_terminal_at IS NULL AND NEW.retention_terminal_at IS NOT NULL)
EXECUTE FUNCTION crm_control.propagate_retention_terminal_to_children();
CREATE TRIGGER provider_update_journal_retention_children AFTER UPDATE ON crm_runtime.provider_update_journal
FOR EACH ROW WHEN (OLD.retention_terminal_at IS NULL AND NEW.retention_terminal_at IS NOT NULL)
EXECUTE FUNCTION crm_control.propagate_retention_terminal_to_children();
CREATE TRIGGER response_results_retention_children AFTER UPDATE ON crm_runtime.response_results
FOR EACH ROW WHEN (OLD.retention_terminal_at IS NULL AND NEW.retention_terminal_at IS NOT NULL)
EXECUTE FUNCTION crm_control.propagate_retention_terminal_to_children();
CREATE TRIGGER outbound_outbox_retention_children AFTER UPDATE ON crm_runtime.outbound_outbox
FOR EACH ROW WHEN (OLD.retention_terminal_at IS NULL AND NEW.retention_terminal_at IS NOT NULL)
EXECUTE FUNCTION crm_control.propagate_retention_terminal_to_children();
CREATE TRIGGER outbound_receipts_retention_children AFTER UPDATE ON crm_runtime.outbound_delivery_receipts
FOR EACH ROW WHEN (OLD.retention_terminal_at IS NULL AND NEW.retention_terminal_at IS NOT NULL)
EXECUTE FUNCTION crm_control.propagate_retention_terminal_to_children();
CREATE TRIGGER customer_state_events_retention_children AFTER UPDATE ON crm_runtime.customer_state_events
FOR EACH ROW WHEN (OLD.retention_terminal_at IS NULL AND NEW.retention_terminal_at IS NOT NULL)
EXECUTE FUNCTION crm_control.propagate_retention_terminal_to_children();

-- Business lifecycle audit/event rows receive their policy before INSERT.
-- Seed initial platform bootstrap evidence after the migration ledger is written below.
INSERT INTO crm_control.schema_migrations(migration_id,description,checksum_sha256)
VALUES('005_phase1_retention_policy_and_purge','Business/Platform retention policies, lifecycle API and bounded redaction','606720a46107644d3cb83bed92d8848993452e0a7ecc6c3e826b6b6ccf1e6d0a');

INSERT INTO crm_control.retention_governance_audit(
 platform_policy_id,affected_business_id,event_type,actor_principal,reason,evidence_reference,event_metadata,retention_expires_at
)
SELECT platform_policy_id,NULL,'platform_retention_policy_bootstrapped',
 'migration:005_phase1_retention_policy_and_purge','first Platform retention policy created',
 'schema_migrations:005_phase1_retention_policy_and_purge',
 pg_catalog.jsonb_build_object('migration_checksum_sentinel','normalized-sha256-recorded-in-schema_migrations'),
 pg_catalog.clock_timestamp()+pg_catalog.make_interval(days=>retention_days)
FROM crm_control.platform_retention_policies
WHERE record_class='retention_governance_audit' AND policy_status='active';

-- Least privilege: no direct policy/hold/audit access to runtime/migrator.
REVOKE ALL ON TABLE crm_control.retention_record_class_catalog,crm_control.retention_policies,
 crm_control.platform_retention_policies,crm_control.retention_holds,crm_control.platform_retention_holds,
 crm_control.retention_governance_audit,crm_control.business_lifecycle_events,crm_control.retention_purge_operations
 FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.assign_business_retention_policy() FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.propagate_retention_terminal_to_children() FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.bootstrap_business_retention() FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.assert_platform_capability(text) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.register_business(text,text) FROM PUBLIC,crm_runtime,crm_migrator;
REVOKE ALL ON FUNCTION crm_control.transition_business_lifecycle(text,text,bigint,text,text,text) FROM PUBLIC,crm_runtime,crm_migrator;
REVOKE ALL ON FUNCTION crm_control.place_business_retention_hold(text,text,text,text) FROM PUBLIC,crm_runtime,crm_migrator;
REVOKE ALL ON FUNCTION crm_control.release_business_retention_hold(uuid,text,text) FROM PUBLIC,crm_runtime,crm_migrator;
REVOKE ALL ON FUNCTION crm_control.purge_business_retention(text,text,integer) FROM PUBLIC,crm_runtime,crm_migrator;
REVOKE ALL ON FUNCTION crm_control.place_platform_retention_hold(text,text) FROM PUBLIC,crm_runtime,crm_migrator;
REVOKE ALL ON FUNCTION crm_control.release_platform_retention_hold(uuid,text,text) FROM PUBLIC,crm_runtime,crm_migrator;
REVOKE ALL ON FUNCTION crm_control.purge_platform_retention(integer) FROM PUBLIC,crm_runtime,crm_migrator;
GRANT USAGE ON SCHEMA crm_control TO crm_platform_admin,crm_retention_worker;
GRANT EXECUTE ON FUNCTION crm_control.register_business(text,text) TO crm_platform_admin;
GRANT EXECUTE ON FUNCTION crm_control.transition_business_lifecycle(text,text,bigint,text,text,text) TO crm_platform_admin;
GRANT EXECUTE ON FUNCTION crm_control.place_business_retention_hold(text,text,text,text) TO crm_platform_admin;
GRANT EXECUTE ON FUNCTION crm_control.release_business_retention_hold(uuid,text,text) TO crm_platform_admin;
GRANT EXECUTE ON FUNCTION crm_control.place_platform_retention_hold(text,text) TO crm_platform_admin;
GRANT EXECUTE ON FUNCTION crm_control.release_platform_retention_hold(uuid,text,text) TO crm_platform_admin;
GRANT EXECUTE ON FUNCTION crm_control.purge_business_retention(text,text,integer) TO crm_retention_worker;
GRANT EXECUTE ON FUNCTION crm_control.purge_platform_retention(integer) TO crm_retention_worker;

COMMIT;
