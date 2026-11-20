-- Phase 1 Package B hardening: Config Evidence retention + guarded batch pinning.
-- Depends on 006_phase1_business_config_revision_engine; no live Config is activated here.
BEGIN;
SET LOCAL ROLE crm_owner;

DO $preflight$
BEGIN
 IF NOT EXISTS (
  SELECT 1 FROM crm_control.schema_migrations
  WHERE migration_id='006_phase1_business_config_revision_engine'
   AND checksum_sha256='ac1dd77f9191b765158083cbae03c2c5e14daffcf3a862c8f849ae861daeaf72'
 ) THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='M007 requires the verified Package B Config revision migration';
 END IF;
 IF to_regclass('crm_control.business_config_activation_evidence') IS NULL
 OR to_regclass('crm_control.business_config_revisions') IS NULL
 OR to_regclass('crm_runtime.response_batches') IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='M007 Config evidence and response batch tables are required';
 END IF;
 IF EXISTS(SELECT 1 FROM crm_control.schema_migrations WHERE migration_id='007_phase1_business_config_guarded_evidence_and_pinning') THEN
  RAISE EXCEPTION USING ERRCODE='42P07',MESSAGE='M007 already exists; inspect migration ledger';
 END IF;
END;
$preflight$;

INSERT INTO crm_control.retention_record_class_catalog(
 record_scope,record_class,retention_days,clock_start_rule,expiry_action,v1_enabled
) VALUES(
 'BUSINESS','business_config_activation_evidence',365,
 'config_revision_superseded_or_rejected','REDACT_CONTENT',true
);

INSERT INTO crm_control.retention_policies(
 business_id,record_class,retention_days,created_by,evidence_reference
)
SELECT br.business_id,'business_config_activation_evidence',365,
 'migration:007_phase1_business_config_guarded_evidence_and_pinning',
 'schema_migrations:006_phase1_business_config_revision_engine'
FROM crm_control.business_registry br
ON CONFLICT(business_id,record_class,policy_version) DO NOTHING;

ALTER TABLE crm_control.business_config_activation_evidence
 DROP CONSTRAINT business_config_activation_evidence_business_id_revision_id_key;
CREATE INDEX business_config_activation_evidence_revision_idx
 ON crm_control.business_config_activation_evidence(business_id,revision_id,evidence_status,verified_at DESC);

