-- Phase 1 additive identity lifecycle API
-- Migration 004: versioned customer-channel identity operations
-- Status: DESIGN DRAFT ONLY. Apply only in the approved disposable PostgreSQL 17 sandbox.
-- Requires migrations 001-003, an approved identity source, and explicit sandbox-write authorization.
-- Unknown participants remain in identity_review. No automatic or cross-channel identity merge.

BEGIN;
SET LOCAL ROLE crm_owner;

DO $preflight$
DECLARE v_duplicates bigint;
BEGIN
    SELECT count(*) INTO v_duplicates FROM (
        SELECT 1 FROM crm_identity.customer_channel_identities
        WHERE verification_status='verified'
        GROUP BY business_id,channel,channel_account_id,platform_user_id HAVING count(*)>1
    ) d;
    IF v_duplicates>0 THEN
        RAISE EXCEPTION USING ERRCODE='23505',
            MESSAGE='migration 004 blocked: multiple verified mappings exist for a provider participant scope';
    END IF;
    SELECT count(*) INTO v_duplicates FROM (
        SELECT 1 FROM crm_identity.customer_channel_identities
        WHERE verification_status IN ('unverified','review_required')
        GROUP BY business_id,channel,channel_account_id,platform_user_id HAVING count(*)>1
    ) d;
    IF v_duplicates>0 THEN
        RAISE EXCEPTION USING ERRCODE='23505',
            MESSAGE='migration 004 blocked: multiple open identity candidates exist for a provider participant scope';
    END IF;
END;
$preflight$;

ALTER TABLE crm_identity.customer_channel_identities
    DROP CONSTRAINT IF EXISTS customer_channel_identities_verification_status_check;

ALTER TABLE crm_identity.customer_channel_identities
    ADD COLUMN valid_from timestamptz,
    ADD COLUMN valid_until timestamptz,
    ADD COLUMN closed_at timestamptz,
    ADD COLUMN closure_reason text;

UPDATE crm_identity.customer_channel_identities
SET valid_from=coalesce(verified_at,created_at)
WHERE valid_from IS NULL;

ALTER TABLE crm_identity.customer_channel_identities
    ALTER COLUMN valid_from SET DEFAULT pg_catalog.clock_timestamp(),
    ALTER COLUMN valid_from SET NOT NULL,
    ADD CONSTRAINT customer_channel_identities_verification_status_check
      CHECK (verification_status IN ('unverified','verified','rejected','review_required','revoked','superseded')),
    ADD CONSTRAINT customer_channel_identities_lifecycle_check CHECK (
      (verification_status='verified' AND verified_at IS NOT NULL AND valid_until IS NULL AND closed_at IS NULL AND closure_reason IS NULL)
      OR
      (verification_status IN ('revoked','superseded') AND verified_at IS NOT NULL
       AND valid_until IS NOT NULL AND closed_at IS NOT NULL AND valid_until>=valid_from
       AND coalesce(btrim(closure_reason),'')<>'')
      OR
      (verification_status IN ('unverified','rejected','review_required') AND valid_until IS NULL
       AND closed_at IS NULL AND closure_reason IS NULL)
    );

CREATE UNIQUE INDEX customer_channel_identities_one_verified_per_participant
 ON crm_identity.customer_channel_identities(business_id,channel,channel_account_id,platform_user_id)
 WHERE verification_status='verified';
CREATE UNIQUE INDEX customer_channel_identities_one_open_candidate_per_participant
 ON crm_identity.customer_channel_identities(business_id,channel,channel_account_id,platform_user_id)
 WHERE verification_status IN ('unverified','review_required');
CREATE INDEX customer_channel_identities_customer_history
 ON crm_identity.customer_channel_identities(business_id,customer_id,valid_from DESC);

CREATE TABLE crm_identity.identity_operations (
 identity_operation_id uuid PRIMARY KEY DEFAULT pg_catalog.gen_random_uuid(),
 business_id text NOT NULL,
 channel text NOT NULL,
 channel_account_id text NOT NULL,
 identity_id uuid NOT NULL REFERENCES crm_identity.customer_channel_identities(identity_id),
 previous_identity_id uuid REFERENCES crm_identity.customer_channel_identities(identity_id),
 operation_type text NOT NULL CHECK(operation_type IN ('provisioned','verified','rejected','revoked','rebound')),
 previous_customer_id text,
 new_customer_id text,
 actor text NOT NULL,
 reason text NOT NULL CHECK(btrim(reason)<>''),
 evidence_reference text NOT NULL CHECK(btrim(evidence_reference)<>''),
 approval_reference text NOT NULL CHECK(btrim(approval_reference)<>''),
 idempotency_key text NOT NULL CHECK(btrim(idempotency_key)<>''),
 request_payload jsonb NOT NULL CHECK(pg_catalog.jsonb_typeof(request_payload)='object'),
 result_payload jsonb NOT NULL CHECK(pg_catalog.jsonb_typeof(result_payload)='object'),
 occurred_at timestamptz NOT NULL DEFAULT pg_catalog.clock_timestamp(),
 UNIQUE(business_id,idempotency_key),
 CHECK(business_id<>'' AND channel<>'' AND channel_account_id<>'')
);
CREATE INDEX identity_operations_scope_history
 ON crm_identity.identity_operations(business_id,channel,channel_account_id,identity_id,occurred_at DESC);

REVOKE ALL ON TABLE crm_identity.customer_channel_identities,crm_identity.identity_operations
 FROM PUBLIC,crm_runtime,crm_migrator;

-- Private helper: replay an operator action only when its complete request is identical.
CREATE OR REPLACE FUNCTION crm_runtime.identity_operation_replay(
 p_business_id text,p_idempotency_key text,p_request_payload jsonb
) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_identity,crm_runtime
AS $function$
DECLARE v_request jsonb; v_result jsonb;
BEGIN
 PERFORM pg_catalog.pg_advisory_xact_lock(
  pg_catalog.hashtextextended(p_business_id||chr(31)||p_idempotency_key,42)
 );
 SELECT io.request_payload,io.result_payload INTO v_request,v_result
 FROM crm_identity.identity_operations io
 WHERE io.business_id=p_business_id AND io.idempotency_key=p_idempotency_key
 FOR UPDATE;
 IF NOT FOUND THEN RETURN NULL; END IF;
 IF v_request=p_request_payload THEN
  RETURN v_result || pg_catalog.jsonb_build_object('outcome','duplicate_noop');
 END IF;
 RETURN pg_catalog.jsonb_build_object('outcome','idempotency_conflict');
END;
$function$;

CREATE OR REPLACE FUNCTION crm_runtime.write_identity_operation(
 p_business_id text,p_channel text,p_channel_account_id text,p_identity_id uuid,
 p_previous_identity_id uuid,p_operation_type text,p_previous_customer_id text,
 p_new_customer_id text,p_reason text,p_evidence_reference text,p_approval_reference text,
 p_idempotency_key text,p_request_payload jsonb,p_result_payload jsonb
) RETURNS void
LANGUAGE sql SECURITY DEFINER
SET search_path=pg_catalog,crm_identity
AS $function$
 INSERT INTO crm_identity.identity_operations(
  business_id,channel,channel_account_id,identity_id,previous_identity_id,operation_type,
  previous_customer_id,new_customer_id,actor,reason,evidence_reference,approval_reference,
  idempotency_key,request_payload,result_payload
 ) VALUES (
  p_business_id,p_channel,p_channel_account_id,p_identity_id,p_previous_identity_id,p_operation_type,
  p_previous_customer_id,p_new_customer_id,session_user,p_reason,p_evidence_reference,p_approval_reference,
  p_idempotency_key,p_request_payload,p_result_payload
 );
$function$;

-- Private helper. Lock order is conversation -> inbound -> identity, matching the worker.
CREATE OR REPLACE FUNCTION crm_runtime.identity_pending_work_state(p_identity_id uuid)
RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_identity,crm_runtime
AS $function$
DECLARE v_identity crm_identity.customer_channel_identities%ROWTYPE; v_pending bigint; v_active bigint;
BEGIN
 SELECT ci.* INTO v_identity FROM crm_identity.customer_channel_identities ci WHERE ci.identity_id=p_identity_id;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','identity_not_found'); END IF;

 PERFORM cs.business_id
 FROM crm_runtime.conversation_state cs
 WHERE cs.business_id=v_identity.business_id AND cs.channel=v_identity.channel
  AND cs.channel_account_id=v_identity.channel_account_id
  AND EXISTS (
   SELECT 1 FROM crm_runtime.inbound_messages im
   WHERE im.business_id=cs.business_id AND im.channel=cs.channel
    AND im.channel_account_id=cs.channel_account_id
    AND im.conversation_id=cs.conversation_id AND im.identity_id=p_identity_id
  )
 ORDER BY cs.conversation_id
 FOR UPDATE OF cs;

 PERFORM im.inbound_message_id
 FROM crm_runtime.inbound_messages im
 WHERE im.business_id=v_identity.business_id AND im.channel=v_identity.channel
  AND im.channel_account_id=v_identity.channel_account_id AND im.identity_id=p_identity_id
 ORDER BY im.inbound_message_id
 FOR UPDATE OF im;

 SELECT count(*) INTO v_active FROM crm_runtime.conversation_state cs
 WHERE cs.business_id=v_identity.business_id AND cs.channel=v_identity.channel
  AND cs.channel_account_id=v_identity.channel_account_id AND cs.active_batch_id IS NOT NULL
  AND EXISTS (
   SELECT 1 FROM crm_runtime.inbound_messages im
   WHERE im.business_id=cs.business_id AND im.channel=cs.channel
    AND im.channel_account_id=cs.channel_account_id
    AND im.conversation_id=cs.conversation_id AND im.identity_id=p_identity_id
  );
 SELECT count(*) INTO v_pending FROM crm_runtime.inbound_messages im
 WHERE im.identity_id=p_identity_id
  AND im.processing_status IN ('accepted','queued','claimed','processing','retry','dead_letter','review_required');

 RETURN pg_catalog.jsonb_build_object(
  'outcome',CASE WHEN v_active>0 OR v_pending>0 THEN 'pending_work' ELSE 'clear' END,
  'active_conversations',v_active,'pending_messages',v_pending
 );
END;
$function$;

-- Provisioning creates an unverified candidate; verification is a separate operator action.
CREATE OR REPLACE FUNCTION crm_runtime.provision_customer_identity(
 p_business_id text,p_channel text,p_channel_account_id text,p_platform_user_id text,
 p_customer_id text,p_source_reference text,p_reason text,p_evidence_reference text,
 p_approval_reference text,p_idempotency_key text
) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control,crm_identity,crm_runtime
AS $function$
DECLARE
 v_existing crm_identity.customer_channel_identities%ROWTYPE;
 v_identity_id uuid; v_request jsonb; v_result jsonb; v_replay jsonb;
BEGIN
 IF coalesce(btrim(p_business_id),'')='' OR coalesce(btrim(p_channel),'')=''
  OR coalesce(btrim(p_channel_account_id),'')='' OR coalesce(btrim(p_platform_user_id),'')=''
  OR coalesce(btrim(p_customer_id),'')='' OR coalesce(btrim(p_source_reference),'')=''
  OR coalesce(btrim(p_reason),'')='' OR coalesce(btrim(p_evidence_reference),'')=''
  OR coalesce(btrim(p_approval_reference),'')='' OR coalesce(btrim(p_idempotency_key),'')='' THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='identity provision fields and audit references are required';
 END IF;
 PERFORM 1 FROM crm_control.channel_accounts ca
 WHERE ca.business_id=p_business_id AND ca.channel=p_channel AND ca.channel_account_id=p_channel_account_id
  AND ca.verification_status='verified' FOR SHARE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','channel_account_unverified'); END IF;

 PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(
  p_business_id||chr(31)||p_channel||chr(31)||p_channel_account_id||chr(31)||p_platform_user_id,41
 ));
 v_request:=pg_catalog.jsonb_build_object(
  'operation','provisioned','business_id',p_business_id,'channel',p_channel,
  'channel_account_id',p_channel_account_id,'platform_user_id',p_platform_user_id,
  'customer_id',p_customer_id,'source_reference',p_source_reference,'reason',p_reason,
  'evidence_reference',p_evidence_reference,'approval_reference',p_approval_reference
 );
 v_replay:=crm_runtime.identity_operation_replay(p_business_id,p_idempotency_key,v_request);
 IF v_replay IS NOT NULL THEN RETURN v_replay; END IF;

 SELECT ci.* INTO v_existing FROM crm_identity.customer_channel_identities ci
 WHERE ci.business_id=p_business_id AND ci.channel=p_channel
  AND ci.channel_account_id=p_channel_account_id AND ci.platform_user_id=p_platform_user_id
  AND ci.verification_status='verified' FOR SHARE;
 IF FOUND THEN
  RETURN pg_catalog.jsonb_build_object(
   'outcome',CASE WHEN v_existing.customer_id=p_customer_id THEN 'already_verified' ELSE 'review_required' END,
   'identity_id',v_existing.identity_id,'customer_id',v_existing.customer_id
  );
 END IF;

 SELECT ci.* INTO v_existing FROM crm_identity.customer_channel_identities ci
 WHERE ci.business_id=p_business_id AND ci.channel=p_channel
  AND ci.channel_account_id=p_channel_account_id AND ci.platform_user_id=p_platform_user_id
  AND ci.verification_status IN ('unverified','review_required') FOR UPDATE;
 IF FOUND THEN
  RETURN pg_catalog.jsonb_build_object(
   'outcome',CASE WHEN v_existing.customer_id=p_customer_id THEN 'candidate_already_exists' ELSE 'review_required' END,
   'identity_id',v_existing.identity_id,'customer_id',v_existing.customer_id
  );
 END IF;

 v_identity_id:=pg_catalog.gen_random_uuid();
 INSERT INTO crm_identity.customer_channel_identities(
  identity_id,business_id,channel,channel_account_id,platform_user_id,customer_id,
  verification_status,source_reference,valid_from
 ) VALUES (
  v_identity_id,p_business_id,p_channel,p_channel_account_id,p_platform_user_id,
  p_customer_id,'unverified',p_source_reference,pg_catalog.clock_timestamp()
 );
 v_result:=pg_catalog.jsonb_build_object(
  'outcome','provisioned','identity_id',v_identity_id,'customer_id',p_customer_id,
  'verification_status','unverified'
 );
 PERFORM crm_runtime.write_identity_operation(
  p_business_id,p_channel,p_channel_account_id,v_identity_id,NULL,'provisioned',NULL,p_customer_id,
  p_reason,p_evidence_reference,p_approval_reference,p_idempotency_key,v_request,v_result
 );
 RETURN v_result;
END;
$function$;

CREATE OR REPLACE FUNCTION crm_runtime.verify_customer_identity(
 p_identity_id uuid,p_reason text,p_evidence_reference text,p_approval_reference text,p_idempotency_key text
) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control,crm_identity,crm_runtime
AS $function$
DECLARE v_identity crm_identity.customer_channel_identities%ROWTYPE;
 v_current_id uuid; v_request jsonb; v_result jsonb; v_replay jsonb;
BEGIN
 IF p_identity_id IS NULL OR coalesce(btrim(p_reason),'')='' OR coalesce(btrim(p_evidence_reference),'')=''
  OR coalesce(btrim(p_approval_reference),'')='' OR coalesce(btrim(p_idempotency_key),'')='' THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='identity verification audit fields are required';
 END IF;
 SELECT ci.* INTO v_identity FROM crm_identity.customer_channel_identities ci WHERE ci.identity_id=p_identity_id;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','identity_not_found'); END IF;
 PERFORM 1 FROM crm_control.channel_accounts ca
 WHERE ca.business_id=v_identity.business_id AND ca.channel=v_identity.channel
  AND ca.channel_account_id=v_identity.channel_account_id AND ca.verification_status='verified' FOR SHARE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','channel_account_unverified'); END IF;

 PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(
  v_identity.business_id||chr(31)||v_identity.channel||chr(31)||
  v_identity.channel_account_id||chr(31)||v_identity.platform_user_id,41
 ));
 v_request:=pg_catalog.jsonb_build_object(
  'operation','verified','identity_id',p_identity_id,'reason',p_reason,
  'evidence_reference',p_evidence_reference,'approval_reference',p_approval_reference
 );
 v_replay:=crm_runtime.identity_operation_replay(v_identity.business_id,p_idempotency_key,v_request);
 IF v_replay IS NOT NULL THEN RETURN v_replay; END IF;

 SELECT ci.* INTO v_identity FROM crm_identity.customer_channel_identities ci
 WHERE ci.identity_id=p_identity_id FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','identity_not_found'); END IF;
 IF v_identity.verification_status='verified' THEN RETURN pg_catalog.jsonb_build_object('outcome','already_verified'); END IF;
 IF v_identity.verification_status NOT IN ('unverified','review_required') THEN
  RETURN pg_catalog.jsonb_build_object('outcome','not_verifiable','verification_status',v_identity.verification_status);
 END IF;
 SELECT ci.identity_id INTO v_current_id FROM crm_identity.customer_channel_identities ci
 WHERE ci.business_id=v_identity.business_id AND ci.channel=v_identity.channel
  AND ci.channel_account_id=v_identity.channel_account_id AND ci.platform_user_id=v_identity.platform_user_id
  AND ci.verification_status='verified' AND ci.identity_id<>p_identity_id;
 IF FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','review_required','current_identity_id',v_current_id); END IF;

 UPDATE crm_identity.customer_channel_identities
 SET verification_status='verified',verified_at=pg_catalog.clock_timestamp(),
  valid_from=pg_catalog.clock_timestamp(),valid_until=NULL,closed_at=NULL,closure_reason=NULL,
  source_reference=p_evidence_reference,updated_at=pg_catalog.clock_timestamp()
 WHERE identity_id=p_identity_id;
 v_result:=pg_catalog.jsonb_build_object('outcome','verified','identity_id',p_identity_id,'customer_id',v_identity.customer_id);
 PERFORM crm_runtime.write_identity_operation(
  v_identity.business_id,v_identity.channel,v_identity.channel_account_id,p_identity_id,NULL,'verified',
  NULL,v_identity.customer_id,p_reason,p_evidence_reference,p_approval_reference,p_idempotency_key,v_request,v_result
 );
 RETURN v_result;
END;
$function$;

CREATE OR REPLACE FUNCTION crm_runtime.reject_customer_identity(
 p_identity_id uuid,p_reason text,p_evidence_reference text,p_approval_reference text,p_idempotency_key text
) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control,crm_identity,crm_runtime
AS $function$
DECLARE v_identity crm_identity.customer_channel_identities%ROWTYPE;
 v_request jsonb; v_result jsonb; v_replay jsonb;
BEGIN
 IF p_identity_id IS NULL OR coalesce(btrim(p_reason),'')='' OR coalesce(btrim(p_evidence_reference),'')=''
  OR coalesce(btrim(p_approval_reference),'')='' OR coalesce(btrim(p_idempotency_key),'')='' THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='identity rejection audit fields are required';
 END IF;
 SELECT ci.* INTO v_identity FROM crm_identity.customer_channel_identities ci WHERE ci.identity_id=p_identity_id;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','identity_not_found'); END IF;
 PERFORM 1 FROM crm_control.channel_accounts ca
 WHERE ca.business_id=v_identity.business_id AND ca.channel=v_identity.channel
  AND ca.channel_account_id=v_identity.channel_account_id AND ca.verification_status='verified' FOR SHARE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','channel_account_unverified'); END IF;
 PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(
  v_identity.business_id||chr(31)||v_identity.channel||chr(31)||
  v_identity.channel_account_id||chr(31)||v_identity.platform_user_id,41
 ));
 v_request:=pg_catalog.jsonb_build_object(
  'operation','rejected','identity_id',p_identity_id,'reason',p_reason,
  'evidence_reference',p_evidence_reference,'approval_reference',p_approval_reference
 );
 v_replay:=crm_runtime.identity_operation_replay(v_identity.business_id,p_idempotency_key,v_request);
 IF v_replay IS NOT NULL THEN RETURN v_replay; END IF;
 SELECT ci.* INTO v_identity FROM crm_identity.customer_channel_identities ci WHERE ci.identity_id=p_identity_id FOR UPDATE;
 IF NOT FOUND OR v_identity.verification_status NOT IN ('unverified','review_required') THEN
  RETURN pg_catalog.jsonb_build_object('outcome','not_rejectable');
 END IF;
 UPDATE crm_identity.customer_channel_identities
 SET verification_status='rejected',source_reference=p_evidence_reference,updated_at=pg_catalog.clock_timestamp()
 WHERE identity_id=p_identity_id;
 v_result:=pg_catalog.jsonb_build_object('outcome','rejected','identity_id',p_identity_id);
 PERFORM crm_runtime.write_identity_operation(
  v_identity.business_id,v_identity.channel,v_identity.channel_account_id,p_identity_id,NULL,'rejected',
  v_identity.customer_id,NULL,p_reason,p_evidence_reference,p_approval_reference,p_idempotency_key,v_request,v_result
 );
 RETURN v_result;
END;
$function$;

CREATE OR REPLACE FUNCTION crm_runtime.revoke_customer_identity(
 p_identity_id uuid,p_reason text,p_evidence_reference text,p_approval_reference text,p_idempotency_key text
) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control,crm_identity,crm_runtime
AS $function$
DECLARE v_identity crm_identity.customer_channel_identities%ROWTYPE;
 v_request jsonb; v_result jsonb; v_replay jsonb; v_pending jsonb; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 IF p_identity_id IS NULL OR coalesce(btrim(p_reason),'')='' OR coalesce(btrim(p_evidence_reference),'')=''
  OR coalesce(btrim(p_approval_reference),'')='' OR coalesce(btrim(p_idempotency_key),'')='' THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='identity revocation audit fields are required';
 END IF;
 SELECT ci.* INTO v_identity FROM crm_identity.customer_channel_identities ci WHERE ci.identity_id=p_identity_id;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','identity_not_found'); END IF;
 PERFORM 1 FROM crm_control.channel_accounts ca
 WHERE ca.business_id=v_identity.business_id AND ca.channel=v_identity.channel
  AND ca.channel_account_id=v_identity.channel_account_id AND ca.verification_status='verified' FOR SHARE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','channel_account_unverified'); END IF;
 PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(
  v_identity.business_id||chr(31)||v_identity.channel||chr(31)||
  v_identity.channel_account_id||chr(31)||v_identity.platform_user_id,41
 ));
 v_request:=pg_catalog.jsonb_build_object(
  'operation','revoked','identity_id',p_identity_id,'reason',p_reason,
  'evidence_reference',p_evidence_reference,'approval_reference',p_approval_reference
 );
 v_replay:=crm_runtime.identity_operation_replay(v_identity.business_id,p_idempotency_key,v_request);
 IF v_replay IS NOT NULL THEN RETURN v_replay; END IF;

 v_pending:=crm_runtime.identity_pending_work_state(p_identity_id);
 IF v_pending->>'outcome'<>'clear' THEN RETURN v_pending; END IF;

 SELECT ci.* INTO v_identity FROM crm_identity.customer_channel_identities ci
 WHERE ci.identity_id=p_identity_id FOR UPDATE;
 IF NOT FOUND OR v_identity.verification_status<>'verified' THEN
  RETURN pg_catalog.jsonb_build_object('outcome','not_currently_verified');
 END IF;
 UPDATE crm_identity.customer_channel_identities
 SET verification_status='revoked',valid_until=v_now,closed_at=v_now,
  closure_reason=p_reason,updated_at=v_now
 WHERE identity_id=p_identity_id;
 v_result:=pg_catalog.jsonb_build_object('outcome','revoked','identity_id',p_identity_id);
 PERFORM crm_runtime.write_identity_operation(
  v_identity.business_id,v_identity.channel,v_identity.channel_account_id,p_identity_id,NULL,'revoked',
  v_identity.customer_id,NULL,p_reason,p_evidence_reference,p_approval_reference,p_idempotency_key,v_request,v_result
 );
 RETURN v_result;
