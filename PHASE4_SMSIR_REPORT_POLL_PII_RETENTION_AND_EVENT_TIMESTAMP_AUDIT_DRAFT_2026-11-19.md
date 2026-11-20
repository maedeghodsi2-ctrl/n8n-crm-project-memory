# Phase 4 — SMS.ir Report Poll PII Retention and Event Timestamp Audit
**Date:** 2026-11-19  
**Status:** READ-ONLY STATIC AUDIT + 10 ISOLATED SYNTHETIC CASES — TWO FIXES REQUIRED BEFORE ANY LIVE REPORT GET  
**Scope:** Existing inactive SMS.ir Delivery Report Poller and Provider Receipt Reconciler. No live provider request or data-table mutation.

## 1. Workflows inspected

- Poller: `Phase 4 — SMS.ir Delivery Report Poller and Attempt Correlator (Locked)`, ID `2rlMlzo1YZHG0Swq`.
- Receipt Reconciler: `Phase 4 — Provider Receipt Reconciler (Authenticated + Signed)`, ID `H1yPYnB5CYSSmrNz`.
- Both workflows are inactive.
- Poller's Production and Sandbox GET nodes are disabled.
- Poller's `Hard Lock — Provider Report Lookup Authorization False` keeps report lookup authorization false.
- No report endpoint was called during this audit.

## 2. Finding A — raw report PII can enter saved manual execution history

The SMS.ir per-message report response can include:
- `mobile` — destination phone number;
- `messageText` — exact message content;
- `messageId`, `sendDateTime`, `lineNumber`, `cost`, `deliveryState`, `deliveryDateTime`.

The Poller currently:
1. Calls the per-message GET node with full JSON response output.
2. Passes the complete HTTP node output to `Normalize Authenticated Report Snapshot — Strip PII`.
3. Removes `mobile` and `messageText` from the normalized output.

The normalizer's output is PII-minimized, but the raw HTTP node has already produced an in-memory execution item before the Code node strips it. If a live request were run in a saved manual execution, the raw response could be retained. The exact current graph, however, keeps manual runs on the synthetic-only branch and blocks any non-synthetic manual request at a static false hard lock; the live GET path is only callable from the Sender Adapter after accepted-Attempt persistence. No such live request has occurred. The current Poller workflow settings are:

| Setting | Current value |
|---|---|
| `saveManualExecutions` | `true` |
| `saveDataSuccessExecution` | `none` |
| `saveDataErrorExecution` | `none` |
| `saveExecutionProgress` | `false` |
| `redactionPolicy` | Not explicitly set |

n8n exposes manual-execution saving as a separate workflow setting from production success/error execution saving. Therefore `saveDataSuccessExecution=none` must not be assumed to suppress manually saved execution data. Since the report GET output precedes the PII-stripping node, manually running a live report lookup can retain the raw phone and message text in the execution history.

**Scope/impact clarification:** No live report GET was executed and no phone or message text was received by this audit. This is a configuration-based exposure risk, not evidence of an actual disclosure.

### Required fix before any live report GET

- Do not manually execute the live Production report branch while `saveManualExecutions=true`.
- Before enabling report lookup, either set manual execution data saving off for any workflow capable of live report GET, or isolate live GET in a caller-restricted production-only sub-workflow whose success/error execution data are not saved. Do not run live report GET from the saved manual test harness.
- n8n execution-data redaction (available from 2.16.0; instance enforcement from 2.26.0) is a useful *visibility* control for manual/production execution viewers, but it does not change or encrypt the underlying stored execution data. It must not be treated as an at-rest data minimization fix. It may be used as defense-in-depth, not as the sole mitigation.
- Keep the synthetic report harness isolated from provider I/O. Synthetic manual tests may remain saved because their fixtures contain no real destination/message.
- Confirm the child Poller's saved execution behavior and the caller's saved output separately. The caller receives a sanitized sub-workflow output, but that does not by itself prove the child execution never stored the raw HTTP result.
- After any eventual configuration change, use a synthetic secret-marker fixture to prove raw fields are absent from the stored execution record, not merely absent from the last node's output.