ALTER TABLE crm_control.business_config_activation_evidence
 ADD COLUMN evidence_reference_sha256 text CHECK(evidence_reference_sha256 IS NULL OR evidence_reference_sha256 ~ '^[0-9a-f]{64}
 ADD COLUMN retention_policy_id uuid,
 ADD COLUMN retention_record_class text NOT NULL DEFAULT 'business_config_activation_evidence'
  CHECK(retention_record_class='business_config_activation_evidence'),
 ADD COLUMN retention_terminal_at timestamptz,
 ADD COLUMN retention_expires_at timestamptz,
 ADD COLUMN retention_redacted_at timestamptz;

UPDATE crm_control.business_config_activation_evidence e
SET evidence_reference_sha256=crm_control.business_config_text_hash(e.evidence_reference),
    retention_policy_id=p.policy_id
FROM crm_control.retention_policies p
WHERE p.business_id=e.business_id AND p.record_class='business_config_activation_evidence'
 AND p.policy_status='active';

ALTER TABLE crm_control.business_config_activation_evidence
 ALTER COLUMN evidence_reference_sha256 SET NOT NULL,
 ALTER COLUMN retention_policy_id SET NOT NULL,
 ADD CONSTRAINT business_config_activation_evidence_retention_fk
  FOREIGN KEY(retention_policy_id,business_id,retention_record_class)
  REFERENCES crm_control.retention_policies(policy_id,business_id,record_class)
  ON UPDATE RESTRICT ON DELETE RESTRICT,
 ADD CONSTRAINT business_config_activation_evidence_retention_clock_ck
  CHECK((retention_terminal_at IS NULL)=(retention_expires_at IS NULL));

CREATE OR REPLACE FUNCTION crm_control.protect_business_config_activation_evidence()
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
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config activation evidence is retained/revoked, never deleted';
 END IF;
 IF TG_OP='INSERT' THEN
  PERFORM crm_control.assert_platform_capability('crm_source_verifier');
  SELECT * INTO v_revision FROM crm_control.business_config_revisions
  WHERE business_id=NEW.business_id AND revision_id=NEW.revision_id FOR SHARE;
  IF NOT FOUND OR v_revision.revision_status NOT IN ('VALIDATED','APPROVED')
   OR v_revision.retention_redacted_at IS NOT NULL
   OR v_revision.config_version<>NEW.config_version
   OR v_revision.snapshot_hash<>NEW.snapshot_hash THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='activation evidence must bind the exact validated Config revision/hash';
  END IF;
  v_validation:=crm_control.validate_business_config_snapshot(v_revision.config_snapshot);
  IF v_validation->>'outcome'<>'valid' THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='activation evidence cannot bind an invalid Config snapshot';
  END IF;
  v_unit_text:=v_revision.config_snapshot->>'price_currency_unit';
  IF v_unit_text IS NULL OR crm_control.business_config_text_hash(v_unit_text)<>NEW.money_unit_profile_hash THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Money Unit Profile hash does not match Config snapshot';
  END IF;
  IF NEW.evidence_status<>'VERIFIED' OR NEW.revoked_at IS NOT NULL THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='new evidence must enter VERIFIED without revocation';
  END IF;
  SELECT policy_id,retention_days INTO v_policy,v_days
  FROM crm_control.retention_policies
  WHERE business_id=NEW.business_id AND record_class='business_config_activation_evidence'
   AND policy_status='active';
  IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='active evidence retention policy missing'; END IF;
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

 IF pg_catalog.pg_has_role(session_user,'crm_retention_worker','MEMBER')
  AND OLD.retention_redacted_at IS NULL AND NEW.retention_redacted_at IS NOT NULL
  AND NEW.evidence_reference='[redacted]'
  AND (pg_catalog.to_jsonb(NEW)-ARRAY['evidence_reference','retention_redacted_at']::text[])
   =(pg_catalog.to_jsonb(OLD)-ARRAY['evidence_reference','retention_redacted_at']::text[]) THEN
  NEW.retention_redacted_at:=v_now;
  RETURN NEW;
 END IF;

 IF OLD.retention_terminal_at IS NULL AND NEW.retention_terminal_at IS NOT NULL
  AND NEW.retention_expires_at IS NOT NULL
  AND (pg_catalog.pg_has_role(session_user,'crm_config_activator','MEMBER')
    OR pg_catalog.pg_has_role(session_user,'crm_config_approver','MEMBER')
    OR pg_catalog.pg_has_role(session_user,'crm_platform_admin','MEMBER'))
  AND (pg_catalog.to_jsonb(NEW)-ARRAY['retention_terminal_at','retention_expires_at']::text[])
   =(pg_catalog.to_jsonb(OLD)-ARRAY['retention_terminal_at','retention_expires_at']::text[]) THEN
  SELECT retention_days INTO v_days FROM crm_control.retention_policies WHERE policy_id=OLD.retention_policy_id;
  IF v_days IS NULL OR NEW.retention_expires_at<>NEW.retention_terminal_at+pg_catalog.make_interval(days=>v_days) THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='evidence retention clock must match its assigned policy';
  END IF;
  RETURN NEW;
 END IF;

 IF NOT pg_catalog.pg_has_role(session_user,'crm_source_verifier','MEMBER') THEN
  RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='source verifier capability required to change evidence status';
 END IF;
 IF (pg_catalog.to_jsonb(NEW)-ARRAY['evidence_status','revoked_at','revoked_reason']::text[])
  IS DISTINCT FROM (pg_catalog.to_jsonb(OLD)-ARRAY['evidence_status','revoked_at','revoked_reason']::text[]) THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='evidence binding fields are immutable';
 END IF;
 IF OLD.evidence_status<>'VERIFIED'
  OR NEW.evidence_status NOT IN ('STALE','EXPIRED','REVOKED','MISMATCH','REVIEW_REQUIRED') THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='evidence may only move from VERIFIED to a restrictive state';
 END IF;
 IF NEW.evidence_status='REVOKED' THEN
  NEW.revoked_at:=v_now;
  IF pg_catalog.btrim(coalesce(NEW.revoked_reason,''))='' THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='evidence revocation requires a reason';
  END IF;
 ELSE
  NEW.revoked_at:=NULL;
  NEW.revoked_reason:=NULL;
 END IF;
 RETURN NEW;
END;
$function$;

CREATE FUNCTION crm_control.propagate_business_config_evidence_retention_clock()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
BEGIN
 IF NEW.revision_status IN ('SUPERSEDED','REJECTED','CANCELLED')
  AND OLD.revision_status IS DISTINCT FROM NEW.revision_status
  AND NEW.retention_terminal_at IS NOT NULL AND NEW.retention_expires_at IS NOT NULL THEN
  UPDATE crm_control.business_config_activation_evidence
  SET retention_terminal_at=NEW.retention_terminal_at,
      retention_expires_at=NEW.retention_expires_at
  WHERE business_id=NEW.business_id AND revision_id=NEW.revision_id
   AND retention_terminal_at IS NULL;
 END IF;
 RETURN NEW;
END;
$function$;
CREATE TRIGGER business_config_evidence_retention_clock
AFTER UPDATE OF revision_status ON crm_control.business_config_revisions
FOR EACH ROW EXECUTE FUNCTION crm_control.propagate_business_config_evidence_retention_clock();

CREATE OR REPLACE FUNCTION crm_control.validate_business_config_snapshot(p_snapshot jsonb)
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
    OR NOT (v_entry ?& ARRAY['config_schema_version','settings'])
    OR pg_catalog.jsonb_object_length(v_entry)<>2
    OR pg_catalog.jsonb_typeof(v_entry->'settings') IS DISTINCT FROM 'object' THEN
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
    IF v_key ~* '^(source|source_id|source_url|url|uri|credential|credential_ref|token|secret|password|workbook_id|spreadsheet_id|tab_id|drive_id|qdrant_collection|prompt|sql|script|code|indexer_config)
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
   OR pg_catalog.jsonb_typeof(v_unit->'unit_definition_id') IS DISTINCT FROM 'string'
   OR (v_unit->>'unit_definition_id') !~ '^[A-Z0-9][A-Z0-9_.-]{0,95}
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
   OR pg_catalog.jsonb_typeof(v_unit->'source_denomination') IS DISTINCT FROM 'string'
   OR (v_unit->>'source_denomination') !~ '^[A-Z0-9][A-Z0-9_.-]{0,95}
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
   OR pg_catalog.jsonb_typeof(v_unit->'base_unit') IS DISTINCT FROM 'string'
   OR (v_unit->>'base_unit') !~ '^[A-Z0-9][A-Z0-9_.-]{0,95}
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
   OR pg_catalog.length(v_unit->>'factor_to_base')>48
   OR (v_unit->>'factor_to_base')::numeric<=0
   OR pg_catalog.jsonb_typeof(v_unit->'amount_precision') IS DISTINCT FROM 'number'
   OR (v_unit->>'amount_precision') !~ '^(0|[1-9]|1[0-2])$'
   OR pg_catalog.jsonb_object_length(v_unit)<>8 THEN
   RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','money_unit_profile_schema_invalid');
  END IF;
 END IF;

 RETURN pg_catalog.jsonb_build_object('outcome','valid','schema_version','business-config/v1');
END;
$function$;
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
   OR pg_catalog.jsonb_typeof(v_unit->'source_denomination') IS DISTINCT FROM 'string'
   OR (v_unit->>'source_denomination') !~ '^[A-Z0-9][A-Z0-9_.-]{0,95}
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
   OR pg_catalog.jsonb_typeof(v_unit->'base_unit') IS DISTINCT FROM 'string'
   OR (v_unit->>'base_unit') !~ '^[A-Z0-9][A-Z0-9_.-]{0,95}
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
     OR pg_catalog.jsonb_typeof(v_settings->v_key) IN ('object','array')
     OR (pg_catalog.jsonb_typeof(v_settings->v_key)='string' AND (v_settings->>v_key) ~ '://|[?&]') THEN
     RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','domain_setting_not_allowed','domain',v_domain,'field',v_key);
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
   OR pg_catalog.jsonb_typeof(v_unit->'unit_definition_id') IS DISTINCT FROM 'string'
   OR (v_unit->>'unit_definition_id') !~ '^[A-Z0-9][A-Z0-9_.-]{0,95}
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
   OR pg_catalog.jsonb_typeof(v_unit->'source_denomination') IS DISTINCT FROM 'string'
   OR (v_unit->>'source_denomination') !~ '^[A-Z0-9][A-Z0-9_.-]{0,95}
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
   OR pg_catalog.jsonb_typeof(v_unit->'base_unit') IS DISTINCT FROM 'string'
   OR (v_unit->>'base_unit') !~ '^[A-Z0-9][A-Z0-9_.-]{0,95}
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
   OR pg_catalog.length(v_unit->>'factor_to_base')>48
   OR (v_unit->>'factor_to_base')::numeric<=0
   OR pg_catalog.jsonb_typeof(v_unit->'amount_precision') IS DISTINCT FROM 'number'
   OR (v_unit->>'amount_precision') !~ '^(0|[1-9]|1[0-2])$'
   OR pg_catalog.jsonb_object_length(v_unit)<>8 THEN
   RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','money_unit_profile_schema_invalid');
  END IF;
 END IF;

 RETURN pg_catalog.jsonb_build_object('outcome','valid','schema_version','business-config/v1');
END;
$function$;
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
   OR pg_catalog.jsonb_typeof(v_unit->'source_denomination') IS DISTINCT FROM 'string'
   OR (v_unit->>'source_denomination') !~ '^[A-Z0-9][A-Z0-9_.-]{0,95}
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
   OR pg_catalog.jsonb_typeof(v_unit->'base_unit') IS DISTINCT FROM 'string'
   OR (v_unit->>'base_unit') !~ '^[A-Z0-9][A-Z0-9_.-]{0,95}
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

CREATE FUNCTION crm_control.create_business_config_activation_evidence(
 p_business_id text,p_revision_id uuid,p_expected_snapshot_hash text,
 p_source_binding_id uuid,p_source_system_key text,p_source_schema_version text,
 p_source_field_key text,p_money_unit_profile_hash text,p_unit_definition_id text,
 p_evidence_reference text,p_valid_until timestamptz,p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_revision crm_control.business_config_revisions%ROWTYPE;
 v_evidence_id uuid; v_fp text; v_existing jsonb; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_source_verifier');
 IF p_revision_id IS NULL OR p_source_binding_id IS NULL
  OR pg_catalog.btrim(coalesce(p_business_id,''))=''
  OR pg_catalog.btrim(coalesce(p_expected_snapshot_hash,'')) !~ '^[0-9a-f]{64}$'
  OR pg_catalog.btrim(coalesce(p_money_unit_profile_hash,'')) !~ '^[0-9a-f]{64}$'
  OR pg_catalog.btrim(coalesce(p_source_system_key,''))='' OR pg_catalog.length(p_source_system_key)>64
  OR pg_catalog.btrim(coalesce(p_source_schema_version,''))='' OR pg_catalog.length(p_source_schema_version)>64
  OR pg_catalog.btrim(coalesce(p_source_field_key,''))='' OR pg_catalog.length(p_source_field_key)>128
  OR pg_catalog.btrim(coalesce(p_unit_definition_id,''))='' OR pg_catalog.length(p_unit_definition_id)>96
  OR pg_catalog.btrim(coalesce(p_evidence_reference,''))='' OR pg_catalog.length(p_evidence_reference)>500
  OR (p_valid_until IS NOT NULL AND p_valid_until<=v_now)
  OR pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR pg_catalog.btrim(coalesce(p_reason,''))='' OR pg_catalog.length(p_reason)>500 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='Config evidence inputs are invalid or outside bounds';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','activation_evidence','business_id',p_business_id,'revision_id',p_revision_id,
  'snapshot_hash',p_expected_snapshot_hash,'source_binding_id',p_source_binding_id,
  'source_system_key',p_source_system_key,'source_schema_version',p_source_schema_version,
  'source_field_key',p_source_field_key,'money_unit_profile_hash',p_money_unit_profile_hash,
  'unit_definition_id',p_unit_definition_id,'evidence_reference',p_evidence_reference,
  'valid_until',p_valid_until,'reason',p_reason
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR SHARE;
 IF NOT FOUND OR v_revision.revision_status NOT IN ('VALIDATED','APPROVED')
  OR v_revision.retention_redacted_at IS NOT NULL THEN
  RETURN pg_catalog.jsonb_build_object('outcome','revision_not_eligible_for_source_evidence');
 END IF;
 IF v_revision.snapshot_hash<>p_expected_snapshot_hash THEN
  RETURN pg_catalog.jsonb_build_object('outcome','snapshot_hash_conflict');
 END IF;
 IF v_revision.config_snapshot->>'price_currency_unit' IS NULL
  OR crm_control.business_config_text_hash(v_revision.config_snapshot->>'price_currency_unit')<>p_money_unit_profile_hash THEN
  RETURN pg_catalog.jsonb_build_object('outcome','money_unit_profile_mismatch');
 END IF;
 INSERT INTO crm_control.business_config_activation_evidence(
  business_id,revision_id,config_version,snapshot_hash,source_binding_id,source_system_key,
  source_schema_version,source_field_key,money_unit_profile_hash,unit_definition_id,
  evidence_reference,evidence_status,valid_until
 ) VALUES(
  p_business_id,p_revision_id,v_revision.config_version,v_revision.snapshot_hash,p_source_binding_id,
  p_source_system_key,p_source_schema_version,p_source_field_key,p_money_unit_profile_hash,
  p_unit_definition_id,p_evidence_reference,'VERIFIED',p_valid_until
 ) RETURNING evidence_id INTO v_evidence_id;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_ACTIVATION_EVIDENCE_RECORDED',
  p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','evidence_recorded','evidence_id',v_evidence_id,
   'snapshot_hash',v_revision.snapshot_hash,'money_unit_profile_hash',p_money_unit_profile_hash,
   'source_binding_id',p_source_binding_id,'valid_until',p_valid_until)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','evidence_recorded','evidence_id',v_evidence_id,
  'revision_id',p_revision_id,'snapshot_hash',v_revision.snapshot_hash,
  'money_unit_profile_hash',p_money_unit_profile_hash);
