# Phase 4 — Main Due Worker Integrated Acceptance (2026-11-11)

## Outcome

**PASS — execution 5064, one integrated run with two controlled branches.** The real inactive parent workflow `4WbjLyw6AWo229Ym` executed its scheduled Due Scan trigger manually against synthetic registry and queue fixtures. Both resolver branches reached their intended terminal states. The sender path was deliberately not runtime-ready, so the positive branch could only finalize as no-send.

No SMS.ir HTTP request was made, no SMS was sent, no delivery report was queried, and no workflow was activated or published.

## Test identity and fixtures

- Run prefix: `TEST-DW-INTEGRATION-20261111-1141-A-`
- Parent workflow: `4WbjLyw6AWo229Ym` (`n8n crm phase 4`, inactive)
- Trigger: `Schedule Trigger — Phase 4 Due Scan`, manual execution mode
- Execution: `5064` — success, 2026-11-11 16:52:18–16:52:20 UTC
- Synthetic fixtures inserted: 2 Queue rows, 2 Contact Permission rows, 1 Business Config row, 1 Outbound Line row, 1 Message Template row.
- Both queue rows shared the same synthetic Business_ID to exercise the parallel lookup fan-in and row deduplication.
- The positive class was `lifecycle_post_purchase_thanks`; the negative class was `lifecycle_template_missing_test`, for which no exact template row existed.
- The synthetic outbound line was intentionally denied Message Policy approval. This kept the business config and preflight valid while forcing a no-sender-only terminal path. No credential secret was inserted; the credential name was a reference label only.

## Branch A — exact template, claim, Attempt, no-send finalization

- Contact Permission Resolver: one verified, current permission row; granted consent; valid recipient reference and channel.
- Business Config: exactly one current enabled/verified row; `config_resolved`.
- Outbound Line Registry after fan-in deduplication: one physical row; one exact match.
- Template Resolver: `verified=true`, `match_count=1`; exact key included Business_ID, `lifecycle_post_purchase_thanks`, `purchase.completed`, SMS, `fa-IR`, SMS.ir, Sandbox.
- Dispatch gate: `eligible_to_claim=true`, `eligible_for_no_send_finalization=true`, `eligible_to_send=false`.
- Claim: exact claim token and lease persisted and read back.
- Pre-send contact/consent recheck: passed; exactly one permission row; fresh checked timestamp.
- Attempt: inserted and read back exactly once; then finalized `blocked_before_send`.
- Provider_Message_ID remained empty; Request_Started_At and Request_Finished_At remained empty.
- Queue finalization: `blocked_dispatch_dependencies_missing`, `Delivery_Status=not_sent`, `Dispatch_Lease_Status=released`; claim token, claim timestamps, retry schedule and Provider_Message_ID cleared.
- `Verify Attempt No-Send Finalization` and `Verify Dispatch No-Send Finalization` both passed.

## Branch B — missing exact template

- Contact Permission Resolver and Business Config preflight both returned valid context.
- Template Resolver: `blocked_template_not_found`, `match_count=0`, exact error `no_exact_message_template_match`.
- The resolver attach gate set `eligible_to_claim=false`.
- The action was durably blocked as `blocked_dispatch_dependencies_missing` with `Delivery_Status=not_sent`.
- No claim was acquired and no Attempt row was created.
- `Verify Due Action Safety Blocks` passed with `worker_status=due_actions_safely_blocked`, one blocked action, one readback row, zero verification errors.

## Corrections applied before the passing run

