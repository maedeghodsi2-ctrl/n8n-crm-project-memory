-- Phase 1 M005: Business and Platform retention namespaces, lifecycle audit, holds and bounded purge.
-- Validate only in the isolated PostgreSQL 17.11 sandbox. Never apply to live crm_state.
-- No retention duration, clock-start, disposition or legal-hold value is defaulted or seeded.
-- The unmanifested 005_phase1_provider_update_poll_state.sql prototype is unrelated and excluded.

BEGIN;
SET LOCAL ROLE crm_owner;

DO $preflight$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM crm_control.schema_migrations WHERE migration_id='004a_business_registry')
       OR to_regclass('crm_control.business_registry') IS NULL
       OR to_regclass('crm_identity.identity_operations') IS NULL
       OR to_regclass('crm_runtime.provider_update_journal') IS NULL THEN
        RAISE EXCEPTION USING ERRCODE='55000', MESSAGE='M005 requires frozen migrations 001-004 and Business Registry 004a';
    END IF;
    IF to_regclass('crm_control.retention_policies') IS NOT NULL
       OR to_regclass('crm_control.platform_retention_policies') IS NOT NULL THEN
        RAISE EXCEPTION USING ERRCODE='42P07', MESSAGE='M005 objects already exist; inspect the target instead of retrying';
    END IF;
END;
$preflight$;

CREATE TABLE crm_control.retention_record_class_catalog (
    record_class text PRIMARY KEY,
    retention_scope text NOT NULL CHECK (retention_scope IN ('BUSINESS','PLATFORM')),
    availability text NOT NULL CHECK (availability IN ('BASE','FEATURE','CONDITIONAL')),
    required_for_business_bootstrap boolean NOT NULL DEFAULT false,
    purge_supported_v1 boolean NOT NULL DEFAULT false,
    allowed_clock_start_rules text[] NOT NULL CHECK (cardinality(allowed_clock_start_rules)>0),
    allowed_expiry_dispositions text[] NOT NULL CHECK (cardinality(allowed_expiry_dispositions)>0),
    description text NOT NULL CHECK (btrim(description)<>''),
    UNIQUE (record_class,retention_scope),
    CHECK (record_class ~ '^[a-z][a-z0-9_]{2,95}$'),
    CHECK (retention_scope<>'PLATFORM' OR
        (record_class='retention_governance_audit' AND NOT required_for_business_bootstrap AND NOT purge_supported_v1))
);
COMMENT ON TABLE crm_control.retention_record_class_catalog IS
 'Fixed logical class allowlist. Class registration is not source-read, write, External-AI, Qdrant, provider or send permission.';

INSERT INTO crm_control.retention_record_class_catalog
(record_class,retention_scope,availability,required_for_business_bootstrap,purge_supported_v1,
 allowed_clock_start_rules,allowed_expiry_dispositions,description)
VALUES
('provider_update_payload','BUSINESS','BASE',true,true,ARRAY['received_at','terminal_at'],ARRAY['REDACT_CONTENT','ARCHIVE_THEN_REDACT'],'M003 canonical provider Update payload'),
('provider_update_conflict_detail','BUSINESS','BASE',true,true,ARRAY['disposition_at'],ARRAY['REDACT_CONTENT','ARCHIVE_THEN_REDACT'],'M003 conflict detail after explicit disposition'),
('inbound_canonical_payload','BUSINESS','BASE',true,true,ARRAY['received_at','terminal_at'],ARRAY['REDACT_CONTENT','ARCHIVE_THEN_REDACT'],'Customer inbound canonical payload'),
('inbound_conflict_detail','BUSINESS','BASE',true,true,ARRAY['disposition_at'],ARRAY['REDACT_CONTENT','ARCHIVE_THEN_REDACT'],'Conflicting inbound payload and diagnostics'),
('response_content','BUSINESS','BASE',true,true,ARRAY['created_at','first_seen_at'],ARRAY['REDACT_CONTENT','ARCHIVE_THEN_REDACT'],'Response and content-bearing Guard data'),
('outbound_message_content','BUSINESS','BASE',true,true,ARRAY['terminal_at'],ARRAY['REDACT_CONTENT','ARCHIVE_THEN_REDACT'],'Prepared outbound message body'),
('provider_receipt_detail','BUSINESS','BASE',true,true,ARRAY['applied_at'],ARRAY['REDACT_CONTENT','ARCHIVE_THEN_REDACT'],'Provider delivery/read receipt detail'),
('customer_state_delta_detail','BUSINESS','BASE',true,true,ARRAY['terminal_at'],ARRAY['REDACT_CONTENT','ARCHIVE_THEN_REDACT'],'Committed/no-change extraction delta and provenance'),
('customer_state_event_conflict_detail','BUSINESS','BASE',true,true,ARRAY['disposition_at'],ARRAY['REDACT_CONTENT','ARCHIVE_THEN_REDACT'],'Competing state extraction evidence after disposition'),
('identity_history','BUSINESS','BASE',true,false,ARRAY['closed_at'],ARRAY['ARCHIVE_OR_ERASE_SEPARATELY'],'Historical provider participant binding; not a generic TTL'),
('identity_operation_audit','BUSINESS','BASE',true,false,ARRAY['occurred_at'],ARRAY['REDACT_SELECTED_FIELDS','RETAIN_TOMBSTONE'],'Audited identity lifecycle operation evidence'),
('provider_update_operation_audit','BUSINESS','BASE',true,false,ARRAY['occurred_at'],ARRAY['REDACT_SELECTED_FIELDS','RETAIN_TOMBSTONE'],'M003 provider Update operator audit'),
('purge_operation_audit','BUSINESS','BASE',true,false,ARRAY['ended_at'],ARRAY['REDACT_SELECTED_FIELDS','RETAIN_TOMBSTONE'],'Per-Business purge-run evidence'),
('customer_state_snapshot','BUSINESS','BASE',true,false,ARRAY['manual_archive_at'],ARRAY['ARCHIVE_OR_ERASE_SEPARATELY'],'Active Customer State; no generic TTL'),
('business_lifecycle_audit','BUSINESS','BASE',true,false,ARRAY['occurred_at'],ARRAY['REDACT_SELECTED_FIELDS','RETAIN_TOMBSTONE'],'Business lifecycle transition audit'),
('provider_poll_failure_detail','BUSINESS','FEATURE',false,false,ARRAY['resolved_at'],ARRAY['REDACT_CONTENT','ARCHIVE_THEN_REDACT'],'M006 sanitized poll failure; no raw provider payload or secret'),
('provider_poll_operation_audit','BUSINESS','FEATURE',false,false,ARRAY['occurred_at'],ARRAY['REDACT_SELECTED_FIELDS','RETAIN_TOMBSTONE'],'M006 poll/gap/recovery operation audit'),
('source_event_receipt','BUSINESS','FEATURE',false,false,ARRAY['terminal_at'],ARRAY['REDACT_CONTENT','RETAIN_TOMBSTONE'],'Source event receipt and replay-protection metadata'),
('source_binding_audit','BUSINESS','FEATURE',false,false,ARRAY['occurred_at'],ARRAY['REDACT_SELECTED_FIELDS','RETAIN_TOMBSTONE'],'Source connection/binding/principal lifecycle evidence'),
('source_sync_job','BUSINESS','FEATURE',false,false,ARRAY['terminal_at'],ARRAY['REDACT_SELECTED_FIELDS','RETAIN_TOMBSTONE'],'Source sync job state/fingerprint/count metadata'),
('catalog_projection_content','BUSINESS','FEATURE',false,false,ARRAY['external_delete_confirmed_at'],ARRAY['EXTERNAL_DELETE_READBACK','RETAIN_TOMBSTONE'],'External Qdrant projection; requires external deletion/read-back'),
('business_config_revision_snapshot','BUSINESS','FEATURE',false,false,ARRAY['created_at'],ARRAY['REDACT_CONTENT','ARCHIVE_THEN_REDACT'],'Immutable Business Config revision snapshot'),
('business_config_revision_audit','BUSINESS','FEATURE',false,false,ARRAY['occurred_at'],ARRAY['REDACT_SELECTED_FIELDS','RETAIN_TOMBSTONE'],'Business Config revision lifecycle audit'),
('business_config_projection','BUSINESS','CONDITIONAL',false,false,ARRAY['created_at'],ARRAY['REDACT_CONTENT','RETAIN_TOMBSTONE'],'Conditional independently retained config projection'),
('business_intake_answer_snapshot','BUSINESS','CONDITIONAL',false,false,ARRAY['submitted_at'],ARRAY['REDACT_CONTENT','ARCHIVE_THEN_REDACT'],'Conditional bounded intake answer snapshot'),
('business_intake_decision_audit','BUSINESS','CONDITIONAL',false,false,ARRAY['occurred_at'],ARRAY['REDACT_SELECTED_FIELDS','RETAIN_TOMBSTONE'],'Conditional operator intake decision evidence'),
('retention_governance_audit','PLATFORM','BASE',false,false,ARRAY['occurred_at'],ARRAY['REDACT_SELECTED_FIELDS','RETAIN_TOMBSTONE'],'Platform-only policy/hold/disposition governance evidence');

CREATE TABLE crm_control.retention_record_class_targets (
    record_class text NOT NULL REFERENCES crm_control.retention_record_class_catalog(record_class),
    target_schema text NOT NULL,
    target_table text NOT NULL,
    target_key_column text NOT NULL,
    PRIMARY KEY (record_class,target_schema,target_table),
    UNIQUE (record_class,target_schema,target_table,target_key_column)
);
INSERT INTO crm_control.retention_record_class_targets VALUES
('provider_update_payload','crm_runtime','provider_update_journal','provider_update_journal_id'),
('provider_update_conflict_detail','crm_runtime','provider_update_conflicts','provider_update_conflict_id'),
('inbound_canonical_payload','crm_runtime','inbound_messages','inbound_message_id'),
('inbound_conflict_detail','crm_runtime','inbound_conflicts','inbound_conflict_id'),
('response_content','crm_runtime','response_results','response_result_id'),
('response_content','crm_runtime','response_result_conflicts','response_result_conflict_id'),
('outbound_message_content','crm_runtime','outbound_outbox','outbound_intent_id'),
('provider_receipt_detail','crm_runtime','outbound_delivery_receipts','receipt_id'),
('customer_state_delta_detail','crm_runtime','customer_state_events','customer_state_event_id'),
('customer_state_event_conflict_detail','crm_runtime','customer_state_event_conflicts','customer_state_event_conflict_id'),
('identity_history','crm_identity','customer_channel_identities','identity_id'),
('identity_operation_audit','crm_identity','identity_operations','identity_operation_id'),
('provider_update_operation_audit','crm_runtime','provider_update_operations','provider_update_operation_id'),
('purge_operation_audit','crm_control','retention_purge_runs','purge_run_id'),
('customer_state_snapshot','crm_runtime','customer_state','customer_id'),
('business_lifecycle_audit','crm_control','business_lifecycle_events','business_lifecycle_event_id'),
('retention_governance_audit','crm_control','retention_governance_audit','retention_governance_event_id'),
('provider_poll_failure_detail','crm_runtime','provider_poll_failures','provider_poll_failure_id'),
('provider_poll_operation_audit','crm_runtime','provider_poll_operations','provider_poll_operation_id'),
('source_event_receipt','crm_runtime','source_event_receipts','source_event_receipt_id'),
('source_binding_audit','crm_control','business_source_bindings','source_binding_id'),
('source_sync_job','crm_runtime','source_sync_jobs','source_sync_job_id'),
('catalog_projection_content','external','qdrant','point_id'),
('business_config_revision_snapshot','crm_control','business_config_revisions','revision_id'),
('business_config_revision_audit','crm_control','business_config_revision_events','config_event_id'),
('business_config_projection','sheets','business_config_projection','projection_key'),
('business_intake_answer_snapshot','crm_control','business_intake_answer_snapshots','answer_snapshot_id'),
('business_intake_decision_audit','crm_control','business_intake_decision_events','decision_event_id');

