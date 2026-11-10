# Disposable PostgreSQL 17.11 validation sandbox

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

Run these commands from a local clone of this repository. The file-only verification step checks the normalized SHA-256 of all four exact migration files and does not require Docker:

```powershell
.\database\sandbox\Verify-Phase1MigrationFiles.ps1
.\database\sandbox\Start-Phase1Sandbox.ps1
.\database\sandbox\Apply-Phase1Migrations.ps1
.\database\sandbox\Run-Phase1SmokeTests.ps1
```

The apply and rollback scripts require exact typed confirmations. Before applying, the script checks all four GitHub-frozen migration checksums, and after applying or before smoke/rollback it compares the database migration ledger against the approved checksums. Apply order is 001 → 002 → 003 → 004. The identity lifecycle fixture runs after migrations 001–004. Smoke tests run with `psql -v ON_ERROR_STOP=1` and the fixtures roll back their synthetic data.

Then run both bounded two-session rehearsals in the disposable database: [provider update ordering](../tests/003_phase1_provider_update_ordering_concurrency_runbook.md) and [identity/ingress/outbox ordering](../tests/004_phase1_identity_lifecycle_concurrency_runbook.md). The latter covers accept-vs-rebind, concurrent provision idempotency, and outbox claim-vs-rebind; neither runbook is executed by the scripts above.

After recording the test output, roll back in reverse order:

```powershell
.\database\sandbox\Rollback-Phase1.ps1
.\database\sandbox\Stop-Phase1Sandbox.ps1
```

The first script unwinds only the Phase 1 migrations in reverse order and verifies the schemas are gone. Migration 004's rollback separately refuses to discard identity audit history or revoked/superseded mappings; if that guard fires, preserve/archive the audit data and inspect the synthetic state instead of bypassing it. The second removes the disposable container and its tmpfs data. If you skip the SQL rollback, stopping the container still destroys the entire temporary cluster, but the rehearsal record should say rollback was not verified.

## Safety boundary

These scripts are not executed by authoring them. Running them is a local owner action. They never point to `crm_state`; do not edit the project name, database name, image, port or mounts to target another database. The real `bale_crm 2` workflow remains inactive/unpublished and is not changed by this package.
