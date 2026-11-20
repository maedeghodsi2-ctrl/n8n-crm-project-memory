-- Rollback-only Package B Config revision and guarded pin smoke.
-- Synthetic identity/config/evidence only; no source connection or price data is read.
BEGIN;

CREATE TEMP TABLE m006_config_test_context (
 business_id text NOT NULL,
 revision_id uuid,
 snapshot_hash text,
 money_hash text,
 evidence_id uuid,
 previous_evidence_id uuid,
 response_batch_id uuid,
 invalid_revision_id uuid
);
GRANT SELECT,INSERT,UPDATE ON TABLE pg_temp.m006_config_test_context TO
 phase1_config_editor_test,phase1_platform_admin_test,phase1_config_approver_test,
 phase1_source_verifier_test,phase1_config_activator_test,phase1_runtime_test,crm_owner;

-- Register a synthetic Business through the M005 API.
SET SESSION AUTHORIZATION phase1_config_editor_test;
DO $register$
DECLARE v_result jsonb;
BEGIN
 v_result:=crm_control.register_business(
  'm006-config-smoke-register-001','synthetic:m006-config-smoke'
 );
 IF v_result->>'outcome'<>'registered' OR v_result->>'business_id' IS NULL THEN
  RAISE EXCEPTION 'M006 smoke: Business registration failed: %',v_result;
 END IF;
 INSERT INTO pg_temp.m006_config_test_context(business_id)
 VALUES(v_result->>'business_id');
END;
$register$;
RESET SESSION AUTHORIZATION;

-- Add a disabled synthetic channel and conversation for response-batch pinning.
SET ROLE crm_owner;
INSERT INTO crm_control.channel_accounts(
 business_id,channel,channel_account_id,provider_account_id,credential_reference,
 enabled,verification_status,verified_at,debounce_quiet_ms,debounce_max_wait_ms,
 max_processing_attempts,max_lease_reclaims
)
SELECT business_id,'m006_test_channel','m006-test-account','synthetic-m006-provider',
 'synthetic:no-secret',false,'verified',pg_catalog.clock_timestamp(),0,0,3,3
FROM pg_temp.m006_config_test_context;

INSERT INTO crm_runtime.conversation_state(
 business_id,channel,channel_account_id,conversation_id
)
SELECT business_id,'m006_test_channel','m006-test-account','m006-test-conversation'
FROM pg_temp.m006_config_test_context;
RESET ROLE;

-- Activate the synthetic Business using the canonical lifecycle API.
SET SESSION AUTHORIZATION phase1_platform_admin_test;
DO $activate_business$
DECLARE v_business text; v_result jsonb;
BEGIN
 SELECT business_id INTO v_business FROM pg_temp.m006_config_test_context;
 v_result:=crm_control.transition_business_lifecycle(
  v_business,'ACTIVE',1,'m006-config-business-active',
  'synthetic Config test setup','synthetic:m006:business-activation'
 );
 IF v_result->>'outcome'<>'transitioned' OR v_result->>'new_status'<>'ACTIVE' THEN
  RAISE EXCEPTION 'M006 smoke: Business lifecycle activation failed: %',v_result;
 END IF;
END;
$activate_business$;
RESET SESSION AUTHORIZATION;

-- First, prove invalid/ambiguous JSON contracts fail closed.
SET SESSION AUTHORIZATION phase1_config_editor_test;
DO $invalid_contracts$
DECLARE
 v_business text;
 v_snapshot jsonb;
 v_result jsonb;
 v_revision uuid;
 v_key text;
 v_cases jsonb[]:=ARRAY[
  '{"schema_version":"business-config/v1","unexpected_admin_key":true}'::jsonb,
  '{"schema_version":"business-config/v1","enabled_domains_json":{"schema_version":"1.0"}}'::jsonb,
  '{"schema_version":"business-config/v1","data_sources_json":{"schema_version":"1.0","aliases":{"product":{"source_type":"google_sheets","unexpected":"Product"}}}}'::jsonb,
  '{"schema_version":"business-config/v1","domain_configs_json":{"schema_version":"1.0","domains":{"PRODUCT":{"config_schema_version":"1.0","unexpected":{}}}}}'::jsonb,
  '{"schema_version":"business-config/v1","price_currency_unit":"{\"schema\":\"money-unit/v1\",\"profile_version\":1,\"currency_code\":\"EUR\"}"}'::jsonb
 ];
 v_i integer:=0;