CREATE TABLE crm_control.retention_policies (
    policy_id uuid PRIMARY KEY DEFAULT pg_catalog.gen_random_uuid(),
    business_id text NOT NULL REFERENCES crm_control.business_registry(business_id) ON UPDATE RESTRICT ON DELETE RESTRICT,
    record_class text NOT NULL,
    retention_scope text NOT NULL DEFAULT 'BUSINESS' CHECK (retention_scope='BUSINESS'),
    policy_version integer NOT NULL CHECK (policy_version>0),
    retention_days integer NOT NULL CHECK (retention_days>0),
    clock_start_rule text NOT NULL,
    expiry_disposition text NOT NULL,
    minimum_retained_metadata jsonb NOT NULL CHECK (pg_catalog.jsonb_typeof(minimum_retained_metadata)='object'),
    legal_hold_applicability boolean NOT NULL,
    effective_from timestamptz NOT NULL,
    effective_until timestamptz,
    approved_by text NOT NULL CHECK (btrim(approved_by)<>''),
    approved_at timestamptz NOT NULL,
    approval_reference text NOT NULL CHECK (btrim(approval_reference)<>''),
    created_at timestamptz NOT NULL DEFAULT pg_catalog.clock_timestamp(),
    UNIQUE (policy_id,business_id,record_class,policy_version),
    UNIQUE (business_id,record_class,policy_version),
    FOREIGN KEY (record_class,retention_scope)
        REFERENCES crm_control.retention_record_class_catalog(record_class,retention_scope),
    CHECK (effective_until IS NULL OR effective_until>effective_from)
);

CREATE TABLE crm_control.platform_retention_policies (
    platform_policy_id uuid PRIMARY KEY DEFAULT pg_catalog.gen_random_uuid(),
    record_class text NOT NULL,
    retention_scope text NOT NULL DEFAULT 'PLATFORM' CHECK (retention_scope='PLATFORM'),
    policy_version integer NOT NULL CHECK (policy_version>0),
    retention_days integer NOT NULL CHECK (retention_days>0),
    clock_start_rule text NOT NULL,
    expiry_disposition text NOT NULL,
    minimum_retained_metadata jsonb NOT NULL CHECK (pg_catalog.jsonb_typeof(minimum_retained_metadata)='object'),
    legal_hold_applicability boolean NOT NULL,
    effective_from timestamptz NOT NULL,
    effective_until timestamptz,
    approved_by text NOT NULL CHECK (btrim(approved_by)<>''),
    approved_at timestamptz NOT NULL,
    approval_reference text NOT NULL CHECK (btrim(approval_reference)<>''),
    created_at timestamptz NOT NULL DEFAULT pg_catalog.clock_timestamp(),
    UNIQUE (platform_policy_id,record_class,policy_version),
    UNIQUE (record_class,policy_version),
    FOREIGN KEY (record_class,retention_scope)
        REFERENCES crm_control.retention_record_class_catalog(record_class,retention_scope),
    CHECK (effective_until IS NULL OR effective_until>effective_from)
);

CREATE TABLE crm_control.retention_governance_audit (
    retention_governance_event_id uuid PRIMARY KEY DEFAULT pg_catalog.gen_random_uuid(),
    affected_business_id text REFERENCES crm_control.business_registry(business_id) ON UPDATE RESTRICT ON DELETE RESTRICT,
    platform_policy_id uuid NOT NULL,
    platform_record_class text NOT NULL DEFAULT 'retention_governance_audit' CHECK (platform_record_class='retention_governance_audit'),
    platform_policy_version integer NOT NULL,
    event_type text NOT NULL CHECK (btrim(event_type)<>''),
    actor_principal text NOT NULL CHECK (btrim(actor_principal)<>''),
    approval_reference text NOT NULL CHECK (btrim(approval_reference)<>''),
    idempotency_key text NOT NULL CHECK (btrim(idempotency_key)<>''),
    request_payload jsonb NOT NULL CHECK (pg_catalog.jsonb_typeof(request_payload)='object'),
    event_metadata jsonb NOT NULL DEFAULT '{}'::jsonb CHECK (pg_catalog.jsonb_typeof(event_metadata)='object'),
    bootstrap_migration_id text,
    bootstrap_migration_checksum text,
    occurred_at timestamptz NOT NULL DEFAULT pg_catalog.clock_timestamp(),
    retention_clock_start_at timestamptz,
    retention_until timestamptz,
    content_purged_at timestamptz,
    UNIQUE (event_type,idempotency_key),
    UNIQUE (bootstrap_migration_id),
    FOREIGN KEY (platform_policy_id,platform_record_class,platform_policy_version)
        REFERENCES crm_control.platform_retention_policies(platform_policy_id,record_class,policy_version),
    CHECK ((bootstrap_migration_id IS NULL)=(bootstrap_migration_checksum IS NULL)),
    CHECK (bootstrap_migration_checksum IS NULL OR bootstrap_migration_checksum ~ '^[0-9a-f]{64}$')
);

CREATE TABLE crm_control.business_lifecycle_events (
    business_lifecycle_event_id uuid PRIMARY KEY DEFAULT pg_catalog.gen_random_uuid(),
    business_id text NOT NULL REFERENCES crm_control.business_registry(business_id) ON UPDATE RESTRICT ON DELETE RESTRICT,
    previous_business_status text,
    new_business_status text NOT NULL CHECK (new_business_status IN ('REGISTERED','ACTIVE','SUSPENDED','OFFBOARDING','TERMINATED')),
    operation_type text NOT NULL CHECK (btrim(operation_type)<>''),
    lifecycle_version bigint NOT NULL CHECK (lifecycle_version>0),
    actor_principal text NOT NULL CHECK (btrim(actor_principal)<>''),
    reason_code text NOT NULL CHECK (btrim(reason_code)<>''),
    approval_reference text NOT NULL CHECK (btrim(approval_reference)<>''),
    idempotency_key text NOT NULL CHECK (btrim(idempotency_key)<>''),
    request_payload jsonb NOT NULL CHECK (pg_catalog.jsonb_typeof(request_payload)='object'),
    result_payload jsonb NOT NULL CHECK (pg_catalog.jsonb_typeof(result_payload)='object'),
    occurred_at timestamptz NOT NULL DEFAULT pg_catalog.clock_timestamp(),
    retention_policy_id uuid NOT NULL,
    retention_record_class text NOT NULL DEFAULT 'business_lifecycle_audit' CHECK (retention_record_class='business_lifecycle_audit'),
    retention_policy_version integer NOT NULL,
    retention_clock_start_at timestamptz,
    retention_until timestamptz,
    content_purged_at timestamptz,
    UNIQUE (business_id,idempotency_key),
    FOREIGN KEY (retention_policy_id,business_id,retention_record_class,retention_policy_version)
        REFERENCES crm_control.retention_policies(policy_id,business_id,record_class,policy_version),
    CHECK (previous_business_status IS NULL OR previous_business_status IN ('REGISTERED','ACTIVE','SUSPENDED','OFFBOARDING','TERMINATED'))
);
CREATE INDEX business_lifecycle_events_history_idx
ON crm_control.business_lifecycle_events(business_id,lifecycle_version DESC,occurred_at DESC);

CREATE TABLE crm_control.retention_holds (
    retention_hold_id uuid PRIMARY KEY DEFAULT pg_catalog.gen_random_uuid(),
    retention_scope text NOT NULL CHECK (retention_scope IN ('BUSINESS','PLATFORM')),
    business_id text REFERENCES crm_control.business_registry(business_id) ON UPDATE RESTRICT ON DELETE RESTRICT,
    record_class text NOT NULL,
    target_schema text NOT NULL,
    target_table text NOT NULL,
    target_key_column text NOT NULL,
    target_record_key text NOT NULL CHECK (btrim(target_record_key)<>''),
    hold_status text NOT NULL DEFAULT 'ACTIVE' CHECK (hold_status IN ('ACTIVE','RELEASED')),
    reason_code text NOT NULL CHECK (btrim(reason_code)<>''),
    approval_reference text NOT NULL CHECK (btrim(approval_reference)<>''),
    idempotency_key text NOT NULL CHECK (btrim(idempotency_key)<>''),
    request_payload jsonb NOT NULL CHECK (pg_catalog.jsonb_typeof(request_payload)='object'),
    created_by text NOT NULL CHECK (btrim(created_by)<>''),
    created_at timestamptz NOT NULL DEFAULT pg_catalog.clock_timestamp(),
    released_by text,
    release_reason text,
    release_approval_reference text,
    release_idempotency_key text,
    released_at timestamptz,
    FOREIGN KEY (record_class,retention_scope)
        REFERENCES crm_control.retention_record_class_catalog(record_class,retention_scope),
    FOREIGN KEY (record_class,target_schema,target_table,target_key_column)
        REFERENCES crm_control.retention_record_class_targets(record_class,target_schema,target_table,target_key_column),
    UNIQUE (retention_scope,business_id,idempotency_key),
    CHECK ((retention_scope='BUSINESS' AND business_id IS NOT NULL) OR (retention_scope='PLATFORM' AND business_id IS NULL)),
    CHECK ((hold_status='ACTIVE' AND released_by IS NULL AND released_at IS NULL) OR
           (hold_status='RELEASED' AND btrim(coalesce(released_by,''))<>'' AND released_at IS NOT NULL
             AND btrim(coalesce(release_reason,''))<>'' AND btrim(coalesce(release_approval_reference,''))<>''))
);
CREATE UNIQUE INDEX retention_holds_platform_idempotency_uq
ON crm_control.retention_holds(idempotency_key) WHERE retention_scope='PLATFORM';
CREATE UNIQUE INDEX retention_holds_one_active_target_uq
ON crm_control.retention_holds(retention_scope,coalesce(business_id,''),record_class,target_schema,target_table,target_record_key)
WHERE hold_status='ACTIVE';

CREATE TABLE crm_control.retention_purge_runs (
    purge_run_id uuid PRIMARY KEY DEFAULT pg_catalog.gen_random_uuid(),
    business_id text NOT NULL REFERENCES crm_control.business_registry(business_id) ON UPDATE RESTRICT ON DELETE RESTRICT,
    target_record_class text NOT NULL REFERENCES crm_control.retention_record_class_catalog(record_class),
    max_rows integer NOT NULL CHECK (max_rows BETWEEN 1 AND 100),
    purged_count integer NOT NULL CHECK (purged_count>=0),
    outcome text NOT NULL CHECK (outcome IN ('completed','no_eligible_rows')),
    actor_principal text NOT NULL CHECK (btrim(actor_principal)<>''),
    idempotency_key text NOT NULL CHECK (btrim(idempotency_key)<>''),
    request_payload jsonb NOT NULL CHECK (pg_catalog.jsonb_typeof(request_payload)='object'),
    result_payload jsonb NOT NULL CHECK (pg_catalog.jsonb_typeof(result_payload)='object'),
    started_at timestamptz NOT NULL,
    completed_at timestamptz NOT NULL,
    retention_policy_id uuid NOT NULL,
    retention_record_class text NOT NULL DEFAULT 'purge_operation_audit' CHECK (retention_record_class='purge_operation_audit'),
    retention_policy_version integer NOT NULL,
    retention_clock_start_at timestamptz,
    retention_until timestamptz,
    content_purged_at timestamptz,
    UNIQUE (business_id,idempotency_key),
    FOREIGN KEY (retention_policy_id,business_id,retention_record_class,retention_policy_version)
        REFERENCES crm_control.retention_policies(policy_id,business_id,record_class,policy_version),
    CHECK (completed_at>=started_at)
);

-- Add retention metadata. Historical rows remain unassigned until a governed reconciliation.
ALTER TABLE crm_runtime.inbound_messages
 ADD COLUMN retention_policy_id uuid, ADD COLUMN retention_record_class text,
 ADD COLUMN retention_policy_version integer, ADD COLUMN retention_clock_start_at timestamptz,
 ADD COLUMN content_purged_at timestamptz;
