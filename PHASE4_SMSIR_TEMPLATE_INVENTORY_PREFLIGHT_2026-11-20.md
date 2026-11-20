# Phase 4 — SMS.ir template inventory preflight checkpoint
**Date:** 2026-11-20  
**Scope:** Read-only Production template metadata inspection; no SMS dispatch.

## Result — live read completed
The Production endpoint returned:
- HTTP status: **200**
- SMS.ir API envelope status: **1**
- Response shape: `data` array
- First page returned: **0 templates**
- Sanitized template metadata: empty array

This is evidence that the authenticated account/API route returned no Verify templates on page 1 (requested page size 100). There is currently no provider-issued template ID or parameter schema to use for Verify. This does not prove that a template could not be created/approved later in the panel.

Live request: `GET https://api.sms.ir/v1/templates?pageNumber=1&pageSize=100`. This was a read-only GET. No provider write, inbound read, report lookup or SMS send occurred.

## Safe execution architecture
Created two inactive workflows in the existing personal project `Eren work` (project ID `tMufGxwGrR88hvA4`):

1. **Raw-data child:** `SMS.ir — Template Inventory Sanitizer (No Raw Persistence)`  
   ID: `GU31VsbK3yOQ1toO`  
   Nodes: Execute Workflow Trigger → HTTP GET templates → metadata-only sanitizer. Reuses the existing Production header credential. Settings: manual execution saving OFF; success/error data saving NONE; progress saving OFF; caller policy restricted to same owner.

2. **Sanitized parent:** `SMS.ir — Verify Template Inventory (Sanitized Output Only)`  
   ID: `N5aSxJspUDFR7uXV`  
   Nodes: Manual Trigger → Execute Sub-workflow. It stores only the sanitized child result and no raw template response. It remains inactive/manual-only.

The original Production Credit/Lines preflight remains separate and inactive. No sender workflow was enabled or published.

## Execution evidence
- Parent execution **5177**: SUCCESS.
- Child execution **5178**: completed as a sub-execution; a subsequent attempt to retrieve its execution record returned “not found”, confirming that raw child execution data was not retained.
- Parent output contained only:
  - checked_at
  - templates_http_status = 200
  - templates_api_status = 1
  - templates_response_shape = data_array
  - templates_count_page_1 = 0
  - templates_count_returned_page_1 = 0
  - verify_templates_metadata_only = []
  - raw_template_body_returned = false
  - raw_template_body_persisted = false
- No full template text, title, description, rejection reason, phone number, or API credential appeared in the parent output.

The isolated sanitizer logic and Execute Sub-workflow node config were validated before creation. The parent and child graphs/settings/credential binding were read back after creation. Both workflows remain inactive and unpublished.

## API evidence confidence
`GET /v1/templates` and its pageNumber/pageSize/status interface are documented by an independent, explicitly unofficial Go SDK; it describes template status 1=pending, 2=approved, 3=rejected and type codes. First-party SMS.ir TypeScript/Python SDK READMEs document Verify sending but do not expose the template-list method. Therefore endpoint use was treated as a bounded, read-only account probe; the actual authenticated response succeeded, but the status label mapping remains provisional until confirmed by SMS.ir panel/support.

References:
- Unofficial Go SDK, endpoint and template metadata/status definitions: https://pkg.go.dev/github.com/aliashahi/go-sms-ir
- First-party TypeScript SDK: https://github.com/IPeCompany/SmsPanelV2.TypeScript
- First-party Python SDK: https://github.com/IPeCompany/SmsPanelV2.Python

## Consequence for the personal-device test
**Verify is currently unavailable** because the authenticated template list returned zero records.

**Single-recipient Bulk remains only a candidate**, not an approved send route:
- The prior read-only Production `GET /v1/line` returned one numeric line, but the API exposes line numbers only; it does not prove line class or content-purpose eligibility.
- Internal `Phase4_Outbound_Line_Registry` and `Phase4_Message_Template_Registry` were last read as zero rows.
- Provider plan eligibility and one-message cost/cap remain unverified. The earlier raw credit value `10` is not interpreted as SMS count or currency.
- The existing one-time authorization/Attempt atomic reservation gap remains unproven. The Sender Adapter POST branch and hard locks remain closed.
- No customer consent row may be fabricated or reused for the owner-device test.

