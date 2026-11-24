# Phase 4 — Resolver decision-logic correction candidate — 2026-11-24

**Classification:** STATIC DESIGN CANDIDATE ONLY — NO WORKFLOW CODE CHANGED.
**Purpose:** Reconcile the Resolver, parent Intake and Processor routing contracts before an HMAC node or DB API is wired.

Related:
- PHASE4_INBOUND_ROUTING_AND_HMAC_HANDOFF_CONTRACT_CANDIDATE_2026-11-24.md
- PHASE4_HMAC_NODE_IO_AND_CALLER_ALLOWLIST_CHANGE_PLAN_2026-11-24.md
- database/functions/2026-11-24_phase4_suppression_episode_atomic_api_contract.md
- PHASE4_SUPPRESSION_LEDGER_LIFECYCLE_STATIC_GAP_REVIEW_2026-11-23.md

## 1. Verified current mismatches

1. Known STOP checks Resolver's uniqueness flag rather than the separate permission_verified flag (F13).
2. The current customer Processor mutates Consent for carrier_stop_11 instead of a separately designed provider-global STOP operation (F14).
3. Provider IDs/timestamps failing validation are filtered with continue in the parent builder without a sanitized drop summary (F15).
4. The Resolver Caller allowlist omits the current Intake parent (F12).
5. The unmatched STOP status is not accepted by the parent Intake's actionable set (F16 below).
6. HMAC token/key_version are not generated or carried; no Crypto node/credential is bound.
7. The Resolver's Data Table Business_ID is not an immutable installation binding. Parent direct Inbox INSERT can bypass a Resolver-only comparison.
8. The current finalizer accepts caller-provided processing_status and can bypass the required ledger transaction (F8).

## 2. Corrected branch order (candidate)

The decision must be evaluated after normalization, exact event validation, verified line resolution and sender-resolution evidence are available. Each branch is mutually exclusive; do not use "not unique" as synonymous with "not found".

### Shared preconditions

- Provider/environment/Receive ID/received_at are valid; Receive ID is exact BIGINT decimal digits.
- Sender mobile normalizes to valid Iranian mobile form for internal SMS commands.
- Destination line is unique, enabled, verified, current, SMS.ir, correct environment/purpose and has nonblank opaque line reference.
- Business_ID from the line record must later match the immutable installation ID at the DB ingress boundary; until that check exists, no Inbox processing outcome may be treated as trusted.
- Raw/canonical mobile, message text and actual destination line number remain transient; execution-data save remains disabled.

### Internal command: stop_internal_opt_out

Evaluate identity in this exact order:

1. **Unique verified contact:** sender status unique AND permission_verified=true, and exactly one row carries matching Business_ID, Customer_ID and Recipient_Reference. Route to the known-customer STOP API; it must re-check the same verified mapping at commit. No suppression token is needed for the unmatched-sender ledger.
2. **Genuinely not found:** sender status not_found (zero matching permission rows), not ambiguous, with a unique verified line and valid event/mobile. Route to the unmatched suppression branch. Compute HMAC inside Resolver; output only recipient_token/key_version; customer_id/sender_reference/consent/source fields remain NULL; the DB must verify immutable installation Business_ID before accepting the Inbox row.
3. **Unique but not permission-verified:** block/review. Do not mutate a CRM Contact or Consent record. Do not auto-label this as "unknown" or create a suppression episode until the owner resolves this edge. Keep outbound dispatch blocked for this unresolved destination.
4. **Ambiguous:** block/review. Do not select one row and do not silently convert the match to not_found.
5. **Invalid/missing/ambiguous/unverified/expired line:** block; do not create an internal suppression token or episode.

Only branch 2 may call the unmatched-sender HMAC operation. A missing Crypto credential/key/version, failed HMAC, or incomplete sanitizer result means unavailable/blocked, never clear or processed.

### Carrier/operator commands

- **carrier_stop_11:** never send to the known-customer STOP mutation branch and never use the internal unknown-sender ledger as a substitute for provider-global suppression. Until written provider/operator semantics and an explicit storage/action contract exist, return a separate review-required blocked outcome and keep applicable dispatch blocked. The current Resolver action label is not evidence that global suppression is implemented.
- **carrier_resubscribe_12:** verification-required, dispatch stays blocked. No automatic CRM consent grant, no internal episode release, and no timestamp-based release.
- These provider commands currently bypass the ordinary destination-line gate in Resolver. Do not preserve that exception for operational handling until the provider's exact line/service semantics are established in writing.

### Other commands

- **start_opt_in:** retain its separate pre-consent invitation, evidence, verified identity and explicit consent path.
- **unrecognized/not_classified:** safe record/no automatic mutation; no HMAC token.
- **invalid provider event:** reject before Inbox insert if stable Receive ID/time cannot be established, but return only sanitized drop metrics so the omission is observable.

## 3. Parent Intake status mapping

The current parent builder uses this actionable allowlist:
- start_opt_in_candidate_ready
- stop_opt_out_candidate_ready
- stop_internal_opt_out_candidate_ready
- provider_stop_candidate

The actual Resolver unmatched status is stop_unmatched_sender_suppression, which is **not** present in that set. It therefore becomes processing_status=blocked in the parent builder and cannot be claimed by the operational worker.

Corrected future contract:
- For unmatched STOP, the parent must require **all** of: exact Resolver status stop_unmatched_sender_suppression, command_code stop_internal_opt_out, nonblank Business_ID, nonblank opaque destination_line_reference, token matching lowercase 64-hex, and nonblank key_version. It must also receive a DB ingress acceptance result proving immutable installation ID match and exact Provider idempotency.
- Only after those checks succeed may the dedicated unmatched STOP receipt be inserted/accepted as claimable (e.g. received) for the suppression worker.
- Missing token/version, unexpected customer/consent fields, bad scope, DB rejection or provider conflict must remain blocked/review and must not be "fixed" by simply adding the status string to the existing generic actionable set.
- The known-customer STOP status remains its own route and must not be merged with the unknown STOP status.