1. **Due Worker branch assertion:** `Verify Due Action Safety Blocks` now checks only due actions that actually failed Resolver/preflight. The successful Resolver branch is no longer incorrectly expected to appear in the blocked-row readback.
2. **Outbound Line fan-in deduplication:** `Attach Live Contact Permission Snapshot` now deduplicates repeated copies of the same physical Outbound Line Registry row by row identity, matching the existing Business Config deduplication. This prevents one row returned once per Queue item from being misclassified as ambiguous.
3. **Resolver-miss diagnostics:** adapter/provider/method mismatch checks run only when Resolver returned a verified template. A missing template now produces the primary exact-match failure rather than noise from an empty selected-template object.
4. **Numeric Verify template ID check:** fixed the over-escaped digit regex in `Build Operational Message Attempt Before Send`; positive numeric IDs are validated as digits.
5. **No-send evidence assertion:** `Provider_Account_Reference` is treated as registry metadata, not as proof of a Provider request. The assertion still requires empty request start/finish timestamps and empty Provider_Message_ID.

## Cleanup and independent readback

- Initial diagnostic execution `5056` exposed the overly strict Account Reference assertion and a cleanup selector that omitted the run-specific `1141-A` segment. That run did not send anything. Its synthetic fixtures and partial Attempt were subsequently removed.
- Cleanup selectors in the dedicated inactive cleanup workflow `ck8X79cZQWV8FbLp` were corrected to the exact run prefix.
- Cleanup execution: `5070` — success, 2026-11-11 16:53:10 UTC.
- Independent post-cleanup table reads returned zero matching rows in all seven tables:
  - `Phase4_Followup_Action_Queue`: 0
  - `Phase4_Message_Attempts`: 0
  - `Phase4_Contact_Permissions`: 0
  - `Phase4_Business_Config_Registry`: 0
  - `Phase4_Outbound_Line_Registry`: 0
  - `Phase4_Message_Template_Registry`: 0
  - `Phase4_Delivery_Receipts`: 0

## Provider and activation safety

- Main parent workflow remains inactive.
- SMS.ir Sender Adapter and Delivery Report Poller remain inactive.
- Sandbox and Production POST send nodes remain disabled.
- Sandbox and Production GET report nodes remain disabled.
- Poller caller policy remains `workflowsFromAList`; caller IDs remain Sender Adapter only (`zYwfMU6WC4HgqDc2`).
- The execution took the no-sender branch. The `Execute SMS.ir Outbound Sender Adapter` node was not executed.
- No real recipient or real customer record was used; all fixture identifiers and destinations were synthetic.
- Sandbox report hard-lock remains unchanged; report-state numeric mapping remains provisional pending provider-owned confirmation.

## Current interpretation

The main Due Worker → Contact Permission Resolver → Business Config/Outbound Line resolution → Message Template Resolver → claim → pre-send recheck → Attempt persistence → no-send finalization path is now covered by one integrated synthetic acceptance run. This does **not** authorize release or sending. The operational registries are empty after cleanup, provider approvals and actual approved sender configuration remain outstanding, and all workflows/HTTP I/O gates remain locked.

Next release work is to obtain authoritative Business Config and SMS.ir sender/plan/message/opt-out approvals, validate the provider template and parameter schema against real approved source records, and complete any separately authorized Production tests only after explicit owner approval.


## Message-policy scope gate extension — execution 5071 (cleanup pending)

A further safety control was added after the official SMS.ir service-line requirements review.

### Structural and runtime change

- Added `Message_Policy_Scope_JSON` (string) to `Phase4_Outbound_Line_Registry`.
- The main parent's `Attach Live Contact Permission Snapshot` now requires a parseable policy-scope object with:
  - `schema_version=1.0`
  - `approval_status=approved`
  - `approval_reference` exactly matching `Message_Policy_Approval_Reference`
  - non-empty `approved_audience` and `approved_content_purpose`
  - exact inclusion of the queue's `Provider_Message_Class` and `Event_Type`
  - inclusion of the queue's channel in `approved_channels`
- Any missing, malformed, mismatched or out-of-scope policy scope is a hard preflight block: no claim and no Attempt.
- Static send-release authorization remains false. A line may reach the controlled no-send finalization path only when its config, line approvals and message-policy scope are all internally consistent; this does not enable the Sender Adapter or Provider I/O.

