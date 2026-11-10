# Phase 1 PostgreSQL 17 CI Validation — 2026-11-10

**PASS — isolated CI execution**

## Result

- Workflow: `Phase 1 PostgreSQL 17 validation`
- Run: `42832849433` (run number 3; event `push`)
- Run commit: `ff4347a1196e782da8b0e2588e2b7d6702c05dc9`
- Job: `postgres-17-sandbox` / job ID `129887171089`
- PostgreSQL image: `postgres:17.11`
- Run URL: https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/actions/runs/42832849433

The run completed successfully. It used an ephemeral GitHub Actions PostgreSQL service and a synthetic database named `phase1_sandbox`. No connection to the production `crm_state` database was made.

## Verified migration checksums

The workflow recomputed normalized SHA-256 over the UTF-8 bytes of each complete migration file, replacing only the embedded checksum with 64 zeroes during calculation.

| Migration | Normalized SHA-256 | Result |
|---|---|---|
| 001 canonical runtime schema | `612c6dd617aca0fc2f63825557e2b49854d0cd50eccffa688c23611f51fdf941` | PASS |
| 002 atomic runtime functions | `f037aaeb75b667ce7956e7a903512f59af529ce7d270991b47ad97ef7307e350` | PASS |
| 003 provider update ordering | `2f1274866f61b02a90362bf83fe3a21d9300f832b130887e76b9208f0c8b0295` | PASS |
| 004 identity lifecycle | `cc3281da06b9c7e856025e974d99b88132e4f36f08784aa328dc0936f9b84b1a` | PASS |

## Execution sequence

1. PostgreSQL 17.11 service initialized and became healthy.
2. Sandbox-only roles `crm_owner`, `crm_migrator`, and `crm_runtime` were created.
3. Migrations 001, 002, 003 and 004 were applied in order — PASS.
4. Rollback-only smoke fixtures 002, 003 and 004 were executed — PASS.
5. Rollbacks 004, 003, 002 and 001 were executed in reverse order — PASS.
6. Final catalog assertion confirmed `crm_control`, `crm_identity` and `crm_runtime` were all absent — PASS.

The job log includes all four checksum-pass lines, the smoke group for each fixture, each reverse rollback group, and the terminal line `PASS: clean disposable database`.

## Fixture corrections found by live execution

The first two CI attempts were useful failures, not successful tests:

- Smoke 002's so-called exact inbound replay generated a fresh `clock_timestamp()` on replay. The provider event timestamp therefore changed, and the API correctly classified the request as a provider-key collision. The fixture now captures the event timestamp once, reuses it for exact replay and payload-conflict replay, and asserts `payload_hash_mismatch` for the changed payload.
- The same old smoke fixture attempted to mark both historical and replacement mappings as open candidates and later both as verified. That contradicted the database uniqueness invariants. The fixture now rejects only the specific historical mapping being tested and restores only that mapping; it does not create duplicate current mappings or multiple open candidates.
- Smoke 003 used `synthetic-user-A/B` in its identity map while its provider payloads supplied `from.id` values `3001/3002`. Migration 004 correctly returned `identity_review`. The fixture identity keys now match the sender IDs in the synthetic provider payloads.

These corrections were confined to smoke fixtures. They did not relax database constraints or weaken runtime validation.

## Scope and limits

**What this PASS establishes:** migrations 001–004 parse and apply on PostgreSQL 17.11; their checksum ledger values match; the 002/003/004 rollback-only smoke scripts complete against the combined schema; the reverse rollback succeeds on the synthetic empty test state; and all Phase 1 schemas are removed afterward.

**What it does not establish:**

