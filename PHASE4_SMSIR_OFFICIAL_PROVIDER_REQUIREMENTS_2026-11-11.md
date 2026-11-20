# Phase 4 — SMS.ir Official Provider Policy and API Requirements (2026-11-11)

## Executive interpretation

The current Phase 4 technical integration is now proven through the main inactive Due Worker in synthetic execution 5064. That result does **not** confer provider authorization or enable production sending.

The official SMS.ir REST documentation describes a Verify endpoint that sends a provider-defined template with dynamic parameters and routes through service lines. SMS.ir's official service-line policy separately imposes a service-ization / audience / content-purpose process for reaching blocked promotional recipients. Technical ability to call Verify must therefore not be treated as blanket approval for arbitrary lifecycle or marketing content.

Keep the Phase 4 send and report gates locked until real account-specific evidence is supplied and reviewed.

## Official API contract verified from SMS.ir's REST documentation

### Verify submission

Official documentation describes:

- Method: `POST`
- Endpoint: `https://api.sms.ir/v1/send/verify`
- The request requires a recipient `Mobile`, integer `TemplateId`, and a `Parameters` array.
- Each Parameter requires `Name` and `Value`. `Name` is the key declared in the panel template, without the surrounding `#` markers.
- A successful response returns an integer `MessageId` and a `Cost` value.

The same documentation describes Verify as a high-priority, dynamic-parameter method and says the message template must first be defined in the SMS.ir panel's Fast Send area. The SMS.ir OTP feature page describes custom templates under Programmers → Fast Send and integration through the Verify method.

**Phase 4 consequence:** keep `Provider_Template_ID` distinct from the business-layer `Template_ID`. Preserve the panel-issued numeric ID, template version, exact parameter schema and approval/provenance reference in Message Template Registry. At runtime, pass only parameter names that exactly match the selected template's declared keys; do not invent names or values. The existing Resolver→Attempt path already sources the provider template ID and sender identity from the selected Registry row and validates parameter names/required values.

Official sources:
- https://sms.ir/rest-api/ (Verify method, lines 550–605 in the page)
- https://sms.ir/feature/پیامک-otp/ (template setup and Verify integration)

### Per-message delivery report

Official REST documentation describes:

- Method: `GET`
- Endpoint: `https://api.sms.ir/v1/send/{messageId}`
- `messageId` is an integer.
- The response includes `MessageId`, mobile number, message text, send timestamp, line number, cost, nullable-byte `DeliveryState`, and nullable delivery timestamp.

The same official REST page includes a dedicated delivery-state table, rechecked on 2026-11-13. It documents: 1 = delivered to handset; 2 = not delivered to handset; 3 = processing at telecom; 4 = not reached telecom; 5 = reached telecom; 6 = error; 7 = blacklist.

**Phase 4 consequence:** the existing synthetic-tested classification for codes 1–7 is now supported by the provider's published table: 1=delivered; 3/5=pending; 2/4/6/7=failed. Code 5 means reached the telecom operator, not the handset, so it must remain pending. `DeliveryState=null`, code 8 and every unlisted value remain unknown/fail-closed; code 8 is not in the official table. Validate `Provider_Message_ID` as a positive integer before any future report lookup, and do not retain Mobile or MessageText in normalized operational evidence.

Official source: https://sms.ir/rest-api/ (per-message report lines 649–667; delivery-state table lines 1211–1221).

## Official service-line / content-purpose requirements

SMS.ir's official service-line page explains that sending to recipients who have blocked promotional messages requires the line to pass the service-ization process. The process includes provider/operator review of documents and commitments that the line will be used to contact the sender's own audience.

The official page also states, among other line-class-specific requirements, that:
- The target audience and intended service-message content must be described clearly and specifically in the application.
- Service lines must not be used for advertising; content outside the declared/approved service purpose can lead to loss of service status and legal consequences.
- Opt-out provisions matter: complaints and lack of a practical way to stop messages can cause removal from the whitelist.
- The customer list must be maintained; people who opt out or are no longer customers must be removed, and the list is to be updated.
- Exact documentation, guarantees, eligibility and timelines vary by line class and applicant type. Do not apply one line-class checklist as a universal requirement for every SMS.ir number.

**Phase 4 consequence:** an enabled line, an API credential, a successful Verify template match, or a generic boolean such as `Message_Policy_Approved=true` is not, by itself, proof that every queued message class is authorized. Before release, the real provider approval evidence must explicitly cover the business's audience and the message categories/content being sent. Post-purchase care, service reminders and customer lifecycle messages must not be silently treated as advertising-safe or service-approved merely because they use Verify.

