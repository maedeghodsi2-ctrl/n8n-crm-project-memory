# N8N Zero-Downtime Dual-Environment Requirement — 2026-11-13

## Owner's explicit requirement
The owner requires two parallel environments with synchronization and a fallback/alternate route, with no interruption whatsoever to the currently running agent or production n8n. The current host has limited CPU/RAM capacity. Treat this as a hard architecture constraint, not a preference.

## Immediate safety boundary
- Do not stop, restart, recreate, upgrade, reconfigure, or edit the live n8n_core container/Compose while the other agent is working.
- Do not change the live SQLite volume, its encryption key, production webhooks, active triggers, existing workflow execution paths, CRM data, or Qdrant.
- Do not import into or cut over production from the current staging test.
- Previous 2026-11-11 cold-backup script did stop/restart n8n briefly. It printed n8n running afterward; do not claim the other agent was unaffected. No further stop is authorized.
- Existing n8n entity export and cold-volume backup are dated 2026-11-11, local-only and sensitive. They are recovery snapshots, not continuous synchronization.

## Current migration/staging facts
- Live n8n: image/version 2.45.7, container n8n_core, SQLite at /home/node/.n8n/database.sqlite, persistent volume automation_project_n8n_storage.
- Existing Postgres container crm-postgres has database crm_state; leave it untouched.
- Staging database n8n_migration_test and login role n8n_runtime were created on 2026-11-11. Role is NO-SUPERUSER, NOCREATEDB, NOCREATEROLE.
- Staging import attempts failed before DB initialization with password authentication failure. The cause in the latest PowerShell script was incorrect prefix slicing: it used Substring(21) although N8N_POSTGRES_PASSWORD= must be stripped using $prefix.Length. No successful entity import has been evidenced. Before any retry, perform a read-only inventory of every non-system schema/table/migration row in the staging DB; do not drop/truncate/recreate anything.
- Last successful staging read showed no tables/relations, but that was before the failed auth import.
- Entity ZIP SHA256: 80CA4CA529387B65E9FCC6F160E70E08B5E1E08AA88752FF06F89F4F29441CD3; local path D:\automation_project\backups\n8n_entities_20261111_090223\entities.zip.
- Cold volume archive local path D:\automation_project\backups\n8n_cold_20261111_091744\n8n_storage.tar.gz; SHA256 4BF9D37AAB137225F61E433588BA4103AC0737D331EEE4DCCDEBB738C61BE07B. This cold backup was created after stopping n8n briefly. It is not restore-tested.
- Live workflow bale_crm 2 was last read on 2026-11-13 as 79 nodes, inactive/unpublished, triggerCount 0, version 29891f5a-6702-43e5-a485-e6567da7a465.

## Architecture distinction / research findings
- A SQLite-to-PostgreSQL export/import is a migration snapshot, not continuous bidirectional replication.
- n8n Queue Mode is a single logical deployment: one Main receives triggers/webhooks; Workers consume execution IDs from Redis and read/write the shared PostgreSQL database. n8n says distributed Queue Mode over SQLite is not supported. All workers/main must share the encryption key and same version. Queue Mode does not itself make two independent SQLite/Postgres databases synchronized.
- n8n Multi-main high availability exists in Queue Mode and is Enterprise-only. Multiple Main processes share PostgreSQL and Redis with leader election; this is not the same as cloning SQLite and keeping it synchronized with a separate PostgreSQL instance.
- Do not run two independent production copies with the same active schedules/webhooks against divergent databases: duplicate triggers, duplicate sends, divergent execution state, and split-brain are possible.
- A second environment can be kept as isolated standby/test, but config sync and application-state sync must be distinguished. The app-level customer/event state should have one explicit source of truth, shared or replicated deliberately, with durable inbox/outbox and idempotency before automatic failover.
- A single host cannot provide machine-level HA: if the PC, storage, power, or network fails, both local copies fail. With limited local resources, a second full stack on the same PC is not recommended as a resilience solution.
- Absolute zero risk/zero interruption cannot be promised. The hard requirement can be met for the current agent by leaving production entirely untouched while designing and testing the second environment externally; any actual failover mechanism must be rehearsed.

## Next decision gate
Before any more migration, DB import, Redis, Worker, Compose, or workflow changes, produce an explicit dual-environment design with: (1) current production A uninterrupted and authoritative until cutover is deliberately approved; (2) secondary B isolated from production triggers/webhooks while being built; (3) defined one-way config synchronization and app-state replication (customer state, message ledger, idempotency, outbox), with a single authoritative writer/fencing rule; (4) failover detection and ingress routing, including replay/deduplication guarantees; (5) hardware placement decision (separate host/VPS recommended for real host-failure protection) and resource budget; (6) rollback plan with no live stop during rehearsal.
Do not assume active-active n8n main is available without confirming the user's n8n edition/license. Prefer one low-load standby over a second full active stack on the constrained local PC.

Status: architecture decision pending. Production changes authorized: none.