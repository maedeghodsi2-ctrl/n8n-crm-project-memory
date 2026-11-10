# Phase 4 — SMS.ir Live Receive Probe and Inbound Command Acceptance (2026-11-09)

## Executive status

**Inbound API access: PARTIAL PASS. Inbound command contract: PASS (25/25 synthetic assertions). Production inbound processing: NOT READY.**

The Production credential successfully called both receive endpoints tested by the Phase 4 diagnostic workflow:

| Endpoint | HTTP | SMS.ir API status | Returned records | Result |
|---|---:|---:|---:|---|
| `GET /v1/receive/latest?count=1` | 200 | 1 | 0 | Authenticated endpoint access |
| `GET /v1/receive/live?pageNumber=1&pageSize=1` | 200 | 1 | 0 | Authenticated endpoint access |

The empty results mean there was no incoming SMS record to inspect at probe time. These are endpoint-access tests only; they do not prove that the account's listed sender line is provisioned to receive handset replies.

No SMS was sent. No provider POST was made. No workflow was activated or published.

## 1. Current n8n state

### Production diagnostic workflow

- Name: `SMS.ir — Production Read-only Diagnostics`
- ID: `krrvAmVY8jPOThVa`
- Version: `91487545-db09-4bed-af39-a3c5eb9fc18c`
- Nodes: 11
- Active: `false`
- Production credential: `SMS.ir API Production` (ID `DrCLVAK24iMwUJjM`)
- Manual execution data: not saved
- Success/error execution data: not saved
- Execution progress: not saved

The workflow now includes GET-only branches for credit, sender lines, latest receives (count 1), and live receives (page 1, size 1). The incoming branches remove message body and phone fields before recording diagnostics.

### Diagnostic evidence table

- Name: `Phase4_SMSir_Provider_Diagnostic_Evidence`
- ID: `mdrSNRDM4dHfZjMg`

Verified evidence:
- Latest receives was successfully called twice: HTTP 200 / API status 1 / 0 records.
- Live receives was successfully called: HTTP 200 / API status 1 / 0 records.
- Evidence rows store only endpoint, API/HTTP status, record count, observed field names when present, timestamp and non-exposure flags.
- `Message_Content_Exposed=false` and `Phone_Numbers_Exposed=false` for all probes.

No raw incoming message or phone number was recorded.

## 2. Receive API semantics and unresolved model discrepancy

Sources reviewed:
- SMS.ir-maintained .NET client: https://github.com/IPeCompany/SmsPanelV2.DotNet
- .NET receive route definitions: https://github.com/IPeCompany/SmsPanelV2.DotNetFramework/blob/main/IPE.SmsIrClient/Routes/ReceiveRoutes.cs
- .NET received-message model: https://github.com/IPeCompany/SmsPanelV2.DotNetFramework/blob/main/IPE.SmsIrClient/Models/Results/ReceivedMessageResult.cs
- Independent API guide (explicitly non-official): https://github.com/marsxx2/sms-ir-api/blob/main/docs/smsir-full.md
- Independent Go client documentation: https://pkg.go.dev/github.com/darinehgroup/sms-ir-sdk-go

The public SDKs expose these routes:
- Latest: `receive/latest?count=...`
- Live/today: `receive/live?pageNumber=...&pageSize=...`
- Archive: `receive/archive?pageNumber=...&pageSize=...`, with optional time bounds.

The **current official SMS.ir REST API documentation** directly specifies the critical receive semantics:
- `receive/latest` exposes each incoming SMS only once; after retrieval it is marked read and cannot be fetched again through this endpoint. Maximum requested count is 100. Its documented schema includes `ReceiveReturnId`.
- `receive/live` returns the current day's received messages, both read and unread; early in the day it may also include the previous day. It supports page size up to 100 and pagination. Its documented response schema includes `Mobile`, `MessageText`, `Number` and `ReceivedDateTime`, but does **not** list `ReceiveReturnId`.
- `receive/archive` returns older received messages through the end of the previous day, supports date filters and pagination up to 100 per page. Its documented schema includes `ReceiveReturnId`.

Official documentation:
- https://sms.ir/rest-api/ (receive latest: lines 897–934; live: lines 935–978; archive: lines 981–1021)

The SMS.ir-maintained .NET SDK uses `ReceivedMessageResult[]` for all three receive methods and its shared model declares `ReceiveReturnId`. That SDK type therefore does not override the REST API page's narrower documented live-response schema. A non-empty live response is still needed to establish what this specific Production account returns in practice. Until then, treat live records as lacking a provider-stable ID.

### Architecture consequence

- Do not treat `receive/latest` as a durable queue without an immediate persistent inbox write and a recovery strategy. A successful GET may consume the only retrieval opportunity for a message.
- `receive/live` is repeatable according to independent documentation, but the lack of a confirmed stable receive ID means cross-run deduplication semantics are still open.
- Missing `ReceiveReturnId` must fail closed until a provider-approved idempotency key is designed and tested. A composite key may be evaluated, but it is not yet accepted as collision-free.
- The production polling workflow must remain inactive until the provider confirms endpoint semantics, receive-line eligibility, retention, page limits and polling frequency.

## 3. Synthetic inbound command contract

Created an isolated workflow:
- Name: `Phase 4 — SMS.ir Inbound Command Contract Acceptance`
- ID: `bZGn9gO27Dm5SCSh`
- Version: `3e266656-2ac1-4555-9170-2b84bb6c1fa4`
- Nodes: 3
- Active: `false`
- Project: `Eren work <eren7work@gmail.com>`

Dedicated evidence table:
- Name: `Phase4_SMSir_Inbound_Command_Test_Evidence`
- ID: `eGD3PZ7F7dQFHz5s`

Latest test run:
- Run ID: `SMSIR-INBOUND-CMD-2026-11-09-02`
- Assertions: **25/25 passed**
- Failed: 0
- Real contacts used: false
- Provider called: false
- Real send performed: false

Covered rules:
1. Exact `قرمز` from an invited synthetic sender can create CRM consent.
2. A welcome message is represented only as an intent; no SMS is sent.
3. Repeated `قرمز` after an existing grant is a no-op, avoiding repeat welcome messages.
4. Exact `آبی` immediately revokes CRM consent and records internal suppression.
5. A later explicit `قرمز` can regrant CRM consent for an invited sender and clear the internal opt-out state.
6. Persian and Arabic digit forms of `11` normalize to the provider/regulatory stop command.
7. `11` removes CRM consent and records provider stop.
8. `12` alone does not create CRM consent; provider reactivation remains unverified.
9. `قرمز` after `12` can record explicit CRM consent, but provider-level dispatch remains blocked until provider reactivation is verified.
10. An unknown sender's `قرمز` routes only to a public-information intent; the sender is not added to the invited list.
11. An unknown sender's `آبی` is suppressed; a later `قرمز` cannot bypass that suppression.
12. Phrases merely containing a command are not accepted; matching is exact after limited normalization.
13. Missing stable receive ID is held without mutating consent.
14. Duplicate receive IDs are ignored; conflicting payloads under the same ID are blocked.

**Important limitation:** the harness tests duplicate detection within a single input batch. It does not yet prove durable idempotency across separate workflow executions or concurrent pollers. The live/receive identity discrepancy must be resolved first.

## 4. Regulatory and provider gates

The amended text of CRA Resolution 270/3 (as amended by Resolution 351/2) states that mass informational, advertising and certain value-added SMS services require prior subscriber permission. The initial invitation should not be assumed exempt merely because the contact list is small or hand-selected. The exact classification and the permitted method for collecting consent before the first SMS need written confirmation from SMS.ir/provider compliance.

The regulator's published explanations also state that informational messages from service shortcodes must include the `لغو 11` mechanism, with `11` to that same shortcode used to stop and `12` to re-enrol for the relevant service-information category. CRM-internal `آبی` must be separate from the operator/provider stop. `12` is not, by itself, evidence of CRM consent.

Public references:
- Amended text of CRA Resolution 270/3: https://naderjafari.com/resolutions/cra/1396/270-3
- Regulator-attributed explanation of prior permission and service SMS opt-out: https://www.tasnimnews.ir/fa/news/1402/07/29/2975399/
- Recent regulator-attributed explanation: https://www.didbaniran.ir/

The regulator text is a regulatory source reproduction; provider/account-specific application still requires SMS.ir confirmation. This note is not legal advice.

Open provider questions:
1. Does the Production account and the exact line returned by `GET /v1/line` support inbound replies, and which operator/line-prefix class is it?
2. Is that exact line advertising or service-enabled, and what sender identity is actually used by `Verify`?
3. Is the current account entitled to receive via `receive/live`, `receive/latest` and `receive/archive`?
4. Can SMS.ir guarantee a stable unique ID for same-day `live` receives, or recommend a collision-safe key and recovery method?
5. If `latest` consumes a record before n8n persists it, what provider-side recovery mechanism is supported?
6. What are inbound retention, max page size/count, ordering, API rate limits and recommended polling frequency?
7. How are incoming `11` and `12` handled by SMS.ir and the mobile operator, and are these exposed in the receive APIs?
8. Which content classes are permitted on this account via `Verify`, `Bulk` and `LikeToLike`; what line/template binding applies; and may a beta-invitation/early-access notice use any of these methods?
9. What pre-consent evidence is required before an initial invitation to a privately held contact list, and which opt-out suffix/keyword is required for each permitted method?

## 5. SMS.ir support status

Existing thread:
- Thread ID: `1a195a4cb75892a4`
- Recipient: `info@sms.ir`
- Four outbound messages; most recent sent on 2026-11-08.
- No inbound reply in the retrieved thread.
- No new escalation sent during this pass.
- No claim that a panel ticket exists.

## 5A. Official SMS.ir product constraints relevant to the release gate

Official SMS.ir API documentation distinguishes the send methods:
- `Bulk` sends plain text through the account's dedicated line. The official REST page says messages to numbers on the operator blacklist are not delivered by Bulk when that line has not been service-enabled.
- `Verify` / Quick Send uses an approved panel template and is described for verification, order invoices/status and similar high-priority transactional messages; it can reach blacklisted destinations through service routes. It must not be assumed to accept a pilot invitation or general promotional copy.
- This is a provider-supported technical distinction, not permission to send promotional content through a service line.

Official sources:
- https://sms.ir/rest-api/ (Bulk: lines 154–158; Verify: lines 327–332).

The public pricing page currently lists the free Base plan as including a dedicated 14-digit line and 10 SMS gift credit, and two Quick Send templates. The current account tier has not been verified directly inside the authenticated panel during this pass, so treat this as the public Base-plan specification, not proof of the account's actual subscription:
- https://sms.ir/pricing/ (template counts: lines 311–326; Base plan: lines 339–348).

Official line-serviceification page:
- 1000/3000 serviceification is listed for legal entities; it says applications from natural persons are not accepted for those lines.
- 998/9000 may be available to legal entities and to natural persons with a business licence, subject to provider/operator documentation.
- SMS.ir states service lines are intended for an identified own customer audience and must not be used for promotional content outside the declared service purpose.
- Its `GET /v1/line` public API schema returns only line numbers; it does not return operator, line class, serviceification state or inbound entitlement. We cannot infer these details from the API response or the masked line string.

Official source:
- https://sms.ir/خدماتی-سازی-خطوط/ (line eligibility and conditions: sections for 1000/3000/998/9000; service-purpose and list compliance: lines 123–139).
- https://sms.ir/rest-api/ (`GET /v1/line` returns line numbers only: lines 1050–1071).