ALTER TABLE crm_runtime.inbound_conflicts
 ADD COLUMN retention_business_id text, ADD COLUMN retention_policy_id uuid,
 ADD COLUMN retention_record_class text, ADD COLUMN retention_policy_version integer,
 ADD COLUMN retention_clock_start_at timestamptz, ADD COLUMN retention_until timestamptz,
 ADD COLUMN content_purged_at timestamptz,
 ADD COLUMN disposition_status text NOT NULL DEFAULT 'OPEN' CHECK (disposition_status IN ('OPEN','RESOLVED','DISMISSED')),
 ADD COLUMN disposition_at timestamptz, ADD COLUMN disposition_reason text,
 ADD CONSTRAINT inbound_conflict_disposition_check CHECK (
  (disposition_status='OPEN' AND disposition_at IS NULL AND disposition_reason IS NULL) OR
  (disposition_status IN ('RESOLVED','DISMISSED') AND disposition_at IS NOT NULL AND btrim(coalesce(disposition_reason,''))<>'')
 );
ALTER TABLE crm_runtime.response_results
 ADD COLUMN retention_policy_id uuid, ADD COLUMN retention_record_class text,
 ADD COLUMN retention_policy_version integer, ADD COLUMN retention_clock_start_at timestamptz,
 ADD COLUMN retention_until timestamptz, ADD COLUMN content_purged_at timestamptz;
ALTER TABLE crm_runtime.response_result_conflicts
 ADD COLUMN retention_business_id text, ADD COLUMN retention_policy_id uuid,
 ADD COLUMN retention_record_class text, ADD COLUMN retention_policy_version integer,
 ADD COLUMN retention_clock_start_at timestamptz, ADD COLUMN retention_until timestamptz,
 ADD COLUMN content_purged_at timestamptz,
 ADD COLUMN disposition_status text NOT NULL DEFAULT 'OPEN' CHECK (disposition_status IN ('OPEN','RESOLVED','DISMISSED')),
 ADD COLUMN disposition_at timestamptz, ADD COLUMN disposition_reason text,
 ADD CONSTRAINT response_conflict_disposition_check CHECK (
  (disposition_status='OPEN' AND disposition_at IS NULL AND disposition_reason IS NULL) OR
  (disposition_status IN ('RESOLVED','DISMISSED') AND disposition_at IS NOT NULL AND btrim(coalesce(disposition_reason,''))<>'')
 );
ALTER TABLE crm_runtime.outbound_outbox
 ADD COLUMN retention_policy_id uuid, ADD COLUMN retention_record_class text,
 ADD COLUMN retention_policy_version integer, ADD COLUMN retention_clock_start_at timestamptz,
 ADD COLUMN retention_until timestamptz, ADD COLUMN content_purged_at timestamptz;
ALTER TABLE crm_runtime.outbound_delivery_receipts
 ADD COLUMN retention_policy_id uuid, ADD COLUMN retention_record_class text,
 ADD COLUMN retention_policy_version integer, ADD COLUMN retention_clock_start_at timestamptz,
 ADD COLUMN retention_until timestamptz, ADD COLUMN content_purged_at timestamptz;
ALTER TABLE crm_runtime.customer_state_events
 ADD COLUMN retention_policy_id uuid, ADD COLUMN retention_record_class text,
 ADD COLUMN retention_policy_version integer, ADD COLUMN retention_clock_start_at timestamptz,
 ADD COLUMN retention_until timestamptz, ADD COLUMN content_purged_at timestamptz;
ALTER TABLE crm_runtime.customer_state_event_conflicts
 ADD COLUMN retention_business_id text, ADD COLUMN retention_policy_id uuid,
 ADD COLUMN retention_record_class text, ADD COLUMN retention_policy_version integer,
 ADD COLUMN retention_clock_start_at timestamptz, ADD COLUMN retention_until timestamptz,
 ADD COLUMN content_purged_at timestamptz,
 ADD COLUMN disposition_status text NOT NULL DEFAULT 'OPEN' CHECK (disposition_status IN ('OPEN','RESOLVED','DISMISSED')),
 ADD COLUMN disposition_at timestamptz, ADD COLUMN disposition_reason text,
 ADD CONSTRAINT state_conflict_disposition_check CHECK (
  (disposition_status='OPEN' AND disposition_at IS NULL AND disposition_reason IS NULL) OR
  (disposition_status IN ('RESOLVED','DISMISSED') AND disposition_at IS NOT NULL AND btrim(coalesce(disposition_reason,''))<>'')
 );
ALTER TABLE crm_runtime.provider_update_journal
 ADD COLUMN retention_policy_id uuid, ADD COLUMN retention_record_class text,
 ADD COLUMN retention_policy_version integer, ADD COLUMN retention_clock_start_at timestamptz,
 ADD COLUMN content_purged_at timestamptz;
ALTER TABLE crm_runtime.provider_update_conflicts
 ADD COLUMN retention_business_id text, ADD COLUMN retention_policy_id uuid,
 ADD COLUMN retention_record_class text, ADD COLUMN retention_policy_version integer,
 ADD COLUMN retention_clock_start_at timestamptz, ADD COLUMN retention_until timestamptz,
 ADD COLUMN content_purged_at timestamptz,
 ADD COLUMN disposition_status text NOT NULL DEFAULT 'OPEN' CHECK (disposition_status IN ('OPEN','RESOLVED','DISMISSED')),
 ADD COLUMN disposition_at timestamptz, ADD COLUMN disposition_reason text,
 ADD CONSTRAINT provider_conflict_disposition_check CHECK (
  (disposition_status='OPEN' AND disposition_at IS NULL AND disposition_reason IS NULL) OR
  (disposition_status IN ('RESOLVED','DISMISSED') AND disposition_at IS NOT NULL AND btrim(coalesce(disposition_reason,''))<>'')
 );
ALTER TABLE crm_runtime.provider_update_operations
 ADD COLUMN retention_policy_id uuid, ADD COLUMN retention_record_class text,
 ADD COLUMN retention_policy_version integer, ADD COLUMN retention_clock_start_at timestamptz,
 ADD COLUMN retention_until timestamptz, ADD COLUMN content_purged_at timestamptz;
ALTER TABLE crm_identity.customer_channel_identities
 ADD COLUMN retention_policy_id uuid, ADD COLUMN retention_record_class text,
 ADD COLUMN retention_policy_version integer, ADD COLUMN retention_clock_start_at timestamptz,
 ADD COLUMN retention_until timestamptz, ADD COLUMN content_purged_at timestamptz;
ALTER TABLE crm_identity.identity_operations
 ADD COLUMN retention_policy_id uuid, ADD COLUMN retention_record_class text,
 ADD COLUMN retention_policy_version integer, ADD COLUMN retention_clock_start_at timestamptz,
 ADD COLUMN retention_until timestamptz, ADD COLUMN content_purged_at timestamptz;

-- Exact composite assignments are NOT VALID for history, but enforced immediately for new/updated rows.
ALTER TABLE crm_runtime.inbound_messages ADD CONSTRAINT inbound_retention_policy_fk
 FOREIGN KEY(retention_policy_id,business_id,retention_record_class,retention_policy_version)
 REFERENCES crm_control.retention_policies(policy_id,business_id,record_class,policy_version) NOT VALID;
ALTER TABLE crm_runtime.inbound_conflicts ADD CONSTRAINT inbound_conflict_retention_policy_fk
 FOREIGN KEY(retention_policy_id,retention_business_id,retention_record_class,retention_policy_version)
 REFERENCES crm_control.retention_policies(policy_id,business_id,record_class,policy_version) NOT VALID;
ALTER TABLE crm_runtime.response_results ADD CONSTRAINT response_retention_policy_fk
 FOREIGN KEY(retention_policy_id,business_id,retention_record_class,retention_policy_version)
 REFERENCES crm_control.retention_policies(policy_id,business_id,record_class,policy_version) NOT VALID;
ALTER TABLE crm_runtime.response_result_conflicts ADD CONSTRAINT response_conflict_retention_policy_fk
 FOREIGN KEY(retention_policy_id,retention_business_id,retention_record_class,retention_policy_version)
 REFERENCES crm_control.retention_policies(policy_id,business_id,record_class,policy_version) NOT VALID;
ALTER TABLE crm_runtime.outbound_outbox ADD CONSTRAINT outbound_retention_policy_fk
 FOREIGN KEY(retention_policy_id,business_id,retention_record_class,retention_policy_version)
 REFERENCES crm_control.retention_policies(policy_id,business_id,record_class,policy_version) NOT VALID;
ALTER TABLE crm_runtime.outbound_delivery_receipts ADD CONSTRAINT receipt_retention_policy_fk
 FOREIGN KEY(retention_policy_id,business_id,retention_record_class,retention_policy_version)
 REFERENCES crm_control.retention_policies(policy_id,business_id,record_class,policy_version) NOT VALID;
ALTER TABLE crm_runtime.customer_state_events ADD CONSTRAINT state_event_retention_policy_fk
 FOREIGN KEY(retention_policy_id,business_id,retention_record_class,retention_policy_version)
 REFERENCES crm_control.retention_policies(policy_id,business_id,record_class,policy_version) NOT VALID;
ALTER TABLE crm_runtime.customer_state_event_conflicts ADD CONSTRAINT state_conflict_retention_policy_fk
 FOREIGN KEY(retention_policy_id,retention_business_id,retention_record_class,retention_policy_version)
 REFERENCES crm_control.retention_policies(policy_id,business_id,record_class,policy_version) NOT VALID;
ALTER TABLE crm_runtime.provider_update_journal ADD CONSTRAINT provider_journal_retention_policy_fk
 FOREIGN KEY(retention_policy_id,business_id,retention_record_class,retention_policy_version)
 REFERENCES crm_control.retention_policies(policy_id,business_id,record_class,policy_version) NOT VALID;
ALTER TABLE crm_runtime.provider_update_conflicts ADD CONSTRAINT provider_conflict_retention_policy_fk
 FOREIGN KEY(retention_policy_id,retention_business_id,retention_record_class,retention_policy_version)
 REFERENCES crm_control.retention_policies(policy_id,business_id,record_class,policy_version) NOT VALID;
ALTER TABLE crm_runtime.provider_update_operations ADD CONSTRAINT provider_operation_retention_policy_fk
 FOREIGN KEY(retention_policy_id,business_id,retention_record_class,retention_policy_version)
 REFERENCES crm_control.retention_policies(policy_id,business_id,record_class,policy_version) NOT VALID;
ALTER TABLE crm_identity.customer_channel_identities ADD CONSTRAINT identity_history_retention_policy_fk
 FOREIGN KEY(retention_policy_id,business_id,retention_record_class,retention_policy_version)
 REFERENCES crm_control.retention_policies(policy_id,business_id,record_class,policy_version) NOT VALID;
ALTER TABLE crm_identity.identity_operations ADD CONSTRAINT identity_operation_retention_policy_fk
 FOREIGN KEY(retention_policy_id,business_id,retention_record_class,retention_policy_version)
 REFERENCES crm_control.retention_policies(policy_id,business_id,record_class,policy_version) NOT VALID;

