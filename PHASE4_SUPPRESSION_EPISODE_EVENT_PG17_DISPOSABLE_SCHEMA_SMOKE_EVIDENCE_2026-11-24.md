# Phase 4 — Suppression episode/event PostgreSQL 17 disposable schema smoke evidence — 2026-11-24

**Classification:** PASS — DISPOSABLE POSTGRESQL 17 SCHEMA / INDEX / SELECTED PRIVILEGE TEST ONLY  
**Operational DB:** NOT ACCESSED  
**Implementation state:** Storage draft only; no atomic API functions have been implemented.

## 1. Authoritative CI run

- Workflow: `.github/workflows/phase4-suppression-episode-storage-pg17-smoke.yml`
- Latest run: **45329221460**
- Job: **138226058902**
- Head commit: `55e43b1c3e9c8bc63607b7179eab89340fc7fe81`
- Conclusion: **success**
- This accepted run includes the immutable `installation_binding` DDL, corrected two-session concurrency harness and explicit ephemeral-only session GUC guard. Before applying the draft, the job sets `phase4.allow_ephemeral_schema_smoke='yes'`; the DDL preflight refuses to proceed if this flag is absent. This is an accidental-execution safeguard, not a security boundary.
- Predecessor run 45328255629 (job 138222948846) passed the same schema/concurrency tests before the GUC guard was added. Run 45329204776 was cancelled by concurrency replacement before test steps ran; it is not a failed test result.
- Target: GitHub Actions ephemeral service container using `postgres:17`; a temporary database/schema/roles named `crm_state` / `phase4_smsir` were created inside that throwaway container only.
- [Open the latest CI run](https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/actions/runs/45329221460).

Relevant artifact revisions:
- Storage draft: `database/schemas/2026-11-24_phase4_suppression_episode_event_draft.sql` — blob `78bb1778b3d783704ac090888b51ea593dc8d699`.
- Schema/privilege smoke: `database/tests/2026-11-24_phase4_suppression_episode_event_schema_pg17_smoke.sql` — blob `5af081cb2ffb2edca7d09cf7426d3bf549acec41`.
- Two-session concurrency harness: `database/tests/2026-11-24_phase4_suppression_episode_event_pg17_concurrency.sh` — blob `4f4ded08c5fd598693b7646b74ba722056db95b6`.
- Workflow: `.github/workflows/phase4-suppression-episode-storage-pg17-smoke.yml` — blob `17689baf978441992ffd71da86f74754eaf08a16`.

## 2. Verified in the ephemeral PostgreSQL 17 service

### Storage/schema constraints
- Updated storage draft applied successfully under a disposable NOLOGIN `phase4_smsir_owner` role.
- The draft now also defines `phase4_smsir.installation_binding` as a one-row owner-provisioned fixed Business_ID authority. The DDL deliberately inserts no real value. Its preflight requires the session-local custom flag `phase4.allow_ephemeral_schema_smoke='yes'`, which only the disposable CI job sets; ordinary/manual invocation fails closed without the flag. This flag is an accidental-execution guard only, not a privilege boundary.
- The test inserted only a synthetic binding in a rollback-only transaction and proved UPDATE, DELETE and TRUNCATE are rejected by the immutable binding trigger (SQLSTATE 55000).
- Runtime and Audit have no direct SELECT/INSERT/UPDATE/DELETE/TRUNCATE access to the installation-binding table in the disposable role assertions.
- One active episode per exact logical identity was enforced by the partial unique index.
- A second active episode for the same logical key was rejected by that index.
- After the test owner changed the first fixture to `superseded`, a new active episode for the same logical key could be inserted while the old history remained.
- Provider source tuple uniqueness rejected a duplicate `provider_stop_observed` event.
- A lifecycle-transition event using the candidate typed fields passed its CHECK contract.
- Partial retention-policy tuple failed its CHECK constraint as expected.
- PostgreSQL BIGINT maximum `9223372036854775807` round-tripped exactly; overflow `9223372036854775808` was rejected.

### Real two-session partial-unique-index race
The concurrency harness was corrected before this accepted run:
- Transaction A uses an explicit `application_name=phase4_suppression_concurrency_tx_a`, inserts the candidate active key, then holds the transaction open during `pg_sleep(5)`.
- The observer excludes its own backend PID and waits specifically for the named A session to be executing that sleep query; this avoids self-matching the polling query.
- A separate psql process starts transaction B with the same logical key while A holds the uncommitted unique-index key.
- B was rejected by `inbound_suppression_episode_one_active_uq`.
- Final readback printed:
  - `POSTGRES_CONCURRENT_ACTIVE_EPISODE_UNIQUENESS=PASS`
  - `ONE_ACTIVE_EPISODE=PASS`
  - `SECOND_INSERT_DENIED_BY_PARTIAL_UNIQUE_INDEX=PASS`

