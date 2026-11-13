# Phase 4 — SMS.ir Poller-to-Receipt Integration Checkpoint (2026-11-10)

## Scope completed

The SMS.ir authenticated per-message report Poller is now connected to a dedicated one-trigger receipt reconciliation subworkflow. The 501-node lifecycle parent was deliberately not used as a callable child because it has multiple independent Execute Workflow Trigger entrypoints.

### Runtime workflows

| Workflow | ID | State | Notes |
|---|---|---|---|
| Phase 4 — SMS.ir Delivery Report Poller and Attempt Correlator (Locked) | `2rlMlzo1YZHG0Swq` | Inactive | 40 nodes. Sandbox and Production GET report nodes remain disabled. |
| Phase 4 — Provider Receipt Reconciler (Authenticated + Signed) | `H1yPYnB5CYSSmrNz` | Inactive | 72 nodes; exactly one Execute Workflow Trigger. Contains the existing receipt deduplication, exact Attempt matching, atomic claim, durable receipt persistence, Queue/Attempt reconciliation, readback, manual-recovery and synthetic-cleanup path. |
| Phase 4 — SMS.ir Outbound Sender Adapter (Locked) | `zYwfMU6WC4HgqDc2` | Inactive | 48 nodes. Sandbox and Production POST send nodes remain disabled; static send authorization remains hard-locked. |
| n8n crm phase 4 (lifecycle parent) | `4WbjLyw6AWo229Ym` | Inactive | 501 nodes; not activated or published. |

## Acceptance evidence

- Poller manual execution **5018**: success.
- Reconciler integrated execution **5019**: success.
- Acceptance ledger: `Phase4_Delivery_Report_Poll_Acceptance`, row `PH4-SMSIR-POLL-RECEIPT-INTEGRATION-2026-11-10-02`.
- Result: **PASS 10/10**.
- Exact persisted Attempt_ID and Provider_Message_ID correlation passed.
- Synthetic report state `1` normalized to `delivered`.
- Receipt persistence and readback passed.
- Queue and Attempt were updated to `delivered`; both readbacks passed.
- Receipt signature flag remained `false`; verification method was `authenticated_report_lookup`, not callback-signature verification.
- Raw mobile/message fields were not exposed.
- Fixture cleanup passed with zero remaining Receipt, Queue, Attempt and outbound-line registry test rows.

The test used a locally synthesized SMS.ir-shaped response (HTTP 200 / API status 1 / messageId 987654321 / deliveryState 1). **No real SMS was sent and no live SMS.ir GET or POST was called.** The test exercises the response contract and internal reconciliation path, not actual Provider availability or production approval.

### Delivery-state contract retained

| SMS.ir state code | Normalized meaning | Automatic outcome |
|---:|---|---|
| 1 | Delivered | `delivered` |
| 2, 4, 6, 7 | Not delivered / failed / blacklisted | `failed` |
| 3, 5 | Intermediate / pending | `pending` |
| 8 or unknown | Unmapped / unknown | Fail closed; no automatic state change |

The existing 18/18 synthetic provider delivery-state contract acceptance remains separate from the new end-to-end test.

## Post-test safety readback

The four operational test tables are empty after cleanup:

- `Phase4_Message_Attempts`
- `Phase4_Followup_Action_Queue`
- `Phase4_Delivery_Receipts`
- `Phase4_Outbound_Line_Registry`

The only retained new row is the acceptance evidence row (10/10 PASS). No live workflow activation or publication occurred. The one-time orphan-fixture cleanup nodes were removed from the Poller; its synthetic test trigger now connects directly to the fixture builder.

## Business Sheet readiness — current blocker

The read-only source-readiness workflow was corrected to query only:

- `Business_Profile` header row and `Business_ID` column
- `Pilot_Business_Config` header row and `Business_ID` column
- `Data_Dictionary` columns for Table_Name/Field_Name, Source_Of_Truth, Privacy_Class and Status

It no longer requests customer, contact, event, purchase, transaction, endpoint or long-text tabs. Manual execution retention is disabled; success/error execution-data retention is also disabled.

Latest corrected read: execution **5021**, success.

| Source tab | Header fields | Business/config rows |
|---|---:|---:|
| Business_Profile | 29 | 0 |
| Pilot_Business_Config | 20 | 0 |

The Data Dictionary contains 49 fields for these two tabs: **15 ACTIVE** and **34 OPEN**.

- Business_Profile: 7 ACTIVE, 22 OPEN.
- Pilot_Business_Config: 8 ACTIVE, 12 OPEN.

