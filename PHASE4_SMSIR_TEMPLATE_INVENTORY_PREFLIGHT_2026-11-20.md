# Phase 4 — SMS.ir template inventory preflight checkpoint
**Date:** 2026-11-20  
**Scope:** Read-only production template metadata inspection preparation; no SMS dispatch.

## Workflow change
Updated the existing workflow:
- Name: `SMS.ir — Production Preflight (Read Only, No Inbound)`
- ID: `oKNd6uVsOgo0wkjB`
- Current draft version after update: `ec0c610e-786d-4194-a3a5-d0ec06c080b1`
- Current state verified after update: inactive; manual-only.
- Existing Production credential reused: `SMS.ir API Production` (credential ID intentionally not repeated here).

Added:
1. `GET Production Verify Templates — Read Only` — GET `/v1/templates`, page 1, page size 100.
2. `Sanitize Verify Template Inventory` — projects only template ID, approval-status code/label and parameter names. It deliberately drops template body/text, title, description, rejection reason and other content.

The final summary node exposes only sanitized template metadata plus the existing limited credit/line preflight fields. No inbound API, report lookup, POST, send path, provider write, DB write, registry write or customer-data read was added.

## Data-retention protection
Workflow settings now explicitly include:
- `saveManualExecutions=false`
- `saveDataSuccessExecution=none`
- `saveDataErrorExecution=none`

The workflow remains inactive. This avoids retaining raw provider responses (which can include full template content) in execution history. Do not weaken these settings merely to retrieve the result through an API.

## Verification
- New HTTP Request node and sanitizer node passed isolated node-config validation.
- Workflow update: 10 operations applied; no validation warnings.
- Full read-back verified 6 nodes, correct chain, the Production credential bound to the new GET node, and `active=false`.
- One synthetic pin-data integration test completed successfully: execution 5161, status `success`. The fixture included deliberately private fake template text; this was a synthetic test only and did not call SMS.ir.
- Because manual execution persistence is disabled, the test result was not retrievable through execution-history API. This is expected and consistent with the privacy setting.

## Live provider result
**Not yet run.** No `GET /v1/templates` request was made during this checkpoint. The next bounded action is for the operator to open the workflow in n8n, execute the manual preflight once, and copy only the final node's sanitized `verify_templates_metadata_only` plus HTTP/API status back to the project conversation. The run should be viewed in the editor; do not turn execution-data persistence back on.

The API endpoint and response shape have third-party SDK corroboration only. Template status code mapping (1 pending, 2 approved, 3 rejected) is likewise provisional until the authenticated account response/panel confirms it. Do not treat any template as eligible without matching the exact approved template, declared parameter names, account plan and service-route/content-purpose evidence.

## Consequence for the personal-device test
No send is authorized. The method decision remains open:
- Verify requires a suitable approved provider template and exact parameter schema, plus verified service-route/content-purpose evidence.
- Single-recipient Bulk requires an independently verified and internally approved numeric sender line and explicit free-text content/purpose approval.
- Internal line and template registries were last read as zero rows; GET line availability alone is not method/purpose approval.
- Exact one-message price/cap and atomic one-time authorization/Attempt reservation remain unproven.
- The eventual one-time owner-device test still requires a fresh exact preview and explicit approval of the exact recipient and message. No customer consent row may be fabricated or reused for this owner test.

## Next action
Run the new manual-only, non-persisting preflight once in the n8n editor and share only the sanitized template metadata. Then choose Verify vs single-recipient Bulk strictly from the account evidence; continue to keep all sender POST nodes and hard locks closed.