This status mismatch is F16. It is a dead-end in the current candidate path, not permission to activate it. The required correction is a distinct guarded branch in Intake.

## 4. Sanitized diagnostic rules

For invalid Receive ID or received_at, the parent currently silently skips the row. The corrected design keeps the no-Inbox-write behavior but returns aggregate counts/reason codes only (e.g. invalid_receive_id_count, invalid_timestamp_count); never include the input item, mobile, message, destination number or raw Provider payload.

The BIGINT boundary matrix must include 0, negative, non-numeric, maximum signed BIGINT (9223372036854775807), and one above maximum (9223372036854775808). Parse and compare as decimal strings; do not use JavaScript Number for exactness.

## 5. Corrected synthetic route matrix

| Case | Input | Required route/outcome |
|---|---|---|
| R-01 | STOP + unique permission_verified contact + unique valid line | Known-customer STOP API; exact verified mapping rechecked; no unmatched HMAC |
| R-02 | STOP + sender not_found + unique valid line + valid mobile | HMAC unmatched path; only token/version to parent; DB installation check before claimable Inbox |
| R-03 | STOP + sender ambiguous | Block/review; no customer mutation, no unmatched token |
| R-04 | STOP + unique contact row but permission_verified=false | Block/review; no contact mutation; no automatic unmatched episode pending owner decision |
| R-05 | STOP + invalid Iranian mobile | Block; no HMAC |
| R-06 | STOP + missing/unverified/expired/ambiguous line | Block; no HMAC |
| R-07 | STOP + missing HMAC credential/key/version or Crypto error | Unavailable/blocked; no Inbox completion |
| R-08 | STOP + Resolver returns unmatched status but token missing/malformed | Parent blocks; do not claim/mark processed |
| R-09 | STOP + unexpected customer/consent/source fields on unmatched branch | Parent blocks and emits a safe contract violation |
| R-10 | STOP + immutable installation Business_ID mismatch | DB ingress rejects before Inbox insert |
| R-11 | STOP + exact Provider tuple replay with identical fingerprint | duplicate_noop |
| R-12 | STOP + Provider tuple replay with changed source/fingerprint | conflict/review; preserve original |
| R-13 | carrier_stop_11 mapped sender | Separate provider review route; never the generic internal Consent Processor |
| R-14 | carrier_stop_11 unmapped sender | Separate provider review route; do not silently discard or pretend provider-global action completed |
| R-15 | carrier_resubscribe_12 | Blocked/verification-required; no consent grant or episode release |
| R-16 | Unrecognized command + valid line/event | Safe record; no automatic mutation/HMAC |
| R-17 | Invalid Receive ID | No Inbox insert; sanitized invalid-ID count/reason only |
| R-18 | Invalid/missing received_at | No Inbox insert; sanitized timestamp count/reason only |
| R-19 | Receive ID at signed BIGINT max | Exact decimal preserved and accepted if all other gates pass |
| R-20 | Receive ID one above signed BIGINT max | Reject/drop with sanitized diagnostic; no scientific notation |
| R-21 | Caller ID absent from Resolver allowlist | Workflow invocation denied; exact allowed-parent test required |
| R-22 | Parent Intake ID is explicitly allowlisted | Only that parent may call Resolver; allowlist remains bounded |
| R-23 | unmatched STOP execution output inspected | Contains no raw/canonical mobile, message text, actual line number or HMAC input |
| R-24 | parent Intake output inspected | Contains only token/version and approved metadata for unmatched STOP; no customer/consent references |
| R-25 | carrier 11/12 with missing/ambiguous line | Remains provider-contract review/blocked until exact line/service eligibility is verified |

The complete R-01..R-25 matrix is now exercised by the synthetic reference model:
- Source: `tests/phase4_resolver_intake_decision_reference_model_v1.js`.
- CI: `.github/workflows/phase4-resolver-intake-decision-reference-model.yml`.
- GitHub Actions run **45329243601**, job **138226118548** — success: **25/25 scenarios, 126 assertions, zero failures**.
- [Open the CI run](https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/actions/runs/45329243601).

This is a synthetic JavaScript reference-model pass, not execution of the live Resolver/Intake, the Crypto node, PostgreSQL APIs, provider endpoints or customer processing. No R-case is a T-series registration or evidence that the live route has been fixed.

## 6. Read-only dependencies and next steps

1. Treat the current R-01..R-25 model pass as reference evidence only; compare its branch preconditions against the actual Resolver/Intake nodes again immediately before any approved edit.
2. Keep F13/F14/F15/F16 corrections as the first live-graph design gate: verified-known STOP, separate provider 11/12, sanitized invalid-event counters and the dedicated guarded unmatched-status branch.
3. After the owner-created synthetic Crypto credential exists, test only the inactive HMAC harness, then implement the Resolver HMAC branch and bounded parent Caller allowlist under the approved test plan.
4. Implement and test `read_installation_business_binding()` and the trusted one-time Business_ID provisioning/readback contract before any claimable Inbox insert.
5. Reconcile current direct Runtime Inbox DML with API-only Inbox writes, then implement the atomic receipt/claim/STOP/finalize functions.
6. Add PostgreSQL 17 tests for actual Inbox projection compare and one-transaction Inbox+Episode+Event commit/rollback. Do not use operational crm_state or a live provider.

## 7. Non-actions

No workflow/node/setting/credential was modified or executed. No HMAC was performed. No database, role, grant, provider, customer, SMS, production line, activation/publication, migration/cutover or Phase 1/Stage state changed.
