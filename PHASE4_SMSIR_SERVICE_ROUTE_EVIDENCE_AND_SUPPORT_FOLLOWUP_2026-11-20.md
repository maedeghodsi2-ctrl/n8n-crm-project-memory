## Follow-up status recheck — 2026-11-21

- Gmail search for new messages from `info@sms.ir` after 2026-11-20 returned no matching reply thread.
- The corrected support draft to `info@sms.ir` remains a draft; it was not sent. No ticket was submitted.
- SMS.ir browser tab is currently at the account identify/login route, so no authenticated line/template/account details could be reviewed in this pass.
- Do not infer provider acceptance or operator behavior from absence of a reply. Account-specific service-line, blocked-recipient reachability, approved message classes, Verify template policy, tariffs and provider 11/12 handling remain unconfirmed.
- No provider API request, no test SMS and no customer message was sent.

---

## Fresh first-party SMS.ir public-source cross-check — 2026-11-20

This addendum records a second pass over SMS.ir's currently public website. It does not replace the account-specific support gate.

### First-party SMS.ir evidence

1. **Official SMS.ir n8n integration article** — https://sms.ir/lab/n8n/ (accessed 2026-11-20).
   - The article separates Bulk (`POST /v1/send/bulk`) from Verify (`POST /v1/send/verify`).
   - It describes Verify as a templated route for important messages such as OTP and sensitive notifications, using service lines and priority handling; a panel-defined template and named parameters are required.
   - It describes Bulk as free-text sending from a dedicated line. The article's method separation must not be collapsed into a single route or treated as proof that the account's current Advertising line has service reachability.
   - This is an official provider integration guide, but it is still a general public guide, not a response about this account, line, recipient, or message purpose.

2. **Official SMS.ir homepage** — https://sms.ir/ (accessed 2026-11-20).
   - The public service-line section says service-line sending is intended to reach customers who blocked promotional messages and names invoice notifications, installment-due reminders, and important notifications as examples.
   - Elsewhere on the same public page, SMS.ir also markets customer-club campaigns, discounts, birthdays and occasions. This marketing copy is not an operator approval and must not be used to infer that promotional content is permitted through a service line.
   - The published page supports investigating a service route for legitimate transactional/customer-requested lifecycle messages; it does not establish that this account's Advertising line is eligible, that Verify can carry every proposed Phase 4 message, or that any particular message class has been approved.

3. **API contract details** — the official n8n article's examples show the Bulk body fields `lineNumber`, `messageText`, `mobiles`, and Verify fields `mobile`, `templateId`, `parameters`; it places `X-API-KEY` in the HTTP header. The interactive official REST API page (https://sms.ir/rest-api/) timed out during this re-check, so no new claim is made here about undocumented response codes or template approval states. Keep the previously captured account evidence (`GET /v1/templates` returned zero templates on the inspected first page) as the current blocker.

### Regulatory 11/12 cross-check — secondary reporting, not account-specific provider proof

- News reports attributing the rule to the Communications Regulatory Authority say service-information messages from service sender numbers should include `لغو ۱۱`; sending `11` to that sender opts out of those messages, and `12` requests re-subscription to that service-information stream. References: https://armaneghtesadi.com/935216/1404/03/17/ and https://www.didbaniran.ir/بخش-اقتصادی-4/222351-ارسال-پیامک-تبلیغاتی-اطلاع-رسانی-بدون-اجازه-ممنوع-است .
- These are secondary reports of regulator statements, not a retrieved operator specification or a written SMS.ir ruling for this account. They do not prove how this provider currently routes incoming 11/12 to this panel, webhook, or inbox.
- Preserve the finalized internal command contract exactly: `شروع` is CRM opt-in only through the invitation/consent flow; `توقف` is immediate internal opt-out; `11` remains provider/operator stop; `12` remains provider reactivation only and never grants CRM consent or clears an internal STOP. Do not silently alias or merge these scopes.

### Decision and implementation boundary

- No message-class permission was upgraded from this public-source review.
- No sender line, template, plan, tariff, recipient reachability, or account-specific 11/12 behavior is marked verified.
- Do not create registry approvals, enable Verify/Bulk customer sends, or change the Sender Adapter based on these general pages.
- The owner-only Bulk handset delivery remains limited to the one authorized owner test; it is not proof of service-line or advertising-blocked-recipient delivery.
- Next provider evidence remains a written answer tied to this account, the exact line, exact message purpose, recipient class, template/route, and tariff.

