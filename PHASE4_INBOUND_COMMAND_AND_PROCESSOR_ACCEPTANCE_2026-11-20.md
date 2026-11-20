# Phase 4 — Inbound command and processor acceptance checkpoint

**Date:** 2026-11-20  
**Project:** n8n CRM Phase 4  
**Scope:** Synthetic-only inbound SMS command processing, cleanup integrity, and SMS.ir service-route evidence review.

## 1. Latest inbound processor run — PASS

- Acceptance workflow: `Phase 4 — Inbound Processor Acceptance (Synthetic Only)`, ID `aU3vPUFBROQ6hmuY`.
- Final draft version after cleanup hardening: `4bb851e6-cd99-449e-b4f3-6e9808fd2d92`, 23 nodes, inactive/unpublished.
- Final execution: **5343**, success, 2026-11-20.
- Processor matrix: **10/10 PASS**.
- Evidence row: `PH4-INBOUND-PROCESSOR-2026-11-20-03`.
- The run covered valid invitation-backed START, immediate STOP, no STOP confirmation challenge, repeated STOP idempotency, already-suppressed STOP, provider 12 reactivation block, provider 11 immediate stop, 12 not granting CRM consent, expiration of stale confirmation state, and all five synthetic receipt outcomes/claim finalization.
- The five receipt results were: four processed (START, STOP, provider 11, repeated STOP) and one blocked (provider 12 pending provider reactivation verification). All claim tokens/leases were cleared.
- No raw PII, real customer contact, provider call or real SMS send occurred.

## 2. Synthetic fixture cleanup — PASS, zero leftovers

The original harness had an incomplete lifecycle: it inserted four synthetic contact permission rows, one invitation row and synthetic PostgreSQL inbox/confirmation rows, but did not remove them after recording acceptance.

The harness was amended to:
1. Record acceptance evidence.
2. Delete only fixtures uniquely identified by `Source_System=synthetic-inbound-worker-test` and the `TEST-INBOUND-WORKER-*` test record/Invitation IDs.
3. Delete only the exact synthetic PostgreSQL receipts/confirmation IDs, with exact business/customer/channel/recipient references and `destination_line_reference=SYNTHETIC_ONLY`.
4. Read back the contact, invitation, receipt and confirmation scopes.
5. Throw an error if any leftover exists.

Execution **5343** reached the final `Verify Synthetic Processor Cleanup` node and returned:
- synthetic contact rows remaining: **0**
- synthetic invitation rows remaining: **0**
- synthetic inbox receipts remaining: **0**
- synthetic action confirmations remaining: **0**
- real customer rows untouched: true
- provider called: false
- real send performed: false

The earlier residue from the previous test run was removed and read back as zero. The final current harness run is clean.

## 3. Temporary sub-workflow activation fully reverted

The synthetic processor calls two Execute Sub-workflows. n8n requires called sub-workflows to be published. The first rerun exposed that the processor and atomic-claim child were unpublished; no customer processing occurred in that failed run.

For the successful synthetic run only:
- `Phase 4 — Atomic Inbound Receipt Claim (Lease)` (`uTt310wBfXonVoVc`) was published with caller policy restricted to `FBj2RpyGHzu9bnmT`.
- `Phase 4 — Inbound Receipt Processor` (`FBj2RpyGHzu9bnmT`) was published with caller policy restricted to `aU3vPUFBROQ6hmuY`.
- Both were unpublished immediately after execution 5343.

Final readback: both are inactive with `activeVersionId=null`. The acceptance harness is inactive and restored to `saveManualExecutions=false`, `saveDataSuccessExecution=none`, `saveDataErrorExecution=none`, and `saveExecutionProgress=false`.

No public webhook/schedule trigger was added. The SMS.ir inbound latest-read node remains disabled. All outbound POST locks remain intact.

## 4. Inbound command contract — existing 31/31 PASS

The command matrix's latest recorded evidence is **31/31 PASS**, test run ID `SMSIR-INBOUND-CMD-2026-11-20-01`. It was not rerun in this checkpoint because the current result already exists and no matrix code changed.

