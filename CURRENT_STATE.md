# N8N COLD BACKUP — OWNER-RUN RESULT + POST-BACKUP LIVE READ-BACK — 2026-11-11

Owner ran the cold backup script. Terminal output was visually interleaved/mangled, but the decisive results were present:
- Entity archive SHA-256: `80CA4CA529387B65E9FCC6F160E70E08B5E1E08AA88752FF06F89F4F29441CD3`; Windows `tar -tf` listed 75 entries.
- Cold persistent-volume archive: `D:\automation_project\backups\n8n_cold_20261111_091744\n8n_storage.tar.gz`; `tar -tzf` listed 207 entries; size 82.62 MB; SHA-256 `4BF9D37AAB137225F61E433588BA4103AC0737D331EEE4DCCDEBB738C61BE07B`.
- Local backup folder: `D:\automation_project\backups\n8n_cold_20261111_091744`; it also contains copied `docker-compose.yml` and private `.env`.
- Script printed `N8N_STATUS=running` and `BACKUP_STATUS=SUCCESS`. Though the terminal rendering interleaved portions of the finally/restart block, PowerShell returned to the prompt. Do not infer script syntax failure from the display alone.
- Post-backup live n8n API read succeeded: `bale_crm 2` ID `5JoiNHqrA5YFLnYS`, current version `29891f5a-6702-43e5-a485-e6567da7a465`, 79 nodes, inactive, activeVersionId null, triggerCount 0. No workflow change occurred.

The export archive and cold volume backup have not been independently restore-tested. They are now two independent local recovery artifacts but are not yet a fully proven restore. No n8n DB migration, PostgreSQL DB/role creation, Redis deployment, Compose edit, worker deployment, Qdrant/CRM mutation or workflow execution occurred.

Next safe action: run a small read-only local verification of both archives and confirm `database.sqlite` and `config` are present in `n8n_storage.tar.gz`; optionally compare source SQLite DB bytes/size against tar metadata without exposing content. Then prepare, but do not yet apply, a complete migration sequence: maintenance window → consistent final export → create separate n8n PostgreSQL database/least-privilege role → empty target schema → import supported entities → validate workflows/credentials/executions/settings → switch DB and Queue Mode with Redis + same versioned Main/Worker + preserved encryption key → start one worker and test → scale. Preserve old SQLite volume for immediate rollback. Keep `crm_state` entirely untouched.


# N8N 2.x BINARY DATA MODE CORRECTION — 2026-11-11

Corrected against official current n8n binary-data docs: unset `N8N_DEFAULT_BINARY_DATA_MODE` means `default`, and `default` stores binary data in memory. `N8N_AVAILABLE_BINARY_DATA_MODES=filesystem` is the available-mode list, not the selected default. Queue Mode does not support filesystem. For a shared, durable binary path across Main/Workers, test `N8N_DEFAULT_BINARY_DATA_MODE=database`; the documented default per-file limit is 512 MiB (maximum 1024 MiB). The cold archive had no `binaryData/` entries, and the exported `binary_data` table had 0 rows, consistent with no persisted file-based binary store at backup time. The active image-processing `aliagha` workflow still requires a binary-flow test before selecting the mode. No binary mode was changed.

# N8N ENTITY EXPORT — OWNER-RUN RESULT — 2026-11-11

The owner successfully ran n8n 2.45.7 `export:entities` with execution-history data tables enabled. CLI reported **195 tables processed and 10,528 entities exported**, including 36 user Data Tables / 797 Data Table rows, 260 workflows, 41 credentials, 1,368 executions and 1,368 execution_data records, plus history/dependency/settings/system tables. The CLI printed a warning that this feature is under development, then reported task completed successfully.
- Docker copy completed successfully: **405 MB copied**, host folder reports **385.99 MB**.
- Local path: `D:\automation_project\backups\n8n_entities_20261111_090223` (contains `entities.zip`).
- The export and copy were run while n8n was up. The ZIP has **not yet been independently tested** and the backup is **not a substitute for a consistent cold copy of the whole `automation_project_n8n_storage` volume**.
- Export contains sensitive encrypted credentials and account/API material. It remains local; do not upload to GitHub/chat or share it. Its bytes/content/hash are not stored in this repository.
- No database import, Compose edit, Docker service restart, Redis deployment, worker, n8n DB migration, workflow, Qdrant, or CRM mutation occurred.

Next: verify `entities.zip` can be read and record its SHA-256; then make a consistent cold copy of the entire `/home/node/.n8n` mounted volume by briefly stopping only n8n, copying from the stopped container, and always starting n8n again in a finally block. Back up the redacted Compose source and private local `.env` alongside it. Only after that independent rollback point exists should we validate target Postgres and prepare the SQLite→Postgres import rehearsal. Never modify `crm_state`.