BEGIN
 SELECT business_id INTO v_business FROM pg_temp.m006_config_test_context;
 FOREACH v_snapshot IN ARRAY v_cases LOOP
  v_i:=v_i+1;
  v_result:=crm_control.create_business_config_draft(
   v_business,NULL,v_snapshot,'negative Config schema fixture',
   'm006-invalid-create-'||v_i,pg_catalog.clock_timestamp(),NULL
  );
  IF v_result->>'outcome'<>'draft_created' THEN
   RAISE EXCEPTION 'M006 smoke: invalid fixture draft creation failed unexpectedly: %',v_result;
  END IF;
  v_revision:=(v_result->>'revision_id')::uuid;
  v_result:=crm_control.validate_business_config_draft(
   v_business,v_revision,'m006-invalid-validate-'||v_i,'negative schema validation'
  );
  IF v_result->>'outcome'<>'invalid' THEN
   RAISE EXCEPTION 'M006 smoke: invalid JSON contract was accepted: case %, result %',v_i,v_result;
  END IF;
  v_result:=crm_control.cancel_business_config_draft(
   v_business,v_revision,'m006-invalid-cancel-'||v_i,'dispose invalid synthetic draft'
  );
  IF v_result->>'outcome'<>'cancelled' THEN
   RAISE EXCEPTION 'M006 smoke: invalid draft could not be cancelled: %',v_result;
  END IF;
 END LOOP;
END;
$invalid_contracts$;
RESET SESSION AUTHORIZATION;

-- Create a valid V1 draft with exact money-unit profile serialization.
SET SESSION AUTHORIZATION phase1_config_editor_test;
DO $create_draft$
DECLARE v_business text; v_result jsonb; v_snapshot jsonb; v_hash text; v_revision uuid;
 v_replay jsonb; v_conflict jsonb; v_cas jsonb; v_effective timestamptz:=pg_catalog.clock_timestamp();
 v_profile text:='{"schema":"money-unit/v1","profile_version":1,"currency_code":"EUR","unit_definition_id":"EUR_CENT_V1","source_denomination":"EUR_CENT","base_unit":"EUR_CENT","factor_to_base":"1","amount_precision":2}';
