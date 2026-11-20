# Phase 4 — One-Time Personal Device Smoke-Test Authorization and Delivery Contract
**Date:** 2026-11-18  
**Status:** DESIGN / SYNTHETIC REFERENCE CHECK PASSED — NO LIVE SEND AUTHORIZED  
**Decision:** DEC-26  
**Purpose:** Safely prepare one real Production SMS test to the operator's own device after all provider, line, template, consent and one-time authorization gates pass.

## 1. Current operational evidence

A new inactive manual-only workflow was created and successfully executed:

- Workflow: `SMS.ir — Production Preflight (Read Only, No Inbound)`
- Workflow ID: `oKNd6uVsOgo0wkjB`
- Execution ID: `5114`
- Current workflow status: inactive; it has not been published or activated.
- `GET /v1/credit`: HTTP 200, provider API status 1, credit field returned as numeric 10.
- `GET /v1/line`: HTTP 200, provider API status 1, one line returned.
- The exact line number is intentionally omitted from this design record.
- The preflight made no POST request, read no inbound messages, wrote no provider/DB state and sent no SMS.

The returned credit value is not interpreted as a currency, unit price or proof that one SMS is affordable. The provider's applicable one-message cost/plan must be independently established before a real send.

Current internal registry counts:
- `Phase4_Outbound_Line_Registry`: 0 rows.
- `Phase4_Message_Template_Registry`: 0 rows.

Therefore API reachability is proven, but no outbound line or message template is currently internally registered/approved for Phase 4. A line returned by `GET /line` is not automatically eligible for Bulk, Pattern/Verify, or any other provider method.

## 2. Non-negotiable one-time test boundary

The first live test, if eventually authorized, is one personal-device connectivity test only:

- One recipient, one exact message, one provider method, one method-specific approved route (Verify service-route/template binding OR Bulk numeric sender line), one approved policy and one durable Attempt.
- Production is required for actual handset delivery. Sandbox acceptance is simulation only and is never delivery proof.
- No bulk recipient list, broadcast, marketing, follow-up sequence, scheduled send, retry, fallback channel, alternate sender line or second message.
- No inbound receive endpoint is called as part of this test.
- No customer contact data is used; only the operator's explicitly confirmed personal destination.
- The test message must be clearly identified as a one-time test. It must not invite an opt-in, imply ongoing consent, promise future contact or carry a commercial offer.
- This authorization is not a continuing subscription/marketing consent and cannot be reused for future messages.

## 3. Explicit just-in-time approval

A prior general request to test SMS, a provider preflight success, an owner questionnaire approval or a generic workflow flag is not sufficient to dispatch.

Before any real POST, the operator must receive a final preview showing:
1. The exact destination (visible to the operator for confirmation, masked in logs).
2. The exact message text, character count and encoding/segment count.
3. The exact SMS.ir environment and provider account.
4. The exact provider route and method: for Verify, the approved service-route/template binding; for single-recipient Bulk, the exact registered numeric sender line.
5. The exact approved template key/version/provider template reference for Verify; for Bulk, confirm that no template is used.
6. The estimated one-message charge and the maximum allowed charge.
7. The exact purpose: one-time personal-device connectivity test.
8. The warning that provider acceptance is not proof of handset delivery.

The operator must then explicitly approve that exact preview in the current interaction. Any change to recipient, text, route/line reference, method, provider template, cost, environment or timing invalidates the approval and requires a new preview and approval.

The user's current "continue" instruction authorizes continued design and diagnostics only; it does not authorize a live SMS send.

## 4. One-time authorization envelope

The authorization is an ephemeral capability bound to one Attempt, not a reusable permission flag. Minimum logical attributes:

