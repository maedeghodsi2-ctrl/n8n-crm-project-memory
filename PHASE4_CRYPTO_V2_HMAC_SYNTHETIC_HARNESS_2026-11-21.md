## Independent reference-vector verification — 2026-11-21

The two harness reference digests were independently recomputed using HMAC-SHA256 with the public synthetic fixture secret documented above. Both embedded expected digests matched exactly:

- Synthetic vector A: exact digest match.
- Synthetic vector B: exact digest match.

The computation was performed locally only; no n8n Crypto credential, production key, phone number, or database was used. This validates the test fixture itself, not the n8n runtime. The actual harness still awaits the disposable Crypto credential and a manual execution.

# Phase 4 — Crypto v2 HMAC synthetic acceptance harness

**Workflow:** wnHmGQaXwn0Y2Lwp  
**Name:** Phase 4 — Crypto v2 HMAC Synthetic Acceptance Harness  
**Status:** Inactive, manual-only, awaiting a separately created synthetic Crypto credential.

## n8n contract verification

Official n8n release notes state that Crypto node v2 moved Hmac Secret and Sign Private Key out of node parameters and into a dedicated Crypto credential. This capability was introduced in n8n 2.8; the previously recorded host version 2.28.7 is later than that release.

The official Crypto node documentation defines HMAC parameters:
- Action: Hmac.
- Binary File: off.
- Value: input text.
- Type: SHA256.
- Property Name: output field.
- Encoding: HEX.

The Crypto credential type is crypto; its UI field is Hmac Secret. The current upstream V2 implementation obtains hmacSecret from getCredentials('crypto'), then computes createHmac(type, hmacSecret).update(value).digest(encoding).

The local get_node_types extractor omits some HMAC-specific parameter/credential detail in its TypeScript summary. This is a metadata extraction discrepancy, not evidence that Crypto v2 lacks HMAC. The prior local validator also accepted the candidate HMAC parameter shape. Actual runtime remains unproven until this harness passes.

## Live operational runtime and encryption-key source recheck — 2026-11-21

**Classification:** READ-ONLY LIVE CHECK. No credential, workflow, DB, volume, backup or provider changes.

- The operational container `n8n_core` is running **n8n 2.45.7** on Docker volume `automation_project_n8n_storage`, mounted at `/home/node/.n8n`. This supersedes earlier host-version notes of 2.28.7 for the current runtime.
- `N8N_ENCRYPTION_KEY` is **absent** from the running container environment. The `/home/node/.n8n/config` file contains a non-empty `encryptionKey` field; its file mode is `600` and size is 56 bytes. The file contents and key value were never read or emitted.
- The host `docker-compose.yml` exists and has no literal `N8N_ENCRYPTION_KEY` reference. A host `.env` file exists, but its contents were not read; no claim is made about values stored there. The active container's effective key is present in its persistent `config` file.
- Read-only top-level inventory at this check: `database.sqlite` about 407.2 MiB, WAL about 4.9 MiB, SHM 32 KiB, `config` 56 bytes, event logs about 17.7 MiB total, custom node directory about 2.2 MiB (`n8n-nodes-llmlayer` and `n8n-nodes-qdrant`), and `storage` about 92 KiB. Whole `.n8n` directory is about 432 MiB. Sizes are point-in-time and may change while the service runs.
- Recovery must preserve the complete volume contents, especially `config`, a transactionally consistent SQLite snapshot (including correct handling of WAL state), custom nodes and relevant storage. A raw live file copy of only `database.sqlite` is not accepted as a proven backup.
- The historical Nov-1 archive is still not a current recovery point. The incomplete Nov-21 archive remains invalid and must not be restored. Full backup completeness and isolated restore remain unproven.
- The HMAC harness still has no bound Crypto credential and has not been run against the n8n Crypto runtime. The n8n database encryption key is not the HMAC suppression key and must never be reused as one.


## Disposable credential

Create a credential in the n8n UI:
- Type: Crypto.
- Name: Phase4 HMAC Synthetic Test Only.
- Hmac Secret: PHASE4-SYNTHETIC-HMAC-TEST-ONLY-KEY-2026-11-21.

This is a public deterministic test key only. Never use it for any business, production, or customer token. Do not reuse it after this test. It must be attached to node Crypto — HMAC SHA256 (Synthetic Credential) after creation. The MCP connection cannot create credentials, and the workflow builder did not auto-assign a nonexistent credential.

## Two synthetic reference inputs

| Case | Input |
|---|---|
| A | PH4|SUPPRESSION|v1|installation|INSTALL-TEST-01|sms|+999000000001 |
| B | PH4|SUPPRESSION|v1|installation|INSTALL-TEST-01|sms|+999000000002 |

Expected HMAC-SHA256 lowercase HEX reference digests are embedded internally in the workflow:
- A: e591c5b93dd8d78ddf86479246e2c19995c15f51833e3200e626a93a9a1fb4e4
- B: acdb589f136d02609b62c1f875bae67cf83c5e29ae46113ed519d70a0f09b167

The final Code node compares both digests and throws a sanitized error if either case fails. The successful output only contains PASS/FAIL, case labels, format validity and output length. It does not return the raw test input, digest, or secret.

Workflow execution data retention has been disabled for manual/success/error/progress runs. This prevents even synthetic inputs/digests from being retained in Execution History. An execution status of success is the acceptance signal because the final node throws unless both vectors match.

## What this proves / does not prove

A successful run proves:
- Crypto v2 credential binding works.
- HMAC-SHA256 runtime executes with the configured credential.
- Exact digest bytes/encoding match the fixed reference vectors.
- Both distinct inputs yield their expected outputs.
- The harness returns no digest, input, or secret in its final node output.

It does not prove key custody, production key creation, migration/ledger behavior, retention, or outbound fail-closed logic.

After a successful run, delete the disposable credential in the UI; keep the harness inactive or archive it. Never change this harness to use a production key.