END;
$function$;

CREATE OR REPLACE FUNCTION crm_runtime.rebind_customer_identity(
 p_identity_id uuid,p_new_customer_id text,p_reason text,
 p_evidence_reference text,p_approval_reference text,p_idempotency_key text
) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control,crm_identity,crm_runtime
AS $function$
DECLARE v_identity crm_identity.customer_channel_identities%ROWTYPE;
 v_request jsonb; v_result jsonb; v_replay jsonb; v_pending jsonb;
 v_new_identity_id uuid; v_now timestamptz:=pg_catalog.clock_timestamp();
BEGIN
 IF p_identity_id IS NULL OR coalesce(btrim(p_new_customer_id),'')=''
  OR coalesce(btrim(p_reason),'')='' OR coalesce(btrim(p_evidence_reference),'')=''
  OR coalesce(btrim(p_approval_reference),'')='' OR coalesce(btrim(p_idempotency_key),'')='' THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='identity rebind fields and audit references are required';
 END IF;
 SELECT ci.* INTO v_identity FROM crm_identity.customer_channel_identities ci WHERE ci.identity_id=p_identity_id;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','identity_not_found'); END IF;
 PERFORM 1 FROM crm_control.channel_accounts ca
 WHERE ca.business_id=v_identity.business_id AND ca.channel=v_identity.channel
  AND ca.channel_account_id=v_identity.channel_account_id AND ca.verification_status='verified' FOR SHARE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','channel_account_unverified'); END IF;
 PERFORM pg_catalog.pg_advisory_xact_lock(pg_catalog.hashtextextended(
  v_identity.business_id||chr(31)||v_identity.channel||chr(31)||
  v_identity.channel_account_id||chr(31)||v_identity.platform_user_id,41
 ));
 v_request:=pg_catalog.jsonb_build_object(
  'operation','rebound','identity_id',p_identity_id,'new_customer_id',p_new_customer_id,
  'reason',p_reason,'evidence_reference',p_evidence_reference,'approval_reference',p_approval_reference
 );
 v_replay:=crm_runtime.identity_operation_replay(v_identity.business_id,p_idempotency_key,v_request);
 IF v_replay IS NOT NULL THEN RETURN v_replay; END IF;
 IF p_new_customer_id=v_identity.customer_id THEN RETURN pg_catalog.jsonb_build_object('outcome','same_customer_noop'); END IF;

 v_pending:=crm_runtime.identity_pending_work_state(p_identity_id);
 IF v_pending->>'outcome'<>'clear' THEN RETURN v_pending; END IF;
 SELECT ci.* INTO v_identity FROM crm_identity.customer_channel_identities ci
 WHERE ci.identity_id=p_identity_id FOR UPDATE;
 IF NOT FOUND OR v_identity.verification_status<>'verified' THEN
  RETURN pg_catalog.jsonb_build_object('outcome','not_currently_verified');
 END IF;

 UPDATE crm_identity.customer_channel_identities
 SET verification_status='superseded',valid_until=v_now,closed_at=v_now,
  closure_reason=p_reason,updated_at=v_now
 WHERE identity_id=p_identity_id;
 v_new_identity_id:=pg_catalog.gen_random_uuid();
 INSERT INTO crm_identity.customer_channel_identities(
  identity_id,business_id,channel,channel_account_id,platform_user_id,customer_id,
  verification_status,verified_at,source_reference,valid_from
 ) VALUES (
  v_new_identity_id,v_identity.business_id,v_identity.channel,v_identity.channel_account_id,
  v_identity.platform_user_id,p_new_customer_id,'verified',v_now,p_evidence_reference,v_now
 );
 v_result:=pg_catalog.jsonb_build_object(
  'outcome','rebound','previous_identity_id',p_identity_id,'identity_id',v_new_identity_id,
  'previous_customer_id',v_identity.customer_id,'customer_id',p_new_customer_id
 );
 PERFORM crm_runtime.write_identity_operation(
  v_identity.business_id,v_identity.channel,v_identity.channel_account_id,v_new_identity_id,p_identity_id,
  'rebound',v_identity.customer_id,p_new_customer_id,p_reason,p_evidence_reference,
  p_approval_reference,p_idempotency_key,v_request,v_result
 );
 RETURN v_result;
END;
$function$;

-- Return a bounded list of unresolved inbox IDs after verification. Existing resolve_inbound_identity(uuid)
-- performs the actual attachment under its own account/conversation/inbound fencing checks.
CREATE OR REPLACE FUNCTION crm_runtime.list_identity_review_inbounds(p_identity_id uuid,p_max_messages integer)
RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_identity,crm_runtime
AS $function$
DECLARE v_identity crm_identity.customer_channel_identities%ROWTYPE; v_ids jsonb;
BEGIN
 IF p_identity_id IS NULL OR p_max_messages IS NULL OR p_max_messages NOT BETWEEN 1 AND 100 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='identity ID and max_messages between 1 and 100 are required';
 END IF;
 SELECT ci.* INTO v_identity FROM crm_identity.customer_channel_identities ci
 WHERE ci.identity_id=p_identity_id AND ci.verification_status='verified';
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','identity_not_currently_verified'); END IF;

 SELECT coalesce(pg_catalog.jsonb_agg(q.inbound_message_id ORDER BY q.conversation_id,q.received_sequence),'[]'::jsonb)
 INTO v_ids
 FROM (
  SELECT im.inbound_message_id,im.conversation_id,im.received_sequence
  FROM crm_runtime.inbound_messages im
  JOIN crm_runtime.conversation_state cs
   ON cs.business_id=im.business_id AND cs.channel=im.channel
   AND cs.channel_account_id=im.channel_account_id AND cs.conversation_id=im.conversation_id
  WHERE im.business_id=v_identity.business_id AND im.channel=v_identity.channel
   AND im.channel_account_id=v_identity.channel_account_id
   AND im.platform_user_id=v_identity.platform_user_id
   AND im.identity_status='identity_review' AND im.processing_status='identity_review'
   AND cs.active_batch_id IS NULL
   AND EXISTS (
    SELECT 1 FROM crm_control.channel_accounts ca
    WHERE ca.business_id=v_identity.business_id AND ca.channel=v_identity.channel
     AND ca.channel_account_id=v_identity.channel_account_id
     AND ca.enabled=true AND ca.verification_status='verified'
   )
  ORDER BY im.conversation_id,im.received_sequence
  LIMIT p_max_messages
 ) q;
 RETURN pg_catalog.jsonb_build_object(
  'outcome','listed','identity_id',p_identity_id,'inbound_message_ids',v_ids,
  'count',pg_catalog.jsonb_array_length(v_ids)
 );
END;
$function$;

-- Replace migration 002's accept function without changing its public signature or result contract.
-- The conversation row is now locked before the current identity row, avoiding ingress/operator deadlock.
-- Phase 1 atomic PostgreSQL runtime API
-- Migration: 002_phase1_atomic_runtime_functions
-- Status: DESIGN DRAFT ONLY. DO NOT APPLY.
-- Requires migration 001 and pre-provisioned non-login crm_owner plus least-privilege crm_runtime.
-- crm_migrator must be permitted to SET ROLE crm_owner. No roles or credentials are created here.
-- All writes are performed by SECURITY DEFINER functions; n8n does not write tables directly.

BEGIN;
SET LOCAL ROLE crm_owner;
ALTER DEFAULT PRIVILEGES FOR ROLE crm_owner IN SCHEMA crm_runtime REVOKE EXECUTE ON FUNCTIONS FROM PUBLIC;

CREATE OR REPLACE FUNCTION crm_runtime.accept_inbound_message(
    p_business_id text,
    p_channel text,
    p_channel_account_id text,
    p_idempotency_key text,
    p_provider_event_key text,
    p_provider_update_id text,
    p_provider_message_id text,
    p_provider_order_key text,
    p_provider_event_at timestamptz,
    p_conversation_id text,
    p_platform_user_id text,
    p_payload_sha256 text,
    p_canonical_payload jsonb,
    p_payload_reference text
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, crm_control, crm_identity, crm_runtime
AS $function$
DECLARE
    v_existing record;
    v_customer_id text;
    v_identity_id uuid;
    v_identity_status text;
    v_inbound_id uuid;
    v_sequence bigint;
    v_conflict_type text;
    v_conflicting_identity jsonb;
    v_quiet_ms integer;
    v_max_wait_ms integer;
    v_account_enabled boolean;
    v_now timestamptz := pg_catalog.clock_timestamp();
BEGIN
    IF coalesce(btrim(p_business_id), '') = ''
       OR coalesce(btrim(p_channel), '') = ''
       OR coalesce(btrim(p_channel_account_id), '') = ''
       OR coalesce(btrim(p_idempotency_key), '') = ''
       OR coalesce(btrim(p_conversation_id), '') = ''
       OR coalesce(btrim(p_platform_user_id), '') = '' THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'required inbound scope/key fields are missing';
    END IF;
    IF p_payload_sha256 IS NULL OR p_payload_sha256 !~ '^[0-9a-f]{64}$'
       OR p_canonical_payload IS NULL OR jsonb_typeof(p_canonical_payload) <> 'object' THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'invalid payload fingerprint or canonical payload';
    END IF;

    SELECT ca.debounce_quiet_ms, ca.debounce_max_wait_ms, ca.enabled
    INTO v_quiet_ms, v_max_wait_ms, v_account_enabled
    FROM crm_control.channel_accounts AS ca
    WHERE ca.business_id = p_business_id
      AND ca.channel = p_channel
      AND ca.channel_account_id = p_channel_account_id
      AND ca.verification_status = 'verified'
    FOR SHARE;
    IF NOT FOUND THEN
        RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'channel account is not trusted, verified and enabled';
    END IF;

    PERFORM pg_catalog.pg_advisory_xact_lock(
        pg_catalog.hashtextextended(
            p_business_id || chr(31) || p_channel || chr(31) ||
            p_channel_account_id || chr(31) || p_idempotency_key, 0
        )
    );

    SELECT im.inbound_message_id, im.payload_sha256, im.conversation_id,
           im.platform_user_id, im.received_sequence, im.identity_status,
           im.provider_event_key, im.provider_update_id, im.provider_message_id,
           im.provider_order_key, im.provider_event_at
    INTO v_existing
    FROM crm_runtime.inbound_messages AS im
    WHERE im.business_id = p_business_id
      AND im.channel = p_channel
      AND im.channel_account_id = p_channel_account_id
      AND im.idempotency_key = p_idempotency_key
    FOR UPDATE;

    IF FOUND THEN
        IF v_existing.payload_sha256 = p_payload_sha256
           AND v_existing.conversation_id = p_conversation_id
           AND v_existing.platform_user_id = p_platform_user_id
           AND v_existing.provider_event_key IS NOT DISTINCT FROM p_provider_event_key
           AND v_existing.provider_update_id IS NOT DISTINCT FROM p_provider_update_id
           AND v_existing.provider_message_id IS NOT DISTINCT FROM p_provider_message_id
           AND v_existing.provider_order_key IS NOT DISTINCT FROM p_provider_order_key
           AND v_existing.provider_event_at IS NOT DISTINCT FROM p_provider_event_at THEN
            RETURN pg_catalog.jsonb_build_object(
                'outcome', 'duplicate_noop',
                'inbound_message_id', v_existing.inbound_message_id,
                'received_sequence', v_existing.received_sequence,
                'identity_status', v_existing.identity_status
            );
        END IF;

        v_conflict_type := CASE
            WHEN v_existing.conversation_id IS DISTINCT FROM p_conversation_id
              OR v_existing.platform_user_id IS DISTINCT FROM p_platform_user_id
            THEN 'trusted_identity_mismatch'
            WHEN v_existing.provider_event_key IS DISTINCT FROM p_provider_event_key
              OR v_existing.provider_update_id IS DISTINCT FROM p_provider_update_id
              OR v_existing.provider_message_id IS DISTINCT FROM p_provider_message_id
              OR v_existing.provider_order_key IS DISTINCT FROM p_provider_order_key
              OR v_existing.provider_event_at IS DISTINCT FROM p_provider_event_at
            THEN 'provider_key_collision'
            ELSE 'payload_hash_mismatch'
        END;
        v_conflicting_identity := pg_catalog.jsonb_build_object(
            'conversation_id', p_conversation_id,
            'platform_user_id', p_platform_user_id,
            'provider_event_key', p_provider_event_key,
            'provider_update_id', p_provider_update_id,
            'provider_message_id', p_provider_message_id,
            'provider_order_key', p_provider_order_key,
            'provider_event_at', p_provider_event_at
        );

        INSERT INTO crm_runtime.inbound_conflicts AS current_conflict (
            inbound_conflict_id, inbound_message_id, conflicting_payload_sha256,
            conflict_type, conflicting_identity, diagnostic
        )
        VALUES (
            pg_catalog.gen_random_uuid(), v_existing.inbound_message_id, p_payload_sha256,
            v_conflict_type, v_conflicting_identity,
            pg_catalog.jsonb_build_object('source', 'accept_inbound_message')
        )
        ON CONFLICT (
            inbound_message_id, conflicting_payload_sha256, conflict_type, conflicting_identity
        )
        DO UPDATE SET
            last_seen_at = pg_catalog.clock_timestamp(),
            occurrence_count = current_conflict.occurrence_count + 1;

        RETURN pg_catalog.jsonb_build_object(
            'outcome', 'review_required',
            'inbound_message_id', v_existing.inbound_message_id,
            'received_sequence', v_existing.received_sequence,
            'conflict_type', v_conflict_type
        );
    END IF;

    -- A previously accepted delivery remains idempotently acknowledgeable after account
    -- disablement. Disablement blocks only creation of a new inbox event.
    IF NOT v_account_enabled THEN
        RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'channel account is disabled for new inbound events';
    END IF;

    INSERT INTO crm_runtime.conversation_state (
        business_id, channel, channel_account_id, conversation_id
    )
    VALUES (p_business_id, p_channel, p_channel_account_id, p_conversation_id)
    ON CONFLICT (business_id, channel, channel_account_id, conversation_id) DO NOTHING;

    -- Global lock order: account -> conversation -> identity -> new inbox row.
    -- This aligns ingress with worker commits and privileged identity revocation/rebind.
    PERFORM 1
    FROM crm_runtime.conversation_state AS cs
    WHERE cs.business_id = p_business_id
      AND cs.channel = p_channel
      AND cs.channel_account_id = p_channel_account_id
      AND cs.conversation_id = p_conversation_id
    FOR UPDATE;

    SELECT ci.identity_id, ci.customer_id
    INTO v_identity_id, v_customer_id
    FROM crm_identity.customer_channel_identities AS ci
    WHERE ci.business_id = p_business_id
      AND ci.channel = p_channel
      AND ci.channel_account_id = p_channel_account_id
      AND ci.platform_user_id = p_platform_user_id
      AND ci.verification_status = 'verified'
    FOR SHARE;

    IF FOUND THEN
        v_identity_status := 'verified';
    ELSE
        v_identity_id := NULL;
        v_customer_id := NULL;
        v_identity_status := 'identity_review';
    END IF;

    UPDATE crm_runtime.conversation_state AS cs
    SET received_sequence = cs.received_sequence + 1,
        pending_count = cs.pending_count + CASE WHEN v_customer_id IS NULL THEN 0 ELSE 1 END,
        first_pending_at = CASE
            WHEN v_customer_id IS NULL THEN cs.first_pending_at
            ELSE coalesce(cs.first_pending_at, v_now)
        END,
        last_pending_at = CASE
            WHEN v_customer_id IS NULL THEN cs.last_pending_at
            ELSE v_now
        END,
        next_attempt_at = CASE
            WHEN v_customer_id IS NULL THEN cs.next_attempt_at
            ELSE least(
                v_now + pg_catalog.make_interval(secs => v_quiet_ms::double precision / 1000.0),
                coalesce(cs.first_pending_at, v_now)
                    + pg_catalog.make_interval(secs => v_max_wait_ms::double precision / 1000.0)
            )
        END,
        row_version = cs.row_version + 1,
        updated_at = v_now
    WHERE cs.business_id = p_business_id
      AND cs.channel = p_channel
      AND cs.channel_account_id = p_channel_account_id
      AND cs.conversation_id = p_conversation_id
    RETURNING cs.received_sequence INTO v_sequence;

    v_inbound_id := pg_catalog.gen_random_uuid();
    INSERT INTO crm_runtime.inbound_messages (
        inbound_message_id, business_id, channel, channel_account_id,
        idempotency_key, provider_event_key, provider_update_id,
        provider_message_id, provider_order_key, provider_event_at,
        conversation_id, platform_user_id, identity_id, customer_id, identity_status,
        received_sequence, payload_sha256, canonical_payload,
        payload_reference, processing_status
    )
    VALUES (
        v_inbound_id, p_business_id, p_channel, p_channel_account_id,
        p_idempotency_key, p_provider_event_key, p_provider_update_id,
        p_provider_message_id, p_provider_order_key, p_provider_event_at,
        p_conversation_id, p_platform_user_id, v_identity_id, v_customer_id, v_identity_status,
        v_sequence, p_payload_sha256, p_canonical_payload,
        p_payload_reference,
        CASE WHEN v_customer_id IS NULL THEN 'identity_review' ELSE 'queued' END
    );

    RETURN pg_catalog.jsonb_build_object(
        'outcome', CASE WHEN v_customer_id IS NULL THEN 'identity_review' ELSE 'accepted_new' END,
        'inbound_message_id', v_inbound_id,
        'received_sequence', v_sequence,
        'identity_status', v_identity_status
    );
END;
$function$;

CREATE OR REPLACE FUNCTION crm_runtime.resolve_inbound_identity(
    p_inbound_message_id uuid
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, crm_control, crm_identity, crm_runtime
AS $function$
DECLARE
    v_inbound crm_runtime.inbound_messages%ROWTYPE;
    v_conv crm_runtime.conversation_state%ROWTYPE;
    v_customer_id text;
    v_identity_id uuid;
    v_quiet_ms integer;
    v_max_wait_ms integer;
    v_pending_count integer;
    v_first_pending_at timestamptz;
    v_last_pending_at timestamptz;
    v_retry_at timestamptz;
    v_now timestamptz := pg_catalog.clock_timestamp();
BEGIN
    IF p_inbound_message_id IS NULL THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'inbound_message_id is required';
    END IF;

    SELECT im.* INTO v_inbound
    FROM crm_runtime.inbound_messages AS im
    WHERE im.inbound_message_id = p_inbound_message_id;
    IF NOT FOUND THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'inbound_not_found');
    END IF;

    IF v_inbound.identity_status = 'verified' AND v_inbound.customer_id IS NOT NULL THEN
        IF EXISTS (
            SELECT 1 FROM crm_identity.customer_channel_identities AS ci
            WHERE ci.identity_id = v_inbound.identity_id
              AND ci.business_id = v_inbound.business_id
              AND ci.channel = v_inbound.channel
              AND ci.channel_account_id = v_inbound.channel_account_id
              AND ci.platform_user_id = v_inbound.platform_user_id
              AND ci.customer_id = v_inbound.customer_id
              AND ci.verification_status = 'verified'
        ) THEN
            RETURN pg_catalog.jsonb_build_object('outcome', 'duplicate_noop', 'customer_id', v_inbound.customer_id);
        END IF;
        RETURN pg_catalog.jsonb_build_object(
            'outcome', 'identity_not_currently_verified',
            'reason', 'historical_inbound_binding_was_revoked_or_superseded',
            'manual_rebind_required', true
        );
    END IF;

    -- Account → conversation → inbound is the coordinator's lock order.
    SELECT ca.debounce_quiet_ms, ca.debounce_max_wait_ms
    INTO v_quiet_ms, v_max_wait_ms
    FROM crm_control.channel_accounts AS ca
    WHERE ca.business_id = v_inbound.business_id
      AND ca.channel = v_inbound.channel
      AND ca.channel_account_id = v_inbound.channel_account_id
      AND ca.enabled = true
      AND ca.verification_status = 'verified'
    FOR SHARE;
    IF NOT FOUND THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'channel_account_disabled_or_unverified');
    END IF;

    SELECT cs.* INTO v_conv
    FROM crm_runtime.conversation_state AS cs
    WHERE cs.business_id = v_inbound.business_id
      AND cs.channel = v_inbound.channel
      AND cs.channel_account_id = v_inbound.channel_account_id
      AND cs.conversation_id = v_inbound.conversation_id
    FOR UPDATE;
    IF NOT FOUND OR v_conv.active_batch_id IS NOT NULL THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'conversation_busy_or_missing');
    END IF;

    SELECT im.* INTO v_inbound
    FROM crm_runtime.inbound_messages AS im
    WHERE im.inbound_message_id = p_inbound_message_id
    FOR UPDATE;

    IF v_inbound.identity_status = 'verified' AND v_inbound.customer_id IS NOT NULL THEN
        IF EXISTS (
            SELECT 1 FROM crm_identity.customer_channel_identities AS ci
            WHERE ci.identity_id = v_inbound.identity_id
              AND ci.business_id = v_inbound.business_id
              AND ci.channel = v_inbound.channel
              AND ci.channel_account_id = v_inbound.channel_account_id
              AND ci.platform_user_id = v_inbound.platform_user_id
              AND ci.customer_id = v_inbound.customer_id
              AND ci.verification_status = 'verified'
        ) THEN
            RETURN pg_catalog.jsonb_build_object('outcome', 'duplicate_noop', 'customer_id', v_inbound.customer_id);
        END IF;
        RETURN pg_catalog.jsonb_build_object(
            'outcome', 'identity_not_currently_verified',
            'reason', 'historical_inbound_binding_was_revoked_or_superseded',
            'manual_rebind_required', true
        );
    END IF;
    IF v_inbound.identity_status <> 'identity_review'
       OR v_inbound.processing_status <> 'identity_review' THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'not_in_identity_review');
    END IF;

    SELECT ci.identity_id, ci.customer_id INTO v_identity_id, v_customer_id
    FROM crm_identity.customer_channel_identities AS ci
    WHERE ci.business_id = v_inbound.business_id
      AND ci.channel = v_inbound.channel
      AND ci.channel_account_id = v_inbound.channel_account_id
      AND ci.platform_user_id = v_inbound.platform_user_id
      AND ci.verification_status = 'verified'
    FOR SHARE;

    IF NOT FOUND THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'verified_mapping_not_found');
    END IF;

    UPDATE crm_runtime.inbound_messages AS im
    SET identity_id = v_identity_id,
        customer_id = v_customer_id,
        identity_status = 'verified',
        processing_status = 'queued'
    WHERE im.inbound_message_id = p_inbound_message_id;

    SELECT count(*)::integer,
           min(im.received_at),
           max(im.received_at),
           max(im.next_attempt_at) FILTER (WHERE im.next_attempt_at > v_now)
    INTO v_pending_count, v_first_pending_at, v_last_pending_at, v_retry_at
    FROM crm_runtime.inbound_messages AS im
    WHERE im.business_id = v_inbound.business_id
      AND im.channel = v_inbound.channel
      AND im.channel_account_id = v_inbound.channel_account_id
      AND im.conversation_id = v_inbound.conversation_id
      AND im.processing_status IN ('accepted','queued','retry');

    UPDATE crm_runtime.conversation_state AS cs
    SET pending_count = v_pending_count,
        first_pending_at = v_first_pending_at,
        last_pending_at = v_last_pending_at,
        next_attempt_at = CASE
            WHEN v_pending_count = 0 THEN NULL
            ELSE greatest(
                least(
                    v_last_pending_at + pg_catalog.make_interval(secs => v_quiet_ms::double precision / 1000.0),
                    v_first_pending_at + pg_catalog.make_interval(secs => v_max_wait_ms::double precision / 1000.0)
                ),
                coalesce(v_retry_at, '-infinity'::timestamptz)
            )
        END,
        row_version = cs.row_version + 1,
        updated_at = v_now
    WHERE cs.business_id = v_inbound.business_id
      AND cs.channel = v_inbound.channel
      AND cs.channel_account_id = v_inbound.channel_account_id
      AND cs.conversation_id = v_inbound.conversation_id;

    RETURN pg_catalog.jsonb_build_object(
        'outcome', 'resolved',
        'inbound_message_id', p_inbound_message_id,
        'customer_id', v_customer_id,
        'pending_count', v_pending_count,
        'next_attempt_at', CASE
            WHEN v_pending_count = 0 THEN NULL
            ELSE greatest(
                least(
                    v_last_pending_at + pg_catalog.make_interval(secs => v_quiet_ms::double precision / 1000.0),
                    v_first_pending_at + pg_catalog.make_interval(secs => v_max_wait_ms::double precision / 1000.0)
                ),
                coalesce(v_retry_at, '-infinity'::timestamptz)
            )
        END
    );