Before any live send, the exact destination, message, encoding/segment count, route/line, Production environment, cost cap and one-time purpose must be previewed and explicitly approved in the same interaction. One attempt only; no retry/fallback; timeout remains unknown.

## Next action
Establish the exact SMS.ir sender-line type and whether the account/plan permits one free-text Bulk message for a one-time owner-device connectivity test. This requires authenticated panel/provider evidence; `GET /v1/line` alone cannot establish it. Keep sender POST nodes disabled and all hard locks closed.


## Follow-up readiness review — 2026-11-20

### Provider line evidence
- The authenticated Production `GET /v1/line` previously succeeded and returned one numeric sender-line identifier; the raw identifier remains masked in user-facing reporting.
- The publicly available SMS.ir client references describe `GET /v1/line` as returning an array of numeric line numbers (not line-class, service/advertising classification, plan eligibility, or content-purpose approval). These references are independent SDK documentation, not first-party account evidence.
- Therefore the endpoint result proves only that a line number is listed as available to the API key. It does **not** prove Bulk eligibility, service-line status, sender authorization for the test content, or account/plan entitlement.
- Internal `Phase4_Outbound_Line_Registry` currently contains **0 rows**; `Phase4_Message_Template_Registry` contains **0 rows**.

### Sender path review
- Existing `Phase 4 — SMS.ir Outbound Sender Adapter (Locked)` remains inactive, with `manual_send_authorized=false` hard-coded and both Sandbox and Production POST nodes disabled.
- The standard customer-send path requires Business_ID, Customer_ID, current contact permission/consent and other customer-specific proof. It must not be repurposed for an owner phone test by inventing a customer, customer ID, consent row, opt-in event, or customer queue record.
- Owner-device verification therefore needs a separate one-time owner authorization and Attempt path. The authorization must bind the exact destination, exact free-text or approved-template parameters, provider/method, sender route, Production environment, purpose, expiry, and a maximum of one attempt. The attempt record must not create or reference a customer.
- Consume/bind the authorization before dispatch; if the provider result is ambiguous or times out, mark the attempt unknown and prohibit retry or fallback. Retain the hard lock until the exact user-approved preview and all provider gates pass.

### Route decision
- The template inventory request returned HTTP 200 / API status 1 but zero templates on page 1. Verify is currently unavailable for this account snapshot.
- A one-recipient Bulk request remains only a candidate for free text. The published endpoint references describe Bulk as `POST /v1/send/bulk` with a sender line, message text and a mobiles array; one-recipient use is supported by independent SDK references. This is not account-specific authorization.
- Do not use Bulk until the authenticated SMS.ir panel or provider support confirms the line's type/permission for the exact message purpose, plan entitlement, and a defensible maximum cost/segment count.

### Remaining gate before the personal-phone pilot
1. Authenticated panel/provider evidence for the single sender line: line type/status, eligibility for Bulk and this message purpose, plan entitlement, and current per-segment tariff.
2. Build and synthetic-test the isolated owner authorization + one-time Attempt path, without customer/consent records. No POST enabled during this work.
3. At finalization, present one exact preview containing the masked destination, complete message, encoding/segment count, sender route, Production environment, maximum cost, one-attempt/no-retry rule, then obtain explicit approval for that one request.
4. Only after that approval may the single real POST be enabled/executed. No other recipient, batch, inbound read, or automatic retry.

No additional provider API request, inbound read, provider/database write, SMS send, workflow activation, or publish occurred during this follow-up review.


## Live SMS.ir panel evidence and owner-test acceptance — 2026-11-20

