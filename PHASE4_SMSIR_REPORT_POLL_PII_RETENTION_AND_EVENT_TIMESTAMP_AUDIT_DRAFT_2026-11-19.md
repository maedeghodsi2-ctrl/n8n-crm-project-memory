# Phase 4 — SMS.ir Report Poll PII Retention and Event Timestamp Audit
**Date:** 2026-11-19  
**Status:** READ-ONLY STATIC AUDIT + 23/23 EVENT-TIME + 6/6 ATTEMPT-TIME REFERENCE CHECKS — TWO TIMESTAMP MAPPINGS REQUIRE CORRECTION; MANUAL PII PATH CURRENTLY INACCESSIBLE  
**Scope:** Existing inactive SMS.ir Delivery Report Poller and Provider Receipt Reconciler. No live provider request or data-table mutation.

## 1. Workflows inspected

- Poller: `Phase 4 — SMS.ir Delivery Report Poller and Attempt Correlator (Locked)`, ID `2rlMlzo1YZHG0Swq`.
- Receipt Reconciler: `Phase 4 — Provider Receipt Reconciler (Authenticated + Signed)`, ID `H1yPYnB5CYSSmrNz`.
- Both workflows are inactive.
- Poller's Production and Sandbox GET nodes are disabled.
- Poller's `Hard Lock — Provider Report Lookup Authorization False` keeps report lookup authorization false.
- No report endpoint was called during this audit.

## 2. Finding A — PII persistence is a future release condition; no current manual live-GET route

The SMS.ir per-message report response can include `mobile` (destination phone) and `messageText` (full message body), in addition to message ID, send/line/cost and delivery fields.

The raw HTTP response is produced before `Normalize Authenticated Report Snapshot — Strip PII` removes `mobile` and `messageText`. If a live report response were processed in a saved execution, the raw fields could be included in earlier node data. However, a fresh topology audit traced all existing routes and corrected the initial risk assessment:

- Poller's manual trigger always creates synthetic Attempt/registration/queue fixtures and sets the exact synthetic scenario. It branches to `Build Synthetic Authenticated SMS.ir Report Response`, not the live HTTP GET.
- The non-synthetic Poller sub-workflow trigger passes through `Hard Lock — Provider Report Lookup Authorization False`, which sets `report_lookup_authorized=false`; the following IF blocks the GET branch.
- Poller allows only the Sender Adapter as a caller. Sender Adapter hard-locks `manual_send_authorized=false`, both POST nodes remain disabled, and its Poller call is downstream of a verified accepted provider Attempt.
- Therefore no current manual trigger path reaches a raw live report GET. No PII-bearing report was retrieved in this audit.

Current Poller settings:

| Setting | Current value |
|---|---|
| `saveManualExecutions` | `true` |
| `saveDataSuccessExecution` | `none` |
| `saveDataErrorExecution` | `none` |
| `saveExecutionProgress` | `false` |
| `redactionPolicy` | Not explicitly set |

**Corrected impact:** `saveManualExecutions=true` is not evidence of an active PII exposure while manual runs remain synthetic-only and the non-synthetic path is hard-locked. The earlier wording that a user could currently run a live report GET manually is superseded by this topology finding.

### Future release conditions before any live report GET

- Keep the manual Poller trigger synthetic-only; never route it to a provider GET.
- Preserve `saveDataSuccessExecution=none`, `saveDataErrorExecution=none` and `saveExecutionProgress=false` on both caller and child when live polling is released.
- Keep raw provider Mobile/MessageText out of Code `console.log`, error strings, workflow return values and caller output.
- Verify child and caller execution persistence independently using synthetic secret-marker values before opening the report lock.
- If a future design introduces manual live-GET capability, disable manual execution saving on that path or split live GET into a restricted production-only sub-workflow. Do not rely on redaction as at-rest deletion.
- n8n execution-data redaction is Enterprise-only; it hides data in the viewer/API but leaves the underlying database content unchanged. It is optional defense-in-depth, not the V1 privacy boundary.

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
6. Preserve the current synthetic-only manual path and production no-save/progress settings as release conditions. No manual-save change is required while the current live GET path remains unreachable; prove child/caller persistence with synthetic secret markers before any future release.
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

## 11. Corrected current PII exposure assessment — manual live GET is not reachable

A follow-up control-flow audit traced both Poller triggers and every route to the raw report HTTP nodes, and traced all Sender Adapter triggers to the Poller sub-workflow call.

### Poller's own manual trigger
`Manual Test — Authenticated Report Receipt Integration` begins by creating synthetic attempt, registration and queue fixtures. It then builds `is_synthetic_test=true` with the exact scenario `authenticated_report_receipt_integration`. The `IF Synthetic Report Receipt Integration Test?` node sends this path to `Build Synthetic Authenticated SMS.ir Report Response`, which creates the fixture locally. It does not call either report HTTP node.

