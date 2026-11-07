# SMS.ir Provider Research — Phase 4

**Review date:** 2026-11-01  
**Project:** n8n CRM Phase 4 only  
**Status:** Public-source research completed to this checkpoint; vendor-specific questions remain open. No Production credential was created, no live message was sent, and no workflow was activated.

## Purpose

SMS.ir is the intended primary SMS provider for Phase 4. This research is a provider-specific workstream, not a decision to make lifecycle policy depend on undocumented behavior. Phase 4 must use SMS.ir's supported routes as documented, enforce consent and message-category rules locally, and fail closed whenever sender eligibility, template approval, or delivery state is uncertain.

## Executive findings

1. SMS.ir exposes materially different delivery paths: Verify (approved template / service route), Bulk (same free text to many recipients), and Like-to-Like (different free text per recipient). The Smart SMS panel feature also describes parametric and matched modes. These must not be treated as interchangeable.
2. Verify is explicitly positioned for OTP, verification codes, purchase invoices and high-priority informational messages. It requires a template created in the panel and named parameters. SMS.ir describes Verify as using service lines and being capable of reaching DND subscribers. That capability is not blanket permission to send promotions through a service route.
3. Smart SMS's matched mode allows a different full text to be associated with each recipient in a spreadsheet. This is personalization functionality, not evidence that unapproved text can be sent through Verify or that DND / consent rules can be bypassed.
4. The public API documents a 25-character maximum for each Verify parameter value and error 117 for text not approved. It does not publicly specify the exact moderation / rendered-message checks applied to dynamic parameter values, nor a definitive Verify parameter-count limit.
5. Public pricing currently lists two, ten, forty and unlimited Quick Send templates by plan. The separate "parameters transferable to URL" row is not the same thing as the Verify API's `parameters[]` array; do not conflate them.
6. Public REST documentation provides delivery report polling by message ID, pack, live and archive endpoints, plus inbound SMS retrieval. No public REST push-webhook/callback contract was found in the reviewed API pages; confirm with SMS.ir whether a private/alternate callback product exists.
7. SMS.ir publishes service status and incident history. The public incident history includes a resolved API connectivity incident (4–7 July 2026) affecting fewer than 1% of users and a resolved 998 sender-operator issue (30 July 2026). Phase 4 should monitor provider availability and preserve queued work on outages.
8. Regulatory material says bulk informational and advertising SMS require prior subscriber permission. Therefore Phase 4 must have an auditable consent and suppression record; a post-purchase relationship alone must not be treated as consent for promotional cross-sell.
9. A public official API documentation page contains a key-shaped static value in an authentication example that is not clearly labeled as a placeholder. It was not copied, tested, or used. SMS.ir should confirm whether it is dummy/test data or a credential requiring revocation/rotation.
10. Current Phase 4 Sandbox evidence remains mixed: Verify simulation accepted once; Bulk and Like-to-Like each rejected the two API-listed sender line IDs with status 101. This does not establish that Production will accept them or that Sandbox caused the rejection.

## Product and feature map

### Panel features reviewed

- Dedicated sender lines and line types/operators.
- Bulk sending, spreadsheet/text-file imports, and scheduled sends.
- Quick Send / predefined patterns for service messages.
- Smart SMS:
  - **Parametric:** the overall message body stays the same; designated values (for example, recipient name) vary.
  - **Matched:** a spreadsheet pairs each mobile number with a different full message.
- Customer club / SMS White, contact storage and groups.
- Event campaigns, scheduled/advanced campaigns and A/B campaign comparison.
- SMS inbox / auto-responder tools.
- Message send/receive reporting, credit/line account data, and API access.
- Other features such as regional/LBS/BTS sending, number-bank marketing and XMA text assistance exist, but are not part of the Phase 4 post-purchase MVP.

The marketing page describes Smart SMS as useful for reminders, marketing, service messages and feedback. That page is product marketing, not a policy exception for using a service-line route.

## API surface and practical semantics

Base URL in the official examples: `https://api.sms.ir/v1/`. API key is sent in the `X-API-KEY` header. Use modern REST; avoid the legacy URL send method that places credentials in URL/query fields.

