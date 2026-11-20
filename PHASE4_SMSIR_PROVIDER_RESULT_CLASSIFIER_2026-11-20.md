# Phase 4 — SMS.ir Provider Response Classification

**Date:** 2026-11-20  
**Project:** n8n CRM Phase 4  
**Workflow:** `Phase 4 — SMS.ir Outbound Sender Adapter (Locked)`  
**Workflow ID:** `zYwfMU6WC4HgqDc2`  
**Status:** Synthetic acceptance complete — production/customer dispatch remains blocked.

## 1. Source confidence

The response semantics below are taken from an independently maintained, explicitly **unofficial** transcription of the SMS.ir Panel V2 API documentation. Its author states that it is not affiliated with SMS.ir and directs users to SMS.ir's own panel/documentation for authoritative confirmation.

Reference:
- https://github.com/marsxx2/sms-ir-api/blob/main/docs/smsir-full.md

The transcription documents the following Bulk response semantics:
- `data.messageIds[]` contains one result per requested mobile.
- A positive message ID identifies a created message.
- `0` means the destination is in the blacklist.
- `null` means the destination is invalid **or** the text is too long for that recipient; the source does not distinguish those two causes from this value alone.
- API error code `115` means the mobile number is in the system blacklist.

The same reference documents Bulk as returning `messageIds[]`, while Verify returns a single `messageId`. These are treated as method-specific response contracts, not interchangeable shapes.

The authenticated SMS.ir panel/account was not independently asked to confirm these particular return-value semantics in writing. They remain source-derived technical mapping pending provider confirmation, not a claim of an account-specific support ruling.

## 2. Normalizer changes

The actual node `Normalize Provider Response — Message ID Only` now applies all of these checks before classifying a result:

1. The outbound request must prove exactly one recipient:
   - Bulk: `provider_request_payload.mobiles.length === 1`.
   - Verify: one non-empty `provider_request_payload.mobile`.
2. Bulk accepts only `data.messageIds[]` with exactly one element. A single `data.messageId` property is not accepted as a Bulk success.
3. Verify accepts only the single `data.messageId` / `MessageId` property. A Bulk-style array is not accepted as a Verify success.
4. Only one positive, syntactically valid message ID can become `sent_pending_receipt` and proceed toward the report-poll gate.
5. Bulk result `0` or API error `115` becomes `provider_rejected_recipient_blacklisted` / `smsir_recipient_blacklisted`. It is a known rejection, not an unknown send, and not a retry candidate.
6. Bulk result `null` becomes `provider_rejected_recipient_invalid_or_oversize` / `smsir_recipient_invalid_or_text_too_long`. It is known as a non-created recipient message, but the exact cause (invalid number vs. text length) remains unresolved.
7. Malformed or ambiguous response shapes, an incorrect recipient cardinality, missing IDs, and HTTP 5xx remain `submission_unknown_requires_manual_reconciliation`. No automatic retry is permitted.
8. Explicit HTTP 4xx or a successful HTTP envelope with a non-success API status is classified as a provider/API rejection; HTTP 5xx is intentionally not classified as a definite rejection because the outcome can be ambiguous.

The normalizer does not expose the raw phone number or message body in its result. It returns a safe recipient outcome, provider status, failure code, retry flag, and manual/operator-action flags.

## 3. Synthetic acceptance

Manual synthetic execution: **5280**  
Acceptance run ID: `PH4-SMSIR-PROVIDER-RESULT-CLASSIFIER-2026-11-20`

<badge-placeholder>

- **11/11 PASS**
- `Provider_Called=false`
- `Real_Send_Performed=false`
- `Raw_PII_Exposed=false`
- `retry_permitted=false` in every case

Cases:
| Case | Expected result | Outcome |
|---|---|---|
| Bulk positive one-element ID | Accepted; report receipt pending | PASS |
| Bulk `[0]` | Blacklist rejection | PASS |
| Bulk `[null]` | Invalid-or-oversize rejection | PASS |
| API error 115 | Blacklist rejection | PASS |
| Bulk multiple IDs for one recipient | Unknown; manual reconciliation | PASS |
| Bulk with only `messageId` property | Unknown; wrong method shape | PASS |
| Bulk empty ID array | Unknown; no exact result | PASS |
| Verify with one `messageId` | Accepted; report receipt pending | PASS |
| Verify with Bulk-style ID array | Unknown; wrong method shape | PASS |
| HTTP 500 | Unknown; manual reconciliation | PASS |
| Bulk request with two mobiles | Unknown; one-recipient contract violated | PASS |

The result was written to n8n data table `Phase4_SMSir_Bulk_Response_Acceptance` (table ID `P7n7NAZ14AwDoNWf`). It does not create operational Attempts or customer permissions.

## 4. Other relevant gates re-confirmed

- The message-purpose scope integration test passed: an allowed `customer_requested_service_reminder` request reached the static send lock, while a `marketing_promotion` request outside the line's explicit policy scope was blocked.
- The 12-case Sender contract matrix passed 12/12.
- The earlier owner-device test remains the only real SMS dispatch; the owner confirmed receipt of provider message ID `829787243`.
- `Phase4_Outbound_Line_Registry` = 0 rows.
- `Phase4_Message_Template_Registry` = 0 rows.
- `Phase4_Contact_Permissions` = 0 rows.
- `Phase4_Message_Attempts` = 0 rows after synthetic test cleanup.
- Owner test Attempt table remains two historical owner attempts.
- Sender Adapter remains inactive. Sandbox and Production POST nodes remain disabled. Its immutable send-authorization lock remains false.
- Manual execution saving is now disabled for the Sender Adapter; execution progress, success data and error data saving are also disabled.

## 5. Release interpretation

This work improves the correctness of interpreting a provider response. It does **not** establish that the current Advertising line can deliver service notices to recipients who blocked promotional messages, and it does not authorize a customer send.

Do not retry a blacklist result, switch to another line/method to bypass it, or treat `null` as a blacklist result. Keep customer dispatch blocked pending provider-evidenced sender purpose, recipient reachability, plan/template approval, consent and unsubscribe policy.

## 6. Next work

Continue with SMS.ir/provider confirmation of:
1. Whether the current sender line can be approved for service/transactional messages and what evidence/activation is required.
2. Whether that approved service route reaches recipients who blocked promotional SMS.
3. Whether an alternative approved Verify/service route is available under the account plan and which exact template and sender identity are required.
4. How SMS.ir/operator 11/12 service opt-out handling coexists with the already-finalized CRM commands `شروع` and `توقف`.

Do not repeat the 11-case classifier, 12-case sender scope matrix, or previous timestamp/receipt tests unless relevant code changes. Do not activate production/customer workflows.
