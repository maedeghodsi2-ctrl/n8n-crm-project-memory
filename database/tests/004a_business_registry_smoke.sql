-- Rollback-only synthetic smoke for Business Registry migration 004a.
BEGIN;
SET LOCAL ROLE crm_owner;
DO $registry_smoke$
DECLARE v_counts record; v_fk_count bigint; v_identity_id uuid:=pg_catalog.gen_random_uuid();
BEGIN
 INSERT INTO crm_control.business_registry(business_id,business_status,creation_reference)
 VALUES('SYNTHETIC_REGISTRY_004A','ACTIVE','synthetic:004a'),
       ('SYNTHETIC_REGISTRY_OTHER','ACTIVE','synthetic:other'),
       ('SYNTHETIC_REGISTRY_REGISTERED','REGISTERED','synthetic:registered'),
       ('A001','REGISTERED','synthetic:legacy-exact'),
       ('a001','REGISTERED','synthetic:case-distinct'),
       ('001','REGISTERED','synthetic:text-numeric'),
       ('1','REGISTERED','synthetic:text-number');
 BEGIN
  INSERT INTO crm_control.business_registry(business_id,creation_reference) VALUES('   ','synthetic:blank');
  RAISE EXCEPTION 'blank Business_ID should fail';
 EXCEPTION WHEN check_violation THEN NULL;
 END;
 BEGIN
  INSERT INTO crm_control.business_registry(business_id,creation_reference) VALUES(' A001','synthetic:leading-space');
  RAISE EXCEPTION 'leading whitespace must not be silently normalized';
 EXCEPTION WHEN check_violation THEN NULL;
 END;
 BEGIN
  INSERT INTO crm_control.business_registry(business_id,creation_reference) VALUES('A001 ','synthetic:trailing-space');
  RAISE EXCEPTION 'trailing whitespace must not be silently normalized';
 EXCEPTION WHEN check_violation THEN NULL;
 END;
 IF (SELECT count(*) FROM crm_control.business_registry WHERE business_id IN ('A001','a001','001','1'))<>4
 OR (SELECT count(DISTINCT business_id) FROM crm_control.business_registry WHERE business_id IN ('A001','a001','001','1'))<>4 THEN
  RAISE EXCEPTION 'Business_ID must retain exact case-sensitive TEXT identity without numeric coercion';
 END IF;
 BEGIN
  INSERT INTO crm_control.business_registry(business_id,creation_reference) VALUES('A001','synthetic:duplicate');
  RAISE EXCEPTION 'duplicate exact Business_ID must fail';
 EXCEPTION WHEN unique_violation THEN NULL;
 END;
 INSERT INTO crm_control.channel_accounts(
  business_id,channel,channel_account_id,provider_account_id,credential_reference,
  enabled,verification_status,verified_at,debounce_quiet_ms,debounce_max_wait_ms,max_processing_attempts,max_lease_reclaims
 ) VALUES('SYNTHETIC_REGISTRY_004A','test_channel','registry-account-004a',
  'synthetic-registry-provider-004a','synthetic:no-secret',true,'verified',pg_catalog.clock_timestamp(),0,0,3,3);
 INSERT INTO crm_runtime.customer_state(business_id,customer_id)
 VALUES('SYNTHETIC_REGISTRY_004A','synthetic-customer-004a');
 INSERT INTO crm_identity.customer_channel_identities(
  identity_id,business_id,channel,channel_account_id,platform_user_id,customer_id,
  verification_status,verified_at,source_reference
 ) VALUES(v_identity_id,'SYNTHETIC_REGISTRY_004A','test_channel','registry-account-004a',
  'synthetic-platform-user','synthetic-customer-004a','verified',pg_catalog.clock_timestamp(),'synthetic:identity');
 INSERT INTO crm_identity.identity_operations(
  business_id,channel,channel_account_id,identity_id,operation_type,actor,reason,
  evidence_reference,approval_reference,idempotency_key,request_payload,result_payload
 ) VALUES('SYNTHETIC_REGISTRY_004A','test_channel','registry-account-004a',v_identity_id,
  'provisioned','synthetic-operator','synthetic scope','synthetic:evidence','synthetic:approval',
  'synthetic-idempotency','{"fixture":"004a"}'::jsonb,'{"outcome":"provisioned"}'::jsonb);
 SELECT * INTO v_counts FROM crm_control.business_registry_fk_preflight;
 IF v_counts.unregistered_channel_accounts<>0 OR v_counts.unregistered_customer_states<>0
 OR v_counts.unregistered_identity_operations<>0 OR v_counts.identity_operation_scope_mismatches<>0 THEN
  RAISE EXCEPTION 'registry preflight not clean: %',pg_catalog.row_to_json(v_counts);
 END IF;
 SELECT count(*) INTO v_fk_count FROM pg_catalog.pg_constraint
 WHERE conname IN('channel_accounts_business_registry_fk','customer_state_business_registry_fk',
 'identity_operations_business_registry_fk','identity_operations_identity_scope_fk')
 AND contype='f' AND NOT convalidated;
 IF v_fk_count<>4 THEN RAISE EXCEPTION 'expected four NOT VALID FKs; got %',v_fk_count; END IF;
 BEGIN
  UPDATE crm_control.business_registry SET business_id='SYNTHETIC_REKEY' WHERE business_id='SYNTHETIC_REGISTRY_004A';
  RAISE EXCEPTION 'Business_ID re-key should fail';
 EXCEPTION WHEN SQLSTATE '55000' THEN NULL;
 END;
 BEGIN
  DELETE FROM crm_control.business_registry WHERE business_id='SYNTHETIC_REGISTRY_004A';
  RAISE EXCEPTION 'Business_ID delete should fail';
 EXCEPTION WHEN SQLSTATE '55000' THEN NULL;
 END;
 BEGIN
  INSERT INTO crm_runtime.customer_state(business_id,customer_id) VALUES('SYNTHETIC_UNKNOWN','unknown-customer');
  RAISE EXCEPTION 'unregistered customer state should fail';
 EXCEPTION WHEN foreign_key_violation THEN NULL;
 END;
 BEGIN
  INSERT INTO crm_control.channel_accounts(
   business_id,channel,channel_account_id,provider_account_id,credential_reference,
   enabled,verification_status,verified_at,debounce_quiet_ms,debounce_max_wait_ms,max_processing_attempts,max_lease_reclaims
  ) VALUES('SYNTHETIC_REGISTRY_REGISTERED','test_channel','registered-account',
   'synthetic-registered-provider','synthetic:no-secret',true,'verified',pg_catalog.clock_timestamp(),0,0,3,3);
  RAISE EXCEPTION 'REGISTERED business channel enable should fail';
 EXCEPTION WHEN check_violation THEN NULL;
 END;
 BEGIN
  INSERT INTO crm_control.channel_accounts(
   business_id,channel,channel_account_id,provider_account_id,credential_reference,
   enabled,verification_status,verified_at,debounce_quiet_ms,debounce_max_wait_ms,max_processing_attempts,max_lease_reclaims
  ) VALUES('SYNTHETIC_UNKNOWN','test_channel','unknown-account',
   'synthetic-unknown-provider','synthetic:no-secret',true,'verified',pg_catalog.clock_timestamp(),0,0,3,3);
  RAISE EXCEPTION 'unknown Business_ID channel enable should fail';
 EXCEPTION WHEN foreign_key_violation THEN NULL;
 END;
 BEGIN
  UPDATE crm_control.business_registry SET business_status='SUSPENDED'
  WHERE business_id='SYNTHETIC_REGISTRY_004A';
  RAISE EXCEPTION 'status transition with enabled account should fail';
 EXCEPTION WHEN check_violation THEN NULL;
 END;
 UPDATE crm_control.channel_accounts SET enabled=false
 WHERE business_id='SYNTHETIC_REGISTRY_004A' AND channel='test_channel' AND channel_account_id='registry-account-004a';
 UPDATE crm_control.business_registry SET business_status='SUSPENDED',lifecycle_version=lifecycle_version+1,
  updated_at=pg_catalog.clock_timestamp(),lifecycle_changed_at=pg_catalog.clock_timestamp()
 WHERE business_id='SYNTHETIC_REGISTRY_004A';
 BEGIN
  UPDATE crm_control.channel_accounts SET enabled=true
  WHERE business_id='SYNTHETIC_REGISTRY_004A' AND channel='test_channel' AND channel_account_id='registry-account-004a';
  RAISE EXCEPTION 'SUSPENDED channel re-enable should fail';
 EXCEPTION WHEN check_violation THEN NULL;
 END;
 BEGIN
  INSERT INTO crm_identity.identity_operations(
   business_id,channel,channel_account_id,identity_id,operation_type,actor,reason,
   evidence_reference,approval_reference,idempotency_key,request_payload,result_payload
  ) VALUES('SYNTHETIC_REGISTRY_OTHER','test_channel','registry-account-004a',v_identity_id,
   'verified','synthetic-operator','wrong tenant scope','synthetic:evidence:wrong','synthetic:approval:wrong',
   'synthetic-idem:wrong','{"wrong_scope":true}'::jsonb,'{"outcome":"blocked"}'::jsonb);
  RAISE EXCEPTION 'cross-Business identity operation should fail';
 EXCEPTION WHEN foreign_key_violation THEN NULL;
 END;
 IF pg_catalog.has_table_privilege('crm_runtime','crm_control.business_registry','SELECT')
 OR pg_catalog.has_table_privilege('crm_runtime','crm_control.business_registry','INSERT')
 OR pg_catalog.has_table_privilege('crm_runtime','crm_control.business_registry','UPDATE')
 OR pg_catalog.has_table_privilege('crm_runtime','crm_control.business_registry','DELETE')
 OR pg_catalog.has_table_privilege('crm_migrator','crm_control.business_registry','SELECT')
 OR pg_catalog.has_table_privilege('crm_migrator','crm_control.business_registry','INSERT')
 OR pg_catalog.has_table_privilege('crm_migrator','crm_control.business_registry','UPDATE')
 OR pg_catalog.has_table_privilege('crm_migrator','crm_control.business_registry','DELETE') THEN
  RAISE EXCEPTION 'runtime/migrator direct registry privileges must be revoked';
 END IF;
END;
$registry_smoke$;
ROLLBACK;
BEGIN READ ONLY;
DO $cleanup$
BEGIN
 IF EXISTS(SELECT 1 FROM crm_control.business_registry WHERE business_id LIKE 'SYNTHETIC_REGISTRY_%')
 OR EXISTS(SELECT 1 FROM crm_control.channel_accounts WHERE business_id LIKE 'SYNTHETIC_REGISTRY_%') THEN
  RAISE EXCEPTION 'registry smoke fixture survived rollback';
 END IF;
END;
$cleanup$;
COMMIT;
