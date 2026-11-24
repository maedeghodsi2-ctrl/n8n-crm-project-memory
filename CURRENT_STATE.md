## PHASE 4 — P4-0028 Resolver/Intake R-01..R-25 synthetic reference-model CI pass — 2026-11-24

**Classification:** SYNTHETIC JAVASCRIPT REFERENCE MODEL + GITHUB ACTIONS CI; NO LIVE n8n/POSTGRES MUTATION.

- Added `tests/phase4_resolver_intake_decision_reference_model_v1.js` and `.github/workflows/phase4-resolver-intake-decision-reference-model.yml`.
- Executed the corrected route acceptance matrix R-01..R-25: **25/25 scenarios, 126 assertions, zero failures**.
- GitHub Actions run **45329243601**, job **138226118548**, conclusion success; [open run](https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/actions/runs/45329243601).
- Coverage includes known STOP with permission_verified, genuine not_found vs ambiguous/unique-unverified, invalid mobile/line, missing/malformed HMAC handoff, extra customer/consent fields, immutable Business_ID mismatch, exact Provider duplicate vs changed immutable source projection, carrier 11/12 isolation, unknown command, invalid Receive ID/time, exact BIGINT max/overflow, explicit Resolver caller allowlist, sanitized Resolver output and guarded Intake handoff.
- Model uses only synthetic Business_ID/line/customer references, token fixture and decimal Receive-ID fixtures. It uses no real phone/mobile, raw message, actual line number, HMAC secret, production credential, provider or customer record. The HMAC operation is not invoked; a synthetic token fixture is used to check routing/shape only.
- Evidence limits: model pass does not fix the live Resolver/Intake graph; F13/F14/F15/F16 remain open in n8n. It does not invoke Crypto v2, read the real installation binding, compare a PostgreSQL Inbox row, or prove actual provider idempotency/transaction behavior.
- Reconciled the R-01..R-25 candidate with CI in `PHASE4_RESOLVER_DECISION_LOGIC_CORRECTION_CANDIDATE_2026-11-24.md`; updated the cross-artifact matrix in `PHASE4_CROSS_ARTIFACT_CONSISTENCY_REVIEW_2026-11-24.md`.
- `TEST_INDEX.md` unchanged: synthetic reference model, not a T-series registration or live integration acceptance.
- No workflow/node/caller setting/credential was created or modified in n8n. No workflow was executed/activated/published. No database/role/grant/DDL/DML, provider request, SMS/customer send, customer data access, Docker change, migration/cutover, Phase 1 or Stage change occurred.

---

## PHASE 4 — P4-0027 Episode/Event storage and immutable installation binding PG17 smoke — 2026-11-24

**Classification:** STORAGE DDL DRAFT + DISPOSABLE POSTGRESQL 17 CI; NO OPERATIONAL DATABASE/N8N MUTATION.

- Added `database/schemas/2026-11-24_phase4_suppression_episode_event_draft.sql`: surrogate Episode UUID, one-active partial unique index, append-only-intent Event journal with provider-source/lifecycle-operation uniqueness, Receive IDs as BIGINT, retention tuple CHECK, plus a singleton `installation_binding` candidate keyed by `business_id`.
- The DDL's installation binding has UPDATE/DELETE row guards and a TRUNCATE statement guard; PUBLIC, Runtime and Audit have no direct access. DDL inserts no real Business_ID and preflights a dedicated NOLOGIN owner plus required roles/schema.
- Final guarded disposable PostgreSQL 17 run **45329221460**, job **138226058902**, success. The job explicitly set session GUC `phase4.allow_ephemeral_schema_smoke='yes'` before applying the draft; the preflight now rejects normal/manual execution without this flag. It verified synthetic binding readback; UPDATE/DELETE/TRUNCATE rejection; Runtime/Audit direct binding/Episode/Event access denial; one-active partial unique index; prior superseded history plus new active episode; Provider event uniqueness; lifecycle CHECK; incomplete retention tuple rejection; BIGINT max/overflow. Run 45329204776 was cancelled before test steps during concurrency replacement.
- Two independent psql sessions raced for the same active logical key. One insert succeeded while holding its transaction; the second was rejected by `inbound_suppression_episode_one_active_uq`. Final readback showed one row / one active; concurrency fixture cleanup succeeded.
- Final post-rollback/cleanup counts: installation_binding **0**, Episode **0**, Event **0**.
- Canonical smoke evidence: `PHASE4_SUPPRESSION_EPISODE_EVENT_PG17_DISPOSABLE_SCHEMA_SMOKE_EVIDENCE_2026-11-24.md`; earlier schema smoke report is explicitly marked superseded. The JS model remains separate: run **45327626488**, job **138220909900**, **16/16 scenarios, 63 assertions**.
- Canonical API contract `database/functions/2026-11-24_phase4_suppression_episode_atomic_api_contract.md` now describes immutable binding read requirements and removes HMAC token/key version from the Processor function arguments; the Processor reads them from the locked Inbox row. The storage draft alone does not implement `read_installation_business_binding()`.
- **F10 remains OPEN:** the operational database still has no verified binding row or owner provisioning event; Resolver/Intake/Processor/Primary/JIT do not yet call an implemented read/check function. No real Business_ID was stored in GitHub/chat.
- **Other open gates remain:** F8 direct Runtime Inbox DML; F9 Intake ON CONFLICT changed-payload detection; F11 HMAC handoff/key credential; F12 Resolver allowlist excludes actual Intake; F13/F14/F15/F16 routing/permission/provider/drop/actionable-branch gaps; owner retention/reactivation/hold/deletion policy; Runtime/Audit passwords and real n8n login tests; atomic SECURITY DEFINER functions and their disposable integration/rollback tests.
- Evidence boundaries: this PG17 smoke tests storage/index/selected table privileges and one partial-unique race only. It does not test atomic Inbox/Episode/Event functions, advisory-lock processor operation, lifecycle-vs-STOP race, actual installation binding value, real HMAC, real n8n credential auth, provider behavior or customer dispatch.
- `TEST_INDEX.md` unchanged; these are schema/model CI checks, not a registered T-series test.
- No live `crm_state` DDL/DML, role/grant/credential change, workflow/node edit/execution/activation, Provider request, SMS/customer data, Docker change, migration/cutover, Phase 1 or Stage change occurred.

---

## PHASE 4 — P4-0026 corrected Resolver/Intake decision logic and F16 — 2026-11-24

**Classification:** DOCS-ONLY ROUTING CONTRACT; BASED ON READ-ONLY LIVE WORKFLOW CODE INSPECTION.

- Added `PHASE4_RESOLVER_DECISION_LOGIC_CORRECTION_CANDIDATE_2026-11-24.md` with corrected branch order and 25 proposed route cases (R-01..R-25), including verified-known STOP, genuine unmatched STOP, unique-but-unverified contact, ambiguous sender, malformed input, provider 11/12, immutable Business_ID, HMAC error, caller allowlist, sanitized outputs and exact BIGINT boundaries.
- F16: actual Resolver emits `stop_unmatched_sender_suppression`, but Intake's actionable set omits that status. Parent therefore stores it as `processing_status=blocked`; it cannot be claimed. The fix is not to append the status blindly: a separate guarded Intake branch must verify the command, genuine not-found identity, verified line, DB immutable Business_ID, HMAC token/key version, NULL customer/consent fields and Provider idempotency before claimable insert.
- Reconciled F13: known-customer STOP needs `permission_verified=true`, not merely unique identity; unique-but-unverified routes to review/block, not Contact mutation or automatic unmatched episode.
- Reconciled F14/F15: provider 11/12 stays separate until written provider semantics; invalid Provider Receive ID/timestamp remains no-Inbox-insert but must expose only sanitized drop counts/reasons or have intentional discard formally documented.
- Cross-linked corrected decision logic from route, HMAC and atomic API contracts. Static gap review now includes F16.
- No workflow/node/setting/credential change or execution; no HMAC run; no database/role/grant, provider, customer, SMS or Phase 1/Stage change. `TEST_INDEX.md` unchanged.

---

## PHASE 4 — P4-0025 route edge-case red-team and HMAC/caller plan — 2026-11-24

**Classification:** LIVE INACTIVE n8n CODE/METADATA READ + DOCS-ONLY; NO EXECUTION OR MUTATION.

- Completed static red-team review of resolver routing for carrier 11/12, invalid mobile/event, invalid Provider Receive ID, destination-line failures and unknown command handling.
- F14: mapped carrier 11 is marked `apply_global_provider_suppression_and_block_dispatch` in Resolver but parent sends `provider_stop_candidate` to the generic customer Processor, which only mutates known Contact consent. Unmapped 11 is not actionable and becomes blocked. No separate Provider-global suppression API exists in the inspected graph. Carrier 12 remains blocked/review and does not auto-grant/release. Provider-specific 11/12 rules remain an external evidence gate.
- F15: Intake silently drops rows with invalid/out-of-BIGINT Receive ID or invalid/missing received_at via `continue`, without a sanitized drop counter/reason. Continue rejecting before Inbox, but decide explicit monitoring/intentional-discard behavior without storing PII.
- Updated route contract with ROUTE-05b, ROUTE-08b and ROUTE-09b; static gap review now contains F14/F15.
- Added `PHASE4_HMAC_NODE_IO_AND_CALLER_ALLOWLIST_CHANGE_PLAN_2026-11-24.md`: exact Crypto v2 HMAC node shape reused from the harness; 0 accessible Crypto credentials currently exist; HMAC placement/sanitization/key-version mapping and minimal Resolver caller allowlist update are specified but unapplied.
- No workflows/nodes/caller settings/credentials changed. No HMAC run. No database, roles, provider, customer data, or Phase 1/Stage state changed. No tests executed; TEST_INDEX unchanged.

---

## PHASE 4 — P4-0024 STOP-route verified identity check red-team finding — 2026-11-24

**Classification:** LIVE INACTIVE WORKFLOW CODE REVIEW; DOCS-ONLY; NO EDIT/EXECUTION.

- Static comparison of Resolver `Resolve Unique Inbound Sender Contact` and `Evaluate Inbound Command Eligibility` found that `permission_verified` is calculated from `Verified=true` and `Verification_Status='verified'`, but the STOP branch instead checks `verified_identity`, which only reflects exactly one row and non-empty Business_ID/Customer_ID/Recipient_Reference.
- The inactive synthetic Processor's STOP mutation branch independently checks only exactly one matching Contact permission row; it does not re-check `Verified`/`Verification_Status` before setting Consent_Status/Opt_Out/Suppressed.
- F13 recorded: uniquely matched but unverified mapping can be misrouted as a known-customer STOP and mutated. Revised contract requires verified mapping for the known-customer branch; a unique-but-unverified mapping is blocked/review with no CRM mutation and no automatic unmatched episode until owner policy defines the edge; a genuinely not-found sender on a unique verified line remains the unmatched suppression case.
- Added ROUTE-03b to `PHASE4_INBOUND_ROUTING_AND_HMAC_HANDOFF_CONTRACT_CANDIDATE_2026-11-24.md` and F13 to the lifecycle static gap review.
- This was a read-only code review; no SQL, data, workflows, credentials, provider, customer, or Phase 1/Stage resource changed. All relevant workflows remain inactive; no tests run or added to `TEST_INDEX.md`.

---

## PHASE 4 — P4-0023 inbound routing/HMAC handoff and Resolver caller-policy contract — 2026-11-24

**Classification:** DOCS-ONLY DESIGN + LIVE n8n METADATA/CODE READ; NO RUNTIME EXECUTION OR MUTATION.

- Added `PHASE4_INBOUND_ROUTING_AND_HMAC_HANDOFF_CONTRACT_CANDIDATE_2026-11-24.md`, defining separate routes for known-customer internal STOP, unknown-sender internal STOP, ambiguous/invalid input, carrier 11, carrier 12, START and unrecognized commands; defines the privacy-minimized Resolver → HMAC → Intake handoff and 15 proposed route acceptance cases.
- Confirmed Resolver's unmatched STOP candidate is `stop_unmatched_sender_suppression` only when the sender is not found, destination line is unique/verified and mobile/event are valid. It can supply Business_ID from line registry and opaque destination-line reference, while customer/consent fields remain NULL. Ambiguous sender must not be converted to unmatched.
- F12: Resolver `KVcYjDlzmSp90ebx` uses caller allowlist `JCFoBa08yPxjsoOF, ISWeJFRH6QF63oHG`; these resolve to the two acceptance workflows. The current Intake parent `pTxJ40js8cVlNUTb` calls the Resolver but is not in that allowlist. Metadata-level policy mismatch only; no execution was run. Before any approved synthetic invocation, review/add only the intended parent ID and read back; do not broaden to all workflows.
- Cross-linked routing contract from the atomic suppression API contract and episode/lifecycle design candidate; static review now records F12.
- Preserved current privacy setting evidence: both Resolver and Intake have progress/manual/error/success execution-data saving disabled in metadata. No real or synthetic execution was run.
- No n8n workflow/node/setting/caller allowlist/credential was changed; no HMAC was invoked; no database/role/grant/provider/customer state changed. `TEST_INDEX.md` unchanged; no Phase 1/Stage modifications.

---

## PHASE 4 — P4-0022 inbound Processor/Resolver red-team review — 2026-11-24

**Classification:** LIVE n8n WORKFLOW METADATA + STORED NODE SQL/CODE READ; DOCS-ONLY FINDINGS; NO WORKFLOW EXECUTION OR MUTATION.

- Reviewed inactive Intake `pTxJ40js8cVlNUTb`, Resolver subworkflow `KVcYjDlzmSp90ebx`, synthetic Processor `FBj2RpyGHzu9bnmT`, diagnostic `2dAXFgXQF32mH4Ed`, plus related synthetic acceptance/recovery workflows.
- F8 concretized: `Finalize Inbound Receipt Under Claim Token` in the synthetic Processor sets `processing_status=$4::text` from upstream data. Claim token fences stale work but does not authorize an arbitrary status or prove suppression Episode/Event/read-back. Current Runtime Inbox table-level UPDATE grants allow the same bypass.
- F9: current Processor's classifier requires Business_ID + Customer_ID + sender_reference and exactly one CRM Contact permission row. Its `stop_internal_opt_out` path mutates a known Contact's consent flags and its graph touches `inbound_action_confirmation`. It is not a safe unmatched-sender STOP worker. Unmatched STOP must bypass customer/consent lookup and action-confirmation flows, support `customer_id=NULL`, and use a dedicated suppression API. The current Processor's Inbox read query also omits destination_line_reference and draft token fields.
- F10: Resolver derives Business_ID from a Data Table verified line record and parent Intake inserts resolver output as `$9::text`. This is not an immutable installation Business_ID guard. It must be enforced inside DB at ingress and again during processing; direct Runtime INSERT cannot bypass it.
- F11: Resolver canonicalizes sender mobile but outputs neither mobile nor HMAC token/key version; no Crypto node exists in the Resolver graph; parent Intake inserts no HMAC fields. Future HMAC must occur inside resolver after canonicalization and before discard; only token+key version may leave the narrow stage. Both parent and resolver have manual/success/error execution-data saving disabled and progress saving false in the current metadata; preserve and re-verify.
- Updated atomic API contract `database/functions/2026-11-24_phase4_suppression_episode_atomic_api_contract.md` with ingress Business_ID guard, Intake duplicate conflict, current HMAC handoff, Processor separation and direct Inbox status bypass requirements. Updated static gap review with F10/F11 (plus earlier F8/F9).
- All reviewed workflows remain inactive; this was read-only metadata/config inspection, not an execution. No n8n workflow/node/credential, database, role/grant, provider or customer state changed. `TEST_INDEX.md` unchanged.

---

## PHASE 4 — P4-0021 atomic suppression API and Inbox privilege-bypass contract — 2026-11-24

**Classification:** DOCS-ONLY CONTRACT DESIGN + LIVE WORKFLOW METADATA READ; NO DATABASE OR n8n MUTATION.

- Added `database/functions/2026-11-24_phase4_suppression_episode_atomic_api_contract.md`, defining the proposed single-call transaction boundary for Inbox claim validation, installation scope, HMAC handoff validation, provider-event idempotency, active-episode creation/observation, append-only event insertion, read-back and Inbox terminal finalization.
- Matched the design to recorded live schema facts: Inbox provider key `(provider_name TEXT, provider_environment TEXT, provider_receive_id BIGINT)`; relevant source fields and claim fields; direct Runtime Inbox SELECT/INSERT/UPDATE and Audit SELECT-only grants; current Intake `ON CONFLICT DO NOTHING`; current Atomic Claim `FOR UPDATE SKIP LOCKED` shape. Existing latest schema audit records 22 Inbox columns and no suppression ledger/token columns yet.
- Added explicit type requirement: preserve provider Receive ID as exact PostgreSQL BIGINT; never pass through JavaScript Number/IEEE-754 or scientific notation. If transmitted as text, preserve exact base-10 digits and cast to BIGINT at SQL boundary.
- Identified F8: Runtime currently has table-level Inbox UPDATE, which could directly forge `processing_status='processed'` and bypass the proposed atomic API. The contract requires API-only Inbox write functions or a reviewed column-limited/owner-context trigger path before any Processor binding.
- Identified Intake conflict gap: current `ON CONFLICT DO NOTHING` is not enough to distinguish exact replay from same Provider tuple with changed immutable source metadata. Intake must compare the stored immutable snapshot and fail closed on conflicting reuse.
- Added PostgreSQL 17 integration test plan PG-SE-01..PG-SE-12 covering exact idempotency, payload conflict, true concurrent STOPs, STOP/lifecycle races, rollback atomicity, role privileges, safe Audit view and purge authorization.
- Cross-linked the atomic API contract from the episode design candidate; added F8 to the static gap review.
- This remains a design contract, not executable SQL. No new table/function/trigger/migration file was applied or executed; no DB role/grant, workflow/node/credential, provider, SMS or customer row changed. All previous activation/publication/send and Phase 1/Stage boundaries remain unchanged. `TEST_INDEX.md` unchanged.

---

## PHASE 4 — P4-0025 Inbox atomic API function signatures and token-boundary security matrix — 2026-11-24

**Classification:** DESIGN-ONLY CONTRACT REFINEMENT; NO LIVE DB/N8N CHANGE.

- Expanded `PHASE4_SUPPRESSION_POSTGRES_ATOMIC_API_AND_PRIVILEGE_CONTRACT_DRAFT_2026-11-24.md` with conceptual API signatures, caller/role matrix, exact safe input/output boundaries and mapping to live workflow nodes.
- Function inventory now includes accept_inbound_receipt, claim_inbound_receipt, read_claimed_inbound_receipt, record_unmatched_internal_stop, finalize_known_command_receipt, retry_or_release_inbound_claim, lookup_internal_stop, transition_suppression_episode and a redacted Audit view.
- Token boundary hardened: only ingress accepts the transient HMAC token from the PII-isolated Resolver and stores it without echoing it; unmatched-STOP Processor function receives only provider key + claim token and reads Business_ID, line reference and token tuple from the exact locked Inbox row internally; it never returns token. Primary/JIT lookup accepts HMAC token transiently but returns only clear/blocked/unavailable.
- API ownership/grant target: dedicated Phase 4 NOLOGIN owner owns tables/SECURITY DEFINER functions; Runtime EXECUTE-only on approved APIs + safe reads; Audit SELECT on a reviewed redacted view; lifecycle transition excluded from ordinary Runtime. These are proposed only; no role/grant changed.
- Live mapping reiterated: Intake direct INSERT and Atomic Claim direct UPDATE are conversion targets; existing Processor is synthetic-only and touches inbound_action_confirmation, so must not be repurposed. This table requires a separate narrow policy/API if a future operational flow uses it.
- Existing operational DB state remains unchanged; no credential/SQL/workflow changes or executions. Latest model CI remains 16/63 pass from run 45326275260; it does not validate PostgreSQL functions/grants.
- Owner retention/reactivation policy, HMAC Crypto v2 credential/runtime, PostgreSQL Runtime/Audit login/credentials, and disposable PostgreSQL 17 parser/concurrency/rollback validation remain open. TEST_INDEX unchanged.

---

## PHASE 4 — P4-0024 live Inbox write-node to atomic API conversion map — 2026-11-24

**Classification:** READ-ONLY LIVE WORKFLOW METADATA/SOURCE INVENTORY + DESIGN DOC UPDATE; NO LIVE WORKFLOW OR DATABASE CHANGE.

- Added the current workflow-to-function conversion map to `PHASE4_SUPPRESSION_POSTGRES_ATOMIC_API_AND_PRIVILEGE_CONTRACT_DRAFT_2026-11-24.md`.
- Direct Inbox INSERT in Intake `pTxJ40js8cVlNUTb` must move to accept_inbound_receipt; direct SKIP LOCKED / UPDATE claim in `uTt310wBfXonVoVc` must move to claim_inbound_receipt. Future Processor must use read_claimed_inbound_receipt, then unmatched STOP record/finalize or known-command finalize/retry APIs.
- Existing Processor `FBj2RpyGHzu9bnmT` is explicitly synthetic-only; it reads Inbox plus `inbound_action_confirmation`, directly updates Inbox, and contains an expiry UPDATE on action_confirmation. Do not repurpose or bind it to Runtime/Audit. Any future operational action-confirmation path requires a separate narrow API/role review; do not widen Runtime or Audit grants.
- Test-only INSERT/DELETE harnesses and DDL/setup workflows remain outside operational Runtime. No direct grant expansion or workflow conversion was performed.
- Fresh live re-read: Intake `pTxJ40js8cVlNUTb`, Atomic Claim `uTt310wBfXonVoVc`, synthetic Processor `FBj2RpyGHzu9bnmT`, and Main `4WbjLyw6AWo229Ym` all remain inactive with activeVersionId=null and unchanged versions (Intake ff1398df-61f4-44ef-9b03-855d3aff1f62; Claim ad094a73-51b4-4c9f-a4d8-4a16e0b02bb6; Processor 6294d52e-4048-42b3-aa5b-ac6bb904e10f; Main a5de0ada-11c6-4f27-9a95-6a3b7179e244).
- Credential inventory remains unchanged: Crypto=0; PostgreSQL=1 legacy `CRM PostgreSQL - Local` (38xkogcNOEmMgzxQ), in Eren work personal project. No new Runtime/Audit/HMAC credential exists.
- No n8n preferences, workflows, nodes, credentials, role/grants, PostgreSQL schema/data, Provider or customer state changed. No SQL executed, no SMS/dispatch, no Phase 1/Stage changes. `TEST_INDEX.md` unchanged.

---

## PHASE 4 — P4-0023 immutable Inbox ingress replay projection and lock-order refinement — 2026-11-24

**Classification:** SYNTHETIC REFERENCE MODEL + DESIGN-ONLY CONTRACT REFINEMENT; NO LIVE POSTGRES/N8N MUTATION.

- Refined SE-16 so Inbox replay comparison uses only immutable ingress projection fields. Mutable processing_status, processing_attempt_count, last_error_code, claim token/owner/expiry, processed_at and last_updated_at are excluded; they legitimately change after ingestion and must not turn an exact provider replay into review_required.
- Added a deterministic lock-order contract: ingress source advisory lock before Inbox row; claim holds only Inbox row and commits promptly; unmatched STOP takes provider-source lock before Inbox row, then logical suppression key, then active episode; lifecycle takes logical-key lock, then operation-id lock, then episode. No path takes Inbox after logical-key lock.
- Latest GitHub Actions run **45326275260**, job **138216510741**, success: **16/16 scenarios, 63 assertions, zero failures**. This supersedes P4-0022's 16/62 run 45326032272; do not add totals.
- The non-executable API contract now includes immutable ingress fields, exact replay/conflict outcomes, BigInt precision, F8 direct Inbox DML boundary, F9 ON CONFLICT DO NOTHING conflict gap, full Inbox API inventory (ingress/claim/read/finalize/retry/unmatched STOP), Episode/Event APIs, lock ordering and privilege test plan.
- Evidence and designs: `PHASE4_SUPPRESSION_POSTGRES_ATOMIC_API_AND_PRIVILEGE_CONTRACT_DRAFT_2026-11-24.md`; `PHASE4_SUPPRESSION_EPISODE_LIFECYCLE_REFERENCE_MODEL_EVIDENCE_2026-11-24.md`; F8/F9 review in `PHASE4_SUPPRESSION_LEDGER_LIFECYCLE_STATIC_GAP_REVIEW_2026-11-23.md`.
- Evidence boundary remains synthetic in-memory model + static contract only. No PostgreSQL parser/apply/rollback/concurrency or database privilege test has occurred; no n8n runtime/credential test.
- `TEST_INDEX.md` remains unchanged; not a registered T-series/integration result.
- No schema/table/index/function/role/grant/credential/workflow was changed. No SQL DDL/DML, provider call/SMS/customer data/dispatch, activation/publication, migration/cutover or Phase 1/Stage change.

---

## PHASE 4 — P4-0022 Inbox ingress replay fingerprint / BIGINT model acceptance — 2026-11-24

**Classification:** SYNTHETIC IN-MEMORY REFERENCE MODEL + GITHUB ACTIONS CI; NO LIVE POSTGRES/N8N MUTATION.

- Extended the suppression episode reference model with SE-16 for the current Intake ON CONFLICT DO NOTHING gap.
- Model verifies: first minimized receipt inserts once; exact same provider/environment/Receive ID + exact approved projection returns duplicate_noop; changed approved metadata such as opaque line reference returns review_required, lists only field names, and preserves the original receipt; PostgreSQL BIGINT max remains exact as decimal text; JavaScript Number and BIGINT overflow are rejected; unapproved raw PII fields are rejected.
- Latest GitHub Actions run **45326032272**, job **138215743458**, success: **16/16 scenarios, 62 assertions, zero failures**. This run includes the prior SE-01..SE-15 episode/lifecycle checks plus SE-16. Do not add prior CI run counts.
- Updated API contract: `PHASE4_SUPPRESSION_POSTGRES_ATOMIC_API_AND_PRIVILEGE_CONTRACT_DRAFT_2026-11-24.md` now requires an atomic `accept_inbound_receipt` that distinguishes exact replay from conflicting Receive ID reuse. F9 recorded in `PHASE4_SUPPRESSION_LEDGER_LIFECYCLE_STATIC_GAP_REVIEW_2026-11-23.md`.
- Detailed model evidence: `PHASE4_SUPPRESSION_EPISODE_LIFECYCLE_REFERENCE_MODEL_EVIDENCE_2026-11-24.md`.
- Evidence boundary: in-memory synthetic model only; not a live PostgreSQL ingress function, Inbox transaction, database concurrency, role privilege or n8n workflow test. `TEST_INDEX.md` unchanged.
- Existing Inbox/roles/workflows were not modified. No SQL DDL/DML, credentials, grants, provider calls, SMS, customer data, activation/publication, migration/cutover, Phase 1 or Stage changes.

---

## PHASE 4 — P4-0021 suppression PostgreSQL atomic API / Inbox privilege boundary — 2026-11-24

**Classification:** DESIGN-ONLY / LIVE METADATA + EXISTING SQL CONTRACT REVIEW; NO DATABASE OR WORKFLOW CHANGE.

- Created `PHASE4_SUPPRESSION_POSTGRES_ATOMIC_API_AND_PRIVILEGE_CONTRACT_DRAFT_2026-11-24.md` as a non-executable design contract for Episode/Event/Inbox transaction handling, suppression lookup, separate lifecycle transition, source idempotency, lock order and Runtime/Audit ownership.
- Matched the design to the last live Inbox schema audit: provider_receive_id remains BIGINT; Inbox PK remains (provider_name, provider_environment, provider_receive_id); opaque destination_line_reference is preserved. Existing Intake uses exact `::bigint` and this same composite key; Atomic Claim uses FOR UPDATE SKIP LOCKED and a claim token.
- Identified F8: phase4_smsir_runtime currently has direct SELECT/INSERT/UPDATE on the entire Inbox, and current inactive Intake/Claim workflows write through direct SQL. A separate Episode/Event API would not be a security boundary if direct Inbox DML remains; direct INSERT could bypass sanitization and direct UPDATE could bypass atomic processed finalization.
- Required future target: convert all operational Inbox writes (minimized ingest, claim, known-command finalize/retry, unmatched STOP episode/event/finalize) to SECURITY DEFINER one-call/one-transaction APIs owned by a NOLOGIN Phase 4 owner. Runtime should get EXECUTE-only on those approved functions plus safe reads; current direct-SQL Intake/Claim must be converted before any restricted Runtime binding.
- F8 added to `PHASE4_SUPPRESSION_LEDGER_LIFECYCLE_STATIC_GAP_REVIEW_2026-11-23.md`. Existing grants are intentionally not revoked now because dependent inactive workflows are not yet converted; no role/grant mutation occurred.
- DDL/privilege contract remains a draft. HMAC Crypto v2 runtime credential, PostgreSQL role password/n8n credential setup, owner retention/reactivation policy and disposable PostgreSQL 17 concurrency/rollback proof remain open. Do not run DDL or activate Intake/dispatch.
- No n8n workflow/credential executed or changed; no SQL DDL/DML, provider request, SMS, customer row, Phase 1/Stage or Docker change. TEST_INDEX unchanged.

---

## PHASE 4 — P4-0020 suppression episode lifecycle reference model CI pass — 2026-11-24

**Classification:** SYNTHETIC IN-MEMORY REFERENCE MODEL + GITHUB ACTIONS CI; NO LIVE n8n/POSTGRES MUTATION.

- Implemented `tests/phase4_suppression_episode_lifecycle_reference_model_v1.js` and CI workflow `.github/workflows/phase4-suppression-episode-lifecycle-reference-model.yml`.
- Hardened provider-source replay fingerprint to reject same provider/environment/receive ID with changed logical token or changed source endpoint/opaque line reference/received timestamp.
- Hardened lifecycle-operation fingerprint to reject reuse of the same operation ID with changed evidence, effective timestamp, actor/authorization context, policy or hold fields.
- GitHub Actions run **45325152176**, job **138212848043**, success: **15/15 scenarios, 53 assertions, zero failures**. Initial 14/48 run 45325049886 was superseded; totals are not cumulative.
- Coverage includes first STOP, exact replay, repeated STOP active episode, new episode after authorized supersession, serialized/interleaved STOPs, retention/hold fail-closed, overdue active STOP, lifecycle authorization, generic status override rejection, lifecycle idempotency and conflict handling, reference journal immutability API, business scope, provider receive ID logical-key conflict and source-provenance conflict.
- Detailed evidence: `PHASE4_SUPPRESSION_EPISODE_LIFECYCLE_REFERENCE_MODEL_EVIDENCE_2026-11-24.md`; candidate design matrix reconciled to 15 cases in `PHASE4_SUPPRESSION_EPISODE_AND_LIFECYCLE_AUDIT_DESIGN_CANDIDATE_2026-11-24.md`; F7 evidence update in `PHASE4_SUPPRESSION_LEDGER_LIFECYCLE_STATIC_GAP_REVIEW_2026-11-23.md`.
- Evidence boundary: synthetic JavaScript in-memory reference model only. SE-05 is serialized/interleaved reference logic, not real PostgreSQL concurrency; SE-12 is no mutation path in the model API, not a database privilege/trigger test. No partial unique index, advisory lock, FK, SQL transaction, role grant, real credential, n8n Crypto runtime, retention law, or provider path was exercised.
- `TEST_INDEX.md` remains unchanged: this is model/CI evidence, not a registered T-series or live integration acceptance test.
- No n8n workflow/credential was created, edited, bound or executed. No DB/role/grant/DDL/DML, provider call, SMS/customer data, activation/publication, migration/cutover, or Phase 1/Stage change occurred.

---

## PHASE 4 — P4-0019 suppression episode/lifecycle data-model conflict identified — 2026-11-24

**Classification:** DOCS-ONLY STATIC SCHEMA/CONTRACT REVIEW; NO SQL OR LIVE STATE CHANGE.

- Identified a concrete contradiction in the current suppression-ledger DDL: its composite logical HMAC key is the primary key, while the sketch upsert sets `status='active'` on conflict. Once an episode is explicitly superseded/released, a later STOP for the same sender/key cannot create a new episode without either overwriting old history, deleting it, or refusing the new STOP.
- Candidate direction: surrogate `suppression_id` per episode; partial unique index enforcing at most one active episode for the exact business/scope/channel/key-version/token; append-only event journal for provider observations and authenticated lifecycle transitions. Active STOP replay remains idempotent; a new STOP after an authorized lifecycle transition creates a new episode. No lifecycle transition is inferred from `retain_until`.
- Candidate design and proposed 14-case synthetic matrix: `PHASE4_SUPPRESSION_EPISODE_AND_LIFECYCLE_AUDIT_DESIGN_CANDIDATE_2026-11-24.md`.
- Added F7 to `PHASE4_SUPPRESSION_LEDGER_LIFECYCLE_STATIC_GAP_REVIEW_2026-11-23.md`.
- This is a structural design finding and proposal only; it is not an approved schema or executed test. `TEST_INDEX.md` unchanged.
- Owner choices remain open: retention basis/duration/clock/holds/deletion; authorized reactivation sources and actors; evidence standards; final non-active status vocabulary; treatment of carrier/operator 11. Do not invent these.
- Existing DB schema is unchanged; no DDL/DML, role/grant, credential, workflow/node, provider or customer state changed. All workflows remain under previous inactive/locked state; HMAC v2 runtime still needs the disposable UI credential.
- No Phase 1/Stage resource was touched.

---

## P4-0018 credential destination project clarification — 2026-11-23

- n8n project inventory returned one accessible project only: `Eren work` (personal), ID `tMufGxwGrR88hvA4`; `teamProjectsEnabled=false`.
- Existing `CRM PostgreSQL - Local` credential homeProject matches that personal project. Workflow details do not expose individual workflow project IDs; no per-workflow ownership is inferred.
- Create the future Phase 4 Crypto and PostgreSQL credentials in this existing personal project. No credential was created or moved.
- Evidence added to `PHASE4_POSTGRES_WORKFLOW_BINDING_CAPABILITY_MATRIX_2026-11-23.md`.

---

## PHASE 4 — P4-0018 live PostgreSQL workflow binding capability matrix — 2026-11-23

**Classification:** READ-ONLY LIVE n8n WORKFLOW-METADATA INVENTORY + DOCS-ONLY UPDATE.

- Freshly reread all 19 workflow definitions associated with the legacy PostgreSQL credential. All 19 remain `active=false`, `activeVersionId=null`; all 38 Postgres-node bindings still reference `CRM PostgreSQL - Local` (credential ID `38xkogcNOEmMgzxQ`).
- Live credential inventory returns only this one PostgreSQL credential. The planned `Phase4 PostgreSQL Runtime` and `Phase4 PostgreSQL Read Only Audit` credentials do not yet exist.
- Reconciled the 19 workflows into 4 read-only Audit candidates, 2 future Runtime candidates, 3 admin-only DDL workflows, 9 synthetic acceptance/processor/diagnostic workflows, and 1 deprecated duplicate Intake.
- Exact Audit candidates: `2kRpcbVnRpxO6ncD` (schema audit), `aZzUXoe9lZBk77sQ` (credential smoke), `3AEW43jzap3P4GtM` (capability check), `PDeBgsING5jMK1KJ` (Inbox final audit). Their exact stored SELECT queries passed prior SET ROLE rehearsals; actual n8n credential authentication remains unproven.
- `2dAXFgXQF32mH4Ed` (diagnostic) is intentionally excluded from Audit: it also selects `phase4_smsir.inbound_action_confirmation`, where the Audit role has no grant; the exact expected denial was verified. Do not widen Audit privileges.
- Future Runtime candidates only: `pTxJ40js8cVlNUTb` (Inbound Intake, INSERT) and `uTt310wBfXonVoVc` (Atomic Claim, SELECT/UPDATE). Do not bind before HMAC, Inbox/Ledger persistence, recovery and release gates pass.
- Three DDL workflows remain admin-only: `knOCl0GN6NsZSKzU`, `ruxQWDmdP9bsx6rN`, `3c9Ttxrdb8npfLf2`. Synthetic cleanup requiring DELETE and Processor/action-confirmation paths remain outside Runtime/Audit. Deprecated duplicate `lC5csAysDViyTwMJ` remains blocked.
- The latest recorded role evidence remains P4-0017: Runtime/Audit roles are NOLOGIN/passwordless pending independent out-of-band password setup. A direct host-side read-only role check was attempted in this review but Desktop Commander timed out without output; no fresh live role-state claim is made.
- HMAC Crypto v2 credential is still absent; no credential or workflow was created/rebound. No SQL, workflow execution, data-row read, DDL/DML, provider call or SMS occurred.
- Detailed matrix: `PHASE4_POSTGRES_WORKFLOW_BINDING_CAPABILITY_MATRIX_2026-11-23.md`.
- `TEST_INDEX.md` unchanged; this is a metadata/evidence classification, not a new acceptance test.

---

## PHASE 4 — P4-0017 PostgreSQL SCRAM password setup preflight — 2026-11-23

**Classification:** READ-ONLY POSTGRESQL AUTHENTICATION CONFIGURATION CHECK + DOCUMENTATION UPDATE.

- Fresh PostgreSQL configuration read confirmed `password_encryption=scram-sha-256`.
- `pg_hba_file_rules` confirms local socket and loopback addresses use `trust`, while non-loopback TCP uses `scram-sha-256`; no HBA parse errors.
- Both provisioned roles remain `NOLOGIN` and passwordless. This is intentional until the owner sets two independent strong passwords out of band.
- The role provisioning report now includes the interactive psql method (`docker exec -it crm-postgres psql -U crm_app -d crm_state`, then `\\password phase4_smsir_runtime`, `\\password phase4_smsir_audit`, `\\q`). Passwords must not be put in shell arguments/history, chat, GitHub or workflow data.
- After owner confirmation that both passwords have been set, enable LOGIN in a controlled transaction and verify only boolean/non-NULL state, never password contents.
- No role/login/password/grant changed in this check; no n8n credential or workflow binding changed. Host health and running containers remain unchanged.

---

## PHASE 4 — P4-0016 Audit-role read-only workflow compatibility matrix — 2026-11-23

**Classification:** EXACT SAVED POSTGRES SQL REHEARSAL UNDER `SET ROLE phase4_smsir_audit` + `BEGIN READ ONLY`; NO WORKFLOW/CREDENTIAL/GRANT CHANGE.

- Three further exact saved workflow SELECT queries were exercised under `phase4_smsir_audit`:
  - Credential Smoke Test `aZzUXoe9lZBk77sQ`: PASS.
  - Read-only Capability Check `3AEW43jzap3P4GtM`: PASS.
  - Inbox Final Audit `PDeBgsING5jMK1KJ`: PASS; Inbox row count=0, PK/index exist, named message/phone columns absent, synthetic fixture count=0.