## 3. Finding B — missing provider DeliveryDateTime is replaced by poll time

The Poller correctly parses the provider's nullable `DeliveryDateTime` into:
- a valid ISO timestamp when the provider returns a valid Unix-seconds value; or
- `delivery_time=null` when the value is absent.

However, `Build SMS.ir Authenticated Receipt Request` currently does:

```js
const now = new Date().toISOString();
const eventAt = Number.isFinite(Date.parse(r.delivery_time || ""))
  ? new Date(Date.parse(r.delivery_time)).toISOString()
  : now;
```

This converts a missing/invalid provider event timestamp into the time the report was polled.

The parent Receipt Reconciler compounds the issue:
- It currently requires `provider_event_at` to be a non-empty string.
- It validates `Date.parse(provider_event_at)`.
- It constructs its safe receipt row using `new Date(Date.parse(provider_event_at) || Date.now()).toISOString()`, which also replaces a missing/invalid event time with processing time.

The receipt Data Table already has a separate optional string field `Receipt_Received_At`, and its `Provider_Event_At` field is not marked required in the insert-node schema. The Queue update uses `provider_event_at` for `Delivered_At`. Therefore the current fallback can write a false `Delivered_At` when the provider reported delivered but returned no delivery timestamp.

### Required semantic correction

Keep three timestamps distinct:
1. `Provider_Event_At`: actual provider-supplied DeliveryDateTime only; nullable.
2. `Receipt_Received_At`: when the platform fetched and processed the report; always populated by the platform.
3. `Request_Finished_At`: existing send-request completion timestamp; never reuse it as the provider's delivery event time.

For authenticated report lookup only:
- If `DeliveryDateTime` is absent, preserve `Provider_Event_At` as null/empty.
- Do not replace it with the current time at either the Poller adapter or parent Receipt Reconciler.
- Allow null provider event time in the authenticated-report validation branch, but continue to require/validate the source observation/validation timestamp.
- The receipt row may be persisted with blank `Provider_Event_At`; `Receipt_Received_At` records observation time.
- The queue's `Delivered_At` stays blank when the provider did not supply a delivery time, even if `DeliveryState=1`.
- A provider-reported delivered status remains distinct from operator-confirmed handset display.

For signed/provider callback sources, retain their own provider event-time requirement unless a separate provider contract says otherwise. Do not weaken the validation of unrelated receipt sources.

## 4. Finding C — naming of delivery confirmation is ambiguous

The Poller currently emits `delivery_confirmed=true` for SMS.ir DeliveryState 1. That means **the provider reports the state as delivered to the handset**; it does not prove the owner saw the message on the device. Keep this semantic explicit in any UI/report. Prefer a future field such as `provider_reported_delivered` and a separate owner acknowledgement such as `operator_confirmed_device_received`. Do not interpret `delivery_confirmed` as user confirmation.

## 5. Synthetic reference cases — 10/10 audit assertions passed

The local evaluator covered:

| Case | Fixture | Expected/current result |
|---|---|---|
| PR-01 | State 1 + valid DeliveryDateTime | Correct provider event time preserved |
| PR-02 | State 1 + null DeliveryDateTime | Current code incorrectly substitutes poll time; issue reproduced |
| PR-03 | State 3 + null DeliveryDateTime | Current code incorrectly substitutes poll time; issue reproduced |
| PR-04 | State 5 + valid DeliveryDateTime | Pending state and provider event time preserved |
| PR-05 | State 2 + null DeliveryDateTime | Failed classification; timestamp fallback is the same issue |
| PR-06 | State 4 + null DeliveryDateTime | Failed classification; timestamp fallback is the same issue |
| PR-07 | State 6 + null DeliveryDateTime | Failed classification; timestamp fallback is the same issue |
| PR-08 | State 7 + null DeliveryDateTime | Failed classification; timestamp fallback is the same issue |
| PR-09 | Unlisted state 8 | Remains unknown and cannot enter receipt reconciliation |
| PR-10 | Null DeliveryState | Blocked / no receipt reconciliation |