CREATE FUNCTION crm_control.validate_retention_policy_interval()
RETURNS trigger LANGUAGE plpgsql SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_scope_key text;
BEGIN
 IF TG_TABLE_NAME='retention_policies' THEN v_scope_key:=NEW.business_id;
 ELSIF TG_TABLE_NAME='platform_retention_policies' THEN v_scope_key:='<PLATFORM>';
 ELSE RAISE EXCEPTION USING ERRCODE='0A000',MESSAGE='Unknown retention policy namespace';
 END IF;
 PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(v_scope_key||chr(31)||NEW.record_class,9051));
 IF TG_OP='UPDATE' THEN
  IF OLD.effective_until IS NOT NULL OR NEW.effective_until IS NULL OR NEW.effective_until<=OLD.effective_from
   OR (pg_catalog.to_jsonb(NEW)-'effective_until') IS DISTINCT FROM (pg_catalog.to_jsonb(OLD)-'effective_until') THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='A retention policy version may only be closed once; all other fields are immutable';
  END IF;
 ELSIF TG_OP='DELETE' THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Retention policy versions cannot be deleted';
 ELSE
  IF NOT EXISTS (SELECT 1 FROM crm_control.retention_record_class_catalog c
   WHERE c.record_class=NEW.record_class AND c.retention_scope=NEW.retention_scope
    AND NEW.clock_start_rule=ANY(c.allowed_clock_start_rules)
    AND NEW.expiry_disposition=ANY(c.allowed_expiry_dispositions)) THEN
   RAISE EXCEPTION USING ERRCODE='23514',MESSAGE='Retention policy class/clock/disposition is not in the fixed catalog';
  END IF;
 END IF;
 IF TG_TABLE_NAME='retention_policies' THEN
  IF EXISTS (
   SELECT 1 FROM crm_control.retention_policies p WHERE p.business_id=NEW.business_id AND p.record_class=NEW.record_class
    AND p.policy_id IS DISTINCT FROM NEW.policy_id
    AND tstzrange(p.effective_from,coalesce(p.effective_until,'infinity'::timestamptz),'[)') &&
        tstzrange(NEW.effective_from,coalesce(NEW.effective_until,'infinity'::timestamptz),'[)')
  ) THEN
   RAISE EXCEPTION USING ERRCODE='23P01',MESSAGE='Overlapping Business retention policy intervals are not permitted';
  END IF;
 ELSE
  IF EXISTS (
   SELECT 1 FROM crm_control.platform_retention_policies p WHERE p.record_class=NEW.record_class
    AND p.platform_policy_id IS DISTINCT FROM NEW.platform_policy_id
    AND tstzrange(p.effective_from,coalesce(p.effective_until,'infinity'::timestamptz),'[)') &&
        tstzrange(NEW.effective_from,coalesce(NEW.effective_until,'infinity'::timestamptz),'[)')
  ) THEN
   RAISE EXCEPTION USING ERRCODE='23P01',MESSAGE='Overlapping Platform retention policy intervals are not permitted';
  END IF;
 END IF;
 RETURN NEW;
END;
$function$;
CREATE TRIGGER retention_policies_interval_guard BEFORE INSERT OR UPDATE OR DELETE ON crm_control.retention_policies
FOR EACH ROW EXECUTE FUNCTION crm_control.validate_retention_policy_interval();
CREATE TRIGGER platform_retention_policies_interval_guard BEFORE INSERT OR UPDATE OR DELETE ON crm_control.platform_retention_policies
FOR EACH ROW EXECUTE FUNCTION crm_control.validate_retention_policy_interval();

CREATE FUNCTION crm_control.reject_retained_audit_mutation()
RETURNS trigger LANGUAGE plpgsql SET search_path=pg_catalog,crm_control
AS $function$
BEGIN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Retained audit/catalog rows are append-only'; END;
$function$;
CREATE TRIGGER retention_class_catalog_immutable BEFORE UPDATE OR DELETE ON crm_control.retention_record_class_catalog
FOR EACH ROW EXECUTE FUNCTION crm_control.reject_retained_audit_mutation();
CREATE TRIGGER retention_class_targets_immutable BEFORE UPDATE OR DELETE ON crm_control.retention_record_class_targets
FOR EACH ROW EXECUTE FUNCTION crm_control.reject_retained_audit_mutation();
CREATE TRIGGER retention_governance_audit_immutable BEFORE UPDATE OR DELETE ON crm_control.retention_governance_audit
FOR EACH ROW EXECUTE FUNCTION crm_control.reject_retained_audit_mutation();
CREATE TRIGGER business_lifecycle_events_immutable BEFORE UPDATE OR DELETE ON crm_control.business_lifecycle_events
FOR EACH ROW EXECUTE FUNCTION crm_control.reject_retained_audit_mutation();
CREATE TRIGGER retention_purge_runs_immutable BEFORE UPDATE OR DELETE ON crm_control.retention_purge_runs
FOR EACH ROW EXECUTE FUNCTION crm_control.reject_retained_audit_mutation();

CREATE FUNCTION crm_control.resolve_business_retention_policy(p_business_id text,p_record_class text,p_at timestamptz DEFAULT pg_catalog.clock_timestamp())
RETURNS TABLE(policy_id uuid,policy_version integer,retention_days integer,clock_start_rule text,expiry_disposition text,legal_hold_applicability boolean)
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_count integer;
BEGIN
 RETURN QUERY SELECT p.policy_id,p.policy_version,p.retention_days,p.clock_start_rule,p.expiry_disposition,p.legal_hold_applicability
 FROM crm_control.retention_policies p WHERE p.business_id=p_business_id AND p.record_class=p_record_class
  AND p.effective_from<=p_at AND (p.effective_until IS NULL OR p_at<p.effective_until);
 GET DIAGNOSTICS v_count=ROW_COUNT;
 IF v_count<>1 THEN
  RAISE EXCEPTION USING ERRCODE='23514',MESSAGE='Missing, ambiguous or ineffective Business retention policy blocks the write',
   DETAIL=pg_catalog.jsonb_build_object('business_id',p_business_id,'record_class',p_record_class,'policy_rows',v_count)::text;
 END IF;
END;
$function$;

CREATE FUNCTION crm_control.resolve_platform_retention_policy(p_record_class text,p_at timestamptz DEFAULT pg_catalog.clock_timestamp())
RETURNS TABLE(platform_policy_id uuid,policy_version integer,retention_days integer,clock_start_rule text,expiry_disposition text,legal_hold_applicability boolean)
LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_count integer;
BEGIN
 RETURN QUERY SELECT p.platform_policy_id,p.policy_version,p.retention_days,p.clock_start_rule,p.expiry_disposition,p.legal_hold_applicability
 FROM crm_control.platform_retention_policies p WHERE p.record_class=p_record_class AND p.effective_from<=p_at
  AND (p.effective_until IS NULL OR p_at<p.effective_until);
 GET DIAGNOSTICS v_count=ROW_COUNT;
 IF v_count<>1 THEN RAISE EXCEPTION USING ERRCODE='23514',MESSAGE='Missing, ambiguous or ineffective Platform retention policy blocks governance writes'; END IF;
END;
$function$;

CREATE FUNCTION crm_control.assign_business_retention_policy()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,crm_control,crm_runtime,crm_identity
AS $function$
DECLARE
 v_business text; v_class text; v_policy uuid; v_version integer; v_days integer;
 v_rule text; v_disposition text; v_hold boolean; v_start timestamptz; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 CASE TG_TABLE_NAME
 WHEN 'inbound_messages' THEN v_business:=NEW.business_id; v_class:='inbound_canonical_payload';
 WHEN 'inbound_conflicts' THEN SELECT business_id INTO v_business FROM crm_runtime.inbound_messages WHERE inbound_message_id=NEW.inbound_message_id; v_class:='inbound_conflict_detail';
 WHEN 'response_results' THEN v_business:=NEW.business_id; v_class:='response_content';
 WHEN 'response_result_conflicts' THEN SELECT business_id INTO v_business FROM crm_runtime.response_results WHERE response_result_id=NEW.response_result_id; v_class:='response_content';
 WHEN 'outbound_outbox' THEN v_business:=NEW.business_id; v_class:='outbound_message_content';
 WHEN 'outbound_delivery_receipts' THEN v_business:=NEW.business_id; v_class:='provider_receipt_detail';
 WHEN 'customer_state_events' THEN v_business:=NEW.business_id; v_class:='customer_state_delta_detail';
 WHEN 'customer_state_event_conflicts' THEN SELECT business_id INTO v_business FROM crm_runtime.customer_state_events WHERE customer_state_event_id=NEW.customer_state_event_id; v_class:='customer_state_event_conflict_detail';
 WHEN 'provider_update_journal' THEN v_business:=NEW.business_id; v_class:='provider_update_payload';
 WHEN 'provider_update_conflicts' THEN SELECT business_id INTO v_business FROM crm_runtime.provider_update_journal WHERE provider_update_journal_id=NEW.provider_update_journal_id; v_class:='provider_update_conflict_detail';
 WHEN 'provider_update_operations' THEN v_business:=NEW.business_id; v_class:='provider_update_operation_audit';
 WHEN 'customer_channel_identities' THEN v_business:=NEW.business_id; v_class:='identity_history';
 WHEN 'identity_operations' THEN v_business:=NEW.business_id; v_class:='identity_operation_audit';
 WHEN 'business_lifecycle_events' THEN v_business:=NEW.business_id; v_class:='business_lifecycle_audit';
 WHEN 'retention_purge_runs' THEN v_business:=NEW.business_id; v_class:='purge_operation_audit';
 ELSE RAISE EXCEPTION USING ERRCODE='0A000',MESSAGE='No fixed Business retention class mapping exists for this table';
 END CASE;
 IF v_business IS NULL OR v_business='' THEN RAISE EXCEPTION USING ERRCODE='23503',MESSAGE='Business retention scope could not be resolved from parent'; END IF;
 IF TG_TABLE_NAME IN ('inbound_conflicts','response_result_conflicts','customer_state_event_conflicts','provider_update_conflicts') THEN
  IF NEW.retention_business_id IS NOT NULL AND NEW.retention_business_id<>v_business THEN RAISE EXCEPTION USING ERRCODE='23514',MESSAGE='Child retention Business_ID must match its parent'; END IF;
  NEW.retention_business_id:=v_business;
 END IF;
 IF NEW.retention_record_class IS NOT NULL AND NEW.retention_record_class<>v_class THEN RAISE EXCEPTION USING ERRCODE='23514',MESSAGE='Caller cannot choose the fixed retention class'; END IF;
 IF TG_OP='UPDATE' AND OLD.retention_policy_id IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Legacy retained row has no M005 policy assignment; explicit reconciliation is required before update';
 END IF;
 IF TG_OP='INSERT' AND (NEW.retention_clock_start_at IS NOT NULL OR NEW.retention_until IS NOT NULL OR NEW.content_purged_at IS NOT NULL) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='Retention clock, expiry and purge timestamp are database-managed';
 END IF;
 IF TG_OP='UPDATE' AND (
  NEW.retention_clock_start_at IS DISTINCT FROM OLD.retention_clock_start_at OR
  NEW.retention_until IS DISTINCT FROM OLD.retention_until OR
  (NEW.content_purged_at IS DISTINCT FROM OLD.content_purged_at AND pg_catalog.current_setting('crm.retention_purge',true) IS DISTINCT FROM 'on')
 ) THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Retention clock/expiry immutable; only purge API may set purge timestamp'; END IF;
 IF TG_OP='UPDATE' AND OLD.retention_policy_id IS NOT NULL THEN
  IF NEW.retention_policy_id IS DISTINCT FROM OLD.retention_policy_id OR NEW.retention_record_class IS DISTINCT FROM OLD.retention_record_class
   OR NEW.retention_policy_version IS DISTINCT FROM OLD.retention_policy_version THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Retention assignment is immutable after first write';
  END IF;
  v_policy:=OLD.retention_policy_id; v_version:=OLD.retention_policy_version;
  SELECT p.retention_days,p.clock_start_rule,p.expiry_disposition,p.legal_hold_applicability
   INTO v_days,v_rule,v_disposition,v_hold FROM crm_control.retention_policies p
   WHERE p.policy_id=v_policy AND p.business_id=v_business AND p.record_class=v_class AND p.policy_version=v_version;
  IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='23514',MESSAGE='Previously assigned retention policy is missing'; END IF;
 ELSE
  SELECT r.policy_id,r.policy_version,r.retention_days,r.clock_start_rule,r.expiry_disposition,r.legal_hold_applicability
   INTO v_policy,v_version,v_days,v_rule,v_disposition,v_hold
  FROM crm_control.resolve_business_retention_policy(v_business,v_class,v_now) r;
 END IF;
 NEW.retention_policy_id:=v_policy; NEW.retention_record_class:=v_class; NEW.retention_policy_version:=v_version;
 IF v_rule='received_at' THEN
  IF TG_TABLE_NAME IN ('inbound_messages','provider_update_journal') THEN v_start:=NEW.received_at; END IF;
 ELSIF v_rule='created_at' THEN
  IF TG_TABLE_NAME='response_results' THEN v_start:=NEW.created_at; ELSIF TG_TABLE_NAME='response_result_conflicts' THEN v_start:=NEW.first_seen_at; END IF;
 ELSIF v_rule='occurred_at' THEN
  IF TG_TABLE_NAME IN ('provider_update_operations','identity_operations','business_lifecycle_events') THEN v_start:=NEW.occurred_at; END IF;
 ELSIF v_rule='disposition_at' THEN
  IF TG_TABLE_NAME IN ('inbound_conflicts','provider_update_conflicts','customer_state_event_conflicts','response_result_conflicts')
   AND NEW.disposition_status IN ('RESOLVED','DISMISSED') THEN v_start:=NEW.disposition_at; END IF;
 ELSIF v_rule='applied_at' THEN
  IF TG_TABLE_NAME='outbound_delivery_receipts' AND NEW.apply_status='applied' THEN v_start:=NEW.applied_at; END IF;
 ELSIF v_rule='closed_at' THEN
  IF TG_TABLE_NAME='customer_channel_identities' AND NEW.verification_status IN ('revoked','superseded') THEN v_start:=NEW.closed_at; END IF;
 ELSIF v_rule='first_seen_at' THEN
  IF TG_TABLE_NAME='response_result_conflicts' THEN v_start:=NEW.first_seen_at; END IF;
 ELSIF v_rule='terminal_at' THEN
  IF TG_TABLE_NAME='inbound_messages' THEN
   IF NEW.processing_status='completed' THEN v_start:=v_now; END IF;
  ELSIF TG_TABLE_NAME='provider_update_journal' THEN
   IF NEW.handling_status IN ('dispatched','ignored') THEN v_start:=coalesce(NEW.handled_at,v_now); END IF;
  ELSIF TG_TABLE_NAME='outbound_outbox' THEN
   IF NEW.send_status IN ('accepted','rejected','cancelled') THEN
    v_start:=coalesce(NEW.provider_accepted_at,NEW.attempted_at,NEW.updated_at,v_now);
   END IF;
  ELSIF TG_TABLE_NAME='customer_state_events' THEN
   IF NEW.merge_status IN ('committed','no_change') THEN v_start:=coalesce(NEW.committed_at,v_now); END IF;
  END IF;
 ELSIF v_rule='ended_at' AND TG_TABLE_NAME='retention_purge_runs' THEN v_start:=NEW.completed_at;
 END IF;
 IF TG_OP='UPDATE' AND OLD.retention_clock_start_at IS NOT NULL THEN NEW.retention_clock_start_at:=OLD.retention_clock_start_at;
 ELSE NEW.retention_clock_start_at:=v_start; END IF;
 IF TG_OP='UPDATE' AND OLD.retention_until IS NOT NULL THEN NEW.retention_until:=OLD.retention_until;
 ELSIF NEW.retention_clock_start_at IS NOT NULL THEN NEW.retention_until:=NEW.retention_clock_start_at+pg_catalog.make_interval(days=>v_days);
 ELSE NEW.retention_until:=NULL; END IF;
 RETURN NEW;
