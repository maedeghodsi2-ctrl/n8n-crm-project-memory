-- Guarded M006 Config rollback; disposable PostgreSQL 17.11 only.
-- Refuses rollback while any Config revision/history/evidence/pinned reference/hold/purge evidence exists.
BEGIN;
SET LOCAL ROLE crm_owner;

DO $guard$
BEGIN
 IF NOT EXISTS(
  SELECT 1 FROM crm_control.schema_migrations
  WHERE migration_id='006_phase1_business_config_revision_engine'
 ) THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='M006 Config rollback refused: migration ledger row is absent';
 END IF;
 IF EXISTS(SELECT 1 FROM crm_control.business_config_revisions)
 OR EXISTS(SELECT 1 FROM crm_control.business_config_stream)
 OR EXISTS(SELECT 1 FROM crm_control.business_config_activation_evidence)
 OR EXISTS(SELECT 1 FROM crm_control.business_config_revision_audit)
 OR EXISTS(SELECT 1 FROM crm_control.business_config_domain_catalog)
 OR EXISTS(SELECT 1 FROM crm_control.business_config_domain_schema_catalog)
 OR EXISTS(SELECT 1 FROM crm_runtime.response_batches WHERE config_revision_id IS NOT NULL) THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='M006 Config rollback refused: Config data, evidence, catalogue or pinned batch references remain';
 END IF;
 IF EXISTS(
  SELECT 1 FROM crm_control.retention_holds
  WHERE record_class IN ('business_config_revision_snapshot','business_config_revision_audit') AND released_at IS NULL
 ) OR EXISTS(
  SELECT 1 FROM crm_control.retention_holds
  WHERE record_class IN ('business_config_revision_snapshot','business_config_revision_audit')
 ) THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='M006 Config rollback refused: Config retention hold history remains';
 END IF;
 IF EXISTS(
  SELECT 1 FROM crm_control.retention_purge_operations
  WHERE purged_record_class IN ('business_config_revision_snapshot','business_config_revision_audit')
 ) THEN
  RAISE EXCEPTION USING ERRCODE='55000',MESSAGE='M006 Config rollback refused: Config purge operation evidence remains';
 END IF;
END;
$guard$;

DROP TRIGGER IF EXISTS business_config_revision_protect ON crm_control.business_config_revisions;
DROP TRIGGER IF EXISTS business_config_revision_audit_protect ON crm_control.business_config_revision_audit;
DROP TRIGGER IF EXISTS business_config_stream_protect ON crm_control.business_config_stream;
DROP TRIGGER IF EXISTS business_config_activation_evidence_protect ON crm_control.business_config_activation_evidence;

ALTER TABLE crm_runtime.response_batches
 DROP CONSTRAINT response_batches_config_revision_scope_fk,
 DROP COLUMN config_revision_id;

ALTER TABLE crm_control.business_config_revisions
 DROP CONSTRAINT business_config_previous_revision_scope_fk,
 DROP CONSTRAINT business_config_rollback_source_scope_fk,
 DROP CONSTRAINT business_config_activation_evidence_scope_fk;