| Route | Purpose | Publicly documented constraints / notes |
|---|---|---|
| `POST /send/verify` | One recipient, approved template, named dynamic parameters | `mobile`, `templateId`, `parameters[{name,value}]`; template first defined in Quick Send; parameter value max 25 characters (error 114); missing parameter name (116); text not approved (117); custom/personalized template plan upgrade may be required (119); line activation may be required (123). |
| `POST /send/bulk` | One common free-text body for multiple recipients | `lineNumber`, `messageText`, `mobiles[]`, optional `sendDateTime`; max 100 mobiles per request; documented scheduling window is 1 hour to 365 days. |
| `POST /send/likeToLike` | Different free-text body per recipient | `lineNumber`, `messageTexts[]`, `mobiles[]`; matching array lengths required; max 100 texts and 100 mobiles. |
| `GET /send/{messageId}` | Individual sent-message report | Returns message text, recipient, sender line, cost, send time, delivery state and delivery time. |
| `GET /send/pack/{packId}` | Report for a send pack | Use to reconcile bulk/Like-to-Like outcomes. |
| `GET /send/live`, `/send/archive` | Sent-message reporting | Paginated current/archive reports. |
| `GET /receive/live`, `/receive/archive`, `/receive/latest` | Inbound SMS retrieval | `receive/latest` docs state each received SMS is available through that method only once, then becomes read. Do not use it as an unreliable repeated poll without durable ingestion and deduplication. |
| `GET /credit` | Account credit preflight | Read-only. |
| `GET /line` | Lines reported ready for sending | Read-only; the Sandbox testing discrepancy means list membership must not be assumed to prove every send method accepts the line. |

### API error cases relevant to Phase 4

- 10 / 11: invalid or inactive API key.
- 12: API key restricted to configured IP addresses.
- 13 / 14: inactive or suspended account.
- 20: request count above permitted limit; public docs do not specify the numerical rate, concurrency, or reset interval.
- 101: invalid sender line.
- 102: insufficient credit.
- 104: invalid destination.
- 105 / 106: too many mobiles / texts.
- 109 / 110: invalid scheduled time / unequal mobile and text arrays.
- 111 / 112: send record not found / nothing to delete.
- 113: template not found.
- 114: Verify parameter value longer than 25 characters.
- 115: destination in the SMS.ir system blacklist.
- 116: parameter name empty.
- 117: submitted text not approved.
- 118: too many messages.
- 119: upgrade required for personalized/custom template.
- 123: sender line requires activation.

No numerical rate-limit specification, idempotency key, guaranteed retry semantics, or provider-side deduplication contract was identified in the public REST reference.

### Delivery state handling

The official docs' report examples include a numeric `deliveryState`. The implementation must use the provider's authoritative mapping and keep raw status alongside the normalized state. Distinguish API acceptance from operator delivery and handset delivery. Never mark a message "delivered" merely because the send endpoint returned status 1 / success and a message ID.

### Sandbox caveat

The official Sandbox guide says:
- It uses a separate Sandbox API key but the same base URLs.
- Requests/responses/error messages mirror Production structures.
- Responses are simulated; no real SMS is sent and no credit is deducted.
- Reports are not persisted.
- The documented default Verify test template is ID 123456 with parameter Code.
- Sandbox data are not real account/line/report data.

There is an internal inconsistency on the Sandbox documentation page: its Verify sample says GET even though the official Verify method elsewhere is POST. The actual prior diagnostic used POST and was accepted as a Sandbox simulation. Confirm with the provider rather than copying the Sandbox sample's GET verb.

## Plans and costs (published public page; must be reconfirmed before purchase)

| Plan | Displayed price | Gift SMS | Sender line | Quick Send templates | API keys |
|---|---:|---:|---|---:|---:|
| Basic | Free / permanent | 10 | 14-digit | 2 | 1 |
| Bronze | 299,000 Toman / annual | 300 | 14-digit | 10 | 5 |
| Silver | 999,000 Toman / annual | 1,500 | 12-digit | 40 | Unlimited |
| Gold | 1,999,000 Toman / annual | 3,500 | 10-digit | Unlimited | Unlimited |

Additional public pricing rows:
- "Parameters transferable to URL": Basic 1, Bronze 5, Silver 20, Gold unlimited. This is a distinct panel feature row; do not assume it limits or equals the Verify API's named parameters array.
- Contact storage: 1,000 / 10,000 / unlimited / unlimited.
- Contact groups: 10 / 50 / unlimited / unlimited.
- SMS White club contacts: 50 / 500 / 2,000 / unlimited.
- Displayed SMS price ranges vary by plan and credit volume; pricing page describes 70 Persian characters and 160 Latin characters per SMS segment, with telecom-dependent variation for later segments, and an additional 40-rial government share. Confirm current tariffs in the account before buying credit.
- The Basic free plan's existence does not prove that arbitrary production Verify templates are available on Basic: official API error 119 explicitly indicates a plan upgrade may be required for custom/personalized templates. Ask support which plans can create/use custom Verify templates and whether the Sandbox key counts toward the one-key allowance.

## Sender-line / DND eligibility

The official line-service page states that service-line conversion has documentation and eligibility requirements. For some 1000/3000 lines it specifies legal-entity requirements, organization letterhead/email, named manager/representative details, declared target audience and exact content purpose. 998 and 9000 lines have separate purchase/eligibility procedures, including the possibility of a business license for natural persons. The published duration table shows different estimates by prefix, and the page warns operator acceptance may take several months. It also warns the line owner is responsible for complaints and can lose allowlist status if opt-out arrangements are absent.

