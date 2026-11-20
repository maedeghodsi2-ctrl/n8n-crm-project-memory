-- Phase 1 Package B: immutable Business Config revision ledger and trusted current pointer.
-- Migration 006 follows M005. Hosted PostgreSQL 17.11 CI / disposable synthetic DB first.
-- Real Sheet cutover, real Price_Currency_Unit evidence and workflow activation remain gated.
BEGIN;
SET LOCAL ROLE crm_owner;

DO $preflight$
BEGIN
 IF NOT EXISTS (
  SELECT 1 FROM crm_control.schema_migrations
  WHERE migration_id='005_phase1_retention_policy_and_purge'
   AND checksum_sha256='606720a46107644d3cb83bed92d8848993452e0a7ecc6c3e826b6b6ccf1e6d0a'
 ) THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='M006 Config requires the currently verified M005 migration checksum';
 END IF;
 IF to_regclass('crm_control.business_registry') IS NULL
 OR to_regclass('crm_control.retention_record_class_catalog') IS NULL
 OR to_regclass('crm_control.retention_policies') IS NULL
 OR to_regclass('crm_runtime.response_batches') IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='M006 Config requires the verified Business Registry, M005 retention and response-batch schema';
 END IF;
 IF EXISTS(SELECT 1 FROM crm_control.schema_migrations WHERE migration_id='006_phase1_business_config_revision_engine') THEN
  RAISE EXCEPTION USING ERRCODE='42P07',MESSAGE='M006 Config already exists; inspect migration ledger';
 END IF;
 IF NOT EXISTS(SELECT 1 FROM pg_roles WHERE rolname='crm_platform_admin')
 OR NOT EXISTS(SELECT 1 FROM pg_roles WHERE rolname='crm_config_approver')
 OR NOT EXISTS(SELECT 1 FROM pg_roles WHERE rolname='crm_config_activator')
 OR NOT EXISTS(SELECT 1 FROM pg_roles WHERE rolname='crm_source_verifier')
 OR NOT EXISTS(SELECT 1 FROM pg_roles WHERE rolname='crm_runtime')
 OR NOT EXISTS(SELECT 1 FROM pg_roles WHERE rolname='crm_retention_worker') THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='M006 requires pre-provisioned NOLOGIN Config and existing capability roles';
 END IF;
END;
$preflight$;

-- Extend M005's exact Business policy catalogue. Future Business registration is
-- automatically covered by M005's registry bootstrap trigger reading this catalogue.
INSERT INTO crm_control.retention_record_class_catalog(
 record_scope,record_class,retention_days,clock_start_rule,expiry_action,v1_enabled
) VALUES
 ('BUSINESS','business_config_revision_snapshot',365,
  'config_revision_superseded_rejected_or_cancelled','REDACT_CONTENT',true),
 ('BUSINESS','business_config_revision_audit',365,
  'config_revision_audit_occurred_at','REDACT_CONTENT',true),
 ('BUSINESS','business_config_activation_evidence',365,
  'config_revision_superseded_or_rejected','REDACT_CONTENT',true);

-- Existing Business Registry rows receive only these two additional exact policies.
INSERT INTO crm_control.retention_policies(
 business_id,record_class,retention_days,created_by,evidence_reference
)
SELECT br.business_id,cc.record_class,cc.retention_days,
 'migration:006_phase1_business_config_revision_engine',
 'schema_migrations:005_phase1_retention_policy_and_purge'
FROM crm_control.business_registry br
CROSS JOIN crm_control.retention_record_class_catalog cc
WHERE cc.record_scope='BUSINESS'
 AND cc.record_class IN ('business_config_revision_snapshot','business_config_revision_audit','business_config_activation_evidence')
 AND cc.v1_enabled
ON CONFLICT(business_id,record_class,policy_version) DO NOTHING;

-- Platform-owned catalogue. Empty in production until the platform publishes an
-- approved domain/schema; CI inserts synthetic examples only inside rollback tests.
CREATE TABLE crm_control.business_config_domain_catalog (
 domain_key text PRIMARY KEY CHECK(domain_key ~ '^[A-Z][A-Z0-9_]{0,31}$'),
 active boolean NOT NULL DEFAULT true,
 created_at timestamptz NOT NULL DEFAULT pg_catalog.clock_timestamp(),
 created_by text NOT NULL
);
CREATE TABLE crm_control.business_config_domain_schema_catalog (
 domain_key text NOT NULL,
 schema_version text NOT NULL CHECK(schema_version ~ '^[A-Za-z0-9][A-Za-z0-9._-]{0,31}$'),
 allowed_setting_keys text[] NOT NULL DEFAULT ARRAY[]::text[],
 active boolean NOT NULL DEFAULT true,
 created_at timestamptz NOT NULL DEFAULT pg_catalog.clock_timestamp(),
 created_by text NOT NULL,
 PRIMARY KEY(domain_key,schema_version),
 FOREIGN KEY(domain_key) REFERENCES crm_control.business_config_domain_catalog(domain_key)
  ON UPDATE RESTRICT ON DELETE RESTRICT,
 CHECK(cardinality(allowed_setting_keys)<=64),
 CHECK(array_position(allowed_setting_keys,NULL) IS NULL)
);
CREATE UNIQUE INDEX business_config_domain_one_active_schema_uq
 ON crm_control.business_config_domain_schema_catalog(domain_key) WHERE active;

-- A single revision stream per Business; sequence is internal ordering, not a
-- lexicographically sortable Config_Version. The current pointer starts empty.
CREATE TABLE crm_control.business_config_revisions (
 revision_id uuid PRIMARY KEY DEFAULT pg_catalog.gen_random_uuid(),
 business_id text NOT NULL REFERENCES crm_control.business_registry(business_id)
  ON UPDATE RESTRICT ON DELETE RESTRICT,
 revision_sequence bigint NOT NULL CHECK(revision_sequence>0),
 config_version text NOT NULL CHECK(config_version<>'' AND pg_catalog.length(config_version)<=128),
 revision_status text NOT NULL DEFAULT 'DRAFT'
  CHECK(revision_status IN ('DRAFT','VALIDATED','APPROVED','ACTIVE','SUPERSEDED','REJECTED','CANCELLED')),
 schema_version text NOT NULL CHECK(schema_version='business-config/v1'),
 config_snapshot jsonb NOT NULL CHECK(pg_catalog.jsonb_typeof(config_snapshot)='object'),
 snapshot_hash text NOT NULL CHECK(snapshot_hash ~ '^[0-9a-f]{64}$'),
 previous_revision_id uuid,
 rollback_source_revision_id uuid,
 source_system_key text,
 source_record_id text,
 legacy_source_updated_at timestamptz,
 change_reason text NOT NULL CHECK(pg_catalog.btrim(change_reason)<>'' AND pg_catalog.length(change_reason)<=500),
 created_by text NOT NULL,
 created_at timestamptz NOT NULL DEFAULT pg_catalog.clock_timestamp(),
 updated_at timestamptz NOT NULL DEFAULT pg_catalog.clock_timestamp(),
 validated_by text,
 validated_at timestamptz,
 approved_by text,
 approved_at timestamptz,
 approval_reference text,
 approved_snapshot_hash text CHECK(approved_snapshot_hash IS NULL OR approved_snapshot_hash ~ '^[0-9a-f]{64}$'),
 activated_by text,
 activated_at timestamptz,
 activation_evidence_id uuid,
 superseded_at timestamptz,
 effective_at timestamptz NOT NULL DEFAULT pg_catalog.clock_timestamp(),
 expires_at timestamptz,
 retention_policy_id uuid NOT NULL,
 retention_record_class text NOT NULL DEFAULT 'business_config_revision_snapshot'
  CHECK(retention_record_class='business_config_revision_snapshot'),
 retention_terminal_at timestamptz,
 retention_expires_at timestamptz,
 retention_redacted_at timestamptz,
 UNIQUE(business_id,revision_sequence),
 UNIQUE(business_id,config_version),
 UNIQUE(revision_id,business_id),
 FOREIGN KEY(retention_policy_id,business_id,retention_record_class)
  REFERENCES crm_control.retention_policies(policy_id,business_id,record_class)
  ON UPDATE RESTRICT ON DELETE RESTRICT,
 CHECK(expires_at IS NULL OR expires_at>effective_at),
 CHECK((revision_status IN ('VALIDATED','APPROVED','ACTIVE','SUPERSEDED') AND validated_at IS NOT NULL)
    OR revision_status IN ('DRAFT','CANCELLED','REJECTED')),
 CHECK((revision_status IN ('APPROVED','ACTIVE','SUPERSEDED') AND approved_at IS NOT NULL
        AND approved_by IS NOT NULL AND approved_snapshot_hash IS NOT NULL
        AND approval_reference IS NOT NULL)
    OR revision_status IN ('DRAFT','VALIDATED','CANCELLED','REJECTED')),
 CHECK((revision_status IN ('ACTIVE','SUPERSEDED') AND activated_at IS NOT NULL AND activated_by IS NOT NULL
        AND activation_evidence_id IS NOT NULL)
    OR revision_status NOT IN ('ACTIVE','SUPERSEDED')),
 CHECK((revision_status='SUPERSEDED')=(superseded_at IS NOT NULL)),
 CHECK((retention_terminal_at IS NULL)=(retention_expires_at IS NULL))
);
ALTER TABLE crm_control.business_config_revisions
 ADD CONSTRAINT business_config_previous_revision_scope_fk
  FOREIGN KEY(previous_revision_id,business_id)
  REFERENCES crm_control.business_config_revisions(revision_id,business_id)
  ON UPDATE RESTRICT ON DELETE RESTRICT,
 ADD CONSTRAINT business_config_rollback_source_scope_fk
  FOREIGN KEY(rollback_source_revision_id,business_id)
  REFERENCES crm_control.business_config_revisions(revision_id,business_id)
  ON UPDATE RESTRICT ON DELETE RESTRICT;
CREATE UNIQUE INDEX business_config_one_active_revision_uq
 ON crm_control.business_config_revisions(business_id) WHERE revision_status='ACTIVE';

CREATE TABLE crm_control.business_config_stream (
 business_id text PRIMARY KEY REFERENCES crm_control.business_registry(business_id)
  ON UPDATE RESTRICT ON DELETE RESTRICT,
 current_revision_id uuid,
 next_revision_sequence bigint NOT NULL DEFAULT 1 CHECK(next_revision_sequence>0),
 pointer_version bigint NOT NULL DEFAULT 0 CHECK(pointer_version>=0),
 updated_at timestamptz NOT NULL DEFAULT pg_catalog.clock_timestamp(),
 FOREIGN KEY(current_revision_id,business_id)
  REFERENCES crm_control.business_config_revisions(revision_id,business_id)
  ON UPDATE RESTRICT ON DELETE RESTRICT
);

CREATE TABLE crm_control.business_config_activation_evidence (
 evidence_id uuid PRIMARY KEY DEFAULT pg_catalog.gen_random_uuid(),
 business_id text NOT NULL,
 revision_id uuid NOT NULL,
 config_version text NOT NULL,
 snapshot_hash text NOT NULL CHECK(snapshot_hash ~ '^[0-9a-f]{64}$'),
 source_binding_id uuid NOT NULL,
 source_system_key text NOT NULL,
 source_schema_version text NOT NULL,
 source_field_key text NOT NULL,
 money_unit_profile_hash text NOT NULL CHECK(money_unit_profile_hash ~ '^[0-9a-f]{64}$'),
 unit_definition_id text NOT NULL,
 evidence_reference text NOT NULL,
 evidence_reference_sha256 text NOT NULL CHECK(evidence_reference_sha256 ~ '^[0-9a-f]{64}
  CHECK(evidence_status IN ('VERIFIED','STALE','EXPIRED','REVOKED','MISMATCH','REVIEW_REQUIRED')),
 verified_by text NOT NULL,
 verified_at timestamptz NOT NULL,
 valid_until timestamptz,
 revoked_at timestamptz,
 revoked_reason text,
 retention_policy_id uuid NOT NULL,
 retention_record_class text NOT NULL DEFAULT 'business_config_activation_evidence'
  CHECK(retention_record_class='business_config_activation_evidence'),
 retention_terminal_at timestamptz,
 retention_expires_at timestamptz,
 retention_redacted_at timestamptz,
 UNIQUE(business_id,revision_id),
 UNIQUE(evidence_id,business_id),
 FOREIGN KEY(revision_id,business_id)
  REFERENCES crm_control.business_config_revisions(revision_id,business_id)
  ON UPDATE RESTRICT ON DELETE RESTRICT,
 CHECK(pg_catalog.btrim(source_system_key)<>''),
 CHECK(pg_catalog.btrim(source_schema_version)<>''),
 CHECK(pg_catalog.btrim(source_field_key)<>''),
 CHECK(pg_catalog.btrim(unit_definition_id)<>''),
 CHECK(pg_catalog.btrim(evidence_reference)<>''),
 CHECK((evidence_status='REVOKED')=(revoked_at IS NOT NULL)),
 CHECK((retention_terminal_at IS NULL)=(retention_expires_at IS NULL)),
 FOREIGN KEY(retention_policy_id,business_id,retention_record_class)
  REFERENCES crm_control.retention_policies(policy_id,business_id,record_class)
  ON UPDATE RESTRICT ON DELETE RESTRICT
);
ALTER TABLE crm_control.business_config_revisions
 ADD CONSTRAINT business_config_activation_evidence_scope_fk
 FOREIGN KEY(activation_evidence_id,business_id)
 REFERENCES crm_control.business_config_activation_evidence(evidence_id,business_id)
 ON UPDATE RESTRICT ON DELETE RESTRICT;

CREATE TABLE crm_control.business_config_revision_audit (
 event_id uuid PRIMARY KEY DEFAULT pg_catalog.gen_random_uuid(),
 business_id text NOT NULL,
 revision_id uuid,
 event_type text NOT NULL,
 idempotency_key text NOT NULL CHECK(pg_catalog.btrim(idempotency_key)<>'' AND pg_catalog.length(idempotency_key)<=200),
 request_fingerprint text NOT NULL CHECK(request_fingerprint ~ '^[0-9a-f]{64}$'),
 actor_principal text NOT NULL,
 reason text NOT NULL CHECK(pg_catalog.btrim(reason)<>'' AND pg_catalog.length(reason)<=500),
 event_metadata jsonb NOT NULL DEFAULT '{}'::jsonb CHECK(pg_catalog.jsonb_typeof(event_metadata)='object'),
 occurred_at timestamptz NOT NULL DEFAULT pg_catalog.clock_timestamp(),
 retention_policy_id uuid NOT NULL,
 retention_record_class text NOT NULL DEFAULT 'business_config_revision_audit'
  CHECK(retention_record_class='business_config_revision_audit'),
 retention_expires_at timestamptz,
 retention_redacted_at timestamptz,
 FOREIGN KEY(revision_id,business_id)
  REFERENCES crm_control.business_config_revisions(revision_id,business_id)
  ON UPDATE RESTRICT ON DELETE RESTRICT,
 FOREIGN KEY(retention_policy_id,business_id,retention_record_class)
  REFERENCES crm_control.retention_policies(policy_id,business_id,record_class)
  ON UPDATE RESTRICT ON DELETE RESTRICT,
 UNIQUE(business_id,idempotency_key,event_type)
);
CREATE INDEX business_config_audit_revision_idx
 ON crm_control.business_config_revision_audit(business_id,revision_id,occurred_at);

ALTER TABLE crm_runtime.response_batches
 ADD COLUMN config_revision_id uuid;
ALTER TABLE crm_runtime.response_batches
 ADD CONSTRAINT response_batches_config_revision_scope_fk
 FOREIGN KEY(config_revision_id,business_id)
 REFERENCES crm_control.business_config_revisions(revision_id,business_id)
 ON UPDATE RESTRICT ON DELETE RESTRICT;

CREATE FUNCTION crm_control.business_config_snapshot_hash(p_snapshot jsonb)
RETURNS text
LANGUAGE sql IMMUTABLE STRICT PARALLEL SAFE
SET search_path=pg_catalog
AS $function$
 SELECT pg_catalog.encode(pg_catalog.sha256(pg_catalog.convert_to(p_snapshot::text,'UTF8')),'hex');
$function$;

CREATE FUNCTION crm_control.business_config_text_hash(p_value text)
RETURNS text
LANGUAGE sql IMMUTABLE STRICT PARALLEL SAFE
SET search_path=pg_catalog
AS $function$
 SELECT pg_catalog.encode(pg_catalog.sha256(pg_catalog.convert_to(p_value,'UTF8')),'hex');
$function$;

-- Strict V1 validator. Unsupported optional policy/mapping/relation fields remain
-- closed until their respective deterministic contracts and catalogues exist.
CREATE FUNCTION crm_control.validate_business_config_snapshot(p_snapshot jsonb)
RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE
 v_key text;
 v_domain text;
 v_alias text;
 v_entry jsonb;
 v_settings jsonb;
 v_unit jsonb;
 v_allowed text[];
 v_schema text;
 v_count integer;
 v_distinct integer;
BEGIN
 IF p_snapshot IS NULL OR pg_catalog.jsonb_typeof(p_snapshot)<>'object' THEN
  RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','snapshot_not_object');
 END IF;
 IF pg_catalog.pg_column_size(p_snapshot)>65536 THEN
  RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','snapshot_too_large');
 END IF;
 FOR v_key IN SELECT pg_catalog.jsonb_object_keys(p_snapshot) LOOP
  IF v_key<>ALL(ARRAY[
   'schema_version','response_style_json','enabled_domains_json','domain_configs_json',
   'data_sources_json','business_policies_json','field_mappings_json','relation_rules_json',
   'price_currency_unit'
  ]::text[]) THEN
   RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','unknown_snapshot_key','field',v_key);
  END IF;
 END LOOP;
 IF p_snapshot->>'schema_version' IS DISTINCT FROM 'business-config/v1' THEN
  RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','unsupported_schema_version');
 END IF;

 IF p_snapshot ? 'response_style_json' AND pg_catalog.jsonb_typeof(p_snapshot->'response_style_json')<>'null' THEN
  v_entry:=p_snapshot->'response_style_json';
  IF pg_catalog.jsonb_typeof(v_entry)<>'object' OR v_entry->>'schema_version' IS DISTINCT FROM '1.0' THEN
   RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','response_style_schema_invalid');
  END IF;
  FOR v_key IN SELECT pg_catalog.jsonb_object_keys(v_entry) LOOP
   IF v_key<>ALL(ARRAY['schema_version','greeting_enabled','emoji_enabled','offer_help']::text[]) THEN
    RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','response_style_unknown_key','field',v_key);
   END IF;
   IF v_key<>'schema_version' AND pg_catalog.jsonb_typeof(v_entry->v_key)<>'boolean' THEN
    RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','response_style_value_not_boolean','field',v_key);
   END IF;
  END LOOP;
 END IF;

 IF p_snapshot ? 'enabled_domains_json' AND pg_catalog.jsonb_typeof(p_snapshot->'enabled_domains_json')<>'null' THEN
  v_entry:=p_snapshot->'enabled_domains_json';
  IF pg_catalog.jsonb_typeof(v_entry)<>'object' OR NOT (v_entry ?& ARRAY['schema_version','enabled_domains'])
   OR v_entry->>'schema_version' IS DISTINCT FROM '1.0'
   OR pg_catalog.jsonb_typeof(v_entry->'enabled_domains') IS DISTINCT FROM 'array' THEN
   RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','enabled_domains_schema_invalid');
  END IF;
  IF pg_catalog.jsonb_object_length(v_entry)<>2 THEN
   RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','enabled_domains_unknown_key');
  END IF;
  SELECT pg_catalog.count(*),pg_catalog.count(DISTINCT value)
   INTO v_count,v_distinct FROM pg_catalog.jsonb_array_elements_text(v_entry->'enabled_domains') AS d(value);
  IF v_count>16 OR v_count<>v_distinct THEN
   RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','enabled_domains_duplicate_or_too_many');
  END IF;
  FOR v_domain IN SELECT value FROM pg_catalog.jsonb_array_elements_text(v_entry->'enabled_domains') AS d(value) LOOP
   IF v_domain !~ '^[A-Z][A-Z0-9_]{0,31}$'
    OR NOT EXISTS(SELECT 1 FROM crm_control.business_config_domain_catalog WHERE domain_key=v_domain AND active) THEN
    RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','domain_not_in_platform_catalog','domain',v_domain);
   END IF;
  END LOOP;
 END IF;

 IF p_snapshot ? 'domain_configs_json' AND pg_catalog.jsonb_typeof(p_snapshot->'domain_configs_json')<>'null' THEN
  v_entry:=p_snapshot->'domain_configs_json';
  IF pg_catalog.jsonb_typeof(v_entry)<>'object' OR NOT (v_entry ?& ARRAY['schema_version','domains'])
   OR v_entry->>'schema_version' IS DISTINCT FROM '1.0'
   OR pg_catalog.jsonb_typeof(v_entry->'domains') IS DISTINCT FROM 'object'
   OR pg_catalog.jsonb_object_length(v_entry)<>2 THEN
   RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','domain_configs_schema_invalid');
  END IF;
  IF pg_catalog.jsonb_object_length(v_entry->'domains')>16 THEN
   RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','domain_configs_too_many');
  END IF;
  FOR v_domain,v_entry IN SELECT key,value FROM pg_catalog.jsonb_each(v_entry->'domains') LOOP
   IF pg_catalog.jsonb_typeof(v_entry)<>'object'
    OR pg_catalog.jsonb_object_length(v_entry)<>2
    OR pg_catalog.jsonb_typeof(v_entry->'settings')<>'object' THEN
    RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','domain_settings_shape_invalid','domain',v_domain);
   END IF;
   v_schema:=v_entry->>'config_schema_version';
   SELECT allowed_setting_keys INTO v_allowed
   FROM crm_control.business_config_domain_schema_catalog
   WHERE domain_key=v_domain AND schema_version=v_schema AND active;
   IF NOT FOUND OR NOT EXISTS(SELECT 1 FROM crm_control.business_config_domain_catalog
     WHERE domain_key=v_domain AND active) THEN
    RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','domain_schema_not_registered','domain',v_domain);
   END IF;
   v_settings:=v_entry->'settings';
   FOR v_key IN SELECT pg_catalog.jsonb_object_keys(v_settings) LOOP
    IF NOT (v_key=ANY(v_allowed)) THEN
     RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','domain_setting_not_allowed','domain',v_domain,'field',v_key);
    END IF;
    IF pg_catalog.jsonb_typeof(v_settings->v_key) IN ('object','array') THEN
     RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','domain_setting_nested_value_not_allowed','domain',v_domain,'field',v_key);
    END IF;
   END LOOP;
  END LOOP;
 END IF;

 IF p_snapshot ? 'data_sources_json' AND pg_catalog.jsonb_typeof(p_snapshot->'data_sources_json')<>'null' THEN
  v_entry:=p_snapshot->'data_sources_json';
  IF pg_catalog.jsonb_typeof(v_entry)<>'object' OR NOT (v_entry ?& ARRAY['schema_version','aliases'])
   OR v_entry->>'schema_version' IS DISTINCT FROM '1.0'
   OR pg_catalog.jsonb_typeof(v_entry->'aliases') IS DISTINCT FROM 'object'
   OR pg_catalog.jsonb_object_length(v_entry)<>2
   OR pg_catalog.jsonb_object_length(v_entry->'aliases')>16 THEN
   RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','data_sources_schema_invalid');
  END IF;
  FOR v_alias,v_entry IN SELECT key,value FROM pg_catalog.jsonb_each(v_entry->'aliases') LOOP
   IF v_alias !~ '^[a-z][a-z0-9_]{0,31}$'
    OR pg_catalog.jsonb_typeof(v_entry)<>'object'
    OR pg_catalog.jsonb_object_length(v_entry)<>2
    OR NOT (v_entry ?& ARRAY['source_type','source_name'])
    OR pg_catalog.jsonb_typeof(v_entry->'source_type') IS DISTINCT FROM 'string'
    OR pg_catalog.jsonb_typeof(v_entry->'source_name') IS DISTINCT FROM 'string'
    OR (v_entry->>'source_type') !~ '^[a-z][a-z0-9_]{0,31}
    OR pg_catalog.length(v_entry->>'source_name')>128
    OR (v_entry->>'source_name') ~ '://|[?&]' THEN
    RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','data_source_alias_invalid','alias',v_alias);
   END IF;
  END LOOP;
 END IF;

 FOREACH v_key IN ARRAY ARRAY['business_policies_json','field_mappings_json','relation_rules_json'] LOOP
  IF p_snapshot ? v_key AND pg_catalog.jsonb_typeof(p_snapshot->v_key)<>'null' THEN
   RETURN pg_catalog.jsonb_build_object('outcome','unsupported_feature','feature',v_key);
  END IF;
 END LOOP;

 IF p_snapshot ? 'price_currency_unit' AND pg_catalog.jsonb_typeof(p_snapshot->'price_currency_unit')<>'null' THEN
  IF pg_catalog.jsonb_typeof(p_snapshot->'price_currency_unit')<>'string'
   OR pg_catalog.length(p_snapshot->>'price_currency_unit')>4096
   OR pg_catalog.btrim(p_snapshot->>'price_currency_unit')='' THEN
   RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','money_unit_serialization_invalid');
  END IF;
  BEGIN
   v_unit:=(p_snapshot->>'price_currency_unit')::jsonb;
  EXCEPTION WHEN others THEN
   RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','money_unit_json_invalid');
  END;
  IF pg_catalog.jsonb_typeof(v_unit)<>'object'
   OR NOT (v_unit ?& ARRAY['schema','profile_version','currency_code','unit_definition_id',
       'source_denomination','base_unit','factor_to_base','amount_precision'])
   OR v_unit->>'schema' IS DISTINCT FROM 'money-unit/v1'
   OR pg_catalog.jsonb_typeof(v_unit->'profile_version')<>'number'
   OR (v_unit->>'profile_version') !~ '^[1-9][0-9]*$'
   OR pg_catalog.jsonb_typeof(v_unit->'currency_code')<>'string'
   OR (v_unit->>'currency_code') !~ '^[A-Z]{3}$'
   OR pg_catalog.jsonb_typeof(v_unit->'unit_definition_id')<>'string'
   OR pg_catalog.btrim(v_unit->>'unit_definition_id')=''
   OR pg_catalog.length(v_unit->>'unit_definition_id')>96
   OR pg_catalog.jsonb_typeof(v_unit->'source_denomination') IS DISTINCT FROM 'string'
   OR pg_catalog.btrim(v_unit->>'source_denomination')=''
   OR pg_catalog.length(v_unit->>'source_denomination')>96
   OR pg_catalog.jsonb_typeof(v_unit->'base_unit') IS DISTINCT FROM 'string'
   OR pg_catalog.btrim(v_unit->>'base_unit')=''
   OR pg_catalog.length(v_unit->>'base_unit')>96
   OR pg_catalog.jsonb_typeof(v_unit->'factor_to_base') IS DISTINCT FROM 'string'
   OR (v_unit->>'factor_to_base') !~ '^[0-9]+([.][0-9]+)?
   OR (v_unit->>'amount_precision') !~ '^(0|[1-9]|1[0-2])$'
   OR pg_catalog.jsonb_object_length(v_unit)<>8 THEN
   RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','money_unit_profile_schema_invalid');
  END IF;
 END IF;

 RETURN pg_catalog.jsonb_build_object('outcome','valid','schema_version','business-config/v1');
END;
$function$;

CREATE FUNCTION crm_control.protect_business_config_revision()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_policy uuid; v_days integer; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 IF TG_OP='DELETE' THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision history is redacted, never deleted';
 END IF;
 IF TG_OP='INSERT' THEN
  IF NEW.revision_status<>'DRAFT' THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='new Config revisions must start as DRAFT';
  END IF;
  SELECT policy_id,retention_days INTO v_policy,v_days FROM crm_control.retention_policies
  WHERE business_id=NEW.business_id AND record_class='business_config_revision_snapshot' AND policy_status='active';
  IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='active Config snapshot retention policy is missing'; END IF;
  NEW.revision_id:=pg_catalog.gen_random_uuid();
  NEW.created_by:=session_user::text;
  NEW.created_at:=v_now;
  NEW.updated_at:=v_now;
  NEW.snapshot_hash:=crm_control.business_config_snapshot_hash(NEW.config_snapshot);
  NEW.retention_policy_id:=v_policy;
  NEW.retention_record_class:='business_config_revision_snapshot';
  NEW.retention_terminal_at:=NULL;
  NEW.retention_expires_at:=NULL;
  NEW.retention_redacted_at:=NULL;
  NEW.validated_by:=NULL; NEW.validated_at:=NULL;
  NEW.approved_by:=NULL; NEW.approved_at:=NULL; NEW.approval_reference:=NULL;
  NEW.approved_snapshot_hash:=NULL;
  NEW.activated_by:=NULL; NEW.activated_at:=NULL; NEW.activation_evidence_id:=NULL;
  NEW.superseded_at:=NULL;
  RETURN NEW;
 END IF;

 -- Only crm_retention_worker may perform the exact bounded snapshot redaction.
 IF pg_catalog.pg_has_role(session_user,'crm_retention_worker','MEMBER')
  AND OLD.retention_redacted_at IS NULL AND NEW.retention_redacted_at IS NOT NULL
  AND NEW.config_snapshot='{}'::jsonb
  AND (pg_catalog.to_jsonb(NEW)-ARRAY['config_snapshot','retention_redacted_at']::text[])
      =(pg_catalog.to_jsonb(OLD)-ARRAY['config_snapshot','retention_redacted_at']::text[]) THEN
  NEW.retention_redacted_at:=v_now;
  RETURN NEW;
 END IF;
 IF OLD.retention_redacted_at IS NOT NULL THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='redacted Config snapshot cannot be changed or restored';
 END IF;
 IF NEW.revision_id IS DISTINCT FROM OLD.revision_id
  OR NEW.business_id IS DISTINCT FROM OLD.business_id
  OR NEW.revision_sequence IS DISTINCT FROM OLD.revision_sequence
  OR NEW.config_version IS DISTINCT FROM OLD.config_version
  OR NEW.schema_version IS DISTINCT FROM OLD.schema_version
  OR NEW.previous_revision_id IS DISTINCT FROM OLD.previous_revision_id
  OR NEW.rollback_source_revision_id IS DISTINCT FROM OLD.rollback_source_revision_id
  OR NEW.source_system_key IS DISTINCT FROM OLD.source_system_key
  OR NEW.source_record_id IS DISTINCT FROM OLD.source_record_id
  OR NEW.legacy_source_updated_at IS DISTINCT FROM OLD.legacy_source_updated_at
  OR NEW.retention_policy_id IS DISTINCT FROM OLD.retention_policy_id
  OR NEW.retention_record_class IS DISTINCT FROM OLD.retention_record_class
  OR NEW.retention_terminal_at IS DISTINCT FROM OLD.retention_terminal_at
  OR NEW.retention_expires_at IS DISTINCT FROM OLD.retention_expires_at
  OR NEW.retention_redacted_at IS DISTINCT FROM OLD.retention_redacted_at THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision identity, provenance and retention assignment are immutable';
 END IF;

 IF OLD.revision_status='DRAFT' AND NEW.revision_status='DRAFT' THEN
  IF (pg_catalog.to_jsonb(NEW)-ARRAY['config_snapshot','snapshot_hash','change_reason','effective_at','expires_at','updated_at']::text[])
    IS DISTINCT FROM
     (pg_catalog.to_jsonb(OLD)-ARRAY['config_snapshot','snapshot_hash','change_reason','effective_at','expires_at','updated_at']::text[]) THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='only DRAFT snapshot, reason and validity window may be edited';
  END IF;
  NEW.snapshot_hash:=crm_control.business_config_snapshot_hash(NEW.config_snapshot);
  NEW.updated_at:=v_now;
  RETURN NEW;
 END IF;

 IF NEW.revision_status IS DISTINCT FROM OLD.revision_status THEN
  IF NOT (
   (OLD.revision_status='DRAFT' AND NEW.revision_status IN ('VALIDATED','CANCELLED'))
   OR (OLD.revision_status='VALIDATED' AND NEW.revision_status IN ('APPROVED','REJECTED'))
   OR (OLD.revision_status='APPROVED' AND NEW.revision_status='ACTIVE')
   OR (OLD.revision_status='ACTIVE' AND NEW.revision_status='SUPERSEDED')
  ) THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='invalid Config revision state transition';
  END IF;
  IF NEW.config_snapshot IS DISTINCT FROM OLD.config_snapshot OR NEW.snapshot_hash IS DISTINCT FROM OLD.snapshot_hash THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='validated Config snapshot is immutable';
  END IF;
  NEW.updated_at:=v_now;
  CASE NEW.revision_status
   WHEN 'VALIDATED' THEN
    PERFORM crm_control.assert_platform_capability('crm_platform_admin');
    NEW.validated_by:=session_user::text; NEW.validated_at:=v_now;
   WHEN 'CANCELLED' THEN
    PERFORM crm_control.assert_platform_capability('crm_platform_admin');
   WHEN 'REJECTED' THEN
    PERFORM crm_control.assert_platform_capability('crm_config_approver');
   WHEN 'APPROVED' THEN
    PERFORM crm_control.assert_platform_capability('crm_config_approver');
    IF NEW.approval_reference IS NULL OR pg_catalog.btrim(NEW.approval_reference)='' THEN
     RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='approval evidence reference is required';
    END IF;
    NEW.approved_by:=session_user::text; NEW.approved_at:=v_now;
    NEW.approved_snapshot_hash:=OLD.snapshot_hash;
   WHEN 'ACTIVE' THEN
    PERFORM crm_control.assert_platform_capability('crm_config_activator');
    NEW.activated_by:=session_user::text; NEW.activated_at:=v_now;
    IF NEW.activation_evidence_id IS NULL THEN
     RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='verified C1/D activation evidence is required';
    END IF;
   WHEN 'SUPERSEDED' THEN
    PERFORM crm_control.assert_platform_capability('crm_config_activator');
    NEW.superseded_at:=v_now;
  END CASE;
  IF NEW.revision_status IN ('SUPERSEDED','REJECTED','CANCELLED') THEN
   SELECT retention_days INTO v_days FROM crm_control.retention_policies WHERE policy_id=OLD.retention_policy_id;
   NEW.retention_terminal_at:=v_now;
   NEW.retention_expires_at:=v_now+pg_catalog.make_interval(days=>v_days);
  END IF;
  RETURN NEW;
 END IF;
 RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision permits only DRAFT edits or a legal lifecycle transition';
END;
$function$;

CREATE TRIGGER business_config_revision_protect
BEFORE INSERT OR UPDATE OR DELETE ON crm_control.business_config_revisions
FOR EACH ROW EXECUTE FUNCTION crm_control.protect_business_config_revision();

CREATE FUNCTION crm_control.protect_business_config_revision_audit()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_policy uuid; v_days integer; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 IF TG_OP='DELETE' THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config audit rows are redacted, never deleted'; END IF;
 IF TG_OP='UPDATE' THEN
  IF pg_catalog.pg_has_role(session_user,'crm_retention_worker','MEMBER')
   AND OLD.retention_redacted_at IS NULL AND NEW.retention_redacted_at IS NOT NULL
   AND NEW.event_metadata='{}'::jsonb
   AND (pg_catalog.to_jsonb(NEW)-ARRAY['event_metadata','retention_redacted_at']::text[])
     =(pg_catalog.to_jsonb(OLD)-ARRAY['event_metadata','retention_redacted_at']::text[]) THEN
   NEW.retention_redacted_at:=v_now;
   RETURN NEW;
  END IF;
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config audit events are immutable except for bounded retention redaction';
 END IF;
 SELECT policy_id,retention_days INTO v_policy,v_days FROM crm_control.retention_policies
 WHERE business_id=NEW.business_id AND record_class='business_config_revision_audit' AND policy_status='active';
 IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='active Config audit retention policy is missing'; END IF;
 NEW.actor_principal:=session_user::text;
 NEW.occurred_at:=v_now;
 NEW.retention_policy_id:=v_policy;
 NEW.retention_record_class:='business_config_revision_audit';
 NEW.retention_expires_at:=v_now+pg_catalog.make_interval(days=>v_days);
 NEW.retention_redacted_at:=NULL;
 RETURN NEW;
END;
$function$;
CREATE TRIGGER business_config_revision_audit_protect
BEFORE INSERT OR UPDATE OR DELETE ON crm_control.business_config_revision_audit
FOR EACH ROW EXECUTE FUNCTION crm_control.protect_business_config_revision_audit();

CREATE FUNCTION crm_control.protect_business_config_stream()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_status text; v_business text;
BEGIN
 IF TG_OP='DELETE' THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config stream identity cannot be deleted'; END IF;
 IF TG_OP='INSERT' THEN
  PERFORM crm_control.assert_platform_capability('crm_platform_admin');
  IF NEW.current_revision_id IS NOT NULL OR NEW.next_revision_sequence<>1 OR NEW.pointer_version<>0 THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='new Config stream must have an empty pointer and initial sequence';
  END IF;
  NEW.updated_at:=pg_catalog.clock_timestamp();
  RETURN NEW;
 END IF;
 IF NEW.business_id IS DISTINCT FROM OLD.business_id THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config stream Business_ID is immutable';
 END IF;
 IF NEW.next_revision_sequence<>OLD.next_revision_sequence THEN
  PERFORM crm_control.assert_platform_capability('crm_platform_admin');
  IF NEW.next_revision_sequence<>OLD.next_revision_sequence+1
   OR NEW.current_revision_id IS DISTINCT FROM OLD.current_revision_id
   OR NEW.pointer_version<>OLD.pointer_version THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision sequence may advance by exactly one without changing pointer';
  END IF;
 ELSIF NEW.current_revision_id IS DISTINCT FROM OLD.current_revision_id THEN
  PERFORM crm_control.assert_platform_capability('crm_config_activator');
  IF NEW.pointer_version<>OLD.pointer_version+1
   OR NEW.next_revision_sequence<>OLD.next_revision_sequence THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config pointer requires exact CAS version increment';
  END IF;
  IF NEW.current_revision_id IS NOT NULL THEN
   SELECT revision_status,business_id INTO v_status,v_business
   FROM crm_control.business_config_revisions WHERE revision_id=NEW.current_revision_id;
   IF NOT FOUND OR v_status<>'ACTIVE' OR v_business<>NEW.business_id THEN
    RAISE EXCEPTION USING ERRCODE='23514',MESSAGE='current Config pointer must reference an ACTIVE same-Business revision';
   END IF;
  END IF;
 ELSE
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config stream update has no permitted state change';
 END IF;
 NEW.updated_at:=pg_catalog.clock_timestamp();
 RETURN NEW;
END;
$function$;
CREATE TRIGGER business_config_stream_protect
BEFORE INSERT OR UPDATE OR DELETE ON crm_control.business_config_stream
FOR EACH ROW EXECUTE FUNCTION crm_control.protect_business_config_stream();



CREATE FUNCTION crm_control.find_business_config_request(
 p_business_id text,p_idempotency_key text,p_request_fingerprint text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_event crm_control.business_config_revision_audit%ROWTYPE;
BEGIN
 -- Serialize equal Business/idempotency-key requests before checking the audit ledger.
 PERFORM pg_catalog.pg_advisory_xact_lock(
  pg_catalog.hashtext(p_business_id),pg_catalog.hashtext(p_idempotency_key)
 );
 SELECT * INTO v_event FROM crm_control.business_config_revision_audit
 WHERE business_id=p_business_id AND idempotency_key=p_idempotency_key
 ORDER BY occurred_at,event_id LIMIT 1;
 IF NOT FOUND THEN RETURN NULL; END IF;
 IF v_event.request_fingerprint<>p_request_fingerprint THEN
  RETURN pg_catalog.jsonb_build_object('outcome','idempotency_conflict');
 END IF;
 RETURN v_event.event_metadata;
END;
$function$;

CREATE FUNCTION crm_control.record_business_config_audit(
 p_business_id text,p_revision_id uuid,p_event_type text,p_idempotency_key text,
 p_request_fingerprint text,p_reason text,p_metadata jsonb
)
RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_id uuid;
BEGIN
 INSERT INTO crm_control.business_config_revision_audit(
  business_id,revision_id,event_type,idempotency_key,request_fingerprint,
  actor_principal,reason,event_metadata
 ) VALUES(
  p_business_id,p_revision_id,p_event_type,p_idempotency_key,p_request_fingerprint,
  session_user::text,p_reason,coalesce(p_metadata,'{}'::jsonb)
 ) RETURNING event_id INTO v_id;
 RETURN v_id;
END;
$function$;

CREATE FUNCTION crm_control.create_business_config_draft(
 p_business_id text,p_expected_current_revision_id uuid,p_snapshot jsonb,
 p_change_reason text,p_idempotency_key text,p_effective_at timestamptz,p_expires_at timestamptz
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE
 v_business_status text; v_stream crm_control.business_config_stream%ROWTYPE;
 v_revision uuid; v_sequence bigint; v_version text; v_fp text; v_existing jsonb;
 v_hash text; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_platform_admin');
 IF pg_catalog.btrim(coalesce(p_business_id,''))='' OR p_snapshot IS NULL
  OR pg_catalog.jsonb_typeof(p_snapshot)<>'object'
  OR pg_catalog.btrim(coalesce(p_change_reason,''))='' OR pg_catalog.length(p_change_reason)>500
  OR pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR (p_expires_at IS NOT NULL AND p_effective_at IS NOT NULL AND p_expires_at<=p_effective_at) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='Config draft inputs are missing or outside their bounded contract';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','create_draft','business_id',p_business_id,'expected_current_revision_id',p_expected_current_revision_id,
  'snapshot',p_snapshot,'change_reason',p_change_reason,'effective_at',p_effective_at,'expires_at',p_expires_at
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;

 SELECT business_status INTO v_business_status FROM crm_control.business_registry
 WHERE business_id=p_business_id FOR SHARE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','business_not_found'); END IF;
 IF v_business_status IN ('OFFBOARDING','TERMINATED') THEN
  RETURN pg_catalog.jsonb_build_object('outcome','business_not_eligible');
 END IF;
 INSERT INTO crm_control.business_config_stream(business_id)
 VALUES(p_business_id) ON CONFLICT(business_id) DO NOTHING;
 SELECT * INTO v_stream FROM crm_control.business_config_stream
 WHERE business_id=p_business_id FOR UPDATE;
 IF v_stream.current_revision_id IS DISTINCT FROM p_expected_current_revision_id THEN
  PERFORM crm_control.record_business_config_audit(
   p_business_id,NULL,'CONFIG_DRAFT_CREATE_BLOCKED',p_idempotency_key,v_fp,p_change_reason,
   pg_catalog.jsonb_build_object('outcome','version_conflict',
    'current_revision_id',v_stream.current_revision_id,'pointer_version',v_stream.pointer_version)
  );
  RETURN pg_catalog.jsonb_build_object('outcome','version_conflict',
   'current_revision_id',v_stream.current_revision_id,'pointer_version',v_stream.pointer_version);
 END IF;
 v_sequence:=v_stream.next_revision_sequence;
 v_version:='r'||v_sequence::text;
 UPDATE crm_control.business_config_stream
 SET next_revision_sequence=next_revision_sequence+1
 WHERE business_id=p_business_id;
 INSERT INTO crm_control.business_config_revisions(
  business_id,revision_sequence,config_version,revision_status,schema_version,
  config_snapshot,snapshot_hash,previous_revision_id,change_reason,effective_at,expires_at,
  retention_policy_id
 ) VALUES(
  p_business_id,v_sequence,v_version,'DRAFT','business-config/v1',
  p_snapshot,'0',v_stream.current_revision_id,p_change_reason,coalesce(p_effective_at,v_now),p_expires_at,
  (SELECT policy_id FROM crm_control.retention_policies
   WHERE business_id=p_business_id AND record_class='business_config_revision_snapshot' AND policy_status='active')
 ) RETURNING revision_id,snapshot_hash INTO v_revision,v_hash;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,v_revision,'CONFIG_DRAFT_CREATED',p_idempotency_key,v_fp,p_change_reason,
  pg_catalog.jsonb_build_object('outcome','draft_created','revision_id',v_revision,
   'config_version',v_version,'revision_sequence',v_sequence,'snapshot_hash',v_hash)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','draft_created','revision_id',v_revision,
  'config_version',v_version,'revision_sequence',v_sequence,'snapshot_hash',v_hash);
END;
$function$;

CREATE FUNCTION crm_control.update_business_config_draft(
 p_business_id text,p_revision_id uuid,p_snapshot jsonb,p_change_reason text,
 p_idempotency_key text,p_effective_at timestamptz,p_expires_at timestamptz
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_revision crm_control.business_config_revisions%ROWTYPE;
 v_fp text; v_existing jsonb; v_hash text;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_platform_admin');
 IF p_snapshot IS NULL OR pg_catalog.jsonb_typeof(p_snapshot)<>'object'
  OR pg_catalog.btrim(coalesce(p_change_reason,''))='' OR pg_catalog.length(p_change_reason)>500
  OR pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR (p_expires_at IS NOT NULL AND p_effective_at IS NOT NULL AND p_expires_at<=p_effective_at) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='Config draft update inputs are invalid';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','update_draft','business_id',p_business_id,'revision_id',p_revision_id,
  'snapshot',p_snapshot,'change_reason',p_change_reason,'effective_at',p_effective_at,'expires_at',p_expires_at
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','revision_not_found'); END IF;
 IF v_revision.revision_status<>'DRAFT' OR v_revision.retention_redacted_at IS NOT NULL THEN
  RETURN pg_catalog.jsonb_build_object('outcome','draft_not_editable','revision_status',v_revision.revision_status);
 END IF;
 UPDATE crm_control.business_config_revisions
 SET config_snapshot=p_snapshot,change_reason=p_change_reason,
  effective_at=coalesce(p_effective_at,effective_at),expires_at=p_expires_at
 WHERE revision_id=p_revision_id AND business_id=p_business_id
 RETURNING snapshot_hash INTO v_hash;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_DRAFT_UPDATED',p_idempotency_key,v_fp,p_change_reason,
  pg_catalog.jsonb_build_object('outcome','draft_updated','revision_id',p_revision_id,'snapshot_hash',v_hash)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','draft_updated','revision_id',p_revision_id,'snapshot_hash',v_hash);
END;
$function$;

CREATE FUNCTION crm_control.validate_business_config_draft(
 p_business_id text,p_revision_id uuid,p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_revision crm_control.business_config_revisions%ROWTYPE;
 v_fp text; v_existing jsonb; v_result jsonb;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_platform_admin');
 IF pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR pg_catalog.btrim(coalesce(p_reason,''))='' OR pg_catalog.length(p_reason)>500 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='validation idempotency key and reason are required';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','validate_draft','business_id',p_business_id,'revision_id',p_revision_id
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','revision_not_found'); END IF;
 IF v_revision.revision_status<>'DRAFT' OR v_revision.retention_redacted_at IS NOT NULL THEN
  RETURN pg_catalog.jsonb_build_object('outcome','draft_not_validatable','revision_status',v_revision.revision_status);
 END IF;
 v_result:=crm_control.validate_business_config_snapshot(v_revision.config_snapshot);
 IF v_result->>'outcome'<>'valid' THEN
  PERFORM crm_control.record_business_config_audit(
   p_business_id,p_revision_id,'CONFIG_VALIDATION_FAILED',p_idempotency_key,v_fp,p_reason,
   pg_catalog.jsonb_build_object('outcome',v_result->>'outcome','error_code',v_result->>'error_code',
    'feature',v_result->>'feature','field',v_result->>'field','domain',v_result->>'domain')
  );
  RETURN v_result||pg_catalog.jsonb_build_object('revision_id',p_revision_id);
 END IF;
 UPDATE crm_control.business_config_revisions SET revision_status='VALIDATED'
 WHERE business_id=p_business_id AND revision_id=p_revision_id;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_VALIDATED',p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','validated','revision_id',p_revision_id,
   'snapshot_hash',v_revision.snapshot_hash,'schema_version',v_revision.schema_version)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','validated','revision_id',p_revision_id,
  'snapshot_hash',v_revision.snapshot_hash,'schema_version',v_revision.schema_version);
END;
$function$;

CREATE FUNCTION crm_control.approve_business_config_revision(
 p_business_id text,p_revision_id uuid,p_expected_snapshot_hash text,
 p_approval_reference text,p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_revision crm_control.business_config_revisions%ROWTYPE;
 v_fp text; v_existing jsonb;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_config_approver');
 IF pg_catalog.btrim(coalesce(p_expected_snapshot_hash,'')) !~ '^[0-9a-f]{64}$'
  OR pg_catalog.btrim(coalesce(p_approval_reference,''))='' OR pg_catalog.length(p_approval_reference)>500
  OR pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR pg_catalog.btrim(coalesce(p_reason,''))='' OR pg_catalog.length(p_reason)>500 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='Config approval inputs are invalid';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','approve','business_id',p_business_id,'revision_id',p_revision_id,
  'snapshot_hash',p_expected_snapshot_hash,'approval_reference',p_approval_reference
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','revision_not_found'); END IF;
 IF v_revision.revision_status<>'VALIDATED' THEN
  RETURN pg_catalog.jsonb_build_object('outcome','revision_not_approvable','revision_status',v_revision.revision_status);
 END IF;
 IF v_revision.snapshot_hash<>p_expected_snapshot_hash THEN
  RETURN pg_catalog.jsonb_build_object('outcome','snapshot_hash_conflict');
 END IF;
 IF v_revision.created_by=session_user::text THEN
  RETURN pg_catalog.jsonb_build_object('outcome','independent_approval_required');
 END IF;
 UPDATE crm_control.business_config_revisions
 SET revision_status='APPROVED',approval_reference=p_approval_reference
 WHERE business_id=p_business_id AND revision_id=p_revision_id;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_APPROVED',p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','approved','revision_id',p_revision_id,
   'snapshot_hash',p_expected_snapshot_hash,'approval_reference',p_approval_reference)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','approved','revision_id',p_revision_id,
  'snapshot_hash',p_expected_snapshot_hash);
END;
$function$;

CREATE FUNCTION crm_control.activate_business_config_revision(
 p_business_id text,p_revision_id uuid,p_expected_current_revision_id uuid,
 p_expected_snapshot_hash text,p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE
 v_business_status text; v_stream crm_control.business_config_stream%ROWTYPE;
 v_revision crm_control.business_config_revisions%ROWTYPE;
 v_previous crm_control.business_config_revisions%ROWTYPE;
 v_evidence crm_control.business_config_activation_evidence%ROWTYPE;
 v_unit_text text; v_validation jsonb; v_fp text; v_existing jsonb; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_config_activator');
 IF pg_catalog.btrim(coalesce(p_expected_snapshot_hash,'')) !~ '^[0-9a-f]{64}$'
  OR pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR pg_catalog.btrim(coalesce(p_reason,''))='' OR pg_catalog.length(p_reason)>500 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='Config activation inputs are invalid';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','activate','business_id',p_business_id,'revision_id',p_revision_id,
  'expected_current_revision_id',p_expected_current_revision_id,'snapshot_hash',p_expected_snapshot_hash
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;

 SELECT business_status INTO v_business_status FROM crm_control.business_registry
 WHERE business_id=p_business_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','business_not_found'); END IF;
 IF v_business_status<>'ACTIVE' THEN RETURN pg_catalog.jsonb_build_object('outcome','business_not_active'); END IF;
 SELECT * INTO v_stream FROM crm_control.business_config_stream
 WHERE business_id=p_business_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','config_stream_not_found'); END IF;
 IF v_stream.current_revision_id IS DISTINCT FROM p_expected_current_revision_id THEN
  RETURN pg_catalog.jsonb_build_object('outcome','version_conflict',
   'current_revision_id',v_stream.current_revision_id,'pointer_version',v_stream.pointer_version);
 END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','revision_not_found'); END IF;
 IF v_revision.revision_status<>'APPROVED' THEN
  RETURN pg_catalog.jsonb_build_object('outcome','revision_not_approved','revision_status',v_revision.revision_status);
 END IF;
 IF v_revision.previous_revision_id IS DISTINCT FROM p_expected_current_revision_id THEN
  RETURN pg_catalog.jsonb_build_object('outcome','version_conflict','reason','draft_previous_revision_mismatch');
 END IF;
 IF v_revision.snapshot_hash<>p_expected_snapshot_hash
  OR v_revision.approved_snapshot_hash IS DISTINCT FROM p_expected_snapshot_hash THEN
  RETURN pg_catalog.jsonb_build_object('outcome','snapshot_hash_conflict');
 END IF;
 IF v_revision.created_by=session_user::text OR v_revision.approved_by=session_user::text THEN
  RETURN pg_catalog.jsonb_build_object('outcome','independent_activation_required');
 END IF;
 IF v_revision.effective_at>v_now OR (v_revision.expires_at IS NOT NULL AND v_revision.expires_at<=v_now) THEN
  RETURN pg_catalog.jsonb_build_object('outcome','revision_outside_effective_window');
 END IF;
 v_validation:=crm_control.validate_business_config_snapshot(v_revision.config_snapshot);
 IF v_validation->>'outcome'<>'valid' THEN
  RETURN pg_catalog.jsonb_build_object('outcome','activation_blocked_invalid_snapshot','validation',v_validation);
 END IF;
 v_unit_text:=v_revision.config_snapshot->>'price_currency_unit';
 IF v_unit_text IS NULL THEN
  RETURN pg_catalog.jsonb_build_object('outcome','activation_blocked_money_unit_not_verified');
 END IF;
 SELECT * INTO v_evidence FROM crm_control.business_config_activation_evidence
 WHERE business_id=p_business_id AND revision_id=p_revision_id
  AND config_version=v_revision.config_version
  AND snapshot_hash=v_revision.snapshot_hash
  AND money_unit_profile_hash=crm_control.business_config_text_hash(v_unit_text)
  AND evidence_status='VERIFIED'
  AND (valid_until IS NULL OR valid_until>v_now)
  AND revoked_at IS NULL
 ORDER BY verified_at DESC,evidence_id
 LIMIT 1
 FOR SHARE;
 IF NOT FOUND THEN
  RETURN pg_catalog.jsonb_build_object('outcome','activation_blocked_source_or_money_unit_evidence_missing_or_mismatched');
 END IF;

 IF v_stream.current_revision_id IS NOT NULL THEN
  SELECT * INTO v_previous FROM crm_control.business_config_revisions
  WHERE business_id=p_business_id AND revision_id=v_stream.current_revision_id FOR UPDATE;
  IF NOT FOUND OR v_previous.revision_status<>'ACTIVE' THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config stream pointer does not reference the expected ACTIVE revision';
  END IF;
  UPDATE crm_control.business_config_revisions SET revision_status='SUPERSEDED'
  WHERE business_id=p_business_id AND revision_id=v_previous.revision_id;
 END IF;
 UPDATE crm_control.business_config_revisions
 SET revision_status='ACTIVE',activation_evidence_id=v_evidence.evidence_id
 WHERE business_id=p_business_id AND revision_id=p_revision_id;
 UPDATE crm_control.business_config_stream
 SET current_revision_id=p_revision_id,pointer_version=pointer_version+1
 WHERE business_id=p_business_id;

 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_ACTIVATED',p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','activated','revision_id',p_revision_id,
   'config_version',v_revision.config_version,'snapshot_hash',v_revision.snapshot_hash,
   'activation_evidence_id',v_evidence.evidence_id,'pointer_version',v_stream.pointer_version+1)
 );
 IF v_stream.current_revision_id IS NOT NULL THEN
  PERFORM crm_control.record_business_config_audit(
   p_business_id,v_stream.current_revision_id,'CONFIG_SUPERSEDED',p_idempotency_key,v_fp,p_reason,
   pg_catalog.jsonb_build_object('outcome','superseded','revision_id',v_stream.current_revision_id,
    'replaced_by_revision_id',p_revision_id)
  );
 END IF;
 RETURN pg_catalog.jsonb_build_object('outcome','activated','revision_id',p_revision_id,
  'config_version',v_revision.config_version,'snapshot_hash',v_revision.snapshot_hash,
  'activation_evidence_id',v_evidence.evidence_id,'pointer_version',v_stream.pointer_version+1);
END;
$function$;

CREATE FUNCTION crm_control.create_business_config_rollback_draft(
 p_business_id text,p_source_revision_id uuid,p_expected_current_revision_id uuid,
 p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_source crm_control.business_config_revisions%ROWTYPE;
 v_stream crm_control.business_config_stream%ROWTYPE; v_sequence bigint; v_version text;
 v_revision uuid; v_hash text; v_fp text; v_existing jsonb;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_platform_admin');
 IF pg_catalog.btrim(coalesce(p_business_id,''))='' OR p_source_revision_id IS NULL
  OR pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR pg_catalog.btrim(coalesce(p_reason,''))='' OR pg_catalog.length(p_reason)>500 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='rollback draft inputs are invalid';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','rollback_draft','business_id',p_business_id,'source_revision_id',p_source_revision_id,
  'expected_current_revision_id',p_expected_current_revision_id,'reason',p_reason
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 INSERT INTO crm_control.business_config_stream(business_id)
 VALUES(p_business_id) ON CONFLICT(business_id) DO NOTHING;
 SELECT * INTO v_stream FROM crm_control.business_config_stream WHERE business_id=p_business_id FOR UPDATE;
 IF v_stream.current_revision_id IS DISTINCT FROM p_expected_current_revision_id THEN
  PERFORM crm_control.record_business_config_audit(
   p_business_id,NULL,'CONFIG_ROLLBACK_DRAFT_BLOCKED',p_idempotency_key,v_fp,p_reason,
   pg_catalog.jsonb_build_object('outcome','version_conflict','current_revision_id',v_stream.current_revision_id)
  );
  RETURN pg_catalog.jsonb_build_object('outcome','version_conflict','current_revision_id',v_stream.current_revision_id);
 END IF;
 SELECT * INTO v_source FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_source_revision_id FOR SHARE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','rollback_source_not_found'); END IF;
 IF v_source.revision_status<>'SUPERSEDED' OR v_source.retention_redacted_at IS NOT NULL
  OR v_source.config_snapshot='{}'::jsonb THEN
  RETURN pg_catalog.jsonb_build_object('outcome','rollback_source_not_eligible');
 END IF;
 v_sequence:=v_stream.next_revision_sequence; v_version:='r'||v_sequence::text;
 UPDATE crm_control.business_config_stream SET next_revision_sequence=next_revision_sequence+1
 WHERE business_id=p_business_id;
 INSERT INTO crm_control.business_config_revisions(
  business_id,revision_sequence,config_version,revision_status,schema_version,
  config_snapshot,snapshot_hash,previous_revision_id,rollback_source_revision_id,
  change_reason,effective_at,retention_policy_id
 ) VALUES(
  p_business_id,v_sequence,v_version,'DRAFT',v_source.schema_version,
  v_source.config_snapshot,'0',v_stream.current_revision_id,p_source_revision_id,
  p_reason,pg_catalog.clock_timestamp(),
  (SELECT policy_id FROM crm_control.retention_policies
   WHERE business_id=p_business_id AND record_class='business_config_revision_snapshot' AND policy_status='active')
 ) RETURNING revision_id,snapshot_hash INTO v_revision,v_hash;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,v_revision,'CONFIG_ROLLBACK_DRAFT_CREATED',p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','rollback_draft_created','revision_id',v_revision,
   'rollback_source_revision_id',p_source_revision_id,'config_version',v_version,'snapshot_hash',v_hash)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','rollback_draft_created','revision_id',v_revision,
  'rollback_source_revision_id',p_source_revision_id,'config_version',v_version,'snapshot_hash',v_hash);
END;
$function$;

CREATE FUNCTION crm_control.pin_current_config_to_response_batch(
 p_response_batch_id uuid,p_worker_id text,p_lease_generation bigint
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control,crm_runtime
AS $function$
DECLARE v_batch crm_runtime.response_batches%ROWTYPE; v_stream crm_control.business_config_stream%ROWTYPE;
 v_revision crm_control.business_config_revisions%ROWTYPE; v_evidence crm_control.business_config_activation_evidence%ROWTYPE;
 v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_runtime');
 IF p_response_batch_id IS NULL OR pg_catalog.btrim(coalesce(p_worker_id,''))=''
  OR p_lease_generation IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='response batch lease context is required';
 END IF;
 SELECT * INTO v_batch FROM crm_runtime.response_batches
 WHERE response_batch_id=p_response_batch_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','batch_not_found'); END IF;
 IF v_batch.batch_status NOT IN ('claimed','processing') OR v_batch.worker_id<>p_worker_id
  OR v_batch.lease_generation<>p_lease_generation THEN
  RETURN pg_catalog.jsonb_build_object('outcome','batch_lease_mismatch');
 END IF;
 IF v_batch.config_revision_id IS NOT NULL THEN
  RETURN pg_catalog.jsonb_build_object('outcome','already_pinned','revision_id',v_batch.config_revision_id);
 END IF;
 SELECT * INTO v_stream FROM crm_control.business_config_stream
 WHERE business_id=v_batch.business_id FOR SHARE;
 IF NOT FOUND OR v_stream.current_revision_id IS NULL THEN
  RETURN pg_catalog.jsonb_build_object('outcome','config_not_configured');
 END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=v_batch.business_id AND revision_id=v_stream.current_revision_id;
 IF NOT FOUND OR v_revision.revision_status<>'ACTIVE'
  OR v_revision.retention_redacted_at IS NOT NULL
  OR v_revision.effective_at>v_now OR (v_revision.expires_at IS NOT NULL AND v_revision.expires_at<=v_now) THEN
  RETURN pg_catalog.jsonb_build_object('outcome','current_config_not_usable');
 END IF;
 SELECT * INTO v_evidence FROM crm_control.business_config_activation_evidence
 WHERE evidence_id=v_revision.activation_evidence_id AND business_id=v_batch.business_id
  AND evidence_status='VERIFIED' AND revoked_at IS NULL AND (valid_until IS NULL OR valid_until>v_now)
  AND config_version=v_revision.config_version
  AND snapshot_hash=v_revision.snapshot_hash
  AND money_unit_profile_hash=crm_control.business_config_text_hash(v_revision.config_snapshot->>'price_currency_unit');
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','activation_evidence_not_usable'); END IF;
 UPDATE crm_runtime.response_batches SET config_revision_id=v_revision.revision_id
 WHERE response_batch_id=p_response_batch_id AND config_revision_id IS NULL;
 RETURN pg_catalog.jsonb_build_object('outcome','pinned','revision_id',v_revision.revision_id,
  'config_version',v_revision.config_version,'snapshot_hash',v_revision.snapshot_hash);
END;
$function$;

CREATE FUNCTION crm_control.read_pinned_config_for_response_batch(
 p_response_batch_id uuid,p_worker_id text,p_lease_generation bigint
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control,crm_runtime
AS $function$
DECLARE v_batch crm_runtime.response_batches%ROWTYPE; v_revision crm_control.business_config_revisions%ROWTYPE;
 v_evidence crm_control.business_config_activation_evidence%ROWTYPE;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_runtime');
 SELECT * INTO v_batch FROM crm_runtime.response_batches
 WHERE response_batch_id=p_response_batch_id;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','batch_not_found'); END IF;
 IF v_batch.batch_status NOT IN ('claimed','processing') OR v_batch.worker_id<>p_worker_id
  OR v_batch.lease_generation<>p_lease_generation THEN
  RETURN pg_catalog.jsonb_build_object('outcome','batch_lease_mismatch');
 END IF;
 IF v_batch.config_revision_id IS NULL THEN RETURN pg_catalog.jsonb_build_object('outcome','config_not_pinned'); END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=v_batch.business_id AND revision_id=v_batch.config_revision_id;
 IF NOT FOUND OR v_revision.retention_redacted_at IS NOT NULL
  OR v_revision.revision_status NOT IN ('ACTIVE','SUPERSEDED') THEN
  RETURN pg_catalog.jsonb_build_object('outcome','pinned_config_not_available');
 END IF;
 SELECT * INTO v_evidence FROM crm_control.business_config_activation_evidence
 WHERE evidence_id=v_revision.activation_evidence_id AND business_id=v_batch.business_id
  AND evidence_status='VERIFIED' AND revoked_at IS NULL AND (valid_until IS NULL OR valid_until>pg_catalog.clock_timestamp())
  AND config_version=v_revision.config_version
  AND snapshot_hash=v_revision.snapshot_hash
  AND money_unit_profile_hash=crm_control.business_config_text_hash(v_revision.config_snapshot->>'price_currency_unit');
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','pinned_config_evidence_not_usable'); END IF;
 RETURN pg_catalog.jsonb_build_object('outcome','pinned','revision_id',v_revision.revision_id,
  'config_version',v_revision.config_version,'schema_version',v_revision.schema_version,
  'snapshot_hash',v_revision.snapshot_hash,'config_snapshot',v_revision.config_snapshot);
END;
$function$;



-- Re-verification creates a new evidence row; old evidence remains auditable/revocable.
ALTER TABLE crm_control.business_config_activation_evidence
 DROP CONSTRAINT business_config_activation_evidence_business_id_revision_id_key;
CREATE INDEX business_config_activation_evidence_revision_idx
 ON crm_control.business_config_activation_evidence(business_id,revision_id,evidence_status,verified_at DESC);

CREATE FUNCTION crm_control.protect_business_config_activation_evidence()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE
 v_revision crm_control.business_config_revisions%ROWTYPE;
 v_policy uuid;
 v_days integer;
 v_validation jsonb;
 v_unit_text text;
 v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 IF TG_OP='DELETE' THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config activation evidence is retained and revoked, never deleted';
 END IF;

 IF TG_OP='INSERT' THEN
  PERFORM crm_control.assert_platform_capability('crm_source_verifier');
  SELECT * INTO v_revision FROM crm_control.business_config_revisions
  WHERE business_id=NEW.business_id AND revision_id=NEW.revision_id FOR SHARE;
  IF NOT FOUND OR v_revision.revision_status NOT IN ('VALIDATED','APPROVED')
   OR v_revision.retention_redacted_at IS NOT NULL
   OR v_revision.config_version<>NEW.config_version
   OR v_revision.snapshot_hash<>NEW.snapshot_hash THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='activation evidence must bind the exact validated Config revision and hash';
  END IF;
  v_validation:=crm_control.validate_business_config_snapshot(v_revision.config_snapshot);
  IF v_validation->>'outcome'<>'valid' THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='activation evidence cannot bind an invalid Config snapshot';
  END IF;
  v_unit_text:=v_revision.config_snapshot->>'price_currency_unit';
  IF v_unit_text IS NULL OR crm_control.business_config_text_hash(v_unit_text)<>NEW.money_unit_profile_hash THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Money Unit Profile hash does not match the exact Config snapshot value';
  END IF;
  IF NEW.evidence_status<>'VERIFIED' OR NEW.revoked_at IS NOT NULL THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='new activation evidence must enter as VERIFIED with no revocation';
  END IF;
  SELECT policy_id,retention_days INTO v_policy,v_days
  FROM crm_control.retention_policies
  WHERE business_id=NEW.business_id AND record_class='business_config_activation_evidence'
   AND policy_status='active';
  IF NOT FOUND THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='active retention policy for Config activation evidence is missing';
  END IF;
  NEW.evidence_id:=pg_catalog.gen_random_uuid();
  NEW.verified_by:=session_user::text;
  NEW.verified_at:=v_now;
  NEW.evidence_reference_sha256:=crm_control.business_config_text_hash(NEW.evidence_reference);
  NEW.retention_policy_id:=v_policy;
  NEW.retention_record_class:='business_config_activation_evidence';
  NEW.retention_terminal_at:=NULL;
  NEW.retention_expires_at:=NULL;
  NEW.retention_redacted_at:=NULL;
  RETURN NEW;
 END IF;

 -- Purge worker may redact only the evidence reference after terminal expiry.
 IF pg_catalog.pg_has_role(session_user,'crm_retention_worker','MEMBER')
  AND OLD.retention_redacted_at IS NULL
  AND NEW.retention_redacted_at IS NOT NULL
  AND NEW.evidence_reference='[redacted]'
  AND (pg_catalog.to_jsonb(NEW)-ARRAY['evidence_reference','retention_redacted_at']::text[])
    =(pg_catalog.to_jsonb(OLD)-ARRAY['evidence_reference','retention_redacted_at']::text[]) THEN
  NEW.retention_redacted_at:=v_now;
  RETURN NEW;
 END IF;

 -- Only the Config lifecycle API's transition may start the evidence retention clock.
 IF OLD.retention_terminal_at IS NULL AND NEW.retention_terminal_at IS NOT NULL
  AND NEW.retention_expires_at IS NOT NULL
  AND NEW.retention_expires_at>NEW.retention_terminal_at
  AND (pg_catalog.pg_has_role(session_user,'crm_config_activator','MEMBER')
    OR pg_catalog.pg_has_role(session_user,'crm_config_approver','MEMBER')
    OR pg_catalog.pg_has_role(session_user,'crm_platform_admin','MEMBER'))
  AND (pg_catalog.to_jsonb(NEW)-ARRAY['retention_terminal_at','retention_expires_at']::text[])
    =(pg_catalog.to_jsonb(OLD)-ARRAY['retention_terminal_at','retention_expires_at']::text[]) THEN
  SELECT retention_days INTO v_days FROM crm_control.retention_policies
  WHERE policy_id=OLD.retention_policy_id;
  IF v_days IS NULL OR NEW.retention_expires_at<>NEW.retention_terminal_at+pg_catalog.make_interval(days=>v_days) THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config evidence retention clock must use its assigned database policy';
  END IF;
  RETURN NEW;
 END IF;

 IF NOT pg_catalog.pg_has_role(session_user,'crm_source_verifier','MEMBER') THEN
  RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='Config evidence status changes require the trusted source verifier capability';
 END IF;
 IF (pg_catalog.to_jsonb(NEW)-ARRAY['evidence_status','revoked_at','revoked_reason']::text[])
  IS DISTINCT FROM
   (pg_catalog.to_jsonb(OLD)-ARRAY['evidence_status','revoked_at','revoked_reason']::text[]) THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='activation evidence binding fields are immutable';
 END IF;
 IF OLD.evidence_status<>'VERIFIED'
  OR NEW.evidence_status NOT IN ('STALE','EXPIRED','REVOKED','MISMATCH','REVIEW_REQUIRED') THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='activation evidence may only move from VERIFIED to a restrictive state';
 END IF;
 IF NEW.evidence_status='REVOKED' THEN
  NEW.revoked_at:=v_now;
  IF pg_catalog.btrim(coalesce(NEW.revoked_reason,''))='' THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='evidence revocation requires a bounded reason';
  END IF;
 ELSE
  NEW.revoked_at:=NULL;
  NEW.revoked_reason:=NULL;
 END IF;
 RETURN NEW;
END;
$function$;
CREATE TRIGGER business_config_activation_evidence_protect
BEFORE INSERT OR UPDATE OR DELETE ON crm_control.business_config_activation_evidence
FOR EACH ROW EXECUTE FUNCTION crm_control.protect_business_config_activation_evidence();

-- Replace the initial trigger body with strict per-transition field allowlists.
CREATE OR REPLACE FUNCTION crm_control.protect_business_config_revision()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_policy uuid; v_days integer; v_now timestamptz:=pg_catalog.clock_timestamp();
 v_allowed text[];
BEGIN
 IF TG_OP='DELETE' THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision history is redacted, never deleted';
 END IF;
 IF TG_OP='INSERT' THEN
  IF NEW.revision_status<>'DRAFT' THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='new Config revisions must start as DRAFT';
  END IF;
  SELECT policy_id,retention_days INTO v_policy,v_days FROM crm_control.retention_policies
  WHERE business_id=NEW.business_id AND record_class='business_config_revision_snapshot' AND policy_status='active';
  IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='active Config snapshot retention policy is missing'; END IF;
  NEW.revision_id:=pg_catalog.gen_random_uuid();
  NEW.created_by:=session_user::text; NEW.created_at:=v_now; NEW.updated_at:=v_now;
  NEW.snapshot_hash:=crm_control.business_config_snapshot_hash(NEW.config_snapshot);
  NEW.retention_policy_id:=v_policy; NEW.retention_record_class:='business_config_revision_snapshot';
  NEW.retention_terminal_at:=NULL; NEW.retention_expires_at:=NULL; NEW.retention_redacted_at:=NULL;
  NEW.validated_by:=NULL; NEW.validated_at:=NULL; NEW.approved_by:=NULL; NEW.approved_at:=NULL;
  NEW.approval_reference:=NULL; NEW.approved_snapshot_hash:=NULL;
  NEW.activated_by:=NULL; NEW.activated_at:=NULL; NEW.activation_evidence_id:=NULL; NEW.superseded_at:=NULL;
  RETURN NEW;
 END IF;

 IF pg_catalog.pg_has_role(session_user,'crm_retention_worker','MEMBER')
  AND OLD.retention_redacted_at IS NULL AND NEW.retention_redacted_at IS NOT NULL
  AND NEW.config_snapshot='{}'::jsonb
  AND (pg_catalog.to_jsonb(NEW)-ARRAY['config_snapshot','retention_redacted_at']::text[])
   =(pg_catalog.to_jsonb(OLD)-ARRAY['config_snapshot','retention_redacted_at']::text[]) THEN
  NEW.retention_redacted_at:=v_now;
  RETURN NEW;
 END IF;
 IF OLD.retention_redacted_at IS NOT NULL THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='redacted Config snapshot cannot be changed or restored';
 END IF;
 IF NEW.revision_id IS DISTINCT FROM OLD.revision_id
  OR NEW.business_id IS DISTINCT FROM OLD.business_id
  OR NEW.revision_sequence IS DISTINCT FROM OLD.revision_sequence
  OR NEW.config_version IS DISTINCT FROM OLD.config_version
  OR NEW.schema_version IS DISTINCT FROM OLD.schema_version
  OR NEW.previous_revision_id IS DISTINCT FROM OLD.previous_revision_id
  OR NEW.rollback_source_revision_id IS DISTINCT FROM OLD.rollback_source_revision_id
  OR NEW.source_system_key IS DISTINCT FROM OLD.source_system_key
  OR NEW.source_record_id IS DISTINCT FROM OLD.source_record_id
  OR NEW.legacy_source_updated_at IS DISTINCT FROM OLD.legacy_source_updated_at
  OR NEW.retention_policy_id IS DISTINCT FROM OLD.retention_policy_id
  OR NEW.retention_record_class IS DISTINCT FROM OLD.retention_record_class
  OR NEW.retention_terminal_at IS DISTINCT FROM OLD.retention_terminal_at
  OR NEW.retention_expires_at IS DISTINCT FROM OLD.retention_expires_at
  OR NEW.retention_redacted_at IS DISTINCT FROM OLD.retention_redacted_at THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision identity, provenance and retention assignment are immutable';
 END IF;

 IF OLD.revision_status='DRAFT' AND NEW.revision_status='DRAFT' THEN
  v_allowed:=ARRAY['config_snapshot','snapshot_hash','change_reason','effective_at','expires_at','updated_at'];
  IF (pg_catalog.to_jsonb(NEW)-v_allowed) IS DISTINCT FROM (pg_catalog.to_jsonb(OLD)-v_allowed) THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='only DRAFT snapshot, reason and validity window may be edited';
  END IF;
  NEW.snapshot_hash:=crm_control.business_config_snapshot_hash(NEW.config_snapshot);
  NEW.updated_at:=v_now;
  RETURN NEW;
 END IF;

 IF NEW.revision_status IS DISTINCT FROM OLD.revision_status THEN
  IF OLD.revision_status='DRAFT' AND NEW.revision_status='VALIDATED' THEN
   PERFORM crm_control.assert_platform_capability('crm_platform_admin');
   v_allowed:=ARRAY['revision_status','validated_by','validated_at','updated_at'];
   NEW.validated_by:=session_user::text; NEW.validated_at:=v_now;
  ELSIF OLD.revision_status='DRAFT' AND NEW.revision_status='CANCELLED' THEN
   PERFORM crm_control.assert_platform_capability('crm_platform_admin');
   v_allowed:=ARRAY['revision_status','retention_terminal_at','retention_expires_at','updated_at'];
  ELSIF OLD.revision_status='VALIDATED' AND NEW.revision_status='APPROVED' THEN
   PERFORM crm_control.assert_platform_capability('crm_config_approver');
   IF OLD.created_by=session_user::text OR NEW.approval_reference IS NULL OR pg_catalog.btrim(NEW.approval_reference)='' THEN
    RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='independent approval with exact evidence is required';
   END IF;
   v_allowed:=ARRAY['revision_status','approval_reference','approved_by','approved_at','approved_snapshot_hash','updated_at'];
   NEW.approved_by:=session_user::text; NEW.approved_at:=v_now; NEW.approved_snapshot_hash:=OLD.snapshot_hash;
  ELSIF OLD.revision_status='VALIDATED' AND NEW.revision_status='REJECTED' THEN
   PERFORM crm_control.assert_platform_capability('crm_config_approver');
   IF OLD.created_by=session_user::text THEN
    RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='independent rejection actor is required';
   END IF;
   v_allowed:=ARRAY['revision_status','retention_terminal_at','retention_expires_at','updated_at'];
  ELSIF OLD.revision_status='APPROVED' AND NEW.revision_status='ACTIVE' THEN
   PERFORM crm_control.assert_platform_capability('crm_config_activator');
   IF OLD.created_by=session_user::text OR OLD.approved_by=session_user::text OR NEW.activation_evidence_id IS NULL THEN
    RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='independent activation and verified source/money-unit evidence are required';
   END IF;
   v_allowed:=ARRAY['revision_status','activation_evidence_id','activated_by','activated_at','updated_at'];
   NEW.activated_by:=session_user::text; NEW.activated_at:=v_now;
  ELSIF OLD.revision_status='ACTIVE' AND NEW.revision_status='SUPERSEDED' THEN
   PERFORM crm_control.assert_platform_capability('crm_config_activator');
   v_allowed:=ARRAY['revision_status','superseded_at','retention_terminal_at','retention_expires_at','updated_at'];
   NEW.superseded_at:=v_now;
  ELSE
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='invalid Config revision state transition';
  END IF;
  IF (pg_catalog.to_jsonb(NEW)-v_allowed) IS DISTINCT FROM (pg_catalog.to_jsonb(OLD)-v_allowed) THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision lifecycle transition attempted an unauthorized field change';
  END IF;
  NEW.updated_at:=v_now;
  IF NEW.revision_status IN ('SUPERSEDED','REJECTED','CANCELLED') THEN
   SELECT retention_days INTO v_days FROM crm_control.retention_policies WHERE policy_id=OLD.retention_policy_id;
   NEW.retention_terminal_at:=v_now;
   NEW.retention_expires_at:=v_now+pg_catalog.make_interval(days=>v_days);
  END IF;
  RETURN NEW;
 END IF;
 RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision permits only DRAFT edits or a legal lifecycle transition';
END;
$function$;

CREATE FUNCTION crm_control.cancel_business_config_draft(
 p_business_id text,p_revision_id uuid,p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_revision crm_control.business_config_revisions%ROWTYPE; v_fp text; v_existing jsonb;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_platform_admin');
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','cancel','business_id',p_business_id,'revision_id',p_revision_id,'reason',p_reason
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','revision_not_found'); END IF;
 IF v_revision.revision_status<>'DRAFT' THEN
  RETURN pg_catalog.jsonb_build_object('outcome','revision_not_cancellable');
 END IF;
 UPDATE crm_control.business_config_revisions SET revision_status='CANCELLED'
 WHERE business_id=p_business_id AND revision_id=p_revision_id;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_CANCELLED',p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','cancelled','revision_id',p_revision_id)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','cancelled','revision_id',p_revision_id);
END;
$function$;

CREATE FUNCTION crm_control.reject_business_config_revision(
 p_business_id text,p_revision_id uuid,p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_revision crm_control.business_config_revisions%ROWTYPE; v_fp text; v_existing jsonb;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_config_approver');
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','reject','business_id',p_business_id,'revision_id',p_revision_id,'reason',p_reason
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','revision_not_found'); END IF;
 IF v_revision.revision_status<>'VALIDATED' THEN
  RETURN pg_catalog.jsonb_build_object('outcome','revision_not_rejectable');
 END IF;
 IF v_revision.created_by=session_user::text THEN
  RETURN pg_catalog.jsonb_build_object('outcome','independent_rejection_required');
 END IF;
 UPDATE crm_control.business_config_revisions SET revision_status='REJECTED'
 WHERE business_id=p_business_id AND revision_id=p_revision_id;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_REJECTED',p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','rejected','revision_id',p_revision_id)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','rejected','revision_id',p_revision_id);
END;
$function$;



-- Extend M005's allowlisted bounded purge API for the two Package B classes.
-- A current snapshot or any snapshot referenced by a live rollback draft / open
-- response batch is never eligible, even if an expiry timestamp is tampered with.
CREATE OR REPLACE FUNCTION crm_control.purge_business_retention(
 p_business_id text,p_record_class text,p_limit integer DEFAULT 100
)
RETURNS integer
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control,crm_runtime,crm_identity
AS $function$
DECLARE
 v_table text;
 v_set text;
 v_extra text:='';
 v_count integer;
 v_actor text:=session_user::text;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_retention_worker');
 IF p_limit IS NULL OR p_limit<1 OR p_limit>500 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='purge batch size must be 1..500';
 END IF;
 IF EXISTS(
  SELECT 1 FROM crm_control.retention_holds
  WHERE business_id=p_business_id AND record_class=p_record_class AND released_at IS NULL
 ) THEN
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
  WHEN 'business_config_revision_snapshot' THEN
   v_table:='crm_control.business_config_revisions';
   v_set:='config_snapshot=''{}''::jsonb';
   v_extra:=' AND t.revision_status IN (''SUPERSEDED'',''REJECTED'',''CANCELLED'')'
    ||' AND NOT EXISTS (SELECT 1 FROM crm_control.business_config_stream s WHERE s.business_id=t.business_id AND s.current_revision_id=t.revision_id)'
    ||' AND NOT EXISTS (SELECT 1 FROM crm_control.business_config_revisions d WHERE d.business_id=t.business_id AND d.rollback_source_revision_id=t.revision_id AND d.revision_status IN (''DRAFT'',''VALIDATED'',''APPROVED''))'
    ||' AND NOT EXISTS (SELECT 1 FROM crm_runtime.response_batches b WHERE b.config_revision_id=t.revision_id AND b.batch_status IN (''pending'',''claimed'',''processing'',''retry''))';
  WHEN 'business_config_revision_audit' THEN
   v_table:='crm_control.business_config_revision_audit';
   v_set:='event_metadata=''{}''::jsonb';
  ELSE
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='record class is not enabled for Business purge';
 END CASE;

 EXECUTE pg_catalog.format(
  'WITH picked AS (SELECT t.ctid FROM %s t WHERE t.business_id=$1 AND t.retention_record_class=$2 AND t.retention_expires_at<=pg_catalog.clock_timestamp() AND t.retention_redacted_at IS NULL %s ORDER BY t.retention_expires_at LIMIT $3 FOR UPDATE OF t SKIP LOCKED) UPDATE %s t SET %s,retention_redacted_at=pg_catalog.clock_timestamp() FROM picked WHERE t.ctid=picked.ctid',
  v_table,v_extra,v_table,v_set
 ) USING p_business_id,p_record_class,p_limit;

 GET DIAGNOSTICS v_count=ROW_COUNT;
 INSERT INTO crm_control.retention_purge_operations(
  business_id,purged_record_class,records_redacted,actor_principal,operation_metadata
 ) VALUES(
  p_business_id,p_record_class,v_count,v_actor,
  pg_catalog.jsonb_build_object('batch_limit',p_limit,'migration','006_phase1_business_config_revision_engine')
 );
 RETURN v_count;
END;
$function$;

-- Restrict all storage to owner/definer functions. The three operator/runtime
-- capability groups receive only exact API signatures; no direct table access.
REVOKE ALL ON TABLE
 crm_control.business_config_domain_catalog,
 crm_control.business_config_domain_schema_catalog,
 crm_control.business_config_revisions,
 crm_control.business_config_stream,
 crm_control.business_config_activation_evidence,
 crm_control.business_config_revision_audit
 FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_source_verifier,crm_retention_worker;

REVOKE ALL ON FUNCTION crm_control.business_config_snapshot_hash(jsonb) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.business_config_text_hash(text) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.validate_business_config_snapshot(jsonb) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.protect_business_config_revision() FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.protect_business_config_revision_audit() FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.protect_business_config_stream() FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.protect_business_config_activation_evidence() FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.find_business_config_request(text,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.record_business_config_audit(text,uuid,text,text,text,text,jsonb) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;

REVOKE ALL ON FUNCTION crm_control.create_business_config_draft(text,uuid,jsonb,text,text,timestamptz,timestamptz) FROM PUBLIC,crm_runtime,crm_migrator,crm_config_approver,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.update_business_config_draft(text,uuid,jsonb,text,text,timestamptz,timestamptz) FROM PUBLIC,crm_runtime,crm_migrator,crm_config_approver,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.validate_business_config_draft(text,uuid,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_config_approver,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.cancel_business_config_draft(text,uuid,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_config_approver,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.reject_business_config_revision(text,uuid,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.approve_business_config_revision(text,uuid,text,text,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.activate_business_config_revision(text,uuid,uuid,text,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver;
REVOKE ALL ON FUNCTION crm_control.create_business_config_rollback_draft(text,uuid,uuid,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_config_approver,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.pin_current_config_to_response_batch(uuid,text,bigint) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.read_pinned_config_for_response_batch(uuid,text,bigint) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator;

GRANT USAGE ON SCHEMA crm_control TO crm_platform_admin,crm_config_approver,crm_config_activator,crm_runtime;
GRANT EXECUTE ON FUNCTION crm_control.create_business_config_draft(text,uuid,jsonb,text,text,timestamptz,timestamptz) TO crm_platform_admin;
GRANT EXECUTE ON FUNCTION crm_control.update_business_config_draft(text,uuid,jsonb,text,text,timestamptz,timestamptz) TO crm_platform_admin;
GRANT EXECUTE ON FUNCTION crm_control.validate_business_config_draft(text,uuid,text,text) TO crm_platform_admin;
GRANT EXECUTE ON FUNCTION crm_control.cancel_business_config_draft(text,uuid,text,text) TO crm_platform_admin;
GRANT EXECUTE ON FUNCTION crm_control.reject_business_config_revision(text,uuid,text,text) TO crm_config_approver;
GRANT EXECUTE ON FUNCTION crm_control.approve_business_config_revision(text,uuid,text,text,text,text) TO crm_config_approver;
GRANT EXECUTE ON FUNCTION crm_control.activate_business_config_revision(text,uuid,uuid,text,text,text) TO crm_config_activator;
GRANT EXECUTE ON FUNCTION crm_control.create_business_config_rollback_draft(text,uuid,uuid,text,text) TO crm_platform_admin;
GRANT EXECUTE ON FUNCTION crm_control.pin_current_config_to_response_batch(uuid,text,bigint) TO crm_runtime;
GRANT EXECUTE ON FUNCTION crm_control.read_pinned_config_for_response_batch(uuid,text,bigint) TO crm_runtime;

INSERT INTO crm_control.schema_migrations(migration_id,description,checksum_sha256)
VALUES(
 '006_phase1_business_config_revision_engine',
 'Add immutable Business Config revision ledger, guarded lifecycle APIs and retention classes',
 '0000000000000000000000000000000000000000000000000000000000000000'
);

COMMIT;

    OR pg_catalog.length(v_entry->>'source_type')>64
    OR pg_catalog.length(v_entry->>'source_name')>128
    OR (v_entry->>'source_name') ~ '://|[?&]' THEN
    RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','data_source_alias_invalid','alias',v_alias);
   END IF;
  END LOOP;
 END IF;

 FOREACH v_key IN ARRAY ARRAY['business_policies_json','field_mappings_json','relation_rules_json'] LOOP
  IF p_snapshot ? v_key AND pg_catalog.jsonb_typeof(p_snapshot->v_key)<>'null' THEN
   RETURN pg_catalog.jsonb_build_object('outcome','unsupported_feature','feature',v_key);
  END IF;
 END LOOP;

 IF p_snapshot ? 'price_currency_unit' AND pg_catalog.jsonb_typeof(p_snapshot->'price_currency_unit')<>'null' THEN
  IF pg_catalog.jsonb_typeof(p_snapshot->'price_currency_unit')<>'string'
   OR pg_catalog.length(p_snapshot->>'price_currency_unit')>4096
   OR pg_catalog.btrim(p_snapshot->>'price_currency_unit')='' THEN
   RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','money_unit_serialization_invalid');
  END IF;
  BEGIN
   v_unit:=(p_snapshot->>'price_currency_unit')::jsonb;
  EXCEPTION WHEN others THEN
   RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','money_unit_json_invalid');
  END;
  IF pg_catalog.jsonb_typeof(v_unit)<>'object'
   OR v_unit->>'schema' IS DISTINCT FROM 'money-unit/v1'
   OR pg_catalog.jsonb_typeof(v_unit->'profile_version')<>'number'
   OR (v_unit->>'profile_version') !~ '^[1-9][0-9]*$'
   OR pg_catalog.jsonb_typeof(v_unit->'currency_code')<>'string'
   OR (v_unit->>'currency_code') !~ '^[A-Z]{3}$'
   OR pg_catalog.jsonb_typeof(v_unit->'unit_definition_id')<>'string'
   OR pg_catalog.btrim(v_unit->>'unit_definition_id')=''
   OR pg_catalog.jsonb_typeof(v_unit->'source_denomination')<>'string'
   OR pg_catalog.btrim(v_unit->>'source_denomination')=''
   OR pg_catalog.jsonb_typeof(v_unit->'base_unit')<>'string'
   OR pg_catalog.btrim(v_unit->>'base_unit')=''
   OR pg_catalog.jsonb_typeof(v_unit->'factor_to_base')<>'string'
   OR (v_unit->>'factor_to_base') !~ '^[0-9]+([.][0-9]+)?$'
   OR pg_catalog.jsonb_typeof(v_unit->'amount_precision')<>'number'
   OR (v_unit->>'amount_precision') !~ '^(0|[1-9]|1[0-2])$'
   OR pg_catalog.jsonb_object_length(v_unit)<>8 THEN
   RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','money_unit_profile_schema_invalid');
  END IF;
 END IF;

 RETURN pg_catalog.jsonb_build_object('outcome','valid','schema_version','business-config/v1');
END;
$function$;

CREATE FUNCTION crm_control.protect_business_config_revision()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_policy uuid; v_days integer; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 IF TG_OP='DELETE' THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision history is redacted, never deleted';
 END IF;
 IF TG_OP='INSERT' THEN
  IF NEW.revision_status<>'DRAFT' THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='new Config revisions must start as DRAFT';
  END IF;
  SELECT policy_id,retention_days INTO v_policy,v_days FROM crm_control.retention_policies
  WHERE business_id=NEW.business_id AND record_class='business_config_revision_snapshot' AND policy_status='active';
  IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='active Config snapshot retention policy is missing'; END IF;
  NEW.revision_id:=pg_catalog.gen_random_uuid();
  NEW.created_by:=session_user::text;
  NEW.created_at:=v_now;
  NEW.updated_at:=v_now;
  NEW.snapshot_hash:=crm_control.business_config_snapshot_hash(NEW.config_snapshot);
  NEW.retention_policy_id:=v_policy;
  NEW.retention_record_class:='business_config_revision_snapshot';
  NEW.retention_terminal_at:=NULL;
  NEW.retention_expires_at:=NULL;
  NEW.retention_redacted_at:=NULL;
  NEW.validated_by:=NULL; NEW.validated_at:=NULL;
  NEW.approved_by:=NULL; NEW.approved_at:=NULL; NEW.approval_reference:=NULL;
  NEW.approved_snapshot_hash:=NULL;
  NEW.activated_by:=NULL; NEW.activated_at:=NULL; NEW.activation_evidence_id:=NULL;
  NEW.superseded_at:=NULL;
  RETURN NEW;
 END IF;

 -- Only crm_retention_worker may perform the exact bounded snapshot redaction.
 IF pg_catalog.pg_has_role(session_user,'crm_retention_worker','MEMBER')
  AND OLD.retention_redacted_at IS NULL AND NEW.retention_redacted_at IS NOT NULL
  AND NEW.config_snapshot='{}'::jsonb
  AND (pg_catalog.to_jsonb(NEW)-ARRAY['config_snapshot','retention_redacted_at']::text[])
      =(pg_catalog.to_jsonb(OLD)-ARRAY['config_snapshot','retention_redacted_at']::text[]) THEN
  NEW.retention_redacted_at:=v_now;
  RETURN NEW;
 END IF;
 IF OLD.retention_redacted_at IS NOT NULL THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='redacted Config snapshot cannot be changed or restored';
 END IF;
 IF NEW.revision_id IS DISTINCT FROM OLD.revision_id
  OR NEW.business_id IS DISTINCT FROM OLD.business_id
  OR NEW.revision_sequence IS DISTINCT FROM OLD.revision_sequence
  OR NEW.config_version IS DISTINCT FROM OLD.config_version
  OR NEW.schema_version IS DISTINCT FROM OLD.schema_version
  OR NEW.previous_revision_id IS DISTINCT FROM OLD.previous_revision_id
  OR NEW.rollback_source_revision_id IS DISTINCT FROM OLD.rollback_source_revision_id
  OR NEW.source_system_key IS DISTINCT FROM OLD.source_system_key
  OR NEW.source_record_id IS DISTINCT FROM OLD.source_record_id
  OR NEW.legacy_source_updated_at IS DISTINCT FROM OLD.legacy_source_updated_at
  OR NEW.retention_policy_id IS DISTINCT FROM OLD.retention_policy_id
  OR NEW.retention_record_class IS DISTINCT FROM OLD.retention_record_class
  OR NEW.retention_terminal_at IS DISTINCT FROM OLD.retention_terminal_at
  OR NEW.retention_expires_at IS DISTINCT FROM OLD.retention_expires_at
  OR NEW.retention_redacted_at IS DISTINCT FROM OLD.retention_redacted_at THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision identity, provenance and retention assignment are immutable';
 END IF;

 IF OLD.revision_status='DRAFT' AND NEW.revision_status='DRAFT' THEN
  IF (pg_catalog.to_jsonb(NEW)-ARRAY['config_snapshot','snapshot_hash','change_reason','effective_at','expires_at','updated_at']::text[])
    IS DISTINCT FROM
     (pg_catalog.to_jsonb(OLD)-ARRAY['config_snapshot','snapshot_hash','change_reason','effective_at','expires_at','updated_at']::text[]) THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='only DRAFT snapshot, reason and validity window may be edited';
  END IF;
  NEW.snapshot_hash:=crm_control.business_config_snapshot_hash(NEW.config_snapshot);
  NEW.updated_at:=v_now;
  RETURN NEW;
 END IF;

 IF NEW.revision_status IS DISTINCT FROM OLD.revision_status THEN
  IF NOT (
   (OLD.revision_status='DRAFT' AND NEW.revision_status IN ('VALIDATED','CANCELLED'))
   OR (OLD.revision_status='VALIDATED' AND NEW.revision_status IN ('APPROVED','REJECTED'))
   OR (OLD.revision_status='APPROVED' AND NEW.revision_status='ACTIVE')
   OR (OLD.revision_status='ACTIVE' AND NEW.revision_status='SUPERSEDED')
  ) THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='invalid Config revision state transition';
  END IF;
  IF NEW.config_snapshot IS DISTINCT FROM OLD.config_snapshot OR NEW.snapshot_hash IS DISTINCT FROM OLD.snapshot_hash THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='validated Config snapshot is immutable';
  END IF;
  NEW.updated_at:=v_now;
  CASE NEW.revision_status
   WHEN 'VALIDATED' THEN
    PERFORM crm_control.assert_platform_capability('crm_platform_admin');
    NEW.validated_by:=session_user::text; NEW.validated_at:=v_now;
   WHEN 'CANCELLED' THEN
    PERFORM crm_control.assert_platform_capability('crm_platform_admin');
   WHEN 'REJECTED' THEN
    PERFORM crm_control.assert_platform_capability('crm_config_approver');
   WHEN 'APPROVED' THEN
    PERFORM crm_control.assert_platform_capability('crm_config_approver');
    IF NEW.approval_reference IS NULL OR pg_catalog.btrim(NEW.approval_reference)='' THEN
     RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='approval evidence reference is required';
    END IF;
    NEW.approved_by:=session_user::text; NEW.approved_at:=v_now;
    NEW.approved_snapshot_hash:=OLD.snapshot_hash;
   WHEN 'ACTIVE' THEN
    PERFORM crm_control.assert_platform_capability('crm_config_activator');
    NEW.activated_by:=session_user::text; NEW.activated_at:=v_now;
    IF NEW.activation_evidence_id IS NULL THEN
     RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='verified C1/D activation evidence is required';
    END IF;
   WHEN 'SUPERSEDED' THEN
    PERFORM crm_control.assert_platform_capability('crm_config_activator');
    NEW.superseded_at:=v_now;
  END CASE;
  IF NEW.revision_status IN ('SUPERSEDED','REJECTED','CANCELLED') THEN
   SELECT retention_days INTO v_days FROM crm_control.retention_policies WHERE policy_id=OLD.retention_policy_id;
   NEW.retention_terminal_at:=v_now;
   NEW.retention_expires_at:=v_now+pg_catalog.make_interval(days=>v_days);
  END IF;
  RETURN NEW;
 END IF;
 RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision permits only DRAFT edits or a legal lifecycle transition';
END;
$function$;

CREATE TRIGGER business_config_revision_protect
BEFORE INSERT OR UPDATE OR DELETE ON crm_control.business_config_revisions
FOR EACH ROW EXECUTE FUNCTION crm_control.protect_business_config_revision();

CREATE FUNCTION crm_control.protect_business_config_revision_audit()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_policy uuid; v_days integer; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 IF TG_OP='DELETE' THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config audit rows are redacted, never deleted'; END IF;
 IF TG_OP='UPDATE' THEN
  IF pg_catalog.pg_has_role(session_user,'crm_retention_worker','MEMBER')
   AND OLD.retention_redacted_at IS NULL AND NEW.retention_redacted_at IS NOT NULL
   AND NEW.event_metadata='{}'::jsonb
   AND (pg_catalog.to_jsonb(NEW)-ARRAY['event_metadata','retention_redacted_at']::text[])
     =(pg_catalog.to_jsonb(OLD)-ARRAY['event_metadata','retention_redacted_at']::text[]) THEN
   NEW.retention_redacted_at:=v_now;
   RETURN NEW;
  END IF;
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config audit events are immutable except for bounded retention redaction';
 END IF;
 SELECT policy_id,retention_days INTO v_policy,v_days FROM crm_control.retention_policies
 WHERE business_id=NEW.business_id AND record_class='business_config_revision_audit' AND policy_status='active';
 IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='active Config audit retention policy is missing'; END IF;
 NEW.actor_principal:=session_user::text;
 NEW.occurred_at:=v_now;
 NEW.retention_policy_id:=v_policy;
 NEW.retention_record_class:='business_config_revision_audit';
 NEW.retention_expires_at:=v_now+pg_catalog.make_interval(days=>v_days);
 NEW.retention_redacted_at:=NULL;
 RETURN NEW;
END;
$function$;
CREATE TRIGGER business_config_revision_audit_protect
BEFORE INSERT OR UPDATE OR DELETE ON crm_control.business_config_revision_audit
FOR EACH ROW EXECUTE FUNCTION crm_control.protect_business_config_revision_audit();

CREATE FUNCTION crm_control.protect_business_config_stream()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_status text; v_business text;
BEGIN
 IF TG_OP='DELETE' THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config stream identity cannot be deleted'; END IF;
 IF TG_OP='INSERT' THEN
  PERFORM crm_control.assert_platform_capability('crm_platform_admin');
  IF NEW.current_revision_id IS NOT NULL OR NEW.next_revision_sequence<>1 OR NEW.pointer_version<>0 THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='new Config stream must have an empty pointer and initial sequence';
  END IF;
  NEW.updated_at:=pg_catalog.clock_timestamp();
  RETURN NEW;
 END IF;
 IF NEW.business_id IS DISTINCT FROM OLD.business_id THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config stream Business_ID is immutable';
 END IF;
 IF NEW.next_revision_sequence<>OLD.next_revision_sequence THEN
  PERFORM crm_control.assert_platform_capability('crm_platform_admin');
  IF NEW.next_revision_sequence<>OLD.next_revision_sequence+1
   OR NEW.current_revision_id IS DISTINCT FROM OLD.current_revision_id
   OR NEW.pointer_version<>OLD.pointer_version THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision sequence may advance by exactly one without changing pointer';
  END IF;
 ELSIF NEW.current_revision_id IS DISTINCT FROM OLD.current_revision_id THEN
  PERFORM crm_control.assert_platform_capability('crm_config_activator');
  IF NEW.pointer_version<>OLD.pointer_version+1
   OR NEW.next_revision_sequence<>OLD.next_revision_sequence THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config pointer requires exact CAS version increment';
  END IF;
  IF NEW.current_revision_id IS NOT NULL THEN
   SELECT revision_status,business_id INTO v_status,v_business
   FROM crm_control.business_config_revisions WHERE revision_id=NEW.current_revision_id;
   IF NOT FOUND OR v_status<>'ACTIVE' OR v_business<>NEW.business_id THEN
    RAISE EXCEPTION USING ERRCODE='23514',MESSAGE='current Config pointer must reference an ACTIVE same-Business revision';
   END IF;
  END IF;
 ELSE
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config stream update has no permitted state change';
 END IF;
 NEW.updated_at:=pg_catalog.clock_timestamp();
 RETURN NEW;
END;
$function$;
CREATE TRIGGER business_config_stream_protect
BEFORE INSERT OR UPDATE OR DELETE ON crm_control.business_config_stream
FOR EACH ROW EXECUTE FUNCTION crm_control.protect_business_config_stream();



CREATE FUNCTION crm_control.find_business_config_request(
 p_business_id text,p_idempotency_key text,p_request_fingerprint text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_event crm_control.business_config_revision_audit%ROWTYPE;
BEGIN
 -- Serialize equal Business/idempotency-key requests before checking the audit ledger.
 PERFORM pg_catalog.pg_advisory_xact_lock(
  pg_catalog.hashtext(p_business_id),pg_catalog.hashtext(p_idempotency_key)
 );
 SELECT * INTO v_event FROM crm_control.business_config_revision_audit
 WHERE business_id=p_business_id AND idempotency_key=p_idempotency_key
 ORDER BY occurred_at,event_id LIMIT 1;
 IF NOT FOUND THEN RETURN NULL; END IF;
 IF v_event.request_fingerprint<>p_request_fingerprint THEN
  RETURN pg_catalog.jsonb_build_object('outcome','idempotency_conflict');
 END IF;
 RETURN v_event.event_metadata;
END;
$function$;

CREATE FUNCTION crm_control.record_business_config_audit(
 p_business_id text,p_revision_id uuid,p_event_type text,p_idempotency_key text,
 p_request_fingerprint text,p_reason text,p_metadata jsonb
)
RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_id uuid;
BEGIN
 INSERT INTO crm_control.business_config_revision_audit(
  business_id,revision_id,event_type,idempotency_key,request_fingerprint,
  actor_principal,reason,event_metadata
 ) VALUES(
  p_business_id,p_revision_id,p_event_type,p_idempotency_key,p_request_fingerprint,
  session_user::text,p_reason,coalesce(p_metadata,'{}'::jsonb)
 ) RETURNING event_id INTO v_id;
 RETURN v_id;
END;
$function$;

CREATE FUNCTION crm_control.create_business_config_draft(
 p_business_id text,p_expected_current_revision_id uuid,p_snapshot jsonb,
 p_change_reason text,p_idempotency_key text,p_effective_at timestamptz,p_expires_at timestamptz
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE
 v_business_status text; v_stream crm_control.business_config_stream%ROWTYPE;
 v_revision uuid; v_sequence bigint; v_version text; v_fp text; v_existing jsonb;
 v_hash text; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_platform_admin');
 IF pg_catalog.btrim(coalesce(p_business_id,''))='' OR p_snapshot IS NULL
  OR pg_catalog.jsonb_typeof(p_snapshot)<>'object'
  OR pg_catalog.btrim(coalesce(p_change_reason,''))='' OR pg_catalog.length(p_change_reason)>500
  OR pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR (p_expires_at IS NOT NULL AND p_effective_at IS NOT NULL AND p_expires_at<=p_effective_at) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='Config draft inputs are missing or outside their bounded contract';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','create_draft','business_id',p_business_id,'expected_current_revision_id',p_expected_current_revision_id,
  'snapshot',p_snapshot,'change_reason',p_change_reason,'effective_at',p_effective_at,'expires_at',p_expires_at
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;

 SELECT business_status INTO v_business_status FROM crm_control.business_registry
 WHERE business_id=p_business_id FOR SHARE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','business_not_found'); END IF;
 IF v_business_status IN ('OFFBOARDING','TERMINATED') THEN
  RETURN pg_catalog.jsonb_build_object('outcome','business_not_eligible');
 END IF;
 INSERT INTO crm_control.business_config_stream(business_id)
 VALUES(p_business_id) ON CONFLICT(business_id) DO NOTHING;
 SELECT * INTO v_stream FROM crm_control.business_config_stream
 WHERE business_id=p_business_id FOR UPDATE;
 IF v_stream.current_revision_id IS DISTINCT FROM p_expected_current_revision_id THEN
  PERFORM crm_control.record_business_config_audit(
   p_business_id,NULL,'CONFIG_DRAFT_CREATE_BLOCKED',p_idempotency_key,v_fp,p_change_reason,
   pg_catalog.jsonb_build_object('outcome','version_conflict',
    'current_revision_id',v_stream.current_revision_id,'pointer_version',v_stream.pointer_version)
  );
  RETURN pg_catalog.jsonb_build_object('outcome','version_conflict',
   'current_revision_id',v_stream.current_revision_id,'pointer_version',v_stream.pointer_version);
 END IF;
 v_sequence:=v_stream.next_revision_sequence;
 v_version:='r'||v_sequence::text;
 UPDATE crm_control.business_config_stream
 SET next_revision_sequence=next_revision_sequence+1
 WHERE business_id=p_business_id;
 INSERT INTO crm_control.business_config_revisions(
  business_id,revision_sequence,config_version,revision_status,schema_version,
  config_snapshot,snapshot_hash,previous_revision_id,change_reason,effective_at,expires_at,
  retention_policy_id
 ) VALUES(
  p_business_id,v_sequence,v_version,'DRAFT','business-config/v1',
  p_snapshot,'0',v_stream.current_revision_id,p_change_reason,coalesce(p_effective_at,v_now),p_expires_at,
  (SELECT policy_id FROM crm_control.retention_policies
   WHERE business_id=p_business_id AND record_class='business_config_revision_snapshot' AND policy_status='active')
 ) RETURNING revision_id,snapshot_hash INTO v_revision,v_hash;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,v_revision,'CONFIG_DRAFT_CREATED',p_idempotency_key,v_fp,p_change_reason,
  pg_catalog.jsonb_build_object('outcome','draft_created','revision_id',v_revision,
   'config_version',v_version,'revision_sequence',v_sequence,'snapshot_hash',v_hash)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','draft_created','revision_id',v_revision,
  'config_version',v_version,'revision_sequence',v_sequence,'snapshot_hash',v_hash);
END;
$function$;

CREATE FUNCTION crm_control.update_business_config_draft(
 p_business_id text,p_revision_id uuid,p_snapshot jsonb,p_change_reason text,
 p_idempotency_key text,p_effective_at timestamptz,p_expires_at timestamptz
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_revision crm_control.business_config_revisions%ROWTYPE;
 v_fp text; v_existing jsonb; v_hash text;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_platform_admin');
 IF p_snapshot IS NULL OR pg_catalog.jsonb_typeof(p_snapshot)<>'object'
  OR pg_catalog.btrim(coalesce(p_change_reason,''))='' OR pg_catalog.length(p_change_reason)>500
  OR pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR (p_expires_at IS NOT NULL AND p_effective_at IS NOT NULL AND p_expires_at<=p_effective_at) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='Config draft update inputs are invalid';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','update_draft','business_id',p_business_id,'revision_id',p_revision_id,
  'snapshot',p_snapshot,'change_reason',p_change_reason,'effective_at',p_effective_at,'expires_at',p_expires_at
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','revision_not_found'); END IF;
 IF v_revision.revision_status<>'DRAFT' OR v_revision.retention_redacted_at IS NOT NULL THEN
  RETURN pg_catalog.jsonb_build_object('outcome','draft_not_editable','revision_status',v_revision.revision_status);
 END IF;
 UPDATE crm_control.business_config_revisions
 SET config_snapshot=p_snapshot,change_reason=p_change_reason,
  effective_at=coalesce(p_effective_at,effective_at),expires_at=p_expires_at
 WHERE revision_id=p_revision_id AND business_id=p_business_id
 RETURNING snapshot_hash INTO v_hash;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_DRAFT_UPDATED',p_idempotency_key,v_fp,p_change_reason,
  pg_catalog.jsonb_build_object('outcome','draft_updated','revision_id',p_revision_id,'snapshot_hash',v_hash)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','draft_updated','revision_id',p_revision_id,'snapshot_hash',v_hash);
END;
$function$;

CREATE FUNCTION crm_control.validate_business_config_draft(
 p_business_id text,p_revision_id uuid,p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_revision crm_control.business_config_revisions%ROWTYPE;
 v_fp text; v_existing jsonb; v_result jsonb;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_platform_admin');
 IF pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR pg_catalog.btrim(coalesce(p_reason,''))='' OR pg_catalog.length(p_reason)>500 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='validation idempotency key and reason are required';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','validate_draft','business_id',p_business_id,'revision_id',p_revision_id
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','revision_not_found'); END IF;
 IF v_revision.revision_status<>'DRAFT' OR v_revision.retention_redacted_at IS NOT NULL THEN
  RETURN pg_catalog.jsonb_build_object('outcome','draft_not_validatable','revision_status',v_revision.revision_status);
 END IF;
 v_result:=crm_control.validate_business_config_snapshot(v_revision.config_snapshot);
 IF v_result->>'outcome'<>'valid' THEN
  PERFORM crm_control.record_business_config_audit(
   p_business_id,p_revision_id,'CONFIG_VALIDATION_FAILED',p_idempotency_key,v_fp,p_reason,
   pg_catalog.jsonb_build_object('outcome',v_result->>'outcome','error_code',v_result->>'error_code',
    'feature',v_result->>'feature','field',v_result->>'field','domain',v_result->>'domain')
  );
  RETURN v_result||pg_catalog.jsonb_build_object('revision_id',p_revision_id);
 END IF;
 UPDATE crm_control.business_config_revisions SET revision_status='VALIDATED'
 WHERE business_id=p_business_id AND revision_id=p_revision_id;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_VALIDATED',p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','validated','revision_id',p_revision_id,
   'snapshot_hash',v_revision.snapshot_hash,'schema_version',v_revision.schema_version)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','validated','revision_id',p_revision_id,
  'snapshot_hash',v_revision.snapshot_hash,'schema_version',v_revision.schema_version);
END;
$function$;

CREATE FUNCTION crm_control.approve_business_config_revision(
 p_business_id text,p_revision_id uuid,p_expected_snapshot_hash text,
 p_approval_reference text,p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_revision crm_control.business_config_revisions%ROWTYPE;
 v_fp text; v_existing jsonb;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_config_approver');
 IF pg_catalog.btrim(coalesce(p_expected_snapshot_hash,'')) !~ '^[0-9a-f]{64}$'
  OR pg_catalog.btrim(coalesce(p_approval_reference,''))='' OR pg_catalog.length(p_approval_reference)>500
  OR pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR pg_catalog.btrim(coalesce(p_reason,''))='' OR pg_catalog.length(p_reason)>500 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='Config approval inputs are invalid';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','approve','business_id',p_business_id,'revision_id',p_revision_id,
  'snapshot_hash',p_expected_snapshot_hash,'approval_reference',p_approval_reference
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','revision_not_found'); END IF;
 IF v_revision.revision_status<>'VALIDATED' THEN
  RETURN pg_catalog.jsonb_build_object('outcome','revision_not_approvable','revision_status',v_revision.revision_status);
 END IF;
 IF v_revision.snapshot_hash<>p_expected_snapshot_hash THEN
  RETURN pg_catalog.jsonb_build_object('outcome','snapshot_hash_conflict');
 END IF;
 IF v_revision.created_by=session_user::text THEN
  RETURN pg_catalog.jsonb_build_object('outcome','independent_approval_required');
 END IF;
 UPDATE crm_control.business_config_revisions
 SET revision_status='APPROVED',approval_reference=p_approval_reference
 WHERE business_id=p_business_id AND revision_id=p_revision_id;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_APPROVED',p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','approved','revision_id',p_revision_id,
   'snapshot_hash',p_expected_snapshot_hash,'approval_reference',p_approval_reference)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','approved','revision_id',p_revision_id,
  'snapshot_hash',p_expected_snapshot_hash);
END;
$function$;

CREATE FUNCTION crm_control.activate_business_config_revision(
 p_business_id text,p_revision_id uuid,p_expected_current_revision_id uuid,
 p_expected_snapshot_hash text,p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE
 v_business_status text; v_stream crm_control.business_config_stream%ROWTYPE;
 v_revision crm_control.business_config_revisions%ROWTYPE;
 v_previous crm_control.business_config_revisions%ROWTYPE;
 v_evidence crm_control.business_config_activation_evidence%ROWTYPE;
 v_unit_text text; v_validation jsonb; v_fp text; v_existing jsonb; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_config_activator');
 IF pg_catalog.btrim(coalesce(p_expected_snapshot_hash,'')) !~ '^[0-9a-f]{64}$'
  OR pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR pg_catalog.btrim(coalesce(p_reason,''))='' OR pg_catalog.length(p_reason)>500 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='Config activation inputs are invalid';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','activate','business_id',p_business_id,'revision_id',p_revision_id,
  'expected_current_revision_id',p_expected_current_revision_id,'snapshot_hash',p_expected_snapshot_hash
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;

 SELECT business_status INTO v_business_status FROM crm_control.business_registry
 WHERE business_id=p_business_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','business_not_found'); END IF;
 IF v_business_status<>'ACTIVE' THEN RETURN pg_catalog.jsonb_build_object('outcome','business_not_active'); END IF;
 SELECT * INTO v_stream FROM crm_control.business_config_stream
 WHERE business_id=p_business_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','config_stream_not_found'); END IF;
 IF v_stream.current_revision_id IS DISTINCT FROM p_expected_current_revision_id THEN
  RETURN pg_catalog.jsonb_build_object('outcome','version_conflict',
   'current_revision_id',v_stream.current_revision_id,'pointer_version',v_stream.pointer_version);
 END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','revision_not_found'); END IF;
 IF v_revision.revision_status<>'APPROVED' THEN
  RETURN pg_catalog.jsonb_build_object('outcome','revision_not_approved','revision_status',v_revision.revision_status);
 END IF;
 IF v_revision.previous_revision_id IS DISTINCT FROM p_expected_current_revision_id THEN
  RETURN pg_catalog.jsonb_build_object('outcome','version_conflict','reason','draft_previous_revision_mismatch');
 END IF;
 IF v_revision.snapshot_hash<>p_expected_snapshot_hash
  OR v_revision.approved_snapshot_hash IS DISTINCT FROM p_expected_snapshot_hash THEN
  RETURN pg_catalog.jsonb_build_object('outcome','snapshot_hash_conflict');
 END IF;
 IF v_revision.created_by=session_user::text OR v_revision.approved_by=session_user::text THEN
  RETURN pg_catalog.jsonb_build_object('outcome','independent_activation_required');
 END IF;
 IF v_revision.effective_at>v_now OR (v_revision.expires_at IS NOT NULL AND v_revision.expires_at<=v_now) THEN
  RETURN pg_catalog.jsonb_build_object('outcome','revision_outside_effective_window');
 END IF;
 v_validation:=crm_control.validate_business_config_snapshot(v_revision.config_snapshot);
 IF v_validation->>'outcome'<>'valid' THEN
  RETURN pg_catalog.jsonb_build_object('outcome','activation_blocked_invalid_snapshot','validation',v_validation);
 END IF;
 v_unit_text:=v_revision.config_snapshot->>'price_currency_unit';
 IF v_unit_text IS NULL THEN
  RETURN pg_catalog.jsonb_build_object('outcome','activation_blocked_money_unit_not_verified');
 END IF;
 SELECT * INTO v_evidence FROM crm_control.business_config_activation_evidence
 WHERE business_id=p_business_id AND revision_id=p_revision_id
  AND config_version=v_revision.config_version
  AND snapshot_hash=v_revision.snapshot_hash
  AND money_unit_profile_hash=crm_control.business_config_text_hash(v_unit_text)
  AND evidence_status='VERIFIED'
  AND (valid_until IS NULL OR valid_until>v_now)
  AND revoked_at IS NULL
 ORDER BY verified_at DESC,evidence_id
 LIMIT 1
 FOR SHARE;
 IF NOT FOUND THEN
  RETURN pg_catalog.jsonb_build_object('outcome','activation_blocked_source_or_money_unit_evidence_missing_or_mismatched');
 END IF;

 IF v_stream.current_revision_id IS NOT NULL THEN
  SELECT * INTO v_previous FROM crm_control.business_config_revisions
  WHERE business_id=p_business_id AND revision_id=v_stream.current_revision_id FOR UPDATE;
  IF NOT FOUND OR v_previous.revision_status<>'ACTIVE' THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config stream pointer does not reference the expected ACTIVE revision';
  END IF;
  UPDATE crm_control.business_config_revisions SET revision_status='SUPERSEDED'
  WHERE business_id=p_business_id AND revision_id=v_previous.revision_id;
 END IF;
 UPDATE crm_control.business_config_revisions
 SET revision_status='ACTIVE',activation_evidence_id=v_evidence.evidence_id
 WHERE business_id=p_business_id AND revision_id=p_revision_id;
 UPDATE crm_control.business_config_stream
 SET current_revision_id=p_revision_id,pointer_version=pointer_version+1
 WHERE business_id=p_business_id;

 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_ACTIVATED',p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','activated','revision_id',p_revision_id,
   'config_version',v_revision.config_version,'snapshot_hash',v_revision.snapshot_hash,
   'activation_evidence_id',v_evidence.evidence_id,'pointer_version',v_stream.pointer_version+1)
 );
 IF v_stream.current_revision_id IS NOT NULL THEN
  PERFORM crm_control.record_business_config_audit(
   p_business_id,v_stream.current_revision_id,'CONFIG_SUPERSEDED',p_idempotency_key,v_fp,p_reason,
   pg_catalog.jsonb_build_object('outcome','superseded','revision_id',v_stream.current_revision_id,
    'replaced_by_revision_id',p_revision_id)
  );
 END IF;
 RETURN pg_catalog.jsonb_build_object('outcome','activated','revision_id',p_revision_id,
  'config_version',v_revision.config_version,'snapshot_hash',v_revision.snapshot_hash,
  'activation_evidence_id',v_evidence.evidence_id,'pointer_version',v_stream.pointer_version+1);
END;
$function$;

CREATE FUNCTION crm_control.create_business_config_rollback_draft(
 p_business_id text,p_source_revision_id uuid,p_expected_current_revision_id uuid,
 p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_source crm_control.business_config_revisions%ROWTYPE;
 v_stream crm_control.business_config_stream%ROWTYPE; v_sequence bigint; v_version text;
 v_revision uuid; v_hash text; v_fp text; v_existing jsonb;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_platform_admin');
 IF pg_catalog.btrim(coalesce(p_business_id,''))='' OR p_source_revision_id IS NULL
  OR pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR pg_catalog.btrim(coalesce(p_reason,''))='' OR pg_catalog.length(p_reason)>500 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='rollback draft inputs are invalid';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','rollback_draft','business_id',p_business_id,'source_revision_id',p_source_revision_id,
  'expected_current_revision_id',p_expected_current_revision_id,'reason',p_reason
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 INSERT INTO crm_control.business_config_stream(business_id)
 VALUES(p_business_id) ON CONFLICT(business_id) DO NOTHING;
 SELECT * INTO v_stream FROM crm_control.business_config_stream WHERE business_id=p_business_id FOR UPDATE;
 IF v_stream.current_revision_id IS DISTINCT FROM p_expected_current_revision_id THEN
  PERFORM crm_control.record_business_config_audit(
   p_business_id,NULL,'CONFIG_ROLLBACK_DRAFT_BLOCKED',p_idempotency_key,v_fp,p_reason,
   pg_catalog.jsonb_build_object('outcome','version_conflict','current_revision_id',v_stream.current_revision_id)
  );
  RETURN pg_catalog.jsonb_build_object('outcome','version_conflict','current_revision_id',v_stream.current_revision_id);
 END IF;
 SELECT * INTO v_source FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_source_revision_id FOR SHARE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','rollback_source_not_found'); END IF;
 IF v_source.revision_status<>'SUPERSEDED' OR v_source.retention_redacted_at IS NOT NULL
  OR v_source.config_snapshot='{}'::jsonb THEN
  RETURN pg_catalog.jsonb_build_object('outcome','rollback_source_not_eligible');
 END IF;
 v_sequence:=v_stream.next_revision_sequence; v_version:='r'||v_sequence::text;
 UPDATE crm_control.business_config_stream SET next_revision_sequence=next_revision_sequence+1
 WHERE business_id=p_business_id;
 INSERT INTO crm_control.business_config_revisions(
  business_id,revision_sequence,config_version,revision_status,schema_version,
  config_snapshot,snapshot_hash,previous_revision_id,rollback_source_revision_id,
  change_reason,effective_at,retention_policy_id
 ) VALUES(
  p_business_id,v_sequence,v_version,'DRAFT',v_source.schema_version,
  v_source.config_snapshot,'0',v_stream.current_revision_id,p_source_revision_id,
  p_reason,pg_catalog.clock_timestamp(),
  (SELECT policy_id FROM crm_control.retention_policies
   WHERE business_id=p_business_id AND record_class='business_config_revision_snapshot' AND policy_status='active')
 ) RETURNING revision_id,snapshot_hash INTO v_revision,v_hash;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,v_revision,'CONFIG_ROLLBACK_DRAFT_CREATED',p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','rollback_draft_created','revision_id',v_revision,
   'rollback_source_revision_id',p_source_revision_id,'config_version',v_version,'snapshot_hash',v_hash)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','rollback_draft_created','revision_id',v_revision,
  'rollback_source_revision_id',p_source_revision_id,'config_version',v_version,'snapshot_hash',v_hash);
END;
$function$;

CREATE FUNCTION crm_control.pin_current_config_to_response_batch(
 p_response_batch_id uuid,p_worker_id text,p_lease_generation bigint
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control,crm_runtime
AS $function$
DECLARE v_batch crm_runtime.response_batches%ROWTYPE; v_stream crm_control.business_config_stream%ROWTYPE;
 v_revision crm_control.business_config_revisions%ROWTYPE; v_evidence crm_control.business_config_activation_evidence%ROWTYPE;
 v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_runtime');
 IF p_response_batch_id IS NULL OR pg_catalog.btrim(coalesce(p_worker_id,''))=''
  OR p_lease_generation IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='response batch lease context is required';
 END IF;
 SELECT * INTO v_batch FROM crm_runtime.response_batches
 WHERE response_batch_id=p_response_batch_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','batch_not_found'); END IF;
 IF v_batch.batch_status NOT IN ('claimed','processing') OR v_batch.worker_id<>p_worker_id
  OR v_batch.lease_generation<>p_lease_generation THEN
  RETURN pg_catalog.jsonb_build_object('outcome','batch_lease_mismatch');
 END IF;
 IF v_batch.config_revision_id IS NOT NULL THEN
  RETURN pg_catalog.jsonb_build_object('outcome','already_pinned','revision_id',v_batch.config_revision_id);
 END IF;
 SELECT * INTO v_stream FROM crm_control.business_config_stream
 WHERE business_id=v_batch.business_id FOR SHARE;
 IF NOT FOUND OR v_stream.current_revision_id IS NULL THEN
  RETURN pg_catalog.jsonb_build_object('outcome','config_not_configured');
 END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=v_batch.business_id AND revision_id=v_stream.current_revision_id;
 IF NOT FOUND OR v_revision.revision_status<>'ACTIVE'
  OR v_revision.retention_redacted_at IS NOT NULL
  OR v_revision.effective_at>v_now OR (v_revision.expires_at IS NOT NULL AND v_revision.expires_at<=v_now) THEN
  RETURN pg_catalog.jsonb_build_object('outcome','current_config_not_usable');
 END IF;
 SELECT * INTO v_evidence FROM crm_control.business_config_activation_evidence
 WHERE evidence_id=v_revision.activation_evidence_id AND business_id=v_batch.business_id
  AND evidence_status='VERIFIED' AND revoked_at IS NULL AND (valid_until IS NULL OR valid_until>v_now)
  AND config_version=v_revision.config_version
  AND snapshot_hash=v_revision.snapshot_hash
  AND money_unit_profile_hash=crm_control.business_config_text_hash(v_revision.config_snapshot->>'price_currency_unit');
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','activation_evidence_not_usable'); END IF;
 UPDATE crm_runtime.response_batches SET config_revision_id=v_revision.revision_id
 WHERE response_batch_id=p_response_batch_id AND config_revision_id IS NULL;
 RETURN pg_catalog.jsonb_build_object('outcome','pinned','revision_id',v_revision.revision_id,
  'config_version',v_revision.config_version,'snapshot_hash',v_revision.snapshot_hash);
END;
$function$;

CREATE FUNCTION crm_control.read_pinned_config_for_response_batch(
 p_response_batch_id uuid,p_worker_id text,p_lease_generation bigint
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control,crm_runtime
AS $function$
DECLARE v_batch crm_runtime.response_batches%ROWTYPE; v_revision crm_control.business_config_revisions%ROWTYPE;
 v_evidence crm_control.business_config_activation_evidence%ROWTYPE;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_runtime');
 SELECT * INTO v_batch FROM crm_runtime.response_batches
 WHERE response_batch_id=p_response_batch_id;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','batch_not_found'); END IF;
 IF v_batch.batch_status NOT IN ('claimed','processing') OR v_batch.worker_id<>p_worker_id
  OR v_batch.lease_generation<>p_lease_generation THEN
  RETURN pg_catalog.jsonb_build_object('outcome','batch_lease_mismatch');
 END IF;
 IF v_batch.config_revision_id IS NULL THEN RETURN pg_catalog.jsonb_build_object('outcome','config_not_pinned'); END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=v_batch.business_id AND revision_id=v_batch.config_revision_id;
 IF NOT FOUND OR v_revision.retention_redacted_at IS NOT NULL
  OR v_revision.revision_status NOT IN ('ACTIVE','SUPERSEDED') THEN
  RETURN pg_catalog.jsonb_build_object('outcome','pinned_config_not_available');
 END IF;
 SELECT * INTO v_evidence FROM crm_control.business_config_activation_evidence
 WHERE evidence_id=v_revision.activation_evidence_id AND business_id=v_batch.business_id
  AND evidence_status='VERIFIED' AND revoked_at IS NULL AND (valid_until IS NULL OR valid_until>pg_catalog.clock_timestamp())
  AND config_version=v_revision.config_version
  AND snapshot_hash=v_revision.snapshot_hash
  AND money_unit_profile_hash=crm_control.business_config_text_hash(v_revision.config_snapshot->>'price_currency_unit');
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','pinned_config_evidence_not_usable'); END IF;
 RETURN pg_catalog.jsonb_build_object('outcome','pinned','revision_id',v_revision.revision_id,
  'config_version',v_revision.config_version,'schema_version',v_revision.schema_version,
  'snapshot_hash',v_revision.snapshot_hash,'config_snapshot',v_revision.config_snapshot);
END;
$function$;



-- Re-verification creates a new evidence row; old evidence remains auditable/revocable.
ALTER TABLE crm_control.business_config_activation_evidence
 DROP CONSTRAINT business_config_activation_evidence_business_id_revision_id_key;
CREATE INDEX business_config_activation_evidence_revision_idx
 ON crm_control.business_config_activation_evidence(business_id,revision_id,evidence_status,verified_at DESC);

CREATE FUNCTION crm_control.protect_business_config_activation_evidence()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_revision crm_control.business_config_revisions%ROWTYPE;
 v_validation jsonb; v_unit_text text; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 IF TG_OP='DELETE' THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config activation evidence is retained and revoked, never deleted';
 END IF;
 IF TG_OP='INSERT' THEN
  PERFORM crm_control.assert_platform_capability('crm_source_verifier');
  SELECT * INTO v_revision FROM crm_control.business_config_revisions
  WHERE business_id=NEW.business_id AND revision_id=NEW.revision_id FOR SHARE;
  IF NOT FOUND OR v_revision.revision_status NOT IN ('VALIDATED','APPROVED')
   OR v_revision.retention_redacted_at IS NOT NULL
   OR v_revision.config_version<>NEW.config_version
   OR v_revision.snapshot_hash<>NEW.snapshot_hash THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='activation evidence must bind the exact validated Config revision and hash';
  END IF;
  v_validation:=crm_control.validate_business_config_snapshot(v_revision.config_snapshot);
  IF v_validation->>'outcome'<>'valid' THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='activation evidence cannot bind an invalid Config snapshot';
  END IF;
  v_unit_text:=v_revision.config_snapshot->>'price_currency_unit';
  IF v_unit_text IS NULL OR crm_control.business_config_text_hash(v_unit_text)<>NEW.money_unit_profile_hash THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Money Unit Profile hash does not match the exact Config snapshot value';
  END IF;
  IF NEW.evidence_status<>'VERIFIED' OR NEW.revoked_at IS NOT NULL THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='new activation evidence must enter as VERIFIED with no revocation';
  END IF;
  NEW.verified_by:=session_user::text;
  NEW.verified_at:=v_now;
  RETURN NEW;
 END IF;
 IF NOT pg_catalog.pg_has_role(session_user,'crm_source_verifier','MEMBER') THEN
  RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='Config evidence status changes require the trusted source verifier capability';
 END IF;
 IF NEW.evidence_id IS DISTINCT FROM OLD.evidence_id
  OR NEW.business_id IS DISTINCT FROM OLD.business_id
  OR NEW.revision_id IS DISTINCT FROM OLD.revision_id
  OR NEW.config_version IS DISTINCT FROM OLD.config_version
  OR NEW.snapshot_hash IS DISTINCT FROM OLD.snapshot_hash
  OR NEW.source_binding_id IS DISTINCT FROM OLD.source_binding_id
  OR NEW.source_system_key IS DISTINCT FROM OLD.source_system_key
  OR NEW.source_schema_version IS DISTINCT FROM OLD.source_schema_version
  OR NEW.source_field_key IS DISTINCT FROM OLD.source_field_key
  OR NEW.money_unit_profile_hash IS DISTINCT FROM OLD.money_unit_profile_hash
  OR NEW.unit_definition_id IS DISTINCT FROM OLD.unit_definition_id
  OR NEW.evidence_reference IS DISTINCT FROM OLD.evidence_reference
  OR NEW.verified_by IS DISTINCT FROM OLD.verified_by
  OR NEW.verified_at IS DISTINCT FROM OLD.verified_at THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='activation evidence binding fields are immutable';
 END IF;
 IF OLD.evidence_status<>'VERIFIED'
  OR NEW.evidence_status NOT IN ('STALE','EXPIRED','REVOKED','MISMATCH','REVIEW_REQUIRED') THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='activation evidence may only move from VERIFIED to a restrictive state';
 END IF;
 IF NEW.evidence_status='REVOKED' THEN
  NEW.revoked_at:=v_now;
  IF pg_catalog.btrim(coalesce(NEW.revoked_reason,''))='' THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='evidence revocation requires a bounded reason';
  END IF;
 ELSE
  NEW.revoked_at:=NULL;
  NEW.revoked_reason:=NULL;
 END IF;
 RETURN NEW;
END;
$function$;
CREATE TRIGGER business_config_activation_evidence_protect
BEFORE INSERT OR UPDATE OR DELETE ON crm_control.business_config_activation_evidence
FOR EACH ROW EXECUTE FUNCTION crm_control.protect_business_config_activation_evidence();

-- Replace the initial trigger body with strict per-transition field allowlists.
CREATE OR REPLACE FUNCTION crm_control.protect_business_config_revision()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_policy uuid; v_days integer; v_now timestamptz:=pg_catalog.clock_timestamp();
 v_allowed text[];
BEGIN
 IF TG_OP='DELETE' THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision history is redacted, never deleted';
 END IF;
 IF TG_OP='INSERT' THEN
  IF NEW.revision_status<>'DRAFT' THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='new Config revisions must start as DRAFT';
  END IF;
  SELECT policy_id,retention_days INTO v_policy,v_days FROM crm_control.retention_policies
  WHERE business_id=NEW.business_id AND record_class='business_config_revision_snapshot' AND policy_status='active';
  IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='active Config snapshot retention policy is missing'; END IF;
  NEW.revision_id:=pg_catalog.gen_random_uuid();
  NEW.created_by:=session_user::text; NEW.created_at:=v_now; NEW.updated_at:=v_now;
  NEW.snapshot_hash:=crm_control.business_config_snapshot_hash(NEW.config_snapshot);
  NEW.retention_policy_id:=v_policy; NEW.retention_record_class:='business_config_revision_snapshot';
  NEW.retention_terminal_at:=NULL; NEW.retention_expires_at:=NULL; NEW.retention_redacted_at:=NULL;
  NEW.validated_by:=NULL; NEW.validated_at:=NULL; NEW.approved_by:=NULL; NEW.approved_at:=NULL;
  NEW.approval_reference:=NULL; NEW.approved_snapshot_hash:=NULL;
  NEW.activated_by:=NULL; NEW.activated_at:=NULL; NEW.activation_evidence_id:=NULL; NEW.superseded_at:=NULL;
  RETURN NEW;
 END IF;

 IF pg_catalog.pg_has_role(session_user,'crm_retention_worker','MEMBER')
  AND OLD.retention_redacted_at IS NULL AND NEW.retention_redacted_at IS NOT NULL
  AND NEW.config_snapshot='{}'::jsonb
  AND (pg_catalog.to_jsonb(NEW)-ARRAY['config_snapshot','retention_redacted_at']::text[])
   =(pg_catalog.to_jsonb(OLD)-ARRAY['config_snapshot','retention_redacted_at']::text[]) THEN
  NEW.retention_redacted_at:=v_now;
  RETURN NEW;
 END IF;
 IF OLD.retention_redacted_at IS NOT NULL THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='redacted Config snapshot cannot be changed or restored';
 END IF;
 IF NEW.revision_id IS DISTINCT FROM OLD.revision_id
  OR NEW.business_id IS DISTINCT FROM OLD.business_id
  OR NEW.revision_sequence IS DISTINCT FROM OLD.revision_sequence
  OR NEW.config_version IS DISTINCT FROM OLD.config_version
  OR NEW.schema_version IS DISTINCT FROM OLD.schema_version
  OR NEW.previous_revision_id IS DISTINCT FROM OLD.previous_revision_id
  OR NEW.rollback_source_revision_id IS DISTINCT FROM OLD.rollback_source_revision_id
  OR NEW.source_system_key IS DISTINCT FROM OLD.source_system_key
  OR NEW.source_record_id IS DISTINCT FROM OLD.source_record_id
  OR NEW.legacy_source_updated_at IS DISTINCT FROM OLD.legacy_source_updated_at
  OR NEW.retention_policy_id IS DISTINCT FROM OLD.retention_policy_id
  OR NEW.retention_record_class IS DISTINCT FROM OLD.retention_record_class
  OR NEW.retention_terminal_at IS DISTINCT FROM OLD.retention_terminal_at
  OR NEW.retention_expires_at IS DISTINCT FROM OLD.retention_expires_at
  OR NEW.retention_redacted_at IS DISTINCT FROM OLD.retention_redacted_at THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision identity, provenance and retention assignment are immutable';
 END IF;

 IF OLD.revision_status='DRAFT' AND NEW.revision_status='DRAFT' THEN
  v_allowed:=ARRAY['config_snapshot','snapshot_hash','change_reason','effective_at','expires_at','updated_at'];
  IF (pg_catalog.to_jsonb(NEW)-v_allowed) IS DISTINCT FROM (pg_catalog.to_jsonb(OLD)-v_allowed) THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='only DRAFT snapshot, reason and validity window may be edited';
  END IF;
  NEW.snapshot_hash:=crm_control.business_config_snapshot_hash(NEW.config_snapshot);
  NEW.updated_at:=v_now;
  RETURN NEW;
 END IF;

 IF NEW.revision_status IS DISTINCT FROM OLD.revision_status THEN
  IF OLD.revision_status='DRAFT' AND NEW.revision_status='VALIDATED' THEN
   PERFORM crm_control.assert_platform_capability('crm_platform_admin');
   v_allowed:=ARRAY['revision_status','validated_by','validated_at','updated_at'];
   NEW.validated_by:=session_user::text; NEW.validated_at:=v_now;
  ELSIF OLD.revision_status='DRAFT' AND NEW.revision_status='CANCELLED' THEN
   PERFORM crm_control.assert_platform_capability('crm_platform_admin');
   v_allowed:=ARRAY['revision_status','retention_terminal_at','retention_expires_at','updated_at'];
  ELSIF OLD.revision_status='VALIDATED' AND NEW.revision_status='APPROVED' THEN
   PERFORM crm_control.assert_platform_capability('crm_config_approver');
   IF OLD.created_by=session_user::text OR NEW.approval_reference IS NULL OR pg_catalog.btrim(NEW.approval_reference)='' THEN
    RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='independent approval with exact evidence is required';
   END IF;
   v_allowed:=ARRAY['revision_status','approval_reference','approved_by','approved_at','approved_snapshot_hash','updated_at'];
   NEW.approved_by:=session_user::text; NEW.approved_at:=v_now; NEW.approved_snapshot_hash:=OLD.snapshot_hash;
  ELSIF OLD.revision_status='VALIDATED' AND NEW.revision_status='REJECTED' THEN
   PERFORM crm_control.assert_platform_capability('crm_config_approver');
   IF OLD.created_by=session_user::text THEN
    RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='independent rejection actor is required';
   END IF;
   v_allowed:=ARRAY['revision_status','retention_terminal_at','retention_expires_at','updated_at'];
  ELSIF OLD.revision_status='APPROVED' AND NEW.revision_status='ACTIVE' THEN
   PERFORM crm_control.assert_platform_capability('crm_config_activator');
   IF OLD.created_by=session_user::text OR OLD.approved_by=session_user::text OR NEW.activation_evidence_id IS NULL THEN
    RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='independent activation and verified source/money-unit evidence are required';
   END IF;
   v_allowed:=ARRAY['revision_status','activation_evidence_id','activated_by','activated_at','updated_at'];
   NEW.activated_by:=session_user::text; NEW.activated_at:=v_now;
  ELSIF OLD.revision_status='ACTIVE' AND NEW.revision_status='SUPERSEDED' THEN
   PERFORM crm_control.assert_platform_capability('crm_config_activator');
   v_allowed:=ARRAY['revision_status','superseded_at','retention_terminal_at','retention_expires_at','updated_at'];
   NEW.superseded_at:=v_now;
  ELSE
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='invalid Config revision state transition';
  END IF;
  IF (pg_catalog.to_jsonb(NEW)-v_allowed) IS DISTINCT FROM (pg_catalog.to_jsonb(OLD)-v_allowed) THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision lifecycle transition attempted an unauthorized field change';
  END IF;
  NEW.updated_at:=v_now;
  IF NEW.revision_status IN ('SUPERSEDED','REJECTED','CANCELLED') THEN
   SELECT retention_days INTO v_days FROM crm_control.retention_policies WHERE policy_id=OLD.retention_policy_id;
   NEW.retention_terminal_at:=v_now;
   NEW.retention_expires_at:=v_now+pg_catalog.make_interval(days=>v_days);
  END IF;
  RETURN NEW;
 END IF;
 RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision permits only DRAFT edits or a legal lifecycle transition';
END;
$function$;

CREATE FUNCTION crm_control.cancel_business_config_draft(
 p_business_id text,p_revision_id uuid,p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_revision crm_control.business_config_revisions%ROWTYPE; v_fp text; v_existing jsonb;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_platform_admin');
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','cancel','business_id',p_business_id,'revision_id',p_revision_id,'reason',p_reason
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','revision_not_found'); END IF;
 IF v_revision.revision_status<>'DRAFT' THEN
  RETURN pg_catalog.jsonb_build_object('outcome','revision_not_cancellable');
 END IF;
 UPDATE crm_control.business_config_revisions SET revision_status='CANCELLED'
 WHERE business_id=p_business_id AND revision_id=p_revision_id;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_CANCELLED',p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','cancelled','revision_id',p_revision_id)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','cancelled','revision_id',p_revision_id);
END;
$function$;

CREATE FUNCTION crm_control.reject_business_config_revision(
 p_business_id text,p_revision_id uuid,p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_revision crm_control.business_config_revisions%ROWTYPE; v_fp text; v_existing jsonb;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_config_approver');
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','reject','business_id',p_business_id,'revision_id',p_revision_id,'reason',p_reason
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','revision_not_found'); END IF;
 IF v_revision.revision_status<>'VALIDATED' THEN
  RETURN pg_catalog.jsonb_build_object('outcome','revision_not_rejectable');
 END IF;
 IF v_revision.created_by=session_user::text THEN
  RETURN pg_catalog.jsonb_build_object('outcome','independent_rejection_required');
 END IF;
 UPDATE crm_control.business_config_revisions SET revision_status='REJECTED'
 WHERE business_id=p_business_id AND revision_id=p_revision_id;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_REJECTED',p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','rejected','revision_id',p_revision_id)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','rejected','revision_id',p_revision_id);
END;
$function$;



-- Extend M005's allowlisted bounded purge API for the two Package B classes.
-- A current snapshot or any snapshot referenced by a live rollback draft / open
-- response batch is never eligible, even if an expiry timestamp is tampered with.
CREATE OR REPLACE FUNCTION crm_control.purge_business_retention(
 p_business_id text,p_record_class text,p_limit integer DEFAULT 100
)
RETURNS integer
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control,crm_runtime,crm_identity
AS $function$
DECLARE
 v_table text;
 v_set text;
 v_extra text:='';
 v_count integer;
 v_actor text:=session_user::text;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_retention_worker');
 IF p_limit IS NULL OR p_limit<1 OR p_limit>500 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='purge batch size must be 1..500';
 END IF;
 IF EXISTS(
  SELECT 1 FROM crm_control.retention_holds
  WHERE business_id=p_business_id AND record_class=p_record_class AND released_at IS NULL
 ) THEN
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
  WHEN 'business_config_revision_snapshot' THEN
   v_table:='crm_control.business_config_revisions';
   v_set:='config_snapshot=''{}''::jsonb';
   v_extra:=' AND t.revision_status IN (''SUPERSEDED'',''REJECTED'',''CANCELLED'')'
    ||' AND NOT EXISTS (SELECT 1 FROM crm_control.business_config_stream s WHERE s.business_id=t.business_id AND s.current_revision_id=t.revision_id)'
    ||' AND NOT EXISTS (SELECT 1 FROM crm_control.business_config_revisions d WHERE d.business_id=t.business_id AND d.rollback_source_revision_id=t.revision_id AND d.revision_status IN (''DRAFT'',''VALIDATED'',''APPROVED''))'
    ||' AND NOT EXISTS (SELECT 1 FROM crm_runtime.response_batches b WHERE b.config_revision_id=t.revision_id AND b.batch_status IN (''pending'',''claimed'',''processing'',''retry''))';
  WHEN 'business_config_revision_audit' THEN
   v_table:='crm_control.business_config_revision_audit';
   v_set:='event_metadata=''{}''::jsonb';
  ELSE
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='record class is not enabled for Business purge';
 END CASE;

 EXECUTE pg_catalog.format(
  'WITH picked AS (SELECT t.ctid FROM %s t WHERE t.business_id=$1 AND t.retention_record_class=$2 AND t.retention_expires_at<=pg_catalog.clock_timestamp() AND t.retention_redacted_at IS NULL %s ORDER BY t.retention_expires_at LIMIT $3 FOR UPDATE OF t SKIP LOCKED) UPDATE %s t SET %s,retention_redacted_at=pg_catalog.clock_timestamp() FROM picked WHERE t.ctid=picked.ctid',
  v_table,v_extra,v_table,v_set
 ) USING p_business_id,p_record_class,p_limit;

 GET DIAGNOSTICS v_count=ROW_COUNT;
 INSERT INTO crm_control.retention_purge_operations(
  business_id,purged_record_class,records_redacted,actor_principal,operation_metadata
 ) VALUES(
  p_business_id,p_record_class,v_count,v_actor,
  pg_catalog.jsonb_build_object('batch_limit',p_limit,'migration','006_phase1_business_config_revision_engine')
 );
 RETURN v_count;
END;
$function$;

-- Restrict all storage to owner/definer functions. The three operator/runtime
-- capability groups receive only exact API signatures; no direct table access.
REVOKE ALL ON TABLE
 crm_control.business_config_domain_catalog,
 crm_control.business_config_domain_schema_catalog,
 crm_control.business_config_revisions,
 crm_control.business_config_stream,
 crm_control.business_config_activation_evidence,
 crm_control.business_config_revision_audit
 FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_source_verifier,crm_retention_worker;

REVOKE ALL ON FUNCTION crm_control.business_config_snapshot_hash(jsonb) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.business_config_text_hash(text) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.validate_business_config_snapshot(jsonb) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.protect_business_config_revision() FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.protect_business_config_revision_audit() FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.protect_business_config_stream() FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.protect_business_config_activation_evidence() FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.find_business_config_request(text,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.record_business_config_audit(text,uuid,text,text,text,text,jsonb) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;

REVOKE ALL ON FUNCTION crm_control.create_business_config_draft(text,uuid,jsonb,text,text,timestamptz,timestamptz) FROM PUBLIC,crm_runtime,crm_migrator,crm_config_approver,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.update_business_config_draft(text,uuid,jsonb,text,text,timestamptz,timestamptz) FROM PUBLIC,crm_runtime,crm_migrator,crm_config_approver,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.validate_business_config_draft(text,uuid,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_config_approver,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.cancel_business_config_draft(text,uuid,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_config_approver,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.reject_business_config_revision(text,uuid,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.approve_business_config_revision(text,uuid,text,text,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.activate_business_config_revision(text,uuid,uuid,text,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver;
REVOKE ALL ON FUNCTION crm_control.create_business_config_rollback_draft(text,uuid,uuid,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_config_approver,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.pin_current_config_to_response_batch(uuid,text,bigint) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.read_pinned_config_for_response_batch(uuid,text,bigint) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator;

GRANT USAGE ON SCHEMA crm_control TO crm_platform_admin,crm_config_approver,crm_config_activator,crm_runtime;
GRANT EXECUTE ON FUNCTION crm_control.create_business_config_draft(text,uuid,jsonb,text,text,timestamptz,timestamptz) TO crm_platform_admin;
GRANT EXECUTE ON FUNCTION crm_control.update_business_config_draft(text,uuid,jsonb,text,text,timestamptz,timestamptz) TO crm_platform_admin;
GRANT EXECUTE ON FUNCTION crm_control.validate_business_config_draft(text,uuid,text,text) TO crm_platform_admin;
GRANT EXECUTE ON FUNCTION crm_control.cancel_business_config_draft(text,uuid,text,text) TO crm_platform_admin;
GRANT EXECUTE ON FUNCTION crm_control.reject_business_config_revision(text,uuid,text,text) TO crm_config_approver;
GRANT EXECUTE ON FUNCTION crm_control.approve_business_config_revision(text,uuid,text,text,text,text) TO crm_config_approver;
GRANT EXECUTE ON FUNCTION crm_control.activate_business_config_revision(text,uuid,uuid,text,text,text) TO crm_config_activator;
GRANT EXECUTE ON FUNCTION crm_control.create_business_config_rollback_draft(text,uuid,uuid,text,text) TO crm_platform_admin;
GRANT EXECUTE ON FUNCTION crm_control.pin_current_config_to_response_batch(uuid,text,bigint) TO crm_runtime;
GRANT EXECUTE ON FUNCTION crm_control.read_pinned_config_for_response_batch(uuid,text,bigint) TO crm_runtime;

INSERT INTO crm_control.schema_migrations(migration_id,description,checksum_sha256)
VALUES(
 '006_phase1_business_config_revision_engine',
 'Add immutable Business Config revision ledger, guarded lifecycle APIs and retention classes',
 '0000000000000000000000000000000000000000000000000000000000000000'
);

COMMIT;

   OR pg_catalog.length(v_unit->>'factor_to_base')>48
   OR pg_catalog.jsonb_typeof(v_unit->'amount_precision') IS DISTINCT FROM 'number'
   OR (v_unit->>'amount_precision') !~ '^(0|[1-9]|1[0-2])$'
   OR pg_catalog.jsonb_object_length(v_unit)<>8 THEN
   RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','money_unit_profile_schema_invalid');
  END IF;
 END IF;

 RETURN pg_catalog.jsonb_build_object('outcome','valid','schema_version','business-config/v1');
END;
$function$;

CREATE FUNCTION crm_control.protect_business_config_revision()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_policy uuid; v_days integer; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 IF TG_OP='DELETE' THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision history is redacted, never deleted';
 END IF;
 IF TG_OP='INSERT' THEN
  IF NEW.revision_status<>'DRAFT' THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='new Config revisions must start as DRAFT';
  END IF;
  SELECT policy_id,retention_days INTO v_policy,v_days FROM crm_control.retention_policies
  WHERE business_id=NEW.business_id AND record_class='business_config_revision_snapshot' AND policy_status='active';
  IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='active Config snapshot retention policy is missing'; END IF;
  NEW.revision_id:=pg_catalog.gen_random_uuid();
  NEW.created_by:=session_user::text;
  NEW.created_at:=v_now;
  NEW.updated_at:=v_now;
  NEW.snapshot_hash:=crm_control.business_config_snapshot_hash(NEW.config_snapshot);
  NEW.retention_policy_id:=v_policy;
  NEW.retention_record_class:='business_config_revision_snapshot';
  NEW.retention_terminal_at:=NULL;
  NEW.retention_expires_at:=NULL;
  NEW.retention_redacted_at:=NULL;
  NEW.validated_by:=NULL; NEW.validated_at:=NULL;
  NEW.approved_by:=NULL; NEW.approved_at:=NULL; NEW.approval_reference:=NULL;
  NEW.approved_snapshot_hash:=NULL;
  NEW.activated_by:=NULL; NEW.activated_at:=NULL; NEW.activation_evidence_id:=NULL;
  NEW.superseded_at:=NULL;
  RETURN NEW;
 END IF;

 -- Only crm_retention_worker may perform the exact bounded snapshot redaction.
 IF pg_catalog.pg_has_role(session_user,'crm_retention_worker','MEMBER')
  AND OLD.retention_redacted_at IS NULL AND NEW.retention_redacted_at IS NOT NULL
  AND NEW.config_snapshot='{}'::jsonb
  AND (pg_catalog.to_jsonb(NEW)-ARRAY['config_snapshot','retention_redacted_at']::text[])
      =(pg_catalog.to_jsonb(OLD)-ARRAY['config_snapshot','retention_redacted_at']::text[]) THEN
  NEW.retention_redacted_at:=v_now;
  RETURN NEW;
 END IF;
 IF OLD.retention_redacted_at IS NOT NULL THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='redacted Config snapshot cannot be changed or restored';
 END IF;
 IF NEW.revision_id IS DISTINCT FROM OLD.revision_id
  OR NEW.business_id IS DISTINCT FROM OLD.business_id
  OR NEW.revision_sequence IS DISTINCT FROM OLD.revision_sequence
  OR NEW.config_version IS DISTINCT FROM OLD.config_version
  OR NEW.schema_version IS DISTINCT FROM OLD.schema_version
  OR NEW.previous_revision_id IS DISTINCT FROM OLD.previous_revision_id
  OR NEW.rollback_source_revision_id IS DISTINCT FROM OLD.rollback_source_revision_id
  OR NEW.source_system_key IS DISTINCT FROM OLD.source_system_key
  OR NEW.source_record_id IS DISTINCT FROM OLD.source_record_id
  OR NEW.legacy_source_updated_at IS DISTINCT FROM OLD.legacy_source_updated_at
  OR NEW.retention_policy_id IS DISTINCT FROM OLD.retention_policy_id
  OR NEW.retention_record_class IS DISTINCT FROM OLD.retention_record_class
  OR NEW.retention_terminal_at IS DISTINCT FROM OLD.retention_terminal_at
  OR NEW.retention_expires_at IS DISTINCT FROM OLD.retention_expires_at
  OR NEW.retention_redacted_at IS DISTINCT FROM OLD.retention_redacted_at THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision identity, provenance and retention assignment are immutable';
 END IF;

 IF OLD.revision_status='DRAFT' AND NEW.revision_status='DRAFT' THEN
  IF (pg_catalog.to_jsonb(NEW)-ARRAY['config_snapshot','snapshot_hash','change_reason','effective_at','expires_at','updated_at']::text[])
    IS DISTINCT FROM
     (pg_catalog.to_jsonb(OLD)-ARRAY['config_snapshot','snapshot_hash','change_reason','effective_at','expires_at','updated_at']::text[]) THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='only DRAFT snapshot, reason and validity window may be edited';
  END IF;
  NEW.snapshot_hash:=crm_control.business_config_snapshot_hash(NEW.config_snapshot);
  NEW.updated_at:=v_now;
  RETURN NEW;
 END IF;

 IF NEW.revision_status IS DISTINCT FROM OLD.revision_status THEN
  IF NOT (
   (OLD.revision_status='DRAFT' AND NEW.revision_status IN ('VALIDATED','CANCELLED'))
   OR (OLD.revision_status='VALIDATED' AND NEW.revision_status IN ('APPROVED','REJECTED'))
   OR (OLD.revision_status='APPROVED' AND NEW.revision_status='ACTIVE')
   OR (OLD.revision_status='ACTIVE' AND NEW.revision_status='SUPERSEDED')
  ) THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='invalid Config revision state transition';
  END IF;
  IF NEW.config_snapshot IS DISTINCT FROM OLD.config_snapshot OR NEW.snapshot_hash IS DISTINCT FROM OLD.snapshot_hash THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='validated Config snapshot is immutable';
  END IF;
  NEW.updated_at:=v_now;
  CASE NEW.revision_status
   WHEN 'VALIDATED' THEN
    PERFORM crm_control.assert_platform_capability('crm_platform_admin');
    NEW.validated_by:=session_user::text; NEW.validated_at:=v_now;
   WHEN 'CANCELLED' THEN
    PERFORM crm_control.assert_platform_capability('crm_platform_admin');
   WHEN 'REJECTED' THEN
    PERFORM crm_control.assert_platform_capability('crm_config_approver');
   WHEN 'APPROVED' THEN
    PERFORM crm_control.assert_platform_capability('crm_config_approver');
    IF NEW.approval_reference IS NULL OR pg_catalog.btrim(NEW.approval_reference)='' THEN
     RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='approval evidence reference is required';
    END IF;
    NEW.approved_by:=session_user::text; NEW.approved_at:=v_now;
    NEW.approved_snapshot_hash:=OLD.snapshot_hash;
   WHEN 'ACTIVE' THEN
    PERFORM crm_control.assert_platform_capability('crm_config_activator');
    NEW.activated_by:=session_user::text; NEW.activated_at:=v_now;
    IF NEW.activation_evidence_id IS NULL THEN
     RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='verified C1/D activation evidence is required';
    END IF;
   WHEN 'SUPERSEDED' THEN
    PERFORM crm_control.assert_platform_capability('crm_config_activator');
    NEW.superseded_at:=v_now;
  END CASE;
  IF NEW.revision_status IN ('SUPERSEDED','REJECTED','CANCELLED') THEN
   SELECT retention_days INTO v_days FROM crm_control.retention_policies WHERE policy_id=OLD.retention_policy_id;
   NEW.retention_terminal_at:=v_now;
   NEW.retention_expires_at:=v_now+pg_catalog.make_interval(days=>v_days);
  END IF;
  RETURN NEW;
 END IF;
 RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision permits only DRAFT edits or a legal lifecycle transition';
END;
$function$;

CREATE TRIGGER business_config_revision_protect
BEFORE INSERT OR UPDATE OR DELETE ON crm_control.business_config_revisions
FOR EACH ROW EXECUTE FUNCTION crm_control.protect_business_config_revision();

CREATE FUNCTION crm_control.protect_business_config_revision_audit()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_policy uuid; v_days integer; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 IF TG_OP='DELETE' THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config audit rows are redacted, never deleted'; END IF;
 IF TG_OP='UPDATE' THEN
  IF pg_catalog.pg_has_role(session_user,'crm_retention_worker','MEMBER')
   AND OLD.retention_redacted_at IS NULL AND NEW.retention_redacted_at IS NOT NULL
   AND NEW.event_metadata='{}'::jsonb
   AND (pg_catalog.to_jsonb(NEW)-ARRAY['event_metadata','retention_redacted_at']::text[])
     =(pg_catalog.to_jsonb(OLD)-ARRAY['event_metadata','retention_redacted_at']::text[]) THEN
   NEW.retention_redacted_at:=v_now;
   RETURN NEW;
  END IF;
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config audit events are immutable except for bounded retention redaction';
 END IF;
 SELECT policy_id,retention_days INTO v_policy,v_days FROM crm_control.retention_policies
 WHERE business_id=NEW.business_id AND record_class='business_config_revision_audit' AND policy_status='active';
 IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='active Config audit retention policy is missing'; END IF;
 NEW.actor_principal:=session_user::text;
 NEW.occurred_at:=v_now;
 NEW.retention_policy_id:=v_policy;
 NEW.retention_record_class:='business_config_revision_audit';
 NEW.retention_expires_at:=v_now+pg_catalog.make_interval(days=>v_days);
 NEW.retention_redacted_at:=NULL;
 RETURN NEW;
END;
$function$;
CREATE TRIGGER business_config_revision_audit_protect
BEFORE INSERT OR UPDATE OR DELETE ON crm_control.business_config_revision_audit
FOR EACH ROW EXECUTE FUNCTION crm_control.protect_business_config_revision_audit();

CREATE FUNCTION crm_control.protect_business_config_stream()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_status text; v_business text;
BEGIN
 IF TG_OP='DELETE' THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config stream identity cannot be deleted'; END IF;
 IF TG_OP='INSERT' THEN
  PERFORM crm_control.assert_platform_capability('crm_platform_admin');
  IF NEW.current_revision_id IS NOT NULL OR NEW.next_revision_sequence<>1 OR NEW.pointer_version<>0 THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='new Config stream must have an empty pointer and initial sequence';
  END IF;
  NEW.updated_at:=pg_catalog.clock_timestamp();
  RETURN NEW;
 END IF;
 IF NEW.business_id IS DISTINCT FROM OLD.business_id THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config stream Business_ID is immutable';
 END IF;
 IF NEW.next_revision_sequence<>OLD.next_revision_sequence THEN
  PERFORM crm_control.assert_platform_capability('crm_platform_admin');
  IF NEW.next_revision_sequence<>OLD.next_revision_sequence+1
   OR NEW.current_revision_id IS DISTINCT FROM OLD.current_revision_id
   OR NEW.pointer_version<>OLD.pointer_version THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision sequence may advance by exactly one without changing pointer';
  END IF;
 ELSIF NEW.current_revision_id IS DISTINCT FROM OLD.current_revision_id THEN
  PERFORM crm_control.assert_platform_capability('crm_config_activator');
  IF NEW.pointer_version<>OLD.pointer_version+1
   OR NEW.next_revision_sequence<>OLD.next_revision_sequence THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config pointer requires exact CAS version increment';
  END IF;
  IF NEW.current_revision_id IS NOT NULL THEN
   SELECT revision_status,business_id INTO v_status,v_business
   FROM crm_control.business_config_revisions WHERE revision_id=NEW.current_revision_id;
   IF NOT FOUND OR v_status<>'ACTIVE' OR v_business<>NEW.business_id THEN
    RAISE EXCEPTION USING ERRCODE='23514',MESSAGE='current Config pointer must reference an ACTIVE same-Business revision';
   END IF;
  END IF;
 ELSE
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config stream update has no permitted state change';
 END IF;
 NEW.updated_at:=pg_catalog.clock_timestamp();
 RETURN NEW;
END;
$function$;
CREATE TRIGGER business_config_stream_protect
BEFORE INSERT OR UPDATE OR DELETE ON crm_control.business_config_stream
FOR EACH ROW EXECUTE FUNCTION crm_control.protect_business_config_stream();



CREATE FUNCTION crm_control.find_business_config_request(
 p_business_id text,p_idempotency_key text,p_request_fingerprint text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_event crm_control.business_config_revision_audit%ROWTYPE;
BEGIN
 -- Serialize equal Business/idempotency-key requests before checking the audit ledger.
 PERFORM pg_catalog.pg_advisory_xact_lock(
  pg_catalog.hashtext(p_business_id),pg_catalog.hashtext(p_idempotency_key)
 );
 SELECT * INTO v_event FROM crm_control.business_config_revision_audit
 WHERE business_id=p_business_id AND idempotency_key=p_idempotency_key
 ORDER BY occurred_at,event_id LIMIT 1;
 IF NOT FOUND THEN RETURN NULL; END IF;
 IF v_event.request_fingerprint<>p_request_fingerprint THEN
  RETURN pg_catalog.jsonb_build_object('outcome','idempotency_conflict');
 END IF;
 RETURN v_event.event_metadata;
END;
$function$;

CREATE FUNCTION crm_control.record_business_config_audit(
 p_business_id text,p_revision_id uuid,p_event_type text,p_idempotency_key text,
 p_request_fingerprint text,p_reason text,p_metadata jsonb
)
RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_id uuid;
BEGIN
 INSERT INTO crm_control.business_config_revision_audit(
  business_id,revision_id,event_type,idempotency_key,request_fingerprint,
  actor_principal,reason,event_metadata
 ) VALUES(
  p_business_id,p_revision_id,p_event_type,p_idempotency_key,p_request_fingerprint,
  session_user::text,p_reason,coalesce(p_metadata,'{}'::jsonb)
 ) RETURNING event_id INTO v_id;
 RETURN v_id;
END;
$function$;

CREATE FUNCTION crm_control.create_business_config_draft(
 p_business_id text,p_expected_current_revision_id uuid,p_snapshot jsonb,
 p_change_reason text,p_idempotency_key text,p_effective_at timestamptz,p_expires_at timestamptz
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE
 v_business_status text; v_stream crm_control.business_config_stream%ROWTYPE;
 v_revision uuid; v_sequence bigint; v_version text; v_fp text; v_existing jsonb;
 v_hash text; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_platform_admin');
 IF pg_catalog.btrim(coalesce(p_business_id,''))='' OR p_snapshot IS NULL
  OR pg_catalog.jsonb_typeof(p_snapshot)<>'object'
  OR pg_catalog.btrim(coalesce(p_change_reason,''))='' OR pg_catalog.length(p_change_reason)>500
  OR pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR (p_expires_at IS NOT NULL AND p_effective_at IS NOT NULL AND p_expires_at<=p_effective_at) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='Config draft inputs are missing or outside their bounded contract';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','create_draft','business_id',p_business_id,'expected_current_revision_id',p_expected_current_revision_id,
  'snapshot',p_snapshot,'change_reason',p_change_reason,'effective_at',p_effective_at,'expires_at',p_expires_at
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;

 SELECT business_status INTO v_business_status FROM crm_control.business_registry
 WHERE business_id=p_business_id FOR SHARE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','business_not_found'); END IF;
 IF v_business_status IN ('OFFBOARDING','TERMINATED') THEN
  RETURN pg_catalog.jsonb_build_object('outcome','business_not_eligible');
 END IF;
 INSERT INTO crm_control.business_config_stream(business_id)
 VALUES(p_business_id) ON CONFLICT(business_id) DO NOTHING;
 SELECT * INTO v_stream FROM crm_control.business_config_stream
 WHERE business_id=p_business_id FOR UPDATE;
 IF v_stream.current_revision_id IS DISTINCT FROM p_expected_current_revision_id THEN
  PERFORM crm_control.record_business_config_audit(
   p_business_id,NULL,'CONFIG_DRAFT_CREATE_BLOCKED',p_idempotency_key,v_fp,p_change_reason,
   pg_catalog.jsonb_build_object('outcome','version_conflict',
    'current_revision_id',v_stream.current_revision_id,'pointer_version',v_stream.pointer_version)
  );
  RETURN pg_catalog.jsonb_build_object('outcome','version_conflict',
   'current_revision_id',v_stream.current_revision_id,'pointer_version',v_stream.pointer_version);
 END IF;
 v_sequence:=v_stream.next_revision_sequence;
 v_version:='r'||v_sequence::text;
 UPDATE crm_control.business_config_stream
 SET next_revision_sequence=next_revision_sequence+1
 WHERE business_id=p_business_id;
 INSERT INTO crm_control.business_config_revisions(
  business_id,revision_sequence,config_version,revision_status,schema_version,
  config_snapshot,snapshot_hash,previous_revision_id,change_reason,effective_at,expires_at,
  retention_policy_id
 ) VALUES(
  p_business_id,v_sequence,v_version,'DRAFT','business-config/v1',
  p_snapshot,'0',v_stream.current_revision_id,p_change_reason,coalesce(p_effective_at,v_now),p_expires_at,
  (SELECT policy_id FROM crm_control.retention_policies
   WHERE business_id=p_business_id AND record_class='business_config_revision_snapshot' AND policy_status='active')
 ) RETURNING revision_id,snapshot_hash INTO v_revision,v_hash;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,v_revision,'CONFIG_DRAFT_CREATED',p_idempotency_key,v_fp,p_change_reason,
  pg_catalog.jsonb_build_object('outcome','draft_created','revision_id',v_revision,
   'config_version',v_version,'revision_sequence',v_sequence,'snapshot_hash',v_hash)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','draft_created','revision_id',v_revision,
  'config_version',v_version,'revision_sequence',v_sequence,'snapshot_hash',v_hash);
END;
$function$;

CREATE FUNCTION crm_control.update_business_config_draft(
 p_business_id text,p_revision_id uuid,p_snapshot jsonb,p_change_reason text,
 p_idempotency_key text,p_effective_at timestamptz,p_expires_at timestamptz
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_revision crm_control.business_config_revisions%ROWTYPE;
 v_fp text; v_existing jsonb; v_hash text;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_platform_admin');
 IF p_snapshot IS NULL OR pg_catalog.jsonb_typeof(p_snapshot)<>'object'
  OR pg_catalog.btrim(coalesce(p_change_reason,''))='' OR pg_catalog.length(p_change_reason)>500
  OR pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR (p_expires_at IS NOT NULL AND p_effective_at IS NOT NULL AND p_expires_at<=p_effective_at) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='Config draft update inputs are invalid';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','update_draft','business_id',p_business_id,'revision_id',p_revision_id,
  'snapshot',p_snapshot,'change_reason',p_change_reason,'effective_at',p_effective_at,'expires_at',p_expires_at
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','revision_not_found'); END IF;
 IF v_revision.revision_status<>'DRAFT' OR v_revision.retention_redacted_at IS NOT NULL THEN
  RETURN pg_catalog.jsonb_build_object('outcome','draft_not_editable','revision_status',v_revision.revision_status);
 END IF;
 UPDATE crm_control.business_config_revisions
 SET config_snapshot=p_snapshot,change_reason=p_change_reason,
  effective_at=coalesce(p_effective_at,effective_at),expires_at=p_expires_at
 WHERE revision_id=p_revision_id AND business_id=p_business_id
 RETURNING snapshot_hash INTO v_hash;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_DRAFT_UPDATED',p_idempotency_key,v_fp,p_change_reason,
  pg_catalog.jsonb_build_object('outcome','draft_updated','revision_id',p_revision_id,'snapshot_hash',v_hash)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','draft_updated','revision_id',p_revision_id,'snapshot_hash',v_hash);
END;
$function$;

CREATE FUNCTION crm_control.validate_business_config_draft(
 p_business_id text,p_revision_id uuid,p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_revision crm_control.business_config_revisions%ROWTYPE;
 v_fp text; v_existing jsonb; v_result jsonb;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_platform_admin');
 IF pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR pg_catalog.btrim(coalesce(p_reason,''))='' OR pg_catalog.length(p_reason)>500 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='validation idempotency key and reason are required';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','validate_draft','business_id',p_business_id,'revision_id',p_revision_id
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','revision_not_found'); END IF;
 IF v_revision.revision_status<>'DRAFT' OR v_revision.retention_redacted_at IS NOT NULL THEN
  RETURN pg_catalog.jsonb_build_object('outcome','draft_not_validatable','revision_status',v_revision.revision_status);
 END IF;
 v_result:=crm_control.validate_business_config_snapshot(v_revision.config_snapshot);
 IF v_result->>'outcome'<>'valid' THEN
  PERFORM crm_control.record_business_config_audit(
   p_business_id,p_revision_id,'CONFIG_VALIDATION_FAILED',p_idempotency_key,v_fp,p_reason,
   pg_catalog.jsonb_build_object('outcome',v_result->>'outcome','error_code',v_result->>'error_code',
    'feature',v_result->>'feature','field',v_result->>'field','domain',v_result->>'domain')
  );
  RETURN v_result||pg_catalog.jsonb_build_object('revision_id',p_revision_id);
 END IF;
 UPDATE crm_control.business_config_revisions SET revision_status='VALIDATED'
 WHERE business_id=p_business_id AND revision_id=p_revision_id;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_VALIDATED',p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','validated','revision_id',p_revision_id,
   'snapshot_hash',v_revision.snapshot_hash,'schema_version',v_revision.schema_version)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','validated','revision_id',p_revision_id,
  'snapshot_hash',v_revision.snapshot_hash,'schema_version',v_revision.schema_version);
END;
$function$;

CREATE FUNCTION crm_control.approve_business_config_revision(
 p_business_id text,p_revision_id uuid,p_expected_snapshot_hash text,
 p_approval_reference text,p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_revision crm_control.business_config_revisions%ROWTYPE;
 v_fp text; v_existing jsonb;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_config_approver');
 IF pg_catalog.btrim(coalesce(p_expected_snapshot_hash,'')) !~ '^[0-9a-f]{64}$'
  OR pg_catalog.btrim(coalesce(p_approval_reference,''))='' OR pg_catalog.length(p_approval_reference)>500
  OR pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR pg_catalog.btrim(coalesce(p_reason,''))='' OR pg_catalog.length(p_reason)>500 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='Config approval inputs are invalid';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','approve','business_id',p_business_id,'revision_id',p_revision_id,
  'snapshot_hash',p_expected_snapshot_hash,'approval_reference',p_approval_reference
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','revision_not_found'); END IF;
 IF v_revision.revision_status<>'VALIDATED' THEN
  RETURN pg_catalog.jsonb_build_object('outcome','revision_not_approvable','revision_status',v_revision.revision_status);
 END IF;
 IF v_revision.snapshot_hash<>p_expected_snapshot_hash THEN
  RETURN pg_catalog.jsonb_build_object('outcome','snapshot_hash_conflict');
 END IF;
 IF v_revision.created_by=session_user::text THEN
  RETURN pg_catalog.jsonb_build_object('outcome','independent_approval_required');
 END IF;
 UPDATE crm_control.business_config_revisions
 SET revision_status='APPROVED',approval_reference=p_approval_reference
 WHERE business_id=p_business_id AND revision_id=p_revision_id;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_APPROVED',p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','approved','revision_id',p_revision_id,
   'snapshot_hash',p_expected_snapshot_hash,'approval_reference',p_approval_reference)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','approved','revision_id',p_revision_id,
  'snapshot_hash',p_expected_snapshot_hash);
END;
$function$;

CREATE FUNCTION crm_control.activate_business_config_revision(
 p_business_id text,p_revision_id uuid,p_expected_current_revision_id uuid,
 p_expected_snapshot_hash text,p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE
 v_business_status text; v_stream crm_control.business_config_stream%ROWTYPE;
 v_revision crm_control.business_config_revisions%ROWTYPE;
 v_previous crm_control.business_config_revisions%ROWTYPE;
 v_evidence crm_control.business_config_activation_evidence%ROWTYPE;
 v_unit_text text; v_validation jsonb; v_fp text; v_existing jsonb; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_config_activator');
 IF pg_catalog.btrim(coalesce(p_expected_snapshot_hash,'')) !~ '^[0-9a-f]{64}$'
  OR pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR pg_catalog.btrim(coalesce(p_reason,''))='' OR pg_catalog.length(p_reason)>500 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='Config activation inputs are invalid';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','activate','business_id',p_business_id,'revision_id',p_revision_id,
  'expected_current_revision_id',p_expected_current_revision_id,'snapshot_hash',p_expected_snapshot_hash
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;

 SELECT business_status INTO v_business_status FROM crm_control.business_registry
 WHERE business_id=p_business_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','business_not_found'); END IF;
 IF v_business_status<>'ACTIVE' THEN RETURN pg_catalog.jsonb_build_object('outcome','business_not_active'); END IF;
 SELECT * INTO v_stream FROM crm_control.business_config_stream
 WHERE business_id=p_business_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','config_stream_not_found'); END IF;
 IF v_stream.current_revision_id IS DISTINCT FROM p_expected_current_revision_id THEN
  RETURN pg_catalog.jsonb_build_object('outcome','version_conflict',
   'current_revision_id',v_stream.current_revision_id,'pointer_version',v_stream.pointer_version);
 END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','revision_not_found'); END IF;
 IF v_revision.revision_status<>'APPROVED' THEN
  RETURN pg_catalog.jsonb_build_object('outcome','revision_not_approved','revision_status',v_revision.revision_status);
 END IF;
 IF v_revision.previous_revision_id IS DISTINCT FROM p_expected_current_revision_id THEN
  RETURN pg_catalog.jsonb_build_object('outcome','version_conflict','reason','draft_previous_revision_mismatch');
 END IF;
 IF v_revision.snapshot_hash<>p_expected_snapshot_hash
  OR v_revision.approved_snapshot_hash IS DISTINCT FROM p_expected_snapshot_hash THEN
  RETURN pg_catalog.jsonb_build_object('outcome','snapshot_hash_conflict');
 END IF;
 IF v_revision.created_by=session_user::text OR v_revision.approved_by=session_user::text THEN
  RETURN pg_catalog.jsonb_build_object('outcome','independent_activation_required');
 END IF;
 IF v_revision.effective_at>v_now OR (v_revision.expires_at IS NOT NULL AND v_revision.expires_at<=v_now) THEN
  RETURN pg_catalog.jsonb_build_object('outcome','revision_outside_effective_window');
 END IF;
 v_validation:=crm_control.validate_business_config_snapshot(v_revision.config_snapshot);
 IF v_validation->>'outcome'<>'valid' THEN
  RETURN pg_catalog.jsonb_build_object('outcome','activation_blocked_invalid_snapshot','validation',v_validation);
 END IF;
 v_unit_text:=v_revision.config_snapshot->>'price_currency_unit';
 IF v_unit_text IS NULL THEN
  RETURN pg_catalog.jsonb_build_object('outcome','activation_blocked_money_unit_not_verified');
 END IF;
 SELECT * INTO v_evidence FROM crm_control.business_config_activation_evidence
 WHERE business_id=p_business_id AND revision_id=p_revision_id
  AND config_version=v_revision.config_version
  AND snapshot_hash=v_revision.snapshot_hash
  AND money_unit_profile_hash=crm_control.business_config_text_hash(v_unit_text)
  AND evidence_status='VERIFIED'
  AND (valid_until IS NULL OR valid_until>v_now)
  AND revoked_at IS NULL
 ORDER BY verified_at DESC,evidence_id
 LIMIT 1
 FOR SHARE;
 IF NOT FOUND THEN
  RETURN pg_catalog.jsonb_build_object('outcome','activation_blocked_source_or_money_unit_evidence_missing_or_mismatched');
 END IF;

 IF v_stream.current_revision_id IS NOT NULL THEN
  SELECT * INTO v_previous FROM crm_control.business_config_revisions
  WHERE business_id=p_business_id AND revision_id=v_stream.current_revision_id FOR UPDATE;
  IF NOT FOUND OR v_previous.revision_status<>'ACTIVE' THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config stream pointer does not reference the expected ACTIVE revision';
  END IF;
  UPDATE crm_control.business_config_revisions SET revision_status='SUPERSEDED'
  WHERE business_id=p_business_id AND revision_id=v_previous.revision_id;
 END IF;
 UPDATE crm_control.business_config_revisions
 SET revision_status='ACTIVE',activation_evidence_id=v_evidence.evidence_id
 WHERE business_id=p_business_id AND revision_id=p_revision_id;
 UPDATE crm_control.business_config_stream
 SET current_revision_id=p_revision_id,pointer_version=pointer_version+1
 WHERE business_id=p_business_id;

 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_ACTIVATED',p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','activated','revision_id',p_revision_id,
   'config_version',v_revision.config_version,'snapshot_hash',v_revision.snapshot_hash,
   'activation_evidence_id',v_evidence.evidence_id,'pointer_version',v_stream.pointer_version+1)
 );
 IF v_stream.current_revision_id IS NOT NULL THEN
  PERFORM crm_control.record_business_config_audit(
   p_business_id,v_stream.current_revision_id,'CONFIG_SUPERSEDED',p_idempotency_key,v_fp,p_reason,
   pg_catalog.jsonb_build_object('outcome','superseded','revision_id',v_stream.current_revision_id,
    'replaced_by_revision_id',p_revision_id)
  );
 END IF;
 RETURN pg_catalog.jsonb_build_object('outcome','activated','revision_id',p_revision_id,
  'config_version',v_revision.config_version,'snapshot_hash',v_revision.snapshot_hash,
  'activation_evidence_id',v_evidence.evidence_id,'pointer_version',v_stream.pointer_version+1);
END;
$function$;

CREATE FUNCTION crm_control.create_business_config_rollback_draft(
 p_business_id text,p_source_revision_id uuid,p_expected_current_revision_id uuid,
 p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_source crm_control.business_config_revisions%ROWTYPE;
 v_stream crm_control.business_config_stream%ROWTYPE; v_sequence bigint; v_version text;
 v_revision uuid; v_hash text; v_fp text; v_existing jsonb;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_platform_admin');
 IF pg_catalog.btrim(coalesce(p_business_id,''))='' OR p_source_revision_id IS NULL
  OR pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR pg_catalog.btrim(coalesce(p_reason,''))='' OR pg_catalog.length(p_reason)>500 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='rollback draft inputs are invalid';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','rollback_draft','business_id',p_business_id,'source_revision_id',p_source_revision_id,
  'expected_current_revision_id',p_expected_current_revision_id,'reason',p_reason
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 INSERT INTO crm_control.business_config_stream(business_id)
 VALUES(p_business_id) ON CONFLICT(business_id) DO NOTHING;
 SELECT * INTO v_stream FROM crm_control.business_config_stream WHERE business_id=p_business_id FOR UPDATE;
 IF v_stream.current_revision_id IS DISTINCT FROM p_expected_current_revision_id THEN
  PERFORM crm_control.record_business_config_audit(
   p_business_id,NULL,'CONFIG_ROLLBACK_DRAFT_BLOCKED',p_idempotency_key,v_fp,p_reason,
   pg_catalog.jsonb_build_object('outcome','version_conflict','current_revision_id',v_stream.current_revision_id)
  );
  RETURN pg_catalog.jsonb_build_object('outcome','version_conflict','current_revision_id',v_stream.current_revision_id);
 END IF;
 SELECT * INTO v_source FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_source_revision_id FOR SHARE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','rollback_source_not_found'); END IF;
 IF v_source.revision_status<>'SUPERSEDED' OR v_source.retention_redacted_at IS NOT NULL
  OR v_source.config_snapshot='{}'::jsonb THEN
  RETURN pg_catalog.jsonb_build_object('outcome','rollback_source_not_eligible');
 END IF;
 v_sequence:=v_stream.next_revision_sequence; v_version:='r'||v_sequence::text;
 UPDATE crm_control.business_config_stream SET next_revision_sequence=next_revision_sequence+1
 WHERE business_id=p_business_id;
 INSERT INTO crm_control.business_config_revisions(
  business_id,revision_sequence,config_version,revision_status,schema_version,
  config_snapshot,snapshot_hash,previous_revision_id,rollback_source_revision_id,
  change_reason,effective_at,retention_policy_id
 ) VALUES(
  p_business_id,v_sequence,v_version,'DRAFT',v_source.schema_version,
  v_source.config_snapshot,'0',v_stream.current_revision_id,p_source_revision_id,
  p_reason,pg_catalog.clock_timestamp(),
  (SELECT policy_id FROM crm_control.retention_policies
   WHERE business_id=p_business_id AND record_class='business_config_revision_snapshot' AND policy_status='active')
 ) RETURNING revision_id,snapshot_hash INTO v_revision,v_hash;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,v_revision,'CONFIG_ROLLBACK_DRAFT_CREATED',p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','rollback_draft_created','revision_id',v_revision,
   'rollback_source_revision_id',p_source_revision_id,'config_version',v_version,'snapshot_hash',v_hash)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','rollback_draft_created','revision_id',v_revision,
  'rollback_source_revision_id',p_source_revision_id,'config_version',v_version,'snapshot_hash',v_hash);
END;
$function$;

CREATE FUNCTION crm_control.pin_current_config_to_response_batch(
 p_response_batch_id uuid,p_worker_id text,p_lease_generation bigint
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control,crm_runtime
AS $function$
DECLARE v_batch crm_runtime.response_batches%ROWTYPE; v_stream crm_control.business_config_stream%ROWTYPE;
 v_revision crm_control.business_config_revisions%ROWTYPE; v_evidence crm_control.business_config_activation_evidence%ROWTYPE;
 v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_runtime');
 IF p_response_batch_id IS NULL OR pg_catalog.btrim(coalesce(p_worker_id,''))=''
  OR p_lease_generation IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='response batch lease context is required';
 END IF;
 SELECT * INTO v_batch FROM crm_runtime.response_batches
 WHERE response_batch_id=p_response_batch_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','batch_not_found'); END IF;
 IF v_batch.batch_status NOT IN ('claimed','processing') OR v_batch.worker_id<>p_worker_id
  OR v_batch.lease_generation<>p_lease_generation THEN
  RETURN pg_catalog.jsonb_build_object('outcome','batch_lease_mismatch');
 END IF;
 IF v_batch.config_revision_id IS NOT NULL THEN
  RETURN pg_catalog.jsonb_build_object('outcome','already_pinned','revision_id',v_batch.config_revision_id);
 END IF;
 SELECT * INTO v_stream FROM crm_control.business_config_stream
 WHERE business_id=v_batch.business_id FOR SHARE;
 IF NOT FOUND OR v_stream.current_revision_id IS NULL THEN
  RETURN pg_catalog.jsonb_build_object('outcome','config_not_configured');
 END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=v_batch.business_id AND revision_id=v_stream.current_revision_id;
 IF NOT FOUND OR v_revision.revision_status<>'ACTIVE'
  OR v_revision.retention_redacted_at IS NOT NULL
  OR v_revision.effective_at>v_now OR (v_revision.expires_at IS NOT NULL AND v_revision.expires_at<=v_now) THEN
  RETURN pg_catalog.jsonb_build_object('outcome','current_config_not_usable');
 END IF;
 SELECT * INTO v_evidence FROM crm_control.business_config_activation_evidence
 WHERE evidence_id=v_revision.activation_evidence_id AND business_id=v_batch.business_id
  AND evidence_status='VERIFIED' AND revoked_at IS NULL AND (valid_until IS NULL OR valid_until>v_now)
  AND config_version=v_revision.config_version
  AND snapshot_hash=v_revision.snapshot_hash
  AND money_unit_profile_hash=crm_control.business_config_text_hash(v_revision.config_snapshot->>'price_currency_unit');
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','activation_evidence_not_usable'); END IF;
 UPDATE crm_runtime.response_batches SET config_revision_id=v_revision.revision_id
 WHERE response_batch_id=p_response_batch_id AND config_revision_id IS NULL;
 RETURN pg_catalog.jsonb_build_object('outcome','pinned','revision_id',v_revision.revision_id,
  'config_version',v_revision.config_version,'snapshot_hash',v_revision.snapshot_hash);
END;
$function$;

CREATE FUNCTION crm_control.read_pinned_config_for_response_batch(
 p_response_batch_id uuid,p_worker_id text,p_lease_generation bigint
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control,crm_runtime
AS $function$
DECLARE v_batch crm_runtime.response_batches%ROWTYPE; v_revision crm_control.business_config_revisions%ROWTYPE;
 v_evidence crm_control.business_config_activation_evidence%ROWTYPE;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_runtime');
 SELECT * INTO v_batch FROM crm_runtime.response_batches
 WHERE response_batch_id=p_response_batch_id;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','batch_not_found'); END IF;
 IF v_batch.batch_status NOT IN ('claimed','processing') OR v_batch.worker_id<>p_worker_id
  OR v_batch.lease_generation<>p_lease_generation THEN
  RETURN pg_catalog.jsonb_build_object('outcome','batch_lease_mismatch');
 END IF;
 IF v_batch.config_revision_id IS NULL THEN RETURN pg_catalog.jsonb_build_object('outcome','config_not_pinned'); END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=v_batch.business_id AND revision_id=v_batch.config_revision_id;
 IF NOT FOUND OR v_revision.retention_redacted_at IS NOT NULL
  OR v_revision.revision_status NOT IN ('ACTIVE','SUPERSEDED') THEN
  RETURN pg_catalog.jsonb_build_object('outcome','pinned_config_not_available');
 END IF;
 SELECT * INTO v_evidence FROM crm_control.business_config_activation_evidence
 WHERE evidence_id=v_revision.activation_evidence_id AND business_id=v_batch.business_id
  AND evidence_status='VERIFIED' AND revoked_at IS NULL AND (valid_until IS NULL OR valid_until>pg_catalog.clock_timestamp())
  AND config_version=v_revision.config_version
  AND snapshot_hash=v_revision.snapshot_hash
  AND money_unit_profile_hash=crm_control.business_config_text_hash(v_revision.config_snapshot->>'price_currency_unit');
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','pinned_config_evidence_not_usable'); END IF;
 RETURN pg_catalog.jsonb_build_object('outcome','pinned','revision_id',v_revision.revision_id,
  'config_version',v_revision.config_version,'schema_version',v_revision.schema_version,
  'snapshot_hash',v_revision.snapshot_hash,'config_snapshot',v_revision.config_snapshot);
END;
$function$;



-- Re-verification creates a new evidence row; old evidence remains auditable/revocable.
ALTER TABLE crm_control.business_config_activation_evidence
 DROP CONSTRAINT business_config_activation_evidence_business_id_revision_id_key;
CREATE INDEX business_config_activation_evidence_revision_idx
 ON crm_control.business_config_activation_evidence(business_id,revision_id,evidence_status,verified_at DESC);

CREATE FUNCTION crm_control.protect_business_config_activation_evidence()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_revision crm_control.business_config_revisions%ROWTYPE;
 v_validation jsonb; v_unit_text text; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 IF TG_OP='DELETE' THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config activation evidence is retained and revoked, never deleted';
 END IF;
 IF TG_OP='INSERT' THEN
  PERFORM crm_control.assert_platform_capability('crm_source_verifier');
  SELECT * INTO v_revision FROM crm_control.business_config_revisions
  WHERE business_id=NEW.business_id AND revision_id=NEW.revision_id FOR SHARE;
  IF NOT FOUND OR v_revision.revision_status NOT IN ('VALIDATED','APPROVED')
   OR v_revision.retention_redacted_at IS NOT NULL
   OR v_revision.config_version<>NEW.config_version
   OR v_revision.snapshot_hash<>NEW.snapshot_hash THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='activation evidence must bind the exact validated Config revision and hash';
  END IF;
  v_validation:=crm_control.validate_business_config_snapshot(v_revision.config_snapshot);
  IF v_validation->>'outcome'<>'valid' THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='activation evidence cannot bind an invalid Config snapshot';
  END IF;
  v_unit_text:=v_revision.config_snapshot->>'price_currency_unit';
  IF v_unit_text IS NULL OR crm_control.business_config_text_hash(v_unit_text)<>NEW.money_unit_profile_hash THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Money Unit Profile hash does not match the exact Config snapshot value';
  END IF;
  IF NEW.evidence_status<>'VERIFIED' OR NEW.revoked_at IS NOT NULL THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='new activation evidence must enter as VERIFIED with no revocation';
  END IF;
  NEW.verified_by:=session_user::text;
  NEW.verified_at:=v_now;
  RETURN NEW;
 END IF;
 IF NOT pg_catalog.pg_has_role(session_user,'crm_source_verifier','MEMBER') THEN
  RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='Config evidence status changes require the trusted source verifier capability';
 END IF;
 IF NEW.evidence_id IS DISTINCT FROM OLD.evidence_id
  OR NEW.business_id IS DISTINCT FROM OLD.business_id
  OR NEW.revision_id IS DISTINCT FROM OLD.revision_id
  OR NEW.config_version IS DISTINCT FROM OLD.config_version
  OR NEW.snapshot_hash IS DISTINCT FROM OLD.snapshot_hash
  OR NEW.source_binding_id IS DISTINCT FROM OLD.source_binding_id
  OR NEW.source_system_key IS DISTINCT FROM OLD.source_system_key
  OR NEW.source_schema_version IS DISTINCT FROM OLD.source_schema_version
  OR NEW.source_field_key IS DISTINCT FROM OLD.source_field_key
  OR NEW.money_unit_profile_hash IS DISTINCT FROM OLD.money_unit_profile_hash
  OR NEW.unit_definition_id IS DISTINCT FROM OLD.unit_definition_id
  OR NEW.evidence_reference IS DISTINCT FROM OLD.evidence_reference
  OR NEW.verified_by IS DISTINCT FROM OLD.verified_by
  OR NEW.verified_at IS DISTINCT FROM OLD.verified_at THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='activation evidence binding fields are immutable';
 END IF;
 IF OLD.evidence_status<>'VERIFIED'
  OR NEW.evidence_status NOT IN ('STALE','EXPIRED','REVOKED','MISMATCH','REVIEW_REQUIRED') THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='activation evidence may only move from VERIFIED to a restrictive state';
 END IF;
 IF NEW.evidence_status='REVOKED' THEN
  NEW.revoked_at:=v_now;
  IF pg_catalog.btrim(coalesce(NEW.revoked_reason,''))='' THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='evidence revocation requires a bounded reason';
  END IF;
 ELSE
  NEW.revoked_at:=NULL;
  NEW.revoked_reason:=NULL;
 END IF;
 RETURN NEW;
END;
$function$;
CREATE TRIGGER business_config_activation_evidence_protect
BEFORE INSERT OR UPDATE OR DELETE ON crm_control.business_config_activation_evidence
FOR EACH ROW EXECUTE FUNCTION crm_control.protect_business_config_activation_evidence();

-- Replace the initial trigger body with strict per-transition field allowlists.
CREATE OR REPLACE FUNCTION crm_control.protect_business_config_revision()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_policy uuid; v_days integer; v_now timestamptz:=pg_catalog.clock_timestamp();
 v_allowed text[];
BEGIN
 IF TG_OP='DELETE' THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision history is redacted, never deleted';
 END IF;
 IF TG_OP='INSERT' THEN
  IF NEW.revision_status<>'DRAFT' THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='new Config revisions must start as DRAFT';
  END IF;
  SELECT policy_id,retention_days INTO v_policy,v_days FROM crm_control.retention_policies
  WHERE business_id=NEW.business_id AND record_class='business_config_revision_snapshot' AND policy_status='active';
  IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='active Config snapshot retention policy is missing'; END IF;
  NEW.revision_id:=pg_catalog.gen_random_uuid();
  NEW.created_by:=session_user::text; NEW.created_at:=v_now; NEW.updated_at:=v_now;
  NEW.snapshot_hash:=crm_control.business_config_snapshot_hash(NEW.config_snapshot);
  NEW.retention_policy_id:=v_policy; NEW.retention_record_class:='business_config_revision_snapshot';
  NEW.retention_terminal_at:=NULL; NEW.retention_expires_at:=NULL; NEW.retention_redacted_at:=NULL;
  NEW.validated_by:=NULL; NEW.validated_at:=NULL; NEW.approved_by:=NULL; NEW.approved_at:=NULL;
  NEW.approval_reference:=NULL; NEW.approved_snapshot_hash:=NULL;
  NEW.activated_by:=NULL; NEW.activated_at:=NULL; NEW.activation_evidence_id:=NULL; NEW.superseded_at:=NULL;
  RETURN NEW;
 END IF;

 IF pg_catalog.pg_has_role(session_user,'crm_retention_worker','MEMBER')
  AND OLD.retention_redacted_at IS NULL AND NEW.retention_redacted_at IS NOT NULL
  AND NEW.config_snapshot='{}'::jsonb
  AND (pg_catalog.to_jsonb(NEW)-ARRAY['config_snapshot','retention_redacted_at']::text[])
   =(pg_catalog.to_jsonb(OLD)-ARRAY['config_snapshot','retention_redacted_at']::text[]) THEN
  NEW.retention_redacted_at:=v_now;
  RETURN NEW;
 END IF;
 IF OLD.retention_redacted_at IS NOT NULL THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='redacted Config snapshot cannot be changed or restored';
 END IF;
 IF NEW.revision_id IS DISTINCT FROM OLD.revision_id
  OR NEW.business_id IS DISTINCT FROM OLD.business_id
  OR NEW.revision_sequence IS DISTINCT FROM OLD.revision_sequence
  OR NEW.config_version IS DISTINCT FROM OLD.config_version
  OR NEW.schema_version IS DISTINCT FROM OLD.schema_version
  OR NEW.previous_revision_id IS DISTINCT FROM OLD.previous_revision_id
  OR NEW.rollback_source_revision_id IS DISTINCT FROM OLD.rollback_source_revision_id
  OR NEW.source_system_key IS DISTINCT FROM OLD.source_system_key
  OR NEW.source_record_id IS DISTINCT FROM OLD.source_record_id
  OR NEW.legacy_source_updated_at IS DISTINCT FROM OLD.legacy_source_updated_at
  OR NEW.retention_policy_id IS DISTINCT FROM OLD.retention_policy_id
  OR NEW.retention_record_class IS DISTINCT FROM OLD.retention_record_class
  OR NEW.retention_terminal_at IS DISTINCT FROM OLD.retention_terminal_at
  OR NEW.retention_expires_at IS DISTINCT FROM OLD.retention_expires_at
  OR NEW.retention_redacted_at IS DISTINCT FROM OLD.retention_redacted_at THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision identity, provenance and retention assignment are immutable';
 END IF;

 IF OLD.revision_status='DRAFT' AND NEW.revision_status='DRAFT' THEN
  v_allowed:=ARRAY['config_snapshot','snapshot_hash','change_reason','effective_at','expires_at','updated_at'];
  IF (pg_catalog.to_jsonb(NEW)-v_allowed) IS DISTINCT FROM (pg_catalog.to_jsonb(OLD)-v_allowed) THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='only DRAFT snapshot, reason and validity window may be edited';
  END IF;
  NEW.snapshot_hash:=crm_control.business_config_snapshot_hash(NEW.config_snapshot);
  NEW.updated_at:=v_now;
  RETURN NEW;
 END IF;

 IF NEW.revision_status IS DISTINCT FROM OLD.revision_status THEN
  IF OLD.revision_status='DRAFT' AND NEW.revision_status='VALIDATED' THEN
   PERFORM crm_control.assert_platform_capability('crm_platform_admin');
   v_allowed:=ARRAY['revision_status','validated_by','validated_at','updated_at'];
   NEW.validated_by:=session_user::text; NEW.validated_at:=v_now;
  ELSIF OLD.revision_status='DRAFT' AND NEW.revision_status='CANCELLED' THEN
   PERFORM crm_control.assert_platform_capability('crm_platform_admin');
   v_allowed:=ARRAY['revision_status','retention_terminal_at','retention_expires_at','updated_at'];
  ELSIF OLD.revision_status='VALIDATED' AND NEW.revision_status='APPROVED' THEN
   PERFORM crm_control.assert_platform_capability('crm_config_approver');
   IF OLD.created_by=session_user::text OR NEW.approval_reference IS NULL OR pg_catalog.btrim(NEW.approval_reference)='' THEN
    RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='independent approval with exact evidence is required';
   END IF;
   v_allowed:=ARRAY['revision_status','approval_reference','approved_by','approved_at','approved_snapshot_hash','updated_at'];
   NEW.approved_by:=session_user::text; NEW.approved_at:=v_now; NEW.approved_snapshot_hash:=OLD.snapshot_hash;
  ELSIF OLD.revision_status='VALIDATED' AND NEW.revision_status='REJECTED' THEN
   PERFORM crm_control.assert_platform_capability('crm_config_approver');
   IF OLD.created_by=session_user::text THEN
    RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='independent rejection actor is required';
   END IF;
   v_allowed:=ARRAY['revision_status','retention_terminal_at','retention_expires_at','updated_at'];
  ELSIF OLD.revision_status='APPROVED' AND NEW.revision_status='ACTIVE' THEN
   PERFORM crm_control.assert_platform_capability('crm_config_activator');
   IF OLD.created_by=session_user::text OR OLD.approved_by=session_user::text OR NEW.activation_evidence_id IS NULL THEN
    RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='independent activation and verified source/money-unit evidence are required';
   END IF;
   v_allowed:=ARRAY['revision_status','activation_evidence_id','activated_by','activated_at','updated_at'];
   NEW.activated_by:=session_user::text; NEW.activated_at:=v_now;
  ELSIF OLD.revision_status='ACTIVE' AND NEW.revision_status='SUPERSEDED' THEN
   PERFORM crm_control.assert_platform_capability('crm_config_activator');
   v_allowed:=ARRAY['revision_status','superseded_at','retention_terminal_at','retention_expires_at','updated_at'];
   NEW.superseded_at:=v_now;
  ELSE
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='invalid Config revision state transition';
  END IF;
  IF (pg_catalog.to_jsonb(NEW)-v_allowed) IS DISTINCT FROM (pg_catalog.to_jsonb(OLD)-v_allowed) THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision lifecycle transition attempted an unauthorized field change';
  END IF;
  NEW.updated_at:=v_now;
  IF NEW.revision_status IN ('SUPERSEDED','REJECTED','CANCELLED') THEN
   SELECT retention_days INTO v_days FROM crm_control.retention_policies WHERE policy_id=OLD.retention_policy_id;
   NEW.retention_terminal_at:=v_now;
   NEW.retention_expires_at:=v_now+pg_catalog.make_interval(days=>v_days);
  END IF;
  RETURN NEW;
 END IF;
 RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision permits only DRAFT edits or a legal lifecycle transition';
END;
$function$;

CREATE FUNCTION crm_control.cancel_business_config_draft(
 p_business_id text,p_revision_id uuid,p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_revision crm_control.business_config_revisions%ROWTYPE; v_fp text; v_existing jsonb;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_platform_admin');
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','cancel','business_id',p_business_id,'revision_id',p_revision_id,'reason',p_reason
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','revision_not_found'); END IF;
 IF v_revision.revision_status<>'DRAFT' THEN
  RETURN pg_catalog.jsonb_build_object('outcome','revision_not_cancellable');
 END IF;
 UPDATE crm_control.business_config_revisions SET revision_status='CANCELLED'
 WHERE business_id=p_business_id AND revision_id=p_revision_id;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_CANCELLED',p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','cancelled','revision_id',p_revision_id)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','cancelled','revision_id',p_revision_id);
END;
$function$;

CREATE FUNCTION crm_control.reject_business_config_revision(
 p_business_id text,p_revision_id uuid,p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_revision crm_control.business_config_revisions%ROWTYPE; v_fp text; v_existing jsonb;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_config_approver');
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','reject','business_id',p_business_id,'revision_id',p_revision_id,'reason',p_reason
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','revision_not_found'); END IF;
 IF v_revision.revision_status<>'VALIDATED' THEN
  RETURN pg_catalog.jsonb_build_object('outcome','revision_not_rejectable');
 END IF;
 IF v_revision.created_by=session_user::text THEN
  RETURN pg_catalog.jsonb_build_object('outcome','independent_rejection_required');
 END IF;
 UPDATE crm_control.business_config_revisions SET revision_status='REJECTED'
 WHERE business_id=p_business_id AND revision_id=p_revision_id;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_REJECTED',p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','rejected','revision_id',p_revision_id)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','rejected','revision_id',p_revision_id);
END;
$function$;



-- Extend M005's allowlisted bounded purge API for the two Package B classes.
-- A current snapshot or any snapshot referenced by a live rollback draft / open
-- response batch is never eligible, even if an expiry timestamp is tampered with.
CREATE OR REPLACE FUNCTION crm_control.purge_business_retention(
 p_business_id text,p_record_class text,p_limit integer DEFAULT 100
)
RETURNS integer
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control,crm_runtime,crm_identity
AS $function$
DECLARE
 v_table text;
 v_set text;
 v_extra text:='';
 v_count integer;
 v_actor text:=session_user::text;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_retention_worker');
 IF p_limit IS NULL OR p_limit<1 OR p_limit>500 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='purge batch size must be 1..500';
 END IF;
 IF EXISTS(
  SELECT 1 FROM crm_control.retention_holds
  WHERE business_id=p_business_id AND record_class=p_record_class AND released_at IS NULL
 ) THEN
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
  WHEN 'business_config_revision_snapshot' THEN
   v_table:='crm_control.business_config_revisions';
   v_set:='config_snapshot=''{}''::jsonb';
   v_extra:=' AND t.revision_status IN (''SUPERSEDED'',''REJECTED'',''CANCELLED'')'
    ||' AND NOT EXISTS (SELECT 1 FROM crm_control.business_config_stream s WHERE s.business_id=t.business_id AND s.current_revision_id=t.revision_id)'
    ||' AND NOT EXISTS (SELECT 1 FROM crm_control.business_config_revisions d WHERE d.business_id=t.business_id AND d.rollback_source_revision_id=t.revision_id AND d.revision_status IN (''DRAFT'',''VALIDATED'',''APPROVED''))'
    ||' AND NOT EXISTS (SELECT 1 FROM crm_runtime.response_batches b WHERE b.config_revision_id=t.revision_id AND b.batch_status IN (''pending'',''claimed'',''processing'',''retry''))';
  WHEN 'business_config_revision_audit' THEN
   v_table:='crm_control.business_config_revision_audit';
   v_set:='event_metadata=''{}''::jsonb';
  ELSE
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='record class is not enabled for Business purge';
 END CASE;

 EXECUTE pg_catalog.format(
  'WITH picked AS (SELECT t.ctid FROM %s t WHERE t.business_id=$1 AND t.retention_record_class=$2 AND t.retention_expires_at<=pg_catalog.clock_timestamp() AND t.retention_redacted_at IS NULL %s ORDER BY t.retention_expires_at LIMIT $3 FOR UPDATE OF t SKIP LOCKED) UPDATE %s t SET %s,retention_redacted_at=pg_catalog.clock_timestamp() FROM picked WHERE t.ctid=picked.ctid',
  v_table,v_extra,v_table,v_set
 ) USING p_business_id,p_record_class,p_limit;

 GET DIAGNOSTICS v_count=ROW_COUNT;
 INSERT INTO crm_control.retention_purge_operations(
  business_id,purged_record_class,records_redacted,actor_principal,operation_metadata
 ) VALUES(
  p_business_id,p_record_class,v_count,v_actor,
  pg_catalog.jsonb_build_object('batch_limit',p_limit,'migration','006_phase1_business_config_revision_engine')
 );
 RETURN v_count;
END;
$function$;

-- Restrict all storage to owner/definer functions. The three operator/runtime
-- capability groups receive only exact API signatures; no direct table access.
REVOKE ALL ON TABLE
 crm_control.business_config_domain_catalog,
 crm_control.business_config_domain_schema_catalog,
 crm_control.business_config_revisions,
 crm_control.business_config_stream,
 crm_control.business_config_activation_evidence,
 crm_control.business_config_revision_audit
 FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_source_verifier,crm_retention_worker;

REVOKE ALL ON FUNCTION crm_control.business_config_snapshot_hash(jsonb) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.business_config_text_hash(text) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.validate_business_config_snapshot(jsonb) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.protect_business_config_revision() FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.protect_business_config_revision_audit() FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.protect_business_config_stream() FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.protect_business_config_activation_evidence() FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.find_business_config_request(text,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.record_business_config_audit(text,uuid,text,text,text,text,jsonb) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;

REVOKE ALL ON FUNCTION crm_control.create_business_config_draft(text,uuid,jsonb,text,text,timestamptz,timestamptz) FROM PUBLIC,crm_runtime,crm_migrator,crm_config_approver,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.update_business_config_draft(text,uuid,jsonb,text,text,timestamptz,timestamptz) FROM PUBLIC,crm_runtime,crm_migrator,crm_config_approver,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.validate_business_config_draft(text,uuid,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_config_approver,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.cancel_business_config_draft(text,uuid,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_config_approver,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.reject_business_config_revision(text,uuid,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.approve_business_config_revision(text,uuid,text,text,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.activate_business_config_revision(text,uuid,uuid,text,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver;
REVOKE ALL ON FUNCTION crm_control.create_business_config_rollback_draft(text,uuid,uuid,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_config_approver,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.pin_current_config_to_response_batch(uuid,text,bigint) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.read_pinned_config_for_response_batch(uuid,text,bigint) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator;

GRANT USAGE ON SCHEMA crm_control TO crm_platform_admin,crm_config_approver,crm_config_activator,crm_runtime;
GRANT EXECUTE ON FUNCTION crm_control.create_business_config_draft(text,uuid,jsonb,text,text,timestamptz,timestamptz) TO crm_platform_admin;
GRANT EXECUTE ON FUNCTION crm_control.update_business_config_draft(text,uuid,jsonb,text,text,timestamptz,timestamptz) TO crm_platform_admin;
GRANT EXECUTE ON FUNCTION crm_control.validate_business_config_draft(text,uuid,text,text) TO crm_platform_admin;
GRANT EXECUTE ON FUNCTION crm_control.cancel_business_config_draft(text,uuid,text,text) TO crm_platform_admin;
GRANT EXECUTE ON FUNCTION crm_control.reject_business_config_revision(text,uuid,text,text) TO crm_config_approver;
GRANT EXECUTE ON FUNCTION crm_control.approve_business_config_revision(text,uuid,text,text,text,text) TO crm_config_approver;
GRANT EXECUTE ON FUNCTION crm_control.activate_business_config_revision(text,uuid,uuid,text,text,text) TO crm_config_activator;
GRANT EXECUTE ON FUNCTION crm_control.create_business_config_rollback_draft(text,uuid,uuid,text,text) TO crm_platform_admin;
GRANT EXECUTE ON FUNCTION crm_control.pin_current_config_to_response_batch(uuid,text,bigint) TO crm_runtime;
GRANT EXECUTE ON FUNCTION crm_control.read_pinned_config_for_response_batch(uuid,text,bigint) TO crm_runtime;

INSERT INTO crm_control.schema_migrations(migration_id,description,checksum_sha256)
VALUES(
 '006_phase1_business_config_revision_engine',
 'Add immutable Business Config revision ledger, guarded lifecycle APIs and retention classes',
 '0000000000000000000000000000000000000000000000000000000000000000'
);

COMMIT;

    OR pg_catalog.length(v_entry->>'source_type')>64
    OR pg_catalog.length(v_entry->>'source_name')>128
    OR (v_entry->>'source_name') ~ '://|[?&]' THEN
    RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','data_source_alias_invalid','alias',v_alias);
   END IF;
  END LOOP;
 END IF;

 FOREACH v_key IN ARRAY ARRAY['business_policies_json','field_mappings_json','relation_rules_json'] LOOP
  IF p_snapshot ? v_key AND pg_catalog.jsonb_typeof(p_snapshot->v_key)<>'null' THEN
   RETURN pg_catalog.jsonb_build_object('outcome','unsupported_feature','feature',v_key);
  END IF;
 END LOOP;

 IF p_snapshot ? 'price_currency_unit' AND pg_catalog.jsonb_typeof(p_snapshot->'price_currency_unit')<>'null' THEN
  IF pg_catalog.jsonb_typeof(p_snapshot->'price_currency_unit')<>'string'
   OR pg_catalog.length(p_snapshot->>'price_currency_unit')>4096
   OR pg_catalog.btrim(p_snapshot->>'price_currency_unit')='' THEN
   RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','money_unit_serialization_invalid');
  END IF;
  BEGIN
   v_unit:=(p_snapshot->>'price_currency_unit')::jsonb;
  EXCEPTION WHEN others THEN
   RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','money_unit_json_invalid');
  END;
  IF pg_catalog.jsonb_typeof(v_unit)<>'object'
   OR v_unit->>'schema' IS DISTINCT FROM 'money-unit/v1'
   OR pg_catalog.jsonb_typeof(v_unit->'profile_version')<>'number'
   OR (v_unit->>'profile_version') !~ '^[1-9][0-9]*$'
   OR pg_catalog.jsonb_typeof(v_unit->'currency_code')<>'string'
   OR (v_unit->>'currency_code') !~ '^[A-Z]{3}$'
   OR pg_catalog.jsonb_typeof(v_unit->'unit_definition_id')<>'string'
   OR pg_catalog.btrim(v_unit->>'unit_definition_id')=''
   OR pg_catalog.jsonb_typeof(v_unit->'source_denomination')<>'string'
   OR pg_catalog.btrim(v_unit->>'source_denomination')=''
   OR pg_catalog.jsonb_typeof(v_unit->'base_unit')<>'string'
   OR pg_catalog.btrim(v_unit->>'base_unit')=''
   OR pg_catalog.jsonb_typeof(v_unit->'factor_to_base')<>'string'
   OR (v_unit->>'factor_to_base') !~ '^[0-9]+([.][0-9]+)?$'
   OR pg_catalog.jsonb_typeof(v_unit->'amount_precision')<>'number'
   OR (v_unit->>'amount_precision') !~ '^(0|[1-9]|1[0-2])$'
   OR pg_catalog.jsonb_object_length(v_unit)<>8 THEN
   RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','money_unit_profile_schema_invalid');
  END IF;
 END IF;

 RETURN pg_catalog.jsonb_build_object('outcome','valid','schema_version','business-config/v1');
END;
$function$;

CREATE FUNCTION crm_control.protect_business_config_revision()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_policy uuid; v_days integer; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 IF TG_OP='DELETE' THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision history is redacted, never deleted';
 END IF;
 IF TG_OP='INSERT' THEN
  IF NEW.revision_status<>'DRAFT' THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='new Config revisions must start as DRAFT';
  END IF;
  SELECT policy_id,retention_days INTO v_policy,v_days FROM crm_control.retention_policies
  WHERE business_id=NEW.business_id AND record_class='business_config_revision_snapshot' AND policy_status='active';
  IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='active Config snapshot retention policy is missing'; END IF;
  NEW.revision_id:=pg_catalog.gen_random_uuid();
  NEW.created_by:=session_user::text;
  NEW.created_at:=v_now;
  NEW.updated_at:=v_now;
  NEW.snapshot_hash:=crm_control.business_config_snapshot_hash(NEW.config_snapshot);
  NEW.retention_policy_id:=v_policy;
  NEW.retention_record_class:='business_config_revision_snapshot';
  NEW.retention_terminal_at:=NULL;
  NEW.retention_expires_at:=NULL;
  NEW.retention_redacted_at:=NULL;
  NEW.validated_by:=NULL; NEW.validated_at:=NULL;
  NEW.approved_by:=NULL; NEW.approved_at:=NULL; NEW.approval_reference:=NULL;
  NEW.approved_snapshot_hash:=NULL;
  NEW.activated_by:=NULL; NEW.activated_at:=NULL; NEW.activation_evidence_id:=NULL;
  NEW.superseded_at:=NULL;
  RETURN NEW;
 END IF;

 -- Only crm_retention_worker may perform the exact bounded snapshot redaction.
 IF pg_catalog.pg_has_role(session_user,'crm_retention_worker','MEMBER')
  AND OLD.retention_redacted_at IS NULL AND NEW.retention_redacted_at IS NOT NULL
  AND NEW.config_snapshot='{}'::jsonb
  AND (pg_catalog.to_jsonb(NEW)-ARRAY['config_snapshot','retention_redacted_at']::text[])
      =(pg_catalog.to_jsonb(OLD)-ARRAY['config_snapshot','retention_redacted_at']::text[]) THEN
  NEW.retention_redacted_at:=v_now;
  RETURN NEW;
 END IF;
 IF OLD.retention_redacted_at IS NOT NULL THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='redacted Config snapshot cannot be changed or restored';
 END IF;
 IF NEW.revision_id IS DISTINCT FROM OLD.revision_id
  OR NEW.business_id IS DISTINCT FROM OLD.business_id
  OR NEW.revision_sequence IS DISTINCT FROM OLD.revision_sequence
  OR NEW.config_version IS DISTINCT FROM OLD.config_version
  OR NEW.schema_version IS DISTINCT FROM OLD.schema_version
  OR NEW.previous_revision_id IS DISTINCT FROM OLD.previous_revision_id
  OR NEW.rollback_source_revision_id IS DISTINCT FROM OLD.rollback_source_revision_id
  OR NEW.source_system_key IS DISTINCT FROM OLD.source_system_key
  OR NEW.source_record_id IS DISTINCT FROM OLD.source_record_id
  OR NEW.legacy_source_updated_at IS DISTINCT FROM OLD.legacy_source_updated_at
  OR NEW.retention_policy_id IS DISTINCT FROM OLD.retention_policy_id
  OR NEW.retention_record_class IS DISTINCT FROM OLD.retention_record_class
  OR NEW.retention_terminal_at IS DISTINCT FROM OLD.retention_terminal_at
  OR NEW.retention_expires_at IS DISTINCT FROM OLD.retention_expires_at
  OR NEW.retention_redacted_at IS DISTINCT FROM OLD.retention_redacted_at THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision identity, provenance and retention assignment are immutable';
 END IF;

 IF OLD.revision_status='DRAFT' AND NEW.revision_status='DRAFT' THEN
  IF (pg_catalog.to_jsonb(NEW)-ARRAY['config_snapshot','snapshot_hash','change_reason','effective_at','expires_at','updated_at']::text[])
    IS DISTINCT FROM
     (pg_catalog.to_jsonb(OLD)-ARRAY['config_snapshot','snapshot_hash','change_reason','effective_at','expires_at','updated_at']::text[]) THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='only DRAFT snapshot, reason and validity window may be edited';
  END IF;
  NEW.snapshot_hash:=crm_control.business_config_snapshot_hash(NEW.config_snapshot);
  NEW.updated_at:=v_now;
  RETURN NEW;
 END IF;

 IF NEW.revision_status IS DISTINCT FROM OLD.revision_status THEN
  IF NOT (
   (OLD.revision_status='DRAFT' AND NEW.revision_status IN ('VALIDATED','CANCELLED'))
   OR (OLD.revision_status='VALIDATED' AND NEW.revision_status IN ('APPROVED','REJECTED'))
   OR (OLD.revision_status='APPROVED' AND NEW.revision_status='ACTIVE')
   OR (OLD.revision_status='ACTIVE' AND NEW.revision_status='SUPERSEDED')
  ) THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='invalid Config revision state transition';
  END IF;
  IF NEW.config_snapshot IS DISTINCT FROM OLD.config_snapshot OR NEW.snapshot_hash IS DISTINCT FROM OLD.snapshot_hash THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='validated Config snapshot is immutable';
  END IF;
  NEW.updated_at:=v_now;
  CASE NEW.revision_status
   WHEN 'VALIDATED' THEN
    PERFORM crm_control.assert_platform_capability('crm_platform_admin');
    NEW.validated_by:=session_user::text; NEW.validated_at:=v_now;
   WHEN 'CANCELLED' THEN
    PERFORM crm_control.assert_platform_capability('crm_platform_admin');
   WHEN 'REJECTED' THEN
    PERFORM crm_control.assert_platform_capability('crm_config_approver');
   WHEN 'APPROVED' THEN
    PERFORM crm_control.assert_platform_capability('crm_config_approver');
    IF NEW.approval_reference IS NULL OR pg_catalog.btrim(NEW.approval_reference)='' THEN
     RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='approval evidence reference is required';
    END IF;
    NEW.approved_by:=session_user::text; NEW.approved_at:=v_now;
    NEW.approved_snapshot_hash:=OLD.snapshot_hash;
   WHEN 'ACTIVE' THEN
    PERFORM crm_control.assert_platform_capability('crm_config_activator');
    NEW.activated_by:=session_user::text; NEW.activated_at:=v_now;
    IF NEW.activation_evidence_id IS NULL THEN
     RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='verified C1/D activation evidence is required';
    END IF;
   WHEN 'SUPERSEDED' THEN
    PERFORM crm_control.assert_platform_capability('crm_config_activator');
    NEW.superseded_at:=v_now;
  END CASE;
  IF NEW.revision_status IN ('SUPERSEDED','REJECTED','CANCELLED') THEN
   SELECT retention_days INTO v_days FROM crm_control.retention_policies WHERE policy_id=OLD.retention_policy_id;
   NEW.retention_terminal_at:=v_now;
   NEW.retention_expires_at:=v_now+pg_catalog.make_interval(days=>v_days);
  END IF;
  RETURN NEW;
 END IF;
 RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision permits only DRAFT edits or a legal lifecycle transition';
END;
$function$;

CREATE TRIGGER business_config_revision_protect
BEFORE INSERT OR UPDATE OR DELETE ON crm_control.business_config_revisions
FOR EACH ROW EXECUTE FUNCTION crm_control.protect_business_config_revision();

CREATE FUNCTION crm_control.protect_business_config_revision_audit()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_policy uuid; v_days integer; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 IF TG_OP='DELETE' THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config audit rows are redacted, never deleted'; END IF;
 IF TG_OP='UPDATE' THEN
  IF pg_catalog.pg_has_role(session_user,'crm_retention_worker','MEMBER')
   AND OLD.retention_redacted_at IS NULL AND NEW.retention_redacted_at IS NOT NULL
   AND NEW.event_metadata='{}'::jsonb
   AND (pg_catalog.to_jsonb(NEW)-ARRAY['event_metadata','retention_redacted_at']::text[])
     =(pg_catalog.to_jsonb(OLD)-ARRAY['event_metadata','retention_redacted_at']::text[]) THEN
   NEW.retention_redacted_at:=v_now;
   RETURN NEW;
  END IF;
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config audit events are immutable except for bounded retention redaction';
 END IF;
 SELECT policy_id,retention_days INTO v_policy,v_days FROM crm_control.retention_policies
 WHERE business_id=NEW.business_id AND record_class='business_config_revision_audit' AND policy_status='active';
 IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='active Config audit retention policy is missing'; END IF;
 NEW.actor_principal:=session_user::text;
 NEW.occurred_at:=v_now;
 NEW.retention_policy_id:=v_policy;
 NEW.retention_record_class:='business_config_revision_audit';
 NEW.retention_expires_at:=v_now+pg_catalog.make_interval(days=>v_days);
 NEW.retention_redacted_at:=NULL;
 RETURN NEW;
END;
$function$;
CREATE TRIGGER business_config_revision_audit_protect
BEFORE INSERT OR UPDATE OR DELETE ON crm_control.business_config_revision_audit
FOR EACH ROW EXECUTE FUNCTION crm_control.protect_business_config_revision_audit();

CREATE FUNCTION crm_control.protect_business_config_stream()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_status text; v_business text;
BEGIN
 IF TG_OP='DELETE' THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config stream identity cannot be deleted'; END IF;
 IF TG_OP='INSERT' THEN
  PERFORM crm_control.assert_platform_capability('crm_platform_admin');
  IF NEW.current_revision_id IS NOT NULL OR NEW.next_revision_sequence<>1 OR NEW.pointer_version<>0 THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='new Config stream must have an empty pointer and initial sequence';
  END IF;
  NEW.updated_at:=pg_catalog.clock_timestamp();
  RETURN NEW;
 END IF;
 IF NEW.business_id IS DISTINCT FROM OLD.business_id THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config stream Business_ID is immutable';
 END IF;
 IF NEW.next_revision_sequence<>OLD.next_revision_sequence THEN
  PERFORM crm_control.assert_platform_capability('crm_platform_admin');
  IF NEW.next_revision_sequence<>OLD.next_revision_sequence+1
   OR NEW.current_revision_id IS DISTINCT FROM OLD.current_revision_id
   OR NEW.pointer_version<>OLD.pointer_version THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision sequence may advance by exactly one without changing pointer';
  END IF;
 ELSIF NEW.current_revision_id IS DISTINCT FROM OLD.current_revision_id THEN
  PERFORM crm_control.assert_platform_capability('crm_config_activator');
  IF NEW.pointer_version<>OLD.pointer_version+1
   OR NEW.next_revision_sequence<>OLD.next_revision_sequence THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config pointer requires exact CAS version increment';
  END IF;
  IF NEW.current_revision_id IS NOT NULL THEN
   SELECT revision_status,business_id INTO v_status,v_business
   FROM crm_control.business_config_revisions WHERE revision_id=NEW.current_revision_id;
   IF NOT FOUND OR v_status<>'ACTIVE' OR v_business<>NEW.business_id THEN
    RAISE EXCEPTION USING ERRCODE='23514',MESSAGE='current Config pointer must reference an ACTIVE same-Business revision';
   END IF;
  END IF;
 ELSE
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config stream update has no permitted state change';
 END IF;
 NEW.updated_at:=pg_catalog.clock_timestamp();
 RETURN NEW;
END;
$function$;
CREATE TRIGGER business_config_stream_protect
BEFORE INSERT OR UPDATE OR DELETE ON crm_control.business_config_stream
FOR EACH ROW EXECUTE FUNCTION crm_control.protect_business_config_stream();



CREATE FUNCTION crm_control.find_business_config_request(
 p_business_id text,p_idempotency_key text,p_request_fingerprint text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_event crm_control.business_config_revision_audit%ROWTYPE;
BEGIN
 -- Serialize equal Business/idempotency-key requests before checking the audit ledger.
 PERFORM pg_catalog.pg_advisory_xact_lock(
  pg_catalog.hashtext(p_business_id),pg_catalog.hashtext(p_idempotency_key)
 );
 SELECT * INTO v_event FROM crm_control.business_config_revision_audit
 WHERE business_id=p_business_id AND idempotency_key=p_idempotency_key
 ORDER BY occurred_at,event_id LIMIT 1;
 IF NOT FOUND THEN RETURN NULL; END IF;
 IF v_event.request_fingerprint<>p_request_fingerprint THEN
  RETURN pg_catalog.jsonb_build_object('outcome','idempotency_conflict');
 END IF;
 RETURN v_event.event_metadata;
END;
$function$;

CREATE FUNCTION crm_control.record_business_config_audit(
 p_business_id text,p_revision_id uuid,p_event_type text,p_idempotency_key text,
 p_request_fingerprint text,p_reason text,p_metadata jsonb
)
RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_id uuid;
BEGIN
 INSERT INTO crm_control.business_config_revision_audit(
  business_id,revision_id,event_type,idempotency_key,request_fingerprint,
  actor_principal,reason,event_metadata
 ) VALUES(
  p_business_id,p_revision_id,p_event_type,p_idempotency_key,p_request_fingerprint,
  session_user::text,p_reason,coalesce(p_metadata,'{}'::jsonb)
 ) RETURNING event_id INTO v_id;
 RETURN v_id;
END;
$function$;

CREATE FUNCTION crm_control.create_business_config_draft(
 p_business_id text,p_expected_current_revision_id uuid,p_snapshot jsonb,
 p_change_reason text,p_idempotency_key text,p_effective_at timestamptz,p_expires_at timestamptz
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE
 v_business_status text; v_stream crm_control.business_config_stream%ROWTYPE;
 v_revision uuid; v_sequence bigint; v_version text; v_fp text; v_existing jsonb;
 v_hash text; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_platform_admin');
 IF pg_catalog.btrim(coalesce(p_business_id,''))='' OR p_snapshot IS NULL
  OR pg_catalog.jsonb_typeof(p_snapshot)<>'object'
  OR pg_catalog.btrim(coalesce(p_change_reason,''))='' OR pg_catalog.length(p_change_reason)>500
  OR pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR (p_expires_at IS NOT NULL AND p_effective_at IS NOT NULL AND p_expires_at<=p_effective_at) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='Config draft inputs are missing or outside their bounded contract';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','create_draft','business_id',p_business_id,'expected_current_revision_id',p_expected_current_revision_id,
  'snapshot',p_snapshot,'change_reason',p_change_reason,'effective_at',p_effective_at,'expires_at',p_expires_at
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;

 SELECT business_status INTO v_business_status FROM crm_control.business_registry
 WHERE business_id=p_business_id FOR SHARE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','business_not_found'); END IF;
 IF v_business_status IN ('OFFBOARDING','TERMINATED') THEN
  RETURN pg_catalog.jsonb_build_object('outcome','business_not_eligible');
 END IF;
 INSERT INTO crm_control.business_config_stream(business_id)
 VALUES(p_business_id) ON CONFLICT(business_id) DO NOTHING;
 SELECT * INTO v_stream FROM crm_control.business_config_stream
 WHERE business_id=p_business_id FOR UPDATE;
 IF v_stream.current_revision_id IS DISTINCT FROM p_expected_current_revision_id THEN
  PERFORM crm_control.record_business_config_audit(
   p_business_id,NULL,'CONFIG_DRAFT_CREATE_BLOCKED',p_idempotency_key,v_fp,p_change_reason,
   pg_catalog.jsonb_build_object('outcome','version_conflict',
    'current_revision_id',v_stream.current_revision_id,'pointer_version',v_stream.pointer_version)
  );
  RETURN pg_catalog.jsonb_build_object('outcome','version_conflict',
   'current_revision_id',v_stream.current_revision_id,'pointer_version',v_stream.pointer_version);
 END IF;
 v_sequence:=v_stream.next_revision_sequence;
 v_version:='r'||v_sequence::text;
 UPDATE crm_control.business_config_stream
 SET next_revision_sequence=next_revision_sequence+1
 WHERE business_id=p_business_id;
 INSERT INTO crm_control.business_config_revisions(
  business_id,revision_sequence,config_version,revision_status,schema_version,
  config_snapshot,snapshot_hash,previous_revision_id,change_reason,effective_at,expires_at,
  retention_policy_id
 ) VALUES(
  p_business_id,v_sequence,v_version,'DRAFT','business-config/v1',
  p_snapshot,'0',v_stream.current_revision_id,p_change_reason,coalesce(p_effective_at,v_now),p_expires_at,
  (SELECT policy_id FROM crm_control.retention_policies
   WHERE business_id=p_business_id AND record_class='business_config_revision_snapshot' AND policy_status='active')
 ) RETURNING revision_id,snapshot_hash INTO v_revision,v_hash;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,v_revision,'CONFIG_DRAFT_CREATED',p_idempotency_key,v_fp,p_change_reason,
  pg_catalog.jsonb_build_object('outcome','draft_created','revision_id',v_revision,
   'config_version',v_version,'revision_sequence',v_sequence,'snapshot_hash',v_hash)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','draft_created','revision_id',v_revision,
  'config_version',v_version,'revision_sequence',v_sequence,'snapshot_hash',v_hash);
END;
$function$;

CREATE FUNCTION crm_control.update_business_config_draft(
 p_business_id text,p_revision_id uuid,p_snapshot jsonb,p_change_reason text,
 p_idempotency_key text,p_effective_at timestamptz,p_expires_at timestamptz
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_revision crm_control.business_config_revisions%ROWTYPE;
 v_fp text; v_existing jsonb; v_hash text;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_platform_admin');
 IF p_snapshot IS NULL OR pg_catalog.jsonb_typeof(p_snapshot)<>'object'
  OR pg_catalog.btrim(coalesce(p_change_reason,''))='' OR pg_catalog.length(p_change_reason)>500
  OR pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR (p_expires_at IS NOT NULL AND p_effective_at IS NOT NULL AND p_expires_at<=p_effective_at) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='Config draft update inputs are invalid';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','update_draft','business_id',p_business_id,'revision_id',p_revision_id,
  'snapshot',p_snapshot,'change_reason',p_change_reason,'effective_at',p_effective_at,'expires_at',p_expires_at
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','revision_not_found'); END IF;
 IF v_revision.revision_status<>'DRAFT' OR v_revision.retention_redacted_at IS NOT NULL THEN
  RETURN pg_catalog.jsonb_build_object('outcome','draft_not_editable','revision_status',v_revision.revision_status);
 END IF;
 UPDATE crm_control.business_config_revisions
 SET config_snapshot=p_snapshot,change_reason=p_change_reason,
  effective_at=coalesce(p_effective_at,effective_at),expires_at=p_expires_at
 WHERE revision_id=p_revision_id AND business_id=p_business_id
 RETURNING snapshot_hash INTO v_hash;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_DRAFT_UPDATED',p_idempotency_key,v_fp,p_change_reason,
  pg_catalog.jsonb_build_object('outcome','draft_updated','revision_id',p_revision_id,'snapshot_hash',v_hash)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','draft_updated','revision_id',p_revision_id,'snapshot_hash',v_hash);
END;
$function$;

CREATE FUNCTION crm_control.validate_business_config_draft(
 p_business_id text,p_revision_id uuid,p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_revision crm_control.business_config_revisions%ROWTYPE;
 v_fp text; v_existing jsonb; v_result jsonb;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_platform_admin');
 IF pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR pg_catalog.btrim(coalesce(p_reason,''))='' OR pg_catalog.length(p_reason)>500 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='validation idempotency key and reason are required';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','validate_draft','business_id',p_business_id,'revision_id',p_revision_id
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','revision_not_found'); END IF;
 IF v_revision.revision_status<>'DRAFT' OR v_revision.retention_redacted_at IS NOT NULL THEN
  RETURN pg_catalog.jsonb_build_object('outcome','draft_not_validatable','revision_status',v_revision.revision_status);
 END IF;
 v_result:=crm_control.validate_business_config_snapshot(v_revision.config_snapshot);
 IF v_result->>'outcome'<>'valid' THEN
  PERFORM crm_control.record_business_config_audit(
   p_business_id,p_revision_id,'CONFIG_VALIDATION_FAILED',p_idempotency_key,v_fp,p_reason,
   pg_catalog.jsonb_build_object('outcome',v_result->>'outcome','error_code',v_result->>'error_code',
    'feature',v_result->>'feature','field',v_result->>'field','domain',v_result->>'domain')
  );
  RETURN v_result||pg_catalog.jsonb_build_object('revision_id',p_revision_id);
 END IF;
 UPDATE crm_control.business_config_revisions SET revision_status='VALIDATED'
 WHERE business_id=p_business_id AND revision_id=p_revision_id;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_VALIDATED',p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','validated','revision_id',p_revision_id,
   'snapshot_hash',v_revision.snapshot_hash,'schema_version',v_revision.schema_version)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','validated','revision_id',p_revision_id,
  'snapshot_hash',v_revision.snapshot_hash,'schema_version',v_revision.schema_version);
END;
$function$;

CREATE FUNCTION crm_control.approve_business_config_revision(
 p_business_id text,p_revision_id uuid,p_expected_snapshot_hash text,
 p_approval_reference text,p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_revision crm_control.business_config_revisions%ROWTYPE;
 v_fp text; v_existing jsonb;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_config_approver');
 IF pg_catalog.btrim(coalesce(p_expected_snapshot_hash,'')) !~ '^[0-9a-f]{64}$'
  OR pg_catalog.btrim(coalesce(p_approval_reference,''))='' OR pg_catalog.length(p_approval_reference)>500
  OR pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR pg_catalog.btrim(coalesce(p_reason,''))='' OR pg_catalog.length(p_reason)>500 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='Config approval inputs are invalid';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','approve','business_id',p_business_id,'revision_id',p_revision_id,
  'snapshot_hash',p_expected_snapshot_hash,'approval_reference',p_approval_reference
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','revision_not_found'); END IF;
 IF v_revision.revision_status<>'VALIDATED' THEN
  RETURN pg_catalog.jsonb_build_object('outcome','revision_not_approvable','revision_status',v_revision.revision_status);
 END IF;
 IF v_revision.snapshot_hash<>p_expected_snapshot_hash THEN
  RETURN pg_catalog.jsonb_build_object('outcome','snapshot_hash_conflict');
 END IF;
 IF v_revision.created_by=session_user::text THEN
  RETURN pg_catalog.jsonb_build_object('outcome','independent_approval_required');
 END IF;
 UPDATE crm_control.business_config_revisions
 SET revision_status='APPROVED',approval_reference=p_approval_reference
 WHERE business_id=p_business_id AND revision_id=p_revision_id;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_APPROVED',p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','approved','revision_id',p_revision_id,
   'snapshot_hash',p_expected_snapshot_hash,'approval_reference',p_approval_reference)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','approved','revision_id',p_revision_id,
  'snapshot_hash',p_expected_snapshot_hash);
END;
$function$;

CREATE FUNCTION crm_control.activate_business_config_revision(
 p_business_id text,p_revision_id uuid,p_expected_current_revision_id uuid,
 p_expected_snapshot_hash text,p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE
 v_business_status text; v_stream crm_control.business_config_stream%ROWTYPE;
 v_revision crm_control.business_config_revisions%ROWTYPE;
 v_previous crm_control.business_config_revisions%ROWTYPE;
 v_evidence crm_control.business_config_activation_evidence%ROWTYPE;
 v_unit_text text; v_validation jsonb; v_fp text; v_existing jsonb; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_config_activator');
 IF pg_catalog.btrim(coalesce(p_expected_snapshot_hash,'')) !~ '^[0-9a-f]{64}$'
  OR pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR pg_catalog.btrim(coalesce(p_reason,''))='' OR pg_catalog.length(p_reason)>500 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='Config activation inputs are invalid';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','activate','business_id',p_business_id,'revision_id',p_revision_id,
  'expected_current_revision_id',p_expected_current_revision_id,'snapshot_hash',p_expected_snapshot_hash
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;

 SELECT business_status INTO v_business_status FROM crm_control.business_registry
 WHERE business_id=p_business_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','business_not_found'); END IF;
 IF v_business_status<>'ACTIVE' THEN RETURN pg_catalog.jsonb_build_object('outcome','business_not_active'); END IF;
 SELECT * INTO v_stream FROM crm_control.business_config_stream
 WHERE business_id=p_business_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','config_stream_not_found'); END IF;
 IF v_stream.current_revision_id IS DISTINCT FROM p_expected_current_revision_id THEN
  RETURN pg_catalog.jsonb_build_object('outcome','version_conflict',
   'current_revision_id',v_stream.current_revision_id,'pointer_version',v_stream.pointer_version);
 END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','revision_not_found'); END IF;
 IF v_revision.revision_status<>'APPROVED' THEN
  RETURN pg_catalog.jsonb_build_object('outcome','revision_not_approved','revision_status',v_revision.revision_status);
 END IF;
 IF v_revision.previous_revision_id IS DISTINCT FROM p_expected_current_revision_id THEN
  RETURN pg_catalog.jsonb_build_object('outcome','version_conflict','reason','draft_previous_revision_mismatch');
 END IF;
 IF v_revision.snapshot_hash<>p_expected_snapshot_hash
  OR v_revision.approved_snapshot_hash IS DISTINCT FROM p_expected_snapshot_hash THEN
  RETURN pg_catalog.jsonb_build_object('outcome','snapshot_hash_conflict');
 END IF;
 IF v_revision.created_by=session_user::text OR v_revision.approved_by=session_user::text THEN
  RETURN pg_catalog.jsonb_build_object('outcome','independent_activation_required');
 END IF;
 IF v_revision.effective_at>v_now OR (v_revision.expires_at IS NOT NULL AND v_revision.expires_at<=v_now) THEN
  RETURN pg_catalog.jsonb_build_object('outcome','revision_outside_effective_window');
 END IF;
 v_validation:=crm_control.validate_business_config_snapshot(v_revision.config_snapshot);
 IF v_validation->>'outcome'<>'valid' THEN
  RETURN pg_catalog.jsonb_build_object('outcome','activation_blocked_invalid_snapshot','validation',v_validation);
 END IF;
 v_unit_text:=v_revision.config_snapshot->>'price_currency_unit';
 IF v_unit_text IS NULL THEN
  RETURN pg_catalog.jsonb_build_object('outcome','activation_blocked_money_unit_not_verified');
 END IF;
 SELECT * INTO v_evidence FROM crm_control.business_config_activation_evidence
 WHERE business_id=p_business_id AND revision_id=p_revision_id
  AND config_version=v_revision.config_version
  AND snapshot_hash=v_revision.snapshot_hash
  AND money_unit_profile_hash=crm_control.business_config_text_hash(v_unit_text)
  AND evidence_status='VERIFIED'
  AND (valid_until IS NULL OR valid_until>v_now)
  AND revoked_at IS NULL
 ORDER BY verified_at DESC,evidence_id
 LIMIT 1
 FOR SHARE;
 IF NOT FOUND THEN
  RETURN pg_catalog.jsonb_build_object('outcome','activation_blocked_source_or_money_unit_evidence_missing_or_mismatched');
 END IF;

 IF v_stream.current_revision_id IS NOT NULL THEN
  SELECT * INTO v_previous FROM crm_control.business_config_revisions
  WHERE business_id=p_business_id AND revision_id=v_stream.current_revision_id FOR UPDATE;
  IF NOT FOUND OR v_previous.revision_status<>'ACTIVE' THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config stream pointer does not reference the expected ACTIVE revision';
  END IF;
  UPDATE crm_control.business_config_revisions SET revision_status='SUPERSEDED'
  WHERE business_id=p_business_id AND revision_id=v_previous.revision_id;
 END IF;
 UPDATE crm_control.business_config_revisions
 SET revision_status='ACTIVE',activation_evidence_id=v_evidence.evidence_id
 WHERE business_id=p_business_id AND revision_id=p_revision_id;
 UPDATE crm_control.business_config_stream
 SET current_revision_id=p_revision_id,pointer_version=pointer_version+1
 WHERE business_id=p_business_id;

 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_ACTIVATED',p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','activated','revision_id',p_revision_id,
   'config_version',v_revision.config_version,'snapshot_hash',v_revision.snapshot_hash,
   'activation_evidence_id',v_evidence.evidence_id,'pointer_version',v_stream.pointer_version+1)
 );
 IF v_stream.current_revision_id IS NOT NULL THEN
  PERFORM crm_control.record_business_config_audit(
   p_business_id,v_stream.current_revision_id,'CONFIG_SUPERSEDED',p_idempotency_key,v_fp,p_reason,
   pg_catalog.jsonb_build_object('outcome','superseded','revision_id',v_stream.current_revision_id,
    'replaced_by_revision_id',p_revision_id)
  );
 END IF;
 RETURN pg_catalog.jsonb_build_object('outcome','activated','revision_id',p_revision_id,
  'config_version',v_revision.config_version,'snapshot_hash',v_revision.snapshot_hash,
  'activation_evidence_id',v_evidence.evidence_id,'pointer_version',v_stream.pointer_version+1);
END;
$function$;

CREATE FUNCTION crm_control.create_business_config_rollback_draft(
 p_business_id text,p_source_revision_id uuid,p_expected_current_revision_id uuid,
 p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_source crm_control.business_config_revisions%ROWTYPE;
 v_stream crm_control.business_config_stream%ROWTYPE; v_sequence bigint; v_version text;
 v_revision uuid; v_hash text; v_fp text; v_existing jsonb;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_platform_admin');
 IF pg_catalog.btrim(coalesce(p_business_id,''))='' OR p_source_revision_id IS NULL
  OR pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR pg_catalog.btrim(coalesce(p_reason,''))='' OR pg_catalog.length(p_reason)>500 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='rollback draft inputs are invalid';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','rollback_draft','business_id',p_business_id,'source_revision_id',p_source_revision_id,
  'expected_current_revision_id',p_expected_current_revision_id,'reason',p_reason
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 INSERT INTO crm_control.business_config_stream(business_id)
 VALUES(p_business_id) ON CONFLICT(business_id) DO NOTHING;
 SELECT * INTO v_stream FROM crm_control.business_config_stream WHERE business_id=p_business_id FOR UPDATE;
 IF v_stream.current_revision_id IS DISTINCT FROM p_expected_current_revision_id THEN
  PERFORM crm_control.record_business_config_audit(
   p_business_id,NULL,'CONFIG_ROLLBACK_DRAFT_BLOCKED',p_idempotency_key,v_fp,p_reason,
   pg_catalog.jsonb_build_object('outcome','version_conflict','current_revision_id',v_stream.current_revision_id)
  );
  RETURN pg_catalog.jsonb_build_object('outcome','version_conflict','current_revision_id',v_stream.current_revision_id);
 END IF;
 SELECT * INTO v_source FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_source_revision_id FOR SHARE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','rollback_source_not_found'); END IF;
 IF v_source.revision_status<>'SUPERSEDED' OR v_source.retention_redacted_at IS NOT NULL
  OR v_source.config_snapshot='{}'::jsonb THEN
  RETURN pg_catalog.jsonb_build_object('outcome','rollback_source_not_eligible');
 END IF;
 v_sequence:=v_stream.next_revision_sequence; v_version:='r'||v_sequence::text;
 UPDATE crm_control.business_config_stream SET next_revision_sequence=next_revision_sequence+1
 WHERE business_id=p_business_id;
 INSERT INTO crm_control.business_config_revisions(
  business_id,revision_sequence,config_version,revision_status,schema_version,
  config_snapshot,snapshot_hash,previous_revision_id,rollback_source_revision_id,
  change_reason,effective_at,retention_policy_id
 ) VALUES(
  p_business_id,v_sequence,v_version,'DRAFT',v_source.schema_version,
  v_source.config_snapshot,'0',v_stream.current_revision_id,p_source_revision_id,
  p_reason,pg_catalog.clock_timestamp(),
  (SELECT policy_id FROM crm_control.retention_policies
   WHERE business_id=p_business_id AND record_class='business_config_revision_snapshot' AND policy_status='active')
 ) RETURNING revision_id,snapshot_hash INTO v_revision,v_hash;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,v_revision,'CONFIG_ROLLBACK_DRAFT_CREATED',p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','rollback_draft_created','revision_id',v_revision,
   'rollback_source_revision_id',p_source_revision_id,'config_version',v_version,'snapshot_hash',v_hash)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','rollback_draft_created','revision_id',v_revision,
  'rollback_source_revision_id',p_source_revision_id,'config_version',v_version,'snapshot_hash',v_hash);
END;
$function$;

CREATE FUNCTION crm_control.pin_current_config_to_response_batch(
 p_response_batch_id uuid,p_worker_id text,p_lease_generation bigint
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control,crm_runtime
AS $function$
DECLARE v_batch crm_runtime.response_batches%ROWTYPE; v_stream crm_control.business_config_stream%ROWTYPE;
 v_revision crm_control.business_config_revisions%ROWTYPE; v_evidence crm_control.business_config_activation_evidence%ROWTYPE;
 v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_runtime');
 IF p_response_batch_id IS NULL OR pg_catalog.btrim(coalesce(p_worker_id,''))=''
  OR p_lease_generation IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='response batch lease context is required';
 END IF;
 SELECT * INTO v_batch FROM crm_runtime.response_batches
 WHERE response_batch_id=p_response_batch_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','batch_not_found'); END IF;
 IF v_batch.batch_status NOT IN ('claimed','processing') OR v_batch.worker_id<>p_worker_id
  OR v_batch.lease_generation<>p_lease_generation THEN
  RETURN pg_catalog.jsonb_build_object('outcome','batch_lease_mismatch');
 END IF;
 IF v_batch.config_revision_id IS NOT NULL THEN
  RETURN pg_catalog.jsonb_build_object('outcome','already_pinned','revision_id',v_batch.config_revision_id);
 END IF;
 SELECT * INTO v_stream FROM crm_control.business_config_stream
 WHERE business_id=v_batch.business_id FOR SHARE;
 IF NOT FOUND OR v_stream.current_revision_id IS NULL THEN
  RETURN pg_catalog.jsonb_build_object('outcome','config_not_configured');
 END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=v_batch.business_id AND revision_id=v_stream.current_revision_id;
 IF NOT FOUND OR v_revision.revision_status<>'ACTIVE'
  OR v_revision.retention_redacted_at IS NOT NULL
  OR v_revision.effective_at>v_now OR (v_revision.expires_at IS NOT NULL AND v_revision.expires_at<=v_now) THEN
  RETURN pg_catalog.jsonb_build_object('outcome','current_config_not_usable');
 END IF;
 SELECT * INTO v_evidence FROM crm_control.business_config_activation_evidence
 WHERE evidence_id=v_revision.activation_evidence_id AND business_id=v_batch.business_id
  AND evidence_status='VERIFIED' AND revoked_at IS NULL AND (valid_until IS NULL OR valid_until>v_now)
  AND config_version=v_revision.config_version
  AND snapshot_hash=v_revision.snapshot_hash
  AND money_unit_profile_hash=crm_control.business_config_text_hash(v_revision.config_snapshot->>'price_currency_unit');
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','activation_evidence_not_usable'); END IF;
 UPDATE crm_runtime.response_batches SET config_revision_id=v_revision.revision_id
 WHERE response_batch_id=p_response_batch_id AND config_revision_id IS NULL;
 RETURN pg_catalog.jsonb_build_object('outcome','pinned','revision_id',v_revision.revision_id,
  'config_version',v_revision.config_version,'snapshot_hash',v_revision.snapshot_hash);
END;
$function$;

CREATE FUNCTION crm_control.read_pinned_config_for_response_batch(
 p_response_batch_id uuid,p_worker_id text,p_lease_generation bigint
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control,crm_runtime
AS $function$
DECLARE v_batch crm_runtime.response_batches%ROWTYPE; v_revision crm_control.business_config_revisions%ROWTYPE;
 v_evidence crm_control.business_config_activation_evidence%ROWTYPE;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_runtime');
 SELECT * INTO v_batch FROM crm_runtime.response_batches
 WHERE response_batch_id=p_response_batch_id;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','batch_not_found'); END IF;
 IF v_batch.batch_status NOT IN ('claimed','processing') OR v_batch.worker_id<>p_worker_id
  OR v_batch.lease_generation<>p_lease_generation THEN
  RETURN pg_catalog.jsonb_build_object('outcome','batch_lease_mismatch');
 END IF;
 IF v_batch.config_revision_id IS NULL THEN RETURN pg_catalog.jsonb_build_object('outcome','config_not_pinned'); END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=v_batch.business_id AND revision_id=v_batch.config_revision_id;
 IF NOT FOUND OR v_revision.retention_redacted_at IS NOT NULL
  OR v_revision.revision_status NOT IN ('ACTIVE','SUPERSEDED') THEN
  RETURN pg_catalog.jsonb_build_object('outcome','pinned_config_not_available');
 END IF;
 SELECT * INTO v_evidence FROM crm_control.business_config_activation_evidence
 WHERE evidence_id=v_revision.activation_evidence_id AND business_id=v_batch.business_id
  AND evidence_status='VERIFIED' AND revoked_at IS NULL AND (valid_until IS NULL OR valid_until>pg_catalog.clock_timestamp())
  AND config_version=v_revision.config_version
  AND snapshot_hash=v_revision.snapshot_hash
  AND money_unit_profile_hash=crm_control.business_config_text_hash(v_revision.config_snapshot->>'price_currency_unit');
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','pinned_config_evidence_not_usable'); END IF;
 RETURN pg_catalog.jsonb_build_object('outcome','pinned','revision_id',v_revision.revision_id,
  'config_version',v_revision.config_version,'schema_version',v_revision.schema_version,
  'snapshot_hash',v_revision.snapshot_hash,'config_snapshot',v_revision.config_snapshot);
END;
$function$;



-- Re-verification creates a new evidence row; old evidence remains auditable/revocable.
ALTER TABLE crm_control.business_config_activation_evidence
 DROP CONSTRAINT business_config_activation_evidence_business_id_revision_id_key;
CREATE INDEX business_config_activation_evidence_revision_idx
 ON crm_control.business_config_activation_evidence(business_id,revision_id,evidence_status,verified_at DESC);

CREATE FUNCTION crm_control.protect_business_config_activation_evidence()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_revision crm_control.business_config_revisions%ROWTYPE;
 v_validation jsonb; v_unit_text text; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 IF TG_OP='DELETE' THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config activation evidence is retained and revoked, never deleted';
 END IF;
 IF TG_OP='INSERT' THEN
  PERFORM crm_control.assert_platform_capability('crm_source_verifier');
  SELECT * INTO v_revision FROM crm_control.business_config_revisions
  WHERE business_id=NEW.business_id AND revision_id=NEW.revision_id FOR SHARE;
  IF NOT FOUND OR v_revision.revision_status NOT IN ('VALIDATED','APPROVED')
   OR v_revision.retention_redacted_at IS NOT NULL
   OR v_revision.config_version<>NEW.config_version
   OR v_revision.snapshot_hash<>NEW.snapshot_hash THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='activation evidence must bind the exact validated Config revision and hash';
  END IF;
  v_validation:=crm_control.validate_business_config_snapshot(v_revision.config_snapshot);
  IF v_validation->>'outcome'<>'valid' THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='activation evidence cannot bind an invalid Config snapshot';
  END IF;
  v_unit_text:=v_revision.config_snapshot->>'price_currency_unit';
  IF v_unit_text IS NULL OR crm_control.business_config_text_hash(v_unit_text)<>NEW.money_unit_profile_hash THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Money Unit Profile hash does not match the exact Config snapshot value';
  END IF;
  IF NEW.evidence_status<>'VERIFIED' OR NEW.revoked_at IS NOT NULL THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='new activation evidence must enter as VERIFIED with no revocation';
  END IF;
  NEW.verified_by:=session_user::text;
  NEW.verified_at:=v_now;
  RETURN NEW;
 END IF;
 IF NOT pg_catalog.pg_has_role(session_user,'crm_source_verifier','MEMBER') THEN
  RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='Config evidence status changes require the trusted source verifier capability';
 END IF;
 IF NEW.evidence_id IS DISTINCT FROM OLD.evidence_id
  OR NEW.business_id IS DISTINCT FROM OLD.business_id
  OR NEW.revision_id IS DISTINCT FROM OLD.revision_id
  OR NEW.config_version IS DISTINCT FROM OLD.config_version
  OR NEW.snapshot_hash IS DISTINCT FROM OLD.snapshot_hash
  OR NEW.source_binding_id IS DISTINCT FROM OLD.source_binding_id
  OR NEW.source_system_key IS DISTINCT FROM OLD.source_system_key
  OR NEW.source_schema_version IS DISTINCT FROM OLD.source_schema_version
  OR NEW.source_field_key IS DISTINCT FROM OLD.source_field_key
  OR NEW.money_unit_profile_hash IS DISTINCT FROM OLD.money_unit_profile_hash
  OR NEW.unit_definition_id IS DISTINCT FROM OLD.unit_definition_id
  OR NEW.evidence_reference IS DISTINCT FROM OLD.evidence_reference
  OR NEW.verified_by IS DISTINCT FROM OLD.verified_by
  OR NEW.verified_at IS DISTINCT FROM OLD.verified_at THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='activation evidence binding fields are immutable';
 END IF;
 IF OLD.evidence_status<>'VERIFIED'
  OR NEW.evidence_status NOT IN ('STALE','EXPIRED','REVOKED','MISMATCH','REVIEW_REQUIRED') THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='activation evidence may only move from VERIFIED to a restrictive state';
 END IF;
 IF NEW.evidence_status='REVOKED' THEN
  NEW.revoked_at:=v_now;
  IF pg_catalog.btrim(coalesce(NEW.revoked_reason,''))='' THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='evidence revocation requires a bounded reason';
  END IF;
 ELSE
  NEW.revoked_at:=NULL;
  NEW.revoked_reason:=NULL;
 END IF;
 RETURN NEW;
END;
$function$;
CREATE TRIGGER business_config_activation_evidence_protect
BEFORE INSERT OR UPDATE OR DELETE ON crm_control.business_config_activation_evidence
FOR EACH ROW EXECUTE FUNCTION crm_control.protect_business_config_activation_evidence();

-- Replace the initial trigger body with strict per-transition field allowlists.
CREATE OR REPLACE FUNCTION crm_control.protect_business_config_revision()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_policy uuid; v_days integer; v_now timestamptz:=pg_catalog.clock_timestamp();
 v_allowed text[];
BEGIN
 IF TG_OP='DELETE' THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision history is redacted, never deleted';
 END IF;
 IF TG_OP='INSERT' THEN
  IF NEW.revision_status<>'DRAFT' THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='new Config revisions must start as DRAFT';
  END IF;
  SELECT policy_id,retention_days INTO v_policy,v_days FROM crm_control.retention_policies
  WHERE business_id=NEW.business_id AND record_class='business_config_revision_snapshot' AND policy_status='active';
  IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='active Config snapshot retention policy is missing'; END IF;
  NEW.revision_id:=pg_catalog.gen_random_uuid();
  NEW.created_by:=session_user::text; NEW.created_at:=v_now; NEW.updated_at:=v_now;
  NEW.snapshot_hash:=crm_control.business_config_snapshot_hash(NEW.config_snapshot);
  NEW.retention_policy_id:=v_policy; NEW.retention_record_class:='business_config_revision_snapshot';
  NEW.retention_terminal_at:=NULL; NEW.retention_expires_at:=NULL; NEW.retention_redacted_at:=NULL;
  NEW.validated_by:=NULL; NEW.validated_at:=NULL; NEW.approved_by:=NULL; NEW.approved_at:=NULL;
  NEW.approval_reference:=NULL; NEW.approved_snapshot_hash:=NULL;
  NEW.activated_by:=NULL; NEW.activated_at:=NULL; NEW.activation_evidence_id:=NULL; NEW.superseded_at:=NULL;
  RETURN NEW;
 END IF;

 IF pg_catalog.pg_has_role(session_user,'crm_retention_worker','MEMBER')
  AND OLD.retention_redacted_at IS NULL AND NEW.retention_redacted_at IS NOT NULL
  AND NEW.config_snapshot='{}'::jsonb
  AND (pg_catalog.to_jsonb(NEW)-ARRAY['config_snapshot','retention_redacted_at']::text[])
   =(pg_catalog.to_jsonb(OLD)-ARRAY['config_snapshot','retention_redacted_at']::text[]) THEN
  NEW.retention_redacted_at:=v_now;
  RETURN NEW;
 END IF;
 IF OLD.retention_redacted_at IS NOT NULL THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='redacted Config snapshot cannot be changed or restored';
 END IF;
 IF NEW.revision_id IS DISTINCT FROM OLD.revision_id
  OR NEW.business_id IS DISTINCT FROM OLD.business_id
  OR NEW.revision_sequence IS DISTINCT FROM OLD.revision_sequence
  OR NEW.config_version IS DISTINCT FROM OLD.config_version
  OR NEW.schema_version IS DISTINCT FROM OLD.schema_version
  OR NEW.previous_revision_id IS DISTINCT FROM OLD.previous_revision_id
  OR NEW.rollback_source_revision_id IS DISTINCT FROM OLD.rollback_source_revision_id
  OR NEW.source_system_key IS DISTINCT FROM OLD.source_system_key
  OR NEW.source_record_id IS DISTINCT FROM OLD.source_record_id
  OR NEW.legacy_source_updated_at IS DISTINCT FROM OLD.legacy_source_updated_at
  OR NEW.retention_policy_id IS DISTINCT FROM OLD.retention_policy_id
  OR NEW.retention_record_class IS DISTINCT FROM OLD.retention_record_class
  OR NEW.retention_terminal_at IS DISTINCT FROM OLD.retention_terminal_at
  OR NEW.retention_expires_at IS DISTINCT FROM OLD.retention_expires_at
  OR NEW.retention_redacted_at IS DISTINCT FROM OLD.retention_redacted_at THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision identity, provenance and retention assignment are immutable';
 END IF;

 IF OLD.revision_status='DRAFT' AND NEW.revision_status='DRAFT' THEN
  v_allowed:=ARRAY['config_snapshot','snapshot_hash','change_reason','effective_at','expires_at','updated_at'];
  IF (pg_catalog.to_jsonb(NEW)-v_allowed) IS DISTINCT FROM (pg_catalog.to_jsonb(OLD)-v_allowed) THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='only DRAFT snapshot, reason and validity window may be edited';
  END IF;
  NEW.snapshot_hash:=crm_control.business_config_snapshot_hash(NEW.config_snapshot);
  NEW.updated_at:=v_now;
  RETURN NEW;
 END IF;

 IF NEW.revision_status IS DISTINCT FROM OLD.revision_status THEN
  IF OLD.revision_status='DRAFT' AND NEW.revision_status='VALIDATED' THEN
   PERFORM crm_control.assert_platform_capability('crm_platform_admin');
   v_allowed:=ARRAY['revision_status','validated_by','validated_at','updated_at'];
   NEW.validated_by:=session_user::text; NEW.validated_at:=v_now;
  ELSIF OLD.revision_status='DRAFT' AND NEW.revision_status='CANCELLED' THEN
   PERFORM crm_control.assert_platform_capability('crm_platform_admin');
   v_allowed:=ARRAY['revision_status','retention_terminal_at','retention_expires_at','updated_at'];
  ELSIF OLD.revision_status='VALIDATED' AND NEW.revision_status='APPROVED' THEN
   PERFORM crm_control.assert_platform_capability('crm_config_approver');
   IF OLD.created_by=session_user::text OR NEW.approval_reference IS NULL OR pg_catalog.btrim(NEW.approval_reference)='' THEN
    RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='independent approval with exact evidence is required';
   END IF;
   v_allowed:=ARRAY['revision_status','approval_reference','approved_by','approved_at','approved_snapshot_hash','updated_at'];
   NEW.approved_by:=session_user::text; NEW.approved_at:=v_now; NEW.approved_snapshot_hash:=OLD.snapshot_hash;
  ELSIF OLD.revision_status='VALIDATED' AND NEW.revision_status='REJECTED' THEN
   PERFORM crm_control.assert_platform_capability('crm_config_approver');
   IF OLD.created_by=session_user::text THEN
    RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='independent rejection actor is required';
   END IF;
   v_allowed:=ARRAY['revision_status','retention_terminal_at','retention_expires_at','updated_at'];
  ELSIF OLD.revision_status='APPROVED' AND NEW.revision_status='ACTIVE' THEN
   PERFORM crm_control.assert_platform_capability('crm_config_activator');
   IF OLD.created_by=session_user::text OR OLD.approved_by=session_user::text OR NEW.activation_evidence_id IS NULL THEN
    RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='independent activation and verified source/money-unit evidence are required';
   END IF;
   v_allowed:=ARRAY['revision_status','activation_evidence_id','activated_by','activated_at','updated_at'];
   NEW.activated_by:=session_user::text; NEW.activated_at:=v_now;
  ELSIF OLD.revision_status='ACTIVE' AND NEW.revision_status='SUPERSEDED' THEN
   PERFORM crm_control.assert_platform_capability('crm_config_activator');
   v_allowed:=ARRAY['revision_status','superseded_at','retention_terminal_at','retention_expires_at','updated_at'];
   NEW.superseded_at:=v_now;
  ELSE
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='invalid Config revision state transition';
  END IF;
  IF (pg_catalog.to_jsonb(NEW)-v_allowed) IS DISTINCT FROM (pg_catalog.to_jsonb(OLD)-v_allowed) THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision lifecycle transition attempted an unauthorized field change';
  END IF;
  NEW.updated_at:=v_now;
  IF NEW.revision_status IN ('SUPERSEDED','REJECTED','CANCELLED') THEN
   SELECT retention_days INTO v_days FROM crm_control.retention_policies WHERE policy_id=OLD.retention_policy_id;
   NEW.retention_terminal_at:=v_now;
   NEW.retention_expires_at:=v_now+pg_catalog.make_interval(days=>v_days);
  END IF;
  RETURN NEW;
 END IF;
 RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision permits only DRAFT edits or a legal lifecycle transition';
END;
$function$;

CREATE FUNCTION crm_control.cancel_business_config_draft(
 p_business_id text,p_revision_id uuid,p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_revision crm_control.business_config_revisions%ROWTYPE; v_fp text; v_existing jsonb;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_platform_admin');
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','cancel','business_id',p_business_id,'revision_id',p_revision_id,'reason',p_reason
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','revision_not_found'); END IF;
 IF v_revision.revision_status<>'DRAFT' THEN
  RETURN pg_catalog.jsonb_build_object('outcome','revision_not_cancellable');
 END IF;
 UPDATE crm_control.business_config_revisions SET revision_status='CANCELLED'
 WHERE business_id=p_business_id AND revision_id=p_revision_id;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_CANCELLED',p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','cancelled','revision_id',p_revision_id)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','cancelled','revision_id',p_revision_id);
END;
$function$;

CREATE FUNCTION crm_control.reject_business_config_revision(
 p_business_id text,p_revision_id uuid,p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_revision crm_control.business_config_revisions%ROWTYPE; v_fp text; v_existing jsonb;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_config_approver');
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','reject','business_id',p_business_id,'revision_id',p_revision_id,'reason',p_reason
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','revision_not_found'); END IF;
 IF v_revision.revision_status<>'VALIDATED' THEN
  RETURN pg_catalog.jsonb_build_object('outcome','revision_not_rejectable');
 END IF;
 IF v_revision.created_by=session_user::text THEN
  RETURN pg_catalog.jsonb_build_object('outcome','independent_rejection_required');
 END IF;
 UPDATE crm_control.business_config_revisions SET revision_status='REJECTED'
 WHERE business_id=p_business_id AND revision_id=p_revision_id;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_REJECTED',p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','rejected','revision_id',p_revision_id)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','rejected','revision_id',p_revision_id);
END;
$function$;



-- Extend M005's allowlisted bounded purge API for the two Package B classes.
-- A current snapshot or any snapshot referenced by a live rollback draft / open
-- response batch is never eligible, even if an expiry timestamp is tampered with.
CREATE OR REPLACE FUNCTION crm_control.purge_business_retention(
 p_business_id text,p_record_class text,p_limit integer DEFAULT 100
)
RETURNS integer
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control,crm_runtime,crm_identity
AS $function$
DECLARE
 v_table text;
 v_set text;
 v_extra text:='';
 v_count integer;
 v_actor text:=session_user::text;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_retention_worker');
 IF p_limit IS NULL OR p_limit<1 OR p_limit>500 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='purge batch size must be 1..500';
 END IF;
 IF EXISTS(
  SELECT 1 FROM crm_control.retention_holds
  WHERE business_id=p_business_id AND record_class=p_record_class AND released_at IS NULL
 ) THEN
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
  WHEN 'business_config_revision_snapshot' THEN
   v_table:='crm_control.business_config_revisions';
   v_set:='config_snapshot=''{}''::jsonb';
   v_extra:=' AND t.revision_status IN (''SUPERSEDED'',''REJECTED'',''CANCELLED'')'
    ||' AND NOT EXISTS (SELECT 1 FROM crm_control.business_config_stream s WHERE s.business_id=t.business_id AND s.current_revision_id=t.revision_id)'
    ||' AND NOT EXISTS (SELECT 1 FROM crm_control.business_config_revisions d WHERE d.business_id=t.business_id AND d.rollback_source_revision_id=t.revision_id AND d.revision_status IN (''DRAFT'',''VALIDATED'',''APPROVED''))'
    ||' AND NOT EXISTS (SELECT 1 FROM crm_runtime.response_batches b WHERE b.config_revision_id=t.revision_id AND b.batch_status IN (''pending'',''claimed'',''processing'',''retry''))';
  WHEN 'business_config_revision_audit' THEN
   v_table:='crm_control.business_config_revision_audit';
   v_set:='event_metadata=''{}''::jsonb';
  ELSE
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='record class is not enabled for Business purge';
 END CASE;

 EXECUTE pg_catalog.format(
  'WITH picked AS (SELECT t.ctid FROM %s t WHERE t.business_id=$1 AND t.retention_record_class=$2 AND t.retention_expires_at<=pg_catalog.clock_timestamp() AND t.retention_redacted_at IS NULL %s ORDER BY t.retention_expires_at LIMIT $3 FOR UPDATE OF t SKIP LOCKED) UPDATE %s t SET %s,retention_redacted_at=pg_catalog.clock_timestamp() FROM picked WHERE t.ctid=picked.ctid',
  v_table,v_extra,v_table,v_set
 ) USING p_business_id,p_record_class,p_limit;

 GET DIAGNOSTICS v_count=ROW_COUNT;
 INSERT INTO crm_control.retention_purge_operations(
  business_id,purged_record_class,records_redacted,actor_principal,operation_metadata
 ) VALUES(
  p_business_id,p_record_class,v_count,v_actor,
  pg_catalog.jsonb_build_object('batch_limit',p_limit,'migration','006_phase1_business_config_revision_engine')
 );
 RETURN v_count;
END;
$function$;

-- Restrict all storage to owner/definer functions. The three operator/runtime
-- capability groups receive only exact API signatures; no direct table access.
REVOKE ALL ON TABLE
 crm_control.business_config_domain_catalog,
 crm_control.business_config_domain_schema_catalog,
 crm_control.business_config_revisions,
 crm_control.business_config_stream,
 crm_control.business_config_activation_evidence,
 crm_control.business_config_revision_audit
 FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_source_verifier,crm_retention_worker;

REVOKE ALL ON FUNCTION crm_control.business_config_snapshot_hash(jsonb) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.business_config_text_hash(text) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.validate_business_config_snapshot(jsonb) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.protect_business_config_revision() FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.protect_business_config_revision_audit() FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.protect_business_config_stream() FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.protect_business_config_activation_evidence() FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.find_business_config_request(text,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.record_business_config_audit(text,uuid,text,text,text,text,jsonb) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;

REVOKE ALL ON FUNCTION crm_control.create_business_config_draft(text,uuid,jsonb,text,text,timestamptz,timestamptz) FROM PUBLIC,crm_runtime,crm_migrator,crm_config_approver,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.update_business_config_draft(text,uuid,jsonb,text,text,timestamptz,timestamptz) FROM PUBLIC,crm_runtime,crm_migrator,crm_config_approver,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.validate_business_config_draft(text,uuid,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_config_approver,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.cancel_business_config_draft(text,uuid,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_config_approver,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.reject_business_config_revision(text,uuid,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.approve_business_config_revision(text,uuid,text,text,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.activate_business_config_revision(text,uuid,uuid,text,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver;
REVOKE ALL ON FUNCTION crm_control.create_business_config_rollback_draft(text,uuid,uuid,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_config_approver,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.pin_current_config_to_response_batch(uuid,text,bigint) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.read_pinned_config_for_response_batch(uuid,text,bigint) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator;

GRANT USAGE ON SCHEMA crm_control TO crm_platform_admin,crm_config_approver,crm_config_activator,crm_runtime;
GRANT EXECUTE ON FUNCTION crm_control.create_business_config_draft(text,uuid,jsonb,text,text,timestamptz,timestamptz) TO crm_platform_admin;
GRANT EXECUTE ON FUNCTION crm_control.update_business_config_draft(text,uuid,jsonb,text,text,timestamptz,timestamptz) TO crm_platform_admin;
GRANT EXECUTE ON FUNCTION crm_control.validate_business_config_draft(text,uuid,text,text) TO crm_platform_admin;
GRANT EXECUTE ON FUNCTION crm_control.cancel_business_config_draft(text,uuid,text,text) TO crm_platform_admin;
GRANT EXECUTE ON FUNCTION crm_control.reject_business_config_revision(text,uuid,text,text) TO crm_config_approver;
GRANT EXECUTE ON FUNCTION crm_control.approve_business_config_revision(text,uuid,text,text,text,text) TO crm_config_approver;
GRANT EXECUTE ON FUNCTION crm_control.activate_business_config_revision(text,uuid,uuid,text,text,text) TO crm_config_activator;
GRANT EXECUTE ON FUNCTION crm_control.create_business_config_rollback_draft(text,uuid,uuid,text,text) TO crm_platform_admin;
GRANT EXECUTE ON FUNCTION crm_control.pin_current_config_to_response_batch(uuid,text,bigint) TO crm_runtime;
GRANT EXECUTE ON FUNCTION crm_control.read_pinned_config_for_response_batch(uuid,text,bigint) TO crm_runtime;

INSERT INTO crm_control.schema_migrations(migration_id,description,checksum_sha256)
VALUES(
 '006_phase1_business_config_revision_engine',
 'Add immutable Business Config revision ledger, guarded lifecycle APIs and retention classes',
 '0000000000000000000000000000000000000000000000000000000000000000'
);

COMMIT;
),
 evidence_status text NOT NULL DEFAULT 'VERIFIED'
  CHECK(evidence_status IN ('VERIFIED','STALE','EXPIRED','REVOKED','MISMATCH','REVIEW_REQUIRED')),
 verified_by text NOT NULL,
 verified_at timestamptz NOT NULL,
 valid_until timestamptz,
 revoked_at timestamptz,
 revoked_reason text,
 UNIQUE(business_id,revision_id),
 UNIQUE(evidence_id,business_id),
 FOREIGN KEY(revision_id,business_id)
  REFERENCES crm_control.business_config_revisions(revision_id,business_id)
  ON UPDATE RESTRICT ON DELETE RESTRICT,
 CHECK(pg_catalog.btrim(source_system_key)<>''),
 CHECK(pg_catalog.btrim(source_schema_version)<>''),
 CHECK(pg_catalog.btrim(source_field_key)<>''),
 CHECK(pg_catalog.btrim(unit_definition_id)<>''),
 CHECK(pg_catalog.btrim(evidence_reference)<>''),
 CHECK((evidence_status='REVOKED')=(revoked_at IS NOT NULL))
);
ALTER TABLE crm_control.business_config_revisions
 ADD CONSTRAINT business_config_activation_evidence_scope_fk
 FOREIGN KEY(activation_evidence_id,business_id)
 REFERENCES crm_control.business_config_activation_evidence(evidence_id,business_id)
 ON UPDATE RESTRICT ON DELETE RESTRICT;

CREATE TABLE crm_control.business_config_revision_audit (
 event_id uuid PRIMARY KEY DEFAULT pg_catalog.gen_random_uuid(),
 business_id text NOT NULL,
 revision_id uuid,
 event_type text NOT NULL,
 idempotency_key text NOT NULL CHECK(pg_catalog.btrim(idempotency_key)<>'' AND pg_catalog.length(idempotency_key)<=200),
 request_fingerprint text NOT NULL CHECK(request_fingerprint ~ '^[0-9a-f]{64}$'),
 actor_principal text NOT NULL,
 reason text NOT NULL CHECK(pg_catalog.btrim(reason)<>'' AND pg_catalog.length(reason)<=500),
 event_metadata jsonb NOT NULL DEFAULT '{}'::jsonb CHECK(pg_catalog.jsonb_typeof(event_metadata)='object'),
 occurred_at timestamptz NOT NULL DEFAULT pg_catalog.clock_timestamp(),
 retention_policy_id uuid NOT NULL,
 retention_record_class text NOT NULL DEFAULT 'business_config_revision_audit'
  CHECK(retention_record_class='business_config_revision_audit'),
 retention_expires_at timestamptz,
 retention_redacted_at timestamptz,
 FOREIGN KEY(revision_id,business_id)
  REFERENCES crm_control.business_config_revisions(revision_id,business_id)
  ON UPDATE RESTRICT ON DELETE RESTRICT,
 FOREIGN KEY(retention_policy_id,business_id,retention_record_class)
  REFERENCES crm_control.retention_policies(policy_id,business_id,record_class)
  ON UPDATE RESTRICT ON DELETE RESTRICT,
 UNIQUE(business_id,idempotency_key,event_type)
);
CREATE INDEX business_config_audit_revision_idx
 ON crm_control.business_config_revision_audit(business_id,revision_id,occurred_at);

ALTER TABLE crm_runtime.response_batches
 ADD COLUMN config_revision_id uuid;
ALTER TABLE crm_runtime.response_batches
 ADD CONSTRAINT response_batches_config_revision_scope_fk
 FOREIGN KEY(config_revision_id,business_id)
 REFERENCES crm_control.business_config_revisions(revision_id,business_id)
 ON UPDATE RESTRICT ON DELETE RESTRICT;

CREATE FUNCTION crm_control.business_config_snapshot_hash(p_snapshot jsonb)
RETURNS text
LANGUAGE sql IMMUTABLE STRICT PARALLEL SAFE
SET search_path=pg_catalog
AS $function$
 SELECT pg_catalog.encode(pg_catalog.sha256(pg_catalog.convert_to(p_snapshot::text,'UTF8')),'hex');
$function$;

CREATE FUNCTION crm_control.business_config_text_hash(p_value text)
RETURNS text
LANGUAGE sql IMMUTABLE STRICT PARALLEL SAFE
SET search_path=pg_catalog
AS $function$
 SELECT pg_catalog.encode(pg_catalog.sha256(pg_catalog.convert_to(p_value,'UTF8')),'hex');
$function$;

-- Strict V1 validator. Unsupported optional policy/mapping/relation fields remain
-- closed until their respective deterministic contracts and catalogues exist.
CREATE FUNCTION crm_control.validate_business_config_snapshot(p_snapshot jsonb)
RETURNS jsonb
LANGUAGE plpgsql STABLE SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE
 v_key text;
 v_domain text;
 v_alias text;
 v_entry jsonb;
 v_settings jsonb;
 v_unit jsonb;
 v_allowed text[];
 v_schema text;
 v_count integer;
 v_distinct integer;
BEGIN
 IF p_snapshot IS NULL OR pg_catalog.jsonb_typeof(p_snapshot)<>'object' THEN
  RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','snapshot_not_object');
 END IF;
 IF pg_catalog.pg_column_size(p_snapshot)>65536 THEN
  RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','snapshot_too_large');
 END IF;
 FOR v_key IN SELECT pg_catalog.jsonb_object_keys(p_snapshot) LOOP
  IF v_key<>ALL(ARRAY[
   'schema_version','response_style_json','enabled_domains_json','domain_configs_json',
   'data_sources_json','business_policies_json','field_mappings_json','relation_rules_json',
   'price_currency_unit'
  ]::text[]) THEN
   RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','unknown_snapshot_key','field',v_key);
  END IF;
 END LOOP;
 IF p_snapshot->>'schema_version' IS DISTINCT FROM 'business-config/v1' THEN
  RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','unsupported_schema_version');
 END IF;

 IF p_snapshot ? 'response_style_json' AND pg_catalog.jsonb_typeof(p_snapshot->'response_style_json')<>'null' THEN
  v_entry:=p_snapshot->'response_style_json';
  IF pg_catalog.jsonb_typeof(v_entry)<>'object' OR v_entry->>'schema_version' IS DISTINCT FROM '1.0' THEN
   RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','response_style_schema_invalid');
  END IF;
  FOR v_key IN SELECT pg_catalog.jsonb_object_keys(v_entry) LOOP
   IF v_key<>ALL(ARRAY['schema_version','greeting_enabled','emoji_enabled','offer_help']::text[]) THEN
    RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','response_style_unknown_key','field',v_key);
   END IF;
   IF v_key<>'schema_version' AND pg_catalog.jsonb_typeof(v_entry->v_key)<>'boolean' THEN
    RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','response_style_value_not_boolean','field',v_key);
   END IF;
  END LOOP;
 END IF;

 IF p_snapshot ? 'enabled_domains_json' AND pg_catalog.jsonb_typeof(p_snapshot->'enabled_domains_json')<>'null' THEN
  v_entry:=p_snapshot->'enabled_domains_json';
  IF pg_catalog.jsonb_typeof(v_entry)<>'object' OR NOT (v_entry ?& ARRAY['schema_version','enabled_domains'])
   OR v_entry->>'schema_version' IS DISTINCT FROM '1.0'
   OR pg_catalog.jsonb_typeof(v_entry->'enabled_domains') IS DISTINCT FROM 'array' THEN
   RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','enabled_domains_schema_invalid');
  END IF;
  IF pg_catalog.jsonb_object_length(v_entry)<>2 THEN
   RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','enabled_domains_unknown_key');
  END IF;
  SELECT pg_catalog.count(*),pg_catalog.count(DISTINCT value)
   INTO v_count,v_distinct FROM pg_catalog.jsonb_array_elements_text(v_entry->'enabled_domains') AS d(value);
  IF v_count>16 OR v_count<>v_distinct THEN
   RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','enabled_domains_duplicate_or_too_many');
  END IF;
  FOR v_domain IN SELECT value FROM pg_catalog.jsonb_array_elements_text(v_entry->'enabled_domains') AS d(value) LOOP
   IF v_domain !~ '^[A-Z][A-Z0-9_]{0,31}$'
    OR NOT EXISTS(SELECT 1 FROM crm_control.business_config_domain_catalog WHERE domain_key=v_domain AND active) THEN
    RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','domain_not_in_platform_catalog','domain',v_domain);
   END IF;
  END LOOP;
 END IF;

 IF p_snapshot ? 'domain_configs_json' AND pg_catalog.jsonb_typeof(p_snapshot->'domain_configs_json')<>'null' THEN
  v_entry:=p_snapshot->'domain_configs_json';
  IF pg_catalog.jsonb_typeof(v_entry)<>'object' OR NOT (v_entry ?& ARRAY['schema_version','domains'])
   OR v_entry->>'schema_version' IS DISTINCT FROM '1.0'
   OR pg_catalog.jsonb_typeof(v_entry->'domains') IS DISTINCT FROM 'object'
   OR pg_catalog.jsonb_object_length(v_entry)<>2 THEN
   RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','domain_configs_schema_invalid');
  END IF;
  IF pg_catalog.jsonb_object_length(v_entry->'domains')>16 THEN
   RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','domain_configs_too_many');
  END IF;
  FOR v_domain,v_entry IN SELECT key,value FROM pg_catalog.jsonb_each(v_entry->'domains') LOOP
   IF pg_catalog.jsonb_typeof(v_entry)<>'object'
    OR pg_catalog.jsonb_object_length(v_entry)<>2
    OR pg_catalog.jsonb_typeof(v_entry->'settings')<>'object' THEN
    RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','domain_settings_shape_invalid','domain',v_domain);
   END IF;
   v_schema:=v_entry->>'config_schema_version';
   SELECT allowed_setting_keys INTO v_allowed
   FROM crm_control.business_config_domain_schema_catalog
   WHERE domain_key=v_domain AND schema_version=v_schema AND active;
   IF NOT FOUND OR NOT EXISTS(SELECT 1 FROM crm_control.business_config_domain_catalog
     WHERE domain_key=v_domain AND active) THEN
    RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','domain_schema_not_registered','domain',v_domain);
   END IF;
   v_settings:=v_entry->'settings';
   FOR v_key IN SELECT pg_catalog.jsonb_object_keys(v_settings) LOOP
    IF NOT (v_key=ANY(v_allowed)) THEN
     RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','domain_setting_not_allowed','domain',v_domain,'field',v_key);
    END IF;
    IF pg_catalog.jsonb_typeof(v_settings->v_key) IN ('object','array') THEN
     RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','domain_setting_nested_value_not_allowed','domain',v_domain,'field',v_key);
    END IF;
   END LOOP;
  END LOOP;
 END IF;

 IF p_snapshot ? 'data_sources_json' AND pg_catalog.jsonb_typeof(p_snapshot->'data_sources_json')<>'null' THEN
  v_entry:=p_snapshot->'data_sources_json';
  IF pg_catalog.jsonb_typeof(v_entry)<>'object' OR NOT (v_entry ?& ARRAY['schema_version','aliases'])
   OR v_entry->>'schema_version' IS DISTINCT FROM '1.0'
   OR pg_catalog.jsonb_typeof(v_entry->'aliases') IS DISTINCT FROM 'object'
   OR pg_catalog.jsonb_object_length(v_entry)<>2
   OR pg_catalog.jsonb_object_length(v_entry->'aliases')>16 THEN
   RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','data_sources_schema_invalid');
  END IF;
  FOR v_alias,v_entry IN SELECT key,value FROM pg_catalog.jsonb_each(v_entry->'aliases') LOOP
   IF v_alias !~ '^[a-z][a-z0-9_]{0,31}$'
    OR pg_catalog.jsonb_typeof(v_entry)<>'object'
    OR pg_catalog.jsonb_object_length(v_entry)<>2
    OR NOT (v_entry ?& ARRAY['source_type','source_name'])
    OR pg_catalog.jsonb_typeof(v_entry->'source_type') IS DISTINCT FROM 'string'
    OR pg_catalog.jsonb_typeof(v_entry->'source_name') IS DISTINCT FROM 'string'
    OR (v_entry->>'source_type') !~ '^[a-z][a-z0-9_]{0,31}
    OR pg_catalog.length(v_entry->>'source_name')>128
    OR (v_entry->>'source_name') ~ '://|[?&]' THEN
    RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','data_source_alias_invalid','alias',v_alias);
   END IF;
  END LOOP;
 END IF;

 FOREACH v_key IN ARRAY ARRAY['business_policies_json','field_mappings_json','relation_rules_json'] LOOP
  IF p_snapshot ? v_key AND pg_catalog.jsonb_typeof(p_snapshot->v_key)<>'null' THEN
   RETURN pg_catalog.jsonb_build_object('outcome','unsupported_feature','feature',v_key);
  END IF;
 END LOOP;

 IF p_snapshot ? 'price_currency_unit' AND pg_catalog.jsonb_typeof(p_snapshot->'price_currency_unit')<>'null' THEN
  IF pg_catalog.jsonb_typeof(p_snapshot->'price_currency_unit')<>'string'
   OR pg_catalog.length(p_snapshot->>'price_currency_unit')>4096
   OR pg_catalog.btrim(p_snapshot->>'price_currency_unit')='' THEN
   RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','money_unit_serialization_invalid');
  END IF;
  BEGIN
   v_unit:=(p_snapshot->>'price_currency_unit')::jsonb;
  EXCEPTION WHEN others THEN
   RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','money_unit_json_invalid');
  END;
  IF pg_catalog.jsonb_typeof(v_unit)<>'object'
   OR NOT (v_unit ?& ARRAY['schema','profile_version','currency_code','unit_definition_id',
       'source_denomination','base_unit','factor_to_base','amount_precision'])
   OR v_unit->>'schema' IS DISTINCT FROM 'money-unit/v1'
   OR pg_catalog.jsonb_typeof(v_unit->'profile_version')<>'number'
   OR (v_unit->>'profile_version') !~ '^[1-9][0-9]*$'
   OR pg_catalog.jsonb_typeof(v_unit->'currency_code')<>'string'
   OR (v_unit->>'currency_code') !~ '^[A-Z]{3}$'
   OR pg_catalog.jsonb_typeof(v_unit->'unit_definition_id')<>'string'
   OR pg_catalog.btrim(v_unit->>'unit_definition_id')=''
   OR pg_catalog.length(v_unit->>'unit_definition_id')>96
   OR pg_catalog.jsonb_typeof(v_unit->'source_denomination') IS DISTINCT FROM 'string'
   OR pg_catalog.btrim(v_unit->>'source_denomination')=''
   OR pg_catalog.length(v_unit->>'source_denomination')>96
   OR pg_catalog.jsonb_typeof(v_unit->'base_unit') IS DISTINCT FROM 'string'
   OR pg_catalog.btrim(v_unit->>'base_unit')=''
   OR pg_catalog.length(v_unit->>'base_unit')>96
   OR pg_catalog.jsonb_typeof(v_unit->'factor_to_base') IS DISTINCT FROM 'string'
   OR (v_unit->>'factor_to_base') !~ '^[0-9]+([.][0-9]+)?
   OR (v_unit->>'amount_precision') !~ '^(0|[1-9]|1[0-2])$'
   OR pg_catalog.jsonb_object_length(v_unit)<>8 THEN
   RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','money_unit_profile_schema_invalid');
  END IF;
 END IF;

 RETURN pg_catalog.jsonb_build_object('outcome','valid','schema_version','business-config/v1');
END;
$function$;

CREATE FUNCTION crm_control.protect_business_config_revision()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_policy uuid; v_days integer; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 IF TG_OP='DELETE' THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision history is redacted, never deleted';
 END IF;
 IF TG_OP='INSERT' THEN
  IF NEW.revision_status<>'DRAFT' THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='new Config revisions must start as DRAFT';
  END IF;
  SELECT policy_id,retention_days INTO v_policy,v_days FROM crm_control.retention_policies
  WHERE business_id=NEW.business_id AND record_class='business_config_revision_snapshot' AND policy_status='active';
  IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='active Config snapshot retention policy is missing'; END IF;
  NEW.revision_id:=pg_catalog.gen_random_uuid();
  NEW.created_by:=session_user::text;
  NEW.created_at:=v_now;
  NEW.updated_at:=v_now;
  NEW.snapshot_hash:=crm_control.business_config_snapshot_hash(NEW.config_snapshot);
  NEW.retention_policy_id:=v_policy;
  NEW.retention_record_class:='business_config_revision_snapshot';
  NEW.retention_terminal_at:=NULL;
  NEW.retention_expires_at:=NULL;
  NEW.retention_redacted_at:=NULL;
  NEW.validated_by:=NULL; NEW.validated_at:=NULL;
  NEW.approved_by:=NULL; NEW.approved_at:=NULL; NEW.approval_reference:=NULL;
  NEW.approved_snapshot_hash:=NULL;
  NEW.activated_by:=NULL; NEW.activated_at:=NULL; NEW.activation_evidence_id:=NULL;
  NEW.superseded_at:=NULL;
  RETURN NEW;
 END IF;

 -- Only crm_retention_worker may perform the exact bounded snapshot redaction.
 IF pg_catalog.pg_has_role(session_user,'crm_retention_worker','MEMBER')
  AND OLD.retention_redacted_at IS NULL AND NEW.retention_redacted_at IS NOT NULL
  AND NEW.config_snapshot='{}'::jsonb
  AND (pg_catalog.to_jsonb(NEW)-ARRAY['config_snapshot','retention_redacted_at']::text[])
      =(pg_catalog.to_jsonb(OLD)-ARRAY['config_snapshot','retention_redacted_at']::text[]) THEN
  NEW.retention_redacted_at:=v_now;
  RETURN NEW;
 END IF;
 IF OLD.retention_redacted_at IS NOT NULL THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='redacted Config snapshot cannot be changed or restored';
 END IF;
 IF NEW.revision_id IS DISTINCT FROM OLD.revision_id
  OR NEW.business_id IS DISTINCT FROM OLD.business_id
  OR NEW.revision_sequence IS DISTINCT FROM OLD.revision_sequence
  OR NEW.config_version IS DISTINCT FROM OLD.config_version
  OR NEW.schema_version IS DISTINCT FROM OLD.schema_version
  OR NEW.previous_revision_id IS DISTINCT FROM OLD.previous_revision_id
  OR NEW.rollback_source_revision_id IS DISTINCT FROM OLD.rollback_source_revision_id
  OR NEW.source_system_key IS DISTINCT FROM OLD.source_system_key
  OR NEW.source_record_id IS DISTINCT FROM OLD.source_record_id
  OR NEW.legacy_source_updated_at IS DISTINCT FROM OLD.legacy_source_updated_at
  OR NEW.retention_policy_id IS DISTINCT FROM OLD.retention_policy_id
  OR NEW.retention_record_class IS DISTINCT FROM OLD.retention_record_class
  OR NEW.retention_terminal_at IS DISTINCT FROM OLD.retention_terminal_at
  OR NEW.retention_expires_at IS DISTINCT FROM OLD.retention_expires_at
  OR NEW.retention_redacted_at IS DISTINCT FROM OLD.retention_redacted_at THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision identity, provenance and retention assignment are immutable';
 END IF;

 IF OLD.revision_status='DRAFT' AND NEW.revision_status='DRAFT' THEN
  IF (pg_catalog.to_jsonb(NEW)-ARRAY['config_snapshot','snapshot_hash','change_reason','effective_at','expires_at','updated_at']::text[])
    IS DISTINCT FROM
     (pg_catalog.to_jsonb(OLD)-ARRAY['config_snapshot','snapshot_hash','change_reason','effective_at','expires_at','updated_at']::text[]) THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='only DRAFT snapshot, reason and validity window may be edited';
  END IF;
  NEW.snapshot_hash:=crm_control.business_config_snapshot_hash(NEW.config_snapshot);
  NEW.updated_at:=v_now;
  RETURN NEW;
 END IF;

 IF NEW.revision_status IS DISTINCT FROM OLD.revision_status THEN
  IF NOT (
   (OLD.revision_status='DRAFT' AND NEW.revision_status IN ('VALIDATED','CANCELLED'))
   OR (OLD.revision_status='VALIDATED' AND NEW.revision_status IN ('APPROVED','REJECTED'))
   OR (OLD.revision_status='APPROVED' AND NEW.revision_status='ACTIVE')
   OR (OLD.revision_status='ACTIVE' AND NEW.revision_status='SUPERSEDED')
  ) THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='invalid Config revision state transition';
  END IF;
  IF NEW.config_snapshot IS DISTINCT FROM OLD.config_snapshot OR NEW.snapshot_hash IS DISTINCT FROM OLD.snapshot_hash THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='validated Config snapshot is immutable';
  END IF;
  NEW.updated_at:=v_now;
  CASE NEW.revision_status
   WHEN 'VALIDATED' THEN
    PERFORM crm_control.assert_platform_capability('crm_platform_admin');
    NEW.validated_by:=session_user::text; NEW.validated_at:=v_now;
   WHEN 'CANCELLED' THEN
    PERFORM crm_control.assert_platform_capability('crm_platform_admin');
   WHEN 'REJECTED' THEN
    PERFORM crm_control.assert_platform_capability('crm_config_approver');
   WHEN 'APPROVED' THEN
    PERFORM crm_control.assert_platform_capability('crm_config_approver');
    IF NEW.approval_reference IS NULL OR pg_catalog.btrim(NEW.approval_reference)='' THEN
     RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='approval evidence reference is required';
    END IF;
    NEW.approved_by:=session_user::text; NEW.approved_at:=v_now;
    NEW.approved_snapshot_hash:=OLD.snapshot_hash;
   WHEN 'ACTIVE' THEN
    PERFORM crm_control.assert_platform_capability('crm_config_activator');
    NEW.activated_by:=session_user::text; NEW.activated_at:=v_now;
    IF NEW.activation_evidence_id IS NULL THEN
     RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='verified C1/D activation evidence is required';
    END IF;
   WHEN 'SUPERSEDED' THEN
    PERFORM crm_control.assert_platform_capability('crm_config_activator');
    NEW.superseded_at:=v_now;
  END CASE;
  IF NEW.revision_status IN ('SUPERSEDED','REJECTED','CANCELLED') THEN
   SELECT retention_days INTO v_days FROM crm_control.retention_policies WHERE policy_id=OLD.retention_policy_id;
   NEW.retention_terminal_at:=v_now;
   NEW.retention_expires_at:=v_now+pg_catalog.make_interval(days=>v_days);
  END IF;
  RETURN NEW;
 END IF;
 RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision permits only DRAFT edits or a legal lifecycle transition';
END;
$function$;

CREATE TRIGGER business_config_revision_protect
BEFORE INSERT OR UPDATE OR DELETE ON crm_control.business_config_revisions
FOR EACH ROW EXECUTE FUNCTION crm_control.protect_business_config_revision();

CREATE FUNCTION crm_control.protect_business_config_revision_audit()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_policy uuid; v_days integer; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 IF TG_OP='DELETE' THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config audit rows are redacted, never deleted'; END IF;
 IF TG_OP='UPDATE' THEN
  IF pg_catalog.pg_has_role(session_user,'crm_retention_worker','MEMBER')
   AND OLD.retention_redacted_at IS NULL AND NEW.retention_redacted_at IS NOT NULL
   AND NEW.event_metadata='{}'::jsonb
   AND (pg_catalog.to_jsonb(NEW)-ARRAY['event_metadata','retention_redacted_at']::text[])
     =(pg_catalog.to_jsonb(OLD)-ARRAY['event_metadata','retention_redacted_at']::text[]) THEN
   NEW.retention_redacted_at:=v_now;
   RETURN NEW;
  END IF;
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config audit events are immutable except for bounded retention redaction';
 END IF;
 SELECT policy_id,retention_days INTO v_policy,v_days FROM crm_control.retention_policies
 WHERE business_id=NEW.business_id AND record_class='business_config_revision_audit' AND policy_status='active';
 IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='active Config audit retention policy is missing'; END IF;
 NEW.actor_principal:=session_user::text;
 NEW.occurred_at:=v_now;
 NEW.retention_policy_id:=v_policy;
 NEW.retention_record_class:='business_config_revision_audit';
 NEW.retention_expires_at:=v_now+pg_catalog.make_interval(days=>v_days);
 NEW.retention_redacted_at:=NULL;
 RETURN NEW;
END;
$function$;
CREATE TRIGGER business_config_revision_audit_protect
BEFORE INSERT OR UPDATE OR DELETE ON crm_control.business_config_revision_audit
FOR EACH ROW EXECUTE FUNCTION crm_control.protect_business_config_revision_audit();

CREATE FUNCTION crm_control.protect_business_config_stream()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_status text; v_business text;
BEGIN
 IF TG_OP='DELETE' THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config stream identity cannot be deleted'; END IF;
 IF TG_OP='INSERT' THEN
  PERFORM crm_control.assert_platform_capability('crm_platform_admin');
  IF NEW.current_revision_id IS NOT NULL OR NEW.next_revision_sequence<>1 OR NEW.pointer_version<>0 THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='new Config stream must have an empty pointer and initial sequence';
  END IF;
  NEW.updated_at:=pg_catalog.clock_timestamp();
  RETURN NEW;
 END IF;
 IF NEW.business_id IS DISTINCT FROM OLD.business_id THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config stream Business_ID is immutable';
 END IF;
 IF NEW.next_revision_sequence<>OLD.next_revision_sequence THEN
  PERFORM crm_control.assert_platform_capability('crm_platform_admin');
  IF NEW.next_revision_sequence<>OLD.next_revision_sequence+1
   OR NEW.current_revision_id IS DISTINCT FROM OLD.current_revision_id
   OR NEW.pointer_version<>OLD.pointer_version THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision sequence may advance by exactly one without changing pointer';
  END IF;
 ELSIF NEW.current_revision_id IS DISTINCT FROM OLD.current_revision_id THEN
  PERFORM crm_control.assert_platform_capability('crm_config_activator');
  IF NEW.pointer_version<>OLD.pointer_version+1
   OR NEW.next_revision_sequence<>OLD.next_revision_sequence THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config pointer requires exact CAS version increment';
  END IF;
  IF NEW.current_revision_id IS NOT NULL THEN
   SELECT revision_status,business_id INTO v_status,v_business
   FROM crm_control.business_config_revisions WHERE revision_id=NEW.current_revision_id;
   IF NOT FOUND OR v_status<>'ACTIVE' OR v_business<>NEW.business_id THEN
    RAISE EXCEPTION USING ERRCODE='23514',MESSAGE='current Config pointer must reference an ACTIVE same-Business revision';
   END IF;
  END IF;
 ELSE
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config stream update has no permitted state change';
 END IF;
 NEW.updated_at:=pg_catalog.clock_timestamp();
 RETURN NEW;
END;
$function$;
CREATE TRIGGER business_config_stream_protect
BEFORE INSERT OR UPDATE OR DELETE ON crm_control.business_config_stream
FOR EACH ROW EXECUTE FUNCTION crm_control.protect_business_config_stream();



CREATE FUNCTION crm_control.find_business_config_request(
 p_business_id text,p_idempotency_key text,p_request_fingerprint text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_event crm_control.business_config_revision_audit%ROWTYPE;
BEGIN
 -- Serialize equal Business/idempotency-key requests before checking the audit ledger.
 PERFORM pg_catalog.pg_advisory_xact_lock(
  pg_catalog.hashtext(p_business_id),pg_catalog.hashtext(p_idempotency_key)
 );
 SELECT * INTO v_event FROM crm_control.business_config_revision_audit
 WHERE business_id=p_business_id AND idempotency_key=p_idempotency_key
 ORDER BY occurred_at,event_id LIMIT 1;
 IF NOT FOUND THEN RETURN NULL; END IF;
 IF v_event.request_fingerprint<>p_request_fingerprint THEN
  RETURN pg_catalog.jsonb_build_object('outcome','idempotency_conflict');
 END IF;
 RETURN v_event.event_metadata;
END;
$function$;

CREATE FUNCTION crm_control.record_business_config_audit(
 p_business_id text,p_revision_id uuid,p_event_type text,p_idempotency_key text,
 p_request_fingerprint text,p_reason text,p_metadata jsonb
)
RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_id uuid;
BEGIN
 INSERT INTO crm_control.business_config_revision_audit(
  business_id,revision_id,event_type,idempotency_key,request_fingerprint,
  actor_principal,reason,event_metadata
 ) VALUES(
  p_business_id,p_revision_id,p_event_type,p_idempotency_key,p_request_fingerprint,
  session_user::text,p_reason,coalesce(p_metadata,'{}'::jsonb)
 ) RETURNING event_id INTO v_id;
 RETURN v_id;
END;
$function$;

CREATE FUNCTION crm_control.create_business_config_draft(
 p_business_id text,p_expected_current_revision_id uuid,p_snapshot jsonb,
 p_change_reason text,p_idempotency_key text,p_effective_at timestamptz,p_expires_at timestamptz
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE
 v_business_status text; v_stream crm_control.business_config_stream%ROWTYPE;
 v_revision uuid; v_sequence bigint; v_version text; v_fp text; v_existing jsonb;
 v_hash text; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_platform_admin');
 IF pg_catalog.btrim(coalesce(p_business_id,''))='' OR p_snapshot IS NULL
  OR pg_catalog.jsonb_typeof(p_snapshot)<>'object'
  OR pg_catalog.btrim(coalesce(p_change_reason,''))='' OR pg_catalog.length(p_change_reason)>500
  OR pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR (p_expires_at IS NOT NULL AND p_effective_at IS NOT NULL AND p_expires_at<=p_effective_at) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='Config draft inputs are missing or outside their bounded contract';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','create_draft','business_id',p_business_id,'expected_current_revision_id',p_expected_current_revision_id,
  'snapshot',p_snapshot,'change_reason',p_change_reason,'effective_at',p_effective_at,'expires_at',p_expires_at
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;

 SELECT business_status INTO v_business_status FROM crm_control.business_registry
 WHERE business_id=p_business_id FOR SHARE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','business_not_found'); END IF;
 IF v_business_status IN ('OFFBOARDING','TERMINATED') THEN
  RETURN pg_catalog.jsonb_build_object('outcome','business_not_eligible');
 END IF;
 INSERT INTO crm_control.business_config_stream(business_id)
 VALUES(p_business_id) ON CONFLICT(business_id) DO NOTHING;
 SELECT * INTO v_stream FROM crm_control.business_config_stream
 WHERE business_id=p_business_id FOR UPDATE;
 IF v_stream.current_revision_id IS DISTINCT FROM p_expected_current_revision_id THEN
  PERFORM crm_control.record_business_config_audit(
   p_business_id,NULL,'CONFIG_DRAFT_CREATE_BLOCKED',p_idempotency_key,v_fp,p_change_reason,
   pg_catalog.jsonb_build_object('outcome','version_conflict',
    'current_revision_id',v_stream.current_revision_id,'pointer_version',v_stream.pointer_version)
  );
  RETURN pg_catalog.jsonb_build_object('outcome','version_conflict',
   'current_revision_id',v_stream.current_revision_id,'pointer_version',v_stream.pointer_version);
 END IF;
 v_sequence:=v_stream.next_revision_sequence;
 v_version:='r'||v_sequence::text;
 UPDATE crm_control.business_config_stream
 SET next_revision_sequence=next_revision_sequence+1
 WHERE business_id=p_business_id;
 INSERT INTO crm_control.business_config_revisions(
  business_id,revision_sequence,config_version,revision_status,schema_version,
  config_snapshot,snapshot_hash,previous_revision_id,change_reason,effective_at,expires_at,
  retention_policy_id
 ) VALUES(
  p_business_id,v_sequence,v_version,'DRAFT','business-config/v1',
  p_snapshot,'0',v_stream.current_revision_id,p_change_reason,coalesce(p_effective_at,v_now),p_expires_at,
  (SELECT policy_id FROM crm_control.retention_policies
   WHERE business_id=p_business_id AND record_class='business_config_revision_snapshot' AND policy_status='active')
 ) RETURNING revision_id,snapshot_hash INTO v_revision,v_hash;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,v_revision,'CONFIG_DRAFT_CREATED',p_idempotency_key,v_fp,p_change_reason,
  pg_catalog.jsonb_build_object('outcome','draft_created','revision_id',v_revision,
   'config_version',v_version,'revision_sequence',v_sequence,'snapshot_hash',v_hash)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','draft_created','revision_id',v_revision,
  'config_version',v_version,'revision_sequence',v_sequence,'snapshot_hash',v_hash);
END;
$function$;

CREATE FUNCTION crm_control.update_business_config_draft(
 p_business_id text,p_revision_id uuid,p_snapshot jsonb,p_change_reason text,
 p_idempotency_key text,p_effective_at timestamptz,p_expires_at timestamptz
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_revision crm_control.business_config_revisions%ROWTYPE;
 v_fp text; v_existing jsonb; v_hash text;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_platform_admin');
 IF p_snapshot IS NULL OR pg_catalog.jsonb_typeof(p_snapshot)<>'object'
  OR pg_catalog.btrim(coalesce(p_change_reason,''))='' OR pg_catalog.length(p_change_reason)>500
  OR pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR (p_expires_at IS NOT NULL AND p_effective_at IS NOT NULL AND p_expires_at<=p_effective_at) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='Config draft update inputs are invalid';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','update_draft','business_id',p_business_id,'revision_id',p_revision_id,
  'snapshot',p_snapshot,'change_reason',p_change_reason,'effective_at',p_effective_at,'expires_at',p_expires_at
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','revision_not_found'); END IF;
 IF v_revision.revision_status<>'DRAFT' OR v_revision.retention_redacted_at IS NOT NULL THEN
  RETURN pg_catalog.jsonb_build_object('outcome','draft_not_editable','revision_status',v_revision.revision_status);
 END IF;
 UPDATE crm_control.business_config_revisions
 SET config_snapshot=p_snapshot,change_reason=p_change_reason,
  effective_at=coalesce(p_effective_at,effective_at),expires_at=p_expires_at
 WHERE revision_id=p_revision_id AND business_id=p_business_id
 RETURNING snapshot_hash INTO v_hash;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_DRAFT_UPDATED',p_idempotency_key,v_fp,p_change_reason,
  pg_catalog.jsonb_build_object('outcome','draft_updated','revision_id',p_revision_id,'snapshot_hash',v_hash)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','draft_updated','revision_id',p_revision_id,'snapshot_hash',v_hash);
END;
$function$;

CREATE FUNCTION crm_control.validate_business_config_draft(
 p_business_id text,p_revision_id uuid,p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_revision crm_control.business_config_revisions%ROWTYPE;
 v_fp text; v_existing jsonb; v_result jsonb;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_platform_admin');
 IF pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR pg_catalog.btrim(coalesce(p_reason,''))='' OR pg_catalog.length(p_reason)>500 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='validation idempotency key and reason are required';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','validate_draft','business_id',p_business_id,'revision_id',p_revision_id
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','revision_not_found'); END IF;
 IF v_revision.revision_status<>'DRAFT' OR v_revision.retention_redacted_at IS NOT NULL THEN
  RETURN pg_catalog.jsonb_build_object('outcome','draft_not_validatable','revision_status',v_revision.revision_status);
 END IF;
 v_result:=crm_control.validate_business_config_snapshot(v_revision.config_snapshot);
 IF v_result->>'outcome'<>'valid' THEN
  PERFORM crm_control.record_business_config_audit(
   p_business_id,p_revision_id,'CONFIG_VALIDATION_FAILED',p_idempotency_key,v_fp,p_reason,
   pg_catalog.jsonb_build_object('outcome',v_result->>'outcome','error_code',v_result->>'error_code',
    'feature',v_result->>'feature','field',v_result->>'field','domain',v_result->>'domain')
  );
  RETURN v_result||pg_catalog.jsonb_build_object('revision_id',p_revision_id);
 END IF;
 UPDATE crm_control.business_config_revisions SET revision_status='VALIDATED'
 WHERE business_id=p_business_id AND revision_id=p_revision_id;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_VALIDATED',p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','validated','revision_id',p_revision_id,
   'snapshot_hash',v_revision.snapshot_hash,'schema_version',v_revision.schema_version)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','validated','revision_id',p_revision_id,
  'snapshot_hash',v_revision.snapshot_hash,'schema_version',v_revision.schema_version);
END;
$function$;

CREATE FUNCTION crm_control.approve_business_config_revision(
 p_business_id text,p_revision_id uuid,p_expected_snapshot_hash text,
 p_approval_reference text,p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_revision crm_control.business_config_revisions%ROWTYPE;
 v_fp text; v_existing jsonb;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_config_approver');
 IF pg_catalog.btrim(coalesce(p_expected_snapshot_hash,'')) !~ '^[0-9a-f]{64}$'
  OR pg_catalog.btrim(coalesce(p_approval_reference,''))='' OR pg_catalog.length(p_approval_reference)>500
  OR pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR pg_catalog.btrim(coalesce(p_reason,''))='' OR pg_catalog.length(p_reason)>500 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='Config approval inputs are invalid';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','approve','business_id',p_business_id,'revision_id',p_revision_id,
  'snapshot_hash',p_expected_snapshot_hash,'approval_reference',p_approval_reference
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','revision_not_found'); END IF;
 IF v_revision.revision_status<>'VALIDATED' THEN
  RETURN pg_catalog.jsonb_build_object('outcome','revision_not_approvable','revision_status',v_revision.revision_status);
 END IF;
 IF v_revision.snapshot_hash<>p_expected_snapshot_hash THEN
  RETURN pg_catalog.jsonb_build_object('outcome','snapshot_hash_conflict');
 END IF;
 IF v_revision.created_by=session_user::text THEN
  RETURN pg_catalog.jsonb_build_object('outcome','independent_approval_required');
 END IF;
 UPDATE crm_control.business_config_revisions
 SET revision_status='APPROVED',approval_reference=p_approval_reference
 WHERE business_id=p_business_id AND revision_id=p_revision_id;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_APPROVED',p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','approved','revision_id',p_revision_id,
   'snapshot_hash',p_expected_snapshot_hash,'approval_reference',p_approval_reference)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','approved','revision_id',p_revision_id,
  'snapshot_hash',p_expected_snapshot_hash);
END;
$function$;

CREATE FUNCTION crm_control.activate_business_config_revision(
 p_business_id text,p_revision_id uuid,p_expected_current_revision_id uuid,
 p_expected_snapshot_hash text,p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE
 v_business_status text; v_stream crm_control.business_config_stream%ROWTYPE;
 v_revision crm_control.business_config_revisions%ROWTYPE;
 v_previous crm_control.business_config_revisions%ROWTYPE;
 v_evidence crm_control.business_config_activation_evidence%ROWTYPE;
 v_unit_text text; v_validation jsonb; v_fp text; v_existing jsonb; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_config_activator');
 IF pg_catalog.btrim(coalesce(p_expected_snapshot_hash,'')) !~ '^[0-9a-f]{64}$'
  OR pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR pg_catalog.btrim(coalesce(p_reason,''))='' OR pg_catalog.length(p_reason)>500 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='Config activation inputs are invalid';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','activate','business_id',p_business_id,'revision_id',p_revision_id,
  'expected_current_revision_id',p_expected_current_revision_id,'snapshot_hash',p_expected_snapshot_hash
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;

 SELECT business_status INTO v_business_status FROM crm_control.business_registry
 WHERE business_id=p_business_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','business_not_found'); END IF;
 IF v_business_status<>'ACTIVE' THEN RETURN pg_catalog.jsonb_build_object('outcome','business_not_active'); END IF;
 SELECT * INTO v_stream FROM crm_control.business_config_stream
 WHERE business_id=p_business_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','config_stream_not_found'); END IF;
 IF v_stream.current_revision_id IS DISTINCT FROM p_expected_current_revision_id THEN
  RETURN pg_catalog.jsonb_build_object('outcome','version_conflict',
   'current_revision_id',v_stream.current_revision_id,'pointer_version',v_stream.pointer_version);
 END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','revision_not_found'); END IF;
 IF v_revision.revision_status<>'APPROVED' THEN
  RETURN pg_catalog.jsonb_build_object('outcome','revision_not_approved','revision_status',v_revision.revision_status);
 END IF;
 IF v_revision.previous_revision_id IS DISTINCT FROM p_expected_current_revision_id THEN
  RETURN pg_catalog.jsonb_build_object('outcome','version_conflict','reason','draft_previous_revision_mismatch');
 END IF;
 IF v_revision.snapshot_hash<>p_expected_snapshot_hash
  OR v_revision.approved_snapshot_hash IS DISTINCT FROM p_expected_snapshot_hash THEN
  RETURN pg_catalog.jsonb_build_object('outcome','snapshot_hash_conflict');
 END IF;
 IF v_revision.created_by=session_user::text OR v_revision.approved_by=session_user::text THEN
  RETURN pg_catalog.jsonb_build_object('outcome','independent_activation_required');
 END IF;
 IF v_revision.effective_at>v_now OR (v_revision.expires_at IS NOT NULL AND v_revision.expires_at<=v_now) THEN
  RETURN pg_catalog.jsonb_build_object('outcome','revision_outside_effective_window');
 END IF;
 v_validation:=crm_control.validate_business_config_snapshot(v_revision.config_snapshot);
 IF v_validation->>'outcome'<>'valid' THEN
  RETURN pg_catalog.jsonb_build_object('outcome','activation_blocked_invalid_snapshot','validation',v_validation);
 END IF;
 v_unit_text:=v_revision.config_snapshot->>'price_currency_unit';
 IF v_unit_text IS NULL THEN
  RETURN pg_catalog.jsonb_build_object('outcome','activation_blocked_money_unit_not_verified');
 END IF;
 SELECT * INTO v_evidence FROM crm_control.business_config_activation_evidence
 WHERE business_id=p_business_id AND revision_id=p_revision_id
  AND config_version=v_revision.config_version
  AND snapshot_hash=v_revision.snapshot_hash
  AND money_unit_profile_hash=crm_control.business_config_text_hash(v_unit_text)
  AND evidence_status='VERIFIED'
  AND (valid_until IS NULL OR valid_until>v_now)
  AND revoked_at IS NULL
 ORDER BY verified_at DESC,evidence_id
 LIMIT 1
 FOR SHARE;
 IF NOT FOUND THEN
  RETURN pg_catalog.jsonb_build_object('outcome','activation_blocked_source_or_money_unit_evidence_missing_or_mismatched');
 END IF;

 IF v_stream.current_revision_id IS NOT NULL THEN
  SELECT * INTO v_previous FROM crm_control.business_config_revisions
  WHERE business_id=p_business_id AND revision_id=v_stream.current_revision_id FOR UPDATE;
  IF NOT FOUND OR v_previous.revision_status<>'ACTIVE' THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config stream pointer does not reference the expected ACTIVE revision';
  END IF;
  UPDATE crm_control.business_config_revisions SET revision_status='SUPERSEDED'
  WHERE business_id=p_business_id AND revision_id=v_previous.revision_id;
 END IF;
 UPDATE crm_control.business_config_revisions
 SET revision_status='ACTIVE',activation_evidence_id=v_evidence.evidence_id
 WHERE business_id=p_business_id AND revision_id=p_revision_id;
 UPDATE crm_control.business_config_stream
 SET current_revision_id=p_revision_id,pointer_version=pointer_version+1
 WHERE business_id=p_business_id;

 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_ACTIVATED',p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','activated','revision_id',p_revision_id,
   'config_version',v_revision.config_version,'snapshot_hash',v_revision.snapshot_hash,
   'activation_evidence_id',v_evidence.evidence_id,'pointer_version',v_stream.pointer_version+1)
 );
 IF v_stream.current_revision_id IS NOT NULL THEN
  PERFORM crm_control.record_business_config_audit(
   p_business_id,v_stream.current_revision_id,'CONFIG_SUPERSEDED',p_idempotency_key,v_fp,p_reason,
   pg_catalog.jsonb_build_object('outcome','superseded','revision_id',v_stream.current_revision_id,
    'replaced_by_revision_id',p_revision_id)
  );
 END IF;
 RETURN pg_catalog.jsonb_build_object('outcome','activated','revision_id',p_revision_id,
  'config_version',v_revision.config_version,'snapshot_hash',v_revision.snapshot_hash,
  'activation_evidence_id',v_evidence.evidence_id,'pointer_version',v_stream.pointer_version+1);
END;
$function$;

CREATE FUNCTION crm_control.create_business_config_rollback_draft(
 p_business_id text,p_source_revision_id uuid,p_expected_current_revision_id uuid,
 p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_source crm_control.business_config_revisions%ROWTYPE;
 v_stream crm_control.business_config_stream%ROWTYPE; v_sequence bigint; v_version text;
 v_revision uuid; v_hash text; v_fp text; v_existing jsonb;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_platform_admin');
 IF pg_catalog.btrim(coalesce(p_business_id,''))='' OR p_source_revision_id IS NULL
  OR pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR pg_catalog.btrim(coalesce(p_reason,''))='' OR pg_catalog.length(p_reason)>500 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='rollback draft inputs are invalid';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','rollback_draft','business_id',p_business_id,'source_revision_id',p_source_revision_id,
  'expected_current_revision_id',p_expected_current_revision_id,'reason',p_reason
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 INSERT INTO crm_control.business_config_stream(business_id)
 VALUES(p_business_id) ON CONFLICT(business_id) DO NOTHING;
 SELECT * INTO v_stream FROM crm_control.business_config_stream WHERE business_id=p_business_id FOR UPDATE;
 IF v_stream.current_revision_id IS DISTINCT FROM p_expected_current_revision_id THEN
  PERFORM crm_control.record_business_config_audit(
   p_business_id,NULL,'CONFIG_ROLLBACK_DRAFT_BLOCKED',p_idempotency_key,v_fp,p_reason,
   pg_catalog.jsonb_build_object('outcome','version_conflict','current_revision_id',v_stream.current_revision_id)
  );
  RETURN pg_catalog.jsonb_build_object('outcome','version_conflict','current_revision_id',v_stream.current_revision_id);
 END IF;
 SELECT * INTO v_source FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_source_revision_id FOR SHARE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','rollback_source_not_found'); END IF;
 IF v_source.revision_status<>'SUPERSEDED' OR v_source.retention_redacted_at IS NOT NULL
  OR v_source.config_snapshot='{}'::jsonb THEN
  RETURN pg_catalog.jsonb_build_object('outcome','rollback_source_not_eligible');
 END IF;
 v_sequence:=v_stream.next_revision_sequence; v_version:='r'||v_sequence::text;
 UPDATE crm_control.business_config_stream SET next_revision_sequence=next_revision_sequence+1
 WHERE business_id=p_business_id;
 INSERT INTO crm_control.business_config_revisions(
  business_id,revision_sequence,config_version,revision_status,schema_version,
  config_snapshot,snapshot_hash,previous_revision_id,rollback_source_revision_id,
  change_reason,effective_at,retention_policy_id
 ) VALUES(
  p_business_id,v_sequence,v_version,'DRAFT',v_source.schema_version,
  v_source.config_snapshot,'0',v_stream.current_revision_id,p_source_revision_id,
  p_reason,pg_catalog.clock_timestamp(),
  (SELECT policy_id FROM crm_control.retention_policies
   WHERE business_id=p_business_id AND record_class='business_config_revision_snapshot' AND policy_status='active')
 ) RETURNING revision_id,snapshot_hash INTO v_revision,v_hash;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,v_revision,'CONFIG_ROLLBACK_DRAFT_CREATED',p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','rollback_draft_created','revision_id',v_revision,
   'rollback_source_revision_id',p_source_revision_id,'config_version',v_version,'snapshot_hash',v_hash)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','rollback_draft_created','revision_id',v_revision,
  'rollback_source_revision_id',p_source_revision_id,'config_version',v_version,'snapshot_hash',v_hash);
END;
$function$;

CREATE FUNCTION crm_control.pin_current_config_to_response_batch(
 p_response_batch_id uuid,p_worker_id text,p_lease_generation bigint
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control,crm_runtime
AS $function$
DECLARE v_batch crm_runtime.response_batches%ROWTYPE; v_stream crm_control.business_config_stream%ROWTYPE;
 v_revision crm_control.business_config_revisions%ROWTYPE; v_evidence crm_control.business_config_activation_evidence%ROWTYPE;
 v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_runtime');
 IF p_response_batch_id IS NULL OR pg_catalog.btrim(coalesce(p_worker_id,''))=''
  OR p_lease_generation IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='response batch lease context is required';
 END IF;
 SELECT * INTO v_batch FROM crm_runtime.response_batches
 WHERE response_batch_id=p_response_batch_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','batch_not_found'); END IF;
 IF v_batch.batch_status NOT IN ('claimed','processing') OR v_batch.worker_id<>p_worker_id
  OR v_batch.lease_generation<>p_lease_generation THEN
  RETURN pg_catalog.jsonb_build_object('outcome','batch_lease_mismatch');
 END IF;
 IF v_batch.config_revision_id IS NOT NULL THEN
  RETURN pg_catalog.jsonb_build_object('outcome','already_pinned','revision_id',v_batch.config_revision_id);
 END IF;
 SELECT * INTO v_stream FROM crm_control.business_config_stream
 WHERE business_id=v_batch.business_id FOR SHARE;
 IF NOT FOUND OR v_stream.current_revision_id IS NULL THEN
  RETURN pg_catalog.jsonb_build_object('outcome','config_not_configured');
 END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=v_batch.business_id AND revision_id=v_stream.current_revision_id;
 IF NOT FOUND OR v_revision.revision_status<>'ACTIVE'
  OR v_revision.retention_redacted_at IS NOT NULL
  OR v_revision.effective_at>v_now OR (v_revision.expires_at IS NOT NULL AND v_revision.expires_at<=v_now) THEN
  RETURN pg_catalog.jsonb_build_object('outcome','current_config_not_usable');
 END IF;
 SELECT * INTO v_evidence FROM crm_control.business_config_activation_evidence
 WHERE evidence_id=v_revision.activation_evidence_id AND business_id=v_batch.business_id
  AND evidence_status='VERIFIED' AND revoked_at IS NULL AND (valid_until IS NULL OR valid_until>v_now)
  AND config_version=v_revision.config_version
  AND snapshot_hash=v_revision.snapshot_hash
  AND money_unit_profile_hash=crm_control.business_config_text_hash(v_revision.config_snapshot->>'price_currency_unit');
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','activation_evidence_not_usable'); END IF;
 UPDATE crm_runtime.response_batches SET config_revision_id=v_revision.revision_id
 WHERE response_batch_id=p_response_batch_id AND config_revision_id IS NULL;
 RETURN pg_catalog.jsonb_build_object('outcome','pinned','revision_id',v_revision.revision_id,
  'config_version',v_revision.config_version,'snapshot_hash',v_revision.snapshot_hash);
END;
$function$;

CREATE FUNCTION crm_control.read_pinned_config_for_response_batch(
 p_response_batch_id uuid,p_worker_id text,p_lease_generation bigint
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control,crm_runtime
AS $function$
DECLARE v_batch crm_runtime.response_batches%ROWTYPE; v_revision crm_control.business_config_revisions%ROWTYPE;
 v_evidence crm_control.business_config_activation_evidence%ROWTYPE;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_runtime');
 SELECT * INTO v_batch FROM crm_runtime.response_batches
 WHERE response_batch_id=p_response_batch_id;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','batch_not_found'); END IF;
 IF v_batch.batch_status NOT IN ('claimed','processing') OR v_batch.worker_id<>p_worker_id
  OR v_batch.lease_generation<>p_lease_generation THEN
  RETURN pg_catalog.jsonb_build_object('outcome','batch_lease_mismatch');
 END IF;
 IF v_batch.config_revision_id IS NULL THEN RETURN pg_catalog.jsonb_build_object('outcome','config_not_pinned'); END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=v_batch.business_id AND revision_id=v_batch.config_revision_id;
 IF NOT FOUND OR v_revision.retention_redacted_at IS NOT NULL
  OR v_revision.revision_status NOT IN ('ACTIVE','SUPERSEDED') THEN
  RETURN pg_catalog.jsonb_build_object('outcome','pinned_config_not_available');
 END IF;
 SELECT * INTO v_evidence FROM crm_control.business_config_activation_evidence
 WHERE evidence_id=v_revision.activation_evidence_id AND business_id=v_batch.business_id
  AND evidence_status='VERIFIED' AND revoked_at IS NULL AND (valid_until IS NULL OR valid_until>pg_catalog.clock_timestamp())
  AND config_version=v_revision.config_version
  AND snapshot_hash=v_revision.snapshot_hash
  AND money_unit_profile_hash=crm_control.business_config_text_hash(v_revision.config_snapshot->>'price_currency_unit');
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','pinned_config_evidence_not_usable'); END IF;
 RETURN pg_catalog.jsonb_build_object('outcome','pinned','revision_id',v_revision.revision_id,
  'config_version',v_revision.config_version,'schema_version',v_revision.schema_version,
  'snapshot_hash',v_revision.snapshot_hash,'config_snapshot',v_revision.config_snapshot);
END;
$function$;



-- Re-verification creates a new evidence row; old evidence remains auditable/revocable.
ALTER TABLE crm_control.business_config_activation_evidence
 DROP CONSTRAINT business_config_activation_evidence_business_id_revision_id_key;
CREATE INDEX business_config_activation_evidence_revision_idx
 ON crm_control.business_config_activation_evidence(business_id,revision_id,evidence_status,verified_at DESC);

CREATE FUNCTION crm_control.protect_business_config_activation_evidence()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_revision crm_control.business_config_revisions%ROWTYPE;
 v_validation jsonb; v_unit_text text; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 IF TG_OP='DELETE' THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config activation evidence is retained and revoked, never deleted';
 END IF;
 IF TG_OP='INSERT' THEN
  PERFORM crm_control.assert_platform_capability('crm_source_verifier');
  SELECT * INTO v_revision FROM crm_control.business_config_revisions
  WHERE business_id=NEW.business_id AND revision_id=NEW.revision_id FOR SHARE;
  IF NOT FOUND OR v_revision.revision_status NOT IN ('VALIDATED','APPROVED')
   OR v_revision.retention_redacted_at IS NOT NULL
   OR v_revision.config_version<>NEW.config_version
   OR v_revision.snapshot_hash<>NEW.snapshot_hash THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='activation evidence must bind the exact validated Config revision and hash';
  END IF;
  v_validation:=crm_control.validate_business_config_snapshot(v_revision.config_snapshot);
  IF v_validation->>'outcome'<>'valid' THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='activation evidence cannot bind an invalid Config snapshot';
  END IF;
  v_unit_text:=v_revision.config_snapshot->>'price_currency_unit';
  IF v_unit_text IS NULL OR crm_control.business_config_text_hash(v_unit_text)<>NEW.money_unit_profile_hash THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Money Unit Profile hash does not match the exact Config snapshot value';
  END IF;
  IF NEW.evidence_status<>'VERIFIED' OR NEW.revoked_at IS NOT NULL THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='new activation evidence must enter as VERIFIED with no revocation';
  END IF;
  NEW.verified_by:=session_user::text;
  NEW.verified_at:=v_now;
  RETURN NEW;
 END IF;
 IF NOT pg_catalog.pg_has_role(session_user,'crm_source_verifier','MEMBER') THEN
  RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='Config evidence status changes require the trusted source verifier capability';
 END IF;
 IF NEW.evidence_id IS DISTINCT FROM OLD.evidence_id
  OR NEW.business_id IS DISTINCT FROM OLD.business_id
  OR NEW.revision_id IS DISTINCT FROM OLD.revision_id
  OR NEW.config_version IS DISTINCT FROM OLD.config_version
  OR NEW.snapshot_hash IS DISTINCT FROM OLD.snapshot_hash
  OR NEW.source_binding_id IS DISTINCT FROM OLD.source_binding_id
  OR NEW.source_system_key IS DISTINCT FROM OLD.source_system_key
  OR NEW.source_schema_version IS DISTINCT FROM OLD.source_schema_version
  OR NEW.source_field_key IS DISTINCT FROM OLD.source_field_key
  OR NEW.money_unit_profile_hash IS DISTINCT FROM OLD.money_unit_profile_hash
  OR NEW.unit_definition_id IS DISTINCT FROM OLD.unit_definition_id
  OR NEW.evidence_reference IS DISTINCT FROM OLD.evidence_reference
  OR NEW.verified_by IS DISTINCT FROM OLD.verified_by
  OR NEW.verified_at IS DISTINCT FROM OLD.verified_at THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='activation evidence binding fields are immutable';
 END IF;
 IF OLD.evidence_status<>'VERIFIED'
  OR NEW.evidence_status NOT IN ('STALE','EXPIRED','REVOKED','MISMATCH','REVIEW_REQUIRED') THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='activation evidence may only move from VERIFIED to a restrictive state';
 END IF;
 IF NEW.evidence_status='REVOKED' THEN
  NEW.revoked_at:=v_now;
  IF pg_catalog.btrim(coalesce(NEW.revoked_reason,''))='' THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='evidence revocation requires a bounded reason';
  END IF;
 ELSE
  NEW.revoked_at:=NULL;
  NEW.revoked_reason:=NULL;
 END IF;
 RETURN NEW;
END;
$function$;
CREATE TRIGGER business_config_activation_evidence_protect
BEFORE INSERT OR UPDATE OR DELETE ON crm_control.business_config_activation_evidence
FOR EACH ROW EXECUTE FUNCTION crm_control.protect_business_config_activation_evidence();

-- Replace the initial trigger body with strict per-transition field allowlists.
CREATE OR REPLACE FUNCTION crm_control.protect_business_config_revision()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_policy uuid; v_days integer; v_now timestamptz:=pg_catalog.clock_timestamp();
 v_allowed text[];
BEGIN
 IF TG_OP='DELETE' THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision history is redacted, never deleted';
 END IF;
 IF TG_OP='INSERT' THEN
  IF NEW.revision_status<>'DRAFT' THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='new Config revisions must start as DRAFT';
  END IF;
  SELECT policy_id,retention_days INTO v_policy,v_days FROM crm_control.retention_policies
  WHERE business_id=NEW.business_id AND record_class='business_config_revision_snapshot' AND policy_status='active';
  IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='active Config snapshot retention policy is missing'; END IF;
  NEW.revision_id:=pg_catalog.gen_random_uuid();
  NEW.created_by:=session_user::text; NEW.created_at:=v_now; NEW.updated_at:=v_now;
  NEW.snapshot_hash:=crm_control.business_config_snapshot_hash(NEW.config_snapshot);
  NEW.retention_policy_id:=v_policy; NEW.retention_record_class:='business_config_revision_snapshot';
  NEW.retention_terminal_at:=NULL; NEW.retention_expires_at:=NULL; NEW.retention_redacted_at:=NULL;
  NEW.validated_by:=NULL; NEW.validated_at:=NULL; NEW.approved_by:=NULL; NEW.approved_at:=NULL;
  NEW.approval_reference:=NULL; NEW.approved_snapshot_hash:=NULL;
  NEW.activated_by:=NULL; NEW.activated_at:=NULL; NEW.activation_evidence_id:=NULL; NEW.superseded_at:=NULL;
  RETURN NEW;
 END IF;

 IF pg_catalog.pg_has_role(session_user,'crm_retention_worker','MEMBER')
  AND OLD.retention_redacted_at IS NULL AND NEW.retention_redacted_at IS NOT NULL
  AND NEW.config_snapshot='{}'::jsonb
  AND (pg_catalog.to_jsonb(NEW)-ARRAY['config_snapshot','retention_redacted_at']::text[])
   =(pg_catalog.to_jsonb(OLD)-ARRAY['config_snapshot','retention_redacted_at']::text[]) THEN
  NEW.retention_redacted_at:=v_now;
  RETURN NEW;
 END IF;
 IF OLD.retention_redacted_at IS NOT NULL THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='redacted Config snapshot cannot be changed or restored';
 END IF;
 IF NEW.revision_id IS DISTINCT FROM OLD.revision_id
  OR NEW.business_id IS DISTINCT FROM OLD.business_id
  OR NEW.revision_sequence IS DISTINCT FROM OLD.revision_sequence
  OR NEW.config_version IS DISTINCT FROM OLD.config_version
  OR NEW.schema_version IS DISTINCT FROM OLD.schema_version
  OR NEW.previous_revision_id IS DISTINCT FROM OLD.previous_revision_id
  OR NEW.rollback_source_revision_id IS DISTINCT FROM OLD.rollback_source_revision_id
  OR NEW.source_system_key IS DISTINCT FROM OLD.source_system_key
  OR NEW.source_record_id IS DISTINCT FROM OLD.source_record_id
  OR NEW.legacy_source_updated_at IS DISTINCT FROM OLD.legacy_source_updated_at
  OR NEW.retention_policy_id IS DISTINCT FROM OLD.retention_policy_id
  OR NEW.retention_record_class IS DISTINCT FROM OLD.retention_record_class
  OR NEW.retention_terminal_at IS DISTINCT FROM OLD.retention_terminal_at
  OR NEW.retention_expires_at IS DISTINCT FROM OLD.retention_expires_at
  OR NEW.retention_redacted_at IS DISTINCT FROM OLD.retention_redacted_at THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision identity, provenance and retention assignment are immutable';
 END IF;

 IF OLD.revision_status='DRAFT' AND NEW.revision_status='DRAFT' THEN
  v_allowed:=ARRAY['config_snapshot','snapshot_hash','change_reason','effective_at','expires_at','updated_at'];
  IF (pg_catalog.to_jsonb(NEW)-v_allowed) IS DISTINCT FROM (pg_catalog.to_jsonb(OLD)-v_allowed) THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='only DRAFT snapshot, reason and validity window may be edited';
  END IF;
  NEW.snapshot_hash:=crm_control.business_config_snapshot_hash(NEW.config_snapshot);
  NEW.updated_at:=v_now;
  RETURN NEW;
 END IF;

 IF NEW.revision_status IS DISTINCT FROM OLD.revision_status THEN
  IF OLD.revision_status='DRAFT' AND NEW.revision_status='VALIDATED' THEN
   PERFORM crm_control.assert_platform_capability('crm_platform_admin');
   v_allowed:=ARRAY['revision_status','validated_by','validated_at','updated_at'];
   NEW.validated_by:=session_user::text; NEW.validated_at:=v_now;
  ELSIF OLD.revision_status='DRAFT' AND NEW.revision_status='CANCELLED' THEN
   PERFORM crm_control.assert_platform_capability('crm_platform_admin');
   v_allowed:=ARRAY['revision_status','retention_terminal_at','retention_expires_at','updated_at'];
  ELSIF OLD.revision_status='VALIDATED' AND NEW.revision_status='APPROVED' THEN
   PERFORM crm_control.assert_platform_capability('crm_config_approver');
   IF OLD.created_by=session_user::text OR NEW.approval_reference IS NULL OR pg_catalog.btrim(NEW.approval_reference)='' THEN
    RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='independent approval with exact evidence is required';
   END IF;
   v_allowed:=ARRAY['revision_status','approval_reference','approved_by','approved_at','approved_snapshot_hash','updated_at'];
   NEW.approved_by:=session_user::text; NEW.approved_at:=v_now; NEW.approved_snapshot_hash:=OLD.snapshot_hash;
  ELSIF OLD.revision_status='VALIDATED' AND NEW.revision_status='REJECTED' THEN
   PERFORM crm_control.assert_platform_capability('crm_config_approver');
   IF OLD.created_by=session_user::text THEN
    RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='independent rejection actor is required';
   END IF;
   v_allowed:=ARRAY['revision_status','retention_terminal_at','retention_expires_at','updated_at'];
  ELSIF OLD.revision_status='APPROVED' AND NEW.revision_status='ACTIVE' THEN
   PERFORM crm_control.assert_platform_capability('crm_config_activator');
   IF OLD.created_by=session_user::text OR OLD.approved_by=session_user::text OR NEW.activation_evidence_id IS NULL THEN
    RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='independent activation and verified source/money-unit evidence are required';
   END IF;
   v_allowed:=ARRAY['revision_status','activation_evidence_id','activated_by','activated_at','updated_at'];
   NEW.activated_by:=session_user::text; NEW.activated_at:=v_now;
  ELSIF OLD.revision_status='ACTIVE' AND NEW.revision_status='SUPERSEDED' THEN
   PERFORM crm_control.assert_platform_capability('crm_config_activator');
   v_allowed:=ARRAY['revision_status','superseded_at','retention_terminal_at','retention_expires_at','updated_at'];
   NEW.superseded_at:=v_now;
  ELSE
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='invalid Config revision state transition';
  END IF;
  IF (pg_catalog.to_jsonb(NEW)-v_allowed) IS DISTINCT FROM (pg_catalog.to_jsonb(OLD)-v_allowed) THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision lifecycle transition attempted an unauthorized field change';
  END IF;
  NEW.updated_at:=v_now;
  IF NEW.revision_status IN ('SUPERSEDED','REJECTED','CANCELLED') THEN
   SELECT retention_days INTO v_days FROM crm_control.retention_policies WHERE policy_id=OLD.retention_policy_id;
   NEW.retention_terminal_at:=v_now;
   NEW.retention_expires_at:=v_now+pg_catalog.make_interval(days=>v_days);
  END IF;
  RETURN NEW;
 END IF;
 RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision permits only DRAFT edits or a legal lifecycle transition';
END;
$function$;

CREATE FUNCTION crm_control.cancel_business_config_draft(
 p_business_id text,p_revision_id uuid,p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_revision crm_control.business_config_revisions%ROWTYPE; v_fp text; v_existing jsonb;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_platform_admin');
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','cancel','business_id',p_business_id,'revision_id',p_revision_id,'reason',p_reason
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','revision_not_found'); END IF;
 IF v_revision.revision_status<>'DRAFT' THEN
  RETURN pg_catalog.jsonb_build_object('outcome','revision_not_cancellable');
 END IF;
 UPDATE crm_control.business_config_revisions SET revision_status='CANCELLED'
 WHERE business_id=p_business_id AND revision_id=p_revision_id;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_CANCELLED',p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','cancelled','revision_id',p_revision_id)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','cancelled','revision_id',p_revision_id);
END;
$function$;

CREATE FUNCTION crm_control.reject_business_config_revision(
 p_business_id text,p_revision_id uuid,p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_revision crm_control.business_config_revisions%ROWTYPE; v_fp text; v_existing jsonb;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_config_approver');
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','reject','business_id',p_business_id,'revision_id',p_revision_id,'reason',p_reason
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','revision_not_found'); END IF;
 IF v_revision.revision_status<>'VALIDATED' THEN
  RETURN pg_catalog.jsonb_build_object('outcome','revision_not_rejectable');
 END IF;
 IF v_revision.created_by=session_user::text THEN
  RETURN pg_catalog.jsonb_build_object('outcome','independent_rejection_required');
 END IF;
 UPDATE crm_control.business_config_revisions SET revision_status='REJECTED'
 WHERE business_id=p_business_id AND revision_id=p_revision_id;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_REJECTED',p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','rejected','revision_id',p_revision_id)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','rejected','revision_id',p_revision_id);
END;
$function$;



-- Extend M005's allowlisted bounded purge API for the two Package B classes.
-- A current snapshot or any snapshot referenced by a live rollback draft / open
-- response batch is never eligible, even if an expiry timestamp is tampered with.
CREATE OR REPLACE FUNCTION crm_control.purge_business_retention(
 p_business_id text,p_record_class text,p_limit integer DEFAULT 100
)
RETURNS integer
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control,crm_runtime,crm_identity
AS $function$
DECLARE
 v_table text;
 v_set text;
 v_extra text:='';
 v_count integer;
 v_actor text:=session_user::text;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_retention_worker');
 IF p_limit IS NULL OR p_limit<1 OR p_limit>500 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='purge batch size must be 1..500';
 END IF;
 IF EXISTS(
  SELECT 1 FROM crm_control.retention_holds
  WHERE business_id=p_business_id AND record_class=p_record_class AND released_at IS NULL
 ) THEN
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
  WHEN 'business_config_revision_snapshot' THEN
   v_table:='crm_control.business_config_revisions';
   v_set:='config_snapshot=''{}''::jsonb';
   v_extra:=' AND t.revision_status IN (''SUPERSEDED'',''REJECTED'',''CANCELLED'')'
    ||' AND NOT EXISTS (SELECT 1 FROM crm_control.business_config_stream s WHERE s.business_id=t.business_id AND s.current_revision_id=t.revision_id)'
    ||' AND NOT EXISTS (SELECT 1 FROM crm_control.business_config_revisions d WHERE d.business_id=t.business_id AND d.rollback_source_revision_id=t.revision_id AND d.revision_status IN (''DRAFT'',''VALIDATED'',''APPROVED''))'
    ||' AND NOT EXISTS (SELECT 1 FROM crm_runtime.response_batches b WHERE b.config_revision_id=t.revision_id AND b.batch_status IN (''pending'',''claimed'',''processing'',''retry''))';
  WHEN 'business_config_revision_audit' THEN
   v_table:='crm_control.business_config_revision_audit';
   v_set:='event_metadata=''{}''::jsonb';
  ELSE
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='record class is not enabled for Business purge';
 END CASE;

 EXECUTE pg_catalog.format(
  'WITH picked AS (SELECT t.ctid FROM %s t WHERE t.business_id=$1 AND t.retention_record_class=$2 AND t.retention_expires_at<=pg_catalog.clock_timestamp() AND t.retention_redacted_at IS NULL %s ORDER BY t.retention_expires_at LIMIT $3 FOR UPDATE OF t SKIP LOCKED) UPDATE %s t SET %s,retention_redacted_at=pg_catalog.clock_timestamp() FROM picked WHERE t.ctid=picked.ctid',
  v_table,v_extra,v_table,v_set
 ) USING p_business_id,p_record_class,p_limit;

 GET DIAGNOSTICS v_count=ROW_COUNT;
 INSERT INTO crm_control.retention_purge_operations(
  business_id,purged_record_class,records_redacted,actor_principal,operation_metadata
 ) VALUES(
  p_business_id,p_record_class,v_count,v_actor,
  pg_catalog.jsonb_build_object('batch_limit',p_limit,'migration','006_phase1_business_config_revision_engine')
 );
 RETURN v_count;
END;
$function$;

-- Restrict all storage to owner/definer functions. The three operator/runtime
-- capability groups receive only exact API signatures; no direct table access.
REVOKE ALL ON TABLE
 crm_control.business_config_domain_catalog,
 crm_control.business_config_domain_schema_catalog,
 crm_control.business_config_revisions,
 crm_control.business_config_stream,
 crm_control.business_config_activation_evidence,
 crm_control.business_config_revision_audit
 FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_source_verifier,crm_retention_worker;

REVOKE ALL ON FUNCTION crm_control.business_config_snapshot_hash(jsonb) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.business_config_text_hash(text) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.validate_business_config_snapshot(jsonb) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.protect_business_config_revision() FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.protect_business_config_revision_audit() FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.protect_business_config_stream() FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.protect_business_config_activation_evidence() FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.find_business_config_request(text,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.record_business_config_audit(text,uuid,text,text,text,text,jsonb) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;

REVOKE ALL ON FUNCTION crm_control.create_business_config_draft(text,uuid,jsonb,text,text,timestamptz,timestamptz) FROM PUBLIC,crm_runtime,crm_migrator,crm_config_approver,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.update_business_config_draft(text,uuid,jsonb,text,text,timestamptz,timestamptz) FROM PUBLIC,crm_runtime,crm_migrator,crm_config_approver,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.validate_business_config_draft(text,uuid,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_config_approver,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.cancel_business_config_draft(text,uuid,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_config_approver,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.reject_business_config_revision(text,uuid,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.approve_business_config_revision(text,uuid,text,text,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.activate_business_config_revision(text,uuid,uuid,text,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver;
REVOKE ALL ON FUNCTION crm_control.create_business_config_rollback_draft(text,uuid,uuid,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_config_approver,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.pin_current_config_to_response_batch(uuid,text,bigint) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.read_pinned_config_for_response_batch(uuid,text,bigint) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator;

GRANT USAGE ON SCHEMA crm_control TO crm_platform_admin,crm_config_approver,crm_config_activator,crm_runtime;
GRANT EXECUTE ON FUNCTION crm_control.create_business_config_draft(text,uuid,jsonb,text,text,timestamptz,timestamptz) TO crm_platform_admin;
GRANT EXECUTE ON FUNCTION crm_control.update_business_config_draft(text,uuid,jsonb,text,text,timestamptz,timestamptz) TO crm_platform_admin;
GRANT EXECUTE ON FUNCTION crm_control.validate_business_config_draft(text,uuid,text,text) TO crm_platform_admin;
GRANT EXECUTE ON FUNCTION crm_control.cancel_business_config_draft(text,uuid,text,text) TO crm_platform_admin;
GRANT EXECUTE ON FUNCTION crm_control.reject_business_config_revision(text,uuid,text,text) TO crm_config_approver;
GRANT EXECUTE ON FUNCTION crm_control.approve_business_config_revision(text,uuid,text,text,text,text) TO crm_config_approver;
GRANT EXECUTE ON FUNCTION crm_control.activate_business_config_revision(text,uuid,uuid,text,text,text) TO crm_config_activator;
GRANT EXECUTE ON FUNCTION crm_control.create_business_config_rollback_draft(text,uuid,uuid,text,text) TO crm_platform_admin;
GRANT EXECUTE ON FUNCTION crm_control.pin_current_config_to_response_batch(uuid,text,bigint) TO crm_runtime;
GRANT EXECUTE ON FUNCTION crm_control.read_pinned_config_for_response_batch(uuid,text,bigint) TO crm_runtime;

INSERT INTO crm_control.schema_migrations(migration_id,description,checksum_sha256)
VALUES(
 '006_phase1_business_config_revision_engine',
 'Add immutable Business Config revision ledger, guarded lifecycle APIs and retention classes',
 '0000000000000000000000000000000000000000000000000000000000000000'
);

COMMIT;

    OR pg_catalog.length(v_entry->>'source_type')>64
    OR pg_catalog.length(v_entry->>'source_name')>128
    OR (v_entry->>'source_name') ~ '://|[?&]' THEN
    RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','data_source_alias_invalid','alias',v_alias);
   END IF;
  END LOOP;
 END IF;

 FOREACH v_key IN ARRAY ARRAY['business_policies_json','field_mappings_json','relation_rules_json'] LOOP
  IF p_snapshot ? v_key AND pg_catalog.jsonb_typeof(p_snapshot->v_key)<>'null' THEN
   RETURN pg_catalog.jsonb_build_object('outcome','unsupported_feature','feature',v_key);
  END IF;
 END LOOP;

 IF p_snapshot ? 'price_currency_unit' AND pg_catalog.jsonb_typeof(p_snapshot->'price_currency_unit')<>'null' THEN
  IF pg_catalog.jsonb_typeof(p_snapshot->'price_currency_unit')<>'string'
   OR pg_catalog.length(p_snapshot->>'price_currency_unit')>4096
   OR pg_catalog.btrim(p_snapshot->>'price_currency_unit')='' THEN
   RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','money_unit_serialization_invalid');
  END IF;
  BEGIN
   v_unit:=(p_snapshot->>'price_currency_unit')::jsonb;
  EXCEPTION WHEN others THEN
   RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','money_unit_json_invalid');
  END;
  IF pg_catalog.jsonb_typeof(v_unit)<>'object'
   OR v_unit->>'schema' IS DISTINCT FROM 'money-unit/v1'
   OR pg_catalog.jsonb_typeof(v_unit->'profile_version')<>'number'
   OR (v_unit->>'profile_version') !~ '^[1-9][0-9]*$'
   OR pg_catalog.jsonb_typeof(v_unit->'currency_code')<>'string'
   OR (v_unit->>'currency_code') !~ '^[A-Z]{3}$'
   OR pg_catalog.jsonb_typeof(v_unit->'unit_definition_id')<>'string'
   OR pg_catalog.btrim(v_unit->>'unit_definition_id')=''
   OR pg_catalog.jsonb_typeof(v_unit->'source_denomination')<>'string'
   OR pg_catalog.btrim(v_unit->>'source_denomination')=''
   OR pg_catalog.jsonb_typeof(v_unit->'base_unit')<>'string'
   OR pg_catalog.btrim(v_unit->>'base_unit')=''
   OR pg_catalog.jsonb_typeof(v_unit->'factor_to_base')<>'string'
   OR (v_unit->>'factor_to_base') !~ '^[0-9]+([.][0-9]+)?$'
   OR pg_catalog.jsonb_typeof(v_unit->'amount_precision')<>'number'
   OR (v_unit->>'amount_precision') !~ '^(0|[1-9]|1[0-2])$'
   OR pg_catalog.jsonb_object_length(v_unit)<>8 THEN
   RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','money_unit_profile_schema_invalid');
  END IF;
 END IF;

 RETURN pg_catalog.jsonb_build_object('outcome','valid','schema_version','business-config/v1');
END;
$function$;

CREATE FUNCTION crm_control.protect_business_config_revision()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_policy uuid; v_days integer; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 IF TG_OP='DELETE' THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision history is redacted, never deleted';
 END IF;
 IF TG_OP='INSERT' THEN
  IF NEW.revision_status<>'DRAFT' THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='new Config revisions must start as DRAFT';
  END IF;
  SELECT policy_id,retention_days INTO v_policy,v_days FROM crm_control.retention_policies
  WHERE business_id=NEW.business_id AND record_class='business_config_revision_snapshot' AND policy_status='active';
  IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='active Config snapshot retention policy is missing'; END IF;
  NEW.revision_id:=pg_catalog.gen_random_uuid();
  NEW.created_by:=session_user::text;
  NEW.created_at:=v_now;
  NEW.updated_at:=v_now;
  NEW.snapshot_hash:=crm_control.business_config_snapshot_hash(NEW.config_snapshot);
  NEW.retention_policy_id:=v_policy;
  NEW.retention_record_class:='business_config_revision_snapshot';
  NEW.retention_terminal_at:=NULL;
  NEW.retention_expires_at:=NULL;
  NEW.retention_redacted_at:=NULL;
  NEW.validated_by:=NULL; NEW.validated_at:=NULL;
  NEW.approved_by:=NULL; NEW.approved_at:=NULL; NEW.approval_reference:=NULL;
  NEW.approved_snapshot_hash:=NULL;
  NEW.activated_by:=NULL; NEW.activated_at:=NULL; NEW.activation_evidence_id:=NULL;
  NEW.superseded_at:=NULL;
  RETURN NEW;
 END IF;

 -- Only crm_retention_worker may perform the exact bounded snapshot redaction.
 IF pg_catalog.pg_has_role(session_user,'crm_retention_worker','MEMBER')
  AND OLD.retention_redacted_at IS NULL AND NEW.retention_redacted_at IS NOT NULL
  AND NEW.config_snapshot='{}'::jsonb
  AND (pg_catalog.to_jsonb(NEW)-ARRAY['config_snapshot','retention_redacted_at']::text[])
      =(pg_catalog.to_jsonb(OLD)-ARRAY['config_snapshot','retention_redacted_at']::text[]) THEN
  NEW.retention_redacted_at:=v_now;
  RETURN NEW;
 END IF;
 IF OLD.retention_redacted_at IS NOT NULL THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='redacted Config snapshot cannot be changed or restored';
 END IF;
 IF NEW.revision_id IS DISTINCT FROM OLD.revision_id
  OR NEW.business_id IS DISTINCT FROM OLD.business_id
  OR NEW.revision_sequence IS DISTINCT FROM OLD.revision_sequence
  OR NEW.config_version IS DISTINCT FROM OLD.config_version
  OR NEW.schema_version IS DISTINCT FROM OLD.schema_version
  OR NEW.previous_revision_id IS DISTINCT FROM OLD.previous_revision_id
  OR NEW.rollback_source_revision_id IS DISTINCT FROM OLD.rollback_source_revision_id
  OR NEW.source_system_key IS DISTINCT FROM OLD.source_system_key
  OR NEW.source_record_id IS DISTINCT FROM OLD.source_record_id
  OR NEW.legacy_source_updated_at IS DISTINCT FROM OLD.legacy_source_updated_at
  OR NEW.retention_policy_id IS DISTINCT FROM OLD.retention_policy_id
  OR NEW.retention_record_class IS DISTINCT FROM OLD.retention_record_class
  OR NEW.retention_terminal_at IS DISTINCT FROM OLD.retention_terminal_at
  OR NEW.retention_expires_at IS DISTINCT FROM OLD.retention_expires_at
  OR NEW.retention_redacted_at IS DISTINCT FROM OLD.retention_redacted_at THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision identity, provenance and retention assignment are immutable';
 END IF;

 IF OLD.revision_status='DRAFT' AND NEW.revision_status='DRAFT' THEN
  IF (pg_catalog.to_jsonb(NEW)-ARRAY['config_snapshot','snapshot_hash','change_reason','effective_at','expires_at','updated_at']::text[])
    IS DISTINCT FROM
     (pg_catalog.to_jsonb(OLD)-ARRAY['config_snapshot','snapshot_hash','change_reason','effective_at','expires_at','updated_at']::text[]) THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='only DRAFT snapshot, reason and validity window may be edited';
  END IF;
  NEW.snapshot_hash:=crm_control.business_config_snapshot_hash(NEW.config_snapshot);
  NEW.updated_at:=v_now;
  RETURN NEW;
 END IF;

 IF NEW.revision_status IS DISTINCT FROM OLD.revision_status THEN
  IF NOT (
   (OLD.revision_status='DRAFT' AND NEW.revision_status IN ('VALIDATED','CANCELLED'))
   OR (OLD.revision_status='VALIDATED' AND NEW.revision_status IN ('APPROVED','REJECTED'))
   OR (OLD.revision_status='APPROVED' AND NEW.revision_status='ACTIVE')
   OR (OLD.revision_status='ACTIVE' AND NEW.revision_status='SUPERSEDED')
  ) THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='invalid Config revision state transition';
  END IF;
  IF NEW.config_snapshot IS DISTINCT FROM OLD.config_snapshot OR NEW.snapshot_hash IS DISTINCT FROM OLD.snapshot_hash THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='validated Config snapshot is immutable';
  END IF;
  NEW.updated_at:=v_now;
  CASE NEW.revision_status
   WHEN 'VALIDATED' THEN
    PERFORM crm_control.assert_platform_capability('crm_platform_admin');
    NEW.validated_by:=session_user::text; NEW.validated_at:=v_now;
   WHEN 'CANCELLED' THEN
    PERFORM crm_control.assert_platform_capability('crm_platform_admin');
   WHEN 'REJECTED' THEN
    PERFORM crm_control.assert_platform_capability('crm_config_approver');
   WHEN 'APPROVED' THEN
    PERFORM crm_control.assert_platform_capability('crm_config_approver');
    IF NEW.approval_reference IS NULL OR pg_catalog.btrim(NEW.approval_reference)='' THEN
     RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='approval evidence reference is required';
    END IF;
    NEW.approved_by:=session_user::text; NEW.approved_at:=v_now;
    NEW.approved_snapshot_hash:=OLD.snapshot_hash;
   WHEN 'ACTIVE' THEN
    PERFORM crm_control.assert_platform_capability('crm_config_activator');
    NEW.activated_by:=session_user::text; NEW.activated_at:=v_now;
    IF NEW.activation_evidence_id IS NULL THEN
     RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='verified C1/D activation evidence is required';
    END IF;
   WHEN 'SUPERSEDED' THEN
    PERFORM crm_control.assert_platform_capability('crm_config_activator');
    NEW.superseded_at:=v_now;
  END CASE;
  IF NEW.revision_status IN ('SUPERSEDED','REJECTED','CANCELLED') THEN
   SELECT retention_days INTO v_days FROM crm_control.retention_policies WHERE policy_id=OLD.retention_policy_id;
   NEW.retention_terminal_at:=v_now;
   NEW.retention_expires_at:=v_now+pg_catalog.make_interval(days=>v_days);
  END IF;
  RETURN NEW;
 END IF;
 RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision permits only DRAFT edits or a legal lifecycle transition';
END;
$function$;

CREATE TRIGGER business_config_revision_protect
BEFORE INSERT OR UPDATE OR DELETE ON crm_control.business_config_revisions
FOR EACH ROW EXECUTE FUNCTION crm_control.protect_business_config_revision();

CREATE FUNCTION crm_control.protect_business_config_revision_audit()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_policy uuid; v_days integer; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 IF TG_OP='DELETE' THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config audit rows are redacted, never deleted'; END IF;
 IF TG_OP='UPDATE' THEN
  IF pg_catalog.pg_has_role(session_user,'crm_retention_worker','MEMBER')
   AND OLD.retention_redacted_at IS NULL AND NEW.retention_redacted_at IS NOT NULL
   AND NEW.event_metadata='{}'::jsonb
   AND (pg_catalog.to_jsonb(NEW)-ARRAY['event_metadata','retention_redacted_at']::text[])
     =(pg_catalog.to_jsonb(OLD)-ARRAY['event_metadata','retention_redacted_at']::text[]) THEN
   NEW.retention_redacted_at:=v_now;
   RETURN NEW;
  END IF;
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config audit events are immutable except for bounded retention redaction';
 END IF;
 SELECT policy_id,retention_days INTO v_policy,v_days FROM crm_control.retention_policies
 WHERE business_id=NEW.business_id AND record_class='business_config_revision_audit' AND policy_status='active';
 IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='active Config audit retention policy is missing'; END IF;
 NEW.actor_principal:=session_user::text;
 NEW.occurred_at:=v_now;
 NEW.retention_policy_id:=v_policy;
 NEW.retention_record_class:='business_config_revision_audit';
 NEW.retention_expires_at:=v_now+pg_catalog.make_interval(days=>v_days);
 NEW.retention_redacted_at:=NULL;
 RETURN NEW;
END;
$function$;
CREATE TRIGGER business_config_revision_audit_protect
BEFORE INSERT OR UPDATE OR DELETE ON crm_control.business_config_revision_audit
FOR EACH ROW EXECUTE FUNCTION crm_control.protect_business_config_revision_audit();

CREATE FUNCTION crm_control.protect_business_config_stream()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_status text; v_business text;
BEGIN
 IF TG_OP='DELETE' THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config stream identity cannot be deleted'; END IF;
 IF TG_OP='INSERT' THEN
  PERFORM crm_control.assert_platform_capability('crm_platform_admin');
  IF NEW.current_revision_id IS NOT NULL OR NEW.next_revision_sequence<>1 OR NEW.pointer_version<>0 THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='new Config stream must have an empty pointer and initial sequence';
  END IF;
  NEW.updated_at:=pg_catalog.clock_timestamp();
  RETURN NEW;
 END IF;
 IF NEW.business_id IS DISTINCT FROM OLD.business_id THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config stream Business_ID is immutable';
 END IF;
 IF NEW.next_revision_sequence<>OLD.next_revision_sequence THEN
  PERFORM crm_control.assert_platform_capability('crm_platform_admin');
  IF NEW.next_revision_sequence<>OLD.next_revision_sequence+1
   OR NEW.current_revision_id IS DISTINCT FROM OLD.current_revision_id
   OR NEW.pointer_version<>OLD.pointer_version THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision sequence may advance by exactly one without changing pointer';
  END IF;
 ELSIF NEW.current_revision_id IS DISTINCT FROM OLD.current_revision_id THEN
  PERFORM crm_control.assert_platform_capability('crm_config_activator');
  IF NEW.pointer_version<>OLD.pointer_version+1
   OR NEW.next_revision_sequence<>OLD.next_revision_sequence THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config pointer requires exact CAS version increment';
  END IF;
  IF NEW.current_revision_id IS NOT NULL THEN
   SELECT revision_status,business_id INTO v_status,v_business
   FROM crm_control.business_config_revisions WHERE revision_id=NEW.current_revision_id;
   IF NOT FOUND OR v_status<>'ACTIVE' OR v_business<>NEW.business_id THEN
    RAISE EXCEPTION USING ERRCODE='23514',MESSAGE='current Config pointer must reference an ACTIVE same-Business revision';
   END IF;
  END IF;
 ELSE
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config stream update has no permitted state change';
 END IF;
 NEW.updated_at:=pg_catalog.clock_timestamp();
 RETURN NEW;
END;
$function$;
CREATE TRIGGER business_config_stream_protect
BEFORE INSERT OR UPDATE OR DELETE ON crm_control.business_config_stream
FOR EACH ROW EXECUTE FUNCTION crm_control.protect_business_config_stream();



CREATE FUNCTION crm_control.find_business_config_request(
 p_business_id text,p_idempotency_key text,p_request_fingerprint text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_event crm_control.business_config_revision_audit%ROWTYPE;
BEGIN
 -- Serialize equal Business/idempotency-key requests before checking the audit ledger.
 PERFORM pg_catalog.pg_advisory_xact_lock(
  pg_catalog.hashtext(p_business_id),pg_catalog.hashtext(p_idempotency_key)
 );
 SELECT * INTO v_event FROM crm_control.business_config_revision_audit
 WHERE business_id=p_business_id AND idempotency_key=p_idempotency_key
 ORDER BY occurred_at,event_id LIMIT 1;
 IF NOT FOUND THEN RETURN NULL; END IF;
 IF v_event.request_fingerprint<>p_request_fingerprint THEN
  RETURN pg_catalog.jsonb_build_object('outcome','idempotency_conflict');
 END IF;
 RETURN v_event.event_metadata;
END;
$function$;

CREATE FUNCTION crm_control.record_business_config_audit(
 p_business_id text,p_revision_id uuid,p_event_type text,p_idempotency_key text,
 p_request_fingerprint text,p_reason text,p_metadata jsonb
)
RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_id uuid;
BEGIN
 INSERT INTO crm_control.business_config_revision_audit(
  business_id,revision_id,event_type,idempotency_key,request_fingerprint,
  actor_principal,reason,event_metadata
 ) VALUES(
  p_business_id,p_revision_id,p_event_type,p_idempotency_key,p_request_fingerprint,
  session_user::text,p_reason,coalesce(p_metadata,'{}'::jsonb)
 ) RETURNING event_id INTO v_id;
 RETURN v_id;
END;
$function$;

CREATE FUNCTION crm_control.create_business_config_draft(
 p_business_id text,p_expected_current_revision_id uuid,p_snapshot jsonb,
 p_change_reason text,p_idempotency_key text,p_effective_at timestamptz,p_expires_at timestamptz
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE
 v_business_status text; v_stream crm_control.business_config_stream%ROWTYPE;
 v_revision uuid; v_sequence bigint; v_version text; v_fp text; v_existing jsonb;
 v_hash text; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_platform_admin');
 IF pg_catalog.btrim(coalesce(p_business_id,''))='' OR p_snapshot IS NULL
  OR pg_catalog.jsonb_typeof(p_snapshot)<>'object'
  OR pg_catalog.btrim(coalesce(p_change_reason,''))='' OR pg_catalog.length(p_change_reason)>500
  OR pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR (p_expires_at IS NOT NULL AND p_effective_at IS NOT NULL AND p_expires_at<=p_effective_at) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='Config draft inputs are missing or outside their bounded contract';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','create_draft','business_id',p_business_id,'expected_current_revision_id',p_expected_current_revision_id,
  'snapshot',p_snapshot,'change_reason',p_change_reason,'effective_at',p_effective_at,'expires_at',p_expires_at
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;

 SELECT business_status INTO v_business_status FROM crm_control.business_registry
 WHERE business_id=p_business_id FOR SHARE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','business_not_found'); END IF;
 IF v_business_status IN ('OFFBOARDING','TERMINATED') THEN
  RETURN pg_catalog.jsonb_build_object('outcome','business_not_eligible');
 END IF;
 INSERT INTO crm_control.business_config_stream(business_id)
 VALUES(p_business_id) ON CONFLICT(business_id) DO NOTHING;
 SELECT * INTO v_stream FROM crm_control.business_config_stream
 WHERE business_id=p_business_id FOR UPDATE;
 IF v_stream.current_revision_id IS DISTINCT FROM p_expected_current_revision_id THEN
  PERFORM crm_control.record_business_config_audit(
   p_business_id,NULL,'CONFIG_DRAFT_CREATE_BLOCKED',p_idempotency_key,v_fp,p_change_reason,
   pg_catalog.jsonb_build_object('outcome','version_conflict',
    'current_revision_id',v_stream.current_revision_id,'pointer_version',v_stream.pointer_version)
  );
  RETURN pg_catalog.jsonb_build_object('outcome','version_conflict',
   'current_revision_id',v_stream.current_revision_id,'pointer_version',v_stream.pointer_version);
 END IF;
 v_sequence:=v_stream.next_revision_sequence;
 v_version:='r'||v_sequence::text;
 UPDATE crm_control.business_config_stream
 SET next_revision_sequence=next_revision_sequence+1
 WHERE business_id=p_business_id;
 INSERT INTO crm_control.business_config_revisions(
  business_id,revision_sequence,config_version,revision_status,schema_version,
  config_snapshot,snapshot_hash,previous_revision_id,change_reason,effective_at,expires_at,
  retention_policy_id
 ) VALUES(
  p_business_id,v_sequence,v_version,'DRAFT','business-config/v1',
  p_snapshot,'0',v_stream.current_revision_id,p_change_reason,coalesce(p_effective_at,v_now),p_expires_at,
  (SELECT policy_id FROM crm_control.retention_policies
   WHERE business_id=p_business_id AND record_class='business_config_revision_snapshot' AND policy_status='active')
 ) RETURNING revision_id,snapshot_hash INTO v_revision,v_hash;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,v_revision,'CONFIG_DRAFT_CREATED',p_idempotency_key,v_fp,p_change_reason,
  pg_catalog.jsonb_build_object('outcome','draft_created','revision_id',v_revision,
   'config_version',v_version,'revision_sequence',v_sequence,'snapshot_hash',v_hash)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','draft_created','revision_id',v_revision,
  'config_version',v_version,'revision_sequence',v_sequence,'snapshot_hash',v_hash);
END;
$function$;

CREATE FUNCTION crm_control.update_business_config_draft(
 p_business_id text,p_revision_id uuid,p_snapshot jsonb,p_change_reason text,
 p_idempotency_key text,p_effective_at timestamptz,p_expires_at timestamptz
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_revision crm_control.business_config_revisions%ROWTYPE;
 v_fp text; v_existing jsonb; v_hash text;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_platform_admin');
 IF p_snapshot IS NULL OR pg_catalog.jsonb_typeof(p_snapshot)<>'object'
  OR pg_catalog.btrim(coalesce(p_change_reason,''))='' OR pg_catalog.length(p_change_reason)>500
  OR pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR (p_expires_at IS NOT NULL AND p_effective_at IS NOT NULL AND p_expires_at<=p_effective_at) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='Config draft update inputs are invalid';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','update_draft','business_id',p_business_id,'revision_id',p_revision_id,
  'snapshot',p_snapshot,'change_reason',p_change_reason,'effective_at',p_effective_at,'expires_at',p_expires_at
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','revision_not_found'); END IF;
 IF v_revision.revision_status<>'DRAFT' OR v_revision.retention_redacted_at IS NOT NULL THEN
  RETURN pg_catalog.jsonb_build_object('outcome','draft_not_editable','revision_status',v_revision.revision_status);
 END IF;
 UPDATE crm_control.business_config_revisions
 SET config_snapshot=p_snapshot,change_reason=p_change_reason,
  effective_at=coalesce(p_effective_at,effective_at),expires_at=p_expires_at
 WHERE revision_id=p_revision_id AND business_id=p_business_id
 RETURNING snapshot_hash INTO v_hash;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_DRAFT_UPDATED',p_idempotency_key,v_fp,p_change_reason,
  pg_catalog.jsonb_build_object('outcome','draft_updated','revision_id',p_revision_id,'snapshot_hash',v_hash)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','draft_updated','revision_id',p_revision_id,'snapshot_hash',v_hash);
END;
$function$;

CREATE FUNCTION crm_control.validate_business_config_draft(
 p_business_id text,p_revision_id uuid,p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_revision crm_control.business_config_revisions%ROWTYPE;
 v_fp text; v_existing jsonb; v_result jsonb;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_platform_admin');
 IF pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR pg_catalog.btrim(coalesce(p_reason,''))='' OR pg_catalog.length(p_reason)>500 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='validation idempotency key and reason are required';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','validate_draft','business_id',p_business_id,'revision_id',p_revision_id
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','revision_not_found'); END IF;
 IF v_revision.revision_status<>'DRAFT' OR v_revision.retention_redacted_at IS NOT NULL THEN
  RETURN pg_catalog.jsonb_build_object('outcome','draft_not_validatable','revision_status',v_revision.revision_status);
 END IF;
 v_result:=crm_control.validate_business_config_snapshot(v_revision.config_snapshot);
 IF v_result->>'outcome'<>'valid' THEN
  PERFORM crm_control.record_business_config_audit(
   p_business_id,p_revision_id,'CONFIG_VALIDATION_FAILED',p_idempotency_key,v_fp,p_reason,
   pg_catalog.jsonb_build_object('outcome',v_result->>'outcome','error_code',v_result->>'error_code',
    'feature',v_result->>'feature','field',v_result->>'field','domain',v_result->>'domain')
  );
  RETURN v_result||pg_catalog.jsonb_build_object('revision_id',p_revision_id);
 END IF;
 UPDATE crm_control.business_config_revisions SET revision_status='VALIDATED'
 WHERE business_id=p_business_id AND revision_id=p_revision_id;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_VALIDATED',p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','validated','revision_id',p_revision_id,
   'snapshot_hash',v_revision.snapshot_hash,'schema_version',v_revision.schema_version)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','validated','revision_id',p_revision_id,
  'snapshot_hash',v_revision.snapshot_hash,'schema_version',v_revision.schema_version);
END;
$function$;

CREATE FUNCTION crm_control.approve_business_config_revision(
 p_business_id text,p_revision_id uuid,p_expected_snapshot_hash text,
 p_approval_reference text,p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_revision crm_control.business_config_revisions%ROWTYPE;
 v_fp text; v_existing jsonb;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_config_approver');
 IF pg_catalog.btrim(coalesce(p_expected_snapshot_hash,'')) !~ '^[0-9a-f]{64}$'
  OR pg_catalog.btrim(coalesce(p_approval_reference,''))='' OR pg_catalog.length(p_approval_reference)>500
  OR pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR pg_catalog.btrim(coalesce(p_reason,''))='' OR pg_catalog.length(p_reason)>500 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='Config approval inputs are invalid';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','approve','business_id',p_business_id,'revision_id',p_revision_id,
  'snapshot_hash',p_expected_snapshot_hash,'approval_reference',p_approval_reference
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','revision_not_found'); END IF;
 IF v_revision.revision_status<>'VALIDATED' THEN
  RETURN pg_catalog.jsonb_build_object('outcome','revision_not_approvable','revision_status',v_revision.revision_status);
 END IF;
 IF v_revision.snapshot_hash<>p_expected_snapshot_hash THEN
  RETURN pg_catalog.jsonb_build_object('outcome','snapshot_hash_conflict');
 END IF;
 IF v_revision.created_by=session_user::text THEN
  RETURN pg_catalog.jsonb_build_object('outcome','independent_approval_required');
 END IF;
 UPDATE crm_control.business_config_revisions
 SET revision_status='APPROVED',approval_reference=p_approval_reference
 WHERE business_id=p_business_id AND revision_id=p_revision_id;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_APPROVED',p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','approved','revision_id',p_revision_id,
   'snapshot_hash',p_expected_snapshot_hash,'approval_reference',p_approval_reference)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','approved','revision_id',p_revision_id,
  'snapshot_hash',p_expected_snapshot_hash);
END;
$function$;

CREATE FUNCTION crm_control.activate_business_config_revision(
 p_business_id text,p_revision_id uuid,p_expected_current_revision_id uuid,
 p_expected_snapshot_hash text,p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE
 v_business_status text; v_stream crm_control.business_config_stream%ROWTYPE;
 v_revision crm_control.business_config_revisions%ROWTYPE;
 v_previous crm_control.business_config_revisions%ROWTYPE;
 v_evidence crm_control.business_config_activation_evidence%ROWTYPE;
 v_unit_text text; v_validation jsonb; v_fp text; v_existing jsonb; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_config_activator');
 IF pg_catalog.btrim(coalesce(p_expected_snapshot_hash,'')) !~ '^[0-9a-f]{64}$'
  OR pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR pg_catalog.btrim(coalesce(p_reason,''))='' OR pg_catalog.length(p_reason)>500 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='Config activation inputs are invalid';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','activate','business_id',p_business_id,'revision_id',p_revision_id,
  'expected_current_revision_id',p_expected_current_revision_id,'snapshot_hash',p_expected_snapshot_hash
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;

 SELECT business_status INTO v_business_status FROM crm_control.business_registry
 WHERE business_id=p_business_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','business_not_found'); END IF;
 IF v_business_status<>'ACTIVE' THEN RETURN pg_catalog.jsonb_build_object('outcome','business_not_active'); END IF;
 SELECT * INTO v_stream FROM crm_control.business_config_stream
 WHERE business_id=p_business_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','config_stream_not_found'); END IF;
 IF v_stream.current_revision_id IS DISTINCT FROM p_expected_current_revision_id THEN
  RETURN pg_catalog.jsonb_build_object('outcome','version_conflict',
   'current_revision_id',v_stream.current_revision_id,'pointer_version',v_stream.pointer_version);
 END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','revision_not_found'); END IF;
 IF v_revision.revision_status<>'APPROVED' THEN
  RETURN pg_catalog.jsonb_build_object('outcome','revision_not_approved','revision_status',v_revision.revision_status);
 END IF;
 IF v_revision.previous_revision_id IS DISTINCT FROM p_expected_current_revision_id THEN
  RETURN pg_catalog.jsonb_build_object('outcome','version_conflict','reason','draft_previous_revision_mismatch');
 END IF;
 IF v_revision.snapshot_hash<>p_expected_snapshot_hash
  OR v_revision.approved_snapshot_hash IS DISTINCT FROM p_expected_snapshot_hash THEN
  RETURN pg_catalog.jsonb_build_object('outcome','snapshot_hash_conflict');
 END IF;
 IF v_revision.created_by=session_user::text OR v_revision.approved_by=session_user::text THEN
  RETURN pg_catalog.jsonb_build_object('outcome','independent_activation_required');
 END IF;
 IF v_revision.effective_at>v_now OR (v_revision.expires_at IS NOT NULL AND v_revision.expires_at<=v_now) THEN
  RETURN pg_catalog.jsonb_build_object('outcome','revision_outside_effective_window');
 END IF;
 v_validation:=crm_control.validate_business_config_snapshot(v_revision.config_snapshot);
 IF v_validation->>'outcome'<>'valid' THEN
  RETURN pg_catalog.jsonb_build_object('outcome','activation_blocked_invalid_snapshot','validation',v_validation);
 END IF;
 v_unit_text:=v_revision.config_snapshot->>'price_currency_unit';
 IF v_unit_text IS NULL THEN
  RETURN pg_catalog.jsonb_build_object('outcome','activation_blocked_money_unit_not_verified');
 END IF;
 SELECT * INTO v_evidence FROM crm_control.business_config_activation_evidence
 WHERE business_id=p_business_id AND revision_id=p_revision_id
  AND config_version=v_revision.config_version
  AND snapshot_hash=v_revision.snapshot_hash
  AND money_unit_profile_hash=crm_control.business_config_text_hash(v_unit_text)
  AND evidence_status='VERIFIED'
  AND (valid_until IS NULL OR valid_until>v_now)
  AND revoked_at IS NULL
 ORDER BY verified_at DESC,evidence_id
 LIMIT 1
 FOR SHARE;
 IF NOT FOUND THEN
  RETURN pg_catalog.jsonb_build_object('outcome','activation_blocked_source_or_money_unit_evidence_missing_or_mismatched');
 END IF;

 IF v_stream.current_revision_id IS NOT NULL THEN
  SELECT * INTO v_previous FROM crm_control.business_config_revisions
  WHERE business_id=p_business_id AND revision_id=v_stream.current_revision_id FOR UPDATE;
  IF NOT FOUND OR v_previous.revision_status<>'ACTIVE' THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config stream pointer does not reference the expected ACTIVE revision';
  END IF;
  UPDATE crm_control.business_config_revisions SET revision_status='SUPERSEDED'
  WHERE business_id=p_business_id AND revision_id=v_previous.revision_id;
 END IF;
 UPDATE crm_control.business_config_revisions
 SET revision_status='ACTIVE',activation_evidence_id=v_evidence.evidence_id
 WHERE business_id=p_business_id AND revision_id=p_revision_id;
 UPDATE crm_control.business_config_stream
 SET current_revision_id=p_revision_id,pointer_version=pointer_version+1
 WHERE business_id=p_business_id;

 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_ACTIVATED',p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','activated','revision_id',p_revision_id,
   'config_version',v_revision.config_version,'snapshot_hash',v_revision.snapshot_hash,
   'activation_evidence_id',v_evidence.evidence_id,'pointer_version',v_stream.pointer_version+1)
 );
 IF v_stream.current_revision_id IS NOT NULL THEN
  PERFORM crm_control.record_business_config_audit(
   p_business_id,v_stream.current_revision_id,'CONFIG_SUPERSEDED',p_idempotency_key,v_fp,p_reason,
   pg_catalog.jsonb_build_object('outcome','superseded','revision_id',v_stream.current_revision_id,
    'replaced_by_revision_id',p_revision_id)
  );
 END IF;
 RETURN pg_catalog.jsonb_build_object('outcome','activated','revision_id',p_revision_id,
  'config_version',v_revision.config_version,'snapshot_hash',v_revision.snapshot_hash,
  'activation_evidence_id',v_evidence.evidence_id,'pointer_version',v_stream.pointer_version+1);
END;
$function$;

CREATE FUNCTION crm_control.create_business_config_rollback_draft(
 p_business_id text,p_source_revision_id uuid,p_expected_current_revision_id uuid,
 p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_source crm_control.business_config_revisions%ROWTYPE;
 v_stream crm_control.business_config_stream%ROWTYPE; v_sequence bigint; v_version text;
 v_revision uuid; v_hash text; v_fp text; v_existing jsonb;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_platform_admin');
 IF pg_catalog.btrim(coalesce(p_business_id,''))='' OR p_source_revision_id IS NULL
  OR pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR pg_catalog.btrim(coalesce(p_reason,''))='' OR pg_catalog.length(p_reason)>500 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='rollback draft inputs are invalid';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','rollback_draft','business_id',p_business_id,'source_revision_id',p_source_revision_id,
  'expected_current_revision_id',p_expected_current_revision_id,'reason',p_reason
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 INSERT INTO crm_control.business_config_stream(business_id)
 VALUES(p_business_id) ON CONFLICT(business_id) DO NOTHING;
 SELECT * INTO v_stream FROM crm_control.business_config_stream WHERE business_id=p_business_id FOR UPDATE;
 IF v_stream.current_revision_id IS DISTINCT FROM p_expected_current_revision_id THEN
  PERFORM crm_control.record_business_config_audit(
   p_business_id,NULL,'CONFIG_ROLLBACK_DRAFT_BLOCKED',p_idempotency_key,v_fp,p_reason,
   pg_catalog.jsonb_build_object('outcome','version_conflict','current_revision_id',v_stream.current_revision_id)
  );
  RETURN pg_catalog.jsonb_build_object('outcome','version_conflict','current_revision_id',v_stream.current_revision_id);
 END IF;
 SELECT * INTO v_source FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_source_revision_id FOR SHARE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','rollback_source_not_found'); END IF;
 IF v_source.revision_status<>'SUPERSEDED' OR v_source.retention_redacted_at IS NOT NULL
  OR v_source.config_snapshot='{}'::jsonb THEN
  RETURN pg_catalog.jsonb_build_object('outcome','rollback_source_not_eligible');
 END IF;
 v_sequence:=v_stream.next_revision_sequence; v_version:='r'||v_sequence::text;
 UPDATE crm_control.business_config_stream SET next_revision_sequence=next_revision_sequence+1
 WHERE business_id=p_business_id;
 INSERT INTO crm_control.business_config_revisions(
  business_id,revision_sequence,config_version,revision_status,schema_version,
  config_snapshot,snapshot_hash,previous_revision_id,rollback_source_revision_id,
  change_reason,effective_at,retention_policy_id
 ) VALUES(
  p_business_id,v_sequence,v_version,'DRAFT',v_source.schema_version,
  v_source.config_snapshot,'0',v_stream.current_revision_id,p_source_revision_id,
  p_reason,pg_catalog.clock_timestamp(),
  (SELECT policy_id FROM crm_control.retention_policies
   WHERE business_id=p_business_id AND record_class='business_config_revision_snapshot' AND policy_status='active')
 ) RETURNING revision_id,snapshot_hash INTO v_revision,v_hash;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,v_revision,'CONFIG_ROLLBACK_DRAFT_CREATED',p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','rollback_draft_created','revision_id',v_revision,
   'rollback_source_revision_id',p_source_revision_id,'config_version',v_version,'snapshot_hash',v_hash)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','rollback_draft_created','revision_id',v_revision,
  'rollback_source_revision_id',p_source_revision_id,'config_version',v_version,'snapshot_hash',v_hash);
END;
$function$;

CREATE FUNCTION crm_control.pin_current_config_to_response_batch(
 p_response_batch_id uuid,p_worker_id text,p_lease_generation bigint
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control,crm_runtime
AS $function$
DECLARE v_batch crm_runtime.response_batches%ROWTYPE; v_stream crm_control.business_config_stream%ROWTYPE;
 v_revision crm_control.business_config_revisions%ROWTYPE; v_evidence crm_control.business_config_activation_evidence%ROWTYPE;
 v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_runtime');
 IF p_response_batch_id IS NULL OR pg_catalog.btrim(coalesce(p_worker_id,''))=''
  OR p_lease_generation IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='response batch lease context is required';
 END IF;
 SELECT * INTO v_batch FROM crm_runtime.response_batches
 WHERE response_batch_id=p_response_batch_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','batch_not_found'); END IF;
 IF v_batch.batch_status NOT IN ('claimed','processing') OR v_batch.worker_id<>p_worker_id
  OR v_batch.lease_generation<>p_lease_generation THEN
  RETURN pg_catalog.jsonb_build_object('outcome','batch_lease_mismatch');
 END IF;
 IF v_batch.config_revision_id IS NOT NULL THEN
  RETURN pg_catalog.jsonb_build_object('outcome','already_pinned','revision_id',v_batch.config_revision_id);
 END IF;
 SELECT * INTO v_stream FROM crm_control.business_config_stream
 WHERE business_id=v_batch.business_id FOR SHARE;
 IF NOT FOUND OR v_stream.current_revision_id IS NULL THEN
  RETURN pg_catalog.jsonb_build_object('outcome','config_not_configured');
 END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=v_batch.business_id AND revision_id=v_stream.current_revision_id;
 IF NOT FOUND OR v_revision.revision_status<>'ACTIVE'
  OR v_revision.retention_redacted_at IS NOT NULL
  OR v_revision.effective_at>v_now OR (v_revision.expires_at IS NOT NULL AND v_revision.expires_at<=v_now) THEN
  RETURN pg_catalog.jsonb_build_object('outcome','current_config_not_usable');
 END IF;
 SELECT * INTO v_evidence FROM crm_control.business_config_activation_evidence
 WHERE evidence_id=v_revision.activation_evidence_id AND business_id=v_batch.business_id
  AND evidence_status='VERIFIED' AND revoked_at IS NULL AND (valid_until IS NULL OR valid_until>v_now)
  AND config_version=v_revision.config_version
  AND snapshot_hash=v_revision.snapshot_hash
  AND money_unit_profile_hash=crm_control.business_config_text_hash(v_revision.config_snapshot->>'price_currency_unit');
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','activation_evidence_not_usable'); END IF;
 UPDATE crm_runtime.response_batches SET config_revision_id=v_revision.revision_id
 WHERE response_batch_id=p_response_batch_id AND config_revision_id IS NULL;
 RETURN pg_catalog.jsonb_build_object('outcome','pinned','revision_id',v_revision.revision_id,
  'config_version',v_revision.config_version,'snapshot_hash',v_revision.snapshot_hash);
END;
$function$;

CREATE FUNCTION crm_control.read_pinned_config_for_response_batch(
 p_response_batch_id uuid,p_worker_id text,p_lease_generation bigint
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control,crm_runtime
AS $function$
DECLARE v_batch crm_runtime.response_batches%ROWTYPE; v_revision crm_control.business_config_revisions%ROWTYPE;
 v_evidence crm_control.business_config_activation_evidence%ROWTYPE;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_runtime');
 SELECT * INTO v_batch FROM crm_runtime.response_batches
 WHERE response_batch_id=p_response_batch_id;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','batch_not_found'); END IF;
 IF v_batch.batch_status NOT IN ('claimed','processing') OR v_batch.worker_id<>p_worker_id
  OR v_batch.lease_generation<>p_lease_generation THEN
  RETURN pg_catalog.jsonb_build_object('outcome','batch_lease_mismatch');
 END IF;
 IF v_batch.config_revision_id IS NULL THEN RETURN pg_catalog.jsonb_build_object('outcome','config_not_pinned'); END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=v_batch.business_id AND revision_id=v_batch.config_revision_id;
 IF NOT FOUND OR v_revision.retention_redacted_at IS NOT NULL
  OR v_revision.revision_status NOT IN ('ACTIVE','SUPERSEDED') THEN
  RETURN pg_catalog.jsonb_build_object('outcome','pinned_config_not_available');
 END IF;
 SELECT * INTO v_evidence FROM crm_control.business_config_activation_evidence
 WHERE evidence_id=v_revision.activation_evidence_id AND business_id=v_batch.business_id
  AND evidence_status='VERIFIED' AND revoked_at IS NULL AND (valid_until IS NULL OR valid_until>pg_catalog.clock_timestamp())
  AND config_version=v_revision.config_version
  AND snapshot_hash=v_revision.snapshot_hash
  AND money_unit_profile_hash=crm_control.business_config_text_hash(v_revision.config_snapshot->>'price_currency_unit');
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','pinned_config_evidence_not_usable'); END IF;
 RETURN pg_catalog.jsonb_build_object('outcome','pinned','revision_id',v_revision.revision_id,
  'config_version',v_revision.config_version,'schema_version',v_revision.schema_version,
  'snapshot_hash',v_revision.snapshot_hash,'config_snapshot',v_revision.config_snapshot);
END;
$function$;



-- Re-verification creates a new evidence row; old evidence remains auditable/revocable.
ALTER TABLE crm_control.business_config_activation_evidence
 DROP CONSTRAINT business_config_activation_evidence_business_id_revision_id_key;
CREATE INDEX business_config_activation_evidence_revision_idx
 ON crm_control.business_config_activation_evidence(business_id,revision_id,evidence_status,verified_at DESC);

CREATE FUNCTION crm_control.protect_business_config_activation_evidence()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_revision crm_control.business_config_revisions%ROWTYPE;
 v_validation jsonb; v_unit_text text; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 IF TG_OP='DELETE' THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config activation evidence is retained and revoked, never deleted';
 END IF;
 IF TG_OP='INSERT' THEN
  PERFORM crm_control.assert_platform_capability('crm_source_verifier');
  SELECT * INTO v_revision FROM crm_control.business_config_revisions
  WHERE business_id=NEW.business_id AND revision_id=NEW.revision_id FOR SHARE;
  IF NOT FOUND OR v_revision.revision_status NOT IN ('VALIDATED','APPROVED')
   OR v_revision.retention_redacted_at IS NOT NULL
   OR v_revision.config_version<>NEW.config_version
   OR v_revision.snapshot_hash<>NEW.snapshot_hash THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='activation evidence must bind the exact validated Config revision and hash';
  END IF;
  v_validation:=crm_control.validate_business_config_snapshot(v_revision.config_snapshot);
  IF v_validation->>'outcome'<>'valid' THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='activation evidence cannot bind an invalid Config snapshot';
  END IF;
  v_unit_text:=v_revision.config_snapshot->>'price_currency_unit';
  IF v_unit_text IS NULL OR crm_control.business_config_text_hash(v_unit_text)<>NEW.money_unit_profile_hash THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Money Unit Profile hash does not match the exact Config snapshot value';
  END IF;
  IF NEW.evidence_status<>'VERIFIED' OR NEW.revoked_at IS NOT NULL THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='new activation evidence must enter as VERIFIED with no revocation';
  END IF;
  NEW.verified_by:=session_user::text;
  NEW.verified_at:=v_now;
  RETURN NEW;
 END IF;
 IF NOT pg_catalog.pg_has_role(session_user,'crm_source_verifier','MEMBER') THEN
  RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='Config evidence status changes require the trusted source verifier capability';
 END IF;
 IF NEW.evidence_id IS DISTINCT FROM OLD.evidence_id
  OR NEW.business_id IS DISTINCT FROM OLD.business_id
  OR NEW.revision_id IS DISTINCT FROM OLD.revision_id
  OR NEW.config_version IS DISTINCT FROM OLD.config_version
  OR NEW.snapshot_hash IS DISTINCT FROM OLD.snapshot_hash
  OR NEW.source_binding_id IS DISTINCT FROM OLD.source_binding_id
  OR NEW.source_system_key IS DISTINCT FROM OLD.source_system_key
  OR NEW.source_schema_version IS DISTINCT FROM OLD.source_schema_version
  OR NEW.source_field_key IS DISTINCT FROM OLD.source_field_key
  OR NEW.money_unit_profile_hash IS DISTINCT FROM OLD.money_unit_profile_hash
  OR NEW.unit_definition_id IS DISTINCT FROM OLD.unit_definition_id
  OR NEW.evidence_reference IS DISTINCT FROM OLD.evidence_reference
  OR NEW.verified_by IS DISTINCT FROM OLD.verified_by
  OR NEW.verified_at IS DISTINCT FROM OLD.verified_at THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='activation evidence binding fields are immutable';
 END IF;
 IF OLD.evidence_status<>'VERIFIED'
  OR NEW.evidence_status NOT IN ('STALE','EXPIRED','REVOKED','MISMATCH','REVIEW_REQUIRED') THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='activation evidence may only move from VERIFIED to a restrictive state';
 END IF;
 IF NEW.evidence_status='REVOKED' THEN
  NEW.revoked_at:=v_now;
  IF pg_catalog.btrim(coalesce(NEW.revoked_reason,''))='' THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='evidence revocation requires a bounded reason';
  END IF;
 ELSE
  NEW.revoked_at:=NULL;
  NEW.revoked_reason:=NULL;
 END IF;
 RETURN NEW;
END;
$function$;
CREATE TRIGGER business_config_activation_evidence_protect
BEFORE INSERT OR UPDATE OR DELETE ON crm_control.business_config_activation_evidence
FOR EACH ROW EXECUTE FUNCTION crm_control.protect_business_config_activation_evidence();

-- Replace the initial trigger body with strict per-transition field allowlists.
CREATE OR REPLACE FUNCTION crm_control.protect_business_config_revision()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_policy uuid; v_days integer; v_now timestamptz:=pg_catalog.clock_timestamp();
 v_allowed text[];
BEGIN
 IF TG_OP='DELETE' THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision history is redacted, never deleted';
 END IF;
 IF TG_OP='INSERT' THEN
  IF NEW.revision_status<>'DRAFT' THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='new Config revisions must start as DRAFT';
  END IF;
  SELECT policy_id,retention_days INTO v_policy,v_days FROM crm_control.retention_policies
  WHERE business_id=NEW.business_id AND record_class='business_config_revision_snapshot' AND policy_status='active';
  IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='active Config snapshot retention policy is missing'; END IF;
  NEW.revision_id:=pg_catalog.gen_random_uuid();
  NEW.created_by:=session_user::text; NEW.created_at:=v_now; NEW.updated_at:=v_now;
  NEW.snapshot_hash:=crm_control.business_config_snapshot_hash(NEW.config_snapshot);
  NEW.retention_policy_id:=v_policy; NEW.retention_record_class:='business_config_revision_snapshot';
  NEW.retention_terminal_at:=NULL; NEW.retention_expires_at:=NULL; NEW.retention_redacted_at:=NULL;
  NEW.validated_by:=NULL; NEW.validated_at:=NULL; NEW.approved_by:=NULL; NEW.approved_at:=NULL;
  NEW.approval_reference:=NULL; NEW.approved_snapshot_hash:=NULL;
  NEW.activated_by:=NULL; NEW.activated_at:=NULL; NEW.activation_evidence_id:=NULL; NEW.superseded_at:=NULL;
  RETURN NEW;
 END IF;

 IF pg_catalog.pg_has_role(session_user,'crm_retention_worker','MEMBER')
  AND OLD.retention_redacted_at IS NULL AND NEW.retention_redacted_at IS NOT NULL
  AND NEW.config_snapshot='{}'::jsonb
  AND (pg_catalog.to_jsonb(NEW)-ARRAY['config_snapshot','retention_redacted_at']::text[])
   =(pg_catalog.to_jsonb(OLD)-ARRAY['config_snapshot','retention_redacted_at']::text[]) THEN
  NEW.retention_redacted_at:=v_now;
  RETURN NEW;
 END IF;
 IF OLD.retention_redacted_at IS NOT NULL THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='redacted Config snapshot cannot be changed or restored';
 END IF;
 IF NEW.revision_id IS DISTINCT FROM OLD.revision_id
  OR NEW.business_id IS DISTINCT FROM OLD.business_id
  OR NEW.revision_sequence IS DISTINCT FROM OLD.revision_sequence
  OR NEW.config_version IS DISTINCT FROM OLD.config_version
  OR NEW.schema_version IS DISTINCT FROM OLD.schema_version
  OR NEW.previous_revision_id IS DISTINCT FROM OLD.previous_revision_id
  OR NEW.rollback_source_revision_id IS DISTINCT FROM OLD.rollback_source_revision_id
  OR NEW.source_system_key IS DISTINCT FROM OLD.source_system_key
  OR NEW.source_record_id IS DISTINCT FROM OLD.source_record_id
  OR NEW.legacy_source_updated_at IS DISTINCT FROM OLD.legacy_source_updated_at
  OR NEW.retention_policy_id IS DISTINCT FROM OLD.retention_policy_id
  OR NEW.retention_record_class IS DISTINCT FROM OLD.retention_record_class
  OR NEW.retention_terminal_at IS DISTINCT FROM OLD.retention_terminal_at
  OR NEW.retention_expires_at IS DISTINCT FROM OLD.retention_expires_at
  OR NEW.retention_redacted_at IS DISTINCT FROM OLD.retention_redacted_at THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision identity, provenance and retention assignment are immutable';
 END IF;

 IF OLD.revision_status='DRAFT' AND NEW.revision_status='DRAFT' THEN
  v_allowed:=ARRAY['config_snapshot','snapshot_hash','change_reason','effective_at','expires_at','updated_at'];
  IF (pg_catalog.to_jsonb(NEW)-v_allowed) IS DISTINCT FROM (pg_catalog.to_jsonb(OLD)-v_allowed) THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='only DRAFT snapshot, reason and validity window may be edited';
  END IF;
  NEW.snapshot_hash:=crm_control.business_config_snapshot_hash(NEW.config_snapshot);
  NEW.updated_at:=v_now;
  RETURN NEW;
 END IF;

 IF NEW.revision_status IS DISTINCT FROM OLD.revision_status THEN
  IF OLD.revision_status='DRAFT' AND NEW.revision_status='VALIDATED' THEN
   PERFORM crm_control.assert_platform_capability('crm_platform_admin');
   v_allowed:=ARRAY['revision_status','validated_by','validated_at','updated_at'];
   NEW.validated_by:=session_user::text; NEW.validated_at:=v_now;
  ELSIF OLD.revision_status='DRAFT' AND NEW.revision_status='CANCELLED' THEN
   PERFORM crm_control.assert_platform_capability('crm_platform_admin');
   v_allowed:=ARRAY['revision_status','retention_terminal_at','retention_expires_at','updated_at'];
  ELSIF OLD.revision_status='VALIDATED' AND NEW.revision_status='APPROVED' THEN
   PERFORM crm_control.assert_platform_capability('crm_config_approver');
   IF OLD.created_by=session_user::text OR NEW.approval_reference IS NULL OR pg_catalog.btrim(NEW.approval_reference)='' THEN
    RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='independent approval with exact evidence is required';
   END IF;
   v_allowed:=ARRAY['revision_status','approval_reference','approved_by','approved_at','approved_snapshot_hash','updated_at'];
   NEW.approved_by:=session_user::text; NEW.approved_at:=v_now; NEW.approved_snapshot_hash:=OLD.snapshot_hash;
  ELSIF OLD.revision_status='VALIDATED' AND NEW.revision_status='REJECTED' THEN
   PERFORM crm_control.assert_platform_capability('crm_config_approver');
   IF OLD.created_by=session_user::text THEN
    RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='independent rejection actor is required';
   END IF;
   v_allowed:=ARRAY['revision_status','retention_terminal_at','retention_expires_at','updated_at'];
  ELSIF OLD.revision_status='APPROVED' AND NEW.revision_status='ACTIVE' THEN
   PERFORM crm_control.assert_platform_capability('crm_config_activator');
   IF OLD.created_by=session_user::text OR OLD.approved_by=session_user::text OR NEW.activation_evidence_id IS NULL THEN
    RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='independent activation and verified source/money-unit evidence are required';
   END IF;
   v_allowed:=ARRAY['revision_status','activation_evidence_id','activated_by','activated_at','updated_at'];
   NEW.activated_by:=session_user::text; NEW.activated_at:=v_now;
  ELSIF OLD.revision_status='ACTIVE' AND NEW.revision_status='SUPERSEDED' THEN
   PERFORM crm_control.assert_platform_capability('crm_config_activator');
   v_allowed:=ARRAY['revision_status','superseded_at','retention_terminal_at','retention_expires_at','updated_at'];
   NEW.superseded_at:=v_now;
  ELSE
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='invalid Config revision state transition';
  END IF;
  IF (pg_catalog.to_jsonb(NEW)-v_allowed) IS DISTINCT FROM (pg_catalog.to_jsonb(OLD)-v_allowed) THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision lifecycle transition attempted an unauthorized field change';
  END IF;
  NEW.updated_at:=v_now;
  IF NEW.revision_status IN ('SUPERSEDED','REJECTED','CANCELLED') THEN
   SELECT retention_days INTO v_days FROM crm_control.retention_policies WHERE policy_id=OLD.retention_policy_id;
   NEW.retention_terminal_at:=v_now;
   NEW.retention_expires_at:=v_now+pg_catalog.make_interval(days=>v_days);
  END IF;
  RETURN NEW;
 END IF;
 RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision permits only DRAFT edits or a legal lifecycle transition';
END;
$function$;

CREATE FUNCTION crm_control.cancel_business_config_draft(
 p_business_id text,p_revision_id uuid,p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_revision crm_control.business_config_revisions%ROWTYPE; v_fp text; v_existing jsonb;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_platform_admin');
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','cancel','business_id',p_business_id,'revision_id',p_revision_id,'reason',p_reason
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','revision_not_found'); END IF;
 IF v_revision.revision_status<>'DRAFT' THEN
  RETURN pg_catalog.jsonb_build_object('outcome','revision_not_cancellable');
 END IF;
 UPDATE crm_control.business_config_revisions SET revision_status='CANCELLED'
 WHERE business_id=p_business_id AND revision_id=p_revision_id;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_CANCELLED',p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','cancelled','revision_id',p_revision_id)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','cancelled','revision_id',p_revision_id);
END;
$function$;

CREATE FUNCTION crm_control.reject_business_config_revision(
 p_business_id text,p_revision_id uuid,p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_revision crm_control.business_config_revisions%ROWTYPE; v_fp text; v_existing jsonb;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_config_approver');
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','reject','business_id',p_business_id,'revision_id',p_revision_id,'reason',p_reason
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','revision_not_found'); END IF;
 IF v_revision.revision_status<>'VALIDATED' THEN
  RETURN pg_catalog.jsonb_build_object('outcome','revision_not_rejectable');
 END IF;
 IF v_revision.created_by=session_user::text THEN
  RETURN pg_catalog.jsonb_build_object('outcome','independent_rejection_required');
 END IF;
 UPDATE crm_control.business_config_revisions SET revision_status='REJECTED'
 WHERE business_id=p_business_id AND revision_id=p_revision_id;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_REJECTED',p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','rejected','revision_id',p_revision_id)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','rejected','revision_id',p_revision_id);
END;
$function$;



-- Extend M005's allowlisted bounded purge API for the two Package B classes.
-- A current snapshot or any snapshot referenced by a live rollback draft / open
-- response batch is never eligible, even if an expiry timestamp is tampered with.
CREATE OR REPLACE FUNCTION crm_control.purge_business_retention(
 p_business_id text,p_record_class text,p_limit integer DEFAULT 100
)
RETURNS integer
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control,crm_runtime,crm_identity
AS $function$
DECLARE
 v_table text;
 v_set text;
 v_extra text:='';
 v_count integer;
 v_actor text:=session_user::text;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_retention_worker');
 IF p_limit IS NULL OR p_limit<1 OR p_limit>500 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='purge batch size must be 1..500';
 END IF;
 IF EXISTS(
  SELECT 1 FROM crm_control.retention_holds
  WHERE business_id=p_business_id AND record_class=p_record_class AND released_at IS NULL
 ) THEN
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
  WHEN 'business_config_revision_snapshot' THEN
   v_table:='crm_control.business_config_revisions';
   v_set:='config_snapshot=''{}''::jsonb';
   v_extra:=' AND t.revision_status IN (''SUPERSEDED'',''REJECTED'',''CANCELLED'')'
    ||' AND NOT EXISTS (SELECT 1 FROM crm_control.business_config_stream s WHERE s.business_id=t.business_id AND s.current_revision_id=t.revision_id)'
    ||' AND NOT EXISTS (SELECT 1 FROM crm_control.business_config_revisions d WHERE d.business_id=t.business_id AND d.rollback_source_revision_id=t.revision_id AND d.revision_status IN (''DRAFT'',''VALIDATED'',''APPROVED''))'
    ||' AND NOT EXISTS (SELECT 1 FROM crm_runtime.response_batches b WHERE b.config_revision_id=t.revision_id AND b.batch_status IN (''pending'',''claimed'',''processing'',''retry''))';
  WHEN 'business_config_revision_audit' THEN
   v_table:='crm_control.business_config_revision_audit';
   v_set:='event_metadata=''{}''::jsonb';
  ELSE
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='record class is not enabled for Business purge';
 END CASE;

 EXECUTE pg_catalog.format(
  'WITH picked AS (SELECT t.ctid FROM %s t WHERE t.business_id=$1 AND t.retention_record_class=$2 AND t.retention_expires_at<=pg_catalog.clock_timestamp() AND t.retention_redacted_at IS NULL %s ORDER BY t.retention_expires_at LIMIT $3 FOR UPDATE OF t SKIP LOCKED) UPDATE %s t SET %s,retention_redacted_at=pg_catalog.clock_timestamp() FROM picked WHERE t.ctid=picked.ctid',
  v_table,v_extra,v_table,v_set
 ) USING p_business_id,p_record_class,p_limit;

 GET DIAGNOSTICS v_count=ROW_COUNT;
 INSERT INTO crm_control.retention_purge_operations(
  business_id,purged_record_class,records_redacted,actor_principal,operation_metadata
 ) VALUES(
  p_business_id,p_record_class,v_count,v_actor,
  pg_catalog.jsonb_build_object('batch_limit',p_limit,'migration','006_phase1_business_config_revision_engine')
 );
 RETURN v_count;
END;
$function$;

-- Restrict all storage to owner/definer functions. The three operator/runtime
-- capability groups receive only exact API signatures; no direct table access.
REVOKE ALL ON TABLE
 crm_control.business_config_domain_catalog,
 crm_control.business_config_domain_schema_catalog,
 crm_control.business_config_revisions,
 crm_control.business_config_stream,
 crm_control.business_config_activation_evidence,
 crm_control.business_config_revision_audit
 FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_source_verifier,crm_retention_worker;

REVOKE ALL ON FUNCTION crm_control.business_config_snapshot_hash(jsonb) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.business_config_text_hash(text) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.validate_business_config_snapshot(jsonb) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.protect_business_config_revision() FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.protect_business_config_revision_audit() FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.protect_business_config_stream() FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.protect_business_config_activation_evidence() FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.find_business_config_request(text,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.record_business_config_audit(text,uuid,text,text,text,text,jsonb) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;

REVOKE ALL ON FUNCTION crm_control.create_business_config_draft(text,uuid,jsonb,text,text,timestamptz,timestamptz) FROM PUBLIC,crm_runtime,crm_migrator,crm_config_approver,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.update_business_config_draft(text,uuid,jsonb,text,text,timestamptz,timestamptz) FROM PUBLIC,crm_runtime,crm_migrator,crm_config_approver,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.validate_business_config_draft(text,uuid,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_config_approver,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.cancel_business_config_draft(text,uuid,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_config_approver,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.reject_business_config_revision(text,uuid,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.approve_business_config_revision(text,uuid,text,text,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.activate_business_config_revision(text,uuid,uuid,text,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver;
REVOKE ALL ON FUNCTION crm_control.create_business_config_rollback_draft(text,uuid,uuid,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_config_approver,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.pin_current_config_to_response_batch(uuid,text,bigint) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.read_pinned_config_for_response_batch(uuid,text,bigint) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator;

GRANT USAGE ON SCHEMA crm_control TO crm_platform_admin,crm_config_approver,crm_config_activator,crm_runtime;
GRANT EXECUTE ON FUNCTION crm_control.create_business_config_draft(text,uuid,jsonb,text,text,timestamptz,timestamptz) TO crm_platform_admin;
GRANT EXECUTE ON FUNCTION crm_control.update_business_config_draft(text,uuid,jsonb,text,text,timestamptz,timestamptz) TO crm_platform_admin;
GRANT EXECUTE ON FUNCTION crm_control.validate_business_config_draft(text,uuid,text,text) TO crm_platform_admin;
GRANT EXECUTE ON FUNCTION crm_control.cancel_business_config_draft(text,uuid,text,text) TO crm_platform_admin;
GRANT EXECUTE ON FUNCTION crm_control.reject_business_config_revision(text,uuid,text,text) TO crm_config_approver;
GRANT EXECUTE ON FUNCTION crm_control.approve_business_config_revision(text,uuid,text,text,text,text) TO crm_config_approver;
GRANT EXECUTE ON FUNCTION crm_control.activate_business_config_revision(text,uuid,uuid,text,text,text) TO crm_config_activator;
GRANT EXECUTE ON FUNCTION crm_control.create_business_config_rollback_draft(text,uuid,uuid,text,text) TO crm_platform_admin;
GRANT EXECUTE ON FUNCTION crm_control.pin_current_config_to_response_batch(uuid,text,bigint) TO crm_runtime;
GRANT EXECUTE ON FUNCTION crm_control.read_pinned_config_for_response_batch(uuid,text,bigint) TO crm_runtime;

INSERT INTO crm_control.schema_migrations(migration_id,description,checksum_sha256)
VALUES(
 '006_phase1_business_config_revision_engine',
 'Add immutable Business Config revision ledger, guarded lifecycle APIs and retention classes',
 '0000000000000000000000000000000000000000000000000000000000000000'
);

COMMIT;

   OR pg_catalog.length(v_unit->>'factor_to_base')>48
   OR pg_catalog.jsonb_typeof(v_unit->'amount_precision') IS DISTINCT FROM 'number'
   OR (v_unit->>'amount_precision') !~ '^(0|[1-9]|1[0-2])$'
   OR pg_catalog.jsonb_object_length(v_unit)<>8 THEN
   RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','money_unit_profile_schema_invalid');
  END IF;
 END IF;

 RETURN pg_catalog.jsonb_build_object('outcome','valid','schema_version','business-config/v1');
END;
$function$;

CREATE FUNCTION crm_control.protect_business_config_revision()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_policy uuid; v_days integer; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 IF TG_OP='DELETE' THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision history is redacted, never deleted';
 END IF;
 IF TG_OP='INSERT' THEN
  IF NEW.revision_status<>'DRAFT' THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='new Config revisions must start as DRAFT';
  END IF;
  SELECT policy_id,retention_days INTO v_policy,v_days FROM crm_control.retention_policies
  WHERE business_id=NEW.business_id AND record_class='business_config_revision_snapshot' AND policy_status='active';
  IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='active Config snapshot retention policy is missing'; END IF;
  NEW.revision_id:=pg_catalog.gen_random_uuid();
  NEW.created_by:=session_user::text;
  NEW.created_at:=v_now;
  NEW.updated_at:=v_now;
  NEW.snapshot_hash:=crm_control.business_config_snapshot_hash(NEW.config_snapshot);
  NEW.retention_policy_id:=v_policy;
  NEW.retention_record_class:='business_config_revision_snapshot';
  NEW.retention_terminal_at:=NULL;
  NEW.retention_expires_at:=NULL;
  NEW.retention_redacted_at:=NULL;
  NEW.validated_by:=NULL; NEW.validated_at:=NULL;
  NEW.approved_by:=NULL; NEW.approved_at:=NULL; NEW.approval_reference:=NULL;
  NEW.approved_snapshot_hash:=NULL;
  NEW.activated_by:=NULL; NEW.activated_at:=NULL; NEW.activation_evidence_id:=NULL;
  NEW.superseded_at:=NULL;
  RETURN NEW;
 END IF;

 -- Only crm_retention_worker may perform the exact bounded snapshot redaction.
 IF pg_catalog.pg_has_role(session_user,'crm_retention_worker','MEMBER')
  AND OLD.retention_redacted_at IS NULL AND NEW.retention_redacted_at IS NOT NULL
  AND NEW.config_snapshot='{}'::jsonb
  AND (pg_catalog.to_jsonb(NEW)-ARRAY['config_snapshot','retention_redacted_at']::text[])
      =(pg_catalog.to_jsonb(OLD)-ARRAY['config_snapshot','retention_redacted_at']::text[]) THEN
  NEW.retention_redacted_at:=v_now;
  RETURN NEW;
 END IF;
 IF OLD.retention_redacted_at IS NOT NULL THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='redacted Config snapshot cannot be changed or restored';
 END IF;
 IF NEW.revision_id IS DISTINCT FROM OLD.revision_id
  OR NEW.business_id IS DISTINCT FROM OLD.business_id
  OR NEW.revision_sequence IS DISTINCT FROM OLD.revision_sequence
  OR NEW.config_version IS DISTINCT FROM OLD.config_version
  OR NEW.schema_version IS DISTINCT FROM OLD.schema_version
  OR NEW.previous_revision_id IS DISTINCT FROM OLD.previous_revision_id
  OR NEW.rollback_source_revision_id IS DISTINCT FROM OLD.rollback_source_revision_id
  OR NEW.source_system_key IS DISTINCT FROM OLD.source_system_key
  OR NEW.source_record_id IS DISTINCT FROM OLD.source_record_id
  OR NEW.legacy_source_updated_at IS DISTINCT FROM OLD.legacy_source_updated_at
  OR NEW.retention_policy_id IS DISTINCT FROM OLD.retention_policy_id
  OR NEW.retention_record_class IS DISTINCT FROM OLD.retention_record_class
  OR NEW.retention_terminal_at IS DISTINCT FROM OLD.retention_terminal_at
  OR NEW.retention_expires_at IS DISTINCT FROM OLD.retention_expires_at
  OR NEW.retention_redacted_at IS DISTINCT FROM OLD.retention_redacted_at THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision identity, provenance and retention assignment are immutable';
 END IF;

 IF OLD.revision_status='DRAFT' AND NEW.revision_status='DRAFT' THEN
  IF (pg_catalog.to_jsonb(NEW)-ARRAY['config_snapshot','snapshot_hash','change_reason','effective_at','expires_at','updated_at']::text[])
    IS DISTINCT FROM
     (pg_catalog.to_jsonb(OLD)-ARRAY['config_snapshot','snapshot_hash','change_reason','effective_at','expires_at','updated_at']::text[]) THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='only DRAFT snapshot, reason and validity window may be edited';
  END IF;
  NEW.snapshot_hash:=crm_control.business_config_snapshot_hash(NEW.config_snapshot);
  NEW.updated_at:=v_now;
  RETURN NEW;
 END IF;

 IF NEW.revision_status IS DISTINCT FROM OLD.revision_status THEN
  IF NOT (
   (OLD.revision_status='DRAFT' AND NEW.revision_status IN ('VALIDATED','CANCELLED'))
   OR (OLD.revision_status='VALIDATED' AND NEW.revision_status IN ('APPROVED','REJECTED'))
   OR (OLD.revision_status='APPROVED' AND NEW.revision_status='ACTIVE')
   OR (OLD.revision_status='ACTIVE' AND NEW.revision_status='SUPERSEDED')
  ) THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='invalid Config revision state transition';
  END IF;
  IF NEW.config_snapshot IS DISTINCT FROM OLD.config_snapshot OR NEW.snapshot_hash IS DISTINCT FROM OLD.snapshot_hash THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='validated Config snapshot is immutable';
  END IF;
  NEW.updated_at:=v_now;
  CASE NEW.revision_status
   WHEN 'VALIDATED' THEN
    PERFORM crm_control.assert_platform_capability('crm_platform_admin');
    NEW.validated_by:=session_user::text; NEW.validated_at:=v_now;
   WHEN 'CANCELLED' THEN
    PERFORM crm_control.assert_platform_capability('crm_platform_admin');
   WHEN 'REJECTED' THEN
    PERFORM crm_control.assert_platform_capability('crm_config_approver');
   WHEN 'APPROVED' THEN
    PERFORM crm_control.assert_platform_capability('crm_config_approver');
    IF NEW.approval_reference IS NULL OR pg_catalog.btrim(NEW.approval_reference)='' THEN
     RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='approval evidence reference is required';
    END IF;
    NEW.approved_by:=session_user::text; NEW.approved_at:=v_now;
    NEW.approved_snapshot_hash:=OLD.snapshot_hash;
   WHEN 'ACTIVE' THEN
    PERFORM crm_control.assert_platform_capability('crm_config_activator');
    NEW.activated_by:=session_user::text; NEW.activated_at:=v_now;
    IF NEW.activation_evidence_id IS NULL THEN
     RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='verified C1/D activation evidence is required';
    END IF;
   WHEN 'SUPERSEDED' THEN
    PERFORM crm_control.assert_platform_capability('crm_config_activator');
    NEW.superseded_at:=v_now;
  END CASE;
  IF NEW.revision_status IN ('SUPERSEDED','REJECTED','CANCELLED') THEN
   SELECT retention_days INTO v_days FROM crm_control.retention_policies WHERE policy_id=OLD.retention_policy_id;
   NEW.retention_terminal_at:=v_now;
   NEW.retention_expires_at:=v_now+pg_catalog.make_interval(days=>v_days);
  END IF;
  RETURN NEW;
 END IF;
 RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision permits only DRAFT edits or a legal lifecycle transition';
END;
$function$;

CREATE TRIGGER business_config_revision_protect
BEFORE INSERT OR UPDATE OR DELETE ON crm_control.business_config_revisions
FOR EACH ROW EXECUTE FUNCTION crm_control.protect_business_config_revision();

CREATE FUNCTION crm_control.protect_business_config_revision_audit()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_policy uuid; v_days integer; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 IF TG_OP='DELETE' THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config audit rows are redacted, never deleted'; END IF;
 IF TG_OP='UPDATE' THEN
  IF pg_catalog.pg_has_role(session_user,'crm_retention_worker','MEMBER')
   AND OLD.retention_redacted_at IS NULL AND NEW.retention_redacted_at IS NOT NULL
   AND NEW.event_metadata='{}'::jsonb
   AND (pg_catalog.to_jsonb(NEW)-ARRAY['event_metadata','retention_redacted_at']::text[])
     =(pg_catalog.to_jsonb(OLD)-ARRAY['event_metadata','retention_redacted_at']::text[]) THEN
   NEW.retention_redacted_at:=v_now;
   RETURN NEW;
  END IF;
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config audit events are immutable except for bounded retention redaction';
 END IF;
 SELECT policy_id,retention_days INTO v_policy,v_days FROM crm_control.retention_policies
 WHERE business_id=NEW.business_id AND record_class='business_config_revision_audit' AND policy_status='active';
 IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='active Config audit retention policy is missing'; END IF;
 NEW.actor_principal:=session_user::text;
 NEW.occurred_at:=v_now;
 NEW.retention_policy_id:=v_policy;
 NEW.retention_record_class:='business_config_revision_audit';
 NEW.retention_expires_at:=v_now+pg_catalog.make_interval(days=>v_days);
 NEW.retention_redacted_at:=NULL;
 RETURN NEW;
END;
$function$;
CREATE TRIGGER business_config_revision_audit_protect
BEFORE INSERT OR UPDATE OR DELETE ON crm_control.business_config_revision_audit
FOR EACH ROW EXECUTE FUNCTION crm_control.protect_business_config_revision_audit();

CREATE FUNCTION crm_control.protect_business_config_stream()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_status text; v_business text;
BEGIN
 IF TG_OP='DELETE' THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config stream identity cannot be deleted'; END IF;
 IF TG_OP='INSERT' THEN
  PERFORM crm_control.assert_platform_capability('crm_platform_admin');
  IF NEW.current_revision_id IS NOT NULL OR NEW.next_revision_sequence<>1 OR NEW.pointer_version<>0 THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='new Config stream must have an empty pointer and initial sequence';
  END IF;
  NEW.updated_at:=pg_catalog.clock_timestamp();
  RETURN NEW;
 END IF;
 IF NEW.business_id IS DISTINCT FROM OLD.business_id THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config stream Business_ID is immutable';
 END IF;
 IF NEW.next_revision_sequence<>OLD.next_revision_sequence THEN
  PERFORM crm_control.assert_platform_capability('crm_platform_admin');
  IF NEW.next_revision_sequence<>OLD.next_revision_sequence+1
   OR NEW.current_revision_id IS DISTINCT FROM OLD.current_revision_id
   OR NEW.pointer_version<>OLD.pointer_version THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision sequence may advance by exactly one without changing pointer';
  END IF;
 ELSIF NEW.current_revision_id IS DISTINCT FROM OLD.current_revision_id THEN
  PERFORM crm_control.assert_platform_capability('crm_config_activator');
  IF NEW.pointer_version<>OLD.pointer_version+1
   OR NEW.next_revision_sequence<>OLD.next_revision_sequence THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config pointer requires exact CAS version increment';
  END IF;
  IF NEW.current_revision_id IS NOT NULL THEN
   SELECT revision_status,business_id INTO v_status,v_business
   FROM crm_control.business_config_revisions WHERE revision_id=NEW.current_revision_id;
   IF NOT FOUND OR v_status<>'ACTIVE' OR v_business<>NEW.business_id THEN
    RAISE EXCEPTION USING ERRCODE='23514',MESSAGE='current Config pointer must reference an ACTIVE same-Business revision';
   END IF;
  END IF;
 ELSE
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config stream update has no permitted state change';
 END IF;
 NEW.updated_at:=pg_catalog.clock_timestamp();
 RETURN NEW;
END;
$function$;
CREATE TRIGGER business_config_stream_protect
BEFORE INSERT OR UPDATE OR DELETE ON crm_control.business_config_stream
FOR EACH ROW EXECUTE FUNCTION crm_control.protect_business_config_stream();



CREATE FUNCTION crm_control.find_business_config_request(
 p_business_id text,p_idempotency_key text,p_request_fingerprint text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_event crm_control.business_config_revision_audit%ROWTYPE;
BEGIN
 -- Serialize equal Business/idempotency-key requests before checking the audit ledger.
 PERFORM pg_catalog.pg_advisory_xact_lock(
  pg_catalog.hashtext(p_business_id),pg_catalog.hashtext(p_idempotency_key)
 );
 SELECT * INTO v_event FROM crm_control.business_config_revision_audit
 WHERE business_id=p_business_id AND idempotency_key=p_idempotency_key
 ORDER BY occurred_at,event_id LIMIT 1;
 IF NOT FOUND THEN RETURN NULL; END IF;
 IF v_event.request_fingerprint<>p_request_fingerprint THEN
  RETURN pg_catalog.jsonb_build_object('outcome','idempotency_conflict');
 END IF;
 RETURN v_event.event_metadata;
END;
$function$;

CREATE FUNCTION crm_control.record_business_config_audit(
 p_business_id text,p_revision_id uuid,p_event_type text,p_idempotency_key text,
 p_request_fingerprint text,p_reason text,p_metadata jsonb
)
RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_id uuid;
BEGIN
 INSERT INTO crm_control.business_config_revision_audit(
  business_id,revision_id,event_type,idempotency_key,request_fingerprint,
  actor_principal,reason,event_metadata
 ) VALUES(
  p_business_id,p_revision_id,p_event_type,p_idempotency_key,p_request_fingerprint,
  session_user::text,p_reason,coalesce(p_metadata,'{}'::jsonb)
 ) RETURNING event_id INTO v_id;
 RETURN v_id;
END;
$function$;

CREATE FUNCTION crm_control.create_business_config_draft(
 p_business_id text,p_expected_current_revision_id uuid,p_snapshot jsonb,
 p_change_reason text,p_idempotency_key text,p_effective_at timestamptz,p_expires_at timestamptz
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE
 v_business_status text; v_stream crm_control.business_config_stream%ROWTYPE;
 v_revision uuid; v_sequence bigint; v_version text; v_fp text; v_existing jsonb;
 v_hash text; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_platform_admin');
 IF pg_catalog.btrim(coalesce(p_business_id,''))='' OR p_snapshot IS NULL
  OR pg_catalog.jsonb_typeof(p_snapshot)<>'object'
  OR pg_catalog.btrim(coalesce(p_change_reason,''))='' OR pg_catalog.length(p_change_reason)>500
  OR pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR (p_expires_at IS NOT NULL AND p_effective_at IS NOT NULL AND p_expires_at<=p_effective_at) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='Config draft inputs are missing or outside their bounded contract';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','create_draft','business_id',p_business_id,'expected_current_revision_id',p_expected_current_revision_id,
  'snapshot',p_snapshot,'change_reason',p_change_reason,'effective_at',p_effective_at,'expires_at',p_expires_at
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;

 SELECT business_status INTO v_business_status FROM crm_control.business_registry
 WHERE business_id=p_business_id FOR SHARE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','business_not_found'); END IF;
 IF v_business_status IN ('OFFBOARDING','TERMINATED') THEN
  RETURN pg_catalog.jsonb_build_object('outcome','business_not_eligible');
 END IF;
 INSERT INTO crm_control.business_config_stream(business_id)
 VALUES(p_business_id) ON CONFLICT(business_id) DO NOTHING;
 SELECT * INTO v_stream FROM crm_control.business_config_stream
 WHERE business_id=p_business_id FOR UPDATE;
 IF v_stream.current_revision_id IS DISTINCT FROM p_expected_current_revision_id THEN
  PERFORM crm_control.record_business_config_audit(
   p_business_id,NULL,'CONFIG_DRAFT_CREATE_BLOCKED',p_idempotency_key,v_fp,p_change_reason,
   pg_catalog.jsonb_build_object('outcome','version_conflict',
    'current_revision_id',v_stream.current_revision_id,'pointer_version',v_stream.pointer_version)
  );
  RETURN pg_catalog.jsonb_build_object('outcome','version_conflict',
   'current_revision_id',v_stream.current_revision_id,'pointer_version',v_stream.pointer_version);
 END IF;
 v_sequence:=v_stream.next_revision_sequence;
 v_version:='r'||v_sequence::text;
 UPDATE crm_control.business_config_stream
 SET next_revision_sequence=next_revision_sequence+1
 WHERE business_id=p_business_id;
 INSERT INTO crm_control.business_config_revisions(
  business_id,revision_sequence,config_version,revision_status,schema_version,
  config_snapshot,snapshot_hash,previous_revision_id,change_reason,effective_at,expires_at,
  retention_policy_id
 ) VALUES(
  p_business_id,v_sequence,v_version,'DRAFT','business-config/v1',
  p_snapshot,'0',v_stream.current_revision_id,p_change_reason,coalesce(p_effective_at,v_now),p_expires_at,
  (SELECT policy_id FROM crm_control.retention_policies
   WHERE business_id=p_business_id AND record_class='business_config_revision_snapshot' AND policy_status='active')
 ) RETURNING revision_id,snapshot_hash INTO v_revision,v_hash;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,v_revision,'CONFIG_DRAFT_CREATED',p_idempotency_key,v_fp,p_change_reason,
  pg_catalog.jsonb_build_object('outcome','draft_created','revision_id',v_revision,
   'config_version',v_version,'revision_sequence',v_sequence,'snapshot_hash',v_hash)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','draft_created','revision_id',v_revision,
  'config_version',v_version,'revision_sequence',v_sequence,'snapshot_hash',v_hash);
END;
$function$;

CREATE FUNCTION crm_control.update_business_config_draft(
 p_business_id text,p_revision_id uuid,p_snapshot jsonb,p_change_reason text,
 p_idempotency_key text,p_effective_at timestamptz,p_expires_at timestamptz
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_revision crm_control.business_config_revisions%ROWTYPE;
 v_fp text; v_existing jsonb; v_hash text;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_platform_admin');
 IF p_snapshot IS NULL OR pg_catalog.jsonb_typeof(p_snapshot)<>'object'
  OR pg_catalog.btrim(coalesce(p_change_reason,''))='' OR pg_catalog.length(p_change_reason)>500
  OR pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR (p_expires_at IS NOT NULL AND p_effective_at IS NOT NULL AND p_expires_at<=p_effective_at) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='Config draft update inputs are invalid';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','update_draft','business_id',p_business_id,'revision_id',p_revision_id,
  'snapshot',p_snapshot,'change_reason',p_change_reason,'effective_at',p_effective_at,'expires_at',p_expires_at
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','revision_not_found'); END IF;
 IF v_revision.revision_status<>'DRAFT' OR v_revision.retention_redacted_at IS NOT NULL THEN
  RETURN pg_catalog.jsonb_build_object('outcome','draft_not_editable','revision_status',v_revision.revision_status);
 END IF;
 UPDATE crm_control.business_config_revisions
 SET config_snapshot=p_snapshot,change_reason=p_change_reason,
  effective_at=coalesce(p_effective_at,effective_at),expires_at=p_expires_at
 WHERE revision_id=p_revision_id AND business_id=p_business_id
 RETURNING snapshot_hash INTO v_hash;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_DRAFT_UPDATED',p_idempotency_key,v_fp,p_change_reason,
  pg_catalog.jsonb_build_object('outcome','draft_updated','revision_id',p_revision_id,'snapshot_hash',v_hash)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','draft_updated','revision_id',p_revision_id,'snapshot_hash',v_hash);
END;
$function$;

CREATE FUNCTION crm_control.validate_business_config_draft(
 p_business_id text,p_revision_id uuid,p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_revision crm_control.business_config_revisions%ROWTYPE;
 v_fp text; v_existing jsonb; v_result jsonb;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_platform_admin');
 IF pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR pg_catalog.btrim(coalesce(p_reason,''))='' OR pg_catalog.length(p_reason)>500 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='validation idempotency key and reason are required';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','validate_draft','business_id',p_business_id,'revision_id',p_revision_id
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','revision_not_found'); END IF;
 IF v_revision.revision_status<>'DRAFT' OR v_revision.retention_redacted_at IS NOT NULL THEN
  RETURN pg_catalog.jsonb_build_object('outcome','draft_not_validatable','revision_status',v_revision.revision_status);
 END IF;
 v_result:=crm_control.validate_business_config_snapshot(v_revision.config_snapshot);
 IF v_result->>'outcome'<>'valid' THEN
  PERFORM crm_control.record_business_config_audit(
   p_business_id,p_revision_id,'CONFIG_VALIDATION_FAILED',p_idempotency_key,v_fp,p_reason,
   pg_catalog.jsonb_build_object('outcome',v_result->>'outcome','error_code',v_result->>'error_code',
    'feature',v_result->>'feature','field',v_result->>'field','domain',v_result->>'domain')
  );
  RETURN v_result||pg_catalog.jsonb_build_object('revision_id',p_revision_id);
 END IF;
 UPDATE crm_control.business_config_revisions SET revision_status='VALIDATED'
 WHERE business_id=p_business_id AND revision_id=p_revision_id;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_VALIDATED',p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','validated','revision_id',p_revision_id,
   'snapshot_hash',v_revision.snapshot_hash,'schema_version',v_revision.schema_version)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','validated','revision_id',p_revision_id,
  'snapshot_hash',v_revision.snapshot_hash,'schema_version',v_revision.schema_version);
END;
$function$;

CREATE FUNCTION crm_control.approve_business_config_revision(
 p_business_id text,p_revision_id uuid,p_expected_snapshot_hash text,
 p_approval_reference text,p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_revision crm_control.business_config_revisions%ROWTYPE;
 v_fp text; v_existing jsonb;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_config_approver');
 IF pg_catalog.btrim(coalesce(p_expected_snapshot_hash,'')) !~ '^[0-9a-f]{64}$'
  OR pg_catalog.btrim(coalesce(p_approval_reference,''))='' OR pg_catalog.length(p_approval_reference)>500
  OR pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR pg_catalog.btrim(coalesce(p_reason,''))='' OR pg_catalog.length(p_reason)>500 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='Config approval inputs are invalid';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','approve','business_id',p_business_id,'revision_id',p_revision_id,
  'snapshot_hash',p_expected_snapshot_hash,'approval_reference',p_approval_reference
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','revision_not_found'); END IF;
 IF v_revision.revision_status<>'VALIDATED' THEN
  RETURN pg_catalog.jsonb_build_object('outcome','revision_not_approvable','revision_status',v_revision.revision_status);
 END IF;
 IF v_revision.snapshot_hash<>p_expected_snapshot_hash THEN
  RETURN pg_catalog.jsonb_build_object('outcome','snapshot_hash_conflict');
 END IF;
 IF v_revision.created_by=session_user::text THEN
  RETURN pg_catalog.jsonb_build_object('outcome','independent_approval_required');
 END IF;
 UPDATE crm_control.business_config_revisions
 SET revision_status='APPROVED',approval_reference=p_approval_reference
 WHERE business_id=p_business_id AND revision_id=p_revision_id;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_APPROVED',p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','approved','revision_id',p_revision_id,
   'snapshot_hash',p_expected_snapshot_hash,'approval_reference',p_approval_reference)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','approved','revision_id',p_revision_id,
  'snapshot_hash',p_expected_snapshot_hash);
END;
$function$;

CREATE FUNCTION crm_control.activate_business_config_revision(
 p_business_id text,p_revision_id uuid,p_expected_current_revision_id uuid,
 p_expected_snapshot_hash text,p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE
 v_business_status text; v_stream crm_control.business_config_stream%ROWTYPE;
 v_revision crm_control.business_config_revisions%ROWTYPE;
 v_previous crm_control.business_config_revisions%ROWTYPE;
 v_evidence crm_control.business_config_activation_evidence%ROWTYPE;
 v_unit_text text; v_validation jsonb; v_fp text; v_existing jsonb; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_config_activator');
 IF pg_catalog.btrim(coalesce(p_expected_snapshot_hash,'')) !~ '^[0-9a-f]{64}$'
  OR pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR pg_catalog.btrim(coalesce(p_reason,''))='' OR pg_catalog.length(p_reason)>500 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='Config activation inputs are invalid';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','activate','business_id',p_business_id,'revision_id',p_revision_id,
  'expected_current_revision_id',p_expected_current_revision_id,'snapshot_hash',p_expected_snapshot_hash
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;

 SELECT business_status INTO v_business_status FROM crm_control.business_registry
 WHERE business_id=p_business_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','business_not_found'); END IF;
 IF v_business_status<>'ACTIVE' THEN RETURN pg_catalog.jsonb_build_object('outcome','business_not_active'); END IF;
 SELECT * INTO v_stream FROM crm_control.business_config_stream
 WHERE business_id=p_business_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','config_stream_not_found'); END IF;
 IF v_stream.current_revision_id IS DISTINCT FROM p_expected_current_revision_id THEN
  RETURN pg_catalog.jsonb_build_object('outcome','version_conflict',
   'current_revision_id',v_stream.current_revision_id,'pointer_version',v_stream.pointer_version);
 END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','revision_not_found'); END IF;
 IF v_revision.revision_status<>'APPROVED' THEN
  RETURN pg_catalog.jsonb_build_object('outcome','revision_not_approved','revision_status',v_revision.revision_status);
 END IF;
 IF v_revision.previous_revision_id IS DISTINCT FROM p_expected_current_revision_id THEN
  RETURN pg_catalog.jsonb_build_object('outcome','version_conflict','reason','draft_previous_revision_mismatch');
 END IF;
 IF v_revision.snapshot_hash<>p_expected_snapshot_hash
  OR v_revision.approved_snapshot_hash IS DISTINCT FROM p_expected_snapshot_hash THEN
  RETURN pg_catalog.jsonb_build_object('outcome','snapshot_hash_conflict');
 END IF;
 IF v_revision.created_by=session_user::text OR v_revision.approved_by=session_user::text THEN
  RETURN pg_catalog.jsonb_build_object('outcome','independent_activation_required');
 END IF;
 IF v_revision.effective_at>v_now OR (v_revision.expires_at IS NOT NULL AND v_revision.expires_at<=v_now) THEN
  RETURN pg_catalog.jsonb_build_object('outcome','revision_outside_effective_window');
 END IF;
 v_validation:=crm_control.validate_business_config_snapshot(v_revision.config_snapshot);
 IF v_validation->>'outcome'<>'valid' THEN
  RETURN pg_catalog.jsonb_build_object('outcome','activation_blocked_invalid_snapshot','validation',v_validation);
 END IF;
 v_unit_text:=v_revision.config_snapshot->>'price_currency_unit';
 IF v_unit_text IS NULL THEN
  RETURN pg_catalog.jsonb_build_object('outcome','activation_blocked_money_unit_not_verified');
 END IF;
 SELECT * INTO v_evidence FROM crm_control.business_config_activation_evidence
 WHERE business_id=p_business_id AND revision_id=p_revision_id
  AND config_version=v_revision.config_version
  AND snapshot_hash=v_revision.snapshot_hash
  AND money_unit_profile_hash=crm_control.business_config_text_hash(v_unit_text)
  AND evidence_status='VERIFIED'
  AND (valid_until IS NULL OR valid_until>v_now)
  AND revoked_at IS NULL
 ORDER BY verified_at DESC,evidence_id
 LIMIT 1
 FOR SHARE;
 IF NOT FOUND THEN
  RETURN pg_catalog.jsonb_build_object('outcome','activation_blocked_source_or_money_unit_evidence_missing_or_mismatched');
 END IF;

 IF v_stream.current_revision_id IS NOT NULL THEN
  SELECT * INTO v_previous FROM crm_control.business_config_revisions
  WHERE business_id=p_business_id AND revision_id=v_stream.current_revision_id FOR UPDATE;
  IF NOT FOUND OR v_previous.revision_status<>'ACTIVE' THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config stream pointer does not reference the expected ACTIVE revision';
  END IF;
  UPDATE crm_control.business_config_revisions SET revision_status='SUPERSEDED'
  WHERE business_id=p_business_id AND revision_id=v_previous.revision_id;
 END IF;
 UPDATE crm_control.business_config_revisions
 SET revision_status='ACTIVE',activation_evidence_id=v_evidence.evidence_id
 WHERE business_id=p_business_id AND revision_id=p_revision_id;
 UPDATE crm_control.business_config_stream
 SET current_revision_id=p_revision_id,pointer_version=pointer_version+1
 WHERE business_id=p_business_id;

 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_ACTIVATED',p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','activated','revision_id',p_revision_id,
   'config_version',v_revision.config_version,'snapshot_hash',v_revision.snapshot_hash,
   'activation_evidence_id',v_evidence.evidence_id,'pointer_version',v_stream.pointer_version+1)
 );
 IF v_stream.current_revision_id IS NOT NULL THEN
  PERFORM crm_control.record_business_config_audit(
   p_business_id,v_stream.current_revision_id,'CONFIG_SUPERSEDED',p_idempotency_key,v_fp,p_reason,
   pg_catalog.jsonb_build_object('outcome','superseded','revision_id',v_stream.current_revision_id,
    'replaced_by_revision_id',p_revision_id)
  );
 END IF;
 RETURN pg_catalog.jsonb_build_object('outcome','activated','revision_id',p_revision_id,
  'config_version',v_revision.config_version,'snapshot_hash',v_revision.snapshot_hash,
  'activation_evidence_id',v_evidence.evidence_id,'pointer_version',v_stream.pointer_version+1);
END;
$function$;

CREATE FUNCTION crm_control.create_business_config_rollback_draft(
 p_business_id text,p_source_revision_id uuid,p_expected_current_revision_id uuid,
 p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_source crm_control.business_config_revisions%ROWTYPE;
 v_stream crm_control.business_config_stream%ROWTYPE; v_sequence bigint; v_version text;
 v_revision uuid; v_hash text; v_fp text; v_existing jsonb;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_platform_admin');
 IF pg_catalog.btrim(coalesce(p_business_id,''))='' OR p_source_revision_id IS NULL
  OR pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR pg_catalog.btrim(coalesce(p_reason,''))='' OR pg_catalog.length(p_reason)>500 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='rollback draft inputs are invalid';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','rollback_draft','business_id',p_business_id,'source_revision_id',p_source_revision_id,
  'expected_current_revision_id',p_expected_current_revision_id,'reason',p_reason
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 INSERT INTO crm_control.business_config_stream(business_id)
 VALUES(p_business_id) ON CONFLICT(business_id) DO NOTHING;
 SELECT * INTO v_stream FROM crm_control.business_config_stream WHERE business_id=p_business_id FOR UPDATE;
 IF v_stream.current_revision_id IS DISTINCT FROM p_expected_current_revision_id THEN
  PERFORM crm_control.record_business_config_audit(
   p_business_id,NULL,'CONFIG_ROLLBACK_DRAFT_BLOCKED',p_idempotency_key,v_fp,p_reason,
   pg_catalog.jsonb_build_object('outcome','version_conflict','current_revision_id',v_stream.current_revision_id)
  );
  RETURN pg_catalog.jsonb_build_object('outcome','version_conflict','current_revision_id',v_stream.current_revision_id);
 END IF;
 SELECT * INTO v_source FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_source_revision_id FOR SHARE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','rollback_source_not_found'); END IF;
 IF v_source.revision_status<>'SUPERSEDED' OR v_source.retention_redacted_at IS NOT NULL
  OR v_source.config_snapshot='{}'::jsonb THEN
  RETURN pg_catalog.jsonb_build_object('outcome','rollback_source_not_eligible');
 END IF;
 v_sequence:=v_stream.next_revision_sequence; v_version:='r'||v_sequence::text;
 UPDATE crm_control.business_config_stream SET next_revision_sequence=next_revision_sequence+1
 WHERE business_id=p_business_id;
 INSERT INTO crm_control.business_config_revisions(
  business_id,revision_sequence,config_version,revision_status,schema_version,
  config_snapshot,snapshot_hash,previous_revision_id,rollback_source_revision_id,
  change_reason,effective_at,retention_policy_id
 ) VALUES(
  p_business_id,v_sequence,v_version,'DRAFT',v_source.schema_version,
  v_source.config_snapshot,'0',v_stream.current_revision_id,p_source_revision_id,
  p_reason,pg_catalog.clock_timestamp(),
  (SELECT policy_id FROM crm_control.retention_policies
   WHERE business_id=p_business_id AND record_class='business_config_revision_snapshot' AND policy_status='active')
 ) RETURNING revision_id,snapshot_hash INTO v_revision,v_hash;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,v_revision,'CONFIG_ROLLBACK_DRAFT_CREATED',p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','rollback_draft_created','revision_id',v_revision,
   'rollback_source_revision_id',p_source_revision_id,'config_version',v_version,'snapshot_hash',v_hash)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','rollback_draft_created','revision_id',v_revision,
  'rollback_source_revision_id',p_source_revision_id,'config_version',v_version,'snapshot_hash',v_hash);
END;
$function$;

CREATE FUNCTION crm_control.pin_current_config_to_response_batch(
 p_response_batch_id uuid,p_worker_id text,p_lease_generation bigint
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control,crm_runtime
AS $function$
DECLARE v_batch crm_runtime.response_batches%ROWTYPE; v_stream crm_control.business_config_stream%ROWTYPE;
 v_revision crm_control.business_config_revisions%ROWTYPE; v_evidence crm_control.business_config_activation_evidence%ROWTYPE;
 v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_runtime');
 IF p_response_batch_id IS NULL OR pg_catalog.btrim(coalesce(p_worker_id,''))=''
  OR p_lease_generation IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='response batch lease context is required';
 END IF;
 SELECT * INTO v_batch FROM crm_runtime.response_batches
 WHERE response_batch_id=p_response_batch_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','batch_not_found'); END IF;
 IF v_batch.batch_status NOT IN ('claimed','processing') OR v_batch.worker_id<>p_worker_id
  OR v_batch.lease_generation<>p_lease_generation THEN
  RETURN pg_catalog.jsonb_build_object('outcome','batch_lease_mismatch');
 END IF;
 IF v_batch.config_revision_id IS NOT NULL THEN
  RETURN pg_catalog.jsonb_build_object('outcome','already_pinned','revision_id',v_batch.config_revision_id);
 END IF;
 SELECT * INTO v_stream FROM crm_control.business_config_stream
 WHERE business_id=v_batch.business_id FOR SHARE;
 IF NOT FOUND OR v_stream.current_revision_id IS NULL THEN
  RETURN pg_catalog.jsonb_build_object('outcome','config_not_configured');
 END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=v_batch.business_id AND revision_id=v_stream.current_revision_id;
 IF NOT FOUND OR v_revision.revision_status<>'ACTIVE'
  OR v_revision.retention_redacted_at IS NOT NULL
  OR v_revision.effective_at>v_now OR (v_revision.expires_at IS NOT NULL AND v_revision.expires_at<=v_now) THEN
  RETURN pg_catalog.jsonb_build_object('outcome','current_config_not_usable');
 END IF;
 SELECT * INTO v_evidence FROM crm_control.business_config_activation_evidence
 WHERE evidence_id=v_revision.activation_evidence_id AND business_id=v_batch.business_id
  AND evidence_status='VERIFIED' AND revoked_at IS NULL AND (valid_until IS NULL OR valid_until>v_now)
  AND config_version=v_revision.config_version
  AND snapshot_hash=v_revision.snapshot_hash
  AND money_unit_profile_hash=crm_control.business_config_text_hash(v_revision.config_snapshot->>'price_currency_unit');
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','activation_evidence_not_usable'); END IF;
 UPDATE crm_runtime.response_batches SET config_revision_id=v_revision.revision_id
 WHERE response_batch_id=p_response_batch_id AND config_revision_id IS NULL;
 RETURN pg_catalog.jsonb_build_object('outcome','pinned','revision_id',v_revision.revision_id,
  'config_version',v_revision.config_version,'snapshot_hash',v_revision.snapshot_hash);
END;
$function$;

CREATE FUNCTION crm_control.read_pinned_config_for_response_batch(
 p_response_batch_id uuid,p_worker_id text,p_lease_generation bigint
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control,crm_runtime
AS $function$
DECLARE v_batch crm_runtime.response_batches%ROWTYPE; v_revision crm_control.business_config_revisions%ROWTYPE;
 v_evidence crm_control.business_config_activation_evidence%ROWTYPE;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_runtime');
 SELECT * INTO v_batch FROM crm_runtime.response_batches
 WHERE response_batch_id=p_response_batch_id;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','batch_not_found'); END IF;
 IF v_batch.batch_status NOT IN ('claimed','processing') OR v_batch.worker_id<>p_worker_id
  OR v_batch.lease_generation<>p_lease_generation THEN
  RETURN pg_catalog.jsonb_build_object('outcome','batch_lease_mismatch');
 END IF;
 IF v_batch.config_revision_id IS NULL THEN RETURN pg_catalog.jsonb_build_object('outcome','config_not_pinned'); END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=v_batch.business_id AND revision_id=v_batch.config_revision_id;
 IF NOT FOUND OR v_revision.retention_redacted_at IS NOT NULL
  OR v_revision.revision_status NOT IN ('ACTIVE','SUPERSEDED') THEN
  RETURN pg_catalog.jsonb_build_object('outcome','pinned_config_not_available');
 END IF;
 SELECT * INTO v_evidence FROM crm_control.business_config_activation_evidence
 WHERE evidence_id=v_revision.activation_evidence_id AND business_id=v_batch.business_id
  AND evidence_status='VERIFIED' AND revoked_at IS NULL AND (valid_until IS NULL OR valid_until>pg_catalog.clock_timestamp())
  AND config_version=v_revision.config_version
  AND snapshot_hash=v_revision.snapshot_hash
  AND money_unit_profile_hash=crm_control.business_config_text_hash(v_revision.config_snapshot->>'price_currency_unit');
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','pinned_config_evidence_not_usable'); END IF;
 RETURN pg_catalog.jsonb_build_object('outcome','pinned','revision_id',v_revision.revision_id,
  'config_version',v_revision.config_version,'schema_version',v_revision.schema_version,
  'snapshot_hash',v_revision.snapshot_hash,'config_snapshot',v_revision.config_snapshot);
END;
$function$;



-- Re-verification creates a new evidence row; old evidence remains auditable/revocable.
ALTER TABLE crm_control.business_config_activation_evidence
 DROP CONSTRAINT business_config_activation_evidence_business_id_revision_id_key;
CREATE INDEX business_config_activation_evidence_revision_idx
 ON crm_control.business_config_activation_evidence(business_id,revision_id,evidence_status,verified_at DESC);

CREATE FUNCTION crm_control.protect_business_config_activation_evidence()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_revision crm_control.business_config_revisions%ROWTYPE;
 v_validation jsonb; v_unit_text text; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 IF TG_OP='DELETE' THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config activation evidence is retained and revoked, never deleted';
 END IF;
 IF TG_OP='INSERT' THEN
  PERFORM crm_control.assert_platform_capability('crm_source_verifier');
  SELECT * INTO v_revision FROM crm_control.business_config_revisions
  WHERE business_id=NEW.business_id AND revision_id=NEW.revision_id FOR SHARE;
  IF NOT FOUND OR v_revision.revision_status NOT IN ('VALIDATED','APPROVED')
   OR v_revision.retention_redacted_at IS NOT NULL
   OR v_revision.config_version<>NEW.config_version
   OR v_revision.snapshot_hash<>NEW.snapshot_hash THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='activation evidence must bind the exact validated Config revision and hash';
  END IF;
  v_validation:=crm_control.validate_business_config_snapshot(v_revision.config_snapshot);
  IF v_validation->>'outcome'<>'valid' THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='activation evidence cannot bind an invalid Config snapshot';
  END IF;
  v_unit_text:=v_revision.config_snapshot->>'price_currency_unit';
  IF v_unit_text IS NULL OR crm_control.business_config_text_hash(v_unit_text)<>NEW.money_unit_profile_hash THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Money Unit Profile hash does not match the exact Config snapshot value';
  END IF;
  IF NEW.evidence_status<>'VERIFIED' OR NEW.revoked_at IS NOT NULL THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='new activation evidence must enter as VERIFIED with no revocation';
  END IF;
  NEW.verified_by:=session_user::text;
  NEW.verified_at:=v_now;
  RETURN NEW;
 END IF;
 IF NOT pg_catalog.pg_has_role(session_user,'crm_source_verifier','MEMBER') THEN
  RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='Config evidence status changes require the trusted source verifier capability';
 END IF;
 IF NEW.evidence_id IS DISTINCT FROM OLD.evidence_id
  OR NEW.business_id IS DISTINCT FROM OLD.business_id
  OR NEW.revision_id IS DISTINCT FROM OLD.revision_id
  OR NEW.config_version IS DISTINCT FROM OLD.config_version
  OR NEW.snapshot_hash IS DISTINCT FROM OLD.snapshot_hash
  OR NEW.source_binding_id IS DISTINCT FROM OLD.source_binding_id
  OR NEW.source_system_key IS DISTINCT FROM OLD.source_system_key
  OR NEW.source_schema_version IS DISTINCT FROM OLD.source_schema_version
  OR NEW.source_field_key IS DISTINCT FROM OLD.source_field_key
  OR NEW.money_unit_profile_hash IS DISTINCT FROM OLD.money_unit_profile_hash
  OR NEW.unit_definition_id IS DISTINCT FROM OLD.unit_definition_id
  OR NEW.evidence_reference IS DISTINCT FROM OLD.evidence_reference
  OR NEW.verified_by IS DISTINCT FROM OLD.verified_by
  OR NEW.verified_at IS DISTINCT FROM OLD.verified_at THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='activation evidence binding fields are immutable';
 END IF;
 IF OLD.evidence_status<>'VERIFIED'
  OR NEW.evidence_status NOT IN ('STALE','EXPIRED','REVOKED','MISMATCH','REVIEW_REQUIRED') THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='activation evidence may only move from VERIFIED to a restrictive state';
 END IF;
 IF NEW.evidence_status='REVOKED' THEN
  NEW.revoked_at:=v_now;
  IF pg_catalog.btrim(coalesce(NEW.revoked_reason,''))='' THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='evidence revocation requires a bounded reason';
  END IF;
 ELSE
  NEW.revoked_at:=NULL;
  NEW.revoked_reason:=NULL;
 END IF;
 RETURN NEW;
END;
$function$;
CREATE TRIGGER business_config_activation_evidence_protect
BEFORE INSERT OR UPDATE OR DELETE ON crm_control.business_config_activation_evidence
FOR EACH ROW EXECUTE FUNCTION crm_control.protect_business_config_activation_evidence();

-- Replace the initial trigger body with strict per-transition field allowlists.
CREATE OR REPLACE FUNCTION crm_control.protect_business_config_revision()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_policy uuid; v_days integer; v_now timestamptz:=pg_catalog.clock_timestamp();
 v_allowed text[];
BEGIN
 IF TG_OP='DELETE' THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision history is redacted, never deleted';
 END IF;
 IF TG_OP='INSERT' THEN
  IF NEW.revision_status<>'DRAFT' THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='new Config revisions must start as DRAFT';
  END IF;
  SELECT policy_id,retention_days INTO v_policy,v_days FROM crm_control.retention_policies
  WHERE business_id=NEW.business_id AND record_class='business_config_revision_snapshot' AND policy_status='active';
  IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='active Config snapshot retention policy is missing'; END IF;
  NEW.revision_id:=pg_catalog.gen_random_uuid();
  NEW.created_by:=session_user::text; NEW.created_at:=v_now; NEW.updated_at:=v_now;
  NEW.snapshot_hash:=crm_control.business_config_snapshot_hash(NEW.config_snapshot);
  NEW.retention_policy_id:=v_policy; NEW.retention_record_class:='business_config_revision_snapshot';
  NEW.retention_terminal_at:=NULL; NEW.retention_expires_at:=NULL; NEW.retention_redacted_at:=NULL;
  NEW.validated_by:=NULL; NEW.validated_at:=NULL; NEW.approved_by:=NULL; NEW.approved_at:=NULL;
  NEW.approval_reference:=NULL; NEW.approved_snapshot_hash:=NULL;
  NEW.activated_by:=NULL; NEW.activated_at:=NULL; NEW.activation_evidence_id:=NULL; NEW.superseded_at:=NULL;
  RETURN NEW;
 END IF;

 IF pg_catalog.pg_has_role(session_user,'crm_retention_worker','MEMBER')
  AND OLD.retention_redacted_at IS NULL AND NEW.retention_redacted_at IS NOT NULL
  AND NEW.config_snapshot='{}'::jsonb
  AND (pg_catalog.to_jsonb(NEW)-ARRAY['config_snapshot','retention_redacted_at']::text[])
   =(pg_catalog.to_jsonb(OLD)-ARRAY['config_snapshot','retention_redacted_at']::text[]) THEN
  NEW.retention_redacted_at:=v_now;
  RETURN NEW;
 END IF;
 IF OLD.retention_redacted_at IS NOT NULL THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='redacted Config snapshot cannot be changed or restored';
 END IF;
 IF NEW.revision_id IS DISTINCT FROM OLD.revision_id
  OR NEW.business_id IS DISTINCT FROM OLD.business_id
  OR NEW.revision_sequence IS DISTINCT FROM OLD.revision_sequence
  OR NEW.config_version IS DISTINCT FROM OLD.config_version
  OR NEW.schema_version IS DISTINCT FROM OLD.schema_version
  OR NEW.previous_revision_id IS DISTINCT FROM OLD.previous_revision_id
  OR NEW.rollback_source_revision_id IS DISTINCT FROM OLD.rollback_source_revision_id
  OR NEW.source_system_key IS DISTINCT FROM OLD.source_system_key
  OR NEW.source_record_id IS DISTINCT FROM OLD.source_record_id
  OR NEW.legacy_source_updated_at IS DISTINCT FROM OLD.legacy_source_updated_at
  OR NEW.retention_policy_id IS DISTINCT FROM OLD.retention_policy_id
  OR NEW.retention_record_class IS DISTINCT FROM OLD.retention_record_class
  OR NEW.retention_terminal_at IS DISTINCT FROM OLD.retention_terminal_at
  OR NEW.retention_expires_at IS DISTINCT FROM OLD.retention_expires_at
  OR NEW.retention_redacted_at IS DISTINCT FROM OLD.retention_redacted_at THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision identity, provenance and retention assignment are immutable';
 END IF;

 IF OLD.revision_status='DRAFT' AND NEW.revision_status='DRAFT' THEN
  v_allowed:=ARRAY['config_snapshot','snapshot_hash','change_reason','effective_at','expires_at','updated_at'];
  IF (pg_catalog.to_jsonb(NEW)-v_allowed) IS DISTINCT FROM (pg_catalog.to_jsonb(OLD)-v_allowed) THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='only DRAFT snapshot, reason and validity window may be edited';
  END IF;
  NEW.snapshot_hash:=crm_control.business_config_snapshot_hash(NEW.config_snapshot);
  NEW.updated_at:=v_now;
  RETURN NEW;
 END IF;

 IF NEW.revision_status IS DISTINCT FROM OLD.revision_status THEN
  IF OLD.revision_status='DRAFT' AND NEW.revision_status='VALIDATED' THEN
   PERFORM crm_control.assert_platform_capability('crm_platform_admin');
   v_allowed:=ARRAY['revision_status','validated_by','validated_at','updated_at'];
   NEW.validated_by:=session_user::text; NEW.validated_at:=v_now;
  ELSIF OLD.revision_status='DRAFT' AND NEW.revision_status='CANCELLED' THEN
   PERFORM crm_control.assert_platform_capability('crm_platform_admin');
   v_allowed:=ARRAY['revision_status','retention_terminal_at','retention_expires_at','updated_at'];
  ELSIF OLD.revision_status='VALIDATED' AND NEW.revision_status='APPROVED' THEN
   PERFORM crm_control.assert_platform_capability('crm_config_approver');
   IF OLD.created_by=session_user::text OR NEW.approval_reference IS NULL OR pg_catalog.btrim(NEW.approval_reference)='' THEN
    RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='independent approval with exact evidence is required';
   END IF;
   v_allowed:=ARRAY['revision_status','approval_reference','approved_by','approved_at','approved_snapshot_hash','updated_at'];
   NEW.approved_by:=session_user::text; NEW.approved_at:=v_now; NEW.approved_snapshot_hash:=OLD.snapshot_hash;
  ELSIF OLD.revision_status='VALIDATED' AND NEW.revision_status='REJECTED' THEN
   PERFORM crm_control.assert_platform_capability('crm_config_approver');
   IF OLD.created_by=session_user::text THEN
    RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='independent rejection actor is required';
   END IF;
   v_allowed:=ARRAY['revision_status','retention_terminal_at','retention_expires_at','updated_at'];
  ELSIF OLD.revision_status='APPROVED' AND NEW.revision_status='ACTIVE' THEN
   PERFORM crm_control.assert_platform_capability('crm_config_activator');
   IF OLD.created_by=session_user::text OR OLD.approved_by=session_user::text OR NEW.activation_evidence_id IS NULL THEN
    RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='independent activation and verified source/money-unit evidence are required';
   END IF;
   v_allowed:=ARRAY['revision_status','activation_evidence_id','activated_by','activated_at','updated_at'];
   NEW.activated_by:=session_user::text; NEW.activated_at:=v_now;
  ELSIF OLD.revision_status='ACTIVE' AND NEW.revision_status='SUPERSEDED' THEN
   PERFORM crm_control.assert_platform_capability('crm_config_activator');
   v_allowed:=ARRAY['revision_status','superseded_at','retention_terminal_at','retention_expires_at','updated_at'];
   NEW.superseded_at:=v_now;
  ELSE
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='invalid Config revision state transition';
  END IF;
  IF (pg_catalog.to_jsonb(NEW)-v_allowed) IS DISTINCT FROM (pg_catalog.to_jsonb(OLD)-v_allowed) THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision lifecycle transition attempted an unauthorized field change';
  END IF;
  NEW.updated_at:=v_now;
  IF NEW.revision_status IN ('SUPERSEDED','REJECTED','CANCELLED') THEN
   SELECT retention_days INTO v_days FROM crm_control.retention_policies WHERE policy_id=OLD.retention_policy_id;
   NEW.retention_terminal_at:=v_now;
   NEW.retention_expires_at:=v_now+pg_catalog.make_interval(days=>v_days);
  END IF;
  RETURN NEW;
 END IF;
 RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision permits only DRAFT edits or a legal lifecycle transition';
END;
$function$;

CREATE FUNCTION crm_control.cancel_business_config_draft(
 p_business_id text,p_revision_id uuid,p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_revision crm_control.business_config_revisions%ROWTYPE; v_fp text; v_existing jsonb;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_platform_admin');
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','cancel','business_id',p_business_id,'revision_id',p_revision_id,'reason',p_reason
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','revision_not_found'); END IF;
 IF v_revision.revision_status<>'DRAFT' THEN
  RETURN pg_catalog.jsonb_build_object('outcome','revision_not_cancellable');
 END IF;
 UPDATE crm_control.business_config_revisions SET revision_status='CANCELLED'
 WHERE business_id=p_business_id AND revision_id=p_revision_id;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_CANCELLED',p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','cancelled','revision_id',p_revision_id)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','cancelled','revision_id',p_revision_id);
END;
$function$;

CREATE FUNCTION crm_control.reject_business_config_revision(
 p_business_id text,p_revision_id uuid,p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_revision crm_control.business_config_revisions%ROWTYPE; v_fp text; v_existing jsonb;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_config_approver');
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','reject','business_id',p_business_id,'revision_id',p_revision_id,'reason',p_reason
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','revision_not_found'); END IF;
 IF v_revision.revision_status<>'VALIDATED' THEN
  RETURN pg_catalog.jsonb_build_object('outcome','revision_not_rejectable');
 END IF;
 IF v_revision.created_by=session_user::text THEN
  RETURN pg_catalog.jsonb_build_object('outcome','independent_rejection_required');
 END IF;
 UPDATE crm_control.business_config_revisions SET revision_status='REJECTED'
 WHERE business_id=p_business_id AND revision_id=p_revision_id;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_REJECTED',p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','rejected','revision_id',p_revision_id)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','rejected','revision_id',p_revision_id);
END;
$function$;



-- Extend M005's allowlisted bounded purge API for the two Package B classes.
-- A current snapshot or any snapshot referenced by a live rollback draft / open
-- response batch is never eligible, even if an expiry timestamp is tampered with.
CREATE OR REPLACE FUNCTION crm_control.purge_business_retention(
 p_business_id text,p_record_class text,p_limit integer DEFAULT 100
)
RETURNS integer
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control,crm_runtime,crm_identity
AS $function$
DECLARE
 v_table text;
 v_set text;
 v_extra text:='';
 v_count integer;
 v_actor text:=session_user::text;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_retention_worker');
 IF p_limit IS NULL OR p_limit<1 OR p_limit>500 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='purge batch size must be 1..500';
 END IF;
 IF EXISTS(
  SELECT 1 FROM crm_control.retention_holds
  WHERE business_id=p_business_id AND record_class=p_record_class AND released_at IS NULL
 ) THEN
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
  WHEN 'business_config_revision_snapshot' THEN
   v_table:='crm_control.business_config_revisions';
   v_set:='config_snapshot=''{}''::jsonb';
   v_extra:=' AND t.revision_status IN (''SUPERSEDED'',''REJECTED'',''CANCELLED'')'
    ||' AND NOT EXISTS (SELECT 1 FROM crm_control.business_config_stream s WHERE s.business_id=t.business_id AND s.current_revision_id=t.revision_id)'
    ||' AND NOT EXISTS (SELECT 1 FROM crm_control.business_config_revisions d WHERE d.business_id=t.business_id AND d.rollback_source_revision_id=t.revision_id AND d.revision_status IN (''DRAFT'',''VALIDATED'',''APPROVED''))'
    ||' AND NOT EXISTS (SELECT 1 FROM crm_runtime.response_batches b WHERE b.config_revision_id=t.revision_id AND b.batch_status IN (''pending'',''claimed'',''processing'',''retry''))';
  WHEN 'business_config_revision_audit' THEN
   v_table:='crm_control.business_config_revision_audit';
   v_set:='event_metadata=''{}''::jsonb';
  ELSE
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='record class is not enabled for Business purge';
 END CASE;

 EXECUTE pg_catalog.format(
  'WITH picked AS (SELECT t.ctid FROM %s t WHERE t.business_id=$1 AND t.retention_record_class=$2 AND t.retention_expires_at<=pg_catalog.clock_timestamp() AND t.retention_redacted_at IS NULL %s ORDER BY t.retention_expires_at LIMIT $3 FOR UPDATE OF t SKIP LOCKED) UPDATE %s t SET %s,retention_redacted_at=pg_catalog.clock_timestamp() FROM picked WHERE t.ctid=picked.ctid',
  v_table,v_extra,v_table,v_set
 ) USING p_business_id,p_record_class,p_limit;

 GET DIAGNOSTICS v_count=ROW_COUNT;
 INSERT INTO crm_control.retention_purge_operations(
  business_id,purged_record_class,records_redacted,actor_principal,operation_metadata
 ) VALUES(
  p_business_id,p_record_class,v_count,v_actor,
  pg_catalog.jsonb_build_object('batch_limit',p_limit,'migration','006_phase1_business_config_revision_engine')
 );
 RETURN v_count;
END;
$function$;

-- Restrict all storage to owner/definer functions. The three operator/runtime
-- capability groups receive only exact API signatures; no direct table access.
REVOKE ALL ON TABLE
 crm_control.business_config_domain_catalog,
 crm_control.business_config_domain_schema_catalog,
 crm_control.business_config_revisions,
 crm_control.business_config_stream,
 crm_control.business_config_activation_evidence,
 crm_control.business_config_revision_audit
 FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_source_verifier,crm_retention_worker;

REVOKE ALL ON FUNCTION crm_control.business_config_snapshot_hash(jsonb) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.business_config_text_hash(text) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.validate_business_config_snapshot(jsonb) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.protect_business_config_revision() FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.protect_business_config_revision_audit() FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.protect_business_config_stream() FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.protect_business_config_activation_evidence() FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.find_business_config_request(text,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.record_business_config_audit(text,uuid,text,text,text,text,jsonb) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;

REVOKE ALL ON FUNCTION crm_control.create_business_config_draft(text,uuid,jsonb,text,text,timestamptz,timestamptz) FROM PUBLIC,crm_runtime,crm_migrator,crm_config_approver,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.update_business_config_draft(text,uuid,jsonb,text,text,timestamptz,timestamptz) FROM PUBLIC,crm_runtime,crm_migrator,crm_config_approver,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.validate_business_config_draft(text,uuid,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_config_approver,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.cancel_business_config_draft(text,uuid,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_config_approver,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.reject_business_config_revision(text,uuid,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.approve_business_config_revision(text,uuid,text,text,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.activate_business_config_revision(text,uuid,uuid,text,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver;
REVOKE ALL ON FUNCTION crm_control.create_business_config_rollback_draft(text,uuid,uuid,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_config_approver,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.pin_current_config_to_response_batch(uuid,text,bigint) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.read_pinned_config_for_response_batch(uuid,text,bigint) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator;

GRANT USAGE ON SCHEMA crm_control TO crm_platform_admin,crm_config_approver,crm_config_activator,crm_runtime;
GRANT EXECUTE ON FUNCTION crm_control.create_business_config_draft(text,uuid,jsonb,text,text,timestamptz,timestamptz) TO crm_platform_admin;
GRANT EXECUTE ON FUNCTION crm_control.update_business_config_draft(text,uuid,jsonb,text,text,timestamptz,timestamptz) TO crm_platform_admin;
GRANT EXECUTE ON FUNCTION crm_control.validate_business_config_draft(text,uuid,text,text) TO crm_platform_admin;
GRANT EXECUTE ON FUNCTION crm_control.cancel_business_config_draft(text,uuid,text,text) TO crm_platform_admin;
GRANT EXECUTE ON FUNCTION crm_control.reject_business_config_revision(text,uuid,text,text) TO crm_config_approver;
GRANT EXECUTE ON FUNCTION crm_control.approve_business_config_revision(text,uuid,text,text,text,text) TO crm_config_approver;
GRANT EXECUTE ON FUNCTION crm_control.activate_business_config_revision(text,uuid,uuid,text,text,text) TO crm_config_activator;
GRANT EXECUTE ON FUNCTION crm_control.create_business_config_rollback_draft(text,uuid,uuid,text,text) TO crm_platform_admin;
GRANT EXECUTE ON FUNCTION crm_control.pin_current_config_to_response_batch(uuid,text,bigint) TO crm_runtime;
GRANT EXECUTE ON FUNCTION crm_control.read_pinned_config_for_response_batch(uuid,text,bigint) TO crm_runtime;

INSERT INTO crm_control.schema_migrations(migration_id,description,checksum_sha256)
VALUES(
 '006_phase1_business_config_revision_engine',
 'Add immutable Business Config revision ledger, guarded lifecycle APIs and retention classes',
 '0000000000000000000000000000000000000000000000000000000000000000'
);

COMMIT;

    OR pg_catalog.length(v_entry->>'source_type')>64
    OR pg_catalog.length(v_entry->>'source_name')>128
    OR (v_entry->>'source_name') ~ '://|[?&]' THEN
    RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','data_source_alias_invalid','alias',v_alias);
   END IF;
  END LOOP;
 END IF;

 FOREACH v_key IN ARRAY ARRAY['business_policies_json','field_mappings_json','relation_rules_json'] LOOP
  IF p_snapshot ? v_key AND pg_catalog.jsonb_typeof(p_snapshot->v_key)<>'null' THEN
   RETURN pg_catalog.jsonb_build_object('outcome','unsupported_feature','feature',v_key);
  END IF;
 END LOOP;

 IF p_snapshot ? 'price_currency_unit' AND pg_catalog.jsonb_typeof(p_snapshot->'price_currency_unit')<>'null' THEN
  IF pg_catalog.jsonb_typeof(p_snapshot->'price_currency_unit')<>'string'
   OR pg_catalog.length(p_snapshot->>'price_currency_unit')>4096
   OR pg_catalog.btrim(p_snapshot->>'price_currency_unit')='' THEN
   RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','money_unit_serialization_invalid');
  END IF;
  BEGIN
   v_unit:=(p_snapshot->>'price_currency_unit')::jsonb;
  EXCEPTION WHEN others THEN
   RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','money_unit_json_invalid');
  END;
  IF pg_catalog.jsonb_typeof(v_unit)<>'object'
   OR v_unit->>'schema' IS DISTINCT FROM 'money-unit/v1'
   OR pg_catalog.jsonb_typeof(v_unit->'profile_version')<>'number'
   OR (v_unit->>'profile_version') !~ '^[1-9][0-9]*$'
   OR pg_catalog.jsonb_typeof(v_unit->'currency_code')<>'string'
   OR (v_unit->>'currency_code') !~ '^[A-Z]{3}$'
   OR pg_catalog.jsonb_typeof(v_unit->'unit_definition_id')<>'string'
   OR pg_catalog.btrim(v_unit->>'unit_definition_id')=''
   OR pg_catalog.jsonb_typeof(v_unit->'source_denomination')<>'string'
   OR pg_catalog.btrim(v_unit->>'source_denomination')=''
   OR pg_catalog.jsonb_typeof(v_unit->'base_unit')<>'string'
   OR pg_catalog.btrim(v_unit->>'base_unit')=''
   OR pg_catalog.jsonb_typeof(v_unit->'factor_to_base')<>'string'
   OR (v_unit->>'factor_to_base') !~ '^[0-9]+([.][0-9]+)?$'
   OR pg_catalog.jsonb_typeof(v_unit->'amount_precision')<>'number'
   OR (v_unit->>'amount_precision') !~ '^(0|[1-9]|1[0-2])$'
   OR pg_catalog.jsonb_object_length(v_unit)<>8 THEN
   RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','money_unit_profile_schema_invalid');
  END IF;
 END IF;

 RETURN pg_catalog.jsonb_build_object('outcome','valid','schema_version','business-config/v1');
END;
$function$;

CREATE FUNCTION crm_control.protect_business_config_revision()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_policy uuid; v_days integer; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 IF TG_OP='DELETE' THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision history is redacted, never deleted';
 END IF;
 IF TG_OP='INSERT' THEN
  IF NEW.revision_status<>'DRAFT' THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='new Config revisions must start as DRAFT';
  END IF;
  SELECT policy_id,retention_days INTO v_policy,v_days FROM crm_control.retention_policies
  WHERE business_id=NEW.business_id AND record_class='business_config_revision_snapshot' AND policy_status='active';
  IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='active Config snapshot retention policy is missing'; END IF;
  NEW.revision_id:=pg_catalog.gen_random_uuid();
  NEW.created_by:=session_user::text;
  NEW.created_at:=v_now;
  NEW.updated_at:=v_now;
  NEW.snapshot_hash:=crm_control.business_config_snapshot_hash(NEW.config_snapshot);
  NEW.retention_policy_id:=v_policy;
  NEW.retention_record_class:='business_config_revision_snapshot';
  NEW.retention_terminal_at:=NULL;
  NEW.retention_expires_at:=NULL;
  NEW.retention_redacted_at:=NULL;
  NEW.validated_by:=NULL; NEW.validated_at:=NULL;
  NEW.approved_by:=NULL; NEW.approved_at:=NULL; NEW.approval_reference:=NULL;
  NEW.approved_snapshot_hash:=NULL;
  NEW.activated_by:=NULL; NEW.activated_at:=NULL; NEW.activation_evidence_id:=NULL;
  NEW.superseded_at:=NULL;
  RETURN NEW;
 END IF;

 -- Only crm_retention_worker may perform the exact bounded snapshot redaction.
 IF pg_catalog.pg_has_role(session_user,'crm_retention_worker','MEMBER')
  AND OLD.retention_redacted_at IS NULL AND NEW.retention_redacted_at IS NOT NULL
  AND NEW.config_snapshot='{}'::jsonb
  AND (pg_catalog.to_jsonb(NEW)-ARRAY['config_snapshot','retention_redacted_at']::text[])
      =(pg_catalog.to_jsonb(OLD)-ARRAY['config_snapshot','retention_redacted_at']::text[]) THEN
  NEW.retention_redacted_at:=v_now;
  RETURN NEW;
 END IF;
 IF OLD.retention_redacted_at IS NOT NULL THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='redacted Config snapshot cannot be changed or restored';
 END IF;
 IF NEW.revision_id IS DISTINCT FROM OLD.revision_id
  OR NEW.business_id IS DISTINCT FROM OLD.business_id
  OR NEW.revision_sequence IS DISTINCT FROM OLD.revision_sequence
  OR NEW.config_version IS DISTINCT FROM OLD.config_version
  OR NEW.schema_version IS DISTINCT FROM OLD.schema_version
  OR NEW.previous_revision_id IS DISTINCT FROM OLD.previous_revision_id
  OR NEW.rollback_source_revision_id IS DISTINCT FROM OLD.rollback_source_revision_id
  OR NEW.source_system_key IS DISTINCT FROM OLD.source_system_key
  OR NEW.source_record_id IS DISTINCT FROM OLD.source_record_id
  OR NEW.legacy_source_updated_at IS DISTINCT FROM OLD.legacy_source_updated_at
  OR NEW.retention_policy_id IS DISTINCT FROM OLD.retention_policy_id
  OR NEW.retention_record_class IS DISTINCT FROM OLD.retention_record_class
  OR NEW.retention_terminal_at IS DISTINCT FROM OLD.retention_terminal_at
  OR NEW.retention_expires_at IS DISTINCT FROM OLD.retention_expires_at
  OR NEW.retention_redacted_at IS DISTINCT FROM OLD.retention_redacted_at THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision identity, provenance and retention assignment are immutable';
 END IF;

 IF OLD.revision_status='DRAFT' AND NEW.revision_status='DRAFT' THEN
  IF (pg_catalog.to_jsonb(NEW)-ARRAY['config_snapshot','snapshot_hash','change_reason','effective_at','expires_at','updated_at']::text[])
    IS DISTINCT FROM
     (pg_catalog.to_jsonb(OLD)-ARRAY['config_snapshot','snapshot_hash','change_reason','effective_at','expires_at','updated_at']::text[]) THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='only DRAFT snapshot, reason and validity window may be edited';
  END IF;
  NEW.snapshot_hash:=crm_control.business_config_snapshot_hash(NEW.config_snapshot);
  NEW.updated_at:=v_now;
  RETURN NEW;
 END IF;

 IF NEW.revision_status IS DISTINCT FROM OLD.revision_status THEN
  IF NOT (
   (OLD.revision_status='DRAFT' AND NEW.revision_status IN ('VALIDATED','CANCELLED'))
   OR (OLD.revision_status='VALIDATED' AND NEW.revision_status IN ('APPROVED','REJECTED'))
   OR (OLD.revision_status='APPROVED' AND NEW.revision_status='ACTIVE')
   OR (OLD.revision_status='ACTIVE' AND NEW.revision_status='SUPERSEDED')
  ) THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='invalid Config revision state transition';
  END IF;
  IF NEW.config_snapshot IS DISTINCT FROM OLD.config_snapshot OR NEW.snapshot_hash IS DISTINCT FROM OLD.snapshot_hash THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='validated Config snapshot is immutable';
  END IF;
  NEW.updated_at:=v_now;
  CASE NEW.revision_status
   WHEN 'VALIDATED' THEN
    PERFORM crm_control.assert_platform_capability('crm_platform_admin');
    NEW.validated_by:=session_user::text; NEW.validated_at:=v_now;
   WHEN 'CANCELLED' THEN
    PERFORM crm_control.assert_platform_capability('crm_platform_admin');
   WHEN 'REJECTED' THEN
    PERFORM crm_control.assert_platform_capability('crm_config_approver');
   WHEN 'APPROVED' THEN
    PERFORM crm_control.assert_platform_capability('crm_config_approver');
    IF NEW.approval_reference IS NULL OR pg_catalog.btrim(NEW.approval_reference)='' THEN
     RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='approval evidence reference is required';
    END IF;
    NEW.approved_by:=session_user::text; NEW.approved_at:=v_now;
    NEW.approved_snapshot_hash:=OLD.snapshot_hash;
   WHEN 'ACTIVE' THEN
    PERFORM crm_control.assert_platform_capability('crm_config_activator');
    NEW.activated_by:=session_user::text; NEW.activated_at:=v_now;
    IF NEW.activation_evidence_id IS NULL THEN
     RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='verified C1/D activation evidence is required';
    END IF;
   WHEN 'SUPERSEDED' THEN
    PERFORM crm_control.assert_platform_capability('crm_config_activator');
    NEW.superseded_at:=v_now;
  END CASE;
  IF NEW.revision_status IN ('SUPERSEDED','REJECTED','CANCELLED') THEN
   SELECT retention_days INTO v_days FROM crm_control.retention_policies WHERE policy_id=OLD.retention_policy_id;
   NEW.retention_terminal_at:=v_now;
   NEW.retention_expires_at:=v_now+pg_catalog.make_interval(days=>v_days);
  END IF;
  RETURN NEW;
 END IF;
 RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision permits only DRAFT edits or a legal lifecycle transition';
END;
$function$;

CREATE TRIGGER business_config_revision_protect
BEFORE INSERT OR UPDATE OR DELETE ON crm_control.business_config_revisions
FOR EACH ROW EXECUTE FUNCTION crm_control.protect_business_config_revision();

CREATE FUNCTION crm_control.protect_business_config_revision_audit()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_policy uuid; v_days integer; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 IF TG_OP='DELETE' THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config audit rows are redacted, never deleted'; END IF;
 IF TG_OP='UPDATE' THEN
  IF pg_catalog.pg_has_role(session_user,'crm_retention_worker','MEMBER')
   AND OLD.retention_redacted_at IS NULL AND NEW.retention_redacted_at IS NOT NULL
   AND NEW.event_metadata='{}'::jsonb
   AND (pg_catalog.to_jsonb(NEW)-ARRAY['event_metadata','retention_redacted_at']::text[])
     =(pg_catalog.to_jsonb(OLD)-ARRAY['event_metadata','retention_redacted_at']::text[]) THEN
   NEW.retention_redacted_at:=v_now;
   RETURN NEW;
  END IF;
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config audit events are immutable except for bounded retention redaction';
 END IF;
 SELECT policy_id,retention_days INTO v_policy,v_days FROM crm_control.retention_policies
 WHERE business_id=NEW.business_id AND record_class='business_config_revision_audit' AND policy_status='active';
 IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='active Config audit retention policy is missing'; END IF;
 NEW.actor_principal:=session_user::text;
 NEW.occurred_at:=v_now;
 NEW.retention_policy_id:=v_policy;
 NEW.retention_record_class:='business_config_revision_audit';
 NEW.retention_expires_at:=v_now+pg_catalog.make_interval(days=>v_days);
 NEW.retention_redacted_at:=NULL;
 RETURN NEW;
END;
$function$;
CREATE TRIGGER business_config_revision_audit_protect
BEFORE INSERT OR UPDATE OR DELETE ON crm_control.business_config_revision_audit
FOR EACH ROW EXECUTE FUNCTION crm_control.protect_business_config_revision_audit();

CREATE FUNCTION crm_control.protect_business_config_stream()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_status text; v_business text;
BEGIN
 IF TG_OP='DELETE' THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config stream identity cannot be deleted'; END IF;
 IF TG_OP='INSERT' THEN
  PERFORM crm_control.assert_platform_capability('crm_platform_admin');
  IF NEW.current_revision_id IS NOT NULL OR NEW.next_revision_sequence<>1 OR NEW.pointer_version<>0 THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='new Config stream must have an empty pointer and initial sequence';
  END IF;
  NEW.updated_at:=pg_catalog.clock_timestamp();
  RETURN NEW;
 END IF;
 IF NEW.business_id IS DISTINCT FROM OLD.business_id THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config stream Business_ID is immutable';
 END IF;
 IF NEW.next_revision_sequence<>OLD.next_revision_sequence THEN
  PERFORM crm_control.assert_platform_capability('crm_platform_admin');
  IF NEW.next_revision_sequence<>OLD.next_revision_sequence+1
   OR NEW.current_revision_id IS DISTINCT FROM OLD.current_revision_id
   OR NEW.pointer_version<>OLD.pointer_version THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision sequence may advance by exactly one without changing pointer';
  END IF;
 ELSIF NEW.current_revision_id IS DISTINCT FROM OLD.current_revision_id THEN
  PERFORM crm_control.assert_platform_capability('crm_config_activator');
  IF NEW.pointer_version<>OLD.pointer_version+1
   OR NEW.next_revision_sequence<>OLD.next_revision_sequence THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config pointer requires exact CAS version increment';
  END IF;
  IF NEW.current_revision_id IS NOT NULL THEN
   SELECT revision_status,business_id INTO v_status,v_business
   FROM crm_control.business_config_revisions WHERE revision_id=NEW.current_revision_id;
   IF NOT FOUND OR v_status<>'ACTIVE' OR v_business<>NEW.business_id THEN
    RAISE EXCEPTION USING ERRCODE='23514',MESSAGE='current Config pointer must reference an ACTIVE same-Business revision';
   END IF;
  END IF;
 ELSE
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config stream update has no permitted state change';
 END IF;
 NEW.updated_at:=pg_catalog.clock_timestamp();
 RETURN NEW;
END;
$function$;
CREATE TRIGGER business_config_stream_protect
BEFORE INSERT OR UPDATE OR DELETE ON crm_control.business_config_stream
FOR EACH ROW EXECUTE FUNCTION crm_control.protect_business_config_stream();



CREATE FUNCTION crm_control.find_business_config_request(
 p_business_id text,p_idempotency_key text,p_request_fingerprint text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_event crm_control.business_config_revision_audit%ROWTYPE;
BEGIN
 -- Serialize equal Business/idempotency-key requests before checking the audit ledger.
 PERFORM pg_catalog.pg_advisory_xact_lock(
  pg_catalog.hashtext(p_business_id),pg_catalog.hashtext(p_idempotency_key)
 );
 SELECT * INTO v_event FROM crm_control.business_config_revision_audit
 WHERE business_id=p_business_id AND idempotency_key=p_idempotency_key
 ORDER BY occurred_at,event_id LIMIT 1;
 IF NOT FOUND THEN RETURN NULL; END IF;
 IF v_event.request_fingerprint<>p_request_fingerprint THEN
  RETURN pg_catalog.jsonb_build_object('outcome','idempotency_conflict');
 END IF;
 RETURN v_event.event_metadata;
END;
$function$;

CREATE FUNCTION crm_control.record_business_config_audit(
 p_business_id text,p_revision_id uuid,p_event_type text,p_idempotency_key text,
 p_request_fingerprint text,p_reason text,p_metadata jsonb
)
RETURNS uuid LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_id uuid;
BEGIN
 INSERT INTO crm_control.business_config_revision_audit(
  business_id,revision_id,event_type,idempotency_key,request_fingerprint,
  actor_principal,reason,event_metadata
 ) VALUES(
  p_business_id,p_revision_id,p_event_type,p_idempotency_key,p_request_fingerprint,
  session_user::text,p_reason,coalesce(p_metadata,'{}'::jsonb)
 ) RETURNING event_id INTO v_id;
 RETURN v_id;
END;
$function$;

CREATE FUNCTION crm_control.create_business_config_draft(
 p_business_id text,p_expected_current_revision_id uuid,p_snapshot jsonb,
 p_change_reason text,p_idempotency_key text,p_effective_at timestamptz,p_expires_at timestamptz
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE
 v_business_status text; v_stream crm_control.business_config_stream%ROWTYPE;
 v_revision uuid; v_sequence bigint; v_version text; v_fp text; v_existing jsonb;
 v_hash text; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_platform_admin');
 IF pg_catalog.btrim(coalesce(p_business_id,''))='' OR p_snapshot IS NULL
  OR pg_catalog.jsonb_typeof(p_snapshot)<>'object'
  OR pg_catalog.btrim(coalesce(p_change_reason,''))='' OR pg_catalog.length(p_change_reason)>500
  OR pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR (p_expires_at IS NOT NULL AND p_effective_at IS NOT NULL AND p_expires_at<=p_effective_at) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='Config draft inputs are missing or outside their bounded contract';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','create_draft','business_id',p_business_id,'expected_current_revision_id',p_expected_current_revision_id,
  'snapshot',p_snapshot,'change_reason',p_change_reason,'effective_at',p_effective_at,'expires_at',p_expires_at
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;

 SELECT business_status INTO v_business_status FROM crm_control.business_registry
 WHERE business_id=p_business_id FOR SHARE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','business_not_found'); END IF;
 IF v_business_status IN ('OFFBOARDING','TERMINATED') THEN
  RETURN pg_catalog.jsonb_build_object('outcome','business_not_eligible');
 END IF;
 INSERT INTO crm_control.business_config_stream(business_id)
 VALUES(p_business_id) ON CONFLICT(business_id) DO NOTHING;
 SELECT * INTO v_stream FROM crm_control.business_config_stream
 WHERE business_id=p_business_id FOR UPDATE;
 IF v_stream.current_revision_id IS DISTINCT FROM p_expected_current_revision_id THEN
  PERFORM crm_control.record_business_config_audit(
   p_business_id,NULL,'CONFIG_DRAFT_CREATE_BLOCKED',p_idempotency_key,v_fp,p_change_reason,
   pg_catalog.jsonb_build_object('outcome','version_conflict',
    'current_revision_id',v_stream.current_revision_id,'pointer_version',v_stream.pointer_version)
  );
  RETURN pg_catalog.jsonb_build_object('outcome','version_conflict',
   'current_revision_id',v_stream.current_revision_id,'pointer_version',v_stream.pointer_version);
 END IF;
 v_sequence:=v_stream.next_revision_sequence;
 v_version:='r'||v_sequence::text;
 UPDATE crm_control.business_config_stream
 SET next_revision_sequence=next_revision_sequence+1
 WHERE business_id=p_business_id;
 INSERT INTO crm_control.business_config_revisions(
  business_id,revision_sequence,config_version,revision_status,schema_version,
  config_snapshot,snapshot_hash,previous_revision_id,change_reason,effective_at,expires_at,
  retention_policy_id
 ) VALUES(
  p_business_id,v_sequence,v_version,'DRAFT','business-config/v1',
  p_snapshot,'0',v_stream.current_revision_id,p_change_reason,coalesce(p_effective_at,v_now),p_expires_at,
  (SELECT policy_id FROM crm_control.retention_policies
   WHERE business_id=p_business_id AND record_class='business_config_revision_snapshot' AND policy_status='active')
 ) RETURNING revision_id,snapshot_hash INTO v_revision,v_hash;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,v_revision,'CONFIG_DRAFT_CREATED',p_idempotency_key,v_fp,p_change_reason,
  pg_catalog.jsonb_build_object('outcome','draft_created','revision_id',v_revision,
   'config_version',v_version,'revision_sequence',v_sequence,'snapshot_hash',v_hash)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','draft_created','revision_id',v_revision,
  'config_version',v_version,'revision_sequence',v_sequence,'snapshot_hash',v_hash);
END;
$function$;

CREATE FUNCTION crm_control.update_business_config_draft(
 p_business_id text,p_revision_id uuid,p_snapshot jsonb,p_change_reason text,
 p_idempotency_key text,p_effective_at timestamptz,p_expires_at timestamptz
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_revision crm_control.business_config_revisions%ROWTYPE;
 v_fp text; v_existing jsonb; v_hash text;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_platform_admin');
 IF p_snapshot IS NULL OR pg_catalog.jsonb_typeof(p_snapshot)<>'object'
  OR pg_catalog.btrim(coalesce(p_change_reason,''))='' OR pg_catalog.length(p_change_reason)>500
  OR pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR (p_expires_at IS NOT NULL AND p_effective_at IS NOT NULL AND p_expires_at<=p_effective_at) THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='Config draft update inputs are invalid';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','update_draft','business_id',p_business_id,'revision_id',p_revision_id,
  'snapshot',p_snapshot,'change_reason',p_change_reason,'effective_at',p_effective_at,'expires_at',p_expires_at
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','revision_not_found'); END IF;
 IF v_revision.revision_status<>'DRAFT' OR v_revision.retention_redacted_at IS NOT NULL THEN
  RETURN pg_catalog.jsonb_build_object('outcome','draft_not_editable','revision_status',v_revision.revision_status);
 END IF;
 UPDATE crm_control.business_config_revisions
 SET config_snapshot=p_snapshot,change_reason=p_change_reason,
  effective_at=coalesce(p_effective_at,effective_at),expires_at=p_expires_at
 WHERE revision_id=p_revision_id AND business_id=p_business_id
 RETURNING snapshot_hash INTO v_hash;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_DRAFT_UPDATED',p_idempotency_key,v_fp,p_change_reason,
  pg_catalog.jsonb_build_object('outcome','draft_updated','revision_id',p_revision_id,'snapshot_hash',v_hash)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','draft_updated','revision_id',p_revision_id,'snapshot_hash',v_hash);
END;
$function$;

CREATE FUNCTION crm_control.validate_business_config_draft(
 p_business_id text,p_revision_id uuid,p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_revision crm_control.business_config_revisions%ROWTYPE;
 v_fp text; v_existing jsonb; v_result jsonb;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_platform_admin');
 IF pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR pg_catalog.btrim(coalesce(p_reason,''))='' OR pg_catalog.length(p_reason)>500 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='validation idempotency key and reason are required';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','validate_draft','business_id',p_business_id,'revision_id',p_revision_id
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','revision_not_found'); END IF;
 IF v_revision.revision_status<>'DRAFT' OR v_revision.retention_redacted_at IS NOT NULL THEN
  RETURN pg_catalog.jsonb_build_object('outcome','draft_not_validatable','revision_status',v_revision.revision_status);
 END IF;
 v_result:=crm_control.validate_business_config_snapshot(v_revision.config_snapshot);
 IF v_result->>'outcome'<>'valid' THEN
  PERFORM crm_control.record_business_config_audit(
   p_business_id,p_revision_id,'CONFIG_VALIDATION_FAILED',p_idempotency_key,v_fp,p_reason,
   pg_catalog.jsonb_build_object('outcome',v_result->>'outcome','error_code',v_result->>'error_code',
    'feature',v_result->>'feature','field',v_result->>'field','domain',v_result->>'domain')
  );
  RETURN v_result||pg_catalog.jsonb_build_object('revision_id',p_revision_id);
 END IF;
 UPDATE crm_control.business_config_revisions SET revision_status='VALIDATED'
 WHERE business_id=p_business_id AND revision_id=p_revision_id;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_VALIDATED',p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','validated','revision_id',p_revision_id,
   'snapshot_hash',v_revision.snapshot_hash,'schema_version',v_revision.schema_version)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','validated','revision_id',p_revision_id,
  'snapshot_hash',v_revision.snapshot_hash,'schema_version',v_revision.schema_version);
END;
$function$;

CREATE FUNCTION crm_control.approve_business_config_revision(
 p_business_id text,p_revision_id uuid,p_expected_snapshot_hash text,
 p_approval_reference text,p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_revision crm_control.business_config_revisions%ROWTYPE;
 v_fp text; v_existing jsonb;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_config_approver');
 IF pg_catalog.btrim(coalesce(p_expected_snapshot_hash,'')) !~ '^[0-9a-f]{64}$'
  OR pg_catalog.btrim(coalesce(p_approval_reference,''))='' OR pg_catalog.length(p_approval_reference)>500
  OR pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR pg_catalog.btrim(coalesce(p_reason,''))='' OR pg_catalog.length(p_reason)>500 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='Config approval inputs are invalid';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','approve','business_id',p_business_id,'revision_id',p_revision_id,
  'snapshot_hash',p_expected_snapshot_hash,'approval_reference',p_approval_reference
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','revision_not_found'); END IF;
 IF v_revision.revision_status<>'VALIDATED' THEN
  RETURN pg_catalog.jsonb_build_object('outcome','revision_not_approvable','revision_status',v_revision.revision_status);
 END IF;
 IF v_revision.snapshot_hash<>p_expected_snapshot_hash THEN
  RETURN pg_catalog.jsonb_build_object('outcome','snapshot_hash_conflict');
 END IF;
 IF v_revision.created_by=session_user::text THEN
  RETURN pg_catalog.jsonb_build_object('outcome','independent_approval_required');
 END IF;
 UPDATE crm_control.business_config_revisions
 SET revision_status='APPROVED',approval_reference=p_approval_reference
 WHERE business_id=p_business_id AND revision_id=p_revision_id;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_APPROVED',p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','approved','revision_id',p_revision_id,
   'snapshot_hash',p_expected_snapshot_hash,'approval_reference',p_approval_reference)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','approved','revision_id',p_revision_id,
  'snapshot_hash',p_expected_snapshot_hash);
END;
$function$;

CREATE FUNCTION crm_control.activate_business_config_revision(
 p_business_id text,p_revision_id uuid,p_expected_current_revision_id uuid,
 p_expected_snapshot_hash text,p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE
 v_business_status text; v_stream crm_control.business_config_stream%ROWTYPE;
 v_revision crm_control.business_config_revisions%ROWTYPE;
 v_previous crm_control.business_config_revisions%ROWTYPE;
 v_evidence crm_control.business_config_activation_evidence%ROWTYPE;
 v_unit_text text; v_validation jsonb; v_fp text; v_existing jsonb; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_config_activator');
 IF pg_catalog.btrim(coalesce(p_expected_snapshot_hash,'')) !~ '^[0-9a-f]{64}$'
  OR pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR pg_catalog.btrim(coalesce(p_reason,''))='' OR pg_catalog.length(p_reason)>500 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='Config activation inputs are invalid';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','activate','business_id',p_business_id,'revision_id',p_revision_id,
  'expected_current_revision_id',p_expected_current_revision_id,'snapshot_hash',p_expected_snapshot_hash
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;

 SELECT business_status INTO v_business_status FROM crm_control.business_registry
 WHERE business_id=p_business_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','business_not_found'); END IF;
 IF v_business_status<>'ACTIVE' THEN RETURN pg_catalog.jsonb_build_object('outcome','business_not_active'); END IF;
 SELECT * INTO v_stream FROM crm_control.business_config_stream
 WHERE business_id=p_business_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','config_stream_not_found'); END IF;
 IF v_stream.current_revision_id IS DISTINCT FROM p_expected_current_revision_id THEN
  RETURN pg_catalog.jsonb_build_object('outcome','version_conflict',
   'current_revision_id',v_stream.current_revision_id,'pointer_version',v_stream.pointer_version);
 END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','revision_not_found'); END IF;
 IF v_revision.revision_status<>'APPROVED' THEN
  RETURN pg_catalog.jsonb_build_object('outcome','revision_not_approved','revision_status',v_revision.revision_status);
 END IF;
 IF v_revision.previous_revision_id IS DISTINCT FROM p_expected_current_revision_id THEN
  RETURN pg_catalog.jsonb_build_object('outcome','version_conflict','reason','draft_previous_revision_mismatch');
 END IF;
 IF v_revision.snapshot_hash<>p_expected_snapshot_hash
  OR v_revision.approved_snapshot_hash IS DISTINCT FROM p_expected_snapshot_hash THEN
  RETURN pg_catalog.jsonb_build_object('outcome','snapshot_hash_conflict');
 END IF;
 IF v_revision.created_by=session_user::text OR v_revision.approved_by=session_user::text THEN
  RETURN pg_catalog.jsonb_build_object('outcome','independent_activation_required');
 END IF;
 IF v_revision.effective_at>v_now OR (v_revision.expires_at IS NOT NULL AND v_revision.expires_at<=v_now) THEN
  RETURN pg_catalog.jsonb_build_object('outcome','revision_outside_effective_window');
 END IF;
 v_validation:=crm_control.validate_business_config_snapshot(v_revision.config_snapshot);
 IF v_validation->>'outcome'<>'valid' THEN
  RETURN pg_catalog.jsonb_build_object('outcome','activation_blocked_invalid_snapshot','validation',v_validation);
 END IF;
 v_unit_text:=v_revision.config_snapshot->>'price_currency_unit';
 IF v_unit_text IS NULL THEN
  RETURN pg_catalog.jsonb_build_object('outcome','activation_blocked_money_unit_not_verified');
 END IF;
 SELECT * INTO v_evidence FROM crm_control.business_config_activation_evidence
 WHERE business_id=p_business_id AND revision_id=p_revision_id
  AND config_version=v_revision.config_version
  AND snapshot_hash=v_revision.snapshot_hash
  AND money_unit_profile_hash=crm_control.business_config_text_hash(v_unit_text)
  AND evidence_status='VERIFIED'
  AND (valid_until IS NULL OR valid_until>v_now)
  AND revoked_at IS NULL
 ORDER BY verified_at DESC,evidence_id
 LIMIT 1
 FOR SHARE;
 IF NOT FOUND THEN
  RETURN pg_catalog.jsonb_build_object('outcome','activation_blocked_source_or_money_unit_evidence_missing_or_mismatched');
 END IF;

 IF v_stream.current_revision_id IS NOT NULL THEN
  SELECT * INTO v_previous FROM crm_control.business_config_revisions
  WHERE business_id=p_business_id AND revision_id=v_stream.current_revision_id FOR UPDATE;
  IF NOT FOUND OR v_previous.revision_status<>'ACTIVE' THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config stream pointer does not reference the expected ACTIVE revision';
  END IF;
  UPDATE crm_control.business_config_revisions SET revision_status='SUPERSEDED'
  WHERE business_id=p_business_id AND revision_id=v_previous.revision_id;
 END IF;
 UPDATE crm_control.business_config_revisions
 SET revision_status='ACTIVE',activation_evidence_id=v_evidence.evidence_id
 WHERE business_id=p_business_id AND revision_id=p_revision_id;
 UPDATE crm_control.business_config_stream
 SET current_revision_id=p_revision_id,pointer_version=pointer_version+1
 WHERE business_id=p_business_id;

 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_ACTIVATED',p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','activated','revision_id',p_revision_id,
   'config_version',v_revision.config_version,'snapshot_hash',v_revision.snapshot_hash,
   'activation_evidence_id',v_evidence.evidence_id,'pointer_version',v_stream.pointer_version+1)
 );
 IF v_stream.current_revision_id IS NOT NULL THEN
  PERFORM crm_control.record_business_config_audit(
   p_business_id,v_stream.current_revision_id,'CONFIG_SUPERSEDED',p_idempotency_key,v_fp,p_reason,
   pg_catalog.jsonb_build_object('outcome','superseded','revision_id',v_stream.current_revision_id,
    'replaced_by_revision_id',p_revision_id)
  );
 END IF;
 RETURN pg_catalog.jsonb_build_object('outcome','activated','revision_id',p_revision_id,
  'config_version',v_revision.config_version,'snapshot_hash',v_revision.snapshot_hash,
  'activation_evidence_id',v_evidence.evidence_id,'pointer_version',v_stream.pointer_version+1);
END;
$function$;

CREATE FUNCTION crm_control.create_business_config_rollback_draft(
 p_business_id text,p_source_revision_id uuid,p_expected_current_revision_id uuid,
 p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_source crm_control.business_config_revisions%ROWTYPE;
 v_stream crm_control.business_config_stream%ROWTYPE; v_sequence bigint; v_version text;
 v_revision uuid; v_hash text; v_fp text; v_existing jsonb;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_platform_admin');
 IF pg_catalog.btrim(coalesce(p_business_id,''))='' OR p_source_revision_id IS NULL
  OR pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR pg_catalog.btrim(coalesce(p_reason,''))='' OR pg_catalog.length(p_reason)>500 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='rollback draft inputs are invalid';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','rollback_draft','business_id',p_business_id,'source_revision_id',p_source_revision_id,
  'expected_current_revision_id',p_expected_current_revision_id,'reason',p_reason
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 INSERT INTO crm_control.business_config_stream(business_id)
 VALUES(p_business_id) ON CONFLICT(business_id) DO NOTHING;
 SELECT * INTO v_stream FROM crm_control.business_config_stream WHERE business_id=p_business_id FOR UPDATE;
 IF v_stream.current_revision_id IS DISTINCT FROM p_expected_current_revision_id THEN
  PERFORM crm_control.record_business_config_audit(
   p_business_id,NULL,'CONFIG_ROLLBACK_DRAFT_BLOCKED',p_idempotency_key,v_fp,p_reason,
   pg_catalog.jsonb_build_object('outcome','version_conflict','current_revision_id',v_stream.current_revision_id)
  );
  RETURN pg_catalog.jsonb_build_object('outcome','version_conflict','current_revision_id',v_stream.current_revision_id);
 END IF;
 SELECT * INTO v_source FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_source_revision_id FOR SHARE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','rollback_source_not_found'); END IF;
 IF v_source.revision_status<>'SUPERSEDED' OR v_source.retention_redacted_at IS NOT NULL
  OR v_source.config_snapshot='{}'::jsonb THEN
  RETURN pg_catalog.jsonb_build_object('outcome','rollback_source_not_eligible');
 END IF;
 v_sequence:=v_stream.next_revision_sequence; v_version:='r'||v_sequence::text;
 UPDATE crm_control.business_config_stream SET next_revision_sequence=next_revision_sequence+1
 WHERE business_id=p_business_id;
 INSERT INTO crm_control.business_config_revisions(
  business_id,revision_sequence,config_version,revision_status,schema_version,
  config_snapshot,snapshot_hash,previous_revision_id,rollback_source_revision_id,
  change_reason,effective_at,retention_policy_id
 ) VALUES(
  p_business_id,v_sequence,v_version,'DRAFT',v_source.schema_version,
  v_source.config_snapshot,'0',v_stream.current_revision_id,p_source_revision_id,
  p_reason,pg_catalog.clock_timestamp(),
  (SELECT policy_id FROM crm_control.retention_policies
   WHERE business_id=p_business_id AND record_class='business_config_revision_snapshot' AND policy_status='active')
 ) RETURNING revision_id,snapshot_hash INTO v_revision,v_hash;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,v_revision,'CONFIG_ROLLBACK_DRAFT_CREATED',p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','rollback_draft_created','revision_id',v_revision,
   'rollback_source_revision_id',p_source_revision_id,'config_version',v_version,'snapshot_hash',v_hash)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','rollback_draft_created','revision_id',v_revision,
  'rollback_source_revision_id',p_source_revision_id,'config_version',v_version,'snapshot_hash',v_hash);
END;
$function$;

CREATE FUNCTION crm_control.pin_current_config_to_response_batch(
 p_response_batch_id uuid,p_worker_id text,p_lease_generation bigint
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control,crm_runtime
AS $function$
DECLARE v_batch crm_runtime.response_batches%ROWTYPE; v_stream crm_control.business_config_stream%ROWTYPE;
 v_revision crm_control.business_config_revisions%ROWTYPE; v_evidence crm_control.business_config_activation_evidence%ROWTYPE;
 v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_runtime');
 IF p_response_batch_id IS NULL OR pg_catalog.btrim(coalesce(p_worker_id,''))=''
  OR p_lease_generation IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='response batch lease context is required';
 END IF;
 SELECT * INTO v_batch FROM crm_runtime.response_batches
 WHERE response_batch_id=p_response_batch_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','batch_not_found'); END IF;
 IF v_batch.batch_status NOT IN ('claimed','processing') OR v_batch.worker_id<>p_worker_id
  OR v_batch.lease_generation<>p_lease_generation THEN
  RETURN pg_catalog.jsonb_build_object('outcome','batch_lease_mismatch');
 END IF;
 IF v_batch.config_revision_id IS NOT NULL THEN
  RETURN pg_catalog.jsonb_build_object('outcome','already_pinned','revision_id',v_batch.config_revision_id);
 END IF;
 SELECT * INTO v_stream FROM crm_control.business_config_stream
 WHERE business_id=v_batch.business_id FOR SHARE;
 IF NOT FOUND OR v_stream.current_revision_id IS NULL THEN
  RETURN pg_catalog.jsonb_build_object('outcome','config_not_configured');
 END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=v_batch.business_id AND revision_id=v_stream.current_revision_id;
 IF NOT FOUND OR v_revision.revision_status<>'ACTIVE'
  OR v_revision.retention_redacted_at IS NOT NULL
  OR v_revision.effective_at>v_now OR (v_revision.expires_at IS NOT NULL AND v_revision.expires_at<=v_now) THEN
  RETURN pg_catalog.jsonb_build_object('outcome','current_config_not_usable');
 END IF;
 SELECT * INTO v_evidence FROM crm_control.business_config_activation_evidence
 WHERE evidence_id=v_revision.activation_evidence_id AND business_id=v_batch.business_id
  AND evidence_status='VERIFIED' AND revoked_at IS NULL AND (valid_until IS NULL OR valid_until>v_now)
  AND config_version=v_revision.config_version
  AND snapshot_hash=v_revision.snapshot_hash
  AND money_unit_profile_hash=crm_control.business_config_text_hash(v_revision.config_snapshot->>'price_currency_unit');
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','activation_evidence_not_usable'); END IF;
 UPDATE crm_runtime.response_batches SET config_revision_id=v_revision.revision_id
 WHERE response_batch_id=p_response_batch_id AND config_revision_id IS NULL;
 RETURN pg_catalog.jsonb_build_object('outcome','pinned','revision_id',v_revision.revision_id,
  'config_version',v_revision.config_version,'snapshot_hash',v_revision.snapshot_hash);
END;
$function$;

CREATE FUNCTION crm_control.read_pinned_config_for_response_batch(
 p_response_batch_id uuid,p_worker_id text,p_lease_generation bigint
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control,crm_runtime
AS $function$
DECLARE v_batch crm_runtime.response_batches%ROWTYPE; v_revision crm_control.business_config_revisions%ROWTYPE;
 v_evidence crm_control.business_config_activation_evidence%ROWTYPE;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_runtime');
 SELECT * INTO v_batch FROM crm_runtime.response_batches
 WHERE response_batch_id=p_response_batch_id;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','batch_not_found'); END IF;
 IF v_batch.batch_status NOT IN ('claimed','processing') OR v_batch.worker_id<>p_worker_id
  OR v_batch.lease_generation<>p_lease_generation THEN
  RETURN pg_catalog.jsonb_build_object('outcome','batch_lease_mismatch');
 END IF;
 IF v_batch.config_revision_id IS NULL THEN RETURN pg_catalog.jsonb_build_object('outcome','config_not_pinned'); END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=v_batch.business_id AND revision_id=v_batch.config_revision_id;
 IF NOT FOUND OR v_revision.retention_redacted_at IS NOT NULL
  OR v_revision.revision_status NOT IN ('ACTIVE','SUPERSEDED') THEN
  RETURN pg_catalog.jsonb_build_object('outcome','pinned_config_not_available');
 END IF;
 SELECT * INTO v_evidence FROM crm_control.business_config_activation_evidence
 WHERE evidence_id=v_revision.activation_evidence_id AND business_id=v_batch.business_id
  AND evidence_status='VERIFIED' AND revoked_at IS NULL AND (valid_until IS NULL OR valid_until>pg_catalog.clock_timestamp())
  AND config_version=v_revision.config_version
  AND snapshot_hash=v_revision.snapshot_hash
  AND money_unit_profile_hash=crm_control.business_config_text_hash(v_revision.config_snapshot->>'price_currency_unit');
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','pinned_config_evidence_not_usable'); END IF;
 RETURN pg_catalog.jsonb_build_object('outcome','pinned','revision_id',v_revision.revision_id,
  'config_version',v_revision.config_version,'schema_version',v_revision.schema_version,
  'snapshot_hash',v_revision.snapshot_hash,'config_snapshot',v_revision.config_snapshot);
END;
$function$;



-- Re-verification creates a new evidence row; old evidence remains auditable/revocable.
ALTER TABLE crm_control.business_config_activation_evidence
 DROP CONSTRAINT business_config_activation_evidence_business_id_revision_id_key;
CREATE INDEX business_config_activation_evidence_revision_idx
 ON crm_control.business_config_activation_evidence(business_id,revision_id,evidence_status,verified_at DESC);

CREATE FUNCTION crm_control.protect_business_config_activation_evidence()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_revision crm_control.business_config_revisions%ROWTYPE;
 v_validation jsonb; v_unit_text text; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 IF TG_OP='DELETE' THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config activation evidence is retained and revoked, never deleted';
 END IF;
 IF TG_OP='INSERT' THEN
  PERFORM crm_control.assert_platform_capability('crm_source_verifier');
  SELECT * INTO v_revision FROM crm_control.business_config_revisions
  WHERE business_id=NEW.business_id AND revision_id=NEW.revision_id FOR SHARE;
  IF NOT FOUND OR v_revision.revision_status NOT IN ('VALIDATED','APPROVED')
   OR v_revision.retention_redacted_at IS NOT NULL
   OR v_revision.config_version<>NEW.config_version
   OR v_revision.snapshot_hash<>NEW.snapshot_hash THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='activation evidence must bind the exact validated Config revision and hash';
  END IF;
  v_validation:=crm_control.validate_business_config_snapshot(v_revision.config_snapshot);
  IF v_validation->>'outcome'<>'valid' THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='activation evidence cannot bind an invalid Config snapshot';
  END IF;
  v_unit_text:=v_revision.config_snapshot->>'price_currency_unit';
  IF v_unit_text IS NULL OR crm_control.business_config_text_hash(v_unit_text)<>NEW.money_unit_profile_hash THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Money Unit Profile hash does not match the exact Config snapshot value';
  END IF;
  IF NEW.evidence_status<>'VERIFIED' OR NEW.revoked_at IS NOT NULL THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='new activation evidence must enter as VERIFIED with no revocation';
  END IF;
  NEW.verified_by:=session_user::text;
  NEW.verified_at:=v_now;
  RETURN NEW;
 END IF;
 IF NOT pg_catalog.pg_has_role(session_user,'crm_source_verifier','MEMBER') THEN
  RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='Config evidence status changes require the trusted source verifier capability';
 END IF;
 IF NEW.evidence_id IS DISTINCT FROM OLD.evidence_id
  OR NEW.business_id IS DISTINCT FROM OLD.business_id
  OR NEW.revision_id IS DISTINCT FROM OLD.revision_id
  OR NEW.config_version IS DISTINCT FROM OLD.config_version
  OR NEW.snapshot_hash IS DISTINCT FROM OLD.snapshot_hash
  OR NEW.source_binding_id IS DISTINCT FROM OLD.source_binding_id
  OR NEW.source_system_key IS DISTINCT FROM OLD.source_system_key
  OR NEW.source_schema_version IS DISTINCT FROM OLD.source_schema_version
  OR NEW.source_field_key IS DISTINCT FROM OLD.source_field_key
  OR NEW.money_unit_profile_hash IS DISTINCT FROM OLD.money_unit_profile_hash
  OR NEW.unit_definition_id IS DISTINCT FROM OLD.unit_definition_id
  OR NEW.evidence_reference IS DISTINCT FROM OLD.evidence_reference
  OR NEW.verified_by IS DISTINCT FROM OLD.verified_by
  OR NEW.verified_at IS DISTINCT FROM OLD.verified_at THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='activation evidence binding fields are immutable';
 END IF;
 IF OLD.evidence_status<>'VERIFIED'
  OR NEW.evidence_status NOT IN ('STALE','EXPIRED','REVOKED','MISMATCH','REVIEW_REQUIRED') THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='activation evidence may only move from VERIFIED to a restrictive state';
 END IF;
 IF NEW.evidence_status='REVOKED' THEN
  NEW.revoked_at:=v_now;
  IF pg_catalog.btrim(coalesce(NEW.revoked_reason,''))='' THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='evidence revocation requires a bounded reason';
  END IF;
 ELSE
  NEW.revoked_at:=NULL;
  NEW.revoked_reason:=NULL;
 END IF;
 RETURN NEW;
END;
$function$;
CREATE TRIGGER business_config_activation_evidence_protect
BEFORE INSERT OR UPDATE OR DELETE ON crm_control.business_config_activation_evidence
FOR EACH ROW EXECUTE FUNCTION crm_control.protect_business_config_activation_evidence();

-- Replace the initial trigger body with strict per-transition field allowlists.
CREATE OR REPLACE FUNCTION crm_control.protect_business_config_revision()
RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_policy uuid; v_days integer; v_now timestamptz:=pg_catalog.clock_timestamp();
 v_allowed text[];
BEGIN
 IF TG_OP='DELETE' THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision history is redacted, never deleted';
 END IF;
 IF TG_OP='INSERT' THEN
  IF NEW.revision_status<>'DRAFT' THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='new Config revisions must start as DRAFT';
  END IF;
  SELECT policy_id,retention_days INTO v_policy,v_days FROM crm_control.retention_policies
  WHERE business_id=NEW.business_id AND record_class='business_config_revision_snapshot' AND policy_status='active';
  IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='active Config snapshot retention policy is missing'; END IF;
  NEW.revision_id:=pg_catalog.gen_random_uuid();
  NEW.created_by:=session_user::text; NEW.created_at:=v_now; NEW.updated_at:=v_now;
  NEW.snapshot_hash:=crm_control.business_config_snapshot_hash(NEW.config_snapshot);
  NEW.retention_policy_id:=v_policy; NEW.retention_record_class:='business_config_revision_snapshot';
  NEW.retention_terminal_at:=NULL; NEW.retention_expires_at:=NULL; NEW.retention_redacted_at:=NULL;
  NEW.validated_by:=NULL; NEW.validated_at:=NULL; NEW.approved_by:=NULL; NEW.approved_at:=NULL;
  NEW.approval_reference:=NULL; NEW.approved_snapshot_hash:=NULL;
  NEW.activated_by:=NULL; NEW.activated_at:=NULL; NEW.activation_evidence_id:=NULL; NEW.superseded_at:=NULL;
  RETURN NEW;
 END IF;

 IF pg_catalog.pg_has_role(session_user,'crm_retention_worker','MEMBER')
  AND OLD.retention_redacted_at IS NULL AND NEW.retention_redacted_at IS NOT NULL
  AND NEW.config_snapshot='{}'::jsonb
  AND (pg_catalog.to_jsonb(NEW)-ARRAY['config_snapshot','retention_redacted_at']::text[])
   =(pg_catalog.to_jsonb(OLD)-ARRAY['config_snapshot','retention_redacted_at']::text[]) THEN
  NEW.retention_redacted_at:=v_now;
  RETURN NEW;
 END IF;
 IF OLD.retention_redacted_at IS NOT NULL THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='redacted Config snapshot cannot be changed or restored';
 END IF;
 IF NEW.revision_id IS DISTINCT FROM OLD.revision_id
  OR NEW.business_id IS DISTINCT FROM OLD.business_id
  OR NEW.revision_sequence IS DISTINCT FROM OLD.revision_sequence
  OR NEW.config_version IS DISTINCT FROM OLD.config_version
  OR NEW.schema_version IS DISTINCT FROM OLD.schema_version
  OR NEW.previous_revision_id IS DISTINCT FROM OLD.previous_revision_id
  OR NEW.rollback_source_revision_id IS DISTINCT FROM OLD.rollback_source_revision_id
  OR NEW.source_system_key IS DISTINCT FROM OLD.source_system_key
  OR NEW.source_record_id IS DISTINCT FROM OLD.source_record_id
  OR NEW.legacy_source_updated_at IS DISTINCT FROM OLD.legacy_source_updated_at
  OR NEW.retention_policy_id IS DISTINCT FROM OLD.retention_policy_id
  OR NEW.retention_record_class IS DISTINCT FROM OLD.retention_record_class
  OR NEW.retention_terminal_at IS DISTINCT FROM OLD.retention_terminal_at
  OR NEW.retention_expires_at IS DISTINCT FROM OLD.retention_expires_at
  OR NEW.retention_redacted_at IS DISTINCT FROM OLD.retention_redacted_at THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision identity, provenance and retention assignment are immutable';
 END IF;

 IF OLD.revision_status='DRAFT' AND NEW.revision_status='DRAFT' THEN
  v_allowed:=ARRAY['config_snapshot','snapshot_hash','change_reason','effective_at','expires_at','updated_at'];
  IF (pg_catalog.to_jsonb(NEW)-v_allowed) IS DISTINCT FROM (pg_catalog.to_jsonb(OLD)-v_allowed) THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='only DRAFT snapshot, reason and validity window may be edited';
  END IF;
  NEW.snapshot_hash:=crm_control.business_config_snapshot_hash(NEW.config_snapshot);
  NEW.updated_at:=v_now;
  RETURN NEW;
 END IF;

 IF NEW.revision_status IS DISTINCT FROM OLD.revision_status THEN
  IF OLD.revision_status='DRAFT' AND NEW.revision_status='VALIDATED' THEN
   PERFORM crm_control.assert_platform_capability('crm_platform_admin');
   v_allowed:=ARRAY['revision_status','validated_by','validated_at','updated_at'];
   NEW.validated_by:=session_user::text; NEW.validated_at:=v_now;
  ELSIF OLD.revision_status='DRAFT' AND NEW.revision_status='CANCELLED' THEN
   PERFORM crm_control.assert_platform_capability('crm_platform_admin');
   v_allowed:=ARRAY['revision_status','retention_terminal_at','retention_expires_at','updated_at'];
  ELSIF OLD.revision_status='VALIDATED' AND NEW.revision_status='APPROVED' THEN
   PERFORM crm_control.assert_platform_capability('crm_config_approver');
   IF OLD.created_by=session_user::text OR NEW.approval_reference IS NULL OR pg_catalog.btrim(NEW.approval_reference)='' THEN
    RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='independent approval with exact evidence is required';
   END IF;
   v_allowed:=ARRAY['revision_status','approval_reference','approved_by','approved_at','approved_snapshot_hash','updated_at'];
   NEW.approved_by:=session_user::text; NEW.approved_at:=v_now; NEW.approved_snapshot_hash:=OLD.snapshot_hash;
  ELSIF OLD.revision_status='VALIDATED' AND NEW.revision_status='REJECTED' THEN
   PERFORM crm_control.assert_platform_capability('crm_config_approver');
   IF OLD.created_by=session_user::text THEN
    RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='independent rejection actor is required';
   END IF;
   v_allowed:=ARRAY['revision_status','retention_terminal_at','retention_expires_at','updated_at'];
  ELSIF OLD.revision_status='APPROVED' AND NEW.revision_status='ACTIVE' THEN
   PERFORM crm_control.assert_platform_capability('crm_config_activator');
   IF OLD.created_by=session_user::text OR OLD.approved_by=session_user::text OR NEW.activation_evidence_id IS NULL THEN
    RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='independent activation and verified source/money-unit evidence are required';
   END IF;
   v_allowed:=ARRAY['revision_status','activation_evidence_id','activated_by','activated_at','updated_at'];
   NEW.activated_by:=session_user::text; NEW.activated_at:=v_now;
  ELSIF OLD.revision_status='ACTIVE' AND NEW.revision_status='SUPERSEDED' THEN
   PERFORM crm_control.assert_platform_capability('crm_config_activator');
   v_allowed:=ARRAY['revision_status','superseded_at','retention_terminal_at','retention_expires_at','updated_at'];
   NEW.superseded_at:=v_now;
  ELSE
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='invalid Config revision state transition';
  END IF;
  IF (pg_catalog.to_jsonb(NEW)-v_allowed) IS DISTINCT FROM (pg_catalog.to_jsonb(OLD)-v_allowed) THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision lifecycle transition attempted an unauthorized field change';
  END IF;
  NEW.updated_at:=v_now;
  IF NEW.revision_status IN ('SUPERSEDED','REJECTED','CANCELLED') THEN
   SELECT retention_days INTO v_days FROM crm_control.retention_policies WHERE policy_id=OLD.retention_policy_id;
   NEW.retention_terminal_at:=v_now;
   NEW.retention_expires_at:=v_now+pg_catalog.make_interval(days=>v_days);
  END IF;
  RETURN NEW;
 END IF;
 RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config revision permits only DRAFT edits or a legal lifecycle transition';
END;
$function$;

CREATE FUNCTION crm_control.cancel_business_config_draft(
 p_business_id text,p_revision_id uuid,p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_revision crm_control.business_config_revisions%ROWTYPE; v_fp text; v_existing jsonb;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_platform_admin');
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','cancel','business_id',p_business_id,'revision_id',p_revision_id,'reason',p_reason
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','revision_not_found'); END IF;
 IF v_revision.revision_status<>'DRAFT' THEN
  RETURN pg_catalog.jsonb_build_object('outcome','revision_not_cancellable');
 END IF;
 UPDATE crm_control.business_config_revisions SET revision_status='CANCELLED'
 WHERE business_id=p_business_id AND revision_id=p_revision_id;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_CANCELLED',p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','cancelled','revision_id',p_revision_id)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','cancelled','revision_id',p_revision_id);
END;
$function$;

CREATE FUNCTION crm_control.reject_business_config_revision(
 p_business_id text,p_revision_id uuid,p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_revision crm_control.business_config_revisions%ROWTYPE; v_fp text; v_existing jsonb;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_config_approver');
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','reject','business_id',p_business_id,'revision_id',p_revision_id,'reason',p_reason
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','revision_not_found'); END IF;
 IF v_revision.revision_status<>'VALIDATED' THEN
  RETURN pg_catalog.jsonb_build_object('outcome','revision_not_rejectable');
 END IF;
 IF v_revision.created_by=session_user::text THEN
  RETURN pg_catalog.jsonb_build_object('outcome','independent_rejection_required');
 END IF;
 UPDATE crm_control.business_config_revisions SET revision_status='REJECTED'
 WHERE business_id=p_business_id AND revision_id=p_revision_id;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_REJECTED',p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','rejected','revision_id',p_revision_id)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','rejected','revision_id',p_revision_id);
END;
$function$;



-- Extend M005's allowlisted bounded purge API for the two Package B classes.
-- A current snapshot or any snapshot referenced by a live rollback draft / open
-- response batch is never eligible, even if an expiry timestamp is tampered with.
CREATE OR REPLACE FUNCTION crm_control.purge_business_retention(
 p_business_id text,p_record_class text,p_limit integer DEFAULT 100
)
RETURNS integer
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control,crm_runtime,crm_identity
AS $function$
DECLARE
 v_table text;
 v_set text;
 v_extra text:='';
 v_count integer;
 v_actor text:=session_user::text;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_retention_worker');
 IF p_limit IS NULL OR p_limit<1 OR p_limit>500 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='purge batch size must be 1..500';
 END IF;
 IF EXISTS(
  SELECT 1 FROM crm_control.retention_holds
  WHERE business_id=p_business_id AND record_class=p_record_class AND released_at IS NULL
 ) THEN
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
  WHEN 'business_config_revision_snapshot' THEN
   v_table:='crm_control.business_config_revisions';
   v_set:='config_snapshot=''{}''::jsonb';
   v_extra:=' AND t.revision_status IN (''SUPERSEDED'',''REJECTED'',''CANCELLED'')'
    ||' AND NOT EXISTS (SELECT 1 FROM crm_control.business_config_stream s WHERE s.business_id=t.business_id AND s.current_revision_id=t.revision_id)'
    ||' AND NOT EXISTS (SELECT 1 FROM crm_control.business_config_revisions d WHERE d.business_id=t.business_id AND d.rollback_source_revision_id=t.revision_id AND d.revision_status IN (''DRAFT'',''VALIDATED'',''APPROVED''))'
    ||' AND NOT EXISTS (SELECT 1 FROM crm_runtime.response_batches b WHERE b.config_revision_id=t.revision_id AND b.batch_status IN (''pending'',''claimed'',''processing'',''retry''))';
  WHEN 'business_config_revision_audit' THEN
   v_table:='crm_control.business_config_revision_audit';
   v_set:='event_metadata=''{}''::jsonb';
  ELSE
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='record class is not enabled for Business purge';
 END CASE;

 EXECUTE pg_catalog.format(
  'WITH picked AS (SELECT t.ctid FROM %s t WHERE t.business_id=$1 AND t.retention_record_class=$2 AND t.retention_expires_at<=pg_catalog.clock_timestamp() AND t.retention_redacted_at IS NULL %s ORDER BY t.retention_expires_at LIMIT $3 FOR UPDATE OF t SKIP LOCKED) UPDATE %s t SET %s,retention_redacted_at=pg_catalog.clock_timestamp() FROM picked WHERE t.ctid=picked.ctid',
  v_table,v_extra,v_table,v_set
 ) USING p_business_id,p_record_class,p_limit;

 GET DIAGNOSTICS v_count=ROW_COUNT;
 INSERT INTO crm_control.retention_purge_operations(
  business_id,purged_record_class,records_redacted,actor_principal,operation_metadata
 ) VALUES(
  p_business_id,p_record_class,v_count,v_actor,
  pg_catalog.jsonb_build_object('batch_limit',p_limit,'migration','006_phase1_business_config_revision_engine')
 );
 RETURN v_count;
END;
$function$;

-- Restrict all storage to owner/definer functions. The three operator/runtime
-- capability groups receive only exact API signatures; no direct table access.
REVOKE ALL ON TABLE
 crm_control.business_config_domain_catalog,
 crm_control.business_config_domain_schema_catalog,
 crm_control.business_config_revisions,
 crm_control.business_config_stream,
 crm_control.business_config_activation_evidence,
 crm_control.business_config_revision_audit
 FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_source_verifier,crm_retention_worker;

REVOKE ALL ON FUNCTION crm_control.business_config_snapshot_hash(jsonb) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.business_config_text_hash(text) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.validate_business_config_snapshot(jsonb) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.protect_business_config_revision() FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.protect_business_config_revision_audit() FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.protect_business_config_stream() FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.protect_business_config_activation_evidence() FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.find_business_config_request(text,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.record_business_config_audit(text,uuid,text,text,text,text,jsonb) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;

REVOKE ALL ON FUNCTION crm_control.create_business_config_draft(text,uuid,jsonb,text,text,timestamptz,timestamptz) FROM PUBLIC,crm_runtime,crm_migrator,crm_config_approver,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.update_business_config_draft(text,uuid,jsonb,text,text,timestamptz,timestamptz) FROM PUBLIC,crm_runtime,crm_migrator,crm_config_approver,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.validate_business_config_draft(text,uuid,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_config_approver,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.cancel_business_config_draft(text,uuid,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_config_approver,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.reject_business_config_revision(text,uuid,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.approve_business_config_revision(text,uuid,text,text,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.activate_business_config_revision(text,uuid,uuid,text,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver;
REVOKE ALL ON FUNCTION crm_control.create_business_config_rollback_draft(text,uuid,uuid,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_config_approver,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.pin_current_config_to_response_batch(uuid,text,bigint) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator;
REVOKE ALL ON FUNCTION crm_control.read_pinned_config_for_response_batch(uuid,text,bigint) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator;

GRANT USAGE ON SCHEMA crm_control TO crm_platform_admin,crm_config_approver,crm_config_activator,crm_runtime;
GRANT EXECUTE ON FUNCTION crm_control.create_business_config_draft(text,uuid,jsonb,text,text,timestamptz,timestamptz) TO crm_platform_admin;
GRANT EXECUTE ON FUNCTION crm_control.update_business_config_draft(text,uuid,jsonb,text,text,timestamptz,timestamptz) TO crm_platform_admin;
GRANT EXECUTE ON FUNCTION crm_control.validate_business_config_draft(text,uuid,text,text) TO crm_platform_admin;
GRANT EXECUTE ON FUNCTION crm_control.cancel_business_config_draft(text,uuid,text,text) TO crm_platform_admin;
GRANT EXECUTE ON FUNCTION crm_control.reject_business_config_revision(text,uuid,text,text) TO crm_config_approver;
GRANT EXECUTE ON FUNCTION crm_control.approve_business_config_revision(text,uuid,text,text,text,text) TO crm_config_approver;
GRANT EXECUTE ON FUNCTION crm_control.activate_business_config_revision(text,uuid,uuid,text,text,text) TO crm_config_activator;
GRANT EXECUTE ON FUNCTION crm_control.create_business_config_rollback_draft(text,uuid,uuid,text,text) TO crm_platform_admin;
GRANT EXECUTE ON FUNCTION crm_control.pin_current_config_to_response_batch(uuid,text,bigint) TO crm_runtime;
GRANT EXECUTE ON FUNCTION crm_control.read_pinned_config_for_response_batch(uuid,text,bigint) TO crm_runtime;

INSERT INTO crm_control.schema_migrations(migration_id,description,checksum_sha256)
VALUES(
 '006_phase1_business_config_revision_engine',
 'Add immutable Business Config revision ledger, guarded lifecycle APIs and retention classes',
 '0000000000000000000000000000000000000000000000000000000000000000'
);

COMMIT;