END;
$function$;

CREATE OR REPLACE FUNCTION crm_runtime.claim_due_conversation_batch(
    p_worker_id text,
    p_lease_seconds integer,
    p_max_messages integer
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, crm_control, crm_identity, crm_runtime
AS $function$
DECLARE
    v_now timestamptz := pg_catalog.clock_timestamp();
    v_conv crm_runtime.conversation_state%ROWTYPE;
    v_batch crm_runtime.response_batches%ROWTYPE;
    v_batch_id uuid;
    v_generation bigint;
    v_first_sequence bigint;
    v_last_sequence bigint;
    v_candidate_count bigint;
    v_all_due boolean;
    v_retry_status_valid boolean;
    v_latest_retry_at timestamptz;
    v_claimed_count bigint;
    v_quiet_ms integer;
    v_max_wait_ms integer;
    v_max_lease_reclaims integer;
    v_account_enabled boolean;
    v_remaining_count integer;
    v_remaining_first timestamptz;
    v_remaining_last timestamptz;
    v_remaining_retry_at timestamptz;
BEGIN
    IF coalesce(btrim(p_worker_id), '') = ''
       OR p_lease_seconds IS NULL OR p_lease_seconds < 5 OR p_lease_seconds > 3600
       OR p_max_messages IS NULL OR p_max_messages < 1 OR p_max_messages > 100 THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'invalid worker, lease or batch size';
    END IF;

    -- Only the next unprocessed sequence may open a new batch. A pending identity-review
    -- or terminal gap blocks later messages instead of allowing the processed watermark to jump.
    SELECT cs.*
    INTO v_conv
    FROM crm_runtime.conversation_state AS cs
    WHERE (cs.active_batch_id IS NOT NULL OR cs.pending_count > 0)
      AND (cs.lease_expires_at IS NULL OR cs.lease_expires_at <= v_now)
      AND (cs.active_batch_id IS NOT NULL OR cs.next_attempt_at IS NULL OR cs.next_attempt_at <= v_now)
      AND (
          cs.active_batch_id IS NOT NULL
          OR EXISTS (
              SELECT 1 FROM crm_control.channel_accounts AS ca
              WHERE ca.business_id = cs.business_id
                AND ca.channel = cs.channel
                AND ca.channel_account_id = cs.channel_account_id
                AND ca.enabled = true
                AND ca.verification_status = 'verified'
          )
      )
      AND (
          cs.active_batch_id IS NOT NULL
          OR EXISTS (
              SELECT 1
              FROM crm_runtime.inbound_messages AS im
              WHERE im.business_id = cs.business_id
                AND im.channel = cs.channel
                AND im.channel_account_id = cs.channel_account_id
                AND im.conversation_id = cs.conversation_id
                AND im.received_sequence = cs.processed_sequence + 1
                AND im.processing_status IN ('accepted','queued','retry')
                AND im.identity_status = 'verified'
                AND im.identity_id IS NOT NULL
                AND im.customer_id IS NOT NULL
                AND EXISTS (
                    SELECT 1
                    FROM crm_identity.customer_channel_identities AS ci
                    WHERE ci.identity_id = im.identity_id
                      AND ci.business_id = im.business_id
                      AND ci.channel = im.channel
                      AND ci.channel_account_id = im.channel_account_id
                      AND ci.platform_user_id = im.platform_user_id
                      AND ci.customer_id = im.customer_id
                      AND ci.verification_status = 'verified'
                )
          )
      )
    ORDER BY coalesce(cs.next_attempt_at, cs.updated_at), cs.updated_at
    LIMIT 1
    FOR UPDATE OF cs SKIP LOCKED;

    IF NOT FOUND THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'no_due_work');
    END IF;

    SELECT ca.debounce_quiet_ms, ca.debounce_max_wait_ms, ca.max_lease_reclaims, ca.enabled
    INTO v_quiet_ms, v_max_wait_ms, v_max_lease_reclaims, v_account_enabled
    FROM crm_control.channel_accounts AS ca
    WHERE ca.business_id = v_conv.business_id
      AND ca.channel = v_conv.channel
      AND ca.channel_account_id = v_conv.channel_account_id
    FOR SHARE;

    IF NOT FOUND THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'channel_account_missing');
    END IF;

    IF v_conv.active_batch_id IS NULL AND NOT v_account_enabled THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'channel_account_disabled');
    END IF;

    v_generation := v_conv.lease_generation + 1;

    IF v_conv.active_batch_id IS NOT NULL THEN
        SELECT rb.*
        INTO v_batch
        FROM crm_runtime.response_batches AS rb
        WHERE rb.response_batch_id = v_conv.active_batch_id
          AND rb.business_id = v_conv.business_id
          AND rb.channel = v_conv.channel
          AND rb.channel_account_id = v_conv.channel_account_id
          AND rb.conversation_id = v_conv.conversation_id
        FOR UPDATE;

        IF NOT FOUND OR v_batch.batch_status NOT IN ('claimed','processing')
           OR v_batch.lease_generation IS DISTINCT FROM v_conv.lease_generation THEN
            RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'active batch pointer or fencing generation is inconsistent';
        END IF;

        IF EXISTS (
            SELECT 1
            FROM crm_runtime.inbound_messages AS im
            WHERE im.business_id = v_conv.business_id
              AND im.channel = v_conv.channel
              AND im.channel_account_id = v_conv.channel_account_id
              AND im.conversation_id = v_conv.conversation_id
              AND im.received_sequence BETWEEN v_batch.first_sequence AND v_batch.last_sequence
              AND (
                  im.identity_status <> 'verified'
                  OR im.identity_id IS NULL
                  OR im.customer_id IS NULL
                  OR NOT EXISTS (
                      SELECT 1
                      FROM crm_identity.customer_channel_identities AS ci
                      WHERE ci.identity_id = im.identity_id
                        AND ci.business_id = im.business_id
                        AND ci.channel = im.channel
                        AND ci.channel_account_id = im.channel_account_id
                        AND ci.platform_user_id = im.platform_user_id
                        AND ci.customer_id = im.customer_id
                        AND ci.verification_status = 'verified'
                  )
              )
        ) THEN
            RETURN pg_catalog.jsonb_build_object(
                'outcome', 'identity_not_currently_verified',
                'response_batch_id', v_batch.response_batch_id
            );
        END IF;

        PERFORM 1
        FROM crm_runtime.inbound_messages AS im
        JOIN crm_identity.customer_channel_identities AS ci
          ON ci.identity_id = im.identity_id
         AND ci.business_id = im.business_id
         AND ci.channel = im.channel
         AND ci.channel_account_id = im.channel_account_id
         AND ci.platform_user_id = im.platform_user_id
         AND ci.customer_id = im.customer_id
        WHERE im.business_id = v_conv.business_id
          AND im.channel = v_conv.channel
          AND im.channel_account_id = v_conv.channel_account_id
          AND im.conversation_id = v_conv.conversation_id
          AND im.received_sequence BETWEEN v_batch.first_sequence AND v_batch.last_sequence
          AND ci.verification_status = 'verified'
        ORDER BY ci.identity_id
        FOR SHARE OF ci;

        -- Recheck after acquiring SHARE locks. If revocation committed between the
        -- first check and lock acquisition, this fails closed; later revocation waits.
        IF EXISTS (
            SELECT 1
            FROM crm_runtime.inbound_messages AS im
            WHERE im.business_id = v_conv.business_id
              AND im.channel = v_conv.channel
              AND im.channel_account_id = v_conv.channel_account_id
              AND im.conversation_id = v_conv.conversation_id
              AND im.received_sequence BETWEEN v_batch.first_sequence AND v_batch.last_sequence
              AND NOT EXISTS (
                  SELECT 1
                  FROM crm_identity.customer_channel_identities AS ci
                  WHERE ci.identity_id = im.identity_id
                    AND ci.business_id = im.business_id
                    AND ci.channel = im.channel
                    AND ci.channel_account_id = im.channel_account_id
                    AND ci.platform_user_id = im.platform_user_id
                    AND ci.customer_id = im.customer_id
                    AND ci.verification_status = 'verified'
              )
        ) THEN
            RETURN pg_catalog.jsonb_build_object('outcome', 'identity_not_currently_verified',
                                                   'response_batch_id', v_batch.response_batch_id);
        END IF;

        IF v_batch.lease_reclaim_count >= v_max_lease_reclaims THEN
            UPDATE crm_runtime.inbound_messages AS im
            SET processing_status = 'dead_letter',
                next_attempt_at = NULL,
                last_error_code = 'max_lease_reclaims_exceeded'
            WHERE im.business_id = v_conv.business_id
              AND im.channel = v_conv.channel
              AND im.channel_account_id = v_conv.channel_account_id
              AND im.conversation_id = v_conv.conversation_id
              AND im.received_sequence BETWEEN v_batch.first_sequence AND v_batch.last_sequence
              AND im.processing_status IN ('claimed','processing');
            GET DIAGNOSTICS v_claimed_count = ROW_COUNT;
            IF v_claimed_count <> (v_batch.last_sequence - v_batch.first_sequence + 1) THEN
                RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'lease-reclaim dead-letter rowcount mismatch';
            END IF;

            -- The configured maximum counts successful reclaims only. The failed
            -- next reclaim attempt is recorded in coordinator_events, not in this counter.
            UPDATE crm_runtime.response_batches AS rb
            SET batch_status = 'dead_letter'
            WHERE rb.response_batch_id = v_batch.response_batch_id;

            UPDATE crm_runtime.outbound_outbox AS oo
            SET send_status = 'cancelled',
                last_error_code = 'parent_batch_dead_lettered_before_send',
                updated_at = v_now
            FROM crm_runtime.response_results AS rr
            WHERE rr.response_batch_id = v_batch.response_batch_id
              AND oo.response_result_id = rr.response_result_id
              AND oo.send_status = 'pending';

            INSERT INTO crm_runtime.coordinator_events (
                coordinator_event_id, business_id, channel, channel_account_id,
                conversation_id, response_batch_id, event_type, event_metadata
            )
            VALUES (
                pg_catalog.gen_random_uuid(), v_conv.business_id, v_conv.channel,
                v_conv.channel_account_id, v_conv.conversation_id,
                v_batch.response_batch_id, 'batch_dead_lettered',
                pg_catalog.jsonb_build_object(
                    'reason', 'max_lease_reclaims_exceeded',
                    'lease_reclaim_count', v_batch.lease_reclaim_count,
                    'max_lease_reclaims', v_max_lease_reclaims,
                    'previous_worker_id', v_batch.worker_id,
                    'next_worker_id', p_worker_id,
                    'previous_lease_generation', v_batch.lease_generation,
                    'attempted_generation', v_generation
                )
            );

            SELECT count(*)::integer,
                   min(pending.received_at),
                   max(pending.received_at),
                   max(pending.next_attempt_at) FILTER (WHERE pending.next_attempt_at > v_now)
            INTO v_remaining_count, v_remaining_first, v_remaining_last, v_remaining_retry_at
            FROM crm_runtime.inbound_messages AS pending
            WHERE pending.business_id = v_conv.business_id
              AND pending.channel = v_conv.channel
              AND pending.channel_account_id = v_conv.channel_account_id
              AND pending.conversation_id = v_conv.conversation_id
              AND pending.processing_status IN ('accepted','queued','retry');

            UPDATE crm_runtime.conversation_state AS cs
            SET active_batch_id = NULL,
                lease_owner = NULL,
                lease_expires_at = NULL,
                lease_heartbeat_at = NULL,
                lease_generation = v_generation,
                pending_count = v_remaining_count,
                first_pending_at = v_remaining_first,
                last_pending_at = v_remaining_last,
                next_attempt_at = CASE
                    WHEN v_remaining_count = 0 THEN NULL
                    ELSE greatest(
                        least(
                            v_remaining_last + pg_catalog.make_interval(secs => v_quiet_ms::double precision / 1000.0),
                            v_remaining_first + pg_catalog.make_interval(secs => v_max_wait_ms::double precision / 1000.0)
                        ),
                        coalesce(v_remaining_retry_at, '-infinity'::timestamptz)
                    )
                END,
                row_version = cs.row_version + 1,
                updated_at = v_now
            WHERE cs.business_id = v_conv.business_id
              AND cs.channel = v_conv.channel
              AND cs.channel_account_id = v_conv.channel_account_id
              AND cs.conversation_id = v_conv.conversation_id;

            RETURN pg_catalog.jsonb_build_object(
                'outcome', 'dead_lettered',
                'reason', 'max_lease_reclaims_exceeded',
                'response_batch_id', v_batch.response_batch_id,
                'blocks_later_sequences', true,
                'operator_action_required', true
            );
        END IF;

        UPDATE crm_runtime.response_batches AS rb
        SET batch_status = 'claimed',
            worker_id = p_worker_id,
            lease_generation = v_generation,
            lease_reclaim_count = rb.lease_reclaim_count + 1,
            claimed_at = v_now
        WHERE rb.response_batch_id = v_batch.response_batch_id;

        UPDATE crm_runtime.conversation_state AS cs
        SET lease_owner = p_worker_id,
            lease_expires_at = v_now + pg_catalog.make_interval(secs => p_lease_seconds::double precision),
            lease_heartbeat_at = v_now,
            lease_generation = v_generation,
            row_version = cs.row_version + 1,
            updated_at = v_now
        WHERE cs.business_id = v_conv.business_id
          AND cs.channel = v_conv.channel
          AND cs.channel_account_id = v_conv.channel_account_id
          AND cs.conversation_id = v_conv.conversation_id;

        RETURN pg_catalog.jsonb_build_object(
            'outcome', 'reclaimed',
            'response_batch_id', v_batch.response_batch_id,
            'business_id', v_conv.business_id,
            'channel', v_conv.channel,
            'channel_account_id', v_conv.channel_account_id,
            'conversation_id', v_conv.conversation_id,
            'first_sequence', v_batch.first_sequence,
            'last_sequence', v_batch.last_sequence,
            'lease_generation', v_generation,
            'worker_id', p_worker_id
        );
    END IF;

    -- Retry keeps the original batch ID and frozen sequence range. Newer messages
    -- remain outside that range and will be handled by a later batch.
    SELECT rb.*
    INTO v_batch
    FROM crm_runtime.response_batches AS rb
    WHERE rb.business_id = v_conv.business_id
      AND rb.channel = v_conv.channel
      AND rb.channel_account_id = v_conv.channel_account_id
      AND rb.conversation_id = v_conv.conversation_id
      AND rb.first_sequence = v_conv.processed_sequence + 1
      AND rb.batch_status = 'retry'
    ORDER BY rb.created_at
    LIMIT 1
    FOR UPDATE;

    IF FOUND THEN
        SELECT count(*),
               bool_and(im.processing_status = 'retry'),
               bool_and(im.next_attempt_at IS NULL OR im.next_attempt_at <= v_now),
               max(im.next_attempt_at) FILTER (WHERE im.next_attempt_at > v_now)
        INTO v_candidate_count, v_retry_status_valid, v_all_due, v_latest_retry_at
        FROM crm_runtime.inbound_messages AS im
        WHERE im.business_id = v_conv.business_id
          AND im.channel = v_conv.channel
          AND im.channel_account_id = v_conv.channel_account_id
          AND im.conversation_id = v_conv.conversation_id
          AND im.received_sequence BETWEEN v_batch.first_sequence AND v_batch.last_sequence;

        IF v_candidate_count <> (v_batch.last_sequence - v_batch.first_sequence + 1) THEN
            RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'retry batch frozen range is incomplete';
        END IF;

        IF NOT coalesce(v_retry_status_valid, false) THEN
            RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'retry batch contains a non-retryable message status';
        END IF;

        PERFORM 1
        FROM crm_runtime.inbound_messages AS im
        JOIN crm_identity.customer_channel_identities AS ci
          ON ci.identity_id = im.identity_id
         AND ci.business_id = im.business_id
         AND ci.channel = im.channel
         AND ci.channel_account_id = im.channel_account_id
         AND ci.platform_user_id = im.platform_user_id
         AND ci.customer_id = im.customer_id
        WHERE im.business_id = v_conv.business_id
          AND im.channel = v_conv.channel
          AND im.channel_account_id = v_conv.channel_account_id
          AND im.conversation_id = v_conv.conversation_id
          AND im.received_sequence BETWEEN v_batch.first_sequence AND v_batch.last_sequence
          AND im.identity_status = 'verified'
          AND ci.verification_status = 'verified'
        ORDER BY ci.identity_id
        FOR SHARE OF ci;

        IF EXISTS (
            SELECT 1
            FROM crm_runtime.inbound_messages AS im
            WHERE im.business_id = v_conv.business_id
              AND im.channel = v_conv.channel
              AND im.channel_account_id = v_conv.channel_account_id
              AND im.conversation_id = v_conv.conversation_id
              AND im.received_sequence BETWEEN v_batch.first_sequence AND v_batch.last_sequence
              AND NOT EXISTS (
                  SELECT 1
                  FROM crm_identity.customer_channel_identities AS ci
                  WHERE ci.identity_id = im.identity_id
                    AND ci.business_id = im.business_id
                    AND ci.channel = im.channel
                    AND ci.channel_account_id = im.channel_account_id
                    AND ci.platform_user_id = im.platform_user_id
                    AND ci.customer_id = im.customer_id
                    AND ci.verification_status = 'verified'
              )
        ) THEN
            RETURN pg_catalog.jsonb_build_object(
                'outcome', 'identity_not_currently_verified',
                'response_batch_id', v_batch.response_batch_id
            );
        END IF;

        IF NOT coalesce(v_all_due, false) THEN
            UPDATE crm_runtime.conversation_state AS cs
            SET next_attempt_at = v_latest_retry_at,
                row_version = cs.row_version + 1,
                updated_at = v_now
            WHERE cs.business_id = v_conv.business_id
              AND cs.channel = v_conv.channel
              AND cs.channel_account_id = v_conv.channel_account_id
              AND cs.conversation_id = v_conv.conversation_id;
            RETURN pg_catalog.jsonb_build_object('outcome', 'not_due', 'next_attempt_at', v_latest_retry_at);
        END IF;

        UPDATE crm_runtime.inbound_messages AS im
        SET processing_status = 'claimed',
            attempt_count = im.attempt_count + 1,
            next_attempt_at = NULL
        WHERE im.business_id = v_conv.business_id
          AND im.channel = v_conv.channel
          AND im.channel_account_id = v_conv.channel_account_id
          AND im.conversation_id = v_conv.conversation_id
          AND im.received_sequence BETWEEN v_batch.first_sequence AND v_batch.last_sequence
          AND im.processing_status = 'retry';
        GET DIAGNOSTICS v_claimed_count = ROW_COUNT;
        IF v_claimed_count <> v_candidate_count THEN
            RAISE EXCEPTION USING ERRCODE = '40001', MESSAGE = 'retry batch claim rowcount changed';
        END IF;

        UPDATE crm_runtime.response_batches AS rb
        SET batch_status = 'claimed',
            worker_id = p_worker_id,
            lease_generation = v_generation,
            claimed_at = v_now
        WHERE rb.response_batch_id = v_batch.response_batch_id;

        SELECT count(*)::integer,
               min(pending.received_at),
               max(pending.received_at),
               max(pending.next_attempt_at) FILTER (WHERE pending.next_attempt_at > v_now)
        INTO v_remaining_count, v_remaining_first, v_remaining_last, v_remaining_retry_at
        FROM crm_runtime.inbound_messages AS pending
        WHERE pending.business_id = v_conv.business_id
          AND pending.channel = v_conv.channel
          AND pending.channel_account_id = v_conv.channel_account_id
          AND pending.conversation_id = v_conv.conversation_id
          AND pending.processing_status IN ('accepted','queued','retry');

        UPDATE crm_runtime.conversation_state AS cs
        SET active_batch_id = v_batch.response_batch_id,
            lease_owner = p_worker_id,
            lease_expires_at = v_now + pg_catalog.make_interval(secs => p_lease_seconds::double precision),
            lease_heartbeat_at = v_now,
            lease_generation = v_generation,
            pending_count = v_remaining_count,
            first_pending_at = v_remaining_first,
            last_pending_at = v_remaining_last,
            next_attempt_at = CASE
                WHEN v_remaining_count = 0 THEN NULL
                ELSE greatest(
                    least(
                        v_remaining_last + pg_catalog.make_interval(secs => v_quiet_ms::double precision / 1000.0),
                        v_remaining_first + pg_catalog.make_interval(secs => v_max_wait_ms::double precision / 1000.0)
                    ),
                    coalesce(v_remaining_retry_at, '-infinity'::timestamptz)
                )
            END,
            row_version = cs.row_version + 1,
            updated_at = v_now
        WHERE cs.business_id = v_conv.business_id
          AND cs.channel = v_conv.channel
          AND cs.channel_account_id = v_conv.channel_account_id
          AND cs.conversation_id = v_conv.conversation_id;

        RETURN pg_catalog.jsonb_build_object(
            'outcome', 'reclaimed_retry',
            'response_batch_id', v_batch.response_batch_id,
            'business_id', v_conv.business_id,
            'channel', v_conv.channel,
            'channel_account_id', v_conv.channel_account_id,
            'conversation_id', v_conv.conversation_id,
            'first_sequence', v_batch.first_sequence,
            'last_sequence', v_batch.last_sequence,
            'lease_generation', v_generation,
            'worker_id', p_worker_id,
            'message_count', v_claimed_count
        );
    END IF;

    SELECT min(c.received_sequence),
           max(c.received_sequence),
           count(*),
           bool_and(c.next_attempt_at IS NULL OR c.next_attempt_at <= v_now),
           max(c.next_attempt_at) FILTER (WHERE c.next_attempt_at > v_now)
    INTO v_first_sequence, v_last_sequence, v_candidate_count, v_all_due, v_latest_retry_at
    FROM (
        SELECT im.received_sequence, im.next_attempt_at
        FROM crm_runtime.inbound_messages AS im
        WHERE im.business_id = v_conv.business_id
          AND im.channel = v_conv.channel
          AND im.channel_account_id = v_conv.channel_account_id
          AND im.conversation_id = v_conv.conversation_id
          AND im.received_sequence >= v_conv.processed_sequence + 1
          AND im.processing_status IN ('accepted','queued','retry')
          AND im.identity_status = 'verified'
          AND im.identity_id IS NOT NULL
          AND im.customer_id IS NOT NULL
          AND EXISTS (
              SELECT 1
              FROM crm_identity.customer_channel_identities AS ci
              WHERE ci.identity_id = im.identity_id
                AND ci.business_id = im.business_id
                AND ci.channel = im.channel
                AND ci.channel_account_id = im.channel_account_id
                AND ci.platform_user_id = im.platform_user_id
                AND ci.customer_id = im.customer_id
                AND ci.verification_status = 'verified'
          )
          AND NOT EXISTS (
              SELECT 1
              FROM crm_runtime.inbound_messages AS prior
              WHERE prior.business_id = v_conv.business_id
                AND prior.channel = v_conv.channel
                AND prior.channel_account_id = v_conv.channel_account_id
                AND prior.conversation_id = v_conv.conversation_id
                AND prior.received_sequence > v_conv.processed_sequence
                AND prior.received_sequence < im.received_sequence
                AND prior.processing_status NOT IN ('accepted','queued','retry')
          )
        ORDER BY im.received_sequence
        LIMIT p_max_messages
        FOR UPDATE
    ) AS c;

    IF coalesce(v_candidate_count, 0) = 0 THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'blocked_by_prior_sequence');
    END IF;

    IF v_first_sequence <> v_conv.processed_sequence + 1
       OR (v_last_sequence - v_first_sequence + 1) <> v_candidate_count THEN
        RETURN pg_catalog.jsonb_build_object(
            'outcome', 'blocked_by_sequence_gap',
            'expected_first_sequence', v_conv.processed_sequence + 1,
            'candidate_first_sequence', v_first_sequence,
            'candidate_last_sequence', v_last_sequence,
            'candidate_count', v_candidate_count
        );
    END IF;

    PERFORM 1
    FROM crm_runtime.inbound_messages AS im
    JOIN crm_identity.customer_channel_identities AS ci
      ON ci.identity_id = im.identity_id
     AND ci.business_id = im.business_id
     AND ci.channel = im.channel
     AND ci.channel_account_id = im.channel_account_id
     AND ci.platform_user_id = im.platform_user_id
     AND ci.customer_id = im.customer_id
    WHERE im.business_id = v_conv.business_id
      AND im.channel = v_conv.channel
      AND im.channel_account_id = v_conv.channel_account_id
      AND im.conversation_id = v_conv.conversation_id
      AND im.received_sequence BETWEEN v_first_sequence AND v_last_sequence
      AND im.identity_status = 'verified'
      AND ci.verification_status = 'verified'
    ORDER BY ci.identity_id
    FOR SHARE OF ci;

    IF EXISTS (
        SELECT 1
        FROM crm_runtime.inbound_messages AS im
        WHERE im.business_id = v_conv.business_id
          AND im.channel = v_conv.channel
          AND im.channel_account_id = v_conv.channel_account_id
          AND im.conversation_id = v_conv.conversation_id
          AND im.received_sequence BETWEEN v_first_sequence AND v_last_sequence
          AND NOT EXISTS (
              SELECT 1
              FROM crm_identity.customer_channel_identities AS ci
              WHERE ci.identity_id = im.identity_id
                AND ci.business_id = im.business_id
                AND ci.channel = im.channel
                AND ci.channel_account_id = im.channel_account_id
                AND ci.platform_user_id = im.platform_user_id
                AND ci.customer_id = im.customer_id
                AND ci.verification_status = 'verified'
          )
    ) THEN
        RETURN pg_catalog.jsonb_build_object(
            'outcome', 'identity_not_currently_verified',
            'conversation_id', v_conv.conversation_id
        );
    END IF;

    IF NOT coalesce(v_all_due, false) THEN
        UPDATE crm_runtime.conversation_state AS cs
        SET next_attempt_at = v_latest_retry_at,
            row_version = cs.row_version + 1,
            updated_at = v_now
        WHERE cs.business_id = v_conv.business_id
          AND cs.channel = v_conv.channel
          AND cs.channel_account_id = v_conv.channel_account_id
          AND cs.conversation_id = v_conv.conversation_id;
        RETURN pg_catalog.jsonb_build_object('outcome', 'not_due', 'next_attempt_at', v_latest_retry_at);
    END IF;

    v_batch_id := pg_catalog.gen_random_uuid();
    INSERT INTO crm_runtime.response_batches (
        response_batch_id, business_id, channel, channel_account_id,
        conversation_id, first_sequence, last_sequence, batch_status,
        worker_id, lease_generation, claimed_at
    )
    VALUES (
        v_batch_id, v_conv.business_id, v_conv.channel, v_conv.channel_account_id,
        v_conv.conversation_id, v_first_sequence, v_last_sequence, 'claimed',
        p_worker_id, v_generation, v_now
    );

    UPDATE crm_runtime.inbound_messages AS im
    SET processing_status = 'claimed',
        attempt_count = im.attempt_count + 1,
        next_attempt_at = NULL
    WHERE im.business_id = v_conv.business_id
      AND im.channel = v_conv.channel
      AND im.channel_account_id = v_conv.channel_account_id
      AND im.conversation_id = v_conv.conversation_id
      AND im.received_sequence BETWEEN v_first_sequence AND v_last_sequence
      AND im.processing_status IN ('accepted','queued','retry');
    GET DIAGNOSTICS v_claimed_count = ROW_COUNT;

    IF v_claimed_count <> v_candidate_count THEN
        RAISE EXCEPTION USING ERRCODE = '40001', MESSAGE = 'claimed message count changed during locked batch selection';
    END IF;

    SELECT count(*)::integer,
           min(pending.received_at),
           max(pending.received_at),
           max(pending.next_attempt_at) FILTER (WHERE pending.next_attempt_at > v_now)
    INTO v_remaining_count, v_remaining_first, v_remaining_last, v_remaining_retry_at
    FROM crm_runtime.inbound_messages AS pending
    WHERE pending.business_id = v_conv.business_id
      AND pending.channel = v_conv.channel
      AND pending.channel_account_id = v_conv.channel_account_id
      AND pending.conversation_id = v_conv.conversation_id
      AND pending.processing_status IN ('accepted','queued','retry');

    UPDATE crm_runtime.conversation_state AS cs
    SET active_batch_id = v_batch_id,
        lease_owner = p_worker_id,
        lease_expires_at = v_now + pg_catalog.make_interval(secs => p_lease_seconds::double precision),
        lease_heartbeat_at = v_now,
        lease_generation = v_generation,
        pending_count = v_remaining_count,
        first_pending_at = v_remaining_first,
        last_pending_at = v_remaining_last,
        next_attempt_at = CASE
            WHEN v_remaining_count = 0 THEN NULL
            ELSE greatest(
                least(
                    v_remaining_last + pg_catalog.make_interval(secs => v_quiet_ms::double precision / 1000.0),
                    v_remaining_first + pg_catalog.make_interval(secs => v_max_wait_ms::double precision / 1000.0)
                ),
                coalesce(v_remaining_retry_at, '-infinity'::timestamptz)
            )
        END,
        row_version = cs.row_version + 1,
        updated_at = v_now
    WHERE cs.business_id = v_conv.business_id
      AND cs.channel = v_conv.channel
      AND cs.channel_account_id = v_conv.channel_account_id
      AND cs.conversation_id = v_conv.conversation_id;

    RETURN pg_catalog.jsonb_build_object(
        'outcome', 'claimed',
        'response_batch_id', v_batch_id,
        'business_id', v_conv.business_id,
        'channel', v_conv.channel,
        'channel_account_id', v_conv.channel_account_id,
        'conversation_id', v_conv.conversation_id,
        'first_sequence', v_first_sequence,
        'last_sequence', v_last_sequence,
        'lease_generation', v_generation,
        'worker_id', p_worker_id,
        'message_count', v_claimed_count
    );