END;
$function$;

CREATE TRIGGER retention_inbound_messages BEFORE INSERT OR UPDATE ON crm_runtime.inbound_messages FOR EACH ROW EXECUTE FUNCTION crm_control.assign_business_retention_policy();
CREATE TRIGGER retention_inbound_conflicts BEFORE INSERT OR UPDATE ON crm_runtime.inbound_conflicts FOR EACH ROW EXECUTE FUNCTION crm_control.assign_business_retention_policy();
CREATE TRIGGER retention_response_results BEFORE INSERT OR UPDATE ON crm_runtime.response_results FOR EACH ROW EXECUTE FUNCTION crm_control.assign_business_retention_policy();
CREATE TRIGGER retention_response_conflicts BEFORE INSERT OR UPDATE ON crm_runtime.response_result_conflicts FOR EACH ROW EXECUTE FUNCTION crm_control.assign_business_retention_policy();
CREATE TRIGGER retention_outbound_outbox BEFORE INSERT OR UPDATE ON crm_runtime.outbound_outbox FOR EACH ROW EXECUTE FUNCTION crm_control.assign_business_retention_policy();
CREATE TRIGGER retention_outbound_receipts BEFORE INSERT OR UPDATE ON crm_runtime.outbound_delivery_receipts FOR EACH ROW EXECUTE FUNCTION crm_control.assign_business_retention_policy();
CREATE TRIGGER retention_state_events BEFORE INSERT OR UPDATE ON crm_runtime.customer_state_events FOR EACH ROW EXECUTE FUNCTION crm_control.assign_business_retention_policy();
CREATE TRIGGER retention_state_conflicts BEFORE INSERT OR UPDATE ON crm_runtime.customer_state_event_conflicts FOR EACH ROW EXECUTE FUNCTION crm_control.assign_business_retention_policy();
CREATE TRIGGER retention_provider_journal BEFORE INSERT OR UPDATE ON crm_runtime.provider_update_journal FOR EACH ROW EXECUTE FUNCTION crm_control.assign_business_retention_policy();
CREATE TRIGGER retention_provider_conflicts BEFORE INSERT OR UPDATE ON crm_runtime.provider_update_conflicts FOR EACH ROW EXECUTE FUNCTION crm_control.assign_business_retention_policy();
CREATE TRIGGER retention_provider_operations BEFORE INSERT OR UPDATE ON crm_runtime.provider_update_operations FOR EACH ROW EXECUTE FUNCTION crm_control.assign_business_retention_policy();
CREATE TRIGGER retention_identity_history BEFORE INSERT OR UPDATE ON crm_identity.customer_channel_identities FOR EACH ROW EXECUTE FUNCTION crm_control.assign_business_retention_policy();
CREATE TRIGGER retention_identity_operations BEFORE INSERT OR UPDATE ON crm_identity.identity_operations FOR EACH ROW EXECUTE FUNCTION crm_control.assign_business_retention_policy();
CREATE TRIGGER retention_business_events BEFORE INSERT OR UPDATE ON crm_control.business_lifecycle_events FOR EACH ROW EXECUTE FUNCTION crm_control.assign_business_retention_policy();
CREATE TRIGGER retention_purge_runs BEFORE INSERT OR UPDATE ON crm_control.retention_purge_runs FOR EACH ROW EXECUTE FUNCTION crm_control.assign_business_retention_policy();

CREATE FUNCTION crm_control.assign_platform_retention_policy()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_policy uuid; v_version integer; v_days integer; v_rule text; v_disposition text; v_hold boolean;
BEGIN
 IF NEW.platform_record_class IS DISTINCT FROM 'retention_governance_audit' THEN RAISE EXCEPTION USING ERRCODE='23514',MESSAGE='Platform governance audit class is fixed'; END IF;
 SELECT p.platform_policy_id,p.policy_version,p.retention_days,p.clock_start_rule,p.expiry_disposition,p.legal_hold_applicability
 INTO v_policy,v_version,v_days,v_rule,v_disposition,v_hold
 FROM crm_control.resolve_platform_retention_policy('retention_governance_audit',NEW.occurred_at) p;
 IF NEW.platform_policy_id IS NOT NULL AND (NEW.platform_policy_id<>v_policy OR NEW.platform_policy_version<>v_version) THEN
  RAISE EXCEPTION USING ERRCODE='23514',MESSAGE='Caller cannot choose a different Platform policy';
 END IF;
 IF NEW.retention_clock_start_at IS NOT NULL OR NEW.retention_until IS NOT NULL OR NEW.content_purged_at IS NOT NULL THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='Platform retention metadata is database-managed';
 END IF;
 IF v_rule<>'occurred_at' THEN RAISE EXCEPTION USING ERRCODE='23514',MESSAGE='Platform governance V1 supports occurred_at clock only'; END IF;
 NEW.platform_policy_id:=v_policy; NEW.platform_policy_version:=v_version;
 NEW.retention_clock_start_at:=NEW.occurred_at;
 NEW.retention_until:=NEW.occurred_at+pg_catalog.make_interval(days=>v_days);
 RETURN NEW;
END;
$function$;
CREATE TRIGGER retention_governance_assignment BEFORE INSERT ON crm_control.retention_governance_audit
FOR EACH ROW EXECUTE FUNCTION crm_control.assign_platform_retention_policy();

CREATE FUNCTION crm_control.seed_platform_retention_policy(
 p_retention_days integer,p_clock_start_rule text,p_expiry_disposition text,p_minimum_retained_metadata jsonb,
 p_legal_hold_applicability boolean,p_approval_reference text,p_effective_from timestamptz DEFAULT pg_catalog.clock_timestamp()
) RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_policy uuid:=pg_catalog.gen_random_uuid(); v_event uuid; v_old record; v_request jsonb; v_checksum text; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 IF p_retention_days IS NULL OR p_retention_days<=0 OR p_clock_start_rule<>'occurred_at'
  OR p_expiry_disposition NOT IN ('REDACT_SELECTED_FIELDS','RETAIN_TOMBSTONE')
  OR p_minimum_retained_metadata IS NULL OR pg_catalog.jsonb_typeof(p_minimum_retained_metadata)<>'object'
  OR p_legal_hold_applicability IS NULL OR btrim(coalesce(p_approval_reference,''))='' THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='Platform bootstrap needs explicit positive duration, clock, disposition, metadata, hold rule and approval';
 END IF;
 IF p_effective_from>v_now THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='First Platform policy must be effective now'; END IF;
 v_request:=pg_catalog.jsonb_build_object('retention_days',p_retention_days,'clock_start_rule',p_clock_start_rule,
  'expiry_disposition',p_expiry_disposition,'minimum_retained_metadata',p_minimum_retained_metadata,
  'legal_hold_applicability',p_legal_hold_applicability,'approval_reference',p_approval_reference,'effective_from',p_effective_from);
 PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended('PLATFORM:retention_governance_audit',9054));
 SELECT * INTO v_old FROM crm_control.retention_governance_audit WHERE bootstrap_migration_id='005_phase1_retention_policy_and_purge';
 IF FOUND THEN
  IF v_old.request_payload=v_request THEN RETURN pg_catalog.jsonb_build_object('outcome','duplicate_noop','platform_policy_id',v_old.platform_policy_id,'governance_event_id',v_old.retention_governance_event_id); END IF;
  RETURN pg_catalog.jsonb_build_object('outcome','idempotency_conflict');
 END IF;
 SELECT checksum_sha256 INTO v_checksum FROM crm_control.schema_migrations WHERE migration_id='005_phase1_retention_policy_and_purge';
 IF NOT FOUND OR v_checksum IS NULL OR v_checksum !~ '^[0-9a-f]{64}$' THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Platform bootstrap requires exact M005 checksum evidence'; END IF;
 INSERT INTO crm_control.platform_retention_policies(platform_policy_id,record_class,policy_version,retention_days,
  clock_start_rule,expiry_disposition,minimum_retained_metadata,legal_hold_applicability,effective_from,effective_until,
  approved_by,approved_at,approval_reference)
 VALUES(v_policy,'retention_governance_audit',1,p_retention_days,p_clock_start_rule,p_expiry_disposition,
  p_minimum_retained_metadata,p_legal_hold_applicability,p_effective_from,NULL,session_user,v_now,p_approval_reference);
 INSERT INTO crm_control.retention_governance_audit(affected_business_id,platform_policy_id,platform_record_class,
  platform_policy_version,event_type,actor_principal,approval_reference,idempotency_key,request_payload,event_metadata,
  bootstrap_migration_id,bootstrap_migration_checksum,occurred_at)
 VALUES(NULL,v_policy,'retention_governance_audit',1,'PLATFORM_RETENTION_BOOTSTRAPPED',session_user,p_approval_reference,
  'M005_PLATFORM_BOOTSTRAP',v_request,pg_catalog.jsonb_build_object('bootstrap_method','MIGRATION_LEDGER'),
  '005_phase1_retention_policy_and_purge',v_checksum,v_now)
 RETURNING retention_governance_event_id INTO v_event;
 RETURN pg_catalog.jsonb_build_object('outcome','bootstrapped','platform_policy_id',v_policy,'governance_event_id',v_event);