Do not assume the free 14-digit gifted line is a service/DND-capable line, nor assume Verify's service routing means the account holder must independently hold a converted line. This specific distinction must be answered by SMS.ir for this account and intended message category.

## Regulatory and message-category safeguards

The published text of Iranian Communications Regulatory Authority Resolution 270, session 3, states that bulk informational and advertising SMS and other value-added SMS may not be sent without prior subscriber permission. A current news report quoting a regulator official reiterates this. Treat this as a required design constraint; request legal/provider classification for the exact lifecycle use cases.

For Phase 4:
- Transactional service notification (for example, purchase status / appointment / warranty or maintenance reminder) must be separately classified and have a documented lawful/consent basis.
- Cross-sell, accessory recommendations, discounts, offers, and promotions are marketing, even if triggered by a previous purchase. They must not be relabeled as service messages by putting campaign text into dynamic variables.
- Like-to-Like / Smart matched mode must not be used to bypass a DND restriction or template review.
- Maintain source, timestamp, purpose, channel, text/category, consent evidence, opt-out and suppression records. Recheck consent immediately before dispatch.
- STOP/opt-out must suppress queued messages before the next send; the inbound path must be built before production use.

This is engineering policy, not legal advice. Written classification from SMS.ir and, if needed, qualified Iranian legal counsel is required for ambiguous post-purchase reminders.

## Public reliability / status review

The official status page reviewed on 2026-11-01 showed listed service categories as Operational at the time of the check. The public incidents page included:
- API connectivity incident dated 4 July 2026, limited to fewer than 1% of users per the provider's update, resolved 7 July 2026.
- Operator issue affecting 998 sender IDs on 30 July 2026, marked resolved later that day.

These are provider-published incidents, not a full independent SLA history. No uptime percentage, API availability SLA, throughput guarantee, or incident notification API was found in the public material reviewed.

## Security review

- Modern API authentication uses `X-API-KEY`; store it only in an n8n credential, never in node JSON, workflow expressions, logs, GitHub, or support tickets.
- Avoid legacy URL-based sending that includes API credentials in request URL/query parameters.
- The official `https://sms.ir/rest-api/` page includes a literal-looking, unmasked key string in an authentication example around the X-API-KEY section. Another official sample page has a different key-shaped string with partial masking. No value has been copied into this project or tested. Ask the provider's security team whether these are intentionally dummy examples or exposed credentials; if any are genuine, they should be revoked/rotated and the documentation corrected.
- The API docs mention IP restrictions. Do not enable an allowlist until the actual n8n outbound IP is stable and support confirms which IPs to allow; otherwise, a key may fail with status 12.

## Previous Phase 4/Sandbox evidence (do not overstate)

- Sandbox Verify POST (default template 123456, Code parameter) returned HTTP 200 and provider body status 1 once in execution 3498. This is simulation only; no handset delivery, real credit debit, or persistent report was tested.
- Sandbox Bulk calls with both sender IDs returned by Sandbox GET /line failed with HTTP 400 / provider status 101 in executions 3501–3503.
- Sandbox Like-to-Like using one of the returned sender IDs also failed with HTTP 400 / status 101 in execution 3521.
- Therefore no free-text SMS.ir method is validated. Do not infer this is caused by Sandbox; official docs say validation errors mirror Production. Do not retry against Production or a real customer number without completing read-only preflight and obtaining a specifically authorized controlled one-message test.
- Phase 4 remains inactive, with SMS boundary disconnected, no Production credential and no sender node. No real SMS has been sent.

## Required questions for SMS.ir technical / account support

The following questions are prepared for a provider ticket/call; answers should be recorded verbatim with ticket ID/date and the support agent/team where possible.