- Full Schema Audit `2kRpcbVnRpxO6ncD` had separately passed under Audit role in P4-0015, with its embedded 15/15 CHECK-expression CTE.
- Expected-denial boundary: Diagnostic workflow `2dAXFgXQF32mH4Ed` also reads `phase4_smsir.inbound_action_confirmation`. Its exact saved SELECT was tested under Audit in a read-only transaction and returned `permission denied for table inbound_action_confirmation`, as intended because Audit has no grant on that table. Do not widen Audit simply to make this diagnostic pass.
- All these workflow definitions remain inactive and still bound to `CRM PostgreSQL - Local`; no n8n credential/binding was changed. These were `SET ROLE` rehearsals on an admin-established connection, not actual n8n credential authentication.
- Report: `PHASE4_AUDIT_ROLE_READONLY_WORKFLOW_COMPATIBILITY_2026-11-23.md`.
- Safe Audit candidates after real credential setup: schema audit `2kRpcbVnRpxO6ncD`, credential smoke `aZzUXoe9lZBk77sQ`, capability check `3AEW43jzap3P4GtM`, Inbox final audit `PDeBgsING5jMK1KJ`, subject to fresh pre-bind query review.
- Diagnostic `2dAXFgXQF32mH4Ed` excluded due to its action-confirmation table dependency. DDL/setup remains admin-only; cleanup needing DELETE excluded from Runtime; Processor requires separate action-confirmation review.
- Both DB roles remain NOLOGIN/passwordless pending owner-set out-of-band passwords; n8n Runtime/Audit credentials do not exist. HMAC Crypto v2 disposable credential remains absent. Retention/lifecycle/key custody decisions remain open before Inbox/Ledger DDL and real Intake release.
- No workflow execution/activation, credential creation/rebind, table DDL/DML, provider request, SMS, customer data access, Phase 1 or Stage change occurred.

---

## PHASE 4 — P4-0015 exact schema-audit query passed under Audit role — 2026-11-23

**Classification:** EXACT LIVE WORKFLOW SQL REHEARSAL UNDER `SET ROLE` + `BEGIN READ ONLY`; NO n8n WORKFLOW/ CREDENTIAL MUTATION.

- Read the exact 10,642-character Postgres query from inactive read-only schema audit workflow `2kRpcbVnRpxO6ncD`, node `Read PostgreSQL Inbox Schema Metadata (SELECT Only)`.
- Executed the exact query within `BEGIN READ ONLY; SET LOCAL ROLE phase4_smsir_audit; ...; ROLLBACK;` on PostgreSQL 17.11 / `crm_state`.
- Output confirmed `current_user=phase4_smsir_audit`, `transaction_read_only=on`, non-superuser, not schema owner, schema USAGE=true / CREATE=false, Inbox SELECT=true / INSERT=false / UPDATE=false / DELETE=false / TRUNCATE=false, database CREATE=false, role creation=false, BYPASSRLS=false, and no role memberships.
- The exact audit query returned schema metadata/constraints/indexes successfully and reported no named raw phone/message columns. Suppression Ledger and Inbox HMAC token columns remain absent.
- Its embedded proposed CHECK-expression rehearsal returned 15/15 PASS, zero failed. This is CTE-level expression evidence only; no constraint/table was applied.
- Report: `PHASE4_AUDIT_ROLE_QUERY_PRIVILEGE_REHEARSAL_2026-11-23.md`.
- Evidence limit: this was a `SET ROLE` privilege rehearsal on an admin-established connection, not the final n8n credential authentication test. `phase4_smsir_audit` and `phase4_smsir_runtime` remain NOLOGIN/passwordless, and the n8n audit workflow still binds `CRM PostgreSQL - Local`. No credential was created or rebound.
- No workflow executed, no row-level Inbox/customer data read, no DDL/DML, no provider call, SMS, Phase 1 or Stage change occurred.

---

## PHASE 4 — P4-0014 unique inbound acceptance Test_Run_ID and regression PASS — 2026-11-23

**Classification:** TWO INACTIVE SYNTHETIC WORKFLOW CODE-NODE FIXES + MANUAL ACCEPTANCE + DATA TABLE READ-BACK.

- Fixed the duplicate fixed-literal `Test_Run_ID` in the two synthetic inbound acceptance harnesses using n8n's documented unique `$execution.id` Code-node variable. Missing execution ID now fails closed; Line Routing finalizer no longer has a static fallback.
- Schema validation passed for all three changed Code-node configurations before the workflow updates.
- `ISWeJFRH6QF63oHG` Line Routing: updated Summary and Finalize nodes; workflow remains inactive, 18 nodes unchanged. New version `452871ba-ee1b-45d9-92a3-da5a2efa5b87`.
- `JCFoBa08yPxjsoOF` Sender Resolver: updated Summary node; workflow remains inactive, 22 nodes unchanged. New version `5edb6cc3-5421-4328-89b4-53a4f9c9252b`.
- Fresh manual regression after the change:
  - Line Routing execution 5699: Test_Run_ID `PH4-INBOUND-LINE-ROUTING-5699`; 5/5 PASS, Failed=0; Cleanup_Status=verified_clean, Leftovers=0; no provider/send.
  - Sender Resolver execution 5705: Test_Run_ID `PH4-INBOUND-SENDER-RESOLVER-5705`; 27/27 PASS, Failed=0; no provider/real contacts/raw phone/raw message persistence.
- Post-run read-back: zero rows remain under both exact synthetic Source_System tags across Inbound Line Registry, Contact Permissions, Business Config Registry and Inbound Invitation Registry.
- Existing historical rows with duplicate fixed IDs were not edited. Future IDs now identify the specific n8n execution.
- Report: `PHASE4_INBOUND_ACCEPTANCE_UNIQUE_RUN_ID_2026-11-23.md`.
- Both harnesses still inactive/manual-only with manual/success/error/progress retention disabled. No provider call, SMS, customer data, Inbox/Ledger DDL, credential/key/role, Main/Resolver/Sender, Phase 1, or Stage change occurred in this fix.

---

## PHASE 4 — P4-0013 PostgreSQL roles held at NOLOGIN pending passwords — 2026-11-23

**Classification:** LIVE POSTGRES ROLE-ATTRIBUTE HARDENING + READ-ONLY VERIFICATION.

- After role creation, read-only `pg_hba_file_rules` inspection found local socket and loopback authentication use `trust`; non-loopback TCP uses `scram-sha-256`.
- Because both new roles still had no password, a controlled transaction changed `phase4_smsir_runtime` and `phase4_smsir_audit` from LOGIN to NOLOGIN. This prevents passwordless local/loopback authentication until the owner sets independent passwords out of band.
- Read-only verification confirms both currently have `rolcanlogin=false`, `rolpassword IS NULL`, no elevated role attributes and no memberships. The exact least-privilege table grants remain unchanged:
  - Runtime: Inbox SELECT/INSERT/UPDATE only.
  - Audit: Inbox SELECT only.
- Neither role can currently authenticate, and no n8n credential has been created or bound. After the owner confirms both passwords are set, enable LOGIN in a separate controlled step, then create/test n8n credentials.
- Full report updated: `PHASE4_POSTGRES_LEAST_PRIVILEGE_ROLES_PROVISIONING_2026-11-23.md`.
- No workflow/credential binding, table/schema DDL, Inbox row, provider, SMS, Phase 1, Docker or n8n Stage state changed by this hardening. Host health was HTTP 200 on both core/stage and all four expected containers remained Up.

---

## PHASE 4 — P4-0012 PostgreSQL least-privilege roles provisioned — 2026-11-23

**Classification:** CONTROLLED LIVE ROLE/GRANT DDL + READ-ONLY PRIVILEGE VERIFICATION + READ-ONLY n8n INVENTORY.

- Fresh preflight on `crm_state` confirmed the existing `crm_app` credential is SUPERUSER/CREATEDB/CREATEROLE/REPLICATION/BYPASSRLS and owns the Phase 4 schema/tables. Neither proposed role existed; no role memberships existed. PUBLIC had no direct Phase 4 schema/table grants.
- Created `phase4_smsir_runtime` and `phase4_smsir_audit` in one transaction, following the reviewed least-privilege SQL draft. No password was set.
- Read-only verification after commit:
  - Both LOGIN=true; SUPERUSER/CREATEDB/CREATEROLE/REPLICATION/BYPASSRLS=false; NOINHERIT; no memberships; password_not_set=true.
  - Both have CONNECT on `crm_state`, USAGE on `phase4_smsir`, and no schema CREATE.
  - Runtime: Inbox SELECT/INSERT/UPDATE=true; DELETE/TRUNCATE=false; no privileges on `inbound_action_confirmation`.
  - Audit: Inbox SELECT=true; INSERT/UPDATE/DELETE/TRUNCATE=false.
- A fresh n8n_core SQLite scan found the existing `CRM PostgreSQL - Local` credential (ID `38xkogcNOEmMgzxQ`) bound to **38 Postgres nodes across 19 workflows**. All 19 workflows were inactive. No node was rebound.
- The 19-workflow inventory identifies distinct admin DDL, runtime candidates, read-only audit, synthetic seed/cleanup, and deprecated Intake paths. Do not bulk-rebind. The synthetic Processor also touches `inbound_action_confirmation`, which is deliberately not granted to runtime.
- n8n credential search for `Phase4 PostgreSQL` returned no new Postgres credentials. Passwords and n8n credentials remain unconfigured; the two roles cannot yet be used by n8n. No secret was generated, viewed, or shared.
- Host read-back after role provisioning: n8n_core and n8n_pg_stage HTTP 200; n8n_core, n8n_pg_stage, crm-postgres (healthy), and qdrant remained Up.
- Report: `PHASE4_POSTGRES_LEAST_PRIVILEGE_ROLES_PROVISIONING_2026-11-23.md`.
- No workflow, credential, table/schema/index/function, Inbox/customer row, provider route, SMS, Phase 1 or Stage resource changed. Only the two role definitions and explicit CONNECT/schema USAGE/Inbox grants were created.

---

## PHASE 4 — P4-0011 final active-workflow inventory — 2026-11-23

**Classification:** READ-ONLY LIVE n8n metadata + READ-ONLY SQLite workflow-definition inventory.

- Re-read the seven relevant Phase 4 workflows: Main (504 nodes), Inbound Resolver (9), Primary Resolver (3), JIT Resolver (8), Sender Adapter (60), Inbound Sender acceptance (22), and Inbound Line Routing acceptance (18). All seven are `active=false`, `activeVersionId=null`.
- Execution-data retention is disabled for manual/success/error/progress on all seven.
- Current caller policies are read back:
  - Primary Resolver: list-only, Main caller only.
  - JIT Resolver: list-only, Sender Adapter caller only.
  - Sender Adapter: list-only, Main caller only.
  - Inbound Resolver: list-only, the two reviewed synthetic acceptance harnesses only. Real Intake and deprecated Intake duplicate remain excluded.
- Sender Adapter’s two HTTP POST nodes (SMS.ir Sandbox and Production) are both still `disabled=true`.
- A read-only scan of all 277 `workflow_entity` rows found only two active workflows in the entire n8n_core database: `Product Indexer` (Phase 1) and `aliagha` (not one of the reviewed Phase 4 workflows). Both were left untouched. No Phase 4 workflow is active.
- Final host check: `n8n_core /healthz=200`, `n8n_pg_stage /healthz=200`; `n8n_core`, `n8n_pg_stage`, `crm-postgres` (healthy) and `qdrant` remained Up.
- No workflow was activated, no provider API was called, no SMS was sent, and no Phase 1 resource, CRM row, credential, key, role, Docker config or production state was changed by this inventory.

---

## PHASE 4 — P4-0010 inbound Resolver synthetic caller acceptance — 2026-11-23

**Classification:** SYNTHETIC MANUAL TESTS + DATA TABLE EVIDENCE READ-BACK; NO PROVIDER / CUSTOMER.

- After changing Inbound Resolver `KVcYjDlzmSp90ebx` to a list-only policy containing only reviewed synthetic caller IDs `JCFoBa08yPxjsoOF` and `ISWeJFRH6QF63oHG`, both allowed callers were manually executed once.
- Inbound Destination Line Routing Acceptance `ISWeJFRH6QF63oHG`, execution 5665:
  - Evidence row ID 7: PASS, 5/5, 0 failed.
  - Cleanup_Status=verified_clean, Leftovers=0.
  - Real_Provider_Called=false, Real_Send_Performed=false.
  - Read-back found zero fixture rows remaining in Inbound Line Registry, Contact Permissions and Business Config Registry for the exact synthetic source tag.
- Inbound Sender Resolver Acceptance `JCFoBa08yPxjsoOF`, execution 5671:
  - Evidence row ID 16: PASS, 27/27, 0 failed.
  - Real_Provider_Called=false, Real_Contacts_Used=false, Raw_Phone_Persisted=false, Raw_Message_Persisted=false.
  - Read-back found zero fixture rows remaining in Contact Permissions, Inbound Invitation Registry, Business Config Registry and Inbound Line Registry for the exact synthetic source tag.
- Both test workflows remain inactive/manual-only with manual/success/error/progress execution retention disabled. Their outputs were verified only from acceptance DataTables; no execution payloads were read or retained.
- Both harnesses currently write a fixed Test_Run_ID, so the repeated runs created a second evidence row with the same Test_Run_ID but a new system row ID/timestamp. This is a test-evidence identifier improvement to handle separately; no workflow code changed.
- Real Intake `pTxJ40js8cVlNUTb` and deprecated duplicate `lC5csAysDViyTwMJ` remain excluded from Inbound Resolver caller allowlist and were not executed. The real Intake provider GET remains disabled; its Inbox Postgres write still uses the existing privileged CRM credential and is not released.
- Inbound Resolver remains inactive, 9 nodes unchanged, callerPolicy=workflowsFromAList with exactly the two synthetic harnesses; no caller-denial test was run for excluded workflows.
- Report: `PHASE4_INBOUND_RESOLVER_SYNTHETIC_CALLER_ALLOWLIST_2026-11-23.md` (addendum 8).
- No Provider API call, SMS, real customer data, Phase 1 resource, SQL/role/credential/key change, Main/JIT/Sender graph change or workflow activation occurred.

---

## PHASE 4 — P4-0009 Inbound Resolver synthetic-only caller allowlist — 2026-11-23

**Classification:** READ-ONLY LIVE WORKFLOW + READ-ONLY SQLite DEFINITION SCAN + SINGLE WORKFLOW-SETTING MUTATION + READ-BACK.

- Fresh live Intake graph read confirmed `pTxJ40js8cVlNUTb` calls Inbound Resolver `KVcYjDlzmSp90ebx` from node `Resolve Each Inbound Message Without Retaining PII`.
- A read-only scan of all 277 stored `workflow_entity` definitions found exactly four direct Execute Workflow callers:
  - `JCFoBa08yPxjsoOF` — Inbound Sender Resolver Acceptance (synthetic, Manual Trigger, 22 nodes, inactive; DataTable synthetic fixtures/cleanup only; no HTTP/credentials/Postgres).
  - `pTxJ40js8cVlNUTb` — real Intake (manual-only, inactive; provider GET disabled, but contains Inbox Postgres INSERT with current privileged CRM credential).
  - `lC5csAysDViyTwMJ` — deprecated duplicate Intake (keep blocked).
  - `ISWeJFRH6QF63oHG` — Inbound Destination Line Routing Acceptance (synthetic, Manual Trigger, 18 nodes, inactive; DataTable synthetic fixtures/cleanup only; no HTTP/credentials/Postgres).
- Only the two synthetic acceptance workflows were added to the Inbound Resolver allowlist. Resolver `KVcYjDlzmSp90ebx` is now `callerPolicy=workflowsFromAList`, `callerIds=JCFoBa08yPxjsoOF,ISWeJFRH6QF63oHG`. Read-back confirms 9 nodes unchanged, inactive, activeVersionId=null, and retention disabled.
- The real Intake `pTxJ40js8cVlNUTb` and deprecated duplicate `lC5csAysDViyTwMJ` were deliberately excluded. The Intake remains blocked because its Inbox Postgres write still uses the current high-privilege CRM credential and HMAC/ledger/role gates are not ready.
- Neither acceptance harness nor Intake was executed; no test fixture row was inserted/deleted by this work. The caller policy setting was changed and read back, but no runtime allow/deny call test was executed.
- Report: `PHASE4_INBOUND_RESOLVER_SYNTHETIC_CALLER_ALLOWLIST_2026-11-23.md`.
- No node/graph, SQL, DB, credential/key/role/grant, Docker, provider, customer, SMS or Phase 1 resource changed. All workflows remain inactive/unpublished.

---

## PHASE 4 — P4-0008 Main execution payload retention minimized — 2026-11-23

**Classification:** READ-ONLY LIVE AUDIT + SINGLE WORKFLOW-SETTING MUTATION + READ-BACK.

- Fresh read of Phase 4 Main `4WbjLyw6AWo229Ym` found `saveManualExecutions=true`, while success/error execution payload retention were already `none` and progress saving was `false`.
- n8n documents this setting as controlling whether manually started editor executions are saved. Phase 4 Main can carry customer/message context; the Main is inactive and the recent metadata listing returned 41 prior executions, all manual.
- Changed only `saveManualExecutions=false`, retaining success/error=`none` and progress=`false`.
- Read-back confirms Main remains `active=false`, `activeVersionId=null`, nodeCount=504 unchanged, with manual/success/error/progress data saving all disabled.
- Existing execution records were not deleted. The metadata-only listing still returns 41 prior execution records; this setting change prevents future manual execution payload retention and does not claim historical data purge.
- After change, `n8n_core /healthz=200` and `n8n_pg_stage /healthz=200`; n8n_core, n8n_pg_stage, crm-postgres (healthy) and qdrant remained Up. No container was stopped/restarted/recreated/reconfigured.
- Report: `PHASE4_MAIN_EXECUTION_RETENTION_MINIMIZATION_2026-11-23.md`.
- No workflow node/graph/credential, database, role/grant/key, Docker volume, provider route, customer data, Phase 1 resource or dispatch state changed. No execution, provider GET/POST or SMS was run.

---

## PHASE 4 — P4-0007 Primary Contact Resolver caller allowlist correction — 2026-11-23

**Classification:** READ-ONLY LIVE AUDIT + SINGLE WORKFLOW-SETTING MUTATION + READ-BACK.

- Fresh live read found Primary Contact Permission Resolver `UHA5Hf6qOV9zJMOO` configured as `callerPolicy=workflowsFromSameOwner` with `callerIds=4WbjLyw6AWo229Ym`. In n8n, callerIds is only enforced with `workflowsFromAList`; same-owner policy allowed other workflows in the same project and did not implement the recorded Main-only restriction.
- Changed only this resolver's workflow settings to `callerPolicy=workflowsFromAList`, retaining exactly `callerIds=4WbjLyw6AWo229Ym`.
- Read-back confirms the exact allowlist, nodeCount=3 unchanged, `active=false`, `activeVersionId=null`; execution retention remains disabled. No node or graph changed and no workflow call/execute test was run.
- Other caller policies were read-only checked and left unchanged:
  - JIT `tMvw55ND8RGM1Uh2`: list-only, caller = Sender Adapter `zYwfMU6WC4HgqDc2`.
  - Sender Adapter `zYwfMU6WC4HgqDc2`: list-only, caller = Main `4WbjLyw6AWo229Ym`; both provider POST nodes remain disabled.
  - Inbound Resolver `KVcYjDlzmSp90ebx`: `callerPolicy=none`; kept blocked pending its exact Intake caller allowlist and reviewed invocation path.
- Report: `PHASE4_PRIMARY_CONTACT_RESOLVER_CALLER_ALLOWLIST_FIX_2026-11-23.md`.
- This correction does not implement HMAC or suppression lookup. Primary/Main/JIT HMAC gates remain absent, Inbox HMAC columns and suppression ledger are still design-only, and no production workflow was activated.
- HMAC harness remains uncredentialed; no Crypto credential was created, no HMAC runtime execution occurred. Owner retention/lifecycle and key custody/recovery decisions remain open.
- No DB, credential, key, role, grant, Docker, provider, customer or Phase 1 state changed. No workflow execution, SMS.ir call or customer send occurred.

---

## PHASE 4 — P4-0006 suppression ledger lifecycle static gap review — 2026-11-23

**Classification:** DOCS-ONLY / STATIC DESIGN REVIEW. No workflow, database, credential, role, key, retention policy, provider or customer state changed.

- Re-read the dual suppression contract, unmatched-STOP privacy design, Inbox token-column migration draft, suppression-ledger DDL draft and the existing HMAC key-version reference model.
- Reused existing green evidence; no tests were repeated:
  - Key-version continuity CI run 44899789715 / job 136833077034: 11/11 scenarios and 26/26 assertions PASS, synthetic reference model only.
  - Earlier dual suppression static matrix: 21/21 PASS, pure logic only. The newer 39/39 installation-scope canonicalizer harness remains separate.
  - The second Online Backup API archive and offline restore remain the preferred recovery artifact; they were independently revalidated during P4-0005.
- New static review report: `PHASE4_SUPPRESSION_LEDGER_LIFECYCLE_STATIC_GAP_REVIEW_2026-11-23.md`.
- Main findings:
  1. The contract correctly says `retain_until` is a data-retention deadline and never automatically expires STOP; the upsert draft is intentionally incomplete until an approved policy supplies/refreshes the deadline.
  2. The ledger DDL has lifecycle statuses but no physical audit/authorization mechanism for transitions to expired/superseded (or reactivation). Actor, evidence, operation idempotency, prior/new state, retention-policy version and hold checks are not durably represented.
  3. The meaning of `expired` must not be conflated with retention-deadline elapsed; only a separately authorized lifecycle event can change suppression effectiveness.
  4. START/opt-in cannot supersede a STOP by itself or merely because a Contact Permission row appears; the authenticated evidence and authorized reactivation flow remain undefined.
  5. The synthetic k1/k2 continuity model is future-rotation reference evidence, not authorization to rotate. Initial release remains one fixed per-installation k1, no automatic rotation.
- No duration, clock start, legal basis, retention policy, hold rule or reactivation authority was invented or approved by this review.
- HMAC Crypto v2 harness `wnHmGQaXwn0Y2Lwp` remains inactive/unpublished and uncredentialed. The live credential inventory last returned `type=crypto count=0`; the available MCP surface has no credential create/delete operation. HMAC-node runtime test remains pending the separate disposable UI credential step.
- Current live n8n runtime and DB state were not mutated in this review. All Phase 4 production flows remain inactive and provider POST nodes disabled.

Next: keep the disposable synthetic Crypto credential test separate from the owner-only retention/lifecycle decisions. Before DDL, resolve policy duration/clock start/refresh, lifecycle authority/evidence/audit, key recovery/rotation/compromise and least-privilege role grants.

---

## PHASE 4 — P4-0005 independent backup revalidation + Crypto v2 HMAC harness preflight — 2026-11-23

**Classification:** READ-ONLY HOST REVALIDATION + LIVE NODE-SCHEMA VALIDATION + DOCS-ONLY CHECKPOINT.

- Re-read Issue #7's newest Phase 4 evidence (comment 7108940330) and its detailed report `PHASE4_N8N_CORE_ONLINE_BACKUP_AND_RESTORE_2026-11-23.md`. The newer Online Backup API archive is the preferred recovery artifact; do not repeat backup or restore work without a specific changed dependency.
- Independently rechecked the newer archive on DESKTOP-60TP8FF:
  - `D:\n8n_backups\phase4_n8n_core_verified_20261123\n8n_core_consistent_20261123.tar.gz`
  - SHA-256 matched: `efbbb3390e35280178ce31ecc56b75854a3b324dbf380f331d6445165313532a`.
  - Extracted restore database returned `PRAGMA quick_check=ok`; page_count=104231; workflow_entity=277; credentials_entity=41; execution_entity=359; data_table=39; data_table_column=606.
  - Restore config, nodes, storage and archive manifest are present.
- Both `n8n_core /healthz` and `n8n_pg_stage /healthz` returned HTTP 200 on the latest host recheck; n8n_core, n8n_pg_stage, crm-postgres (healthy) and qdrant remained Up. No production/stage container was stopped or restarted, and neither runtime was reconfigured.
- Independent Phase 4 report 7108940330 records synthetic AES-256-CBC encrypt/decrypt and AES-256-GCM DEK-wrapping round-trips using the restored config key in memory: PASS. No real credential rows were selected or decrypted. This proves those synthetic crypto-class round trips, not decryption of persisted credential records.
- Live n8n Crypto v2 node schema (n8n-nodes-base.crypto v2) was re-read. The current HMAC node parameters (action=hmac, binaryData=false, type=SHA256, value expression, output field recipient_token, encoding=hex) passed `validate_node_config`.
- HMAC harness `wnHmGQaXwn0Y2Lwp` remains inactive, unpublished, 4 nodes, with `saveManualExecutions=false`, `saveDataSuccessExecution=none`, `saveDataErrorExecution=none`, `saveExecutionProgress=false`. No credential is bound to its Crypto node.
- Live `list_credentials(type=crypto)` returned count=0. The available n8n MCP surface exposes credential listing but no credential-create or credential-delete action. No credential was created and no HMAC execution was attempted.
- No bulk plaintext export/decryption of existing credentials occurred. The persisted-credential decryption question remains unverified and is not to be confused with the synthetic AES/GCM round-trip evidence.
- Both backup artifacts remain local; the first P4-0004 archive and its local-only deployment companion were not modified. The newer Online Backup API archive is preferred because its source volume was mounted read-only into a network-isolated helper and its restore was independently verified.
- No HMAC production key, SQL DDL/DML, PostgreSQL role/grant, production resolver/sender, provider POST, SMS, customer record or dispatch state was changed.

Next bounded action: create the disposable Crypto credential in the n8n UI using the exact public synthetic fixture documented in `PHASE4_CRYPTO_V2_HMAC_SYNTHETIC_HARNESS_2026-11-21.md`, attach it to the inactive HMAC harness, run once and inspect only sanitized PASS/FAIL metadata; then delete the disposable credential in the UI. This is a test-only setup step, not an owner policy decision. Keep all production HMAC/ledger/dispatch work gated on the separate owner key-custody/versioning and retention/deletion decisions.

---

## PHASE 4 — P4-0004 n8n_core archive + offline restore evidence — 2026-11-23

**Classification:** READ-ONLY LIVE CHECK + LOCAL BACKUP WRITE + OFFLINE RESTORE TEST.

- Desktop Commander DESKTOP-60TP8FF online. n8n_core (SQLite, volume automation_project_n8n_storage) and the separate n8n_pg_stage, crm-postgres and qdrant containers remained Up. n8n_core /healthz returned HTTP 200 after the work; no stop, restart, recreation, repoint or reconfiguration was performed.
- The synthetic harness Rxk3l4VhU99UpLTY remains inactive (5 nodes, activeVersionId=null). Retention was corrected and read back: saveManualExecutions=false, saveDataSuccessExecution=none, saveDataErrorExecution=none, saveExecutionProgress=false. This supersedes P4-0002's earlier UNCONFIRMED retention note.
- Created a standalone SQLite snapshot from the live n8n_core database using Node node:sqlite backup API. The wrapper took a long time and was terminated to protect the live service; the resulting 426,930,176-byte snapshot was independently reopened read-only and verified: PRAGMA integrity_check=ok, 104231 pages × 4096 bytes, 206 tables, 277 workflow_entity rows and 41 credentials_entity rows. No credential values were read or displayed.
- Created and verified local archive:
  - D:\n8n_backups\phase4_n8n_core_full_20261123\n8n_core_full_20261123.tar.gz
  - 86,811,765 bytes; 150 archive entries.
  - Includes .n8n config, standalone database.sqlite snapshot, nodes and storage; excludes live database.sqlite-wal and database.sqlite-shm.
  - SHA-256 matched between container source and Windows copy: fc9b74917e5f38ae2beaf7abf2728b16d190af98dae179a662c35513ebee0d19.
- Copied deployment companions locally (not to GitHub): D:\automation_project\docker-compose.yml and D:\automation_project\.env → D:\n8n_backups\phase4_n8n_core_full_20261123\deployment\. The Compose file is 1240 bytes and .env is 176 bytes. These files may contain secrets; only hashes/sizes were recorded in the local manifest. N8N_ENCRYPTION_KEY was absent from n8n_core's environment; the key remains in the archived .n8n/config.
- Offline restore probe extracted the archive into D:\n8n_backups\phase4_n8n_core_restore_probe_20261123. Read-only validation returned integrity_check=ok, 104231 pages, 206 tables, 277 workflows, 41 credentials, config=56 bytes and both nodes/storage directories present. Direct archive listing confirmed only ./database.sqlite and no WAL/SHM members. SQLite created zero-byte WAL and 32768-byte SHM sidecars in the extracted probe copy while validating it; they were not archive entries.
- This verifies the n8n_core .n8n archive and offline file/database extraction. It does not verify a complete CRM Postgres or n8n_pg_stage backup, a full n8n runtime boot, or existing credential decryption.
- The documented n8n CLI credential-decryption export attempt was blocked by host-tool safety controls before execution. No decrypted export was created; no credential values were read or printed. Credential decryption remains an OPEN GATE. Do not create/use Crypto v2 credentials, apply Inbox/Ledger DDL, create roles/grants, or alter production resolvers/senders until this gate passes.
- Temporary snapshot/staging/archive files inside n8n_core:/tmp were removed after verification. An unused temporary Docker volume was removed. A separately running container using a different backup path was observed and left untouched.
- No Phase 1 Stage resources, production workflows, provider routes, customer data, or dispatch state were changed.

Next bounded action: complete a harmless credential-decryption check against the isolated restored copy using an approved method that does not expose plaintext to logs, chat, or GitHub. Then resolve the separate owner policy gates for key custody/versioning and suppression retention/deletion.

---

## PHASE 4 — P4-0002 canonicalizer + installation Business scope acceptance — 2026-11-22

Owner reassignment effective 2026-11-22: **this ChatGPT account/session owns Phase 4; the owner's other ChatGPT account/session owns Phase 1.** This supersedes the original 2026-11-21 account mapping.

Completed in the valid Phase 4 turn P4-0002:
- Created inactive, manual-only no-send acceptance harness Rxk3l4VhU99UpLTY in the personal project Eren work; 5 nodes, active=false, activeVersionId=null.
- Harness has independent Code-node candidate paths for Inbound, Primary pre-Attempt and JIT. All use the same strict Iranian mobile canonicalization contract and test-only immutable TEST-BIZ-ONLY installation ID. The actual production Business_ID was not guessed or changed.
- Execution 5664: 39/39 PASS — 13/13 Inbound, 13/13 Primary, 13/13 JIT. Covers NORM-01..NORM-10 plus three Business-scope negatives per path (mismatch, missing configured ID, missing row ID).
- Acceptance summary verified primary_attempt_allowed=false, jit_destination_released=false, suppression unavailable_fail_closed, no raw mobile/destination in output, no provider calls, no real send and no customer data.
- Evidence scope: LIVE_READ_ONLY of existing Phase 4 workflow metadata/code; WORKFLOW_CHANGE for the new inactive synthetic harness; EXECUTION_VERIFIED for execution 5664. This does NOT modify or prove the production resolver subworkflow paths end-to-end.
- The harness initially saved the one sanitized manual execution (saveManualExecutions=true, saveDataSuccessExecution=all). After execution 5664, a settings change to disable future retention was attempted, but the n8n MCP update/read-back timed out; retention after that attempt is UNCONFIRMED. The stored output from 5664 contains only synthetic test IDs and boolean result fields.
- Existing Inbound Resolver KVcYjDlzmSp90ebx, Contact Permission Resolver UHA5Hf6qOV9zJMOO, JIT Resolver tMvw55ND8RGM1Uh2, Main 4WbjLyw6AWo229Ym and Sender Adapter zYwfMU6WC4HgqDc2 remain unchanged/inactive. Caller policies were not relaxed.

Recovery gate remains OPEN:
- n8n_core remains on SQLite, operational and was not stopped/reconfigured. Its container config file contains a non-empty encryption-key field; the key value was never read or displayed. N8N_ENCRYPTION_KEY environment variable was absent.
- Existing Nov 1 and Nov 11 archives are historical; the Nov 21 partial archive with a zero-byte database.sqlite member is NOT restore-ready.
- A read-only online SQLite backup probe using Node 24 node:sqlite was attempted in container /tmp, but the call stalled for more than 60 seconds. Desktop Commander shell sessions were terminated; no valid archive or isolated restore was produced. Cleanup/read-back of the temporary /tmp probe file could not be confirmed after Docker CLI calls stopped responding promptly. No intentional write was made to the live .n8n database or WAL; no container was stopped/restarted. Afterward, the n8n MCP connection returned UNAVAILABLE and a read-only docker ps call remained pending, so host/container health was not revalidated.
- Do not run Crypto v2 HMAC, apply Inbox/Ledger DDL, change roles/credentials or enable dispatch before a complete backup + isolated restore + harmless credential-decryption check, and key custody/retention decisions.

Next bounded action: safely complete the full consistent .n8n backup and isolated restore without interrupting n8n_core. Preserve n8n_pg_stage as the separate Phase 1 lane; do not repurpose it for Phase 4.

---
## ARCHITECTURE RULE — Two parallel n8n tracks, no migration — 2026-11-21
- Owner clarified: maintain two parallel paths; the currently used instance must not be taken down or migrated.
- Operational `n8n_core` remains on its existing SQLite database and volume; preserve it unchanged.
- `n8n_pg_stage` remains a separate PostgreSQL-backed development/test lane using `n8n_migration_test` and its own volume.
- PostgreSQL `crm_state` remains a separate CRM state database.
- No cutover, SQLite-to-PostgreSQL migration, volume swap, import/restore, or change to the live operational instance is authorized or planned.
- Exact verified host layout and guardrails: `N8N_PARALLEL_RUNTIME_TRACKS_DECISION_2026-11-21.md`.
- Docker/n8n host inspection and SQL temporary-table smoke test were diagnostic only; no persistent database or workflow changes were made.

---

## PHASE 4 — Role preflight and HMAC vector verification — 2026-11-21

- PostgreSQL read-only role preflight execution 5641:
  - current_user=crm_app; current_database=crm_state.
  - crm_app is superuser and database/schema owner.
  - proposed roles phase4_smsir_runtime and phase4_smsir_audit do not exist.
  - no memberships for either proposed role.
  - PUBLIC CONNECT=true; PUBLIC USAGE/CREATE on phase4_smsir=false.
  - role SQL updated to grant CONNECT directly to both roles.
- Do not run role SQL before the host full backup/restore gate. No role/password/grant changes made.
- The Read-only PostgreSQL Inbox Schema Audit workflow still uses the current superuser credential. Rebind to the read-only audit credential after it is created and validated.
- Independently recomputed both synthetic HMAC-SHA256 reference vectors from the documented public test key; both expected digests match. This validates fixture constants only; the n8n runtime remains untested.
- HMAC Harness wnHmGQaXwn0Y2Lwp remains inactive, manual-only, no execution retention, and not credential-bound.

---

## PHASE 4 — Postgres superuser credential discovery and role split — 2026-11-21

- Read-only execution 5640 (schema audit workflow 2kRpcbVnRpxO6ncD) confirms PostgreSQL 17.11 and the current credential "CRM PostgreSQL - Local" is a SUPERUSER, has BYPASSRLS, owns the Inbox table, can create roles/databases/schema objects, and has SELECT/INSERT/UPDATE/DELETE/TRUNCATE on Inbox.
- At least 12 inactive Phase 4/CRM workflows bind this credential. Inspected set includes Inbox setup, Blue confirmation ledger setup, Atomic Inbound Claim, synthetic-only Processor, diagnostic, final audit, test acceptances and cleanup. All 12 inspected are inactive; the atomic claim is restricted to synthetic-only Processor. No production phase4 workflow is published on this PostgreSQL route.
- Do not use the current superuser credential in any new operational Processor, Intake or sender path.
- Created two role-separation drafts:
  - database/roles/2026-11-21_phase4_postgres_least_privilege_roles_draft.sql
  - PHASE4_POSTGRES_ROLE_SEPARATION_DESIGN_DRAFT_2026-11-21.md
- Proposed runtime role: phase4_smsir_runtime, NOSUPERUSER/NOBYPASSRLS/NOCREATEDB/NOCREATEROLE, only USAGE schema + SELECT/INSERT/UPDATE on Inbox and the suppression ledger when created. No DELETE/TRUNCATE/DDL.
- Proposed audit role: phase4_smsir_audit, SELECT only; separate admin/migration credential remains manual-only after backup.
- No roles/credentials/passwords/grants changed; no SQL DDL/DML executed.

## PHASE 4 — Crypto v2 HMAC contract resolved and harness staged — 2026-11-21

- Official n8n docs and release notes confirm Crypto v2 uses dedicated credential type crypto; Hmac Secret is a credential field and is read by the V2 HMAC action. The feature was in n8n 2.8, so the recorded host version 2.28.7 includes it. Exact HMAC parameters: action=hmac, binaryData=false, type=SHA256, value, dataPropertyName, encoding=hex.
- The local get_node_types summary omits part of the HMAC display schema; this is an extractor discrepancy, not evidence that HMAC is unsupported. Runtime is still not proven.
- Created inactive four-node workflow wnHmGQaXwn0Y2Lwp, "Phase 4 — Crypto v2 HMAC Synthetic Acceptance Harness". It uses two fixed synthetic vectors, final code throws if either digest fails, and final result omits raw input/digests/secret.
- Manual/success/error/progress execution-data retention is disabled.
- The workflow builder could not auto-assign a non-existent Crypto credential. No credential is bound yet.
- Disposable credential to create manually in n8n UI: type Crypto, name Phase4 HMAC Synthetic Test Only, Hmac Secret PHASE4-SYNTHETIC-HMAC-TEST-ONLY-KEY-2026-11-21. This is a public synthetic fixture only; never use in production. Attach it to the Crypto test node, run once, then delete the disposable credential.
- Detailed instructions and expected vectors saved in PHASE4_CRYPTO_V2_HMAC_SYNTHETIC_HARNESS_2026-11-21.md.

No HMAC runtime, key creation, SQL change, workflow activation or provider API/SMS occurred.

---

## PHASE 4 — PostgreSQL-native CHECK truth table — 2026-11-21