BEGIN
 SELECT business_id INTO v_business FROM pg_temp.m006_config_test_context;
 v_snapshot:=pg_catalog.jsonb_build_object(
  'schema_version','business-config/v1',
  'response_style_json',pg_catalog.jsonb_build_object(
   'schema_version','1.0','greeting_enabled',true,'emoji_enabled',false
  ),
  'price_currency_unit',v_profile
 );
 v_result:=crm_control.create_business_config_draft(
  v_business,NULL,v_snapshot,'synthetic valid Config draft',
  'm006-valid-create-001',v_effective,NULL
 );
 IF v_result->>'outcome'<>'draft_created'
  OR v_result->>'config_version' IS DISTINCT FROM ('r'||(v_result->>'revision_sequence')) THEN
  RAISE EXCEPTION 'M006 smoke: valid draft creation failed: %',v_result;
 END IF;
 v_revision:=(v_result->>'revision_id')::uuid;
 v_hash:=v_result->>'snapshot_hash';
 UPDATE pg_temp.m006_config_test_context
 SET revision_id=v_revision,snapshot_hash=v_hash WHERE business_id=v_business;
 IF NOT FOUND THEN
  RAISE EXCEPTION 'M006 smoke: original context row disappeared before draft registration';
 END IF;

 v_replay:=crm_control.create_business_config_draft(
  v_business,NULL,v_snapshot,'synthetic valid Config draft',
  'm006-valid-create-001',v_effective,NULL
 );
 IF v_replay->>'revision_id'<>v_revision::text OR v_replay->>'snapshot_hash'<>v_hash THEN
  RAISE EXCEPTION 'M006 smoke: exact idempotent replay did not return original revision: %',v_replay;
 END IF;
 v_conflict:=crm_control.create_business_config_draft(
  v_business,NULL,v_snapshot||'{"response_style_json":{"schema_version":"1.0","greeting_enabled":false}}'::jsonb,
  'changed request with same idempotency key','m006-valid-create-001',
  v_effective,NULL
 );
 IF v_conflict->>'outcome'<>'idempotency_conflict' THEN
  RAISE EXCEPTION 'M006 smoke: changed request key did not conflict: %',v_conflict;
 END IF;

 v_cas:=crm_control.create_business_config_draft(
  v_business,'99999999-0000-4000-8000-000000000099'::uuid,
  v_snapshot,'wrong expected current pointer','m006-config-cas-negative',
  pg_catalog.clock_timestamp(),NULL
 );
 IF v_cas->>'outcome'<>'version_conflict' THEN
  RAISE EXCEPTION 'M006 smoke: expected-current CAS did not reject stale pointer: %',v_cas;
 END IF;

 -- Draft-only API update recalculates the DB-owned hash.
 v_result:=crm_control.update_business_config_draft(
  v_business,v_revision,
  v_snapshot||'{"response_style_json":{"schema_version":"1.0","greeting_enabled":true,"emoji_enabled":true}}'::jsonb,
  'synthetic draft style update','m006-valid-update-001',
  pg_catalog.clock_timestamp(),NULL
 );
 IF v_result->>'outcome'<>'draft_updated' OR v_result->>'snapshot_hash'=v_hash THEN
  RAISE EXCEPTION 'M006 smoke: DRAFT update did not refresh snapshot hash: %',v_result;
 END IF;
 v_hash:=v_result->>'snapshot_hash';
 UPDATE pg_temp.m006_config_test_context SET snapshot_hash=v_hash WHERE business_id=v_business;

 v_result:=crm_control.validate_business_config_draft(
  v_business,v_revision,'m006-valid-validate-001','validate synthetic Config'
 );
 IF v_result->>'outcome'<>'validated' OR v_result->>'snapshot_hash'<>v_hash THEN
  RAISE EXCEPTION 'M006 smoke: valid JSON did not validate to the expected immutable hash: %',v_result;
 END IF;
 v_result:=crm_control.update_business_config_draft(
  v_business,v_revision,v_snapshot,'attempt edit after validation',
  'm006-edit-after-validation',pg_catalog.clock_timestamp(),NULL
 );
 IF v_result->>'outcome'<>'draft_not_editable' THEN
  RAISE EXCEPTION 'M006 smoke: non-DRAFT revision was mutable: %',v_result;
 END IF;

 INSERT INTO pg_temp.m006_config_test_context(business_id,invalid_revision_id)
 SELECT v_business,(
  SELECT revision_id FROM crm_control.business_config_revisions
  WHERE business_id=v_business AND revision_status='CANCELLED'
  ORDER BY revision_sequence DESC LIMIT 1
 );
END;
$create_draft$;
RESET SESSION AUTHORIZATION;

-- Creator cannot approve their own snapshot, even if the same principal temporarily has approver capability.
GRANT crm_config_approver TO phase1_config_editor_test;
SET SESSION AUTHORIZATION phase1_config_editor_test;
DO $independent_approval$
DECLARE c record; r jsonb;
BEGIN
 SELECT * INTO c FROM pg_temp.m006_config_test_context;
 r:=crm_control.approve_business_config_revision(
  c.business_id,c.revision_id,c.snapshot_hash,'synthetic:approval-reference',
  'm006-creator-approval-attempt','creator cannot self-approve'
 );
 IF r->>'outcome'<>'independent_approval_required' THEN
  RAISE EXCEPTION 'M006 smoke: creator self-approval was not blocked: %',r;
 END IF;
END;
$independent_approval$;
RESET SESSION AUTHORIZATION;
REVOKE crm_config_approver FROM phase1_config_editor_test;

-- Independent approval must bind the exact immutable snapshot hash.
SET SESSION AUTHORIZATION phase1_config_approver_test;
DO $approve$
DECLARE c record; r jsonb;
BEGIN
 SELECT * INTO c FROM pg_temp.m006_config_test_context;
 r:=crm_control.approve_business_config_revision(
  c.business_id,c.revision_id,c.snapshot_hash,'synthetic:approval-reference',
  'm006-independent-approval','approve exact synthetic hash'
 );
 IF r->>'outcome'<>'approved' OR r->>'snapshot_hash'<>c.snapshot_hash THEN
  RAISE EXCEPTION 'M006 smoke: independent approval failed: %',r;
 END IF;