No production authority was verified. The two records in the separate `Business_Config` tab observed during the earlier broad, read-only diagnostic were explicitly test-only and must not be copied into operational registries. The earlier broad read was not repeated; future helper reads are now restricted and manual-result retention is disabled.

The operational `Phase4_Business_Config_Registry`, `Phase4_Outbound_Line_Registry` and `Phase4_Message_Template_Registry` had no production records at the last read. Do not populate them from test fixtures or guessed values.

## Next action — Gate 2

1. Complete a field-level crosswalk from approved Business_Profile and Pilot_Business_Config sources to the runtime Business Config Registry.
2. Identify the approved source and exact owner/provider evidence for outbound sender-line registration, delivery-report lookup approval, delivery-state mapping and message-template approval.
3. Do not insert operational rows until the real source data and approval references are present and verified.
4. Keep all sender/report HTTP nodes and all workflows inactive until the controlled live-provider gate is explicitly completed.

## Resume rules

- Do not repeat the 10/10 synthetic end-to-end test unless a relevant graph, schema or contract changes.
- Do not enable any SMS.ir GET/POST node or activate/publish any workflow as part of this checkpoint.
- Do not infer provider approval from the synthetic test fixtures.
- Do not use the old broad-read helper configuration; use the corrected metadata-only ranges.


## Continuation addendum — Sandbox hard lock and post-routing regression (2026-11-11)

The original acceptance in execution 5018 remains valid. The following work hardens the surrounding Poller after that acceptance; it does not replace or broaden the claim that the synthetic provider report was not a live SMS.ir response.

### Poller changes

- The Poller validator now fail-closes an operational-style, non-synthetic Attempt in `Provider_Environment=sandbox` with `smsir_sandbox_delivery_reports_not_stored`. The isolated positive synthetic report-contract test remains exempt.
- The Poller's workflow caller policy is still an explicit `workflowsFromAList` allow-list. It was temporarily extended to include a dedicated manual Sandbox hard-lock test harness alongside the Sender Adapter. Remove the temporary harness ID from the allow-list after the acceptance ledger/readback reconciliation; do not use `any`.
- Operational blocked/reconciled/unreconciled outputs were separated from synthetic fixture cleanup. Only `synthetic_test=true` enters fixture cleanup; normal operational outputs no longer reference synthetic-fixture nodes.
- The disconnected historical Sandbox report GET example in `SMS.ir — Sandbox API Diagnostics` was disabled. No historical Sandbox GET was executed.

### New evidence

| Workflow | Execution | Result |
|---|---:|---:|
| Due Worker → Message Template Resolver → Attempt contract candidate | 5025 | **1/1 PASS** |
| Sandbox report preflight hard-lock harness | 5032 | **1/1 PASS** |
| Poller → Provider Receipt Reconciler after routing correction | 5034 | **10/10 PASS** |

Execution 5034 repeated the same synthetic report integration after the routing separation. It again verified exact Attempt and Message_ID correlation, state 1 → delivered, Receipt persistence, Queue/Attempt readback and fixture cleanup. It retained `signature_verified=false`, `provider_called=false`, `real_send_performed=false`, and no raw mobile/message exposure.

Execution 5032 proved that an operational-style Sandbox Attempt is stopped with the explicit no-report-storage reason before any Provider request, and the fake Attempt was deleted/read back absent. The blocked Poller response did not echo the Attempt_ID, however; the exact request-to-Attempt correlation on that blocked response remains an observability/input-mapping task.

### Evidence ledger caveat

Execution 5034 inserted another acceptance row using the same Test_Run_ID `PH4-SMSIR-POLL-RECEIPT-INTEGRATION-2026-11-10-02`. The acceptance table's duplicate row count has not yet been read back because n8n MCP calls timed out. Do not rerun this acceptance. Reconcile the ledger row count before treating the evidence row as unique.

### Latest tool limitation

A final n8n workflow/table readback was attempted after execution 5034 but the n8n MCP service returned repeated timeouts/internal errors. Node-level execution evidence above is available; current table counts, caller allow-list after temporary harness removal, and latest global active/disabled state require a fresh successful live readback.

### Resume order

1. Reconnect to n8n and inspect duplicate Test_Run_ID rows; keep the successful evidence and reconcile duplicate ledger entries by exact row ID.
2. Correct Attempt_ID propagation on the Sandbox blocked result and add an exact-correlation assertion.
3. Remove the temporary Sandbox acceptance harness from the Poller's caller allow-list, retaining the Sender Adapter only.
4. Read back zero leftovers from Attempts, Queue, Receipts, Outbound Line Registry and Template Registry; verify inactive workflows and disabled GET/POST nodes.
5. Continue the Due Worker → Template Resolver integration design without changing the 501-node parent until the planner's Template_ID/message-class semantics have an approved mapping to the provider Message Template Registry.