| Attribute | Rule |
|---|---|
| `Authorization_ID` | Unique, unpredictable identifier |
| `Status` | `APPROVED` then atomically `RESERVED` then terminal `CONSUMED` / `UNKNOWN` / `REJECTED` |
| `Owner_Approval_Reference` | Reference to the exact final approval and preview |
| `Provider_Name` / `Environment` | SMS.ir / Production only |
| `Provider_Account_Reference` | Exact internally verified account registration |
| `Recipient_Reference` | Protected reference to the exact one-time owner-device destination; never a customer list or raw phone number in audit logs |
| `Message_Fingerprint` | Fingerprint of exact approved message bytes; changed text invalidates approval |
| `Provider_Route_Reference` | Exact method-specific route/policy evidence; required for Verify service-route approval and for Bulk line authorization |
| `Sender_Line_Reference` | For Bulk: exact enabled numeric sender-line registry record matching the request `lineNumber`; for Verify: may be null because Verify has no numeric lineNumber body field; never substitute an arbitrary line |
| `Template_Key` / version | For Verify: exact enabled, verified, approved and effective provider template; for Bulk: null/not applicable |
| `Provider_Method` | Exactly `verify` or `bulk_single`; Verify is template/service-route based, Bulk is explicit-line/free-text; never inferred |
| `Owner_Test_Authorization_ID` | One-time platform-owner approval bound to the exact preview and destination |
| `Recipient_Ownership_Evidence_Reference` | Evidence reference that the destination belongs to the operator |
| `Customer_Consent_Record_ID` | Not used for this test; do not create a customer permission row |
| `Max_Messages` | Exactly 1 |
| `Max_Attempts` | Exactly 1 |
| `Automatic_Retry` | FALSE |
| `Fallback_Allowed` | FALSE |
| `Issued_At` / `Expires_At` | Short validity window; target maximum 10 minutes after final approval |
| `Idempotency_Key` | Unique and bound to Authorization_ID + exact Attempt |
| `Attempt_ID` | Durable Attempt created before dispatch |
| `Consumed_At` | Recorded when the one-time reservation is consumed |

Do not persist raw API credentials, authorization secrets, the full phone number in execution logs, or duplicate copies of the message body in audit tables. The actual provider request necessarily receives the destination and exact message only at dispatch; execution-data retention and node output must be configured to avoid retaining those values.

## 5. Atomic reservation and duplicate-send protection

A one-time approval must not be implemented as a simple "read row, then insert row" sequence. Two concurrent executions could both observe an unused approval.

Required behavior:
- Atomically reserve/consume the authorization with a compare-and-set/unique durable key before provider I/O.
- Persist exactly one Attempt with the exact recipient reference, message fingerprint, method-specific provider route (Verify service-route/template or Bulk numeric line), template where applicable, environment and idempotency key before POST.
- The sender may proceed only after the durable Attempt and reservation are verified.
- A second execution using the same Authorization_ID or idempotency key is blocked.
- If the platform cannot prove atomic single-use reservation and duplicate exclusion, the live send remains blocked. Do not create a separate registry or claim atomicity without evidence.
- Existing queue/Attempt machinery may be reused only after its unique-key and atomic claim behavior is independently demonstrated. An ordinary n8n Data Table lookup alone is not proof of atomicity.

## 6. Pre-send gates

Every gate is mandatory and fails closed:

1. Exact final owner approval is current and bound to the preview.
2. Authorization is unexpired and unused.
3. Recipient reference resolves to exactly one destination and its ownership evidence identifies the operator's own device.
4. The operator approves the exact one-time preview. This is a platform-owner test approval, not a customer contact-consent record. Do not create or borrow a Phase4_Contact_Permissions row for this test. Any applicable provider/account restriction still blocks dispatch.
5. The method-specific route is approved: for Bulk, one outbound line row exists for the exact SMS.ir Production account, matches a current `GET /v1/line` result and is enabled/verified/effective for this purpose; for Verify, verified provider service-route evidence and a panel-approved template binding exist. Do not require a numeric lineNumber in the Verify request.
6. Provider plan and method eligibility are independently evidenced.
7. For Verify only, one template row exists and is active, verified, provider-approved, effective and unexpired; its exact provider template ID, parameter schema, channel, locale, purpose and route scope match. For Bulk, no template row is required by that endpoint; the exact text and line/purpose approval are required.
8. Message policy and opt-out policy references are verified and applicable to this exact content/purpose.
9. The exact one-message cost and maximum permitted charge are known and within the configured cap. The numeric credit response alone does not satisfy this gate.
10. The exact preview was shown and matches the stored message fingerprint, recipient reference, method-specific provider route (Verify template/service route or Bulk numeric line), template where applicable, and method.
11. The atomic one-time reservation is proven and the durable Attempt is persisted.
12. No other blocking rule, consent state, provider restriction or rate limit applies.

