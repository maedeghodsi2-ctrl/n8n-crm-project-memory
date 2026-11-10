# Phase 1 — Migration 004 Independent Source Review

**Date:** 2026-11-10  
**Status:** Source-level review complete; PostgreSQL 17.11 sequential apply/smoke/rollback and M003/M004 concurrency CI PASS; Windows PowerShell 5.1/7 syntax+checksum preflight PASS; owner's local Docker runtime NOT RUN.  
**Scope:** Migration 004, rollback 004, identity smoke fixture, identity/ingress concurrency runbook, sandbox preflight/apply/smoke/rollback scripts, role grants, and outbound claim/receipt/timeout functions in migration 002.

## Executive result

The static source review found and corrected three material implementation issues during this continuation:

1. **Identity vs. first-message race:** inbound acceptance and identity operator actions now use the same participant-scoped transaction advisory lock before row-lock work. This prevents a new conversation's first inbound from arriving after the revoke/rebind conversation scan.
2. **Completed message inside an active batch:** revoke/rebind now remain blocked while the frozen sequence range is still active even if the inbound rows have already been marked completed. A missing/mismatched active-batch record fails closed when the conversation contains this participant.
3. **Outbound intent lifecycle:** the pending-work helper locks identity before matching outbox rows. Pending unsent intents are cancelled atomically during revoke/rebind and counted in the audited result. Attempting/unknown sends remain blockers until provider outcome reconciliation. Both revoke and rebind have rollback-only fixture coverage.

A rollback discrepancy was also corrected: the rollback now restores the original Migration 002 accept_inbound_message definition byte-for-byte.

These are **source-review findings**, not runtime test passes. No migration was applied and no database object or row was changed.

## Final Migration 004 checksum

Normalized SHA-256, calculated over the complete UTF-8 source with the embedded checksum replaced by 64 zeroes:

db7d87d53c93724dc2314b9c6bb29c8d45ef9d7af5ff4236ebb43573c5be37d7

The sandbox preflight expected hash, migration README, API contract, finite test register, session checkpoint and NEXT_ACTION checkpoint were synchronized to this exact value.

## Static cross-check results

| Check | Result |
|---|---|
| Migration 001 normalized checksum | Match — 612c6dd617aca0fc2f63825557e2b49854d0cd50eccffa688c23611f51fdf941 |
| Migration 002 normalized checksum | Match — f037aaeb75b667ce7956e7a903512f59af529ce7d270991b47ad97ef7307e350 |
| Migration 003 normalized checksum | Match — 2f1274866f61b02a90362bf83fe3a21d9300f832b130887e76b9208f0c8b0295 |
| Migration 004 normalized checksum | Match — db7d87d53c93724dc2314b9c6bb29c8d45ef9d7af5ff4236ebb43573c5be37d7 |
| Migration 004 function definitions | 10 total: 9 new identity helper/operator/list functions + 1 replacement inbound function |
| SECURITY DEFINER / fixed search_path | 10 / 10 |
| Explicit role grant statements in Migration 004 | 2 runtime grant statements (inbound acceptance and bounded review-ID listing); 5 operator-function grants to crm_migrator |
| Private identity helpers | No direct EXECUTE grants to runtime or migrator |
| Rollback function drops | 9 new function signatures |
| Rollback inbound function | Exact byte-for-byte match to Migration 002 |
| Identity smoke fixture | 38 source-level RAISE EXCEPTION assertions; NOT EXECUTED |
| Identity concurrency runbook | Four scenarios (accept/rebind both orders, concurrent provision replay, outbound claim/rebind both orders); NOT EXECUTED |
| SQL lexical delimiter scan | Migration, rollback and smoke fixture all balanced |
| Sandbox checksum / apply / smoke / rollback references | All include Migration 004 and the final checksum |

The 38 fixture assertion strings are **not 38 passing tests**. They are source-level assertions that still require PostgreSQL execution.

## Lock protocol reviewed

- Ingress and identity operations share a participant advisory lock keyed by business_id + channel + channel_account_id + platform_user_id, seed 41.
- Ingress then takes its delivery-idempotency advisory lock and follows account → conversation → identity → new inbound insert row-lock order.
- Identity operators take participant lock, then operation-idempotency lock, then relevant conversation rows → inbound rows → identity FOR UPDATE → matching outbox rows.
- claim_outbound_intent takes identity FOR SHARE before changing the outbox row. If the claim wins, operator review sees attempting and blocks. If revoke/rebind wins, it cancels pending and the later claim cannot pass verification for the superseded identity.
- create_outbound_intent follows conversation/result/batch → identity FOR SHARE → outbox insertion. The stale-attempt sweep and receipt recorder lock outbox rows but do not then request identity locks, so they do not introduce the reverse identity/outbox edge.

## Outbound state contract