END;
$function$;

CREATE OR REPLACE FUNCTION crm_runtime.read_claimed_batch_messages(
    p_business_id text,
    p_channel text,
    p_channel_account_id text,
    p_conversation_id text,
    p_response_batch_id uuid,
    p_worker_id text,
    p_lease_generation bigint
)
RETURNS TABLE (
    inbound_message_id uuid,
    received_sequence bigint,
    customer_id text,
    platform_user_id text,
    canonical_payload jsonb
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, crm_control, crm_identity, crm_runtime
AS $function$
DECLARE
    v_conv crm_runtime.conversation_state%ROWTYPE;
    v_batch crm_runtime.response_batches%ROWTYPE;
BEGIN
    SELECT cs.* INTO v_conv
    FROM crm_runtime.conversation_state AS cs
    WHERE cs.business_id = p_business_id
      AND cs.channel = p_channel
      AND cs.channel_account_id = p_channel_account_id
      AND cs.conversation_id = p_conversation_id
    FOR SHARE;
    IF NOT FOUND
       OR v_conv.active_batch_id IS DISTINCT FROM p_response_batch_id
       OR v_conv.lease_owner IS DISTINCT FROM p_worker_id
       OR v_conv.lease_generation IS DISTINCT FROM p_lease_generation
       OR v_conv.lease_expires_at <= pg_catalog.clock_timestamp() THEN
        RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'batch read rejected: stale or mismatched conversation lease';
    END IF;

    SELECT rb.* INTO v_batch
    FROM crm_runtime.response_batches AS rb
    WHERE rb.response_batch_id = p_response_batch_id
      AND rb.business_id = p_business_id
      AND rb.channel = p_channel
      AND rb.channel_account_id = p_channel_account_id
      AND rb.conversation_id = p_conversation_id
      AND rb.worker_id = p_worker_id
      AND rb.lease_generation = p_lease_generation
      AND rb.batch_status IN ('claimed','processing')
    FOR SHARE;
    IF NOT FOUND THEN
        RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'batch read rejected: stale or mismatched batch lease';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM crm_runtime.inbound_messages AS im
        WHERE im.business_id = p_business_id
          AND im.channel = p_channel
          AND im.channel_account_id = p_channel_account_id
          AND im.conversation_id = p_conversation_id
          AND im.received_sequence BETWEEN v_batch.first_sequence AND v_batch.last_sequence
          AND (
              im.identity_status <> 'verified'
              OR im.identity_id IS NULL
              OR NOT EXISTS (
                  SELECT 1 FROM crm_identity.customer_channel_identities AS ci
                  WHERE ci.identity_id = im.identity_id
                    AND ci.business_id = im.business_id
                    AND ci.channel = im.channel
                    AND ci.channel_account_id = im.channel_account_id
                    AND ci.platform_user_id = im.platform_user_id
                    AND ci.customer_id = im.customer_id
                    AND ci.verification_status = 'verified'
              )
          )
    ) THEN
        RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'batch contains an unresolved or revoked participant identity';
    END IF;

    PERFORM 1
    FROM crm_runtime.inbound_messages AS im
    JOIN crm_identity.customer_channel_identities AS ci
      ON ci.identity_id = im.identity_id
     AND ci.business_id = im.business_id
     AND ci.channel = im.channel
     AND ci.channel_account_id = im.channel_account_id
     AND ci.platform_user_id = im.platform_user_id
     AND ci.customer_id = im.customer_id
    WHERE im.business_id = p_business_id
      AND im.channel = p_channel
      AND im.channel_account_id = p_channel_account_id
      AND im.conversation_id = p_conversation_id
      AND im.received_sequence BETWEEN v_batch.first_sequence AND v_batch.last_sequence
      AND ci.verification_status = 'verified'
    ORDER BY ci.identity_id
    FOR SHARE OF ci;

    IF EXISTS (
        SELECT 1
        FROM crm_runtime.inbound_messages AS im
        WHERE im.business_id = p_business_id
          AND im.channel = p_channel
          AND im.channel_account_id = p_channel_account_id
          AND im.conversation_id = p_conversation_id
          AND im.received_sequence BETWEEN v_batch.first_sequence AND v_batch.last_sequence
          AND NOT EXISTS (
              SELECT 1 FROM crm_identity.customer_channel_identities AS ci
              WHERE ci.identity_id = im.identity_id
                AND ci.business_id = im.business_id
                AND ci.channel = im.channel
                AND ci.channel_account_id = im.channel_account_id
                AND ci.platform_user_id = im.platform_user_id
                AND ci.customer_id = im.customer_id
                AND ci.verification_status = 'verified'
          )
    ) THEN
        RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'participant identity changed during batch read';
    END IF;

    RETURN QUERY
    SELECT im.inbound_message_id, im.received_sequence, im.customer_id,
           im.platform_user_id, im.canonical_payload
    FROM crm_runtime.inbound_messages AS im
    WHERE im.business_id = p_business_id
      AND im.channel = p_channel
      AND im.channel_account_id = p_channel_account_id
      AND im.conversation_id = p_conversation_id
      AND im.received_sequence BETWEEN v_batch.first_sequence AND v_batch.last_sequence
      AND im.processing_status IN ('claimed','processing')
    ORDER BY im.received_sequence;
END;
$function$;

CREATE OR REPLACE FUNCTION crm_runtime.read_response_result_for_active_batch(
    p_business_id text,
    p_channel text,
    p_channel_account_id text,
    p_conversation_id text,
    p_response_batch_id uuid,
    p_worker_id text,
    p_lease_generation bigint
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, crm_control, crm_identity, crm_runtime
AS $function$
DECLARE
    v_conv crm_runtime.conversation_state%ROWTYPE;
    v_batch crm_runtime.response_batches%ROWTYPE;
    v_result jsonb;
BEGIN
    SELECT cs.* INTO v_conv
    FROM crm_runtime.conversation_state AS cs
    WHERE cs.business_id = p_business_id
      AND cs.channel = p_channel
      AND cs.channel_account_id = p_channel_account_id
      AND cs.conversation_id = p_conversation_id
    FOR SHARE;
    IF NOT FOUND
       OR v_conv.active_batch_id IS DISTINCT FROM p_response_batch_id
       OR v_conv.lease_owner IS DISTINCT FROM p_worker_id
       OR v_conv.lease_generation IS DISTINCT FROM p_lease_generation
       OR v_conv.lease_expires_at <= pg_catalog.clock_timestamp() THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'stale_lease');
    END IF;

    SELECT rb.* INTO v_batch
    FROM crm_runtime.response_batches AS rb
    WHERE rb.response_batch_id = p_response_batch_id
      AND rb.business_id = p_business_id
      AND rb.channel = p_channel
      AND rb.channel_account_id = p_channel_account_id
      AND rb.conversation_id = p_conversation_id
      AND rb.worker_id = p_worker_id
      AND rb.lease_generation = p_lease_generation
      AND rb.batch_status IN ('claimed','processing')
    FOR SHARE;
    IF NOT FOUND THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'stale_lease');
    END IF;

    SELECT pg_catalog.jsonb_build_object(
        'outcome', 'found',
        'response_result_id', rr.response_result_id,
        'result_status', rr.result_status,
        'response_text', rr.response_text,
        'response_payload', rr.response_payload,
        'guard_decision', rr.guard_decision,
        'created_at', rr.created_at
    )
    INTO v_result
    FROM crm_runtime.response_results AS rr
    WHERE rr.response_batch_id = p_response_batch_id
      AND rr.business_id = p_business_id
      AND rr.channel = p_channel
      AND rr.channel_account_id = p_channel_account_id
      AND rr.conversation_id = p_conversation_id;

    IF NOT FOUND THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'not_found');
    END IF;
    RETURN v_result;
END;
$function$;

