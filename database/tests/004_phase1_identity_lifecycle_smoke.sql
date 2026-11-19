-- Phase 1 identity lifecycle smoke fixture
-- Maps only to the persistence prerequisite for existing G03; does not create a new acceptance ID.
-- Status: DRAFT ONLY. NOT EXECUTED. Run only after migrations 001-004 on the disposable PostgreSQL 17 sandbox.
-- All synthetic DML is inside one transaction and is rolled back.
-- Execute as a controlled operator that can SET ROLE crm_owner.

BEGIN;
SET LOCAL ROLE crm_owner;

DO $identity_smoke$
DECLARE
    v_out jsonb;
    v_inbound_id uuid;
    v_second_inbound_id uuid;
    v_active_batch_id uuid:=pg_catalog.gen_random_uuid();
    v_response_result_id uuid:=pg_catalog.gen_random_uuid();
    v_outbound_intent_id uuid:=pg_catalog.gen_random_uuid();
    v_rebind_batch_id uuid:=pg_catalog.gen_random_uuid();
    v_rebind_result_id uuid:=pg_catalog.gen_random_uuid();
    v_rebind_outbound_id uuid:=pg_catalog.gen_random_uuid();
    v_rebind_inbound_id uuid;
    v_identity_id uuid;
    v_second_identity_id uuid;
    v_final_identity_id uuid;
    v_initial_identity_id uuid;
    v_ids jsonb;
    v_count bigint;
    v_status text;
    v_customer text;
    v_history_identity uuid;
    v_outbox_status text;