END;
$approve$;
RESET SESSION AUTHORIZATION;

-- Activation must remain blocked until C1/D supplies matching source + money-unit evidence.
SET SESSION AUTHORIZATION phase1_config_activator_test;
DO $blocked_activation$
DECLARE c record; r jsonb;
BEGIN
 SELECT * INTO c FROM pg_temp.m006_config_test_context;
 r:=crm_control.activate_business_config_revision(
  c.business_id,c.revision_id,NULL,c.snapshot_hash,
  'm006-activation-without-evidence','do not activate without source/money unit proof'
 );
 IF r->>'outcome'<>'activation_blocked_source_or_money_unit_evidence_missing_or_mismatched' THEN
  RAISE EXCEPTION 'M006 smoke: activation was not blocked without evidence: %',r;
 END IF;
END;
$blocked_activation$;
RESET SESSION AUTHORIZATION;

-- Compute the profile hash using the schema owner; runtime/source roles cannot call hash helpers directly.
SET ROLE crm_owner;
UPDATE pg_temp.m006_config_test_context c
SET money_hash=crm_control.business_config_text_hash(r.config_snapshot->>'price_currency_unit')
FROM crm_control.business_config_revisions r
WHERE r.business_id=c.business_id AND r.revision_id=c.revision_id;
RESET ROLE;

-- Only the restricted synthetic source-verifier principal may create exact evidence.
SET SESSION AUTHORIZATION phase1_source_verifier_test;
DO $record_evidence$
DECLARE c record; r jsonb; evidence uuid;
BEGIN
 SELECT * INTO c FROM pg_temp.m006_config_test_context;
 r:=crm_control.create_business_config_activation_evidence(
  c.business_id,c.revision_id,c.snapshot_hash,
  'aaaaaaaa-0000-4000-8000-000000000007'::uuid,
  'synthetic_test_source','synthetic-schema-v1','sale_price',
  c.money_hash,
  'EUR_CENT_V1','synthetic:evidence:m006','2030-01-01 00:00:00+00'::timestamptz,
  'm006-source-evidence-001','synthetic source profile verified'
 );
 IF r->>'outcome'<>'evidence_recorded' THEN
  RAISE EXCEPTION 'M006 smoke: source verifier failed to record evidence: %',r;
 END IF;
 evidence:=(r->>'evidence_id')::uuid;
 UPDATE pg_temp.m006_config_test_context
 SET evidence_id=evidence,previous_evidence_id=evidence WHERE business_id=c.business_id;

 -- Retire the first proof and create a fresh evidence revision for the same immutable Config snapshot.
 r:=crm_control.set_business_config_activation_evidence_status(
  c.business_id,evidence,'STALE','m006-evidence-stale-001','synthetic evidence freshness expired'
 );
 IF r->>'outcome'<>'evidence_status_changed' THEN
  RAISE EXCEPTION 'M006 smoke: evidence could not be marked stale: %',r;
 END IF;
 r:=crm_control.create_business_config_activation_evidence(
  c.business_id,c.revision_id,c.snapshot_hash,
  'aaaaaaaa-0000-4000-8000-000000000007'::uuid,
  'synthetic_test_source','synthetic-schema-v1','sale_price',
  c.money_hash,'EUR_CENT_V1','synthetic:evidence:m006:reverified',
  '2030-01-01 00:00:00+00'::timestamptz,
  'm006-source-evidence-002','synthetic source profile reverified'
 );
 IF r->>'outcome'<>'evidence_recorded' THEN
  RAISE EXCEPTION 'M006 smoke: replacement evidence failed: %',r;
 END IF;
 UPDATE pg_temp.m006_config_test_context
 SET evidence_id=(r->>'evidence_id')::uuid WHERE business_id=c.business_id;
END;
$record_evidence$;
RESET SESSION AUTHORIZATION;