The current registry row counts (zero outbound-line rows and zero template rows) mean the method-specific route/template evidence is not yet established. A numeric line returned by `GET /v1/line` is relevant to Bulk; it is not a `lineNumber` parameter for Verify. No live recipient permission for this test has been established, and no exact recipient has been supplied. Do not bypass these conditions.

## 7. Dispatch outcome state machine

A successful HTTP response is not a delivery confirmation.

| Provider result | Internal state | Retry |
|---|---|---|
| HTTP/API accepted + correlatable Message_ID | `provider_accepted_pending_receipt` | No |
| Provider rejected | `provider_rejected` | No automatic retry |
| Timeout/network break after POST may have reached provider | `send_outcome_unknown` | Never retry automatically |
| Accepted but no Message_ID | `accepted_unreconciled_block` | No |
| Sandbox accepted | `sandbox_simulation_accepted_not_delivered` | Not applicable |

For an unknown outcome, do not send again. Reconcile by the exact Attempt and any available provider Message_ID; if no safe correlation exists, keep the result unknown and require operator review. Never treat a timeout as proof that no SMS was sent.

## 8. Delivery evidence semantics

Keep these states separate:

- `provider_accepted`: provider API accepted the request.
- `provider_reported_delivered`: authenticated report lookup returned a recognized delivered state matched to the exact Attempt, Message_ID, registered account and verified mapping.
- `provider_reported_failed`: the matched provider report reports failure.
- `provider_reported_pending`: the matched provider report reports a pending state.
- `delivery_unknown`: missing/mismatched/unmapped/stale report, no Message_ID, inaccessible report endpoint or ambiguous provider response.
- `operator_confirmed_device_received`: the operator separately confirms the message appeared on their handset.

A provider's authenticated GET is not necessarily a cryptographic signature. Do not set `signature_verified=true` unless a separate signature-validation mechanism actually proves it. Do not equate provider-reported delivery with handset display. Sandbox never produces a real delivery receipt.

## 9. Local synthetic reference-check

An isolated local evaluator was run against 36 synthetic cases. **36/36 expected decisions passed**.

### Pre-send authorization: 28 cases

| ID | Case | Expected |
|---|---|---|
| OT-01 | Fully valid one-time authorization | Allow to dispatch gate only |
| OT-02 | Missing/current owner approval absent | Block |
| OT-03 | Exact message missing | Block |
| OT-04 | Text changed after preview | Block |
| OT-05 | Recipient changed after preview | Block |
| OT-06 | Recipient ownership not verified | Block |
| OT-07 | Consent unknown | Block |
| OT-08 | Consent expired | Block |
| OT-09 | Opt-out active | Block |
| OT-10 | Sender line unverified | Block |
| OT-11 | Line not eligible for selected method | Block |
| OT-12 | Template not approved | Block |
| OT-13 | Template expired | Block |
| OT-14 | Provider plan not approved | Block |
| OT-15 | One-message cost unknown | Block |
| OT-16 | Atomic reservation not proven | Block |
| OT-17 | Authorization already consumed | Block |
| OT-18 | Prior Attempt exists | Block |
| OT-19 | Environment is Sandbox | Block for real handset test |
| OT-20 | More than one recipient | Block |
| OT-21 | More than one message allowed | Block |
| OT-22 | Automatic retry enabled | Block |
| OT-23 | Fallback allowed | Block |
| OT-24 | Authorization expired | Block |
| OT-25 | Attempt not durably persisted before POST | Block |
| OT-26 | Exact preview not shown | Block |
| OT-27 | Sender line reference changed | Block |
| OT-28 | Provider method changed | Block |

### Provider outcome + delivery semantics: 8 cases

| ID | Case | Expected |
|---|---|---|
| OS-01 | HTTP 200/API success + Message_ID | Provider accepted; receipt pending |
| OS-02 | Timeout/network failure | Outcome unknown; no retry |
| OS-03 | Accepted but no Message_ID | Unreconciled block; no retry |
| OS-04 | Explicit provider rejection | Rejected; no automatic retry |
| DR-01 | Sandbox response | No delivery receipt |
| DR-02 | Matched authenticated report + verified mapping says delivered | Provider-reported delivered, not device-confirmed |
| DR-03 | Report does not match exact Attempt | Unknown |
| DR-04 | Delivery-state mapping unverified | Unknown |

These are local reference-rule tests only. They did not call SMS.ir, send any SMS, read any contact/customer data, run an n8n dispatch node, or prove the deployed queue/Attempt database provides atomic reservation.

