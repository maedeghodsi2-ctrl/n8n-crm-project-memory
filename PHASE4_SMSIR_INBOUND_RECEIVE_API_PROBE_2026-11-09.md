# Phase 4 — SMS.ir Production Inbound Receive API Probe (2026-11-09)

## Executive result

**PARTIAL PASS — the Production credential can call SMS.ir's latest-incoming-receive endpoint.** The request `GET /v1/receive/latest?count=1` returned HTTP 200 and SMS.ir API status 1. The returned record count was 0.

This proves authenticated endpoint access from the current n8n instance. It does **not** prove that the account's listed sender line is enabled to receive replies, that a handset-originated reply will appear in this API, or that inbound commands have been processed end to end. No inbound message was present in the provider response at the time of this probe.

No SMS was sent. No HTTP POST was made. No workflow was published or activated.

## 1. Provider SDK contract found

The SMS.ir-maintained .NET SDK exposes these receive operations:

- Latest receives: `receive/latest?count={count}`
- Live receives: `receive/live?pageNumber={pageNumber}&pageSize={pageSize}`
- Archived receives: `receive/archive?pageNumber={pageNumber}&pageSize={pageSize}`, with optional `fromDate` and `toDate`.

The SDK's `ReceivedMessageResult` model contains:
- `ReceiveReturnId`
- `MessageText`
- `Number`
- `Mobile`
- `ReceivedDateTime`

Relevant public source files:
- https://github.com/IPeCompany/SmsPanelV2.DotNet
- https://github.com/IPeCompany/SmsPanelV2.DotNetFramework/blob/main/IPE.SmsIrClient/Routes/ReceiveRoutes.cs
- https://github.com/IPeCompany/SmsPanelV2.DotNetFramework/blob/main/IPE.SmsIrClient/Models/Results/ReceivedMessageResult.cs
- https://github.com/IPeCompany/SmsPanelV2.DotNetFramework/blob/main/IPE.SmsIrClient/Routes/SendRoutes.cs

The SDK is strong technical evidence for endpoint paths and response model shape. It is not proof of current plan entitlements, line permissions, provider-side retention, rate limits or the account's regulatory classification.

## 2. n8n implementation and probe

Production credential:
- Name: `SMS.ir API Production`
- n8n credential type: `httpHeaderAuth`
- Secret value was not retrieved, displayed or copied.

Diagnostic workflow:
- Name: `SMS.ir — Production Read-only Diagnostics`
- ID: `krrvAmVY8jPOThVa`
- Current version after this change: `7468d93e-75e4-4dcc-acab-e284da99c8dc`
- Nodes: 8
- Active: `false`

Added nodes:
1. `GET Production Latest Incoming SMS — Count 1 Only`
2. `Sanitize Incoming SMS Probe — No Message or Number Output`
3. `Record Sanitized Production Receive Probe`

The diagnostic now calls only:
- `GET /v1/credit`
- `GET /v1/line`
- `GET /v1/receive/latest?count=1`

The inbound branch exposes and stores only HTTP status, API status, record count, observed field names (when a record exists), timestamp and explicit privacy flags. It excludes message content and both phone-number fields.

Execution-data settings:
- `saveManualExecutions=false`
- `saveExecutionProgress=false`
- `saveDataErrorExecution=none`
- `saveDataSuccessExecution=none`

The workflow remains manual-only and inactive. It has no sender node and no POST request.

### Probe evidence

Dedicated n8n evidence table:
- Name: `Phase4_SMSir_Provider_Diagnostic_Evidence`
- ID: `mdrSNRDM4dHfZjMg`

Probe row:
- Probe ID: `SMSIR-PROD-RECEIVE-PROBE-2026-11-09-01`
- Endpoint: `GET /v1/receive/latest?count=1`
- HTTP status: `200`
- API status: `1`
- Record count: `0`
- Result: `endpoint_accessible_no_recent_records`
- `Message_Content_Exposed=false`
- `Phone_Numbers_Exposed=false`

The safe evidence row was independently read back from the Data Table.