The existing Outbound Line Registry already contains `Provider_Approval_Reference`, `Message_Policy_Approved`, `Message_Policy_Approval_Reference`, `Optout_Policy_Verified`, and related evidence fields. Populate these only from actual, authorized provider/business source evidence. Ensure the referenced message-policy approval is specific enough to establish which message purposes/classes and audience it covers. Do not seed these operational records from synthetic fixtures.

Official source: https://sms.ir/خدماتی-سازی-خطوط/ (service-ization process, audience, content-purpose and opt-out requirements)

## Evidence classification and unresolved items

| Item | Current evidence | Release status |
|---|---|---|
| Verify endpoint shape | Official SMS.ir REST API documentation | Technically documented; no request has been sent |
| Provider template ID type | Official documentation: integer | Use positive numeric ID; actual account template still requires registration |
| Verify parameter keys | Official documentation: exact panel template keys, without surrounding `#` | Validate exact names and values from actual panel template |
| Single-message report endpoint | Official documentation: GET by integer MessageId | Endpoint documented; actual account entitlement and report retention not confirmed |
| DeliveryState code meanings | Official REST page publishes codes 1–7 | Existing 1–7 mapping confirmed; null/unlisted values fail closed |
| Service-line eligibility | Official service-ization process and obligations | Account/line-specific approval evidence required |
| Approved business message scope | Applicant must declare audience and message purpose/content | Actual scope approval required; do not infer from Verify support |
| Sandbox report retention | Official REST page says Sandbox reports are not recorded | Sandbox report polling is unsupported by the documented design; keep Sandbox GET locked |
| Production sender, plan, line and content approvals | Public docs cannot establish the user's private account status | Obtain from the authenticated panel/provider support before release |

## Required release evidence in Phase 4 registries

Before any production release, require:
1. Verified business/account/plan identity and source evidence.
2. A verified outbound line reference with the exact provider, environment, purpose and method eligibility.
3. Provider approval reference and an evidence record that explicitly covers the intended audience and message-purpose/classes.
4. Verified opt-out policy and operational suppression handling consistent with SMS.ir's stated line obligations.
5. A panel-created template ID/version, exact parameter schema and sender binding for each approved Message_Class / Trigger_Event_Type / channel / locale / provider / environment key.
6. Account-specific Production report entitlement, retention/latency and polling/rate-limit evidence before enabling report polling. The public DeliveryState table is now confirmed; a provider-written code dictionary is no longer required unless the account/API version differs.

No user credential, API key, live mobile number, or private account secret is recorded in this document.

## Safety status after integrated test 5064

- Main Due Worker → Resolver → claim/pre-send/Attempt → no-send finalization synthetic acceptance passed (execution 5064).
- Dedicated synthetic cleanup passed (execution 5070); independent readback confirmed zero residual rows in Queue, Attempts, Contact Permissions, Business Config, Outbound Line, Template Registry and Receipts.
- Main parent, Sender Adapter and Poller remain inactive.
- Sandbox and Production POST and GET HTTP nodes remain disabled.
- Poller caller policy remains `workflowsFromAList`, with Sender Adapter only.
- No Provider request, report lookup, actual SMS, workflow activation or publish was performed.

The integrated acceptance report is:
https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/blob/main/PHASE4_DUE_WORKER_INTEGRATED_ACCEPTANCE_2026-11-11.md


## Message-policy scope gate added after the official service-line review

The Outbound Line Registry now includes `Message_Policy_Scope_JSON`. The main Due Worker requires a valid versioned scope object, matching approval reference, non-empty audience and content-purpose descriptions, and exact inclusion of each queue item's `Provider_Message_Class`, `Event_Type`, and channel. An out-of-scope message class is stopped before Claim/Attempt even if a technical template exists.

Synthetic main-parent execution **5071** exercised:
- allowed class + exact template → the no-send-only path under static owner lock;
- exact template but out-of-scope class → blocked before claim;
- missing exact template → Resolver unverified and blocked.

Execution 5071 ended successfully, but the subsequent n8n detail read and one retry were unavailable. Final assertion payload and independent cleanup/readback are therefore pending. Do not treat 5071 as a fully closed acceptance until cleanup workflow `ck8X79cZQWV8FbLp` is executed for exact prefix `TEST-DW-INTEGRATION-20261111-1141-A-` and all seven table scopes are verified empty.


## Message-policy scope regression — isolated missing-template proof completed (2026-11-12)