CREATE OR REPLACE FUNCTION crm_runtime.read_customer_state_for_inbound(
    p_inbound_message_id uuid,
    p_response_batch_id uuid,
    p_worker_id text,
    p_lease_generation bigint
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, crm_control, crm_identity, crm_runtime
AS $function$
DECLARE
    v_inbound crm_runtime.inbound_messages%ROWTYPE;
    v_conv crm_runtime.conversation_state%ROWTYPE;
    v_batch crm_runtime.response_batches%ROWTYPE;
    v_result jsonb;
BEGIN
    SELECT im.* INTO v_inbound
    FROM crm_runtime.inbound_messages AS im
    WHERE im.inbound_message_id = p_inbound_message_id;

    IF NOT FOUND
       OR v_inbound.identity_status <> 'verified'
       OR v_inbound.identity_id IS NULL
       OR v_inbound.customer_id IS NULL
       OR NOT EXISTS (
           SELECT 1
           FROM crm_identity.customer_channel_identities AS ci
           WHERE ci.identity_id = v_inbound.identity_id
             AND ci.business_id = v_inbound.business_id
             AND ci.channel = v_inbound.channel
             AND ci.channel_account_id = v_inbound.channel_account_id
             AND ci.platform_user_id = v_inbound.platform_user_id
             AND ci.customer_id = v_inbound.customer_id
             AND ci.verification_status = 'verified'
       ) THEN
        RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'customer state read requires a currently verified identity mapping';
    END IF;

    -- Same lock order as state commits: conversation → batch.
    SELECT cs.* INTO v_conv
    FROM crm_runtime.conversation_state AS cs
    WHERE cs.business_id = v_inbound.business_id
      AND cs.channel = v_inbound.channel
      AND cs.channel_account_id = v_inbound.channel_account_id
      AND cs.conversation_id = v_inbound.conversation_id
    FOR SHARE;
    IF NOT FOUND
       OR v_conv.active_batch_id IS DISTINCT FROM p_response_batch_id
       OR v_conv.lease_owner IS DISTINCT FROM p_worker_id
       OR v_conv.lease_generation IS DISTINCT FROM p_lease_generation
       OR v_conv.lease_expires_at <= pg_catalog.clock_timestamp() THEN
        RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'customer state read rejected: stale conversation lease';
    END IF;

    SELECT rb.* INTO v_batch
    FROM crm_runtime.response_batches AS rb
    WHERE rb.response_batch_id = p_response_batch_id
      AND rb.business_id = v_inbound.business_id
      AND rb.channel = v_inbound.channel
      AND rb.channel_account_id = v_inbound.channel_account_id
      AND rb.conversation_id = v_inbound.conversation_id
      AND rb.worker_id = p_worker_id
      AND rb.lease_generation = p_lease_generation
      AND rb.batch_status IN ('claimed','processing')
      AND v_inbound.processing_status IN ('claimed','processing')
      AND v_inbound.received_sequence BETWEEN rb.first_sequence AND rb.last_sequence
    FOR SHARE;
    IF NOT FOUND THEN
        RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'customer state read rejected: stale or mismatched batch lease';
    END IF;

    PERFORM 1
    FROM crm_identity.customer_channel_identities AS ci
    WHERE ci.identity_id = v_inbound.identity_id
      AND ci.business_id = v_inbound.business_id
      AND ci.channel = v_inbound.channel
      AND ci.channel_account_id = v_inbound.channel_account_id
      AND ci.platform_user_id = v_inbound.platform_user_id
      AND ci.customer_id = v_inbound.customer_id
      AND ci.verification_status = 'verified'
    FOR SHARE;
    IF NOT FOUND THEN
        RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'customer identity was revoked before state read';
    END IF;

    SELECT pg_catalog.jsonb_build_object(
        'business_id', cs.business_id,
        'customer_id', cs.customer_id,
        'state_version', cs.state_version,
        'state_document', cs.state_document,
        'state_status', cs.state_status,
        'updated_at', cs.updated_at
    )
    INTO v_result
    FROM crm_runtime.customer_state AS cs
    WHERE cs.business_id = v_inbound.business_id
      AND cs.customer_id = v_inbound.customer_id;

    IF NOT FOUND THEN
        RETURN pg_catalog.jsonb_build_object(
            'business_id', v_inbound.business_id,
            'customer_id', v_inbound.customer_id,
            'state_version', 0,
            'state_document', '{}'::jsonb,
            'state_status', 'active',
            'updated_at', NULL
        );
    END IF;

    RETURN v_result;
END;
$function$;

CREATE OR REPLACE FUNCTION crm_runtime.heartbeat_conversation_lease(
    p_business_id text,
    p_channel text,
    p_channel_account_id text,
    p_conversation_id text,
    p_response_batch_id uuid,
    p_worker_id text,
    p_lease_generation bigint,
    p_lease_seconds integer
)
RETURNS boolean
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, crm_control, crm_identity, crm_runtime
AS $function$
DECLARE
    v_updated boolean;
BEGIN
    IF p_lease_seconds IS NULL OR p_lease_seconds < 5 OR p_lease_seconds > 3600 THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'lease_seconds must be between 5 and 3600';
    END IF;

    UPDATE crm_runtime.conversation_state AS cs
    SET lease_expires_at = pg_catalog.clock_timestamp() + pg_catalog.make_interval(secs => p_lease_seconds::double precision),
        lease_heartbeat_at = pg_catalog.clock_timestamp(),
        row_version = cs.row_version + 1,
        updated_at = pg_catalog.clock_timestamp()
    WHERE cs.business_id = p_business_id
      AND cs.channel = p_channel
      AND cs.channel_account_id = p_channel_account_id
      AND cs.conversation_id = p_conversation_id
      AND cs.active_batch_id = p_response_batch_id
      AND cs.lease_owner = p_worker_id
      AND cs.lease_generation = p_lease_generation
      AND cs.lease_expires_at > pg_catalog.clock_timestamp();

    v_updated := FOUND;
    IF v_updated THEN
        UPDATE crm_runtime.response_batches AS rb
        SET batch_status = 'processing'
        WHERE rb.response_batch_id = p_response_batch_id
          AND rb.business_id = p_business_id
          AND rb.channel = p_channel
          AND rb.channel_account_id = p_channel_account_id
          AND rb.conversation_id = p_conversation_id
          AND rb.worker_id = p_worker_id
          AND rb.lease_generation = p_lease_generation
          AND rb.batch_status IN ('claimed','processing');
        IF NOT FOUND THEN
            RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'conversation lease has no matching batch row';
        END IF;
    END IF;
    RETURN v_updated;
END;
$function$;

CREATE OR REPLACE FUNCTION crm_runtime.complete_conversation_batch(
    p_business_id text,
    p_channel text,
    p_channel_account_id text,
    p_conversation_id text,
    p_response_batch_id uuid,
    p_worker_id text,
    p_lease_generation bigint
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, crm_control, crm_identity, crm_runtime
AS $function$
DECLARE
    v_conv crm_runtime.conversation_state%ROWTYPE;
    v_batch crm_runtime.response_batches%ROWTYPE;
    v_completed_count bigint;
    v_expected_count bigint;
    v_pending_count integer;
    v_first_pending_at timestamptz;
    v_last_pending_at timestamptz;
    v_retry_at timestamptz;
    v_quiet_ms integer;
    v_max_wait_ms integer;
    v_result_status text;
    v_now timestamptz := pg_catalog.clock_timestamp();
BEGIN
    SELECT cs.* INTO v_conv
    FROM crm_runtime.conversation_state AS cs
    WHERE cs.business_id = p_business_id
      AND cs.channel = p_channel
      AND cs.channel_account_id = p_channel_account_id
      AND cs.conversation_id = p_conversation_id
    FOR UPDATE;
    IF NOT FOUND THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'stale_lease');
    END IF;

    IF v_conv.active_batch_id IS DISTINCT FROM p_response_batch_id THEN
        SELECT rb.* INTO v_batch
        FROM crm_runtime.response_batches AS rb
        WHERE rb.response_batch_id = p_response_batch_id
          AND rb.business_id = p_business_id
          AND rb.channel = p_channel
          AND rb.channel_account_id = p_channel_account_id
          AND rb.conversation_id = p_conversation_id
        FOR SHARE;
        IF FOUND AND v_batch.batch_status = 'completed'
           AND v_batch.worker_id = p_worker_id
           AND v_batch.lease_generation = p_lease_generation THEN
            RETURN pg_catalog.jsonb_build_object('outcome', 'duplicate_noop', 'response_batch_id', p_response_batch_id, 'processed_sequence', v_batch.last_sequence);
        END IF;
        RETURN pg_catalog.jsonb_build_object('outcome', 'stale_lease');
    END IF;

    IF v_conv.lease_owner IS DISTINCT FROM p_worker_id
       OR v_conv.lease_generation <> p_lease_generation
       OR v_conv.lease_expires_at <= v_now THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'stale_lease');
    END IF;

    SELECT rb.* INTO v_batch
    FROM crm_runtime.response_batches AS rb
    WHERE rb.response_batch_id = p_response_batch_id
      AND rb.business_id = p_business_id
      AND rb.channel = p_channel
      AND rb.channel_account_id = p_channel_account_id
      AND rb.conversation_id = p_conversation_id
    FOR UPDATE;
    IF FOUND AND v_batch.batch_status = 'completed'
       AND v_batch.worker_id = p_worker_id
       AND v_batch.lease_generation = p_lease_generation THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'duplicate_noop', 'response_batch_id', p_response_batch_id, 'processed_sequence', v_batch.last_sequence);
    END IF;
    IF NOT FOUND OR v_batch.batch_status NOT IN ('claimed','processing')
       OR v_batch.worker_id IS DISTINCT FROM p_worker_id
       OR v_batch.lease_generation IS DISTINCT FROM p_lease_generation
       OR v_batch.first_sequence <> v_conv.processed_sequence + 1 THEN
        RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'batch cannot be completed from its current lease/status/watermark';
    END IF;

    SELECT rr.result_status INTO v_result_status
    FROM crm_runtime.response_results AS rr
    WHERE rr.response_batch_id = p_response_batch_id;

    IF NOT FOUND THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'response_result_missing');
    END IF;

    IF v_result_status = 'guard_approved'
       AND NOT EXISTS (
           SELECT 1
           FROM crm_runtime.outbound_outbox AS oo
           JOIN crm_runtime.response_results AS rr
             ON rr.response_result_id = oo.response_result_id
           WHERE rr.response_batch_id = p_response_batch_id
       ) THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'outbound_intent_missing');
    END IF;

    IF v_result_status <> 'guard_approved'
       AND EXISTS (
           SELECT 1
           FROM crm_runtime.outbound_outbox AS oo
           JOIN crm_runtime.response_results AS rr
             ON rr.response_result_id = oo.response_result_id
           WHERE rr.response_batch_id = p_response_batch_id
       ) THEN
        RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'non-approved response result cannot have an outbound intent';
    END IF;

    -- Global worker lock order: conversation → batch → inbound rows → identity rows.
    -- State commits use the same order; lock every inbound row before any identity row.
    PERFORM 1
    FROM crm_runtime.inbound_messages AS im
    WHERE im.business_id = p_business_id
      AND im.channel = p_channel
      AND im.channel_account_id = p_channel_account_id
      AND im.conversation_id = p_conversation_id
      AND im.received_sequence BETWEEN v_batch.first_sequence AND v_batch.last_sequence
      AND im.processing_status IN ('claimed','processing')
    ORDER BY im.received_sequence
    FOR UPDATE;

    -- Hold current identity mappings stable until the watermark advance commits.
    PERFORM 1
    FROM crm_runtime.inbound_messages AS im
    JOIN crm_identity.customer_channel_identities AS ci
      ON ci.identity_id = im.identity_id
     AND ci.business_id = im.business_id
     AND ci.channel = im.channel
     AND ci.channel_account_id = im.channel_account_id
     AND ci.platform_user_id = im.platform_user_id
     AND ci.customer_id = im.customer_id
    WHERE im.business_id = p_business_id
      AND im.channel = p_channel
      AND im.channel_account_id = p_channel_account_id
      AND im.conversation_id = p_conversation_id
      AND im.received_sequence BETWEEN v_batch.first_sequence AND v_batch.last_sequence
      AND ci.verification_status = 'verified'
    ORDER BY ci.identity_id
    FOR SHARE OF ci;

    -- Completion always requires the CRM state event for every accepted inbound,
    -- regardless of whether the final answer is sent, reviewed or rejected.
    IF NOT EXISTS (
        SELECT 1
        FROM crm_runtime.inbound_messages AS im
        JOIN crm_runtime.customer_state_events AS ev
          ON ev.inbound_message_id = im.inbound_message_id
         AND ev.business_id = im.business_id
         AND ev.customer_id = im.customer_id
        WHERE im.business_id = p_business_id
          AND im.channel = p_channel
          AND im.channel_account_id = p_channel_account_id
          AND im.conversation_id = p_conversation_id
          AND im.received_sequence BETWEEN v_batch.first_sequence AND v_batch.last_sequence
          AND im.processing_status IN ('claimed','processing')
          AND im.identity_status = 'verified'
          AND im.identity_id IS NOT NULL
          AND im.customer_id IS NOT NULL
          AND EXISTS (
              SELECT 1
              FROM crm_identity.customer_channel_identities AS ci
              WHERE ci.identity_id = im.identity_id
                AND ci.business_id = im.business_id
                AND ci.channel = im.channel
                AND ci.channel_account_id = im.channel_account_id
                AND ci.platform_user_id = im.platform_user_id
                AND ci.customer_id = im.customer_id
                AND ci.verification_status = 'verified'
          )
        GROUP BY im.business_id, im.channel, im.channel_account_id, im.conversation_id
        HAVING count(*) = (v_batch.last_sequence - v_batch.first_sequence + 1)
           AND bool_and(ev.merge_status IN ('committed','no_change'))
    ) THEN
        RETURN pg_catalog.jsonb_build_object(
            'outcome', 'customer_state_commit_missing',
            'reason', 'every_inbound_requires_a_terminal_customer_state_event_before_batch_completion'
        );
    END IF;

    v_expected_count := v_batch.last_sequence - v_batch.first_sequence + 1;
    UPDATE crm_runtime.inbound_messages AS im
    SET processing_status = 'completed'
    WHERE im.business_id = p_business_id
      AND im.channel = p_channel
      AND im.channel_account_id = p_channel_account_id
      AND im.conversation_id = p_conversation_id
      AND im.received_sequence BETWEEN v_batch.first_sequence AND v_batch.last_sequence
      AND im.processing_status IN ('claimed','processing');
    GET DIAGNOSTICS v_completed_count = ROW_COUNT;
    IF v_completed_count <> v_expected_count THEN
        RAISE EXCEPTION USING ERRCODE = '55000',
            MESSAGE = pg_catalog.format('batch completion rowcount mismatch: expected %s, updated %s',
                                        v_expected_count, v_completed_count);
    END IF;

    UPDATE crm_runtime.response_batches AS rb
    SET batch_status = 'completed',
        completed_at = v_now
    WHERE rb.response_batch_id = p_response_batch_id;

    SELECT ca.debounce_quiet_ms, ca.debounce_max_wait_ms
    INTO v_quiet_ms, v_max_wait_ms
    FROM crm_control.channel_accounts AS ca
    WHERE ca.business_id = p_business_id
      AND ca.channel = p_channel
      AND ca.channel_account_id = p_channel_account_id;

    SELECT count(*)::integer,
           min(im.received_at),
           max(im.received_at),
           max(im.next_attempt_at) FILTER (WHERE im.next_attempt_at > v_now)
    INTO v_pending_count, v_first_pending_at, v_last_pending_at, v_retry_at
    FROM crm_runtime.inbound_messages AS im
    WHERE im.business_id = p_business_id
      AND im.channel = p_channel
      AND im.channel_account_id = p_channel_account_id
      AND im.conversation_id = p_conversation_id
      AND im.processing_status IN ('accepted','queued','retry');

    UPDATE crm_runtime.conversation_state AS cs
    SET processed_sequence = v_batch.last_sequence,
        active_batch_id = NULL,
        lease_owner = NULL,
        lease_expires_at = NULL,
        lease_heartbeat_at = NULL,
        pending_count = v_pending_count,
        first_pending_at = v_first_pending_at,
        last_pending_at = v_last_pending_at,
        next_attempt_at = CASE
            WHEN v_pending_count = 0 THEN NULL
            ELSE greatest(
                least(
                    v_last_pending_at + pg_catalog.make_interval(secs => v_quiet_ms::double precision / 1000.0),
                    v_first_pending_at + pg_catalog.make_interval(secs => v_max_wait_ms::double precision / 1000.0)
                ),
                coalesce(v_retry_at, '-infinity'::timestamptz)
            )
        END,
        row_version = cs.row_version + 1,
        updated_at = v_now
    WHERE cs.business_id = p_business_id
      AND cs.channel = p_channel
      AND cs.channel_account_id = p_channel_account_id
      AND cs.conversation_id = p_conversation_id;

    RETURN pg_catalog.jsonb_build_object(
        'outcome', 'completed',
        'response_batch_id', p_response_batch_id,
        'processed_sequence', v_batch.last_sequence,
        'message_count', v_completed_count,
        'pending_count', v_pending_count,
        'next_attempt_at', CASE
            WHEN v_pending_count = 0 THEN NULL
            ELSE greatest(
                least(
                    v_last_pending_at + pg_catalog.make_interval(secs => v_quiet_ms::double precision / 1000.0),
                    v_first_pending_at + pg_catalog.make_interval(secs => v_max_wait_ms::double precision / 1000.0)
                ),
                coalesce(v_retry_at, '-infinity'::timestamptz)
            )
        END
    );
END;
$function$;

CREATE OR REPLACE FUNCTION crm_runtime.retry_conversation_batch(
    p_business_id text,
    p_channel text,
    p_channel_account_id text,
    p_conversation_id text,
    p_response_batch_id uuid,
    p_worker_id text,
    p_lease_generation bigint,
    p_retry_at timestamptz,
    p_error_code text
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, crm_control, crm_identity, crm_runtime
AS $function$
DECLARE
    v_conv crm_runtime.conversation_state%ROWTYPE;
    v_batch crm_runtime.response_batches%ROWTYPE;
    v_retry_count bigint;
    v_expected_count bigint;
    v_pending_count integer;
    v_first_pending_at timestamptz;
    v_last_pending_at timestamptz;
    v_existing_retry_at timestamptz;
    v_quiet_ms integer;
    v_max_wait_ms integer;
    v_max_attempts integer;
    v_now timestamptz := pg_catalog.clock_timestamp();
    v_next_attempt_at timestamptz;
BEGIN
    IF p_retry_at IS NULL OR p_retry_at < v_now
       OR coalesce(btrim(p_error_code), '') = '' THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'retry_at must be now/future and error_code is required';
    END IF;

    SELECT cs.* INTO v_conv
    FROM crm_runtime.conversation_state AS cs
    WHERE cs.business_id = p_business_id
      AND cs.channel = p_channel
      AND cs.channel_account_id = p_channel_account_id
      AND cs.conversation_id = p_conversation_id
    FOR UPDATE;
    IF NOT FOUND THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'stale_lease');
    END IF;

    IF v_conv.active_batch_id IS DISTINCT FROM p_response_batch_id THEN
        SELECT rb.* INTO v_batch
        FROM crm_runtime.response_batches AS rb
        WHERE rb.response_batch_id = p_response_batch_id
          AND rb.business_id = p_business_id
          AND rb.channel = p_channel
          AND rb.channel_account_id = p_channel_account_id
          AND rb.conversation_id = p_conversation_id
        FOR SHARE;

        IF FOUND AND v_batch.worker_id = p_worker_id
           AND v_batch.lease_generation = p_lease_generation
           AND v_batch.batch_status = 'retry'
           AND NOT EXISTS (
               SELECT 1 FROM crm_runtime.inbound_messages AS im
               WHERE im.business_id = p_business_id
                 AND im.channel = p_channel
                 AND im.channel_account_id = p_channel_account_id
                 AND im.conversation_id = p_conversation_id
                 AND im.received_sequence BETWEEN v_batch.first_sequence AND v_batch.last_sequence
                 AND (im.processing_status <> 'retry'
                      OR im.last_error_code IS DISTINCT FROM p_error_code
                      OR im.next_attempt_at IS DISTINCT FROM p_retry_at)
           ) THEN
            RETURN pg_catalog.jsonb_build_object('outcome', 'duplicate_noop', 'response_batch_id', p_response_batch_id, 'retry_at', p_retry_at);
        END IF;

        IF FOUND AND v_batch.worker_id = p_worker_id
           AND v_batch.lease_generation = p_lease_generation
           AND v_batch.batch_status = 'dead_letter'
           AND NOT EXISTS (
               SELECT 1 FROM crm_runtime.inbound_messages AS im
               WHERE im.business_id = p_business_id
                 AND im.channel = p_channel
                 AND im.channel_account_id = p_channel_account_id
                 AND im.conversation_id = p_conversation_id
                 AND im.received_sequence BETWEEN v_batch.first_sequence AND v_batch.last_sequence
                 AND (im.processing_status <> 'dead_letter'
                      OR im.last_error_code IS DISTINCT FROM ('max_processing_attempts_exceeded:' || p_error_code))
           ) THEN
            RETURN pg_catalog.jsonb_build_object('outcome', 'duplicate_noop', 'response_batch_id', p_response_batch_id, 'dead_lettered', true);
        END IF;

        RETURN pg_catalog.jsonb_build_object('outcome', 'stale_lease');
    END IF;

    IF v_conv.lease_owner IS DISTINCT FROM p_worker_id
       OR v_conv.lease_generation <> p_lease_generation
       OR v_conv.lease_expires_at <= v_now THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'stale_lease');
    END IF;

    SELECT rb.* INTO v_batch
    FROM crm_runtime.response_batches AS rb
    WHERE rb.response_batch_id = p_response_batch_id
      AND rb.business_id = p_business_id
      AND rb.channel = p_channel
      AND rb.channel_account_id = p_channel_account_id
      AND rb.conversation_id = p_conversation_id
    FOR UPDATE;
    IF NOT FOUND OR v_batch.batch_status NOT IN ('claimed','processing')
       OR v_batch.worker_id IS DISTINCT FROM p_worker_id
       OR v_batch.lease_generation IS DISTINCT FROM p_lease_generation
       OR v_batch.first_sequence <> v_conv.processed_sequence + 1 THEN
        RAISE EXCEPTION USING ERRCODE = '55000', MESSAGE = 'batch cannot be retried from its current lease/status/watermark';
    END IF;

    IF EXISTS (
        SELECT 1
        FROM crm_runtime.response_results AS rr
        WHERE rr.response_batch_id = p_response_batch_id
    ) THEN
        RETURN pg_catalog.jsonb_build_object(
            'outcome', 'response_result_already_finalized',
            'reason', 'resume_create_outbound_or_complete_instead_of_retrying_after_immutable_result'
        );
    END IF;

    v_expected_count := v_batch.last_sequence - v_batch.first_sequence + 1;
    SELECT ca.debounce_quiet_ms, ca.debounce_max_wait_ms, ca.max_processing_attempts
    INTO v_quiet_ms, v_max_wait_ms, v_max_attempts
    FROM crm_control.channel_accounts AS ca
    WHERE ca.business_id = p_business_id
      AND ca.channel = p_channel
      AND ca.channel_account_id = p_channel_account_id;
    IF NOT FOUND THEN
        RAISE EXCEPTION USING ERRCODE = '23503', MESSAGE = 'channel account policy row is missing';
    END IF;

    -- The claim count is incremented once per new attempt. Lease reclamation does not
    -- increment it. When any message in an atomic batch reaches the configured limit,
    -- dead-letter the full range so no later message can pass it silently.
    IF EXISTS (
        SELECT 1
        FROM crm_runtime.inbound_messages AS im
        WHERE im.business_id = p_business_id
          AND im.channel = p_channel
          AND im.channel_account_id = p_channel_account_id
          AND im.conversation_id = p_conversation_id
          AND im.received_sequence BETWEEN v_batch.first_sequence AND v_batch.last_sequence
          AND im.processing_status IN ('claimed','processing')
          AND im.attempt_count >= v_max_attempts
    ) THEN
        UPDATE crm_runtime.inbound_messages AS im
        SET processing_status = 'dead_letter',
            next_attempt_at = NULL,
            last_error_code = 'max_processing_attempts_exceeded:' || p_error_code
        WHERE im.business_id = p_business_id
          AND im.channel = p_channel
          AND im.channel_account_id = p_channel_account_id
          AND im.conversation_id = p_conversation_id
          AND im.received_sequence BETWEEN v_batch.first_sequence AND v_batch.last_sequence
          AND im.processing_status IN ('claimed','processing');
        GET DIAGNOSTICS v_retry_count = ROW_COUNT;
        IF v_retry_count <> v_expected_count THEN
            RAISE EXCEPTION USING ERRCODE = '55000',
                MESSAGE = pg_catalog.format('dead-letter rowcount mismatch: expected %s, updated %s',
                                            v_expected_count, v_retry_count);
        END IF;

        UPDATE crm_runtime.response_batches AS rb
        SET batch_status = 'dead_letter'
        WHERE rb.response_batch_id = p_response_batch_id;

        UPDATE crm_runtime.outbound_outbox AS oo
        SET send_status = 'cancelled',
            last_error_code = 'parent_batch_dead_lettered_before_send',
            updated_at = pg_catalog.clock_timestamp()
        FROM crm_runtime.response_results AS rr
        WHERE rr.response_batch_id = p_response_batch_id
          AND oo.response_result_id = rr.response_result_id
          AND oo.send_status = 'pending';

        INSERT INTO crm_runtime.coordinator_events (
            coordinator_event_id, business_id, channel, channel_account_id,
            conversation_id, response_batch_id, event_type, event_metadata
        )
        VALUES (
            pg_catalog.gen_random_uuid(), p_business_id, p_channel, p_channel_account_id,
            p_conversation_id, p_response_batch_id, 'batch_dead_lettered',
            pg_catalog.jsonb_build_object(
                'worker_id', p_worker_id,
                'lease_generation', p_lease_generation,
                'max_processing_attempts', v_max_attempts,
                'error_code', p_error_code,
                'first_sequence', v_batch.first_sequence,
                'last_sequence', v_batch.last_sequence
            )
        );

        SELECT count(*)::integer,
               min(im.received_at),
               max(im.received_at),
               max(im.next_attempt_at) FILTER (WHERE im.next_attempt_at > v_now)
        INTO v_pending_count, v_first_pending_at, v_last_pending_at, v_existing_retry_at
        FROM crm_runtime.inbound_messages AS im
        WHERE im.business_id = p_business_id
          AND im.channel = p_channel
          AND im.channel_account_id = p_channel_account_id
          AND im.conversation_id = p_conversation_id
          AND im.processing_status IN ('accepted','queued','retry');

        v_next_attempt_at := CASE
            WHEN v_pending_count = 0 THEN NULL
            ELSE greatest(
                least(
                    v_last_pending_at + pg_catalog.make_interval(secs => v_quiet_ms::double precision / 1000.0),
                    v_first_pending_at + pg_catalog.make_interval(secs => v_max_wait_ms::double precision / 1000.0)
                ),
                coalesce(v_existing_retry_at, '-infinity'::timestamptz)
            )
        END;

        UPDATE crm_runtime.conversation_state AS cs
        SET pending_count = v_pending_count,
            first_pending_at = v_first_pending_at,
            last_pending_at = v_last_pending_at,
            active_batch_id = NULL,
            lease_owner = NULL,
            lease_expires_at = NULL,
            lease_heartbeat_at = NULL,
            next_attempt_at = v_next_attempt_at,
            row_version = cs.row_version + 1,
            updated_at = v_now
        WHERE cs.business_id = p_business_id
          AND cs.channel = p_channel
          AND cs.channel_account_id = p_channel_account_id
          AND cs.conversation_id = p_conversation_id;

        RETURN pg_catalog.jsonb_build_object(
            'outcome', 'dead_lettered',
            'response_batch_id', p_response_batch_id,
            'dead_letter_count', v_retry_count,
            'blocks_later_sequences', true,
            'operator_action_required', true
        );
    END IF;

    UPDATE crm_runtime.inbound_messages AS im
    SET processing_status = 'retry',
        next_attempt_at = p_retry_at,
        last_error_code = p_error_code
    WHERE im.business_id = p_business_id
      AND im.channel = p_channel
      AND im.channel_account_id = p_channel_account_id
      AND im.conversation_id = p_conversation_id
      AND im.received_sequence BETWEEN v_batch.first_sequence AND v_batch.last_sequence
      AND im.processing_status IN ('claimed','processing');
    GET DIAGNOSTICS v_retry_count = ROW_COUNT;
    IF v_retry_count <> v_expected_count THEN
        RAISE EXCEPTION USING ERRCODE = '55000',
            MESSAGE = pg_catalog.format('batch retry rowcount mismatch: expected %s, updated %s',
                                        v_expected_count, v_retry_count);
    END IF;

    UPDATE crm_runtime.response_batches AS rb
    SET batch_status = 'retry'
    WHERE rb.response_batch_id = p_response_batch_id;

    SELECT count(*)::integer,
           min(im.received_at),
           max(im.received_at),
           max(im.next_attempt_at) FILTER (WHERE im.next_attempt_at > v_now)
    INTO v_pending_count, v_first_pending_at, v_last_pending_at, v_existing_retry_at
    FROM crm_runtime.inbound_messages AS im
    WHERE im.business_id = p_business_id
      AND im.channel = p_channel
      AND im.channel_account_id = p_channel_account_id
      AND im.conversation_id = p_conversation_id
      AND im.processing_status IN ('accepted','queued','retry');

    v_next_attempt_at := CASE
        WHEN v_pending_count = 0 THEN NULL
        ELSE greatest(
            p_retry_at,
            least(
                v_last_pending_at + pg_catalog.make_interval(secs => v_quiet_ms::double precision / 1000.0),
                v_first_pending_at + pg_catalog.make_interval(secs => v_max_wait_ms::double precision / 1000.0)
            ),
            coalesce(v_existing_retry_at, '-infinity'::timestamptz)
        )
    END;

    UPDATE crm_runtime.conversation_state AS cs
    SET pending_count = v_pending_count,
        first_pending_at = v_first_pending_at,
        last_pending_at = v_last_pending_at,
        active_batch_id = NULL,
        lease_owner = NULL,
        lease_expires_at = NULL,
        lease_heartbeat_at = NULL,
        next_attempt_at = v_next_attempt_at,
        row_version = cs.row_version + 1,
        updated_at = v_now
    WHERE cs.business_id = p_business_id
      AND cs.channel = p_channel
      AND cs.channel_account_id = p_channel_account_id
      AND cs.conversation_id = p_conversation_id;

    RETURN pg_catalog.jsonb_build_object(
        'outcome', 'retry_scheduled',
        'response_batch_id', p_response_batch_id,
        'retry_count', v_retry_count,
        'retry_at', v_next_attempt_at
    );
