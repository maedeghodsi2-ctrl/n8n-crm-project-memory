# Phase 1 PostgreSQL — fourth-pass input hardening and sandbox readiness

Date: 2026-11-09  
Status: **Architecture, SQL and rehearsal package prepared. No PostgreSQL runtime execution has occurred.**

## Scope

This pass continued after the provider-ordering migration's third static review. It checked nullable function inputs across migrations 001–003, hardened provider API validation, extended the rollback-only smoke fixture, and prepared an isolated local PostgreSQL 17.11 rehearsal package. All changes are confined to the canonical GitHub repository.

No container was started; no SQL was parsed by PostgreSQL, applied, invoked or rolled back. No database, role, row, n8n node, credential, webhook, Google Sheet, Qdrant record or real message was changed. The existing `crm_state` database and main workflow are outside this rehearsal.

## New issues found and corrected

SQL uses three-valued logic: a predicate such as `NULL NOT IN (...)` evaluates to NULL, not TRUE. A PL/pgSQL `IF` does not enter its branch when the condition is NULL. The earlier provider API validation therefore needed explicit NULL checks before any mutation.

The following are now rejected explicitly with SQLSTATE `22023`:

1. `resolve_provider_update_hold`: NULL `p_action`. Prevents a NULL action from bypassing the allowed-action check and reaching the audited gap-advance branch.
2. `finalize_provider_update`: NULL `p_outcome`. Rejected before the journal's non-null status column can become the late failure point.
3. `claim_provider_update_batch`: NULL `p_lease_seconds`, `p_max_updates`, or `p_gap_wait_seconds`. This also prevents a missing gap timeout from silently bypassing the intended time-based hold.
4. `heartbeat_provider_update_batch`: NULL `p_lease_seconds`. Rejected before any attempt to update lease expiry.

The API signatures and rollback signatures did not change.

## Smoke fixture extensions

The rollback-only provider fixture now asserts all the NULL-input cases above. It checks that rejected calls do not create a batch, advance the cursor, mutate the active lease, or alter a claimed journal row. The test fixture now contains **54 `RAISE EXCEPTION` assertions**. It remains unexecuted; the count is a static source count, not a pass count.

## Current provider ordering migration

- Five provider tables and five matching reverse-dependency drops.
- Nine provider API functions, nine rollback signatures, and nine exact grants (seven runtime, two migrator).
- Nine provider functions use `SECURITY DEFINER` with fixed `search_path = pg_catalog, crm_control, crm_runtime`.
- Current normalized Migration 003 SHA-256 (replace the ledger checksum with 64 zeroes before hashing the full UTF-8 file):

`8ae51fe45c9d9b6dc353888f106cc8e5797567cfd1a573b8576e3afe83095518`

This value is a file-integrity check only. It does not prove parser/runtime behavior.

## Disposable local PostgreSQL package prepared

The sandbox is pinned to PostgreSQL 17.11. The PostgreSQL Global Development Group lists 17.11 as the current PostgreSQL 17 minor release in its versioning/release information as of this review date: https://www.postgresql.org/docs/17/release.html and https://www.postgresql.org/support/versioning/.

Isolation properties authored in `database/sandbox/compose.yaml`:

- Separate Compose project `phase1-pg17-sandbox` and database `phase1_sandbox`.
- Host binding `127.0.0.1:55432` only.
- Container-local tmpfs database directory; no named data volume and no bind-mounted database directory.
- Separate Compose network; no service or network attachment to the existing CRM PostgreSQL container or n8n network.
- Repository source is mounted read-only for psql file execution.
- Startup requests a temporary password through a SecureString prompt; no password or application credential is committed.
- Bootstrap roles `crm_owner`, `crm_migrator`, `crm_runtime` are NOLOGIN and isolated to this temporary cluster.

PowerShell scripts prepared:
- `Start-Phase1Sandbox.ps1`
- `Apply-Phase1Migrations.ps1` — exact confirmation, 001 → 002 → 003.
- `Run-Phase1SmokeTests.ps1` — bounded 002 and 003 smoke invocation with `ON_ERROR_STOP`.
- `Rollback-Phase1.ps1` — exact confirmation, 003 → 002 → 001, then verifies schema removal.
- `Stop-Phase1Sandbox.ps1` — exact confirmation before removing the disposable container/tmpfs.

A bounded two-session concurrency runbook is ready at `database/tests/003_phase1_provider_update_ordering_concurrency_runbook.md`. It covers:
- simultaneous duplicate delivery and `duplicate_noop`;
- competing account-worker claims and `busy`;
- payload conflict fencing and stale-worker rejection;
- audited conflict resolution with same-batch/new-generation reclaim;
- out-of-order updates across two chats and numeric account-level order;
- synthetic cleanup and a finite stop condition.

## Readiness boundary

Design and rehearsal package prepared.

The package is prepared for owner-run local execution. It is **not** execution-validated. The remaining PostgreSQL gate is:

1. Start the disposable sandbox.
2. Apply 001 → 002 → 003.
3. Run the 002 and 003 rollback-only smoke fixtures.
4. Run the bounded two-session concurrency procedure.
5. Roll back 003 → 002 → 001 and verify all three schemas are absent.
6. Remove the sandbox container and its tmpfs.

After that, the separate n8n/provider gate remains: verify Bale bot identity and webhook contract, implement commit-before-ack ingress and ordered worker, then validate HTTP status mapping. No live webhook registration or activation is implied.

`crm_state`, existing Docker PostgreSQL, n8n credentials and workflows remain untouched. `bale_crm 2` remains inactive/unpublished. No acceptance-test ID or status was altered.


## Sandbox safety refinement — 2026-11-09

The sandbox bind mounts were narrowed from the repository root to only `database/migrations`, `database/tests`, and the sandbox init SQL. The startup script now refuses to recreate a stopped-but-existing sandbox container, preventing an accidental tmpfs reset. Rollback now supports partial application: it inspects the migration ledger and applies only the reverse scripts for committed migration rows, then verifies all Phase 1 schemas are gone. The concurrency runbook connects via `docker compose exec` so no Windows psql installation is required. These refinements are source-only and have not been executed.


The local sandbox package now also includes `Verify-Phase1MigrationFiles.ps1`, a no-Docker preflight that verifies the embedded and recomputed normalized SHA-256 values for migrations 001, 002 and 003. The apply script repeats this check before showing its confirmation prompt; smoke and rollback gates compare the installed migration ledger with the same approved checksums. This prevents a stale or locally edited migration file from being applied unnoticed. The checksum algorithm and migration-record regular expression were statically checked against all three current source files; no PowerShell/Docker/PostgreSQL execution occurred here.
