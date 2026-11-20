# Phase 4 — Service-message route and consent gate design

**Date:** 2026-11-20  
**Project:** n8n CRM Phase 4  
**Status:** Design checkpoint only — no workflow or provider configuration changed.

## 1. Verified account and test state

- The dedicated owner-only Production Bulk test completed in manual execution `5238`.
- SMS.ir accepted the request (provider message ID `829787243`), and the owner confirmed the message arrived on the target handset.
- The tested sender line is still classified as **Advertising** in the panel. The user completed the separate activation step inside line details, which resolved the original API status 123 rejection.
- This one-recipient owner test proves the Production API path and delivery to this specific handset. It does not prove service-line eligibility or delivery to numbers that have blocked promotional messages.
- Owner workflow `dqoE4XvE0qhaRYzi` remains inactive; its Production POST node is disabled. The customer Sender Adapter `zYwfMU6WC4HgqDc2` remains hard-locked with its Sandbox and Production POST nodes disabled.
- Current live registries remain empty: `Phase4_Outbound_Line_Registry` = 0 rows; `Phase4_Message_Template_Registry` = 0 rows; `Phase4_Business_Config_Registry` = 0 rows; `Phase4_Contact_Permissions` = 0 rows.
- Authenticated `GET /v1/templates` previously returned zero templates. No provider-approved Verify template is available in the captured account snapshot.
- No provider support response or written account-specific confirmation of service-line eligibility has been received.

## 2. Evidence and confidence boundaries

### SMS.ir API route reference (unofficial transcription)
The independently maintained SMS.ir API transcription documents:
- `POST /v1/send/bulk` as the free-text route using the account's dedicated sender line.
- A warning that if the dedicated line has not been activated as a service line, messages through Bulk may not reach recipients who have blocked promotional SMS.
- `POST /v1/send/verify` as a template/pattern-based route requiring a pre-created template ID and named parameters.
- The per-message report endpoint `GET /v1/send/{messageId}` and delivery-state values, including code 1 = delivered and code 7 = blacklist.

This document explicitly says it is an independent, unofficial rewrite of the SMS.ir panel documentation. It is useful technical evidence, but it is not account-specific permission or written provider confirmation.

Reference: https://github.com/marsxx2/sms-ir-api/blob/main/docs/smsir-full.md

### Regulatory / subscriber-consent notice
A report attributed to the Iranian Communications Regulatory Authority states that bulk advertising, informational and value-added messages require prior subscriber permission. It also reports that service informational SMS must include `لغو ۱۱` at the end, with 11 used to stop and 12 to re-subscribe to service informational messages.

Reference: https://www.didbaniran.ir/fa/news/222351

The notice should be treated as a compliance requirement to reconcile with SMS.ir and the operator's current implementation before production release. It is not a substitute for the provider's actual API/line configuration instructions.

### Time-bound emergency-policy history
A trade publication quoted SMS.ir's public-relations representative during the 1405 emergency restrictions. On 10 Farvardin 1405, the report described staged restoration of OTP, transactional/order messages and personalized notifications to previous customers. A later 19 Farvardin 1405 report described the restoration of ordinary advertising sends after a temporary ceasefire. These are historical, event-specific notices and must not be treated as a permanent current permission.

References:
- https://dmboard.media/news/sms-for-businsses-in-war/
- https://dmboard.media/news/advertising-sms-avtivation/

## 3. Message-purpose classification for Phase 4

Every candidate must have one exact message class before template resolution or sender routing. Conservative proposed classes:

| Class | Examples | Default policy |
|---|---|---|
| `transactional_essential` | Order receipt, shipment state, service booking confirmation, payment result | Strictly related to an active transaction; requires a provider-approved transactional route and current lawful basis/permission |
| `customer_requested_service_reminder` | Oil-change/inspection reminder explicitly requested by the customer; reminder for a product/service the customer registered | Requires the recorded request/permission and a provider-approved service route |
| `requested_availability_notice` | A customer asked to be notified when a specific item/service becomes available | Keep narrow to the specific request; no added offer, cross-sell or promotional copy |
| `marketing_promotion` | Discounts, new products, upsells, broad availability announcements, seasonal offers | Marketing route and explicit marketing permission; never send through a service-line route as a bypass |

Ambiguous wording must fail closed or be reviewed. Adding a discount, offer, new product or cross-sell to a service reminder changes its purpose and must not inherit service eligibility.