The Sandbox behavior above is supported by a community-maintained guide that explicitly labels itself unofficial. It states that Sandbox simulates responses, sends no real SMS, stores no delivery reports and uses default Verify template ID `123456` with the parameter `Code`. Obtain direct SMS.ir panel/support confirmation before any Production report acceptance: https://github.com/marsxx2/sms-ir-api/blob/main/docs/smsir-full.md


## Continuation — 2026-11-11 (execution 5036)

- Fixed the fail-closed Poller response to echo the exact persisted `Attempt_ID` on blocked preflight results and added `attempt_identity_verified`; Sandbox hard-lock harness now asserts both.
- Manual execution **5036** passed **1/1** with exact Attempt-ID correlation, Sandbox block reason, zero provider/queue/Attempt mutation, no send, no signature claim, no raw PII, and verified cleanup (zero Attempt rows remain).
- Removed temporary harness `6hIu91LvVbcWpP1J` from Poller's allow-list; only Sender Adapter `zYwfMU6WC4HgqDc2` remains under `workflowsFromAList`.
- Fresh readback confirms Poller and Sender Adapter inactive; Sandbox/Production GET report nodes and POST send nodes are still disabled. Parent, receipt reconciler, Resolver and test harness also remain inactive.
- Business Config, Outbound Line Registry and Message Template Registry are currently empty. Attempts, Queue and Receipts are empty after fixture cleanup.
- Duplicate acceptance-ledger issue remains: two successful 10/10 rows share `PH4-SMSIR-POLL-RECEIPT-INTEGRATION-2026-11-10-02` (row IDs 4 and 7). Exact cleanup is pending; keep the failed 5029 diagnostic row.
- Crucial parent gap confirmed: the 501-node Due Worker does not call Template Resolver. It still takes planner-side `Template_ID` / `Message_Purpose` from Business Config/Queue; Resolver expects a typed key including `Message_Class` and `Trigger_Event_Type`, plus channel, locale and provider environment. No guessed field equivalence is permitted.
- No activation, Provider I/O, or real SMS send occurred.

### Next actions

1. Exact duplicate acceptance-row cleanup/readback (retain one successful 10/10 record).
2. Approve typed Due Worker → Resolver field mapping and wire/test the real parent path synthetically.
3. Populate Business/Provider registries from authorized source evidence; retain fail-closed behavior while empty.
4. Obtain Production template and sender/report approvals; perform owner-authorized single-number live acceptance only at final release review.


## Final live readback addendum — 2026-11-11 10:25 UTC

- Duplicate delivery-report acceptance row **ID 4** was deleted by exact row-ID and exact Test_Run_ID / PASS 10/10 filters. The later regression evidence row **ID 7** is the sole remaining record for `PH4-SMSIR-POLL-RECEIPT-INTEGRATION-2026-11-10-02`; the failed 5029 diagnostic remains preserved.
- Sandbox report block now has exact Attempt_ID echo and `attempt_identity_verified=true` asserted and persisted. Execution **5042** passed 1/1; accepted row ID **9** includes Attempt_ID `TEST-PH4-SANDBOX-REPORT-ATTEMPT-5042` and identity flag true. The request stopped before Provider I/O with `smsir_sandbox_delivery_reports_not_stored`.
- Due Worker → Template Resolver → Attempt candidate now writes exact runtime `Provider_Name=SMS.ir` (not Resolver lookup key `sms.ir`). Execution **5044** passed 1/1; accepted row ID **6**. Provider template ID and sender identity still come only from `selected_template`; stale config snapshot ignored; fixtures clean.
- Poller caller allow-list was restored to Sender Adapter only (`zYwfMU6WC4HgqDc2`); the manual Sandbox test harness is no longer an authorized caller.
- Fresh live readback confirmed all six operational/test tables have zero rows: Attempts, Queue, Receipts, Outbound Line Registry, Message Template Registry, Business Config Registry.
- Fresh workflow readback confirmed the lifecycle parent, Sender Adapter, Poller, Receipt Reconciler, and both synthetic harnesses are inactive; both GET report nodes and both POST send nodes remain disabled.
- The synthetic Resolver-to-Attempt candidate remains **isolated**. The 501-node parent has not yet been modified to call the Resolver. The unresolved typed mapping is planner `Template_ID` / `Message_Purpose` → provider `Message_Class` / `Trigger_Event_Type` plus locale/channel/provider/environment and safe parameter binding.
- No Provider GET/POST or real SMS was performed.
## 2026-11-11 Due Worker Resolver wiring correction