## 10. Current stop/go result

- Production API authentication and read access: **PASS** (workflow `oKNd6uVsOgo0wkjB`, execution `5114`).
- Credit endpoint: **PASS**; returned raw numeric value 10. Its account-specific unit/meaning is unverified; do not treat it as a monetary amount or a confirmed SMS count.
- Production line endpoint: **PASS**; one numeric line returned, exact identity omitted. This may be a Bulk route candidate only after method/purpose verification; it is not required as a numeric body field for Verify.
- Internal verified outbound line registration: **BLOCKED** (0 rows).
- Internal approved message template registration: **BLOCKED** (0 rows).
- Exact one-message price/cost cap: **NOT VERIFIED**.
- Personal recipient and one-off permission evidence: **NOT ESTABLISHED**.
- Atomic one-time reservation: **NOT PROVEN**.
- Sender POST nodes: **DISABLED**.
- Manual send authorization: **FALSE**.
- Actual SMS sent: **NO**.

**Conclusion:** account connectivity works, but the first personal-device Production test is not yet safe or eligible to send. The next work is to establish which route is eligible for this exact test: Verify needs a panel template + service-route/content-purpose evidence; Bulk needs an approved numeric line + free-text content-purpose evidence. Then prove the one-time Attempt reservation. Only after those gates can the exact recipient and message preview be requested and the single-send approval collected.

## 11. Explicit non-effects

No line/template/permission registry row was inserted or changed. No customer or inbound message data was read. No outbound POST occurred. No delivery report was requested. No SMS was sent. No send node was enabled; no workflow was activated or published. No DB schema, role, permission, source binding, credential secret, Qdrant, or Google Sheet was changed.

## 12. Read-only audit of the existing Sender Adapter — atomicity gap confirmed

Workflow `Phase 4 — SMS.ir Outbound Sender Adapter (Locked)`, ID `zYwfMU6WC4HgqDc2`, was inspected read-only.

Observed implementation:
- `Validate Outbound Attempt, Consent and Provider Contract` requires input booleans `claim_verified=true`, `dispatch_authorized=true`, `attempt_persisted=true` and `attempt_status=prepared_before_send`. It validates the supplied state; it does not itself atomically reserve a single-use authorization.
- `Hard Lock — Send Authorization Forced False` unconditionally sets `manual_send_authorized=false`.
- `IF Contract Valid and Static Send Lock Open?` requires both `contract_valid=true` and `manual_send_authorized=true`. With the hard-lock node in place, the production and sandbox POST branches remain unreachable.
- The parent Attempt static-lock path conditionally updates the matching `Phase4_Message_Attempts` row using Attempt_ID + Business_ID + Action_Candidate_ID + Claim_Token + `Attempt_Status=prepared_before_send`, then reads it back as `blocked_before_send`. This verifies exact no-send finalization; it is not evidence of an atomic one-time authorization reservation.
- The synthetic parent Attempt harness inserts one synthetic row and checks the later blocked status. It does not execute two simultaneous claims, race two inserts with the same idempotency key, or prove a unique constraint/compare-and-set across concurrent workers.
- No workflow node or send-lock setting was changed during this audit.

### Required implementation gap before any live send

The existing `claim_verified` and `attempt_persisted` inputs must not be treated as atomicity proof. Before one-time send is considered eligible, an approved implementation must demonstrate:
1. Two simultaneous executions racing for the same Authorization_ID result in exactly one successful reservation.
2. A second request with the same Authorization_ID/idempotency key is blocked before provider I/O.
3. The durable Attempt is bound to the exact preview fingerprint, recipient reference, method-specific provider route (Verify service-route/template or Bulk numeric line), template where applicable, method and environment.
4. The reservation and Attempt state are durable before the provider POST branch can run.
5. An uncertain provider timeout becomes `send_outcome_unknown` and cannot trigger automatic replay.
6. The static hard lock remains closed until a separate owner-approved guarded-dispatch implementation is reviewed and synthetically accepted.

Do not implement this by inserting a new Data Table row after a non-atomic lookup. Reuse an existing atomic DB claim/unique-key capability only if its behavior is actually demonstrated. The known queue/claim concurrency guarantee is not yet proven, so the blocker remains open.

### Additional local guard checks