### Tool-access checkpoint — 2026-11-20

- The read-only n8n project-preference call failed twice (initial attempt plus one retry after five seconds); no n8n modification or execution was attempted after that failure.
- Desktop Commander device inventory returned no connected devices. Therefore the host-side `N8N_ENCRYPTION_KEY` presence/source/backup check and actual Crypto v2 UI/runtime Value + credential-binding check remain unverified.
- No Crypto credential, HMAC node, suppression table, workflow activation, provider call, or real SMS was created or executed in this checkpoint.
- Previously completed acceptance suites were not rerun.

---

## Latest Gmail follow-up verification — 2026-11-20

- Rechecked the existing SMS.ir thread `1a195a4cb75892a4`: it still contains only the four owner-sent messages dated Nov 1 (three messages) and Nov 8 (one message). No reply from `info@sms.ir` was found in the last 60 days.
- Rechecked the follow-up draft. It had initially been addressed to the owner's own mailbox; this addressing error was corrected on 2026-11-20.
- Current draft: `r-3020035260771406759`, thread `1a195a4cb75892a4`, recipient `info@sms.ir`. The recipient was read back after the correction.
- **The draft remains unsent.** No Gmail reply/send action was performed.
- The draft asks for an account-specific written answer on service-enabling the current line or a suitable replacement line, Bulk vs Verify eligibility for lifecycle messages, reachability to advertising-blocked recipients, template limits, `لغو ۱۱` / 11 / 12 handling, plan and tariff.
- Preferred next path is an authenticated SMS.ir support ticket (so it can be routed to Web Service technical support and Line/Operator affairs). Alternatively, the corrected Gmail draft is ready; do not send it without the owner's explicit authorization.

---

# Phase 4 — SMS.ir service-route evidence review and support follow-up
**Date:** 2026-11-20  
**Status:** Official public documentation reviewed; account-specific provider decision still pending. Follow-up email draft prepared, not sent. Customer dispatch remains BLOCKED.

## 1. Why this checkpoint exists

The latest project checkpoint directs the next Phase 4 task to obtain written SMS.ir/account-specific evidence for service-line eligibility, Bulk reach to advertising-blocked recipients, permitted message classes, Verify template limitations, the exact `لغو ۱۱` / 11 / 12 behavior, and plan/tariff. The inbound command/processor acceptance and synthetic cleanup are already complete and must not be repeated without code change.

## 2. Latest verified project state

- Inbound processor acceptance: execution **5343**, **10/10 PASS**; all synthetic contacts, invitations, inbox receipts and action confirmations were read back as zero remaining.
- Inbound command acceptance remains **31/31 PASS**. The existing command semantics remain unchanged.
- The one-time owner-only Production Bulk test: execution **5238**, provider accepted message ID `829787243`, and owner subsequently confirmed receipt on the test handset. This is evidence for that exact one-recipient connectivity test only.
- The tested account line remains recorded/displayed as **Advertising**. The successful one-recipient Bulk test does not establish service-line classification or reachability to advertising-blocked recipients.
- Authenticated `GET /v1/templates` returned HTTP 200 / API status 1 but **0 templates** on the inspected first page. There is no current template ID in the captured account inventory for a Verify test.
- Customer Sender Adapter, owner send workflow, inbound live GET, report GET, and all customer send paths remain inactive/locked; Sandbox and Production POST nodes remain disabled; `manual_send_authorized=false`.
- Current operational registries and synthetic Attempt table remain empty after cleanup. No approval was inserted into a production registry.

## 3. Official SMS.ir public documentation reviewed

### 3.1 Bulk is not inherently a service route

The official REST API page describes Bulk as sending from the account's dedicated line and states that if the dedicated line has not been service-enabled, Bulk messages will not reach the blacklist. Its request contract requires a `lineNumber` and free-text `messageText`.

Source: https://sms.ir/rest-api/  
Relevant official page sections: “ارسال پیامک از خط اختصاصی” and “ارسال گروهی”.