END;
$function$;

CREATE OR REPLACE FUNCTION crm_runtime.commit_customer_state_delta(
    p_inbound_message_id uuid,
    p_response_batch_id uuid,
    p_worker_id text,
    p_lease_generation bigint,
    p_expected_state_version bigint,
    p_extraction_delta jsonb,
    p_field_provenance jsonb,
    p_warnings jsonb,
    p_candidate_state_document jsonb
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, crm_control, crm_identity, crm_runtime
AS $function$
DECLARE
    v_inbound crm_runtime.inbound_messages%ROWTYPE;
    v_conv crm_runtime.conversation_state%ROWTYPE;
    v_batch crm_runtime.response_batches%ROWTYPE;
    v_state crm_runtime.customer_state%ROWTYPE;
    v_event crm_runtime.customer_state_events%ROWTYPE;
    v_new_version bigint;
BEGIN
    IF p_inbound_message_id IS NULL OR p_response_batch_id IS NULL
       OR coalesce(btrim(p_worker_id), '') = '' OR p_lease_generation IS NULL
       OR p_expected_state_version IS NULL OR p_expected_state_version < 0
       OR p_extraction_delta IS NULL OR pg_catalog.jsonb_typeof(p_extraction_delta) <> 'object'
       OR p_field_provenance IS NULL OR pg_catalog.jsonb_typeof(p_field_provenance) <> 'object'
       OR p_warnings IS NULL OR pg_catalog.jsonb_typeof(p_warnings) <> 'array'
       OR p_candidate_state_document IS NULL OR pg_catalog.jsonb_typeof(p_candidate_state_document) <> 'object' THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'invalid state delta, provenance, warnings, version or lease tuple';
    END IF;

    -- First read identifies the immutable lock scope. The authoritative row is locked below.
    SELECT im.* INTO v_inbound
    FROM crm_runtime.inbound_messages AS im
    WHERE im.inbound_message_id = p_inbound_message_id;
    IF NOT FOUND THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'inbound_not_found');
    END IF;

    -- A terminal event may be replayed only by its current batch lease owner or by
    -- the exact worker/generation that completed the batch. Validate lock scope first.
    SELECT ev.* INTO v_event
    FROM crm_runtime.customer_state_events AS ev
    WHERE ev.inbound_message_id = p_inbound_message_id;

    IF FOUND AND v_event.merge_status IN ('committed','no_change') THEN
        SELECT cs.* INTO v_conv
        FROM crm_runtime.conversation_state AS cs
        WHERE cs.business_id = v_inbound.business_id
          AND cs.channel = v_inbound.channel
          AND cs.channel_account_id = v_inbound.channel_account_id
          AND cs.conversation_id = v_inbound.conversation_id
        FOR UPDATE;

        IF NOT FOUND THEN
            RETURN pg_catalog.jsonb_build_object('outcome', 'stale_lease');
        END IF;

        SELECT rb.* INTO v_batch
        FROM crm_runtime.response_batches AS rb
        WHERE rb.response_batch_id = p_response_batch_id
          AND rb.business_id = v_inbound.business_id
          AND rb.channel = v_inbound.channel
          AND rb.channel_account_id = v_inbound.channel_account_id
          AND rb.conversation_id = v_inbound.conversation_id
          AND v_inbound.received_sequence BETWEEN rb.first_sequence AND rb.last_sequence
        FOR UPDATE;

        IF NOT FOUND
           OR NOT (
               (
                   v_conv.active_batch_id = p_response_batch_id
                   AND v_conv.lease_owner = p_worker_id
                   AND v_conv.lease_generation = p_lease_generation
                   AND v_conv.lease_expires_at > pg_catalog.clock_timestamp()
                   AND v_batch.worker_id = p_worker_id
                   AND v_batch.lease_generation = p_lease_generation
                   AND v_batch.batch_status IN ('claimed','processing')
               )
               OR (
                   v_batch.batch_status = 'completed'
                   AND v_batch.worker_id = p_worker_id
                   AND v_batch.lease_generation = p_lease_generation
               )
           ) THEN
            RETURN pg_catalog.jsonb_build_object('outcome', 'stale_lease');
        END IF;

        SELECT ev.* INTO v_event
        FROM crm_runtime.customer_state_events AS ev
        WHERE ev.inbound_message_id = p_inbound_message_id
        FOR UPDATE;

        IF v_event.merge_status IN ('committed','no_change') THEN
            IF v_event.extraction_delta IS NOT DISTINCT FROM p_extraction_delta
               AND v_event.field_provenance IS NOT DISTINCT FROM p_field_provenance
               AND v_event.warnings IS NOT DISTINCT FROM p_warnings THEN
                RETURN pg_catalog.jsonb_build_object(
                    'outcome', 'duplicate_noop',
                    'committed_state_version', v_event.committed_state_version
                );
            END IF;

            INSERT INTO crm_runtime.customer_state_event_conflicts AS current_conflict (
                customer_state_event_conflict_id, customer_state_event_id,
                conflicting_extraction_delta, conflicting_field_provenance, conflicting_warnings
            )
            VALUES (
                pg_catalog.gen_random_uuid(), v_event.customer_state_event_id,
                p_extraction_delta, p_field_provenance, p_warnings
            )
            ON CONFLICT (
                customer_state_event_id, conflicting_extraction_delta,
                conflicting_field_provenance, conflicting_warnings
            )
            DO UPDATE SET
                last_seen_at = pg_catalog.clock_timestamp(),
                occurrence_count = current_conflict.occurrence_count + 1;

            RETURN pg_catalog.jsonb_build_object(
                'outcome', 'review_required',
                'reason', 'terminal_event_replayed_with_changed_extraction_evidence',
                'committed_state_version', v_event.committed_state_version
            );
        END IF;
    END IF;

    -- Worker lock order is conversation → batch → inbound → customer state → state event.
    SELECT cs.* INTO v_conv
    FROM crm_runtime.conversation_state AS cs
    WHERE cs.business_id = v_inbound.business_id
      AND cs.channel = v_inbound.channel
      AND cs.channel_account_id = v_inbound.channel_account_id
      AND cs.conversation_id = v_inbound.conversation_id
    FOR UPDATE;
    IF NOT FOUND
       OR v_conv.active_batch_id IS DISTINCT FROM p_response_batch_id
       OR v_conv.lease_owner IS DISTINCT FROM p_worker_id
       OR v_conv.lease_generation <> p_lease_generation
       OR v_conv.lease_expires_at <= pg_catalog.clock_timestamp() THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'stale_lease');
    END IF;

    SELECT rb.* INTO v_batch
    FROM crm_runtime.response_batches AS rb
    WHERE rb.response_batch_id = p_response_batch_id
      AND rb.business_id = v_inbound.business_id
      AND rb.channel = v_inbound.channel
      AND rb.channel_account_id = v_inbound.channel_account_id
      AND rb.conversation_id = v_inbound.conversation_id
    FOR UPDATE;
    IF NOT FOUND
       OR v_batch.worker_id IS DISTINCT FROM p_worker_id
       OR v_batch.lease_generation IS DISTINCT FROM p_lease_generation
       OR v_batch.batch_status NOT IN ('claimed','processing')
       OR v_inbound.received_sequence NOT BETWEEN v_batch.first_sequence AND v_batch.last_sequence THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'stale_lease');
    END IF;

    SELECT im.* INTO v_inbound
    FROM crm_runtime.inbound_messages AS im
    WHERE im.inbound_message_id = p_inbound_message_id
    FOR UPDATE;
    IF NOT FOUND
       OR v_inbound.identity_status <> 'verified'
       OR v_inbound.identity_id IS NULL
       OR v_inbound.customer_id IS NULL
       OR NOT EXISTS (
           SELECT 1 FROM crm_identity.customer_channel_identities AS ci
           WHERE ci.identity_id = v_inbound.identity_id
             AND ci.business_id = v_inbound.business_id
             AND ci.channel = v_inbound.channel
             AND ci.channel_account_id = v_inbound.channel_account_id
             AND ci.platform_user_id = v_inbound.platform_user_id
             AND ci.customer_id = v_inbound.customer_id
             AND ci.verification_status = 'verified'
       )
       OR v_inbound.processing_status NOT IN ('claimed','processing') THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'identity_or_message_not_eligible');
    END IF;

    PERFORM 1
    FROM crm_identity.customer_channel_identities AS ci
    WHERE ci.identity_id = v_inbound.identity_id
      AND ci.business_id = v_inbound.business_id
      AND ci.channel = v_inbound.channel
      AND ci.channel_account_id = v_inbound.channel_account_id
      AND ci.platform_user_id = v_inbound.platform_user_id
      AND ci.customer_id = v_inbound.customer_id
      AND ci.verification_status = 'verified'
    FOR SHARE;
    IF NOT FOUND THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'identity_or_message_not_eligible');
    END IF;

    INSERT INTO crm_runtime.customer_state (business_id, customer_id)
    VALUES (v_inbound.business_id, v_inbound.customer_id)
    ON CONFLICT (business_id, customer_id) DO NOTHING;

    SELECT cs.* INTO v_state
    FROM crm_runtime.customer_state AS cs
    WHERE cs.business_id = v_inbound.business_id
      AND cs.customer_id = v_inbound.customer_id
    FOR UPDATE;

    INSERT INTO crm_runtime.customer_state_events (
        customer_state_event_id, business_id, customer_id, inbound_message_id,
        expected_state_version, merge_status, extraction_delta, field_provenance, warnings
    )
    VALUES (
        pg_catalog.gen_random_uuid(), v_inbound.business_id, v_inbound.customer_id,
        p_inbound_message_id, p_expected_state_version, 'pending',
        p_extraction_delta, p_field_provenance, p_warnings
    )
    ON CONFLICT (inbound_message_id) DO NOTHING;

    SELECT ev.* INTO v_event
    FROM crm_runtime.customer_state_events AS ev
    WHERE ev.inbound_message_id = p_inbound_message_id
    FOR UPDATE;

    IF v_event.extraction_delta IS DISTINCT FROM p_extraction_delta
       OR v_event.field_provenance IS DISTINCT FROM p_field_provenance
       OR v_event.warnings IS DISTINCT FROM p_warnings THEN
        INSERT INTO crm_runtime.customer_state_event_conflicts AS current_conflict (
            customer_state_event_conflict_id, customer_state_event_id,
            conflicting_extraction_delta, conflicting_field_provenance, conflicting_warnings
        )
        VALUES (
            pg_catalog.gen_random_uuid(), v_event.customer_state_event_id,
            p_extraction_delta, p_field_provenance, p_warnings
        )
        ON CONFLICT (
            customer_state_event_id, conflicting_extraction_delta,
            conflicting_field_provenance, conflicting_warnings
        )
        DO UPDATE SET
            last_seen_at = pg_catalog.clock_timestamp(),
            occurrence_count = current_conflict.occurrence_count + 1;

        RETURN pg_catalog.jsonb_build_object(
            'outcome', 'review_required',
            'reason', 'stored_extraction_evidence_mismatch',
            'state_version', v_state.state_version
        );
    END IF;

    IF v_event.merge_status IN ('committed','no_change') THEN
        RETURN pg_catalog.jsonb_build_object(
            'outcome', 'duplicate_noop',
            'state_version', v_state.state_version,
            'committed_state_version', v_event.committed_state_version
        );
    END IF;

    IF v_event.merge_status IN ('rejected','review_required') THEN
        RETURN pg_catalog.jsonb_build_object(
            'outcome', v_event.merge_status,
            'state_version', v_state.state_version
        );
    END IF;

    IF v_state.state_status <> 'active' THEN
        UPDATE crm_runtime.customer_state_events AS ev
        SET merge_status = 'review_required'
        WHERE ev.customer_state_event_id = v_event.customer_state_event_id;
        RETURN pg_catalog.jsonb_build_object('outcome', 'review_required', 'reason', 'customer_state_not_active');
    END IF;

    IF p_expected_state_version <> v_state.state_version THEN
        UPDATE crm_runtime.customer_state_events AS ev
        SET merge_status = 'conflict'
        WHERE ev.customer_state_event_id = v_event.customer_state_event_id;
        RETURN pg_catalog.jsonb_build_object(
            'outcome', 'version_conflict',
            'expected_state_version', p_expected_state_version,
            'current_state_version', v_state.state_version
        );
    END IF;

    IF p_candidate_state_document IS NOT DISTINCT FROM v_state.state_document THEN
        UPDATE crm_runtime.customer_state_events AS ev
        SET expected_state_version = p_expected_state_version,
            merge_status = 'no_change',
            committed_state_version = v_state.state_version,
            committed_at = pg_catalog.clock_timestamp()
        WHERE ev.customer_state_event_id = v_event.customer_state_event_id;

        RETURN pg_catalog.jsonb_build_object(
            'outcome', 'no_change',
            'business_id', v_inbound.business_id,
            'customer_id', v_inbound.customer_id,
            'state_version', v_state.state_version
        );
    END IF;

    IF p_extraction_delta = '{}'::jsonb THEN
        UPDATE crm_runtime.customer_state_events AS ev
        SET merge_status = 'review_required'
        WHERE ev.customer_state_event_id = v_event.customer_state_event_id;
        RETURN pg_catalog.jsonb_build_object(
            'outcome', 'review_required',
            'reason', 'empty_delta_cannot_change_customer_state_document',
            'state_version', v_state.state_version
        );
    END IF;

    v_new_version := v_state.state_version + 1;
    UPDATE crm_runtime.customer_state AS cs
    SET state_version = v_new_version,
        state_document = p_candidate_state_document,
        updated_at = pg_catalog.clock_timestamp()
    WHERE cs.business_id = v_inbound.business_id
      AND cs.customer_id = v_inbound.customer_id;

    UPDATE crm_runtime.customer_state_events AS ev
    SET expected_state_version = p_expected_state_version,
        merge_status = 'committed',
        committed_state_version = v_new_version,
        committed_at = pg_catalog.clock_timestamp()
    WHERE ev.customer_state_event_id = v_event.customer_state_event_id;

    RETURN pg_catalog.jsonb_build_object(
        'outcome', 'committed',
        'business_id', v_inbound.business_id,
        'customer_id', v_inbound.customer_id,
        'previous_state_version', v_state.state_version,
        'state_version', v_new_version
    );
END;
$function$;