1. **Verify template policy:** Does the platform inspect the fully rendered text after parameter substitution? Which moderation/content rules apply to parameter values? Can a parameter contain an arbitrary sentence, marketing offer, URL, phone number or unrelated text, or must it match a declared data field/value class?
2. **Error 117:** What exact conditions cause "text not approved"? Is approval applied to the pattern only, final rendered text, each parameter, or a combination?
3. **Use-case eligibility:** Are post-purchase maintenance/service reminders, warranty notices, availability alerts and post-service follow-ups permitted via Verify? Are accessory recommendations, discounts, upsell/cross-sell and loyalty offers disallowed on Verify/service lines and required to use an advertising route?
4. **DND / consent:** What does a Verify send actually bypass (operator promotional DND, SMS.ir own blacklist, both, or neither)? What evidence of prior consent is required for transactional/informational versus promotional messages? Is consent required for all bulk informational messages?
5. **Plans:** Can the Basic/free plan send Production Verify using custom templates, or is an upgrade required (error 119)? What plan level is needed for custom patterns, and does Sandbox key consume the one API-key slot?
6. **Limits:** What is the actual max number of named parameters in one Verify template/request? Is the 25-character value limit measured in Unicode code points, UTF-16 units, bytes, or another rule (including Persian characters, combining marks and emoji)?
7. **Pattern quotas:** Confirm the Quick Send counts per plan and clarify whether the URL parameter quotas are unrelated to Verify parameters. Are templates subject to separate approval/expiry/review limits?
8. **Sender lines:** Why did Sandbox GET /line return lines that Bulk and Like-to-Like reject with 101? Does Verify select its own service line independently? Which Production sender type supports each method and account plan?
9. **Service-line onboarding:** Can a natural person with a business license use a service route for these cases? Which documents, proof of existing customer base, opt-out process, guarantee, expected activation period and recurring requirements apply to each line prefix?
10. **Rate and concurrency:** What are the limits for requests per second/minute/day, parallel connections, messages per pack and concurrent sends? What is the reset/backoff recommendation for status 20 and HTTP 429/5xx?
11. **Retry / duplicates:** Does SMS.ir support an idempotency key or any duplicate-request detection? If a client times out after the provider accepted a send, what exact method avoids a duplicate resend?
12. **Delivery reports:** Is a signed HTTP webhook/callback available for delivery-state changes (including Verify)? If yes, provide payload schema, signature algorithm, timestamp/replay protections and retry policy. If not, what polling cadence, retention window and terminal-state mapping are supported?
13. **Inbound messages:** Is `receive/latest` consumptive exactly once? What are retention windows and polling limits for live/archive inbound endpoints? Is there an inbound webhook or keyword automation for STOP/HELP?
14. **Billing:** Is Verify billed per segment on the same tariff basis as Bulk? Are invalid/blocked/non-delivered attempts charged? How does the 40-rial government share apply, and how are refunded/cancelled scheduled messages accounted for?
15. **Scheduling:** Can scheduled packs be cancelled up until the send boundary? What are the exact time zones, minimum lead times and race semantics when deleting close to send time?
16. **Security:** Confirm the key-shaped value in the official public API docs is not a live credential. If it is, confirm revocation/rotation and documentation cleanup. Provide recommended key rotation and IP allowlisting practices.
17. **Operational SLA:** Provide API uptime/maintenance SLA, incident notification channel, service-specific availability and support escalation route for API 101 / 119 / 117 and operator delivery failures.

## Support contact and outreach status

Official contact page lists:
- Telephone: 0212853 (published phone support 08:00–22:00).
- Ticket: app.sms.ir (published ticket support 08:00–24:00).
- Email: info@sms.ir (listed as daily/year-round support; contact page wording does not give a response SLA).

**Outreach has not yet been sent.** No connected outbound email account or authenticated ticket-panel session is available to submit a message on the user's behalf in this session. Do not claim the provider was contacted. The question set above is ready to submit once an authorized mail/ticket connection is available. No credentials or user account details should be included in the inquiry.

## Implementation implications for Phase 4

1. Keep provider-specific API details inside a dedicated SMS.ir adapter subworkflow; main lifecycle engine hands it a provider-neutral envelope.
2. Require an explicit category and route decision before any send: `transactional_verify`, `marketing_free_text`, or `blocked_unknown_category`. Unknown category must block.
3. Use Verify only when SMS.ir has confirmed that the exact use case/template is eligible. Keep fixed template ID + fixed placeholder allowlist in a versioned provider-template registry. The AI may not write arbitrary values into template parameters.
4. Treat Bulk and Like-to-Like as free-text methods, not a way to bypass service-route, template or consent controls. Marketing requires a separate permitted route and proven opt-in.
5. Validate all parameters deterministically (allowlisted name, type, normalized content, length, no markup/control characters or unapproved URL) and reject any attempt to use a customer-data variable as a free-text message carrier.
6. Before dispatch, recheck consent/opt-out/suppression, recipient validity, business policy, approved template version, current line eligibility, rate budget and quiet hours.
7. Persist immutable attempt metadata before network dispatch, including a unique internal request ID, template/version, category, consent snapshot, destination hash, and provider request fingerprint. Do not blindly retry an ambiguous timed-out POST; reconcile by provider reports before retry.
8. Record API acceptance, provider processing, operator delivery, handset delivery, failure and unknown separately. Poll reports with bounded cadence and backoff until terminal state/retention boundary; preserve raw provider response.
9. Poll inbound only through a durable ingest cursor/deduplication design; the documented `receive/latest` behavior must not lose STOP replies.
10. On status 20, HTTP 429/5xx, status page outage, or unknown result, keep actions queued/blocked with bounded retries and no duplicate send. Never activate the scheduler in response to an API success alone.
11. Use SMS.ir status/incident feed as one health input, but verify provider API read-only health (credit/line) separately.
12. Keep workflow inactive and all real send paths disconnected until vendor questions, Production read-only preflight, controlled one-message proof, report reconciliation, concurrency tests and consent feed tests all pass.