END;
$function$;

CREATE TABLE crm_control.response_batch_config_pin_authorizations (
 transaction_id bigint NOT NULL,
 backend_pid integer NOT NULL,
 authenticated_principal text NOT NULL,
 response_batch_id uuid NOT NULL,
 revision_id uuid NOT NULL,
 authorized_at timestamptz NOT NULL DEFAULT pg_catalog.clock_timestamp(),
 PRIMARY KEY(transaction_id,backend_pid,response_batch_id)
);

CREATE FUNCTION crm_control.guard_response_batch_config_pin()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
BEGIN
 IF TG_OP='INSERT' AND NEW.config_revision_id IS NOT NULL THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config pin must be assigned through the trusted pin API';
 END IF;
 IF TG_OP='UPDATE' AND NEW.config_revision_id IS DISTINCT FROM OLD.config_revision_id THEN
  IF OLD.config_revision_id IS NOT NULL OR NEW.config_revision_id IS NULL
   OR NOT EXISTS(
    SELECT 1 FROM crm_control.response_batch_config_pin_authorizations a
    WHERE a.transaction_id=pg_catalog.txid_current()
     AND a.backend_pid=pg_catalog.pg_backend_pid()
     AND a.authenticated_principal=session_user::text
     AND a.response_batch_id=NEW.response_batch_id
     AND a.revision_id=NEW.config_revision_id
   ) THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config pin requires a one-use transaction-bound authorization';
  END IF;
 END IF;
 RETURN NEW;
END;
$function$;
CREATE TRIGGER response_batches_config_pin_guard
BEFORE INSERT OR UPDATE OF config_revision_id ON crm_runtime.response_batches
FOR EACH ROW EXECUTE FUNCTION crm_control.guard_response_batch_config_pin();

