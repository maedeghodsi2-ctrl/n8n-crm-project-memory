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

The independent guide and Go client warn that `receive/latest` is a destructive read: each returned receive is made read and is available through that endpoint only once. They describe `receive/live` as the current-day list including read and unread messages, and `receive/archive` as previous-day history. These semantics should be treated as provisional until SMS.ir confirms them in writing.

There is also a response-model discrepancy:
- The SMS.ir .NET SDK uses `ReceivedMessageResult[]` for latest, live and archive, and that model declares `ReceiveReturnId`.
- The independent Go SDK states that the live/today response does not populate `ReceiveReturnId` (it remains zero), while latest and archive do include it.

No non-empty live/ latest sample was available in the Production probe to resolve the difference. Do not assume that live returns a usable receive ID.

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
1. Does the Production account and exact line returned by `GET /v1/line` support inbound replies?
2. Does the line fall under a service, advertising, shared, or another sender class?
3. Is the current plan entitled to receive via `receive/live`, `receive/latest` and `receive/archive`?
4. Does `receive/live` include `ReceiveReturnId` in the actual response? If not, what unique/collision-safe receive key should clients use?
5. Is `receive/latest` destructive exactly as the independent guide says, and can failed downstream persistence be recovered?
6. What are retention, max `count`/page size, pagination ordering, API rate limits and recommended polling frequency?
7. How are incoming `11` and `12` handled by SMS.ir and the mobile operator? Are these messages visible in the receive APIs?
8. Which approved service/informational message classes and Verify templates are allowed on the account? Which sender identity/line is bound to each template?
9. What explicit permission evidence and suffix are required for the user's proposed pilot invitation and follow-up categories?

## 5. SMS.ir support status

Existing thread:
- Thread ID: `1a195a4cb75892a4`
- Recipient: `info@sms.ir`
- Four outbound messages; most recent sent on 2026-11-08.
- No inbound reply in the retrieved thread.
- No new escalation sent during this pass.
- No claim that a panel ticket exists.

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