END;
$function$;

CREATE FUNCTION crm_control.bootstrap_business(
 p_business_id text,p_creation_reference text,p_policy_set jsonb,p_feature_classes text[],p_idempotency_key text,p_approval_reference text
) RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_now timestamptz:=pg_catalog.clock_timestamp(); v_request jsonb; v_old record; v_policy jsonb;
 v_class text; v_days integer; v_clock text; v_disposition text; v_metadata jsonb; v_hold boolean;
 v_policy_id uuid; v_event uuid; v_expected integer; v_count integer; v_result jsonb;
BEGIN
 IF p_business_id IS NULL OR p_business_id='' OR p_business_id<>btrim(p_business_id)
  OR btrim(coalesce(p_creation_reference,''))='' OR p_policy_set IS NULL OR pg_catalog.jsonb_typeof(p_policy_set)<>'array'
  OR btrim(coalesce(p_idempotency_key,''))='' OR btrim(coalesce(p_approval_reference,''))='' THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='Business bootstrap requires exact ID, provenance, policy array, idempotency and approval';
 END IF;
 v_request:=pg_catalog.jsonb_build_object('business_id',p_business_id,'creation_reference',p_creation_reference,
  'policy_set',p_policy_set,'feature_classes',coalesce(to_jsonb(p_feature_classes),'[]'::jsonb),'approval_reference',p_approval_reference);
 PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(p_business_id||chr(31)||p_idempotency_key,9055));
 SELECT * INTO v_old FROM crm_control.business_lifecycle_events WHERE business_id=p_business_id AND idempotency_key=p_idempotency_key;
 IF FOUND THEN
  IF v_old.request_payload=v_request THEN RETURN v_old.result_payload||pg_catalog.jsonb_build_object('outcome','duplicate_noop'); END IF;
  RETURN pg_catalog.jsonb_build_object('outcome','idempotency_conflict');
 END IF;
 IF EXISTS(SELECT 1 FROM crm_control.business_registry WHERE business_id=p_business_id) THEN
  RAISE EXCEPTION USING ERRCODE='23505',MESSAGE='Business_ID already exists; use a controlled reconciliation path';
 END IF;
 PERFORM 1 FROM crm_control.resolve_platform_retention_policy('retention_governance_audit',v_now);
 SELECT count(*) INTO v_count FROM pg_catalog.jsonb_array_elements(p_policy_set);
 IF v_count=0 OR v_count<>(SELECT count(DISTINCT value->>'record_class') FROM pg_catalog.jsonb_array_elements(p_policy_set)) THEN
  RAISE EXCEPTION USING ERRCODE='23505',MESSAGE='Business policy set is empty or has duplicate classes';
 END IF;
 IF EXISTS(SELECT 1 FROM pg_catalog.jsonb_array_elements(p_policy_set) p(value)
  LEFT JOIN crm_control.retention_record_class_catalog c ON c.record_class=p.value->>'record_class' AND c.retention_scope='BUSINESS'
  WHERE c.record_class IS NULL) THEN RAISE EXCEPTION USING ERRCODE='23514',MESSAGE='Business policy set contains unknown or Platform classes'; END IF;
 IF EXISTS(SELECT 1 FROM crm_control.retention_record_class_catalog c
  WHERE c.retention_scope='BUSINESS' AND (c.required_for_business_bootstrap OR c.record_class=ANY(coalesce(p_feature_classes,ARRAY[]::text[])))
   AND NOT EXISTS(SELECT 1 FROM pg_catalog.jsonb_array_elements(p_policy_set) p(value) WHERE p.value->>'record_class'=c.record_class)) THEN
  RAISE EXCEPTION USING ERRCODE='23514',MESSAGE='Business policy set is incomplete for the base platform or requested features';
 END IF;
 IF EXISTS(SELECT 1 FROM unnest(coalesce(p_feature_classes,ARRAY[]::text[])) f(record_class)
  LEFT JOIN crm_control.retention_record_class_catalog c ON c.record_class=f.record_class AND c.retention_scope='BUSINESS'
  WHERE c.record_class IS NULL OR c.availability<>'FEATURE') THEN
  RAISE EXCEPTION USING ERRCODE='23514',MESSAGE='Feature list must use explicit FEATURE classes, not conditional candidates';
 END IF;
 IF EXISTS(SELECT 1 FROM pg_catalog.jsonb_array_elements(p_policy_set) p(value)
  JOIN crm_control.retention_record_class_catalog c ON c.record_class=p.value->>'record_class'
  WHERE c.availability='CONDITIONAL') THEN
  RAISE EXCEPTION USING ERRCODE='23514',MESSAGE='Conditional Config projection/intake classes are not part of V1 Business bootstrap';
 END IF;
 INSERT INTO crm_control.business_registry(business_id,business_status,lifecycle_version,creation_reference)
 VALUES(p_business_id,'REGISTERED',1,p_creation_reference);
 FOR v_policy IN SELECT value FROM pg_catalog.jsonb_array_elements(p_policy_set) LOOP
  IF pg_catalog.jsonb_typeof(v_policy)<>'object'
   OR (SELECT count(*) FROM pg_catalog.jsonb_object_keys(v_policy))<>6
   OR NOT(v_policy ?& ARRAY['record_class','retention_days','clock_start_rule','expiry_disposition','minimum_retained_metadata','legal_hold_applicability']) THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='Policy object must contain exactly six documented fields';
  END IF;
  v_class:=v_policy->>'record_class';
  BEGIN v_days:=(v_policy->>'retention_days')::integer; EXCEPTION WHEN others THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='retention_days must be an integer'; END;
  v_clock:=v_policy->>'clock_start_rule'; v_disposition:=v_policy->>'expiry_disposition'; v_metadata:=v_policy->'minimum_retained_metadata';
  BEGIN v_hold:=(v_policy->>'legal_hold_applicability')::boolean; EXCEPTION WHEN others THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='legal_hold_applicability must be Boolean'; END;
  IF pg_catalog.jsonb_typeof(v_metadata)<>'object' THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='minimum_retained_metadata must be an object'; END IF;
  INSERT INTO crm_control.retention_policies(business_id,record_class,policy_version,retention_days,clock_start_rule,
   expiry_disposition,minimum_retained_metadata,legal_hold_applicability,effective_from,effective_until,approved_by,approved_at,approval_reference)
  VALUES(p_business_id,v_class,1,v_days,v_clock,v_disposition,v_metadata,v_hold,v_now,NULL,session_user,v_now,p_approval_reference)
  RETURNING policy_id INTO v_policy_id;
  INSERT INTO crm_control.retention_governance_audit(affected_business_id,event_type,actor_principal,approval_reference,
   idempotency_key,request_payload,event_metadata,occurred_at)
  VALUES(p_business_id,'BUSINESS_RETENTION_POLICY_BOOTSTRAPPED',session_user,p_approval_reference,p_idempotency_key||':'||v_class,
   pg_catalog.jsonb_build_object('business_id',p_business_id,'record_class',v_class,'policy_id',v_policy_id,'policy_version',1),
   pg_catalog.jsonb_build_object('retention_days',v_days,'clock_start_rule',v_clock,'expiry_disposition',v_disposition,
    'legal_hold_applicability',v_hold),v_now);
 END LOOP;
 SELECT count(*) INTO v_expected FROM crm_control.retention_record_class_catalog c WHERE c.retention_scope='BUSINESS'
  AND (c.required_for_business_bootstrap OR c.record_class=ANY(coalesce(p_feature_classes,ARRAY[]::text[])));
 SELECT count(*) INTO v_count FROM crm_control.retention_policies p JOIN crm_control.retention_record_class_catalog c USING(record_class)
 WHERE p.business_id=p_business_id AND p.policy_version=1 AND p.effective_from<=v_now
  AND (p.effective_until IS NULL OR v_now<p.effective_until)
  AND (c.required_for_business_bootstrap OR c.record_class=ANY(coalesce(p_feature_classes,ARRAY[]::text[])));
 IF v_count<>v_expected THEN RAISE EXCEPTION USING ERRCODE='23514',MESSAGE='Initial Business policy set is incomplete or ambiguous'; END IF;
 v_result:=pg_catalog.jsonb_build_object('outcome','registered','business_id',p_business_id,'business_status','REGISTERED','lifecycle_version',1,'policy_count',v_count);
 INSERT INTO crm_control.business_lifecycle_events(business_id,previous_business_status,new_business_status,operation_type,
  lifecycle_version,actor_principal,reason_code,approval_reference,idempotency_key,request_payload,result_payload,occurred_at)
 VALUES(p_business_id,NULL,'REGISTERED','BUSINESS_REGISTERED',1,session_user,'INITIAL_REGISTRATION',p_approval_reference,
  p_idempotency_key,v_request,v_result,v_now)
 RETURNING business_lifecycle_event_id INTO v_event;
 RETURN v_result||pg_catalog.jsonb_build_object('business_lifecycle_event_id',v_event);
END;
$function$;

CREATE FUNCTION crm_control.place_retention_hold(
 p_scope text,p_business_id text,p_record_class text,p_target_schema text,p_target_table text,p_target_key_column text,
 p_target_record_key text,p_reason_code text,p_approval_reference text,p_idempotency_key text
) RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_hold uuid:=pg_catalog.gen_random_uuid(); v_event uuid; v_old record; v_payload jsonb;
BEGIN
 IF p_scope NOT IN('BUSINESS','PLATFORM') OR btrim(coalesce(p_target_record_key,''))='' OR btrim(coalesce(p_reason_code,''))=''
  OR btrim(coalesce(p_approval_reference,''))='' OR btrim(coalesce(p_idempotency_key,''))='' THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='Hold requires exact scope/target, reason, approval and idempotency';
 END IF;
 IF (p_scope='BUSINESS' AND p_business_id IS NULL) OR (p_scope='PLATFORM' AND p_business_id IS NOT NULL) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='Business_ID must exactly match retention scope';
 END IF;
 IF NOT EXISTS(SELECT 1 FROM crm_control.retention_record_class_targets t JOIN crm_control.retention_record_class_catalog c USING(record_class)
  WHERE t.record_class=p_record_class AND t.target_schema=p_target_schema AND t.target_table=p_target_table
   AND t.target_key_column=p_target_key_column AND c.retention_scope=p_scope) THEN
  RAISE EXCEPTION USING ERRCODE='23514',MESSAGE='Hold target is not in the fixed class/table/key allowlist';
 END IF;
 v_payload:=pg_catalog.jsonb_build_object('scope',p_scope,'business_id',p_business_id,'record_class',p_record_class,
  'target_schema',p_target_schema,'target_table',p_target_table,'target_key_column',p_target_key_column,
  'target_record_key',p_target_record_key,'reason_code',p_reason_code,'approval_reference',p_approval_reference);
 PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(p_scope||chr(31)||coalesce(p_business_id,'<PLATFORM>')||chr(31)||p_idempotency_key,9056));
 SELECT * INTO v_old FROM crm_control.retention_holds WHERE retention_scope=p_scope AND business_id IS NOT DISTINCT FROM p_business_id
  AND idempotency_key=p_idempotency_key;
 IF FOUND THEN
  IF v_old.request_payload=v_payload THEN RETURN pg_catalog.jsonb_build_object('outcome','duplicate_noop','retention_hold_id',v_old.retention_hold_id); END IF;
  RETURN pg_catalog.jsonb_build_object('outcome','idempotency_conflict');
 END IF;
 INSERT INTO crm_control.retention_holds(retention_hold_id,retention_scope,business_id,record_class,target_schema,target_table,
  target_key_column,target_record_key,reason_code,approval_reference,idempotency_key,request_payload,created_by)
 VALUES(v_hold,p_scope,p_business_id,p_record_class,p_target_schema,p_target_table,p_target_key_column,p_target_record_key,
  p_reason_code,p_approval_reference,p_idempotency_key,v_payload,session_user);
 INSERT INTO crm_control.retention_governance_audit(affected_business_id,event_type,actor_principal,approval_reference,
  idempotency_key,request_payload,event_metadata)
 VALUES(p_business_id,'LEGAL_HOLD_PLACED',session_user,p_approval_reference,'HOLD:'||coalesce(p_business_id,'PLATFORM')||':'||p_idempotency_key,v_payload,
  pg_catalog.jsonb_build_object('retention_hold_id',v_hold))
 RETURNING retention_governance_event_id INTO v_event;
 RETURN pg_catalog.jsonb_build_object('outcome','held','retention_hold_id',v_hold,'governance_event_id',v_event);
