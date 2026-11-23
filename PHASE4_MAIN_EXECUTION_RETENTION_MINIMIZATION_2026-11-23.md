# Phase 4 — Main workflow execution retention minimization — 2026-11-23

**Classification:** READ-ONLY LIVE AUDIT + SINGLE WORKFLOW-SETTING MUTATION + READ-BACK  
**Workflow:** Phase 4 Main `4WbjLyw6AWo229Ym`  
**Status:** Setting correction verified; workflow remains inactive/unpublished.

## 1. Prior live setting and scope

A live read of the 504-node Phase 4 Main workflow showed:
- `active=false`, `activeVersionId=null`.
- `saveManualExecutions=true`.
- `saveDataSuccessExecution=none`.
- `saveDataErrorExecution=none`.
- `saveExecutionProgress=false`.

The manual-execution setting is the relevant one for editor-started tests. n8n documents it as controlling whether executions started manually in the editor are saved. The default is true; disabling it stops storing those manual execution payloads. References:
- https://docs.n8n.io/deploy/host-n8n/configure-n8n/basic-configuration/use-environment-variables/executions/
- https://docs.n8n.io/build/manage-workflows/configure-workflow-settings/

The Phase 4 Main flow can carry customer/message context through its many nodes. It is currently inactive, and its historical execution metadata showed 41 records, all manually started. No production-triggered execution was present in the returned list.

## 2. Change applied

One workflow-level settings operation changed only:
- `saveManualExecutions: true → false`

The operation explicitly retained:
- `saveDataSuccessExecution=none`
- `saveDataErrorExecution=none`
- `saveExecutionProgress=false`

No workflow node, graph, connection, credential, activation state, or provider setting was changed.

## 3. Read-back and host health

Immediate n8n read-back confirmed:
- `active=false`
- `activeVersionId=null`
- `nodeCount=504` (unchanged)
- manual/success/error/progress execution-data retention all disabled.

A metadata-only execution listing still returned 41 prior execution records. This change does not delete those existing records or claim to purge previously stored execution data; it prevents future manual executions from being saved with payload data under this workflow setting.

After the change:
- `n8n_core /healthz` returned HTTP 200.
- `n8n_pg_stage /healthz` returned HTTP 200.
- Containers `n8n_core`, `n8n_pg_stage`, `crm-postgres` (healthy), and `qdrant` remained Up.
- No container was stopped, restarted, recreated, repointed or reconfigured.

## 4. Safety boundaries

- No Main execution was run for this change.
- No current or historical execution payload was opened.
- No execution record was deleted.
- No database, credential, role, grant, key, Docker volume, provider route or customer record changed.
- No provider GET/POST, SMS or customer dispatch occurred.
- All Phase 4 production workflows remain inactive/unpublished; Sender Adapter POST nodes remain disabled.
- Phase 1 Stage was not modified.

## 5. Next bounded gate

Continue with the existing disposable synthetic Crypto v2 HMAC credential requirement through the n8n UI. Keep the HMAC harness inactive and retention disabled. The n8n MCP interface currently exposes no credential-create/delete operation; do not bypass that UI requirement via undocumented API, production credential reuse, database writes or a Code-node substitute.

Separately, owner decisions remain required for HMAC key custody/recovery and suppression retention/lifecycle before any physical ledger DDL or production resolver integration.