Consequently, the exact current line's capabilities, service/advertising class and the account's template entitlement remain unresolved. Do not buy an upgrade or request line serviceification until SMS.ir identifies the current line and gives the appropriate route for this specific use case.

Do not send another follow-up immediately after the 2026-11-08 escalation.

## 6. Release state and next work

- Main Phase 4 parent `n8n crm phase 4`, ID `4WbjLyw6AWo229Ym`: 473 nodes, inactive, draft version `36f3b964-282b-424f-a1e2-839831f43066`.
- Production diagnostics: 11 nodes, inactive.
- Inbound command contract harness: 3 nodes, inactive.
- Message Template Resolver: inactive; template registry remains empty.
- No sender is connected to the parent.
- No provider POST or real SMS send occurred.
- No message text or phone-number data was persisted by the diagnostic probes.

Next technical sequence:
1. Obtain SMS.ir's written answers to the open receive/line/template/consent questions.
2. Test the receive identity behavior with one explicitly authorized, owner-controlled handset message only after the user authorizes that handset test; do not trigger or send any outbound SMS as part of that test.
3. Design durable cross-execution deduplication and failure recovery, choosing the route only after the ID semantics are known.
4. Validate contact-invitation registry and unknown-sender routing using synthetic fixtures.
5. Only then request separate permission for one outbound test to the owner's number.

Do not activate production polling, connect this invitation flow to the post-purchase parent, publish workflows, or send SMS without a separate explicit authorization.


## 7. Persistent inbox idempotency proof (synthetic only)

Created a dedicated test ledger:
- Table: `Phase4_Inbound_Receive_Idempotency_Ledger_Test`
- ID: `cKfFM7KqpZzwcgiH`

Created a separate concurrent-attempt trace table:
- Table: `Phase4_Inbound_Idempotency_Concurrent_Attempt_Test`
- ID: `H5y0BMSuQEcskrpY`

Test workflow:
- Name: `Phase 4 — Inbound Receive Idempotency Sequential Acceptance`
- ID: `eJaeCRBNxfpC6BHP`
- Nodes: 5
- Active: `false`
- Manual execution data retention: disabled.

Implementation under test:
1. Generate a fixed synthetic receive event.
2. Query the persistent Data Table with `rowNotExists` using the event key.
3. Insert the event only if no prior row matches.
4. Independently record the n8n execution ID in the concurrent-attempt trace table. These tables contain synthetic fixture values only.

Observed results:
- Initial empty ledger: 0 rows.
- First execution with synthetic ID `SYNTH-RX-RECEIVE-ID-0001`: 1 ledger row.
- Second separate execution with the same event ID: ledger remained at 1 row.
- Two closely launched executions (IDs 4701 and 4702) with the same fresh synthetic event ID `SYNTH-RX-RECEIVE-ID-0003`: the attempt table recorded both execution IDs, while the ledger had exactly 1 matching event row.

**Result:** sequential cross-execution replay prevention passed; the two close launches also produced one ledger record in this observed test.

**Not proven:** the Data Table `rowNotExists` + `insert` pair is not documented here as a database-atomic uniqueness constraint. The two launch timestamps were separated by about 3.7 seconds. This test is not a formal guarantee against a true simultaneous race, multiple n8n workers, or multiple independent pollers. A database-enforced unique key/atomic claim or a verified single-consumer execution guarantee is still required before production activation.

The three synthetic rows and two concurrent-attempt markers described above were subsequently deleted. Read-back checks confirmed both legacy Data Table test tables now contain zero rows.


## 8. Current Phase 4 inbound implementation status (2026-11-09)

### 8.1 PostgreSQL inbox and recovery schema

The isolated namespace `phase4_smsir` contains only the new Phase 4 inbox objects created in this work.

Table:
- `phase4_smsir.inbound_receipt_ledger`

Core columns:
- Provider identity: `provider_name`, `provider_environment`, `provider_receive_id`, `source_endpoint`
- Event metadata: `received_at`, `command_code`, `processing_status`
- Internal CRM references only: `business_id`, `customer_id`, `sender_reference`, `consent_record_id`, `permission_source_system`, `permission_source_record_id`
- Safe operational metadata: `destination_line_reference` (reference only; not a phone number), `processing_attempt_count`, `last_error_code`, `first_seen_at`, `last_updated_at`
- Claim/recovery lease: `claim_token`, `claimed_by`, `claim_expires_at`, `processed_at`

Database controls:
- Composite primary key: `(provider_name, provider_environment, provider_receive_id)`
- Partial pending index: `idx_inbound_receipt_ledger_pending`
- Partial claim/recovery index: `idx_inbound_receipt_ledger_claimable`
- Check constraints restrict provider environment, receive source, command codes, processing states and non-negative attempt count.
- No raw `mobile`, `phone_number`, `sender_phone`, `recipient_phone`, `message_text`, `raw_message_text` or `message_body` column exists.

Schema verification:
- Run ID: `PH4-INBOX-LEDGER-SETUP-2026-11-09-03`
- Result: **PASS**
- Schema/table/primary key/indexes all verified.
- Five internal customer/provenance reference columns verified.
- Four lease/recovery columns verified.
- Raw mobile and message columns absent.

### 8.2 Exact 64-bit ReceiveReturnId preservation

The locked latest-intake candidate now requests the SMS.ir response as text rather than parsing it directly as a JavaScript object. Before JSON parsing, the parser quotes the numeric `ReceiveReturnId` / `receiveReturnId` token so JavaScript cannot round a 64-bit integer above `Number.MAX_SAFE_INTEGER`.

Synthetic acceptance:
- Workflow: `Phase 4 — Inbound Receive ID Precision Acceptance`
- ID: `BI51DjKJa2jDx7po`
- Test run: `PH4-RECEIVE-ID-PRECISION-2026-11-09-01`
- Assertions: **4/4 passed**
- Covered maximum signed 64-bit value, a value above JavaScript's safe integer limit, an already quoted ID, and expected item count.
- No provider API call, real contact, real phone persistence or raw message persistence.

### 8.3 Atomic claim lease and recovery

Callable child:
- `Phase 4 — Atomic Inbound Receipt Claim (Lease)`
- ID: `uTt310wBfXonVoVc`
- Inactive, same-owner caller policy, execution data retention disabled.

Claim operation:
- A single PostgreSQL CTE locks one eligible row using `FOR UPDATE SKIP LOCKED`.
- It atomically changes the state to `classified`, assigns a claim token/owner, sets a 120-second lease, increments `processing_attempt_count`, and updates the timestamp.
- It accepts `received`, `failed_retryable`, and `classified` rows whose prior lease has expired.
- A second claimant cannot take an unexpired claim.
- A crashed worker's event can be reclaimed after lease expiration.
- It returns only event ID, claim status, attempt count and lease metadata; no phone or message fields.

Synthetic lease acceptance:
- Test workflow: `Phase 4 — PostgreSQL Claim Lease Acceptance`, ID `VAAtDFBor10Wf69L`
- Recovery workflow: `Phase 4 — Inbound Claim Lease Recovery Acceptance`, ID `bgolR60J8Y8nZJER`
- Evidence table: `Phase4_PostgreSQL_Claim_Lease_Acceptance`, ID `Nf3Y6XI92aTJkvCj`
- Run ID: `PG-INBOUND-CLAIM-LEASE-2026-11-09-01`
- Results:
  1. First attempt: `claimed`, attempt count 1, lease present.
  2. Repeat before expiry: `not_claimed`.
  3. After explicitly expiring the synthetic lease: `claimed`, attempt count 2, lease present.
- All rows used synthetic ID `900000000105` with `manual_test` and `SYNTHETIC_ONLY` markers.
- Raw PII stored: false. Provider calls: none. SMS sends: none.

The test inbox row was deleted after the test. Cleanup run `PH4-INBOX-LEDGER-CLEANUP-2026-11-09-03` deleted one synthetic row and verified zero matching rows remained.

The test validates the claim SQL's single-statement conditional locking and lease-recovery behavior. It does **not** constitute a measured production test across multiple independent n8n worker processes. The database row lock and `SKIP LOCKED` are the concurrency control mechanism; a production multi-worker rollout still needs a deployment-level check.

### 8.4 Locked latest receive candidate

Created:
- Workflow: `Phase 4 — SMS.ir Latest Inbound Intake (Manual / Locked)`
- ID: `pTxJ40js8cVlNUTb`
- Nodes: 6
- Active: `false`
- Manual execution retention: `false`
- Error/success execution retention: `none`
- Execution progress retention: `false`

Current chain:
1. Manual-only trigger with explicit authorization warning.
2. `GET /v1/receive/latest?count=100` using the Production credential.
3. Parse the response as text, preserve the exact 64-bit ReceiveReturnId, and create ephemeral per-message inputs.
4. Invoke the privacy-isolated Inbound Sender and Consent Resolver once per message.
5. Produce a minimized ledger record: internal IDs and consent references only; raw mobile and raw message text are excluded.
6. Insert with `ON CONFLICT (provider_name, provider_environment, provider_receive_id) DO NOTHING` into PostgreSQL.

**Critical safety lock:** the HTTP GET node itself is disabled (`disabled=true`) and the whole workflow is inactive. The node is intentionally not executable until the user separately authorizes an inbound production read. The endpoint is destructive/one-time: a successful read can mark returned messages read, so it must not be casually tested. This workflow has not been executed.

### 8.5 Current verified acceptance counts

| Area | Result |
|---|---:|
| Inbound command/normalization contract | 25/25 passed |
| PII-isolated sender, invitation and command resolver | 9/9 passed |
| 64-bit ReceiveReturnId preservation | 4/4 passed |
| PostgreSQL unique-key insert/replay and endpoint reappearance checks | Passed |
| Atomic claim / unexpired duplicate rejection / lease-expiry recovery | 3/3 behavioral scenarios passed |
| Provider latest receive endpoint | HTTP 200 / API status 1 / 0 records at last safe count=1 probe |
| Provider live receive endpoint | HTTP 200 / API status 1 / 0 records at last safe page=1 size=1 probe |

These are synthetic acceptance tests and GET-only zero-record provider connectivity checks. They do not prove that the user's exact Production sender line is authorized to receive handset-originated SMS.

### 8.6 Fixture cleanup and release state

- Synthetic inbound contact permission rows: 0 remaining.
- Synthetic invitation registry rows: 0 remaining.
- Legacy Data Table sequential idempotency fixtures: 0 remaining.
- Legacy Data Table concurrent attempt fixtures: 0 remaining.
- PostgreSQL manual_test inbox fixtures: 0 remaining.
- Message template registry: 0 rows (message copy remains intentionally out of scope).
- All new diagnostic, resolver, claim, acceptance and cleanup workflows remain inactive.
- Main parent `n8n crm phase 4` ID `4WbjLyw6AWo229Ym`: 473 nodes, inactive, unchanged.
- No real inbound message was fetched.
- No Production POST, Verify, Bulk or LikeToLike request was executed.
- No real SMS was sent.
- The latest intake GET remains disabled.

## 9. Remaining work before a controlled inbound pilot

1. Obtain SMS.ir's written confirmation that the exact Production line/account can receive replies, its line class, receive-plan entitlement, `11`/`12` handling, receive retention, rate limits, and latest/live/archive semantics.
2. Confirm the provider-side behavior for a handset-originated incoming message, then obtain separate user authorization for a single owner-controlled inbound test. No outbound SMS is needed for this test.
3. Build and acceptance-test the worker that consumes claimed rows, applies idempotent CRM consent/suppression updates, and finalizes or retries the claim without storing raw phone/message data.
4. Add recovery reconciliation between `latest` and `archive` and a safe same-day `live` cross-check, without assuming the live endpoint exposes a stable `ReceiveReturnId`.
5. Only after the above gates pass, connect the inbound candidate to the wider Phase 4 operating model and request separate activation authorization.