### Sender line status observed in authenticated panel
- The connected SMS.ir panel's sender-line page shows one line with status **Active** and type **Advertising** (`تبلیغاتی`).
- The line registration-information status is displayed as **not registered** (`عدم ثبت اطلاعات`). No raw sender number is copied into this report.
- The panel account sidebar displays **10 SMS** and **26,000 IRR**. The panel view inspected did not establish a per-segment tariff, nor does this balance establish that every message length costs one credit.
- This is sufficient to record that the line is active for its configured advertising route. It is **not** evidence that it is a service/transactional line or that the line can reach recipients who have blocked advertising SMS.
- The one-time owner-device connectivity test remains a separate candidate Bulk test to the owner's explicitly approved destination. The post-purchase Phase 4 lifecycle notifications must not silently inherit this advertising line as a service route. Obtain account/provider confirmation or an eligible service line before treating it as the production service-notification route.
- Independent SMS.ir API client references describe Bulk as the free-text one-to-many send route using a sender line, message text and recipient array; they also warn that a line not activated as service may not reach recipients who have blocked advertising messages. These are third-party API references, not first-party account authorization:
  - https://github.com/IPeCompany/SmsPanelV2.TypeScript
  - https://github.com/marsxx2/sms-ir-api/blob/main/docs/smsir-full.md

### Separate owner-only authorization data structures
Created in project `Eren work`:
- `Phase4_Owner_Test_Authorizations`, ID `aOXM3G6MC8DIXNA7`.
- `Phase4_Owner_Test_Attempts`, ID `I6hezom3dbuGzwc6`.

These registries are separate from customer, contact-permission, opt-in, and normal outbound queue tables. They contain no customer ID column and no customer consent semantics. At the end of acceptance execution both tables were read back with zero leftover synthetic fixtures.

### Owner claim workflow
- Workflow: `Phase 4 — Owner Test Authorization Claim (No Provider I/O)`, ID `6SAmIuAWpfvu94D5`, 14 nodes, inactive/unpublished.
- It reads exactly one Authorization_ID, validates the exact destination and message against the stored owner authorization, sender line/method/environment, active/verified line, plan/provider/message-policy evidence, one-segment limit, exact cost within the cap, issue/expiry timestamps, and one-attempt limit.
- Synthetic test calls alone take a short race-window delay; real owner claim calls bypass this delay.
- A conditional Data Table update claims only rows still marked `ready`, with `Attempt_Count=0`, one allowed attempt, unexpired timestamp, exact approval reference, and matching synthetic/real mode.
- Only one row update can win. A replay or competing claim that matches zero rows is blocked. The worker then writes a masked Attempt audit record.
- This workflow contains **no HTTP Request node and no provider send node**. It always returns `dispatch_allowed=false`, `provider_called=false`, `real_send_performed=false`, and `retry_allowed=false`.
- Manual/success/error execution-data persistence is disabled. Workflow remains inactive.

### Acceptance suite — final result 8/8 PASS
- Workflow: `Phase 4 — Owner Test Authorization Acceptance (Synthetic Only)`, ID `9vmXfsrICbeIYgTI`, 15 nodes, manual-only, inactive/unpublished.
- Execution **5195** completed successfully. The suite recorded **8/8 PASS**:
  1. Valid one-time owner authorization was claimed and one audit Attempt was inserted.
  2. Expired authorization was rejected before claim.
  3. Exact-message mismatch was rejected before claim.
  4. Sender-line-type mismatch was rejected before claim.
  5. Replay of an already-claimed Authorization_ID was rejected.
  6. Two independent concurrent claims against one synthetic authorization resulted in exactly one claimed authorization and exactly one Attempt audit row.
  7. Synthetic authorization fixtures were deleted and read back as zero.
  8. Synthetic Attempt fixtures were deleted and read back as zero.
- Five synthetic authorization rows and two synthetic Attempt rows were observed before cleanup; final readback confirmed zero rows left in either table.
- The first execution exposed an over-escaped digit regex in the new validator. It was replaced with explicit ASCII digit classes; the final complete 8/8 run above passed.
- After reading the sanitized summary, manual execution saving and success/error execution retention were disabled again. Both parent and child workflows remain inactive.
- No customer records, customer-consent rows, real phone number, production API calls, inbound SMS reads, provider POST requests, or real SMS sends were used.

