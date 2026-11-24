-- PHASE 4 — Suppression Episode + Append-only Event Journal
-- STATUS: DESIGN DRAFT ONLY — DO NOT RUN AGAINST ANY PERSISTENT OR OPERATIONAL DATABASE.
-- The only allowed execution is the linked disposable PostgreSQL 17 CI smoke,
-- which creates a throwaway database/service and rolls back all synthetic rows.
-- This file defines storage shape only; it does not define the atomic API functions.
--
-- Target database: crm_state
-- Target schema: phase4_smsir
-- Required owner: phase4_smsir_owner (must be a pre-created NOLOGIN role).
--
-- Preconditions before any live or persistent target execution:
--   1. Owner-approved retention basis, duration, clock start, hold and deletion policy.
--   2. Owner-approved lifecycle/reactivation source, actor classes and evidence standard.
--   3. Crypto v2 HMAC runtime/key custody/recovery gate closed.
--   4. The Runtime/Audit and all Inbox writes have been converted to the API contract.
--   5. Disposable PostgreSQL 17 parser/apply/rollback/concurrency/privilege tests pass.
--   6. A complete current n8n_core backup and restore plan remains valid.
--
-- The disposable CI schema smoke is parser/constraint/privilege-boundary evidence
-- only. It does not close any live deployment precondition or authorize applying
-- this file to crm_state or another persistent database.
--
-- Privacy:
--   - No raw/canonical mobile, raw message, provider line number, HMAC input or secret.
--   - recipient_token is a pseudonymous HMAC-SHA256 hex value; protect it as sensitive.
--   - All provider Receive IDs remain BIGINT, never JavaScript Number.
--
-- Lifecycle:
--   - Initial active state blocks outbound.
--   - retain_until is a data-retention deadline only, never STOP expiry.
--   - The only draft non-active state here is superseded; owner must approve vocabulary.
--   - No timestamp-based transition is defined.
--
-- Locking/uniqueness:
--   - One active episode per exact business/scope/channel/key-version/token.
--   - Multiple historical superseded episodes may remain.
--   - Provider receive idempotency is independent of logical HMAC-key uniqueness.
--
-- IMPORTANT: no owner role, application roles, table grants, functions, triggers,
-- extension, policy table or operational workflow is created by this draft.

BEGIN;

DO $preflight$
BEGIN
  IF pg_catalog.current_database() <> 'crm_state' THEN
    RAISE EXCEPTION 'Wrong database: expected crm_state';
  END IF;

  IF current_user <> 'phase4_smsir_owner' THEN
    RAISE EXCEPTION 'Run only under the dedicated phase4_smsir_owner role';
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM pg_catalog.pg_roles
    WHERE rolname = 'phase4_smsir_owner'
      AND rolcanlogin = false
      AND rolsuper = false
      AND rolcreatedb = false
      AND rolcreaterole = false
      AND rolreplication = false
      AND rolbypassrls = false
  ) THEN
    RAISE EXCEPTION 'Required least-privilege NOLOGIN owner role is absent or elevated';
  END IF;

  IF pg_catalog.to_regnamespace('phase4_smsir') IS NULL THEN
    RAISE EXCEPTION 'Required schema phase4_smsir does not exist';
  END IF;

  IF NOT EXISTS (
    SELECT 1
    FROM pg_catalog.pg_roles
    WHERE rolname = 'phase4_smsir_runtime'
      AND rolsuper = false
      AND rolcreatedb = false
      AND rolcreaterole = false
      AND rolreplication = false
      AND rolbypassrls = false
  ) OR NOT EXISTS (
    SELECT 1
    FROM pg_catalog.pg_roles
    WHERE rolname = 'phase4_smsir_audit'
      AND rolsuper = false
      AND rolcreatedb = false
      AND rolcreaterole = false
      AND rolreplication = false
      AND rolbypassrls = false
  ) THEN
    RAISE EXCEPTION 'Expected least-privilege Runtime and Audit roles are absent or elevated';
  END IF;

  IF pg_catalog.to_regclass('phase4_smsir.inbound_suppression_episode') IS NOT NULL THEN
    RAISE EXCEPTION 'Episode table already exists; inspect manually before proceeding';
  END IF;

  IF pg_catalog.to_regclass('phase4_smsir.inbound_suppression_event') IS NOT NULL THEN
    RAISE EXCEPTION 'Event table already exists; inspect manually before proceeding';
  END IF;
END;
$preflight$;