Message copy and initial invitation wording remain deferred until these provider and processing barriers are closed.


## 10. Additional reconciliation and audit completed (2026-11-09)

### 10.1 PostgreSQL inbox final audit

A separate read-only audit workflow verified the new dedicated database objects after test cleanup.

- Schema: `phase4_smsir`
- Table: `phase4_smsir.inbound_receipt_ledger`
- Composite primary key: `(provider_name, provider_environment, provider_receive_id)`
- Pending/failed-retryable partial index: `idx_inbound_receipt_ledger_pending`
- Safe reference columns: `business_id`, `customer_id`, `consent_record_id`, `permission_source_system`, `permission_source_record_id`
- No raw mobile/phone-number column.
- No raw message-text/body column.

Final audit evidence:
- Evidence table: `Phase4_PostgreSQL_Inbox_Final_Audit_Evidence`
- Table ID: `nslvm0NPS2PN6uR7`
- Run: `PH4-POSTGRES-INBOX-FINAL-AUDIT-2026-11-09-01`
- Ledger rows: 0
- Synthetic fixture rows: 0
- Primary key: present
- Pending index: present
- Raw phone/message columns: absent
- Result: **PASS**

The isolated setup and cleanup evidence tables also confirm the schema/table/constraints and zero remaining test fixtures. No existing application schema or table was changed; only the new `phase4_smsir` namespace and its own objects were created/altered.

### 10.2 Resolver acceptance and fixture cleanup

The privacy-isolated resolver workflow:
- ID: `KVcYjDlzmSp90ebx`
- Nodes: 6
- Active: `false`
- Manual/success/error execution-data retention: disabled.

The synthetic resolver acceptance run:
- Workflow: `JCFoBa08yPxjsoOF`
- Run: `PH4-INBOUND-SENDER-RESOLVER-2026-11-09-01`
- **9/9 assertions passed**.
- Covered an invited sender with valid prior-consent evidence, invitation missing, unknown sender, unique internal opt-out, ambiguous sender, Persian 11, Arabic 12, missing ReceiveReturnId and invalid mobile format.
- No provider calls, real contacts, real SMS, raw phone persistence or raw message persistence.

Cleanup readbacks:
- `Phase4_Contact_Permissions` rows tagged `synthetic-inbound-resolver-test`: 0.
- `Phase4_Inbound_Invitation_Registry` rows with the same source marker: 0.
- Legacy Data Table idempotency fixture tables: 0 rows.
- PostgreSQL manual_test fixture IDs 900000000101–103: deleted; final ledger count 0.

### 10.3 Orchestration-only simulation

The alternate intake draft `lC5csAysDViyTwMJ` was tested with a synthetic HTTP response pinned by n8n's test harness. The test harness returned `success` (execution 4740); no live HTTP request was made and the Postgres output was pinned. Execution output was not retained, so this is a **wiring/simulation success only**, not an additional end-to-end data-persistence assertion.

This alternate draft did not preserve the REST response's 64-bit `ReceiveReturnId` safely and was therefore not selected as canonical. It has since been renamed:
- `Phase 4 — Deprecated Duplicate Intake Draft (Do Not Use)`
- ID: `lC5csAysDViyTwMJ`
- Active: `false`
- Its destructive GET node is now `disabled=true`.
- Execution data retention is disabled.

### 10.4 Canonical locked intake remains unchanged

The canonical candidate remains:
- `Phase 4 — SMS.ir Latest Inbound Intake (Manual / Locked)`
- ID: `pTxJ40js8cVlNUTb`
- Nodes: 6
- Active: `false`
- Destructive GET node: `disabled=true`
- GET path: `/v1/receive/latest?count=100`
- Parser preserves the exact 64-bit `ReceiveReturnId` as text before JSON numeric coercion.
- No raw mobile or message content is persisted.
- No provider send node exists.

The canonical workflow was not executed during this additional pass. No real inbound message was fetched.

### 10.5 Current safety state

- Main Phase 4 parent `4WbjLyw6AWo229Ym`: 473 nodes, inactive and unchanged.
- Canonical inbound intake candidate `pTxJ40js8cVlNUTb`: inactive; destructive GET disabled.
- Deprecated duplicate draft `lC5csAysDViyTwMJ`: inactive; destructive GET disabled.
- Sender/consent resolver `KVcYjDlzmSp90ebx`: inactive.
- No real handset-originated SMS was fetched.
- No Production POST, Verify, Bulk or LikeToLike call occurred.
- No SMS was sent.

The remaining gates are unchanged from section 9. In particular, provider line/reply eligibility and one explicitly authorized owner-controlled inbound test remain open. No message copy work was resumed.


## 11. Two-step blue confirmation and synthetic processor acceptance (2026-11-09)

### 11.1 Behavioral correction: blue is two-step

The inbound consent path is now aligned with the user's intended interaction:

1. First exact `آبی`: create a pending opt-out confirmation challenge. Do **not** change `Consent_Status`, `Opt_Out`, or `Suppressed`.
2. Second exact `آبی` from the same uniquely resolved customer within the active confirmation window: reserve the pending challenge, update the contact to revoked/opted-out/suppressed, read the contact state back, then mark the challenge confirmed.
3. Exact provider/carrier `11`: immediate internal opt-out for a uniquely matched contact; it does not require the two-step blue challenge.
4. `12`: does not grant CRM consent or reactivate sending. It remains blocked pending provider/account verification and a separate consent basis.

The current **10-minute** blue confirmation window is only a synthetic-test default, not a user-approved final value. It must be made configurable and confirmed before a pilot. The confirmation prompt/reply text is not dispatched yet; message copy and provider template approval remain separate gates.

Resolver update:
- Workflow ID: `KVcYjDlzmSp90ebx`
- New first-blue result: `blue_opt_out_confirmation_candidate_ready`
- The sender must map to exactly one internal contact. Unknown/ambiguous senders remain blocked/manual.
- Updated resolver acceptance: `PH4-INBOUND-SENDER-RESOLVER-2026-11-09-02`
- Result: **9/9 passed**.

Canonical latest intake mapper was updated to enqueue the new first-blue confirmation candidate as a received item. Its destructive GET remains disabled.

### 11.2 Dedicated confirmation ledger

Created only in the Phase4 PostgreSQL schema:

- Table: `phase4_smsir.inbound_action_confirmation`
- Primary key: `(provider_name, provider_environment, request_receive_id)`
- Unique partial index: `uq_inbound_action_confirmation_one_pending` (at most one pending challenge per business/customer/channel)
- Lookup index: `idx_inbound_action_confirmation_lookup`
- Confirmation states: `pending`, `confirming`, `confirmed`, `expired`, `superseded`
- Identity/provenance only; no mobile number, raw message text, or message body fields.
- Schema evidence runs `PH4-BLUE-CONFIRMATION-SCHEMA-2026-11-09-01` and `...-02`: both **PASS**; PK and pending uniqueness present; raw PII columns absent; initial rows 0.

### 11.3 Synthetic-only inbound processor

Created and retained as a test-only callable workflow:

- Name: `Phase 4 — Inbound Receipt Processor (Synthetic Acceptance Only — Not Live)`
- ID: `FBj2RpyGHzu9bnmT`
- Nodes: 18
- Active: `false`
- Same-owner caller policy.
- No manual debug trigger remains.
- No HTTP/SMS sender node exists.
- Hardcoded synthetic-only receipt allowlist: 900000001201–900000001204.
- Manual/success/error execution retention and execution progress are disabled.

The worker uses the existing atomic Claim child (`uTt310wBfXonVoVc`), fresh contact/consent/invitation checks, a conditional blue-challenge reservation, contact-state readback, confirmation-state finalization, and claim-token compare-and-set completion. No raw phone/message is persisted.

### 11.4 Acceptance result: 5/5

Worker acceptance evidence:
- Table: `Phase4_Inbound_Processor_Acceptance` (`Ughzijx2op7v8DII`)
- Run: `PH4-INBOUND-PROCESSOR-2026-11-09-02`
- Result: **5/5 passed, 0 failed**.

Assertions:
1. Red with current verified prior-consent invitation grants consent.
2. First blue leaves the contact unchanged and creates a pending challenge.
3. Second blue confirms that challenge and applies revoke/opt-out/suppression.
4. Carrier 11 applies immediate opt-out.
5. All four synthetic inbox receipts finalize as processed and every claim token/lease is cleared.

Read-only PostgreSQL audit:
- Run: `PH4-TWO-STEP-BLUE-WORKER-AUDIT-2026-11-09-02`
- Receipts: 4 processed, 0 received, 0 claimed, 0 blocked.
- Active claims: 0.
- Blue challenge: request receive ID `900000001202`, state `confirmed`, confirmed by receive ID `900000001204`.
- Contact readbacks: red = granted; blue = revoked/opted-out/suppressed; carrier 11 = revoked/opted-out/suppressed.

### 11.5 Cleanup and retention restored

Exact fixture cleanup and readback:
- Synthetic worker contact rows: 0.
- Synthetic worker invitation rows: 0.
- Synthetic resolver contact rows: 0.
- Synthetic resolver invitation rows: 0.
- Synthetic inbox receipt IDs 900000001201–900000001204: 0.
- Synthetic blue confirmation rows for the test customer: 0.
- Final cleanup verification: `PH4-TWO-STEP-BLUE-WORKER-CLEANUP-VERIFY-2026-11-09-01`.

The older failed/obsolete multi-workflow processor harness is renamed `Phase 4 — Deprecated Inbound Processor Harness (Do Not Use)`. The prior duplicate intake draft is also marked deprecated; both destructive GET nodes are disabled.

### 11.6 Final live-safety boundary

- Main Phase4 parent `4WbjLyw6AWo229Ym`: 473 nodes, inactive, unchanged.
- Canonical inbound candidate `pTxJ40js8cVlNUTb`: inactive; `GET /v1/receive/latest?count=100` node disabled.
- Duplicate intake draft `lC5csAysDViyTwMJ`: inactive; destructive GET disabled.
- Resolver, processor and Claim child: inactive; execution retention disabled.
- No Production receive request was made during the two-step test.
- No real customer/contact/number was used.
- No Production POST/Verify/Bulk/LikeToLike request and no SMS send occurred.
- All synthetic contact, invitation, inbox and confirmation fixtures were removed.

The synthetic processing logic is now acceptance-tested, but it is **not a live inbound pilot**. SMS.ir's exact Production line reply eligibility and receive-plan entitlement remain unconfirmed. A separate explicit authorization is still required before the first destructive `latest` read. The 10-minute blue window and all message copy remain provisional until the user confirms them.


## 12. Configurable START/STOP vocabulary and latest inbound acceptance (2026-11-10)

### 12.1 Business-configured command vocabulary

The resolver contract now uses the user's selected Persian commands:
- «شروع» → internal command start_opt_in
- «توقف» → internal command stop_internal_opt_out

The command strings are read from each business's verified, enabled and current Phase4_Business_Config_Registry entry. They are not global hardcoded defaults. A business may use a different pair of exact keywords; missing, ambiguous, disabled, expired or unverified configuration fails closed.

Legacy «قرمز» and «آبی» are rejected. The two-step internal STOP confirmation remains in place; provider/carrier 11 is immediate suppression, and 12 does not independently grant CRM consent or reactivate sending.

### 12.2 Latest resolver acceptance