- Extended the inactive SELECT-only audit workflow `2kRpcbVnRpxO6ncD` with a CTE evaluating the exact proposed Inbox CHECK expression against 15 synthetic rows.
- PostgreSQL manual execution `5637`: **15/15 passed**, 0 failed, all_passed=true.
- Cases included legacy all-null token tuple, valid unmatched STOP, partial token tuple, wrong command/HEX/length, blank Business_ID/line reference/key version, and forbidden customer/sender/consent/source-permission references.
- This is a PostgreSQL expression truth-table test only. It does not apply DDL or prove full migration parser/application.
- No customer/receipt rows read; no database writes.

Ledger schema design correction:
- A single suppression row may receive repeated STOPs through Sandbox and Production while the HMAC token is intentionally environment-independent. The ledger draft now preserves first and last provider receive provenance separately (environment, receive ID, endpoint and opaque line reference), rather than one environment/endpoint/line tuple that could overwrite/mislabel the earlier event.
- Updated draft commit is 483a9c88cd097262ca1f2fe188952240d5f208ba.

---

## PHASE 4 — Live PostgreSQL Inbox schema verified — 2026-11-21

- Created inactive manual-only audit workflow `2kRpcbVnRpxO6ncD` in project Eren work. It uses existing `CRM PostgreSQL - Local` credential; one Manual Trigger and one SELECT-only Postgres node.
- Execution `5633` succeeded. It queried information_schema, pg_constraint and pg_indexes only; no receipt/customer rows were read.
- Live database facts: schema/table exist; Inbox has 22 columns; suppression_scope/recipient_token/key_version are absent; suppression ledger table is absent; named raw mobile/phone/message fields are absent.
- Actual nullable fields include sender_reference, destination_line_reference, business_id, customer_id, consent_record_id, permission_source_system, permission_source_record_id, claim_token, claimed_by, claim_expires_at, processed_at.
- Existing destination_line_reference is a nullable text field; proposed token-bearing rows require it to be nonblank. This does not affect legacy rows with no token.
- Six existing constraints are validated: command_code, composite PK, processing_attempt_count, processing_status, provider_environment, source_endpoint. Existing three indexes: composite PK, pending queue, claimable recovery.
- Existing command vocabulary already contains start_opt_in, stop_internal_opt_out, carrier_stop_11, carrier_resubscribe_12, unrecognized, not_classified; no command migration needed for suppression handoff.
- Detailed snapshot: `PHASE4_POSTGRESQL_READ_ONLY_SCHEMA_AUDIT_2026-11-21.md`.
- No DDL/DML, migration, HMAC credential/runtime, activation or SMS/API call occurred.

---

## PHASE 4 — Dual suppression gate contract — 2026-11-21

- Created `PHASE4_DUAL_SUPPRESSION_GATE_CONTRACT_AND_ACCEPTANCE_2026-11-21.md`.
- Static dual-gate model: 21/21 cases passed. Tests cover primary/JIT matches, DB unavailable, missing/unknown result, wrong Business_ID, old key version, wrong scope, missing timestamp, match count mismatch, synthetic bypass, missing historical key, PII/token/HMAC leakage, noncanonical destination and ambiguous readback.
- Safe status contract: explicit `clear|blocked|unavailable`; exact business/scope/key_version; fresh timestamp; zero match count for clear; no token/raw phone/HMAC input in outputs.
- Primary check belongs inside PII-isolated Contact Permission Resolver `UHA5Hf6qOV9zJMOO` and main pre-Attempt gate must require clear.
- JIT check belongs inside `tMvw55ND8RGM1Uh2` before raw destination release.
- Synthetic inline fallback is not clear. Canonical E.164 must match between inbound and outbound.
- Static only. No actual n8n/PostgreSQL test, no credential, no SQL apply, no provider send.

---

## PHASE 4 — Additional static checks and Sender Adapter privacy — 2026-11-21

- Iranian mobile canonicalizer: 10 synthetic input forms, 10/10 expected E.164 +98 or rejection.
- Inbox token tuple logic: 10 synthetic rows, 10/10 expected pass/reject including missing opaque destination_line_reference and customer/sender references.
- Logical/static checks only; no n8n execution or PostgreSQL parser/server test.
- Sender Adapter zYwfMU6WC4HgqDc2 remains inactive; manual/success/error/progress execution data retention all disabled; both Sandbox and Production HTTP POST nodes remain disabled. It is caller-allowlisted only for main workflow 4WbjLyw6AWo229Ym.
- Ephemeral Recipient Resolver remains inactive with saveManualExecutions=false and all execution retention disabled.
- No change to Sender Adapter; no SQL, Crypto Credential, provider API, SMS send, or workflow activation.

---

## PHASE 4 — Live graph review and privacy hardening — 2026-11-21

- Inspected real Inbox setup workflow knOCl0GN6NsZSKzU. Actual route fields include destination_line_reference (opaque Provider_Line_Reference), business_id, customer_id, consent_record_id, permission_source_system, permission_source_record_id, sender_reference, plus provider receive metadata and claim fields. Setup checks no raw phone/message columns.
- Rebuilt the two SQL drafts against these exact schema names. Inbox token-bearing constraint now requires destination_line_reference nonblank, all token fields present, exact internal STOP command, business present, and no Customer/sender/consent/source-permission references. Ledger provenance uses provider_name, provider_environment, source_endpoint, and opaque destination_line_reference.
- Current Resolver version adb0f2e0-6d5a-4baf-943b-5d6d69875ccc already places verified line business_id under nested inbound_resolution.business_id for unmatched internal STOP; Intake reads this nested object. The current missing gate is not the fallback field: Intake's actionable allowlist still excludes stop_unmatched_sender_suppression and token-ready status, so the event is deliberately recorded as blocked until HMAC is implemented.
- Inbound Resolver caller policy remains none; eventual operational release must authorize only locked Intake pTxJ40js8cVlNUTb, not broaden access.
- Only Processor found is synthetic-only FBj2RpyGHzu9bnmT; keep immutable. A separate operational worker is required.
- Primary suppression must be added inside PII-isolated Contact Permission Resolver UHA5Hf6qOV9zJMOO, and the main Verify Pre-Send Consent and Recipient gate must explicitly require suppression_check.status='clear' before Attempt creation. JIT check belongs in tMvw55ND8RGM1Uh2 before returning recipient_destination.
- Inbound normalizer canonicalizes Iranian mobiles to E.164 +98.... JIT resolver still accepts 09... local format. Canonicalize identically or reject non-canonical values before HMAC, otherwise inbound/outbound tokens could differ.
- Local Crypto v2 type docs omit the HMAC-specific field/credential properties, though the earlier config validator accepted candidate shape. This does not prove credential/runtime behavior.
- Rebuilt SQL files and re-read them. 9 file-integrity checks passed. Not a PostgreSQL parse/apply test; no SQL run.
- Privacy change: ephemeral resolver tMvw55ND8RGM1Uh2 remains inactive; saveManualExecutions=false is now set in addition to progress/success/error retention disabled. Settings-only, no logic/credential/activation/provider change, no tests rerun.

---

## PHASE 4 — Inbox HMAC DDL draft review and static invariant check — 2026-11-21

- Hardened the draft Inbox CHECK so a token-bearing row explicitly requires all three fields non-NULL before checking `internal_stop`, 64-char lowercase HEX, key version and unmatched-STOP no-customer invariants. This avoids PostgreSQL CHECK tri-state NULL behavior.
- Ran a 10-case synthetic logical matrix: old record with all three token fields NULL (pass), valid unmatched STOP token (pass), plus partial token tuple, wrong length, wrong command, attached customer ID, blank Business_ID, blank version and uppercase HEX (all rejected). **10/10 logical invariant cases passed**.
- This does not prove SQL parser/database acceptance; no PostgreSQL `psql` binary was available and no SQL was executed.
- Draft files:
  - `database/migrations/2026-11-21_phase4_inbox_hmac_token_columns_draft.sql`
  - `database/schemas/2026-11-21_phase4_inbound_suppression_ledger_draft.sql`
- Ledger schema requires a non-empty opaque source-line reference and positive ReceiveReturnId. No raw phone/message fields.
- Both SQL files are DRAFT ONLY, not applied. Backup/restore, Crypto runtime, key custody and retention gates remain open.
- Production inbound Processor scope: existing `FBj2RpyGHzu9bnmT` is synthetic-only and must remain isolated. A new full operational Processor is required for START/STOP/11/12/unmatched STOP; no live worker has been confirmed.

---

## PHASE 4 — HMAC key-version continuity rule — 2026-11-21

- HMAC tokens are key-dependent. A STOP row stored under key k1 will not match an outbound check computed only under k2. This must never create a silent suppression bypass.
- Initial release: exactly one fixed key version per business workflow (e.g. k1); no secret rotation in Phase 4 initial release. Store non-secret key_version on Inbox and ledger. Domain format version (v1 inside the HMAC input) is separate from key_version.
- Future planned rotation: outbound checks must calculate candidate HMAC under every retained key version and query every corresponding ledger key. `clear` is allowed only after all credentials/calculations/queries succeed and no active match exists. Missing old credential, HMAC failure, DB failure or ambiguous readback => unavailable/blocked.
- Do not retire an old version until no active/unexpired suppression rows require it and owner-approved retention/deletion evidence is complete. No retention policy is approved; no expiry is guessed.
- Suspected key compromise/loss => block all dispatch for that workflow until recovery/re-tokenization is separately proven. Never fall back to newest key only.
- Synthetic acceptance cases added to design: old-version hit while new current, current-version hit, all-version clear, missing retained key, HMAC/DB error, and attempted early retirement.
- No key rotation code/registry/credential is implemented.

---

## PHASE 4 — Inbound unmatched STOP hand-off gap verified — 2026-11-21

- Resolver classifies exact unmatched `توقف` as `stop_unmatched_sender_suppression` / `stop_internal_opt_out`, preserves the fixed installation Business_ID, and keeps Customer_ID/Recipient_Reference null. It currently emits no token, scope or key version.
- Intake Inbox Builder allows the STOP command code but excludes the unmatched-STOP status from its actionable list; it therefore inserts `processing_status=blocked`, not claimable `received`. Atomic Claim cannot claim blocked rows.
- Existing PostgreSQL Inbox has provider/environment/receive-ID primary key, claim lease, fixed Business_ID/customer evidence fields, allowed START/STOP/11/12 command values and statuses received/classified/processed/blocked/retryable. Setup verification asserts no raw phone/message columns. Add explicit `suppression_scope`, `recipient_token`, `key_version` columns; never overload sender_reference.
- Existing Processor `FBj2RpyGHzu9bnmT` is synthetic acceptance only, accepts five fixed synthetic Receive IDs and can only be called by its acceptance harness. It reads Contact Permission immediately after claim, so it cannot process an unmatched sender. Do not relax it; a separately controlled operational Processor needs a no-customer suppression branch before Contact Permission read.
- Preserve existing no-execution-data settings for Resolver/Intake/Claim/Processor and Contact Permission Resolver.
- No workflow, table, SQL object or Credential changed. HMAC token, claimable Inbox handoff, operational Processor branch and outbound guards remain unimplemented.

---

## PHASE 4 — Support and access recheck — 2026-11-21

- Gmail search for new replies from `info@sms.ir` after 2026-11-20 returned no matches. Corrected draft remains UNSENT; no support ticket submitted.
- Browser tab is at SMS.ir login/identify route; account line/template evidence unavailable in this pass.
- Desktop Commander still reports no connected devices, so the read-only Windows backup preflight script remains unexecuted. No host-side key read and no backup/restore drill.
- n8n connector is available for read-only graph/schema/validation work. Installed Crypto v2 HMAC parameter candidate passes node schema validation (1/1); missing Value negative probe fails as expected (1/1). Actual Credential/runtime HMAC still not tested; 0 crypto credentials.
- No workflow changes, SQL migration, suppression table, provider API call, test SMS or customer send.
- Details: [SMS.ir service-route evidence](PHASE4_SMSIR_SERVICE_ROUTE_EVIDENCE_AND_SUPPORT_FOLLOWUP_2026-11-20.md) and [HMAC design](PHASE4_UNMATCHED_STOP_PRIVACY_SAFE_SUPPRESSION_DESIGN_DRAFT_2026-11-20.md).

---

## PHASE 4 — Inbound HMAC handoff and operational processor audit — 2026-11-21

- Inbound Resolver `KVcYjDlzmSp90ebx` currently recognizes unmatched exact `توقف` as `stop_unmatched_sender_suppression`, preserves the one installation's Business_ID, and keeps Customer_ID/Recipient_Reference null. Normalized mobile remains transient in this Resolver. Success/error/manual execution data and progress saving are all disabled.
- Intake `pTxJ40js8cVlNUTb` calls the Resolver then builds the PII-minimized inbox row. Its actionability allowlist does **not** include `stop_unmatched_sender_suppression`; such receipts currently enter as `blocked`. No token/scope/key-version columns are handed off today.
- Current Inbox PostgreSQL setup is workflow `knOCl0GN6NsZSKzU`. The table has no raw message/phone columns; it has a composite PK on provider/environment/receive ID, customer/business references, status and claim lease fields.
- HMAC handoff design adds only `suppression_scope`, `recipient_token`, `key_version` to the inbox. A token-bearing unmatched STOP must have Business_ID, null Customer_ID/sender_reference/consent refs, and valid 64-char lowercase HEX token. Do not store raw number, message text, HMAC input or secret.
- Candidate suppression ledger: `phase4_smsir.inbound_suppression_ledger`, scoped to this one workflow/business, unique on Business_ID + internal_stop + sms + key_version + recipient_token. Retention remains unapproved; table not created.
- Critical correction: `FBj2RpyGHzu9bnmT` is only an acceptance processor. It hardcodes five synthetic ReceiveReturnIds and caller policy allows only `aU3vPUFBROQ6hmuY` (the synthetic test harness). It must not be extended or opened for operations. No separate operational inbound receipt worker was found in Phase 4 search.
- A new locked operational processor is required after HMAC and backup gates pass. It must branch on unmatched STOP before Contact Permission lookup, upsert/readback the token ledger, then finalize the inbox claim; known sender path remains separate.
- No tables/columns/workflows changed in this audit. All relevant workflows remain inactive; no provider calls or sends.

---

## PHASE 4 — Exact HMAC suppression integration points corrected from live graph — 2026-11-21

- Read actual Main Phase 4 graph (504 nodes, inactive). The outbound sequence is:
  `IF Live Dispatch Claim Verified?` → `Recheck Contact Permission Before Dispatch (PII-Isolated)` → Contact Permission Resolver (`UHA5Hf6qOV9zJMOO`) → `Verify Pre-Send Consent and Recipient` → `IF Pre-Send Gate Passed?` → `Build Operational Message Attempt Before Send` → Attempt insert/readback → Sender Adapter.
- Contact Permission Resolver is a 3-node child. Its final Code node reads and validates the single current Contact Permission row, then removes `recipient_destination` / `Recipient_Destination` / `destination` before returning to Main. The **primary HMAC ledger check must happen inside this PII-isolated child before that sanitization**, and Main's pre-send gate must require `suppression_check.status === "clear"`. Blocked/unavailable/unknown must prevent Attempt creation.
- Sender Adapter (`zYwfMU6WC4HgqDc2`) receives the Parent Attempt after it has already been created; it cannot be the only pre-Attempt check.
- Adapter uses Ephemeral SMS Recipient Resolver (`tMvw55ND8RGM1Uh2`) immediately before dispatch. This is the appropriate **second just-in-time check** using the current destination, to catch an unmatched STOP arriving after the primary pre-Attempt check. It must fail closed and return no sendable destination on any suppression/Crypto/ledger failure.
- Inbound unmatched STOP still computes HMAC in Inbound Resolver before PII discard; Processor's unmatched STOP branch remains before Contact Permission read and must persist/readback ledger before receipt finalization.
- All three lookups use the single fixed Business_ID/key version for the one-business workflow. No cross-business search.
- No workflow changes were made. Main, Processor, Resolver, Contact Permission Resolver, Ephemeral Resolver and Adapter remain inactive; Adapter Sandbox/Production POST nodes remain disabled. No Crypto credential or suppression table exists.

---

## PHASE 4 — Local HMAC node validation and current live-lock audit — 2026-11-21

- n8n project preference read succeeded and returned no saved preferences. Desktop Commander still has no connected host device.
- Installed node type `n8n-nodes-base.crypto` v2 was inspected. Its generated TypeScript declaration has incomplete HMAC field display metadata, but a read-only node validator accepted the complete HMAC candidate (Value expression, SHA256, output property and HEX): **1/1 VALID**. Negative control omitting Value was rejected with required-field error: **1/1 expected rejection**. This is configuration validation only, not a live HMAC execution.
- `crypto` credentials: **0** in the Phase 4 project and **0** across accessible credentials; no creation endpoint exposed. No credential or key created.
- Current n8n Phase 4 inventory: **101** workflows matched "Phase 4", all inactive. Main Phase 4 is inactive at 504 nodes; inbound Resolver is inactive/unpublished at 9 nodes and 0 triggers; outbound Sender Adapter is inactive/unpublished at 60 nodes; Sandbox and Production POST nodes both Disabled. No suppression table exists (search result 0).
- Updated the read-only host preflight script so it does not capture the complete container environment when checking the encryption key. It asks Docker for status/mount metadata only and evaluates key presence inside the container, returning a boolean. Latest content SHA `4f5c88ea7036409dcdf8cdf50abb1da4546e7f55`. Script remains unexecuted because Desktop Commander is disconnected.
- Host key source, full named-volume backup presence/consistency and isolated restore are still unverified. No HMAC Credential/runtime, suppression ledger, workflow test or customer dispatch was performed.
- Customer dispatch remains BLOCKED.

---

## PHASE 4 — Read-only host recovery preflight script prepared — 2026-11-21

- Added [tools/phase4-n8n-backup-preflight.ps1](tools/phase4-n8n-backup-preflight.ps1), a read-only Windows PowerShell script for the first host reconnection.
- It checks the n8n container/version, .n8n mount and volume name, whether a non-empty N8N_ENCRYPTION_KEY container environment value exists (boolean only), whether config contains an encryptionKey (status only), and whether the recorded backup directory appears to contain config + database.sqlite in the same directory/archive.
- It does not print/copy secret material, stop/restart n8n, mount volumes, create files, change settings, create credentials, or run workflow tests.
- It deliberately reports backup consistency and isolated restore as NOT PERFORMED; archive inventory is only a candidate check, not proof of a consistent SQLite backup or recoverable credentials.
- Script was read back from GitHub after creation but has **not** been executed or syntax-tested on the Windows host because no Desktop Commander device is connected.
- Commit creating the script: `a1ba398f50e7c701821e452ba05dfe916e1e67c0`.

---

## PHASE 4 — Exact SQLite backup/restore gate — 2026-11-21

- Current n8n official Backup and Restore documentation confirms that for default SQLite, the complete instance backup is the full .n8n user folder containing both `config` (credential encryption key) and the SQLite DB. If filesystem binary/execution storage is used, that data is in the same folder.
- For Docker, .n8n is the named volume mounted at `/home/node/.n8n`. The current recorded volume is `automation_project_n8n_storage`, container `n8n_core`, last confirmed n8n version 2.28.7, SQLite.
- n8n must be stopped before copying the SQLite .n8n folder, unless a consistent SQLite snapshot method is used. Do not stop the live instance without a planned maintenance window.
- CLI `--backup` workflow/credential exports omit users/roles, executions/logs, variables and instance settings including the encryption key. They are not a full instance backup.
- Prior backup folder `D:\\n8n_backups\\n8n_20261101_214814` is recorded as containing an image archive and rollback image tag. A complete, consistent snapshot of the named n8n volume including `config` and `database.sqlite` has not been evidenced; full restore remains UNVERIFIED.
- No host access is currently available to inspect the backup or run an isolated restore test. No key value has been read. No HMAC credential was created.
- Source: https://docs.n8n.io/deploy/host-n8n/keep-n8n-running/backup-and-restore/

---

## PHASE 4 — Official Crypto v2 contract and n8n backup-recovery requirements — 2026-11-20

- Official n8n docs confirm Crypto v2 HMAC has a Value input (when Binary File is off), Type SHA256, Property Name output, and HEX encoding; its credential uses the dedicated Hmac Secret field. n8n 2.22.5 release notes confirm secret moved out of node parameters into Crypto credentials. The prior local generated-schema omission of HMAC value is not authoritative against the official docs.
- Live local verification remains pending: no Credential has been created, and the installed editor/runtime binding still needs a synthetic test.
- This deployment is Docker + SQLite. The automation_project_n8n_storage named volume is mounted at /home/node/.n8n. n8n docs state the default generated encryption key is stored under ~/.n8n; credential and database recovery requires the matching key and a full .n8n / DB restore. CLI workflow/credential exports alone are not a full instance backup.
- The existing backup folder must be checked for a consistent full volume snapshot plus deployment configuration. Its key/config recoverability is UNVERIFIED. Never print or copy the key.
- Keep the HMAC secret separate from the instance encryption key. Do not enable N8N_ENV_FEAT_ENCRYPTION_KEY_ROTATION on the recorded local n8n 2.28.7 instance as part of this task; official docs warn the pre-2.40.3 disable path can make newly encrypted records inaccessible.
- Desktop Commander still reports no connected device; n8n preferences lookup failed twice including one 5-second retry. No workflow/credential/table changes or tests were made.
- Detailed operational gate: [HMAC design and recovery preflight](PHASE4_UNMATCHED_STOP_PRIVACY_SAFE_SUPPRESSION_DESIGN_DRAFT_2026-11-20.md).

---

## PHASE 4 — SMS.ir public-source recheck and tool-access checkpoint — 2026-11-20

- Fresh first-party review: SMS.ir's official n8n integration article (https://sms.ir/lab/n8n/) distinguishes free-text Bulk from templated Verify and describes Verify as a priority route using service lines. The official homepage (https://sms.ir/) says service lines are intended for customers who block promotional SMS and gives invoice, installment-due and important-notification examples.
- The same homepage also contains marketing copy for customer-club campaigns, discounts, birthdays and occasions. That marketing copy is not operator approval. No message-class scope has been broadened; no line or template registry is approved from public copy.
- Public reporting attributed to the regulator describes the service-information suffix `لغو ۱۱` and provider controls 11/12. This remains secondary reporting, not account-specific SMS.ir/operator confirmation. The internal commands remain unchanged: `شروع` = CRM consent flow; `توقف` = internal STOP; `11` = provider stop; `12` = provider reactivation only, never CRM consent.
- The owner-only Bulk handset test still proves only that single test delivery. Current account line is still evidenced as Advertising and the inspected Verify template inventory is zero. Customer service-message eligibility and blocked-recipient reachability remain BLOCKED.
- n8n project-preference lookup failed twice (one retry after five seconds); Desktop Commander inventory reported no connected devices. No workflow, credential, table, activation, test, provider call or SMS was changed in this checkpoint.
- Host-side `N8N_ENCRYPTION_KEY` recovery and Crypto v2 runtime/UI field mapping remain unverified. Detailed source boundaries and access failures: [SMS.ir service-route evidence](PHASE4_SMSIR_SERVICE_ROUTE_EVIDENCE_AND_SUPPORT_FOLLOWUP_2026-11-20.md).

---

## PHASE 4 — One-business-per-workflow model and latest inbound verification — 2026-11-20

- Architecture explicitly confirmed by owner: **one workflow per business**, each with its own Google Drive/storage connection and manual initial setup. One fixed `Business_ID` and that workflow's SMS.ir line/config are set during setup. No runtime customer-to-business matching, tenant selection, or cross-workflow business search.
- Resolver acceptance harness was simplified to one synthetic `TEST-BIZ-ONLY`, one inbound line and one business command config. The ambiguity case is two contacts with the same recipient destination inside that same business.
- Strict canonicalizer Resolver execution **5589**, evidence row **id 15**, test run `PH4-INBOUND-SENDER-RESOLVER-2026-11-20-07`: **27/27 PASS**. Accepts documented Iranian formats, Persian/Arabic digits and permitted separators; rejects embedded letters, multiple pluses, extensions and short numbers.
- Post-canonicalizer line validation execution **5583**, evidence row **id 6**, `PH4-INBOUND-LINE-ROUTING-2026-11-20-02`: **5/5 PASS**, one business only.
- Resolver final runtime version `adb0f2e0-6d5a-4baf-943b-5d6d69875ccc`; inactive/unpublished, `callerPolicy=none`, no callers. Resolver and routing harnesses inactive/unpublished; manual execution saving disabled.
- Final fixture readback after 5589: Contact_Permissions **0**, Inbound_Invitation_Registry **0**, Business_Config_Registry **0**, Inbound_Line_Registry **0**. No provider call, no real SMS, no raw phone/message persistence.
- Updated design: HMAC token uses the Business_ID fixed during manual setup: `PH4|SUPPRESSION|v1|installation|{Configured_Business_ID}|sms|{Canonical_E164}`. Durable suppression is still not implemented; key custody/recovery, Crypto runtime, retention, ledger and outbound pre-Attempt lookup remain release gates.

---

## PHASE 4 — Unknown STOP business-scope propagation verified — 2026-11-20

- Fixed the Resolver output for `stop_unmatched_sender_suppression`: when the destination line is uniquely verified, retain its `Business_ID` even when no contact exists. `Customer_ID` and `Recipient_Reference` remain null. No customer is created or mutated.
- Latest Resolver acceptance row id **13** (`PH4-INBOUND-SENDER-RESOLVER-2026-11-20-05`) is **19/19 PASS**; execution **5529** persisted the minimized evidence showing Business_ID `TEST-BIZ-RED`, no customer/reference, unique verified line, and no raw phone/message exposure.
- Destination-line routing post-change execution **5549**: **5/5 PASS**, latest evidence row id **5**, cleanup verified, zero leftovers.
- Resolver final draft version `b17189b8-1358-49c2-a09b-8b27ddcee284`; inactive/unpublished, caller policy `none`. Both acceptance workflows are inactive/unpublished. No provider call or real send.
- This closes business-scope propagation only. Durable unmatched STOP suppression remains **NOT IMPLEMENTED**.

## PHASE 4 — HMAC integration design refined — 2026-11-20

- Updated the design with exact insertion points: HMAC in the Resolver before raw number discard; sanitized token passed to the inbound receipt ledger; dedicated unmatched-STOP branch in the Processor persists/readbacks an idempotent ledger entry; Sender Adapter checks the same token before Attempt creation.
- Explicitly avoid overloading `sender_reference`; add dedicated receipt token/scope/key-version fields only after the credential and database migration are approved.
- Added strict canonicalization gates because the current `replace(/\\D/g,"")` implementation is too permissive for a cryptographic identity key. Only explicitly enumerated Iranian mobile forms should be accepted, canonicalized to E.164, and all malformed inputs rejected.
- Crypto v2 remains untested at runtime. The connected node schema exposes HMAC/SHA256/HEX and a `crypto` credential reference, but its generated schema omitted the documented HMAC Value field. Credential inventory is zero. Desktop Commander remains disconnected; `N8N_ENCRYPTION_KEY` backup/recovery is unverified.
- No Crypto credential, production secret, suppression table or HMAC workflow node was created. The design draft and latest test evidence are linked in [NEXT_ACTION.md](NEXT_ACTION.md).

---

## PHASE 4 — Synthetic HMAC algorithm vectors prepared — 2026-11-20

- Local Crypto v2 schema check confirmed HMAC / SHA256 / HEX and credential reference type `crypto`; project credential inventory = 0 existing `crypto` credentials.
- Added deterministic synthetic HMAC reference vectors to the privacy design draft for same-identity repeat, business isolation, recipient change and separate provider scope. The synthetic key is not a production secret and must never be reused.
- Actual n8n Crypto execution remains untested: no credential creation action is exposed through the connected n8n tools and no Desktop Commander device is connected. The host's `N8N_ENCRYPTION_KEY` source and backup recovery are unverified.
- No HMAC credential, production secret, suppression table or workflow node was created. Durable unmatched-sender STOP suppression remains a release gate.

---

## PHASE 4 — Local Crypto v2 schema verification — 2026-11-20

- Connected n8n node registry confirms `n8n-nodes-base.crypto` v2 exposes HMAC, SHA256, HEX/BASE64 and credential reference `crypto`. No assumption from a different n8n release is used.
- Current Phase 4 credential inventory contains **0** `crypto` credentials; no key or credential was created.
- The design now specifies SHA256 + HEX and the n8n Crypto v2 credential reference. `N8N_ENCRYPTION_KEY` persistence/backup remains unverified because no Desktop Commander device was connected.
- Implementation remains blocked pending secure host-side key-recovery verification, owner/key custody, rotation and retention decisions. Design: [PHASE4_UNMATCHED_STOP_PRIVACY_SAFE_SUPPRESSION_DESIGN_DRAFT_2026-11-20.md](PHASE4_UNMATCHED_STOP_PRIVACY_SAFE_SUPPRESSION_DESIGN_DRAFT_2026-11-20.md).

---

## PHASE 4 — HMAC host-key recovery preflight — 2026-11-20

- Privacy-safe unmatched STOP design is documented, but not implemented.
- The local Windows host-side check for `N8N_ENCRYPTION_KEY` persistence and backup recoverability is **UNVERIFIED** because no Desktop Commander device was connected at the time of inspection.
- No HMAC credential, suppression ledger or workflow node was created. The next host inspection must return presence/source/backup status only, never the key value.
- Unknown sender `توقف` remains recognized but is not proven to block future outbound sends durably. Customer dispatch remains blocked.

---

## PHASE 4 — Suppression privacy design and SMS.ir follow-up status — 2026-11-20

