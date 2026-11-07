# SMS.ir API research checkpoint — 2026-11-01

Scope: Phase 4 only. This is an evidence note, not a provider approval or production-readiness statement.

## Evidence reviewed

- Sandbox diagnostics execution 3498 returned HTTP 200 / provider status 1 for GET /v1/credit, GET /v1/line, and POST /v1/send/verify with template 123456 and Code=12345.
- Sandbox GET /line returned IDs 10002155613464 and 30004505000017.
- Existing Bulk execution 3503 and LikeToLike execution 3521 both returned HTTP 400 / provider status 101 (invalid sender line), despite the IDs being returned by GET /line. Neither request was repeated.
- Official SMS.ir API documentation: https://sms.ir/rest-api/
- Additional non-official references:
  - https://github.com/marsxx2/sms-ir-api/blob/main/docs/smsir-full.md
  - https://github.com/ali-toghiani/sms-ir-mcp/blob/main/docs/API.md
  - https://pkg.go.dev/github.com/darinehgroup/sms-ir-sdk-go

## Official documentation findings

1. SMS.ir explicitly describes the service-line Pattern method as suitable for verification codes, purchase invoices, order-status notifications and similar messages. It says the message text must first be defined as a Pattern in the panel; the service method is described as fast and able to reach blacklist recipients.
2. The official REST page's Verify section says the method supports verification codes, purchase invoices, and other high-priority dynamic messages. It says the Pattern is defined in the panel's quick-send section. This is strong evidence that the intended Verify method is not conceptually limited to OTP only, although account plan, template approval and exact account entitlement still need verification.
3. The official docs describe Bulk as using a dedicated sender line; without service activation, messages may not reach recipients who have blocked promotional SMS. LikeToLike is documented separately with parallel messageTexts and mobiles arrays.
4. The official GET /line description calls the returned values lines ready for sending. However, this account's observed Sandbox Bulk and LikeToLike requests still returned status 101 for the returned IDs. This discrepancy remains unresolved and should be investigated only after the diagnostic workflow is restored; do not repeat the failed sends without a justified changed condition.
5. Official Sandbox documentation says there is one default Verify template only: ID 123456, with fixed text «کد تایید شما: #CODE#». Sandbox returns simulated results, reports are not saved, and returned data has no real delivery meaning.
6. Official error table includes 101 invalid line, 113 template not found, 114 parameter value longer than 25 characters, 115 blacklist, 116 empty parameter name, 117 text not approved, 119 custom template requires plan upgrade, and 123 sender line needs activation. The official page reviewed does not list code 124; that code appears only in the non-official mirror and must not be treated as verified official behavior.
7. The official homepage's service-line section says the line-service activation process requires submitting documentation for review and forwarding to the operator; it also describes order-invoice notifications, installment-due reminders, and important notifications as use cases. See https://sms.ir/ and https://sms.ir/rest-api/.

## Important interpretation

- A successful GET /line proves the API can list line IDs; the observed status 101 means method-specific eligibility or the account's sender-line configuration still needs explanation.
- A successful Verify call using Code proves only that the default Sandbox OTP Pattern request was accepted. It does not test custom non-OTP Patterns.
- API acceptance (status: 1) is not delivery. Retain provider message IDs and reconcile via reports; only a documented final delivered state may mark an action delivered.
- No verified evidence establishes a signed delivery webhook/callback contract. Do not implement guessed callback authentication.
- The 25-character value limit is stated on the official API page for Verify parameter values. Keep it as a local boundary, but confirm exact Unicode counting behavior if it becomes operationally relevant.
- STOP/11 semantics and static-link requirements are not covered by the official API page reviewed.

## Outstanding non-OTP Verify probe — recovery required

- Diagnostics workflow XHP7v96Yap1klDGw (SMS.ir — Sandbox API Diagnostics), must remain inactive.
- Node: POST SMS.ir Verify — Sandbox Simulation Only.
- Original body:
  ```json
  {"mobile":"09120000000","templateId":123456,"parameters":[{"name":"Code","value":"12345"}]}
  ```
- It was temporarily changed to ORDER_ID=ORD-2048 and execution 3577 was started in Sandbox. n8n MCP then failed, so neither the final execution result nor restoration was verified.
- On n8n reconnection: read workflow; restore the exact original body above; verify inactive; inspect execution 3577. Do not run another probe before restoration and reconciliation.
- Because template 123456 is fixed to CODE, execution 3577 cannot prove or disprove custom service-template support, regardless of its result.
- Main Phase 4 workflow 4WbjLyw6AWo229Ym was not modified.

## Next valid provider verification

- First restore the diagnostics workflow and inspect execution 3577.
- Then identify whether the account can create/approve a custom service Pattern and obtain its actual template ID and parameter names without upgrading or switching to Production.
- Confirm whether the Sandbox API accepts that custom template ID. If Sandbox only accepts template 123456, mark this capability untestable in Sandbox rather than attempting to infer from an OTP-template mismatch.
- Separately resolve why Bulk/LikeToLike return 101 for line IDs listed as ready to send; do not retry unchanged requests.

## Phase 4 implementation constraints

- Keep all send-capable workflows and scheduler inactive.
- Do not use Production credentials, upgrade the plan, or send real customer messages without explicit user approval.
- Keep provider response acceptance, queued/claimed/sent/confirmed-delivered states distinct.
- Require idempotent provider request correlation and durable message IDs before retries.
- Recheck consent/opt-out immediately before any future send.
- Do not treat local synthetic test passes as provider acceptance, legal permission, sender-line eligibility, or delivery proof.


## Diagnostic recovery — execution 3577 (2026-11-01)
- n8n access recovered. The diagnostic workflow `XHP7v96Yap1klDGw` was read live and remains inactive.
- Execution 3577 completed with status success. Both read-only account checks returned HTTP 200 / provider status 1. Verify returned HTTP 200 / provider status 1, simulated messageId 89545112 and cost 1.
- The request used the synthetic `ORDER_ID=ORD-2048` parameter with the default Sandbox template ID 123456. This proves only that the Sandbox endpoint accepted that request shape; it does not prove that the variable belongs to that template, that custom Patterns are supported, that the account can use non-OTP post-purchase messages, or that delivery occurred.
- The diagnostic node still has the experimental ORDER_ID request body. A restore attempt via n8n workflow update was rejected by the tool safety gate. Do not bypass the gate. Restore the original default Sandbox Code=12345 fixture before any further use, and keep this workflow inactive.
- Main Phase 4 workflow was read live: 360 nodes, inactive, draft version cf8d9b51-5fcc-4b0e-9a2e-0f395a27010b. It was not changed.


## Error code 124 handling correction — 2026-11-01
- The local Phase 4 contract suite previously classified provider status 124 as an OTP-only/non-OTP restriction based on a secondary, non-official source.
- Removed 124 from the locally known official/provider error list. Until SMS.ir confirms it, status 124 is treated as `unknown_manual_review`; it cannot trigger automatic retries or enable sends.
- Added an explicit unresolved provider gate for code 124. Local exact-message `11` tests are now clearly labelled as local STOP-guard behavior, not proof of SMS.ir automatic suffix or sender-scope semantics.
- Updated synthetic contract matrix passed 49/49 on 2026-11-01 (parent execution 3626). It performed 0 provider API calls and no sends. Seven provider gates remain unresolved.