### 3.2 Verify is the documented service-line / pattern route

The official REST API page describes Verify as a route for verification codes, confirmation messages, purchase invoices and other high-priority, dynamic-parameter messages. It says the messages use service lines and can reach recipients who have blocked promotional SMS; a template must first be defined in the panel. The Verify request uses `mobile`, `templateId` and `parameters`, rather than the Bulk lineNumber/free-text structure.

Source: https://sms.ir/rest-api/  
Relevant official page sections: “ارسال پیامک از خط خدماتی” and “ارسال VERIFY”.

**Implementation consequence:** do not conflate Bulk success on an Advertising line with service reachability. Keep Bulk and Verify as separate method contracts. Verify remains unavailable for the current test account until a real approved template is present and its exact permitted use is confirmed.

### 3.3 Public line-service requirements vary by prefix/operator

The official “خدماتی سازی خطوط” page says that reaching the advertising blacklist requires service-enabling the sender line through the relevant documents/undertakings and operator process.

The page currently lists materially different pathways:
- Prefixes 1000 and 3000: its stated service-enabling path requires a legal entity; individual applications are not accepted by the listed MCI pathway.
- Prefix 998: the page says a natural person with a business license, as well as a legal entity, may apply; the service type is selected during purchase/request.
- Prefix 9000: the page says the line is service by default after the purchase documents are submitted; it also lists natural persons with a business license as eligible applicants.
- The page describes recipient lists, undertakings and specific content-purpose descriptions. It warns that misuse of service lines for promotional content can result in removal from the whitelist and further consequences.
- The public comparison table gives indicative processing/guarantee information, but exact costs, documents, timing and acceptance remain operator/account dependent and must be confirmed by SMS.ir for this account.

Source: https://sms.ir/خدماتی-سازی-خطوط/

**Important limit:** these public rules do not establish whether the account's already-owned Advertising line can be converted, whether it is eligible for a specific service purpose, or whether a replacement line can be bound to the existing API/account. Do not choose or buy a new prefix based only on the public table.

### 3.4 Official support contact routes

SMS.ir's public contact page lists:
- Email: `info@sms.ir`
- Ticketing via the authenticated panel
- Phone: `0212853` and `02127684000`

Source: https://sms.ir/contact-us/

## 4. Email audit and follow-up

The existing Gmail thread to `info@sms.ir` contains four outbound messages:
- 2026-11-01: initial detailed technical/compliance inquiry;
- two follow-ups on 2026-11-01;
- 2026-11-08: reminder that no response had arrived.

A fresh Gmail search for `from:info@sms.ir` over the previous 60 days and after 2026-11-08 returned **zero threads**. No written provider response was found.

A concise account-specific follow-up reply was created as a Gmail **draft** in the existing thread (thread ID `1a195a4cb75892a4`; reply anchor `1a1bc7d78b274382`). **It has not been sent.** The draft updates the provider with the actual owner test result and asks only the remaining questions:
1. Whether the exact current line can be service-enabled/converted and the required applicant type, documents, guarantee, cost and timeline; if not, which suitable service line is available for the account's legal status.
2. Whether Verify supports the intended order/service-lifecycle messages (not only OTP), and which template and content rules apply; whether Bulk with an approved service line is permitted.
3. Whether the approved route reaches advertising-blocked recipients.
4. Whether `لغو ۱۱` is auto-appended or must be part of the approved template, and how replies 11/12 are delivered and separated from CRM consent.
5. The required plan, tariff, template fees and API limits.

No API key, full destination number, or message body was added to the draft.

## 5. Evidence confidence boundaries

- The REST API and line-service pages above are first-party SMS.ir public documentation. They establish the provider's publicly described method split and general line-service application process.
- They do **not** provide a written ruling for this exact account/line, the current permitted message classes for this business, exact service eligibility or tariff, or exact current operator treatment of 11/12.
- Historical regulatory/news material and unofficial community API transcriptions remain secondary evidence only. They must not be used to mark a provider approval or account-specific message class as verified.
- The account's successful owner-device Bulk delivery proves only that one manually authorized request reached that handset. It is not evidence for service-line delivery to advertising-blocked recipients.

## 6. Next bounded action