The reference evaluator already verifies that `atomic_reservation_available=false`, an already-consumed Authorization_ID, an existing Attempt, an unpersisted Attempt or a changed claim/line/method all block dispatch. Those are policy checks only; they do not prove the current deployment performs atomic reservation.

## 13. Evidence from two dispatch-claim executions — conditional replay only (2026-11-19)

A single fully synthetic queue row was inserted into `Phase4_Followup_Action_Queue` using the pre-existing concurrent-claim test branch. No actual recipient or message was present; `Delivery_Status=not_sent`.

Two manual executions of the existing main-workflow test triggers were launched:

| Execution | Contender | Workflow interval (UTC) |
|---|---|---|
| `5127` | Owner A | 18:15:28.362–18:15:35.413 |
| `5128` | Owner B | 18:15:32.809–18:15:35.973 |

The workflow executions overlapped, but the actual Data Table update nodes did **not** overlap:
- Owner A claim update: began 18:15:30.664Z, ran 2,969 ms and ended 18:15:33.633Z; its update output contained one row and the stored token was `P4-CLAIM-RACE-A::20261103-01`.
- Owner B claim update: began 18:15:34.279Z, 646 ms after A's update completed; ran 235 ms and returned zero updated rows. Its readback saw Owner A's token and `Action_Status=dispatch_claimed`.
- Both per-execution readback checks returned `readback_valid`; A was the persisted owner, B was not.

Cleanup execution `5129` succeeded. Its readback found zero rows, and an independent exact-filter query also returned **0 rows**. The test left no synthetic fixture behind. `Delivery_Status` remained `not_sent`; no Attempt was dispatched, no sender branch was called and no SMS was sent.

### What this proves
- The existing filtered Data Table update blocks a second **sequential replay** after the row has left `queued_pending_scheduler`.
- The losing execution does not overwrite the winner's token and can observe the already-claimed row.

### What this does not prove
- The two actual update operations did not overlap, so this is **not a concurrent database race test**.
- The test-only `Claim Shared Synthetic Row — Conditional Update` uses additional Business_ID/source filters; the live `Claim Live Follow-up Action (Conditional)` has its own exact mapping and must still be validated against this result.
- The test's per-execution readback validator accepts either valid contender token and does not itself assert one global winner across a synchronized pair.
- This queue claim does not atomically consume the separate one-time owner authorization bound to the exact recipient, message fingerprint, line, template and method.

**Status:** sequential claim replay = verified in this bounded synthetic run; true simultaneous-UPDATE behavior = **OPEN / NOT PROVEN**; one-time authorization consumption = **OPEN / NOT IMPLEMENTED**. The hard send lock remains untouched and all POST nodes remain disabled.

### Required next concurrency proof
Run two independent executions against the same synthetic row with both Data Table update nodes synchronized at a common barrier so their update windows demonstrably overlap. The aggregate assertion must prove exactly one update returned one row, exactly one token persisted, the loser returned zero updated rows, the loser did not modify or release the winner's lease, and delivery stayed `not_sent`. If exact synchronization cannot be achieved in the n8n Data Table path, use the approved disposable PostgreSQL path and test the canonical conditional/locking primitive there; do not infer production atomicity from sequential readback.

## 14. Compatibility with the shared PostgreSQL Outbox — reuse boundaries

The user-approved shared Phase 1/Phase 4 architecture establishes one canonical customer-response Outbox. Its physical SQL/API draft provides stronger primitives than the legacy Phase 4 Data Table queue, but it is still an unexecuted implementation candidate.

### What the canonical draft already specifies

- `outbound_outbox` has scoped uniqueness on `(business_id, channel, channel_account_id, send_idempotency_key)` and one intent per `response_result_id`.
- `create_outbound_intent(response_result_id, send_idempotency_key)` accepts only the persisted Guard-approved response result. It obtains the destination from the trusted conversation endpoint and the exact body from the persisted approved response payload; it does not accept an arbitrary caller-supplied phone number or replacement body.
- Intent creation uses transaction-scoped advisory locks for the response result and send idempotency key, checks existing intents and records changed-key/content conflicts instead of overwriting.
- `claim_outbound_intent(business_id, channel, channel_account_id, worker_id)` checks the enabled/verified provider account and current identity, then performs one conditional update: only a row still in `send_status='pending'` can transition to `attempting`; the same update increments `attempt_count` and records worker/attempt timestamps before provider I/O.
- `mark_stale_outbound_attempts_unknown` uses `FOR UPDATE SKIP LOCKED` and changes stale `attempting` rows to `unknown`; it does not requeue or automatically resend.
- Provider outcome is reconciled against the exact Outbox row under row lock; provider acceptance, rejection and unknown remain distinct. Delivery/read receipt evidence is separately scoped and idempotent.