## References

### Official SMS.ir
- REST API reference: https://sms.ir/rest-api/
- Web service and Verify example: https://sms.ir/web-service/
- Pricing / plan comparison: https://sms.ir/pricing/
- Smart SMS parametric / matched modes: https://sms.ir/feature/ارسال-پیامک-هوشمند/
- Service-line eligibility and process: https://sms.ir/خدماتی-سازی-خطوط/
- FAQ: https://sms.ir/faq/
- Help center: https://sms.ir/help/
- Contact / support hours: https://sms.ir/contact-us/
- Live service status: https://land.sms.ir/services-status/
- Incident history: https://land.sms.ir/announcements/
- Official TypeScript SDK: https://github.com/IPeCompany/SmsPanelV2.TypeScript
- Official .NET SDK: https://github.com/IPeCompany/SmsPanelV2.DotNet
- Official GitHub organization: https://github.com/IPeCompany

### Regulatory / independent cross-check
- Resolution 270, session 3 (published text): https://naderjafari.com/resolutions/cra/1396/270-3
- News report quoting the Communications Regulatory Authority on prior permission for bulk advertising and informational SMS: https://www.didbaniran.ir/بخش-اقتصادی-4/222351-ارسال-پیامک-تبلیغاتی-و-اطلاع‌رسانی-بدون-اجازه-ممنوع-است
- Independent Trustpilot and review-site samples were too small to support a reliable quality ranking; do not infer a provider score from them.
- Third-party SDK/docs were used only as cross-checks, not as authority where they conflict with SMS.ir's own docs.

---
**Research checkpoint:** The website and public technical material are mapped enough to design the Phase 4 adapter boundary, but Production readiness remains blocked on SMS.ir's written answers to the questions above and the controlled Production verification sequence.


## Provider support outreach — 2026-11-01

- Sent the prepared technical/regulatory inquiry to the official public support address `info@sms.ir` using the user's connected Gmail account.
- Subject: `درخواست بررسی تخصصی فنی و مقرراتی SMS.ir برای اتصال CRM و پیامک‌های پس از خرید`.
- Gmail message/thread ID: `1a195a4cb75892a4`.
- The message contains 25 categorized questions covering Verify/template parameter moderation, permitted post-purchase use cases, Smart SMS parametric/matched semantics, plans, sender-line/DND eligibility, Sandbox status 101 behavior, API quotas, idempotency/retries, delivery reports/callbacks, inbound STOP/HELP, billing, uptime/SLA and a documentation security concern.
- No API key, password, customer phone number, account identifier or private account data was included.
- Status: **sent; awaiting provider response**. No response has yet been received or verified.
- Follow-up should be based on the provider's written answer and ticket/thread history. Do not create Production credentials, buy a plan, activate Phase 4, or send real SMS solely because the inquiry was sent.


## Independent second-pass research — 2026-11-01

This pass used the current public SMS.ir REST reference, panel help center, service-line policy pages, SMS.ir's n8n article, public status/incident pages, the official TypeScript SDK release page, public regulatory material, and a small public review sample. It is not based on or waiting for the support response.

### A. Template registration requirements

- SMS.ir's Quick Send help page says templates must contain fixed text with variable parameters wrapped in `#...` and include a website link; each template is reviewed by SMS.ir staff and approved/rejected before use.
- This creates a concrete product constraint: template library design must include a static business URL (unless support confirms an exception). A generic static domain or per-product/customer URL allowance is not clear and has been asked in the support follow-up.
- Do not invent URLs or put a dynamic arbitrary URL into a variable to work around the template rule.
- Sources: https://sms.ir/help/ (Quick Send / fast send pattern creation section).

### B. Smart SMS is currently documented as a panel/file workflow

- Smart SMS is introduced as a file-upload workflow:
  - Parametric: fixed message body with varying fields such as name/date; upload a sample spreadsheet and select its columns as variables.
  - Matched: each recipient can have a different complete message; upload the sample file and send the paired recipient/message rows.
- No separate public REST endpoint titled Smart Parametric or Smart Matched was found. The REST API documents Verify, Bulk and Like-to-Like. Treat Smart SMS as a panel campaign capability, not an API capability, unless SMS.ir provides a supported endpoint.
- Phase 4's event-driven n8n path should not depend on manual spreadsheet uploads. Use supported REST methods after confirming policy and sender eligibility.
- Sources: https://sms.ir/help/ ; https://sms.ir/rest-api/.

### C. API granularity, partial outcomes and capacity

