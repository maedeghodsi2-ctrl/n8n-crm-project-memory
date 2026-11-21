# N8N Dual Runtime Tracks — Owner Decision
Date: 2026-11-21
Status: ACTIVE ARCHITECTURE DECISION

## Owner decision
The project currently runs **two parallel n8n tracks**. This is not an instruction to migrate the live/operational n8n instance to PostgreSQL. The currently used version must remain available and must not be disrupted.

## Track A — Operational instance (preserve)
- Container: `n8n_core`
- Host port: `5678`
- Persistence: SQLite at `/home/node/.n8n/database.sqlite`
- Docker volume: `automation_project_n8n_storage`
- Observed SQLite file size: 426,930,176 bytes (inspection timestamp 2026-11-21).
- This is the currently used instance. Keep it running and preserve its current DB, workflows, credentials, encryption configuration, volume and routing.
- Do not switch its DB_TYPE, point it at PostgreSQL, import or restore another database into it, replace its volume, or perform a cutover.

## Track B — Parallel PostgreSQL stage
- n8n container: `n8n_pg_stage`
- Host port: `5679` (bound to loopback as observed: `127.0.0.1:5679`)
- n8n DB configuration: `DB_TYPE=postgresdb`, host `crm-postgres`, port `5432`, database `n8n_migration_test`, role `n8n_runtime`.
- Separate n8n volume: `n8n_pg_stage_storage`.
- PostgreSQL container: `crm-postgres`, PostgreSQL 17.11, health=healthy, restart policy `unless-stopped`.
- PostgreSQL data volume: `automation_project_crm_postgres_data`.
- Stage is the parallel development/test path. Validate and evolve it independently. It is not a replacement for Track A.

## PostgreSQL CRM state database
- Database `crm_state` is separate from the Stage n8n internal database `n8n_migration_test`.
- `crm_state` uses PostgreSQL 17.11; the local `crm_app` login was verified to have SUPERUSER privileges.
- A temporary-table SQL read/write smoke test succeeded and was rolled back. No persistent row or schema change was made by that test.
- Do not expose database credentials or publish PostgreSQL port 5432 publicly. Host/container access should remain through authorized local/Docker/Remote Desktop Commander paths unless an owner explicitly approves a different access model.

## Safety invariants
1. No migration/cutover from Track A to Track B is currently planned or authorized.
2. Do not stop, recreate, reconfigure, repoint, overwrite, or change volumes for `n8n_core`.
3. Do not import/restore `n8n_migration_test` into the live instance or vice versa.
4. All PostgreSQL/n8n-stage experiments remain on Track B and its own storage.
5. Keep credentials and workflow state isolated by track; verify target host, port, container, and database before every write operation.
6. Preserve the live workflow's availability. A stage failure must not affect Track A.
7. Any future migration would be a separate owner decision with backup/restore proof and a planned rollback; it is not part of current work.

## Current host checks — 2026-11-21
- `n8n_core`, `n8n_pg_stage`, `crm-postgres`, and `qdrant` were observed running.
- `crm-postgres` reported healthy; PostgreSQL accepted connections on 5432.
- `n8n_core` reached SQLite, confirmed by its mounted `.n8n/database.sqlite` file.
- `n8n_pg_stage` TCP reachability to `crm-postgres:5432` was verified.
- Docker Desktop `AutoStart=true`; Windows Startup entry for Docker Desktop exists.
- No migration, cutover, container restart, workflow activation, persistent DDL/DML, or change to either n8n track was performed during these checks.