### Why this cannot simply carry the personal-device smoke test

The normal Outbox intentionally requires a Guard-approved customer response tied to a real accepted conversation batch and verified identity. It intentionally derives both destination and content from that trusted result. A manually chosen personal phone number and a one-off diagnostic text have no legitimate `response_result_id`, accepted batch or customer identity in this project.

Do **not** create a fake customer, fake inbound message, fake Guard result or synthetic business conversation merely to get a personal test message through the normal Outbox. Do not loosen `create_outbound_intent` to accept arbitrary destination/body. That would break the canonical trust boundary.

Therefore:
- Reuse the shared Outbox for future real customer-facing Phase 4 messages after its migration, API, provider adapter and release gates are approved.
- Treat the operator's one-time device smoke test as a separate platform-administration capability. Its exact actor authorization, ephemeral/single-use token, destination confirmation, one-message cap, approval audit, retention and provider method must be explicitly designed and approved in the platform control-plane packet before any implementation.
- Do not automatically create a new table, endpoint, role or Data Table for that capability now. First check whether the approved control-plane authorization/audit mechanism can represent it. If not, record a separate owner decision for the minimum additive capability.

## 15. Static review of the canonical Outbox source — 15/15 structural checks

A read-only source-level checker reviewed Migration 001 schema, Migration 002 functions and the API contract. **15/15 expected structural assertions passed**, including:
1. scoped send idempotency unique constraint;
2. one intent per response result;
3. Guard-approved response requirement;
4. trusted conversation-derived recipient;
5. stored Guard-result-derived message body;
6. response/send-key advisory locks;
7. enabled + verified account requirement;
8. current verified-identity recheck;
9. conditional `pending → attempting` update with attempt_count increment;
10. stale-claim row locking with `FOR UPDATE SKIP LOCKED`;
11. stale-attempt transition to `unknown`;
12. accepted/rejected/unknown outcome enum;
13. provider-outcome row locking;
14. account-scoped receipt idempotency;
15. explicit no-network/no-provider-I/O responsibility for SQL functions.

This proves only that the expected constructs exist in the fetched source. It is **not** SQL parser/server execution, transaction isolation proof, a two-session concurrency test, a role/grant test or deployed-runtime evidence. Migrations 001/002 remain unexecuted on live `crm_state` and their physical release remains owner-gated.

## 16. Required canonical Outbox two-session acceptance before provider release

After the platform-owner package/migration gates permit a disposable PostgreSQL 17 target, add/run these focused cases without calling SMS.ir:

| Case | Two-session scenario | Required result |
|---|---|---|
| OBR-01 | Two workers claim the same single pending intent after a synchronized barrier | Exactly one returns `attempting`; the other returns `no_pending_intent`; one row, one winner, attempt_count=1 |
| OBR-02 | Same worker or another worker replays the same claim after winner commits | No second `attempting` transition and no second provider-eligible payload |
| OBR-03 | Two concurrent intent creators use the same response result and send key/content | One intent; other returns `duplicate_noop`; no duplicate row |
| OBR-04 | Concurrent creator reuses the same send key with a changed response/destination | One original intent remains; conflicting proposal is recorded/review-required |
| OBR-05 | Sender dies after claim, before a definitive provider response | Sweeper changes `attempting → unknown`; row never becomes claimable again automatically |
| OBR-06 | Receipt arrives before provider acceptance | Receipt is `pending_link`; exact provider message ID later links it without inventing a second send |

For OBR-01, preserve both session start/barrier/update/commit timestamps and the exact returned outcomes. A single SQL transaction smoke script that calls the function twice sequentially cannot prove a concurrent race. Do not invoke a provider endpoint in these tests.

### Current decision boundary

The 15/15 structural review is complete. OBR-01…OBR-06 are **defined but not run**. No PostgreSQL connection, SQL apply, role/grant, migration, n8n workflow, provider request, Data Table or customer record was touched during this source review.