The ten assertions passed as an audit/reference suite: known statuses are preserved, unknown/null states do not become delivered, and the current timestamp-fallback defect is reproducibly identified. This does **not** mean the timestamp behavior is acceptable; PR-02 through PR-08 demonstrate the known defect.

## 6. Minimal future patch, still requiring release approval

1. Poller builder: set `provider_event_at` to the parsed `delivery_time` or null; never use poll time as fallback.
2. Parent Reconciler: for `authenticated_report_lookup` only, permit null `provider_event_at`; preserve it as null/empty in the normalized receipt row rather than substituting `Date.now()`.
3. Keep `receipt_received_at` as platform observation time and persist it in the existing `Receipt_Received_At` field.
4. Keep Queue `Delivered_At` blank when provider event time is absent.
5. Rename/clarify the semantic of `delivery_confirmed` in a separately reviewed compatibility change.
6. Resolve execution-history privacy by disabling manual save or validating an exact-version redaction setting before any live GET; add an execution-record redaction acceptance.
7. Run only synthetic report fixtures through the modified Poller/Reconciler, then verify zero test leftovers. No live report lookup is needed to accept these code changes.

## 7. Non-effects

- No SMS.ir endpoint was called.
- No live report, inbound SMS, customer data, phone number or message text was read.
- No registry/Data Table row was inserted, updated or deleted.
- No n8n node, workflow setting, credential, hard lock or activation state was changed.
- Both workflows remain inactive; report GET nodes remain disabled; report lookup authorization remains false.
- No SMS was sent.

## 8. References

- SMS.ir REST API reference (per-message report response fields and nullable DeliveryDateTime): https://sms.ir/rest-api/
- Project's previous first-party documentation review: `PHASE4_SMSIR_OFFICIAL_PROVIDER_REQUIREMENTS_2026-11-11.md`
- n8n workflow settings type includes distinct `saveManualExecutions`, `saveDataSuccessExecution`, `saveDataErrorExecution` and `redactionPolicy` controls: https://github.com/n8n-io/n8n/blob/master/packages/workflow/src/interfaces.ts
- n8n execution history allows inspection/retry using saved execution data: https://docs.n8n.io/workflows/executions/all-executions/


## 9. Important clarification — execution redaction hides data but does not remove it at rest

The current official n8n documentation states that:
- per-workflow execution-data redaction is available from n8n 2.16.0, and instance-level enforcement from 2.26.0;
- manual and production execution redaction are separate controls;
- redaction replaces node input/output data in the execution viewer/API with a redacted indicator;
- **redaction does not encrypt or change the execution data in the database**; a person with direct database access can still read stored values.

Therefore, for a report response containing Mobile and MessageText:
- On Enterprise only, `redactionPolicy=manual-only` or `all` can limit visibility in the n8n execution viewer, but it does not satisfy data-at-rest minimization. Redaction is not available on Community self-hosted plans.
- Stronger V1 boundary: ensure no manual/saved execution path can call the live report GET. Keep synthetic/manual tests in a separate branch/workflow with no provider I/O. Permit live GET only from the restricted production caller path with success/error execution data configured not to save and no console logging/raw error echo.
- If the deployed exact version supports redaction, enable it as defense-in-depth and test it. Do not claim that it removes raw execution data from the database.
- Verify child and caller executions independently; do not assume that sanitizing the sub-workflow return payload removes the child HTTP node output from the child's execution record.

Official n8n reference: https://docs.n8n.io/deploy/host-n8n/configure-n8n/security/redact-execution-data/ . It states redaction hides execution payloads from the viewer but leaves stored database data unchanged. The report-audit stop gate is therefore primarily about **not saving a live PII-bearing manual execution**, not merely hiding it in the UI.