### Execution 5071 — outcome observed

Execution **5071** of the inactive main parent completed with status `success` (17:04:20–17:04:25 UTC; last node reported: `Verify Due Action Safety Blocks`). Three synthetic candidates were used:

1. **Allowed class:** exact template match and class/event/channel present in the policy scope. Resolver returned `verified` / 1 match; classification allowed only no-send finalization; exactly one live Claim and one Attempt were observed; Attempt was finalized `blocked_before_send`; Provider send was not authorized.
2. **Out-of-scope class:** an exact template existed, but its Message_Class was absent from the approved scope. The policy gate returned `sms_message_class_outside_approved_provider_scope`; `eligible_to_claim=false`.
3. **Missing-template class:** no exact Template Registry row existed; Resolver returned `blocked_template_not_found` / `match_count=0`. This fixture also lacked a scope entry, so it is a combined negative condition rather than an isolated missing-template-only regression.

The execution details/readback call then encountered an n8n MCP connection outage (initial call and one retry both unavailable). Therefore the status is **execution completed successfully; final branch-assertion payload and post-run table cleanup/readback are pending**. Do not count this as fully closed until the dedicated cleanup is run and all fixture counts are independently verified as zero.

### Required next action

When n8n MCP is available again, run the exact-prefix cleanup branch in `ck8X79cZQWV8FbLp` (manual trigger `Manual Trigger — Cleanup Synthetic Due Worker Registry Test`, run prefix `TEST-DW-INTEGRATION-20261111-1141-A-`), then independently verify zero matching rows in Queue, Attempts, Contact Permissions, Business Config, Outbound Line Registry, Message Template Registry and Receipts. Preserve the successful execution 5064 acceptance evidence; do not repeat it.


## Message-policy scope isolated regression and final cleanup — execution 5080 (2026-11-12 UTC)

Execution 5071 proved the new scope gate but its missing-template case was also outside the approved class list. To isolate the missing-template cause, a controlled follow-up execution **5080** reused the same unique cleanup prefix after the prior prefix scope had been fully read back at zero.

### Scope fixture

The synthetic `Message_Policy_Scope_JSON` was changed to explicitly include both:
- `lifecycle_post_purchase_thanks`
- `lifecycle_template_missing_test`

It deliberately excluded `lifecycle_scope_rejected_test`. The Template Registry contained exact templates for the positive and out-of-scope classes, and intentionally contained no template for `lifecycle_template_missing_test`.

### Results — execution 5080

- **Positive, in-scope class:** scope verified; Resolver `verified` / 1 match; eligible only for no-send finalization; exact Claim and one Attempt persisted; Attempt readback finalized `blocked_before_send`; Queue finalized `blocked_dispatch_dependencies_missing` / `not_sent` with claim released. Both no-send verifiers passed.
- **Out-of-scope class:** Resolver found an exact template (1 match), but scope verification was false with `sms_message_class_outside_approved_provider_scope`; `eligible_to_claim=false`; no Claim and no Attempt.
- **Missing-template but in-scope class:** `message_policy_scope_verified=true`; Resolver returned `blocked_template_not_found`, `match_count=0`, and only `no_exact_message_template_match`; the item was blocked before Claim/Attempt. This isolates the missing-template behavior from the policy-scope gate.
- Main execution status `success`; final safety-block verifier passed with 2 blocked IDs and zero verification errors. The Claim node and Attempt insertion each processed exactly one item (the positive branch only).
- Pre-cleanup readback: exactly 3 Queue rows (all blocked, `not_sent`; positive lease released), exactly 1 synthetic Attempt (`blocked_before_send`; blank Provider_Message_ID and request timestamps), zero Receipts.

### Cleanup — execution 5088

