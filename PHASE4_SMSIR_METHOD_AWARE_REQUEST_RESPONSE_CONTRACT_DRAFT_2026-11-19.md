# Phase 4 — SMS.ir Method-Aware Request, Routing, Error and Receipt Contract
**Date:** 2026-11-19  
**Status:** DESIGN DRAFT + 22/22 ISOLATED SYNTHETIC REFERENCE CHECKS — NO LIVE PROVIDER CALL  
**Related decision:** DEC-27  
**Scope:** Personal one-time smoke-test path and future Phase 4 SMS.ir adapter. This document does not authorize any send, read, report lookup, registry write, credential change or workflow activation.

## 1. Evidence sources and confidence

### First-party SMS.ir evidence
1. SMS.ir's official OTP feature page explains that Verify/OTP uses predefined templates, dynamic template parameters, and service lines; it also describes creating custom templates in the Programmer → Fast Send panel area. It explicitly says the system can send different custom template messages, not only a numeric OTP.  
   https://sms.ir/feature/پیامک-otp/
2. The first-party IPeCompany TypeScript SDK exposes separate methods:
   - `sendBulk(messageText, mobiles, sendDateTime?, customLineNumber?)`
   - `sendVerifyCode(mobile, templateId, parameters)`
   - `reportMessage(messageId)`
   - `getCredit()` and `getLineNumbers()`  
   https://github.com/IPeCompany/SmsPanelV2.TypeScript
3. The first-party IPeCompany Laravel SDK documents Bulk and Like-to-Like calls with a `line_number`, and Verify with only recipient, template ID and parameters.  
   https://github.com/IPeCompany/SmsPanelV2.Laravel/blob/main/Send.md
4. The official REST reference is https://sms.ir/rest-api/ . It timed out during this live web recheck; the existing project provider-requirements record already contains a prior direct review of its Verify/report/error contract. The current method separation above is corroborated by SMS.ir's own published feature page and first-party SDKs.

### Secondary/non-first-party notes
The independent `marsxx2/sms-ir-api` guide says Verify parameter values are capped at 25 characters, lists response status codes (including 113/114/119/123/124), and records the practical observation that `GET /v1/credit` may return remaining SMS count rather than a monetary wallet balance. This guide labels itself unofficial. Treat these details as conservative adapter guards or diagnostic hints until the authenticated account/panel or SMS.ir support confirms the behavior:
https://github.com/marsxx2/sms-ir-api/blob/main/docs/smsir-full.md

## 2. Two distinct supported request methods

### A. Verify — pre-approved template through service routing

Canonical endpoint:
- `POST https://api.sms.ir/v1/send/verify`
- Authentication: `X-API-KEY` header.
- Body shape: `mobile`, numeric `templateId`, and `parameters: [{name,value}]`.
- No `lineNumber` field is part of this Verify request body.
- The template is created/selected in the provider panel and determines the message text and dynamic placeholder names.
- Verify uses provider service-line routing. The internal line/policy reference is evidence that the selected service route and purpose are approved; it is **not** a numeric sender-line parameter to append to the Verify body.