## 17. DEC-27 correction — SMS.ir method-specific line routing and account evidence (2026-11-19)

This section supersedes any earlier wording in this contract that implies every SMS.ir method must carry a numeric `lineNumber` in the request or that a numeric line returned by `GET /v1/line` is sufficient for Verify.

### Verify method
- Canonical method: `POST /v1/send/verify`.
- Request fields: `mobile`, numeric `templateId`, and named `parameters`.
- There is no `lineNumber` field in the Verify body.
- SMS.ir's own OTP feature page states that Verify uses templates and service lines; SMS.ir's first-party SDK also exposes `sendVerifyCode(mobile, templateId, parameters)` separately from line-based `sendBulk(..., customLineNumber?)`.
- Therefore, the internal Outbound Line Registry reference for Verify must attest the approved service route, audience and content purpose. It must not be copied into the Verify request as a numeric line number.
- A valid panel template does not, by itself, prove that the test content and personal destination fall within the provider-approved purpose/scope.

### Single-recipient Bulk method
- Canonical method: `POST /v1/send/bulk`.
- Request requires numeric `lineNumber`, message text and a mobiles array.
- For the personal smoke test, the array must contain exactly one destination; scheduling, multi-recipient bulk and retries remain disabled.
- The numeric line must be both returned by a current `GET /v1/line` and independently verified/registered for the selected content purpose. GET line availability alone does not prove message-policy approval.

### Method selection
- The only allowed candidate methods for the personal smoke test are `verify` and `bulk_single`.
- Choose Verify only when the exact provider template, parameter schema, plan entitlement and service-route/content-purpose approval are evidenced.
- Choose Bulk only when the exact numeric line, line class, content purpose, plan entitlement and exact free-text preview are evidenced.
- Do not call the legacy URL method, do not switch methods automatically after an error, and do not infer that a provider line has the same meaning across both methods.
- The actual account currently has zero internal outbound-line registry rows and zero template registry rows; neither method is eligible yet.

### Credit and report clarification
- The previous Production GET returned `data=10`. Keep it as a raw numeric provider value with semantics unverified for this account. An independent guide suggests it may represent remaining SMS count, but that guide is unofficial; this does not override the account-specific panel/provider evidence.
- An accepted response must contain a correlatable Message_ID. The returned `cost` is post-acceptance charge evidence, not a pre-send cost guarantee.
- Provider-reported delivery remains distinct from owner-confirmed handset receipt; null/unmapped status never means delivered.

### Synthetic method-aware check
A local evaluator checked method-specific Verify/Bulk request shapes, exact template parameters, required service-route evidence, explicit Bulk line validation, single-recipient restriction, provider error/cost/message-ID semantics, timeout/no-retry, and delivery-state interpretation. **22/22 expected decisions passed.** These were isolated reference checks only, not live SMS.ir calls or n8n integration tests.

References:
- SMS.ir official OTP feature page: https://sms.ir/feature/پیامک-otp/
- SMS.ir first-party TypeScript SDK: https://github.com/IPeCompany/SmsPanelV2.TypeScript
- SMS.ir first-party Laravel SDK send-method reference: https://github.com/IPeCompany/SmsPanelV2.Laravel/blob/main/Send.md
- Official REST API reference: https://sms.ir/rest-api/ (could not be fetched in this recheck; the project's earlier direct review remains recorded in `PHASE4_SMSIR_OFFICIAL_PROVIDER_REQUIREMENTS_2026-11-11.md`)

No provider API, report endpoint, registry, workflow, database, credential, permission, or sender POST node was changed or called by this correction.

## 18. Owner-device test approval is separate from customer permission (2026-11-19)

For this personal connectivity test:
- Confirm that the destination belongs to the operator.
- Require one-time approval of the exact destination, message, provider method, route/template and cost cap.
- Record this as a platform-owner test authorization.
- Do not insert, borrow or fabricate a customer permission record in Phase4_Contact_Permissions for the operator's own device.
- Provider account/service-route/content-purpose restrictions remain separate gates and still apply.
- A general instruction to continue design is not approval of a specific message preview.

An isolated reference check covered four cases: missing ownership confirmation blocks; exact one-time owner approval is accepted only as one gate; customer permission is not used as a substitute; no customer permission row is created. Result: 4/4. No provider or workflow was called or changed.