END;
$function$;

CREATE FUNCTION crm_control.release_retention_hold(p_retention_hold_id uuid,p_reason_code text,p_approval_reference text,p_idempotency_key text)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_hold record; v_event uuid; v_payload jsonb;
BEGIN
 IF p_retention_hold_id IS NULL OR btrim(coalesce(p_reason_code,''))='' OR btrim(coalesce(p_approval_reference,''))=''
  OR btrim(coalesce(p_idempotency_key,''))='' THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='Hold release requires ID, reason, approval and idempotency'; END IF;
 SELECT * INTO v_hold FROM crm_control.retention_holds WHERE retention_hold_id=p_retention_hold_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','not_found'); END IF;
 IF v_hold.hold_status='RELEASED' THEN RETURN pg_catalog.jsonb_build_object('outcome','already_released','retention_hold_id',p_retention_hold_id); END IF;
 v_payload:=pg_catalog.jsonb_build_object('retention_hold_id',p_retention_hold_id,'reason_code',p_reason_code);
 UPDATE crm_control.retention_holds SET hold_status='RELEASED',released_by=session_user,release_reason=p_reason_code,
  release_approval_reference=p_approval_reference,release_idempotency_key=p_idempotency_key,released_at=pg_catalog.clock_timestamp()
 WHERE retention_hold_id=p_retention_hold_id;
 INSERT INTO crm_control.retention_governance_audit(affected_business_id,event_type,actor_principal,approval_reference,
  idempotency_key,request_payload,event_metadata)
 VALUES(v_hold.business_id,'LEGAL_HOLD_RELEASED',session_user,p_approval_reference,'HOLD_RELEASE:'||coalesce(v_hold.business_id,'PLATFORM')||':'||p_idempotency_key,v_payload,
  pg_catalog.jsonb_build_object('record_class',v_hold.record_class,'target_record_key',v_hold.target_record_key))
 RETURNING retention_governance_event_id INTO v_event;
 RETURN pg_catalog.jsonb_build_object('outcome','released','retention_hold_id',p_retention_hold_id,'governance_event_id',v_event);
END;
$function$;

CREATE FUNCTION crm_control.purge_expired_business_content(p_business_id text,p_record_class text,p_max_rows integer,p_idempotency_key text)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER SET search_path=pg_catalog,crm_control,crm_runtime,crm_identity
AS $function$
DECLARE v_now timestamptz:=pg_catalog.clock_timestamp(); v_run uuid; v_request jsonb; v_old record;
 v_count integer:=0; v_extra integer:=0; v_result jsonb; v_target_disposition text;