DROP FUNCTION IF EXISTS crm_control.read_pinned_config_for_response_batch(uuid,text,bigint);
DROP FUNCTION IF EXISTS crm_control.pin_current_config_to_response_batch(uuid,text,bigint);
DROP FUNCTION IF EXISTS crm_control.create_business_config_rollback_draft(text,uuid,uuid,text,text);
DROP FUNCTION IF EXISTS crm_control.reject_business_config_revision(text,uuid,text,text);
DROP FUNCTION IF EXISTS crm_control.cancel_business_config_draft(text,uuid,text,text);
DROP FUNCTION IF EXISTS crm_control.activate_business_config_revision(text,uuid,uuid,text,text,text);
DROP FUNCTION IF EXISTS crm_control.approve_business_config_revision(text,uuid,text,text,text,text);
DROP FUNCTION IF EXISTS crm_control.validate_business_config_draft(text,uuid,text,text);
DROP FUNCTION IF EXISTS crm_control.update_business_config_draft(text,uuid,jsonb,text,text,timestamptz,timestamptz);
DROP FUNCTION IF EXISTS crm_control.create_business_config_draft(text,uuid,jsonb,text,text,timestamptz,timestamptz);
DROP FUNCTION IF EXISTS crm_control.record_business_config_audit(text,uuid,text,text,text,text,jsonb);
DROP FUNCTION IF EXISTS crm_control.find_business_config_request(text,text,text);
DROP FUNCTION IF EXISTS crm_control.protect_business_config_revision();
DROP FUNCTION IF EXISTS crm_control.protect_business_config_revision_audit();
DROP FUNCTION IF EXISTS crm_control.protect_business_config_stream();
DROP FUNCTION IF EXISTS crm_control.protect_business_config_activation_evidence();
DROP FUNCTION IF EXISTS crm_control.validate_business_config_snapshot(jsonb);
DROP FUNCTION IF EXISTS crm_control.business_config_text_hash(text);
DROP FUNCTION IF EXISTS crm_control.business_config_snapshot_hash(jsonb);

DROP TABLE crm_control.business_config_revision_audit;
DROP TABLE crm_control.business_config_stream;
DROP TABLE crm_control.business_config_activation_evidence;
DROP TABLE crm_control.business_config_revisions;
DROP TABLE crm_control.business_config_domain_schema_catalog;
DROP TABLE crm_control.business_config_domain_catalog;

DELETE FROM crm_control.retention_policies
WHERE record_class IN ('business_config_revision_snapshot','business_config_revision_audit');
DELETE FROM crm_control.retention_record_class_catalog
WHERE record_scope='BUSINESS'
 AND record_class IN ('business_config_revision_snapshot','business_config_revision_audit');

-- Restore the exact M005 Business purge allowlist and dispatch surface.
CREATE OR REPLACE FUNCTION crm_control.purge_business_retention(
 p_business_id text,p_record_class text,p_limit integer DEFAULT 100
)
RETURNS integer LANGUAGE plpgsql SECURITY DEFINER
SET search_path=pg_catalog,crm_control,crm_runtime,crm_identity
AS $function$
DECLARE v_table text; v_set text; v_count integer; v_actor text:=session_user::text;
BEGIN
 PERFORM crm_control.assert_platform_capability('crm_retention_worker');
 IF p_limit IS NULL OR p_limit<1 OR p_limit>500 THEN RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='purge batch size must be 1..500'; END IF;
 IF EXISTS(SELECT 1 FROM crm_control.retention_holds WHERE business_id=p_business_id AND record_class=p_record_class AND released_at IS NULL) THEN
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
  ELSE RAISE EXCEPTION USING ERRCODE='22023',MESSAGE='record class is not enabled for Business purge';
 END CASE;
 EXECUTE pg_catalog.format(
  'WITH picked AS (SELECT ctid FROM %s WHERE business_id=$1 AND retention_record_class=$2 AND retention_expires_at<=pg_catalog.clock_timestamp() AND retention_redacted_at IS NULL ORDER BY retention_expires_at LIMIT $3 FOR UPDATE SKIP LOCKED) UPDATE %s t SET %s,retention_redacted_at=pg_catalog.clock_timestamp() FROM picked WHERE t.ctid=picked.ctid',
  v_table,v_table,v_set
 ) USING p_business_id,p_record_class,p_limit;
 GET DIAGNOSTICS v_count=ROW_COUNT;
 INSERT INTO crm_control.retention_purge_operations(business_id,purged_record_class,records_redacted,actor_principal,operation_metadata)
 VALUES(p_business_id,p_record_class,v_count,v_actor,pg_catalog.jsonb_build_object('batch_limit',p_limit));
 RETURN v_count;
END;
$function$;

DELETE FROM crm_control.schema_migrations
WHERE migration_id='006_phase1_business_config_revision_engine';
COMMIT;
