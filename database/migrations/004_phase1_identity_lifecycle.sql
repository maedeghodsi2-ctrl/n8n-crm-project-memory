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
DECLARE
 v_identity crm_identity.customer_channel_identities%ROWTYPE;
 v_pending bigint;
 v_active bigint;
 v_outbound_pending bigint:=0;
 v_outbound_ambiguous bigint:=0;
BEGIN
 SELECT ci.* INTO v_identity FROM crm_identity.customer_channel_identities ci WHERE ci.identity_id=p_identity_id;
 IF NOT FOUND THEN
  RETURN pg_catalog.jsonb_build_object('outcome','identity_not_found');
 END IF;

 -- Lock relevant conversations first. Pending inbox messages and frozen active-batch
 -- ranges are both included; a completed message is still in-use until its batch closes.
 PERFORM cs.business_id
 FROM crm_runtime.conversation_state cs
 WHERE cs.business_id=v_identity.business_id AND cs.channel=v_identity.channel
  AND cs.channel_account_id=v_identity.channel_account_id
  AND (
   EXISTS (
    SELECT 1 FROM crm_runtime.inbound_messages im
    WHERE im.business_id=cs.business_id AND im.channel=cs.channel
     AND im.channel_account_id=cs.channel_account_id AND im.conversation_id=cs.conversation_id
     AND (
      (im.identity_id=p_identity_id AND im.processing_status IN ('accepted','queued','claimed','processing','retry','dead_letter','review_required'))
      OR (im.identity_id IS NULL AND im.platform_user_id=v_identity.platform_user_id
       AND im.identity_status='identity_review' AND im.processing_status='identity_review')
     )
   )
   OR (
    cs.active_batch_id IS NOT NULL
    AND (
     (
      NOT EXISTS (
       SELECT 1 FROM crm_runtime.response_batches rb
       WHERE rb.response_batch_id=cs.active_batch_id AND rb.business_id=cs.business_id
        AND rb.channel=cs.channel AND rb.channel_account_id=cs.channel_account_id
        AND rb.conversation_id=cs.conversation_id
      )
      AND EXISTS (
       SELECT 1 FROM crm_runtime.inbound_messages im
       WHERE im.business_id=cs.business_id AND im.channel=cs.channel
        AND im.channel_account_id=cs.channel_account_id AND im.conversation_id=cs.conversation_id
        AND (
         im.identity_id=p_identity_id
         OR (im.identity_id IS NULL AND im.platform_user_id=v_identity.platform_user_id
          AND im.identity_status='identity_review')
        )
      )
     )
     OR EXISTS (
      SELECT 1
      FROM crm_runtime.response_batches rb
      JOIN crm_runtime.inbound_messages im
       ON im.business_id=rb.business_id AND im.channel=rb.channel
       AND im.channel_account_id=rb.channel_account_id AND im.conversation_id=rb.conversation_id
       AND im.received_sequence BETWEEN rb.first_sequence AND rb.last_sequence
      WHERE rb.response_batch_id=cs.active_batch_id AND rb.business_id=cs.business_id
       AND rb.channel=cs.channel AND rb.channel_account_id=cs.channel_account_id
       AND rb.conversation_id=cs.conversation_id
       AND (
        im.identity_id=p_identity_id
        OR (im.identity_id IS NULL AND im.platform_user_id=v_identity.platform_user_id
         AND im.identity_status='identity_review')
       )
     )
    )
   )
  )
 ORDER BY cs.conversation_id
 FOR UPDATE OF cs;

 -- Conversation -> inbound -> identity is the shared worker/operator lock order.
 PERFORM im.inbound_message_id
 FROM crm_runtime.inbound_messages im
 WHERE im.business_id=v_identity.business_id AND im.channel=v_identity.channel
  AND im.channel_account_id=v_identity.channel_account_id
  AND (
   (
    (im.identity_id=p_identity_id AND im.processing_status IN ('accepted','queued','claimed','processing','retry','dead_letter','review_required'))
    OR (im.identity_id IS NULL AND im.platform_user_id=v_identity.platform_user_id
     AND im.identity_status='identity_review' AND im.processing_status='identity_review')
   )
   OR EXISTS (
    SELECT 1 FROM crm_runtime.conversation_state cs
    WHERE cs.business_id=im.business_id AND cs.channel=im.channel
     AND cs.channel_account_id=im.channel_account_id AND cs.conversation_id=im.conversation_id
     AND cs.active_batch_id IS NOT NULL
     AND (
      NOT EXISTS (
       SELECT 1 FROM crm_runtime.response_batches rb
       WHERE rb.response_batch_id=cs.active_batch_id AND rb.business_id=cs.business_id
        AND rb.channel=cs.channel AND rb.channel_account_id=cs.channel_account_id
        AND rb.conversation_id=cs.conversation_id
      )
      OR EXISTS (
       SELECT 1 FROM crm_runtime.response_batches rb
       WHERE rb.response_batch_id=cs.active_batch_id AND rb.business_id=cs.business_id
        AND rb.channel=cs.channel AND rb.channel_account_id=cs.channel_account_id
        AND rb.conversation_id=cs.conversation_id
        AND im.received_sequence BETWEEN rb.first_sequence AND rb.last_sequence
      )
     )
     AND (
      im.identity_id=p_identity_id
      OR (im.identity_id IS NULL AND im.platform_user_id=v_identity.platform_user_id
       AND im.identity_status='identity_review')
     )
   )
  )
 ORDER BY im.inbound_message_id
 FOR UPDATE OF im;

 -- Lock identity after conversation/inbound, before outbox. Outbound claim takes identity SHARE
 -- then updates outbox; this order serializes claim vs revoke/rebind without lock inversion.
 SELECT ci.* INTO v_identity
 FROM crm_identity.customer_channel_identities ci
 WHERE ci.identity_id=p_identity_id
 FOR UPDATE;
 IF NOT FOUND THEN
  RETURN pg_catalog.jsonb_build_object('outcome','identity_not_found');
 END IF;

 PERFORM oo.outbound_intent_id
 FROM crm_runtime.outbound_outbox oo
 JOIN crm_runtime.response_results rr
  ON rr.response_result_id=oo.response_result_id
  AND rr.business_id=oo.business_id AND rr.channel=oo.channel
  AND rr.channel_account_id=oo.channel_account_id AND rr.conversation_id=oo.conversation_id
 JOIN crm_runtime.response_batches rb
  ON rb.response_batch_id=rr.response_batch_id
  AND rb.business_id=rr.business_id AND rb.channel=rr.channel
  AND rb.channel_account_id=rr.channel_account_id AND rb.conversation_id=rr.conversation_id
 WHERE oo.business_id=v_identity.business_id AND oo.channel=v_identity.channel
  AND oo.channel_account_id=v_identity.channel_account_id
  AND oo.send_status IN ('pending','attempting','unknown')
  AND EXISTS (
   SELECT 1 FROM crm_runtime.inbound_messages im
   WHERE im.business_id=rb.business_id AND im.channel=rb.channel
    AND im.channel_account_id=rb.channel_account_id AND im.conversation_id=rb.conversation_id
    AND im.received_sequence BETWEEN rb.first_sequence AND rb.last_sequence
    AND im.identity_id=p_identity_id
  )
 ORDER BY oo.outbound_intent_id
 FOR UPDATE OF oo;

 SELECT count(*) FILTER (WHERE oo.send_status='pending'),
        count(*) FILTER (WHERE oo.send_status IN ('attempting','unknown'))
 INTO v_outbound_pending,v_outbound_ambiguous
 FROM crm_runtime.outbound_outbox oo
 JOIN crm_runtime.response_results rr
  ON rr.response_result_id=oo.response_result_id
  AND rr.business_id=oo.business_id AND rr.channel=oo.channel
  AND rr.channel_account_id=oo.channel_account_id AND rr.conversation_id=oo.conversation_id
 JOIN crm_runtime.response_batches rb
  ON rb.response_batch_id=rr.response_batch_id
  AND rb.business_id=rr.business_id AND rb.channel=rr.channel
  AND rb.channel_account_id=rr.channel_account_id AND rb.conversation_id=rr.conversation_id
 WHERE oo.business_id=v_identity.business_id AND oo.channel=v_identity.channel
  AND oo.channel_account_id=v_identity.channel_account_id
  AND oo.send_status IN ('pending','attempting','unknown')
  AND EXISTS (
   SELECT 1 FROM crm_runtime.inbound_messages im
   WHERE im.business_id=rb.business_id AND im.channel=rb.channel
    AND im.channel_account_id=rb.channel_account_id AND im.conversation_id=rb.conversation_id
    AND im.received_sequence BETWEEN rb.first_sequence AND rb.last_sequence
    AND im.identity_id=p_identity_id
  );

 -- A completed inbound remains a blocker until its active response batch closes.
 -- A missing/mismatched active-batch row fails closed when it may contain this identity.
 SELECT count(*) INTO v_active
 FROM crm_runtime.conversation_state cs
 WHERE cs.business_id=v_identity.business_id AND cs.channel=v_identity.channel
  AND cs.channel_account_id=v_identity.channel_account_id AND cs.active_batch_id IS NOT NULL
  AND (
   (
    NOT EXISTS (
     SELECT 1 FROM crm_runtime.response_batches rb
     WHERE rb.response_batch_id=cs.active_batch_id AND rb.business_id=cs.business_id
      AND rb.channel=cs.channel AND rb.channel_account_id=cs.channel_account_id
      AND rb.conversation_id=cs.conversation_id
    )
    AND EXISTS (
     SELECT 1 FROM crm_runtime.inbound_messages im
     WHERE im.business_id=cs.business_id AND im.channel=cs.channel
      AND im.channel_account_id=cs.channel_account_id AND im.conversation_id=cs.conversation_id
      AND (
       im.identity_id=p_identity_id
       OR (im.identity_id IS NULL AND im.platform_user_id=v_identity.platform_user_id
        AND im.identity_status='identity_review')
      )
    )
   )
   OR EXISTS (
    SELECT 1
    FROM crm_runtime.response_batches rb
    JOIN crm_runtime.inbound_messages im
     ON im.business_id=rb.business_id AND im.channel=rb.channel
     AND im.channel_account_id=rb.channel_account_id AND im.conversation_id=rb.conversation_id
     AND im.received_sequence BETWEEN rb.first_sequence AND rb.last_sequence
    WHERE rb.response_batch_id=cs.active_batch_id AND rb.business_id=cs.business_id
     AND rb.channel=cs.channel AND rb.channel_account_id=cs.channel_account_id
     AND rb.conversation_id=cs.conversation_id
     AND (
      im.identity_id=p_identity_id
      OR (im.identity_id IS NULL AND im.platform_user_id=v_identity.platform_user_id
       AND im.identity_status='identity_review')
     )
   )
  );

 SELECT count(*) INTO v_pending
 FROM crm_runtime.inbound_messages im
 WHERE im.business_id=v_identity.business_id AND im.channel=v_identity.channel
  AND im.channel_account_id=v_identity.channel_account_id
  AND im.platform_user_id=v_identity.platform_user_id
  AND (
   (im.identity_id=p_identity_id AND im.processing_status IN ('accepted','queued','claimed','processing','retry','dead_letter','review_required'))
   OR (im.identity_id IS NULL AND im.identity_status='identity_review' AND im.processing_status='identity_review')
  );

 RETURN pg_catalog.jsonb_build_object(
  'outcome',CASE WHEN v_active>0 OR v_pending>0 OR v_outbound_ambiguous>0 THEN 'pending_work' ELSE 'clear' END,
  'active_conversations',v_active,'pending_messages',v_pending,
  'pending_outbound_intents',v_outbound_pending,
  'ambiguous_outbound_intents',v_outbound_ambiguous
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
 v_request jsonb; v_result jsonb; v_replay jsonb; v_pending jsonb; v_cancelled_outbound bigint:=0; v_now timestamptz:=pg_catalog.clock_timestamp();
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

 -- Pending Guard-approved outbound is cancelled atomically before revocation.
 -- Attempting/unknown provider outcomes remain blockers until reconciled.
 UPDATE crm_runtime.outbound_outbox oo
 SET send_status='cancelled',last_error_code='identity_revoked_before_send',updated_at=v_now
 FROM crm_runtime.response_results rr
 JOIN crm_runtime.response_batches rb ON rb.response_batch_id=rr.response_batch_id
  AND rb.business_id=rr.business_id AND rb.channel=rr.channel
  AND rb.channel_account_id=rr.channel_account_id AND rb.conversation_id=rr.conversation_id
 WHERE oo.response_result_id=rr.response_result_id
  AND oo.business_id=v_identity.business_id AND oo.channel=v_identity.channel
  AND oo.channel_account_id=v_identity.channel_account_id
  AND oo.send_status='pending'
  AND EXISTS (
   SELECT 1 FROM crm_runtime.inbound_messages im
   WHERE im.business_id=rb.business_id AND im.channel=rb.channel
    AND im.channel_account_id=rb.channel_account_id AND im.conversation_id=rb.conversation_id
    AND im.received_sequence BETWEEN rb.first_sequence AND rb.last_sequence
    AND im.identity_id=p_identity_id
  );
 GET DIAGNOSTICS v_cancelled_outbound=ROW_COUNT;

 SELECT ci.* INTO v_identity FROM crm_identity.customer_channel_identities ci
 WHERE ci.identity_id=p_identity_id FOR UPDATE;
 IF NOT FOUND OR v_identity.verification_status<>'verified' THEN
  RETURN pg_catalog.jsonb_build_object('outcome','not_currently_verified');
 END IF;
 UPDATE crm_identity.customer_channel_identities
 SET verification_status='revoked',valid_until=v_now,closed_at=v_now,
  closure_reason=p_reason,updated_at=v_now
 WHERE identity_id=p_identity_id;
 v_result:=pg_catalog.jsonb_build_object('outcome','revoked','identity_id',p_identity_id,
  'cancelled_outbound_intents',v_cancelled_outbound);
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
 v_new_identity_id uuid; v_cancelled_outbound bigint:=0; v_now timestamptz:=pg_catalog.clock_timestamp();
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

 -- Pending outbound addressed under the old identity is cancelled before rebind.
 -- An attempting/unknown provider call blocks and must be reconciled first.
 UPDATE crm_runtime.outbound_outbox oo
 SET send_status='cancelled',last_error_code='identity_rebound_before_send',updated_at=v_now
 FROM crm_runtime.response_results rr
 JOIN crm_runtime.response_batches rb ON rb.response_batch_id=rr.response_batch_id
  AND rb.business_id=rr.business_id AND rb.channel=rr.channel
  AND rb.channel_account_id=rr.channel_account_id AND rb.conversation_id=rr.conversation_id
 WHERE oo.response_result_id=rr.response_result_id
  AND oo.business_id=v_identity.business_id AND oo.channel=v_identity.channel
  AND oo.channel_account_id=v_identity.channel_account_id
  AND oo.send_status='pending'
  AND EXISTS (
   SELECT 1 FROM crm_runtime.inbound_messages im
   WHERE im.business_id=rb.business_id AND im.channel=rb.channel
    AND im.channel_account_id=rb.channel_account_id AND im.conversation_id=rb.conversation_id
    AND im.received_sequence BETWEEN rb.first_sequence AND rb.last_sequence
    AND im.identity_id=p_identity_id
  );
 GET DIAGNOSTICS v_cancelled_outbound=ROW_COUNT;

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
  'previous_customer_id',v_identity.customer_id,'customer_id',p_new_customer_id,'cancelled_outbound_intents',v_cancelled_outbound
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

-- Replace inbound acceptance while preserving its signature and return contract.
-- The conversation row lock now precedes identity lookup to align worker/operator lock order.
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

    -- Serialize ingress with identity verify/revoke/rebind for this scoped participant.
    -- Same-participant paths take this advisory lock before conversation/inbox/identity row locks.
    PERFORM pg_catalog.pg_advisory_xact_lock(
        pg_catalog.hashtextextended(
            p_business_id || chr(31) || p_channel || chr(31) ||
            p_channel_account_id || chr(31) || p_platform_user_id, 41
        )
    );

    -- Then serialize provider delivery idempotency (which may differ on a conflicting replay).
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

    -- After participant advisory lock, ingress row locks follow account -> conversation -> identity -> new inbound insert.
    PERFORM 1 FROM crm_runtime.conversation_state cs
    WHERE cs.business_id=p_business_id AND cs.channel=p_channel
      AND cs.channel_account_id=p_channel_account_id AND cs.conversation_id=p_conversation_id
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
 '83a58cebe7205ac691da98c8520396426517fdfbf2ef34e881b8ec652d9d8059');

COMMIT;