- Verify request schema contains exactly one `mobile`, one `templateId`, and a `parameters[]` array; it does not expose a batch recipient array. Therefore each Verify request is for one destination. Model queue dispatch accordingly: one attempt/message ID per customer/action, with throttling and request-budget controls.
- Bulk has one common `messageText` for up to 100 mobiles. Its response may contain zero or null values in the `messageIds` array for individual recipients; docs identify zero as a system-blacklisted mobile. A successful pack-level response must not be treated as 100% recipient success.
- Like-to-Like accepts paired `mobiles[]` and `messageTexts[]`, equal in length, up to 100, and optional `sendDateTime`.
- Verify response returns a single message ID and cost. Bulk/Like-to-Like return pack ID, message IDs and pack cost.
- Request HTTP statuses documented: 200 success, 400 logical error, 401 auth error, 429 request cap, 500 unexpected error. The body also contains SMS.ir's logical `status`; check both layers.
- Time values in API docs are Unix timestamps based on UTC. Convert business-local schedule instants to UTC deliberately; do not pass local clock values as though they were UTC.
- Sources: https://sms.ir/rest-api/ (Verify, Bulk, Like-to-Like, request headers and reports sections).

### D. Inbound, opt-out and retention have implementation consequences

- `GET /receive/latest` returns each received SMS once only; after that it is marked read and cannot be retrieved again through that endpoint.
- `GET /receive/live` returns today's incoming messages including read and unread, paginated; archive receive reports are available by date/page. The panel guide states report archives are retained for three months, but API retention is not explicitly confirmed.
- The periodic campaign help page says the panel appends `لغو11` to campaign texts. This does not prove Verify API templates receive the same suffix automatically. The user has asked support to clarify whether Verify, Bulk and Like-to-Like append it automatically, and what happens after an incoming 11.
- The regulatory material and regulator statements say prior subscriber permission is required for bulk informational/promotional messaging, and the service notification flow uses `لغو11` to opt out; 12 is described for rejoining. Do not treat a purchase alone as consent for promotional messages.
- Phase 4 should ingest inbound messages durably, deduplicate by `receiveReturnId`, persist the raw message, apply opt-out before ordinary reply handling, and reconcile inbound polling with a durable watermark. Do not depend on `receive/latest` as the sole repeated poller.
- Sources: https://sms.ir/rest-api/ ; https://sms.ir/help/ ; https://www.tasnimnews.ir/fa/news/1402/07/29/2975399/ ; https://naderjafari.com/resolutions/cra/1396/270-3.

### E. Scheduling controls

- Bulk and Like-to-Like allow a scheduled send time from one hour in the future to up to 365 days.
- The documented cancel method is `DELETE /v1/send/scheduled/{packId}`; cancellation is allowed only until three minutes before scheduled execution. No guarantee about race behavior once the send boundary begins is documented.
- Verify does not expose a `sendDateTime` field in its public request schema, so treat it as immediate send only unless vendor confirms otherwise.
- Phase 4 should own scheduling in its durable queue and dispatch Verify at the due time; provider-side scheduled Bulk/Like-to-Like is not the default path for customer lifecycle events.
- Source: https://sms.ir/rest-api/ (send scheduling and remove scheduled sections).

### F. Service-line eligibility and opt-out operating obligations

- SMS.ir says all numbers intended to reach DND subscribers must pass through service-line service activation.
- 1000 service-line activation: only legal entities; natural-person requests rejected by MCI; 400–500 MCI subscriber numbers; company commitment and a 500 million Rial promissory note are listed.
- 3000 has similarly strict legal-entity conditions.
- 998 (Shatel Mobile): legal entities and natural persons with a business license can apply; choose service type at purchase; availability and additional documentation are supplied by support.
- 9000 (Asiatech): legal entities and natural persons with a business license can apply; line is described as service by default; ID, business-license / company documents, commitment and promissory note are required.
- Service-line owners are responsible for complaints/opt-out; SMS.ir states a subscriber list must be supplied, updated/filtered monthly, and opt-outs/no-longer-customers removed. Service-line misuse for marketing can cause sender ranges to be removed from whitelist.
- Conflicting lead times are published: the table says up to one month for several lines (and a separate 9000 estimate), while the FAQ gives up to 72 business hours for 998/9000 and up to 2 months for some other prefixes. Treat these as unverified until provider confirms for the precise line and account.
- Critical unknown: Verify docs say it routes via service lines and its request does not have `lineNumber`; Quick Send UI suggests choosing “service lines” in the panel. We have not confirmed whether every plan/account can use SMS.ir's shared service lines without independently purchasing/converting a dedicated service line. Do not conclude the user must purchase 998/9000 before support responds.
- Sources: https://sms.ir/خدماتی-سازی-خطوط/ ; https://sms.ir/rest-api/ ; https://sms.ir/help/.

### G. Official n8n integration article — useful but do not copy unsafe credential handling

