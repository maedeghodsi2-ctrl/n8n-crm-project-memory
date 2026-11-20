## Latest Package B Config Engine CI — 2026-11-20

PR #6 merged: `b3f09a09f09388f178a3188ce7a59f9afb3a7c54`. GitHub Actions run [44734364718](https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/actions/runs/44734364718) passed all three jobs.

- The PostgreSQL 17.11 sandbox explicitly applies the nine-migration chain 001–008 (including 004a), runs all rollback-only smoke fixtures including the 21-class Retention matrix and Config lifecycle/evidence/pinning tests, rolls back 008→001, and verifies clean Phase 1 schemas.
- The concurrency job runs the existing identity/ingress/outbox, provider ordering and M005 lifecycle suites, plus the two-session Config draft idempotency and activation CAS harness.
- Windows PowerShell 5.1 syntax/checksum and PowerShell 7 checksum checks pass.
- The physical Package B migration named `006_phase1_business_config_revision_engine` is distinct from the deferred polling-safe-ack M006 design.
- This is GitHub-hosted ephemeral PostgreSQL evidence only. No local Docker rehearsal or live `crm_state` application is claimed.

## Latest M005 redaction-matrix CI — 2026-11-20

PR #5 merged: `e69d0241a16c5939222c4a75aea0688239163da9`. GitHub Actions run [44721655340](https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/actions/runs/44721655340), run #61, PASS across all 3 jobs. The rollback-only matrix executes all 17 active Business retention classes plus Platform governance (18 total), checks redaction/preserved metadata and verifies unresolved/unknown records—including a review-required provider receipt—remain unexpired and unredacted. PostgreSQL 17.11 apply/rollback/clean schema, concurrency suites, and Windows PowerShell 5.1/7 checks all PASS.

Current normalized M005 SHA-256: `606720a46107644d3cb83bed92d8848993452e0a7ecc6c3e826b6b6ccf1e6d0a`. PR #5 also synchronized this checksum in the migration ledger and PowerShell allowlist after the current M005 `[redacted]` response marker refinement. The original PR #4 report retains the checksum valid for that historical revision. Full report: `PHASE1_M005_RETENTION_REDACTION_CLASS_MATRIX_CI_REPORT_2026-11-20_FA.md`.

M005 has not been applied to live `crm_state`. This is GitHub-hosted ephemeral CI only; local Docker rehearsal was not run because Remote Desktop Commander was disconnected. No live CRM, n8n, Sheet, Qdrant, provider, credential, production grant or deployment changes occurred.

---

## Earlier M005 lifecycle/retention CI — 2026-11-20

PR #4 merged the initial `005_phase1_retention_policy_and_purge.sql` revision (`75498c72afb4bda3a59facb434166cb5289c21fa`). At that revision, normalized migration SHA-256 was `7df523759b6e0efdb647543c44a828faba74b6958d80452f94f189f5f87f4fd2`. Run `44718103678` / #51 passed the initial PostgreSQL 17.11, concurrency and Windows checks. This is the historical PR #4 validation record; current checksum and all-class coverage are recorded above.

---

## Latest 004a conformance CI — 2026-11-20

PR #3 (`677ed63ac0e89babf4f403db2a6923a092f92142`) extended `004a_business_registry_smoke.sql` with exact TEXT/case/numeric-lookalike/whitespace/duplicate assertions. GitHub Actions run `44708193528` completed SUCCESS: PostgreSQL 17 sandbox apply/smoke/reverse rollback/cleanup, two-session identity+ingress+outbox and provider update ordering concurrency, and Windows PowerShell 5.1/PowerShell 7 preflight all passed. See `PHASE1_004A_BUSINESS_REGISTRY_POSTGRESQL_CI_VALIDATION_REPORT_2026-11-20_FA.md`.

This is GitHub-hosted ephemeral CI; it does not replace the owner's local PowerShell/Docker sandbox rehearsal and does not touch live `crm_state`.

---
# Disposable PostgreSQL 17.11 validation sandbox

## V1 Package A addendum — migration 004a

The current explicit V1 rehearsal sequence is **001 → 002 → 003 → 004 → 004a_business_registry → 005_phase1_retention_policy_and_purge → 006_phase1_business_config_revision_engine → 007_phase1_business_config_guarded_evidence_and_pinning → 008_phase1_config_evidence_reverification**. The additive migration creates an empty canonical Business Registry, enforces new/updated tenant rows with NOT VALID foreign keys, adds exact identity-operation scope integrity, and blocks channel enablement unless Business_Status is ACTIVE. Its rollback refuses to remove any registered Business_ID.