CREATE TABLE phase4_smsir.inbound_suppression_episode (
  suppression_id UUID PRIMARY KEY DEFAULT pg_catalog.gen_random_uuid(),

  business_id TEXT NOT NULL
    CHECK (NULLIF(pg_catalog.btrim(business_id), '') IS NOT NULL),
  suppression_scope TEXT NOT NULL
    CHECK (suppression_scope = 'internal_stop'),
  channel TEXT NOT NULL
    CHECK (channel = 'sms'),
  key_version TEXT NOT NULL
    CHECK (NULLIF(pg_catalog.btrim(key_version), '') IS NOT NULL),
  recipient_token TEXT NOT NULL
    CHECK (recipient_token ~ '^[0-9a-f]{64}$'),

  -- Do not add a non-active value without the owner-approved lifecycle contract.
  status TEXT NOT NULL DEFAULT 'active'
    CHECK (status IN ('active', 'superseded')),
  effective_at TIMESTAMPTZ NOT NULL,

  -- Retention-policy tuple is either fully absent or fully evidenced.
  -- A write API must fail closed while no approved policy is available.
  retain_until TIMESTAMPTZ,
  retention_policy_id TEXT,
  retention_policy_version TEXT,
  retention_clock_started_at TIMESTAMPTZ,

  first_provider_name TEXT NOT NULL
    CHECK (first_provider_name = 'SMS.ir'),
  first_provider_environment TEXT NOT NULL
    CHECK (first_provider_environment IN ('sandbox', 'production')),
  first_provider_receive_id BIGINT NOT NULL
    CHECK (first_provider_receive_id > 0),
  first_source_endpoint TEXT NOT NULL
    CHECK (first_source_endpoint IN ('latest', 'live', 'archive', 'manual_test')),
  first_received_at TIMESTAMPTZ NOT NULL,
  first_destination_line_reference TEXT NOT NULL
    CHECK (NULLIF(pg_catalog.btrim(first_destination_line_reference), '') IS NOT NULL),

  last_provider_name TEXT NOT NULL
    CHECK (last_provider_name = 'SMS.ir'),
  last_provider_environment TEXT NOT NULL
    CHECK (last_provider_environment IN ('sandbox', 'production')),
  last_provider_receive_id BIGINT NOT NULL
    CHECK (last_provider_receive_id > 0),
  last_source_endpoint TEXT NOT NULL
    CHECK (last_source_endpoint IN ('latest', 'live', 'archive', 'manual_test')),
  last_received_at TIMESTAMPTZ NOT NULL,
  last_destination_line_reference TEXT NOT NULL
    CHECK (NULLIF(pg_catalog.btrim(last_destination_line_reference), '') IS NOT NULL),

  created_at TIMESTAMPTZ NOT NULL DEFAULT pg_catalog.now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT pg_catalog.now(),

  CHECK (
    (
      retain_until IS NULL
      AND retention_policy_id IS NULL
      AND retention_policy_version IS NULL
      AND retention_clock_started_at IS NULL
    )
    OR
    (
      retain_until IS NOT NULL
      AND NULLIF(pg_catalog.btrim(retention_policy_id), '') IS NOT NULL
      AND NULLIF(pg_catalog.btrim(retention_policy_version), '') IS NOT NULL
      AND retention_clock_started_at IS NOT NULL
      AND retain_until > retention_clock_started_at
    )
  )
);

-- A later STOP after a prior authorized supersession may create a new episode,
-- while the prior non-active episode remains preserved.
CREATE UNIQUE INDEX inbound_suppression_episode_one_active_uq
  ON phase4_smsir.inbound_suppression_episode
    (business_id, suppression_scope, channel, key_version, recipient_token)
  WHERE status = 'active';

CREATE INDEX inbound_suppression_episode_history_idx
  ON phase4_smsir.inbound_suppression_episode
    (business_id, suppression_scope, channel, key_version, recipient_token, effective_at DESC);