BEGIN
    INSERT INTO crm_control.business_registry (business_id, business_status, creation_reference)
    VALUES ('SYNTHETIC_IDENTITY_004', 'ACTIVE', 'synthetic:fixture:004');

    INSERT INTO crm_control.channel_accounts (
        business_id,channel,channel_account_id,provider_account_id,
        credential_reference,enabled,verification_status,verified_at,
        debounce_quiet_ms,debounce_max_wait_ms,max_processing_attempts,max_lease_reclaims
    ) VALUES (
        'SYNTHETIC_IDENTITY_004','test_channel','test_account_004',
        'provider-test-identity-004','synthetic:no-secret',true,'verified',
        pg_catalog.clock_timestamp(),0,0,3,3
    );

    -- Unknown participant is accepted to the durable inbox, but not linked to a customer.
    v_out:=crm_runtime.accept_inbound_message(
        'SYNTHETIC_IDENTITY_004','test_channel','test_account_004',
        'identity-inbound-001','provider-event-001','provider-update-001',
        'provider-message-001',NULL,pg_catalog.clock_timestamp(),
        'conversation-001','platform-user-001',repeat('a',64),
        '{"text":"synthetic identity lifecycle"}'::jsonb,NULL
    );
    IF v_out->>'outcome'<>'identity_review' THEN
        RAISE EXCEPTION 'Unknown provider participant must enter identity_review; got %',v_out;
    END IF;
    v_inbound_id:=(v_out->>'inbound_message_id')::uuid;

    -- A second inbound from the same participant also arrives before identity verification.
    v_out:=crm_runtime.accept_inbound_message(
        'SYNTHETIC_IDENTITY_004','test_channel','test_account_004',
        'identity-inbound-002','provider-event-002','provider-update-002',
        'provider-message-002',NULL,pg_catalog.clock_timestamp(),
        'conversation-001','platform-user-001',repeat('b',64),
        '{"text":"second synthetic identity-review message"}'::jsonb,NULL
    );
    IF v_out->>'outcome'<>'identity_review' THEN
        RAISE EXCEPTION 'Second unknown message must also enter identity_review; got %',v_out;
    END IF;
    v_second_inbound_id:=(v_out->>'inbound_message_id')::uuid;

    -- Provision does not verify or auto-link the identity.
    v_out:=crm_runtime.provision_customer_identity(
        'SYNTHETIC_IDENTITY_004','test_channel','test_account_004',
        'platform-user-001','customer-001','synthetic:identity-source-001',
        'synthetic provision reason','synthetic:evidence-001','synthetic:approval-001',
        'identity-provision-001'
    );
    IF v_out->>'outcome'<>'provisioned' OR v_out->>'verification_status'<>'unverified' THEN
        RAISE EXCEPTION 'Provision must create an unverified candidate; got %',v_out;
    END IF;
    v_identity_id:=(v_out->>'identity_id')::uuid;

    v_out:=crm_runtime.provision_customer_identity(
        'SYNTHETIC_IDENTITY_004','test_channel','test_account_004',
        'platform-user-001','customer-001','synthetic:identity-source-001',
        'synthetic provision reason','synthetic:evidence-001','synthetic:approval-001',
        'identity-provision-001'
    );
    IF v_out->>'outcome'<>'duplicate_noop' THEN
        RAISE EXCEPTION 'Exact provision replay must be duplicate_noop; got %',v_out;
    END IF;

    v_out:=crm_runtime.provision_customer_identity(
        'SYNTHETIC_IDENTITY_004','test_channel','test_account_004',
        'platform-user-001','customer-other','synthetic:identity-source-001',
        'changed reason','synthetic:evidence-001','synthetic:approval-001',
        'identity-provision-001'
    );
    IF v_out->>'outcome'<>'idempotency_conflict' THEN
        RAISE EXCEPTION 'Changed request under same idempotency key must conflict; got %',v_out;
    END IF;

    v_out:=crm_runtime.verify_customer_identity(
        v_identity_id,'synthetic verification','synthetic:evidence-verify-001',
        'synthetic:approval-verify-001','identity-verify-001'
    );
    IF v_out->>'outcome'<>'verified' THEN
        RAISE EXCEPTION 'Candidate verification must succeed; got %',v_out;
    END IF;
    v_out:=crm_runtime.verify_customer_identity(
        v_identity_id,'synthetic verification','synthetic:evidence-verify-001',
        'synthetic:approval-verify-001','identity-verify-001'
    );
    IF v_out->>'outcome'<>'duplicate_noop' THEN
        RAISE EXCEPTION 'Exact verify replay must be duplicate_noop; got %',v_out;
    END IF;

    v_out:=crm_runtime.list_identity_review_inbounds(v_identity_id,10);
    v_ids:=v_out->'inbound_message_ids';
    IF v_out->>'outcome'<>'listed' OR pg_catalog.jsonb_array_length(v_ids)<>2
       OR NOT (v_ids ? v_inbound_id::text)
       OR NOT (v_ids ? v_second_inbound_id::text) THEN
        RAISE EXCEPTION 'Review listing must return both exact unresolved inbounds; got %',v_out;
    END IF;

    -- Attachment still uses the pre-existing resolver with its own conversation/inbound locks.
    v_out:=crm_runtime.resolve_inbound_identity(v_inbound_id);
    IF v_out->>'outcome'<>'resolved' THEN
        RAISE EXCEPTION 'Verified mapping should resolve the first pending inbound; got %',v_out;
    END IF;

    -- Revocation must also see the second pre-verification event, whose identity_id is still NULL.
    v_out:=crm_runtime.revoke_customer_identity(
        v_identity_id,'synthetic revocation','synthetic:evidence-revoke-001',
        'synthetic:approval-revoke-001','identity-revoke-unresolved-001'
    );
    IF v_out->>'outcome'<>'pending_work' OR (v_out->>'pending_messages')::bigint<>2 THEN
        RAISE EXCEPTION 'Revoke must include the NULL-identity review event as pending; got %',v_out;
    END IF;

    v_out:=crm_runtime.resolve_inbound_identity(v_second_inbound_id);
    IF v_out->>'outcome'<>'resolved' THEN
        RAISE EXCEPTION 'Verified mapping should resolve the second pending inbound; got %',v_out;
    END IF;

    -- A mapping cannot be revoked while pre-verification messages are now queued.
    v_out:=crm_runtime.revoke_customer_identity(
        v_identity_id,'synthetic revocation','synthetic:evidence-revoke-001',
        'synthetic:approval-revoke-001','identity-revoke-pending-001'
    );
    IF v_out->>'outcome'<>'pending_work' OR (v_out->>'pending_messages')::bigint<1 THEN
        RAISE EXCEPTION 'Revoke must block while a message is pending; got %',v_out;
    END IF;

    -- Controlled fixture-only terminal disposition; proves the gate opens only after queue/lease drain.
    UPDATE crm_runtime.inbound_messages
    SET processing_status='completed'
    WHERE inbound_message_id IN (v_inbound_id,v_second_inbound_id);
    UPDATE crm_runtime.conversation_state
    SET pending_count=0,
        first_pending_at=NULL,last_pending_at=NULL,next_attempt_at=NULL,
        updated_at=pg_catalog.clock_timestamp()
    WHERE business_id='SYNTHETIC_IDENTITY_004' AND channel='test_channel'
      AND channel_account_id='test_account_004' AND conversation_id='conversation-001';

    -- A message can be marked completed while complete_conversation_batch has not yet
    -- cleared active_batch_id. Revoke/rebind must wait for the frozen range to close.
    INSERT INTO crm_runtime.response_batches(
        response_batch_id,business_id,channel,channel_account_id,conversation_id,
        first_sequence,last_sequence,batch_status,worker_id,lease_generation,claimed_at
    ) VALUES (
        v_active_batch_id,'SYNTHETIC_IDENTITY_004','test_channel','test_account_004',
        'conversation-001',1,2,'processing','identity-smoke-worker',1,pg_catalog.clock_timestamp()
    );
    UPDATE crm_runtime.conversation_state
    SET active_batch_id=v_active_batch_id,
        lease_owner='identity-smoke-worker',
        lease_expires_at=pg_catalog.clock_timestamp()+interval '60 seconds',
        lease_heartbeat_at=pg_catalog.clock_timestamp(),
        lease_generation=1,
        updated_at=pg_catalog.clock_timestamp()
    WHERE business_id='SYNTHETIC_IDENTITY_004' AND channel='test_channel'
      AND channel_account_id='test_account_004' AND conversation_id='conversation-001';

    v_out:=crm_runtime.revoke_customer_identity(
        v_identity_id,'synthetic revoke during active batch','synthetic:evidence-revoke-active',
        'synthetic:approval-revoke-active','identity-revoke-active-001'
    );
    IF v_out->>'outcome'<>'pending_work'
       OR (v_out->>'active_conversations')::bigint<>1
       OR (v_out->>'pending_messages')::bigint<>0 THEN
        RAISE EXCEPTION 'Revoke must block on a completed message inside an open batch; got %',v_out;
    END IF;

    UPDATE crm_runtime.response_batches
    SET batch_status='completed',completed_at=pg_catalog.clock_timestamp()
    WHERE response_batch_id=v_active_batch_id;
    UPDATE crm_runtime.conversation_state
    SET active_batch_id=NULL,lease_owner=NULL,lease_expires_at=NULL,
        lease_heartbeat_at=NULL,processed_sequence=received_sequence,
        updated_at=pg_catalog.clock_timestamp()
    WHERE business_id='SYNTHETIC_IDENTITY_004' AND channel='test_channel'
      AND channel_account_id='test_account_004' AND conversation_id='conversation-001';

    -- A completed batch may have a Guard-approved outbound intent still awaiting send.
    INSERT INTO crm_runtime.response_results(
        response_result_id,response_batch_id,business_id,channel,channel_account_id,
        conversation_id,result_status,response_text
    ) VALUES (
        v_response_result_id,v_active_batch_id,'SYNTHETIC_IDENTITY_004','test_channel',
        'test_account_004','conversation-001','guard_approved','synthetic response'
    );
    INSERT INTO crm_runtime.outbound_outbox(
        outbound_intent_id,business_id,channel,channel_account_id,conversation_id,
        response_result_id,send_idempotency_key,recipient_endpoint_id,message_payload
    ) VALUES (
        v_outbound_intent_id,'SYNTHETIC_IDENTITY_004','test_channel','test_account_004',
        'conversation-001',v_response_result_id,'identity-send-001','conversation-001',
        '{"text":"synthetic outbound"}'::jsonb
    );

    -- An in-flight provider attempt or an uncertain result must block revocation.
    UPDATE crm_runtime.outbound_outbox
    SET send_status='attempting',attempt_count=1,worker_id='identity-smoke-sender',
        claimed_at=pg_catalog.clock_timestamp(),attempted_at=pg_catalog.clock_timestamp()
    WHERE outbound_intent_id=v_outbound_intent_id;
    v_out:=crm_runtime.revoke_customer_identity(
        v_identity_id,'synthetic revoke during outbound attempt','synthetic:evidence-revoke-attempt',
        'synthetic:approval-revoke-attempt','identity-revoke-attempting-001'
    );
    IF v_out->>'outcome'<>'pending_work'
       OR (v_out->>'ambiguous_outbound_intents')::bigint<>1 THEN
        RAISE EXCEPTION 'Revocation must block while provider send is attempting; got %',v_out;
    END IF;

    UPDATE crm_runtime.outbound_outbox
    SET send_status='unknown',last_error_code='synthetic_ambiguous_provider_result'
    WHERE outbound_intent_id=v_outbound_intent_id;
    v_out:=crm_runtime.revoke_customer_identity(
        v_identity_id,'synthetic revoke during unknown outbound','synthetic:evidence-revoke-unknown',
        'synthetic:approval-revoke-unknown','identity-revoke-unknown-001'
    );
    IF v_out->>'outcome'<>'pending_work'
       OR (v_out->>'ambiguous_outbound_intents')::bigint<>1 THEN
        RAISE EXCEPTION 'Revocation must block while provider outcome is unknown; got %',v_out;
    END IF;

    -- Once no provider call is in flight, an unsent pending intent is safely cancelled.
    UPDATE crm_runtime.outbound_outbox
    SET send_status='pending',worker_id=NULL,claimed_at=NULL,attempted_at=NULL,
        last_error_code=NULL
    WHERE outbound_intent_id=v_outbound_intent_id;

    v_out:=crm_runtime.revoke_customer_identity(
        v_identity_id,'synthetic revocation','synthetic:evidence-revoke-001',
        'synthetic:approval-revoke-001','identity-revoke-001'
    );
    IF v_out->>'outcome'<>'revoked' OR (v_out->>'cancelled_outbound_intents')::bigint<>1 THEN
        RAISE EXCEPTION 'Revoke should cancel unsent outbound and then succeed; got %',v_out;
    END IF;
    SELECT send_status INTO v_outbox_status FROM crm_runtime.outbound_outbox WHERE outbound_intent_id=v_outbound_intent_id;
    IF v_outbox_status<>'cancelled' THEN
        RAISE EXCEPTION 'Unsent outbound intent must be cancelled before identity revocation; got %',v_outbox_status;
    END IF;
    v_out:=crm_runtime.revoke_customer_identity(
        v_identity_id,'synthetic revocation','synthetic:evidence-revoke-001',
        'synthetic:approval-revoke-001','identity-revoke-001'
    );
    IF v_out->>'outcome'<>'duplicate_noop' THEN
        RAISE EXCEPTION 'Exact revoke replay must be duplicate_noop; got %',v_out;
    END IF;

    -- The revoked historical row remains. Re-provisioning creates a new identity_id.
    v_out:=crm_runtime.provision_customer_identity(
        'SYNTHETIC_IDENTITY_004','test_channel','test_account_004',
        'platform-user-001','customer-002','synthetic:identity-source-002',
        'synthetic second provision','synthetic:evidence-002','synthetic:approval-002',
        'identity-provision-002'
    );
    IF v_out->>'outcome'<>'provisioned' THEN
        RAISE EXCEPTION 'New mapping after revocation should provision; got %',v_out;
    END IF;
    v_second_identity_id:=(v_out->>'identity_id')::uuid;
    IF v_second_identity_id=v_identity_id THEN
        RAISE EXCEPTION 'A rebind must never reuse the historical identity_id';
    END IF;

    v_out:=crm_runtime.verify_customer_identity(
        v_second_identity_id,'synthetic second verification','synthetic:evidence-verify-002',
        'synthetic:approval-verify-002','identity-verify-002'
    );
    IF v_out->>'outcome'<>'verified' THEN
        RAISE EXCEPTION 'Second mapping should verify; got %',v_out;
    END IF;

    -- A fresh inbound under the replacement mapping is processed and completed.
    v_out:=crm_runtime.accept_inbound_message(
        'SYNTHETIC_IDENTITY_004','test_channel','test_account_004',
        'identity-inbound-003','provider-event-003','provider-update-003',
        'provider-message-003',NULL,pg_catalog.clock_timestamp(),
        'conversation-001','platform-user-001',repeat('c',64),
        '{"text":"post-revoke message before second rebind"}'::jsonb,NULL
    );
    IF v_out->>'outcome'<>'accepted_new' THEN
        RAISE EXCEPTION 'New verified identity should accept a fresh inbound; got %',v_out;
    END IF;
    v_rebind_inbound_id:=(v_out->>'inbound_message_id')::uuid;
    UPDATE crm_runtime.inbound_messages
    SET processing_status='completed'
    WHERE inbound_message_id=v_rebind_inbound_id;
    UPDATE crm_runtime.conversation_state
    SET processed_sequence=received_sequence,pending_count=0,
        first_pending_at=NULL,last_pending_at=NULL,next_attempt_at=NULL,
        updated_at=pg_catalog.clock_timestamp()
    WHERE business_id='SYNTHETIC_IDENTITY_004' AND channel='test_channel'
      AND channel_account_id='test_account_004' AND conversation_id='conversation-001';

    INSERT INTO crm_runtime.response_batches(
        response_batch_id,business_id,channel,channel_account_id,conversation_id,
        first_sequence,last_sequence,batch_status,completed_at
    ) VALUES (
        v_rebind_batch_id,'SYNTHETIC_IDENTITY_004','test_channel','test_account_004',
        'conversation-001',3,3,'completed',pg_catalog.clock_timestamp()
    );
    INSERT INTO crm_runtime.response_results(
        response_result_id,response_batch_id,business_id,channel,channel_account_id,
        conversation_id,result_status,response_text
    ) VALUES (
        v_rebind_result_id,v_rebind_batch_id,'SYNTHETIC_IDENTITY_004','test_channel',
        'test_account_004','conversation-001','guard_approved','synthetic rebind response'
    );
    INSERT INTO crm_runtime.outbound_outbox(
        outbound_intent_id,business_id,channel,channel_account_id,conversation_id,
        response_result_id,send_idempotency_key,recipient_endpoint_id,message_payload
    ) VALUES (
        v_rebind_outbound_id,'SYNTHETIC_IDENTITY_004','test_channel','test_account_004',
        'conversation-001',v_rebind_result_id,'identity-send-rebind-001','conversation-001',
        '{"text":"synthetic response before identity rebind"}'::jsonb
    );

    v_out:=crm_runtime.rebind_customer_identity(
        v_second_identity_id,'customer-003','synthetic explicit customer rebind',
        'synthetic:evidence-rebind-001','synthetic:approval-rebind-001','identity-rebind-001'
    );
    IF v_out->>'outcome'<>'rebound'
       OR (v_out->>'cancelled_outbound_intents')::bigint<>1 THEN
        RAISE EXCEPTION 'Explicit rebind should cancel pending outbound and produce a new current identity; got %',v_out;
    END IF;
    SELECT send_status INTO v_outbox_status
    FROM crm_runtime.outbound_outbox WHERE outbound_intent_id=v_rebind_outbound_id;
    IF v_outbox_status<>'cancelled' THEN
        RAISE EXCEPTION 'Pending outbound must be cancelled before identity rebind; got %',v_outbox_status;
    END IF;
    v_final_identity_id:=(v_out->>'identity_id')::uuid;

    SELECT verification_status INTO v_status
    FROM crm_identity.customer_channel_identities WHERE identity_id=v_second_identity_id;
    IF v_status<>'superseded' THEN
        RAISE EXCEPTION 'Previous identity must remain as superseded history; got %',v_status;
    END IF;
    SELECT verification_status,customer_id INTO v_status,v_customer
    FROM crm_identity.customer_channel_identities WHERE identity_id=v_final_identity_id;
    IF v_status<>'verified' OR v_customer<>'customer-003' THEN
        RAISE EXCEPTION 'Replacement identity must be current and verified; status %, customer %',v_status,v_customer;
    END IF;

    -- Historical inbound retains the identity binding captured at acceptance.
    SELECT identity_id INTO v_history_identity
    FROM crm_runtime.inbound_messages WHERE inbound_message_id=v_inbound_id;
    IF v_history_identity IS DISTINCT FROM v_identity_id THEN
        RAISE EXCEPTION 'Historical inbound identity reference must not be rewritten';
    END IF;

    -- A separate candidate can be rejected with its own audit evidence.
    v_out:=crm_runtime.provision_customer_identity(
        'SYNTHETIC_IDENTITY_004','test_channel','test_account_004',
        'platform-user-002','customer-004','synthetic:identity-source-004',
        'synthetic reject candidate','synthetic:evidence-004','synthetic:approval-004',
        'identity-provision-004'
    );
    IF v_out->>'outcome'<>'provisioned' THEN
        RAISE EXCEPTION 'Reject fixture candidate did not provision; got %',v_out;
    END IF;

    -- The new open-candidate partial unique index is enforced independently of the API.
    BEGIN
        INSERT INTO crm_identity.customer_channel_identities(
            business_id,channel,channel_account_id,platform_user_id,customer_id,
            verification_status,source_reference
        ) VALUES (
            'SYNTHETIC_IDENTITY_004','test_channel','test_account_004',
            'platform-user-002','customer-duplicate-open','unverified',
            'synthetic:duplicate-open-candidate'
        );
        RAISE EXCEPTION 'Expected unique-index rejection for a second open identity candidate';
    EXCEPTION WHEN unique_violation THEN
        NULL;
    END;

    v_out:=crm_runtime.reject_customer_identity(
        (v_out->>'identity_id')::uuid,'synthetic rejection','synthetic:evidence-reject-004',
        'synthetic:approval-reject-004','identity-reject-004'
    );
    IF v_out->>'outcome'<>'rejected' THEN
        RAISE EXCEPTION 'Unverified candidate should be rejectable; got %',v_out;
    END IF;

    SELECT count(*) INTO v_count
    FROM crm_identity.customer_channel_identities
    WHERE business_id='SYNTHETIC_IDENTITY_004'
      AND channel='test_channel' AND channel_account_id='test_account_004'
      AND platform_user_id='platform-user-001' AND verification_status='verified';
    IF v_count<>1 THEN
        RAISE EXCEPTION 'Exactly one current verified mapping must exist; got %',v_count;
    END IF;

    -- The exact one-current-mapping index rejects a second active binding.
    BEGIN
        INSERT INTO crm_identity.customer_channel_identities(
            business_id,channel,channel_account_id,platform_user_id,customer_id,
            verification_status,verified_at,source_reference
        ) VALUES (
            'SYNTHETIC_IDENTITY_004','test_channel','test_account_004',
            'platform-user-001','customer-duplicate','verified',
            pg_catalog.clock_timestamp(),'synthetic:duplicate'
        );
        RAISE EXCEPTION 'Expected unique-index rejection for a second current mapping';
    EXCEPTION WHEN unique_violation THEN
        NULL;
    END;

    IF NOT pg_catalog.has_function_privilege(
        'crm_migrator',
        'crm_runtime.rebind_customer_identity(uuid,text,text,text,text,text)',
        'EXECUTE'
    ) THEN
        RAISE EXCEPTION 'crm_migrator must have EXECUTE on the audited rebind API';
    END IF;
    IF pg_catalog.has_function_privilege(
        'crm_runtime',
        'crm_runtime.rebind_customer_identity(uuid,text,text,text,text,text)',
        'EXECUTE'
    ) THEN
        RAISE EXCEPTION 'crm_runtime must not have EXECUTE on the operator rebind API';
    END IF;
    IF pg_catalog.has_table_privilege('crm_runtime','crm_identity.identity_operations','SELECT') THEN
        RAISE EXCEPTION 'crm_runtime must not have direct SELECT on identity audit table';
    END IF;

    SELECT count(*) INTO v_count
    FROM crm_identity.identity_operations
    WHERE business_id='SYNTHETIC_IDENTITY_004';
    IF v_count<7 THEN
        RAISE EXCEPTION 'Expected audited lifecycle operations; found %',v_count;
    END IF;
END;
$identity_smoke$;

ROLLBACK;

-- Verify in a separate read-only transaction that the rollback removed every synthetic fixture row.
BEGIN READ ONLY;
DO $cleanup$
DECLARE v_count bigint;
BEGIN
    IF to_regclass('crm_control.channel_accounts') IS NULL THEN
        RAISE EXCEPTION 'Phase 1 schemas are not installed';
    END IF;
    SELECT count(*) INTO v_count FROM crm_control.channel_accounts
    WHERE business_id='SYNTHETIC_IDENTITY_004';
    IF v_count<>0 THEN
        RAISE EXCEPTION 'Identity lifecycle smoke cleanup failed; found % synthetic account rows',v_count;
    END IF;
    SELECT count(*) INTO v_count FROM crm_control.business_registry
    WHERE business_id='SYNTHETIC_IDENTITY_004';
    IF v_count<>0 THEN
        RAISE EXCEPTION 'Identity lifecycle smoke cleanup failed; synthetic Business Registry row remains';
    END IF;
END;
$cleanup$;
COMMIT;