| Outbox status | Revoke/rebind behavior |
|---|---|
| pending | Lock and atomically change to cancelled; return count as cancelled_outbound_intents and include in operation audit result |
| attempting | Return pending_work; do not cancel because provider call may already have been sent |
| unknown | Return pending_work; reconcile provider result before identity change |
| accepted, rejected, cancelled | Terminal for sending; do not block identity lifecycle |

The helper includes active frozen batch ranges even after inbound rows become completed. It also fails closed if an active-batch pointer has no matching batch row while that conversation contains this identity.

## Rollback and grants

- Migration 002 already grants USAGE on crm_runtime to crm_runtime; Migration 003 already grants it to crm_migrator. Migration 004's repeated schema grant is therefore idempotent with respect to the prior state.
- Migration 002 had already revoked direct table privileges in crm_identity from PUBLIC and crm_runtime; Migration 003 adds no direct identity-table grant to crm_migrator. Migration 004 closes direct table privileges for all three roles.
- New operator/list functions are dropped by rollback. The restored inbound function is byte-identical to the baseline. No new schema privilege from Migration 004 needs a rollback revoke.
- Rollback now has a pre-DDL guard: it refuses to proceed if identity_operations contains any audit rows or if mappings remain revoked/superseded. Archive the audit ledger and reconcile those lifecycle rows before any rollback; the old status constraint cannot represent them.

## Explicit remaining gates

1. PostgreSQL 17.11 parser/apply/smoke/concurrency/rollback rehearsal on the **separate disposable sandbox** has not run. The production crm_state database/volume is not a target.
2. The owner has not yet confirmed the actual intended Bale bot/account binding through a read-only provider check or supplied a redacted genuine update payload. No tenant/customer mapping may be inferred from a bare chat/user ID.
3. Retention durations, legal-hold behavior, and policy for disposing/rejecting unresolved identity-review messages require owner approval. Migration 004 intentionally does not invent retention durations or a discard/skip policy.
4. The existing sandbox run scripts are source-reviewed but not executed in the user's Windows/Docker environment.
5. No n8n workflow, credential, Sheets/Qdrant content, live webhook, provider send/receive, or main bale_crm 2 workflow was changed. Main remains inactive/unpublished.

## Next bounded step

After the owner confirms a genuine provider account identity and authorizes the disposable sandbox rehearsal, run the four migrations plus rollback-only fixtures and the documented two-session concurrency runbook. Record actual PostgreSQL output and only then update registered acceptance statuses. Until that point, Migration 004 remains a reviewed draft, not an applied or accepted runtime change.


## Final index/smoke correction — 2026-11-10

A post-review comparison found that Migration 001 already creates the canonical partial unique index for one current verified mapping. Migration 004 initially attempted to add a second index with the same key/predicate. That redundant index and its rollback drop were removed. Migration 004 now adds only the new one-open-candidate partial unique index; its preflight blocks with an explicit error if existing data contains multiple open candidates for the same scoped participant.

The smoke fixture was then extended to test this new open-candidate index directly: after provisioning one unverified candidate, a second direct row insert for the same participant must raise `unique_violation`. This brings the fixture to 38 source-level assertions. The existing direct second-verified-mapping rejection remains and is enforced by Migration 001's index.

Final Migration 004 normalized SHA-256: `db7d87d53c93724dc2314b9c6bb29c8d45ef9d7af5ff4236ebb43573c5be37d7`. All four migration checksums were recomputed over UTF-8 source and matched; rollback still restores the baseline Migration 002 inbound acceptance function byte-for-byte. PostgreSQL execution remains NOT RUN.


## Rollback safety addendum — 2026-11-10

The rollback file now checks `identity_operations` row count and revoked/superseded identity count immediately after starting its transaction. Either non-zero count raises an exception before any function/table/index/column drop. The sandbox smoke fixtures run in rollback-only transactions, so the guard sees zero synthetic operation rows when the migration rollback is rehearsed. This guard changes no Migration 004 checksum.


## PowerShell/Compose runtime-invocation correction — 2026-11-10

The Compose file originally used a required `${POSTGRES_PASSWORD:?...}` interpolation. That made every later `docker compose exec`/`down` command require the startup secret again, even though the credential had intentionally not been persisted between PowerShell sessions. It is now `${POSTGRES_PASSWORD:-}`; `Start-Phase1Sandbox.ps1` explicitly rejects a missing/empty SecureString before `up`, and the password is still provided only for first container creation. Apply/Smoke/Rollback/Stop can now invoke Compose from later sessions without storing the password. This is a source correction only; Docker Compose behavior has not been executed in the owner's Windows environment.

The query helper now normalizes native `psql` output line endings to LF before comparing the multi-row migration ledger, preventing Windows CRLF output from mismatching the LF expected string.


## Concurrency-vs-rollback boundary — 2026-11-10