### Poller's non-synthetic sub-workflow trigger
The only route to either live GET is through `Execute Workflow Trigger — Authorized Report Poll`. After Attempt and registration validation, non-synthetic input passes through `Hard Lock — Provider Report Lookup Authorization False`, which unconditionally sets `report_lookup_authorized=false`. The next IF requires it to be true, so the execution goes to `Return Fail-Closed Report Poll Result`; the GET nodes are not reached. The Poller is also inactive and both report GET nodes are disabled.

### Sender Adapter caller
Poller's caller allowlist contains only Sender Adapter `zYwfMU6WC4HgqDc2`. That workflow unconditionally sets `manual_send_authorized=false`; the send IF requires true, and both POST nodes are disabled. The Poller call is downstream of a verified accepted Attempt after the POST/response path. No current manual-trigger path passes the hard lock and produces a verified provider-accepted Attempt to call the live Poller branch.

### Correct interpretation of execution settings

Poller and Sender Adapter both have:
- `saveManualExecutions=true`;
- `saveDataSuccessExecution=none`;
- `saveDataErrorExecution=none`;
- `saveExecutionProgress=false`.

Because the manual Poller branch is synthetic-only and the live GET branch is behind the hard lock and restricted caller path, the current `saveManualExecutions=true` setting does **not** establish an active PII exposure. The previous wording that a manual user could currently execute a live report GET was too broad and is superseded by this section.

**Release condition (future):** before any report hard lock or GET node is enabled, preserve the production success/error no-save settings and progress=false on both caller and child, ensure no live GET can be run by a manual trigger, verify child/caller execution persistence using synthetic secret markers, and prohibit `console.log` or raw error echo of provider responses. If a future design introduces a manual live-GET route, disable manual saving for that live-capable path or separate the live request into a restricted production-only sub-workflow. Do not rely on execution-data redaction for at-rest minimization; official n8n docs say redaction is Enterprise-only and hides payloads from viewers but leaves stored DB data unchanged.

This correction is based on read-only workflow topology and settings; no PII-bearing live report response was fetched. It removes the current manual path as an active finding but retains a pre-release safeguard.

## 12. Timestamp fix specification and synthetic reference results — 23/23

The existing timestamp bug remains an active code defect. The recommended patch must be method/source-scoped:

### Poller response normalizer
- If DeliveryDateTime is null, undefined or empty, emit `delivery_time=null` and `delivery_time_status="absent"`.
- If it is a valid positive Unix-seconds integer within the accepted range, emit its ISO value and `delivery_time_status="valid"`.
- If a non-empty value is malformed, negative, zero, unsafe, milliseconds instead of seconds, or cannot form a valid Date, classify it as invalid and block the report snapshot. Do not silently convert it to null.
- Never use `new Date()` as a provider event-time fallback.

### Poller receipt-request builder
- `provider_event_at` is the parsed provider time or null.
- Pass `provider_event_time_status` in the authenticated report attestation.
- `receipt_received_at` remains generated by the platform when it processes the report.
- For normalized delivered state, `Delivered_At` is the provider time or blank; it must not use the observation time.

### Parent Receipt Reconciler
- Identify authenticated report mode using the existing authenticated lookup attestation plus the new `provider_event_time_status`.
- In authenticated report mode only, permit `provider_event_at=null` when `provider_event_time_status="absent"`.
- Require a valid provider timestamp when status is `"valid"`; reject `"invalid"` or mismatched status/value pairs.
- For signed callbacks and other sources, keep the current non-empty, valid provider event-time requirement unless that source contract is separately changed.
- Build canonical `provider_event_at` from the valid supplied timestamp or null; remove the `Date.now()` fallback.
- Preserve `receipt_received_at` as observation time. Existing Receipt insert uses blank for nullable Provider_Event_At; Queue Delivered_At mapping must explicitly use `$json.provider_event_at ?? ""`.

### Local synthetic reference cases
An isolated reference evaluator ran TS-01…TS-23: **23/23 passed**. Coverage includes:
- valid Unix seconds and numeric-string seconds preserved;
- State 1 with absent timestamp remains delivered with null Provider_Event_At and blank Delivered_At;
- pending States 3/5 and failed States 2/4/6/7 retain their status with absent event time;
- State 8 and null DeliveryState block reconciliation;
- malformed, zero, negative and millisecond timestamps are rejected;
- Message_ID mismatch, HTTP error and API-envelope failure block;
- missing provider event time is allowed only for authenticated report lookup, not signed callback;
- missing Receipt_Received_At blocks;
- no mobile/messageText is copied to normalized output;
- automatic retry remains false.

These 23 checks validate a local reference implementation of the proposed semantics. They did not execute n8n nodes, write Data Tables, contact SMS.ir or prove the deployed workflows are fixed.

