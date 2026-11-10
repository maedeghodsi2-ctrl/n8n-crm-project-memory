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
