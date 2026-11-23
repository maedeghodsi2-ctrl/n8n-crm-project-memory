# Phase 4 — Primary Contact Permission Resolver caller allowlist correction — 2026-11-23

**Classification:** READ-ONLY LIVE AUDIT + SINGLE WORKFLOW-SETTING MUTATION + READ-BACK  
**Workflow changed:** `UHA5Hf6qOV9zJMOO` only.  
**Workflow state:** remains inactive/unpublished.

## 1. Finding

A fresh read of the live Phase 4 Primary Contact Permission Resolver returned:

- `callerPolicy = workflowsFromSameOwner`
- `callerIds = 4WbjLyw6AWo229Ym` (the Phase 4 Main workflow ID)

These values did not enforce the intended one-caller restriction. The n8n workflow settings/API contract defines:
- `workflowsFromSameOwner`: any workflow owned by the same project may call.
- `workflowsFromAList`: only IDs in `callerIds` may call.
- `callerIds` is used only with `workflowsFromAList`.

Reference:
- n8n 2.45.7 generated API schema comparison: https://fossies.org/diffs/n8n/2.45.7_vs_2.46.4/packages/cli/src/public-api/v1/handlers/workflows/spec/paths/getWorkflows.generated.yml-diff.html
- n8n workflow policy environment reference: https://docs.n8n.io/deploy/host-n8n/configure-n8n/basic-configuration/use-environment-variables/workflows

The previous saved note that this resolver was locked to Main did not match its actual effective policy. Keeping `callerIds` populated while using `workflowsFromSameOwner` did not provide the intended restriction.

## 2. Change applied

A single workflow-level settings operation changed:

- `callerPolicy`: `workflowsFromSameOwner` → `workflowsFromAList`
- `callerIds`: retained as exactly `4WbjLyw6AWo229Ym`

No nodes, connections, credentials, workflow graph, activation state, or other workflow settings were changed.

## 3. Read-back verification

Live n8n read-back returned:

- Workflow: `UHA5Hf6qOV9zJMOO`
- Node count: 3 (unchanged)
- `callerPolicy = workflowsFromAList`
- `callerIds = 4WbjLyw6AWo229Ym`
- `active = false`
- `activeVersionId = null`
- Execution-data retention remains disabled for progress/manual/success/error.

No workflow execution or call-permission test was run. The setting/read-back is verified; runtime rejection of a second same-owner caller has not been executed as an acceptance test.

## 4. Other Phase 4 caller policies — read-only, unchanged

- JIT Recipient Resolver `tMvw55ND8RGM1Uh2`: already `workflowsFromAList`, callerIds exactly Sender Adapter `zYwfMU6WC4HgqDc2`; inactive.
- Sender Adapter `zYwfMU6WC4HgqDc2`: already `workflowsFromAList`, callerIds exactly Phase 4 Main `4WbjLyw6AWo229Ym`; inactive. Its Sandbox and Production HTTP POST nodes remain disabled.
- Inbound Resolver `KVcYjDlzmSp90ebx`: `callerPolicy=none`, callerIds=DEFAULT; remains blocked from subworkflow callers until its future Intake allowlist is separately reviewed and implemented.
- Phase 4 Main `4WbjLyw6AWo229Ym`: remains inactive.

## 5. Safety / non-actions

- No workflow was activated or published.
- No node, graph, database, schema, credential, key, role, grant, Docker volume or provider configuration changed.
- No workflow execution, HTTP request, SMS.ir GET/POST, customer send or production dispatch occurred.
- No Phase 1 resource was accessed or changed.
- HMAC, suppression ledger and retention policy gates remain open and separate from this caller-policy correction.

## 6. Next bounded action

Keep the HMAC harness inactive until the disposable synthetic Crypto credential is created through the n8n UI. Do not change the Inbound Resolver from `none` until the future Intake caller ID and exact invocation path are freshly re-read and the allowlist is deliberately configured. Keep all Phase 4 production workflows inactive and provider POSTs disabled.