## 13. Exact code deltas required before implementation

The minimum changes, pending platform-owner/runtime gate approval, are:

1. In `Normalize Authenticated Report Snapshot — Strip PII`, add strict timestamp parsing and `delivery_time_status`; do not use poll time.
2. In `Build SMS.ir Authenticated Receipt Request`, replace the current `eventAt = parsedDeliveryTime || now` with `eventAt = validProviderTime ? isoTime : null`, and add the timestamp status to its attestation.
3. In `Normalize and Validate Provider Delivery Receipt`, remove `provider_event_at` from unconditional required non-empty fields only for authenticated report mode, validate the new status/value pair, and preserve nullable event time. Keep strict timestamp requirement for all other sources.
4. Replace `new Date(Date.parse(d.provider_event_at) || Date.now()).toISOString()` with a valid-time-or-null expression.
5. Keep `receipt_received_at` as platform observation time and set `Delivered_At` to blank when provider event time is absent.
6. Run the existing synthetic Poller→Reconciler acceptance test with injected timestamp-present, timestamp-absent and invalid-timestamp fixtures. Verify cleanup count zero. Do not enable live GET.

No workflow or node was changed as part of this specification.


## 14. Final minimal patch shape — four existing node mappings only

The latest read-only node review expands the timestamp fix to four existing nodes. No new table, field or workflow is needed.

### A. Poller — Build SMS.ir Authenticated Receipt Request

Replace the fallback-to-now behavior with a nullable conversion:
```js
const now = new Date().toISOString();
const parsed = r.delivery_time && Number.isFinite(Date.parse(r.delivery_time))
  ? new Date(Date.parse(r.delivery_time)).toISOString()
  : null;
...
provider_event_at: parsed,
receipt_received_at: now,
```
The Poller normalizer should keep valid `DeliveryDateTime` as ISO; missing/invalid/out-of-range values remain null. The status state mapping is independent of event timestamp availability.

### B. Reconciler — Normalize and Validate Provider Delivery Receipt

- Remove `provider_event_at` from the unconditional required-field loop.
- In `pollMode`, allow null/empty provider event time, but reject a non-empty malformed date.
- Outside `pollMode`, preserve the current signed-callback/synthetic event-time requirement.
- In the normalized `safe` object, set the event time to a valid parsed ISO timestamp or null. Never use `Date.now()`/current time as a fallback for Provider_Event_At.
- Continue setting `receipt_received_at` to platform observation time.

### C. Reconciler — Update Queue From Verified Receipt

Current mapping:
```js
{{ $json.normalized_status === "delivered" ? $json.provider_event_at : "" }}
```
This evaluates to actual `null` (not an empty string) for delivered + missing event time. Replace it with:
```js
{{ $json.normalized_status === "delivered" && $json.provider_event_at ? $json.provider_event_at : "" }}
```
This preserves a real provider event time and explicitly writes blank otherwise.

### D. Reconciler — Update Attempt From Verified Receipt

Remove the `Request_Finished_At` property from the update mapping. Sender Adapter owns the provider request completion timestamp and the receipt reconciliation process must not overwrite it. Retain `Receipt_Reconciled_At=$now` and the existing receipt claim fields.

### QF local checks

QF-01…QF-04 passed 4/4:
- current mapping returns null for delivered + missing event time (the defect);
- proposed mapping writes an empty string;
- a valid provider timestamp is retained;
- a pending/failed state never writes Delivered_At.

Combined intended-patch contract checks: TS 25/25 + AF 4/4 + QF 4/4 = **33/33**. None of these checks executed n8n nodes; actual workflow code and settings remain unchanged.

## 14. Finding D — receipt reconciliation overwrites the original send-request finish timestamp

A read-only comparison of the two existing Attempt update nodes confirms a second timestamp conflation:

- Sender Adapter node `Update Attempt After SMS.ir Provider Response` writes `Request_Started_At` from the send request start and `Request_Finished_At` from the provider-send response completion time.
- Its `Verify Attempt Provider Response Persistence` node then reads both values back and explicitly verifies `Request_Finished_At === request_finished_at`.
- Later, Receipt Reconciler node `Update Attempt From Verified Receipt` writes `Request_Finished_At = receipt_received_at`. This overwrites the earlier send-request completion timestamp with the time the delivery report was observed.

These are different lifecycle events and must remain separate.

### Required correction

- Remove the `Request_Finished_At` assignment from `Update Attempt From Verified Receipt` entirely. Do not replace it with provider event time or receipt observation time.
- Keep `Request_Finished_At` as the time the outbound provider request completed, as originally set and verified by Sender Adapter.
- Use existing `Receipt_Reconciled_At` for when the Attempt was reconciled.
- Use existing receipt-table `Receipt_Received_At` for when the report was received/processed.
- Keep `Provider_Event_At` for the provider-supplied delivery event time only; it may be null for authenticated report lookup when SMS.ir returns DeliveryDateTime null.
- Do not add a new timestamp column; the existing fields already separate these events.