1. Submit the prepared follow-up through the authenticated SMS.ir Support → Ticket route (preferred for account-specific routing), or send the Gmail draft to `info@sms.ir`. The previous email string has not received a response.
2. Ask support to route the request to both Web Service technical support and Line/Operator affairs; request a written answer against the actual account and exact sender line.
3. Do not create or populate line/template/business/consent registries from public general documentation.
4. Do not retry the owner send, try another line to bypass a blacklist, activate/publish customer workflows, or enable customer sending.
5. When written provider evidence arrives, update the method/message-class policy and its acceptance fixtures first; only then consider a controlled, newly authorized test.

## 7. Changes and non-actions in this checkpoint

- GitHub: this evidence review and its pointer are documentation-only.
- n8n: no workflow, node, credential, activation, publication or execution was changed.
- SMS.ir: no provider API call, send, inbound read, report request or provider configuration change was made in this review.
- Gmail: a draft was created only; no email was sent.
- Customer data and production registries: no reads or writes were performed during this documentation review.

**Decision:** the public method split is now clearer; the exact line/account service approval and message-class permission remain **BLOCKED pending written SMS.ir confirmation**.


## 8. Fresh public-source cross-check — 2026-11-21

### First-party SMS.ir terms page

The publicly accessible SMS.ir Terms and Conditions page was read on 2026-11-21:
https://sms.ir/terms-and-conditions/

The page states that:
- the panel owner bears full legal responsibility for the content of sent messages; SMS.ir acts as the technical intermediary (public terms, ضوابط عمومی و مالی);
- prohibited content can lead to panel blocking and disclosure of user information to competent authorities when requested;
- unusual/unauthorized API activity, including unauthorized sending attempts, may lead to permanent access termination;
- the public terms discuss content and account-use restrictions, but the accessible text does **not** state the exact service-line eligibility or approval for this Business's post-purchase reminders, nor whether this specific Advertising line is convertible/approved, nor the recipient/consent/purpose policy for each message class.

This strengthens the reason to keep the customer send gate locked. It is not a positive service-line approval.

### Secondary technical corroboration — not provider authorization

Two independent, non-first-party SDK/API references were checked:
- \`github.com/marsxx2/sms-ir-api\` API notes: \`POST /v1/send/verify\` uses \`mobile\`, numeric \`templateId\`, and named \`parameters\`; \`POST /v1/send/bulk\` uses an explicit \`lineNumber\` and free-text \`messageText\`. The source itself labels its guide unofficial and says the panel's original Postman collection is not included.
- \`github.com/aliashahi/go-sms-ir\` / pkg.go.dev package version published 2026-11-16: documents Verify as a high-priority template method using service lines, and says only templates with approved status are usable. This is a third-party SDK description, not an account-specific provider decision.

These sources corroborate the method separation already supported by SMS.ir's own public feature/SDK materials, but they do not turn a technical API contract into permission to send:
- Verify remains template/parameter-driven and does not provide a caller-selected numeric \`lineNumber\` in its request body.
- Bulk remains free-text and explicitly requires a \`lineNumber\`.
- Never silently fallback from one to the other. The API route must be selected only after the exact account/line/message-purpose approval is documented.

References:
- Unofficial API mapping: https://github.com/marsxx2/sms-ir-api/blob/main/docs/smsir-full.md
- Third-party SDK docs (published 2026-11-16): https://pkg.go.dev/github.com/aliashahi/go-sms-ir

### Decision after this cross-check

No newly located public text authorizes this account's current Advertising line for messages to blocked/promotional-opt-out recipients, confirms the precise approved message classes for the proposed post-purchase lifecycle, or defines exact account-specific \`11\`/\`12\` handling. Public API and terms review cannot replace a written SMS.ir answer or authenticated panel evidence. Keep:
- customer SMS and provider POSTs disabled;
- the current \`Verify\`/\`Bulk\` separation fixed, with no automatic route fallback;
- template ID/approved status and exact parameter schema unpopulated until account evidence exists;
- service-line, recipient reachability, content-purpose, tariff, and \`11\`/\`12\` questions **BLOCKED** pending written provider confirmation.

No API request, send, line/template inventory GET, panel change, email send, credential change or workflow execution occurred in this cross-check.