A current full-graph readback supersedes the earlier statement in this document that the lifecycle parent had not yet been modified to call the Message Template Resolver. Parent workflow `4WbjLyw6AWo229Ym` is still inactive, but its updated due-scan branch now calls `4l2JbTOmHPWlC0hV` after exact resolver-key construction and before dispatch preflight/claim.

The mapping is typed and explicit in the graph: `Provider_Message_Class` → `Message_Class`; `Event_Type` → `Trigger_Event_Type`; and the request also includes Business_ID, Channel, Locale, Provider_Name, and Provider_Environment. The Resolver call is wired before the attach/verify node and preflight decision. Exact code-level predicates and positive/negative branch behavior remain unverified until an integrated execution is available.

Evidence must be kept distinct:
- Main synthetic phone-purchase execution **5051** proved Planner output and Queue persistence **3/3** for three actions, including provider class/name/environment/locale. Queue readback had no provider-message-class or resolver-key errors, and all three fixture rows were deleted/read back absent. This execution predates the parent graph update at 13:40 UTC; it does not prove the new Resolver call.
- Separate candidate execution **5054** proved Resolver→Attempt contract **1/1**, with selected-template-only identity and stale config ignored. It did not execute the parent due-scan branch.
- The parent Resolver wiring still needs one integrated synthetic Due Scan execution. At last read there were zero queued actions, zero Business Config registry rows, and zero Outbound Line registry rows, so no Due Scan was started. No Provider I/O or real SMS occurred.
## 2026-11-11 independent SMS.ir documentation confidence update

- Vendor-maintained `IPeCompany/SmsPanelV2.TypeScript` README documents `reportMessage(messageId)` as a single-message delivery status lookup and `getLineNumbers()` as account line inventory. It documents `sendVerifyCode` as a template-based Verify method. The README does **not** specify Sandbox behavior.
- Vendor-maintained `IPeCompany/SmsPanelV2.DotNet` sample documents single-message report fields including nullable `DeliveryState` and `DeliveryDateTime`.
- The claim that Sandbox does not save delivery reports and only has Verify template 123456 / parameter Code appears in a community-maintained, non-vendor guide. It is not official account-specific authorization. It corroborates—but does not elevate—the current internal hard-lock decision.
- Delivery state numeric map 1–8 remains provisional pending provider-owned confirmation. The current mapping is consistent with the community guide but must not be considered production-authoritative.
- Thus: keep Sandbox report polling blocked; keep GET report nodes disabled until a separately approved production test; retain `signature_verified=false` for authenticated report lookup.


### Vendor SDK route-level confirmation — 2026-11-11

The vendor-maintained TypeScript SDK source `src/report/reportMessage.ts` confirms a single-message report call using numeric `messageId`, HTTP `GET`, and path `/v1/send/{messageId}`. The response model carries `deliveryState` and `deliveryDateTime`. This confirms the generic report-method shape, not Sandbox report storage or authorization for the user's key. Keep Sandbox report hard-lock. Validate Message_ID as a positive numeric integer before any Production report lookup. The numeric delivery-state mapping remains provisional because the checked vendor SDK files do not define code meanings.

Source: https://github.com/IPeCompany/SmsPanelV2.TypeScript/blob/main/src/report/reportMessage.ts


## Official provider documentation supersedes the earlier provisional report note — 2026-11-13

The earlier 2026-11-11 notes in this file recorded the DeliveryState mapping as provisional and Sandbox report retention as supported only by a community guide. A direct recheck of SMS.ir's own REST API page supersedes those statements:

- Per-message report: `GET /v1/send/{messageId}`; integer MessageId; nullable `DeliveryState` and `DeliveryDateTime`.
- Official delivery-state values: 1 delivered to handset; 2 not delivered to handset; 3 processing at telecom; 4 not reached telecom; 5 reached telecom; 6 error; 7 blacklist. Phase 4 classification: 1=delivered; 3/5=pending; 2/4/6/7=failed; null, 8 and unlisted values=unknown/fail-closed.
- Sandbox responses are simulated and SMS.ir explicitly says no sending reports are stored. Do not test report GET in Sandbox; keep Sandbox GET disabled.
- The general Verify contract says POST. The Sandbox example labels its method GET despite including a JSON body; retain POST for Verify.
- Remaining report approval is account-specific Production GET entitlement, retention/latency and polling/rate-limit limits. A provider-written DeliveryState dictionary is no longer required unless the account/API version differs.

Sources: https://sms.ir/rest-api/ (report lines 649–667; Sandbox lines 1075–1118; state table lines 1211–1221).

No API request or SMS was made, and no workflow or HTTP-node setting was changed by this documentation update.