BEGIN
 IF p_business_id IS NULL OR p_record_class IS NULL OR p_max_rows IS NULL OR p_max_rows NOT BETWEEN 1 AND 100
  OR btrim(coalesce(p_idempotency_key,''))='' THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='Purge requires exact Business/class, a 1..100 bound and idempotency'; END IF;
 IF NOT EXISTS(SELECT 1 FROM crm_control.retention_record_class_catalog WHERE record_class=p_record_class AND retention_scope='BUSINESS' AND purge_supported_v1) THEN
  RETURN pg_catalog.jsonb_build_object('outcome','separate_archive_or_erasure_required','purged_count',0);
 END IF;
 v_request:=pg_catalog.jsonb_build_object('business_id',p_business_id,'record_class',p_record_class,'max_rows',p_max_rows);
 PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(p_business_id||chr(31)||p_idempotency_key,9057));
 SELECT * INTO v_old FROM crm_control.retention_purge_runs WHERE business_id=p_business_id AND idempotency_key=p_idempotency_key;
 IF FOUND THEN
  IF v_old.request_payload=v_request THEN RETURN v_old.result_payload||pg_catalog.jsonb_build_object('outcome','duplicate_noop'); END IF;
  RETURN pg_catalog.jsonb_build_object('outcome','idempotency_conflict');
 END IF;
 PERFORM 1 FROM crm_control.resolve_business_retention_policy(p_business_id,'purge_operation_audit',v_now);
 SELECT expiry_disposition INTO v_target_disposition
 FROM crm_control.resolve_business_retention_policy(p_business_id,p_record_class,v_now);
 IF v_target_disposition<>'REDACT_CONTENT' THEN
  RETURN pg_catalog.jsonb_build_object('outcome','policy_requires_separate_archive_or_disposition',
   'business_id',p_business_id,'record_class',p_record_class,'purged_count',0,
   'required_disposition',v_target_disposition);
 END IF;
 PERFORM pg_catalog.set_config('crm.retention_purge','on',true);

 IF p_record_class='inbound_canonical_payload' THEN
  WITH chosen AS (
   SELECT im.inbound_message_id FROM crm_runtime.inbound_messages im
   JOIN crm_runtime.conversation_state cs ON cs.business_id=im.business_id AND cs.channel=im.channel
    AND cs.channel_account_id=im.channel_account_id AND cs.conversation_id=im.conversation_id
   WHERE im.business_id=p_business_id AND im.processing_status='completed' AND cs.active_batch_id IS NULL
    AND im.retention_until<=v_now AND im.content_purged_at IS NULL
    AND NOT EXISTS(SELECT 1 FROM crm_control.retention_holds h WHERE h.retention_scope='BUSINESS' AND h.business_id=p_business_id
     AND h.record_class=p_record_class AND h.target_table='inbound_messages' AND h.target_record_key=im.inbound_message_id::text AND h.hold_status IS DISTINCT FROM 'RELEASED')
   ORDER BY im.retention_until,im.inbound_message_id LIMIT p_max_rows FOR UPDATE OF im SKIP LOCKED
  )
  UPDATE crm_runtime.inbound_messages im SET canonical_payload='{}'::jsonb,payload_reference=NULL,content_purged_at=v_now
  FROM chosen WHERE im.inbound_message_id=chosen.inbound_message_id;
  GET DIAGNOSTICS v_count=ROW_COUNT;

 ELSIF p_record_class='inbound_conflict_detail' THEN
  WITH chosen AS (
   SELECT ic.inbound_conflict_id FROM crm_runtime.inbound_conflicts ic
   JOIN crm_runtime.inbound_messages im ON im.inbound_message_id=ic.inbound_message_id
   JOIN crm_runtime.conversation_state cs ON cs.business_id=im.business_id AND cs.channel=im.channel
    AND cs.channel_account_id=im.channel_account_id AND cs.conversation_id=im.conversation_id
   WHERE im.business_id=p_business_id AND im.processing_status='completed' AND cs.active_batch_id IS NULL
    AND ic.disposition_status IN('RESOLVED','DISMISSED') AND ic.retention_until<=v_now AND ic.content_purged_at IS NULL
    AND NOT EXISTS(SELECT 1 FROM crm_control.retention_holds h WHERE h.retention_scope='BUSINESS' AND h.business_id=p_business_id
     AND h.record_class=p_record_class AND h.target_table='inbound_conflicts' AND h.target_record_key=ic.inbound_conflict_id::text AND h.hold_status IS DISTINCT FROM 'RELEASED')
   ORDER BY ic.retention_until,ic.inbound_conflict_id LIMIT p_max_rows FOR UPDATE OF ic SKIP LOCKED
  )
  UPDATE crm_runtime.inbound_conflicts ic SET conflicting_identity='{}'::jsonb,diagnostic='{}'::jsonb,content_purged_at=v_now
  FROM chosen WHERE ic.inbound_conflict_id=chosen.inbound_conflict_id;
  GET DIAGNOSTICS v_count=ROW_COUNT;

 ELSIF p_record_class='provider_update_payload' THEN
  WITH chosen AS (
   SELECT j.provider_update_journal_id FROM crm_runtime.provider_update_journal j
   WHERE j.business_id=p_business_id AND j.handling_status IN('dispatched','ignored') AND j.handled_at IS NOT NULL
    AND j.active_batch_id IS NULL AND j.retention_until<=v_now AND j.content_purged_at IS NULL
    AND NOT EXISTS(SELECT 1 FROM crm_control.retention_holds h WHERE h.retention_scope='BUSINESS' AND h.business_id=p_business_id
     AND h.record_class=p_record_class AND h.target_table='provider_update_journal' AND h.target_record_key=j.provider_update_journal_id::text AND h.hold_status IS DISTINCT FROM 'RELEASED')
   ORDER BY j.retention_until,j.provider_update_journal_id LIMIT p_max_rows FOR UPDATE OF j SKIP LOCKED
  )
  UPDATE crm_runtime.provider_update_journal j SET canonical_payload='{}'::jsonb,content_purged_at=v_now
  FROM chosen WHERE j.provider_update_journal_id=chosen.provider_update_journal_id;
  GET DIAGNOSTICS v_count=ROW_COUNT;

 ELSIF p_record_class='provider_update_conflict_detail' THEN
  WITH chosen AS (
   SELECT pc.provider_update_conflict_id FROM crm_runtime.provider_update_conflicts pc
   JOIN crm_runtime.provider_update_journal j ON j.provider_update_journal_id=pc.provider_update_journal_id
   WHERE j.business_id=p_business_id AND j.handling_status IN('dispatched','ignored') AND j.active_batch_id IS NULL
    AND pc.disposition_status IN('RESOLVED','DISMISSED') AND pc.retention_until<=v_now AND pc.content_purged_at IS NULL
    AND NOT EXISTS(SELECT 1 FROM crm_control.retention_holds h WHERE h.retention_scope='BUSINESS' AND h.business_id=p_business_id
     AND h.record_class=p_record_class AND h.target_table='provider_update_conflicts' AND h.target_record_key=pc.provider_update_conflict_id::text AND h.hold_status IS DISTINCT FROM 'RELEASED')
   ORDER BY pc.retention_until,pc.provider_update_conflict_id LIMIT p_max_rows FOR UPDATE OF pc SKIP LOCKED
  )
  UPDATE crm_runtime.provider_update_conflicts pc SET conflicting_payload='{}'::jsonb,conflicting_metadata='{}'::jsonb,content_purged_at=v_now
  FROM chosen WHERE pc.provider_update_conflict_id=chosen.provider_update_conflict_id;
  GET DIAGNOSTICS v_count=ROW_COUNT;

 ELSIF p_record_class='response_content' THEN
  WITH chosen AS (
   SELECT rr.response_result_id FROM crm_runtime.response_results rr
   JOIN crm_runtime.response_batches rb ON rb.response_batch_id=rr.response_batch_id
   WHERE rr.business_id=p_business_id AND rb.batch_status='completed' AND rr.result_status<>'review_required'
    AND rr.retention_until<=v_now AND rr.content_purged_at IS NULL
    AND NOT EXISTS(SELECT 1 FROM crm_runtime.outbound_outbox oo WHERE oo.response_result_id=rr.response_result_id AND oo.send_status IN('pending','attempting','unknown'))
    AND NOT EXISTS(SELECT 1 FROM crm_control.retention_holds h WHERE h.retention_scope='BUSINESS' AND h.business_id=p_business_id
     AND h.record_class=p_record_class AND h.target_table='response_results' AND h.target_record_key=rr.response_result_id::text AND h.hold_status IS DISTINCT FROM 'RELEASED')
   ORDER BY rr.retention_until,rr.response_result_id LIMIT p_max_rows FOR UPDATE OF rr SKIP LOCKED
  )
  UPDATE crm_runtime.response_results rr SET response_text='',response_payload='{}'::jsonb,guard_decision='{}'::jsonb,content_purged_at=v_now
  FROM chosen WHERE rr.response_result_id=chosen.response_result_id;
  GET DIAGNOSTICS v_count=ROW_COUNT;
  IF v_count<p_max_rows THEN
   WITH chosen AS (
    SELECT rc.response_result_conflict_id FROM crm_runtime.response_result_conflicts rc
    JOIN crm_runtime.response_results rr ON rr.response_result_id=rc.response_result_id
    JOIN crm_runtime.response_batches rb ON rb.response_batch_id=rr.response_batch_id
    WHERE rr.business_id=p_business_id AND rb.batch_status='completed' AND rc.disposition_status IN('RESOLVED','DISMISSED')
     AND rc.retention_until<=v_now AND rc.content_purged_at IS NULL
     AND NOT EXISTS(SELECT 1 FROM crm_control.retention_holds h WHERE h.retention_scope='BUSINESS' AND h.business_id=p_business_id
      AND h.record_class=p_record_class AND h.target_table='response_result_conflicts' AND h.target_record_key=rc.response_result_conflict_id::text AND h.hold_status IS DISTINCT FROM 'RELEASED')
    ORDER BY rc.retention_until,rc.response_result_conflict_id LIMIT (p_max_rows-v_count) FOR UPDATE OF rc SKIP LOCKED
   )
   UPDATE crm_runtime.response_result_conflicts rc SET conflicting_response_text=NULL,conflicting_response_payload='{}'::jsonb,
    conflicting_guard_decision='{}'::jsonb,content_purged_at=v_now
   FROM chosen WHERE rc.response_result_conflict_id=chosen.response_result_conflict_id;
   GET DIAGNOSTICS v_extra=ROW_COUNT; v_count:=v_count+v_extra;
  END IF;

 ELSIF p_record_class='outbound_message_content' THEN
  WITH chosen AS (
   SELECT oo.outbound_intent_id FROM crm_runtime.outbound_outbox oo
   WHERE oo.business_id=p_business_id AND oo.send_status IN('accepted','rejected','cancelled')
    AND oo.retention_until<=v_now AND oo.content_purged_at IS NULL
    AND NOT EXISTS(SELECT 1 FROM crm_control.retention_holds h WHERE h.retention_scope='BUSINESS' AND h.business_id=p_business_id
     AND h.record_class=p_record_class AND h.target_table='outbound_outbox' AND h.target_record_key=oo.outbound_intent_id::text AND h.hold_status IS DISTINCT FROM 'RELEASED')
   ORDER BY oo.retention_until,oo.outbound_intent_id LIMIT p_max_rows FOR UPDATE OF oo SKIP LOCKED
  )
  UPDATE crm_runtime.outbound_outbox oo SET message_payload='{}'::jsonb,content_purged_at=v_now
  FROM chosen WHERE oo.outbound_intent_id=chosen.outbound_intent_id;
  GET DIAGNOSTICS v_count=ROW_COUNT;

 ELSIF p_record_class='provider_receipt_detail' THEN
  WITH chosen AS (
   SELECT r.receipt_id FROM crm_runtime.outbound_delivery_receipts r
   WHERE r.business_id=p_business_id AND r.apply_status='applied' AND r.retention_until<=v_now AND r.content_purged_at IS NULL
    AND NOT EXISTS(SELECT 1 FROM crm_control.retention_holds h WHERE h.retention_scope='BUSINESS' AND h.business_id=p_business_id
     AND h.record_class=p_record_class AND h.target_table='outbound_delivery_receipts' AND h.target_record_key=r.receipt_id::text AND h.hold_status IS DISTINCT FROM 'RELEASED')
   ORDER BY r.retention_until,r.receipt_id LIMIT p_max_rows FOR UPDATE OF r SKIP LOCKED
  )
  UPDATE crm_runtime.outbound_delivery_receipts r SET receipt_payload='{}'::jsonb,content_purged_at=v_now
  FROM chosen WHERE r.receipt_id=chosen.receipt_id;
  GET DIAGNOSTICS v_count=ROW_COUNT;

 ELSIF p_record_class='customer_state_delta_detail' THEN
  WITH chosen AS (
   SELECT ev.customer_state_event_id FROM crm_runtime.customer_state_events ev
   WHERE ev.business_id=p_business_id AND ev.merge_status IN('committed','no_change') AND ev.retention_until<=v_now
    AND ev.content_purged_at IS NULL
    AND NOT EXISTS(SELECT 1 FROM crm_control.retention_holds h WHERE h.retention_scope='BUSINESS' AND h.business_id=p_business_id
     AND h.record_class=p_record_class AND h.target_table='customer_state_events' AND h.target_record_key=ev.customer_state_event_id::text AND h.hold_status IS DISTINCT FROM 'RELEASED')
   ORDER BY ev.retention_until,ev.customer_state_event_id LIMIT p_max_rows FOR UPDATE OF ev SKIP LOCKED
  )
  UPDATE crm_runtime.customer_state_events ev SET extraction_delta='{}'::jsonb,field_provenance='{}'::jsonb,warnings='[]'::jsonb,content_purged_at=v_now
  FROM chosen WHERE ev.customer_state_event_id=chosen.customer_state_event_id;
  GET DIAGNOSTICS v_count=ROW_COUNT;

 ELSIF p_record_class='customer_state_event_conflict_detail' THEN
  WITH chosen AS (
   SELECT ec.customer_state_event_conflict_id FROM crm_runtime.customer_state_event_conflicts ec
   JOIN crm_runtime.customer_state_events ev ON ev.customer_state_event_id=ec.customer_state_event_id
   WHERE ev.business_id=p_business_id AND ec.disposition_status IN('RESOLVED','DISMISSED') AND ec.retention_until<=v_now
    AND ec.content_purged_at IS NULL
    AND NOT EXISTS(SELECT 1 FROM crm_control.retention_holds h WHERE h.retention_scope='BUSINESS' AND h.business_id=p_business_id
     AND h.record_class=p_record_class AND h.target_table='customer_state_event_conflicts'
     AND h.target_record_key=ec.customer_state_event_conflict_id::text AND h.hold_status IS DISTINCT FROM 'RELEASED')
   ORDER BY ec.retention_until,ec.customer_state_event_conflict_id LIMIT p_max_rows FOR UPDATE OF ec SKIP LOCKED
  )
  UPDATE crm_runtime.customer_state_event_conflicts ec SET conflicting_extraction_delta='{}'::jsonb,
   conflicting_field_provenance='{}'::jsonb,conflicting_warnings='[]'::jsonb,content_purged_at=v_now
  FROM chosen WHERE ec.customer_state_event_conflict_id=chosen.customer_state_event_conflict_id;

 ELSE
  RETURN pg_catalog.jsonb_build_object('outcome','separate_archive_or_erasure_required','purged_count',0);
 END IF;

 v_result:=pg_catalog.jsonb_build_object('outcome',CASE WHEN v_count=0 THEN 'no_eligible_rows' ELSE 'completed' END,
  'business_id',p_business_id,'record_class',p_record_class,'purged_count',v_count,'bounded_max_rows',p_max_rows);
 INSERT INTO crm_control.retention_purge_runs(business_id,target_record_class,max_rows,purged_count,outcome,actor_principal,
  idempotency_key,request_payload,result_payload,started_at,completed_at)
 VALUES(p_business_id,p_record_class,p_max_rows,v_count,CASE WHEN v_count=0 THEN 'no_eligible_rows' ELSE 'completed' END,
  session_user,p_idempotency_key,v_request,v_result,v_now,pg_catalog.clock_timestamp())
 RETURNING purge_run_id INTO v_run;
 RETURN v_result||pg_catalog.jsonb_build_object('purge_run_id',v_run);
END;
$function$;

REVOKE ALL ON TABLE crm_control.retention_record_class_catalog FROM PUBLIC,crm_runtime,crm_migrator;
REVOKE ALL ON TABLE crm_control.retention_record_class_targets FROM PUBLIC,crm_runtime,crm_migrator;
REVOKE ALL ON TABLE crm_control.retention_policies FROM PUBLIC,crm_runtime,crm_migrator;
REVOKE ALL ON TABLE crm_control.platform_retention_policies FROM PUBLIC,crm_runtime,crm_migrator;
REVOKE ALL ON TABLE crm_control.retention_governance_audit FROM PUBLIC,crm_runtime,crm_migrator;
REVOKE ALL ON TABLE crm_control.business_lifecycle_events FROM PUBLIC,crm_runtime,crm_migrator;
REVOKE ALL ON TABLE crm_control.retention_holds FROM PUBLIC,crm_runtime,crm_migrator;
REVOKE ALL ON TABLE crm_control.retention_purge_runs FROM PUBLIC,crm_runtime,crm_migrator;
REVOKE ALL ON FUNCTION crm_control.seed_platform_retention_policy(integer,text,text,jsonb,boolean,text,timestamptz) FROM PUBLIC,crm_runtime,crm_migrator;
REVOKE ALL ON FUNCTION crm_control.bootstrap_business(text,text,jsonb,text[],text,text) FROM PUBLIC,crm_runtime,crm_migrator;
REVOKE ALL ON FUNCTION crm_control.place_retention_hold(text,text,text,text,text,text,text,text,text,text) FROM PUBLIC,crm_runtime,crm_migrator;
REVOKE ALL ON FUNCTION crm_control.release_retention_hold(uuid,text,text,text) FROM PUBLIC,crm_runtime,crm_migrator;
REVOKE ALL ON FUNCTION crm_control.purge_expired_business_content(text,text,integer,text) FROM PUBLIC,crm_runtime,crm_migrator;
REVOKE ALL ON FUNCTION crm_control.resolve_business_retention_policy(text,text,timestamptz) FROM PUBLIC,crm_runtime,crm_migrator;
REVOKE ALL ON FUNCTION crm_control.resolve_platform_retention_policy(text,timestamptz) FROM PUBLIC,crm_runtime,crm_migrator;
REVOKE ALL ON FUNCTION crm_control.assign_business_retention_policy() FROM PUBLIC,crm_runtime,crm_migrator;
REVOKE ALL ON FUNCTION crm_control.assign_platform_retention_policy() FROM PUBLIC,crm_runtime,crm_migrator;
REVOKE ALL ON FUNCTION crm_control.reject_retained_audit_mutation() FROM PUBLIC,crm_runtime,crm_migrator;
REVOKE ALL ON FUNCTION crm_control.validate_retention_policy_interval() FROM PUBLIC,crm_runtime,crm_migrator;

INSERT INTO crm_control.schema_migrations(migration_id,description,checksum_sha256)
VALUES('005_phase1_retention_policy_and_purge',
 'Add Business/Platform retention namespaces, lifecycle audit, bootstrap, holds and bounded content purge',
 'b1902336374b7d8d0b71a6fb1d1f1bca19dbba6c904097042b862396cdb935aa');

COMMIT;

-- No real Business_ID or policy values are seeded by this migration.
-- Customer State snapshots, identity history/audit, external Qdrant and future Config/Source classes require
-- separate archive/erasure or verified external delete procedures; no generic TTL is permitted.
-- M006 consumes provider_poll_failure_detail/provider_poll_operation_audit.
-- Legacy database/migrations/005_phase1_provider_update_poll_state.sql remains excluded and untouched.