## 10. Method-specific Verify/Bulk route gate in the Poller — 6/6 PASS

A read-only recheck of `Verify Unique Provider Account and Sender Registration` confirmed:
- Shared account/provider/permission/report-approval/opt-out/effective-period checks run for both methods.
- Bulk requires `Bulk_Eligible=true`, a valid numeric `Provider_Line_Number`, and exact equality with the Attempt's stored line number.
- Verify requires `Pattern_Eligible=true`, a valid provider template ID, no numeric `Provider_Line_Number` in the Attempt, and exact match between the template sender-identity reference and the registered route reference.
- Therefore the Poller does not impose a numeric Bulk line number on Verify. This matches the method-aware request contract.

Six isolated synthetic cases passed 6/6:
1. Verify with no numeric line number and matching route/template identity is accepted.
2. Verify with a Bulk line number is blocked.
3. Verify with mismatched template-route identity is blocked.
4. Bulk with a matching valid numeric line is accepted.
5. Bulk with a different line number is blocked.
6. Verify with `Pattern_Eligible=false` is blocked.

This is a local reference check against the inspected code shape, not a live registry/provider test. No workflow or registry was changed.

## 11. Correction after full trigger-path and version/edition verification (2026-11-19)

The earlier privacy finding is retained as a **future release gate**, but it must not be described as an observed exposure or as a currently reachable manual live-report path.

### Actual trigger-path evidence

Read-only inspection of Poller `2rlMlzo1YZHG0Swq`, its caller Sender Adapter `zYwfMU6WC4HgqDc2`, and the main Phase 4 workflow established:

- Both Poller and Sender Adapter are currently inactive.
- Both Poller HTTP report GET nodes are disabled.
- Both Sender Adapter HTTP POST nodes are disabled.
- Sender Adapter's static hard lock forces `manual_send_authorized=false`.
- Poller's manual trigger `Manual Test — Authenticated Report Receipt Integration` creates a synthetic fixture. The `IF Synthetic Report Receipt Integration Test?` branch sends synthetic tests to a mock response; a non-synthetic request routes through `Hard Lock — Provider Report Lookup Authorization False` and is blocked.
- Poller's live Production report GET path is reachable only from `Execute Workflow Trigger — Authorized Report Poll`, called by the Sender Adapter after its exact accepted Attempt + Message_ID persistence gate.
- Poller settings: `saveManualExecutions=true`, `saveDataSuccessExecution=none`, `saveDataErrorExecution=none`, `saveExecutionProgress=false`.
- Sender Adapter settings also have manual execution saving enabled, success/error saving set to none, and progress false. Its manual send route currently cannot pass the static hard lock.

Therefore **no live report GET or raw provider report PII exposure is currently reachable through the manual synthetic test path**. No live report was fetched in any audit execution.

### Required boundary at future release

1. Keep all manual triggers permanently synthetic-only. Do not add a manual branch from the editor into live report GET or live sender POST.
2. Keep the live report GET reachable only from the restricted production caller after exact persisted Attempt + Message_ID + provider/route approval gates.
3. Retain `saveDataSuccessExecution=none`, `saveDataErrorExecution=none` and `saveExecutionProgress=false` on both live-capable workflows. Any proposed change to these settings requires a privacy re-review.
4. If a future owner-approved one-time personal-device test is initiated manually, its execution path must not save raw destination/body/report payloads. Prefer a dedicated restricted production-style control-plane path or disable manual execution-data saving on the live-capable path and keep synthetic manual tests in a separate harness.
5. Do not depend on n8n execution-data Redaction as the mitigation. The current official n8n documentation states redaction is available only on Enterprise (Cloud and self-hosted); it also hides data at read/display time rather than changing/encrypting underlying DB records. The user's actual n8n edition has not been verified, so this feature is not assumed available.