Execution **5080** is the isolated follow-up to scope-gate execution 5071. The policy scope explicitly allowed `lifecycle_template_missing_test` while no template row existed for that class. Results:
- The missing-template item had `message_policy_scope_verified=true` and Resolver `blocked_template_not_found` / `match_count=0` with `no_exact_message_template_match`; it was blocked before Claim/Attempt.
- A separate class with an exact Registry template but omitted from the allowed scope failed with `sms_message_class_outside_approved_provider_scope` before Claim.
- The one in-scope exact-template positive item was allowed only to no-send finalization; its single Attempt was read back as `blocked_before_send`, and the Queue claim was released.
- Main safety-block verification passed (two blocked items, zero verification errors). Cleanup execution **5088** passed and independent reads found zero rows in Queue, Attempts, Contact Permissions, Business Config, Outbound Line, Template Registry and Receipts.
- No Provider HTTP, actual SMS, report lookup, activation or publish occurred.

Full trace: https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/blob/main/PHASE4_DUE_WORKER_INTEGRATED_ACCEPTANCE_2026-11-11.md


## Message-policy scope schema v1.1 — identity and evidence provenance binding (2026-11-12)

The parent Due Worker now requires `Message_Policy_Scope_JSON.schema_version=1.1`. In addition to exact approved Message_Class, Trigger_Event_Type and channel membership, the scope must bind to the same Business_ID, SMS.ir provider, environment and exact Outbound Line Registry Provider_Line_Reference. Its `evidence_source_system` / `evidence_source_record_id` must match that line row's source identity. It also requires `evidence_verified=true`, verification status, evidence-document reference, verifier, valid verification/approval timestamps, and a non-expired expiry when one is supplied.

Synthetic execution **5089** passed:
- correctly bound scope → Claim/Attempt allowed only for no-send finalization; Attempt `blocked_before_send`, Queue claim released;
- wrong line reference → `sms_message_policy_scope_line_reference_mismatch`, blocked before Claim;
- wrong evidence source record → `sms_message_policy_scope_evidence_source_record_mismatch`, blocked before Claim.

All three had exact Resolver template matches, isolating policy-scope checks. Cleanup **5097** passed and independent readback confirmed zero rows in Queue, Attempts, Contact Permissions, Business Config, Outbound Line, Template Registry and Receipts.

This is an identity/provenance consistency guard, **not cryptographic authentication** of a Provider approval. The actual referenced SMS.ir/operator evidence still requires human/source verification before production release. The main parent/Sender/Poller remain inactive and all four Sandbox/Production POST/GET nodes remain disabled.


## Official REST documentation recheck — 2026-11-13 (supersedes earlier report uncertainty)

The official SMS.ir REST API page was re-opened and checked directly on 2026-11-13:

1. Per-message report: `GET /v1/send/{messageId}`, with an integer MessageId. The response includes Mobile, MessageText, nullable DeliveryState and nullable DeliveryDateTime. Keep Mobile and MessageText out of normalized operational evidence.
2. Official delivery states: 1 = delivered to handset; 2 = not delivered to handset; 3 = processing at telecom; 4 = not reached telecom; 5 = reached telecom; 6 = error; 7 = blacklist. Phase 4 mapping remains 1=delivered, 3/5=pending, 2/4/6/7=failed. Null, 8 and unlisted values remain unknown/fail-closed.
3. Sandbox: responses are simulated, no real SMS is sent or charged, and no send reports are stored; only the immediate response is displayed. The documented default Sandbox Verify template is ID `123456` with parameter `Code`. Do not attempt Sandbox report polling.
4. Verify method inconsistency: the general Verify contract specifies `POST /v1/send/verify`; the Sandbox sample labels its method `GET` despite displaying a JSON request body. Keep POST as the canonical Verify method; do not copy the apparent Sandbox sample typo.
5. Plan entitlement ambiguity: the public pricing page lists the Basic/free tier with one API key and two Fast Send templates, while the REST status table includes code `119` stating an upgrade is needed for personalized templates. These official statements are not fully harmonized. Check the authenticated panel and exact account behavior before assuming custom Verify template access or purchasing an upgrade.
6. Remaining report blocker: account-specific Production GET entitlement, retention/latency and approved polling/rate limits. The published DeliveryState table and Sandbox no-report behavior are no longer blockers.

Official references:
- REST API: https://sms.ir/rest-api/
- Pricing: https://sms.ir/pricing/
- Service-line requirements: https://sms.ir/خدماتی-سازی-خطوط/

No API key was used; no Provider request, SMS, report lookup, n8n execution, workflow activation or operational-registry write occurred during this documentation recheck.

## Method-specific route distinction — Verify vs. Bulk (2026-11-19)