### Remaining path to the first owner-phone SMS
1. Confirm a one-message Production Bulk tariff/maximum charge from the authenticated SMS.ir account, including how the account's displayed 10-SMS balance is applied to segments.
2. Prepare one exact message preview for the owner's device, bound to the active Advertising line and a one-segment cap. This owner test does not validate service-line eligibility for Phase 4.
3. Present the exact destination, full message, expected segment count, sender route, Production environment, and maximum cost for explicit approval.
4. Only after approval of that exact one-attempt envelope may a separate controlled Production send be considered. Timeout/ambiguous response means unknown; no retry or fallback.

No live send, provider POST, inbound read, workflow activation, or publishing occurred in this section.


## Owner-device SMS authorization response — 2026-11-20

### Explicit owner approval received
The owner explicitly approved the exact one-message preview for:
- Destination: the owner's supplied mobile number (masked in all records and reports).
- Exact message body: `سلام این پیام از طرف سامانه هوشمند crm ممدگرام برای شما ارسال شده`
- Provider/method/environment: SMS.ir / Bulk / Production.
- Scope: one recipient, one expected segment, one attempt, no retry or fallback.
- Purpose: one-time owner-device connectivity check only; not customer messaging and not proof of service-line eligibility.

This approval is specific to that exact destination and body. Do not broaden the recipient set, change the message, use a different line or route, or treat it as authorization for later customer sends.

### Dispatch was not executed
No Production POST was made and no SMS was sent. Two technical gates remain open:
1. **The current owner-authorization claim workflow is not a sender.** Read-back of workflow `6SAmIuAWpfvu94D5` confirms it has no HTTP Request/provider node and explicitly returns `dispatch_allowed=false`, `provider_called=false`, and `real_send_performed=false`. It is a reservation/audit workflow only. The existing customer Sender Adapter remains hard-locked and is not to be repurposed with fabricated customer or consent data.
2. **The exact charge ceiling remains unverified.** The last authenticated panel observation displayed a 10-SMS balance and 26,000 IRR, but that does not prove the price of this specific one-segment Bulk message or the maximum debit. The Browser session failed twice when attempting to re-read the authenticated SMS.ir panel. The owner authorization validator requires a positive, explicit one-message Rial cost and a maximum Rial cap; neither may be invented from the balance or from third-party tariff estimates.

The retry to read the authenticated panel failed; no provider request was made as part of that attempt. The owner approval has not been consumed into an authorization row or Attempt audit because the required verified cost cap and a separately controlled dispatch implementation are not ready. No execution should infer that an SMS was sent.

### Next required work — continue without asking the owner to repeat the same approval
- Restore authenticated panel read access and establish the account-specific one-segment Bulk debit/cost ceiling, using panel/provider evidence.
- Implement a separate, minimal owner-only dispatch step that accepts only the exact already-approved envelope, checks and consumes its one-time authorization before the provider request, issues exactly one Production POST, and records provider acceptance/result without persisting the API key or full destination in execution logs.
- Keep the customer Sender Adapter, all automatic routes, retries, fallback, inbound reads, and lifecycle sends disabled.
- Before any POST, read back the final dispatch path and its exact inputs/credentials/locks. The already-granted owner approval applies only to the exact message and destination above; do not request it again unless any approved attribute changes or the authorization expires.

**Current state:** owner approval received; no send; no authorization consumed; dispatch implementation and account-specific cost cap remain open.

## Read-only Production preflight refresh attempt — 2026-11-20