- SMS.ir has an official n8n tutorial demonstrating HTTP Request nodes for Bulk and Verify, confirming no native SMS.ir n8n node is required.
- The tutorial's illustrative form passes the API key as an ordinary form field and maps it into the header. This is not acceptable for Phase 4 production: the credential must be stored in n8n's dedicated HTTP Header Auth credential (header `X-API-KEY`), never in form fields, workflow input, visible node JSON, or execution logs.
- The tutorial is a simple integration example, not proof of consent enforcement, rate limiting, retries, deduplication, report reconciliation or production-grade safety.
- Sources: https://sms.ir/lab/n8n/ ; https://docs.n8n.io/integrations/builtin/credentials/httprequest/.

### H. Delivery and provider acceptance must remain distinct

- API report fields include message ID, recipient, message text, send time, line number, cost, delivery state and delivery timestamp.
- Published `deliveryState` meanings include: 1 delivered to handset, 2 not delivered to handset, 3 processing in telecom, 4 not delivered to telecom, 5 delivered to telecom, 6 error, 7 DND/blacklist. Preserve the raw code and map states with explicit tests.
- API send result `status=1` is acceptance/operation success; it is not equivalent to handset delivery. Poll report by message ID/pack to reconcile later.
- Sources: https://sms.ir/rest-api/ (reports and status code tables).

### I. Pricing, traffic and cancellation costs

- Public pricing page currently states 70 Persian characters per SMS segment and 160 Latin characters; later segments vary slightly by telecom standards. A separate 40 Rial government share is added per segment. Real effective tariff varies by plan/volume and must be read from account/current tariff before buying.
- Panel guide says reports are available in daily view for 24 hours and archive reports for three months, and exports are possible. It does not prove API data retention for the same period.
- The public docs do not give a numerical rate-limit value, requests-per-second, concurrency cap, or recommended backoff for logical status 20 / HTTP 429. No idempotency-key or guaranteed duplicate suppression contract is documented.
- Sources: https://sms.ir/pricing/ ; https://sms.ir/help/ ; https://sms.ir/rest-api/.

### J. Service status and operating history

- At the time of the second pass, SMS.ir's live status page showed Service SMS (DND), OTP, Transactional SMS, URL sending and the listed gateway categories as Operational. This is a point-in-time status check, not an SLA or an assurance of Production line/account eligibility.
- Published incident history includes a 998 Shatel Mobile delivery incident on 30 July 2026, marked resolved the same day, and an API connectivity incident dated 4–7 July 2026, also marked resolved.
- Design requirement: provider status page is a secondary signal; actual GET preflight, request response and delivery-report polling still required. Preserve due queue entries on any provider outage/unknown state.
- Sources: https://land.sms.ir/services-status/ ; https://land.sms.ir/announcements/.

### K. Official SDKs and third-party usage evidence

- The official TypeScript package `sms-typescript` was listed on npm as version 2.0.3 at the time of review, published about three months earlier, with native Fetch and zero runtime dependencies; it exposes Verify, Bulk, Like-to-Like, report and account methods. This is evidence of a current official client, but Phase 4 should prefer n8n's native HTTP Request node and managed credential so API behavior/response handling remains visible and testable.
- Official .NET and Python SDKs also expose Verify, Bulk, Like-to-Like, reports, latest/live/archive receive, credit and line operations.
- Public GitHub issue samples include authentication configuration errors, a report of an empty/non-JSON response causing a Python client parsing error, and a reported older Node package dependency audit issue. These are isolated issue reports, not statistically valid evidence that SMS.ir is unreliable. Do not infer provider quality from them; use them to justify explicit HTTP error handling and avoiding reliance on stale third-party wrappers.
- Independent user reviews are sparse: one review site showed only five votes (3.0/5), with mixed user narratives including positive support/refund comments and complaints about delivery/billing/line eligibility. This sample is too small and self-selected to support a reliable rating. Treat as anecdotal warning signals only, not a provider verdict.
- Sources: https://www.npmjs.com/package/sms-typescript ; https://github.com/IPeCompany/SmsPanelV2.TypeScript ; https://github.com/IPeCompany/SmsPanelV2.DotNet ; https://github.com/IPeCompany/SmsPanelV2.Python ; https://nazarkade.com/review/sms.ir.

### L. Documentation inconsistencies to track

- REST API Sandbox sample section displays a GET request method while the same body is the Verify POST payload and the live Verify reference documents POST. Our Sandbox test correctly used POST and returned simulated success. Vendor should correct/confirm the Sandbox guide.
- REST API examples contain inconsistent sample credential strings. One literal-looking key-shaped string was not copied, reused or disclosed; it is flagged for provider security clarification.
- Service-line page and FAQ disagree about activation lead times.
- The panel guide says campaign sends automatically append `لغو11`, but Verify API documentation does not specify whether that suffix is auto-appended. Vendor has been asked to clarify.
- Public docs expose one list of SMS.ir IP addresses for “IP Whitelisting” while account docs discuss restricting API keys to caller IPs. Do not configure an allowlist until support explains direction and which side each address belongs to.

### M. Additional support outreach — 2026-11-01