- Before cleanup, the Attempts cleanup filter had been narrowed to exact prefix `TEST-DW-INTEGRATION-20261111-1141-A-%` plus `Is_Synthetic_Test=true`; no day-wide deletion selector remains for this test.
- Cleanup execution **5088** succeeded with all six delete branches executed and no node errors.
- Independent post-cleanup readback returned zero rows in all seven scopes:
  - Queue: 0
  - Attempts: 0
  - Contact Permissions: 0
  - Business Config Registry: 0
  - Outbound Line Registry: 0
  - Message Template Registry: 0
  - Delivery Receipts: 0

### Closed interpretation

The policy-scope control is now covered separately from Resolver exact-template availability:
1. allowed scope + exact template → one no-send-only Claim/Attempt and safely released Queue;
2. out-of-scope message class + exact template → block before Claim;
3. in-scope message class + missing template → block only on Resolver exact-match failure before Claim.

Neither execution 5071 nor 5080 called the Provider Sender Adapter. No SMS.ir HTTP request, actual SMS, report lookup, activation or publish occurred. The main parent, Sender Adapter and Poller remain inactive; four Sandbox/Production POST/GET nodes remain disabled; Poller caller allow-list remains Sender Adapter only.


## Message-policy scope schema v1.1 — provider/line/evidence identity binding (execution 5089)

A final provenance-binding hardening was applied to the main parent node `Attach Live Contact Permission Snapshot`.

### Required schema 1.1 fields and checks

In addition to the v1.0 class/event/channel allow-list, a policy scope must now:
- Bind exact `business_id` to the Queue Business_ID.
- Bind `provider_name=SMS.ir` and exact `provider_environment`.
- Bind `provider_line_reference` to the selected Outbound Line Registry row.
- Bind `evidence_source_system` and `evidence_source_record_id` to the same Outbound Line Registry row's source identity.
- Declare `evidence_verified=true`, `evidence_verification_status=verified`, a non-empty `evidence_document_reference`, and a non-empty `evidence_verified_by`.
- Carry a valid non-future `evidence_verified_at`, valid non-future `approved_at`, and (when supplied) a future `expires_at`.
- Continue to match `approval_reference` to `Message_Policy_Approval_Reference`, and provide explicit audience, content purpose, approved Message_Class list, Trigger_Event_Type list and channels.

These are fail-closed metadata/provenance checks. They do not cryptographically authenticate a provider document or replace human review of the referenced approval. Real approval source records must still be verified before production release.

### Execution 5089

Three synthetic businesses, lines, templates, contacts and due actions were created. All three Resolver lookups had an exact verified template match, isolating policy-scope identity checks:

1. **Valid binding:** exact Business_ID / SMS.ir / Sandbox / line reference / evidence source identity. Scope verified; only no-send finalization was eligible. Exactly one Claim and one Attempt; Attempt finalized `blocked_before_send`; Queue finalized `not_sent` / claim released. Both no-send verifiers passed.
2. **Wrong line reference:** exact template existed, but `provider_line_reference` in the policy scope did not match the selected line. Block reason: `sms_message_policy_scope_line_reference_mismatch`; no Claim/Attempt.
3. **Wrong source record:** exact template existed, but `evidence_source_record_id` did not match the line row's `Source_Record_ID`. Block reason: `sms_message_policy_scope_evidence_source_record_mismatch`; no Claim/Attempt.

Main execution **5089** completed with status `success`; final safety-block verifier passed with two blocked items and zero verification errors. Pre-cleanup readback showed three Queue rows (all blocked and `not_sent`), one synthetic Attempt (`blocked_before_send`, empty Provider_Message_ID/request timestamps), and zero Receipts.

### Cleanup 5097 and final state

Cleanup execution **5097** succeeded; all six delete branches executed without error. Independent readback verified zero rows in Queue, Attempts, Contact Permissions, Business Config Registry, Outbound Line Registry, Message Template Registry and Receipts.

The Outbound Line Registry schema still has the `Message_Policy_Scope_JSON` column, but no operational or synthetic row remains from this test. All Provider I/O and workflow activation locks remain unchanged.
