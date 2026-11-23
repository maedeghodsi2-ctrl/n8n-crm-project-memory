# Phase 4 — n8n Core WAL-consistent backup and isolated restore — 2026-11-23

## Result
A new backup was produced using SQLite's Online Backup API from the running operational `n8n_core` database. The source Docker volume was mounted read-only into a one-off helper container with networking disabled. `n8n_core` was not stopped, restarted, recreated, reconfigured, or repointed.

## Host and runtime
- Desktop Commander device: `DESKTOP-60TP8FF`, app 0.3.4.
- Operational container: `n8n_core`, image `docker.n8n.io/n8nio/n8n:2.45.7`.
- Separate Phase 1 stage remains `n8n_pg_stage` on its own PostgreSQL database/volume; it was not repurposed.
- At the read-only host check, containers `n8n_core`, `n8n_pg_stage`, `crm-postgres` (healthy), and `qdrant` were Up. Both n8n health endpoints had returned HTTP 200 earlier in this work.
- After temporary probe cleanup, `docker top n8n_core` showed only its normal `tini`, `n8n`, and `n8n task-runner` processes. No backup helper container remained.

## Why a new Online Backup was necessary
A previous raw main-file candidate was not sufficient proof of a WAL-consistent snapshot. Its row count showed 371 executions, while the SQLite Online Backup API snapshot produced 359. The raw-file archive is therefore non-authoritative and must not be used for recovery. The older Nov 21 archive is also invalid: its tar member `database.sqlite` is zero bytes and it has no manifest.

## Authoritative archive
Host directory:
`D:\\n8n_backups\\phase4_n8n_core_verified_20261123`

Authoritative archive:
`D:\\n8n_backups\\phase4_n8n_core_verified_20261123\\n8n_core_consistent_20261123.tar.gz`

- Archive size: 86,807,967 bytes.
- SHA-256: `efbbb3390e35280178ce31ecc56b75854a3b324dbf380f331d6445165313532a`
- Tar list/integrity test: PASS.
- SQLite snapshot method: node-sqlite3 5.1.7 Online Backup API, incremental `step(512)`, 204 steps, completed page count 104,231.
- Snapshot database size: 426,930,176 bytes.
- `PRAGMA quick_check`: `ok`.
- Snapshot row counts:
  - `workflow_entity`: 277
  - `credentials_entity`: 41
  - `execution_entity`: 359
  - `data_table`: 39
  - `data_table_column`: 606
- Config `encryptionKey` presence was checked as a boolean only; its value was not printed or exposed.
- Snapshot contains 128 files and 430,517,866 bytes before gzip. SQLite WAL/SHM sidecars are excluded because the Online Backup API produces a standalone consistent database image.
- The backup folder ACL has inheritance disabled; Full Control was restricted to the Windows owner account, SYSTEM, and Administrators.

Manifest:
- `consistent_snapshot/manifest.json` inside the snapshot.
- `consistent-archive-manifest.json` beside the archive.

## Isolated restore verification
The archive was extracted, without booting n8n, to:
`D:\\n8n_backups\\phase4_n8n_core_verified_20261123\\consistent_restore_test`

Read-only immutable verification output:
- `RESTORED_DB_QUICK_CHECK=ok`
- `RESTORED_DB_PAGE_COUNT=104231`
- Restored five-table row counts exactly matched the manifest.
- `CONFIG_ENCRYPTION_KEY_PRESENT=true` (boolean only).
- Custom nodes and storage directories present.
- No SQLite WAL/SHM sidecars.
- Archive SHA-256 matched the manifest.
- Extracted file count: 129 (128 snapshot files plus manifest).
- `CONSISTENT_RESTORE_VALIDATION=PASS`.

The restored application was intentionally **not booted**. It may contain active workflows; booting a copy without first isolating/deactivating its workflows could cause side effects. This verifies archive extraction and the restored SQLite/files, not a full n8n application startup test.

## Synthetic encryption/decryption smoke check
Using the restored config key in memory and n8n 2.45.7's own encryption modules:
- Synthetic AES-256-CBC encrypt/decrypt round-trip: PASS.
- Synthetic AES-256-GCM DEK-wrapping encrypt/decrypt round-trip: PASS.
- No real credential rows were read, exported, or decrypted.
- No test value was persisted; no credential was created or modified.

## Temporary probe cleanup
Read-back confirmed the known temporary paths in the `n8n_core` container's `/tmp` are absent:
- `/tmp/phase4_n8n_core_database_20261123.sqlite` (main file already absent); its `-wal` and `-shm` sidecars removed.
- `/tmp/phase4-sqlite-backup-probe.sqlite` (main file already absent); its `-wal` and `-shm` sidecars removed.
- `TEMP_PROBE_CLEANUP=PASS`.

## Non-actions and remaining limits
- No operational n8n stop/restart/reconfigure, workflow activation, Docker volume change, migration/cutover, SQL DDL/DML, role/grant/credential change, provider API call, SMS, or customer send.
- The prior raw-copy candidate archive and the Nov 21 partial archive are not restore sources.
- No real credential decryption test has been performed. The successful CBC/GCM test was synthetic only.
- Recovery file/SQLite gate is now proven. The next separate Phase 4 task is the already-planned Crypto v2 HMAC test with a disposable synthetic Crypto credential/harness, followed by key custody/retention owner decisions before any production HMAC or schema/dispatch change.