-- Approved Config can be activated only after exact evidence exists and actors are independent.
SET SESSION AUTHORIZATION phase1_config_activator_test;
DO $activate_config$
DECLARE c record; r jsonb;
BEGIN
 SELECT * INTO c FROM pg_temp.m006_config_test_context;
 r:=crm_control.activate_business_config_revision(
  c.business_id,c.revision_id,NULL,c.snapshot_hash,
  'm006-config-activation-001','activate synthetic Config with exact verified evidence'
 );
 IF r->>'outcome'<>'activated' OR r->>'activation_evidence_id'<>c.evidence_id::text THEN
  RAISE EXCEPTION 'M006 smoke: activation with matching evidence failed: %',r;
 END IF;
END;
$activate_config$;
RESET SESSION AUTHORIZATION;

-- Create a claimed response batch and pin the immutable revision via the runtime API.
SET ROLE crm_owner;
INSERT INTO crm_runtime.response_batches(
 response_batch_id,business_id,channel,channel_account_id,conversation_id,
 first_sequence,last_sequence,batch_status,worker_id,lease_generation,claimed_at
)
SELECT 'aaaaaaaa-0000-4000-8000-000000000008'::uuid,business_id,
 'm006_test_channel','m006-test-account','m006-test-conversation',
 1,1,'claimed','synthetic-worker-1',1,pg_catalog.clock_timestamp()
FROM pg_temp.m006_config_test_context;
UPDATE pg_temp.m006_config_test_context
SET response_batch_id='aaaaaaaa-0000-4000-8000-000000000008'::uuid;
RESET ROLE;

SET SESSION AUTHORIZATION phase1_runtime_test;
DO $pin_and_read$
DECLARE c record; r jsonb;
BEGIN
 SELECT * INTO c FROM pg_temp.m006_config_test_context;
 r:=crm_control.pin_current_config_to_response_batch(
  c.response_batch_id,'synthetic-worker-1',1
 );
 IF r->>'outcome'<>'pinned' OR r->>'revision_id'<>c.revision_id::text THEN
  RAISE EXCEPTION 'M006 smoke: trusted runtime Config pin failed: %',r;
 END IF;
 r:=crm_control.read_pinned_config_for_response_batch(
  c.response_batch_id,'synthetic-worker-1',1
 );
 IF r->>'outcome'<>'pinned' OR r->>'snapshot_hash'<>c.snapshot_hash
  OR r->'config_snapshot'->>'schema_version'<>'business-config/v1' THEN
  RAISE EXCEPTION 'M006 smoke: pinned Config read failed or mixed versions: %',r;
 END IF;
END;
$pin_and_read$;

DO $runtime_acl$
DECLARE c record;
BEGIN
 SELECT * INTO c FROM pg_temp.m006_config_test_context;
 BEGIN
  PERFORM 1 FROM crm_control.business_config_revisions WHERE revision_id=c.revision_id;
  RAISE EXCEPTION 'M006 smoke: runtime could directly read Config revision storage';
 EXCEPTION WHEN insufficient_privilege THEN
  NULL;
 END;

 -- Direct attempts to clear/change the Config pin are expected to fail at the guard.
 BEGIN
  UPDATE crm_runtime.response_batches SET config_revision_id=NULL
  WHERE response_batch_id=c.response_batch_id;
  RAISE EXCEPTION 'M006 smoke: runtime directly changed immutable response batch Config pin';
 EXCEPTION WHEN SQLSTATE '55000' THEN
  NULL;
 WHEN insufficient_privilege THEN
  NULL;
 END;
END;
$runtime_acl$;
RESET SESSION AUTHORIZATION;

ROLLBACK;
BEGIN READ ONLY;
DO $cleanup$
BEGIN
 IF EXISTS(SELECT 1 FROM crm_control.business_registry WHERE creation_reference='synthetic:m006-config-smoke')
 OR EXISTS(SELECT 1 FROM crm_control.business_config_revisions WHERE change_reason LIKE '%synthetic Config%')
 OR EXISTS(SELECT 1 FROM crm_runtime.response_batches WHERE response_batch_id='aaaaaaaa-0000-4000-8000-000000000008'::uuid) THEN
  RAISE EXCEPTION 'M006 smoke fixture survived rollback';
 END IF;
END;
$cleanup$;
COMMIT;
