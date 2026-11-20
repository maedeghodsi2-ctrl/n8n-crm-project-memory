-- Guarded rollback for M008 Config evidence re-verification.
BEGIN;
SET LOCAL ROLE crm_owner;

DO $guard$
BEGIN
 IF NOT EXISTS(SELECT 1 FROM crm_control.schema_migrations
  WHERE migration_id='008_phase1_config_evidence_reverification') THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='M008 rollback refused: ledger row is absent';
 END IF;
 IF EXISTS(
  SELECT 1 FROM crm_control.business_config_activation_evidence
  GROUP BY business_id,revision_id HAVING count(*)>1
 ) THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='M008 rollback refused: more than one source evidence row exists for a Config revision';
 END IF;
END;
$guard$;

DROP FUNCTION crm_control.set_business_config_activation_evidence_status(text,uuid,text,text,text);
DROP INDEX crm_control.business_config_activation_evidence_revision_idx;
ALTER TABLE crm_control.business_config_activation_evidence
 ADD CONSTRAINT business_config_activation_evidence_business_id_revision_id_key
 UNIQUE(business_id,revision_id);

DELETE FROM crm_control.schema_migrations
WHERE migration_id='008_phase1_config_evidence_reverification';
COMMIT;
