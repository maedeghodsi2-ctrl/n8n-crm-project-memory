# N8N 2.x BINARY DATA MODE CORRECTION — 2026-11-11

Corrected from current official n8n 2.x documentation/source: with `N8N_DEFAULT_BINARY_DATA_MODE` unset, n8n 2.x uses `filesystem` in regular mode; Queue Mode defaults to `database`. Queue Mode does not support filesystem binary mode. The current n8n 2.45.7 installation is regular mode, so its unset binary mode should be treated as filesystem, not the pre-2.0 in-memory default. Target Queue Mode should set `N8N_DEFAULT_BINARY_DATA_MODE=database` explicitly on Main and Workers. Review the default 512 MiB per-binary DB limit against actual image/file workloads; can be configured up to 1024 MiB. No binary mode was changed.

# N8N ENTITY EXPORT — OWNER-RUN RESULT — 2026-11-11

The owner successfully ran n8n 2.45.7 `export:entities` with execution-history data tables enabled. CLI reported **195 tables processed and 10,528 entities exported**, including 36 user Data Tables / 797 Data Table rows, 260 workflows, 41 credentials, 1,368 executions and 1,368 execution_data records, plus history/dependency/settings/system tables. The CLI printed a warning that this feature is under development, then reported task completed successfully.
- Docker copy completed successfully: **405 MB copied**, host folder reports **385.99 MB**.
- Local path: `D:\automation_project\backups\n8n_entities_20261111_090223` (contains `entities.zip`).
- The export and copy were run while n8n was up. The ZIP has **not yet been independently tested** and the backup is **not a substitute for a consistent cold copy of the whole `automation_project_n8n_storage` volume**.
- Export contains sensitive encrypted credentials and account/API material. It remains local; do not upload to GitHub/chat or share it. Its bytes/content/hash are not stored in this repository.
- No database import, Compose edit, Docker service restart, Redis deployment, worker, n8n DB migration, workflow, Qdrant, or CRM mutation occurred.

Next: verify `entities.zip` can be read and record its SHA-256; then make a consistent cold copy of the entire `/home/node/.n8n` mounted volume by briefly stopping only n8n, copying from the stopped container, and always starting n8n again in a finally block. Back up the redacted Compose source and private local `.env` alongside it. Only after that independent rollback point exists should we validate target Postgres and prepare the SQLite→Postgres import rehearsal. Never modify `crm_state`.