- Added [PHASE4_UNMATCHED_STOP_PRIVACY_SAFE_SUPPRESSION_DESIGN_DRAFT_2026-11-20.md](PHASE4_UNMATCHED_STOP_PRIVACY_SAFE_SUPPRESSION_DESIGN_DRAFT_2026-11-20.md). It proposes a business-scoped HMAC-SHA-256 identity for unknown-sender `توقف` using an n8n Crypto credential; this is a design draft only. No secret, credential, suppression ledger or workflow node was created.
- Exact unknown-sender `توقف` is recognized by the Resolver but does not yet create a durable future-send block. It remains a release gate until secret custody, backup/recovery, key version/rotation, retention and suppression scope are approved and then synthetically proven.
- Gmail follow-up draft `r-3020035260771406759` was corrected on 2026-11-20 to address `info@sms.ir` (it had been addressed to the owner's own mailbox). The draft is still UNSENT; no reply from SMS.ir was found.
- Next actions and no-rerun guidance: see the top of [NEXT_ACTION.md](NEXT_ACTION.md).
- SMS.ir service-message eligibility remains BLOCKED pending written account-specific approval. All customer sending and inbound live retrieval remain inactive/locked.

---

## PHASE 4 — Final inbound Resolver integration checkpoint — 2026-11-20

- Latest inbound Resolver acceptance execution **5489**: **19/19 PASS**; exact `شروع`/`توقف` are normalized before customer identity resolution. Exact START still requires verified command config and prior invitation/consent. `11` and `12` remain separate provider/operator commands.
- Unknown sender `توقف` now reaches `stop_unmatched_sender_suppression` with no customer mutation, but it is **not durably applied as a global suppression**. The current intake blocks it, and no privacy-safe stable sender token/ledger yet connects it to future sends. This is a release blocker, not a PASS for future send suppression.
- Resolver cleanup isolated: its line fixtures use `synthetic-inbound-resolver-line-test`; its cleanup deletes and verifies only its own four scopes. Resolver cleanup no longer touches the separate line-routing suite.
- Final destination-line routing acceptance row id 4: **5/5 PASS**, cleanup verified, 0 leftovers, no provider call/send. Processor 5343 remains **10/10 PASS**. Existing command matrix remains **31/31 PASS**.
- Exact worker-contact cleanup ran as workflow execution **5461**. Final full-table readback: Contact_Permissions **0**, Inbound_Invitation_Registry **0**, Inbound_Line_Registry **0**, Business_Config_Registry **0**, operational Message_Attempts **0**.
- Final safety: all acceptance/processor/claim/resolver/inbound-intake workflows inactive; Resolver caller policy = `none`; inbound destructive GET disabled; Sender Adapter Sandbox/Production POST disabled; Owner One-Time Production POST disabled. No provider call or real SMS.
- Detailed evidence and the unmatched STOP privacy gate: [PHASE4_INBOUND_COMMAND_AND_PROCESSOR_ACCEPTANCE_2026-11-20.md](PHASE4_INBOUND_COMMAND_AND_PROCESSOR_ACCEPTANCE_2026-11-20.md).

---

## PHASE 4 — SMS.ir service-route evidence review — 2026-11-20

- Official SMS.ir docs now independently confirm the method boundary: Bulk sends from the account's dedicated line and will not reach the blacklist unless that line is service-enabled; Verify uses service-line routing, requires a panel-defined template, and is documented for OTP, purchase invoices, order status and similar high-priority dynamic messages.
- Official line-service page lists prefix-specific requirements. 1000/3000 pathways require legal entities; 998/9000 list natural persons with business licenses as eligible. This does not prove conversion eligibility for the current Advertising line or bind a new line to this account.
- Current account evidence remains: Production Bulk owner test execution 5238 returned provider message ID 829787243 and the owner confirmed handset receipt; tested line remains Advertising. This proves only that specific test delivery, not service reachability to advertising-blocked recipients.
- Authenticated GET /v1/templates returned HTTP 200 / API status 1 with 0 templates in the inspected first page. No currently evidenced Verify template can be used.
- Gmail audit found four outbound messages in the existing SMS.ir thread (Nov 1 ×3, Nov 8 ×1) and zero inbound replies from info@sms.ir through Nov 20. A focused account-specific reply draft was created in that thread but NOT sent.
- Evidence and questions: [PHASE4_SMSIR_SERVICE_ROUTE_EVIDENCE_AND_SUPPORT_FOLLOWUP_2026-11-20.md](PHASE4_SMSIR_SERVICE_ROUTE_EVIDENCE_AND_SUPPORT_FOLLOWUP_2026-11-20.md).
- Decision: customer service-message route remains BLOCKED pending written SMS.ir confirmation for this exact account/line, permitted message classes, blocked-recipient reachability, Verify template rules, 11/12 + لغو ۱۱ handling, and tariff. Do not populate registries or unlock any send path from public general documentation.
- No n8n workflow/node/credential, provider configuration, customer row, registry or send path was changed in this review.

---

## PHASE 4 — Inbound command / processor acceptance and fixture cleanup — 2026-11-20

- Latest synthetic inbound processor acceptance: execution **5343**, workflow `aU3vPUFBROQ6hmuY`, final draft `4bb851e6-cd99-449e-b4f3-6e9808fd2d92`; **10/10 PASS**.
- The harness now deletes its exact TEST-only contacts, invitation, inbox receipts and action confirmations after recording evidence, then verifies all four scopes. Final verification: **0 / 0 / 0 / 0** remaining. No provider call or real SMS.
- Inbound command acceptance remains **31/31 PASS** (`SMSIR-INBOUND-CMD-2026-11-20-01`); contract stays `شروع`=internal join, `توقف`=immediate internal opt-out, `11`=provider stop, `12`=unverified provider reactivation only.
- Processor and atomic-claim child workflows were temporarily published with strict caller allowlists for the synthetic run, then both were unpublished. All acceptance, processor and claim workflows are now inactive. Test execution saving was restored to NONE/OFF.
- SMS.ir service route remains **BLOCKED**: account line last evidenced as Advertising; template GET returned 0; no written provider approval. Regulatory reporting indicates `لغو ۱۱` and separate 11/12 behavior, but SMS.ir account-specific implementation remains unconfirmed.
- Full evidence and next provider questions: [PHASE4_INBOUND_COMMAND_AND_PROCESSOR_ACCEPTANCE_2026-11-20.md](PHASE4_INBOUND_COMMAND_AND_PROCESSOR_ACCEPTANCE_2026-11-20.md).

---

## CURRENT DRAFT REVALIDATION — execution 5320 — 2026-11-20

- Revalidated the current 7-node isolated harness draft `f379f47e-3b47-448b-90ce-b36c65b33218` (workflow `t96SgIGIbTQutYC1`) with execution 5320: SUCCESS. Workflow remains inactive/unpublished; every node has no credential.
- Adapter: 18 fixtures / 523 assertions PASS. Answer Context: 17 accepted contexts / 334 assertions PASS. Planning + Writer Context: 3 B002 product/service/multi-domain scenarios / 46 assertions PASS using mocked agent outputs.
- Response Guard synthetic integration: 4/4 assertions PASS. Separate Guard persistence-receipt contract: 6 cases / 8 assertions PASS. Delta Candidate: 3 cases / 8 assertions PASS.
- Delta cases: explicit durable negative preference yields a `candidate_only` proposal; transient product request is suppressed; explicit purchase intent yields a `buying_signals` candidate only. All cases show `persistence.attempted=false`, `persisted=false`.
- Safety: no network, credentials, live source access, customer-row read, Sheets/CRM/Postgres writes, Qdrant, provider/send, LLM call or persistence attempt. LLM agent outputs remain mocked, so actual six-role reasoning/form answer quality is still unverified.
- The A001 interactive pilot remains 27 nodes at draft `ca7c454f-a54a-483d-879d-0117b0e09732`, inactive/unpublished. Main `bale_crm 2` remains 79 nodes at `29891f5a-6702-43e5-a485-e6567da7a465`, inactive/unpublished and untouched. Next real model test remains gated by Groq TPD availability.

---

## FINAL MOCKED PIPELINE — RESPONSE GUARD + CRM STATE DELTA — 2026-11-20

- Standalone test workflow: `TEMP - CRM Customer Context Adapter Contract Test (Synthetic / No I-O)`, ID `t96SgIGIbTQutYC1`, version `f379f47e-3b47-448b-90ce-b36c65b33218`, 7 nodes, inactive/unpublished (`active=false`, `activeVersionId=null`). All seven nodes remain credential-free. Nodes: Manual Trigger, 18-fixture CRM Context Adapter, exact A001 Build Answer Context projection, exact Planning/Writer Context mocks, full Response Guard mock, persistence-guard block test, and CRM State Delta Candidate test.
- Final execution: `5308`, `success`. Every stage is PASS; no stage used Groq/LLM or external I/O.
- Adapter: 18 fixture cases, 523/523 assertions PASS.
- Answer Context: 17 contexts, 334/334 assertions PASS. This includes 14 accepted customer-context fixtures plus B002 product-only, service-only and combined product+service requests.
- Planning/Writer Context: 3 B002 scenarios, 46/46 assertions PASS. The three cases are product-only, service-only and combined. The combined request retains both P-B-001 and S-B-003; requested domains are only product+service. Source refs survive into Writer Context. Price, currency, amounts, stock and inventory remain absent.
- Full Response Guard: 4/4 synthetic cases PASS. Future-memory promise without receipt is rewritten to disclose no save and set partial/review_required; current-conversation-only wording is unchanged; synthetic success receipt permits the claim; and a future-memory promise without any CRM candidate is also blocked.
- Persistence-guard block: 6 cases, 8/8 assertions PASS. Saved/future-memory claims without receipts are blocked, including when no candidate exists; current-turn-only wording and candidate-only acknowledgement are left unchanged; a simulated success receipt permits the saved claim. The receipt is synthetic test input, not an actual persistence event.
- CRM State Delta Candidate: 3 scenarios, 8/8 assertions PASS. Explicit durable negative preference becomes `candidate_only`; transient preference is suppressed; explicit buying intent becomes a `buying_signals` candidate. For all scenarios `persistence.attempted=false`, `persisted=false`, status `not_attempted_no_write_node`.
- Latest A001 Answer Core pilot version: `ca7c454f-a54a-483d-879d-0117b0e09732`, 27 nodes, inactive/unpublished. The final guard condition now protects customer-state claims without requiring a prior memory_update_candidate: a successful customer-state persistence receipt is mandatory.
- Main `bale_crm 2`: version `29891f5a-6702-43e5-a485-e6567da7a465`, 79 nodes, inactive/unpublished and untouched.
- Groq: the earlier 5259 failure was an org-level `openai/gpt-oss-120b` TPD limit: 200,000 limit / 197,054 used / 2,984 requested, with organization-level rate-limit response. The extra role-named Groq credentials are visible but model discovery returned `verified:false` for each, so credential validity was not established. No credential assignments were changed. Key rotation alone is not assumed to bypass this org-level limit.
- All current tests are synthetic. No live customer rows, live Sheets source, credentials, network, CRM/Sheets/Postgres writes, Qdrant, provider send, LLM calls or persistence attempt occurred.
- Next: keep A001/main inactive. When Groq TPD headroom is available (or the owner provides a distinct verified organization/quota), run one small six-role smoke test for A001/fa-IR and one B002/de-DE. Do not treat mock outputs as proof of real LLM quality or activate any write/send path.

---

## FULL SYNTHETIC PIPELINE — GUARD + CRM DELTA CANDIDATES — PASS 2026-11-20

- Final run: execution 5307, status success, on isolated test workflow `t96SgIGIbTQutYC1`, current draft `0bde79fd-5f5f-4a11-b8ea-4fef143d949b`, 7 nodes, inactive/unpublished, no credentials on any node.
- Adapter: 18/18 Customer Context fixtures; 523/523 assertions PASS.
- Answer Core Build Answer Context: 17 accepted synthetic inputs; 334/334 assertions PASS. The 17 comprise 14 accepted CRM fixtures plus B002 product-only, service-only and combined catalog smoke cases.
- Planning + Writer Context: three B002 cases (product-only, service-only and mixed product+service); 46/46 assertions PASS using mocked agent outputs. Selected source IDs and field sets are preserved; price/currency amounts and stock/inventory remain absent.
- Exact Response Guard synthetic unit integration: 3/3 PASS. Future-memory claim with no receipt is rewritten to a no-save disclosure, `partial/review_required`; current-conversation-only language is preserved; a future claim is allowed only with a synthetic successful customer-state persistence receipt.
- Response Guard persistence-claim contract node: 6 cases, 8/8 assertions PASS, covering future promise with/without candidate, saved claim without candidate, current-only wording, future claim with successful receipt, and candidate without save claim. This is a deterministic code-level test, not a full LLM run.
- Exact `Build CRM State Delta Candidate` code: 3 scenarios, 8/8 assertions PASS. Explicit durable negative preference `preferences.oil_preference=avoid_5W30` became `candidate_only`; one-off product request suppressed the preference suggestion (`no_change`); explicit `قصد خرید` created a `buying_signals` purchase-intent candidate only. All outputs state `persistence.attempted=false` and `persisted=false`.
- This is the fullest no-I/O structural test to date. It still does not prove actual six-role LLM reasoning, final generated response quality or full Form execution. Agent outputs are mocked. A fresh full LLM run remains gated by Groq TPD quota.
- Safety: no network, credentials, live source access, real customer-row read, Sheets/CRM/Postgres write, Qdrant, provider/send, LLM call or persistence attempt.
- A001 interactive Answer Core pilot `SOCV6GS0ZXJKUJTj` currently reads 27 nodes, draft `ca7c454f-a54a-483d-879d-0117b0e09732`, inactive/unpublished. Main `bale_crm 2` remains ID `5JoiNHqrA5YFLnYS`, 79 nodes, version `29891f5a-6702-43e5-a485-e6567da7a465`, inactive/unpublished and untouched.
- Next: when Groq TPD permits, execute a real Form run to verify the same negative-preference/future-promise case through all six actual roles; then run German B002 product/service answer tests. No live Customer_State/CRM_Final read, persistence, live B002 source binding, activation, publication or send.

---

## FOUR-STAGE SYNTHETIC CRM → ANSWER CORE → PLANNING → WRITER CONTEXT PASS — 2026-11-20

- Standalone harness: `TEMP - CRM Customer Context Adapter Contract Test (Synthetic / No I-O)`, workflow ID `t96SgIGIbTQutYC1`, latest draft `8a7f6223-7430-4aa2-9604-a573ad21fc78`, 4 nodes, inactive/unpublished (`active=false`, `activeVersionId=null`), and no credentials on any node.
- Final clean execution: `5298` (`success`). All three processing stages passed.
- CRM Customer Context Adapter: 18 fixture cases, 523 assertions, 523 PASS / 0 FAIL. Rejected/blocked cases do not emit downstream customer context.
- Answer Core Build Answer Context: 17 contexts (14 accepted CRM contexts + 3 B002 catalog smoke contexts), 334 assertions, 334 PASS / 0 FAIL. The test executes the exact `Build Answer Context` code from the A001 pilot.
- Planning + Writer Context (deterministic mocked agents, no LLM): 3 B002 scenarios, 46 assertions, 46 PASS / 0 FAIL. Executes the exact current Planning Context and Writer Context Code against mocked role outputs.
- B002 product-only scenario: product `P-B-001` House Blend Coffee, Specification `250g`; selected Product ID correct; Writer source record retains `Source_Ref`; no price/currency/amount or stock/inventory fields.
- B002 service-only scenario: service `S-B-003` Coffee workshop, Availability `unavailable`, Duration `90 minutes`; selected Service ID correct; Writer source record retains `Source_Ref`; no price/currency fields.
- B002 combined scenario: requested domains exactly `product` + `service`; selected Product `P-B-001` and Service `S-B-003` simultaneously. Both source records and source refs survive Planning/Writer; no unrelated domain, price, currency, stock or inventory is introduced.
- Context sizes: Answer Context 3,214–5,225 serialized characters across 17 contexts; Planning Context 6,012 / 6,081 / 7,565 chars for the three scenarios; Writer Context 6,780 / 6,877 / 8,397 chars. All pass their context-budget assertions.
- B002 retains locale `de-DE`; A001 remains `fa-IR`. Canonical Business_ID + Customer_ID + Channel + Channel_Account_ID + Platform_User_ID + Identity_Binding_ID stay grouped in `metadata.identity_scope`, separate from Answer Core `customer.user_id`.
- Deterministic role outputs are synthetic mocks. This stage validates context schemas, evidence filtering, candidate retention, selection and writer-source linkage—not LLM reasoning, generated answer quality, final Guard quality or real outbound delivery.
- Safety: no network, credentials, live source read, real customer rows, Google Sheets/CRM/Postgres writes, Qdrant, provider send or LLM calls.
- A001 Answer Core pilot remains 27 nodes, version `c2e6a2af-c0f6-4f98-b77c-634817b46d84`, inactive/unpublished. Main `bale_crm 2` remains 79 nodes, version `29891f5a-6702-43e5-a485-e6567da7a465`, inactive/unpublished and untouched.
- Next gate: when Groq TPD quota is available, run real six-role A001/fa-IR and B002/de-DE smoke turns through Response Guard using these same synthetic contexts. The future-memory Guard still needs fresh end-to-end LLM verification. Do not enable real customer-row reads, persistence or sending.

---

## CRM ADAPTER → ANSWER CORE → PLANNING → WRITER CONTEXT — PASS 2026-11-20

- Final verification run: execution 5296, status success, workflow `t96SgIGIbTQutYC1`, current draft `af8643e1-0b24-488b-b77a-8d302535217b`, 4 nodes, `active=false`, `activeVersionId=null`, all nodes have no credentials.
- The adapter stage passed all 18 CRM Customer Context fixtures with 523/523 assertions. This covers accepted mapping, missing Business_ID/Customer_ID hard rejects, tenant isolation, last-five complete turns, incomplete history, inferred insight vs confirmed fact, missing preference provenance, null/empty/zero/false/unknown value semantics, empty arrays, delivery receipt lifecycle, legacy snapshots, separate Turn_ID/Inbound_Message_ID, mixed-scope rejection, explicit scope binding, Opt_Out, ambiguous header block and missing provenance.
- The exact A001 Answer Core `Build Answer Context` code was executed on 17 accepted synthetic inputs (14 accepted customer fixtures + product-only, service-only and product+service B002 smoke fixtures). All 334/334 assertions passed, including identity/locale, customer profile/facts/preferences/history, opt-out, recent turns, budget and catalog-domain selection. Context sizes: B002 product 4,455 chars; service 4,493; product+service 5,225; all below the 17,000-char Answer Context limit.
- The exact A001 `Build Response Planning Context` and `Build Response Writer Context` code were executed for 3 B002 German-language scenarios using deterministic synthetic mock outputs in place of LLM agent calls. All 46/46 assertions passed. Product selection retained P-B-001 only; Service selection retained S-B-003 only; multi-domain selection retained both. Product fields in Writer Context: Product_ID, Name, Category, Specification, Description, Source_Ref. Service fields: Service_ID, Name, Category, Description, Duration, Availability, Source_Ref. Price/currency/amount, stock and inventory were absent; explicit unavailable status and 90-minute duration survived.
- This run proves the adapter-to-context and context-to-writer-context contracts/filtering only. The agent outputs were mocked; there was no Groq/LLM invocation, so this is not a test of actual LLM reasoning, German answer quality, six-role execution, Guard output or final response generation.
- A prior integration run 5295 exposed a fixture-envelope assertion bug and a case-sensitive expected label; these were corrected. The final run 5296 is green across all three stages.
- Safety remained strict: no network, credentials, live source access, real customer-row reads, Sheets/CRM/Postgres writes, Qdrant, provider/send calls or LLM calls.
- A001 interactive pilot `SOCV6GS0ZXJKUJTj` remains 27 nodes, draft `c2e6a2af-c0f6-4f98-b77c-634817b46d84`, inactive/unpublished, no B002 nodes. Main `bale_crm 2` remains ID `5JoiNHqrA5YFLnYS`, 79 nodes, version `29891f5a-6702-43e5-a485-e6567da7a465`, inactive/unpublished and untouched.
- Next bounded step: verify the latest no-future-memory-promise Guard change end-to-end when Groq TPD permits, then run real (not mocked) B002 German-language Answer Core smoke tests with the same six roles. Do not attach real Customer_State/CRM_Final rows, add persistence, connect live B002 Sheets, activate, publish or send.

---

## B002 CATALOG SMOKE → ANSWER CORE CONTEXT — FINAL SYNTHETIC PASS — 2026-11-20

- Latest standalone CRM Customer Context test workflow: `TEMP - CRM Customer Context Adapter Contract Test (Synthetic / No I-O)`, ID `t96SgIGIbTQutYC1`, draft `227d4b58-e42b-4a50-ab09-40dba4f5db05`, 3 nodes, inactive/unpublished (`active=false`, `activeVersionId=null`), no credentials on any node.
- Latest execution: `5290` (`success`). Adapter stage: 18 fixtures / 523 assertions / 523 PASS / 0 FAIL. Four rejected/blocked fixtures correctly produced no downstream context; 14 accepted/accepted-with-warning fixtures were projected.
- Answer Core projection stage: 16 contexts / 310 assertions / 310 PASS / 0 FAIL. The 16 are the 14 accepted customer-context fixtures plus two explicitly requested B002 catalog smoke contexts.
- B002 product smoke: `B002-PRODUCT-SMOKE-001`, requested domain `product`, business B002, locale `de-DE`; House Blend Coffee maps to canonical Name and Specification (`250g`). Product evidence is present, while price, currency, stock and inventory are omitted.
- B002 service smoke: `B002-SERVICE-SMOKE-001`, requested domain `service`, business B002, locale `de-DE`; Coffee Workshop maps to availability `unavailable` and duration `90 minutes`. Service evidence is present, while price/currency is omitted.
- The exact Code from the A001 pilot's `Build Answer Context` node ran against all 16 synthetic aggregation inputs. It emitted `answer-context/0.1.0` and passed the same `response-context-budget/1.0.0` guard. Serialized contexts range from 3,214 to 4,556 characters.
- Tenant identity is preserved separately from provider user ID: `customer.user_id` remains Platform_User_ID for the existing Answer Core interface, while `customer.context.metadata.identity_scope` carries Business_ID, Customer_ID, Channel, Channel_Account_ID, Platform_User_ID and Identity_Binding_ID together.
- Customer-only fixtures do not trigger product/service retrieval. The two catalog smoke fixtures contain only the domain explicitly requested (product OR service), not both domains.
- Safety for execution 5290: no network, credentials, live source read, real customer row read, Google Sheets/CRM/Postgres write, Qdrant, provider send, or LLM call.
- A001 Answer Core interactive pilot stays 27 nodes at `c2e6a2af-c0f6-4f98-b77c-634817b46d84`, inactive/unpublished and without B002 nodes. Main `bale_crm 2` stays 79 nodes at `29891f5a-6702-43e5-a485-e6567da7a465`, inactive/unpublished and untouched.
- Next gate: after Groq TPD quota is available, run one real model smoke turn for A001/fa-IR and one for B002/de-DE against this approved synthetic context, preserving the six-role Answer Core and Guard. This run does not test the six LLM roles, final future-memory Guard end-to-end, actual B002 source bindings, or any write/send path.

---

## CRM CUSTOMER CONTEXT → ANSWER CORE CONTEXT PROJECTION — FINAL SYNTHETIC PASS — 2026-11-20

- Isolated workflow: TEMP - CRM Customer Context Adapter Contract Test (Synthetic / No I-O), ID `t96SgIGIbTQutYC1`, current draft `666f1e64-6312-4dd2-a3ea-cdfed311ec7c`, 3 nodes, inactive/unpublished; all nodes credential-free.
- Latest execution: `5287` success. Adapter stage: 18 fixtures, 523 assertions, 523 PASS, 0 FAIL. Four rejected/blocked fixtures produce no downstream context; 14 accepted/accepted-with-warning fixtures are projected.
- Integration stage runs the exact Code from the A001 pilot's `Build Answer Context` node after translating the adapter's `Customer_Context` into the established `retrieval-aggregation/1.0.0` input shape. It produced `answer-context/0.1.0` for all 14 accepted fixtures.
- Projection stage: 14 contexts, 266 assertions, 266 PASS, 0 FAIL. Verified business identity/locale, inbound message, customer exists, profile/facts/preferences/current state, purchase/service history, active cases, recent turns, summaries, opt-out, contact preference, metadata, no catalog retrieval from customer context alone, and the exact response-context budget guard.
- A001 contexts remain `fa-IR`; B002 contexts remain `de-DE`. The downstream `customer.user_id` remains Platform_User_ID as required by the existing Answer Core input, while canonical Business_ID, Customer_ID, Channel, Channel_Account_ID, Platform_User_ID and Identity_Binding_ID are grouped under `customer.context.metadata.identity_scope`. This prevents Platform_User_ID from replacing canonical Customer_ID and keeps identity inside the Answer Context's 12-key metadata budget.
- Serialized Answer Context sizes in the latest run: 3,214–4,556 characters; each passed `response-context-budget/1.0.0`.
- The projection has no product/service retrieval requested; Answer Context contains no product/service knowledge merely because customer history references products/services. Product/service evidence remains a separate retrieval path.
- Synthetic-only boundary: embedded workbook fixtures/config; no live Customer_State/CRM_Final reads, no Google Sheets reads/writes, no PostgreSQL/Qdrant, no network, no credentials, no Groq/LLM calls, no provider send, no activation/publication.
- A001 interactive Answer Core pilot remains 27 nodes at `c2e6a2af-c0f6-4f98-b77c-634817b46d84`, inactive/unpublished, with no B002 test nodes. Main `bale_crm 2` remains 79 nodes at `29891f5a-6702-43e5-a485-e6567da7a465`, inactive/unpublished and untouched.
- Next gate: after Groq TPD quota is available, run one fa-IR and one de-DE Answer Core smoke test with the exact synthetic customer contexts and separately bound product/service fixtures; no price claim unless money-unit evidence is verified. The final future-memory Guard still needs a fresh end-to-end LLM run. Do not read real customer rows, enable persistence, or activate the main workflow.

---

## CONFIG-DRIVEN SOURCE MAPPER + FAIL-CLOSED TENANT GATES — 2026-11-20

- The separate B002 harness now uses one reusable mapSourceRecord(row, mapping) function. Its synthetic field_mappings config supplies different source-column names for A001 and B002 but produces the same canonical Product/Service keys. The function rejects missing field mappings; a separate filterByBusinessId rejects a missing Business_ID before filtering.
- The B002 data set includes explicit A001 decoy product/service rows. The mapper returns only B002 catalog entries; A001 and B002 may share Platform_User_ID 777001 but remain separate customer contexts through the full Business_ID + Channel + Channel_Account_ID + Platform_User_ID key.
- Latest test execution 5263 succeeded: 14/14 assertions PASS. This supersedes the earlier 5261 (12/12) and 5262 (13/13) test runs. Added checks cover config-driven mapping across different source headers, missing mapping rejection, missing Business_ID rejection, and mixed-tenant source filtering. Existing checks cover unknown/false status distinctions, 24h lead-time vs duration, money-unit fail-closed behavior, completed/refunded/pending events, last-five complete turns and omission of unverified price/stock/currency from model projection.
- Current isolated test workflow: TEMP - B002 Genericity Contract Test (Synthetic / No I-O), ID t96SgIGIbTQutYC1, draft 08f54c12-6602-4a3e-9dca-5aa033fa6f79, 2 nodes, inactive/unpublished, no credentials. It was created in personal project null? (No folder; personal project Eren work.) No live source connection.
- Current A001 Answer Core pilot: ID SOCV6GS0ZXJKUJTj, draft c2e6a2af-c0f6-4f98-b77c-634817b46d84, 27 nodes, inactive/unpublished, no B002 test nodes. Main bale_crm 2: ID 5JoiNHqrA5YFLnYS, 79 nodes, version 29891f5a-6702-43e5-a485-e6567da7a465, inactive/unpublished, untouched.
- This is a proof-of-pattern with embedded synthetic mappings, not a live Config Engine/field_mappings lookup, Source Binding grant, Resource Resolver, B002 Sheets connection or proof that all 18 Adapter Fixture Pack cases have passed. No live customer reads, network, credentials, Sheets/CRM/Postgres writes, Qdrant, provider/send or LLM calls.

---

## B002 ISOLATED ADAPTER CONTRACT TEST — 2026-11-20

- The A001 Answer Core interactive pilot was restored to its original 27-node graph after the temporary in-graph B002 branch was removed. Current draft c2e6a2af-c0f6-4f98-b77c-634817b46d84, workflow SOCV6GS0ZXJKUJTj, active=false, activeVersionId=null. No B002 nodes or extra Manual Trigger remain in the Answer Core pilot.
- A separate, isolated manual/code-only workflow was created: TEMP - B002 Genericity Contract Test (Synthetic / No I-O), ID t96SgIGIbTQutYC1, draft dde5b720-bf07-414b-bc6d-627c3eaa052e, 2 nodes, inactive/unpublished. It was created in the personal project Eren work; no folder assigned. Neither node has credentials.
- Execution 5261 succeeded. All 12 of 12 deterministic assertions passed. The harness embeds only selected synthetic fixture fields; it does not connect to Google Sheets or any live business/customer source.
- Assertions passed: B002 cafe/de-DE/Berlin/webchat context; canonical Product_Name/Variant_or_Spec mapping; tenant source filtering with explicit A001 decoy product and service rows; unknown stock remains unknown; service unknown differs from unavailable; 45-minute coffee tasting duration; 24-hour cake pre-order is lead time, not service duration; EUR price remains blocked without verified Money Unit evidence; same provider user ID 777001 maps to separate A001/B002 customers by full composite identity; completed/refunded/pending purchases remain distinct; last five complete exchanges are selected and incomplete turn 007 is excluded; model-facing projections omit unverified price, stock and currency.
- Test result reports 4 B002 products, 4 B002 services, 2 identity bindings, 3 purchase events, 7 conversation turns. The source workbook contains 18 adapter fixture definitions, but this harness covers a focused subset only; it does not claim all 18 fixtures were run.
- Explicit test safety output: network=false, credentials=false, live_source_read=false, customer_rows_read=false, Sheets/CRM/Postgres writes=false, Qdrant=false, provider_send=false, llm_calls=false.
- Main bale_crm 2 remains untouched: ID 5JoiNHqrA5YFLnYS, 79 nodes, version 29891f5a-6702-43e5-a485-e6567da7a465, inactive/unpublished.
- Next bounded work: build a reusable config-driven field-mapping function from the approved logical contract without creating source permissions; add focused tests for all mapping edge cases in FX-001..FX-018; when Groq TPD is available, perform two German-language B002 Answer Core smoke tests (product listing and service availability) using the same six roles, still without price display. Keep both new test and A001 pilot inactive; do not enable customer rows or writes.

---

## CUSTOMER-STATE DURABILITY + PRIOR-ITEM RESOLUTION + MEMORY-PROMISE GUARD — 2026-11-20

- Live isolated pilot: `TEMP - Answer Core Interactive Pilot (Read-only / No Send)`, workflow ID `SOCV6GS0ZXJKUJTj`, draft `9265bd32-6dc1-491d-aed9-637f0aa455e5`, 27 nodes, updated `2026-11-20T14:36:25.822Z`, `active:false`, `activeVersionId:null`. No activation/publication. Current form synthetic scenarios: `مشتری جدید (ساختگی)`; `مشتری بازگشتی با خودروی شناخته‌شده (ساختگی)`; `مشتری دارای شکایت باز (ساختگی)`; `اصلاح خودروی قبلی از ۲۰۶ به ۲۰۷ (ساختگی)`; `مشتری بازگشتی با خرید قبلی روغن 10W40 (ساختگی)`; `مشتری بازگشتی با خرید قبلی خارج از فهرست فعلی (ساختگی)`.
- Main `bale_crm 2` remains ID `5JoiNHqrA5YFLnYS`, 79 nodes, version `29891f5a-6702-43e5-a485-e6567da7a465`, inactive/unpublished and untouched.
- Customer State Delta extractor is now `customer-state-delta-proposal/0.1.3`. It only emits candidate proposals; there is still no persistence node, no customer-row read, and no successful customer-state persistence receipt.
- Durable preference rules: one-off product browsing/requested grade cannot be converted into a lasting `preferences.*` value; explicit long-term positive preferences may become candidates; explicit long-term negative preferences (for example, avoid 5W30) may also become candidates when the user clearly asks that the constraint be retained for future conversations. A temporary preference or mere mention remains suppressed.
- Buying-intent rules: a clear, non-negated purchase/booking intention creates a `buying_signals[]` candidate only; negated purchase intent is suppressed. This does not indicate that a purchase, order, payment, booking, or service was completed.
- Memory-only preference input is separated from catalog lookup: an explicit request to remember a preference no longer triggers unsolicited Product retrieval unless the same message also asks to list, compare, recommend, or otherwise inspect products.
- Previous-item references are resolved only against a synthetic/verified prior purchase record and its Product_ID. If no prior purchase is in context, the Guard asks for the name/brand rather than listing all catalog products; if the recorded Product_ID does not exist in the current Product source, the Guard returns unable_to_verify and asks for a source-matchable description.
- Verified runs:
  - 5239 and 5252: explicit new 5W30 request overrides synthetic prior 10W40 filter; Products 1001 and 1006 returned, previous purchase not imposed as a filter.
  - 5241 and 5250: “same as previous” with synthetic prior purchase Product 1004 returns only Product 1004; no repeated customer question.
  - 5243: one-off 5W30 request did not update the stored 10W40 preference; candidate suppressed/no_change.
  - 5244: explicit durable positive preference became a candidate; at that point catalog was also searched. This was later refined by the memory-only parser rule.
  - 5247: explicit, non-negated “قصد خرید دارم” generated a candidate-only `buying_signals[]` entry even though the LLM omitted it; no order/purchase completion was claimed.
  - 5248: “قصد خرید ندارم” generated no buying-intent candidate; answer complete, Guard passed, no_change.
  - 5251: “same previous oil” with known vehicle but no purchase history returned a clarification asking for name/brand; no broad catalog list, Guard passed.
  - 5253: memory-only positive preference request caused no Product/Service domain retrieval; durable preference candidate_ready; answer explicitly limited it to the current conversation; no save/send.
  - 5255: explicit negative durable preference produced candidate `preferences.oil_preference=avoid_5W30`; this run exposed a future-memory promise in the answer despite no write.
  - 5258: synthetic prior Product_ID 9999 absent from current catalog produced unable_to_verify with a request for name/brand; Guard review_required; no false match.
- No-save honesty guard was broadened after 5255 to detect future-memory claims, including wording like `در مکالمات بعدی ... در نظر گرفته خواهد شد`. Current live check: all 9 Code-node scripts compile. The exact persistence-guard code block was executed in an isolated unit harness with a synthetic CRM proposal: a future-memory promise was rewritten to disclose that customer changes are not saved, `answer_status` became `partial`, `customer_state_update` was added to unresolved requests, and Guard became `review_required`; a current-conversation-only statement remained unchanged with Guard passed. This is unit-level verification, NOT an end-to-end run. End-to-end verification is still pending: 5257 was an intermediate-draft syntax failure, and 5259 stopped at Response Strategy because Groq returned a daily TPD rate-limit error before Response Guard ran. Do not call the final guard fully tested until a fresh successful end-to-end execution verifies it.
- 5256/5257 were intermediate-draft errors, not current syntax status. Fresh live syntax check after those changes found all 9 Code nodes parse successfully. 5242 (and earlier 5235/5236) were transient Google Sheets DNS errors; a later retry succeeded.
- Every verified Form projection still reports `crm_state_saved:false` and `message_sent:false`. The pilot only reads the fixed A001 Product (20 rows) and Service (50 rows) tabs, excludes Product Price/Inventory and Service Availability from model context, and uses synthetic customer context only. No Customer_State/CRM_Final rows, Sheets/CRM writes, DDL, Qdrant, external send, Provider/Bale call, activation or deployment occurred.
- Next actions: (1) after Groq model quota is available, rerun the exact 5255 negative-preference input on the latest version and verify the final Guard removes future-memory promises and changes status appropriately; (2) test a neutral positive preference on the same version; (3) continue no-history / history-not-in-current-catalog / explicit-override regressions; (4) inspect the optional brand-question behavior on listing requests before deciding whether to tighten CRM question policy. Keep the workflow inactive and do not cross the C1/real-customer/persistence boundary.

---

## STALE PRIOR-PURCHASE SOURCE MATCH GUARD — 2026-11-20

- Latest interactive pilot draft: `9265bd32-6dc1-491d-aed9-637f0aa455e5`, 27 nodes, inactive/unpublished/no active version. Main `bale_crm 2` remains 79 nodes at `29891f5a-6702-43e5-a485-e6567da7a465`, inactive/unpublished.
- Added synthetic form scenario `مشتری بازگشتی با خرید قبلی خارج از فهرست فعلی (ساختگی)`: prior Product_ID `9999` exists only in synthetic customer history and is deliberately absent from the current Product tab.
- Execution 5256 exposed a syntax error in the new fixture branch (missing assignment terminator) before Guard; this was fixed.
- Execution 5258 — after the syntax fix: Product/Service source tabs read; exact previous Product_ID 9999 returned no current catalog record; final Guard answered `unable_to_verify`, `review_required`, unresolved `previous_oil_reference`, no replacement product suggested; persistence=false and message_sent=false.
- This completes the synthetic reference coverage: no prior purchase → clarification (5249); exact prior purchase in current catalog → one exact product (5250); explicit new grade overrides old purchase → new requested products (5252); stale prior purchase ID missing from current catalog → unable_to_verify (5258).
- Transaction adapter design is documented in `PHASE1_ANSWER_CORE_CUSTOMER_STATE_COMMIT_ADAPTER_DESIGN_2026-11-20_FA.md` (design only, no DDL/writes). Canonical identity, isolated write permission, least-privilege role and transactional release gates remain unresolved.
- No Sheets/CRM/PostgreSQL writes, real customer reads, DDL/roles/grants, Qdrant, Provider/Bale calls, activation, publication or deployment occurred.

---

## CUSTOMER STATE COMMIT ADAPTER DESIGN PREPARED — 2026-11-20

- Design-only artifact: `PHASE1_ANSWER_CORE_CUSTOMER_STATE_COMMIT_ADAPTER_DESIGN_2026-11-20_FA.md`. It maps the existing Candidate contract to the proposed atomic PostgreSQL `commit_customer_state_delta` boundary: trusted identity/event binding, payload-hash replay, state_version CAS, append-only delta journal, conflict/replay outcomes and commit receipt.
- This is not DDL or write authorization. No SQL/schema/table/function/role/grant/Postgres node write was created or executed. No real Customer_State/CRM_Final read, Sheets write, Qdrant, provider or message send occurred.
- Candidate remains `persisted=false`; trusted Business/Channel/Account/Customer identity, provider event idempotency, canonical Customer_ID, least-privilege runtime role and isolated write authorization remain gates. Conversation `row_version`/lease generation are not customer `state_version`.
- Latest readback of interactive pilot `SOCV6GS0ZXJKUJTj`: 27 nodes, draft `9265bd32-6dc1-491d-aed9-637f0aa455e5`, inactive/unpublished/no active version. Main `bale_crm 2` remains 79 nodes, version `29891f5a-6702-43e5-a485-e6567da7a465`, inactive/unpublished/untouched.
- Next: use the new design artifact for technical review and continue only synthetic/read-only regression; do not implement DDL or persistence until the documented gates are met.

---

## SAME-ITEM REFERENCE CLARIFICATION GUARD — 2026-11-20

- Current pilot: `TEMP - Answer Core Interactive Pilot (Read-only / No Send)`, ID `SOCV6GS0ZXJKUJTj`, 27 nodes, current draft `9265bd32-6dc1-491d-aed9-637f0aa455e5`, inactive/unpublished. Main `bale_crm 2` unchanged: 79 nodes, `29891f5a-6702-43e5-a485-e6567da7a465`, inactive/unpublished.
- Red regression execution 5246: returning synthetic customer had a known Peugeot 206 but no prior oil purchase. Message “show me the same previous oil” was incorrectly interpreted as a request to list all oils. Root cause: CRM/Strategy treated a referential request as a broad catalog query despite absent purchase history.
- Deterministic fix: for a prior-item reference with no verified prior Product_ID and no explicit new grade/replacement, the fixture suppresses broad Product intent and the final Guard returns one clarification question. A recorded ID must resolve to a current Product source row; otherwise Guard returns unable_to_verify instead of suggesting the full catalog.
- Execution 5249 — no prior purchase: product records were not passed to the model; CRM asked which previous oil; final answer asked for the name/brand, status `clarification_required`, Guard passed, unresolved `previous_oil_reference`; no unsupported catalog list.
- Execution 5250 — verified prior purchase: only Product 1004 was returned; CRM recognized history and `ask_now=null`; answer complete, Guard passed; no persistence. A potential repeat-purchase signal was suppressed because the message requested a recommendation, not an explicit purchase/booking transaction.
- Execution 5252 — explicit new choice with old 10W40 purchase history: Product IDs 1001/1006 returned for 5W30; previous Product_ID filter disabled. The CRM asked only whether a specific 5W30 brand was preferred. The one-time requested grade was not saved as a permanent preference; Delta no_change.
- Earlier Stage 3 controls still stand: 5231/5241 same-item reference → Product 1004; 5239 explicit 5W30 → Product IDs 1001/1006; 5235/5236 were transient `EAI_AGAIN sheets.googleapis.com` transport failures, superseded by successful 5239.
- Across the form tests, `crm_state_saved=false` and `message_sent=false` remain explicit. No Sheet/CRM/PostgreSQL writes, DDL, Qdrant, Provider/Bale calls, activation, publication or deployment occurred.
- PostgreSQL state persistence remains design-only and blocked on trusted identity/canonical Customer_ID, approved isolated write authorization and least-privilege runtime role. Preserve separate `conversation_state.row_version`, `lease_generation`, and `customer_state.state_version`.
- Next safe work: continue bounded synthetic multi-turn regression coverage and prepare the transaction/persistence design review only; no customer-row reads or writes from this pilot.

---

## MULTI-TURN PRIOR PURCHASE + EXPLICIT OVERRIDE REGRESSION — 2026-11-20

- Current interactive pilot: `TEMP - Answer Core Interactive Pilot (Read-only / No Send)`, ID `SOCV6GS0ZXJKUJTj`, 27 nodes, current draft `9265bd32-6dc1-491d-aed9-637f0aa455e5`, inactive/unpublished. Main `bale_crm 2` remains 79 nodes, version `29891f5a-6702-43e5-a485-e6567da7a465`, inactive/unpublished/untouched.
- New selectable synthetic customer scenario: `مشتری بازگشتی با خرید قبلی روغن 10W40 (ساختگی)`. It seeds two prior turns plus a synthetic purchase history for Product 1004 (Castrol, 10W40, Peugeot 206). No real Customer_State/CRM_Final rows are read.
- Vehicle alias matcher normalizes `Peugeot 206` and `پژو 206`, so the synthetic history resolves against the actual fixed Product source label.
- Execution 5231 — same-as-before request after the prior-purchase context was seeded: only Product 1004 returned; CRM identified vehicle/grade/brand/last purchase as already known; `ask_now=null`; answer complete; Guard passed; CRM delta only a candidate (`buying_signals[]` repeat_purchase_1004); persistence=false.
- Execution 5232 was a red regression before the explicit-override fix: an explicit request for 5W30 was incorrectly intersected with previous Product 1004 (10W40) and returned empty. The rule was changed so a prior-product ID is applied only when the user refers to the previous item and has not supplied a new explicit viscosity.
- Executions 5235 and 5236 hit a transient DNS error `EAI_AGAIN sheets.googleapis.com` in the Product read node; these are source-transport failures and do not count as logic regressions.
- Execution 5239 — after the fix and successful Sheet read: explicit new 5W30 request with 10W40 prior history returned Product IDs 1001 and 1006; `previous_product_reference_used=false`; the old preference remained available as prior context but was not imposed as a filter; answer complete, Guard passed, CRM delta no_change, persistence=false.
- Execution 5241 — repeated same-as-before request after the final code change: only Product 1004 returned; no repeated question (`ask_now=null`); answer complete; Guard passed; CRM delta no_change; persistence=false.
- In all runs the Form response explicitly reports `crm_state_saved=false` and `message_sent=false`. No Sheet/CRM/database writes, Qdrant operations, provider calls, deployment, activation or publication occurred.
- Customer-state transaction remains design-only: canonical Customer_ID and trusted inbound identity still unresolved; a dedicated state projection + append-only event/delta journal, state_version CAS, idempotency/payload-hash replay and commit receipt are required. Do not confuse coordinator row_version/lease_generation with customer state_version. No database schema/table/function or synthetic persistence write is authorized by this pilot.
- Latest post-test n8n readback at 2026-11-20 14:20:54 confirms pilot draft `da04138f-ef63-45e0-ae79-67a0c40acd48`, 27 nodes, inactive, no active version; main `bale_crm 2` remains 79 nodes at `29891f5a-6702-43e5-a485-e6567da7a465`, inactive/unpublished.
- Next: continue synthetic multi-turn regression coverage (clarification when prior item is absent; same item; explicit change; conflict/correction; complaint suppression), then refine the transaction design using the existing PostgreSQL boundary docs without applying DDL or performing writes.

---

## INTERACTIVE ANSWER CORE PILOT — FORM INPUT + SYNTHETIC CRM CONTEXT — 2026-11-20

- Owner architecture: each Business uses its own Google account/data space; onboarding staff choose exact workbook/tabs; bind a fixed credential to that Business workflow; keep immutable Business_ID. No fuzzy runtime source discovery or arbitrary dynamic credential selection.
- Current isolated pilot: `TEMP - Answer Core Interactive Pilot (Read-only / No Send)`, workflow ID `SOCV6GS0ZXJKUJTj`, 27 nodes, current draft `11405eea-ec61-4bba-95d4-a5a9e13325d2`, inactive and unpublished. It has a Manual Trigger for synthetic regression and a Form Trigger `Pilot Message Form` with a required customer-message textarea and a synthetic customer-scenario dropdown.
- The Form path reads only the fixed A001 Product (20 rows) and Services (50 rows) tabs, through the already-connected static Google Sheets credential. It projects allowlisted non-price fields before model analysis. Product Price/Inventory and Service Availability are excluded. It reads no real Customer_State/CRM_Final rows.
- Synthetic customer scenarios: new customer; returning customer with known Peugeot 206; open synthetic complaint; correction conflict from stored Peugeot 206 to proposed Peugeot 207. Customer profiles/case examples are explicitly synthetic and never treated as real order/customer records.
- 5216 additionally confirms that a known synthetic vehicle fact (Peugeot 206) is recognized by CRM Question Prioritizer as already known, with `ask_now=null`; the system does not ask the customer to repeat that fact.
- Verified form runs: 5218 complaint safe refusal (no false follow-up claim; unable_to_verify); 5220 service-only lookup (service domain only; engine oil service rows 2001/2002; 30-minute answer; Guard PASS); 5221 Product 10W40 (only Product 1004; Guard PASS; clean final form response); 5222 missing price/inventory (partial, both unresolved; no fabricated values); 5224 conflicting vehicle correction (candidate review_required, no persistence); 5226 combined Product+Service (Products 1001/1006 + Service 2001; complete, Guard PASS); 5227 explicit vehicle fact extraction (candidate_ready, Persian digit quote validated, no persistence).
- Main positive combined answer: two registered Peugeot 206 5W30 options and 30-minute engine-oil service. Dynamic form input is used; the previous fixed question is no longer used in the connected path.
- CRM delta is candidate-only. The tested form output explicitly reports `crm_state_saved=false` and `message_sent=false`. No sheet writes, real customer-row reads, database/DDL/permission changes, Qdrant operations, Provider/Bale calls, live send/receive or deployment occurred.
- C1 boundary remains: this is only the owner-directed, exact-tab, fixed-credential, read-only A001 catalog pilot. It does not change Crosswalk flags or authorize C1 registry DDL/real rows, a general Source Reader/Scheduler, real Customer_State reads, or CRM persistence.
- Main `bale_crm 2` (ID `5JoiNHqrA5YFLnYS`) remains 79 nodes, version `29891f5a-6702-43e5-a485-e6567da7a465`, inactive/unpublished/untouched.
- Report: `PHASE1_CONNECTED_ANSWER_CORE_SHEETS_PILOT_REPORT_2026-11-20_FA.md`.
- Next safe work: improve the form's reusable regression coverage and simulated multi-turn customer-state handling; keep actual customer-row access and transactional persistence outside this pilot until their explicit source/transaction boundaries are ready.

---

## CONNECTED ANSWER CORE SHEETS PILOT — OWNER MODEL RECORDED / READ-ONLY PASS — 2026-11-20

- Owner architecture decision: each Business has a separate Google account and data space; exact workbook/tabs are selected by our team at initial onboarding; use fixed static credential and business-specific workflow; generate display names from company metadata if helpful, but keep immutable Business_ID as internal identity. Do not add runtime fuzzy resource discovery or arbitrary dynamic Credential selection.
- Isolated pilot `TEMP - Answer Core Pilot (Read-only Sheets / No Send)` (ID `SOCV6GS0ZXJKUJTj`) is 25 nodes, one Manual Trigger, inactive/unpublished. Current draft: `bf72b82a-c332-4413-adbd-47fa8f32d62b`.
- Successful connected baseline execution 5214: read-only Product=20 rows and Services=50 rows; exact match=2 products (1001,1006) + 1 service (2001); Response Strategy/Writer complete; Guard=passed; no unresolved requests. Price, Inventory and Availability were excluded from model context; Customer_State/CRM rows were not read.
- Negative missing-attribute execution 5210: price, stock and service availability returned `unable_to_verify`, Guard `review_required`, no unsupported claims.
- Report: PHASE1_CONNECTED_ANSWER_CORE_SHEETS_PILOT_REPORT_2026-11-20_FA.md.
- Scope of the live-source exception: this is only the owner-directed, exact-tab, fixed-credential, read-only A001 pilot. It does NOT change Crosswalk Read/Write flags or authorize C1 registry DDL/rows, normal Source Reader/Scheduler, customer/price/inventory reads, Qdrant, or main workflow activation. No Sheet write, DB write, Qdrant operation, Provider/Bale call, send/receive or deployment occurred.
- Main `bale_crm 2` (5JoiNHqrA5YFLnYS) remains 79 nodes, version `29891f5a-6702-43e5-a485-e6567da7a465`, inactive/unpublished/unchanged.
- Next safe step: replace the hard-coded pilot message with a user-editable test input; continue with synthetic customer context and bounded read-only integration before considering any customer-row read or persistence.

---

## PACKAGE D STATIC IMPLEMENTATION SLICE PREPARED — C1 EVIDENCE GATE OPEN — 2026-11-20

- C1 preflight: PHASE1_PACKAGE_C1_SOURCE_BINDING_PREFLIGHT_GATE_AUDIT_2026-11-20_FA.md. No exact source-owner manifest or explicit read permission is currently available in the reviewed evidence; Crosswalk flags remain false. Do not create C1 DDL/rows or attempt source I/O before that gate.
- Package D implementation slice: PHASE1_PACKAGE_D_MONEY_UNIT_EVIDENCE_GUARD_IMPLEMENTATION_SLICE_V1_2026-11-20_FA.md. Existing MU-01…28, CG-01…12 and CE-01…08 are 48/48 reference PASS and are reused.
- D integration gap: current M007 Evidence verifies the exact Config Money Unit Profile hash but Source_Binding_ID is not yet a same-Business FK; unit_definition_id submitted to the API is not independently checked against the JSON profile member. Post-C1 additive D migration must bind those values to the verified C1 Binding and exact effective/freshness scope before real price use.
- No live source/Sheet/customer/price data read, no permission changes, no Source Binding, credentials, Reader, Qdrant, Provider or workflow activity.

---


---

## C1 SOURCE BINDING PREFLIGHT — SOURCE READ GATE OPEN — 2026-11-20

- Preflight report: PHASE1_PACKAGE_C1_SOURCE_BINDING_PREFLIGHT_GATE_AUDIT_2026-11-20_FA.md.
- The available Crosswalk review (2026-11-17) has 20 Business_Config_Master mappings, all Read_Allowed=FALSE and Write_Allowed=FALSE. The previous 148-row audit also showed all permissions false. MAPPED is only a proposed schema mapping.
- Historic Product (20 rows) and Service (50 rows) audits are not fresh source permission or ownership proof; neither tab had Business_ID. Config data_sources remain logical aliases only.
- C1 physical Registry DDL/real Connection/Binding creation and all source I/O remain gated on an exact approved source-owner manifest plus explicit read-only permission. Start states after that gate remain disabled / PENDING_VERIFICATION, then operator-verified; no normal Reader/LLM path by default.
- C1 engineering defaults are prepared: Business-scoped Connection, domain-scoped Binding, composite tenant FK, fixed static credential boundary, exact field/filter allowlist, read-only snapshot mode and separated Verifier/Scheduler/Reader capabilities.
- Package D reuses the existing 48/48 synthetic MU/CG/CE reference decisions. Its price evidence must be linked to the exact C1 Binding (FK/scope/effective period) before any real profile/evidence/price use.
- Until the source gate is approved, only static design and synthetic tests may proceed. No C1 schema/rows, live Sheet/source reads, credentials, Crosswalk permission change, Qdrant or source worker are created/enabled.
- Package B PR #6 merge: b3f09a09f09388f178a3188ce7a59f9afb3a7c54; CI run 44734364718 all jobs PASS. bale_crm 2 remains inactive/unpublished/unchanged; Phase 4 paused.

---


---

## PACKAGE B CONFIG ENGINE — SYNTHETIC POSTGRESQL CI PASS — 2026-11-20

- PR #6 merged to main: \`b3f09a09f09388f178a3188ce7a59f9afb3a7c54\`.
- GitHub Actions [run 44734364718](https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/actions/runs/44734364718) all three jobs PASS.
- PostgreSQL 17.11 applied Migrations 001–008; rollback-only Config lifecycle/evidence/pinning Smoke, expanded 21-class Retention matrix, full reverse rollback 008→001 and clean-schema assertion passed.
- Two-session concurrency: same draft request created one Revision/one audit event; competing activations produced exactly one \`activated\` and one \`version_conflict\`. Existing identity/ingress/outbox, provider ordering and M005 lifecycle concurrency suites passed.
- Windows PowerShell 5.1 syntax parse/checksum and PowerShell 7 checksum passed. Report: \`PHASE1_PACKAGE_B_CONFIG_ENGINE_POSTGRESQL_CI_VALIDATION_REPORT_2026-11-20_FA.md\`.
- Package B is infrastructure-only and synthetic. No real Config was activated, no real Source Binding/Money Unit evidence was created, no Sheet/Qdrant/provider/credential/grant was accessed, and no production database/workflow was changed.
- Next: Package C1 disabled/PENDING_VERIFICATION Source Connection/Binding foundation with synthetic tests. Then D Money Unit/Evidence/Guard; actual Config activation remains gated on exact C1/D evidence. C2 and Answer Core integration follow later.
- Physical Package B Migration \`006_phase1_business_config_revision_engine\` is not the deferred polling-safe-ack M006 design. Polling remains deferred.
- Main \`bale_crm 2\` remains inactive/unpublished/unchanged; Phase 4 remains paused. No local Docker rehearsal or live \`crm_state\` evidence is claimed.

---



---

## M005 RETENTION CLASS MATRIX CI PASS — 2026-11-20

- PR #5 merged: `e69d0241a16c5939222c4a75aea0688239163da9`.
- CI run [44721655340](https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/actions/runs/44721655340), run #61: all 3 jobs PASS.
- All 17 active Business purge classes and the separate Platform governance class (18 total) are covered by the rollback-only `005_phase1_retention_purge_class_matrix_smoke.sql` in both PostgreSQL jobs. Redaction fields, preserved identifiers/scope/idempotency/provider/status/hash/audit metadata, unresolved/unknown records and a pending review receipt are checked.
- Current normalized M005 SHA-256: `606720a46107644d3cb83bed92d8848993452e0a7ecc6c3e826b6b6ccf1e6d0a`. This is confirmed by Linux CI and Windows PowerShell 5.1/7. The prior `7df523...` hash is retained in the PR #4 historical report for the earlier migration revision.
- Report: `PHASE1_M005_RETENTION_REDACTION_CLASS_MATRIX_CI_REPORT_2026-11-20_FA.md`.
- M005 is CI-verified only; no local Docker rehearsal was run because Remote Desktop Commander was disconnected. M005 has not been applied to live `crm_state`.
- Next: review/implement Package B Config Engine additively on an isolated branch. Planned dependency order remains Package B → C1 disabled/pending Source Binding → D Money Unit/Evidence/Guard → B Config activation after gates → C2 Resolver/Source Sync/Qdrant → separate durable webhook Answer Core integration.
- M001–M004/004a remain unchanged; the legacy polling migration remains excluded and M006 deferred. Phase 4 stays paused; `bale_crm 2` remains inactive/unpublished/unchanged.

---

## M005 V1 IMPLEMENTATION SLICE — 2026-11-20

- Focused contract for next implementation: `PHASE1_M005_V1_RETENTION_LIFECYCLE_IMPLEMENTATION_SLICE_V1_2026-11-20_FA.md`.
- Active V1 classes are limited to currently needed Phase 1 lifecycle, inbound/provider payloads and conflicts, response/outbox/receipt, customer state deltas, identity/provider operation audit and coordinator/purge audit. Config/source/Qdrant/intake/poll classes remain inactive until those features exist.
- Every retained Business row must get a trigger-assigned `retention_policy_id` + fixed class and composite same-Business/same-class FK. No caller-supplied class/policy/timestamp.
- M005 must contain the Business/Platform namespaces, bootstrap, lifecycle event ledger, hold operations and bounded redaction. M006 deferred.
- No M005 SQL has yet been authored/applied; this is the design slice for the next feature-branch implementation.

---
## 004a POSTGRESQL 17.11 CI VALIDATION — 2026-11-20

- Enhanced rollback-only Business Registry smoke fixture merged via PR #3; only `database/tests/004a_business_registry_smoke.sql` changed.
- GitHub Actions run `44708193528` (run #48) completed SUCCESS: `postgres-17-sandbox`, `postgres-17-identity-concurrency`, and `windows-powershell-preflight` all PASS.
- Proved exact TEXT semantics: A001 preserved; A001 ≠ a001; 001 ≠ 1; leading/trailing whitespace rejected; exact duplicate rejected.
- PostgreSQL 17.11 sandbox applied 001–004a, ran smoke, rolled back 004a→001 and verified clean schemas. Concurrency job also passed the two-session identity/ingress/outbox and provider-update ordering harnesses. Windows PowerShell 5.1 parse + checksum and PowerShell 7 checksum passed.
- Report: `PHASE1_004A_BUSINESS_REGISTRY_POSTGRESQL_CI_VALIDATION_REPORT_2026-11-20_FA.md`.
- This is GitHub-hosted ephemeral CI evidence, not local Docker rehearsal and not live `crm_state` evidence. No live DB, workflow, Sheet, Qdrant, provider, credential, deployment or production data changed.
- M006 polling safe-ack is deferred from initial webhook V1; preserve design for later polling release. Current core next step is M005.

---
## ENGINEERING DEFAULTS SELECTED — 2026-11-20

- Owner instruction: routine architecture/technical choices are to be selected by engineering using the simplest effective V1 that respects structural constraints; do not return A1–A6 as a form for the owner to fill.
- Canonical decisions: `PHASE1_PHASE4_ENGINEERING_DEFAULTS_AND_SIMPLIFICATION_DECISIONS_V1_2026-11-20_FA.md`.
- A1: immutable exact TEXT; preserve trusted legacy IDs; new IDs use PostgreSQL UUID v4 canonical text.
- A2/A3: five lifecycle states; `GRACEFUL_DRAIN`; no extra lifecycle or dual-approval subsystem in V1.
- A4: 90-day terminal content, 30-day resolved diagnostics, 365-day audit metadata; current customer state has explicit erasure rather than generic TTL; durable intake answer/decision snapshots OFF; hold/fail-closed semantics retained. These are engineering defaults, not legal certification.
- A5: `004a_business_registry` exists in SQL, guarded rollback, checksum and explicit Apply/Rollback manifests. M005/M006 follow it; legacy `005_phase1_provider_update_poll_state.sql` remains unchanged and excluded.
- A6: reuse `crm_owner`, `crm_migrator`, `crm_runtime`; add one restricted Control Plane admin capability plus separate exact poll and purge worker capabilities; no direct runtime table DML/DDL or broad grants.
- Documentation only: no SQL, database, live data, workflow, credential, grant, Sheet, Qdrant, provider, deployment or activation change was made by this update.

---
## LATEST CRM DELTA VALIDATOR REGRESSION — 2026-11-20

- Synthetic-only invalid path 5173 and invalid quote 5174 were rejected; duplicate proposal 5175 was deduped; restored baseline 5176 passed with Guard=passed and Delta=no_change.
- Final pilot draft re-read: `60dc2283-3060-4215-bad3-f8fa330b52da`, 20 nodes, 5 groups, Manual-only, inactive/unpublished, fixture selector baseline. No Sheet/DB/Qdrant/HTTP/Webhook/Execute Workflow/provider/send nodes.
- Main `bale_crm 2` re-read: 79 nodes, version `29891f5a-6702-43e5-a485-e6567da7a465`, inactive/unpublished and unchanged.
- This completes the currently planned bounded synthetic CRM Delta validator slice. Contract remains candidate-only; no persistence or live Customer State integration.

## MANDATORY CROSS-CHAT INSTRUCTION — 2026-11-20

The project owner requires every assistant response in every project chat to end with exactly one of `[STATUS: CONTINUE]`, `[STATUS: USER_DECISION]`, or `[STATUS: GEMINI_TASK]` on the final line. New chats and handoffs must read `CHAT_RESPONSE_STATUS_PROTOCOL.md` first, then `SESSION_COORDINATION.md`, `NEXT_ACTION.md` and this file. Full rules: `CHAT_RESPONSE_STATUS_PROTOCOL.md`.

## FINAL LIVE STATE VERIFICATION — CRM Delta pilot — 2026-11-20

- Final isolated pilot version: `5dc9e8fd-79af-49d8-8f3d-c6377fc12455`; 20 nodes / 5 groups, Manual-only, inactive/unpublished; synthetic fixture restored to Product + Service baseline.
- Same-value no-op case 5171 passed; misconfigured execution 5170 was excluded. Final baseline 5172 passed; Guard=passed, Delta=no_change, and candidate now includes inbound idempotency reference.
- No persistence or live connectors; no changes to main workflow. Final `bale_crm 2` read remains 79 nodes/version `29891f5a-6702-43e5-a485-e6567da7a465`, inactive/unpublished.
- Full report: `PHASE1_ANSWER_CORE_SYNTHETIC_CRM_DELTA_PILOT_REPORT_2026-11-20_FA.md`.

## LATEST LIVE IMPLEMENTATION ADDENDUM — synthetic Answer Core + CRM Delta — 2026-11-20

- The separate `TEMP - Answer Core Pilot (Synthetic / No Send)` workflow is now 20 nodes / 5 groups, current draft `ac210e08-175a-4305-a2a7-9bee28187b08`, Manual Trigger only, inactive/unpublished.
- New post-Guard Code node `Build CRM State Delta Candidate` creates a synthetic candidate envelope (contract `customer-state-delta-candidate/0.1.0`) and includes a recent-turn candidate with the final guarded answer.
- The candidate validator requires an allowlisted path, explicit customer_reported provenance, certainty=explicit and an exact evidence quote found in the current inbound message. It marks existing-value conflicts review_required, avoids silent overwrite, and suppresses duplicate/same-value updates. It emits no database/Sheet write.
- Synthetic cases: 5162 vehicle and preference proposals passed validation; 5163 reported delivery-delay complaint passed without confirming delivery/order truth; 5164 buying signal passed without purchase/order/payment; 5165 conflicting existing vehicle value routed to review_required; 5167 opt-out corrected (no permission delta; unable_to_verify/review_required); 5168 greeting/no_change; 5169 final baseline answer complete/Guard passed/Delta no_change. 5166 is retained in the report as an initial FAIL that led to the opt-out fix, not as a passing test.
- 5159 was the first baseline candidate-builder execution. Full matrix and caveats are in `PHASE1_ANSWER_CORE_SYNTHETIC_CRM_DELTA_PILOT_REPORT_2026-11-20_FA.md`.
- Current pilot fixture restored to the fictional Product + Service baseline.
- No live Sheet/customer/price/source reads, no DB or Qdrant operations, no credentials/permissions/Docker/deployment changes, no provider/receiver/sender, and no persistence.
- Groq was called for model inference with only synthetic fixtures. No real business/customer data was sent.
- Main `bale_crm 2` re-read after edits: 79 nodes, version `29891f5a-6702-43e5-a485-e6567da7a465`, inactive/unpublished and unchanged. Phase 4 remains paused.

## LIVE IMPLEMENTATION ADDENDUM — synthetic Answer Core pilot — 2026-11-20

- Created a separate n8n workflow `TEMP - Answer Core Pilot (Synthetic / No Send)` (ID `SOCV6GS0ZXJKUJTj`), 19 nodes, 4 canvas groups, manual-only, current draft `40ea54f6-33a7-4219-aac9-48ca95c5ef37`, inactive and unpublished.
- Reuses six roles: Customer State, CRM Questions, Product Evidence, Service Evidence, Response Strategy and Response Writer, plus deterministic context builders, analysis merge and Response Guard. Six separate role-specific Groq credential IDs are present.
- No Sheets, PostgreSQL, Qdrant, HTTP Request, Webhook, Execute Workflow, Data Table, provider or message-sender nodes. External network egress during tests was Groq model inference only, with wholly synthetic fixture inputs.
- Synthetic test matrix: baseline 5158 PASS; greeting 5150 PASS; open complaint/factual price 5151 PASS with sales suppression; missing Price/Inventory 5149 unable_to_verify/no unsupported claims; empty product result 5140/5142 no false out-of-stock; partial Product coverage 5152 partial + disclosure; Service duration/Availability missing 5154 canonical unresolved `service_availability`; price conflict 5155 partial/unresolved + `requested_field_conflict_preserved`. See `PHASE1_ANSWER_CORE_SYNTHETIC_PILOT_REPORT_2026-11-20_FA.md`.
- Final fixture is restored to the base synthetic Product/Service case. This pilot is a bounded test bench, NOT a live business deployment or channel-connected pilot.
- Main `bale_crm 2` re-read in this session: 79 nodes, draft `29891f5a-6702-43e5-a485-e6567da7a465`, `active=false`, `activeVersionId=null`; no edits or executions. Phase 4 remains paused.
- No live Sheet/source/customer/price read, DB/SQL/migration/role/grant change, Qdrant mutation, Provider/Bale call, Docker/deployment/permission change, or credential-secret read occurred. Six Groq requests with synthetic test data did occur.
- Physical Package A/B/C/D and live integration remain blocked by the explicit approval/evidence items in `PHASE1_PHASE4_PLATFORM_OWNER_RELEASE_DECISION_PACKET_V1_2026-11-19.md`; recommendations are not approvals.

## LIVE n8n STATUS REVALIDATION — 2026-11-19

Read-only n8n MCP refresh after the earlier timeout:
- Main `bale_crm 2` (5JoiNHqrA5YFLnYS): `active=false`, `activeVersionId=null`, current draft version `29891f5a-6702-43e5-a485-e6567da7a465`, 79 nodes, last saved 2026-11-08T22:21:06.086Z. This confirms the inactive/unpublished status again; no workflow edit or execution occurred.
- Shared Runtime Conformance Harness (OUxUYccgfxxBjqyf): `active=false`, `activeVersionId=null`, current version `e6756e84-1124-492c-ba89-72006013e26b`, exactly 3 nodes (Manual Trigger → Synthetic Fixture Selector → Validate Shared Contract Fixture), last saved 2026-11-19T03:03:00.532Z. No credentials or external-I/O nodes were present in the reported graph.
- The main workflow's Bale Webhook still uses immediate response mode ("Workflow got started."); this remains unsuitable as evidence of durable commit-before-ack ingress. No endpoint was called.
- This was a metadata/graph read only. No execution, activation, publication, workflow mutation, Sheet/DB/Qdrant/provider/Docker/credential/permission operation occurred.
- This refresh supersedes only the prior statement that the final live n8n read timed out. It does not close any integration blocker or authorize physical release.

## FINAL HANDOFF REPORT — 2026-11-19

Persian completion and handoff report: [PHASE1_PHASE4_COMPLETION_AND_HANDOFF_REPORT_2026-11-19_FA.md](PHASE1_PHASE4_COMPLETION_AND_HANDOFF_REPORT_2026-11-19_FA.md). This is the concise final summary of Packages A/B/C/D, corrected implementation sequence, accepted synthetic evidence, unresolved blockers and non-actions.

## CURRENT STATE ADDENDUM — Package D evidence-hash ordering finalized — 2026-11-19

- Package D evidence/Config hash ordering corrected: Operator Evidence binds Business_ID + Config_Version + Revision_ID + Source_Binding/source schema + independent Money Unit Profile hash; its evidence_ref is then stored in the Config draft; final Config Snapshot_Hash is computed afterwards and approved. No self-referential hash is required. See the final Package D baseline/plan and PHASE1_PHASE4_CROSS_PACKAGE_STATIC_CONSISTENCY_REVIEW_2026-11-19.md.

# CURRENT STATE ADDENDUM — Package D Money Unit and cross-package consistency review — 2026-11-19

- Package D canonical baseline created: PHASE1_PHASE4_MONEY_UNIT_PROFILE_PRICE_EVIDENCE_AND_GUARD_CANONICAL_BASELINE_V1_2026-11-19.md. It consolidates DEC-24/25 source authority, money-unit/v1 candidate profile, operator verification evidence, decimal-safe Price Evidence Adapter and price-aware final Guard. No currency-only registry is proposed.
- Package D physical release plan created: docs/superpowers/plans/2026-11-19-money-unit-profile-price-evidence-guard-release-plan.md. Task 0 remains gated by fresh live Data_Dictionary token/row evidence, exact inventory/price source and read permission, Source Binding, trusted operator verifier, Config CAS/M005 and Guard approvals.
- Cross-package dependency corrected: Package B Config Engine schema/ledger/CAS can be built and synthetically tested without real activation; Package C1 may create a Source Binding in PENDING_VERIFICATION/disabled state using an approved restricted operator-verifier path; Package D verifies source/profile/evidence/adapter/Guard; only then can Package B activate a real Config revision with required Price_Currency_Unit; Package C2 Source Sync/runtime resolver follows only after active Config and Binding gates.
- Package A Registry/M005 lifecycle write boundary corrected: the Registry prerequisite establishes identity roots/FKs only. It must not emit retained Business lifecycle events or enable normal transitions before M005 creates the lifecycle event ledger and exact business_lifecycle_audit assignment. First operational Business bootstrap waits for Platform + Business retention policies and commits registry row/policies/audit/initial event atomically.
- Package C1/C2 distinction recorded: PENDING_VERIFICATION/disabled binding never authorizes normal customer resolver, Source Reader, LLM or Qdrant. If the restricted operator verification path is not approved, Binding remains pending; no normal Reader bypass.
- Integrated roadmap and owner decision packet now include Package D and the corrected A/B/C1/D/B-activation/C2 sequence.
- Static review report: PHASE1_PHASE4_CROSS_PACKAGE_STATIC_CONSISTENCY_REVIEW_2026-11-19.md. It read back all 11 package/roadmap/decision documents, checked source-artifact references and recorded consistency assertions, corrected ordering hazards, remaining blockers and non-actions.
- Remaining key blockers: Google Sheets metadata revalidation still last failed EAI_AGAIN; Business_ID import manifest/issuer; M005 policy values/Platform bootstrap/roles/migration ID; Config Status enum/source cutover/JSON Schemas; A001 source ownership/principal/credential; Price_Currency_Unit exact metadata tokens and verified price source; live Qdrant candidate/current collection audit; main Gateway/Customer_State/Outbox gaps.
- Existing synthetic evidence remains unchanged: Shared Runtime Conformance Harness 12/12; V3 intake 38/38; money-unit references 48/48. These are synthetic reference results, not live integrations.
- Main bale_crm 2 remains unchanged/inactive/unpublished by all actions in this documentation pass; Phase 4 remains paused. T-086 and extractor harnesses untouched.
- No SQL/DDL, DB data/schema/role/grant, live Sheet/source/customer/price row, Source Binding/Reader credential, Qdrant, workflow execution/change/activation, provider, Docker or deployment mutation occurred. Final live n8n status read timed out; the last successful read still showed main bale_crm 2 inactive/unpublished.
- Completion classification: Packages A/B/C/D logical design and gated physical plans are complete and internally reconciled. Physical implementation and live integration remain NOT COMPLETE / NOT AUTHORIZED until Task 0 gates and owner decisions pass.

# CURRENT STATE ADDENDUM — Phase 1 / Phase 4 shared implementation packages consolidated — 2026-11-19

- User asked to continue the shared architecture work without step-by-step management, then report the problems only after completion. Phase 4 remains paused; no Phase 4 agent/workflow was restarted or changed.
- Phase 4 latest documentation reviewed: V3 open-text/bias reference cases 38/38; money-unit reference cases MU 28/28 + CG 12/12 + CE 8/8 = 48/48. DEC-24/25: verified internal inventory/price source determines unit/amount authority; Pilot_Business_Config.Price_Currency_Unit is controlled projection; versioned unit_definition_id and evidence match mandatory. These are synthetic reference results, not live integrations.
- Package A canonical baseline created: PHASE1_PHASE4_BUSINESS_REGISTRY_M005_M006_CANONICAL_IMPLEMENTATION_BASELINE_V1_2026-11-19.md. It reconciles canonical Business_ID/TEXT, five-state lifecycle candidate, GRACEFUL_DRAIN limits, tenant-root FKs, M005 Business/Platform retention and bootstrap, M006 independent poll safe-ack, migration order and explicit CI/rollback gates.
- Package A physical plan created: docs/superpowers/plans/2026-11-19-business-registry-m005-m006-physical-release-plan.md. Task 0 approval/import/retention/role gates are not yet satisfied; no SQL or migration was authored/applied.
- M005 class catalog updated: provider_poll_failure_detail is the single canonical M006 failure class; business_intake_answer_snapshot and business_intake_decision_audit remain conditional candidates. Supporting M005 scope/class-extension references aligned. No policy value/duration/hold was approved or applied.
- Package B canonical baseline created: PHASE1_PHASE4_BUSINESS_CONFIG_REVISION_ENGINE_CANONICAL_BASELINE_V1_2026-11-19.md. It defines immutable Config revision + one current pointer/CAS, separates Business/Profile/Config/Schema/Revision versions, records seven JSON boundaries, keeps Status enum and cutover OPEN, and specifies M005 retention and Sheet projection boundaries.
- Package B physical plan created: docs/superpowers/plans/2026-11-19-business-config-revision-engine-release-plan.md. It depends on Package A Business Registry/M005 and fresh metadata/schema/role approvals. No Config ledger/schema/Sheet/metadata/role/write was changed.
- Package C canonical baseline created: PHASE1_PHASE4_RESOURCE_BINDING_REGISTRY_RESOLVER_CANONICAL_BASELINE_V1_2026-11-19.md. It separates Source Connection, Business Source Binding, Source Principal, Resource Resolver, customer Catalog Search, scheduled Source Sync and optional future signed events; records static credential boundary, tenant-safe Qdrant point/search rules and snapshot deletion safety.
- Package C physical plan created: docs/superpowers/plans/2026-11-19-resource-binding-resolver-source-sync-release-plan.md. It depends on Package A/M005 and a usable Package B current Config contract, exact source ownership/principal/credential and fresh Qdrant approval. No binding, source read, Source Reader credential, Qdrant collection or workflow was changed.
- Integrated roadmap created: PHASE1_PHASE4_IMPLEMENTATION_BASELINES_AND_GATED_EXECUTION_ROADMAP_V1_2026-11-19.md. It links A/B/C, acceptance evidence, dependency order and release gates.
- Consolidated platform-owner decision packet created: PHASE1_PHASE4_PLATFORM_OWNER_RELEASE_DECISION_PACKET_V1_2026-11-19.md. It groups required platform decisions across all packages in one place so agents do not ask duplicated questions.
- Shared Runtime Conformance Harness remains workflow OUxUYccgfxxBjqyf, 12/12 synthetic logical fixtures PASS, 3-node manual-only, inactive/unpublished, no credentials/external I/O. Report: SHARED_RUNTIME_CONFORMANCE_HARNESS_EXECUTION_REPORT_2026-11-18.md.
- Main bale_crm 2 (5JoiNHqrA5YFLnYS) remains inactive/unpublished/unchanged. T-086 and extractor harnesses remain untouched. Phase 4 remains paused.
- Existing blockers retained: Sheets metadata revalidation last failed EAI_AGAIN; exact current Data_Dictionary tokens/row IDs/current source headers remain unknown; all 148 Crosswalk Read/Write flags remain FALSE. No live DB/source/customer/price/Qdrant/provider reads/writes, SQL/migrations, roles/grants, credentials, Docker, workflow or runtime mutation occurred.
- Static Phase 1 ↔ Phase 4 main-workflow issues remain unmodified: A001 hard-coded Toman fallback, Gateway trusted tenant/resource authorization not proven, Customer_State User_ID-only lookup, and direct sender path instead of durable Outbox.
- Completion classification: logical architecture/design package and bounded validator are complete. Physical implementation, source authorization, main integration and release are NOT complete and remain approval/evidence gated.

# CURRENT STATE ADDENDUM — Shared Runtime Conformance Harness complete — 2026-11-19

- User requested a fresh review of Phase 4's latest work after pausing its agent, and instructed that the independent shared-contract validator be drafted/built without step-by-step owner management.
- Phase 4 latest reviewed changes: V3 respondent intake bias/open-vocabulary reference suite 38/38; money-unit MU 28/28 + guard compatibility CG 12/12 + operator evidence CE 8/8 = 48/48 synthetic reference decisions. Latest money-unit tightening requires versioned `unit_definition_id` and exact evidence match; bare `RIAL`, `TOMAN`, `IRR` are not valid denomination identifiers. DEC-24 keeps verified internal inventory/price source as value authority, with `Pilot_Business_Config.Price_Currency_Unit` only a controlled projection. V3 Q10 is price-list readiness only; historical V1 Q11 is superseded.
- Phase 4 remains paused. Physical registry/API, Source Binding/Resolver, config revision/CAS/history, metadata tokens/row identity, M005 retention/least-privilege grants, live money-unit source/profile verification and release remain gated. Google Sheets metadata revalidation last failed with `EAI_AGAIN`; no guessed metadata correction or Crosswalk permission change is allowed. All 148 Crosswalk read/write permissions remain false.
- Phase 1 ↔ Phase 4 static reconciliation remains read-only: known main-workflow gaps include the A001 hard-coded Toman fallback, Gateway tenant/resource authorization not proven, Customer_State User_ID-only lookup, and direct send rather than transactional Outbox. These were not changed in this task.
- Created versioned synthetic fixtures: `contracts/shared-runtime/v1/conformance-fixtures.json`; deterministic validator source: `contracts/shared-runtime/v1/conformance-validator.js`.
- Created n8n workflow `TEMP - Shared Runtime Contract Conformance (No I/O)`, ID `OUxUYccgfxxBjqyf`, in personal project `Eren work <eren7work@gmail.com>`. Exactly three nodes: Manual Trigger → Synthetic Fixture Selector → Validate Shared Contract Fixture. 12 separate manual executions 5115–5126 all completed successfully with 12/12 expected decisions.
- Final cleanup/read-back: `active=false`, `activeVersionId=null`, exactly 3 nodes, no credentials, no external-I/O nodes, selector restored to `trusted_tenant_derived`. Main `bale_crm 2`, T-086 and existing extractor harnesses were untouched.
- Execution report: `SHARED_RUNTIME_CONFORMANCE_HARNESS_EXECUTION_REPORT_2026-11-18.md`. Harness result is synthetic logical reference evidence only, not live source/DB/API/provider integration or production-readiness evidence.
- Relevant Phase 4 latest work is documented in commits `a3eb06f`, `1e74c33`, `5840be4`, `187a935`, and `c5c68c5`; final shared architecture remains `PHASE1_PHASE4_CANONICAL_SHARED_RUNTIME_CONTRACT_V1_FINAL_2026-11-18.md`.
- No live Sheet/metadata, customer/price data, PostgreSQL schema/data, role/grant, credential, Qdrant, provider, Docker/runtime, Phase 4 lifecycle workflow or main CRM workflow mutation was performed.

# CURRENT STATE ADDENDUM — Shared contract harness plan outcome rules tightened — 2026-11-18

- Updated `docs/superpowers/plans/2026-11-18-shared-contract-conformance-harness.md` to pin exact outcomes: missing binding = `not_configured`; Guard-only status = `guard_approved_only`; duplicate/replay fixtures use a synthetic existing journal event and verify no duplicate event/state-version increment.
- Latest plan commit: `3bbe39bd07a52017814f2f0f49a0314d1e77fb32`. It remains a plan only; no workflow created or executed.

# CURRENT STATE ADDENDUM — First shared-contract implementation plan saved — 2026-11-18

- Saved `docs/superpowers/plans/2026-11-18-shared-contract-conformance-harness.md` (commit `709da575bd50b18623780843904336cacbb4142c`).
- The first proposed implementation slice is a new isolated three-node manual/no-I/O contract conformance workflow with 12 finite fixture keys. It validates logical tenant, inbound/idempotency, config alias, source authorization and evidence invariants only.
- It must not modify the main `bale_crm 2`, T-086, the existing deterministic extractor harness, or the Persian extractor probe. It contains no credentials or external I/O nodes. One fixture per execution; stop at first mismatch.
- **Plan is awaiting owner review; no validator workflow has been created and no fixture execution has occurred.**
- `NEXT_ACTION.md` now points to the final architecture and asks only for review of the first-slice plan before creating any workflow.
- No n8n workflow, Sheet, database, permission, credential, Qdrant, provider or Docker state changed by this planning checkpoint.

# CURRENT STATE ADDENDUM — Final shared runtime contract v1 approved and published — 2026-11-18

- User approved finalizing one shared Phase 1 + Phase 4 architecture baseline for every project agent and future phase.
- Canonical reference: `PHASE1_PHASE4_CANONICAL_SHARED_RUNTIME_CONTRACT_V1_FINAL_2026-11-18.md` (final contract commit `27d0979f219dd78802c6e3cd42b6f44357cc19e9`; latest content SHA `cdb3f6cddc56b0545cad5ac27d236ef533e585aa`).
- It finalizes logical architecture: dedicated workflow bundle per Business_ID from shared templates; shared channel/domain-neutral six-role Answer Core; Control Plane identity; separate Behavior Config, Resource Authorization Registry and Deployment Manifest; canonical inbound/evidence/customer-state/delta/Guarded Response/Outbox boundaries; agent adoption/authority rules.
- Integrated latest other-agent work: V3 38/38 synthetic reference cases accepted; money-unit references MU 28/28 + CG 12/12 + CE 8/8 = 48/48. These are isolated reference checks, not live workflow/source/DB/provider integration tests.
- DEC-24/25 are clarified: inventory/price master is value authority; Pilot_Business_Config.Price_Currency_Unit is only a controlled config projection; one active money-unit profile per Business_ID + Config_Version in V1; exact source/metadata/profile serialization remain gated; no invented legacy Business_Config_Master mapping.
- Repository comparison showed 29 commits since the earlier reconciliation touching documentation only. The final baseline and this addendum make the source-of-truth hierarchy explicit. The prior design draft is marked SUPERSEDED.
- No n8n workflow, live Sheet/metadata, DB, source binding, credential, permission, Qdrant, provider or Docker change was performed by this finalization. No live customer or inventory/price rows were read. The main workflow's last successful live read remains the prior verified inactive/unpublished version 29891f5a (79 nodes); it must be re-read before any future mutation.
- Physical Business Registry/Resource Registry APIs, nested JSON schemas, config revision lifecycle/history, canonical Customer_ID uniqueness, PostgreSQL functions/roles/retention, live money-unit source/serialization and provider release remain OPEN/implementation-gated. User approval of the logical baseline is not release authorization.

# CURRENT STATE ADDENDUM — Canonical Phase 1/Phase 4 shared runtime contract v1 draft — 2026-11-18

- Added `PHASE1_PHASE4_CANONICAL_SHARED_RUNTIME_CONTRACT_V1_DESIGN_DRAFT_2026-11-18.md` (design draft; not owner-approved/implemented) with versioned logical interfaces for trusted execution context, canonical inbound, Business Profile/Behavior Config snapshot, resource authorization, source evidence, verified money-unit/price facts, customer context, six-role Answer Core, Guarded Response, customer-state delta, one atomic commit and Outbox/provider outcome.
- The design preserves dedicated per-Business workflow bundles and the existing six-role Answer Core, while keeping shared platform contracts channel/domain neutral. Phase 4 nested JSON schemas, registry/API, field lineage, money-unit serialization/source and physical DB permissions remain OPEN.
- A self-review confirmed coverage of DEC-22/23 open-text/no-taxonomy rules, DEC-24/25 inventory-sourced denomination and profile-aware Guard requirement, Customer_State identity/versioning, idempotency/replay, provider acceptance and current main-node mapping. No code, workflow, source rows, DB, permissions or runtime changed.

# CURRENT STATE ADDENDUM — Phase 1 Main Workflow ↔ Phase 4 shared-contract reconciliation — 2026-11-17

- Added `PHASE1_PHASE4_MAIN_WORKFLOW_SHARED_CONTRACT_STATIC_RECONCILIATION_2026-11-17.md` (latest commit `c5c68c5caacd9bbbae7436d1ee9d47c9fed6e26a`) after read-only inspection of the live `bale_crm 2` graph and Product/Service Lookup subworkflows.
- Confirmed live gaps: `Build Business Profile` has a hard-coded A001 Toman fallback that bypasses DEC-24; Product/Service Gateway request bodies omit Business_ID/resource-binding scope and their n8n HTTP nodes have no configured credential/auth/header (Gateway-side authorization remains unverified); `Customer_State` is looked up by User_ID only; the Guard connects to Bale direct-send preparation rather than a durable Outbox boundary.
- The six-role Answer Core remains the target engine. Align shared input/output contracts, tenant/source resolution, source evidence, customer-state transaction and outbound boundaries; do not create industry-specific branches or a separate Phase 1 rule system.
- DEC-25's money-unit compatibility audit confirms the candidate profile cannot be passed directly to the scalar Guard. Its 10/10 CG reference checks plus 28 prior rule checks are synthetic only, not live n8n/source integration.
- No workflow, Sheet, customer/price data, DB, role/grant, credential, Qdrant, Provider/SMS, Docker or runtime mutation occurred. No workflow execution/new test occurred. Main `bale_crm 2` remained inactive/unpublished at the last live read.
- Phase 4 JSON schemas, Business Registry/Control Plane API, source registry, money-unit serialization/source binding and legacy-to-Pilot cutover remain drafts/open; do not implement by assumption.

# CURRENT STATE ADDENDUM — Fast-track owner recommendations — 2026-11-17

- Added `PHASE1_BUSINESS_REGISTRY_OWNER_DECISION_RECOMMENDATIONS_FAST_TRACK_DRAFT_2026-11-17.md` and linked it from the decision register.
- Proposed defaults: immutable opaque TEXT Business_ID, trusted onboarding issuer, preserve verified legacy IDs, minimal independent Business lifecycle, GRACEFUL_DRAIN v1, no cascade deletion, and no automatic account enablement on reactivation.
- All remain drafts. No SQL/migration/DB/role/Sheet/Crosswalk/workflow/provider/SMS/Qdrant/Docker/runtime changes occurred.

# CURRENT STATE ADDENDUM — M005 canonical retention class catalog — 2026-11-17

- Added `PHASE1_M005_CANONICAL_RETENTION_RECORD_CLASS_CATALOG_DRAFT_2026-11-17.md`, reconciling existing M005 classes and additional Business Registry/Phase 4/Platform classes.
- Naming drift corrected: the M006 sanitized failure retention class is `provider_poll_failure_detail`; no duplicate `provider_poll_failure` key should be created. The physical table may remain `provider_poll_failures`.
- Linked the catalog to the M005 owner matrix/schema, class extension, Business Registry migration plan and consolidated technical spec.
- No policy value/duration/hold, SQL, registry, migration, role/grant, Sheet, workflow, Provider/SMS, Docker, Qdrant or runtime mutation occurred.

# CURRENT STATE ADDENDUM — Business_ID and lifecycle candidate — 2026-11-17

- Added `PHASE1_BUSINESS_ID_TEXT_FORMAT_AND_LIFECYCLE_STATE_MACHINE_CANDIDATE_DRAFT_2026-11-17.md`.
- Recommended compatibility option: immutable globally unique Business_ID as TEXT, preserving existing IDs unchanged; candidate Business_Status values REGISTERED / ACTIVE / SUSPENDED / TERMINATED, with GRACEFUL_DRAIN and per-channel re-enable only after readiness checks.
- Working migration identifier 004a_business_registry is discussion-only; not approved or added to any script/manifest/checksum.
- Consolidated spec, DEC register, migration-order contract and NEXT_ACTION linked to this candidate. No SQL, registry, FK, roles/grants, Sheet, workflow, Provider/SMS, Docker, Qdrant or runtime change occurred.

# CURRENT STATE ADDENDUM — Consolidated implementation spec registered — 2026-11-17

- Added `PHASE1_BUSINESS_REGISTRY_M005_M006_CONSOLIDATED_TECHNICAL_IMPLEMENTATION_SPEC_DRAFT_2026-11-17.md` as the single technical entry point covering Business Registry, tenant-root FK, business lifecycle, M005 Business/Platform policies, composite policy assignment, M006 suspension gates, least privilege, exact migration tooling and targeted test plan.
- Linked it from the DEC register and detailed Business Registry migration/bootstrap document.
- No SQL, migration, FK, role/grant, retention duration, policy, Sheet, workflow, provider/SMS, Docker, Qdrant or runtime mutation occurred. M001–M004 remain frozen; M005/M006 remain unimplemented.

# CURRENT STATE ADDENDUM — Additive migration release checklist prepared — 2026-11-17

- Added `PHASE1_ADDITIVE_BUSINESS_REGISTRY_MIGRATION_RELEASE_ENGINEERING_CHECKLIST_DRAFT_2026-11-17.md`, verified against current Apply/Rollback/Smoke/Checksum PowerShell scripts, sandbox README and both PostgreSQL 17 CI jobs.
- The current migration manifest is explicitly pinned to 001–004 and does not auto-discover new files. A future approved registry migration must update all Apply/Rollback/checksum/installed-ledger/smoke/CI/README lists together.
- New targeted tests are planned for Business Registry/FKs, graceful suspension, M005 Business-vs-Platform policy separation and M006 polling suspension; existing accepted tests are not to be rerun without a specific invalidating change.
- No source scripts, SQL, CI, README, Docker, DB, role/grant, Sheet, workflow, Provider/SMS or runtime state changed. No migration ID has been selected.

# CURRENT STATE ADDENDUM — M005 policy scopes separated — 2026-11-17

- M005 design now explicitly separates Business-scoped retention policies (Business_ID + record_class) from a distinct Platform-scoped governance-audit policy namespace/resolver.
- `retention_governance_audit` is platform-only; no fake/system Business_ID and no global fallback for tenant content.
- First platform policy requires explicit owner-approved bootstrap values in the M005 migration. First-business onboarding then atomically creates Business Registry + initial Business policies + platform governance audit entries + initial per-Business lifecycle event.
- Updated M005 class extension, registry migration plan, config-history contract, DEC-01 docs and NEXT_ACTION. No DDL, policy rows, durations, roles or runtime changes occurred.

# CURRENT STATE ADDENDUM — Suspension race and contact-permission boundary — 2026-11-17

- Static review confirms graceful Business suspension stops new inbound/provider updates, new batches and new outbound claims via `channel_accounts.enabled=false`, while previously claimed conversation work may drain.
- An outbound send already claimed as `attempting` may still reach the provider after suspension commits. Do not claim immediate cancellation; unknown attempts remain unknown, and exact provider outcome/delivery receipts remain reconcilable. M006 has an analogous already-claimed poll request boundary.
- Stronger hard-stop requires a separate sender/poller dispatch fence; a request already accepted by the provider cannot be recalled by changing Business_Status.
- Business suspension is independent of customer consent/contact permission and must not modify Phase 4 opt-in/opt-out state.
- Supporting contracts and DEC-01 register updated. No DB/SQL/workflow/provider/SMS/Contact_Permissions/Docker/runtime changes occurred.

# CURRENT STATE ADDENDUM — Business_ID tenant FK lineage matrix completed — 2026-11-17

- Added `PHASE1_BUSINESS_ID_TENANT_FK_LINEAGE_MATRIX_DRAFT_2026-11-17.md` with direct Business_ID tenant roots and inherited M001/M003 FK lineage.
- Direct root review targets: `crm_control.channel_accounts`, `crm_runtime.customer_state`, `crm_identity.identity_operations`. The M004 identity_operations row also has a potential identity_id vs repeated tenant/account scope mismatch; any correction must be additive and tested, not a rewrite of M004.
- Added the matrix reference to the migration-order draft. No SQL/FK/backfill/role/grant/Sheet/workflow/runtime mutation occurred.

# CURRENT STATE ADDENDUM — M005 Business Registry/Phase 4 policy classes consolidated — 2026-11-17

- Added `PHASE1_M005_POLICY_CLASS_EXTENSION_BUSINESS_REGISTRY_AND_PHASE4_CONFIG_DRAFT_2026-11-17.md` with proposed classes: per-business business_lifecycle_audit, business_config_revision_snapshot, business_config_revision_audit, conditional business_config_projection, and platform-scoped retention_governance_audit.
- Platform retention-governance audit is a separate control-plane audit scope, not a fallback for tenant content. Per-business content remains fail-closed without its own active approved policy.
- First-business bootstrap must atomically create canonical Business_ID, initial owner-approved policy set and initial lifecycle event before operational enablement; exact API/retention values remain open.
- Supporting docs and DEC-01/DEC-08 register now cross-reference the extension. No SQL, policy row, duration, hold, schema object, FK, role/grant or runtime change occurred.

# CURRENT STATE ADDENDUM — Business_ID tenant-root FK inventory expanded — 2026-11-17

- Static scan of M001–M004 identified three tenant-root tables requiring direct Business Registry reference review: `crm_control.channel_accounts`, `crm_runtime.customer_state`, and `crm_identity.identity_operations`.
- M004 identity_operations stores repeated Business_ID/channel/account scope alongside identity_id but lacks a composite consistency FK. M004 remains frozen; a later additive correction requires owner approval and synthetic test.
- Other child tables largely inherit tenant validity via composite FKs; avoid redundant direct FKs without a lineage reason.
- Preflight must reconcile all distinct Business_IDs against an owner-approved registry import source. Do not seed the registry from operational rows.
- Docs updated: Business Registry migration order/bootstrap, API/preflight, DEC-01 register and NEXT_ACTION. No SQL/FK/backfill or runtime mutation occurred.

# CURRENT STATE ADDENDUM — Business Registry API contract drafted — 2026-11-17

- Added `PHASE4_CANONICAL_BUSINESS_REGISTRY_API_AND_MIGRATION_PREFLIGHT_DRAFT_2026-11-17.md` with logical data model, lifecycle API boundaries, exact capability separation and additive migration preflight.
- DEC-01 is decomposed into seven review sub-items; identifier format, lifecycle enum, physical table, FK, audit retention, role identities, API signatures and migration sequence remain unapproved.
- Dedicated per-business workflow bundles remain the target. Central registry provides only canonical identity/lifecycle authority.
- No DB/SQL/migration/FK/backfill/Sheet/metadata/role/grant/workflow/credential/Qdrant/Provider/SMS/Docker/runtime mutation occurred.

# CURRENT STATE ADDENDUM — Business Registry and M005 ordering dependency — 2026-11-17

- M005's proposed Business_ID-scoped retention policy registry has no finalized physical FK/authority-check design, while M001–M004 contain no canonical Business Registry table. This must be resolved before M005 SQL: registry-before-M005, co-introduce registry and retention registry, or an explicitly approved temporary trusted-API reference followed by a planned FK.
- Do not assign a new migration number, reorder M005/M006, or confuse the Business Registry with the later source-binding/source-sync registry.
- The sequencing gap is documented in `PHASE4_DEC01_CANONICAL_BUSINESS_REGISTRY_GAP_AND_CONTRACT_DRAFT_2026-11-17.md`. No DDL, FK, backfill or runtime mutation occurred.

# CURRENT STATE ADDENDUM — DEC-01 physical Business Registry gap verified — 2026-11-17

- Static M001–M004 review confirms the conceptual Business_ID/control-plane ownership contract is not backed by a physical canonical Business Registry table or Business_ID issuance/lifecycle API in those migration drafts. M001 `crm_control.channel_accounts.business_id` is a text key and has no FK to a business registry.
- The channel account mapping is necessary for trusted tenant resolution but does not establish Business_ID issuance or business lifecycle.
- Added `PHASE4_DEC01_CANONICAL_BUSINESS_REGISTRY_GAP_AND_CONTRACT_DRAFT_2026-11-17.md`; amended the DEC-01 register with the migration, lifecycle audit/retention and least-privilege prerequisites.
- Dedicated per-business workflow bundles remain intact. A central control-plane registry does not mean one shared multi-tenant workflow or per-business n8n infrastructure.
- No M001–M004 edits, new migration, FK, Business_ID row/backfill, Sheet/metadata change, role/grant, workflow, credential, Qdrant, Provider/SMS, Docker or runtime mutation occurred.

# CURRENT STATE ADDENDUM — Existing grant pattern verified — 2026-11-17

- Static read-only verification of migrations 001–004 is complete. M001 requires a NOLOGIN crm_owner and controlled crm_migrator; M002 grants crm_runtime EXECUTE on exactly 16 reviewed functions; M003 separates exact runtime functions from selected migrator operations; M004 limits identity operator APIs to migrator and revokes helper functions.
- Phase 4 config editing/approval must not be assigned to crm_migrator by assumption. Routine config administration, approver, runtime current-config reads and retention/purge should be separate least-privilege capabilities, with exact functions and roles reviewed before implementation.
- M006 source review additionally requires coordinated poll/M003 gap handling rather than unsafe direct migrator gap advancement.
- Findings are recorded in `PHASE4_BUSINESS_CONFIG_HISTORY_M005_RETENTION_AND_ROLE_ALIGNMENT_DRAFT_2026-11-17.md`. No SQL, grants, roles, credentials or runtime state changed.

# CURRENT STATE ADDENDUM — Phase 4 config history aligned with M005 retention — 2026-11-17

- Static review of the canonical Phase 1 M005 retention matrix found no distinct record class for Phase 4 business-config revision snapshots or their administrative audit trail.
- Added `PHASE4_BUSINESS_CONFIG_HISTORY_M005_RETENTION_AND_ROLE_ALIGNMENT_DRAFT_2026-11-17.md`, and amended the 13-item decision register, revision/history draft and dependency-aware implementation gates.
- If PostgreSQL is selected for config history, add owner-approved `business_config_revision_snapshot` and `business_config_revision_audit` policies before M005 is finalized or before a later migration accepts those writes. No retention duration, clock start, expiry action or legal-hold behavior is preselected.
- Preserve Phase 1 least privilege: crm_owner (NOLOGIN), controlled crm_migrator, separate crm_runtime; exact function EXECUTE, fixed search_path, no blanket grants and no direct runtime table DML/DDL. Config-specific API/role mapping remains open.
- M005 is still un-authored/unapplied and M006 remains provisional; no M005/M006 SQL, role, grant, policy, registry, Sheet, Data_Dictionary, Crosswalk, workflow, DB, Qdrant, Provider/SMS, Docker or runtime change occurred.
- Current operational locks remain unchanged: 148 Crosswalk Read/Write flags FALSE; Phase 4 workflows inactive; four SMS HTTP nodes disabled; manual send authorization FALSE.

# CURRENT STATE ADDENDUM — Dependency-aware owner decision sequence — 2026-11-17

- Added `PHASE4_BUSINESS_CONFIG_OWNER_DECISION_SEQUENCE_AND_IMPLEMENTATION_GATES_2026-11-17.md`. It groups DEC-01…DEC-13 into five dependent packages and defines gates G-A…G-H.
- Approval order: (A) canonical Business_ID and alias/resource boundary; (B) source lineage, verification and one-time cutover; (C) revision lifecycle/history/concurrency/timestamp/validity; (D) business/contact timezone, locale and currency ownership; (E) versioned JSON contracts and separate indexer configuration.
- This is a design sequencing artifact only. No owner decision was inferred or accepted. No live workbook, Data_Dictionary, Crosswalk, source row, Registry, database, workflow, credential, Qdrant, Provider/SMS setting, Docker or runtime was changed.
- Operational locks remain unchanged: all 148 Crosswalk Read/Write flags FALSE; no External-AI permission inferred; Phase 4 workflows inactive; four SMS HTTP POST/GET nodes disabled; manual send authorization FALSE.
- Next action remains owner dispositions for DEC-01…DEC-13. A design approval does not itself authorize a live write or runtime/provider operation.

# PHASE 4 CURRENT STATE — Consolidated decision register prepared — 2026-11-17

- Added `PHASE4_BUSINESS_CONFIGURATION_DECISION_REGISTER_2026-11-17.md`, consolidating 13 design decisions, evidence, recommendations, blocked actions and dependency order.
- Register covers Business_ID authority, Status lifecycle semantics, business/contact Timezone, Locale, Price_Currency_Unit, Data_Sources aliases, seven JSON contracts, revision history/atomicity, Updated_At provenance, verification fields, legacy-source cutover, Effective/Expires timestamps and indexer config separation.
- The register is a review artifact only; no owner approvals or live implementation are claimed.
- Supporting design documents now include the 20-field Pilot lineage matrix, JSON boundaries, revision/history model, metadata correction diff and Phase 1 ↔ Phase 4 reconciliation.
- No Google Sheet, Data_Dictionary, Crosswalk, source row, Registry, PostgreSQL object, n8n workflow/credential, Qdrant collection, Provider/SMS.ir endpoint, Docker file or runtime was changed. All Crosswalk Read/Write flags remain FALSE; Phase 4 no-send/no-activation locks remain.

---

# PHASE 4 CURRENT STATE — Revision lifecycle and history design prepared — 2026-11-17

- Added `PHASE4_BUSINESS_CONFIG_REVISION_LIFECYCLE_AND_HISTORY_DRAFT_2026-11-17.md`.
- Confirmed `Business_ID` is the current `Pilot_Business_Config` primary key; this table is a one-current-row projection, not a multi-revision history table.
- The design separates business/deployment lifecycle in the PostgreSQL control-plane from configuration revision lifecycle. Exact status codes remain unapproved; the prior active/suspended/expired assumption is not treated as a legacy migration enum.
- Preferred architecture is an immutable revision ledger + one current pointer updated atomically in the approved PostgreSQL control-plane, with Google Sheets as an admin staging/read-only projection if retained. No physical database/schema is selected and no table is created.
- A two-write Sheet history/current update has no proven transaction/CAS guarantee and is not accepted as an atomic update path.
- `config_updated_at` is preserved as legacy provenance/history; target `Updated_At` remains system-generated.
- Config Version format, history schema/location, state machine, approval and rollback, retention and M005 sequencing remain OPEN.
- No Sheet, Data_Dictionary, Crosswalk, Registry, DB object/role, workflow, credential, Qdrant, provider/SMS, Docker or runtime was changed. Phase 4 no-send/no-activation locks remain.

---

# PHASE 4 CURRENT STATE — JSON contract boundaries drafted — 2026-11-17

- Added `PHASE4_BUSINESS_CONFIG_JSON_CONTRACT_BOUNDARIES_DRAFT_2026-11-17.md`, defining separate boundaries for all seven Pilot_Business_Config JSON fields.
- `Business_Policies_JSON` is narrowed to contact windows and frequency limits only; it does not manage consent, send approvals, provider entitlements, external-AI, lifecycle or drafting controls.
- `Response_Style_JSON` is kept separate for greeting/emoji/offer-help preferences. Enabled_Domains and Data_Sources aliases are not workflow/resource permissions. Domain_Configs, Field_Mappings and Relation_Rules each need their own versioned schema.
- The older broader Business_Policies_JSON example in the business-config decision draft is superseded where it conflicts with the new narrower proposal.
- All nested JSON schemas remain unapproved; Data_Sources_JSON and the other OPEN targets stay OPEN; Business_Policies_JSON parent field ACTIVE does not approve its nested schema.
- No live Sheet/Data_Dictionary/Crosswalk/source/registry/workflow/credential/Qdrant/provider/SMS/database/Docker/runtime changes occurred. All Crosswalk Read/Write flags remain FALSE.

---

# PHASE 4 CURRENT STATE — Full Pilot Config field lineage matrix — 2026-11-17

- Added `PHASE4_PILOT_BUSINESS_CONFIG_FIELD_LINEAGE_MATRIX_2026-11-17.md`, reconciling all 20 target fields against their exact Data_Dictionary definitions and the 20 legacy Business_Config_Master Crosswalk records.
- Key additional finding: Crosswalk MAPPED status never overrides a target field definition marked OPEN. Enabled_Domains_JSON, Domain_Configs_JSON, Data_Sources_JSON, Field_Mappings_JSON and Relation_Rules_JSON remain OPEN pending their nested schemas.
- `config_status` Crosswalk text says active/draft/deprecated, but no independent authoritative legacy enum schema was inspected; those are candidate semantics only. Target config lifecycle enum remains OPEN and separate from business lifecycle in control-plane.
- `config_updated_at` → `Updated_At` mapping conflicts with target SYSTEM_AUTO ownership. Do not blindly overwrite system-generated Updated_At; preserve legacy time in provenance/history or define a controlled one-time import rule.
- 10 Pilot target fields have no direct source column in the inspected 20-column legacy Crosswalk: Locale, Timezone, Price_Currency_Unit, Business_Policies_JSON, Source_System, Source_Record_ID, Source_Verified, Verification_Status, Effective_At and Expires_At. Do not fabricate values.
- Remaining target JSON fields have distinct roles: Response_Style, Enabled_Domains, Domain_Configs, Data_Sources aliases, Business_Policies, Field_Mappings and Relation_Rules; do not collapse them into one free-form settings blob.
- All Crosswalk Read/Write permissions remain FALSE; no External-AI grant was created. No Sheets/Data_Dictionary/Crosswalk/Registry/source rows/workflows/credentials/Qdrant/Provider/SMS/PostgreSQL/Docker/runtime were changed.

---

# PHASE 4 CURRENT STATE — Metadata correction diff prepared — 2026-11-17

- Added `PHASE4_METADATA_CORRECTION_DIFF_DRAFT_2026-11-17.md` as a precise, review-only row-change proposal for Data_Dictionary and Schema_Crosswalk.
- The proposal covers Business_ID control-plane reference semantics, config-status vs business-lifecycle separation, logical-only Data_Sources_JSON, manually owner-supplied Price_Currency_Unit without legacy mapping, and distinct business/contact Timezone fields.
- Exact legacy inventory: 20 Business_Config_Master fields (14 MAPPED / 6 OPEN). No Price_Currency_Unit or Timezone source field exists in the inspected mapping.
- No metadata changes have been applied. All 148 Crosswalk Read/Write flags remain FALSE; no External-AI permission has been added.
- No source rows, Sheet tabs, Data_Dictionary/Crosswalk rows, Registry, workflow, credential, Qdrant, Provider/SMS.ir endpoint, PostgreSQL, Docker or runtime was changed. No new tests were run.

---

# PHASE 4 CURRENT STATE — Complete legacy Business Config Crosswalk review — 2026-11-17

- Added `PHASE1_BUSINESS_CONFIG_MASTER_CROSSWALK_REVIEW_2026-11-17.md`, documenting all 20 legacy `Bale_CRM_Test.Business_Config_Master` crosswalk rows (14 MAPPED / 6 OPEN).
- Confirmed no legacy source field for `Price_Currency_Unit` or `Timezone`; the required Pilot currency field is a manually updated target with no verified legacy mapping.
- Identified incorrect Crosswalk wording on `data_sources` → `Data_Sources_JSON`: it must remain logical aliases only, not an authoritative external-source registry. Target dictionary field is OPEN.
- Identified lifecycle conflict on `config_status` → `Pilot_Business_Config.Status`: legacy values are `active/draft/deprecated`, while the Pilot Data_Dictionary description says `active/suspended/expired`. The prior assumed enum `ACTIVE/SUSPENDED/EXPIRED` is withdrawn as a migration assumption.
- Reaffirmed Phase 1 control-plane owns canonical Business_ID and business lifecycle. Sheet values are controlled references only, not tenant authority.
- The reconciliation docs contain exact field ownership, source lineage, Crosswalk mapping, conflict description and safe next steps.
- Crosswalk execution 5104 read all 148 rows; every Read_Allowed/Write_Allowed remains FALSE. Data Dictionary execution 5106 read 276 rows. Business_Profile and Pilot_Business_Config each have zero data rows in that audit.
- No Google Sheet, Data_Dictionary, Crosswalk, Registry, source row, workflow, credential, Qdrant, Provider, SMS.ir, PostgreSQL, Docker or runtime mutation occurred. Phase 4 no-send/no-activation gates remain.

---

# PHASE 4 CURRENT STATE — Phase 1 source and control-plane reconciliation — 2026-11-17

- Extended the Phase 1 ↔ Phase 4 reconciliation using actual selected-sheet metadata and the existing read-only Crosswalk audit.
- Phase 1 contract: Business_Config_Master is the starting source for Business Profile / Behavior Configuration; canonical Business_ID and business lifecycle status belong to the PostgreSQL control-plane registry; exact source locators/credentials/access belong in the Resource/Source Binding Registry; deployment workflow refs belong in the deployment manifest.
- Crosswalk execution 5104 returned all 148 rows and 20 mappings for Bale_CRM_Test.Business_Config_Master. No source field maps to Price_Currency_Unit or Timezone.
- Price_Currency_Unit exists as a required ACTIVE manual field in Pilot_Business_Config, but no legacy mapping was found. Treat it as a new owner-supplied Behavior Configuration setting unless another source is evidenced; keep Source_Of_Truth metadata unresolved, and do not add a duplicate Business_Profile column.
- The legacy data_sources → Data_Sources_JSON Crosswalk row describes it as an authoritative external connection registry, which directly conflicts with Phase 1. If retained, Data_Sources_JSON may hold only logical aliases; exact resource locators and grants belong in Source Binding/Resource Registry. Target dictionary field is OPEN.
- Legacy config_status → Pilot_Business_Config.Status Crosswalk mapping defines active/draft/deprecated, while the Pilot dictionary description says active/suspended/expired. These enums are not equivalent. The earlier assumed ACTIVE/SUSPENDED/EXPIRED migration enum is withdrawn; configuration lifecycle must be separate from business lifecycle in the control-plane.
- Phase 1 assigns canonical Business_ID to the PostgreSQL control-plane. Sheet Business_ID columns are reference keys, not tenant authorities; review dictionary Source_Of_Truth=Business Admin and GLOBAL vs BUSINESS_SCOPED scope before runtime use.
- Timezone is not specified by the reviewed Phase 1 deployment config contract and is absent from the legacy Crosswalk mapping. Business_Profile.Timezone, Pilot_Business_Config.Timezone and Pilot_Contacts.Timezone remain OPEN; define business-local vs contact-local semantics.
- Created/updated design docs: PHASE1_PHASE4_CONFIG_OWNERSHIP_RECONCILIATION_2026-11-17.md and PHASE4_BUSINESS_CONFIG_OPEN_DECISIONS_DRAFT_2026-11-16.md (superseding reconciliation addenda).
- All 148 Crosswalk Read/Write permissions remain FALSE; no External-AI permission exists in the current Crosswalk schema.
- No Sheets, Data_Dictionary, Crosswalk, registry, source row, workflow, credential, Qdrant, SMS.ir, provider, database, Docker or runtime change. Phase 4 workflows and SMS send paths remain disabled.

---

# PHASE 4 CURRENT STATE — Phase 1 ownership reconciliation — 2026-11-17

- Reconciled Phase 4 Business_Profile/Pilot_Business_Config field proposals against `PHASE1_BUSINESS_DEPLOYMENT_CONFIGURATION_CONTRACT_2026-11-11.md`.
- Phase 1 keeps `Business_Config_Master` as the starting source for data plane 1 (Business Profile / Behavior Configuration). `Price_Currency_Unit` belongs logically to this behavior/configuration plane, not to the resource-authorization registry or deployment manifest.
- The exact legacy `Business_Config_Master` → `Pilot_Business_Config.Price_Currency_Unit` field mapping and source cutover are not proven. Do not change the Data_Dictionary `Source_Of_Truth=Business Profile` label to `Pilot_Business_Config` yet; do not dual-write or add a duplicate currency field to Business_Profile.
- Phase 1 deployment configuration contract contains no Timezone field or ownership rule. Live Data_Dictionary execution 5106 confirms `Business_Profile.Timezone`, `Pilot_Business_Config.Timezone` and `Pilot_Contacts.Timezone` are all OPEN with blank Source_Of_Truth. Keep business timezone and contact timezone semantically separate; no fallback/server timezone.
- `Pilot_Business_Config.Status` field definition is ACTIVE in Data_Dictionary, but runtime enum values are still unapproved. `ACTIVE/SUSPENDED/EXPIRED` remain a proposal; unknown/missing status fails closed.
- Created reconciliation record `PHASE1_PHASE4_CONFIG_OWNERSHIP_RECONCILIATION_2026-11-17.md` and appended a superseding addendum to `PHASE4_BUSINESS_CONFIG_OPEN_DECISIONS_DRAFT_2026-11-16.md`.
- Evidence source: selected workbook and actual `Data_Dictionary` tab via n8n Google Sheets resource pickers; execution 5106 read 276 dictionary rows; Business_Profile and Pilot_Business_Config had zero data rows in the audit.
- No Sheet, Data_Dictionary, Crosswalk, Registry, source row, Qdrant, provider, SMS.ir, workflow, credential, PostgreSQL, Docker or runtime mutation occurred. Phase 4 workflows remain inactive and all send locks remain in place.

---

# PHASE 4 CURRENT STATE — Metadata registration plan prepared — 2026-11-16

- Created design-only registration plan `PHASE4_PLATFORM_PRODUCT_METADATA_REGISTRATION_PLAN_DRAFT_2026-11-16.md`.
- Proposed scope: 23 fields across two platform/product metadata catalogs (Platform_Profile=13; Product_Roadmap=10); proposed dictionary status OPEN for every field on registration after review.
- The plan defines field types, required/nullable treatment, identity constraints, JSON restrictions, isolation boundaries, implementation sequence and acceptance criteria.
- It explicitly requires re-reading the live Data_Dictionary header contract before any write; preserves the existing 276-row dictionary baseline and current 148-row Crosswalk baseline; no Crosswalk permission or External-AI permission is granted.
- The two catalogs remain platform/product metadata only; they do not create Business_ID/tenant authority, merge dedicated business workflows, select credentials/resources, grant data permissions, or enable provider operations.
- All business configuration decisions in the separate draft remain unapproved/open.
- No physical Sheet, Data_Dictionary, Crosswalk, Registry, source, workflow, credential, Qdrant, Provider, SMS.ir, database, Docker or runtime change occurred.

---

# PHASE 4 CURRENT STATE — Business configuration proposals — 2026-11-16

- Added `PHASE4_BUSINESS_CONFIG_OPEN_DECISIONS_DRAFT_2026-11-16.md` (design only, not approval/implementation).
- Proposed operational timezone owner: `Pilot_Business_Config.Timezone`; `Business_Profile.Timezone` remains OPEN/non-authoritative.
- Proposed currency owner: `Pilot_Business_Config.Price_Currency_Unit`, with Data_Dictionary source-owner metadata corrected rather than duplicating the field in Business_Profile.
- Proposed config Status enum: `ACTIVE`, `SUSPENDED`, `EXPIRED`; unknown/missing values fail closed and expiry timestamp is independently checked.
- Drafted a bounded Business_Policies_JSON v1: message controls, quiet-hours/frequency settings and lifecycle switch. Explicitly excludes send/provider approvals, consent, credentials, source locators, templates and external-AI permissions.
- Config storage proposal: one current row per Business_ID plus separate append-only revision ledger keyed by Business_ID + Config_Version. Ledger location/retention remain undecided.
- Verification fields are still OPEN: current STRING values must not be cast; Boolean vs status-only revision needs approval.
- No physical Sheet/Data_Dictionary/Crosswalk/Registry/workflow or runtime changes. All Phase 4 no-send/no-activation controls remain unchanged.

---

# PHASE 4 CURRENT STATE — Platform/roadmap catalog draft — 2026-11-16

- Created design-only contract `PHASE4_PLATFORM_PROFILE_AND_PRODUCT_ROADMAP_CONTRACT_DRAFT_2026-11-16.md`.
- Proposed `Platform_Profile`: 13 fields, including `Workflow_References_JSON` for multiple workflow relationships; readiness is evidence-derived/informational, not an authorization.
- Proposed `Product_Roadmap`: 10 fields; Domain/Status enum and Capabilities_JSON remain draft, human approval required defaults TRUE, roadmap status never grants data/resource permission.
- Neither physical tab exists as verified implementation; no Data_Dictionary/Crosswalk or Google Sheet was changed.
- Open business-config decisions remain: Timezone ownership, Price_Currency_Unit source-of-truth mismatch, exact Status enum, Business_Policies_JSON nested schema, and version-history storage.
- No workflow activation, provider request, SMS.ir call, Qdrant or customer-data processing, DB/Docker change, or operational registry write occurred.

---

# PHASE 4 CURRENT STATE — 2026-11-16

- Correct-sheet selection was verified through n8n Google Sheets resource pickers using the existing OAuth credential. Exact workbook: `Phase4_Synthetic_Test_Data_Pack — Native Google Sheets`.
- Physical header names match Data_Dictionary exactly: Business_Profile 29/29; Pilot_Business_Config 20/20. Status counts: 7 ACTIVE/22 OPEN and 8 ACTIVE/12 OPEN respectively.
- Last actual data-row read (execution 5102) returned 0 rows on both business tabs. The latest metadata inspection did not read those tabs' business values.
- Crosswalk has 148 existing records and still denies all reads/writes. No external-AI permission is implied by schema status.
- Gemini_Build_Prompt is explicitly archived. No Gemini task is pending. Three temporary read-only audit workflows are archived.
- Important unresolved schema issues: Timezone owner collision; Price_Currency_Unit source owner mismatch; string verification flags; unclear Status enum; undefined Business_Policies_JSON nested schema; and Business_ID primary key means only one config row per business unless history is modeled separately.
- Platform_Profile and Product_Roadmap remain proposals, not physical tabs/Data_Dictionary tables. Platform_Profile needs multi-workflow references and must distinguish connection from production approval. Product_Roadmap isolation wording is not an access grant.
- Current scope: one business; every future business gets its own dedicated workflow set. No multi-tenant shared workflow assumption.
- No Sheets, Crosswalk, Registry, Qdrant, Provider, SMS.ir, workflow activation, database, Docker or runtime changes were made.

---

# STAGING IMPORT PRECHECK — POWERSHELL ARRAY FALSE POSITIVE — 2026-11-13

Owner re-ran the guarded staging-import script several days after the initial setup. Current output:
- Staging connection succeeded as `n8n_runtime` to `n8n_migration_test`.
- PostgreSQL returned `PUBLIC_TABLES|0`.
- The script nevertheless threw `Staging target is not empty` and exited before copying the ZIP or calling `n8n import:entities`.

Root cause: PowerShell's `-notmatch` operator on an array returns the non-matching elements, so the first `CONNECTION|...` line caused the `if` to evaluate true even though the second line correctly reported `PUBLIC_TABLES|0`. This is a precheck false positive, not a PostgreSQL failure. The current re-run made no import attempt and no DB mutation. Since an earlier run was attempted days ago but its output was not shared, inspect all non-system schemas/tables read-only before any retry; do not assume the earlier attempt did or did not import.

Fresh live n8n API read on 2026-11-13: `bale_crm 2` remains version `29891f5a-6702-43e5-a485-e6567da7a465`, 79 nodes, inactive, no activeVersionId, triggerCount 0.

Next: read-only query `pg_tables` in all non-system schemas and relations for `n8n_migration_test`; then use a scalar numeric count, not array `-notmatch`, for emptiness check. If target is empty, retry only the exact staging import. If any user tables or migration rows exist, stop and inspect; never clear/recreate the staging DB without a fresh backup and deliberate recovery plan. `crm_state` remains out of scope.


# N8N MIGRATION PRE-FLIGHT VALIDATION — 2026-11-11 (archive + binary + importer risks)

- Cold volume archive validation: `tar -tzf` returned 207 entries, including `./config` and `./database.sqlite`; SHA-256 `4BF9D37AAB137225F61E433588BA4103AC0737D331EEE4DCCDEBB738C61BE07B`; 82.62 MB.
- Entity archive validation: `tar -tf entities.zip` returned 75 entries; SHA-256 `80CA4CA529387B65E9FCC6F160E70E08B5E1E08AA88752FF06F89F4F29441CD3`.
- Post-backup status/read-back: n8n `running`; live API confirms `bale_crm 2` remains at version `29891f5a-6702-43e5-a485-e6567da7a465`, 79 nodes, inactive/unpublished. No workflow edit/execution.
- Current PostgreSQL inventory: DBs `crm_state`, `postgres`; only custom role `crm_app` and it is superuser. No n8n DB/login role exists. Do not use `crm_app` as n8n runtime credential.
- Binary mode: official docs say unset `N8N_DEFAULT_BINARY_DATA_MODE` means `default` (memory). `N8N_AVAILABLE_BINARY_DATA_MODES=filesystem` is the available-mode list, not selected mode. Cold volume has no `binaryData/` entries and export `binary_data` entity count is 0. Live read-only review of active workflow `aliagha` confirms its enabled path downloads image output as HTTP Request `responseFormat=file` and submits it using multipart/form-data. Do not change this unrelated active workflow. Queue Mode forbids filesystem mode; test `database` binary mode for shared/persistent image handling. It has a documented default max single file size of 512 MiB (configurable up to 1024 MiB).
- Importer risk: n8n officially documents cross-database `export:entities` / `import:entities` for SQLite/Postgres, but it prints an under-development warning. Public reports include migration-name/ID mismatches even at matching n8n versions, and a Data Table dynamic-table restoration issue. This installation export has 36 Data Tables / 797 rows, so the target must be an isolated rehearsal DB and all 36 physical row tables/797 rows must be verified before production cutover.
- Postgres 17.11 is already available in `crm-postgres`; recommended target is a new isolated DB `n8n_migration_test` owned by a new NO-SUPERUSER login (candidate `n8n_runtime`), while leaving `crm_state` untouched. After successful import and validation, the same tested DB can be renamed to `n8n` for production, avoiding a second import.
- No database/role creation, Import, Compose edit, Redis, Worker, or n8n runtime migration has yet occurred.

Next: create only the staging DB/least-privilege login and test `import:entities` using exact image `2.45.7`. Check migration validation output and verify workflow=260, credential=41, executions=1,368, Data Tables=36, Data Table columns=535, dynamic Data Table rows=797. If any mismatch, do not cut over; keep SQLite and archive as source of truth.


# N8N COLD BACKUP — OWNER-RUN RESULT + POST-BACKUP LIVE READ-BACK — 2026-11-11

Owner ran the cold backup script. Terminal output was visually interleaved/mangled, but the decisive results were present:
- Entity archive SHA-256: `80CA4CA529387B65E9FCC6F160E70E08B5E1E08AA88752FF06F89F4F29441CD3`; Windows `tar -tf` listed 75 entries.
- Cold persistent-volume archive: `D:\automation_project\backups\n8n_cold_20261111_091744\n8n_storage.tar.gz`; `tar -tzf` listed 207 entries; size 82.62 MB; SHA-256 `4BF9D37AAB137225F61E433588BA4103AC0737D331EEE4DCCDEBB738C61BE07B`.
- Local backup folder: `D:\automation_project\backups\n8n_cold_20261111_091744`; it also contains copied `docker-compose.yml` and private `.env`.
- Script printed `N8N_STATUS=running` and `BACKUP_STATUS=SUCCESS`. Though the terminal rendering interleaved portions of the finally/restart block, PowerShell returned to the prompt. Do not infer script syntax failure from the display alone.
- Post-backup live n8n API read succeeded: `bale_crm 2` ID `5JoiNHqrA5YFLnYS`, current version `29891f5a-6702-43e5-a485-e6567da7a465`, 79 nodes, inactive, activeVersionId null, triggerCount 0. No workflow change occurred.

The export archive and cold volume backup have not been independently restore-tested. They are now two independent local recovery artifacts but are not yet a fully proven restore. No n8n DB migration, PostgreSQL DB/role creation, Redis deployment, Compose edit, worker deployment, Qdrant/CRM mutation or workflow execution occurred.

Next safe action: run a small read-only local verification of both archives and confirm `database.sqlite` and `config` are present in `n8n_storage.tar.gz`; optionally compare source SQLite DB bytes/size against tar metadata without exposing content. Then prepare, but do not yet apply, a complete migration sequence: maintenance window → consistent final export → create separate n8n PostgreSQL database/least-privilege role → empty target schema → import supported entities → validate workflows/credentials/executions/settings → switch DB and Queue Mode with Redis + same versioned Main/Worker + preserved encryption key → start one worker and test → scale. Preserve old SQLite volume for immediate rollback. Keep `crm_state` entirely untouched.


# N8N 2.x BINARY DATA MODE CORRECTION — 2026-11-11

Corrected against official current n8n binary-data docs: unset `N8N_DEFAULT_BINARY_DATA_MODE` means `default`, and `default` stores binary data in memory. `N8N_AVAILABLE_BINARY_DATA_MODES=filesystem` is the available-mode list, not the selected default. Queue Mode does not support filesystem. For a shared, durable binary path across Main/Workers, test `N8N_DEFAULT_BINARY_DATA_MODE=database`; the documented default per-file limit is 512 MiB (maximum 1024 MiB). The cold archive had no `binaryData/` entries, and the exported `binary_data` table had 0 rows, consistent with no persisted file-based binary store at backup time. The active image-processing `aliagha` workflow still requires a binary-flow test before selecting the mode. No binary mode was changed.

# N8N ENTITY EXPORT — OWNER-RUN RESULT — 2026-11-11

The owner successfully ran n8n 2.45.7 `export:entities` with execution-history data tables enabled. CLI reported **195 tables processed and 10,528 entities exported**, including 36 user Data Tables / 797 Data Table rows, 260 workflows, 41 credentials, 1,368 executions and 1,368 execution_data records, plus history/dependency/settings/system tables. The CLI printed a warning that this feature is under development, then reported task completed successfully.
- Docker copy completed successfully: **405 MB copied**, host folder reports **385.99 MB**.
- Local path: `D:\automation_project\backups\n8n_entities_20261111_090223` (contains `entities.zip`).
- The export and copy were run while n8n was up. The ZIP has **not yet been independently tested** and the backup is **not a substitute for a consistent cold copy of the whole `automation_project_n8n_storage` volume**.
- Export contains sensitive encrypted credentials and account/API material. It remains local; do not upload to GitHub/chat or share it. Its bytes/content/hash are not stored in this repository.
- No database import, Compose edit, Docker service restart, Redis deployment, worker, n8n DB migration, workflow, Qdrant, or CRM mutation occurred.

Next: verify `entities.zip` can be read and record its SHA-256; then make a consistent cold copy of the entire `/home/node/.n8n` mounted volume by briefly stopping only n8n, copying from the stopped container, and always starting n8n again in a finally block. Back up the redacted Compose source and private local `.env` alongside it. Only after that independent rollback point exists should we validate target Postgres and prepare the SQLite→Postgres import rehearsal. Never modify `crm_state`.




# 2026-11-13 — ZERO-DOWNTIME DUAL-ENVIRONMENT REQUIREMENT (HARD GATE)

Owner clarified that the intended result is two parallel environments with synchronization and an alternate/failover route, while the currently running agent must not be interrupted even briefly. Local host resources are limited. This supersedes the previous one-way SQLite→PostgreSQL cutover-first assumption. No production migration, n8n stop/restart, Compose edit, Redis/Worker deployment, workflow change, or production DB mutation is authorized. The 2026-11-11 cold backup did briefly stop/restart n8n; its post-check was running, but we cannot claim the other agent was unaffected.

Current production A remains authoritative and untouched. The n8n_migration_test import attempts so far failed at PostgreSQL authentication before DB initialization; no successful import is evidenced. The latest PowerShell failure came from stripping the wrong number of prefix characters (Substring(21) rather than $prefix.Length). Before any retry, inspect staging non-system schemas read-only. Never touch crm_state.

Architecture distinction: n8n Queue Mode is one logical deployment (Main + Redis + Workers, one shared PostgreSQL database); distributed mode over SQLite is unsupported. Multi-main leader-election HA is Enterprise-only. SQLite→Postgres Export/Import is a migration snapshot, not continuous bidirectional replication. Two independent production copies with duplicate active webhooks/schedules risk duplicate side effects and split-brain. See N8N_ZERO_DOWNTIME_DUAL_ENVIRONMENT_REQUIREMENTS_2026-11-13.md.

## 2026-11-14 — Owner-provided runtime observation

- Read-only Docker output supplied by owner: n8n_core uses docker.n8n.io/n8nio/n8n:2.45.7 and was Up 15 hours; crm-postgres uses postgres:17-alpine and was Up 15 hours (healthy); qdrant was Up 15 hours.
- Owner checked that /home/node/.n8n/config exists and that an encryptionKey property is present. The value was not accessed or retained.
- Point-in-time process status and presence of the key property do not prove durable backup/restore or decryptability of every stored credential.
- No live runtime/database/config/credential mutation was made by this documentation update.


# 2026-11-14 — Current Phase 4 blocker: Google Sheets credential reconnect

Owner-provided runtime output: n8n 2.45.7 container up 15 hours, PostgreSQL healthy, Qdrant up; /home/node/.n8n/config exists and contains the encryptionKey property (secret not read).

Phase 4 acceptance check: Test_Run_ID PH4-SMSIR-DELIVERY-REPORT-CONTRACT-2026-11-10-02 was already present and passed 18/18. No duplicate rerun.

Fresh read-only source audit execution 5101 failed at Read Business_Profile Only with credential-invalid: the Google Sheets account credential must be reconnected. The audit did not read other tabs and made no write. Treat current blocker as OAuth reauthorization, not DNS. Do not repeat source/metadata read until the owner reconnects credential Google Sheets account. No Sheets, Registry, provider, workflow, runtime or database state was mutated.


# 2026-11-14 — Operational tables and workflow locks rechecked

- Read-only live search returned 34 Phase4 Data Tables and 95 Phase 4 workflows.
- Main n8n crm phase 4 is inactive (504 nodes); Sender Adapter inactive (48 nodes); Delivery Report Poller inactive (46 nodes); Cleanup inactive (14 nodes). All sender POST and report GET HTTP nodes remain disabled.
- Exact read-only count queries returned zero rows for Business Config Registry, Outbound Line Registry, Message Template Registry, Contact Permissions, Followup Action Queue, Message Attempts, Delivery Receipts, and Manual Recovery Queue.
- Acceptance evidence table reads were attempted twice and failed at MCP transport with UNAVAILABLE / Connection failed. This is an access failure, not a finding about table contents; no write occurred.
- Google Sheets audit execution 5101 remains blocked because existing Google Sheets account OAuth needs reconnection.
- Preserve no-send/no-activation posture. Do not repeat successful 18/18 report-contract test.


# PHASE 4 — LIVE GOOGLE SHEETS SOURCE AUDIT — 2026-11-14

- Owner reports Google Sheets fixed; the existing read-only audit now executes successfully. n8n MCP read-only access is available again.
- Business Knowledge Source Audit (QH3UpAIMnbA5EB6m), execution 5102: success. Business_Profile data rows = 0; Pilot_Business_Config data rows = 0; Data_Dictionary was read. No customer data was read; no Qdrant or Sheet write occurred.
- Metadata Contract Summary (uplBvYZyrXXwZJsw), execution 5104: success; 276 Data_Dictionary rows, 148 Schema_Crosswalk rows. Permissions: 110 OPEN + 38 MAPPED, and all 148 have Read_Allowed=false and Write_Allowed=false.
- Business_Profile: 29 fields, 7 ACTIVE / 22 OPEN; privacy 2 PUBLIC, 25 INTERNAL, 2 CONFIDENTIAL. Pilot_Business_Config: 20 fields, 8 ACTIVE / 12 OPEN; all INTERNAL. ACTIVE status does not grant access or external-AI permission.
- Existing Business Source Readiness Batch Read workflow has saveManualExecutions=false; its execution 5103 could not be retrieved from execution history. No setting was changed and its result is not used as evidence.
- Gate 0 is now blocked on missing source rows and explicit field-level permissions, not OAuth. Keep all Crosswalk permission flags false, all 49 fields staged only, and all three Phase 4 operational registries empty pending evidence/approval.
- No Sheet/Crosswalk/Registry mutation, workflow setting/edit, Qdrant write, Provider API call, SMS, activation, publish, Docker/runtime change or database mutation occurred in this audit.

# PHASE 4 — ACCEPTANCE EVIDENCE RECONCILIATION — 2026-11-14

- Outbound sender synthetic acceptance: latest 10/10 pass; no Provider call or real send. Invalid recipient, missing consent, STOP, stale consent, unapproved template and unverified line blocks are represented.
- Template resolver: latest pass; delivery report normalizer 18/18; delivery report poller integration 10/10 and hard-lock test 5042 1/1; inbound command 25/25; inbound processor latest 8/8; inbound sender resolver latest 15/15; line routing 5/5; receive ID precision 4/4. These are previously persisted test results, not re-executed in this pass.
- PostgreSQL claim/lease cases: first claim claimed, repeat before expiry not claimed, reclaim after expiry claimed at attempt 2. Idempotency records cover sequential replay, concurrent/synchronized races, cross-endpoint replay and atomic single-winner claim.
- Inbox ledger setup and final audit passed. Required schema/table/primary key/processing index/lease columns exist; raw message/phone columns do not; final ledger and synthetic fixture counts are zero. Latest cleanup is verified_clean with zero remaining rows; one earlier failed cleanup row is historical and superseded.
- Initial PostgreSQL schema probe at 2026-11-09 12:15Z found Phase4_Schema_Exists=false before the ledger setup. Later setup at 2026-11-09 19:31Z and final audits passed; the earlier probe is not a current blocker.
- Owner inbound live probe evidence: HTTP 200 / API status 1 but total records = 0, owner number field not recognized and no owner-number matches; raw message and phone not stored. Separate production diagnostic history reports endpoint accessible/no recent records. This does not prove outbound entitlement or report GET permission.
- Inbound Line Registry and Inbound Invitation Registry currently contain 0 rows. Business source tabs are empty and all 148 Crosswalk rows still deny read/write. Business Config, outbound line, message template, contact permission and other operational tables remain empty under prior exact count reads.
- Production report GET entitlement, retention/latency and rate/poll limits remain unverified. Keep Poller GET nodes disabled.
- No acceptance test rerun, source or Registry write, Provider send, SMS, workflow activation/publish, Qdrant mutation, runtime/container or database change occurred during this evidence review.

# GATE 0 — EXTERNAL AI PERMISSION SCHEMA GAP — 2026-11-14

- Live Data_Dictionary schema has 17 fields and no External_AI_Allowed / explicit external-model processing permission column.
- Live Schema_Crosswalk schema has 16 fields, including Read_Allowed, Write_Allowed, Consumer and Notes, but no independent purpose/recipient/external-AI approval field.
- Therefore PUBLIC, ACTIVE, MAPPED, Consumer text or Notes are not external-AI authorization. Before Qdrant indexing or external LLM/embedding, require a separately governed field allowlist and purpose/recipient/processor approval with tenant, provider/destination, retention/region, validity, approver and evidence reference.
- Apply the same deny-by-default governance envelope to Business_Profile and Pilot_Business_Config. Their field ownership remains separate. Keep read, write and external-model processing as three distinct permissions.

# PHASE 4 — MINIMUM REQUIRED BUSINESS SOURCE FIELDS — 2026-11-14

- Business_Profile minimum required fields: Business_ID (GLOBAL primary key), Public_Business_Name (PUBLIC), Business_Category (PUBLIC).
- Pilot_Business_Config minimum required fields: same Business_ID (business-scoped primary key), Config_Version, Status, Price_Currency_Unit.
- Business_ID must be identical across both tabs. Exactly one active Pilot_Business_Config row per Business_ID.
- Status's description names active/suspended/expired but no exact enum is defined; do not invent values. Optional confidential fields are not needed for the first valid record.
- These seven values are data prerequisites only; all source permissions remain denied until exact field/purpose approval.

# PHASE 4 — MINIMUM SAFE-SOURCE RECHECK — 2026-11-15

- Saved execution 5102 re-read: Business_Profile dataRows=0; Pilot_Business_Config dataRows=0; activeStatusRows=0; sourceRowsExposed=false; customerSheetsRead=false; qdrantWritten=false.
- Public_Business_Name and Business_Category are PUBLIC/ACTIVE but haveExplicitIndexPermission=false. They are not yet eligible for Qdrant or external LLM processing. INTERNAL and OPEN fields remain blocked.
- No nodes/tests are needed now. Next step is owner-provided seven required source values and then one read-only validation. Do not write Crosswalk or Registry before exact field-level permissions; no Qdrant write, Provider call, SMS or activation.

# PHASE 1 / PHASE 4 — LEAST-PRIVILEGE CAPABILITY MATRIX UPDATE (2026-11-17)

- Added `PHASE1_BUSINESS_REGISTRY_AND_PHASE4_CONFIG_LEAST_PRIVILEGE_CAPABILITY_MATRIX_DRAFT_2026-11-17.md`.
- Static review confirms existing principals: `crm_owner` (NOLOGIN object owner), `crm_migrator` (controlled migration identity with exact M003/M004 operator grants), and `crm_runtime` (exact M002/M003 runtime EXECUTE allowlist plus bounded M004 identity-review listing; no direct table DML/DDL).
- Future Business Registry, channel-account admin, Config editor/approver/runtime reader, Business/Platform retention, and audit-reader capabilities have no approved physical roles or grants. They remain proposal-only and must not be assigned to `crm_migrator` or `crm_runtime` by convenience.
- New release blocker: `database/migrations/005_phase1_provider_update_poll_state.sql` exists and contains an embedded 005 migration identifier/function grant, but the current migration README, sandbox and CI manifests enumerate only M001–M004. The planned M005 is retention and M006 is polling. The artifact's disposition must be decided before any migration runner/manifest update; it was not executed or altered.
- Evidence source was static repository inspection only. No live DB query, SQL execution, role/grant/credential creation, workflow/Sheet/provider/Qdrant/Docker/runtime change or test rerun occurred.
- DEC-14 added to the Decision Register and remains OPEN pending owner decisions about principal authority, separation of duties, role/grant shape and the unmanifested migration-005 file.


# PHASE 1 / PHASE 4 — LEGACY POLL-STATE MIGRATION COMPATIBILITY REVIEW (2026-11-17)

- Targeted source review of `database/migrations/005_phase1_provider_update_poll_state.sql` confirms it computes the next offset from M003's `provider_update_cursors.last_contiguous_update_id + 1`. If the next expected journal row exists with `handling_status='received'`, it returns `journal_pending` / `poll_allowed=false` and requires CRM processing before another poll.
- This conflicts with the newer M006 design's independent `safe_ack_update_id`, which tracks durable contiguous journal/conflict evidence separately from later business processing. The two cursor meanings must not be mixed.
- Recommendation (not owner-approved): treat the unmanifested 005 SQL as a superseded legacy prototype; quarantine/exclude it from all migration manifests; do not execute, rename directly to M006 or transplant its function. Any required read API should be re-authored against the M006 poll cursor/safe-ack contract. The file remains untouched pending owner archive/removal decision.
- Updated the capability matrix, DEC-14, migration-order contract and consolidated implementation spec with this compatibility finding. No SQL execution, file movement/rename, migration manifest edit, test rerun or runtime operation occurred.


# CURRENT STATE ADDENDUM — Control-plane API and authorization contract — 2026-11-17

- Added `PHASE1_PHASE4_CONTROL_PLANE_API_AUTHORIZATION_AND_ACCEPTANCE_CONTRACT_DRAFT_2026-11-17.md`, unifying logical operations and trust/authorization boundaries for Business Registry, channel accounts, Config revisions, M005 retention and M006 poll safe-ack.
- Added proposed focused security/API cases API-01…API-21 (local draft labels only; not additions to the frozen acceptance register).
- The contract confirms that caller-supplied Business_ID/actor/approval strings are not authority; runtime scope must come from trusted channel/workflow binding; configuration JSON does not grant access; writes require atomic transactions and exact idempotency.
- M006's current crm_runtime poll-worker and crm_migrator operator assignments remain provisional and require owner approval before grants. The unmanifested migration-005 poll-state SQL remains untouched and excluded from the intended sequence pending owner disposition.
- Updated DEC-15, the least-privilege capability matrix and the consolidated technical spec with references to the contract.
- Static document reconciliation only. No tests, SQL, DB, migration manifest, roles/grants, Sheets, workflows, credentials, customer data, Qdrant, SMS.ir/Bale, Docker or runtime changed.


# CURRENT STATE ADDENDUM — Questionnaire-only business onboarding adopted as design — 2026-11-17

- Added `PHASE1_PHASE4_BUSINESS_INTAKE_QUESTIONNAIRE_AND_INTERNAL_DECISION_GOVERNANCE_FRAMEWORK_DRAFT_2026-11-17.md` with 38 ready-to-send business questions, answer classification, required/conditional/optional behavior, no-secret/no-customer-data limits, internal Decision Packet, immutable revision/change procedure and operator-led setup/release sequence.
- DEC-16 records the intended model: the business owner/respondent receives no login, panel, API, Sheet, PostgreSQL, n8n, credential or provider access. The platform operator collects answers and personalizes a bounded per-business Config.
- Prior "owner decisions" are reclassified into Business Intake Inputs, Operator Setup Tasks, Platform Governance Decisions and Internal Architecture Decisions. Respondent confirmation validates facts/preferences only; it never grants permission or releases production.
- Proposed M005 Business-scoped classes for durable intake evidence: `business_intake_answer_snapshot` and `business_intake_decision_audit`. Candidate names only; no retention durations or persistence authority selected.
- API contract, least-privilege matrix, consolidated spec, decision register and fast-track recommendation were clarified.
- Design/document update only. No questionnaire was sent, no answers/customer data collected, no external form/panel created, no Sheet/DB/role/grant/workflow/credential/provider/Qdrant/Docker/runtime mutation occurred and no tests were executed.


# CURRENT STATE ADDENDUM — Intake-to-Sheets mapping prepared — 2026-11-17

- Added `PHASE1_PHASE4_QUESTIONNAIRE_TO_BUSINESS_SHEETS_FIELD_MAPPING_MATRIX_DRAFT_2026-11-17.md` mapping all 38 questionnaire questions against the verified 20 Pilot_Business_Config fields and the Business_Profile semantic scope.
- Business_Profile exact field names remain intentionally unguessed; its 29 actual headers must be re-read from the selected workbook/tab when the platform operator connects or creates it. No source values were read.
- Correctly separated requested channels (Q16) from Enabled_Domains; Q16 grants no channel/provider capability. Post-purchase trigger/timing and escalation remain separate schema requirements, not stuffed into the narrow Business_Policies_JSON.
- Updated questionnaire Q11 to explicitly collect the customer-facing price currency and unit. Unknown currency/unit blocks price answers; the example IRR is not assumed.
- No workbook/tab was selected or changed, no Data_Dictionary/Crosswalk row changed, and all current Crosswalk Read/Write flags remain FALSE.


# CURRENT STATE ADDENDUM — Persian business intake questionnaire prepared — 2026-11-17

- Added `BUSINESS_INTAKE_QUESTIONNAIRE_FA_V1_2026-11-17.md`, a Persian respondent-facing rendering of the 38-question intake v1 with stable Q01–Q38 IDs, required/conditional/optional labels, currency/unit clarification, and no-credentials/no-customer-data warnings.
- It is a document template only. No form or panel was created and no business respondent was contacted.
- The canonical governance framework and question-to-Sheets mapping remain the source for classification, field mapping, change history and operator-only setup.


# CURRENT STATE ADDENDUM — Bounded business intake V2 prepared — 2026-11-17

- Added BUSINESS_INTAKE_QUESTIONNAIRE_FA_V2_BOUNDED_2026-11-17.md as the current Persian respondent questionnaire draft. It retains Q01–Q38 and changes answers to fixed choices, structured lists, explicit character/count limits, numeric ranges and time-picker steps.
- Added PHASE1_PHASE4_BOUNDED_BUSINESS_INTAKE_SCHEMA_AND_VALIDATION_RULES_DRAFT_2026-11-17.md with the question-by-question validation matrix and platform-vs-business limit behavior.
- V1 is marked superseded for new intake and retained only as design history.
- Key proposed limits include: at most 3 goals/languages; up to 20 branches and 30 initial catalogue items; 5 offers/channels/post-purchase event types; 15 FAQs; 2 contact windows/day of 1–8 hours; follow-up offsets bounded to 1–365 days after purchase, 1–90 days before due date and 1–180 days after service; finite weekly contact preferences with no unlimited option.
- "Other" is review-only. It cannot add catalogue entries, rules, channels, permissions or capabilities. Platform safety and consent rules cannot be removed by respondent choices.
- No form/panel was created, no real business was contacted, no live Sheet/metadata/DB/role/grant/workflow/credential/provider/Qdrant/Docker/runtime changed, and no tests were executed.


# CURRENT STATE ADDENDUM — Simplified Persian business intake V3 (2026-11-17)

- Added BUSINESS_INTAKE_QUESTIONNAIRE_FA_V3_SIMPLE_2026-11-17.md and PHASE1_PHASE4_SIMPLE_BUSINESS_INTAKE_SCHEMA_AND_OWNER_CONFIRMATION_FLOW_DRAFT_2026-11-17.md.
- The active respondent questionnaire is now 10 basic questions, in Persian only. Business owners provide business name/description, city and primary address only, opening hours, principal products/services, high-level expected help, response tone/length, a bounded weekly follow-up preference, and availability status of official business information.
- No service coverage radius, postcode territory, neighborhood list or geographic boundary is requested. Only the primary city/address is collected initially; additional branch addresses are deferred until a real feature needs them.
- Business owners do not choose language, channels, sender/provider/template, human roles/routes, specialist escalation triggers, post-purchase event taxonomy/timing, message purpose, customer groups, technical data schema, IDs, sources, permissions, credentials, executable business rules or release settings.
- Those decisions are operator/platform-owned. The platform prepares a proposed configuration first, then sends a summary to the business owner for factual/preference confirmation. That confirmation is not a technical authorization or send/release permission.
- V2 and its 38-question validation contract are marked superseded and retained only for history. DEC-18 records the new product decision. The governance framework and mapping matrix now include V3.
- No live form/panel, external access, real data collection, Sheet/header/Data_Dictionary/Crosswalk change, DB/role/grant/workflow/credential/provider/Qdrant/Docker/runtime mutation occurred. No test suite was executed.


# CURRENT STATE ADDENDUM — V3 synthetic acceptance matrix prepared (2026-11-17)

- Added PHASE1_PHASE4_BUSINESS_INTAKE_V3_SYNTHETIC_ACCEPTANCE_TEST_PLAN_DRAFT_2026-11-17.md with 30 synthetic acceptance cases across input limits, city/address-only location, hours, product/service count, high-level capability choices, tone/length, message preference caps, source-readiness claims, unknown fields, and two-stage owner confirmation.
- The matrix explicitly tests that respondent confirmation cannot grant source/provider permissions, consent, outbound authorization or production release.
- 0/30 cases have been executed. No live validator or form is present in this design pass; all cases remain planned.
- No Sheet, DB, n8n, credential, provider, Qdrant, Docker, runtime or real business/customer data was touched.


# CURRENT STATE ADDENDUM — No industry taxonomy and V3 intake validation passed (2026-11-17)

- DEC-19: V3 does not ask for or assign a business-industry/business-type category. Q02 preserves the business's own bounded description as supplied. No per-industry catalogue or per-business category mapping is built at this stage.
- Q05 remains a short owner-written list of principal products/services, without category fields. The four Q06 options describe broad expected outcomes, not industry taxonomy.
- Updated the questionnaire, validation contract, mapping matrix, governance framework and V3 acceptance cases to remove the operator-classification step.
- Extended the V3 synthetic acceptance matrix to 34 cases. Final local run: 34/34 PASS, 0 FAIL. Includes confirmation isolation, no-consent send blocking, unknown category-field rejection and malformed type rejection.
- This was local validation using synthetic fixtures only; no live form, n8n, Sheet, DB, provider, workflow, credential, customer or business data was accessed or changed.


# CURRENT STATE ADDENDUM — Owner confirmation summary template prepared (2026-11-17)

- Added BUSINESS_INTAKE_V3_OWNER_CONFIRMATION_SUMMARY_FA_TEMPLATE_DRAFT_2026-11-17.md, a Persian-only, owner-facing summary to be sent only after internal review and preparation of a proposed configuration.
- The summary displays the respondent's own business description without industry/category/tag assignment; it includes basic facts, preferences, proposed capabilities, unresolved items and a simple confirm/correct/unknown response.
- It excludes internal Business_ID, sheet/tab/column names, source locators, roles, credentials, permissions, provider/template identifiers, customer data, internal logs and release controls.
- Owner confirmation remains limited to factual and preference confirmation; internal technical authorization, consent, source permission and release approval stay separate.
- The V3 synthetic validator completed 34/34 cases PASS locally; the result is recorded in the V3 acceptance test plan. No live form or external system was used.


# CURRENT STATE ADDENDUM — Exact V3 source headers and required-field conflicts (2026-11-17)

- Queried the actual Google Sheets resource picker for the intended workbook and selected tabs. Exact IDs: workbook 1yP0RIszbpC1poyGEsdLu-POoGC3Hw4wesEA_W0Ej4PY; Business_Profile gid 1413121223; Pilot_Business_Config gid 749750251; Data_Dictionary gid 1565046222; Schema_Crosswalk gid 2053463723.
- Retrieved header names only: Business_Profile 29, Pilot_Business_Config 20, Data_Dictionary 16. No business profile/config or customer rows were read in this header pass.
- Updated the inactive read-only Business Knowledge Source Audit workflow (QH3UpAIMnbA5EB6m) to use the actual workbook and list-mode selected tabs. Updated the inactive Metadata Contract Summary workflow (uplBvYZyrXXwZJsw) the same way. Neither workflow was executed in this pass; both remain inactive. Ranges and logic are unchanged.
- Exact V3 mapping is now in section 11 of the Questionnaire-to-Sheets matrix. Only Q01 has a straightforward current target (Business_Profile.Public_Business_Name). Q02/Q04/Q05 headers exist but their metadata is OPEN; Q03 has no dedicated City/Address header; Q06/Q10 remain intake-only; Q07/Q08 await a bounded response-style schema; Q09 is only a proposal and must not overwrite Policy Admin-owned Business_Policies_JSON.
- Critical compatibility blockers identified from saved metadata audit execution 5104 (2026-11-15): Business_Profile.Business_Category and Pilot_Business_Config.Price_Currency_Unit are both Required=True and Nullable=False. V3 deliberately asks for neither category nor price/currency. DEC-20 and DEC-21 record recommended internal schema changes; no live metadata was changed and no fabricated defaults are permitted.
- The 148 Crosswalk rows were not re-read in this pass; latest saved evidence continues to show Read_Allowed=False and Write_Allowed=False for all existing rows. Refresh metadata and permissions before any future write.


# CURRENT STATE ADDENDUM — Flexible internal business interpretation and bias controls (2026-11-17)

- User clarified that the platform team should determine how to understand each business internally, but must not depend on a narrow/predefined industry list. This is recorded as DEC-22.
- Respondent intake remains simple: the owner provides a natural-language description and actual principal products/services; no category selector is added.
- Internal interpretation may be a short, open-vocabulary, multi-faceted description built from Q02/Q05/Q06, with traceable evidence, explicit unknowns, operator review and correction. It is not a fixed taxonomy or mandatory one-label assignment.
- Added PHASE1_PHASE4_INTERNAL_BUSINESS_INTERPRETATION_AND_BIAS_CONTROL_CONTRACT_DRAFT_2026-11-17.md.
- DEC-23 refines the storage rule: keep Business_Profile.Business_Category required and populate it with a concise, operator-approved open-text descriptor based on Q02/Q05. It is not a fixed taxonomy. The richer internal interpretation remains separate; no Business_Category schema change is required solely for V3.
- Extended V3 acceptance matrix to 38 cases. The earlier 34 cases passed; 4 new bias-control cases are pending and must not be reported as passed yet.
- No live schema, Sheet values, Data_Dictionary, Crosswalk permissions, workflow runtime, DB, provider, Qdrant, credentials or production behavior changed.


# CURRENT STATE ADDENDUM — DEC-23 open-text Business_Category resolution (2026-11-17)

- The latest user clarification supersedes the earlier suggestion to make Business_Category optional. The business owner does not choose a category, but the platform/operator creates a concise, open-vocabulary descriptor from explicit Q02/Q05 facts.
- Keep the existing Business_Profile.Business_Category field Required=True / Nullable=False. Do not add a fixed industry taxonomy, enum list, OTHER or UNCLASSIFIED default.
- The value is public-facing, so it must be concise, neutral, supported by explicit facts and operator-approved before writing. If evidence is insufficient, ask one focused clarification.
- The detailed internal interpretation is separate; neither it nor the public descriptor independently activates features, workflows, permissions, policies, providers or outbound sending.
- A model may suggest wording only where exact field-level external-processing approval exists; otherwise the operator derives the descriptor from the submitted facts.
- DEC-23 resolves the previous Business_Category schema blocker. Price_Currency_Unit remains a separate required-field compatibility issue for base Config.


# CURRENT STATE ADDENDUM — DEC-24 inventory-sourced price currency/denomination (2026-11-17)

- User clarified that the system must always align currency and amount denomination with our own authoritative inventory/price data. The business owner's verbal/self-reported currency is not authoritative.
- Added DEC-24. The simple V3 form does not ask the owner for currency or denomination. Q10 only records whether a price list exists/is ready; it is not evidence of currency, unit, source or price correctness.
- Pilot_Business_Config.Price_Currency_Unit remains Required=True / Nullable=False. It must be populated from the operator-selected and verified inventory/price master, never from a respondent statement, country/address guess or example value.
- If inventory contains prices and units, use those exact source fields. If inventory stores quantity only, use a formally designated price master reconciled to inventory. If unit/scale is ambiguous or sources conflict, block price use/config finalization until reconciled.
- Added an approved design requirement to separate currency identity, source denomination, amount scale/precision, unit-profile version, source field/system, effective date and verification evidence. The existing STRING serialization is still undefined; do not write a value until that contract is approved.
- Added PHASE1_PHASE4_INVENTORY_PRICE_CURRENCY_UNIT_ACCEPTANCE_TEST_PLAN_DRAFT_2026-11-17.md with 14 synthetic cases; 0/14 executed.
- Updated V3 questionnaire Q10 note, Q-to-Sheets mapping, operator/business confirmation summary and internal business interpretation contract.
- Currency context checked: Bundesbank describes Iran's currency as IRR and Toman as 10 Iranian rials; Reuters reports an approved four-zero redenomination with preparation and transition rather than instant change. These points are used only to justify versioned denomination metadata, not to set a business's current unit.
- No inventory/price/customer rows, source values, Sheets values, Data_Dictionary, Crosswalk permissions, database, provider, Qdrant, workflow runtime or production behavior were changed/read.

# CURRENT STATE ADDENDUM — DEC-25 price-profile compatibility audit (2026-11-17)

- Read-only static inspection found that synthetic price-response guards T-434/T-436/T-437 read legacy scalar currency strings; T-437 hardcodes `"تومان"` and does not prove authoritative inventory provenance.
- The `money-unit/v1` profile is not directly compatible with the current guard. Do not pass profile JSON/object as a display string. A strict adapter must validate source verification, exact Business_ID/item/scope, effective period, freshness, denomination and amount precision; a deterministic formatter supplies the locked price display to the LLM/guard.
- Main Phase 4 lifecycle flow remains price-free and protected by approved-fact rules; price/catalog intelligence remains a separate later extension.
- The additional isolated synthetic adapter reference-check passed CG-01…CG-12 (12/12), including rejection of bare `RIAL` and mismatched unit-definition evidence. Combined with the earlier isolated money-unit rules check, 28 + 12 reference cases have passed; neither is a live n8n/Sheets/DB/provider integration test.
- Currency-unit versioning was strengthened: avoid a timeless `RIAL` base; use source-evidenced, effective-dated denomination identifiers. New Rial/Qiran definitions must not be enabled without authoritative effective-date evidence and source support.
- Read-only revalidation of Data_Dictionary/Schema_Crosswalk still failed twice with `EAI_AGAIN` at `sheets.googleapis.com`; no third attempt was made. No metadata row, live inventory value, business/customer row, workflow, credential, permission, database or provider state was changed.
- New static compatibility audit: `PHASE1_PHASE4_PRICE_UNIT_PROFILE_TO_EXISTING_RESPONSE_GUARDS_COMPATIBILITY_AUDIT_DRAFT_2026-11-17.md`.

# CURRENT STATE ADDENDUM — DEC-24 source ownership refinement and metadata access blocker (2026-11-18)

- Clarified storage vs. value authority: keep the approved projection in `Pilot_Business_Config.Price_Currency_Unit`, but derive it only from the verified internal inventory price field, or a designated price master reconciled to inventory if inventory stores quantity only.
- Business Profile / Behavior Configuration is the logical configuration plane, not the authoritative source of the price amount. The respondent does not declare currency/unit; V3 Q10 is only a price-list readiness indicator. The old V1 Q11 is historical.
- The field remains Required=True / Nullable=False in the last verified metadata snapshot. Its old `Source_Of_Truth=Business Profile` and `Update_Method=MANUAL` semantics are superseded by DEC-24. Exact live metadata tokens and row ID are still unverified; no apply-ready row update was prepared.
- No `Business_Config_Master` Crosswalk row is created: it has no legacy source column for this field. The internal inventory/price source is a separate operator-selected and independently authorized source.
- V1 remains one active versioned money-unit profile per Business_ID/config revision. Multiple/ambiguous money units block price use rather than creating per-item/per-branch complexity.
- Updated metadata diff, field-lineage matrix, Crosswalk review, ownership reconciliation and intake governance to remove the owner-supplied currency interpretation.
- Latest read-only metadata workflow execution again failed at Data_Dictionary read with `EAI_AGAIN` for `sheets.googleapis.com`; two attempts this turn completed the required retry cycle. Stop further Sheets retries in this task. No Sheet values, live inventory, business/customer rows, Crosswalk flags, DB, credential, workflow definition, Qdrant or provider setting changed.

# CURRENT STATE ADDENDUM — DEC-24 operator verification evidence contract (2026-11-18)

- Added a minimal logical evidence payload binding a money-unit profile to Business_ID + Config_Version + approved source_binding_id + exact source field/schema version + unit definition + effective period + trusted verifier/time/evidence reference.
- This is not a new table or currency-only registry. Reuse the future approved source-binding and config-revision evidence mechanisms; only propose a new physical object if those mechanisms cannot represent the required proof and the owner approves a separate schema decision.
- No raw prices, customer records, credentials, tokens or private connection URLs belong in the evidence object.
- Synthetic evidence reference checks CE-01…CE-08 passed 8/8. Combined isolated reference checks now total MU 28/28 + CG 12/12 + CE 8/8 = 48/48. These are design/reference checks, not end-to-end integration tests.
- Google Sheets metadata revalidation remains blocked by DNS `EAI_AGAIN`; no live metadata or inventory source was read or changed.

# CURRENT STATE ADDENDUM — V3 bias-control cases closed (2026-11-18)

- V3-35…V3-38 were executed with synthetic inputs in an isolated reference-rule evaluator: 4/4 PASS.
- Coverage: identical business facts produce the same interpretation despite different names/cities; genuinely ambiguous descriptions require clarification while evidence-supported multi-faceted descriptions remain allowed; unsupported commercial claims are rejected; no Business_Category value is written before operator approval.
- The V3 acceptance plan now records 34 previously accepted cases + 4 new reference checks = 38/38 accepted. The four new checks were not a live form, workflow, database or provider integration test.
- No real business/customer data, Google Sheet, DB, permission, source binding, n8n workflow, provider or runtime was used or changed by these checks.

# CURRENT STATE ADDENDUM — DEC-26 personal-device SMS preflight and one-time authorization contract (2026-11-18)

- Created inactive manual-only workflow `SMS.ir — Production Preflight (Read Only, No Inbound)`, ID `oKNd6uVsOgo0wkjB`. Manual execution `5114` succeeded: GET credit HTTP 200/API status 1/value 10; GET lines HTTP 200/API status 1/one line. Line ID omitted. Workflow reads no inbound messages and performs no POST, writes or SMS sends.
- Internal `Phase4_Outbound_Line_Registry` row count = 0; `Phase4_Message_Template_Registry` row count = 0. The account API line is not yet an approved internal sender registration. Credit value 10 has no established unit/cost interpretation.
- Added `PHASE4_ONE_TIME_PERSONAL_DEVICE_SMOKE_TEST_AUTHORIZATION_AND_DELIVERY_CONTRACT_DRAFT_2026-11-18.md`: exact approval bound to recipient, message fingerprint, sender line, approved template/method, one-off permission, cost cap, Attempt and atomic reservation; one message/one attempt, no retries/fallback/bulk; accepted vs reported delivered vs owner-confirmed handset receipt separated.
- Local synthetic reference checks passed OT-01…OT-28 + OS-01…OS-04 + DR-01…DR-04 = 36/36. Not an n8n dispatch/provider/DB integration test and does not prove atomic Attempt reservation.
- Current blockers: outbound line registration, message template registration, exact message cost, personal recipient permission and atomic single-use reservation. Sender POST nodes remain disabled; manual send authorization remains false. No SMS was sent.

# CURRENT STATE ADDENDUM — DEC-26 Sender Adapter atomicity audit (2026-11-18)

- Read-only inspection of `zYwfMU6WC4HgqDc2` found that its validator trusts input booleans `claim_verified`, `dispatch_authorized`, and `attempt_persisted`; it does not itself implement atomic one-time reservation.
- `Hard Lock — Send Authorization Forced False` permanently sets `manual_send_authorized=false`; the POST gate requires true, so POST branches remain blocked.
- Parent Attempt conditional update/readback by Attempt_ID + Business_ID + Action_Candidate_ID + Claim_Token + prepared status verifies exact no-send finalization only. One synthetic insert/readback test does not prove concurrent atomicity or unique idempotency.
- Atomic one-time reservation is therefore still NOT PROVEN. No workflow or Data Table was changed; all POST nodes and hard lock remain untouched.

# CURRENT STATE ADDENDUM — Phase 4 queue-claim sequential replay evidence (2026-11-19)

- Executed the existing synthetic Concurrent Claim Owner A/B test path in inactive `n8n crm phase 4` using one synthetic row in `Phase4_Followup_Action_Queue`.
- Execution 5127 (A) updated one row and persisted token A. Execution 5128 (B) returned zero updated rows and read back token A unchanged. Both workflows overlapped, but the actual Data Table update nodes did not: A's node ended 646 ms before B's node began.
- Thus sequential replay exclusion is verified for this exact synthetic conditional-update path; true simultaneous database-update atomicity is still OPEN. The test's readback checks are per-execution, not an aggregate synchronized pair assertion.
- Cleanup execution 5129 passed; the cleanup path read zero remaining rows and an independent exact-filter query also returned count 0. The row stayed `not_sent`; no sender/POST/provider branch was called and no SMS was sent.
- This queue-claim evidence does not implement the separate one-time Authorization_ID compare-and-set bound to exact preview details. `manual_send_authorized=false` and all POST-node disablements remain unchanged.
- Next proof required: synchronize two independent claim-update nodes at a common barrier and assert exactly one update winner at the same time; or test the approved canonical PostgreSQL claim primitive on a disposable database after its release gates. No live DB or provider test is authorized by this evidence.

# CURRENT STATE ADDENDUM — canonical Outbox compatibility and static review (2026-11-19)

- Read-only inspection of canonical shared Migration 001/002 and database/functions/002_phase1_atomic_runtime_api_contract.md completed.
- Structural source checks passed 15/15: scoped send idempotency constraints; one intent per Guard result; Guard-approved-only creation; trusted conversation-derived recipient and persisted-Guard-derived body; advisory idempotency locks; enabled/verified account and current identity checks; conditional pending→attempting update; stale attempt→unknown with SKIP LOCKED; locked provider outcomes; account-scoped receipt idempotency; SQL/provider I/O separation.
- This is not PostgreSQL execution, two-session concurrency, role/grant validation or live deployment evidence. Migrations 001/002 remain unexecuted and owner-gated.
- The standard Outbox is not valid for the personal-device test: it requires a real Guard-approved response result and derives recipient/body from a trusted conversation. Do not fabricate customer/inbound/Guard records or loosen the API. Any one-time operator SMS capability needs a distinct owner-approved control-plane permission; none exists or was created.
- OBR-01…OBR-06 two-session PostgreSQL acceptance cases are defined but NOT RUN. No SQL, DB, roles, grants, migration, workflow, provider, Sheet or customer record was changed.

# CURRENT STATE ADDENDUM — SMS.ir method-aware route contract (2026-11-19)

- New first-party SMS.ir docs/SDK review distinguishes Verify and Bulk: Verify is a template/service-route method with mobile + templateId + named parameters and no numeric lineNumber field in its request; Bulk is free-text and requires an explicit numeric lineNumber.
- Internal route evidence is method-specific: Verify requires exact template/parameter schema plus service-route/audience/content-purpose approval; Bulk requires a current API line plus matching enabled/verified Outbound Line Registry entry and purpose approval.
- A line returned from GET /v1/line is not proof that a Verify service route is approved. Do not inject numeric lineNumber into Verify. Do not auto-fallback between methods or use the legacy URL/query-credential method.
- SMS.ir's own OTP page says custom templates can be used beyond only numeric OTP, while still subject to service-line/account/content-purpose rules.
- Added method-aware contract PHASE4_SMSIR_METHOD_AWARE_REQUEST_RESPONSE_CONTRACT_DRAFT_2026-11-19.md; one-time smoke contract section 17 now supersedes the earlier generic line requirement.
- Synthetic method-aware checks passed 22/22. Not a live SMS.ir or n8n test.
- Production GET preflight still only proves authenticated credit/line read access. Raw credit value 10 remains semantically unverified for this account; GET /line returned one numeric line (identity remains masked). Internal Outbound Line and Template Registries were previously observed at zero rows; no refreshed registry read was performed in this pass.
- Sender POST nodes disabled; manual_send_authorized=false; no SMS sent. No registry, workflow, credential, permission, DB or provider state changed.

# CURRENT STATE ADDENDUM — operator self-test authorization separated from customer consent (2026-11-19)

- The one-time personal-device test now uses a dedicated platform-owner test approval bound to the exact destination and preview; it must not use or create a Phase4_Contact_Permissions customer row.
- Owner destination ownership, the exact one-time approval, provider account/service-route policy, and atomic dispatch reservation are separate gates.
- Added four isolated reference checks for this boundary; 4/4 passed. Combined with the 22 method-aware SMS.ir checks, 26/26 reference checks passed. Not a live provider or n8n test.
- No customer permission row, registry record, workflow, provider request, database or credential was changed. Sender POST remains disabled and manual_send_authorized=false.

# CURRENT STATE ADDENDUM — SMS.ir Poller PII and event timestamp audit (2026-11-19)

- Read-only static audit completed for Poller `2rlMlzo1YZHG0Swq` and parent Receipt Reconciler `H1yPYnB5CYSSmrNz`.
- **PII risk:** SMS.ir report includes Mobile and MessageText. A later node strips them from normalized output, but the raw HTTP node runs first. Poller settings are `saveManualExecutions=true`, success/error save none, progress false, no explicit redactionPolicy. Manual live report execution may retain raw PII in child execution history. No live report was fetched. Do not manually run live report GET until manual data saving is disabled or exact-version redaction is validated.
- **Timestamp bug:** Poller builder changes missing provider DeliveryDateTime to poll time; parent Receipt Reconciler requires provider_event_at and also falls back to Date.now(). This may write false Provider_Event_At / Delivered_At values. For authenticated report lookup, preserve provider_event_at as null/blank; use Receipt_Received_At for platform observation time. Receipt table Provider_Event_At is optional string.
- `delivery_confirmed=true` for State 1 is provider-reported delivery, not owner-confirmed handset receipt; clarify the field semantic before any UI exposure.
- A 10-case isolated reference review passed 10/10 and reproduced timestamp fallback in PR-02…PR-08. State 8 remains unreconciled and null delivery state blocks. This is not deployed n8n integration.
- Audit file: `PHASE4_SMSIR_REPORT_POLL_PII_RETENTION_AND_EVENT_TIMESTAMP_AUDIT_DRAFT_2026-11-19.md`.
- No n8n nodes/settings, credentials, DB, tables, provider requests or report rows were changed. Poller and Reconciler remain inactive; GET nodes disabled; report hard lock closed.

# CURRENT STATE ADDENDUM — Redaction is visibility control, not at-rest minimization (2026-11-19)

- Updated the Poller PII audit after rechecking official n8n redaction documentation.
- Per-workflow execution redaction is available from n8n 2.16.0; instance-level enforcement from 2.26.0. Manual and production redaction are independent.
- Crucial limitation: redaction hides node payloads in the execution viewer/API but does not encrypt or change the underlying execution data stored in the database. Direct DB access can still read it.
- Therefore the Poller's `saveManualExecutions=true` risk cannot be solved solely by setting `redactionPolicy=manual-only`. Before any live report GET, either disable saving manual execution data on the live-capable path or separate live GET into a restricted production-only subworkflow with success/error execution data not saved. Redaction can be defense-in-depth only.
- Synthetic/manual report tests must stay isolated from provider GET and contain no real Mobile/MessageText.
- No workflow setting, DB data, node or provider endpoint was changed. Report GET remains disabled.

# CURRENT STATE ADDENDUM — Poller method-specific Verify/Bulk guard checked (2026-11-19)

- Read-only review confirmed the Poller account/route validator keeps Verify and Bulk separate.
- Verify: requires Pattern_Eligible, template ID, exact template sender-identity/route-reference match, and rejects any numeric Bulk line number.
- Bulk: requires Bulk_Eligible, valid numeric line and exact line-number match.
- Six synthetic route-guard cases PRM-01…PRM-06 passed 6/6. Not a live registry/provider test.
- This static method-routing question is closed. Remaining report blockers are manual execution PII retention and false event-time fallback when DeliveryDateTime is absent.
- No workflow, registry, provider or DB mutation was performed.

# CURRENT STATE ADDENDUM — receipt timestamp ownership and privacy path clarified (2026-11-19)

- Full trigger-path review refined the prior PII concern: Poller's manual trigger only builds synthetic report data; non-synthetic manual inputs pass through a static false hard lock. The live report GET is reachable only from the Sender Adapter child-workflow trigger after exact accepted Attempt/Message_ID persistence. Both workflows are inactive; GET/POST nodes are disabled; no live report was fetched and no PII exposure was observed.
- Poller and Sender Adapter currently have manual execution saving true, production success/error saving none, progress false. Keep all manual test routes synthetic-only and preserve production success/error save=none / progress=false. Any future manual live-send/report route requires its own no-save privacy design.
- Execution-data Redaction is Enterprise-only for self-hosted and Cloud; it also hides payloads at read time rather than deleting/encrypting DB contents. Do not rely on it for this installation.
- Timestamp audit found `Update Attempt From Verified Receipt` overwrites `Request_Finished_At` with `Receipt_Received_At`. Receipt updates must leave `Request_Finished_At` untouched and use `Receipt_Reconciled_At` for processing time.
- Authenticated report lookup must permit null Provider_Event_At, preserve null in the receipt record, use Receipt_Received_At for observation time, and leave Queue Delivered_At blank when DeliveryDateTime is missing/invalid. Signed callback time requirements remain unchanged.
- Refined reference checks: TS-01…TS-25 + AF-01…AF-04 + QF-01…QF-04 passed 33/33 isolated checks. They are patch-contract tests, not current workflow integration tests.
- Detailed findings are in `PHASE4_SMSIR_REPORT_POLL_PII_RETENTION_AND_EVENT_TIMESTAMP_AUDIT_DRAFT_2026-11-19.md` sections 11–13. No workflow/node, setting, provider request, registry, DB row, credential or permission was changed.

# CURRENT STATE ADDENDUM — Poller manual path topology correction and timestamp acceptance (2026-11-19)

- Corrected the earlier privacy assessment after tracing all trigger-to-GET paths. Poller's manual trigger builds a synthetic attempt/registration/report fixture and branches to the local synthetic response node. The non-synthetic Execute Workflow Trigger passes through report_lookup_authorized=false. Sender Adapter is the only allowed caller; its hard send lock is false, POST nodes are disabled and the Poller call is downstream of an accepted provider Attempt. No current manual path reaches a live report GET.
- Therefore saveManualExecutions=true does not currently create an active raw-report PII exposure. Keep a future release gate: no manual live GET; preserve production success/error save=none and progress=false for child/caller; no raw logging/error echo. n8n redaction is Enterprise-only and does not remove stored data.
- The actual active code defect is timestamp substitution: absent DeliveryDateTime becomes Poll time in Poller and again in Reconciler. Recommended source-scoped patch is recorded in the audit; missing provider event time must stay null for authenticated lookup, Receipt_Received_At remains observation time, Delivered_At stays blank.
- A local independent reference evaluator passed TS-01…TS-23 (23/23). This tests proposed semantics, not deployed n8n integration.
- No workflow node/setting, table, registry, provider endpoint, customer record or DB was changed.

# CURRENT STATE ADDENDUM — final four-node receipt timestamp patch specification (2026-11-19)

This latest addendum supersedes earlier CURRENT_STATE lines that reported only TS-01…TS-23 or described the Queue Delivered_At mapping as already writing a blank when Provider_Event_At is null.

- Final patch touches four existing mappings only: (1) Poller Build SMS.ir Authenticated Receipt Request; (2) Reconciler Normalize and Validate Provider Delivery Receipt; (3) Reconciler Update Queue From Verified Receipt; (4) Reconciler Update Attempt From Verified Receipt.
- Authenticated report lookup may carry nullable Provider_Event_At; signed callback rules remain unchanged. Poller/Reconciler must not substitute poll/processing time.
- Queue Delivered_At mapping must require both normalized_status=delivered and a valid non-empty provider_event_at; otherwise write empty string. The current expression returns null when status is delivered and event time is null.
- Attempt reconciliation must remove Request_Finished_At from its update mapping; keep Receipt_Reconciled_At separate.
- Receipt_Received_At remains platform observation time. No new table/column is required.
- Reference checks: TS 25/25 + AF 4/4 + QF 4/4 = **33/33**. These validate intended patch logic only; n8n nodes remain unchanged.
- Privacy path was refined: manual Poller tests are synthetic-only; non-synthetic manual branch remains blocked. Live report GET is callable only from the Sender Adapter after exact accepted Attempt/Message_ID persistence. Both workflows inactive; GET/POST nodes disabled. Production success/error execution data saving remains none, progress false. Redaction is Enterprise-only and is not assumed available.
- No n8n workflow/node/settings, provider endpoint, database, registry, credential, permission or customer record was changed.

# CURRENT STATE ADDENDUM — Attempt send-finish timestamp preserved across receipt reconciliation (2026-11-19)

- Confirmed second timestamp defect: Sender Adapter stores Request_Finished_At from the outbound provider response and verifies it by readback; Receipt Reconciler later overwrites that same field with receipt_received_at.
- Required: remove Request_Finished_At from the Receipt Reconciler Attempt update. Keep original send request times; use Receipt_Received_At for report observation and Receipt_Reconciled_At for reconciliation time. Existing fields suffice; no new column needed.
- Six isolated timestamp-separation cases AT-01…AT-06 passed 6/6. Combined with event-time reference tests TS-01…TS-23 (23/23), 29/29 local reference decisions passed. Not an n8n integration test.
- The deployed workflow still has both timestamp defects: false provider-event fallback and request-finish overwrite. No workflow/DB/table/provider changes were made.


# CURRENT STATE ADDENDUM — receipt timestamp patch applied and integrated tests passed (2026-11-19)

- Platform owner explicitly approved the five-node timestamp correction and synthetic integration tests.
- Updated five operational nodes across the inactive Poller and Receipt Reconciler workflows:
  1. Poller Normalize Authenticated Report Snapshot — Strip PII: classifies DeliveryDateTime as valid / absent / invalid; malformed, zero, negative, unsafe, or milliseconds-like values block the snapshot.
  2. Poller Build SMS.ir Authenticated Receipt Request: preserves provider_event_at as null only when timestamp_status=absent; attests valid/absent status; no poll-time substitution.
  3. Reconciler Normalize and Validate Provider Delivery Receipt: permits explicit null only for a fully matched authenticated report lookup with status=absent; signed callback and other sources retain the required valid timestamp; no Date.now fallback.
  4. Reconciler Update Queue From Verified Receipt: Delivered_At is set only for delivered + valid provider_event_at; otherwise writes an empty string.
  5. Reconciler Update Attempt From Verified Receipt: Request_Finished_At removed from receipt update; Receipt_Reconciled_At remains the separate reconciliation time.
- One additional existing Poller test-only node, Verify Authenticated Poll Receipt Integration, was updated to evaluate the expected blocked/cleanup branch for invalid timestamp fixtures. This is test harness behavior, not production logic.
- Re-fetched both workflow definitions after updates and confirmed all five operational mappings/code changes are present. Both workflows remain inactive; GET/POST provider nodes remain disabled; hard locks unchanged; no schema/table/credential/permission/activation changes.
- Focused local reference checks U01…U11: 11/11 passed.
- Three n8n synthetic end-to-end scenarios passed:
  - Execution 5132 — valid provider timestamp: receipt persisted/reconciled; queue and Attempt verified; cleanup counts zero.
  - Execution 5134 — missing provider timestamp: authenticated report accepted with Provider_Event_At=null; Queue Delivered_At blank; Request_Finished_At preserved; Receipt_Reconciled_At separate; cleanup counts zero.
  - Execution 5137 — milliseconds timestamp: report blocked with provider_delivery_time_invalid before Reconciler; queue/Attempt not mutated; cleanup counts zero.
- Total focused acceptance: 14/14 (11 local checks + 3 n8n integration scenarios). No real SMS.ir GET/POST/provider request was made; provider_called=false and real_send_performed=false in all synthetic runs. No PII was exposed.
- Intermediate execution 5136 exercised the invalid-time branch and cleaned all fixtures, but the old test-only verifier incorrectly expected the successful branch and reported an error. The verifier was corrected and execution 5137 passed. No test rows remained after either run.
- Keep production success/error execution data save=none and progress=false; keep manual test routes synthetic-only. No reliance on n8n execution redaction.
- Timestamp patch is complete. Do not rerun these 14 tests unless relevant code changes.


# CURRENT STATE ADDENDUM — first owner pilot SMS readiness review (2026-11-19)

- Re-read the successful Production preflight execution 5114 (manual, read-only; 2026-11-19). SMS.ir GET /v1/credit returned HTTP 200, API status 1, data=10. This is recorded as the raw provider value only; its unit/value meaning has not been independently confirmed and must not be described as 10 SMS or a currency amount.
- SMS.ir GET /v1/line returned HTTP 200, API status 1, exactly one numeric sender-line value. The value is kept masked in summaries (50••••31); the returned number alone does not prove eligibility for every message class or permission to send.
- The preflight performed no POST, no inbound reads, no provider/database writes and no real send.
- Read-only internal Data Table checks this turn confirmed Phase4_Outbound_Line_Registry row count=0 and Phase4_Message_Template_Registry row count=0. No live line approval or template approval is recorded internally.
- Current evidence therefore proves API authentication/access and existence of one returned sender-line identifier only. It does not prove Bulk_Eligible, Pattern_Eligible, provider-plan approval, message-purpose approval, approved Verify template availability, or the meaning of credit=10.
- Method selection for first owner test is constrained:
  - Preferred for a custom free-text owner test: Bulk with exactly one destination, only after the returned Production line is verified as active/authorized for that message purpose and plan.
  - Verify only if an already approved template is available, its numeric template ID and exact parameter names are verified, and the account plan permits that exact template/purpose. Verify does not use the Bulk numeric line parameter.
  - Never use Verify to bypass Bulk line or message-purpose restrictions.
- Owner test must stay separate from customer permission records: do not create a fake Customer_ID, customer consent row, opt-in event or business message queue row. It needs a distinct one-time owner authorization bound to exact destination, exact message/template parameters, sender route, provider method and a single send attempt.
- The internal sender-line and template registries remain empty. No GET /v1/templates was called in this review; template inventory/approval is unknown.
- No new n8n workflow/node, provider request, table row, credential, permission or activation was created in this readiness review. Existing Sender Adapter lock remains false and both POST nodes remain disabled.


# CURRENT STATE ADDENDUM — first real SMS.ir Production Bulk test delivered (2026-11-20)

This addendum supersedes earlier "no send / owner test pending" statements above; those statements remain historical snapshots.

## Verified owner-device result
- Owner-authorized one-recipient Production Bulk retest completed in manual execution `5238`.
- SMS.ir accepted the request and returned provider message ID `829787243`.
- Owner confirmed the message arrived on the target handset. Final outcome: **DELIVERED (owner-confirmed)**.
- The initial one-time Production attempt `5204` was rejected with HTTP 400/API 123 before the owner completed the separate activation step inside the line details.
- A new authorization was created for the retest, consumed exactly once and deleted after the result. Exactly two real owner Attempt rows exist: `OWNER-TEST-5204` rejected and `OWNER-TEST-5238` accepted/delivered.
- The retest exposed and corrected an internal workflow bug: the initial authorization-reader node still selected the prior authorization ID. This was fixed before execution 5238.
- Owner dispatch workflow `dqoE4XvE0qhaRYzi` remains inactive; its single Production POST node is disabled again. No customer Sender Adapter or automatic route was opened. No third attempt occurred.
- Full evidence is in `PHASE4_SMSIR_TEMPLATE_INVENTORY_PREFLIGHT_2026-11-20.md`.

## What the live test proves — and does not prove
- Proves the configured Production API credential, Bulk request shape, activated sender line, n8n execution path and delivery to this one owner handset all worked end-to-end.
- It does not prove the Advertising line can reach recipients who blocked promotional SMS, nor that it is an approved route for transactional/service lifecycle messages.
- The owner test's cost cap remains unknown/null because the owner explicitly waived cost pre-check for that one attempt. Never interpret null as zero and do not generalize that waiver to customer messages.
- Internal `Phase4_Outbound_Line_Registry` remains **0 rows** and `Phase4_Message_Template_Registry` remains **0 rows**. No provider line/plan/content-purpose approval or production message template has been added to customer-facing registries. `Phase4_Contact_Permissions` remains **0 rows** in this project snapshot.
- Existing Sender Adapter `zYwfMU6WC4HgqDc2` keeps the static `manual_send_authorized=false` lock and both Sandbox/Production POST nodes disabled.

## Service-message compliance gate
- SMS.ir's independent API reference states Bulk uses the dedicated sender line and warns that, if the line is not activated as a service line, messages may not reach recipients who blocked promotional SMS. This is an unofficial documentation copy; use it as a risk signal, not final account authorization: https://github.com/marsxx2/sms-ir-api/blob/main/docs/smsir-full.md
- The same reference describes Verify as a pre-created template-based route. The authenticated account's earlier `GET /v1/templates` returned zero templates; Verify is therefore not currently available from the observed account snapshot.
- A regulator-attributed notice reports that bulk advertising and informational messages require prior subscriber permission; service informational messages must include `لغو ۱۱` and provide 11 opt-out / 12 re-subscribe behaviour. Treat this as a separate compliance layer from the CRM's already-finalized inbound keywords `شروع` (opt-in) and `توقف` (opt-out). Do not rename or remove those internal commands; resolve any required 11/12 aliases and message suffix policy before any customer send.
- Post-purchase reminders must be classified by purpose: necessary transactional/service notices versus offers, cross-sell, new products or discounts (marketing). A service route cannot be used as a marketing bypass.
- No customer send, provider line registry insert, customer consent fabrication, workflow publish, activation, or automatic Phase 4 dispatch is authorized by the owner handset test.

## Current stop/go
- Owner-device connectivity: **PASS — DELIVERED (owner-confirmed)**.
- Customer dispatch: **BLOCKED** pending provider-approved service route and message-purpose eligibility, plan/line registration, approved content/template, account-specific cost controls, legal/provider opt-out handling, and fresh synthetic acceptance of any changed sender logic.
- Keep all customer sends and lifecycle routes disabled until these gates are evidenced.


- Detailed service-route, message-purpose, recipient-reachability, and opt-out gate design: `PHASE4_SERVICE_MESSAGE_ROUTE_POLICY_2026-11-20.md`. Design-only; no runtime changes or provider approvals asserted.


# CURRENT STATE ADDENDUM — Message_Class sender-scope enforcement (2026-11-20)

- Added `Message_Class` to `Phase4_Message_Attempts`; main Phase 4 requires it, persists it and verifies it on readback before any sender handoff.
- Customer Sender Adapter now parses the sender registry `Message_Policy_Scope_JSON` and checks exact `provider_message_class` membership in `allowed_message_classes`. Missing/malformed/duplicate/unsupported scope fails closed. `Bulk_Eligible` is not treated as message-class approval.
- Synthetic validation: execution 5265 = **12/12 PASS**; execution 5266 = positive resolver class scope **1/1 PASS**; execution 5268 = out-of-scope marketing class blocked **1/1 PASS**. No provider calls or real sends occurred.
- Synthetic test cleanup verified zero rows in line registry, contact permissions, message attempts, template registry and business config registry.
- Main Phase 4 and Sender Adapter remain inactive. Customer POST nodes remain disabled; `manual_send_authorized=false`. Owner test workflow remains inactive and its POST disabled.
- Full technical evidence/specification: `PHASE4_SERVICE_MESSAGE_ROUTE_POLICY_2026-11-20.md`.
- Customer sends remain **BLOCKED** pending provider evidence for service-line/recipient reachability, exact message-purpose approval, plan/tariff, and opt-out compliance. The owner handset test is not that authorization.


# CURRENT STATE ADDENDUM — SMS.ir per-recipient Bulk outcomes (2026-11-20)

- Added `Provider_Submission_Status` to `Phase4_Message_Attempts`; main Phase 4 initializes it blank and verifies the pre-send state.
- Sender Adapter now distinguishes positive message ID (provider accepted / pending receipt), result `0` or API 115 (recipient blacklisted), result `null` (invalid mobile or text too long), explicit provider HTTP/API rejection, and ambiguous/missing/multiple IDs.
- Known rejections are `provider_rejected`; ambiguous replies are `submission_unknown` and require manual reconciliation. All paths prohibit retries. Only exact positive one-recipient acceptance may proceed to the report-poll gate.
- Synthetic execution 5273 passed **6/6** with the actual response normalizer. Synthetic cases used no provider call, no DB Attempt write and no HTTP POST.
- `Phase4_Message_Attempts` remains **0 rows**. Main workflow and Sender Adapter remain inactive; both Sender Adapter POST nodes are disabled; static send lock remains false; owner workflow and report Poller remain inactive/disabled.
- Provider result mapping is documented with an explicit caveat that source semantics come from an unofficial community API transcription, not a provider support response.
- Details: `PHASE4_SERVICE_MESSAGE_ROUTE_POLICY_2026-11-20.md`.


# CURRENT STATE ADDENDUM — Attempt result persistence verified (2026-11-20)

- `Provider_Submission_Status` is added to `Phase4_Message_Attempts`, initialized blank before dispatch, written by the Sender Adapter's actual Attempt update node, and read back/verified after provider response.
- Synthetic execution 5273: **6/6 PASS** for per-recipient Bulk response mapping.
- Synthetic execution 5279: **1/1 PASS** for real Attempt update-node persistence of a known blacklist rejection, including exact submission status, Attempt status and failure code.
- Cleanup verification after execution 5279: `verified_clean`, zero rows. Direct table query: `Phase4_Message_Attempts` = **0 rows**.
- Main and Sender Adapter remain inactive. Sandbox and Production POST nodes remain disabled. Static send authorization remains false. Owner dispatcher and delivery report Poller remain inactive/locked.
- No provider calls or real customer messages occurred during these tests.
- Full specification and evidence: `PHASE4_SERVICE_MESSAGE_ROUTE_POLICY_2026-11-20.md`.


# CURRENT STATE ADDENDUM — method-specific SMS.ir response classifier hardened (2026-11-20)

- Sender Adapter `zYwfMU6WC4HgqDc2` now enforces exact request/response method shape and exactly one requested recipient before classifying a positive provider result.
- Bulk only accepts a one-element `data.messageIds[]` result. Verify only accepts the single `data.messageId` result. A wrong response shape is not treated as success.
- Bulk `messageIds[0] = 0` and provider API status 115 are classified as a known blacklist rejection. Bulk `messageIds[0] = null` is classified as invalid-number-or-message-too-long; the source does not distinguish those causes.
- Malformed/ambiguous responses, an incorrect recipient count, and HTTP 5xx remain `submission_unknown_requires_manual_reconciliation`. Every path has automatic retry disabled.
- Synthetic execution **5280**: **11/11 PASS** using the actual response normalizer. It included valid Bulk, blacklist zero, null, API 115, multiple IDs, wrong Bulk single-ID shape, empty array, valid Verify single-ID, wrong Verify array shape, HTTP 500, and a request with multiple mobiles.
- Acceptance row recorded in `Phase4_SMSir_Bulk_Response_Acceptance`: `PH4-SMSIR-PROVIDER-RESULT-CLASSIFIER-2026-11-20`. `Provider_Called=false`, `Real_Send_Performed=false`, `Raw_PII_Exposed=false`; no operational Attempt or customer permission was created.
- Sender Adapter manual execution saving is now false. Execution progress, success data and error data saving are also false/none.
- Read-back after execution: outbound-line registry=0, template registry=0, contact permissions=0, operational `Phase4_Message_Attempts`=0. Owner test Attempt history remains two separate historical owner-only rows.
- Sender Adapter remains inactive; both Sandbox and Production POST nodes remain disabled; immutable manual-send lock remains false.
- Full detail: `PHASE4_SMSIR_PROVIDER_RESULT_CLASSIFIER_2026-11-20.md`.

This classification is based on an unofficial transcription of SMS.ir's API reference and still requires provider/account confirmation. It does not approve service-line reachability or authorize customer sends.


# CURRENT STATE ADDENDUM — inbound processor and resolver hardening (2026-11-20)

- Inbound command contract matrix: **31/31 PASS** (SMSIR-INBOUND-CMD-2026-11-20-01). Exact internal commands remain `شروع` (opt-in) and `توقف` (opt-out); legacy `قرمز` / `آبی` are rejected. Carrier 11/12 are handled as separate provider/operator signals; 12 does not grant CRM consent.
- Actual inbound receipt processor integration: execution **5343**, **10/10 PASS** (PH4-INBOUND-PROCESSOR-2026-11-20-03). First STOP immediately revokes/suppresses, no STOP confirmation challenge is created, repeated STOP is idempotent, carrier 11 applies opt-out, carrier 12 remains blocked, and all five synthetic receipts have finalized claims.
- Actual sender/consent Resolver integration: execution **5441**, **19/19 PASS** (PH4-INBOUND-SENDER-RESOLVER-2026-11-20-02). The acceptance harness called the actual Resolver workflow and verified exact START/STOP, unknown/ambiguous sender handling, line-derived command config, missing/expired config, carrier 11/12, and signed BIGINT boundary handling.
- Resolver now independently rejects ReceiveReturnId above PostgreSQL signed BIGINT max (9223372036854775807) while preserving valid IDs as exact strings; 9223372036854775808 is rejected.
- Business command configuration is now resolved from the uniquely verified destination line, not only from a matched sender contact. This allows unknown-sender STOP to classify as stop_unmatched_sender_suppression with action=no_customer_mutation; it does **not** yet create a durable global suppression record for the unknown sender. That remains an explicit design gap and must not be represented as persisted suppression.
- Both processor and actual Resolver acceptance harnesses now clean up their own exact synthetic fixtures in a branch independent of the evidence insert, read all relevant tables back, and fail if anything remains. Final cleanup returned verified_clean with zero synthetic rows across all checked contacts, invitations, command configs, inbound lines, inbox receipts and action confirmations.
- No provider API call, inbound live SMS retrieval, customer phone, customer message, or real SMS send was used. Raw_PII_Stored=false and Real_Send_Performed=false for the integration runs.
- Final safety state was rechecked: Main Phase 4, Sender Adapter, Owner dispatcher, inbound Intake, Resolver, Processor, Atomic Claim and all acceptance harnesses are inactive. Destructive inbound GET remains disabled; Sender Adapter Sandbox/Production POSTs and Owner Production POST remain disabled. Acceptance harness execution-data retention was restored to no-save settings.
- Full technical evidence: PHASE4_INBOUND_PROCESSOR_AND_RESOLVER_HARDENING_2026-11-20.md.
- Customer dispatch remains **BLOCKED** pending provider/account evidence for service-line and ad-blocked-recipient eligibility, approved message purposes/templates, tariff/cost, and 11/12 / لغو ۱۱ compliance handling. The owner handset delivery is not that authorization.


# CURRENT STATE ADDENDUM — public regulatory and SMS.ir route evidence re-check (2026-11-20)

- The latest accessible regulator-attributed notice located in this review says Resolution 3-270 requires prior permission for bulk advertising, informational and value-added messages; service-information messages from service short codes must end with `لغو ۱۱`, and subscribers can send 11 to stop and 12 to re-subscribe. This is a regulator-attributed media report, not the full text of Resolution 3-270 or account-specific SMS.ir approval.
- A DMBoard report dated 19 Farvardin 1405 (8 April 2026) quoted SMS.ir public relations saying promotional SMS sending from active business lines had resumed after a two-week ceasefire. This historical statement concerns promotional availability and does not prove this account's Advertising line is approved for service/transactional traffic or reaches advertising-blocked recipients.
- The detailed SMS.ir API transcription remains explicitly unofficial; its warning about service-line activation for Bulk and its template-based Verify description are risk signals, not provider approval. Public SMS.ir-domain search did not expose account-specific route terms; the public root page timed out. The prior authenticated `GET /v1/templates` still returned zero.
- Therefore method availability, line-purpose approval, blocked-recipient reachability, approved templates/content, prior consent, external 11/12 handling, and plan/tariff remain separate gates. No customer dispatch or registry approvals are authorized by these public sources.
- Updated analysis: `PHASE4_SERVICE_MESSAGE_ROUTE_POLICY_2026-11-20.md`.


# CURRENT STATE ADDENDUM — unknown-sender STOP suppression prerequisite (2026-11-20)

- A temporary read-only PostgreSQL capability check found PostgreSQL 17.1, role `crm_app`, no `pgcrypto` extension, and no available/executable `hmac(bytea,bytea,text)` function. The temporary SELECT-only branch was removed; no extension, role, schema, data or secret was changed.
- The current receipt ledger keeps `sender_reference` as text and has no raw sender mobile/HMAC key. The known-customer confirmation table is not a durable unknown-sender suppression registry.
- Unknown-sender exact STOP is currently classified as `stop_unmatched_sender_suppression` with `action=no_customer_mutation`, but no durable global/business suppression record is written. Do not claim this is persisted suppression.
- A plain mobile SHA-256/MD5 digest is not an acceptable substitute. A keyed HMAC design is documented, but deployment is blocked until a high-entropy HMAC secret can be safely supplied through a protected credential/secret store outside workflow JSON, rows, logs and execution data.
- Design and required acceptance tests: `PHASE4_INBOUND_UNKNOWN_SENDER_SUPPRESSION_DESIGN_2026-11-20.md`.


# CURRENT STATE ADDENDUM — WAL-consistent n8n Core backup and isolated restore verified (2026-11-23)

- Desktop Commander Remote is Online and can execute host PowerShell commands. Read-only checks showed the operational `n8n_core`, separate `n8n_pg_stage`, PostgreSQL and Qdrant containers Up; n8n health endpoints had returned HTTP 200.
- The earlier raw main-file archive is not accepted as a recovery source. Its execution count differed from the Online Backup result, demonstrating why raw-copy equality checks do not prove WAL consistency.
- Completed a new backup using SQLite Online Backup API (node-sqlite3 incremental 512-page steps) while the source `n8n_core` volume was mounted read-only in a network-isolated helper container.
- Authoritative archive: `D:\\n8n_backups\\phase4_n8n_core_verified_20261123\\n8n_core_consistent_20261123.tar.gz`; size 86,807,967 bytes; SHA-256 `efbbb3390e35280178ce31ecc56b75854a3b324dbf380f331d6445165313532a`.
- Snapshot DB: 426,930,176 bytes; 104,231 pages; `PRAGMA quick_check=ok`; counts: workflow_entity 277, credentials_entity 41, execution_entity 359, data_table 39, data_table_column 606. SQLite WAL/SHM sidecars excluded from final snapshot.
- Isolated extraction in `D:\\n8n_backups\\phase4_n8n_core_verified_20261123\\consistent_restore_test` passed: immutable SQLite quick_check, page count and row counts vs manifest, config key-presence boolean, custom nodes/storage present, no sidecars, SHA match; 129 restored files.
- Synthetic test using n8n 2.45.7 crypto modules and restored config key: AES-256-CBC and AES-256-GCM DEK-wrapping round trips both PASS. No real credential rows were accessed or decrypted; no test data was persisted.
- Temporary /tmp probe main files were absent and only known sidecars were removed; cleanup read-back PASS. n8n_core process list returned to normal `tini` / `n8n` / `n8n task-runner`; no backup helper container remained.
- Full n8n application boot from the restore copy was intentionally not attempted to avoid re-triggering active workflows. This is a verified file/SQLite restore, not a full app-start restore test.
- No operational container stop/restart/reconfiguration, volume switch, migration/cutover, SQL write, workflow activation, provider call, or customer send occurred.
- Detailed evidence: `PHASE4_N8N_CORE_ONLINE_BACKUP_AND_RESTORE_2026-11-23.md`.
- Recovery file/SQLite gate is complete. Next bounded task: test Crypto v2 HMAC only with the disposable synthetic credential and existing inactive synthetic harness; then stop for owner decisions on key custody/retention/deletion before production HMAC, DDL, role changes, or dispatch.

# CURRENT STATE ADDENDUM — HMAC credential prerequisite checked (2026-11-23)

- Re-read the existing inactive Crypto v2 HMAC harness `wnHmGQaXwn0Y2Lwp`. It remains a 4-node manual-only draft, `active=false`, `activeVersionId=null`, and has zero executions. Settings still show `saveManualExecutions=false`, `saveExecutionProgress=false`, and success/error execution-data retention `none`.
- The Crypto node is configured for `action=hmac`, `type=SHA256`, hex output, writing only to the transient `recipient_token` property. The final Code node returns sanitized PASS/FAIL metadata and throws without revealing digest/input/secret values.
- Read-only credential inventory returned zero credentials of type `crypto` and zero synthetic-named credentials. No existing credential was reused or modified.
- Local n8n 2.45.7 credential schema confirms type `Crypto`, display field `Hmac Secret`, underlying property `hmacSecret`. It also contains unrelated Private Key and Encrypt/Decrypt fields; these must remain empty for this test.
- The connected n8n MCP exposes credential listing and workflow credential binding, but no credential create/delete operation. No direct DB manipulation or browser-session extraction was attempted.
- Required owner UI step: create one credential named `Phase4 HMAC Synthetic Test Only` in the same personal project as the harness, with only Hmac Secret set to the public synthetic fixture `PHASE4-SYNTHETIC-HMAC-TEST-ONLY-KEY-2026-11-21`. Do not use a production/real key or fill any other field. After the owner confirms creation, bind it to the existing Crypto node, run one manual two-vector acceptance, read only the sanitized final result, then remove the node binding; the owner must delete the disposable credential in the UI because the connector has no delete action.
- No workflow version, credential, database, Docker resource, provider route, or customer data was changed during this prerequisite check. No HMAC execution was run.
