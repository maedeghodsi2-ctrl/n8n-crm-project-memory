-- M005 rollback-only synthetic scope/bootstrap/expiry/purge smoke.
-- Runs only after all legacy 001-004a fixtures have completed and rolled back.
BEGIN;
SET LOCAL ROLE crm_owner;

DO $m005_smoke$
DECLARE
 v_platform jsonb;
 v_policies jsonb;
 v_result jsonb;
 v_business_a text:='SYNTHETIC_M005_A';
 v_business_b text:='SYNTHETIC_M005_B';
 v_event_id uuid;
 v_policy_a uuid;
 v_policy_b uuid;
 v_policy_v1 uuid;
 v_policy_v2 uuid;
 v_platform_v1 uuid;
 v_platform_v2 uuid;
 v_end timestamptz;
 v_inbound_1 uuid:=pg_catalog.gen_random_uuid();
 v_inbound_2 uuid:=pg_catalog.gen_random_uuid();
 v_batch uuid:=pg_catalog.gen_random_uuid();
 v_response uuid:=pg_catalog.gen_random_uuid();
 v_outbound uuid:=pg_catalog.gen_random_uuid();
 v_purge jsonb;
 v_hold jsonb;
 v_count bigint;
BEGIN
 -- First Platform policy is the only circular bootstrap and is evidenced by this migration ledger row.
 v_result:=crm_control.seed_platform_retention_policy(
  10,'occurred_at','RETAIN_TOMBSTONE',
  '{"fixture":"M005 synthetic governance metadata only"}'::jsonb,
  true,'synthetic:M005:platform-policy-approval',pg_catalog.clock_timestamp()
 );
 IF v_result->>'outcome'<>'bootstrapped' THEN
  RAISE EXCEPTION 'Platform policy bootstrap failed: %',v_result;
 END IF;
 v_platform_v1:=(v_result->>'platform_policy_id')::uuid;

 -- The same complete base policy set is explicitly synthetic; no policy value is a production default.
 SELECT pg_catalog.jsonb_agg(pg_catalog.jsonb_build_object(
  'record_class',record_class,
  'retention_days',10,
  'clock_start_rule',allowed_clock_start_rules[1],
  'expiry_disposition',allowed_expiry_dispositions[1],
  'minimum_retained_metadata',pg_catalog.jsonb_build_object('fixture','M005 only'),
  'legal_hold_applicability',true
 ) ORDER BY record_class)
 INTO v_policies
 FROM crm_control.retention_record_class_catalog
 WHERE retention_scope='BUSINESS' AND required_for_business_bootstrap;

 IF v_policies IS NULL OR pg_catalog.jsonb_array_length(v_policies)=0 THEN
  RAISE EXCEPTION 'Base Business retention catalog unexpectedly empty';
 END IF;

 v_result:=crm_control.bootstrap_business(
  v_business_a,'synthetic:approved-import-fixture:A',v_policies,ARRAY[]::text[],
  'synthetic:M005:bootstrap:A','synthetic:M005:approval:A'
 );
 IF v_result->>'outcome'<>'registered' THEN RAISE EXCEPTION 'Business A bootstrap failed: %',v_result; END IF;

 v_result:=crm_control.bootstrap_business(
  v_business_b,'synthetic:approved-import-fixture:B',v_policies,ARRAY[]::text[],
  'synthetic:M005:bootstrap:B','synthetic:M005:approval:B'
 );
 IF v_result->>'outcome'<>'registered' THEN RAISE EXCEPTION 'Business B bootstrap failed: %',v_result; END IF;

 SELECT business_lifecycle_event_id,retention_policy_id
 INTO v_event_id,v_policy_a
 FROM crm_control.business_lifecycle_events
 WHERE business_id=v_business_a AND operation_type='BUSINESS_REGISTERED';
 IF v_event_id IS NULL OR v_policy_a IS NULL OR
    NOT EXISTS(SELECT 1 FROM crm_control.retention_policies p
      WHERE p.policy_id=v_policy_a AND p.business_id=v_business_a AND p.record_class='business_lifecycle_audit') THEN
  RAISE EXCEPTION 'BUSINESS_REGISTERED event is not linked to its exact Business/class policy';
 END IF;

 -- Business and Platform namespaces reject one another.
 BEGIN
  INSERT INTO crm_control.retention_policies(
   business_id,record_class,policy_version,retention_days,clock_start_rule,expiry_disposition,
   minimum_retained_metadata,legal_hold_applicability,effective_from,approved_by,approved_at,approval_reference
  ) VALUES(v_business_a,'retention_governance_audit',1,10,'occurred_at','RETAIN_TOMBSTONE',
   '{}'::jsonb,true,pg_catalog.clock_timestamp(),session_user,pg_catalog.clock_timestamp(),'synthetic:wrong-scope');
  RAISE EXCEPTION 'Platform class must not be insertable into Business namespace';
 EXCEPTION WHEN check_violation THEN NULL;
 END;

 BEGIN
  INSERT INTO crm_control.platform_retention_policies(
   record_class,policy_version,retention_days,clock_start_rule,expiry_disposition,
   minimum_retained_metadata,legal_hold_applicability,effective_from,approved_by,approved_at,approval_reference
  ) VALUES('inbound_canonical_payload',1,10,'received_at','REDACT_CONTENT',
   '{}'::jsonb,true,pg_catalog.clock_timestamp(),session_user,pg_catalog.clock_timestamp(),'synthetic:wrong-scope');
  RAISE EXCEPTION 'Business class must not be insertable into Platform namespace';
 EXCEPTION WHEN check_violation THEN NULL;
 END;

 -- A Business policy ID cannot be substituted for the Platform policy on a governance row.
 BEGIN
  INSERT INTO crm_control.retention_governance_audit(
   affected_business_id,platform_policy_id,platform_record_class,platform_policy_version,event_type,
   actor_principal,approval_reference,idempotency_key,request_payload
  ) SELECT v_business_a,p.policy_id,'retention_governance_audit',1,'SYNTHETIC_WRONG_POLICY',
      session_user,'synthetic:approval','synthetic:wrong-policy','{}'::jsonb
    FROM crm_control.retention_policies p
   WHERE p.business_id=v_business_a AND p.record_class='business_lifecycle_audit';
  RAISE EXCEPTION 'Business policy ID must not satisfy Platform audit';
 EXCEPTION WHEN check_violation THEN NULL;
 END;

 -- Composite scope cannot be changed to a different Business policy after insertion.
 SELECT policy_id INTO v_policy_b FROM crm_control.retention_policies
 WHERE business_id=v_business_b AND record_class='business_lifecycle_audit' AND policy_version=1;
 BEGIN
  UPDATE crm_control.business_lifecycle_events SET retention_policy_id=v_policy_b
  WHERE business_lifecycle_event_id=v_event_id;
  RAISE EXCEPTION 'cross-Business retention policy assignment should fail';
 EXCEPTION WHEN SQLSTATE '55000' THEN NULL;
 END;

 -- Policy versions are immutable except one exact close of effective_until.
 SELECT policy_id INTO v_policy_v1 FROM crm_control.retention_policies
 WHERE business_id=v_business_a AND record_class='inbound_canonical_payload' AND policy_version=1;
 v_end:=pg_catalog.clock_timestamp()+interval '1 second';
 UPDATE crm_control.retention_policies SET effective_until=v_end WHERE policy_id=v_policy_v1;
 INSERT INTO crm_control.retention_policies(
  business_id,record_class,policy_version,retention_days,clock_start_rule,expiry_disposition,
  minimum_retained_metadata,legal_hold_applicability,effective_from,approved_by,approved_at,approval_reference
 ) SELECT v_business_a,'inbound_canonical_payload',2,12,clock_start_rule,expiry_disposition,
     minimum_retained_metadata,legal_hold_applicability,v_end,session_user,pg_catalog.clock_timestamp(),'synthetic:policy-v2'
   FROM crm_control.retention_policies WHERE policy_id=v_policy_v1
 RETURNING policy_id INTO v_policy_v2;
 IF (SELECT policy_version FROM crm_control.resolve_business_retention_policy(v_business_a,'inbound_canonical_payload',v_end+interval '1 second'))<>2 THEN
  RAISE EXCEPTION 'Business retention policy version resolver did not select v2';
 END IF;

 -- Missing policy never resolves through another Business or Platform namespace.
 BEGIN
  PERFORM 1 FROM crm_control.resolve_business_retention_policy('SYNTHETIC_M005_UNKNOWN','inbound_canonical_payload');
  RAISE EXCEPTION 'missing Business policy should fail closed';
 EXCEPTION WHEN check_violation THEN NULL;
 END;

 -- Platform policy version can be closed and superseded with a non-overlapping version.
 v_end:=pg_catalog.clock_timestamp()+interval '1 second';
 UPDATE crm_control.platform_retention_policies SET effective_until=v_end
 WHERE platform_policy_id=v_platform_v1;
 INSERT INTO crm_control.platform_retention_policies(
  record_class,policy_version,retention_days,clock_start_rule,expiry_disposition,
  minimum_retained_metadata,legal_hold_applicability,effective_from,approved_by,approved_at,approval_reference
 ) VALUES('retention_governance_audit',2,12,'occurred_at','RETAIN_TOMBSTONE',
  '{"fixture":"v2"}'::jsonb,true,v_end,session_user,pg_catalog.clock_timestamp(),'synthetic:platform-v2')
 RETURNING platform_policy_id INTO v_platform_v2;
 IF (SELECT policy_version FROM crm_control.resolve_platform_retention_policy('retention_governance_audit',v_end+interval '1 second'))<>2 THEN
  RAISE EXCEPTION 'Platform retention policy resolver did not select v2';
 END IF;

 -- Synthetic Business channel and completed inbound records exercise bounded content-only purge.
 INSERT INTO crm_control.channel_accounts(
  business_id,channel,channel_account_id,provider_account_id,credential_reference,
  enabled,verification_status,debounce_quiet_ms,debounce_max_wait_ms,max_processing_attempts,max_lease_reclaims
 ) VALUES(v_business_a,'synthetic_channel','m005-account','synthetic-m005-provider','synthetic:no-secret',
  false,'unverified',0,0,3,3);

 INSERT INTO crm_runtime.conversation_state(business_id,channel,channel_account_id,conversation_id)
 VALUES(v_business_a,'synthetic_channel','m005-account','m005-conversation');

 INSERT INTO crm_runtime.inbound_messages(
  inbound_message_id,business_id,channel,channel_account_id,idempotency_key,
  conversation_id,platform_user_id,identity_status,received_sequence,payload_sha256,
  canonical_payload,payload_reference,processing_status,received_at
 ) VALUES
 (v_inbound_1,v_business_a,'synthetic_channel','m005-account','m005-idem-1',
  'm005-conversation','synthetic-user','identity_review',1,pg_catalog.repeat('a',64),
  '{"message":"synthetic purge fixture"}'::jsonb,'synthetic-object-ref','completed',pg_catalog.clock_timestamp()-interval '30 days'),
 (v_inbound_2,v_business_a,'synthetic_channel','m005-account','m005-idem-2',
  'm005-conversation','synthetic-user','identity_review',2,pg_catalog.repeat('b',64),
  '{"message":"synthetic legal-hold fixture"}'::jsonb,'synthetic-object-ref-2','completed',pg_catalog.clock_timestamp()-interval '30 days');

 SELECT retention_policy_id,retention_until INTO v_policy_a,v_end
 FROM crm_runtime.inbound_messages WHERE inbound_message_id=v_inbound_1;
 IF v_policy_a IS NULL OR v_end>=pg_catalog.clock_timestamp() THEN
  RAISE EXCEPTION 'Inbound row did not receive a database-calculated expired retention assignment';
 END IF;

 v_hold:=crm_control.place_retention_hold(
  'BUSINESS',v_business_a,'inbound_canonical_payload','crm_runtime','inbound_messages','inbound_message_id',
  v_inbound_2::text,'SYNTHETIC_LEGAL_HOLD','synthetic:M005:hold-approval','synthetic:M005:hold-2'
 );
 IF v_hold->>'outcome'<>'held' THEN RAISE EXCEPTION 'Legal hold placement failed: %',v_hold; END IF;

 v_purge:=crm_control.purge_expired_business_content(v_business_a,'inbound_canonical_payload',10,'synthetic:M005:purge-1');
 IF (v_purge->>'purged_count')::integer<>1 THEN RAISE EXCEPTION 'Expected one content row purged, got %',v_purge; END IF;
 IF EXISTS(SELECT 1 FROM crm_runtime.inbound_messages WHERE inbound_message_id=v_inbound_2 AND canonical_payload='{}'::jsonb) THEN
  RAISE EXCEPTION 'Active legal hold did not block content purge';
 END IF;
 IF NOT EXISTS(SELECT 1 FROM crm_runtime.inbound_messages
  WHERE inbound_message_id=v_inbound_1 AND canonical_payload='{}'::jsonb AND payload_reference IS NULL
   AND payload_sha256=pg_catalog.repeat('a',64) AND idempotency_key='m005-idem-1' AND received_sequence=1
   AND content_purged_at IS NOT NULL) THEN
  RAISE EXCEPTION 'Purge must redact content but preserve scoped idempotency/hash/sequence metadata';
 END IF;

 -- Exercise Outbox retention assignment and redaction, including the database-calculated retention_until column.
 INSERT INTO crm_runtime.response_batches(
  response_batch_id,business_id,channel,channel_account_id,conversation_id,first_sequence,last_sequence,batch_status,completed_at
 ) VALUES(v_batch,v_business_a,'synthetic_channel','m005-account','m005-conversation',1,1,'completed',pg_catalog.clock_timestamp());
 INSERT INTO crm_runtime.response_results(
  response_result_id,response_batch_id,business_id,channel,channel_account_id,conversation_id,
  result_status,response_text,response_payload,guard_decision
 ) VALUES(v_response,v_batch,v_business_a,'synthetic_channel','m005-account','m005-conversation',
  'guard_approved','synthetic response','{"fixture":true}'::jsonb,'{"decision":"pass"}'::jsonb);
 INSERT INTO crm_runtime.outbound_outbox(
  outbound_intent_id,business_id,channel,channel_account_id,conversation_id,response_result_id,
  send_idempotency_key,recipient_endpoint_id,message_payload,send_status,attempted_at,
  provider_accepted_at,provider_message_id
 ) VALUES(v_outbound,v_business_a,'synthetic_channel','m005-account','m005-conversation',v_response,
  'synthetic:M005:outbound-intent','synthetic-endpoint','{"text":"synthetic outbound"}'::jsonb,
  'accepted',pg_catalog.clock_timestamp()-interval '30 days',
  pg_catalog.clock_timestamp()-interval '30 days','synthetic-provider-message');
 SELECT retention_policy_id,retention_until INTO v_policy_a,v_end
 FROM crm_runtime.outbound_outbox WHERE outbound_intent_id=v_outbound;
 IF v_policy_a IS NULL OR v_end>=pg_catalog.clock_timestamp() THEN
  RAISE EXCEPTION 'Outbox did not receive a database-calculated expired retention assignment';
 END IF;
 v_purge:=crm_control.purge_expired_business_content(v_business_a,'outbound_message_content',10,'synthetic:M005:outbound-purge');
 IF (v_purge->>'purged_count')::integer<>1 THEN
  RAISE EXCEPTION 'Expected one accepted outbound payload to redact: %',v_purge;
 END IF;
 IF NOT EXISTS(SELECT 1 FROM crm_runtime.outbound_outbox
  WHERE outbound_intent_id=v_outbound AND message_payload='{}'::jsonb
   AND send_idempotency_key='synthetic:M005:outbound-intent'
   AND provider_message_id='synthetic-provider-message' AND content_purged_at IS NOT NULL) THEN
  RAISE EXCEPTION 'Outbox purge must preserve send idempotency and provider outcome metadata';
 END IF;

 v_result:=crm_control.release_retention_hold(
  (v_hold->>'retention_hold_id')::uuid,'SYNTHETIC_HOLD_RELEASE','synthetic:M005:release-approval','synthetic:M005:release-2'
 );
 IF v_result->>'outcome'<>'released' THEN RAISE EXCEPTION 'Legal hold release failed: %',v_result; END IF;
 v_purge:=crm_control.purge_expired_business_content(v_business_a,'inbound_canonical_payload',10,'synthetic:M005:purge-2');
 IF (v_purge->>'purged_count')::integer<>1 THEN RAISE EXCEPTION 'Released hold did not permit eligible content purge: %',v_purge; END IF;

 -- A class whose approved disposition requires archive must never be handled by generic redact-only purge.
 SELECT policy_id INTO v_policy_v1 FROM crm_control.retention_policies
 WHERE business_id=v_business_a AND record_class='provider_receipt_detail' AND policy_version=1;
 v_end:=pg_catalog.clock_timestamp();
 UPDATE crm_control.retention_policies SET effective_until=v_end WHERE policy_id=v_policy_v1;
 INSERT INTO crm_control.retention_policies(
  business_id,record_class,policy_version,retention_days,clock_start_rule,expiry_disposition,
  minimum_retained_metadata,legal_hold_applicability,effective_from,approved_by,approved_at,approval_reference
 ) SELECT business_id,record_class,2,retention_days,clock_start_rule,'ARCHIVE_THEN_REDACT',
     minimum_retained_metadata,legal_hold_applicability,v_end,session_user,pg_catalog.clock_timestamp(),'synthetic:archive-required-v2'
   FROM crm_control.retention_policies WHERE policy_id=v_policy_v1;
 v_purge:=crm_control.purge_expired_business_content(v_business_a,'provider_receipt_detail',10,'synthetic:M005:archive-gated');
 IF v_purge->>'outcome'<>'policy_requires_separate_archive_or_disposition'
    OR (v_purge->>'purged_count')::integer<>0 THEN
  RAISE EXCEPTION 'Generic purge must fail closed for ARCHIVE_THEN_REDACT policy: %',v_purge;
 END IF;

 -- Lifecycle and governance audit cannot be overwritten/deleted by the generic retention path.
 BEGIN
  UPDATE crm_control.business_lifecycle_events SET reason_code='tampered' WHERE business_lifecycle_event_id=v_event_id;
  RAISE EXCEPTION 'lifecycle audit update should fail';
 EXCEPTION WHEN SQLSTATE '55000' THEN NULL;
 END;

 IF pg_catalog.has_table_privilege('crm_runtime','crm_control.retention_policies','SELECT')
 OR pg_catalog.has_table_privilege('crm_runtime','crm_control.retention_policies','INSERT')
 OR pg_catalog.has_table_privilege('crm_runtime','crm_control.business_lifecycle_events','SELECT')
 OR pg_catalog.has_table_privilege('crm_migrator','crm_control.platform_retention_policies','SELECT') THEN
  RAISE EXCEPTION 'Runtime/migrator must not receive direct retention table privileges';
 END IF;

 SELECT count(*) INTO v_count FROM crm_control.retention_governance_audit
 WHERE event_type IN('PLATFORM_RETENTION_BOOTSTRAPPED','BUSINESS_RETENTION_POLICY_BOOTSTRAPPED','LEGAL_HOLD_PLACED','LEGAL_HOLD_RELEASED');
 IF v_count<4 THEN RAISE EXCEPTION 'Expected platform/business/hold governance audit rows; got %',v_count; END IF;
END;
$m005_smoke$;
ROLLBACK;

BEGIN READ ONLY;
DO $cleanup$
BEGIN
 IF EXISTS(SELECT 1 FROM crm_control.business_registry WHERE business_id LIKE 'SYNTHETIC_M005_%')
 OR EXISTS(SELECT 1 FROM crm_control.retention_policies WHERE business_id LIKE 'SYNTHETIC_M005_%')
 OR EXISTS(SELECT 1 FROM crm_control.retention_governance_audit WHERE affected_business_id LIKE 'SYNTHETIC_M005_%')
 OR EXISTS(SELECT 1 FROM crm_runtime.inbound_messages WHERE idempotency_key LIKE 'm005-idem-%')
 OR EXISTS(SELECT 1 FROM crm_control.retention_holds WHERE idempotency_key LIKE 'synthetic:M005:%') THEN
  RAISE EXCEPTION 'M005 synthetic fixture data survived rollback';
 END IF;
END;
$cleanup$;
COMMIT;