A first-party source check was performed against SMS.ir's own OTP feature page and IPeCompany SDKs:
- SMS.ir's OTP page states the Verify service uses pre-defined/custom templates and service-line routing. It directs developers to create templates in Programmer → Fast Send and integrate through Verify. It also states custom template messages are not limited solely to numeric OTP content, while all content remains subject to provider/account policy.
- The first-party TypeScript SDK exposes sendVerifyCode(mobile, templateId, parameters) separately from sendBulk(messageText, mobiles, sendDateTime?, customLineNumber?).
- The first-party Laravel SDK likewise documents Verify with mobile/template/parameters and Bulk with an optional line_number.

**Required interpretation for Phase 4:**
1. Verify's request body does not carry a numeric lineNumber; the selected template and provider-side service route determine that path. The internal line/policy reference for Verify is evidence of approved service-route/audience/content-purpose, not a request-body line value.
2. Bulk requires an explicit numeric line; it must be verified against current GET /v1/line, the exact Outbound Line Registry row and purpose approval.
3. A GET /line result does not prove service-route eligibility or message-purpose approval for Verify.
4. Keep the Outbound Line Registry but make method eligibility explicit. Do not make numeric sender-line injection a universal precondition for Verify; do not create a false equivalence between provider route reference and Bulk lineNumber.
5. The personal smoke test may choose Verify only after exact template, parameter, plan and service-route/content-purpose evidence is approved; Bulk only after exact line and free-text purpose evidence is approved. No method fallback is allowed after a provider rejection.

First-party references:
- https://sms.ir/feature/پیامک-otp/
- https://github.com/IPeCompany/SmsPanelV2.TypeScript
- https://github.com/IPeCompany/SmsPanelV2.Laravel/blob/main/Send.md

The official REST reference timed out during this recheck; the earlier direct review is preserved in the existing requirements section. Synthetic method-aware adapter checks passed 22/22; they are not provider or n8n integration evidence. No provider request, registry write, workflow change or credential/permission change was made.

## Report Poller privacy and timestamp release gates (2026-11-19)

A static audit found that a per-message report response includes Mobile and MessageText and that the existing Poller removes them only after the HTTP Request node. Its workflow setting `saveManualExecutions=true` can retain raw manual-run node outputs even though successful/error production execution data is set to none. No explicit redactionPolicy is configured. Therefore no manual live report GET is allowed until manual execution saving is disabled for that path or a redaction policy is proven against the exact deployed n8n version and raw HTTP node output.

The audit also found that missing nullable DeliveryDateTime is replaced with the current poll/processing time first in the Poller adapter and again in the Receipt Reconciler. This is not a valid provider event timestamp and can create a false Queue Delivered_At. Preserve Provider_Event_At as blank/null when the provider did not return a delivery timestamp; Receipt_Received_At is the platform observation time.

See `PHASE4_SMSIR_REPORT_POLL_PII_RETENTION_AND_EVENT_TIMESTAMP_AUDIT_DRAFT_2026-11-19.md`. The 10-case local audit suite detected the issue; no provider report was retrieved, no n8n workflow was changed, and both GET nodes remain disabled.

## Nullable DeliveryDateTime handling and current Poller reachability (2026-11-19)

SMS.ir's per-message report contract describes `DeliveryDateTime` as nullable Unix time. For authenticated report lookup only, a null/absent provider event timestamp must not prevent a trusted status from being recorded, but the timestamp must remain null. The platform's observation time belongs in `Receipt_Received_At`; never copy it into `Provider_Event_At` or Queue `Delivered_At`. Malformed non-empty timestamps remain blocked. Other receipt sources retain their own timestamp requirements.

The current code violates this: Poller builder and parent Receipt Reconciler both substitute poll/processing time when the event time is absent. The recommended exact scope-specific correction and 23 isolated synthetic reference cases (23/23 pass) are recorded in `PHASE4_SMSIR_REPORT_POLL_PII_RETENTION_AND_EVENT_TIMESTAMP_AUDIT_DRAFT_2026-11-19.md`. No deployed workflow has been changed yet.

**PII reachability clarification:** Poller's manual trigger uses a synthetic report response, not the provider GET. The non-synthetic sub-workflow path is stopped by a static false report-authorization lock. Sender Adapter is its only allowed caller and has a separate static false send lock plus disabled POST nodes. Thus there is no currently reachable manual path to the raw PII-bearing report GET. Keep the privacy condition as a future release requirement: do not create a manual live-GET route; preserve caller/child production success/error execution saving none and progress false; prohibit raw console/error echo. Execution redaction is Enterprise-only and viewer-level, not at-rest deletion.
