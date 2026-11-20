-- Phase 1 Package B: permit audited source-evidence re-verification per immutable Config revision.
-- This migration is additive after M007; it does not activate a Business or read a real source.
BEGIN;
SET LOCAL ROLE crm_owner;

DO $preflight$
BEGIN
 IF NOT EXISTS (
  SELECT 1 FROM crm_control.schema_migrations
  WHERE migration_id='007_phase1_business_config_guarded_evidence_and_pinning'
   AND checksum_sha256='064e1fbede9d3ddb69ef82e0c8373ce11966b1a03823f8420b070fd0045dca43'
 ) THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='M008 requires the verified M007 Config evidence/pinning migration';
 END IF;
 IF to_regclass('crm_control.business_config_activation_evidence') IS NULL
 OR to_regclass('crm_control.business_config_revision_audit') IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='M008 requires Config Evidence and Revision Audit tables';
 END IF;
 IF EXISTS(SELECT 1 FROM crm_control.schema_migrations
  WHERE migration_id='008_phase1_config_evidence_reverification') THEN
  RAISE EXCEPTION USING ERRCODE='42P07',MESSAGE='M008 already exists; inspect the ledger';
 END IF;
END;
$preflight$;

DO $drop_revision_unique$
DECLARE v_constraint name;
BEGIN
 SELECT c.conname INTO v_constraint
 FROM pg_catalog.pg_constraint c
 WHERE c.conrelid='crm_control.business_config_activation_evidence'::regclass
  AND c.contype='u'
  AND pg_catalog.array_length(c.conkey,1)=2
  AND (
   SELECT a.attname
   FROM pg_catalog.pg_attribute a
   WHERE a.attrelid=c.conrelid AND a.attnum=c.conkey[1] AND NOT a.attisdropped
  )='business_id'
  AND (
   SELECT a.attname
   FROM pg_catalog.pg_attribute a
   WHERE a.attrelid=c.conrelid AND a.attnum=c.conkey[2] AND NOT a.attisdropped
  )='revision_id';
 IF v_constraint IS NULL THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='M008 could not find the exact Business_ID/Revision_ID unique constraint';
 END IF;
 EXECUTE pg_catalog.format(
  'ALTER TABLE crm_control.business_config_activation_evidence DROP CONSTRAINT %I',
  v_constraint
 );
END;
$drop_revision_unique$;

CREATE INDEX business_config_activation_evidence_revision_idx
 ON crm_control.business_config_activation_evidence(
  business_id,revision_id,evidence_status,verified_at DESC
 );

CREATE FUNCTION crm_control.set_business_config_activation_evidence_status(
 p_business_id text,p_evidence_id uuid,p_new_status text,
 p_idempotency_key text,p_reason text
)
RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control
AS $function$
DECLARE
 v_evidence crm_control.business_config_activation_evidence%ROWTYPE;
 v_fp text;
 v_existing jsonb;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_source_verifier');
 IF pg_catalog.btrim(coalesce(p_business_id,''))=''
  OR p_evidence_id IS NULL
  OR p_new_status NOT IN ('STALE','EXPIRED','REVOKED','MISMATCH','REVIEW_REQUIRED')
  OR pg_catalog.btrim(coalesce(p_idempotency_key,''))=''
  OR pg_catalog.length(p_idempotency_key)>200
  OR pg_catalog.btrim(coalesce(p_reason,''))=''
  OR pg_catalog.length(p_reason)>500 THEN
  RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='Evidence status update inputs are invalid or outside their bounds';
 END IF;
 v_fp:=crm_control.business_config_snapshot_hash(pg_catalog.jsonb_build_object(
  'op','set_evidence_status','business_id',p_business_id,'evidence_id',p_evidence_id,
  'new_status',p_new_status,'reason',p_reason
 ));
 v_existing:=crm_control.find_business_config_request(p_business_id,p_idempotency_key,v_fp);
 IF v_existing IS NOT NULL THEN RETURN v_existing; END IF;

 SELECT * INTO v_evidence FROM crm_control.business_config_activation_evidence
 WHERE business_id=p_business_id AND evidence_id=p_evidence_id
 FOR UPDATE;
 IF NOT FOUND THEN RETURN pg_catalog.jsonb_build_object('outcome','evidence_not_found'); END IF;
 IF v_evidence.evidence_status<>'VERIFIED' THEN
  RETURN pg_catalog.jsonb_build_object('outcome','evidence_not_transitionable',
   'current_status',v_evidence.evidence_status);
 END IF;

 UPDATE crm_control.business_config_activation_evidence
 SET evidence_status=p_new_status,
     revoked_reason=CASE WHEN p_new_status='REVOKED' THEN p_reason ELSE NULL END
 WHERE business_id=p_business_id AND evidence_id=p_evidence_id;

 PERFORM crm_control.record_business_config_audit(
  p_business_id,v_evidence.revision_id,'CONFIG_ACTIVATION_EVIDENCE_STATUS_CHANGED',
  p_idempotency_key,v_fp,p_reason,
  pg_catalog.jsonb_build_object('outcome','evidence_status_changed',
   'evidence_id',p_evidence_id,'previous_status',v_evidence.evidence_status,
   'new_status',p_new_status)
 );
 RETURN pg_catalog.jsonb_build_object('outcome','evidence_status_changed',
  'evidence_id',p_evidence_id,'previous_status',v_evidence.evidence_status,
  'new_status',p_new_status);
END;
$function$;

REVOKE ALL ON FUNCTION crm_control.set_business_config_activation_evidence_status(text,uuid,text,text,text)
 FROM PUBLIC,crm_runtime,crm_migrator,crm_platform_admin,crm_config_approver,crm_config_activator,crm_retention_worker;
GRANT EXECUTE ON FUNCTION crm_control.set_business_config_activation_evidence_status(text,uuid,text,text,text)
 TO crm_source_verifier;

INSERT INTO crm_control.schema_migrations(migration_id,description,checksum_sha256)
VALUES(
 '008_phase1_config_evidence_reverification',
 'Allow independently audited source evidence replacement for an immutable Config revision',
 '9c47557a66b4655a1a25e0c18a842da05d2f06f7430ac576caea559dda9fba12'
);
COMMIT;