**Interpretation:** authenticated endpoint access is proven. Actual inbound handset reply receipt is not yet proven because the provider returned zero messages.

## 3. What this resolves — and what it does not

Resolved:
- A receive API route exists in the SMS.ir-maintained SDK.
- The current Production credential successfully called the latest-receives route.
- The endpoint returned a successful API response.
- The diagnostic can retain minimal evidence without storing message text or sender/recipient numbers.
- A polling-based inbound architecture is technically plausible; a webhook is not required for the first diagnostic.

Still open:
1. Whether the Production line listed by `GET /v1/line` is eligible for incoming SMS replies.
2. Whether messages sent to that line are returned by `receive/latest`, `receive/live` and/or archive.
3. Whether SMS.ir or the operator automatically handles `11` / `لغو ۱۱`, and whether such messages are also exposed through the receive API.
4. Whether `ReceiveReturnId` is globally unique, stable across latest/live/archive reads, and suitable as an idempotency key.
5. Receive-history retention, maximum `count`, pagination behavior, API rate limits and recommended polling cadence.
6. Whether incoming-message retrieval is included in this account's current plan and API key permissions.
7. Provider-approved sender identity, service/promotional classification, Verify template binding, message-purpose eligibility, opt-out suffix behavior and delivery-report state semantics for outbound messages.

## 4. Required inbound design before activation

Do not create a production polling schedule or activate the workflow until SMS.ir confirms inbound line and polling limits.

The intended processor contract should:
- Use `ReceiveReturnId` as a candidate idempotency key, subject to vendor confirmation.
- Preserve event time and exact message source/destination in a restricted PII-handling path.
- Normalize Persian/Arabic digits and common Persian/Arabic character variants before command comparison.
- Match exact normalized commands only; never trigger on substrings or fuzzy matches.
- Treat `آبی` as immediate internal CRM suppression.
- Treat `11` / `۱۱` as provider/regulatory opt-out and block dispatch immediately, while preserving its distinct source and reason.
- Never treat `12` / `۱۲` alone as sufficient CRM consent. Re-consent should require the explicit CRM command or other separately verified consent event.
- Accept `قرمز` as explicit CRM opt-in only after matching the sender to the appropriate invitation/authorization path and recording the evidence.
- Keep unknown senders outside the invited-contact list. They must not be silently added to the opted-in CRM audience.
- Avoid duplicate welcome responses when the same receive record is read more than once.

These are design requirements, not yet implemented or accepted.

## 5. User/provider contact status

The existing support email thread remains:
- Thread ID: `1a195a4cb75892a4`
- Recipient: `info@sms.ir`
- Four outbound messages are present, the latest on 2026-11-08.
- No inbound reply was found in the retrieved thread.
- No new follow-up was sent during this diagnostic pass.
- No claim is made that a support ticket was created in the SMS.ir panel.

The next provider follow-up should request written answers to the exact inbound questions in section 3, especially line eligibility, ReceiveReturnId semantics, retention, rate limits and STOP handling. Do not send another escalation immediately after the 2026-11-08 message.

## 6. Current release state

- Main Phase 4 parent `n8n crm phase 4`, ID `4WbjLyw6AWo229Ym`: 473 nodes, inactive, draft version `36f3b964-282b-424f-a1e2-839831f43066`.
- Production diagnostics: 8 nodes, inactive.
- Message Template Resolver: inactive; registry remains empty.
- No real SMS sent.
- No provider POST executed.
- No real customer data or message content captured in the diagnostic evidence table.
- No workflow published or activated.

## 7. Remaining bounded work

1. Obtain written SMS.ir confirmation for receive-line eligibility, rate limits, retention, deduplication semantics and opt-out handling.
2. If provider confirms the route, create an **inactive synthetic-only** inbound processor acceptance harness for exact command normalization, deduplication, invited-vs-unknown sender routing, opt-out precedence and re-consent rules.
3. Only after those tests pass, design the live polling mechanism and operational data model.
4. Keep actual handset testing and any outbound SMS behind a separate explicit authorization. No production send is implied by this report.