## 4. Separate sender eligibility from recipient eligibility

The system must not collapse the following checks into one boolean:

1. **API/method eligibility:** the provider account accepts Bulk or Verify with this sender identity.
2. **Line-class eligibility:** the registered line is advertising, service/transactional, shared service, or another provider-defined class.
3. **Message-purpose eligibility:** the provider has approved this exact class of content on this route.
4. **Recipient-route eligibility:** ordinary recipient vs. advertising-blocked/blacklist recipient. A successful owner test to one handset says nothing about this category.
5. **Account/plan entitlement:** current plan and sender registration permit the route.
6. **Recipient permission:** current, verified and non-revoked permission for this business, channel and purpose.
7. **Opt-out policy:** all applicable provider/operator unsubscribe requirements are implemented and reflected in the current permission state.
8. **Delivery receipt:** API acceptance is not delivery. Only a correlated provider receipt (or, for this first owner test, the owner's handset confirmation) establishes delivery evidence.

For Bulk, `Bulk_Eligible=true` must mean only that Bulk API use is allowed. It must not implicitly mean service-message or blacklist reachability.

## 5. Existing n8n design: what is already guarded

- `Phase 4 — Message Template Resolver` (`4l2JbTOmHPWlC0hV`) requires an exact match on Business_ID, Message_Class, Trigger_Event_Type, Channel, Locale, Provider_Name and Provider_Environment. It rejects missing/ambiguous, unapproved, disabled, expired or unverified templates and requires explicit fallback policy `do_not_fallback`.
- `Phase 4 — SMS.ir Outbound Sender Adapter (Locked)` (`zYwfMU6WC4HgqDc2`) requires verified consent, current permission, valid recipient, persisted pre-send Attempt, provider plan approval, message-policy approval and opt-out-policy verification. It currently forces `manual_send_authorized=false`; both provider POST nodes are disabled.
- The sender-line resolver reads `Phase4_Outbound_Line_Registry` and currently checks generic `Bulk_Eligible`, `Pattern_Eligible`, `Message_Policy_Approved`, plan and opt-out evidence. It does not yet enforce a distinct provider-evidenced service/blacklist recipient scope against the exact requested message class.
- The report poller and receipt reconciler remain locked/inactive. Synthetic acceptance is already recorded: Sender Adapter 10/10, Message Template Resolver 5/5 on the passing run, and Delivery Report Contract 18/18. Do not repeat these suites unless the relevant code changes.

## 6. Recommended schema/validator hardening before any customer release

Do not insert a production line row until provider evidence exists. Before the first customer send, extend the sender registry contract so it can represent recipient reachability independently from method eligibility. Recommended provider-neutral field:

- `Recipient_Eligibility_Scope_JSON` — a verified, sourced declaration of recipient classes supported by the line/route (for example ordinary recipients vs. advertising-blocked recipients), each with evidence reference and effective/expiry bounds.

Keep `Message_Policy_Scope_JSON` as the separate list of message classes/content purposes permitted on the route. Do not overload `Bulk_Eligible` to mean service-line approval.

Then update the line resolver and acceptance tests so that:
- missing, malformed, expired, ambiguous or unverified recipient scope blocks dispatch;
- a blocked/advertising-opt-out recipient is eligible only when the provider-evidenced route explicitly supports that recipient class;
- a service-only line can never carry `marketing_promotion`;
- every requested `Message_Class` must be present in the verified message-policy scope;
- provider method, sender line, business, plan, template, opt-out policy and recipient class must all match the persisted attempt exactly;
- no fallback to another line, route or method occurs when any check fails.

The exact JSON schema and n8n node edits should be designed against the actual SMS.ir response/instructions, not guessed now.

## 7. Opt-out command compatibility — do not silently change the existing mapping

The CRM's finalized inbound command meanings remain:
- `شروع` = opt-in/join
- `توقف` = opt-out/stop

Do not rename or remove these commands. The regulatory reference additionally mentions the provider/operator-level service-message suffix `لغو ۱۱` and 11/12 handling. Before customer release, determine whether SMS.ir requires the literal suffix, whether its inbound service handles 11/12 automatically or exposes those replies to the webhook, and how those commands should coexist with the CRM's existing `شروع`/`توقف` interface. Until resolved, keep service messaging blocked; do not silently alter the inbound command contract.

## 8. Next work order

1. Obtain provider/account evidence for whether this sender line can be service-enabled, whether Bulk may be used for service notifications, whether it reaches advertising-blocked recipients, and what exact service/registration approvals are required. If not, determine whether SMS.ir offers an approved shared-service or Verify/template route for these message classes.
2. Confirm the line and plan conditions in the authenticated panel or directly with SMS.ir. Public third-party API references are not enough to mark the production registry Verified.
3. Settle exact opt-out suffix and 11/12 handling without changing the current `شروع`/`توقف` contract silently.
4. Once provider evidence exists, define only the required real templates/message classes, populate the line/template registries with provenance and expiry, then run new synthetic tests for service vs. marketing and ordinary vs. blocked recipients.
5. Keep all customer sends disabled until the above gates pass. No live customer test is permitted as a substitute for these proofs.

**Current decision:** owner-device connectivity = PASS (owner-confirmed delivery); customer/service lifecycle dispatch = BLOCKED pending route-purpose-recipient eligibility and opt-out-policy evidence.


## 9. Implemented Message_Class persistence and sender policy-scope enforcement — 2026-11-20

This section records an internal n8n hardening change. It does **not** declare the real SMS.ir sender line or account approved for service messaging.

### Data contract and workflow changes
- Added the string column `Message_Class` to `Phase4_Message_Attempts`. The table contained 0 rows at migration time; the change is additive.
- Main Phase 4 now requires a non-empty `Provider_Message_Class` before it builds an operational Attempt, persists it as `Message_Class`, and verifies the exact value on readback.
- The Attempt handoff also carries `provider_message_class` into the customer Sender Adapter.
- Sender Adapter's line resolver now parses `Message_Policy_Scope_JSON` using this versioned structure:

```json
{
  "schema_version": "1.0",
  "allowed_message_classes": [
    "customer_requested_service_reminder"
  ]
}
```

- The resolver requires a non-empty, well-formed, duplicate-free `allowed_message_classes` array and exact membership of the requested `provider_message_class`. Missing class, missing/malformed JSON, duplicate classes, or a class outside the allowlist all fail closed.
- The final outbound contract independently requires both the requested class and `message_policy_scope_verified=true`; resolver rejection reasons are preserved through the final contract output.
- `Bulk_Eligible=true` remains only a method gate. It does not imply that every message class or recipient type is eligible.
- The synthetic fixture's default allowed class is `customer_requested_service_reminder`. This is only a fixture contract and is not a real provider approval.

### Test evidence
- Execution **5265**: sender contract matrix **12/12 PASS**. The two new cases specifically reject a missing message class and an unverified message-policy scope. The two valid method contracts (Bulk and Verify) reached only the static hard lock.
- Execution **5266**: real Resolver integration, positive case **1/1 PASS**. The requested `customer_requested_service_reminder` was present in the synthetic line's allowed class list; the contract passed and then stopped at the static hard lock. No provider call.
- Execution **5268**: real Resolver integration, negative case **1/1 PASS**. The same synthetic Bulk-eligible line was asked to send `marketing_promotion`, which was absent from the scope. Resolver returned `outbound_message_class_not_approved_by_sender_policy`; the contract was rejected before provider I/O.
- Executions 5266 and 5268 each also completed the existing synthetic parent-attempt no-send assertion **1/1 PASS** and verified cleanup.
- After test cleanup, readback counts are all **0** for `Phase4_Outbound_Line_Registry`, `Phase4_Contact_Permissions`, `Phase4_Message_Attempts`, `Phase4_Message_Template_Registry`, and `Phase4_Business_Config_Registry`.
- No provider API call, customer SMS, or production data row was created by these tests.

### Safety state and remaining gates
- Main Phase 4 workflow and customer Sender Adapter remain inactive.
- Customer Sender Adapter still has `manual_send_authorized=false`; its Sandbox and Production POST nodes remain disabled.
- The owner-device send workflow remains inactive and its Production POST node remains disabled.
- No actual SMS.ir sender-line or message-policy scope row has been inserted. The account's real sender route remains Advertising unless SMS.ir confirms otherwise.
- Recipient reachability remains a separate unimplemented provider-evidence gate. A valid message class must **not** imply the line can reach advertising-blocked recipients.
- Service/transactional route approval, recipient blacklist scope, provider plan/tariff, and regulatory/provider unsubscribe handling remain unresolved. Customer dispatch therefore remains **BLOCKED**.


## 10. Per-recipient SMS.ir Bulk result semantics and persistence — 2026-11-20

### Provider response semantics

The independent, unofficial SMS.ir API transcription documents per-recipient `data.messageIds` for Bulk:
- A positive numeric message ID identifies an accepted message submission for that recipient.
- `0` denotes a recipient on the SMS.ir blacklist.
- `null` denotes an invalid mobile number or text too long for that recipient.
- Provider/API status `115` is also mapped to a blacklist rejection.

Reference (unofficial community transcription, not account-specific provider confirmation): https://github.com/marsxx2/sms-ir-api/blob/main/docs/smsir-full.md

These per-recipient outcomes must not be collapsed into the top-level HTTP 200 / API status 1 envelope. For the one-recipient Bulk adapter, the exact outcomes are now represented separately:

| Provider response evidence | `Provider_Submission_Status` | `Attempt_Status` | Failure code |
|---|---|---|---|
| One positive message ID | `provider_accepted_message_id_verified` | `sent_pending_receipt` | empty |
| Exactly one result ID `0`, or API status 115 | `provider_rejected_recipient_blacklisted` | `provider_rejected` | `smsir_recipient_blacklisted` |
| Exactly one result ID `null` | `provider_rejected_recipient_invalid_or_oversize` | `provider_rejected` | `smsir_recipient_invalid_or_text_too_long` |
| HTTP/API request rejection other than the explicit blacklist mapping | `provider_rejected_provider_error` | `provider_rejected` | `smsir_provider_rejected_http_*_api_*` |
| Missing, multiple or malformed per-recipient result IDs | `submission_unknown_requires_manual_reconciliation` | `submission_unknown` | `provider_submission_unknown_no_auto_retry` |

A multiple-ID response for a one-recipient request is deliberately ambiguous; it must not be treated as the first message ID, as a blacklist result, or as acceptance. A missing response item is likewise unknown. All classifications keep `retry_permitted=false`; a known rejection is not a reason to send again or switch routes.

### Implemented persistence

- Added `Provider_Submission_Status` (string) to `Phase4_Message_Attempts`.
- Main Phase 4 initializes it blank before the provider request and verifies that it is blank in the pre-send Attempt readback.
- Sender Adapter normalizes the one-recipient Bulk result, writes `Provider_Submission_Status` with `Attempt_Status`, failure code and request timestamps, then verifies the exact status on readback.
- The accepted branch reaches the delivery-report gate only when the Attempt readback is verified, status is `sent_pending_receipt`, provider submission status is `provider_accepted_message_id_verified`, and a positive message ID exists.
- Explicit provider rejection goes to the no-retry result branch and does not start report polling. Known blacklist/invalid/provider rejections are distinguished from unknown outcomes; only unknown outcomes require manual reconciliation.
- No API key, raw phone number, or message body is added to these result records.

### Synthetic-only validation

- Sender Adapter manual synthetic execution **5273**: **6/6 PASS** using the same `Normalize Provider Response — Message ID Only` node that processes real Bulk responses.
- Cases: positive message ID; per-recipient `0`; per-recipient `null`; API status 115; multiple IDs on a one-recipient call; and the single `messageId` property response shape.
- All six had `provider_called=false`, `real_send_performed=false`, `retry_permitted=false`.
- The synthetic branch is isolated: after the normalizer, the synthetic output goes only to `Verify Synthetic Bulk Item Result Matrix`. It does not connect to the Attempt update node or either HTTP POST node.
- Test result: all expected submission statuses, Attempt statuses and failure codes matched. No request payload or PII was exposed.

### Safety state after change
- `Phase4_Message_Attempts` currently has **0 rows**; no synthetic Attempt was persisted.
- Main Phase 4 and customer Sender Adapter remain inactive.
- Both Sandbox and Production POST nodes in Sender Adapter remain disabled; static `manual_send_authorized=false`.
- Owner-device workflow remains inactive and its POST remains disabled.
- Delivery Report Poller remains inactive; Sandbox and Production report GET nodes remain disabled.
- No live SMS.ir provider request, customer message or retry was made by this change.

### Scope limitation
A positive per-recipient message ID only establishes provider acceptance for that recipient. It does not prove handset delivery; a correlated report or owner confirmation is still needed. A `0`/API115 blacklist result also must not be worked around through a different sender line. A `null` result is a provider rejection, not permission to rewrite or shorten a customer's message without policy review.


## 11. Attempt-table persistence integration and cleanup — 2026-11-20

- The synthetic-only persistence branch executed the actual node `Update Attempt After SMS.ir Provider Response` against one synthetic row in `Phase4_Message_Attempts`.
- Final execution **5279**: **1/1 PASS**.
  - Inserted one prepared synthetic Attempt with `Provider_Submission_Status` empty.
  - Ran the actual Attempt update node with a synthetic known blacklist rejection.
  - Read back and verified all of: `Attempt_Status=provider_rejected`, `Provider_Submission_Status=provider_rejected_recipient_blacklisted`, `Failure_Code=smsir_recipient_blacklisted`, synthetic flag true, exact Attempt/business/action/claim identity, and absence of a provider message ID.
  - The no-retry result was `retry_permitted=false`, `manual_reconciliation_required=false` for this known provider rejection, `provider_called=false`, and `real_send_performed=false`.
  - The synthetic Attempt was deleted. The cleanup verifier returned `verified_clean` and **0 rows remaining**.
- An earlier test-only run exposed two readback references that pointed exclusively to the live Normalizer. Those references were made execution-aware so a live send uses the normalizer output and the isolated persistence test uses its synthetic fixture. The two temporary rows from those failed test runs were explicitly deleted and each cleanup independently read back as zero.
- Final direct query of `Phase4_Message_Attempts` returned **0 rows**.
- The one-off cleanup-only branch was removed after it completed; the reusable synthetic response-matrix and persistence-test branches remain.
- No SMS.ir API call, HTTP POST, customer send, provider report lookup or automatic retry occurred during these persistence tests.



## 12. Public regulatory and SMS.ir route evidence re-check — 2026-11-20

### Regulatory notice
- An accessible report attributed to the Iranian Communications Regulatory Authority (CRA) quotes the Consumer Rights Protection Directorate: under Resolution 3-270, bulk advertising, informational and value-added messages require prior subscriber permission. It separately states that service-information messages from service short codes must end with the exact suffix `لغو ۱۱`; a subscriber may send `11` to stop and `12` to re-subscribe to those service-information messages. Source: https://www.didbaniran.ir/بخش-اقتصادی-4/222351-ارسال-پیامک-تبلیغاتی-و-اطلاع‌رسانی-بدون-اجازه-ممنوع-است
- This is a report carrying a regulator-attributed statement, not the full original text of Resolution 3-270 and not a written SMS.ir account-specific approval. Keep the legal rule as a hard design requirement, but obtain provider/operator confirmation of exact handling for the account's line and routes.
- The external 11/12 service control remains separate from the CRM's locked internal `شروع` / `توقف` commands. Current implementation records 11 as immediate provider-level suppression and keeps 12 unverified; 12 alone must never grant CRM consent or open dispatch. Any reactivation must be verified with the provider/operator and independently satisfy the CRM's consent policy.

### SMS.ir public route evidence
- A DMBoard report dated 19 Farvardin 1405 (8 April 2026) says SMS.ir public relations told the outlet that, following the announced two-week ceasefire, promotional SMS sending from active business service and advertising lines had resumed. This is a historical statement about availability of promotional sending at that time. It does **not** establish that this user's Advertising line is a provider-approved service/transactional line, or that service messages can reach advertising-blocked recipients. Source: https://dmboard.media/news/advertising-sms-avtivation/
- The publicly accessible detailed SMS.ir API transcription inspected in this review explicitly identifies itself as independent/unofficial and not affiliated with SMS.ir. It says Bulk is sent from the account's dedicated line and warns that a line not activated as a service line may not reach recipients who blocked promotional SMS; it describes Verify as a template-based route and says approved templates are managed in the panel. Source: https://github.com/marsxx2/sms-ir-api/blob/main/docs/smsir-full.md
- A direct search of public SMS.ir-domain pages did not expose a usable official public statement about the account's specific service-line eligibility or recipient reachability, and the public SMS.ir root page timed out during retrieval. The authenticated account's previously observed `GET /v1/templates` result remains zero. No provider support response has been received.

### Engineering consequence
- Do not treat current or historical availability of advertising Bulk as service-line approval. Preserve separate gates for (1) endpoint/method eligibility, (2) line class and approved purpose, (3) recipient reachability and operator blacklist state, (4) template/content approval, (5) subscriber permission and external 11/12 handling, and (6) plan/tariff/segment cost.
- Do not send via another line or route to work around a blacklist result. Do not add any sender or template approval to live registries based on these public sources. Customer dispatch remains **BLOCKED** pending account-specific provider evidence.