### Local reference checks — 6/6 PASS

AT-01…AT-06 were run against a synthetic Attempt and receipt:
1. original Request_Finished_At remains unchanged;
2. original Request_Started_At remains unchanged;
3. receipt observation time is separate;
4. Receipt_Reconciled_At records reconciliation time;
5. missing Provider_Event_At stays null;
6. terminal Attempt status and reconciliation stage still update.

This is a reference-model check only; it did not execute the Reconciler or mutate any attempt row.

### Combined timestamp acceptance summary

- TS-01…TS-23: 23/23 event-time reference decisions.
- AT-01…AT-06: 6/6 Attempt timestamp-separation reference decisions.
- Combined: **29/29 isolated reference decisions passed**. The deployed n8n workflows still contain the two mapped defects; no workflow patch has been applied.


## 15. Applied node-level timestamp patch and n8n synthetic integration acceptance (2026-11-19)

Platform owner approved the narrowly-scoped correction and synthetic tests. Five operational nodes were updated; no new node, table, field, migration or provider permission was introduced.

### Applied changes

1. Poller Normalize Authenticated Report Snapshot — Strip PII now emits delivery_time_status=valid|absent|invalid. It accepts positive integer Unix-seconds values that form valid dates; it marks null/undefined/empty as absent; it rejects malformed, zero, negative, unsafe or milliseconds-like values and blocks the report snapshot.
2. Poller Build SMS.ir Authenticated Receipt Request emits provider_event_at as an ISO timestamp only for status=valid, explicit null for status=absent, and rejects all other/mismatched states. The attestation includes provider_event_time_status. Poll time is never used as provider event time.
3. Receipt Reconciler Normalize and Validate Provider Delivery Receipt allows null only for a fully correlated authenticated report lookup with provider_event_time_status=absent. For valid, it requires a valid timestamp. Other sources, including signed callbacks, still require a valid provider event time. Date.now() is no longer a fallback for Provider_Event_At.
4. Receipt Reconciler Update Queue From Verified Receipt now writes Delivered_At only when normalized status is delivered and a valid provider event time exists; otherwise it writes an empty string.
5. Receipt Reconciler Update Attempt From Verified Receipt no longer assigns Request_Finished_At; it preserves sender-owned request lifecycle time and uses existing Receipt_Reconciled_At for reconciliation.

One existing test-only Poller verifier was adjusted so an intentionally blocked invalid-timestamp fixture is treated as an expected fail-closed result, rather than the prior test harness error that assumed every fixture takes the successful reconciliation route.

### Focused test results

- U01…U11 local reference checks: 11/11 PASS. Coverage includes valid Unix seconds, absent/null semantics, callback strictness, malformed/zero/negative/milliseconds rejection, invalid-status rejection, Queue Delivered_At mapping and Attempt timestamp ownership.
- Poller→Reconciler n8n integration with valid timestamp: execution 5132, PASS. Receipt persistence, Queue and Attempt reconciliation verified; cleanup zero.
- Poller→Reconciler n8n integration with absent timestamp: execution 5134, PASS. Provider_Event_At stayed null, Delivered_At was blank, Request_Finished_At remained unchanged, Receipt_Reconciled_At remained separate; cleanup zero.
- Poller negative-path integration with milliseconds timestamp: execution 5137, PASS. Snapshot blocked with provider_delivery_time_invalid; Reconciler was not called, queue and Attempt were not mutated; cleanup zero.
- Total focused acceptance: 14/14.

The intermediate execution 5136 did block the invalid timestamp and completed cleanup, but the prior test verifier dereferenced the success-only Poll Result node and caused the test execution to report an error. The test-only verifier was updated, then execution 5137 passed. No fixture rows remained after 5136 or 5137.

### Safety and release state

- Both Poller and Receipt Reconciler remain inactive.
- Sender Adapter remains inactive; sender POST nodes remain disabled; Poller Sandbox/Production GET nodes remain disabled; hard locks remain closed.
- Synthetic runs used pinned response fixtures only; no SMS.ir provider API call, live report lookup or SMS send occurred.
- No raw phone/message data was present or exposed. Production success/error execution data save remains none and progress save remains false. Manual runs remain synthetic-only.
- No DataTable schema, migration, credential, registry configuration, permission or customer/business record was changed. All per-run synthetic Attempt, sender registration and Queue fixtures were cleaned to zero; Reconciler receipt/action/Attempt/manual-recovery cleanup verified zero.

The timestamp patch is complete for the inactive synthetic path. These tests do not prove provider line/template approval, real SMS delivery, or permission to open Production GET/POST. Do not rerun this suite unless relevant code changes.