- The inactive manual-only Production preflight workflow `oKNd6uVsOgo0wkjB` was invoked once in manual mode. Its graph was read back before execution and contains only GET `/v1/credit` and GET `/v1/line`, followed by a sanitized summary. It contains no POST, inbound read, or write.
- n8n returned execution ID `5203` with status `started`.
- A subsequent execution lookup returned `not found`. After the normal 5-second wait and one refreshed execution-list lookup, the list still contained only historical execution `5114`.
- The workflow settings confirm `saveManualExecutions=false`, success/error data retention `none`, and execution-progress saving `false`. Consequently, the fresh response cannot be inspected or independently verified.
- No second preflight attempt was made. Do not infer a fresh balance or line response from the uninspectable execution.
- Last inspectable preflight remains execution `5114` (2026-11-19): HTTP 200/API status 1 for credit with data value 10; one sender line returned by the API. This API output does not give a per-message price or prove the panel's exact charge for a one-segment Bulk send.
- Authenticated SMS.ir panel read is still unavailable through the connected browser session. No tariff or maximum debit has been verified. No Production POST or real SMS send has occurred.


## One-time owner Production Bulk dispatch result — 2026-11-20

### Actual attempt
- Manual-only workflow: `Phase 4 — Owner SMS.ir One-Time Production Dispatch`
- Workflow ID: `dqoE4XvE0qhaRYzi`; execution ID: `5204`.
- The workflow was created in the personal project `Eren work`, bound to the existing Production credential, read back, and confirmed inactive. The only HTTP side effect was one POST to `https://api.sms.ir/v1/send/bulk`.
- Envelope: one recipient only; masked destination `0922••••0079`; exact owner-approved 65-character Persian message; active Advertising sender line; Production; one attempt; no retry/fallback.
- The owner explicitly waived pre-checking cost for this single attempt. The authorization and audit therefore recorded the cost ceiling as **unknown/null**, not as zero.
- The workflow claimed the one-time owner authorization, inserted one Attempt before dispatch, issued exactly one provider POST, and deleted the raw authorization row afterwards. No customer/contact/consent records were used.
- Audit table read-back: exactly one Attempt, `OWNER-TEST-5204`, status `provider_rejected`, `Provider_Accepted=false`, `Failure_Code=smsir_rejected_http_400_api_123`. Authorization table read-back: zero rows remaining for this authorization.
- No SMS was accepted by SMS.ir; no delivery was confirmed. No second attempt was made.

### Provider error interpretation
- Actual response observed by the workflow: HTTP **400**, SMS.ir API status **123**.
- The SMS.ir panel had shown the line as **Active**, type **Advertising**, but the registration-information field as **not registered**.
- Independent SMS.ir documentation/SDK references map API status **123** to **sender line requires activation**. See:
  - https://pkg.go.dev/github.com/darinehgroup/sms-ir-sdk-go (StatusLineActivationRequired = 123)
  - https://github.com/marsxx2/sms-ir-api/blob/main/docs/smsir-full.md (Persian status table: 123 = sender line requires activation)
- The code is authoritative evidence that the provider rejected this request. The mapping is from independent reproductions of SMS.ir's API documentation; it is not a provider support response. The panel's Active badge therefore did not establish API send activation for this Bulk request.

### Safe next action
- Ask SMS.ir support to activate/verify this exact sender line for Web Service/API Bulk sending and explain why the panel shows Active while the API returns status 123 and the registration-information field is not registered. Ask support to confirm whether a separate service/API activation or sender registration is required.
- Keep the new owner-only workflow inactive. Its one-time authorization has been consumed and deleted; do not re-execute it or retry the same SMS. The existing customer Sender Adapter and lifecycle sends remain locked.
- Any future send attempt requires the provider-side activation issue to be resolved and a new one-time owner authorization plus explicit approval for the new attempt. The previous approval was for one attempt only.


## Post-rejection investigation and safe hold — 2026-11-20