The locked internal contract remains:
- `شروع` = CRM opt-in/join, only for an eligible invited sender with verified pre-consent evidence.
- `توقف` = immediate internal opt-out/suppression on the first exact command; no second confirmation.
- `11` / Persian or Arabic digit forms = separate provider/operator stop signal and immediate suppression.
- `12` / Persian or Arabic digit forms = only an unverified provider reactivation signal. It never grants CRM consent or permits dispatch by itself.
- `شروع` cannot silently undo an existing STOP or provider stop.
- Unknown senders cannot self-enroll; unknown STOP still creates suppression.
- Legacy `قرمز` / `آبی` are rejected; phrase matches are not exact commands.
- Missing stable provider ReceiveReturnId is held; duplicate IDs are idempotently ignored; same ID with conflicting payload is blocked.

The internal `شروع` / `توقف` names are not to be renamed to 11/12 or conflated with the provider/operator-level command layer.

## 5. SMS.ir service-route evidence review — still BLOCKED

Account evidence already captured in the prior checkpoints:
- The tested sender line was shown in the SMS.ir panel as **Advertising**; the owner completed the separate line activation step that resolved API error 123.
- The one owner-only Production Bulk test was delivered to the owner's handset, but this proves only that one Bulk submission reached that handset. It does not prove service-line activation, service-purpose approval, or reachability to advertising-blocked recipients.
- Authenticated `GET /v1/templates` returned HTTP 200 / API status 1 with **0 templates** on the captured page. There is no provider template ID/schema available in that account snapshot for Verify.
- No SMS.ir support response or written account-specific approval for a service route has been received.
- The live outbound line/template/permission/attempt registries remain empty; customer dispatch remains blocked.

### External evidence and limitations

The SMS.ir API transcription at `https://github.com/marsxx2/sms-ir-api/blob/main/docs/smsir-full.md` explicitly says it is an **independent, unofficial** rewrite. It documents:
- Bulk as a free-text route using the dedicated line; unless the line is activated as a service line, messages may not reach recipients who have blocked promotional SMS.
- Verify as a template-based route requiring a pre-created template ID and named parameters, described for verification codes, purchase invoices and other high-priority messages with dynamic parameters.
- Bulk `MessageIds[]` per-recipient semantics: positive ID, `0` for blacklist, `null` for invalid number or overlong text.

This is technical reference evidence, not an authoritative SMS.ir account permission. The currently documented Verify behavior does not justify assuming that flexible lifecycle reminders can be sent through Verify as a bypass.

A report attributed to Iran's Communications Regulatory Authority states that mass advertising, informational and value-added messages require prior subscriber permission, and that service informational messages from service sender IDs must end with `لغو ۱۱`; the subscriber can send `11` to stop and `12` to re-subscribe. References:
- https://www.didbaniran.ir/fa/news/222351
- https://tasnimnews.ir/fa/news/1402/07/29/2975399/

These external notices support keeping 11/12 as a separate operator layer. They do not establish how SMS.ir currently implements routing, the suffix, inbound forwarding or service approval for this account.

## 6. Current safety state

- Main Phase 4 workflow: inactive.
- Customer Sender Adapter: inactive; Sandbox and Production POST nodes disabled; `manual_send_authorized=false`.
- Owner one-time workflow: inactive; Production POST disabled.
- Inbound latest-receive intake: inactive; destructive GET node disabled.
- Inbound acceptance harness, receipt processor and atomic claim child: inactive/unpublished.
- No customer SMS, no provider call, no live inbound destructive read and no provider-route/line registry approval was added.
- No synthetic fixtures remain from the final acceptance run.

## 7. Next bounded action

Obtain account-specific, written SMS.ir confirmation for:
1. Whether this exact sender line can be service-enabled, and what documents/approval/fees or line changes are required.
2. Whether Bulk is permitted for customer-requested service reminders and whether it reaches advertising-blocked recipients after that service activation.
3. Whether a shared-service or Verify template route exists for this exact message purpose; if Verify is required, what template classes, variable limits and fixed-text rules apply.
4. Whether `لغو ۱۱` is mandatory on every service reminder, whether SMS.ir/operator automatically handles 11/12, and whether those inbound replies are still visible to the webhook.
5. Current plan entitlement and tariff for the service route.

Do not populate production registries or activate customer dispatch until these are evidenced. Do not use another line or method to circumvent an advertising blacklist. No further real SMS is authorized by this checkpoint.

**Decision:** inbound command/receipt processor synthetic contracts = PASS; fixture cleanup = PASS; outbound service route/customer dispatch = BLOCKED pending provider/account evidence.