- Follow-up reply in the original support email thread added 8 questions, particularly the mandatory website link in templates, Smart SMS API availability, 998/9000 individual eligibility, conflicting activation timelines, Verify sender-line selection, scheduled-send cancellation race, inbound polling and API report retention.
- A second short follow-up added 3 more precise questions: whether `لغو11` is automatic for Verify/Bulk/Like-to-Like and how an incoming 11 affects future sends; how/where opt-out state is enforced; and which IPs belong in the client's API-key allowlist versus SMS.ir's own network.
- Gmail thread ID: `1a195a4cb75892a4`. Follow-up message IDs: `1a195ac6e64a2c11` and `1a195ae939363335`.
- The thread was re-read after sending: it contains the two sent follow-ups and the original message; no reply from SMS.ir was present at that check.
- Status: **25 initial questions + 11 follow-up clarifications sent; awaiting SMS.ir's written response**. This research continues independently of the email response.

## Current assessment after second pass

- SMS.ir's API and panel capabilities are sufficiently documented to sketch a Phase 4 adapter, but the key operational decision is still unresolved: which supported service route and sender identity can be used by this user's account for exact post-purchase cases, and under what opt-in/template rules?
- The best current candidate for service notifications is Verify with a small, pre-approved, versioned template catalogue; this remains conditional on the provider answering the template-link, variable-content, service-use-case, line availability, opt-out and plan questions.
- Do not use Smart Matched as an API substitute, and do not use Bulk/Like-to-Like to evade DND or template policy.
- Phase 4 should dispatch one Verify request per customer action, enforce consent and purpose independently, persist attempt metadata, rate-limit, poll message reports, and process inbound opt-outs durably.
- Production credential, plan purchase, sending activation and any real SMS remain blocked pending provider confirmation and later controlled approval/test.


## Further protocol and security detail — 2026-11-01

- HTTP response classes documented by SMS.ir are 200 success, 400 logical error, 401 authentication error, 429 request limit, and 500 unexpected failure. The JSON envelope also includes SMS.ir's logical `status` and `message`; always inspect both HTTP and body-level status.
- Verify is a single-destination method: one `mobile` field, one `templateId`, one parameter array. Its response carries one `messageId` and cost. Bulk/Like-to-Like are batch pack operations and should not be used as a shortcut around template/service-route rules.
- Bulk response docs explicitly show that each position in `messageIds[]` can be a message ID, zero or null; zero is documented as a recipient in SMS.ir's blacklist. The page still contains struck-through/null wording for invalid number or too-long text, so treatment of null/partial failures requires exact testing and support confirmation.
- `send/live` and `send/archive` support paginated reports up to 100 records per page. `receive/live` provides today's incoming messages, including read/unread, with pagination and `sortByNewest`; early hours can also expose previous-day messages. Inbound `receive/latest` remains read-once. A durable poller needs an overlap window + `receiveReturnId` deduplication and retention checks.
- The panel has recurring and event-based campaign builders based on groups/events saved in its contact book. The panel automatically appends `لغو11` to periodic/event campaigns. This is distinct from a proof that REST Verify automatically appends the opt-out text. Phase 4 should own its event/scheduling state rather than depend on manually maintained panel groups.
- The public REST API also documents a legacy `GET/POST /v1/send` method that puts username/password/API key and message details in URL/query parameters. Do not use it. Use modern endpoints with `X-API-KEY` header and n8n's dedicated credential.
- API documentation's security section lists two SMS.ir server IPs to be allowed through a customer's firewall for SMS.ir-originated/failover traffic; separately, panel/API-key status code 12 refers to an API key limited to configured client IPs. These are different directions/configurations and can be confused. A third follow-up email asks support to clarify exactly which side/addresses belong in each allowlist. No IP configuration has been changed.
- The current official REST error table ends at code 123. A third-party mirror of older docs lists code 124 (OTP-only template classification), but because it is absent from the current SMS.ir page, do not use 124 as a current authoritative contract until SMS.ir confirms it.
- Sources: https://sms.ir/rest-api/ ; https://sms.ir/help/.

## Updated support status — after third follow-up

- The original sent message and both follow-ups were re-read from Gmail. Thread contains only the three outbound messages from the user's account; no incoming response from SMS.ir had arrived at the time of this check.
- Total sent inquiry content: 25 initial categorized questions + 8 follow-up questions + 3 final clarifications (36 question points), across message IDs `1a195a4cb75892a4`, `1a195ac6e64a2c11`, and `1a195ae939363335`, all on thread `1a195a4cb75892a4`.
- The last follow-up explicitly asks whether `لغو11` is appended automatically in Verify/Bulk/Like-to-Like, whether the provider centrally suppresses later messages after receiving 11 or requires customer-side suppression, and how the provider's own IP allowlist differs from API-key client-IP restrictions.
- Status remains: sent, awaiting provider response. No real account credentials or customer data included.