The request must be constructed from the exact approved panel template:
- `templateId` must be the positive provider-issued numeric ID.
- Parameter names must exactly match the panel template keys (case-sensitive after the provider's declared normalization rules; do not guess).
- Every required placeholder must be supplied exactly once.
- No undeclared parameter may be sent.
- Values are strings and must pass the strict configured length limit. Until account-specific confirmation changes this, use 25 characters as the conservative limit and fail closed over it.
- Do not send an arbitrary replacement text body to Verify.
- Provider-side service routing and message-purpose approval must be separately evidenced; use of Verify alone does not authorize marketing or all lifecycle messages.

### B. Bulk with exactly one recipient — explicit line-based free text

Canonical endpoint:
- `POST https://api.sms.ir/v1/send/bulk`
- Authentication: `X-API-KEY` header.
- Body contains `lineNumber`, `messageText`, `mobiles`, and optional `sendDateTime`.
- For the personal smoke test, `mobiles` must contain exactly one destination and `sendDateTime` must be null/omitted (immediate only).
- The numeric `lineNumber` must be in the latest verified `GET /v1/line` result and independently registered/approved for the exact message purpose and account.
- A line returned from `GET /v1/line` is provider-side availability evidence, not proof that its class/purpose is authorized for this content.
- The one-recipient application guard must block arrays containing 0 or more than 1 mobile; do not expose a batch/broadcast path from the smoke-test capability.

### Excluded method
Do not use legacy `GET/POST /v1/send` URL-based sending for this workflow. Its older contract places username/API password, line and recipient/text in query parameters and differs from the API-key header path. Avoid putting credentials or PII into URLs, request logs, proxy logs or browser history.

## 3. Method-specific routing evidence model

Do not make the presence of a numeric lineNumber a universal prerequisite for every method.

| Internal evidence | Verify | Bulk single-recipient |
|---|---|---|
| Approved provider account | Required | Required |
| Provider template ID + exact parameter schema | Required | Not used by this method |
| Service-route / service-line policy evidence | Required | Not used as the explicit request line |
| Numeric sender line from current `GET /line` | Not a Verify request field; do not inject into body | Required |
| Outbound Line Registry reference | Must identify/attest the applicable service route and purpose, not be misrepresented as the request body lineNumber | Must resolve to the exact numeric line and purpose approval |
| Message-purpose/audience approval | Required | Required |
| One-message cap / one-time authorization | Required | Required |

The Phase 4 Outbound Line Registry may continue to hold the provider routing/approval reference for both methods, but the adapter must keep these two meanings explicit. Do not create a false equivalence between `Provider_Line_Reference` and a request `lineNumber` for Verify.

## 4. Cost/credit semantics

- The last successful read-only Production preflight returned numeric `GET /v1/credit` data = `10`.
- The official SDK names this method `getCredit()` and describes it as account credit/balance; it does not by itself establish whether the numeric unit is monetary or message-count.
- The secondary guide reports a practical observation that the value may correspond to remaining SMS count, but it is not first-party evidence and may vary by account/plan.
- Therefore store/display the raw numeric API value as `provider_credit_value=10`, with `credit_semantics=unverified`; do not call it ten messages, ten Rials or a confirmed spendable amount.
- A real one-message send still requires account-specific plan eligibility and a known one-message cost/cap. The send response's `data.cost` is an after-send charge and must not be mistaken for a pre-send authorization.
- If cost is absent, malformed or over the approved cap after acceptance, mark the dispatch accepted/review-required as appropriate; never retry the message to correct a cost mismatch.

## 5. Provider response handling

For both methods:
- HTTP success alone is not enough; require API `status=1`.
- Verify success returns `data.messageId` and `data.cost`.
- Bulk success returns a pack identifier and per-message IDs/cost. For a one-recipient test, correlate the exact single message ID; do not treat PackId alone as proof of handset delivery.
- Preserve provider identifiers as strings or validated positive safe integers; do not silently coerce an unsafe numeric identifier through JavaScript Number.
- If `status=1` but no correlatable Message_ID is present, classify as `accepted_unreconciled`; do not resend.
- Timeout/network ambiguity after POST is `send_outcome_unknown`; never automatically retry.
- Explicit rejection is terminal for that one-time authorization; no automatic retry.

### Known error-code hints (secondary guide; verify against actual account)
- 101 — invalid sender line (Bulk path).
- 102 — insufficient credit.
- 113 — template not found.
- 114 — parameter value too long.
- 116 — required template parameter missing.
- 117 — message content rejected.
- 119 — plan upgrade required for personalized template.
- 123 — sender line requires activation.
- 124 — only OTP is currently allowed / template not recognized as OTP.
Unknown response codes remain unmapped and fail closed. Do not make retry decisions from a guessed error dictionary.

## 6. Delivery report semantics

- Per-message endpoint: `GET /v1/send/{messageId}`; report lookup is a GET but still requires a verified, approved report-read gate and exact Message_ID correlation.
- A report response can include recipient mobile and full message text. Do not persist or echo those PII/content fields in normalized operational evidence; retain only a protected provider-evidence reference and the minimum identifiers/state/timestamps.
- DeliveryState is nullable; null means no usable delivery state yet, not delivered.
- Use the already-reviewed project mapping: 1 = provider reports delivered; 3/5 = pending/in transit; 2/4/6/7 = failed; 8 or any unlisted value = unknown. Null is `receipt_not_yet_available`.
- `provider_reported_delivered` is not the same as independently confirmed handset display. Only the owner can separately confirm that the message appeared on their device.
- Sandbox never provides a real delivery receipt; do not poll Sandbox reports or promote a simulated response to delivered.

## 7. Personal smoke-test method selection

The method must be chosen only after checking the authenticated SMS.ir panel/account and the actual one-time test content:

1. Prefer Verify only if a suitable provider-approved panel template exists, its exact parameters are known, the account/plan permits it, and the service-route/content-purpose approval covers a message to the account owner's own device.
2. Prefer single-recipient Bulk only if a numeric line appears in the live `GET /line` response, is internally verified and approved for this content/purpose, and the user has approved the exact free-text preview and one-message cap.
3. If neither route is evidenced, stop. Do not fall back to legacy URL sending, do not enable both routes, and do not assume a free plan permits a custom template.
4. A prior provider API preflight proves authentication/read access only. It does not approve a template, service line, message class, destination, cost or send.

## 8. Isolated synthetic reference checks

A local evaluator was run against **22/22 expected decisions**:
- Verify body omits numeric `lineNumber`.
- Verify blocks missing/unverified template, missing required parameters, undeclared parameter names and values over the conservative limit.
- Verify requires service-route and message-purpose evidence.
- Bulk requires a verified numeric line present in the API available-line list and exactly one recipient.
- Bulk rejects an unavailable/unverified line, multiple recipients and missing line.
- Verify can be eligible without an explicit numeric `lineNumber` request field when the service-route/template proof exists.
- Provider acceptance requires a correlatable Message_ID and numeric cost; accepted-but-unreconciled and timeout states never trigger resend.
- Provider codes 119 and 123 map to distinct entitlement/activation blocks.
- Null delivery state, provider-reported delivered, pending states, unknown states and Sandbox simulation remain distinct.
- Legacy URL sending is excluded.

These are isolated synthetic contract/reference checks only. They did not call SMS.ir, read a template or panel, execute n8n, touch the account, send a message or fetch a report.

## 9. Current stop/go

- Production API read preflight: previously PASS (GET credit + GET line).
- Numeric line returned: one; exact identity remains omitted from this documentation.
- Outbound Line Registry: 0 rows.
- Message Template Registry: 0 rows.
- Provider message-purpose/service-route approval for this one-time test: not established.
- Exact one-message cost/cap and account credit semantics: not established.
- Personal-device destination confirmation/one-time authorization: not yet collected.
- Atomic one-time reservation: not proven.
- Sender POST nodes: disabled.
- `manual_send_authorized=false`.
- Actual SMS sent: no.

**No workflow, credential, registry row, database, permission or provider setting was changed.** This contract does not authorize dispatch.

## 10. Report Poller privacy and timestamp gate

The dedicated audit `PHASE4_SMSIR_REPORT_POLL_PII_RETENTION_AND_EVENT_TIMESTAMP_AUDIT_DRAFT_2026-11-19.md` was refined after a full trigger-to-GET graph check:
- Poller's manual trigger is synthetic-only; the non-synthetic sub-workflow path is stopped by the current false report-authorization hard lock. Sender Adapter is the only caller and is also protected by its false send lock and disabled POST nodes. Thus no current manual path reaches the live GET, and `saveManualExecutions=true` is not a current PII exposure.
- Keep the future release condition: manual path stays synthetic-only; production success/error execution data remain unsaved and progress saving false; no raw provider payload is logged or returned. n8n redaction is Enterprise-only and does not remove stored DB content.
- The active event-time defect remains: absent DeliveryDateTime is replaced by poll/processing time in Poller and parent Reconciler. Keep Provider_Event_At null for authenticated lookup when absent; Receipt_Received_At is observation time; Delivered_At stays blank without provider time.
- A second timestamp defect was found: Receipt Reconciler overwrites Attempt.Request_Finished_At (the original send-request completion time) with Receipt_Received_At. Remove that assignment; preserve existing Request_Finished_At and use Receipt_Reconciled_At for reconciliation.
- Proposed semantics reference tests passed TS-01…TS-23 (23/23) and AT-01…AT-06 (6/6), total 29/29. These do not execute n8n or fetch a live report. Both report GET nodes remain disabled.

## 11. Current report path and nullable event-time correction

A later topology audit supersedes any implication in section 10 that a manual Poller test can currently reach live report GET. The Poller manual trigger is synthetic-only; the non-synthetic sub-workflow path is behind report_lookup_authorized=false, and the only allowed caller (Sender Adapter) is behind manual_send_authorized=false with POST nodes disabled. Therefore no current manual path reaches a raw live report response. saveManualExecutions=true is not a current PII exposure under this graph.

The actual active report defect is timestamp substitution. The Poller currently replaces absent DeliveryDateTime with poll time, and the parent Receipt Reconciler also replaces missing provider_event_at with Date.now(). The correct method-aware behavior is:
- absent/null/empty provider DeliveryDateTime is permitted only for authenticated per-message report lookup and remains provider_event_at=null;
- malformed non-empty timestamps block the report;
- valid Unix seconds are preserved as provider_event_at;
- receipt_received_at is generated by the platform as observation time;
- Queue Delivered_At is blank when provider_event_at is null;
- signed callbacks and other receipt sources retain their own required provider-event-time rules.

The 23-case synthetic timestamp reference suite TS-01…TS-23 passed 23/23 for the proposed contract. This did not execute n8n nodes or call SMS.ir. See the full audit and patch spec in `PHASE4_SMSIR_REPORT_POLL_PII_RETENTION_AND_EVENT_TIMESTAMP_AUDIT_DRAFT_2026-11-19.md`.
