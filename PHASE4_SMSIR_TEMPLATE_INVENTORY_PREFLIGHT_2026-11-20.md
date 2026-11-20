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