- Resolver workflow: Phase 4 — SMS.ir Inbound Sender and Consent Resolver
- ID: KVcYjDlzmSp90ebx
- Active: false
- Evidence table: Phase4_Inbound_Sender_Resolver_Acceptance (TYP26JhhL59lbtyK)
- Latest run: PH4-INBOUND-SENDER-RESOLVER-2026-11-09-03
- Result: **15/15 passed, 0 failed**.

Covered:
1. Valid START with verified prior-consent invitation.
2. START without invitation is blocked.
3. Unknown sender does not become a CRM contact.
4. Known sender STOP becomes a two-step confirmation candidate.
5. Ambiguous sender is blocked.
6. Provider 11 and 12 are handled as separate regulatory commands.
7. Missing stable receive ID and invalid sender are blocked.
8. Legacy قرمز/آبی are rejected.
9. Matching is exact; phrases containing a keyword are not accepted.
10. Missing business command config fails closed.
11. A business-specific alternate keyword works without falling back to another business's defaults.

No provider call, real contact, raw phone persistence, raw message persistence or SMS send occurred.

### 12.3 Inbound processor corrections and acceptance

The synthetic-only processor and its harness were hardened:
- The pending STOP challenge lookup now also matches the exact recipient_reference, in addition to business/customer/channel.
- The invitation lookup emits an empty item when no invitation exists, so STOP and provider 11 commands can still be classified without an invitation row.
- The verified readback output now uses the current pending_stop_request_receive_id name.
- The acceptance assertion deduplicates repeated Data Table readback items generated by the per-item subworkflow call; this corrected a test-harness false failure, not a processor state mutation.

Latest acceptance:
- Harness: Phase 4 — Inbound Processor Acceptance (Synthetic Only) (aU3vPUFBROQ6hmuY)
- Worker: Phase 4 — Inbound Receipt Processor (Synthetic Acceptance Only — Not Live) (FBj2RpyGHzu9bnmT)
- Atomic claim child: Phase 4 — Atomic Inbound Receipt Claim (Lease) (uTt310wBfXonVoVc)
- Evidence table: Phase4_Inbound_Processor_Acceptance (Ughzijx2op7v8DII)
- Run: PH4-INBOUND-PROCESSOR-2026-11-10-03
- Result: **6/6 passed, 0 failed**.

Assertions:
1. START with valid current prior-consent invitation grants CRM consent.
2. First STOP leaves consent status, opt-out flag, suppression flag and consent record unchanged.
3. First STOP creates a pending confirmation challenge.
4. Second STOP confirms the exact pending challenge and applies revoked/opt-out/suppressed state.
5. Provider/carrier 11 applies immediate opt-out.
6. All four synthetic receipts finish as processed and their claim tokens/leases are cleared.

The first STOP test observed one unchanged contact row; the raw readback node emitted that same row twice because the parent invoked the worker once per item. The harness now correctly checks the unique row, and the processor behavior passed.

### 12.4 Cleanup and safety state after acceptance

The exact fixture cleanup workflow was run after acceptance:
- Synthetic worker contacts remaining: 0.
- Synthetic worker invitation rows remaining: 0.
- The read-only PostgreSQL inbox audit was rerun after cleanup.
- Latest audit evidence: ledger rows 0; synthetic fixture rows 0; primary key and pending index present; raw message and raw phone columns absent; audit **PASS**.

The worker and atomic-claim child were temporarily published only to allow the synthetic parent harness to invoke them. Both were unpublished immediately after the test. Current state:
- Worker: inactive.
- Atomic claim child: inactive.
- Acceptance harness: inactive.
- Cleanup workflow: inactive.
- Resolver: inactive.
- Canonical latest intake GET remains disabled and inactive.
- Main Phase 4 parent remains inactive and unchanged.
- No production receive call, provider POST, Verify, Bulk, LikeToLike or SMS send occurred.
- No real customer or handset was used.

## 13. Groq connectivity diagnostic after VPN change (2026-11-10)

This is a provider diagnostic only; no credentials were changed and no Phase 1 or Product Indexer workflow was modified.

- The earlier network-level 403 Access denied. Please check your network settings. was no longer returned after the VPN change.
- The 8 synthetic chat smoke-test branches (the six role credentials plus grok n1 and grok n2) reached Groq but all returned HTTP 400 with error code organization_restricted and message Organization has been restricted. Please reach out to support if you believe this was in error.
- Therefore chat model availability is **BLOCKED at the Groq organization level**, not verified as working. Changing another API key within the same organization is not expected to remove an organization-level restriction.
- The existing no-write embedding probe reached the embeddings endpoint but returned HTTP 404 model_not_found for nomic-embed-text-v1_5 (does not exist or you do not have access to it). This is a separate model-availability/access issue; no Qdrant write occurred.
- No Groq chat completion or embedding was successfully produced in this diagnostic.
- No API key/credential secret was read, exposed or modified.

Groq references:
- Organization/project model permissions and restriction semantics: https://console.groq.com/docs/model-permissions
- Groq API error reference: https://console.groq.com/docs/errors
- Current model list and model IDs: https://console.groq.com/docs/models

Next Groq action: the account owner must resolve the organization restriction with Groq support/console. Re-run the smallest chat smoke test only after the organization restriction is lifted; separately verify an embedding model that the organization is allowed to use. Until then, treat Groq model execution as blocked and do not mark any Phase 4 LLM step as tested.


## 14. In-workflow Groq retest from the Phase 4 parent (2026-11-10)

The Groq checks were repeated through the actual Groq nodes and manual test branches embedded in the canonical Phase 4 parent workflow, rather than relying only on standalone HTTP diagnostics.

Canonical parent:
- Workflow: n8n crm phase 4
- ID: 4WbjLyw6AWo229Ym
- Version: 36f3b964-282b-424f-a1e2-839831f43066
- Active: false (unchanged)

### 14.1 Native Groq credential probe branch

- Trigger: Manual Test Trigger — Phase 4 Groq Credential Probe
- Model node: Groq — Phase 4 Credential Probe (GPT-OSS-20B)
- Model: openai/gpt-oss-20b
- Credential reference: Groq account (no secret read or changed)
- Execution 4890: **HTTP 403**
- Exact provider message: Access denied. Please check your network settings.

A second run through the same in-workflow trigger:
- Execution 4894: **HTTP 403**
- Exact provider message: Access denied. Please check your network settings.

### 14.2 Real single-draft path inside the parent

- Trigger: Manual Test Trigger — Groq Single-Draft Smoke
- Execution: 4891
- Synthetic event: TEST-PHASE4-GROQ-SMOKE-001
- Event contract gate: passed.
- Synthetic inline business-config fallback: passed.
- Synthetic inline contact-permission fallback: passed.
- Follow-up eligibility and candidate planning: passed.
- The actual node Groq — Phase 4 Follow-up Drafter (GPT-OSS-20B) was reached, then failed with HTTP 403 and the same network/access-denied message.
- Fail-closed behavior: phase4_drafts.status=provider_error_blocked; queue persistence status=blocked_draft_validation; delivery_status=not_sent; real_send_performed=false.
- Exact synthetic queue-row readback for business TEST-BUSINESS-GROQ-SMOKE and event TEST-PHASE4-GROQ-SMOKE-001: 0 rows.

This proves the business workflow reaches its actual drafting node, but it does not prove successful model inference. No message was generated, persisted, scheduled or sent.

### 14.3 In-workflow embedding probe repeat

- Workflow: Phase 4 — Groq Embedding Probe (No Qdrant Write)
- ID: 16PRR3t7M6o7PIyf
- Execution 4895: HTTP 403, Access denied. Please check your network settings.
- This workflow performs no Qdrant write. No vector or embedding payload was persisted.

Note: a prior run 4855 had returned HTTP 404 model_not_found for nomic-embed-text-v1_5 after a different VPN route. The latest repeated run 4895 returned 403 at the access/network layer. Do not treat the embedding model as verified or available; the observed result varies by run/network route and remains blocked.

### 14.4 Final state after these runs

- Phase 4 parent is inactive and its workflow version was not changed.
- Groq Embedding Probe is inactive and its workflow version was not changed.
- Temporary Groq credential/model diagnostic workflows remain inactive.
- Synthetic follow-up queue rows for this test: 0.
- No production inbound/outbound SMS call, no SMS send, and no Qdrant write occurred.
- Current Phase 4 Groq result: **NOT WORKING / NOT VERIFIED**. The native in-workflow GPT-OSS-20B credential probe and the production-shaped synthetic drafting path both returned 403. The previous separate smoke branches had returned organization_restricted for their own credential nodes; these results are recorded separately because the current parent workflow's Groq Account path now returns the network/access-denied 403.
- Do not mark Phase 4 drafting or semantic review as passed. Re-test only after the Groq access issue is resolved or the VPN/egress route changes.

## 15. Remaining inbound recovery and expiry acceptance (2026-11-10)

### 15.1 PostgreSQL idempotency and lease recovery evidence reconfirmed

Persistent idempotency evidence:
- Workflow: `Phase 4 — PostgreSQL Inbound Atomic Idempotency Acceptance` (`4zrqHBbUTuewsQiA`).
- Evidence table: `Phase4_PostgreSQL_Inbound_Idempotency_Acceptance` (`QnHeKfroGRhM8F3O`).
- Nine recorded outcomes cover first insert vs sequential replay, concurrent race, synchronized race, cross-endpoint replay and single-winner claim.
- For the concurrent and synchronized races, the database recorded one `inserted` winner and one `duplicate` result. The conditional claim recorded one `claimed` and one `not_claimed`.
- All these records use synthetic receive IDs. They are existing workflow-run evidence, not credential/API-key tests.

Lease recovery evidence:
- Workflow: `Phase 4 — Inbound Claim Lease Recovery Acceptance` (`bgolR60J8Y8nZJER`).
- Evidence table: `Phase4_PostgreSQL_Claim_Lease_Acceptance` (`Nf3Y6XI92aTJkvCj`).
- Three scenarios passed: first claim (attempt count 1), repeat before expiry (`not_claimed`), and reclaim after expiry (`claimed`, attempt count 2 with a new lease).
- Raw PII stored: false.

### 15.2 Expired STOP challenge rotation acceptance

The synthetic processor acceptance harness was extended to include an expired confirmation challenge and a fresh STOP receipt:
- Harness: `Phase 4 — Inbound Processor Acceptance (Synthetic Only)` (`aU3vPUFBROQ6hmuY`).
- Processor: `Phase 4 — Inbound Receipt Processor (Synthetic Acceptance Only — Not Live)` (`FBj2RpyGHzu9bnmT`).
- Atomic claim child: `Phase 4 — Atomic Inbound Receipt Claim (Lease)` (`uTt310wBfXonVoVc`).
- Evidence table: `Phase4_Inbound_Processor_Acceptance` (`Ughzijx2op7v8DII`).
- Run ID: `PH4-INBOUND-PROCESSOR-2026-11-10-05`.
- Result: **8/8 passed, 0 failed**.

Assertions:
1. START with valid verified prior invitation grants CRM consent.
2. First STOP does not mutate the customer's existing consent state.
3. First STOP creates one pending confirmation challenge.
4. Second STOP confirms the matching challenge and applies revoked/opt-out/suppressed state.
5. Provider/carrier 11 applies immediate opt-out.
6. The stale STOP challenge transitions to `expired`.
7. The stale challenge does not revoke the customer; a new pending challenge is created and the contact remains `granted`, with exactly one active pending challenge.
8. All five synthetic inbox receipts finalize as processed and their claim tokens/leases are cleared.

For the expiry-specific assertion, the old challenge (`900000001206`) was observed as `expired`; the new challenge (`900000001205`) was `pending`; the customer's consent status remained `granted`. Raw PII stored: false. Real SMS send: false.