The PowerShell scripts and GitHub Actions matrix include 004a and the later 005–008 migrations in the explicit nine-migration chain. 004a has been validated by PR #3 and run 44708193528; M005–M008 have separate synthetic PostgreSQL 17.11 acceptance recorded above. No live database or real Business_ID import is part of this step.


This package prepares a separate PostgreSQL cluster for Phase 1 migration rehearsal. It does not connect to, mount, or reuse the existing `crm_state` database, the main `crm-postgres` service, or the n8n Docker network.

## Isolation controls

- Pinned image: `postgres:17.11`, the current PostgreSQL 17 minor release as of 2026-11-09. See the [official PostgreSQL 17 release notes](https://www.postgresql.org/docs/17/release.html).
- Unique Compose project: `phase1-pg17-sandbox`.
- Separate database name: `phase1_sandbox`.
- Host port: `127.0.0.1:55432` only.
- Database data directory: container-local tmpfs; no named or bind-mounted database volume.
- Compose creates a separate network. The existing CRM database is not a service in this project.
- Only the required `database/migrations` and `database/tests` folders are bind-mounted read-only inside `/workspace`; the rest of the repository is not exposed to the database container.
- The postgres password is entered only when the disposable container is first created; it is not stored in this repository or an `.env` file. Compose uses an empty interpolation fallback for later `exec`/`down` commands, so separate Apply/Smoke/Rollback PowerShell sessions do not need the password again. Only the Start script passes a non-empty value to `docker compose up`, and it rejects an empty password.
- Bootstrap roles are NOLOGIN and exist only inside this temporary PostgreSQL cluster.

The database is disposable. Removing the container removes the tmpfs data. Do not put real customer data or provider secrets in this sandbox.

## PowerShell sequence

Run these commands from a local clone of this repository. The file-only verification step checks the normalized SHA-256 of all nine exact migration files and does not require Docker:

```powershell
.\database\sandbox\Verify-Phase1MigrationFiles.ps1
.\database\sandbox\Start-Phase1Sandbox.ps1
.\database\sandbox\Apply-Phase1Migrations.ps1
.\database\sandbox\Run-Phase1SmokeTests.ps1
```

The apply and rollback scripts require exact typed confirmations. Before applying, the script checks all nine GitHub-frozen migration checksums, and after applying or before smoke/rollback it compares the database migration ledger against the approved checksums. Current apply order is 001 → 002 → 003 → 004 → 004a_business_registry → 005_phase1_retention_policy_and_purge → 006_phase1_business_config_revision_engine → 007_phase1_business_config_guarded_evidence_and_pinning → 008_phase1_config_evidence_reverification. The identity lifecycle fixture runs after migrations 001–004. Smoke tests run with `psql -v ON_ERROR_STOP=1` and the fixtures roll back their synthetic data.

Then run the bounded two-session rehearsals in the disposable database: [provider update ordering](../tests/003_phase1_provider_update_ordering_concurrency_runbook.md), [identity/ingress/outbox ordering](../tests/004_phase1_identity_lifecycle_concurrency_runbook.md), and [M005 registration/lifecycle CAS](../tests/005_phase1_retention_lifecycle_concurrency_runbook.md). The latter covers accept-vs-rebind, concurrent provision idempotency, and outbox claim-vs-rebind. The Package B Config idempotency/activation CAS harness is run by GitHub Actions in the ephemeral PostgreSQL 17.11 concurrency job.

## Two separate disposable runs are required

**Run 1 — prove migration apply and SQL rollback on a clean synthetic database:**

```powershell
.\database\sandbox\Verify-Phase1MigrationFiles.ps1
.\database\sandbox\Start-Phase1Sandbox.ps1
.\database\sandbox\Apply-Phase1Migrations.ps1
.\database\sandbox\Run-Phase1SmokeTests.ps1
.\database\sandbox\Rollback-Phase1.ps1
.\database\sandbox\Stop-Phase1Sandbox.ps1
```

The 002/003/004 smoke fixtures wrap their synthetic DML in transactions and roll it back. Therefore the Migration 004 rollback guard should see an empty identity audit table and no revoked/superseded mappings, allowing the complete 004→001 SQL rollback to be verified.

**Run 2 — prove the two-session concurrency behavior:**

Start a fresh tmpfs cluster and repeat file verification, Start, Apply and rollback-only Smoke. Then run the [provider update ordering](../tests/003_phase1_provider_update_ordering_concurrency_runbook.md) and [identity/ingress/outbox ordering](../tests/004_phase1_identity_lifecycle_concurrency_runbook.md) runbooks in two terminals.

Those concurrency scenarios intentionally commit synthetic audit events and revoked/superseded identity history. Do **not** delete audit rows or bypass Migration 004's rollback guard just to make SQL rollback pass. At the end, use only:

```powershell
.\database\sandbox\Stop-Phase1Sandbox.ps1
```

Removing the second container destroys its tmpfs data. Record that SQL rollback was verified in Run 1; Run 2 was disposed by container removal and did not run SQL rollback. This distinction is deliberate and must be preserved in the rehearsal record.

## Safety boundary

These scripts are not executed by authoring them. Running them is a local owner action. They never point to `crm_state`; do not edit the project name, database name, image, port or mounts to target another database. The real `bale_crm 2` workflow remains inactive/unpublished and is not changed by this package.

## Automated PostgreSQL 17 validation

The workflow `.github/workflows/phase1-postgres-validation.yml` provisions two isolated GitHub-hosted PostgreSQL 17.11 services and a Windows preflight job. Latest full-chain result: run `44718103678` / #51, SUCCESS. The sandbox job verified normalized UTF-8 checksums, applied 001–005, ran rollback-only smoke fixtures 002/003/004/004a/005, rolled back 005→001, and confirmed clean schemas. The concurrency job applied the same chain and passed identity/ingress/outbox, provider update ordering, and M005 registration/lifecycle CAS two-session scripts. The Windows job parsed sandbox PowerShell scripts with Windows PowerShell 5.1 and verified migration checksums with PowerShell 5.1 and PowerShell 7.

The test services use synthetic data and are disposed after each run. They are not local owner-host Docker rehearsals and do not access `crm_state`. Detailed M005 evidence: `PHASE1_M005_RETENTION_LIFECYCLE_POSTGRESQL_CI_VALIDATION_REPORT_2026-11-20_FA.md`.

## Windows PowerShell preflight (source and checksum only)

The workflow now has a `windows-powershell-preflight` job on `windows-latest`. It parses every sandbox `.ps1` file using the Windows PowerShell 5.1 parser, then executes the file-only migration checksum verifier in Windows PowerShell 5.1 and PowerShell 7. This does **not** start Docker or validate the local Docker daemon, ports, tmpfs or `docker compose exec` behavior on the owner's machine. Await the current run result before recording this preflight as PASS.


## Windows PowerShell preflight result

The Windows job added to the workflow passed in run `42853261202` (commit `b4e171adb7f5f47349987e5a7aeddf0051c6e155`). Windows PowerShell 5.1 parsed all seven sandbox scripts, and `Verify-Phase1MigrationFiles.ps1` passed in both Windows PowerShell 5.1 and PowerShell 7. Detailed record: `PHASE1_WINDOWS_POWERSHELL_PREFLIGHT_CI_VALIDATION_2026-11-10.md`.

This is not a local Docker rehearsal. The `windows-powershell-preflight` job does not start a PostgreSQL container, test Docker Desktop/Compose, call `docker compose exec`, or run the SQL scripts from PowerShell. The owner-local Verify → Start → Apply → Smoke → Rollback → Stop sequence remains open.

## Current Bale CRM2 integration gate

A separate read-only audit of `bale_crm 2` found that its webhook uses `onReceived` (acknowledges before downstream durable acceptance), the workflow has no PostgreSQL/database nodes, its adapter hard-codes `channel_account_id=bale-primary` and Business_ID `A001`, and its direct Bale sender stores the bot token in the HTTP URL. The exact token is intentionally not copied. The workflow remains inactive/unpublished; do not activate it. The token must be rotated and replaced with a managed secret mechanism before release. The ingress/outbound integration must use the validated PostgreSQL inbox/provider journal/outbox APIs before any Sheets/LLM work or direct send. Details: `PHASE1_BALE_CRM2_INGRESS_READONLY_AUDIT_2026-11-10.md`.