CREATE OR REPLACE FUNCTION crm_control.pin_current_config_to_response_batch(
 p_response_batch_id uuid,p_worker_id text,p_lease_generation bigint
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control,crm_runtime
AS $function$
DECLARE v_batch crm_runtime.response_batches%ROWTYPE; v_stream crm_control.business_config_stream%ROWTYPE;
 v_revision crm_control.business_config_revisions%ROWTYPE; v_evidence crm_control.business_config_activation_evidence%ROWTYPE;
 v_updated integer; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_runtime');
 IF p_response_batch_id IS NULL OR pg_catalog.btrim(coalesce(p_worker_id,''))='' OR p_lease_generation IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='response batch lease context is required';
 END IF;
 SELECT * INTO v_batch FROM crm_runtime.response_batches WHERE response_batch_id=p_response_batch_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','batch_not_found'); END IF;
 IF v_batch.batch_status NOT IN ('claimed','processing') OR v_batch.worker_id<>p_worker_id
  OR v_batch.lease_generation<>p_lease_generation THEN
  RETURN pg_catalog.jsonb_build_object('outcome','batch_lease_mismatch');
 END IF;
 IF v_batch.config_revision_id IS NOT NULL THEN
  RETURN pg_catalog.jsonb_build_object('outcome','already_pinned','revision_id',v_batch.config_revision_id);
 END IF;
 SELECT * INTO v_stream FROM crm_control.business_config_stream WHERE business_id=v_batch.business_id FOR SHARE;
 IF NOT FOUND OR v_stream.current_revision_id IS NULL THEN
  RETURN pg_catalog.jsonb_build_object('outcome','config_not_configured');
 END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=v_batch.business_id AND revision_id=v_stream.current_revision_id;
 IF NOT FOUND OR v_revision.revision_status<>'ACTIVE' OR v_revision.retention_redacted_at IS NOT NULL
  OR v_revision.effective_at>v_now OR (v_revision.expires_at IS NOT NULL AND v_revision.expires_at<=v_now) THEN
  RETURN pg_catalog.jsonb_build_object('outcome','current_config_not_usable');
 END IF;
 SELECT * INTO v_evidence FROM crm_control.business_config_activation_evidence
 WHERE evidence_id=v_revision.activation_evidence_id AND business_id=v_batch.business_id
  AND evidence_status='VERIFIED' AND revoked_at IS NULL AND retention_redacted_at IS NULL
  AND (valid_until IS NULL OR valid_until>v_now)
  AND config_version=v_revision.config_version AND snapshot_hash=v_revision.snapshot_hash
  AND money_unit_profile_hash=crm_control.business_config_text_hash(v_revision.config_snapshot->>'price_currency_unit')
 FOR SHARE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','activation_evidence_not_usable'); END IF;
 INSERT INTO crm_control.response_batch_config_pin_authorizations(
  transaction_id,backend_pid,authenticated_principal,response_batch_id,revision_id
 ) VALUES(pg_catalog.txid_current(),pg_catalog.pg_backend_pid(),session_user::text,p_response_batch_id,v_revision.revision_id);
 UPDATE crm_runtime.response_batches SET config_revision_id=v_revision.revision_id
 WHERE response_batch_id=p_response_batch_id AND config_revision_id IS NULL;
 GET DIAGNOSTICS v_updated=ROW_COUNT;
 DELETE FROM crm_control.response_batch_config_pin_authorizations
 WHERE transaction_id=pg_catalog.txid_current() AND backend_pid=pg_catalog.pg_backend_pid()
  AND authenticated_principal=session_user::text AND response_batch_id=p_response_batch_id;
 IF v_updated<>1 THEN RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='Config pin lost its compare-and-set race'; END IF;
 RETURN pg_catalog.jsonb_build_object('outcome','pinned','revision_id',v_revision.revision_id,
  'config_version',v_revision.config_version,'snapshot_hash',v_revision.snapshot_hash);
END;
$function$;

CREATE OR REPLACE FUNCTION crm_control.read_pinned_config_for_response_batch(
 p_response_batch_id uuid,p_worker_id text,p_lease_generation bigint
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control,crm_runtime
AS $function$
DECLARE v_batch crm_runtime.response_batches%ROWTYPE; v_revision crm_control.business_config_revisions%ROWTYPE;
 v_evidence crm_control.business_config_activation_evidence%ROWTYPE; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_runtime');
 SELECT * INTO v_batch FROM crm_runtime.response_batches WHERE response_batch_id=p_response_batch_id;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','batch_not_found'); END IF;
 IF v_batch.batch_status NOT IN ('claimed','processing') OR v_batch.worker_id<>p_worker_id
  OR v_batch.lease_generation<>p_lease_generation THEN RETURN pg_catalog.jsonb_build_object('outcome','batch_lease_mismatch'); END IF;
 IF v_batch.config_revision_id IS NULL THEN RETURN pg_catalog.jsonb_build_object('outcome','config_not_pinned'); END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=v_batch.business_id AND revision_id=v_batch.config_revision_id;
 IF NOT FOUND OR v_revision.retention_redacted_at IS NOT NULL
  OR v_revision.revision_status NOT IN ('ACTIVE','SUPERSEDED') THEN
  RETURN pg_catalog.jsonb_build_object('outcome','pinned_config_not_available');
 END IF;
 SELECT * INTO v_evidence FROM crm_control.business_config_activation_evidence
 WHERE evidence_id=v_revision.activation_evidence_id AND business_id=v_batch.business_id
  AND evidence_status='VERIFIED' AND revoked_at IS NULL AND retention_redacted_at IS NULL
  AND (valid_until IS NULL OR valid_until>v_now)
  AND config_version=v_revision.config_version AND snapshot_hash=v_revision.snapshot_hash
  AND money_unit_profile_hash=crm_control.business_config_text_hash(v_revision.config_snapshot->>'price_currency_unit');
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','pinned_config_evidence_not_usable'); END IF;
 RETURN pg_catalog.jsonb_build_object('outcome','pinned','revision_id',v_revision.revision_id,
  'config_version',v_revision.config_version,'schema_version',v_revision.schema_version,
  'snapshot_hash',v_revision.snapshot_hash,'config_snapshot',v_revision.config_snapshot);
END;
$function$;

CREATE OR REPLACE FUNCTION crm_control.purge_business_retention(
 p_business_id text,p_record_class text,p_limit integer DEFAULT 100
)
RETURNS integer LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control,crm_runtime,crm_identity
AS $function$
DECLARE v_table text; v_set text; v_extra text:=''; v_count integer; v_actor text:=session_user::text;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_retention_worker');
 IF p_limit IS NULL OR p_limit<1 OR p_limit>500 THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='purge batch size must be 1..500'; END IF;
 IF EXISTS(SELECT 1 FROM crm_control.retention_holds WHERE business_id=p_business_id AND record_class=p_record_class AND released_at IS NULL) THEN RETURN 0; END IF;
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
   v_table:='crm_control.business_config_revisions'; v_set:='config_snapshot=''{}''::jsonb';
   v_extra:=' AND t.revision_status IN (''SUPERSEDED'',''REJECTED'',''CANCELLED'')'
    ||' AND NOT EXISTS (SELECT 1 FROM crm_control.business_config_stream s WHERE s.business_id=t.business_id AND s.current_revision_id=t.revision_id)'
    ||' AND NOT EXISTS (SELECT 1 FROM crm_control.business_config_revisions d WHERE d.business_id=t.business_id AND d.rollback_source_revision_id=t.revision_id AND d.revision_status IN (''DRAFT'',''VALIDATED'',''APPROVED''))'
    ||' AND NOT EXISTS (SELECT 1 FROM crm_runtime.response_batches b WHERE b.config_revision_id=t.revision_id AND b.batch_status IN (''pending'',''claimed'',''processing'',''retry''))';
  WHEN 'business_config_revision_audit' THEN v_table:='crm_control.business_config_revision_audit'; v_set:='event_metadata=''{}''::jsonb';
  WHEN 'business_config_activation_evidence' THEN
   v_table:='crm_control.business_config_activation_evidence'; v_set:='evidence_reference=''[redacted]''';
   v_extra:=' AND t.retention_terminal_at IS NOT NULL'
    ||' AND NOT EXISTS (SELECT 1 FROM crm_control.business_config_stream s WHERE s.business_id=t.business_id AND s.current_revision_id=t.revision_id)'
    ||' AND NOT EXISTS (SELECT 1 FROM crm_runtime.response_batches b WHERE b.config_revision_id=t.revision_id AND b.batch_status IN (''pending'',''claimed'',''processing'',''retry''))';
  ELSE RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='record class is not enabled for Business purge';
 END CASE;
 EXECUTE pg_catalog.format(
  'WITH picked AS (SELECT t.ctid FROM %s t WHERE t.business_id=$1 AND t.retention_record_class=$2 AND t.retention_expires_at<=pg_catalog.clock_timestamp() AND t.retention_redacted_at IS NULL %s ORDER BY t.retention_expires_at LIMIT $3 FOR UPDATE OF t SKIP LOCKED) UPDATE %s t SET %s,retention_redacted_at=pg_catalog.clock_timestamp() FROM picked WHERE t.ctid=picked.ctid',
  v_table,v_extra,v_table,v_set
 ) USING p_business_id,p_record_class,p_limit;
 GET DIAGNOSTICS v_count=ROW_COUNT;
 INSERT INTO crm_control.retention_purge_operations(business_id,purged_record_class,records_redacted,actor_principal,operation_metadata)
 VALUES(p_business_id,p_record_class,v_count,v_actor,pg_catalog.jsonb_build_object('batch_limit',p_limit,'migration','007_phase1_business_config_guarded_evidence_and_pinning'));
 RETURN v_count;
END;
$function$;

REVOKE ALL ON TABLE crm_control.response_batch_config_pin_authorizations FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_source_verifier,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.propagate_business_config_evidence_retention_clock() FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_source_verifier,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.guard_response_batch_config_pin() FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_source_verifier,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.create_business_config_activation_evidence(text,uuid,text,uuid,text,text,text,text,text,text,timestamptz,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
GRANT USAGE ON SCHEMA crm_control TO crm_source_verifier;
GRANT EXECUTE ON FUNCTION crm_control.create_business_config_activation_evidence(text,uuid,text,uuid,text,text,text,text,text,text,timestamptz,text,text) TO crm_source_verifier;

INSERT INTO crm_control.schema_migrations(migration_id,description,checksum_sha256)
VALUES(
 '007_phase1_business_config_guarded_evidence_and_pinning',
 'Govern Config activation evidence retention and enforce trusted response-batch Config pins',
 '67cb969c6932e3bc57d699ef197cb07915fc7c790559e037705e76f0f1f34f55'
);
COMMIT;
),
 ADD COLUMN retention_policy_id uuid,
 ADD COLUMN retention_record_class text NOT NULL DEFAULT 'business_config_activation_evidence'
  CHECK(retention_record_class='business_config_activation_evidence'),
 ADD COLUMN retention_terminal_at timestamptz,
 ADD COLUMN retention_expires_at timestamptz,
 ADD COLUMN retention_redacted_at timestamptz;

UPDATE crm_control.business_config_activation_evidence e
SET evidence_reference_sha256=crm_control.business_config_text_hash(e.evidence_reference),
    retention_policy_id=p.policy_id
FROM crm_control.retention_policies p
WHERE p.business_id=e.business_id AND p.record_class='business_config_activation_evidence'
 AND p.policy_status='active';

ALTER TABLE crm_control.business_config_activation_evidence
 ALTER COLUMN evidence_reference_sha256 SET NOT NULL,
 ALTER COLUMN retention_policy_id SET NOT NULL,
 ADD CONSTRAINT business_config_activation_evidence_retention_fk
  FOREIGN KEY(retention_policy_id,business_id,retention_record_class)
  REFERENCES crm_control.retention_policies(policy_id,business_id,record_class)
  ON UPDATE RESTRICT ON DELETE RESTRICT,
 ADD CONSTRAINT business_config_activation_evidence_retention_clock_ck
  CHECK((retention_terminal_at IS NULL)=(retention_expires_at IS NULL));

CREATE OR REPLACE FUNCTION crm_control.protect_business_config_activation_evidence()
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
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config activation evidence is retained/revoked, never deleted';
 END IF;
 IF TG_OP='INSERT' THEN
  PERFORM crm_control.assert_platform_capability('crm_source_verifier');
  SELECT * INTO v_revision FROM crm_control.business_config_revisions
  WHERE business_id=NEW.business_id AND revision_id=NEW.revision_id FOR SHARE;
  IF NOT FOUND OR v_revision.revision_status NOT IN ('VALIDATED','APPROVED')
   OR v_revision.retention_redacted_at IS NOT NULL
   OR v_revision.config_version<>NEW.config_version
   OR v_revision.snapshot_hash<>NEW.snapshot_hash THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='activation evidence must bind the exact validated Config revision/hash';
  END IF;
  v_validation:=crm_control.validate_business_config_snapshot(v_revision.config_snapshot);
  IF v_validation->>'outcome'<>'valid' THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='activation evidence cannot bind an invalid Config snapshot';
  END IF;
  v_unit_text:=v_revision.config_snapshot->>'price_currency_unit';
  IF v_unit_text IS NULL OR crm_control.business_config_text_hash(v_unit_text)<>NEW.money_unit_profile_hash THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Money Unit Profile hash does not match Config snapshot';
  END IF;
  IF NEW.evidence_status<>'VERIFIED' OR NEW.revoked_at IS NOT NULL THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='new evidence must enter VERIFIED without revocation';
  END IF;
  SELECT policy_id,retention_days INTO v_policy,v_days
  FROM crm_control.retention_policies
  WHERE business_id=NEW.business_id AND record_class='business_config_activation_evidence'
   AND policy_status='active';
  IF NOT FOUND THEN RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='active evidence retention policy missing'; END IF;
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

 IF pg_catalog.pg_has_role(session_user,'crm_retention_worker','MEMBER')
  AND OLD.retention_redacted_at IS NULL AND NEW.retention_redacted_at IS NOT NULL
  AND NEW.evidence_reference='[redacted]'
  AND (pg_catalog.to_jsonb(NEW)-ARRAY['evidence_reference','retention_redacted_at']::text[])
   =(pg_catalog.to_jsonb(OLD)-ARRAY['evidence_reference','retention_redacted_at']::text[]) THEN
  NEW.retention_redacted_at:=v_now;
  RETURN NEW;
 END IF;

 IF OLD.retention_terminal_at IS NULL AND NEW.retention_terminal_at IS NOT NULL
  AND NEW.retention_expires_at IS NOT NULL
  AND (pg_catalog.pg_has_role(session_user,'crm_config_activator','MEMBER')
    OR pg_catalog.pg_has_role(session_user,'crm_config_approver','MEMBER')
    OR pg_catalog.pg_has_role(session_user,'crm_platform_admin','MEMBER'))
  AND (pg_catalog.to_jsonb(NEW)-ARRAY['retention_terminal_at','retention_expires_at']::text[])
   =(pg_catalog.to_jsonb(OLD)-ARRAY['retention_terminal_at','retention_expires_at']::text[]) THEN
  SELECT retention_days INTO v_days FROM crm_control.retention_policies WHERE policy_id=OLD.retention_policy_id;
  IF v_days IS NULL OR NEW.retention_expires_at<>NEW.retention_terminal_at+pg_catalog.make_interval(days=>v_days) THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='evidence retention clock must match its assigned policy';
  END IF;
  RETURN NEW;
 END IF;

 IF NOT pg_catalog.pg_has_role(session_user,'crm_source_verifier','MEMBER') THEN
  RAISE EXCEPTION USING ERRCODE='42501',MESSAGE='source verifier capability required to change evidence status';
 END IF;
 IF (pg_catalog.to_jsonb(NEW)-ARRAY['evidence_status','revoked_at','revoked_reason']::text[])
  IS DISTINCT FROM (pg_catalog.to_jsonb(OLD)-ARRAY['evidence_status','revoked_at','revoked_reason']::text[]) THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='evidence binding fields are immutable';
 END IF;
 IF OLD.evidence_status<>'VERIFIED'
  OR NEW.evidence_status NOT IN ('STALE','EXPIRED','REVOKED','MISMATCH','REVIEW_REQUIRED') THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='evidence may only move from VERIFIED to a restrictive state';
 END IF;
 IF NEW.evidence_status='REVOKED' THEN
  NEW.revoked_at:=v_now;
  IF pg_catalog.btrim(coalesce(NEW.revoked_reason,''))='' THEN
   RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='evidence revocation requires a reason';
  END IF;
 ELSE
  NEW.revoked_at:=NULL;
  NEW.revoked_reason:=NULL;
 END IF;
 RETURN NEW;
END;
$function$;

CREATE FUNCTION crm_control.propagate_business_config_evidence_retention_clock()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
BEGIN
 IF NEW.revision_status IN ('SUPERSEDED','REJECTED','CANCELLED')
  AND OLD.revision_status IS DISTINCT FROM NEW.revision_status
  AND NEW.retention_terminal_at IS NOT NULL AND NEW.retention_expires_at IS NOT NULL THEN
  UPDATE crm_control.business_config_activation_evidence
  SET retention_terminal_at=NEW.retention_terminal_at,
      retention_expires_at=NEW.retention_expires_at
  WHERE business_id=NEW.business_id AND revision_id=NEW.revision_id
   AND retention_terminal_at IS NULL;
 END IF;
 RETURN NEW;
END;
$function$;
CREATE TRIGGER business_config_evidence_retention_clock
AFTER UPDATE OF revision_status ON crm_control.business_config_revisions
FOR EACH ROW EXECUTE FUNCTION crm_control.propagate_business_config_evidence_retention_clock();

CREATE OR REPLACE FUNCTION crm_control.validate_business_config_snapshot(p_snapshot jsonb)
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
    OR NOT (v_entry ?& ARRAY['config_schema_version','settings'])
    OR pg_catalog.jsonb_object_length(v_entry)<>2
    OR pg_catalog.jsonb_typeof(v_entry->'settings') IS DISTINCT FROM 'object' THEN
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
    IF v_key ~* '^(source|source_id|source_url|url|uri|credential|credential_ref|token|secret|password|workbook_id|spreadsheet_id|tab_id|drive_id|qdrant_collection|prompt|sql|script|code|indexer_config)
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
   OR pg_catalog.jsonb_typeof(v_unit->'unit_definition_id') IS DISTINCT FROM 'string'
   OR (v_unit->>'unit_definition_id') !~ '^[A-Z0-9][A-Z0-9_.-]{0,95}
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
   OR pg_catalog.jsonb_typeof(v_unit->'source_denomination') IS DISTINCT FROM 'string'
   OR (v_unit->>'source_denomination') !~ '^[A-Z0-9][A-Z0-9_.-]{0,95}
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
   OR pg_catalog.jsonb_typeof(v_unit->'base_unit') IS DISTINCT FROM 'string'
   OR (v_unit->>'base_unit') !~ '^[A-Z0-9][A-Z0-9_.-]{0,95}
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
   OR pg_catalog.length(v_unit->>'factor_to_base')>48
   OR (v_unit->>'factor_to_base')::numeric<=0
   OR pg_catalog.jsonb_typeof(v_unit->'amount_precision') IS DISTINCT FROM 'number'
   OR (v_unit->>'amount_precision') !~ '^(0|[1-9]|1[0-2])$'
   OR pg_catalog.jsonb_object_length(v_unit)<>8 THEN
   RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','money_unit_profile_schema_invalid');
  END IF;
 END IF;

 RETURN pg_catalog.jsonb_build_object('outcome','valid','schema_version','business-config/v1');
END;
$function$;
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
   OR pg_catalog.jsonb_typeof(v_unit->'source_denomination') IS DISTINCT FROM 'string'
   OR (v_unit->>'source_denomination') !~ '^[A-Z0-9][A-Z0-9_.-]{0,95}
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
   OR pg_catalog.jsonb_typeof(v_unit->'base_unit') IS DISTINCT FROM 'string'
   OR (v_unit->>'base_unit') !~ '^[A-Z0-9][A-Z0-9_.-]{0,95}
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
     OR pg_catalog.jsonb_typeof(v_settings->v_key) IN ('object','array')
     OR (pg_catalog.jsonb_typeof(v_settings->v_key)='string' AND (v_settings->>v_key) ~ '://|[?&]') THEN
     RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','domain_setting_not_allowed','domain',v_domain,'field',v_key);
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
   OR pg_catalog.jsonb_typeof(v_unit->'unit_definition_id') IS DISTINCT FROM 'string'
   OR (v_unit->>'unit_definition_id') !~ '^[A-Z0-9][A-Z0-9_.-]{0,95}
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
   OR pg_catalog.jsonb_typeof(v_unit->'source_denomination') IS DISTINCT FROM 'string'
   OR (v_unit->>'source_denomination') !~ '^[A-Z0-9][A-Z0-9_.-]{0,95}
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
   OR pg_catalog.jsonb_typeof(v_unit->'base_unit') IS DISTINCT FROM 'string'
   OR (v_unit->>'base_unit') !~ '^[A-Z0-9][A-Z0-9_.-]{0,95}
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
   OR pg_catalog.length(v_unit->>'factor_to_base')>48
   OR (v_unit->>'factor_to_base')::numeric<=0
   OR pg_catalog.jsonb_typeof(v_unit->'amount_precision') IS DISTINCT FROM 'number'
   OR (v_unit->>'amount_precision') !~ '^(0|[1-9]|1[0-2])$'
   OR pg_catalog.jsonb_object_length(v_unit)<>8 THEN
   RETURN pg_catalog.jsonb_build_object('outcome','invalid','error_code','money_unit_profile_schema_invalid');
  END IF;
 END IF;

 RETURN pg_catalog.jsonb_build_object('outcome','valid','schema_version','business-config/v1');
END;
$function$;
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
   OR pg_catalog.jsonb_typeof(v_unit->'source_denomination') IS DISTINCT FROM 'string'
   OR (v_unit->>'source_denomination') !~ '^[A-Z0-9][A-Z0-9_.-]{0,95}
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
   OR pg_catalog.jsonb_typeof(v_unit->'base_unit') IS DISTINCT FROM 'string'
   OR (v_unit->>'base_unit') !~ '^[A-Z0-9][A-Z0-9_.-]{0,95}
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

CREATE FUNCTION crm_control.create_business_config_activation_evidence(
 p_business_id text,p_revision_id uuid,p_expected_snapshot_hash text,
 p_source_binding_id uuid,p_source_system_key text,p_source_schema_version text,
 p_source_field_key text,p_money_unit_profile_hash text,p_unit_definition_id text,
 p_evidence_reference text,p_valid_until timestamptz,p_idempotency_key text,p_reason text
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE v_revision crm_control.business_config_revisions%ROWTYPE;
 v_evidence_id uuid; v_fp text; v_existing jsonb; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_source_verifier');
 IF p_revision_id IS NULL OR p_source_binding_id IS NULL
  OR pg_catalog.btrim(coalesce(p_business_id,''))=''
  OR pg_catalog.btrim(coalesce(p_expected_snapshot_hash,'')) !~ '^[0-9a-f]{64}$'
  OR pg_catalog.btrim(coalesce(p_money_unit_profile_hash,'')) !~ '^[0-9a-f]{64}$'
  OR pg_catalog.btrim(coalesce(p_source_system_key,''))='' OR pg_catalog.length(p_source_system_key)>64
  OR pg_catalog.btrim(coalesce(p_source_schema_version,''))='' OR pg_catalog.length(p_source_schema_version)>64
  OR pg_catalog.btrim(coalesce(p_source_field_key,''))='' OR pg_catalog.length(p_source_field_key)>128
  OR pg_catalog.btrim(coalesce(p_unit_definition_id,''))='' OR pg_catalog.length(p_unit_definition_id)>96
  OR pg_catalog.btrim(coalesce(p_evidence_reference,''))='' OR pg_catalog.length(p_evidence_reference)>500
  OR (p_valid_until IS NOT NULL AND p_valid_until<=v_now)
  OR pg_catalog.btrim(coalesce(p_idempotency_key,''))='' OR pg_catalog.length(p_idempotency_key)>200
  OR pg_catalog.btrim(coalesce(p_reason,''))='' OR pg_catalog.length(p_reason)>500 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='Config evidence inputs are invalid or outside bounds';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','activation_evidence','business_id',p_business_id,'revision_id',p_revision_id,
  'snapshot_hash',p_expected_snapshot_hash,'source_binding_id',p_source_binding_id,
  'source_system_key',p_source_system_key,'source_schema_version',p_source_schema_version,
  'source_field_key',p_source_field_key,'money_unit_profile_hash',p_money_unit_profile_hash,
  'unit_definition_id',p_unit_definition_id,'evidence_reference',p_evidence_reference,
  'valid_until',p_valid_until,'reason',p_reason
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=p_business_id AND revision_id=p_revision_id FOR SHARE;
 IF NOT FOUND OR v_revision.revision_status NOT IN ('VALIDATED','APPROVED')
  OR v_revision.retention_redacted_at IS NOT NULL THEN
  RETURN pg_catalog.jsonb_build_object('outcome','revision_not_eligible_for_source_evidence');
 END IF;
 IF v_revision.snapshot_hash<>p_expected_snapshot_hash THEN
  RETURN pg_catalog.jsonb_build_object('outcome','snapshot_hash_conflict');
 END IF;
 IF v_revision.config_snapshot->>'price_currency_unit' IS NULL
  OR crm_control.business_config_text_hash(v_revision.config_snapshot->>'price_currency_unit')<>p_money_unit_profile_hash THEN
  RETURN pg_catalog.jsonb_build_object('outcome','money_unit_profile_mismatch');
 END IF;
 INSERT INTO crm_control.business_config_activation_evidence(
  business_id,revision_id,config_version,snapshot_hash,source_binding_id,source_system_key,
  source_schema_version,source_field_key,money_unit_profile_hash,unit_definition_id,
  evidence_reference,evidence_status,valid_until
 ) VALUES(
  p_business_id,p_revision_id,v_revision.config_version,v_revision.snapshot_hash,p_source_binding_id,
  p_source_system_key,p_source_schema_version,p_source_field_key,p_money_unit_profile_hash,
  p_unit_definition_id,p_evidence_reference,'VERIFIED',p_valid_until
 ) RETURNING evidence_id INTO v_evidence_id;
 PERFORM crm_control.record_business_config_audit(
  p_business_id,p_revision_id,'CONFIG_ACTIVATION_EVIDENCE_RECORDED',
  p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','evidence_recorded','evidence_id',v_evidence_id,
   'snapshot_hash',v_revision.snapshot_hash,'money_unit_profile_hash',p_money_unit_profile_hash,
   'source_binding_id',p_source_binding_id,'valid_until',p_valid_until)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','evidence_recorded','evidence_id',v_evidence_id,
  'revision_id',p_revision_id,'snapshot_hash',v_revision.snapshot_hash,
  'money_unit_profile_hash',p_money_unit_profile_hash);
END;
$function$;

CREATE TABLE crm_control.response_batch_config_pin_authorizations (
 transaction_id bigint NOT NULL,
 backend_pid integer NOT NULL,
 authenticated_principal text NOT NULL,
 response_batch_id uuid NOT NULL,
 revision_id uuid NOT NULL,
 authorized_at timestamptz NOT NULL DEFAULT pg_catalog.clock_timestamp(),
 PRIMARY KEY(transaction_id,backend_pid,response_batch_id)
);

CREATE FUNCTION crm_control.guard_response_batch_config_pin()
RETURNS trigger LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
BEGIN
 IF TG_OP='INSERT' AND NEW.config_revision_id IS NOT NULL THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config pin must be assigned through the trusted pin API';
 END IF;
 IF TG_OP='UPDATE' AND NEW.config_revision_id IS DISTINCT FROM OLD.config_revision_id THEN
  IF OLD.config_revision_id IS NOT NULL OR NEW.config_revision_id IS NULL
   OR NOT EXISTS(
    SELECT 1 FROM crm_control.response_batch_config_pin_authorizations a
    WHERE a.transaction_id=pg_catalog.txid_current()
     AND a.backend_pid=pg_catalog.pg_backend_pid()
     AND a.authenticated_principal=session_user::text
     AND a.response_batch_id=NEW.response_batch_id
     AND a.revision_id=NEW.config_revision_id
   ) THEN
   RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='Config pin requires a one-use transaction-bound authorization';
  END IF;
 END IF;
 RETURN NEW;
END;
$function$;
CREATE TRIGGER response_batches_config_pin_guard
BEFORE INSERT OR UPDATE OF config_revision_id ON crm_runtime.response_batches
FOR EACH ROW EXECUTE FUNCTION crm_control.guard_response_batch_config_pin();

CREATE OR REPLACE FUNCTION crm_control.pin_current_config_to_response_batch(
 p_response_batch_id uuid,p_worker_id text,p_lease_generation bigint
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control,crm_runtime
AS $function$
DECLARE v_batch crm_runtime.response_batches%ROWTYPE; v_stream crm_control.business_config_stream%ROWTYPE;
 v_revision crm_control.business_config_revisions%ROWTYPE; v_evidence crm_control.business_config_activation_evidence%ROWTYPE;
 v_updated integer; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_runtime');
 IF p_response_batch_id IS NULL OR pg_catalog.btrim(coalesce(p_worker_id,''))='' OR p_lease_generation IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='response batch lease context is required';
 END IF;
 SELECT * INTO v_batch FROM crm_runtime.response_batches WHERE response_batch_id=p_response_batch_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','batch_not_found'); END IF;
 IF v_batch.batch_status NOT IN ('claimed','processing') OR v_batch.worker_id<>p_worker_id
  OR v_batch.lease_generation<>p_lease_generation THEN
  RETURN pg_catalog.jsonb_build_object('outcome','batch_lease_mismatch');
 END IF;
 IF v_batch.config_revision_id IS NOT NULL THEN
  RETURN pg_catalog.jsonb_build_object('outcome','already_pinned','revision_id',v_batch.config_revision_id);
 END IF;
 SELECT * INTO v_stream FROM crm_control.business_config_stream WHERE business_id=v_batch.business_id FOR SHARE;
 IF NOT FOUND OR v_stream.current_revision_id IS NULL THEN
  RETURN pg_catalog.jsonb_build_object('outcome','config_not_configured');
 END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=v_batch.business_id AND revision_id=v_stream.current_revision_id;
 IF NOT FOUND OR v_revision.revision_status<>'ACTIVE' OR v_revision.retention_redacted_at IS NOT NULL
  OR v_revision.effective_at>v_now OR (v_revision.expires_at IS NOT NULL AND v_revision.expires_at<=v_now) THEN
  RETURN pg_catalog.jsonb_build_object('outcome','current_config_not_usable');
 END IF;
 SELECT * INTO v_evidence FROM crm_control.business_config_activation_evidence
 WHERE evidence_id=v_revision.activation_evidence_id AND business_id=v_batch.business_id
  AND evidence_status='VERIFIED' AND revoked_at IS NULL AND retention_redacted_at IS NULL
  AND (valid_until IS NULL OR valid_until>v_now)
  AND config_version=v_revision.config_version AND snapshot_hash=v_revision.snapshot_hash
  AND money_unit_profile_hash=crm_control.business_config_text_hash(v_revision.config_snapshot->>'price_currency_unit')
 FOR SHARE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','activation_evidence_not_usable'); END IF;
 INSERT INTO crm_control.response_batch_config_pin_authorizations(
  transaction_id,backend_pid,authenticated_principal,response_batch_id,revision_id
 ) VALUES(pg_catalog.txid_current(),pg_catalog.pg_backend_pid(),session_user::text,p_response_batch_id,v_revision.revision_id);
 UPDATE crm_runtime.response_batches SET config_revision_id=v_revision.revision_id
 WHERE response_batch_id=p_response_batch_id AND config_revision_id IS NULL;
 GET DIAGNOSTICS v_updated=ROW_COUNT;
 DELETE FROM crm_control.response_batch_config_pin_authorizations
 WHERE transaction_id=pg_catalog.txid_current() AND backend_pid=pg_catalog.pg_backend_pid()
  AND authenticated_principal=session_user::text AND response_batch_id=p_response_batch_id;
 IF v_updated<>1 THEN RAISE EXCEPTION USING ERRCODE='40001',MESSAGE='Config pin lost its compare-and-set race'; END IF;
 RETURN pg_catalog.jsonb_build_object('outcome','pinned','revision_id',v_revision.revision_id,
  'config_version',v_revision.config_version,'snapshot_hash',v_revision.snapshot_hash);
END;
$function$;

CREATE OR REPLACE FUNCTION crm_control.read_pinned_config_for_response_batch(
 p_response_batch_id uuid,p_worker_id text,p_lease_generation bigint
)
RETURNS jsonb LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control,crm_runtime
AS $function$
DECLARE v_batch crm_runtime.response_batches%ROWTYPE; v_revision crm_control.business_config_revisions%ROWTYPE;
 v_evidence crm_control.business_config_activation_evidence%ROWTYPE; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_runtime');
 SELECT * INTO v_batch FROM crm_runtime.response_batches WHERE response_batch_id=p_response_batch_id;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','batch_not_found'); END IF;
 IF v_batch.batch_status NOT IN ('claimed','processing') OR v_batch.worker_id<>p_worker_id
  OR v_batch.lease_generation<>p_lease_generation THEN RETURN pg_catalog.jsonb_build_object('outcome','batch_lease_mismatch'); END IF;
 IF v_batch.config_revision_id IS NULL THEN RETURN pg_catalog.jsonb_build_object('outcome','config_not_pinned'); END IF;
 SELECT * INTO v_revision FROM crm_control.business_config_revisions
 WHERE business_id=v_batch.business_id AND revision_id=v_batch.config_revision_id;
 IF NOT FOUND OR v_revision.retention_redacted_at IS NOT NULL
  OR v_revision.revision_status NOT IN ('ACTIVE','SUPERSEDED') THEN
  RETURN pg_catalog.jsonb_build_object('outcome','pinned_config_not_available');
 END IF;
 SELECT * INTO v_evidence FROM crm_control.business_config_activation_evidence
 WHERE evidence_id=v_revision.activation_evidence_id AND business_id=v_batch.business_id
  AND evidence_status='VERIFIED' AND revoked_at IS NULL AND retention_redacted_at IS NULL
  AND (valid_until IS NULL OR valid_until>v_now)
  AND config_version=v_revision.config_version AND snapshot_hash=v_revision.snapshot_hash
  AND money_unit_profile_hash=crm_control.business_config_text_hash(v_revision.config_snapshot->>'price_currency_unit');
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','pinned_config_evidence_not_usable'); END IF;
 RETURN pg_catalog.jsonb_build_object('outcome','pinned','revision_id',v_revision.revision_id,
  'config_version',v_revision.config_version,'schema_version',v_revision.schema_version,
  'snapshot_hash',v_revision.snapshot_hash,'config_snapshot',v_revision.config_snapshot);
END;
$function$;

CREATE OR REPLACE FUNCTION crm_control.purge_business_retention(
 p_business_id text,p_record_class text,p_limit integer DEFAULT 100
)
RETURNS integer LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control,crm_runtime,crm_identity
AS $function$
DECLARE v_table text; v_set text; v_extra text:=''; v_count integer; v_actor text:=session_user::text;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_retention_worker');
 IF p_limit IS NULL OR p_limit<1 OR p_limit>500 THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='purge batch size must be 1..500'; END IF;
 IF EXISTS(SELECT 1 FROM crm_control.retention_holds WHERE business_id=p_business_id AND record_class=p_record_class AND released_at IS NULL) THEN RETURN 0; END IF;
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
   v_table:='crm_control.business_config_revisions'; v_set:='config_snapshot=''{}''::jsonb';
   v_extra:=' AND t.revision_status IN (''SUPERSEDED'',''REJECTED'',''CANCELLED'')'
    ||' AND NOT EXISTS (SELECT 1 FROM crm_control.business_config_stream s WHERE s.business_id=t.business_id AND s.current_revision_id=t.revision_id)'
    ||' AND NOT EXISTS (SELECT 1 FROM crm_control.business_config_revisions d WHERE d.business_id=t.business_id AND d.rollback_source_revision_id=t.revision_id AND d.revision_status IN (''DRAFT'',''VALIDATED'',''APPROVED''))'
    ||' AND NOT EXISTS (SELECT 1 FROM crm_runtime.response_batches b WHERE b.config_revision_id=t.revision_id AND b.batch_status IN (''pending'',''claimed'',''processing'',''retry''))';
  WHEN 'business_config_revision_audit' THEN v_table:='crm_control.business_config_revision_audit'; v_set:='event_metadata=''{}''::jsonb';
  WHEN 'business_config_activation_evidence' THEN
   v_table:='crm_control.business_config_activation_evidence'; v_set:='evidence_reference=''[redacted]''';
   v_extra:=' AND t.retention_terminal_at IS NOT NULL'
    ||' AND NOT EXISTS (SELECT 1 FROM crm_control.business_config_stream s WHERE s.business_id=t.business_id AND s.current_revision_id=t.revision_id)'
    ||' AND NOT EXISTS (SELECT 1 FROM crm_runtime.response_batches b WHERE b.config_revision_id=t.revision_id AND b.batch_status IN (''pending'',''claimed'',''processing'',''retry''))';
  ELSE RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='record class is not enabled for Business purge';
 END CASE;
 EXECUTE pg_catalog.format(
  'WITH picked AS (SELECT t.ctid FROM %s t WHERE t.business_id=$1 AND t.retention_record_class=$2 AND t.retention_expires_at<=pg_catalog.clock_timestamp() AND t.retention_redacted_at IS NULL %s ORDER BY t.retention_expires_at LIMIT $3 FOR UPDATE OF t SKIP LOCKED) UPDATE %s t SET %s,retention_redacted_at=pg_catalog.clock_timestamp() FROM picked WHERE t.ctid=picked.ctid',
  v_table,v_extra,v_table,v_set
 ) USING p_business_id,p_record_class,p_limit;
 GET DIAGNOSTICS v_count=ROW_COUNT;
 INSERT INTO crm_control.retention_purge_operations(business_id,purged_record_class,records_redacted,actor_principal,operation_metadata)
 VALUES(p_business_id,p_record_class,v_count,v_actor,pg_catalog.jsonb_build_object('batch_limit',p_limit,'migration','007_phase1_business_config_guarded_evidence_and_pinning'));
 RETURN v_count;
END;
$function$;

REVOKE ALL ON TABLE crm_control.response_batch_config_pin_authorizations FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_source_verifier,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.propagate_business_config_evidence_retention_clock() FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_source_verifier,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.guard_response_batch_config_pin() FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_source_verifier,crm_retention_worker;
REVOKE ALL ON FUNCTION crm_control.create_business_config_activation_evidence(text,uuid,text,uuid,text,text,text,text,text,text,timestamptz,text,text) FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
GRANT USAGE ON SCHEMA crm_control TO crm_source_verifier;
GRANT EXECUTE ON FUNCTION crm_control.create_business_config_activation_evidence(text,uuid,text,uuid,text,text,text,text,text,text,timestamptz,text,text) TO crm_source_verifier;

INSERT INTO crm_control.schema_migrations(migration_id,description,checksum_sha256)
VALUES(
 '007_phase1_business_config_guarded_evidence_and_pinning',
 'Govern Config activation evidence retention and enforce trusted response-batch Config pins',
 '67cb969c6932e3bc57d699ef197cb07915fc7c790559e037705e76f0f1f34f55'
);
COMMIT;