### 15.3 Cleanup and final safe state

After acceptance:
- Synthetic contact fixtures: 0 remaining.
- Synthetic invitation fixtures: 0 remaining.
- Synthetic inbox receipt rows: 0 remaining.
- Synthetic confirmation rows: 0 remaining.
- Read-only diagnostic: 0 received, 0 claimed, 0 processed, 0 blocked, 0 active leases.
- Final PostgreSQL audit: ledger rows 0; synthetic fixture rows 0; primary key and pending index present; raw message and raw phone columns absent; **PASS**.

The worker and atomic-claim child were temporarily published with caller restrictions so the inactive synthetic harness could invoke the real internal worker path. Both were unpublished immediately after the successful run. The acceptance harness remained inactive; all three workflows have execution-data retention restored to disabled/none. The main Phase 4 parent remains inactive and unchanged.

No credential/API-key tests were performed. No production receive endpoint was called, no provider POST/Verify/Bulk/LikeToLike request was made, no Qdrant write occurred, and no real SMS was sent or received.

## 16. Message template resolver synthetic acceptance (2026-11-10)

### 16.1 Resolver behavior tested in its actual n8n child workflow

- Resolver: `Phase 4 — Message Template Resolver` (`4l2JbTOmHPWlC0hV`).
- Acceptance harness: `Phase 4 — Message Template Resolver Acceptance` (`GR6TR0BxiKxVJDL4`).
- Registry: `Phase4_Message_Template_Registry` (`0zoXTkcnglyQoQNK`).
- Evidence table: `Phase4_Message_Template_Resolver_Acceptance` (`AmX0xKAwqzvo9hoV`).
- Latest valid run: `PH4-MESSAGE-TEMPLATE-RESOLVER-2026-11-10-02`.
- Result: **5/5 passed, 0 failed**.

The harness created five synthetic request cases backed by six registry rows (the duplicate case intentionally has two exact matches):
1. One eligible, unique approved template: `verified`, selected key `TEMPLATE-VALID-001`.
2. Provider approval pending: blocked as `blocked_template_not_eligible`.
3. Two exact matches for the same business/event/channel/locale/provider key: blocked as `blocked_template_ambiguous`, match count 2, no selected template.
4. Expired template: blocked as `blocked_template_not_eligible`.
5. No registry row: blocked as `blocked_template_not_found`.

Every case returned `real_send_performed=false` and `delivery_status=not_sent`. The initial run exposed a mismatch between the original assertion output and the new evidence-writer field names; no pass was claimed for that first evidence row. The harness summary was corrected and the full test was rerun under a new run ID; the second run passed all five cases.

### 16.2 Fail-closed missing-template correction

The resolver's Data Table lookup now has `alwaysOutputData=true`. A business with no matching template therefore reaches the resolver Code node with an empty row set and produces the explicit `blocked_template_not_found` result, instead of silently terminating before a classification is returned.

### 16.3 Cleanup and final state

- The harness deletes only rows with `Source_System=synthetic-test` and `Source_Record_ID LIKE TEST-TEMPLATE-%`.
- Post-run readback: 0 matching synthetic template rows.
- Existing non-test registry rows are outside the deletion filter.
- The resolver was temporarily published with a caller allow-list containing only the acceptance harness, then unpublished after the run.
- Resolver and acceptance harness are inactive; manual/success/error execution-data retention and execution progress are disabled.
- No real provider template, sender line, recipient, SMS.ir endpoint, or outbound message was used.

## 17. Additional Phase 4 internal workflow acceptance (2026-11-10)

The following acceptance paths were executed inside the inactive Phase 4 parent workflow (`4WbjLyw6AWo229Ym`) using manual synthetic test triggers. No credential/API-key probes were performed.

### 17.1 Contact permission and PII-isolated resolver

- Parent execution: `4932`.
- Child: `Phase 4 — Contact Permission Resolver` (`UHA5Hf6qOV9zJMOO`).
- Result: **PASS**.
- A single uniquely matching synthetic permission row resolved as `verified`, with granted consent and no opt-out/suppression.
- The minimized output included channel, destination-valid flag, opaque recipient reference, consent status and consent record reference; the raw destination was not returned.
- Exact synthetic contact row cleanup completed with `verified_clean` and 0 leftovers.
- The child was temporarily published with the parent as its only caller, then unpublished; caller policy and no-execution-data retention were restored.

### 17.2 Retry and dead-letter classification

- Parent execution: `4934`.
- Result: **8/8 PASS**.
- Timeout on attempt 1: retry after 5 minutes.
- Provider 429 on attempt 2: retry after 10 minutes.
- Provider 503 at the maximum attempt count: dead-letter as retry-exhausted.
- Invalid recipient: permanent dead-letter.
- Revoked consent: block and cancel.
- Successful provider outcome: mark delivered.
- `organization_restricted`: block provider configuration and require manual recovery.
- Unclassified error: fail closed to manual recovery.
- Policy defaults observed: maximum 3 attempts, 5-minute base delay, exponential backoff, 240-minute maximum delay.
- No queue mutation and no real send occurred.

### 17.3 Attempt and delivery receipt storage

- Parent execution: `4935`.
- Result: **PASS**.
- One synthetic Attempt inserted and read back with all expected identifiers.
- One synthetic Delivery Receipt inserted and read back with expected identifiers and synthetic-only verification status.
- Raw recipient destination was absent from both storage records.
- Cleanup verified 0 Attempt rows and 0 Receipt rows; simulated delivery only, no real send.

### 17.4 Delivery receipt reconciliation

- Parent execution: `4936`.
- Result: **PASS**.
- Synthetic callback validation and deduplication passed; the callback matched exactly one Queue action and one Attempt.
- The Receipt-specific claim was acquired, the Receipt was persisted and read back, then Queue and Attempt delivery states were updated to `delivered` and read back.
- Cleanup verified 0 Receipt, Queue Action, Attempt and Manual Recovery fixtures.
- `signature_verification_method=synthetic_fixture`: this demonstrates the test-mode path only. It does not establish a real provider webhook signature verifier or trusted callback authentication.
- No real send occurred; delivery was simulated.

### 17.5 Manual recovery review authorization

- Parent execution: `4937`.
- Result: **PASS** for the synthetic review contract.
- A synthetic `approve_retry` decision updated only the isolated Manual Recovery fixture to `retry_approved_waiting_provider`; it did not mutate the Queue action, automatically retry, or send.
- Cleanup verified 0 fixture rows.
- Parent execution `4938` tested an untrusted reviewer request that falsely claimed `verified=true`. It was rejected with `trusted_reviewer_authorization_integration_not_connected`; no recovery row was read or updated, and no retry or send occurred.
- Real reviewer identity/authentication remains an open integration requirement. The synthetic authorizer is not a production identity provider.

### 17.6 Due-worker safety and future-only scan

- Parent execution: `4939`.
- Result: **PASS**.
- Nineteen synthetic inputs were classified: 17 due candidates were fail-closed, 1 future queued action was retained outside the due set, and 1 already-delivered/non-queued row was ignored.
- All 17 due candidates passed read-back verification with no mismatches. Invalid time/provenance, human review, missing draft/consent reference, revoked/stale consent, channel/recipient mismatch, unverified lookup, opt-out and missing dispatch dependencies were blocked.
- The current adapter remains unconfigured, so even the synthetic candidate with otherwise valid current contact context was not eligible to send.
- No queue mutation and no real send occurred.

- Parent execution: `4940`.
- Result: **PASS** for a future-only scan.
- Two rows scanned: 0 due, 1 future queued action retained, 1 non-queued delivered action ignored. The workflow returned `no_due_actions` before claim/dispatch; no queue mutation or send occurred.

### 17.7 Phase 1 completion receipt gate

- Parent execution: `4941`.
- Result: **PASS** for fail-closed rejection.
- An interaction event with `response_status=completed` and `response_delivered=true`, but `essentials_committed=false` and no `essentials_commit_id`, was rejected by the Lifecycle Event Contract Gate.
- Final result: `rejected_invalid_event`, `processing_status=rejected`, `delivery_status=not_sent`.
- The event did not enter knowledge retrieval, drafting, queue persistence or delivery.

### 17.8 Retention and operational state

- Contact Permission Resolver was unpublished after its synthetic acceptance run, and its caller policy was restored to `workflowsFromSameOwner`.
- Phase 4 parent execution retention was restored to its pre-test settings: manual execution list retained, but success/error payloads and per-node execution progress not persisted.
- The template resolver and its acceptance harness remain unpublished/inactive with execution payload retention disabled.
- Inbound worker, atomic claim child, inbound processor acceptance harness and all production-facing Phase 4 paths remain inactive. No Schedule/Webhook was activated and no real SMS was sent or received.
- The final n8n read-only state check was attempted twice after these settings were restored, but the n8n management connection failed both times. The successful unpublish and settings-update responses were received; a fresh post-reconnect readback is still outstanding.

No credential/API-key tests were performed.

### 17.9 Final read-only state confirmation

After the last synthetic tests:
- A fresh n8n readback confirmed the Phase 4 parent is inactive with its original retention settings restored (`saveExecutionProgress=false`, manual execution list only, success/error payload retention none).
- Contact Permission Resolver is inactive; caller policy is restored to `workflowsFromSameOwner`, with all execution-data retention disabled.
- Phase 4 workflow search returned **0 active workflows**.
- Final PostgreSQL audit execution: `4942`; evidence status `passed`, Ledger rows 0, synthetic fixture count 0, primary key and pending index present, raw message/phone columns absent.
- Final exact fixture readback counts: Contact Permission 0; inbound invitation 0; message template 0; manual recovery 0; delivery receipt 0; message attempt 0; follow-up action 0.

## 18. Fresh T15/T16 re-validation and final state — 2026-11-10

### 18.1 Receipt deduplication collision regression — PASS

- Parent execution: `4943`.
- Evidence table: `Phase4_Receipt_Dedup_Conflict_Acceptance` (`njbnkZLS1qopLG4K`).
- Evidence run ID: `PH4-RECEIPT-DEDUP-CONFLICT-2026-11-10-01`.
- One synthetic existing receipt was seeded under the exact same provider/event deduplication key as an incoming callback, while `Action_Candidate_ID`, `Attempt_ID`, and `Provider_Message_ID` were deliberately different.
- The actual classifier returned `blocked_receipt_deduplication_collision`, `conflict=true`, `existing_count=1`, `conflict_type=deduplication_key_collision`; the conflict-response branch executed.
- Queue mutation=false; real send=false; exact synthetic receipt cleanup/read-back=0 leftovers. Evidence row status: **passed**.

### 18.2 T15 synchronized conditional claim — fresh PASS with explicit loser read-back

The T15 harness was tightened after examining historic execution 4249: the earlier loser update returned zero rows but ended before ownership read-back, so it did not prove the losing branch.

Implementation adjustments:
- Added a T15-only dedup-lookup barrier after both contenders perform the same empty lookup, before classification/claim.
- Set `alwaysOutputData=true` on the conditional Attempt claim update so a zero-row update continues into ownership read-back instead of silently ending.