### Reconciled meaning of provider status 123
- Production POST response from execution `5204` was HTTP 400 / API status 123.
- A current Go SDK reference exposes `StatusLineActivationRequired = 123` and Persian meaning `خط ارسال‌کننده نیاز به فعال‌سازی دارد`: https://pkg.go.dev/github.com/darinehgroup/sms-ir-sdk-go
- An independent full SMS.ir API transcription has the same mapping and separately explains that Bulk is the ordinary single/bulk free-text route using the dedicated line; when a line is not activated as a service line, messages may not reach people who have blocked advertising messages: https://github.com/marsxx2/sms-ir-api/blob/main/docs/smsir-full.md
- SMS.ir's own TypeScript SDK repository confirms the Bulk method shape: sendBulk(messageText, mobiles, ...) and a required configured lineNumber: https://github.com/IPeCompany/SmsPanelV2.TypeScript
- These are SDK/documentation references; the status interpretation is strongly consistent but no direct written confirmation from SMS.ir support has been received.
- Important distinction: panel `Active` does not prove API sending activation. The line is still displayed as Advertising and its registration-information field says not registered. The current evidence does not establish that the user must convert this particular sender line to service for the one-off personal test; provider support must explain the exact API activation needed. For post-purchase/service notifications, a separate eligible service route may be needed to reach advertising-blocked numbers.

### Owner-only sender safety lock
- Workflow `dqoE4XvE0qhaRYzi` remains inactive.
- Its only provider POST node `POST SMS.ir Production Bulk — One Recipient Only` was explicitly disabled after status 123. Node retry is false and errors stop the workflow.
- Workflow settings keep execution retention disabled, save execution progress false, and caller policy none.
- No second provider call was made. One Attempt (`OWNER-TEST-5204`) remains as a sanitized audit record with status `provider_rejected`, HTTP 400/API 123, and no provider message ID. The one-time authorization row was deleted.
- Before any future owner send, require provider support confirmation and a newly issued owner authorization. Do not reuse the consumed authorization or previous one-attempt approval.

### Prepared support-ticket text (copy/paste; no API key)
```text
سلام وقت بخیر

در حساب ما یک خط پیامکی وجود دارد که در پنل SMS.ir وضعیت آن «فعال» و نوع آن «تبلیغاتی» نمایش داده می‌شود، اما ستون «ثبت اطلاعات» برابر «عدم ثبت اطلاعات» است.

شماره خط: [شماره کامل خط را از پنل وارد می‌کنیم]

از طریق کلید وب‌سرویس Production و متد POST /v1/send/bulk، فقط برای یک شماره و یک پیام آزمایشی، درخواست ارسال انجام شد. پاسخ سرویس:
HTTP 400
API status: 123

طبق جدول کدهای خطای API، کد 123 به معنی نیاز خط ارسال‌کننده به فعال‌سازی است.

همچنین درخواست GET /v1/line همین شماره خط را در خروجی خطوط حساب برمی‌گرداند.

لطفاً بررسی و اعلام کنید:
1. چرا خط در پنل «فعال» و در GET /v1/line قابل مشاهده است، اما ارسال Bulk از طریق API با کد 123 رد می‌شود؟
2. برای فعال‌شدن ارسال از طریق Web Service/API چه ثبت اطلاعات، احراز هویت، فعال‌سازی یا مجوز جداگانه‌ای لازم است؟
3. آیا می‌توان همین خط تبلیغاتی را برای ارسال متن آزاد Bulk از طریق API استفاده کرد و در صورت نیاز، مسیر دقیق فعال‌سازی آن چیست؟
4. برای ارسال پیامک‌های خدماتی و پس از خرید به مخاطبانی که دریافت تبلیغات را مسدود کرده‌اند، چه نوع خط و چه مدارکی لازم است؟

لطفاً وضعیت دقیق خط و حساب وب‌سرویس را بررسی و راهنمایی کنید. کلید API در این تیکت ارسال نشده است.

با تشکر
```

### Current decision
No additional owner input is required for technical diagnosis. The only external dependency is SMS.ir support confirming/activating the sender line for API Bulk. Keep the sender POST disabled until that confirmation arrives. The owner can submit the prepared ticket through the authenticated panel's Support → Ticket section; do not disclose the API key.

## Practical API route probe and current hold — 2026-11-20

