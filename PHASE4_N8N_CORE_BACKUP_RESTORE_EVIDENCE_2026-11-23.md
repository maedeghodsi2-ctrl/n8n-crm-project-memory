# Phase 4 — n8n_core backup and offline restore evidence — 2026-11-23

**Status:** DATA ARCHIVE + OFFLINE FILE RESTORE VERIFIED; CREDENTIAL-DECRYPTION GATE OPEN  
**Classification:** READ-ONLY LIVE CHECK + LOCAL BACKUP WRITE + OFFLINE RESTORE TEST  
**Scope:** operational `n8n_core` only. This is not a CRM Postgres backup, not a migration/cutover, and not a production workflow test.

## 1. Runtime safety and current state

- Desktop Commander host: `DESKTOP-60TP8FF`.
- `n8n_core`: image `docker.n8n.io/n8nio/n8n:2.45.7`, persistent volume `automation_project_n8n_storage`, SQLite at `/home/node/.n8n/database.sqlite`.
- `n8n_pg_stage` remained a separate Phase 1 lane; it was not used or modified.
- Read-only health checks after the backup and restore work returned `n8n_core /healthz = HTTP 200`; all previously observed core/stage/CRM Postgres/Qdrant containers remained Up. `n8n_core` was not stopped, restarted, recreated, repointed or reconfigured.
- No production workflow, SQLite source database/WAL, credential, provider, or customer state was changed. No provider call or customer send occurred.
- The existing synthetic harness `Rxk3l4VhU99UpLTY` remains inactive, with 5 nodes and `activeVersionId=null`. Its execution-retention settings have now been changed and read back as: `saveManualExecutions=false`, `saveDataSuccessExecution=none`, `saveDataErrorExecution=none`, `saveExecutionProgress=false`. This supersedes P4-0002's earlier unconfirmed-retention note.

## 2. Consistent SQLite snapshot

- Live SQLite metadata was read without modifying the source: journal mode `wal`, page count `104231`, page size `4096`.
- A Node `node:sqlite.backup` snapshot was created at a temporary path inside the container. The wrapper took a long time; the final progress wrapper was terminated to protect the live service, but the resulting standalone snapshot was present at the exact expected size and was then independently checked read-only.
- Snapshot path during the operation: `/tmp/phase4_n8n_core_database_20261123.sqlite`.
- Snapshot size: `426930176` bytes.
- Independent `PRAGMA integrity_check`: `ok`.
- Snapshot metadata: 104231 pages, 4096-byte page size, 206 tables, 277 `workflow_entity` rows, 41 `credentials_entity` rows.
- No credential secret values were read or printed. Only the credential row count was queried.

## 3. n8n data archive

A staged archive was built from `/home/node/.n8n`. The live `database.sqlite`, `database.sqlite-wal` and `database.sqlite-shm` were excluded; the verified standalone SQLite snapshot was inserted as `database.sqlite`. The remaining .n8n contents were copied, including the config, custom nodes, storage and event logs.

- Local archive: `D:\\n8n_backups\\phase4_n8n_core_full_20261123\\n8n_core_full_20261123.tar.gz`
- Size: `86811765` bytes.
- Archive entries: 150.
- Archive manifest check: `config=true`, `database.sqlite=true`, `nodes=true`, `storage=true`, `database.sqlite-wal=false`, `database.sqlite-shm=false`.
- SHA-256, independently computed inside the container and on the Windows host, matched exactly:
  `fc9b74917e5f38ae2beaf7abf2728b16d190af98dae179a662c35513ebee0d19`.

## 4. Offline restore probe

- The archive was extracted into a separate Windows directory: `D:\\n8n_backups\\phase4_n8n_core_restore_probe_20261123`.
- Read-only verification of the extracted SQLite database returned `PRAGMA integrity_check=ok`, 104231 pages, 206 tables, 277 workflows and 41 credentials. The restored `config` was 56 bytes; custom `nodes` and `storage` directories were present.
- Direct inspection of the archive showed only `./database.sqlite` for SQLite members. The zero-byte `database.sqlite-wal` and 32768-byte `database.sqlite-shm` visible after the read-only host check were created locally by SQLite while opening the extracted test copy; they were not archive entries.
- This proves archive extraction and restored-database integrity. It does not yet prove a full n8n runtime boot or successful decryption of the existing credentials.

## 5. Deployment companion files

The live container's Docker Compose labels pointed to `D:\\automation_project\\docker-compose.yml`; its environment showed no `N8N_ENCRYPTION_KEY`, `N8N_USER_FOLDER` or `N8N_CUSTOM_EXTENSIONS` environment override. The encryption key remains stored in the included .n8n `config` file.

To preserve deployment configuration, copies of:
- `D:\\automation_project\\docker-compose.yml`
- `D:\\automation_project\\.env`

were placed under the local-only companion directory:
`D:\\n8n_backups\\phase4_n8n_core_full_20261123\\deployment\\`.

These companion files can contain sensitive deployment values. Their contents and values were not displayed or committed to GitHub. The local `manifest.json` records only filenames, byte sizes and SHA-256 values. The companion files are separate from the .n8n tar archive.

**Scope caveat:** this evidence covers the n8n_core .n8n volume and the deployment files needed to identify its Compose configuration. It does not back up the separate `crm-postgres` data volume or the independent `n8n_pg_stage` volume.

## 6. Remaining gate — credential decryption

The documented n8n CLI option `n8n export:credentials --all --decrypted` writes credential values in plaintext. An attempt to run that operation only against the isolated restore copy was blocked by the host tool's safety controls before execution. No decrypted export was created, and no credential value was read or printed.

Accordingly:
- **Credential decryption is NOT VERIFIED.**
- Do not create/use the Crypto v2 test credential, apply Inbox/Ledger DDL, create Postgres roles/grants, alter production resolvers/senders, or enable any dispatch until an approved harmless credential-decryption check succeeds on an isolated restore copy.
- Key custody/versioning and suppression retention/deletion remain separate owner policy gates.
- The backup archive and local deployment companion are sensitive. Keep them local and access-controlled; never upload them or credential material to GitHub.

## 7. Cleanup / non-actions

- The temporary SQLite snapshot, staging directory and tar archive inside `n8n_core:/tmp` were removed after the host copy and restore evidence were verified.
- An unused, empty temporary Docker volume created for a possible scratch restore was removed. The attempted scratch-container run was blocked before execution.
- An independently running container with a different backup bind-mount path was observed and left untouched.
- No restart, workflow activation, provider POST, customer SMS, production data write, migration or cutover was performed.

## 8. Next bounded action

Complete a harmless credential-decryption check against the isolated restored copy using an approved method that does not expose plaintext to logs, chat, or GitHub. Until this is evidenced, keep the HMAC/ledger/roles/production resolver changes gated. After the decryption gate, handle the separate owner policy decisions for key custody/versioning and suppression retention/deletion before implementation.