Fresh executions:
- Seed: `4953` — exactly one Queue row and one Attempt row.
- Concurrent contenders: A `4954`, B `4955`.
- A (4954): `Verify Receipt Claim Ownership` returned `acquired=true`; the Receipt was inserted once; Queue and Attempt read-back both verified delivered.
- B (4955): reached the same conditional claim; update returned zero rows; read-back found the winner's finalized Attempt and `Verify Receipt Claim Ownership` returned `acquired=false`, `status=not_acquired`; explicit `Return Receipt Claim Not Acquired` branch executed. The loser inserted no Receipt and made no Queue/Attempt mutation.
- Exact replay: `4956` — `already_reconciled=true`; `exact_receipt_replay_already_reconciled`; no receipt insert, no Queue mutation and no Attempt mutation.
- Cleanup: `4957` — `verified_clean`; exact read-back confirmed 0 Queue, 0 Attempt, 0 Receipt fixtures.
- Only one physical Receipt existed. Queue and Attempt each existed as one row with final delivered state; Attempt_Count remained 1.

This is verified one-winner/one-read-back-confirmed-loser behavior for the tested two-execution T15 envelope on this n8n instance. It does not claim arbitrary high-load or cross-backend guarantees.

### 18.3 T16 authorized receipt-resume — fresh A/B PASS

Before re-running T16, the conditional Queue update node `Update Queue From Verified Receipt` was given `alwaysOutputData=true`. This lets the already-delivered Queue scenario proceed to read-back when the conditional update correctly matches zero rows.

The two independent trigger paths now self-seed only their own exact synthetic fixtures:
- Queue A/B, Attempt A/B, and persisted Receipt A/B, all tagged `TEST-P4-T16-*`.
- Both Attempts start at `sent_pending_receipt` with `Receipt_Claim_Status=recovery_eligible`, an exact synthetic original owner execution ID, and recovery decision `authorize_resume`.
- A starts with Queue `sent_pending_receipt/sent`; B starts with Queue already `delivered/delivered`.
- No provider API, sender, live recipient, or message is involved.

A:
- Parent execution `4958`.
- Replay classifier: `safe_to_resume`, Queue pending, Attempt pending.
- Exact persisted receipt was recognized; Queue updated and read back as delivered; Attempt updated and read back as delivered.
- Final result: `receipt_reconciliation_status=verified`, Queue verification=verified, Attempt verification=verified, real send=false.

B:
- Parent execution `4959`.
- Replay classifier: `safe_to_resume`, `queue_final=true`, `attempt_pending=true`.
- Conditional Queue update matched zero rows because Queue was already delivered. Thanks to `alwaysOutputData=true`, read-back verified the existing final Queue and allowed the Attempt to be reconciled and verified delivered.
- Final result: `receipt_reconciliation_status=verified`, Queue verification=verified, Attempt verification=verified, real send=false.

T16 cleanup:
- Execution `4960` — `verified_clean`.
- Remaining fixtures: Receipt 0; Queue 0; Attempt 0; Recovery Queue 0; Recovery Attempt 0; Recovery Record 0.
- Exact table reads confirmed 0 T16 Queue, Attempt and Receipt rows.

Historic T16 evidence was also rechecked through Execution History (2026-11-06):
- Wrong original claim-owner ID and non-expired claim requests were blocked.
- Authorized expired-claim recovery for A and B was verified; both exact receipt replay scenarios completed.
- Expired dispatch claim with no Attempt was released to `queued_pending_scheduler/not_sent` only in synthetic-test mode.
- Expired dispatch claim with ambiguous Attempt/provider evidence remained `manual_reconciliation_required/unknown`, with one verified open Manual Recovery record, no automatic retry and no send.
- Historic cleanup execution `4242` verified zero receipts, queue actions, attempts, recovery queue rows, recovery attempts and recovery records.

### 18.4 Final operational safety and audit

- Final Inbox Ledger audit: Parent-independent audit execution `4961`; evidence row `Audit_Run_ID=PH4-POSTGRES-INBOX-FINAL-AUDIT-2026-11-09-01`, latest audit time `2026-11-10T07:00:09.504Z`.
- Audit result: **passed**; Ledger rows 0; synthetic fixture count 0; Primary Key present; Pending Index present; raw message-text column absent; raw-phone column absent.
- Phase 4 workflow search returned 86 workflows with **0 active**.
- Parent active executions with status new/running/waiting: **0**.
- Parent remains inactive, 494 nodes, and execution-data retention remains at the original safe settings: progress=false, manual execution list retained, successful/error payload retention=none.
- Contact Permission Resolver, inbound worker, atomic claim child, template resolver and acceptance harnesses remain inactive.
- No real SMS was sent or received during the 2026-11-10 targeted work; no Production API request, provider callback, Qdrant write, or credential/API-key probe was performed in that test session. This does not mean no historical Production read-only calls occurred; see Section 22 below.

### 18.5 Remaining real-use gates (not synthetic acceptance failures)

- Trusted, provider-specific SMS.ir production delivery-report retrieval and cryptographic callback verification.
- Approved Production sender/service plan and outbound sender adapter.
- Authoritative production business/customer/contact/consent data adapters.
- Production provider status/error mapping and explicit operator authorization for the first real send.
- Trusted production Reviewer identity/authorization for manual recovery decisions.

T15 and T16 internal synthetic recovery/concurrency paths are re-validated on the current workflow version. Production release remains blocked until the external gates above are verified.

## 19. SMS.ir inbound destination-line business routing — PASS (2026-11-10)

### 19.1 Design correction

The prior inbound sender resolver located a contact only by the sender mobile number. That was insufficient for a multi-business account where the same sender could exist under more than one business. SMS.ir's received-message response includes both the sender `Mobile` and destination `Number` (receiving line). The inbound path now resolves the destination line first and scopes the subsequent sender lookup to the single business established by that line.

Implementation:
- New registry: `Phase4_Inbound_Line_Registry` (`tFedTnXKUm4c8Gok`).
- Resolver: `Phase 4 — SMS.ir Inbound Sender and Consent Resolver` (`KVcYjDlzmSp90ebx`), now 9 nodes.
- The registry match must be unique, enabled, verified, effective, unexpired, provider/environment/channel matched, and explicitly marked `inbound_sms`.
- Sender contact matching is then constrained by both normalized sender destination and the resolved Business_ID.
- Missing, unmapped, duplicate, expired, disabled, unverified, or otherwise ineligible destination lines fail closed before customer-level command mutation.
- Only the opaque `Provider_Line_Reference` proceeds downstream. The actual destination line number is not exposed or persisted.
- Locked inbound intake parser now carries SMS.ir's `Number` field across the resolver boundary; raw number and message text remain discarded before inbox persistence. The existing destructive `/receive/latest` HTTP node remains disabled.

### 19.2 New targeted acceptance

- Harness: `Phase 4 — Inbound Destination Line Routing Acceptance (Synthetic Only)` (`ISWeJFRH6QF63oHG`), inactive.
- Evidence: `Phase4_Inbound_Line_Routing_Acceptance` (`M55D3fKkD5zUbfsz`).
- Test run: `PH4-INBOUND-LINE-ROUTING-2026-11-10-01`.
- Result: **5/5 passed**.
  1. A sender present in two businesses was correctly resolved to the business selected by the verified destination line.
  2. Unmapped destination line blocked.
  3. Duplicate destination-line registration blocked as ambiguous.
  4. Expired line blocked.
  5. Missing line blocked.
- Every case reported no raw line exposure, no raw phone persistence, no customer-state mutation, and no real send.
- The three synthetic registry groups (line, contact, business config) were deleted and read back; remaining rows = 0 for all three.
- Existing resolver's prior 15-case acceptance suite was not rerun.

### 19.3 Related parser evidence

- Existing evidence row `PH4-INBOUND-INT64-PARSER-2026-11-10-01`: **4/4 passed** for exact preservation of `ReceiveReturnId`, destination `Number`, sender `Mobile`, and parsing one synthetic inbound message.
- This is parser-fixture evidence only. The previous production live-receive probe returned an accessible endpoint with zero records; no real response containing an actual receiving line was inspected in this turn.

## 20. SMS.ir per-message delivery report contract — PASS (synthetic only, 2026-11-10)

### 20.1 Provider API shape and trust model

The inspected SMS.ir v1 API references describe the per-message report endpoint:
- `GET https://api.sms.ir/v1/send/{messageId}`.
- The report object includes `messageId`, `deliveryState`, `deliveryDateTime`, `sendDateTime`, and PII fields such as `mobile` and `messageText`.
- The report is a lookup/snapshot retrieved using the account API credential; it is not a signed callback event. The adapter therefore must not set `Signature_Verified=true`, invent a provider callback event ID, or send this result through the existing signed-callback validation contract unchanged.

Observed documentation references:
- SMS.ir endpoint/field documentation mirror: https://github.com/marsxx2/sms-ir-api/blob/main/docs/smsir-full.md
- Current v1 SDK report usage: https://github.com/farsidev/laravel-smsir
- Independent Go SDK DeliveryState enum: https://pkg.go.dev/github.com/darinehgroup/sms-ir-sdk-go
- Additional Go SDK status-code package: https://pkg.go.dev/github.com/1tzArad/sms_ir/statuscode

The state labels below are cross-checked against current community SDK references, not an independently confirmed SMS.ir vendor status-code support response. Preserve the raw numeric state and keep the mapping configurable/subject to provider confirmation before production.

### 20.2 Normalization policy

The synthetic report normalizer enforces exact `Attempt.Provider_Name=SMS.ir`, exact requested ID = Attempt.Provider_Message_ID, API envelope success, non-empty report data, exact returned `messageId`, and a recognized integer `deliveryState`.

| DeliveryState | Normalized classification | May assert device delivery? |
|---:|---|---|
| 1 | `delivered` / reached handset | Yes |
| 2 | `not_delivered_to_handset` | No |
| 3 | `carrier_received_pending_handset` | No |
| 4 | `not_received_by_carrier` | No |
| 5 | `operator_received_pending_handset` | No |
| 6 | `failed` | No |
| 7 | `blacklisted` | No |
| 8 | `unknown` | No |
| Null / missing / unknown code | blocked or unmapped | No |

Only code 1 sets `delivery_confirmed=true`. States 3 and 5 mean a telecom/operator hand-off, not handset delivery. The normalizer drops `mobile` and `messageText`, keeps signature verification false/not-applicable, and performs no queue/attempt mutation.

### 20.3 Synthetic acceptance result

- Harness: `Phase 4 — SMS.ir Delivery Report Contract Acceptance (Synthetic Only)` (`Ck6RX5Os7v9DNNYE`), inactive, 3 nodes, no HTTP node and no provider credential.
- Evidence table: `Phase4_SMSir_Delivery_Report_Contract_Acceptance` (`8zOrwb4WyfWsMlKa`).
- Final run: `PH4-SMSIR-DELIVERY-REPORT-CONTRACT-2026-11-10-02`.
- Result: **18/18 passed**.
- Covered all 8 codes, missing state, response ID mismatch, provider envelope failure, missing data, missing message ID, Attempt ID mismatch, provider mismatch, unmapped state, PascalCase aliases, and malformed optional delivery timestamp.
- `Delivered_Only_Code_1=true`; all eight states covered; PII excluded; signature_verified=false; automatic mutation=false; provider calls=false; real send=false.
- Run `...-01` is retained as a failed test-harness assertion run (10/18) caused by comparing the normalized status field for fail-closed responses. The assertion was corrected to compare `result_status` for blocked cases, and the final `...-02` run passed all 18. No claim of PASS is made for run `...-01`.

### 20.4 What this does not close

- No live `GET /v1/send/{messageId}` was executed and no production credential was tested.
- No schedule/poll cadence, provider rate limit, retention window, or account-plan permission has been established.
- This normalizer is not yet connected to a trusted poll-and-reconcile worker. A separate authenticated-report trust path is required; it must not impersonate a signed webhook.
- Provider confirmation of the numeric state mapping is still required before production queue transitions.