CREATE TABLE phase4_smsir.inbound_suppression_event (
  event_id UUID PRIMARY KEY DEFAULT pg_catalog.gen_random_uuid(),
  suppression_id UUID NOT NULL
    REFERENCES phase4_smsir.inbound_suppression_episode(suppression_id)
    ON DELETE RESTRICT,

  event_type TEXT NOT NULL
    CHECK (event_type IN ('provider_stop_observed', 'lifecycle_transition')),

  -- Provider observation fields: Receive ID remains BIGINT.
  provider_name TEXT,
  provider_environment TEXT,
  provider_receive_id BIGINT,
  source_endpoint TEXT,
  destination_line_reference TEXT,
  received_at TIMESTAMPTZ,

  -- Lifecycle transition fields; actor identity is derived/verified by API.
  operation_id UUID,
  previous_status TEXT,
  resulting_status TEXT,
  actor_id TEXT,
  actor_class TEXT,
  reason_code TEXT,
  evidence_reference TEXT,
  lifecycle_policy_reference TEXT,
  hold_evaluation_reference TEXT,
  hold_checked BOOLEAN,
  hold_active BOOLEAN,
  effective_at TIMESTAMPTZ,

  recorded_at TIMESTAMPTZ NOT NULL DEFAULT pg_catalog.now(),

  CHECK (
    (
      event_type = 'provider_stop_observed'
      AND provider_name IS NOT NULL
      AND provider_name = 'SMS.ir'
      AND provider_environment IS NOT NULL
      AND provider_environment IN ('sandbox', 'production')
      AND provider_receive_id IS NOT NULL
      AND provider_receive_id > 0
      AND source_endpoint IS NOT NULL
      AND source_endpoint IN ('latest', 'live', 'archive', 'manual_test')
      AND NULLIF(pg_catalog.btrim(destination_line_reference), '') IS NOT NULL
      AND received_at IS NOT NULL
      AND operation_id IS NULL
      AND previous_status IS NULL
      AND resulting_status IS NULL
      AND actor_id IS NULL
      AND actor_class IS NULL
      AND reason_code IS NULL
      AND evidence_reference IS NULL
      AND lifecycle_policy_reference IS NULL
      AND hold_evaluation_reference IS NULL
      AND hold_checked IS NULL
      AND hold_active IS NULL
      AND effective_at IS NULL
    )
    OR
    (
      event_type = 'lifecycle_transition'
      AND provider_name IS NULL
      AND provider_environment IS NULL
      AND provider_receive_id IS NULL
      AND source_endpoint IS NULL
      AND destination_line_reference IS NULL
      AND received_at IS NULL
      AND operation_id IS NOT NULL
      AND previous_status IS NOT NULL
      AND previous_status = 'active'
      AND resulting_status IS NOT NULL
      AND resulting_status = 'superseded'
      AND NULLIF(pg_catalog.btrim(actor_id), '') IS NOT NULL
      AND NULLIF(pg_catalog.btrim(actor_class), '') IS NOT NULL
      AND NULLIF(pg_catalog.btrim(reason_code), '') IS NOT NULL
      AND NULLIF(pg_catalog.btrim(evidence_reference), '') IS NOT NULL
      AND NULLIF(pg_catalog.btrim(lifecycle_policy_reference), '') IS NOT NULL
      AND NULLIF(pg_catalog.btrim(hold_evaluation_reference), '') IS NOT NULL
      AND hold_checked IS NOT NULL
      AND hold_checked = true
      AND hold_active IS NOT NULL
      AND hold_active = false
      AND effective_at IS NOT NULL
    )
  )
);

-- Provider event source idempotency is distinct from logical episode uniqueness.
-- A duplicate source tuple must be compared against the immutable source fields
-- and linked Episode; changed values return review_required, never DO UPDATE.
CREATE UNIQUE INDEX inbound_suppression_event_provider_source_uq
  ON phase4_smsir.inbound_suppression_event
    (provider_name, provider_environment, provider_receive_id)
  WHERE event_type = 'provider_stop_observed';

CREATE UNIQUE INDEX inbound_suppression_event_lifecycle_operation_uq
  ON phase4_smsir.inbound_suppression_event (operation_id)
  WHERE event_type = 'lifecycle_transition';

CREATE INDEX inbound_suppression_event_episode_history_idx
  ON phase4_smsir.inbound_suppression_event (suppression_id, recorded_at);

-- Runtime and Audit grants are deliberately absent from this storage draft.
-- They may be added only after the atomic API functions are implemented/tested.
REVOKE ALL PRIVILEGES
  ON TABLE phase4_smsir.inbound_suppression_episode
  FROM PUBLIC;

REVOKE ALL PRIVILEGES
  ON TABLE phase4_smsir.inbound_suppression_event
  FROM PUBLIC;

REVOKE ALL PRIVILEGES
  ON TABLE phase4_smsir.inbound_suppression_episode
  FROM phase4_smsir_runtime;

REVOKE ALL PRIVILEGES
  ON TABLE phase4_smsir.inbound_suppression_episode
  FROM phase4_smsir_audit;

REVOKE ALL PRIVILEGES
  ON TABLE phase4_smsir.inbound_suppression_event
  FROM phase4_smsir_runtime;

REVOKE ALL PRIVILEGES
  ON TABLE phase4_smsir.inbound_suppression_event
  FROM phase4_smsir_audit;

COMMENT ON TABLE phase4_smsir.inbound_suppression_episode IS
  'Design draft only. Business-local unmatched internal STOP episodes. Token is pseudonymous and sensitive; retain_until is data retention only, never STOP expiry.';

COMMENT ON TABLE phase4_smsir.inbound_suppression_event IS
  'Design draft only. Provider STOP observations and authorized lifecycle transitions; no raw mobile, message, HMAC input or key material. Application Runtime/Audit roles must not UPDATE or DELETE.';

COMMIT;

-- POST-APPLY TESTS ARE NOT INCLUDED HERE AND MUST RUN ONLY IN A DISPOSABLE PG17 DATABASE:
-- - verify the partial unique active index and preservation of superseded history;
-- - verify provider Receive BIGINT boundaries and source replay conflicts;
-- - verify event/episode CHECK behavior for both event types;
-- - verify no PUBLIC/Runtime/Audit direct writes;
-- - verify transaction API atomicity and concurrent same-key STOP behavior;
-- - rollback and verify no residual schema objects.
--
-- No functions, roles, grants, triggers, retention policy, HMAC key or provider state
-- are created in this file. Do not run this draft against crm_state.