This refined analysis means the PII issue is **a release invariant to preserve**, not evidence that current live PII has been saved to execution history.

## 12. Additional timestamp and Attempt lifecycle audit

The complete current Receipt Reconciler update mapping was inspected. It contains a third timestamp defect:

- `Update Attempt From Verified Receipt` matches the exact Attempt_ID, Action_Candidate_ID, `Attempt_Status=sent_pending_receipt` and Provider_Message_ID.
- It then writes `Request_Finished_At = $json.receipt_received_at`.
- Sender Adapter had already set Request_Finished_At to the time the provider submission request completed.
- Receipt reconciliation therefore overwrites the original send-request completion timestamp with the later report-observation time, collapsing two different events into one field.

### Required timestamp field ownership

| Field | Meaning | Owner/write point |
|---|---|---|
| `Request_Started_At` | Provider send request started | Sender Adapter only |
| `Request_Finished_At` | Provider send request completed/returned or became ambiguous | Sender Adapter only; receipt reconciler must not overwrite |
| `Provider_Event_At` | Provider-supplied event time (SMS.ir DeliveryDateTime); nullable in authenticated report lookup | Poller → Receipt Reconciler |
| `Receipt_Received_At` | When the platform fetched/processed this receipt snapshot | Poller/Receipt Reconciler; stored in receipt row |
| `Receipt_Reconciled_At` | When queue + Attempt receipt state was reconciled | Receipt Reconciler only |

Required patch for `Update Attempt From Verified Receipt`: remove the `Request_Finished_At` mapping entirely. Continue to write `Receipt_Reconciled_At=$now`; keep `Receipt_Received_At` on the Delivery Receipt row. Do not substitute one timestamp for another.

### Refined nullable event-time contract

- `Build SMS.ir Authenticated Receipt Request` must set `provider_event_at` to a valid provider timestamp or null; it must not substitute current time.
- `Normalize and Validate Provider Delivery Receipt` must allow null `provider_event_at` only when `pollMode===true` and the trusted authenticated-report attestation is complete. Signed callbacks and synthetic signed fixtures retain their existing required-event-time contract unless separately changed.
- The normalized safe receipt object must preserve null; never use `Date.now()` as a fallback for provider event time.
- `Insert Verified Delivery Receipt` may write blank `Provider_Event_At`; it continues to write `Receipt_Received_At` as platform observation time.
- `Update Queue From Verified Receipt` leaves `Delivered_At` blank if the provider did not supply a valid DeliveryDateTime, even where DeliveryState=1.
- Invalid/future timestamps should be preserved as null with a quality marker (e.g. `missing`, `invalid`, `future`), without changing the valid DeliveryState classification.

## 13. Expanded local reference-check results

An isolated timestamp/lifecycle evaluator tested 25 cases (TS-01…TS-25) and a separate four-case Attempt timestamp ownership evaluator tested AF-01…AF-04. **29/29 expected decisions passed**.

Coverage includes:
- State 1 with valid, null, absent and malformed DeliveryDateTime;
- States 2/4/6/7 with null event time remaining failed;
- States 3/5 with null event time remaining pending;
- State 8 remains unknown and is not reconciled;
- null/unmapped delivery states, Message_ID mismatch, HTTP/API failures;
- seconds-vs-milliseconds and implausible future timestamp rejection;
- poll-mode nullable event time vs. signed-callback required event time;
- Receipt_Received_At distinct from Provider_Event_At;
- Queue Delivered_At remains blank without provider event time;
- signed callback timestamp requirement preserved;
- current Attempt update mapping overwrites Request_Finished_At with Receipt_Received_At;
- proposed mapping omits Request_Finished_At and retains Receipt_Reconciled_At independently.

These were isolated reference checks, **not** executions of the current n8n nodes. They specify and verify the intended patch contract; the current n8n defects remain open until the actual node code is changed and the workflow's synthetic integration harness is rerun.