The identity concurrency runbook intentionally commits audit operations and closed identity states. Migration 004 rollback correctly refuses to erase those rows. The disposable rehearsal is therefore split: (1) a fresh sandbox applies 001–004, runs only rollback-only smoke fixtures, then verifies SQL rollback 004→001; (2) a second fresh tmpfs sandbox reapplies migrations, reruns smoke prerequisites, executes the two-session concurrency runbooks, and is disposed by removing its tmpfs container. Do not manually delete audit rows or treat container disposal as SQL rollback.


## Executable outbound concurrency fixture — 2026-11-10

Scenario D in the identity concurrency runbook now includes a complete D0 setup for two fresh participants. It provisions/verifies both mappings through the operator API, accepts one inbound per participant through `accept_inbound_message`, creates synthetic processing batches and Guard-approved responses, and calls the existing `create_outbound_intent` API to create both pending intents. It then finalizes the synthetic batches and clears conversation leases before testing claim-vs-rebind both ways. The exact preflight and post-race read-only join verifies batch, response, inbound, identity and outbox states. This runbook remains NOT EXECUTED.

The sandbox README and runbook now split validation into two fresh tmpfs clusters: a clean apply + rollback-only smoke + verified SQL rollback run, followed by a separate apply/smoke/concurrency run. The second cluster is disposed by tmpfs container removal because successful concurrency tests intentionally commit audit rows and revoked/superseded identities that Migration 004 rollback must not erase.

## PostgreSQL 17 CI workflow checkpoint — 2026-11-10

Added `.github/workflows/phase1-postgres-validation.yml` at commit `4a1ddf112bfc9e9c3744ea1505773f82718395c7`. The job creates an ephemeral PostgreSQL 17.11 service, validates all four normalized UTF-8 migration checksums, applies 001–004, runs 002/003/004 rollback-only smoke fixtures, and rolls back 004→001 before asserting all Phase 1 schemas are absent. Relevant push/PR paths and manual `workflow_dispatch` are enabled. CI run `42832849433` on commit `ff4347a1196e782da8b0e2588e2b7d6702c05dc9` has now completed successfully. All four checksums matched; migrations 001–004 applied; smoke 002/003/004 completed; reverse rollback 004→001 completed; final schemas-absent assertion passed. The detailed execution record is `PHASE1_POSTGRES_17_CI_VALIDATION_2026-11-10.md`. Concurrency runbooks and local Windows script validation remain open.


## Migration 003 provider ordering concurrency CI — 2026-11-10

Run 18 `42846452845`, commit `a4419922c13b4619574f8e6df1835cebcc5b4d1e`, job `129935093746` completed successfully on PostgreSQL 17.11. The concurrency job executed Migration 004 A/B/C/D1/D2 and then the separate Migration 003 harness. Migration 003 scenarios A–E all passed: concurrent duplicate Update ID, single-winner worker claim, changed-payload conflict and stale lease fencing, audited same-batch reclaim with a higher generation, and account-wide numeric order across two chats. The detailed run record is `PHASE1_PROVIDER_ORDERING_CONCURRENCY_CI_VALIDATION_2026-11-10.md`.

## Windows PowerShell preflight CI — 2026-11-10

Run 19 `42853261202`, commit `b4e171adb7f5f47349987e5a7aeddf0051c6e155`, completed with all three jobs successful. The `windows-powershell-preflight` job parsed all seven sandbox PowerShell files under Windows PowerShell 5.1 and executed `Verify-Phase1MigrationFiles.ps1` under both Windows PowerShell 5.1 and PowerShell 7; all four normalized UTF-8 migration checksums matched. Detailed record: `PHASE1_WINDOWS_POWERSHELL_PREFLIGHT_CI_VALIDATION_2026-11-10.md`.

This does not execute Docker Compose or the SQL operator scripts on the owner's Windows host. Local Docker Start/Apply/Smoke/Rollback/Stop remains unverified; actual Bale ingress/account mapping and retention policy also remain open.


## Aggregate CI confirmation — 2026-11-10

The current Migration 004 source, rollback and 38-assertion smoke fixture were revalidated at the exact source revision used by GitHub Actions run [42887460253](https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/actions/runs/42887460253), commit `f60ccc7a629f22cc22d89e2649dd6503ee19b073`. All three jobs passed: PostgreSQL 17.11 apply/smoke/rollback; two-session M004 A/B/C/D1/D2 and M003 A–E; Windows PowerShell 5.1 parse and 5.1/7 checksum. The migration, rollback and smoke file at the run SHA are byte-identical to the current default-branch files. Owner-local Docker remains NOT RUN.

## Non-current identity side-effect guard — 2026-11-10

Revoke/rebind now re-read and lock the target identity after the pending-work helper has completed its conversation → inbound → identity → outbox lock sequence, and confirm status remains `verified` before cancelling any pending outbox intent. A stale/revoked/rejected/superseded identity therefore returns `not_currently_verified` without changing outbox state. The migration checksum has been updated accordingly.