## 21. Post-T17/T18 operational state and remaining release gates — 2026-11-10

Fresh readback after the new work:
- Parent `n8n crm phase 4` (`4WbjLyw6AWo229Ym`) remains inactive, 494 nodes, with `saveExecutionProgress=false`, manual execution list enabled, and success/error execution payload retention disabled.
- Phase 4 workflow search returned 89 workflows and **0 active Phase 4 workflows**.
- No Production SMS send, inbound destructive read, API credential probe, webhook/callback, Qdrant write, or customer data mutation occurred.
- Destination-line acceptance and report-contract acceptance harnesses are inactive; the exact new line-routing fixture readbacks are zero.
- Previously passing suites T15, T16, receipt collision, contact permission, retry/dead-letter, and template resolver were not repeated.

Remaining production release gates (not failures of the synthetic suites):
1. Production-authoritative business/customer/contact/consent and purchase-event data adapters.
2. SMS.ir approved sender line, appropriate account/service plan, and the real outbound adapter with controlled first-send authorization.
3. Provider-confirmed delivery-state semantics, approved report lookup credential/permissions, polling cadence/rate-limit handling, and a separate authenticated report-poll reconciliation worker with exact Attempt correlation.
4. Trusted production Reviewer identity and authorization for manual recovery.
5. Final operator authorization for any first real send and a supervised end-to-end acceptance in the provider-approved environment.

Internal T17/T18 acceptance completed in this turn: **23 cases passed across the two targeted harnesses (5 destination-line routing + 18 report-normalization/correlation)**. The 18-case report suite deliberately overlaps some state-code coverage from the earlier 60-case provider suite; its incremental coverage is stricter Attempt/provider/message-ID correlation, PII exclusion, case aliases and fail-closed report errors. Do not count all 18 as wholly unique scenarios. Zero provider calls and zero sends occurred in these two harness executions.

## 22. Historical provider diagnostics and legacy-suite reconciliation — 2026-11-10

### 22.1 Historical Production read-only diagnostic (2026-11-08)

A fresh history lookup located execution `4666` of `SMS.ir — Production Read-only Diagnostics` (`krrvAmVY8jPOThVa`), started 2026-11-08T22:05:26Z:
- Sanitized credit result: HTTP 200, API status 1, authenticated=true.
- Sanitized sender-line result: HTTP 200, API status 1, authenticated=true, one sender line returned.
- The execution's retained/sanitized node evidence contains the credit and sender-line summaries; no raw line value is repeated here.
- Only the `Sanitize Production Credit Result` and `Sanitize Production Lines Result` nodes appear in this execution's run data. No Production message receive/report operation or POST send is evidenced by this execution.
- This was an authenticated Production read-only API check using the saved Production credential. It should not be described as “no Production API request ever occurred.” No SMS send is indicated.

The 2026-11-10 T17/T18 work itself did not call SMS.ir, use a provider credential, send a message, fetch a live delivery report, or read live inbound SMS.

### 22.2 Earlier provider synthetic contract suite reviewed; not rerun

- Existing workflow: `SMS.ir — Provider Contract Synthetic Tests` (`yLBZptgs2CT8spK6`).
- Historical execution `4164` (2026-11-04) completed **60/60** with `provider_calls=0`, `real_send_performed=false`, and `real_customer_data_used=false`.
- That suite already covered many overlapping local cases: template parameter validation, STOP/re-consent gates, delivery-state classification, exact `messageId` report correlation and mismatch rejection, API-envelope rejection, duplicate event handling, callback trust, retry/error classification, and five generic message patterns.
- It was read only and was not rerun during T17/T18.
- Review found an internal inconsistency in the legacy test source: the shared delivery classifier maps state 8 to `unknown`, but the report validator treated any state >7 as out of range while a separate test also called state 8 unknown.
- The legacy synthetic suite source has now been corrected to accept deliveryState 1–8 and use state 9 as the out-of-range rejection fixture. The legacy 60-case workflow was **not rerun** after this source-only correction. The separate T18 18-case contract acceptance already covered all 8 states, exact Attempt/Provider_Message_ID binding, PII exclusion, and fail-closed behavior.
- Because the older suite overlapped the state matrix, no further state-only report test should be added. Future work should focus on the authenticated report-poll/reconciliation adapter and live provider confirmation, not another synthetic state-code matrix.

### 22.3 Final operational interpretation

- Historical Production credit/line GETs (execution 4666) are acknowledged as prior read-only diagnostics.
- Historical Sandbox and synthetic test activity does not establish Production sender/template approval.
- No Production POST, real send, or live inbound destructive read was performed in the 2026-11-10 T17/T18 work.
- The current report remains a synthetic normalizer contract only; it is not a production poller and does not authorize queue mutation.


## 23. Outbound sender and authenticated report-poller build — 2026-11-10

### 23.1 Synthetic business-source census

The read-only Google Sheets source-readiness workflow (cgGWU0eF0EGAxGMz) was extended to list tab metadata and read only headers/counts/status distributions. Customer values, phone numbers, message text and purchase values were not emitted; the spreadsheet was not modified and Qdrant was not written.

The workbook has 29 tabs. The test-pack tabs contain a descriptive title row, a descriptive note row, and a blank spacer row before the actual headers. The final header-aware census returned:

| Source tab | Data records | Columns | Key status facts |
|---|---:|---:|---|
| Business_Config | 2 | 24 | Test-only business configuration |
| Customers | 32 | 26 | Test-only synthetic customers |
| Purchases | 71 | 22 | 67 completed, 1 returned, 1 cancelled, 1 pending, 1 partially refunded |
| Purchase_Items | 142 | 16 | Synthetic purchase-line history |
| Customer_Events | 48 | 14 | Lifecycle/support/service scenarios |
| Contact_Permissions | 42 | 14 | 30 granted, 7 revoked, 2 unknown, 2 expired, 1 pending |
| Business_Profile | 0 | 29 | Empty |
| Pilot_Business_Config | 0 | 20 | Empty |
| Pilot_Contacts | 0 | 14 | Empty |
| Pilot_Contact_Permissions | 0 | 18 | Empty |
| Pilot_Event_Inbox | 0 | 24 | Empty |
| Pilot_Customer_State | 0 | 22 | Empty |
| Pilot_Channel_Identity_Map | 0 | 15 | Empty |
| Pilot_Contact_Endpoints | 0 | 14 | Empty |
| Pilot_Purchases | 0 | 16 | Empty |
| Pilot_Purchase_Items | 0 | 13 | Empty |
| Pilot_Service_History | 0 | 17 | Empty |

The README and Business_Config tab explicitly describe the workbook data as simulation-only. This proves the test-pack source is populated and useful for contract testing; it does not make those rows production-authoritative. The production source-data release gate remains open.

### 23.2 Separate locked outbound sender adapter

Created in the Phase 4 n8n project:

- Workflow: Phase 4 — SMS.ir Outbound Sender Adapter (Locked) — zYwfMU6WC4HgqDc2.
- Sender registry: Phase4_Outbound_Line_Registry — uByqzTGQxja9NmVl.
- Sender acceptance evidence table: Phase4_Outbound_Sender_Acceptance — nMcaAaHK0ISCnwA1.
- Existing Sandbox credential sms.ir api sandbox and Production credential SMS.ir API Production were attached only to their respective disabled POST nodes.

The adapter contract accepts one recipient per Attempt and supports SMS.ir bulk (one mobile in the mobiles array) or a pre-approved Verify template. It requires exact parent Attempt identity, durable Attempt persistence, a verified claim, current consent, non-opted-out contact, verified source event, exact business/environment/channel sender-line registration, approved service plan, method eligibility, opt-out policy reference, message-policy approval reference, and the matching n8n credential reference.

The raw destination is obtained only by the restricted ephemeral resolver immediately before dispatch. It is not written to the Queue or Attempt. That resolver (tMvw55ND8RGM1Uh2) is caller-restricted to the sender adapter, has execution payload retention disabled, and its missing-contact synthetic test passed 1/1 (execution 4983): no destination was returned or persisted.

The sender adapter's static authorization field is forced to false; both Sandbox and Production POST nodes remain disabled. A live parent handoff that reaches this child is designed to mark the exact pre-persisted Attempt blocked_before_send, verify the Attempt read-back, and return the result to the parent for exact Queue claim release and Queue read-back. The synthetic contract test after adding this live handoff branch passed 9/9 (execution 4990); it used only synthetic fixtures and did not execute the live parent-handoff branch.

### 23.3 Independent locked report poller

Created separately:

- Workflow: Phase 4 — SMS.ir Delivery Report Poller and Attempt Correlator (Locked) — 2rlMlzo1YZHG0Swq.
- Acceptance table: Phase4_Delivery_Report_Poll_Acceptance — zk3V3XrCxzHmiTXk.

The poller accepts an Attempt_ID, reads the exact persisted Attempt, requires Attempt_Status=sent_pending_receipt, a numeric provider message ID, SMS.ir provider, SMS channel, account reference, environment and method, then requires one exact outbound-account/sender-registry row for the same business and environment. The registry schema now includes explicit fields for report-lookup approval, report approval reference, delivery-state mapping approval/reference, poll interval and per-minute rate limit.

The report poller remains restricted to the sender adapter as its only caller. The Sandbox and Production GET /v1/send/{messageId} nodes are both disabled and the independent report-lookup authorization field is statically false. Its missing-Attempt acceptance passed 1/1 (execution 4989): no provider call, no Queue/Attempt mutation, no send, no PII exposure and no signature assertion.

The poller treats the result as an authenticated report lookup, not a signed callback: signature_verified=false, signature_verification_method=not_applicable_authenticated_report_lookup. It strips mobile and messageText, verifies the returned messageId against the persisted Attempt, and does not mutate Queue/Attempt. Poll cadence, rate limit, report permission, and delivery-state mapping still need SMS.ir confirmation.

Additional non-vendor-hosted API references inspected on 2026-11-10:
- https://github.com/ali-toghiani/sms-ir-mcp/blob/main/docs/API.md
- https://github.com/Goldis-Team/SmsProvidersSdk
- https://github.com/marsxx2/sms-ir-api/blob/main/docs/smsir-full.md

These references document the v1 bulk/verify/report endpoints and the X-API-KEY header, but are not a substitute for provider confirmation. The numeric deliveryState mapping is still not vendor-authoritatively confirmed.

### 23.4 Parent dispatch integration and current safety state

The parent workflow (4WbjLyw6AWo229Ym) was extended so the live due worker reads the outbound sender registry together with business configuration and current contact-permission results. Its due-action resolver requires a unique eligible SMS.ir outbound line and exact environment/method match before marking sender runtime ready. The pre-send gate now distinguishes provider-send readiness from the explicit no-sender finalization path.

After a successful pre-send Attempt insert and exact read-back, the parent has a provider-runtime branch that calls the restricted SMS.ir sender child. The child hard-lock path feeds a parent Queue-finalization/read-back branch. The durable Attempt schema now includes Provider_Environment and Provider_Method, in addition to the existing Provider_Account_Reference and Provider_Message_ID fields.

The parent workflow was not manually executed or activated during this work. No SMS.ir request was made, no real SMS was sent, no real contact or purchase row was imported from the test pack, and no production sender/report gate was marked approved.

A temporary n8n connector outage occurred while applying the last defensive transport-error and Queue-readback refinements. Those final settings and the latest parent/sender definitions require a fresh read-back after connector recovery before this section can be considered final deployment verification. Do not infer that those last refinements were applied from the attempted call alone.

### 23.5 Five real-use release gates — unchanged count

The build work improves the internal implementation of gates 2 and 3 but does not close any external release gate:

1. Authoritative production source data: real business profile/config, customer/contact identity, consent and purchase/event adapters; the current workbook is synthetic-only.
2. Approved SMS.ir sender setup: production sender line, service plan, sender/pattern approvals, message/opt-out policy approval, credential/line registry and controlled first-send authorization.
3. Provider-confirmed delivery reporting: report-lookup permission, deliveryState semantics, rate limits, polling cadence/retention, and authorization to run the distinct authenticated report-poll reconciliation path.
4. Trusted production Reviewer: real identity and authorization model for manual recovery.
5. Operator release and supervised acceptance: explicit authorization for the first real send and provider-approved end-to-end production acceptance.

No new production release gate was closed by synthetic test success. All live outbound and report nodes remain intended to stay disabled until the applicable gates are independently evidenced.


### 23.6 SMS.ir Verify versus Bulk sender-identity correction — 2026-11-10

A further API-contract review found that the two send methods must not share one identical sender-line requirement:

- `POST /v1/send/bulk` includes `lineNumber`, `messageText`, `mobiles[]`, and `sendDateTime`. A unique enabled/verified outbound line and matching line number must be supplied.
- `POST /v1/send/verify` includes `mobile`, numeric `templateId`, and named `parameters[{name,value}]`; its documented request has no `lineNumber` field. The Verify template is preconfigured in the SMS.ir panel and determines the service-line identity/template context. The implementation should bind the selected approved template and its sender identity/reference instead of requiring or injecting a Bulk `lineNumber` into Verify.

Cross-check references (non-vendor-hosted):
- SMS.ir v1 documentation mirror describes the Verify request body and service-line/template workflow: https://github.com/marsxx2/sms-ir-api/blob/main/docs/smsir-full.md
- SMS.ir Go SDK reference demonstrates `SendVerify(Mobile, TemplateID, Parameters)` separately from `SendBulk(LineNumber, MessageText, Mobiles)`: https://pkg.go.dev/github.com/darinehgroup/sms-ir-sdk-go
- Goldis Team SDK explicitly notes that Verify has no line parameter and that the template owns the line: https://github.com/Goldis-Team/SmsProvidersSdk

This is a contract-level correction, not a live-provider confirmation. The current locked sender implementation must be re-read and corrected before it is eligible for final deployment verification: keep line-number validation/payload only on Bulk; for Verify require an exact verified template registry record, numeric Template_ID, named parameter schema/value checks, template approval/version, and the template-bound sender identity. Do not invent a line number for Verify. Both POST nodes remain disabled and no live send was attempted.

The n8n connector was unavailable during this final correction attempt. Therefore this code correction is recorded as **pending n8n application/read-back**, not as an applied change or PASS. This does not close release gate 2.


## 24. Outbound build, ephemeral recipient resolution, report poller and source-pack census — 2026-11-10

This section records the additional work completed in the current continuation. The evidence below is separate from sections 23.1–23.6; do not rerun its completed synthetic suites unless the relevant implementation changes.

### 24.1 Exact source-pack census — PASS (read-only; synthetic-only source)

The read-only source-readiness workflow `Phase 4 — Business Source Readiness Batch Read (Read Only)` (`cgGWU0eF0EGAxGMz`) was expanded to:
- enumerate spreadsheet tab names using metadata-only Sheets API fields;
- read the known business, customer, purchase, event, permission and Pilot_* ranges in one read-only batch;
- detect the actual title row, descriptive subtitle row and blank spacer row before the header row;
- return only header names, counts, selected status distributions and synthetic classification metadata; it does not emit raw row values.

Latest successful census execution: `4988` (2026-11-10). Accurate record counts after skipping the two descriptive rows and blank spacer row:

| Tab | Records | Columns |
|---|---:|---:|
| Business_Config | 2 | 24 |
| Customers | 32 | 26 |
| Purchases | 71 | 22 |
| Purchase_Items | 142 | 16 |
| Customer_Events | 48 | 14 |
| Contact_Permissions | 42 | 14 |
| Business_Profile | 0 | 29 |
| Pilot_Business_Config | 0 | 20 |
| Pilot_Contacts | 0 | 14 |
| Pilot_Contact_Permissions | 0 | 18 |
| Pilot_Event_Inbox | 0 | 24 |
| Pilot_Customer_State | 0 | 22 |
| Pilot_Channel_Identity_Map | 0 | 15 |
| Pilot_Contact_Endpoints | 0 | 14 |
| Pilot_Purchases | 0 | 16 |
| Pilot_Purchase_Items | 0 | 13 |
| Pilot_Service_History | 0 | 17 |

Permission-state distribution in the 42 synthetic Contact_Permissions rows: 30 granted, 7 revoked, 2 unknown, 2 expired, 1 pending. Purchase-state distribution: 67 completed, 1 returned, 1 cancelled, 1 pending, 1 partially refunded.

The workbook README and Business_Config description explicitly classify these data as simulation/test-only. This source is useful for testing mapping, status and consent handling; it is not a production-authoritative customer, purchase or consent source. No spreadsheet rows were changed, no raw names/mobile/message values were emitted, and no Qdrant writes occurred. The earlier rough row counts that counted the title/description rows are superseded by the corrected counts above.

### 24.2 Locked outbound sender adapter — synthetic contract acceptance

The existing independent sender adapter is `Phase 4 — SMS.ir Outbound Sender Adapter (Locked)` (`zYwfMU6WC4HgqDc2`). Its initial 9-case synthetic acceptance was run as execution `4982`: 9/9 PASS. The cases include valid Bulk and Verify input contracts and blocks for missing consent, opt-out, stale consent, invalid destination, unverified line, unpersisted Attempt and unapproved template. The harness asserts the static lock outcome, no Provider call, no real send, and no raw PII/request-payload exposure.

New registry/evidence objects created in this continuation:
- `Phase4_Outbound_Line_Registry` (`uByqzTGQxja9NmVl`).
- `Phase4_Outbound_Sender_Acceptance` (`nMcaAaHK0ISCnwA1`); evidence run `PH4-SMSIR-OUTBOUND-SENDER-LOCKED-2026-11-10-01` inserted with 9/9 PASS.

The registry is initially empty. It is intended to require a unique exact business/provider/environment/channel registration, verified sender line, approved plan, provider approval references, explicit Bulk/Verify eligibility, opt-out policy evidence and effective dates. The Sandbox and Production POST nodes were disabled and the corresponding existing credentials were attached to the correct disabled nodes. The adapter was read back inactive with execution-progress and success/error-payload retention disabled; its static manual-send authorization is forced false.

**Important correction still required before deployment verification:** SMS.ir Bulk and Verify have different sender-identity contracts. Bulk includes `lineNumber`; Verify does not. Verify requires a numeric pre-approved template ID, named parameters and a verified template-bound sender identity. The sender adapter created earlier in this continuation still applies a line-number requirement in a shared validation/resolution path. Do not treat the 9/9 synthetic result as proof that the Verify path is release-ready. Section 23.6 remains authoritative for this required correction. In addition, the first-authored line-resolver code in this continuation referenced a generic trigger node name instead of the actual `Execute Workflow Trigger — Parent Handoff` name; the live sender handoff must be re-read and this reference verified/corrected before it can be considered deployable. No real parent handoff or send was executed.

### 24.3 Ephemeral recipient resolver — PASS (missing-contact privacy case)

Created `Phase 4 — Ephemeral SMS Recipient Resolver (Locked)` (`tMvw55ND8RGM1Uh2`), an internal sub-workflow callable only by the sender adapter (`zYwfMU6WC4HgqDc2`). Execution payload retention is disabled. Its dispatch path re-reads the current exact Business_ID + Customer_ID + SMS permission and checks a single verified, provenance-backed, current, effective and unexpired consent row with no opt-out/suppression. Only on a valid match does it release the destination transiently to its immediate sender caller. The destination must not be written to Queue or Attempt.

Synthetic missing-contact test execution `4983`: 1/1 PASS. No destination was returned or persisted; no Provider call and no real send occurred. This is only the missing-match privacy case, not a complete matrix of positive, duplicate, stale, revoked, expired and cross-business resolver behavior.

### 24.4 Attempt schema extension

The `Phase4_Message_Attempts` table (`GGkGEg92l0bmNjRI`) received two columns:
- `Provider_Environment` (string)
- `Provider_Method` (string)

The parent nodes `Build Operational Message Attempt Before Send` and `Insert Operational Message Attempt Before Send` were patched to carry/map these values into the persisted Attempt. The update operation returned success and left the parent at 494 nodes. A fresh parent definition/read-back could not be completed from this continuation because the n8n connector subsequently timed out; therefore verify the latest code and field mappings before treating the parent schema patch as final deployment-verified. Missing provider environment/method must remain a fail-closed condition for report polling.

### 24.5 Independent locked authenticated report poller — missing-Attempt PASS

Created `Phase 4 — SMS.ir Delivery Report Poller and Attempt Correlator (Locked)` (`2rlMlzo1YZHG0Swq`), plus evidence table `Phase4_Delivery_Report_Poll_Acceptance` (`zk3V3XrCxzHmiTXk`). It is a distinct authenticated report lookup path, not a signed callback path.

The intended flow accepts an Attempt_ID, reads exactly one persisted Attempt, requires `Attempt_Status=sent_pending_receipt`, SMS.ir, SMS channel, a numeric persisted Provider_Message_ID, Provider_Account_Reference, Provider_Environment and Provider_Method, then resolves one matching outbound account/line registration for the same business and environment. The report result must match the same persisted message ID. The normalizer drops returned mobile/messageText, preserves deliveryState, and marks signature verification as false/not-applicable. The report normalizer does not mutate Queue or Attempt and must not permit an automatic resend.

Missing-Attempt test execution `4989`: 1/1 PASS. It returned blocked/no-provider-call; no Queue/Attempt mutation, send, PII exposure or signature assertion occurred. The poller was read back inactive; its Sandbox and Production GET nodes were disabled, existing corresponding SMS.ir credentials attached, caller allow-list restricted to the sender adapter, and the report-lookup authorization flag hard-coded false. No actual GET report request or scheduled polling occurred.

### 24.6 Current n8n read-back limitation and stop conditions

After the successful changes/tests above, calls to read the latest full parent/sender/poller definitions from the n8n connector timed out. Do not infer that attempted later reads or unconfirmed refinements succeeded. Re-read these objects before any further mutation:
- parent `4WbjLyw6AWo229Ym`;
- sender adapter `zYwfMU6WC4HgqDc2`;
- ephemeral recipient resolver `tMvw55ND8RGM1Uh2`;
- report poller `2rlMlzo1YZHG0Swq`;
- source-readiness workflow `cgGWU0eF0EGAxGMz`.

Required verification after connector recovery:
1. Confirm sender's exact Execute Workflow Trigger reference and its live parent handoff/Attempt read-back/Queue read-back branch.
2. Correctly separate Bulk and Verify: Bulk-only lineNumber; Verify exact approved template and template-bound sender identity, no lineNumber.
3. Confirm per-attempt Provider_Environment and Provider_Method really persist and are passed unchanged to both sender and report poller.
4. Confirm report-poll account registry has the report-lookup approval, polling cadence/rate limit and delivery-state mapping approval fields described in the current design; do not infer these fields exist from a failed update.
5. Keep all workflows inactive, both POST nodes disabled, both GET nodes disabled, sender/report locks false, and do not call provider APIs.

The five external real-use release gates remain open as in section 23.5. No real SMS was sent/received, no real customer/purchase row was imported, no live SMS.ir delivery report was fetched, and no Production send was attempted in this work.
