-- Guarded rollback for M007. Only removes the evidence-retention and pin-hardening layer.
BEGIN;
SET LOCAL ROLE crm_owner;

DO $guard$
BEGIN
 IF NOT EXISTS(SELECT 1 FROM crm_control.schema_migrations
  WHERE migration_id='007_phase1_business_config_guarded_evidence_and_pinning') THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='M007 rollback refused: migration ledger row is absent';
 END IF;
 IF EXISTS(SELECT 1 FROM crm_control.business_config_activation_evidence) THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='M007 rollback refused: Config activation evidence rows exist';
 END IF;
 IF EXISTS(SELECT 1 FROM crm_control.response_batch_config_pin_authorizations)
 OR EXISTS(SELECT 1 FROM crm_control.retention_holds WHERE record_class='business_config_activation_evidence')
 OR EXISTS(SELECT 1 FROM crm_control.retention_purge_operations WHERE purged_record_class='business_config_activation_evidence') THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='M007 rollback refused: evidence pin, hold or purge governance records remain';
 END IF;
END;
$guard$;

DROP TRIGGER IF EXISTS response_batches_config_pin_guard ON crm_runtime.response_batches;
DROP FUNCTION IF EXISTS crm_control.guard_response_batch_config_pin();
DROP TABLE crm_control.response_batch_config_pin_authorizations;

DROP TRIGGER IF EXISTS business_config_evidence_retention_clock ON crm_control.business_config_revisions;
DROP FUNCTION IF EXISTS crm_control.propagate_business_config_evidence_retention_clock();
DROP FUNCTION IF EXISTS crm_control.create_business_config_activation_evidence(text,uuid,text,uuid,text,text,text,text,text,text,timestamptz,text,text);

CREATE OR REPLACE FUNCTION crm_control.protect_business_config_activation_evidence()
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

CREATE OR REPLACE FUNCTION crm_control.pin_current_config_to_response_batch(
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

CREATE OR REPLACE FUNCTION crm_control.read_pinned_config_for_response_batch(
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

REVOKE USAGE ON SCHEMA crm_control FROM crm_source_verifier;
DROP INDEX IF EXISTS crm_control.business_config_activation_evidence_revision_idx;
ALTER TABLE crm_control.business_config_activation_evidence
 DROP CONSTRAINT business_config_activation_evidence_retention_fk,
 DROP CONSTRAINT business_config_activation_evidence_retention_clock_ck,
 DROP COLUMN evidence_reference_sha256,
 DROP COLUMN retention_policy_id,
 DROP COLUMN retention_record_class,
 DROP COLUMN retention_terminal_at,
 DROP COLUMN retention_expires_at,
 DROP COLUMN retention_redacted_at;

DELETE FROM crm_control.retention_policies
WHERE record_class='business_config_activation_evidence';
DELETE FROM crm_control.retention_record_class_catalog
WHERE record_scope='BUSINESS' AND record_class='business_config_activation_evidence';

ALTER TABLE crm_control.business_config_activation_evidence
 ADD CONSTRAINT business_config_activation_evidence_business_id_revision_id_key
 UNIQUE(business_id,revision_id);

DELETE FROM crm_control.schema_migrations
WHERE migration_id='007_phase1_business_config_guarded_evidence_and_pinning';
COMMIT;