### Fresh read-only Production preflight
- The inactive manual-only workflow `SMS.ir — Production Preflight (Read Only, No Inbound)` (ID `oKNd6uVsOgo0wkjB`) was invoked once more. It contains only GET `/v1/credit` and GET `/v1/line`; no POST, inbound read, or database write.
- Execution ID: `5205`, initially returned `started`. The execution lookup returned `not found` because workflow settings intentionally keep `saveManualExecutions=false`, success/error retention `none`, and progress saving off. Do not infer a current balance or sender-line response from this execution. No second read-only retry was made.

### Sandbox LikeToLike probe
- Existing manual-only workflow: `SMS.ir — Sandbox LikeToLike Validation Probe`, ID `vGe3f013ygBdu4Eu`; execution ID `5207`, status `success`.
- It issued one Sandbox-only POST to `/v1/send/likeToLike` using the Sandbox credential, a synthetic Sandbox line, and a reserved synthetic destination. No Production credential, owner number, customer number, or real delivery was involved.
- Provider response: HTTP **400**, API status **101**, message `شماره خط نامعتبر میباشد` (invalid sender line). The workflow correctly routed the result to its rejected branch; `real_delivery_performed=false`.
- This validates that n8n reached the LikeToLike endpoint and the provider rejected the Sandbox sender line. It does **not** validate or disprove the Production sender line, and it does not clear Production API status 123.
- The request shape exercised was `lineNumber`, `messageTexts[]`, `mobiles[]`, and `sendDateTime`. Independent endpoint references describe LikeToLike as `POST /v1/send/likeToLike` with parallel message/mobile arrays. The Sandbox line itself is not accepted.

### Production test path remains unchanged
- A second one-time Production LikeToLike test was considered as a method-isolation experiment, but the n8n write operation that would have changed the isolated owner test workflow was blocked before any update was saved. No new authorization row was inserted and no second Production POST was executed.
- Read-back after the blocked operation confirms owner workflow `dqoE4XvE0qhaRYzi` is still inactive and its POST node remains disabled at `/v1/send/bulk`.
- Owner authorization table has **0 rows**. The single previous Attempt `OWNER-TEST-5204` remains `provider_rejected` with HTTP 400/API 123. No retry or fallback occurred.
- The customer Sender Adapter remains locked and inactive. No production workflow was published or activated.

### Diagnosis and next step
- The original Production request reached SMS.ir and was rejected with API status **123**, which independent SMS.ir SDK/documentation references map to `StatusLineActivationRequired` / `خط ارسال‌کننده نیاز به فعال‌سازی دارد`. This points to sender-line activation/registration, not a malformed n8n JSON body. The request used a one-recipient Bulk envelope with a message under one Unicode segment.
- The Sandbox LikeToLike result is a separate Sandbox line error (101) and is not evidence that changing the Production endpoint will resolve status 123.
- The account's panel evidence remains: line is displayed as Active and Advertising, while registration information says not registered. No public, documented SMS.ir API endpoint for activating/registering that line was found in the reviewed API method list. Do not invent an activation endpoint or attempt to update provider-side line state through an undocumented route.
- Practical resolution therefore requires completing the line's registration/activation in the authenticated SMS.ir panel, or provider-side activation. Since support has not replied, the next self-service action—only if the panel exposes it—is to open the exact line's details/edit/registration-information control and complete the missing registration data using the account owner's valid information. Do not change the line to a service classification or submit legal documents without provider instructions.
- After the panel reports registration/activation complete, first rerun read-only GET credit/line checks; only then prepare a fresh one-time owner authorization for a new explicitly approved test. Keep all customer sends and automatic Phase 4 dispatch locked until the sender route is established and a separate service/transactional route is confirmed for post-purchase messages.


## Owner-device Production Bulk retest after line-detail activation — 2026-11-20

### Activation change
- The owner reported that the line had not been fully activated in its details view; after completing that step, the details view showed the line approved/ready.
- This distinguishes the initial panel list's generic Active badge from the separate activation/approval step inside line details.
- No sender-line classification change was made by the workflow. The line remains recorded as Advertising.