CREATE OR REPLACE FUNCTION crm_runtime.commit_response_result(
    p_business_id text,
    p_channel text,
    p_channel_account_id text,
    p_conversation_id text,
    p_response_batch_id uuid,
    p_worker_id text,
    p_lease_generation bigint,
    p_result_status text,
    p_response_text text,
    p_response_payload jsonb,
    p_guard_decision jsonb
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, crm_control, crm_identity, crm_runtime
AS $function$
DECLARE
    v_conv crm_runtime.conversation_state%ROWTYPE;
    v_batch crm_runtime.response_batches%ROWTYPE;
    v_existing crm_runtime.response_results%ROWTYPE;
    v_result_id uuid;
    v_active_lease boolean := false;
    v_completed_replay boolean := false;
BEGIN
    IF coalesce(btrim(p_business_id), '') = ''
       OR coalesce(btrim(p_channel), '') = ''
       OR coalesce(btrim(p_channel_account_id), '') = ''
       OR coalesce(btrim(p_conversation_id), '') = ''
       OR p_response_batch_id IS NULL
       OR coalesce(btrim(p_worker_id), '') = ''
       OR p_lease_generation IS NULL OR p_lease_generation < 1
       OR p_result_status IS NULL
       OR p_result_status NOT IN ('guard_approved','review_required','rejected')
       OR p_response_payload IS NULL OR pg_catalog.jsonb_typeof(p_response_payload) <> 'object'
       OR p_guard_decision IS NULL OR pg_catalog.jsonb_typeof(p_guard_decision) <> 'object'
       OR (p_result_status = 'guard_approved' AND coalesce(btrim(p_response_text), '') = '') THEN
        RAISE EXCEPTION USING ERRCODE = '22023',
            MESSAGE = 'invalid response result; failed processing must use retry_conversation_batch';
    END IF;

    -- Global lock order: conversation_state → response_batches → response_results.
    SELECT cs.* INTO v_conv
    FROM crm_runtime.conversation_state AS cs
    WHERE cs.business_id = p_business_id
      AND cs.channel = p_channel
      AND cs.channel_account_id = p_channel_account_id
      AND cs.conversation_id = p_conversation_id
    FOR UPDATE;
    IF NOT FOUND THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'stale_lease');
    END IF;

    SELECT rb.* INTO v_batch
    FROM crm_runtime.response_batches AS rb
    WHERE rb.response_batch_id = p_response_batch_id
      AND rb.business_id = p_business_id
      AND rb.channel = p_channel
      AND rb.channel_account_id = p_channel_account_id
      AND rb.conversation_id = p_conversation_id
    FOR UPDATE;
    IF NOT FOUND THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'stale_lease');
    END IF;

    v_active_lease :=
        v_conv.active_batch_id = p_response_batch_id
        AND v_conv.lease_owner = p_worker_id
        AND v_conv.lease_generation = p_lease_generation
        AND v_conv.lease_expires_at > pg_catalog.clock_timestamp()
        AND v_batch.worker_id = p_worker_id
        AND v_batch.lease_generation = p_lease_generation
        AND v_batch.batch_status IN ('claimed','processing');

    v_completed_replay :=
        v_batch.batch_status = 'completed'
        AND v_batch.worker_id = p_worker_id
        AND v_batch.lease_generation = p_lease_generation;

    IF NOT v_active_lease AND NOT v_completed_replay THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'stale_lease');
    END IF;

    -- Only a caller still owning the active lease or the exact completed generation
    -- may replay/compare an immutable result. This prevents stale workers from writing
    -- conflict evidence after their lease has been fenced.
    SELECT rr.* INTO v_existing
    FROM crm_runtime.response_results AS rr
    WHERE rr.response_batch_id = p_response_batch_id
    FOR UPDATE;

    IF FOUND THEN
        IF v_existing.business_id IS DISTINCT FROM p_business_id
           OR v_existing.channel IS DISTINCT FROM p_channel
           OR v_existing.channel_account_id IS DISTINCT FROM p_channel_account_id
           OR v_existing.conversation_id IS DISTINCT FROM p_conversation_id THEN
            RETURN pg_catalog.jsonb_build_object('outcome', 'scope_mismatch');
        END IF;

        IF v_existing.result_status = p_result_status
           AND v_existing.response_text IS NOT DISTINCT FROM p_response_text
           AND v_existing.response_payload = p_response_payload
           AND v_existing.guard_decision = p_guard_decision THEN
            RETURN pg_catalog.jsonb_build_object(
                'outcome', 'duplicate_noop',
                'response_result_id', v_existing.response_result_id,
                'result_status', v_existing.result_status
            );
        END IF;

        INSERT INTO crm_runtime.response_result_conflicts AS current_conflict (
            response_result_conflict_id, response_result_id, conflicting_result_status,
            conflicting_response_text, conflicting_response_payload, conflicting_guard_decision
        )
        VALUES (
            pg_catalog.gen_random_uuid(), v_existing.response_result_id, p_result_status,
            p_response_text, p_response_payload, p_guard_decision
        )
        ON CONFLICT (
            response_result_id, conflicting_result_status, conflicting_response_text,
            conflicting_response_payload, conflicting_guard_decision
        )
        DO UPDATE SET
            last_seen_at = pg_catalog.clock_timestamp(),
            occurrence_count = current_conflict.occurrence_count + 1;

        RETURN pg_catalog.jsonb_build_object(
            'outcome', 'review_required',
            'reason', 'response_result_for_batch_is_immutable',
            'response_result_id', v_existing.response_result_id
        );
    END IF;

    -- A completed batch can only replay its existing result; it cannot create a new one.
    IF NOT v_active_lease THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'stale_lease');
    END IF;

    IF p_result_status = 'guard_approved' THEN
        -- Hold current mapping rows through the Guard decision commit.
        PERFORM 1
        FROM crm_runtime.inbound_messages AS im
        JOIN crm_identity.customer_channel_identities AS ci
          ON ci.identity_id = im.identity_id
         AND ci.business_id = im.business_id
         AND ci.channel = im.channel
         AND ci.channel_account_id = im.channel_account_id
         AND ci.platform_user_id = im.platform_user_id
         AND ci.customer_id = im.customer_id
        WHERE im.business_id = p_business_id
          AND im.channel = p_channel
          AND im.channel_account_id = p_channel_account_id
          AND im.conversation_id = p_conversation_id
          AND im.received_sequence BETWEEN v_batch.first_sequence AND v_batch.last_sequence
          AND im.processing_status IN ('claimed','processing')
          AND im.identity_status = 'verified'
          AND ci.verification_status = 'verified'
        ORDER BY ci.identity_id
        FOR SHARE OF ci;

        -- Recheck after locking. A revocation committed before the share lock means
        -- approval is blocked; a concurrent revocation waits until this transaction ends.
        IF EXISTS (
            SELECT 1
            FROM crm_runtime.inbound_messages AS im
            WHERE im.business_id = p_business_id
              AND im.channel = p_channel
              AND im.channel_account_id = p_channel_account_id
              AND im.conversation_id = p_conversation_id
              AND im.received_sequence BETWEEN v_batch.first_sequence AND v_batch.last_sequence
              AND (
                  im.processing_status NOT IN ('claimed','processing')
                  OR im.identity_status <> 'verified'
                  OR im.identity_id IS NULL
                  OR im.customer_id IS NULL
                  OR NOT EXISTS (
                      SELECT 1
                      FROM crm_identity.customer_channel_identities AS ci
                      WHERE ci.identity_id = im.identity_id
                        AND ci.business_id = im.business_id
                        AND ci.channel = im.channel
                        AND ci.channel_account_id = im.channel_account_id
                        AND ci.platform_user_id = im.platform_user_id
                        AND ci.customer_id = im.customer_id
                        AND ci.verification_status = 'verified'
                  )
              )
        ) THEN
            RETURN pg_catalog.jsonb_build_object('outcome', 'identity_not_currently_verified');
        END IF;

        IF NOT EXISTS (
            SELECT 1
            FROM crm_runtime.inbound_messages AS im
            JOIN crm_runtime.customer_state_events AS ev
              ON ev.inbound_message_id = im.inbound_message_id
             AND ev.business_id = im.business_id
             AND ev.customer_id = im.customer_id
            WHERE im.business_id = p_business_id
              AND im.channel = p_channel
              AND im.channel_account_id = p_channel_account_id
              AND im.conversation_id = p_conversation_id
              AND im.received_sequence BETWEEN v_batch.first_sequence AND v_batch.last_sequence
              AND im.processing_status IN ('claimed','processing')
              AND im.identity_status = 'verified'
              AND im.identity_id IS NOT NULL
              AND im.customer_id IS NOT NULL
              AND EXISTS (
                  SELECT 1
                  FROM crm_identity.customer_channel_identities AS ci
                  WHERE ci.identity_id = im.identity_id
                    AND ci.business_id = im.business_id
                    AND ci.channel = im.channel
                    AND ci.channel_account_id = im.channel_account_id
                    AND ci.platform_user_id = im.platform_user_id
                    AND ci.customer_id = im.customer_id
                    AND ci.verification_status = 'verified'
              )
            GROUP BY im.business_id, im.channel, im.channel_account_id, im.conversation_id
            HAVING count(*) = (v_batch.last_sequence - v_batch.first_sequence + 1)
               AND bool_and(ev.merge_status IN ('committed','no_change'))
        ) THEN
            RETURN pg_catalog.jsonb_build_object(
                'outcome', 'customer_state_commit_missing',
                'reason', 'guard_approved_requires_committed_or_no_change_event_for_every_inbound'
            );
        END IF;
    END IF;

    v_result_id := pg_catalog.gen_random_uuid();
    INSERT INTO crm_runtime.response_results (
        response_result_id, response_batch_id, business_id, channel,
        channel_account_id, conversation_id, result_status,
        response_text, response_payload, guard_decision
    )
    VALUES (
        v_result_id, p_response_batch_id, p_business_id, p_channel,
        p_channel_account_id, p_conversation_id, p_result_status,
        p_response_text, p_response_payload, p_guard_decision
    )
    ON CONFLICT (response_batch_id) DO NOTHING;

    IF FOUND THEN
        RETURN pg_catalog.jsonb_build_object(
            'outcome', 'committed',
            'response_result_id', v_result_id,
            'response_batch_id', p_response_batch_id,
            'result_status', p_result_status
        );
    END IF;

    SELECT rr.* INTO v_existing
    FROM crm_runtime.response_results AS rr
    WHERE rr.response_batch_id = p_response_batch_id
    FOR UPDATE;

    IF v_existing.result_status = p_result_status
       AND v_existing.response_text IS NOT DISTINCT FROM p_response_text
       AND v_existing.response_payload = p_response_payload
       AND v_existing.guard_decision = p_guard_decision THEN
        RETURN pg_catalog.jsonb_build_object(
            'outcome', 'duplicate_noop',
            'response_result_id', v_existing.response_result_id,
            'result_status', v_existing.result_status
        );
    END IF;

    INSERT INTO crm_runtime.response_result_conflicts AS current_conflict (
        response_result_conflict_id, response_result_id, conflicting_result_status,
        conflicting_response_text, conflicting_response_payload, conflicting_guard_decision
    )
    VALUES (
        pg_catalog.gen_random_uuid(), v_existing.response_result_id, p_result_status,
        p_response_text, p_response_payload, p_guard_decision
    )
    ON CONFLICT (
        response_result_id, conflicting_result_status, conflicting_response_text,
        conflicting_response_payload, conflicting_guard_decision
    )
    DO UPDATE SET
        last_seen_at = pg_catalog.clock_timestamp(),
        occurrence_count = current_conflict.occurrence_count + 1;

    RETURN pg_catalog.jsonb_build_object(
        'outcome', 'review_required',
        'reason', 'response_result_for_batch_is_immutable',
        'response_result_id', v_existing.response_result_id
    );
END;
$function$;

CREATE OR REPLACE FUNCTION crm_runtime.create_outbound_intent(
    p_response_result_id uuid,
    p_send_idempotency_key text
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, crm_control, crm_identity, crm_runtime
AS $function$
DECLARE
    v_result record;
    v_existing crm_runtime.outbound_outbox%ROWTYPE;
    v_new_id uuid;
    v_message_count bigint;
    v_recipient_endpoint_id text;
    v_all_verified boolean;
    v_message_payload jsonb;
BEGIN
    IF p_response_result_id IS NULL OR coalesce(btrim(p_send_idempotency_key), '') = '' THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'response result and send idempotency key are required';
    END IF;

    PERFORM pg_catalog.pg_advisory_xact_lock(
        pg_catalog.hashtextextended('response:' || p_response_result_id::text, 3)
    );
    PERFORM pg_catalog.pg_advisory_xact_lock(
        pg_catalog.hashtextextended('send:' || p_send_idempotency_key, 4)
    );

    -- Read the immutable scope first, then acquire row locks in coordinator order:
    -- conversation_state → response_batches → response_results.
    SELECT rr.response_result_id, rr.business_id, rr.channel, rr.channel_account_id,
           rr.conversation_id, rr.result_status, rr.response_text, rr.response_payload,
           rb.first_sequence, rb.last_sequence, rb.batch_status
    INTO v_result
    FROM crm_runtime.response_results AS rr
    JOIN crm_runtime.response_batches AS rb
      ON rb.response_batch_id = rr.response_batch_id
     AND rb.business_id = rr.business_id
     AND rb.channel = rr.channel
     AND rb.channel_account_id = rr.channel_account_id
     AND rb.conversation_id = rr.conversation_id
    WHERE rr.response_result_id = p_response_result_id;

    IF NOT FOUND OR v_result.result_status <> 'guard_approved' THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'not_guard_approved');
    END IF;

    PERFORM 1
    FROM crm_runtime.conversation_state AS cs
    WHERE cs.business_id = v_result.business_id
      AND cs.channel = v_result.channel
      AND cs.channel_account_id = v_result.channel_account_id
      AND cs.conversation_id = v_result.conversation_id
    FOR SHARE;
    IF NOT FOUND THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'conversation_not_found');
    END IF;

    SELECT rr.response_result_id, rr.business_id, rr.channel, rr.channel_account_id,
           rr.conversation_id, rr.result_status, rr.response_text, rr.response_payload,
           rb.first_sequence, rb.last_sequence, rb.batch_status
    INTO v_result
    FROM crm_runtime.response_results AS rr
    JOIN crm_runtime.response_batches AS rb
      ON rb.response_batch_id = rr.response_batch_id
     AND rb.business_id = rr.business_id
     AND rb.channel = rr.channel
     AND rb.channel_account_id = rr.channel_account_id
     AND rb.conversation_id = rr.conversation_id
    WHERE rr.response_result_id = p_response_result_id
    FOR KEY SHARE OF rr, rb;

    IF NOT FOUND OR v_result.result_status <> 'guard_approved' THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'not_guard_approved');
    END IF;

    -- conversation_id is the trusted channel destination key (chat/thread endpoint).
    -- platform_user_id identifies the sender/person and is deliberately not used as a send target.
    v_recipient_endpoint_id := v_result.conversation_id;

    v_message_payload := CASE
        WHEN v_result.response_payload = '{}'::jsonb
        THEN pg_catalog.jsonb_build_object('text', v_result.response_text)
        ELSE v_result.response_payload
    END;

    -- Enforce one send intent for a single Guard-approved response result.
    SELECT oo.* INTO v_existing
    FROM crm_runtime.outbound_outbox AS oo
    WHERE oo.response_result_id = p_response_result_id
    FOR UPDATE;
    IF FOUND THEN
        IF v_existing.send_idempotency_key = p_send_idempotency_key
           AND v_existing.recipient_endpoint_id = v_recipient_endpoint_id
           AND v_existing.message_payload = v_message_payload THEN
            RETURN pg_catalog.jsonb_build_object(
                'outcome', 'duplicate_noop',
                'outbound_intent_id', v_existing.outbound_intent_id,
                'send_status', v_existing.send_status
            );
        END IF;
        INSERT INTO crm_runtime.outbound_intent_conflicts AS current_conflict (
            outbound_intent_conflict_id, outbound_intent_id,
            conflicting_response_result_id, conflicting_send_idempotency_key,
            conflicting_conversation_id, conflicting_recipient_endpoint_id,
            conflicting_message_payload
        )
        VALUES (
            pg_catalog.gen_random_uuid(), v_existing.outbound_intent_id,
            p_response_result_id, p_send_idempotency_key,
            v_result.conversation_id, v_recipient_endpoint_id, v_message_payload
        )
        ON CONFLICT (
            outbound_intent_id, conflicting_response_result_id, conflicting_send_idempotency_key,
            conflicting_conversation_id, conflicting_recipient_endpoint_id, conflicting_message_payload
        )
        DO UPDATE SET
            last_seen_at = pg_catalog.clock_timestamp(),
            occurrence_count = current_conflict.occurrence_count + 1;
        RETURN pg_catalog.jsonb_build_object(
            'outcome', 'review_required',
            'reason', 'response_result_already_has_an_outbound_intent',
            'outbound_intent_id', v_existing.outbound_intent_id
        );
    END IF;

    IF v_result.batch_status NOT IN ('claimed','processing') THEN
        RETURN pg_catalog.jsonb_build_object(
            'outcome', 'batch_not_open_for_new_outbound_intent',
            'batch_status', v_result.batch_status
        );
    END IF;

    PERFORM 1
    FROM crm_runtime.inbound_messages AS im
    JOIN crm_identity.customer_channel_identities AS ci
      ON ci.identity_id = im.identity_id
     AND ci.business_id = im.business_id
     AND ci.channel = im.channel
     AND ci.channel_account_id = im.channel_account_id
     AND ci.platform_user_id = im.platform_user_id
     AND ci.customer_id = im.customer_id
    WHERE im.business_id = v_result.business_id
      AND im.channel = v_result.channel
      AND im.channel_account_id = v_result.channel_account_id
      AND im.conversation_id = v_result.conversation_id
      AND im.received_sequence BETWEEN v_result.first_sequence AND v_result.last_sequence
      AND ci.verification_status = 'verified'
    ORDER BY ci.identity_id
    FOR SHARE OF ci;

    SELECT count(*),
           bool_and(im.identity_status = 'verified' AND im.identity_id IS NOT NULL AND im.customer_id IS NOT NULL AND EXISTS (
               SELECT 1 FROM crm_identity.customer_channel_identities AS ci
               WHERE ci.identity_id = im.identity_id
                 AND ci.business_id = im.business_id
                 AND ci.channel = im.channel
                 AND ci.channel_account_id = im.channel_account_id
                 AND ci.platform_user_id = im.platform_user_id
                 AND ci.customer_id = im.customer_id
                 AND ci.verification_status = 'verified'
           ))
    INTO v_message_count, v_all_verified
    FROM crm_runtime.inbound_messages AS im
    WHERE im.business_id = v_result.business_id
      AND im.channel = v_result.channel
      AND im.channel_account_id = v_result.channel_account_id
      AND im.conversation_id = v_result.conversation_id
      AND im.received_sequence BETWEEN v_result.first_sequence AND v_result.last_sequence
      AND im.processing_status IN ('claimed','processing','completed');

    IF coalesce(v_message_count, 0) <> (v_result.last_sequence - v_result.first_sequence + 1)
       OR coalesce(v_all_verified, false) = false THEN
        RETURN pg_catalog.jsonb_build_object(
            'outcome', 'review_required',
            'reason', 'batch_messages_missing_or_identity_not_verified'
        );
    END IF;

    SELECT oo.* INTO v_existing
    FROM crm_runtime.outbound_outbox AS oo
    WHERE oo.business_id = v_result.business_id
      AND oo.channel = v_result.channel
      AND oo.channel_account_id = v_result.channel_account_id
      AND oo.send_idempotency_key = p_send_idempotency_key
    FOR UPDATE;
    IF FOUND THEN
        INSERT INTO crm_runtime.outbound_intent_conflicts AS current_conflict (
            outbound_intent_conflict_id, outbound_intent_id,
            conflicting_response_result_id, conflicting_send_idempotency_key,
            conflicting_conversation_id, conflicting_recipient_endpoint_id,
            conflicting_message_payload
        )
        VALUES (
            pg_catalog.gen_random_uuid(), v_existing.outbound_intent_id,
            p_response_result_id, p_send_idempotency_key,
            v_result.conversation_id, v_recipient_endpoint_id, v_message_payload
        )
        ON CONFLICT (
            outbound_intent_id, conflicting_response_result_id, conflicting_send_idempotency_key,
            conflicting_conversation_id, conflicting_recipient_endpoint_id, conflicting_message_payload
        )
        DO UPDATE SET
            last_seen_at = pg_catalog.clock_timestamp(),
            occurrence_count = current_conflict.occurrence_count + 1;
        RETURN pg_catalog.jsonb_build_object(
            'outcome', 'review_required',
            'reason', 'send_idempotency_key_reused_with_different_intent',
            'outbound_intent_id', v_existing.outbound_intent_id
        );
    END IF;

    v_new_id := pg_catalog.gen_random_uuid();
    INSERT INTO crm_runtime.outbound_outbox (
        outbound_intent_id, business_id, channel, channel_account_id,
        conversation_id, response_result_id, send_idempotency_key,
        recipient_endpoint_id, message_payload
    )
    VALUES (
        v_new_id, v_result.business_id, v_result.channel, v_result.channel_account_id,
        v_result.conversation_id, p_response_result_id, p_send_idempotency_key,
        v_recipient_endpoint_id, v_message_payload
    );

    RETURN pg_catalog.jsonb_build_object('outcome', 'created', 'outbound_intent_id', v_new_id);
END;
$function$;

CREATE OR REPLACE FUNCTION crm_runtime.claim_outbound_intent(
    p_business_id text,
    p_channel text,
    p_channel_account_id text,
    p_worker_id text
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, crm_control, crm_identity, crm_runtime
AS $function$
DECLARE
    v_outbox crm_runtime.outbound_outbox%ROWTYPE;
    v_candidate record;
    v_identity_count bigint;
BEGIN
    IF coalesce(btrim(p_business_id), '') = ''
       OR coalesce(btrim(p_channel), '') = ''
       OR coalesce(btrim(p_channel_account_id), '') = ''
       OR coalesce(btrim(p_worker_id), '') = '' THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'outbound claim scope and worker are required';
    END IF;

    -- Account share lock is acquired before identity/outbox work. Disabling the account
    -- waits for this short claim transaction; future claims are blocked.
    PERFORM 1
    FROM crm_control.channel_accounts AS ca
    WHERE ca.business_id = p_business_id
      AND ca.channel = p_channel
      AND ca.channel_account_id = p_channel_account_id
      AND ca.enabled = true
      AND ca.verification_status = 'verified'
    FOR SHARE;
    IF NOT FOUND THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'channel_account_disabled_or_unverified');
    END IF;

    -- Do not lock the outbox row before the identity rows: intent creation uses
    -- conversation → batch/result → identity → outbox order. The conditional UPDATE
    -- below is the final concurrency arbiter if another sender wins the same candidate.
    SELECT oo.outbound_intent_id, oo.conversation_id, rb.first_sequence, rb.last_sequence
    INTO v_candidate
    FROM crm_runtime.outbound_outbox AS oo
    JOIN crm_runtime.response_results AS rr
      ON rr.response_result_id = oo.response_result_id
     AND rr.business_id = oo.business_id
     AND rr.channel = oo.channel
     AND rr.channel_account_id = oo.channel_account_id
     AND rr.conversation_id = oo.conversation_id
    JOIN crm_runtime.response_batches AS rb
      ON rb.response_batch_id = rr.response_batch_id
     AND rb.business_id = rr.business_id
     AND rb.channel = rr.channel
     AND rb.channel_account_id = rr.channel_account_id
     AND rb.conversation_id = rr.conversation_id
    WHERE oo.business_id = p_business_id
      AND oo.channel = p_channel
      AND oo.channel_account_id = p_channel_account_id
      AND oo.send_status = 'pending'
      AND rr.result_status = 'guard_approved'
      AND rb.batch_status = 'completed'
      AND NOT EXISTS (
          SELECT 1
          FROM crm_runtime.inbound_messages AS im
          WHERE im.business_id = oo.business_id
            AND im.channel = oo.channel
            AND im.channel_account_id = oo.channel_account_id
            AND im.conversation_id = oo.conversation_id
            AND im.received_sequence BETWEEN rb.first_sequence AND rb.last_sequence
            AND (
                im.processing_status <> 'completed'
                OR im.identity_status <> 'verified'
                OR im.identity_id IS NULL
                OR im.customer_id IS NULL
                OR NOT EXISTS (
                    SELECT 1
                    FROM crm_identity.customer_channel_identities AS ci
                    WHERE ci.identity_id = im.identity_id
                      AND ci.business_id = im.business_id
                      AND ci.channel = im.channel
                      AND ci.channel_account_id = im.channel_account_id
                      AND ci.platform_user_id = im.platform_user_id
                      AND ci.customer_id = im.customer_id
                      AND ci.verification_status = 'verified'
                )
            )
      )
    ORDER BY oo.created_at, oo.outbound_intent_id
    LIMIT 1;

    IF NOT FOUND THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'no_pending_intent');
    END IF;

    PERFORM 1
    FROM crm_runtime.inbound_messages AS im
    JOIN crm_identity.customer_channel_identities AS ci
      ON ci.identity_id = im.identity_id
     AND ci.business_id = im.business_id
     AND ci.channel = im.channel
     AND ci.channel_account_id = im.channel_account_id
     AND ci.platform_user_id = im.platform_user_id
     AND ci.customer_id = im.customer_id
    WHERE im.business_id = p_business_id
      AND im.channel = p_channel
      AND im.channel_account_id = p_channel_account_id
      AND im.conversation_id = v_candidate.conversation_id
      AND im.received_sequence BETWEEN v_candidate.first_sequence AND v_candidate.last_sequence
      AND im.processing_status = 'completed'
      AND im.identity_status = 'verified'
      AND ci.verification_status = 'verified'
    ORDER BY ci.identity_id
    FOR SHARE OF ci;

    SELECT count(*)
    INTO v_identity_count
    FROM crm_runtime.inbound_messages AS im
    WHERE im.business_id = p_business_id
      AND im.channel = p_channel
      AND im.channel_account_id = p_channel_account_id
      AND im.conversation_id = v_candidate.conversation_id
      AND im.received_sequence BETWEEN v_candidate.first_sequence AND v_candidate.last_sequence
      AND im.processing_status = 'completed'
      AND im.identity_status = 'verified'
      AND im.identity_id IS NOT NULL
      AND im.customer_id IS NOT NULL
      AND EXISTS (
          SELECT 1
          FROM crm_identity.customer_channel_identities AS ci
          WHERE ci.identity_id = im.identity_id
            AND ci.business_id = im.business_id
            AND ci.channel = im.channel
            AND ci.channel_account_id = im.channel_account_id
            AND ci.platform_user_id = im.platform_user_id
            AND ci.customer_id = im.customer_id
            AND ci.verification_status = 'verified'
      );

    IF v_identity_count <> (v_candidate.last_sequence - v_candidate.first_sequence + 1) THEN
        RETURN pg_catalog.jsonb_build_object(
            'outcome', 'identity_not_currently_verified',
            'outbound_intent_id', v_candidate.outbound_intent_id
        );
    END IF;

    UPDATE crm_runtime.outbound_outbox AS oo
    SET send_status = 'attempting',
        attempt_count = oo.attempt_count + 1,
        worker_id = p_worker_id,
        claimed_at = pg_catalog.clock_timestamp(),
        attempted_at = pg_catalog.clock_timestamp(),
        updated_at = pg_catalog.clock_timestamp()
    WHERE oo.outbound_intent_id = v_candidate.outbound_intent_id
      AND oo.business_id = p_business_id
      AND oo.channel = p_channel
      AND oo.channel_account_id = p_channel_account_id
      AND oo.send_status = 'pending'
    RETURNING oo.* INTO v_outbox;

    IF NOT FOUND THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'no_pending_intent');
    END IF;

    RETURN pg_catalog.jsonb_build_object(
        'outcome', 'attempting',
        'outbound_intent_id', v_outbox.outbound_intent_id,
        'business_id', v_outbox.business_id,
        'channel', v_outbox.channel,
        'channel_account_id', v_outbox.channel_account_id,
        'conversation_id', v_outbox.conversation_id,
        'response_result_id', v_outbox.response_result_id,
        'send_idempotency_key', v_outbox.send_idempotency_key,
        'recipient_endpoint_id', v_outbox.recipient_endpoint_id,
        'message_payload', v_outbox.message_payload,
        'attempt_count', v_outbox.attempt_count
    );
