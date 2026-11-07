# GitHub account migration

- Effective date: 2026-11-07
- Canonical account: `maedeghodsi2-ctrl`
- Canonical repository: [`maedeghodsi2-ctrl/n8n-crm-project-memory`](https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory)
- Source account: `emh7snew-boop`
- Source repository: [`emh7snew-boop/8n-parallel-workflow-project`](https://github.com/emh7snew-boop/8n-parallel-workflow-project)
- Source branch: `main`
- Source commit: `73ff44fd3243e86900c63e5a74d708dad6517379`
- Source tracked files: 4 (all copied byte-for-byte under `archive/emh7snew/8n-parallel-workflow-project/`)
- Source repository and original account were not changed or deleted. Source repo remains private; its read-only status is an agent policy only. No archive flag, branch protection, permission or access setting was changed.

All future agents must use the canonical destination repository only. The source copy is an archival snapshot; do not continue writing to the source account. This file snapshot does not include Git commit history, repository settings, issues, pull requests, Actions secrets, or external services.

n8n workflow exports are being handled separately and are not included in this commit.


## Phase 1 workflow bundle
- File: `workflow-backups/2026-11-07/phase-1-workflows.json`
- 7 workflows / 94 nodes; includes the current `bale_crm 2`, historical `bale_crm`, its three direct lookup dependencies, and two explicitly named Phase 1 synthetic harnesses.
- Exact read-back verification passed.

## Phase 4 and SMS.ir workflow bundles
- File 1: `workflow-backups/2026-11-07/phase-4-workflows-part-1.json` — 11 workflows / 539 nodes.
- File 2: `workflow-backups/2026-11-07/phase-4-workflows-part-2.json` — 11 workflows / 114 nodes.
- Total: 22 workflows / 653 nodes.
- The large part-1 JSON was read back by blob SHA and parsed successfully; part 2 was also read back and compared byte-for-byte.
- All 29 selected Phase 1/Phase 4/SMS.ir workflows were inactive at export time; none was executed, activated, or modified.
- Workflow definitions include nodes and connections; credential secret values were not exported (IDs/names remain as references). No credential secrets were found requiring redaction.

## What was not migrated
n8n credential secret values, execution histories and payloads, n8n Data Tables, Google Sheets runtime data, Qdrant collections, provider account secrets, repository commit history, GitHub issues/PRs, repository settings, and Actions secrets are separate resources and are not included in these snapshots. The source GitHub repository remains intact as a backup.