### Dispatch workflow correction
- A fresh authorization was created as `OWNER-SMSIR-20261120-02`, with a distinct owner-approval reference, the same exact owner-approved destination and message, Production Bulk, one expected segment, maximum one attempt, and no retry/fallback.
- The old authorization had been consumed/deleted after attempt 5204. It was not reused.
- First manual invocations `5233` and `5234` did not consume the new authorization and created no Attempt row. Read-back revealed the initial authorization-reader node still referenced the old authorization ID, even though validation, atomic claim, and cleanup had been updated. No provider request is evidenced for those no-op invocations.
- Corrected the initial reader filter to the new authorization ID. Read-back confirmed that the initial read, validation, claim, and cleanup nodes all referenced the same new one-time authorization. The provider POST node was enabled only for the explicit manual run; workflow remained inactive.

### Actual provider result — accepted
- Corrected manual execution: `5238`.
- Audit row: `OWNER-TEST-5238`.
- Destination remains masked in records; one recipient only; same exact owner-approved 65-character Persian message; one segment; SMS.ir Production Bulk.
- Sanitized provider result: `provider_accepted=true`, `provider_result_status=provider_accepted`, `Attempt_Status=provider_accepted_pending_delivery`.
- Provider message ID returned: `829787243`.
- The sanitizer only marks accepted when the response is HTTP 2xx, API status 1, and exactly one syntactically valid provider message ID is present. The raw provider response and full phone number are not stored in the owner Attempt table.
- This proves SMS.ir accepted the API submission. It does **not** independently prove handset delivery; the owner still needs to confirm the SMS arrived on the target phone.
- The one-time authorization row was deleted after the provider result was recorded. Read-back confirmed zero rows for authorization `OWNER-SMSIR-20261120-02`.
- Attempt-table read-back confirmed exactly two real owner attempts overall: `OWNER-TEST-5204` rejected with API 123, and `OWNER-TEST-5238` accepted by the provider. No customer/contact/consent/queue records were involved.
- The user had waived pre-checking the one-message cost for the initial one-time test. Cost remains recorded as unknown/null, not zero.

### Post-test safety state
- Workflow `dqoE4XvE0qhaRYzi` remains **inactive**.
- Node `POST SMS.ir Production Bulk — One Recipient Only` is **disabled** again.
- Node retry remains false; error behavior remains stopWorkflow. Manual execution data retention and execution-progress saving remain disabled.
- No automatic route, production activation/publish, customer dispatch, inbound SMS read, retry, or fallback was enabled.
- The activation-error support-ticket draft was not submitted; the owner completed the activation in the panel's line-details flow and the next controlled test was accepted. A separate provider confirmation may still be needed before using this Advertising line for service notifications to recipients who block promotional messages.

### Next confirmation
1. Owner confirms whether message `829787243` arrived on the target phone.
2. Keep the customer Sender Adapter and all Phase 4 lifecycle sends locked. Provider acceptance of one owner Bulk message does not prove eligibility for service/transactional messaging or delivery to advertising-blocked recipients.


### Handset delivery confirmed by owner — 2026-11-20
- The owner confirmed in chat that the SMS associated with provider message ID `829787243` arrived on the target phone.
- This closes the one-time owner-device connectivity test end-to-end: n8n manual execution `5238` → SMS.ir Production Bulk accepted → handset receipt confirmed by the owner.
- Final outcome: **DELIVERED (owner-confirmed)**. This is stronger than provider API acceptance alone.
- No additional SMS was sent after the accepted attempt. The owner authorization remains consumed/deleted; there is no reusable authorization.
- Safety state unchanged: owner dispatch workflow remains inactive and provider POST node remains disabled. Customer Sender Adapter and all automatic/customer Phase 4 sends remain locked.
- Scope limitation remains: successful delivery to the owner's test handset does not establish service-line eligibility or delivery to numbers that have blocked advertising messages. Confirm the correct provider-approved service route before enabling post-purchase lifecycle sends.
