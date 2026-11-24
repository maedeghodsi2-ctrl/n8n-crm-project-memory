# Phase 4 — Suppression Episode/Event schema PostgreSQL 17 disposable smoke evidence — 2026-11-24

> **Historical precursor — superseded.** This document records the earlier run 45327219914 before the immutable `installation_binding` table and corrected two-session barrier were included. The authoritative latest evidence is [PHASE4_SUPPRESSION_EPISODE_EVENT_PG17_DISPOSABLE_SCHEMA_SMOKE_EVIDENCE_2026-11-24.md](PHASE4_SUPPRESSION_EPISODE_EVENT_PG17_DISPOSABLE_SCHEMA_SMOKE_EVIDENCE_2026-11-24.md), run **45328255629** / job **138222948846**. Use that later result; do not combine counts or claim this earlier run covered the binding guard.

**Classification:** PASS — DISPOSABLE POSTGRESQL 17 SCHEMA/CONSTRAINT/PRIVILEGE SMOKE ONLY  
**Live deployment status:** NOT APPLIED. No operational database was touched.

## 1. GitHub Actions execution

- Workflow: `.github/workflows/phase4-suppression-episode-storage-pg17-smoke.yml`
- Storage DDL draft: `database/schemas/2026-11-24_phase4_suppression_episode_event_draft.sql`
- Rollback-only test: `database/tests/2026-11-24_phase4_suppression_episode_event_schema_pg17_smoke.sql`
- Run **45327219914**, job **138219598279** — success.
- [Open CI run](https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/actions/runs/45327219914).

The workflow creates a disposable postgres:17 service, creates temporary NOLOGIN owner/Runtime/Audit roles, creates a temporary crm_state database/schema, applies the candidate storage DDL as SET ROLE phase4_smsir_owner, runs synthetic assertions, and destroys the service container at job completion.

## 2. DDL application result

The candidate schema applied successfully in the disposable database:
- 2 tables created: inbound_suppression_episode and inbound_suppression_event.
- 5 indexes created, including the partial unique active-episode index, provider-source uniqueness and lifecycle operation uniqueness.
- PUBLIC, Runtime and Audit were explicitly revoked from both base tables.
- The preflight accepted the exact disposable database, schema and non-elevated NOLOGIN owner role.
- No extension, function, trigger, retention policy or production credential was created.

## 3. Synthetic assertions completed

The rollback-only PostgreSQL test passed:
- Same logical HMAC key cannot have two simultaneous active episodes.
- A prior superseded episode remains as history and a new active episode for the same key is allowed.
- Provider event source key is unique and rejects duplicate source rows.
- Lifecycle event CHECK shape accepts a complete authorized transition fixture.
- Partial retention-policy tuple is rejected.
- BIGINT maximum Receive ID remains exact; BIGINT overflow is rejected.
- Runtime direct DML on the two new base tables is denied.
- Audit direct base-table SELECT/DML is denied.
- All data test transactions rolled back. Final readback returned **0 episode rows and 0 event rows**.

## 4. Important evidence limitations

This proves PostgreSQL 17 accepts and enforces the *storage draft* constraints/indexes and the current no-direct-table-grant boundary in an empty disposable database.

It does **not** prove:
- Atomic API functions or SECURITY DEFINER search_path/ownership/grants (none exist yet).
- Actual concurrent transactions on the same active key, advisory-lock ordering, Inbox claim integration or atomic Inbox/Episode/Event commit/rollback.
- Real Runtime/Audit credential authentication from n8n.
- Append-only protections against the owner/superuser; no immutable trigger or purge API exists yet.
- Approved retention duration, lifecycle/reactivation authority, legal hold or deletion policy.
- HMAC Crypto v2 runtime/key custody, inbound/Primary/JIT integration, Provider API or customer dispatch.

This smoke is not a registered T-series test and does not change TEST_INDEX.md. It is not migration approval.

## 5. Non-actions

- No SQL ran against the live crm_state database or crm-postgres container.
- No operational roles, grants, schema, tables, indexes, functions, credentials or workflow were changed.
- No live inbox/customer rows, phone, message, token or production key were read.
- No SMS.ir provider GET/POST, SMS, activation, dispatch, migration/cutover, Phase 1 or n8n_pg_stage change occurred.

## 6. Next technical gate

Design and validate the atomic SECURITY DEFINER function layer on the disposable PostgreSQL 17 lane:
1. Receipt ingress with exact immutable replay comparison and review_required conflict result.
2. Atomic claim/read/finalize/retry functions using the claim token.
3. Unmatched STOP Episode/Event/Inbox finalization in one transaction, with token read from the locked Inbox row.
4. Suppression lookup and separately authorized lifecycle function.
5. Direct DML/role privilege denial, source replay conflict, same-key concurrent STOP, failure rollback and exact readback tests.

Do not apply to live crm_state until HMAC credential/key custody and owner retention/reactivation policies are approved, replacement workflows are implemented, and all disposable PostgreSQL 17 integration tests pass.