The earlier run **45327704335** also concluded success, but its first barrier condition could count its own observer query; do not rely on it as concurrency evidence. Run **45327871708** was the corrected predecessor before the immutable binding test was added. Run **45328255629** is the accepted authoritative run: it includes the corrected two-session barrier plus the installation-binding storage/guard assertions.

### Runtime and Audit direct table privileges
The schema smoke expanded the negative privilege checks:
- Runtime has no direct INSERT, UPDATE, DELETE or TRUNCATE on either episode or event tables; direct INSERT/UPDATE/DELETE and TRUNCATE attempts were denied.
- Audit has no direct SELECT, INSERT, UPDATE, DELETE or TRUNCATE on either episode or event table; direct SELECT/UPDATE/DELETE/TRUNCATE attempts were denied.
- The temporary test grants schema USAGE only to prove the base-table denial boundary; no application function grants exist in the draft.

### Cleanup
- Data-test transactions were rolled back.
- The two-session concurrency fixture was explicitly deleted after its count assertion.
- Final disposable-database readback: `residual_installation_binding_rows=0`, `residual_episode_rows=0`, `residual_event_rows=0`.
- CI stopped the temporary Postgres service container successfully.

## 3. Reference-model evidence — separate layer

The separate synthetic in-memory reference model completed:
- Run **45327626488**, job **138220909900** — success.
- **16/16 scenarios, 63 assertions, zero failures.**
- SE-16 verifies the explicit minimized Inbox receipt projection, exact duplicate no-op, changed line provenance `review_required`, preservation of original receipt, Receive ID decimal-text preservation, rejection of JavaScript Number and BIGINT overflow, and rejection of extra raw/mobile or mutable processing fields.
- [Open model CI run](https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/actions/runs/45327626488).

The initial SE-16 double-registration and the intervening failing test run were corrected and superseded. Count only the final 16/63 run.

### Installation-binding boundary

The current schema draft creates a candidate protected binding table and a row/table mutation guard, but the persistent operational database still has no verified Business_ID binding row. The CI's `BIZ-PG17-SYNTHETIC` is test-only and was rolled back. A separate owner-controlled, out-of-band provisioning step must supply the exact approved installation value and evidence reference. No Business_ID value is written to this repository or conversation. The DDL guard alone does not implement an API reader/check; `read_installation_business_binding()` and the acceptance/processor checks remain design/API work.

## 4. Evidence limits — no release claims

This is real PostgreSQL 17 behavior, but only for the isolated storage/index/role smoke:
- It proves PostgreSQL parser/apply of the current storage draft in the disposable test DB.
- It proves the partial unique active index serializes a concurrent same-key insertion and leaves exactly one active episode.
- It proves selected Runtime/Audit base-table privilege denials for the draft roles.
- It does **not** test a real atomic function that accepts/claims Inbox, inserts the event, creates/updates the episode and finalizes Inbox in one transaction.
- It does not test advisory-lock order, lifecycle-vs-STOP race, full event idempotency fingerprints, Inbox duplicate comparison in PostgreSQL, transactional failure/rollback across all three tables, or role EXECUTE permissions on future functions.
- It does not prove immutability against the table owner or a superuser. The draft owner is NOLOGIN; owner/membership/SET ROLE restrictions remain part of the production privilege design.
- It does not validate retention duration/clock/refresh, legal/business holds, reactivation authority, actor identity, key custody/rotation/recovery, HMAC Crypto v2, the live n8n Intake/Processor/Primary/JIT paths, provider APIs or customer dispatch.
- The smoke tests are not a production schema approval and are not a T-series test registration.

## 5. Non-actions

- No connection to the operational crm_state database, host Docker daemon or n8n instance was made.
- No persistent schema, Inbox, role, grant, credential, key, workflow or customer row was changed.
- No n8n workflow/node/credential was created, edited, bound, activated, published or executed.
- No SMS.ir provider call, SMS/customer dispatch, raw mobile, raw message or production HMAC material was accessed.
- No Phase 1 workflow/database/Stage resource was changed by this Phase 4 smoke.

## 6. Next technical gate

Implement/review the atomic API contract before any persistent DDL:
1. Exact provider receipt duplicate comparison on the allowlisted minimized projection; same provider key + changed projection must return review_required, not generic duplicate.
2. API functions for receipt accept, claim, unmatched STOP record+event+episode+Inbox finalization, ordinary finalization and outbound suppression check.
3. Single lock order and bounded deadlock/unique-conflict behavior with real concurrent PostgreSQL sessions.
4. Lifecycle transition through a separate authenticated operator boundary; no Runtime EXECUTE.
5. Reconcile the existing table-level Runtime Inbox UPDATE grant with the required function-only write boundary.
6. Owner decisions for retention, holds, reactivation and key-version manifest before final DDL/signatures.

Until those gates close, do not run storage DDL against operational crm_state, create Runtime/Audit n8n credentials, bind workflow nodes or release customer dispatch.
