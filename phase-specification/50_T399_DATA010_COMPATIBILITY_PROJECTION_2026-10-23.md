# T-399 — DATA-010 Canonical-to-Legacy Compatibility Projection (2026-10-23)

**Status:** PASS_SCOPED_N8N_SYNTHETIC_CONTRACT_PROJECTION.  
**Execution:** 3265 — success; 21/21 cases PASS; 60/60 assertions PASS; zero failures.  
**Workflow:** `CRM — DATA-010 Compatibility Projection Harness (Synthetic, No I/O)`, ID `NyxZioUdlTEfbvu6`, version `22baa85f-ab4e-4377-bde1-35a1281e707e`; read-back after test: `active=false`, `activeVersionId=null`, 2 nodes, no external-I/O nodes.

- Workflow: https://desktop-60tp8ff.tail10f800.ts.net/workflow/NyxZioUdlTEfbvu6
- Exact Code-node source: [t399_data010_projection_matrix_node.js](../tests/t399_data010_projection_matrix_node.js)
- Structured result: [t399_data010_projection_execution3265_2026-10-23.json](../backups/t399_data010_projection_execution3265_2026-10-23.json)

## What was tested

- Contract version `crm.customer-context/1.0.0`; rejected upstream envelopes do not leak consumable context.
- Canonical scope retains Business_ID, Customer_ID, Channel, Channel_Account_ID and Platform_User_ID independently; legacy `User_ID` maps to Platform_User_ID while Customer_ID remains separate.
- Current inbound Turn_ID, Inbound_Message_ID and message are preserved separately and do not enter Recent_Turns when either ID matches.
- Recent history is capped at five; selected items are chronologically ordered and require both messages, `exchange_complete=true`, `delivery_status=confirmed`, a parseable timestamp and non-empty source references.
- Invalid field types and malformed Recent_Turns structure fail closed.
- Literal legacy `Response_Status=sent` without confirmed delivery stays unconfirmed and cannot preserve `Last_Response_At`.
- Facts stay separate from Customer_Insights; unknown provenance is not upgraded to explicit.
- Missing, null, empty string, empty array/object, zero, false, literal unknown and `Opt_Out=null` are preserved/distinguished.
- `Source_Refs` is deduplicated and includes references for the current inbound and selected recent turns.
- Legacy purchase/service snapshots remain non-authoritative.

## Important interpretation

This verifies the candidate projection function inside a dedicated two-node no-I/O n8n harness. It does **not** execute or modify the current `Build Customer Context` node, read `Customer_State`, or prove a production adapter. It is not a physical sheet-mapping approval.

The recent-turn eligibility rule used here is a **conservative proposal**, not a fully approved final product decision: a historical exchange is included only when both sides exist, the source explicitly marks `exchange_complete=true`, delivery is `confirmed`, timestamp is valid, and a source ref exists. Older/legacy exchanges lacking that evidence are excluded rather than assumed complete.

## Remaining blockers

1. Exact semantics/selection for the nine duplicate-header groups in `Customer_State`; no physical columns were changed.
2. DATA-008/DATA-006 crosswalk and DATA-002/DATA-007 source-of-truth/freshness still need resolution.
3. T-396 legacy-flat-row adapter and T-399 envelope-to-legacy projection are separate tests and must not be treated as end-to-end integration until a combined synthetic chain validates their shape agreement.
4. Real provider token/latency budgets remain unmeasured and no numeric cap is approved.
5. Production Product/Service children and HTTP gateways remain untested; caller tests used only mock child workflows.

No main workflow, original Sheet, Qdrant, Product Indexer, real caller/sender or live record was executed or changed. Main `bale_crm 2` remains inactive/unpublished.