END;
$function$;

CREATE OR REPLACE FUNCTION crm_runtime.mark_stale_outbound_attempts_unknown(
    p_business_id text,
    p_channel text,
    p_channel_account_id text,
    p_attempted_before timestamptz,
    p_limit integer
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, crm_control, crm_identity, crm_runtime
AS $function$
DECLARE
    v_ids uuid[];
    v_count integer;
BEGIN
    IF coalesce(btrim(p_business_id), '') = ''
       OR coalesce(btrim(p_channel), '') = ''
       OR coalesce(btrim(p_channel_account_id), '') = ''
       OR p_attempted_before IS NULL
       OR p_attempted_before > pg_catalog.clock_timestamp()
       OR p_limit IS NULL OR p_limit < 1 OR p_limit > 1000 THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'invalid stale outbound attempt sweep scope/cutoff/limit';
    END IF;

    WITH stale AS (
        SELECT oo.outbound_intent_id
        FROM crm_runtime.outbound_outbox AS oo
        WHERE oo.business_id = p_business_id
          AND oo.channel = p_channel
          AND oo.channel_account_id = p_channel_account_id
          AND oo.send_status = 'attempting'
          AND oo.attempted_at < p_attempted_before
        ORDER BY oo.attempted_at, oo.outbound_intent_id
        LIMIT p_limit
        FOR UPDATE SKIP LOCKED
    ),
    marked AS (
        UPDATE crm_runtime.outbound_outbox AS oo
        SET send_status = 'unknown',
            last_error_code = 'attempt_outcome_ambiguous_timeout',
            updated_at = pg_catalog.clock_timestamp()
        FROM stale
        WHERE oo.outbound_intent_id = stale.outbound_intent_id
        RETURNING oo.outbound_intent_id
    )
    SELECT coalesce(array_agg(marked.outbound_intent_id), ARRAY[]::uuid[]),
           count(*)::integer
    INTO v_ids, v_count
    FROM marked;

    RETURN pg_catalog.jsonb_build_object(
        'outcome', 'sweep_completed',
        'marked_unknown_count', v_count,
        'outbound_intent_ids', to_jsonb(v_ids)
    );
END;
$function$;

CREATE OR REPLACE FUNCTION crm_runtime.record_provider_outcome(
    p_business_id text,
    p_channel text,
    p_channel_account_id text,
    p_outbound_intent_id uuid,
    p_outcome text,
    p_provider_message_id text,
    p_provider_accepted_at timestamptz,
    p_error_code text
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, crm_control, crm_identity, crm_runtime
AS $function$
DECLARE
    v_scope record;
    v_outbox crm_runtime.outbound_outbox%ROWTYPE;
BEGIN
    IF p_outcome IS NULL OR p_outcome NOT IN ('accepted','rejected','unknown') THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'outcome must be accepted, rejected or unknown';
    END IF;
    IF p_outcome = 'accepted'
       AND (coalesce(btrim(p_provider_message_id), '') = '' OR p_provider_accepted_at IS NULL) THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'accepted requires provider message ID and accepted timestamp';
    END IF;
    IF p_outcome <> 'accepted' AND p_provider_accepted_at IS NOT NULL THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'accepted timestamp is only valid for accepted outcome';
    END IF;

    SELECT oo.business_id, oo.channel, oo.channel_account_id, oo.conversation_id
    INTO v_scope
    FROM crm_runtime.outbound_outbox AS oo
    WHERE oo.outbound_intent_id = p_outbound_intent_id
      AND oo.business_id = p_business_id
      AND oo.channel = p_channel
      AND oo.channel_account_id = p_channel_account_id;
    IF NOT FOUND THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'not_found');
    END IF;

    IF p_provider_message_id IS NOT NULL THEN
        PERFORM pg_catalog.pg_advisory_xact_lock(
            pg_catalog.hashtextextended(
                v_scope.business_id || chr(31) || v_scope.channel || chr(31) ||
                v_scope.channel_account_id || chr(31) || v_scope.conversation_id || chr(31) || p_provider_message_id, 1
            )
        );
    END IF;

    SELECT oo.* INTO v_outbox
    FROM crm_runtime.outbound_outbox AS oo
    WHERE oo.outbound_intent_id = p_outbound_intent_id
    FOR UPDATE;

    IF v_outbox.send_status = p_outcome THEN
        IF p_outcome = 'accepted'
           AND v_outbox.provider_message_id = p_provider_message_id
           AND v_outbox.provider_accepted_at = p_provider_accepted_at THEN
            RETURN pg_catalog.jsonb_build_object('outcome', 'duplicate_noop', 'send_status', v_outbox.send_status);
        ELSIF p_outcome <> 'accepted'
           AND v_outbox.last_error_code IS NOT DISTINCT FROM p_error_code
           AND v_outbox.provider_message_id IS NOT DISTINCT FROM
               coalesce(p_provider_message_id, v_outbox.provider_message_id) THEN
            RETURN pg_catalog.jsonb_build_object('outcome', 'duplicate_noop', 'send_status', v_outbox.send_status);
        END IF;
        RETURN pg_catalog.jsonb_build_object('outcome', 'review_required', 'reason', 'provider_outcome_conflict');
    END IF;

    IF p_outcome = 'accepted'
       AND v_outbox.provider_message_id IS NOT NULL
       AND v_outbox.provider_message_id IS DISTINCT FROM p_provider_message_id THEN
        RETURN pg_catalog.jsonb_build_object('outcome', 'review_required', 'reason', 'provider_message_id_conflict');
    END IF;

    IF v_outbox.send_status NOT IN ('attempting','unknown') THEN
        RETURN pg_catalog.jsonb_build_object(
            'outcome', 'review_required',
            'reason', 'provider_outcome_not_valid_for_current_state',
            'send_status', v_outbox.send_status
        );
    END IF;

    IF p_provider_message_id IS NOT NULL
       AND EXISTS (
           SELECT 1
           FROM crm_runtime.outbound_outbox AS other_intent
           WHERE other_intent.business_id = p_business_id
             AND other_intent.channel = p_channel
             AND other_intent.channel_account_id = p_channel_account_id
             AND other_intent.conversation_id = v_scope.conversation_id
             AND other_intent.provider_message_id = p_provider_message_id
             AND other_intent.outbound_intent_id <> p_outbound_intent_id
       ) THEN
        RETURN pg_catalog.jsonb_build_object(
            'outcome', 'review_required',
            'reason', 'provider_message_id_already_linked_to_another_outbound_intent'
        );
    END IF;

    UPDATE crm_runtime.outbound_outbox AS oo
    SET send_status = p_outcome,
        provider_message_id = coalesce(p_provider_message_id, oo.provider_message_id),
        provider_accepted_at = CASE WHEN p_outcome = 'accepted' THEN p_provider_accepted_at ELSE oo.provider_accepted_at END,
        last_error_code = p_error_code,
        updated_at = pg_catalog.clock_timestamp()
    WHERE oo.outbound_intent_id = p_outbound_intent_id
    RETURNING oo.* INTO v_outbox;

    IF p_outcome = 'accepted' THEN
        UPDATE crm_runtime.outbound_delivery_receipts AS r
        SET outbound_intent_id = v_outbox.outbound_intent_id,
            apply_status = 'applied',
            applied_at = pg_catalog.clock_timestamp()
        WHERE r.business_id = v_outbox.business_id
          AND r.channel = v_outbox.channel
          AND r.channel_account_id = v_outbox.channel_account_id
          AND r.conversation_id = v_outbox.conversation_id
          AND r.provider_message_id = v_outbox.provider_message_id
          AND r.apply_status = 'pending_link';

        UPDATE crm_runtime.outbound_outbox AS oo
        SET delivered_at = coalesce(
                (
                    SELECT max(coalesce(r.provider_event_at, r.received_at))
                    FROM crm_runtime.outbound_delivery_receipts AS r
                    WHERE r.outbound_intent_id = oo.outbound_intent_id
                      AND r.receipt_type = 'delivered'
                      AND r.apply_status = 'applied'
                ),
                (
                    SELECT min(coalesce(r.provider_event_at, r.received_at))
                    FROM crm_runtime.outbound_delivery_receipts AS r
                    WHERE r.outbound_intent_id = oo.outbound_intent_id
                      AND r.receipt_type = 'read'
                      AND r.apply_status = 'applied'
                ),
                oo.delivered_at
            ),
            read_at = coalesce((
                SELECT max(coalesce(r.provider_event_at, r.received_at))
                FROM crm_runtime.outbound_delivery_receipts AS r
                WHERE r.outbound_intent_id = oo.outbound_intent_id AND r.receipt_type = 'read'
                  AND r.apply_status = 'applied'
            ), oo.read_at),
            updated_at = pg_catalog.clock_timestamp()
        WHERE oo.outbound_intent_id = p_outbound_intent_id;
    END IF;

    RETURN pg_catalog.jsonb_build_object('outcome', p_outcome, 'send_status', p_outcome);
END;
$function$;

CREATE OR REPLACE FUNCTION crm_runtime.record_delivery_receipt(
    p_business_id text,
    p_channel text,
    p_channel_account_id text,
    p_conversation_id text,
    p_provider_event_key text,
    p_provider_message_id text,
    p_receipt_type text,
    p_provider_event_at timestamptz,
    p_receipt_sha256 text,
    p_receipt_payload jsonb
)
RETURNS jsonb
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = pg_catalog, crm_control, crm_identity, crm_runtime
AS $function$
DECLARE
    v_outbox crm_runtime.outbound_outbox%ROWTYPE;
    v_existing crm_runtime.outbound_delivery_receipts%ROWTYPE;
    v_receipt_id uuid;
    v_linked boolean := false;
BEGIN
    IF coalesce(btrim(p_business_id), '') = ''
       OR coalesce(btrim(p_channel), '') = ''
       OR coalesce(btrim(p_channel_account_id), '') = ''
       OR coalesce(btrim(p_conversation_id), '') = ''
       OR coalesce(btrim(p_provider_event_key), '') = ''
       OR coalesce(btrim(p_provider_message_id), '') = ''
       OR p_receipt_type IS NULL OR p_receipt_type NOT IN ('delivered','read')
       OR p_receipt_sha256 IS NULL OR p_receipt_sha256 !~ '^[0-9a-f]{64}$'
       OR p_receipt_payload IS NULL OR pg_catalog.jsonb_typeof(p_receipt_payload) <> 'object' THEN
        RAISE EXCEPTION USING ERRCODE = '22023', MESSAGE = 'invalid provider receipt';
    END IF;

    PERFORM 1
    FROM crm_control.channel_accounts AS ca
    WHERE ca.business_id = p_business_id
      AND ca.channel = p_channel
      AND ca.channel_account_id = p_channel_account_id
      AND ca.verification_status = 'verified'
    FOR SHARE;
    IF NOT FOUND THEN
        RAISE EXCEPTION USING ERRCODE = '42501', MESSAGE = 'receipt account is not a verified channel account';
    END IF;

    PERFORM pg_catalog.pg_advisory_xact_lock(
        pg_catalog.hashtextextended(
            p_business_id || chr(31) || p_channel || chr(31) ||
            p_channel_account_id || chr(31) || p_conversation_id || chr(31) || p_provider_message_id, 1
        )
    );
    PERFORM pg_catalog.pg_advisory_xact_lock(
        pg_catalog.hashtextextended(
            p_business_id || chr(31) || p_channel || chr(31) ||
            p_channel_account_id || chr(31) || 'receipt:' || p_provider_event_key, 2
        )
    );

    SELECT oo.* INTO v_outbox
    FROM crm_runtime.outbound_outbox AS oo
    WHERE oo.business_id = p_business_id
      AND oo.channel = p_channel
      AND oo.channel_account_id = p_channel_account_id
      AND oo.conversation_id = p_conversation_id
      AND oo.provider_message_id = p_provider_message_id
      AND oo.provider_accepted_at IS NOT NULL
    FOR UPDATE;
    v_linked := FOUND;

    v_receipt_id := pg_catalog.gen_random_uuid();
    INSERT INTO crm_runtime.outbound_delivery_receipts (
        receipt_id, business_id, channel, channel_account_id, conversation_id,
        provider_event_key, provider_message_id, receipt_type,
        provider_event_at, receipt_sha256, receipt_payload,
        apply_status, outbound_intent_id, applied_at
    )
    VALUES (
        v_receipt_id, p_business_id, p_channel, p_channel_account_id, p_conversation_id,
        p_provider_event_key, p_provider_message_id, p_receipt_type,
        p_provider_event_at, p_receipt_sha256, p_receipt_payload,
        CASE WHEN v_linked THEN 'applied' ELSE 'pending_link' END,
        CASE WHEN v_linked THEN v_outbox.outbound_intent_id ELSE NULL END,
        CASE WHEN v_linked THEN pg_catalog.clock_timestamp() ELSE NULL END
    )
    ON CONFLICT (business_id, channel, channel_account_id, provider_event_key) DO NOTHING;

    IF NOT FOUND THEN
        SELECT r.* INTO v_existing
        FROM crm_runtime.outbound_delivery_receipts AS r
        WHERE r.business_id = p_business_id
          AND r.channel = p_channel
          AND r.channel_account_id = p_channel_account_id
          AND r.provider_event_key = p_provider_event_key
        FOR UPDATE;

        IF v_existing.receipt_sha256 = p_receipt_sha256
           AND v_existing.conversation_id = p_conversation_id
           AND v_existing.provider_message_id = p_provider_message_id
           AND v_existing.receipt_type = p_receipt_type THEN
            RETURN pg_catalog.jsonb_build_object(
                'outcome', 'duplicate_noop',
                'apply_status', v_existing.apply_status,
                'receipt_id', v_existing.receipt_id
            );
        END IF;

        INSERT INTO crm_runtime.outbound_receipt_conflicts AS current_conflict (
            outbound_receipt_conflict_id, receipt_id, conflicting_receipt_sha256,
            conflicting_provider_message_id, conflicting_receipt_type, conflicting_receipt_payload
        )
        VALUES (
            pg_catalog.gen_random_uuid(), v_existing.receipt_id, p_receipt_sha256,
            p_provider_message_id, p_receipt_type, p_receipt_payload
        )
        ON CONFLICT (
            receipt_id, conflicting_receipt_sha256, conflicting_provider_message_id,
            conflicting_receipt_type, conflicting_receipt_payload
        )
        DO UPDATE SET
            last_seen_at = pg_catalog.clock_timestamp(),
            occurrence_count = current_conflict.occurrence_count + 1;

        RETURN pg_catalog.jsonb_build_object(
            'outcome', 'review_required',
            'reason', 'provider_event_key_reused_with_different_receipt',
            'receipt_id', v_existing.receipt_id
        );
    END IF;

    IF v_linked THEN
        UPDATE crm_runtime.outbound_outbox AS oo
        SET delivered_at = CASE
                                 WHEN p_receipt_type = 'delivered'
                                     THEN coalesce(p_provider_event_at, pg_catalog.clock_timestamp())
                                 WHEN p_receipt_type = 'read'
                                     THEN coalesce(oo.delivered_at, p_provider_event_at, pg_catalog.clock_timestamp())
                                 ELSE oo.delivered_at END,
            read_at = CASE WHEN p_receipt_type = 'read'
                           THEN coalesce(p_provider_event_at, pg_catalog.clock_timestamp())
                           ELSE oo.read_at END,
            updated_at = pg_catalog.clock_timestamp()
        WHERE oo.outbound_intent_id = v_outbox.outbound_intent_id;
    END IF;

    RETURN pg_catalog.jsonb_build_object(
        'outcome', CASE WHEN v_linked THEN 'applied' ELSE 'pending_link' END,
        'receipt_id', v_receipt_id,
        'outbound_intent_id', CASE WHEN v_linked THEN v_outbox.outbound_intent_id ELSE NULL END
    );
END;
$function$;

REVOKE ALL ON ALL TABLES IN SCHEMA crm_control, crm_identity, crm_runtime FROM PUBLIC, crm_runtime;
REVOKE ALL ON ALL FUNCTIONS IN SCHEMA crm_runtime FROM PUBLIC;
REVOKE ALL ON SCHEMA crm_runtime FROM PUBLIC;
REVOKE ALL ON ALL FUNCTIONS IN SCHEMA crm_runtime FROM PUBLIC;
GRANT USAGE ON SCHEMA crm_runtime TO crm_runtime;
GRANT EXECUTE ON FUNCTION crm_runtime.accept_inbound_message(text,text,text,text,text,text,text,text,timestamptz,text,text,text,jsonb,text) TO crm_runtime;
GRANT EXECUTE ON FUNCTION crm_runtime.resolve_inbound_identity(uuid) TO crm_runtime;
GRANT EXECUTE ON FUNCTION crm_runtime.claim_due_conversation_batch(text,integer,integer) TO crm_runtime;
GRANT EXECUTE ON FUNCTION crm_runtime.read_claimed_batch_messages(text,text,text,text,uuid,text,bigint) TO crm_runtime;
GRANT EXECUTE ON FUNCTION crm_runtime.read_response_result_for_active_batch(text,text,text,text,uuid,text,bigint) TO crm_runtime;
GRANT EXECUTE ON FUNCTION crm_runtime.read_customer_state_for_inbound(uuid,uuid,text,bigint) TO crm_runtime;
GRANT EXECUTE ON FUNCTION crm_runtime.heartbeat_conversation_lease(text,text,text,text,uuid,text,bigint,integer) TO crm_runtime;
GRANT EXECUTE ON FUNCTION crm_runtime.complete_conversation_batch(text,text,text,text,uuid,text,bigint) TO crm_runtime;
GRANT EXECUTE ON FUNCTION crm_runtime.retry_conversation_batch(text,text,text,text,uuid,text,bigint,timestamptz,text) TO crm_runtime;
GRANT EXECUTE ON FUNCTION crm_runtime.commit_customer_state_delta(uuid,uuid,text,bigint,bigint,jsonb,jsonb,jsonb,jsonb) TO crm_runtime;
GRANT EXECUTE ON FUNCTION crm_runtime.commit_response_result(text,text,text,text,uuid,text,bigint,text,text,jsonb,jsonb) TO crm_runtime;
GRANT EXECUTE ON FUNCTION crm_runtime.create_outbound_intent(uuid,text) TO crm_runtime;
GRANT EXECUTE ON FUNCTION crm_runtime.claim_outbound_intent(text,text,text,text) TO crm_runtime;
GRANT EXECUTE ON FUNCTION crm_runtime.mark_stale_outbound_attempts_unknown(text,text,text,timestamptz,integer) TO crm_runtime;
GRANT EXECUTE ON FUNCTION crm_runtime.record_provider_outcome(text,text,text,uuid,text,text,timestamptz,text) TO crm_runtime;
GRANT EXECUTE ON FUNCTION crm_runtime.record_delivery_receipt(text,text,text,text,text,text,text,timestamptz,text,jsonb) TO crm_runtime;

INSERT INTO crm_control.schema_migrations (migration_id, description, checksum_sha256)
VALUES (
    '002_phase1_atomic_runtime_functions',
    'Atomic Phase 1 inbound, conversation, state, outbox and receipt API',
    'f037aaeb75b667ce7956e7a903512f59af529ce7d270991b47ad97ef7307e350'
);

COMMIT;

-- The 64-zero checksum sentinel must be replaced by the digest of this complete file
-- while the sentinel is still zeroes, as a normalized-file checksum procedure.

REVOKE ALL ON FUNCTION crm_runtime.accept_inbound_message(text,text,text,text,text,text,text,text,timestamptz,text,text,text,jsonb,text) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION crm_runtime.accept_inbound_message(text,text,text,text,text,text,text,text,timestamptz,text,text,text,jsonb,text) TO crm_runtime;

REVOKE ALL ON FUNCTION crm_runtime.identity_operation_replay(text,text,jsonb) FROM PUBLIC,crm_runtime,crm_migrator;
REVOKE ALL ON FUNCTION crm_runtime.write_identity_operation(text,text,text,uuid,uuid,text,text,text,text,text,text,text,jsonb,jsonb) FROM PUBLIC,crm_runtime,crm_migrator;
REVOKE ALL ON FUNCTION crm_runtime.identity_pending_work_state(uuid) FROM PUBLIC,crm_runtime,crm_migrator;
REVOKE ALL ON FUNCTION crm_runtime.provision_customer_identity(text,text,text,text,text,text,text,text,text,text) FROM PUBLIC,crm_runtime;
REVOKE ALL ON FUNCTION crm_runtime.verify_customer_identity(uuid,text,text,text,text) FROM PUBLIC,crm_runtime;
REVOKE ALL ON FUNCTION crm_runtime.reject_customer_identity(uuid,text,text,text,text) FROM PUBLIC,crm_runtime;
REVOKE ALL ON FUNCTION crm_runtime.revoke_customer_identity(uuid,text,text,text,text) FROM PUBLIC,crm_runtime;
REVOKE ALL ON FUNCTION crm_runtime.rebind_customer_identity(uuid,text,text,text,text,text) FROM PUBLIC,crm_runtime;
REVOKE ALL ON FUNCTION crm_runtime.list_identity_review_inbounds(uuid,integer) FROM PUBLIC;

GRANT USAGE ON SCHEMA crm_runtime TO crm_migrator;
GRANT EXECUTE ON FUNCTION crm_runtime.provision_customer_identity(text,text,text,text,text,text,text,text,text,text) TO crm_migrator;
GRANT EXECUTE ON FUNCTION crm_runtime.verify_customer_identity(uuid,text,text,text,text) TO crm_migrator;
GRANT EXECUTE ON FUNCTION crm_runtime.reject_customer_identity(uuid,text,text,text,text) TO crm_migrator;
GRANT EXECUTE ON FUNCTION crm_runtime.revoke_customer_identity(uuid,text,text,text,text) TO crm_migrator;
GRANT EXECUTE ON FUNCTION crm_runtime.rebind_customer_identity(uuid,text,text,text,text,text) TO crm_migrator;
GRANT EXECUTE ON FUNCTION crm_runtime.list_identity_review_inbounds(uuid,integer) TO crm_runtime,crm_migrator;

INSERT INTO crm_control.schema_migrations(migration_id,description,checksum_sha256)
VALUES('004_phase1_identity_lifecycle',
 'Audited versioned customer-channel identity lifecycle and one-current-binding invariant',
 '3f4ef305316a0d59e2a6ae1b5672562f91479dcb1635ed02ed1bef06ee257a21');

COMMIT;