- It is not a production migration or a write to the live CRM database.
- It does not validate real Bale ingress, webhook HTTP 2xx/5xx mapping, n8n execution, or any real outbound message.
- Migration 004 identity/ingress/outbox two-session concurrency is PASS in run `42845176747`; the scripted A/B/C/D1/D2 cases are documented in `PHASE1_IDENTITY_CONCURRENCY_CI_VALIDATION_2026-11-10.md`. Migration 003 provider-update concurrency remains NOT EXECUTED.
- The Windows PowerShell sandbox scripts were not executed on the owner's machine; the CI job exercises the SQL sequence directly.
- Retention, legal holds, redaction and purge policy remain a separate owner-approved migration gate.

## Next gates

1. Execute `database/tests/003_phase1_provider_update_ordering_concurrency_runbook.md` on a fresh disposable PostgreSQL 17 target.
2. Validate the PowerShell Start/Apply/Smoke/Rollback/Stop scripts in the owner's Windows Docker environment.
4. Only after these gates and separate explicit authorization should any deployment discussion include a non-disposable database.

**Current decision:** Source review, sequential PostgreSQL 17 validation and Migration 004 identity/ingress/outbox concurrency are PASS. Migration 003 provider-ordering concurrency and Windows operator-script validation remain open. Production deployment remains out of scope.

## Source-level smoke guard counts

| Fixture | Source-level `RAISE EXCEPTION` guards | Execution |
|---|---:|---|
| 002 atomic runtime API | 74 | PASS |
| 003 provider update ordering | 67 | PASS |
| 004 identity lifecycle | 38 | PASS |

These figures count fail-fast assertions written in each fixture. They are not new acceptance-test IDs and are not interpreted as separate test runs; each fixture's complete PostgreSQL `DO` block executed without an exception, and its cleanup transaction completed.


## Aggregate revalidation after final Migration 004 source corrections — 2026-11-10

**Latest run: [42887460253](https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/actions/runs/42887460253), head commit `f60ccc7a629f22cc22d89e2649dd6503ee19b073`. All three jobs completed successfully.**

| Job | Job ID | Result | Confirmed scope |
|---|---:|---|---|
| `postgres-17-sandbox` | `130079466349` | PASS | Four UTF-8 checksums; apply 001→004; smoke 002/003/004; reverse rollback 004→001; all Phase 1 schemas absent |
| `postgres-17-identity-concurrency` | `130079466866` | PASS | M004 A/B/C/D1/D2 plus M003 provider-ordering A–E |
| `windows-powershell-preflight` | `130079466727` | PASS | Seven PowerShell scripts parsed under 5.1; checksum verifier under 5.1 and PowerShell 7 |

### Exact source version exercised

The current default-branch files were fetched both at the run commit SHA and at the current default branch. The contents are identical for Migration 004, its rollback and the identity smoke fixture.

- Migration 004 checksum: `db7d87d53c93724dc2314b9c6bb29c8d45ef9d7af5ff4236ebb43573c5be37d7`.
- Identity smoke fixture: 38 source-level assertions; the fixture itself completed in the PostgreSQL job.
- Rollback at the run SHA includes the audit/lifecycle guard for rejected, revoked and superseded statuses.
- The identity two-session log explicitly reports PASS for A inbound-first, B rebind-first, C exact replay/changed-request conflict, D1 claim-first and D2 operator-first.
- The provider-ordering two-session log explicitly reports PASS for A duplicate delivery, B competing claims, C payload conflict/stale fence, D same-batch reclaim/new generation and E numeric ordering across chats.
- The Windows job parses all seven sandbox scripts and verifies all four migration checksums. It does **not** launch Docker Compose or execute the SQL scripts on the owner's Windows host.

This is the authoritative aggregate CI evidence for the current M004 source. Earlier runs 42832849433, 42845176747, 42846452845 and 42853261202 remain historical constituent runs; do not use their older Migration 004 checksum as the current checksum.

**Still not established:** owner-local Docker Start/Apply/Smoke/Rollback/Stop; live Bale bot/account identity and trusted Business_ID mapping; provider API receive in the real bot; live n8n/database/Sheets/Qdrant integration; retention policy approval. No production `crm_state` connection or change occurred.
