## ACTIVE PHASE 4 OVERRIDE — P4-0028 — 2026-11-24

- Added Resolver/Intake route model `tests/phase4_resolver_intake_decision_reference_model_v1.js` and CI `.github/workflows/phase4-resolver-intake-decision-reference-model.yml`.
- GitHub Actions run **45329243601**, job **138226118548**: **25/25 R-01..R-25 scenarios, 126 assertions, zero failures**. Evidence: https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/actions/runs/45329243601.
- The model covers verified-known vs genuine not_found vs ambiguous/unique-unverified, invalid mobile/line, HMAC unavailable/malformed token, identity-field exclusion, immutable binding mismatch, exact Provider replay vs changed immutable projection, carrier 11/12 isolation, unknown command, invalid Receive ID/time, BIGINT maximum/overflow, explicit caller allowlist and sanitizer/parent handoff.
- All values are synthetic. The model performs no real HMAC operation and invokes no n8n workflow, PostgreSQL, provider or customer data. This is not a T-series registration.
- Updated `PHASE4_RESOLVER_DECISION_LOGIC_CORRECTION_CANDIDATE_2026-11-24.md` with 25/126 CI evidence and `PHASE4_CROSS_ARTIFACT_CONSISTENCY_REVIEW_2026-11-24.md` with model evidence + remaining blockers.
- Next: re-read current inactive Resolver/Intake graphs and compare exact live nodes to R-01..R-25 before any approved edit. F13/F14/F15/F16 remain live n8n blockers. Then, only after the owner-created synthetic Crypto UI credential exists, run the inactive HMAC harness and verify sanitization. Separately, owner must provision Runtime/Audit passwords out of band before real PostgreSQL login tests.
- After those gates, implement the candidate `read_installation_business_binding()` API and function-only Inbox write boundary, then test exact Inbox projection conflicts and atomic Inbox+Episode+Event commit/rollback in disposable PostgreSQL 17. Do not apply to operational `crm_state`.
- Keep all workflows inactive/unpublished, provider POSTs and customer dispatch blocked, credentials unchanged, and Phase 1/Stage resources untouched. No TEST_INDEX change.

---

## ACTIVE PHASE 4 OVERRIDE — P4-0027 — 2026-11-24

- Added storage-only candidate `database/schemas/2026-11-24_phase4_suppression_episode_event_draft.sql` with Episode/Event tables, partial unique active index, Provider/lifecycle event uniqueness, BIGINT Receive ID, retention shape check and singleton immutable `installation_binding` table/guard. It inserts no real Business_ID and requires a pre-created NOLOGIN owner; do not apply to any persistent DB.
- Final guarded PostgreSQL 17 disposable CI run **45329221460** / job **138226058902** passed DDL apply, binding insert/read, UPDATE/DELETE/TRUNCATE mutation denial, Runtime/Audit direct access denial, Episode/Event constraints, BIGINT boundary and two-session concurrency (second active same-key insert rejected by partial unique index). The job sets session GUC `phase4.allow_ephemeral_schema_smoke='yes'`; the DDL preflight fails closed without it. Run 45329204776 was cancelled before test steps during concurrency replacement.
- Final rollback/cleanup readback: installation_binding=0, Episode=0, Event=0. No live DB changes.
- Canonical evidence: `PHASE4_SUPPRESSION_EPISODE_EVENT_PG17_DISPOSABLE_SCHEMA_SMOKE_EVIDENCE_2026-11-24.md`; prior smoke doc marked superseded. Separate JS model run **45327626488** / job **138220909900** remains 16/16, 63 assertions.
- Canonical API contract: `database/functions/2026-11-24_phase4_suppression_episode_atomic_api_contract.md` now distinguishes storage smoke from atomic function proof; candidate Processor API should receive only provider key + claim token and read Business_ID/token tuple from the locked Inbox row.
- F10 remains open: no real installation binding row or approved owner provisioning exists in operational DB; `read_installation_business_binding()` is not implemented and no live Resolver/Intake/Processor/Primary/JIT enforcement has been added.
- Do not close F8/F9/F11/F12/F13/F14/F15/F16: direct Runtime Inbox DML, exact provider replay conflict, HMAC handoff/credential, Intake caller allowlist, known STOP verification, carrier 11/12, invalid Receive ID/time visibility and guarded unmatched STOP branch remain open.
- Next: reconcile the canonical API/function signatures with the latest route decision matrix; design the trusted binding read function and controlled one-time owner provisioning; then build atomic SECURITY DEFINER APIs and test Inbox/Episode/Event commit/rollback, claim and advisory locks, lifecycle race, direct DML denial and n8n EXECUTE grants in disposable PG17. No live DDL until owner retention/reactivation policy and credential gates are closed.
- HMAC Crypto UI credential remains absent; PostgreSQL Runtime/Audit credentials and role LOGIN authentication remain unproven. Keep all workflows inactive, provider POSTs disabled and customer dispatch blocked. `TEST_INDEX.md` unchanged. No Phase 1/Stage changes.

---

## ACTIVE PHASE 4 OVERRIDE — P4-0026 — 2026-11-24

- Corrected route contract: `PHASE4_RESOLVER_DECISION_LOGIC_CORRECTION_CANDIDATE_2026-11-24.md` (25 proposed R-01..R-25 cases; not executed).
- F16: Resolver status `stop_unmatched_sender_suppression` is absent from Intake's actionable set; parent currently stores it as `blocked`. Do not add the string blindly. Add a dedicated guarded branch only after verified line + genuine not-found sender + valid event/mobile + approved HMAC token/key version + DB immutable installation Business_ID + Provider idempotency + NULL customer/consent/source fields all pass.
- Corrected F13 route: known STOP must use permission_verified=true; unique-but-unverified is review/block, neither known Contact mutation nor automatic unknown suppression.
- Carrier 11/12 remain distinct provider/operator path; provider 11 has no implemented global action in current graph; 12 remains blocked. Obtain written provider/service-line semantics before any enabling.
- Invalid Receive ID/time stays rejected before Inbox; add sanitized counters or explicitly decide intentional discard. Test exact signed BIGINT max and overflow.
- Cross-linked corrected logic from routing and HMAC docs; atomic API cross-link refreshed after reconciling a concurrent GitHub update.
- Next: cross-artifact static consistency review across P4-0020..0026, then await synthetic Crypto UI credential/Runtime role auth dependencies before n8n test steps. No workflow edits, settings, credentials, test execution, SQL/DDL, provider call, SMS, activation/publication, or Phase 1/Stage change. TEST_INDEX unchanged.

---

## ACTIVE PHASE 4 OVERRIDE — P4-0025 — 2026-11-24

- HMAC node/I-O + Caller allowlist change plan: `PHASE4_HMAC_NODE_IO_AND_CALLER_ALLOWLIST_CHANGE_PLAN_2026-11-24.md`. It reuses Crypto v2 node parameters from the inactive harness but no Crypto credential exists yet (fresh `list_credentials(type=crypto)` returned 0).
- HMAC runs only inside Resolver for exact unmatched internal STOP after valid canonicalization, unique verified line, and genuine not-found sender; only token+key_version leave the child after a sanitizer. Do not HMAC START, known-customer STOP, ambiguous/unverified sender, 11/12 or unrecognized commands. HMAC domain version v1 remains separate from key version.
- Caller policy fix is only a future minimal allowlist addition of parent `pTxJ40js8cVlNUTb` to existing two callers; no wildcard/all-workflow policy. No change made.
- F14: carrier 11 is not implemented end-to-end as provider-global suppression; mapped 11 reaches generic Contact consent mutation, unmapped 11 becomes blocked. Carrier 12 remains blocked. Wait for written provider semantics and a dedicated provider/operator design.
- F15: invalid/out-of-range Receive ID or missing/invalid timestamp is silently filtered in Intake before Inbox. Continue to reject, but add sanitized counters or explicitly decide intentional drop/monitoring behavior; test int64 boundaries.
- Next: prepare a corrected Resolver decision logic contract for F13/F14 and a test fixture matrix; then synthetic Crypto credential/runtime can be done once the owner has created the documented test credential. Preserve execution-data-save=none. Keep F8–F15, immutable installation Business_ID, Intake conflict, key/retention/lifecycle, PG auth, and actual integration gates open. No DDL, workflow edits/exec, credential changes, provider calls, SMS, activation/publication, or Phase 1/Stage changes. TEST_INDEX unchanged.

---

## ACTIVE PHASE 4 OVERRIDE — P4-0024 — 2026-11-24

- F13: Resolver computes `permission_verified` but known STOP route checks `verified_identity` (unique row + required IDs), not `permission_verified`. Synthetic Processor also mutates contact consent for `stop_internal_opt_out` without rechecking `Verified`/`Verification_Status`.
- Required fix contract: known-customer STOP only on verified identity mapping; unique-but-unverified mapping is blocked/review, no CRM mutation, and no automatic unmatched ledger episode until owner policy defines it; genuinely not-found + unique verified line goes to unmatched suppression; ambiguous remains blocked.
- Updated `PHASE4_INBOUND_ROUTING_AND_HMAC_HANDOFF_CONTRACT_CANDIDATE_2026-11-24.md` with ROUTE-03b and static gap review with F13.
- Next action: complete remaining route matrix red-team checks (11/12 and malformed input distinctions), then draft exact resolver HMAC stage I/O and allowlist change plan. Keep all current workflows inactive; do not execute any test with real SMS or customer data.
- Gates open: immutable installation Business_ID ingress check; Intake exact provider conflict; HMAC Crypto v2 credential/runtime; PostgreSQL Runtime/Audit LOGIN and n8n connection; atomic Inbox finalization privileges; owner policy on retention/reactivation/key custody; Resolver caller allowlist (`pTxJ40js8cVlNUTb` missing). No DDL, workflow edits, credential changes, provider calls, SMS, activation/publication, or Phase 1/Stage changes. `TEST_INDEX.md` unchanged.

---

## ACTIVE PHASE 4 OVERRIDE — P4-0023 — 2026-11-24

- Routing and PII handoff contract candidate: `PHASE4_INBOUND_ROUTING_AND_HMAC_HANDOFF_CONTRACT_CANDIDATE_2026-11-24.md` (15 proposed route tests; not executed).
- Separate unmatched internal STOP from known-customer consent mutation. Unmatched STOP requires valid Iranian mobile + unique verified destination line + sender not found; customer/consent/permission-source fields remain NULL; only HMAC token/key version and opaque line ref leave Resolver. Ambiguous sender, invalid mobile, or invalid line fail closed. Carrier 11/12 remain separate.
- F12: Resolver caller allowlist contains only two acceptance workflow IDs; actual parent Intake `pTxJ40js8cVlNUTb` is not included. No execution was attempted. Before any approved test, add only the intended parent and read back caller settings; do not open to all workflows.
- Cross-links and static review updated. Both current Resolver/Intake have execution progress/manual/error/success data saving disabled; preserve/verify.
- Next: complete a static red-team check of the 15-case route contract against the exact resolver logic and caller policy; then draft the HMAC node I/O and route branch insertion plan (still no node edits). Keep Crypto v2 credential/runtime, immutable installation Business_ID enforcement, Intake duplicate conflict, Inbox privilege bypass and owner policy gates open. No live DDL, SQL, credentials, workflow edits/execution, provider call, SMS, activation/publication or Phase 1/Stage change.

---

## ACTIVE PHASE 4 OVERRIDE — P4-0022 — 2026-11-24

- Static red-team review of inactive live Intake/Resolver/Processor graphs is recorded in `PHASE4_SUPPRESSION_LEDGER_LIFECYCLE_STATIC_GAP_REVIEW_2026-11-23.md` (F8–F11) and detailed in `database/functions/2026-11-24_phase4_suppression_episode_atomic_api_contract.md`.
- F8: current Processor finalizer uses untrusted upstream `$4::text` for `processing_status`; current Runtime table-level Inbox UPDATE can bypass atomic Episode/Event/read-back. Require API-only writes or tested column-limited grants plus an owner-context finalization guard.
- F9: current synthetic Processor is customer-bound: it requires Customer_ID/contact permission and mutates known Contact consent for `stop_internal_opt_out`; it also uses `inbound_action_confirmation`. Do not reuse this branch for unknown senders. A separate STOP suppression path must allow `customer_id=NULL` and perform no CRM contact/consent/action-confirmation access.
- F10: Resolver gets Business_ID from a Data Table line record; parent Intake inserts it directly. A DB-resident immutable installation Business_ID check must run at ingress and processor, with direct Runtime INSERT unable to bypass.
- F11: Resolver normalizes then discards mobile but currently creates no HMAC token/key_version and has no Crypto node. HMAC must be produced inside resolver after canonicalization and before discard; only token+key version leave that stage. Both resolver and parent currently disable success/error/manual execution-data saving and progress saving; preserve and verify.
- Processor/Resolver contracts remain docs-only. Current nodes are inactive, no execution was run, no credentials or SQL changed.
- Next action: build the inbound branch boundary contract (known verified sender vs unknown internal STOP vs carrier 11/12 vs unrecognized) and exact sanitized I/O contracts for Resolver → HMAC → Intake → suppression API; then design isolated PostgreSQL 17 CI with the PG-SE-01..12 matrix. No DDL before owner retention/reactivation/key custody decisions and HMAC/role authentication gates. `TEST_INDEX.md` unchanged; no Phase 1/Stage edits, provider calls, customer sends, activation or publication.

---

## ACTIVE PHASE 4 OVERRIDE — P4-0021 — 2026-11-24

- Atomic episode/event API contract candidate: `database/functions/2026-11-24_phase4_suppression_episode_atomic_api_contract.md`.
- The STOP processor must be one PostgreSQL 17 SECURITY DEFINER function call owned by a dedicated NOLOGIN role: lock/validate claimed Inbox row and claim tuple; compare DB-resident immutable installation Business_ID; validate opaque line reference and HMAC token/key-version handoff; exact Provider receive idempotency; acquire logical-key lock; create or observe one active episode; append event; read back invariant; finalize Inbox last; return only safe opaque references/outcomes.
- Provider Receive ID remains BIGINT end-to-end. Do not route it through JavaScript Number/IEEE-754 or scientific notation; text transport must preserve exact decimal digits before `::bigint` cast.
- F8: current Runtime has table-level Inbox SELECT/INSERT/UPDATE. This can bypass a future atomic API by directly setting `processed`. Before Processor binding, choose API-only Intake/Claim/Recovery/Finalize functions or a tested column-limited grant plus owner-context trigger that blocks Runtime direct `processed` transitions. A column grant on status alone is not sufficient.
- Intake duplicate logic also needs an exact immutable source fingerprint compare; present `ON CONFLICT DO NOTHING`/`inserted|duplicate` is not enough to detect conflicting reuse of one Provider tuple.
- Atomic API contract includes 12 proposed PostgreSQL 17 isolated tests PG-SE-01..PG-SE-12. These are not executed and are not T-series passes.
- F7 and F8 are static design findings. Keep DDL and Inbox/token migrations unapplied. Keep HMAC v2 runtime, role password/LOGIN and actual n8n auth gates open. Owner must decide retention basis/duration/clock/repeat-STOP refresh/holds/deletion, actor/evidence/reactivation/status policy, key custody and Business_ID binding.
- Next work: static red-team consistency review of atomic contract against exact live Intake/Claim/Processor SQL and exact role grants; then draft the least-privilege SQL shape separately, still unexecuted. Only after owner policy and synthetic auth/integration gates may isolated PostgreSQL CI be built. No live DB DDL, n8n credential/workflow changes, provider calls, SMS, activation/publication, or Phase 1/Stage changes.

---

## ACTIVE PHASE 4 OVERRIDE — P4-0025 — 2026-11-24

- Atomic PostgreSQL API contract now contains conceptual signatures and per-function caller/security boundaries for: accept_inbound_receipt, claim_inbound_receipt, read_claimed_inbound_receipt, record_unmatched_internal_stop, finalize_known_command_receipt, retry_or_release_inbound_claim, lookup_internal_stop, transition_suppression_episode and a redacted Audit view.
- Token boundary: only ingress accepts the transient HMAC token and writes it to Inbox; record_unmatched_internal_stop receives only provider key + claim token, reads token/business/opaque line reference from the locked Inbox row inside its one transaction, and never returns token. Primary/JIT lookup accepts token transiently but outputs only safe clear/blocked/unavailable metadata.
- Dedicated Phase 4 NOLOGIN owner owns tables/SECURITY DEFINER functions; Runtime gets EXECUTE-only on approved write APIs + safe reads; Audit gets SELECT on a reviewed redacted view; ordinary Runtime cannot perform lifecycle transitions. This is a design target, not current grants.
- Live workflow mapping: Intake direct INSERT -> accept_inbound_receipt; Atomic Claim direct SKIP LOCKED/UPDATE -> claim_inbound_receipt; future Processor -> claim/read + unmatched STOP or known-command finalize/retry functions. Existing Processor FBj2RpyGHzu9bnmT remains synthetic-only and accesses inbound_action_confirmation; do not repurpose or widen Runtime/Audit grants.
- No SQL or live role/grant/credential/workflow changes were made. All relevant workflows remain inactive; Crypto credential count remains zero; only the legacy PostgreSQL credential exists. Latest CI is 16/16 / 63 assertions (run 45326275260), model-only.
- Next: create a non-executable schema/function SQL draft with explicit hard stops for owner-approved retention policy and lifecycle authority, then a disposable PostgreSQL 17 parser/apply/rollback/concurrency/privilege suite. Do not apply on crm_state. First close owner credential gates and policy approvals; no DDL or real Intake until then.
- Preserve TEST_INDEX unchanged; this is design/reference evidence, not T-series acceptance. Keep provider POST and customer dispatch disabled; no Phase1/Stage changes.

---

## ACTIVE PHASE 4 OVERRIDE — P4-0024 — 2026-11-24

- Live workflow-to-function mapping added to `PHASE4_SUPPRESSION_POSTGRES_ATOMIC_API_AND_PRIVILEGE_CONTRACT_DRAFT_2026-11-24.md`.
- Intake `pTxJ40js8cVlNUTb` direct INSERT → accept_inbound_receipt; Atomic Claim `uTt310wBfXonVoVc` direct FOR UPDATE SKIP LOCKED + UPDATE → claim_inbound_receipt. Future processor read/finalize/retry calls must use exact claim-token APIs; unmatched STOP episode/event/Inbox finalization remains one function transaction.
- Synthetic Processor `FBj2RpyGHzu9bnmT` remains test-only; it directly reads/updates Inbox and accesses `inbound_action_confirmation`, including an expiry UPDATE. Do not reuse or bind it to Runtime/Audit. Any future operational action-confirmation flow needs a separate least-privilege API/role review.
- Four key workflows reread: Intake, Claim, Processor synthetic and Main remain inactive, activeVersionId=null, versions unchanged. Credential inventory: Crypto 0; PostgreSQL only legacy `CRM PostgreSQL - Local`; no new Runtime/Audit credentials.
- No workflow/credential/role/DB/provider change was made; no execution or SQL run. Test index remains unchanged.
- Next: finalize exact API parameter/result contracts and per-function security matrix (caller role, object ownership, EXECUTE grants, safe output, required locks, allowed state transitions); then write a separate non-executable PostgreSQL 17 schema/function draft and disposable integration/concurrency/rollback test plan. Do not apply on crm_state.
- Keep current roles/credentials/writes unchanged until replacement API implementations and converted workflows pass; do not prematurely revoke direct DML. All Phase 4 workflows remain inactive, provider POSTs disabled, customer dispatch blocked. HMAC and PostgreSQL credential prerequisites and owner retention/reactivation policies remain open.

---

## ACTIVE PHASE 4 OVERRIDE — P4-0023 — 2026-11-24

- Refined Inbox ingress replay to compare only immutable ingress fields. Mutable processing/claim/lease/attempt/error/finalization fields are excluded so an exact replay after processing remains duplicate_noop.
- Deterministic lock order is now explicit: Ingress source advisory lock → Inbox row; Claim locks only the Inbox row and commits; unmatched STOP source advisory lock → Inbox row/claim verification → logical-key advisory lock → active episode; Lifecycle logical-key advisory lock → operation-ID advisory lock → episode. No path acquires Inbox after logical-key lock.
- Latest CI run 45326275260 / job 138216510741: **16/16 scenarios, 63 assertions, zero failures**. This supersedes 45326032272 (16/62); do not add results.
- Updated non-executable design: `PHASE4_SUPPRESSION_POSTGRES_ATOMIC_API_AND_PRIVILEGE_CONTRACT_DRAFT_2026-11-24.md`; evidence `PHASE4_SUPPRESSION_EPISODE_LIFECYCLE_REFERENCE_MODEL_EVIDENCE_2026-11-24.md`; static gaps F8/F9 in `PHASE4_SUPPRESSION_LEDGER_LIFECYCLE_STATIC_GAP_REVIEW_2026-11-23.md`.
- F8: existing Runtime direct Inbox INSERT/UPDATE means future API is not safe until all operational Inbox writes (ingress, claim, read, known-command finalization/retry, unmatched STOP finalization) are moved behind fixed-search-path SECURITY DEFINER functions and current direct DML is revoked after conversion. Do not revoke grants prematurely; do not bind current direct-SQL Intake/Claim unchanged to restricted Runtime.
- F9: current Intake DO NOTHING hides changed-payload reuse of a Provider Receive ID. Future ingress function compares immutable minimized fields, returns duplicate_noop only for exact replay and review_required for conflicts; no conflict values/raw payloads returned or persisted implicitly.
- Next: complete static signature-to-workflow mapping and exact safe field/enum contracts; then prepare a separate non-executable PostgreSQL 17 schema/function/role draft. No apply to crm_state until user credential prerequisites, owner retention/reactivation policy, disposable parse/apply/rollback, concurrent STOP and privilege-denial tests are all complete.
- Keep HMAC Crypto v2 runtime, Runtime/Audit credentials, actual n8n Audit auth/write denial, roles LOGIN, real Intake/Processor/Primary/JIT wiring, DDL and dispatch blocked pending their gates. Workflows inactive and provider POST disabled. No Phase 1/Stage change.

---

## ACTIVE PHASE 4 OVERRIDE — P4-0022 — 2026-11-24

- Added SE-16 to the synthetic suppression reference model for exact Inbox ingress replay: same provider/environment/Receive BIGINT + exact minimized projection => duplicate_noop; changed allowed field => review_required with field names only and no original-row mutation; BIGINT max exact; JavaScript Number/overflow/unapproved PII field => unavailable.
- CI latest run 45326032272 / job 138215743458: **16/16 scenarios, 62 assertions, zero failures**. This is a synthetic in-memory model, not a real PostgreSQL function or n8n execution.
- Static finding F9: current inactive Intake SQL uses ON CONFLICT DO NOTHING and cannot distinguish exact replay from reused Receive ID with changed metadata. Added required `accept_inbound_receipt` API contract comparing the full approved minimized projection before returning duplicate_noop; conflicting projections return review_required and preserve the original Inbox row.
- F9 and CI evidence are in `PHASE4_SUPPRESSION_LEDGER_LIFECYCLE_STATIC_GAP_REVIEW_2026-11-23.md`, `PHASE4_SUPPRESSION_POSTGRES_ATOMIC_API_AND_PRIVILEGE_CONTRACT_DRAFT_2026-11-24.md` and `PHASE4_SUPPRESSION_EPISODE_LIFECYCLE_REFERENCE_MODEL_EVIDENCE_2026-11-24.md`.
- Keep the earlier F8 rule: current Runtime has direct Inbox SELECT/INSERT/UPDATE; convert all operational Inbox write paths to one-call SECURITY DEFINER functions before revoking existing grants or binding restricted Runtime. Do not run current direct-SQL Intake/Claim under a restricted role unchanged.
- Next: finalize function inventory/signatures for minimized receipt ingress, atomic claim, known-command finalization/retry, unmatched STOP Episode/Event/finalize, suppression read and authorized lifecycle transition; then prepare a non-executable PostgreSQL 17 SQL draft and a disposable parser/privilege/concurrency/rollback suite.
- No live schema/function/role/grant/credential/workflow changes; no SQL DDL/DML, provider call/SMS/customer dispatch, activation/publication, migration/cutover or Phase 1/Stage changes. `TEST_INDEX.md` remains unchanged.

---

## ACTIVE PHASE 4 OVERRIDE — P4-0021 — 2026-11-24

- New non-executable design contract: `PHASE4_SUPPRESSION_POSTGRES_ATOMIC_API_AND_PRIVILEGE_CONTRACT_DRAFT_2026-11-24.md`. It defines the Episode/Event model, partial unique active-episode index, source/lifecycle idempotency fingerprints, one-call/one-transaction processing, lock order, exact Inbox claim/finalization, separate lookup/lifecycle APIs and proposed owner/Runtime/Audit boundaries.
- Preserve existing Inbox contract: provider_receive_id BIGINT, composite PK provider/environment/receive ID, destination_line_reference opaque; do not route large Receive IDs through JavaScript Number.
- New critical F8: current Runtime has direct SELECT/INSERT/UPDATE on the full Inbox, and direct-SQL Intake/Atomic Claim are inactive but not converted. This means an Episode/Event-only SECURITY DEFINER function would be bypassable: direct INSERT can skip sanitizer; direct UPDATE can mark processed without the Episode/Event transaction.
- Future target: move every operational Inbox write behind fixed-search-path SECURITY DEFINER functions owned by a dedicated NOLOGIN Phase 4 owner; Runtime gets EXECUTE only and safe read access. Convert Intake + Claim and the known-command processing paths before rebinding. Do not revoke current grants yet because those workflows still depend on direct SQL; do not bind them unchanged to a restricted Runtime credential.
- F8 recorded in `PHASE4_SUPPRESSION_LEDGER_LIFECYCLE_STATIC_GAP_REVIEW_2026-11-23.md`.
- This is design/static metadata evidence only. No grants, roles, workflow, schema, table, function, credential or database rows were changed. No test index number added.
- Next: review the API function inventory/signatures and transaction/privilege test plan; after the required owner credential/policy gates close, build an isolated PostgreSQL 17 migration candidate and test parser/apply/rollback, partial unique enforcement, concurrent STOPs, exact Receive replay/conflict, direct DML denial, and atomic Inbox/Episode/Event rollback/commit. Do not apply to crm_state yet.
- Open gates remain: HMAC Crypto v2 runtime credential; out-of-band Runtime/Audit passwords and actual n8n Audit authentication; owner retention/reactivation policy; approved actor/evidence; disposable PostgreSQL test/rollback proof. Keep workflows inactive, SMS POSTs disabled and customer dispatch blocked.

---

## ACTIVE PHASE 4 OVERRIDE — P4-0020 — 2026-11-24

- Suppression episode/lifecycle reference model added with CI: `tests/phase4_suppression_episode_lifecycle_reference_model_v1.js` and `.github/workflows/phase4-suppression-episode-lifecycle-reference-model.yml`.
- Hardened provider source idempotency fingerprint includes logical suppression key, provider/source metadata, opaque line reference and timestamp. Same receive tuple with changed material now fails closed.
- Hardened lifecycle operation fingerprint includes episode/target, actor and authorization context, evidence, policy/hold references/result and effective timestamp. Reusing an operation ID with changed semantics fails closed.
- GitHub Actions run 45325152176 / job 138212848043: **15/15 scenarios, 53 assertions, zero failures**. Initial run 45325049886 (14/48) is superseded, not cumulative.
- Evidence: `PHASE4_SUPPRESSION_EPISODE_LIFECYCLE_REFERENCE_MODEL_EVIDENCE_2026-11-24.md`; matrix reconciled in `PHASE4_SUPPRESSION_EPISODE_AND_LIFECYCLE_AUDIT_DESIGN_CANDIDATE_2026-11-24.md`.
- Model-only limits remain explicit: SE-05 does not test PostgreSQL concurrency; SE-12 does not prove DB immutability/privileges. No SQL, n8n, credentials, HMAC Crypto runtime, or provider was invoked.
- Next technical task: translate the candidate to a separate unexecuted SQL/privilege contract, reviewing a partial unique active-episode index, source receive idempotency, per-key transaction locking/order, atomic event/episode/Inbox finalization, and restricted lifecycle write interface. Do not modify/apply the existing DDL yet.
- Before any DDL: HMAC Crypto v2 runtime credential gate remains open; PostgreSQL Runtime/Audit role passwords/credential setup and actual n8n Audit login test remain open; owner-approved retention clock/duration/holds/deletion and reactivation source/actor/evidence policy remain unresolved.
- Keep active workflows, SMS.ir POSTs, real Intake, operational HMAC, schema changes and customer dispatch blocked. Keep `TEST_INDEX.md` unchanged. No Phase 1/Stage changes.

---

## ACTIVE PHASE 4 OVERRIDE — P4-0019 — 2026-11-24

- Static review found F7: the current suppression-ledger composite logical key as PRIMARY KEY conflicts with the lifecycle promise to retain `superseded` history and accept a later STOP. The sketch `ON CONFLICT SET status='active'` could overwrite a prior lifecycle transition.
- Candidate design: surrogate episode ID + partial unique index for one active episode per exact HMAC identity + append-only event journal. Repeated STOP while active appends observations; STOP after authorized lifecycle transition creates a new episode and does not revive the old row. Detailed candidate: `PHASE4_SUPPRESSION_EPISODE_AND_LIFECYCLE_AUDIT_DESIGN_CANDIDATE_2026-11-24.md`.
- F7 was added to `PHASE4_SUPPRESSION_LEDGER_LIFECYCLE_STATIC_GAP_REVIEW_2026-11-23.md`.
- Proposed SE-01..SE-14 are unexecuted design acceptance cases; no test index number added.
- Do not edit/apply DDL until the episode/event model is reviewed and owner lifecycle/retention choices are explicitly supplied. Open owner choices: retention basis, duration, clock start, holds and deletion; valid reactivation event/source, actor classes and evidence; final status vocabulary; carrier/operator 11 boundary.
- Preserve fail-closed behavior: active row stays blocking past `retain_until`; no timestamp-only status transitions; no generic upsert can change lifecycle state; no STOP is finalized in Inbox before policy, event, episode and readback all succeed.
- No workflow/credential change or execution, database DDL/DML, provider call/SMS, activation/publication, migration/cutover or Phase 1/Stage change.

---

## ACTIVE PHASE 4 clarification — credential project placement — 2026-11-23

- n8n exposes exactly one accessible project: `Eren work` (personal), ID `tMufGxwGrR88hvA4`; team projects are not enabled.
- The existing legacy PostgreSQL credential belongs to this same project. Create the future `Phase4 PostgreSQL Runtime`, `Phase4 PostgreSQL Read Only Audit`, and disposable `Phase4 HMAC Synthetic Test Only` credentials in this existing personal project; workflow-level project IDs are not exposed in current workflow details, so do not claim a separate per-workflow project check.
- No credential was created/moved. Secrets remain UI-only and must not be sent in chat or written to GitHub/workflow data.

---

## ACTIVE PHASE 4 OVERRIDE — P4-0018 — 2026-11-23

- Fresh live inventory reconciled all 19 Phase 4 workflow definitions / 38 Postgres nodes still bound to legacy `CRM PostgreSQL - Local`; all 19 remain inactive/unpublished.
- n8n metadata currently exposes only the legacy PostgreSQL credential. Runtime/Audit n8n credentials are not present.
- Binding capability matrix created: `PHASE4_POSTGRES_WORKFLOW_BINDING_CAPABILITY_MATRIX_2026-11-23.md`.
- Safe first Audit candidates are exactly four: `2kRpcbVnRpxO6ncD`, `aZzUXoe9lZBk77sQ`, `3AEW43jzap3P4GtM`, `PDeBgsING5jMK1KJ`. Their saved queries passed the earlier `SET ROLE phase4_smsir_audit` rehearsals only; actual n8n credential auth still needs to be proven. Bind only schema audit first, and test SELECT success plus write denial before considering the other three individually.
- Keep diagnostic `2dAXFgXQF32mH4Ed` off Audit: it reads `inbound_action_confirmation` and its expected denial under Audit is correct. Do not widen Audit grants.
- Only future Runtime candidates are Inbound Intake `pTxJ40js8cVlNUTb` and Atomic Claim `uTt310wBfXonVoVc`; do not bind yet. HMAC, Inbox/Ledger schema and retention lifecycle, recovery semantics and operational acceptance remain prerequisites.
- Keep DDL workflows `knOCl0GN6NsZSKzU`, `ruxQWDmdP9bsx6rN`, `3c9Ttxrdb8npfLf2` on the controlled admin path. Do not bind synthetic DELETE cleanup or Processor/action-confirmation workflows to Runtime/Audit. Deprecated Intake `lC5csAysDViyTwMJ` remains blocked.
- Latest role evidence P4-0017 still records both roles NOLOGIN/passwordless. Owner must set separate passwords out of band; after owner confirmation, enable LOGIN in a controlled transaction and verify only boolean/non-NULL state. A live host-side read attempt in this review timed out, so don't report a new role-state verification.
- HMAC Crypto v2 synthetic credential remains absent; next technical gates are still owner UI credential setup for HMAC and the two PostgreSQL roles. No secrets in chat/GitHub/workflow data.
- No workflow/credential change or execution, no database change, no provider request/SMS, no activation/publication, no migration/cutover, and no Phase 1/Stage change.

---

## ACTIVE PHASE 4 OVERRIDE — P4-0017 — 2026-11-23

- PostgreSQL auth preflight confirmed `password_encryption=scram-sha-256`, local socket/loopback HBA uses `trust`, non-loopback TCP uses `scram-sha-256`, and there are no HBA parse errors.
- Both Phase 4 roles remain NOLOGIN/passwordless: `phase4_smsir_runtime` and `phase4_smsir_audit`. Keep them this way until separate strong passwords are set out of band.
- Owner can set passwords interactively without exposing them in shell history:
  - `docker exec -it crm-postgres psql -U crm_app -d crm_state`
  - At the psql prompt: `\\password phase4_smsir_runtime`, then `\\password phase4_smsir_audit`, then `\\q`.
- Do not send either password in ChatGPT. After confirming only that both are set, enable LOGIN in a controlled step and verify that password verifiers are non-NULL without reading/printing contents.
- Then create the two n8n credentials through UI: `Phase4 PostgreSQL Runtime` and `Phase4 PostgreSQL Read Only Audit`. Bind/test only the four safe read-only candidates one-by-one; Diagnostic stays excluded because it reads `inbound_action_confirmation`.
- Latest Audit-role compatibility matrix: four safe SELECT queries passed under `SET ROLE phase4_smsir_audit`; Diagnostic correctly failed on the ungranted `inbound_action_confirmation` table. This is not yet actual n8n credential authentication.
- Legacy `CRM PostgreSQL - Local` remains bound to 38 nodes across 19 inactive workflows; no bulk rebind. DDL/setup stays admin-only, cleanup requiring DELETE stays off Runtime, Processor remains pending action-confirmation review.
- The two inbound test harnesses now generate unique Test_Run_ID values from n8n execution IDs; latest runs 5699 (5/5) and 5705 (27/27) passed, all fixture tables read zero after cleanup.
- HMAC Crypto v2 disposable credential is still absent; actual Crypto runtime test requires the synthetic test-only credential created through n8n UI. Retention/lifecycle/key custody decisions remain open before Inbox/Ledger DDL and real Intake release.
- No Phase 4 production activation, provider GET/POST, SMS/customer dispatch, migration/cutover, or Phase 1/Stage change.

---

## ACTIVE PHASE 4 OVERRIDE — P4-0016 — 2026-11-23

- Audit-role exact-query compatibility rehearsal completed:
  - Schema audit `2kRpcbVnRpxO6ncD`: full query passed under `SET ROLE phase4_smsir_audit`, `BEGIN READ ONLY`; embedded CHECK CTE 15/15 PASS.
  - Credential Smoke `aZzUXoe9lZBk77sQ`: SELECT passed under Audit.
  - Capability Check `3AEW43jzap3P4GtM`: SELECT passed under Audit.
  - Inbox Final Audit `PDeBgsING5jMK1KJ`: SELECT passed under Audit; zero Inbox rows, PK/index present, no named raw phone/message columns, no synthetic fixture rows.
- Diagnostic `2dAXFgXQF32mH4Ed` was tested under Audit and correctly failed with permission denied on `inbound_action_confirmation`. Keep it excluded from Audit unless a separate, narrow privilege design is reviewed; do not widen the audit grant.
- Report: `PHASE4_AUDIT_ROLE_READONLY_WORKFLOW_COMPATIBILITY_2026-11-23.md`.
- These were `SET ROLE` rehearsals within admin-established read-only transactions, not actual n8n credential login tests. No workflow was run/modified; all four still bind the legacy credential and remain inactive.
- Once owner-set passwords exist and LOGIN is enabled, create n8n credentials through UI. Rebind only the four safe read-only candidates, one at a time after fresh query review, starting with schema audit; test actual connection and write denial. Do not bulk-rebind.
- Both roles `phase4_smsir_runtime` and `phase4_smsir_audit` are still NOLOGIN/passwordless because local/loopback pg_hba uses trust. Owner must set separate strong passwords out of band, then report only that passwords are configured; never send passwords in chat.
- Legacy `CRM PostgreSQL - Local` remains attached to 38 nodes across 19 inactive workflows. DDL/setup remains admin-only; cleanup requiring DELETE excluded from Runtime; synthetic Processor still needs an action-confirmation privilege design; real Intake blocked.
- HMAC Crypto v2 synthetic credential remains absent, no actual HMAC runtime proof yet. Owner decisions on STOP retention/lifecycle/key custody/recovery remain open before Inbox/Ledger DDL or real Intake release.
- All Phase 4 production workflows remain inactive, SMS.ir POSTs disabled, no provider request/SMS/customer dispatch, no migration/cutover or Phase1/Stage change.

---

## ACTIVE PHASE 4 OVERRIDE — P4-0015 — 2026-11-23

- The exact saved read-only schema audit SQL from workflow `2kRpcbVnRpxO6ncD` was run under `BEGIN READ ONLY; SET LOCAL ROLE phase4_smsir_audit; ...; ROLLBACK;` on PostgreSQL 17.11 / `crm_state`.
- It completed successfully with `current_user=phase4_smsir_audit` and `transaction_read_only=on`; SELECT on Inbox succeeded while INSERT/UPDATE/DELETE/TRUNCATE/schema CREATE/database CREATE/role creation/BYPASSRLS were all false. No membership, not owner, not superuser.
- The embedded proposed CHECK expression returned 15/15 synthetic CTE cases PASS. This does not apply the table constraint or create the Ledger.
- Report: `PHASE4_AUDIT_ROLE_QUERY_PRIVILEGE_REHEARSAL_2026-11-23.md`.
- Evidence limit: this proves the exact query fits the Audit role's current grant set under SET ROLE, not an actual n8n credential login test. The n8n schema-audit workflow remains inactive and still uses `CRM PostgreSQL - Local`; it has not been rebound or executed.
- Both `phase4_smsir_runtime` and `phase4_smsir_audit` are provisioned, but remain NOLOGIN/passwordless because local/loopback pg_hba entries use trust. Owner must set unique passwords out of band, then say only that this is done; do not send passwords. After confirmation, enable LOGIN in a controlled step and verify flags without reading secret values.
- Then create n8n Postgres credentials in UI: `Phase4 PostgreSQL Runtime` and `Phase4 PostgreSQL Read Only Audit`. Bind only the read-only schema audit workflow to Audit first; test actual credential connection and write denial before any further rebind.
- Existing `CRM PostgreSQL - Local` remains attached to 38 nodes across 19 inactive workflows. Do not bulk-rebind. Admin DDL stays on controlled admin path; runtime only after HMAC/Inbox+Ledger gates; cleanup requiring DELETE not runtime; synthetic Processor still needs review for `inbound_action_confirmation`; deprecated Intake stays blocked.
- HMAC Crypto v2 synthetic credential remains absent. Actual HMAC runtime test still needs the disposable Crypto credential created in n8n UI. No undocumented API/SQL/production key/code-node bypass.
- Retention/lifecycle/key custody and recovery decisions remain open before Inbox HMAC migration, suppression Ledger DDL or real Intake release. No provider GET/POST, SMS/customer dispatch, workflow activation, migration/cutover or Phase 1/Stage change.

---

## ACTIVE PHASE 4 OVERRIDE — P4-0014 — 2026-11-23

- Fixed duplicate test evidence IDs in both synthetic inbound acceptance harnesses:
  - Line Routing `ISWeJFRH6QF63oHG`: Summary now uses `PH4-INBOUND-LINE-ROUTING-<n8n execution ID>`; Finalize fails closed if the unique ID is missing.
  - Sender Resolver `JCFoBa08yPxjsoOF`: Summary now uses `PH4-INBOUND-SENDER-RESOLVER-<n8n execution ID>`; fails closed if the ID is missing.
- All three changed Code-node configurations passed node-schema validation before mutation. Both workflows remain inactive/manual-only; node counts remain 18 and 22; execution payload retention remains disabled.
- Fresh manual regression:
  - Line Routing execution 5699: `PH4-INBOUND-LINE-ROUTING-5699`, 5/5 PASS, cleanup verified clean, zero leftovers, no provider/send.
  - Sender Resolver execution 5705: `PH4-INBOUND-SENDER-RESOLVER-5705`, 27/27 PASS, no provider/real contacts/raw phone/raw message persistence.
  - All four exact-tag fixture tables read back zero rows after cleanup.
- Report: `PHASE4_INBOUND_ACCEPTANCE_UNIQUE_RUN_ID_2026-11-23.md`. Historical rows with old fixed IDs are preserved; no historical records were rewritten.
- PostgreSQL roles `phase4_smsir_runtime` and `phase4_smsir_audit` are provisioned but remain NOLOGIN/passwordless because local/loopback pg_hba entries use trust. Owner must set independent passwords out of band, then confirm only that they are set. After confirmation, enable LOGIN in a controlled step and create separate n8n credentials. Never share passwords in chat.
- Existing `CRM PostgreSQL - Local` remains on 38 nodes across 19 inactive workflows. Do not bulk-rebind; audit paths first, runtime only after HMAC/Inbox+Ledger gates, admin DDL only on controlled admin path, cleanup requiring DELETE excluded from runtime, Processor still needs review for `inbound_action_confirmation`.
- HMAC Crypto v2 credential still absent; actual n8n HMAC runtime test remains blocked on the disposable synthetic Crypto credential created through n8n UI. No SQL/API/real-key/Code-node bypass.
- Retention/lifecycle/key custody and recovery owner decisions remain open. No Inbox HMAC migration, suppression Ledger DDL, real Intake release, provider GET/POST, customer SMS, workflow activation, or Phase 1/Stage change.

---

## ACTIVE PHASE 4 OVERRIDE — P4-0013 — 2026-11-23

- The two least-privilege roles `phase4_smsir_runtime` and `phase4_smsir_audit` are provisioned, but currently NOLOGIN and passwordless.
- Reason: live `pg_hba_file_rules` showed local socket and loopback rules use `trust`; remote TCP uses `scram-sha-256`. Enabling passwordless LOGIN would still allow local/loopback connections without a password. NOLOGIN is a temporary hold until credentials are ready.
- Read-back confirms `rolcanlogin=false`, `rolpassword IS NULL`, no elevated attributes/memberships, and original least-privilege grants unchanged.
- Owner/UI prerequisite:
  1. Set independent strong passwords out of band via pgAdmin secure role UI or interactive psql `\\password`. Do not share them in chat.
  2. Tell me only that passwords are set; I will enable LOGIN in one controlled SQL step and verify only the boolean/non-null state (never read password values).
  3. Create n8n Postgres credentials in UI: `Phase4 PostgreSQL Runtime` and `Phase4 PostgreSQL Read Only Audit`, using existing endpoint/database/SSL settings but separate role usernames/passwords.
- After those credentials exist, list metadata; bind only read-only audit workflow `2kRpcbVnRpxO6ncD` to Audit first, then test read-only success and write denial. Do not bulk-rebind all 19 workflows.
- Current blast radius of old `CRM PostgreSQL - Local`: 38 nodes across 19 inactive workflows. DDL/setup remains admin-only; read-only audits target Audit; operational Intake/claim target Runtime only after HMAC and Inbox+Ledger gates; synthetic cleanup requiring DELETE does not get Runtime; Processor remains pending because it uses `inbound_action_confirmation`; deprecated Intake remains blocked.
- HMAC Crypto v2 credential remains absent; the HMAC runtime test is still pending the disposable UI credential. Retention/lifecycle/key custody decisions remain open. No Inbox token-column migration or suppression Ledger DDL. Real Intake and all Phase 4 workflows remain inactive; SMS.ir POSTs remain disabled.
- Report: `PHASE4_POSTGRES_LEAST_PRIVILEGE_ROLES_PROVISIONING_2026-11-23.md`.

---

## ACTIVE PHASE 4 OVERRIDE — P4-0012 — 2026-11-23

- PostgreSQL least-privilege roles were provisioned in `crm_state` according to the reviewed draft:
  - `phase4_smsir_runtime`: SELECT/INSERT/UPDATE only on Inbox; no DELETE/TRUNCATE/CREATE, no `inbound_action_confirmation`.
  - `phase4_smsir_audit`: SELECT only on Inbox.
  - Both have LOGIN but no password set, no SUPERUSER/CREATEDB/CREATEROLE/REPLICATION/BYPASSRLS, NOINHERIT, no role memberships.
- Post-commit read-only verification confirms exact grants and deny flags. Do not use either role from n8n until out-of-band passwords are set and n8n credentials are created.
- Next owner/UI prerequisite: set unique passwords for each role via pgAdmin secure role UI or interactive psql `\\password`; never put passwords in chat/GitHub/SQL nodes/execution data. Then create n8n Postgres credentials named:
  - `Phase4 PostgreSQL Runtime`
  - `Phase4 PostgreSQL Read Only Audit`
  Use the same endpoint/database/SSL settings as the existing connection but the separate role username/password. Do not send passwords to ChatGPT.
- After credentials exist:
  1. list them by metadata and bind only read-only schema audit workflow `2kRpcbVnRpxO6ncD` to the Audit credential;
  2. verify a SELECT-only audit works and writes are denied;
  3. bind other read-only audits/capability probes to Audit after per-workflow query review;
  4. plan the Intake and atomic claim runtime bindings only after HMAC/Inbox+Ledger gates pass.
- Latest existing credential blast-radius scan: `CRM PostgreSQL - Local` (ID `38xkogcNOEmMgzxQ`) is attached to 38 Postgres nodes across 19 inactive workflows. Do not bulk-rebind:
  - DDL/setup remains admin-only.
  - Runtime candidates require per-query/caller review.
  - Synthetic seed/cleanup workflows requiring DELETE must not receive runtime.
  - Synthetic Processor remains on hold because it uses `inbound_action_confirmation`, excluded from runtime privileges.
  - Deprecated duplicate Intake remains blocked.
- Report: `PHASE4_POSTGRES_LEAST_PRIVILEGE_ROLES_PROVISIONING_2026-11-23.md`.
- Existing safety gates remain: HMAC Crypto v2 disposable test credential absent; retention/lifecycle/key custody decisions open; no Inbox HMAC migration or suppression Ledger DDL; production Intake remains excluded; all Phase 4 workflows inactive and Sender Adapter POSTs disabled.
- No provider POST, SMS/customer dispatch, workflow activation, migration/cutover, or Phase 1/Stage change.

---

## ACTIVE PHASE 4 OVERRIDE — P4-0011 — 2026-11-23

- Final read-only active-workflow inventory across 277 `n8n_core` workflow definitions found only two active workflows globally: `Product Indexer` (Phase 1) and `aliagha` (not one of the reviewed Phase 4 workflows). Both were left untouched.
- All seven reviewed Phase 4 workflows are inactive/unpublished: Main, Inbound Resolver, Primary Resolver, JIT Resolver, Sender Adapter, Inbound Sender Resolver Acceptance, Inbound Destination Line Routing Acceptance.
- Execution-data retention is disabled for manual/success/error/progress on all seven.
- Current strict caller boundaries: Primary Resolver = Main only; JIT = Sender Adapter only; Sender Adapter = Main only; Inbound Resolver = only the two reviewed synthetic acceptance harnesses. Real Intake and deprecated Intake duplicate remain excluded.
- Both SMS.ir Sandbox and Production HTTP POST nodes in Sender Adapter remain disabled.
- n8n_core and n8n_pg_stage health endpoints both HTTP 200; core, Stage, CRM Postgres and Qdrant remain Up.
- HMAC Crypto v2 credential inventory remains zero; the real credential-binding test is still blocked on the disposable UI credential. Do not bypass via undocumented API/SQL/real credentials or a Code-node replacement.
- Owner-policy gates remain open: HMAC key custody/recovery/compromise; suppression retention period/clock/refresh; authorized STOP lifecycle reactivation and audit; least-privilege runtime/audit Postgres roles. Keep Inbox/Ledger DDL and real Intake blocked.
- No active Phase 4 workflow, provider POST, customer dispatch, migration or cutover. No Phase 1 resource was changed.

---

## ACTIVE PHASE 4 OVERRIDE — P4-0010 — 2026-11-23

- Inbound Resolver `KVcYjDlzmSp90ebx` now has a list-only caller policy for exactly two reviewed synthetic acceptance harnesses. This setting was re-read before manual acceptance.
- Both allowed synthetic callers were manually run once:
  - `ISWeJFRH6QF63oHG` — Line Routing 5/5 PASS; cleanup verified; zero leftover fixtures; no provider/real send.
  - `JCFoBa08yPxjsoOF` — Sender Resolver 27/27 PASS; no real provider/contacts; no raw phone/message persistence; zero leftover fixtures.
- Evidence is stored as new DataTable rows and the updated report `PHASE4_INBOUND_RESOLVER_SYNTHETIC_CALLER_ALLOWLIST_2026-11-23.md` addendum 8. Manual execution payload retention is disabled on both workflows, so the result was verified via DataTable evidence, not saved execution payload.
- Both harnesses still use fixed Test_Run_ID strings. Repeated runs produce multiple evidence rows with distinct system row IDs/timestamps but repeated Test_Run_ID. Consider replacing these with a unique per-run ID before repeated acceptance cycles; do not change now without a small, reviewed implementation step.
- Real Intake `pTxJ40js8cVlNUTb` remains excluded from the Resolver allowlist; deprecated duplicate `lC5csAysDViyTwMJ` also remains excluded. Do not run or enable them. Intake provider GET remains disabled; its Inbox INSERT uses the existing privileged CRM PostgreSQL credential.
- Caller boundaries remain: Primary Resolver = Main only; JIT Resolver = Sender Adapter only; Sender Adapter = Main only. Provider POSTs disabled. All Phase 4 workflows inactive/unpublished.
- Main manual execution retention is now disabled; existing 41 execution records were not deleted. Main remains inactive, 504 nodes unchanged.
- HMAC Crypto v2 credential inventory remains zero and harness uncredentialed; the UI-created disposable synthetic credential remains the only way to validate actual Crypto node credential binding. No API/SQL/real-credential/code-node bypass.
- Before production Intake release or physical ledger DDL: approve least-privilege runtime/audit roles, HMAC custody/recovery, retention period/clock/refresh, authorized STOP lifecycle reactivation/audit, Inbox+Ledger atomic persistence/readback. No retention duration or lifecycle semantics are to be invented.
- No provider GET/POST, SMS, customer data, production workflow activation, SQL DDL/DML, role/grant/credential/key change or migration/cutover occurred in P4-0010.

---

## ACTIVE PHASE 4 OVERRIDE — P4-0009 — 2026-11-23

- Inbound Resolver `KVcYjDlzmSp90ebx` caller allowlist was freshly reviewed against all 277 n8n_core workflow definitions. Four direct callers exist.
- Resolver is now `callerPolicy=workflowsFromAList`, allowlisted ONLY to two reviewed, inactive, no-HTTP/no-credential/no-Postgres synthetic acceptance harnesses:
  - `JCFoBa08yPxjsoOF` — Inbound Sender Resolver Acceptance.
  - `ISWeJFRH6QF63oHG` — Inbound Destination Line Routing Acceptance.
- Real Intake `pTxJ40js8cVlNUTb` remains excluded even though it directly calls the resolver: provider GET is disabled but the graph still contains an Inbox Postgres INSERT using the privileged CRM credential. Do not allow it until runtime role separation, HMAC token creation, Inbox+Ledger persistence/readback and the explicit intake release gates pass.
- Deprecated duplicate `lC5csAysDViyTwMJ` remains excluded.
- Read-back confirmed Resolver inactive, activeVersionId=null, 9 nodes unchanged, manual/success/error/progress data retention disabled. No workflow or harness was executed.
- Report: `PHASE4_INBOUND_RESOLVER_SYNTHETIC_CALLER_ALLOWLIST_2026-11-23.md`.
- The two synthetic callers write/clean up TEST-tagged DataTable fixtures when manually executed; this work only allowlists them and did not execute them. Before running, check for existing tagged fixtures and ensure exact cleanup filters/readback remain safe.
- Main is also now configured with saveManualExecutions=false; its 504-node graph and inactive/unpublished state remain unchanged. Existing 41 manual execution records were not deleted.
- Primary Resolver caller allowlist: Main only. JIT: Sender Adapter only. Sender Adapter: Main only; provider POST nodes remain disabled.
- HMAC Crypto v2 credential remains absent (latest list count zero); do not bypass the UI setup through undocumented API/SQL/real credential/code-node substitution. HMAC harness remains inactive and execution-retention settings disabled.
- Keep retention/lifecycle policy, HMAC key custody/recovery, least-privilege Postgres roles and suppression ledger DDL gated until approved. No provider POST, customer SMS, workflow activation, SQL DDL/DML, role/grant, key/credential or cutover.

---

## ACTIVE PHASE 4 OVERRIDE — P4-0008 — 2026-11-23

- Phase 4 Main `4WbjLyw6AWo229Ym` had `saveManualExecutions=true` while success/error payload retention were already none and progress saving was false. Changed only `saveManualExecutions=false`.
- Read-back confirms Main remains inactive/unpublished, activeVersionId=null, 504 nodes unchanged; manual/success/error/progress data retention all disabled.
- Metadata-only execution listing still returns 41 prior records, all manual. Existing executions were not deleted; no past payload purge is claimed. Report: `PHASE4_MAIN_EXECUTION_RETENTION_MINIMIZATION_2026-11-23.md`.
- n8n_core and n8n_pg_stage both returned HTTP 200 after the change; all four expected containers remained Up. No container restart/reconfiguration.
- Current caller-policy state:
  - Main inactive.
  - Primary Contact Resolver is allowlisted only to Main via workflowsFromAList.
  - JIT Resolver allowlisted only to Sender Adapter.
  - Sender Adapter allowlisted only to Main; both provider POST nodes disabled.
  - Inbound Resolver callerPolicy=none and remains blocked until exact Intake caller path is re-read/approved.
- Continue to prefer the verified Online Backup API archive; do not repeat backup/restore absent a changed dependency.
- The disposable Crypto v2 HMAC credential is still absent (latest `list_credentials(type=crypto)` returned 0). HMAC harness remains inactive and all retention disabled. Create the exact public synthetic credential only through n8n UI; no undocumented API/SQL/production credential/Code-node bypass.
- Lifecycle/retention static review remains open. Do not apply Ledger or Inbox DDL until owner-approved retention duration/clock/refresh, lifecycle reactivation evidence/audit, hold/deletion and key custody/recovery are specified. First release is one fixed per-installation k1, no automatic rotation.
- No provider POST, customer SMS, workflow activation, SQL DDL/DML, role/grant/key/credential changes, migration or cutover.
  
---

## ACTIVE PHASE 4 OVERRIDE — P4-0007 — 2026-11-23

- Primary Contact Permission Resolver `UHA5Hf6qOV9zJMOO` was found with `callerPolicy=workflowsFromSameOwner` while `callerIds` contained Main. Since callerIds is only enforced under `workflowsFromAList`, the previous same-owner policy was broader than the intended Main-only restriction.
- Corrected only its workflow settings to `callerPolicy=workflowsFromAList`, `callerIds=4WbjLyw6AWo229Ym`; read-back confirmed exact values, nodeCount=3, inactive, activeVersionId=null. No call/execute test was run.
- JIT remains allowlisted to Sender Adapter; Sender Adapter remains allowlisted to Main and both provider POST nodes remain disabled. Inbound Resolver remains `callerPolicy=none`; do not widen it until exact Intake workflow ID and invocation path are freshly verified.
- Report: `PHASE4_PRIMARY_CONTACT_RESOLVER_CALLER_ALLOWLIST_FIX_2026-11-23.md`.
- Lifecycle/retention static findings: `PHASE4_SUPPRESSION_LEDGER_LIFECYCLE_STATIC_GAP_REVIEW_2026-11-23.md`. Do not apply ledger DDL until retention/clock/refresh, authorized lifecycle evidence/audit, hold/deletion and role policy are approved.
- HMAC synthetic node config validates but harness `wnHmGQaXwn0Y2Lwp` remains inactive, retention disabled, and no Crypto credential is present. The next runtime proof still needs the disposable public synthetic Crypto credential created through n8n UI; do not bypass this through undocumented APIs, real credentials or a Code-node replacement.
- HMAC key-version model 11/11 and dual suppression static matrix 21/21 are existing synthetic evidence; do not rerun without changed code/dependency.
- No provider POST, customer SMS, Phase 4 workflow activation, SQL DDL/DML, role/grant, key/credential or migration/cutover is authorized by these docs/settings-only items.

---

## ACTIVE PHASE 4 OVERRIDE — P4-0006 — 2026-11-23

- New docs-only static review: `PHASE4_SUPPRESSION_LEDGER_LIFECYCLE_STATIC_GAP_REVIEW_2026-11-23.md`.
- Do not repeat the already green static/CI work absent a changed dependency:
  - HMAC key-version continuity model: 11/11 scenarios, 26/26 assertions, GitHub Actions run 44899789715.
  - Dual suppression logic: earlier 21/21 pure-model pass.
  - Business installation/canonicalization harness: 39/39 synthetic cases, remains inactive and no-send.
- Keep preferred Online Backup API archive `D:\n8n_backups\phase4_n8n_core_verified_20261123\n8n_core_consistent_20261123.tar.gz`; no need to recreate it absent a changed dependency.
- HMAC harness `wnHmGQaXwn0Y2Lwp` remains inactive/unpublished, retention disabled, no Crypto credential bound. Last live list returned zero `crypto` credentials. Its node configuration validates; actual Crypto v2 HMAC runtime still awaits the disposable synthetic credential via n8n UI. No credential-create/delete MCP action is exposed.
- **Do not bypass the UI gap** by extracting secrets, using production credentials, fabricating a credential ID, invoking undocumented APIs, or replacing the Crypto node with a Code node. The test's purpose is to verify Crypto v2 credential binding.
- **Owner-policy gates remain open before physical Ledger DDL:**
  1. Retention class/legal-business basis, duration, clock start, repeat-STOP refresh and purge/deletion disposition.
  2. Authenticated lifecycle authority and evidence required for reactivation/supersession; START or new Contact Permission alone does not release a STOP.
  3. Durable lifecycle audit/idempotency/actor/evidence/previous-state/new-state and hold-check contract. Current draft DDL has the status enum but no physical audit/authorization mechanism.
  4. Per-installation HMAC key custody/recovery/compromise and future rotation/retirement. First release remains one fixed key version per installation; no automatic rotation.
  5. Least-privilege Phase 4 runtime/audit roles and grants; never bind the existing CRM PostgreSQL superuser credential to a new operational worker.
- Do not invent retention periods or transition semantics. Do not create tables/columns, roles/grants, keys/credentials, or modify production resolver/sender workflows until these gates and backup proof are complete.
- Production safety stays unchanged: keep Phase 4 Main, Inbound Resolver, Contact Permission Resolver, JIT Resolver and Sender Adapter inactive/unpublished; no provider POST or customer dispatch.

---

## ACTIVE PHASE 4 OVERRIDE — P4-0005 — 2026-11-23

- Latest recovery artifact to prefer: `D:\n8n_backups\phase4_n8n_core_verified_20261123\n8n_core_consistent_20261123.tar.gz`; SHA-256 `efbbb3390e35280178ce31ecc56b75854a3b324dbf380f331d6445165313532a`. It was built with SQLite Online Backup API while the n8n_core source volume was read-only in a network-isolated helper. Offline restore and all five recorded row counts revalidated; quick_check=ok.
- The first P4-0004 archive and its local deployment companion remain separate verified artifacts; do not overwrite or delete either backup.
- Synthetic n8n AES-256-CBC and AES-256-GCM crypto-class round trips were independently reported PASS using the restored config key in memory. This is not a persisted credential decryption test and no real credential rows were decrypted.
- Latest live host check: n8n_core and n8n_pg_stage /healthz both HTTP 200; core, Stage, CRM Postgres and Qdrant Up. Do not stop/restart/reconfigure/migrate/cut over either n8n track.
- HMAC node configuration was validated against the live n8n Crypto v2 schema: PASS. HMAC harness `wnHmGQaXwn0Y2Lwp` remains inactive/unpublished with all execution-retention settings disabled.
- Current `list_credentials(type=crypto)` count=0. The connected n8n MCP surface has no create/delete credential operations.
- **NEXT:** owner/UI operator must create the disposable public synthetic Crypto credential in n8n UI exactly as documented in `PHASE4_CRYPTO_V2_HMAC_SYNTHETIC_HARNESS_2026-11-21.md`:
  - Name: `Phase4 HMAC Synthetic Test Only`
  - Type: `Crypto`
  - Hmac Secret: `PHASE4-SYNTHETIC-HMAC-TEST-ONLY-KEY-2026-11-21`
  This is a public deterministic test fixture only, never a production/business/customer key. Do not send the secret in chat.
- After it exists, re-read it by name/type, bind it to `Crypto — HMAC SHA256 (Synthetic Credential)`, run the existing inactive manual harness once, and inspect only sanitized PASS/FAIL result (no inputs or digest). Then delete the disposable credential through the n8n UI; keep the workflow inactive.
- Do not export/decrypt actual credential rows. Existing persisted-credential decryption remains unverified; no plaintext should be produced.
- After the synthetic HMAC test, obtain the separate owner decisions for production HMAC key custody/versioning and suppression retention/deletion before any production implementation.
- Keep Phase 4 Main, Inbound Resolver, Contact Permission Resolver, JIT Resolver and Sender Adapter inactive/unpublished; no provider POST, SMS or customer dispatch.

---

## ACTIVE PHASE 4 OVERRIDE — P4-0004 — 2026-11-23

- Latest verified Phase 4 recovery checkpoint: local n8n_core .n8n archive is created, host SHA-256 matched, and offline extraction into a separate restore-probe folder passed SQLite integrity and content-count checks.
- Archive: D:\n8n_backups\phase4_n8n_core_full_20261123\n8n_core_full_20261123.tar.gz (86,811,765 bytes; SHA-256 fc9b74917e5f38ae2beaf7abf2728b16d190af98dae179a662c35513ebee0d19). The adjacent deployment folder contains local copies of D:\automation_project\docker-compose.yml and .env; these files contain sensitive deployment values and must remain local, never GitHub.
- Verified restored SQLite: integrity_check=ok, 104231 pages, 206 tables, 277 workflow rows and 41 credential rows. Archive contains config, database.sqlite, nodes and storage, and no WAL/SHM members. The restore probe is offline file/database validation, not a full runtime boot.
- n8n_core remains operational and unchanged; /healthz returned HTTP 200. n8n_pg_stage remains separate. Do not stop/restart/reconfigure/migrate/cut over either track.
- Harness Rxk3l4VhU99UpLTY remains inactive; execution retention is now read back as disabled for manual/success/error data.
- **OPEN GATE:** existing credential decryption has NOT been verified. The n8n CLI plaintext-decryption export attempt was blocked by host-tool safety controls before execution; no decrypted credential file or secret output exists. Complete a harmless check only against the isolated restore copy through an approved method; never paste, print, commit or upload credential data.
- Until credential decryption is verified, do not create/use the Crypto v2 credential, apply Inbox/Ledger DDL, create Postgres roles/grants, alter production resolvers/senders, enable provider POSTs or send customers messages.
- After decryption proof, resolve owner policy gates for HMAC key custody/versioning and suppression retention/deletion. Only then proceed to the approved HMAC and ledger implementation sequence.
- Scope note: this package is the n8n_core .n8n state plus deployment configuration companion; it does not back up the separate crm-postgres data volume or the n8n_pg_stage volume.


---
## ACTIVE EXECUTION RULE — Preserve parallel n8n tracks — 2026-11-21
- Do not plan or perform a migration of the currently used `n8n_core` instance. Owner explicitly wants two parallel paths for now.
- Track A: preserve operational `n8n_core` on SQLite, port 5678, volume `automation_project_n8n_storage`; no restart/reconfigure/repoint/volume swap.
- Track B: keep `n8n_pg_stage` on PostgreSQL database `n8n_migration_test`, port 5679, separate volume `n8n_pg_stage_storage`; all stage tests and writes stay isolated here.
- PostgreSQL `crm_state` is a separate CRM state database, not the n8n_core database.
- Before any SQL write, confirm container + DB + role. Do not expose port 5432 publicly or disclose credentials.
- Continue stage work independently while protecting Track A. Any future cutover needs a new explicit owner decision, verified full backup/restore and rollback plan.
- Detailed observed configuration: `N8N_PARALLEL_RUNTIME_TRACKS_DECISION_2026-11-21.md`.

---

## PHASE 4 — Role preflight and HMAC harness fixture confirmed — 2026-11-21

Completed:
- Read-only role preflight execution 5641: proposed runtime/audit roles absent, current crm_app is superuser/database/schema owner, PUBLIC CONNECT true but PUBLIC schema usage/create false.
- Updated role SQL draft to grant CONNECT directly to both proposed roles.
- Independently recomputed both public synthetic HMAC-SHA256 vectors; both expected digests match exactly. Actual n8n HMAC still untested.
- No role, grant, password, DB schema or credential changed.

Remaining:
1. Full host backup + isolated restore.
2. Create runtime and audit roles with secure out-of-band passwords; create n8n credentials; validate least privilege.
3. Rebind schema audit to the read-only audit credential (currently it uses the superuser credential).
4. Create disposable Crypto credential from harness document, attach to wnHmGQaXwn0Y2Lwp, execute once, delete the disposable credential.
5. Owner-approved key custody/recovery and retention policy.
6. Then implement migration/ledger/operational processor and two outbound suppression checks.

Do not activate workflows or enable provider POSTs.

---

## PHASE 4 — Immediate next security gates — 2026-11-21

1. Host gate: connect Desktop Commander to the Windows host; run backup preflight and prove full .n8n volume backup + isolated restore.
2. PostgreSQL role separation: current "CRM PostgreSQL - Local" is SUPERUSER and BYPASSRLS, owns Inbox and can CREATE ROLE/DB/SCHEMA and DELETE/TRUNCATE. At least 12 Phase 4 workflows bind it, all inspected inactive. Do not use it in a new operational worker.
3. After backup/restore, create phase4_smsir_runtime and phase4_smsir_audit roles with separate out-of-band passwords; create matching n8n credentials and verify least-privilege behavior. Use role plan file database/roles/2026-11-21_phase4_postgres_least_privilege_roles_draft.sql. Rebind only after inspection.
4. Crypto gate: official n8n docs confirm Crypto v2 HMAC uses Crypto credential field Hmac Secret; local TypeScript extractor is incomplete. Create the disposable synthetic credential specified in PHASE4_CRYPTO_V2_HMAC_SYNTHETIC_HARNESS_2026-11-21.md, attach to workflow wnHmGQaXwn0Y2Lwp, run two exact HMAC vectors, then delete the test credential. Harness saves no execution data and remains inactive.
5. Owner-approved key custody/recovery and suppression retention/deletion decisions.
6. Only after these gates, apply Inbox migration, create suppression ledger, build new operational Processor and implement primary/JIT gates. Do not modify the synthetic-only Processor.
7. No workflow activation, provider POST enablement, or customer message until all gates are evidenced.

Completed this turn:
- PostgreSQL 17.11 privilege probe execution 5640: current credential is superuser + bypass RLS, table owner and has full Inbox DML/truncate + schema/database/role creation.
- Identified at least 12 inactive workflows bound to this credential.
- Created role separation SQL/design drafts; not executed.
- Confirmed official Crypto v2 dedicated credential semantics and created a 4-node synthetic HMAC harness, not yet credential-bound or executed.

---

## PHASE 4 — PostgreSQL expression rehearsal complete — 2026-11-21

- Live read-only schema audit succeeded (execution 5633).
- PostgreSQL-native synthetic test of the proposed Inbox CHECK expression succeeded **15/15** (execution 5637); the query is SELECT-only and no table/data was changed.
- This does not prove the full DDL migration parses/applies; do not apply migration until full backup/restore and Crypto runtime gates pass.
- Revised Ledger draft to retain both first and last provider event provenance separately across Sandbox/Production (each with environment, receive ID, source endpoint, opaque line reference), so repeated cross-environment STOP events cannot overwrite or misrepresent the first event.
- No SQL changes to live DB, no HMAC credential, no provider call/SMS.

---

## PHASE 4 — Live schema audit complete — next action gates — 2026-11-21

Completed:
- Built inactive two-node read-only PostgreSQL schema audit workflow `2kRpcbVnRpxO6ncD` in Eren work.
- Manual execution `5633` succeeded using existing PostgreSQL credential. Query was SELECT-only against information_schema/catalogs; no receipt/customer records were read.
- Confirmed live Inbox table has 22 columns, no suppression token fields, no suppression ledger table, and no named raw mobile/phone/message columns.
- Confirmed the existing command vocabulary already supports the final START/STOP/provider 11/12 command names and six constraints are validated.
- Saved detailed result in `PHASE4_POSTGRESQL_READ_ONLY_SCHEMA_AUDIT_2026-11-21.md`.

Still blocked:
1. Desktop Commander host connection to run backup preflight.
2. Full `.n8n` backup and isolated restore proof.
3. Disposable synthetic Crypto v2 Credential and real HMAC runtime proof.
4. Owner-approved key custody/recovery and retention/deletion policy.

After gates:
- Apply the reviewed additive Inbox migration, create the suppression ledger, and re-run the read-only schema audit.
- Build the separate operational Processor and dual outbound checks according to `PHASE4_DUAL_SUPPRESSION_GATE_CONTRACT_AND_ACCEPTANCE_2026-11-21.md`.
- Do not modify synthetic-only processor, activate workflows, enable provider POSTs or send customer messages before release gates.

No SQL was applied, no HMAC credential created, no SMS/provider call occurred, and all new audit workflow remains inactive.

---

## PHASE 4 — Next engineering task after backup/HMAC host gates — 2026-11-21

- Dual-gate contract and 21-case static acceptance matrix have been written in `PHASE4_DUAL_SUPPRESSION_GATE_CONTRACT_AND_ACCEPTANCE_2026-11-21.md`.
- Static matrix passed 21/21; no n8n, PostgreSQL, HMAC Credential, phone, or provider API used.
- Do not yet update Contact Permission Resolver, main pre-Attempt gate, JIT Recipient Resolver logic, Resolver caller permissions, Intake allowlist, or Processor. They depend on actual Crypto v2 runtime/credential proof and migration/backup readiness.
- Next workflow implementation after gates: (a) HMAC preflight in Resolver, (b) token-ready sanitizer, (c) Intake allowlist/field validation, (d) new operational Processor, (e) primary suppression lookup + pre-Attempt clear gate, (f) JIT lookup before recipient release.
- Preserve the explicit concurrency note: a small race window remains between last JIT read and provider acceptance unless a shared serialization design is proved.

---

## PHASE 4 — Additional checks recorded — 2026-11-21

- Static E.164 normalization cases: 10/10.
- Static Inbox suppression-token tuple cases: 10/10.
- Sender Adapter remains locked/inactive, both POST nodes disabled, all execution retention disabled and caller allowlist restricted to the main Phase 4 workflow.
- Ephemeral Recipient Resolver manual execution-history retention is now disabled. No logic test rerun because this was a settings-only privacy change.
- These checks do not replace actual n8n, PostgreSQL, HMAC credential, backup restore or provider acceptance tests.

---

## PHASE 4 — Next controlled implementation sequence — 2026-11-21

1. Host gate: connect Desktop Commander to the Windows n8n host; run the read-only backup preflight and prove the complete .n8n volume backup plus isolated restore. The prior image archive alone is not enough.
2. Crypto runtime gate: create a disposable synthetic-only Crypto credential through n8n UI, prove Crypto v2 HMAC-SHA256 against known synthetic vectors, verify output HEX and credential binding, then remove/retire the disposable test credential without exposing the secret. Local node type docs are incomplete for HMAC; do not rely only on schema validation.
3. Fix inbound operational path only after gates: authorize only the Intake workflow in the Resolver's caller allowlist; add HMAC token generation for exact STOP on a uniquely verified destination line; sanitizer output must contain only business ID, scope, token, key_version, provider/environment/receive ID/time, source endpoint and opaque destination_line_reference, with all customer/sender/consent references null and no phone/message/token input.
4. Update Intake actionable allowlist only for stop_unmatched_sender_suppression_token_ready and verify all token/provenance/null invariants before inserting as received. Keep non-ready/unverified STOP blocked.
5. Apply the Inbox migration; create the Ledger only after owner-approved retention/deletion and key custody/recovery decisions.
6. Build a new operational Processor (do not modify synthetic-only FBj2RpyGHzu9bnmT). Branch unmatched STOP before Contact Permission lookup; upsert ledger idempotently, exact-readback verify one active row, then finalize Inbox claim. Known START/STOP, provider 11, and provider 12 continue distinct paths; 12 never grants CRM consent.
7. Implement primary suppression lookup inside UHA5Hf6qOV9zJMOO; require explicit clear in main Verify Pre-Send Consent and Recipient before Attempt insert.
8. Implement just-in-time suppression lookup inside tMvw55ND8RGM1Uh2 before raw destination release; both paths must canonicalize to the same E.164 input.
9. Add synthetic operational tests for unknown STOP, duplicate replay, later contact-row creation, strict single-business line scope, missing/invalid key, key-version mismatch, ledger readback failure, primary pre-Attempt block, JIT block, and no destination release on error. No real phone, no provider calls.

Completed this turn:
- Read-only workflow/schema review; current unmatched STOP business_id fallback exists in the nested contract, but Intake still blocks it because token generation is absent.
- Rebuilt both draft SQL files against actual Inbox column names and verified their saved text integrity (9 checks).
- Disabled manual execution-history retention on the ephemeral recipient resolver (settings only). No test rerun because no logic changed.
- No SQL was applied, no Crypto credential exists, no provider SMS/API call occurred, and all reviewed workflows remain inactive.

---

## PHASE 4 — SQL draft validation and remaining implementation gates — 2026-11-21

Completed:
- Inbox token CHECK was hardened against partially NULL values. The all-null tuple remains valid for existing receipts; a suppression-bearing tuple must have all three fields explicitly present.
- Static synthetic invariant matrix: **10/10** expected outcomes.
- Two SQL drafts stored in GitHub, not applied:
  - `database/migrations/2026-11-21_phase4_inbox_hmac_token_columns_draft.sql`
  - `database/schemas/2026-11-21_phase4_inbound_suppression_ledger_draft.sql`
- Ledger table draft contains only business/scope/channel/key-version/token/status/time/opaque source references; no raw PII.
- Operational Processor clarification: do not extend or call the synthetic-only `FBj2RpyGHzu9bnmT`. A new complete operational inbound Processor must support known START/STOP, provider 11/12 (12 blocked), and unmatched STOP suppression. No operational worker has been confirmed.

Still required:
1. Full backup and isolated restore proof on the Windows host.
2. Actual Crypto v2 Credential + HMAC runtime test with synthetic input.
3. Owner-approved key custody/version and retention/deletion policy.
4. Only then apply the Inbox migration, create the suppression ledger, and build the locked operational inbound processor.
5. Add 10+ actual PostgreSQL acceptance cases and verify cleanup/readback.
6. Implement both outbound suppression checks (pre-Attempt and just-in-time).

The 10/10 result is a pure logical check, not actual SQL execution. Do not claim the migration passed PostgreSQL. No SQL or workflow was changed.

---

## PHASE 4 — Single-key initial release and key-version continuity gate — 2026-11-21

- Initial release must use exactly one fixed HMAC key version per business workflow (e.g. k1); do not rotate the secret in the first release.
- Keep HMAC domain format version (`v1` in the token input) separate from the non-secret credential key_version (`k1`).
- Future planned rotation requires outbound HMAC for every retained key version and ledger lookup for each version. Missing old credential or any HMAC/query/readback error means unavailable and blocks send.
- Never retire a key version while suppression rows still require it. No retention policy is approved, so do not invent key/row expiry.
- If key loss/compromise is suspected, fail closed for all customer dispatch under this workflow until recovery/re-tokenization is proven.
- Add acceptance cases for old-version suppression hit, current-version hit, all-version clear, missing historical credential, HMAC/query error, and early-retirement rejection before any future rotation.

---

## PHASE 4 — Next implementation sequence: HMAC token → claimable Inbox → dedicated no-customer worker — 2026-11-21

1. Reconnect Desktop Commander and run `tools/phase4-n8n-backup-preflight.ps1`; verify full consistent SQLite .n8n backup and isolated restore. Script not yet executed; no PowerShell runtime is available in this current environment.
2. After recovery/custody approval, create a disposable Crypto credential and run synthetic HMAC vectors with execution-data saving disabled. Static parameter validation already passed 1/1 positive and 1/1 expected-negative.
3. In Resolver, create temporary HMAC input only for exact unmatched STOP with valid line, fixed Business_ID, canonical mobile and Receive ID. Crypto HMAC SHA256/HEX, then immediately sanitize to token/scope/key version; no phone or HMAC input output.
4. Extend PostgreSQL Inbox with `suppression_scope`, `recipient_token`, `key_version`; update Intake insert and Processor readback. Allow unmatched STOP to enter `received` only when Business_ID fixed, Customer_ID/sender_reference NULL, token 64-char lowercase HEX, scope exact and key version present. Otherwise keep blocked. Atomic Claim already handles received.
5. Build a separately controlled operational Processor; do not relax synthetic-only `FBj2RpyGHzu9bnmT` (five fixed test IDs, acceptance-only caller). Its unmatched STOP branch must execute after claim and before Contact Permission read, persist/readback the idempotent suppression row, then finalize receipt.
6. Primary outbound guard: in Contact Permission Resolver `UHA5Hf6qOV9zJMOO`, compute the token before destination sanitization; Main allows Attempt creation only for explicit `suppression_check.status=clear`.
7. Just-in-time outbound guard: in Ephemeral Resolver `tMvw55ND8RGM1Uh2`, recompute/check current destination before releasing it to Sender Adapter. Any match or uncertainty returns no sendable destination.
8. Add focused synthetic tests for unmatched STOP claim, ledger idempotency/readback, later-created customer still blocked, both outbound guards, failures fail closed and PII absence. Do not repeat already-passed 31/31, 10/10, 27/27, 5/5 suites without relevant changes.

Customer dispatch remains blocked; do not activate any workflow or enable POST.

---

## PHASE 4 — Current external follow-up and host blockers — 2026-11-21

- No new Gmail response from `info@sms.ir` after 2026-11-20. Corrected draft remains unsent; no ticket filed. Do not send without explicit owner approval.
- SMS.ir browser tab is at login/identify; no new line/template evidence.
- Desktop Commander still has no connected device. Run `tools/phase4-n8n-backup-preflight.ps1` only when host connection is restored; then arrange consistent SQLite backup and isolated restore.
- n8n connector has returned. Safe next work is read-only design/schema work and node validation only; no Credential creation endpoint is available and there are zero `crypto` credentials.
- Do not activate any Workflow, enable POST, run the destructive latest-inbox intake, or send customer SMS.

---

## PHASE 4 — Inbound STOP token handoff: next design/implementation sequence — 2026-11-21

1. Keep the current Resolver's strict normalization, local verified-line check and single fixed Business_ID. For unmatched exact STOP, create HMAC only while the normalized mobile remains transient. Keep its existing execution-data retention controls (`saveExecutionProgress=false`, success/error/manual execution saves disabled).
2. Add a post-Crypto sanitizer. Only allow out: verified status, fixed Business_ID, `suppression_scope=internal_stop`, 64-char lowercase HEX `recipient_token`, `key_version`, ReceiveReturnId/time/provider/environment and opaque line ref; all Customer_ID/contact refs remain null. No raw phone, message, normalized mobile, line number or HMAC input.
3. Update Intake's actionable-state allowlist and inbox insert only after HMAC success; blocked stays blocked on any missing/unavailable/invalid token/key/line/Business_ID. Inbox columns required: `suppression_scope`, `recipient_token`, `key_version`. Add a check constraint linking all-or-none fields and the unmatched STOP no-customer invariants.
4. Create the dedicated `phase4_smsir.inbound_suppression_ledger` only after runtime HMAC, backup/restore, key custody and retention are approved. Use a unique business-local key of Business_ID + internal_stop + sms + key_version + token; no raw PII.
5. Do **not** edit `FBj2RpyGHzu9bnmT` for production. It is a synthetic-only Processor with hardcoded test ReceiveReturnIds and only the Acceptance harness as caller. Build a separate, locked operational Processor after the HMAC/DB gates.
6. Operational Processor branch order: claim receipt → read row/token fields → unmatched STOP token branch before any Contact Permission read → upsert suppression ledger → exact-row readback → finalize receipt under claim. Known sender commands continue to the existing permission path. Any token/ledger/readback/claim uncertainty keeps dispatch blocked.
7. Outbound side remains dual-checked: pre-Attempt check inside the PII-isolated Contact Permission Resolver, then just-in-time check inside the Ephemeral Recipient Resolver immediately before destination is released to Sender Adapter.

No schema or workflow changes yet. First complete host full-backup/isolated restore and actual Crypto credential/runtime vector test.

---

## PHASE 4 — Corrected HMAC suppression implementation order — 2026-11-21

Live graph inspection identified the exact safe integration points. The Sender Adapter receives a Parent Attempt **after** Main has created it, so an Adapter-only check is insufficient.

1. **Inbound creation:** add HMAC for exact unmatched `توقف` inside Inbound Resolver `KVcYjDlzmSp90ebx` before raw mobile is discarded. Pass only token/scope/key-version into the minimized inbox receipt. In Processor `FBj2RpyGHzu9bnmT`, branch after active claim and before Contact Permission read; persist/readback idempotently, then finalize.
2. **Primary outbound pre-Attempt check:** in Contact Permission Resolver `UHA5Hf6qOV9zJMOO`, after exact single current Permission row read and before its Code node removes `Recipient_Destination`, calculate same canonical token and read the same business-local ledger. Return only decision metadata. Update Main `Verify Pre-Send Consent and Recipient` so only explicit `suppression_check.status=clear` can pass. Any other state blocks before `Build/Insert Operational Message Attempt`.
3. **Just-in-time outbound recheck:** add the same token+ledger verification inside Ephemeral SMS Recipient Resolver `tMvw55ND8RGM1Uh2`, before it returns the transient destination to Sender Adapter. This catches STOP received after Main's check but before provider POST. Adapter contract must require explicit clear and block the send if absent/unknown/blocked/unavailable.
4. Do not place the primary check only in Sender Adapter: it receives an already-persisted Parent Attempt. If the just-in-time check fails after Attempt creation, finalize as blocked-before-provider and do not retry.
5. Use the fixed Business_ID and Crypto key of this one workflow installation; no per-customer business resolution, no multi-business scope.
6. Do not begin steps 1–3 until host full-backup/restore, key custody, and disposable Crypto runtime pass. Do not create the suppression table yet; a missing ledger is not "clear".

Current graph references and rationale are in [the HMAC design draft](PHASE4_UNMATCHED_STOP_PRIVACY_SAFE_SUPPRESSION_DESIGN_DRAFT_2026-11-20.md). No workflow was modified during graph inspection.

---

## PHASE 4 — After n8n connector recovery: validated HMAC config, runtime still gated — 2026-11-21

Completed:
- n8n project preference lookup succeeded (no saved preferences).
- Installed Crypto v2 parameter candidate passed read-only node validation: HMAC, Binary File off, dynamic Value, SHA256, output property, HEX = **1/1 valid**.
- Negative control without Value was rejected with the expected required-field error = **1/1 expected rejection**.
- Verified 0 Crypto credentials globally/project-scoped; no create-credential action exposed.
- Rechecked 101 Phase 4 workflows: all inactive. Main 504-node workflow inactive; Resolver inactive/unpublished; Sender Adapter inactive/unpublished, both POST nodes disabled. Suppression table absent.
- Hardened the host recovery script to avoid reading the full Docker environment into host PowerShell while checking key presence.

Next:
1. Reconnect Desktop Commander; run the read-only preflight script `tools/phase4-n8n-backup-preflight.ps1` and inspect its metadata-only output. It has not been executed or host-parser-tested.
2. Verify full SQLite recovery: a consistent backup of the complete `.n8n` named volume including `config` and `database.sqlite`, plus deployment configuration. Perform any copy with n8n stopped or via a consistent SQLite snapshot. Validate restore on a separate isolated volume and decrypt a harmless existing credential without revealing its value.
3. Only after backup/restore and key-custody approval, create a disposable Crypto credential through the n8n UI. The positive node-parameter validator is not runtime proof. Run a synthetic HMAC vector with execution saving disabled and inspect only a safe token result.
4. Only after runtime proof, implement the business-scoped unmatched STOP ledger and Sender Adapter pre-Attempt check. Add an acceptance test showing a later imported contact with the same canonical number remains blocked.
5. Continue waiting for written account-specific SMS.ir service-route, message-class, blocked-recipient, template, tariff and provider 11/12 confirmation.

Safety:
- Do not activate workflows, enable either POST, create customer permission/line/template approvals, or send customer SMS.
- Do not repeat the accepted inbound 31/31, 10/10, 27/27, 5/5 suites without relevant code changes.
- Do not create a production HMAC secret or suppression table before the backup/restore and runtime gates pass.

---

## PHASE 4 — Read-only host preflight script is ready — 2026-11-21

A Windows PowerShell diagnostic script has been added:
- [tools/phase4-n8n-backup-preflight.ps1](tools/phase4-n8n-backup-preflight.ps1)
- Defaults target container `n8n_core`, named volume mounted at `/home/node/.n8n`, backup directory `D:\\n8n_backups\\n8n_20261101_214814`, and Compose file `D:\\automation_project\\docker-compose.yml`.
- It reports metadata only and never prints/copies encryption key material. It performs no writes, does not stop n8n, and does not create a Credential.
- It checks candidate file presence only. It cannot prove SQLite snapshot consistency or credential decryption; an isolated restore drill is still required.

When Desktop Commander reconnects, execute the script read-only, inspect its output, then arrange a consistent full SQLite backup/isolated restore. Do not stop n8n without a coordinated maintenance window. Do not create HMAC credentials until restore and custody gates pass.

The script has not been executed or runtime-tested because no host device is connected. Do not claim it passed.

---

## PHASE 4 — Full SQLite instance backup must be proven before any Credential creation — 2026-11-21

The exact n8n recovery contract is now confirmed from the official Backup and Restore documentation.

- Default SQLite full backup = entire .n8n folder, including `config` (credential encryption key) and SQLite DB. For Docker this is the named volume mounted at `/home/node/.n8n`; here: `automation_project_n8n_storage`.
- n8n should be stopped before copying the SQLite folder, or a consistent SQLite snapshot method must be used. Do not stop the user's live instance without a coordinated maintenance window.
- CLI workflow/credential `--backup` exports do not include users/roles, execution history/logs, variables or instance settings/key. They are not disaster-recovery backups.
- The known prior backup path `D:\\n8n_backups\\n8n_20261101_214814` has image/rollback notes, but no evidence yet that it includes a consistent full .n8n volume snapshot. Inspect, do not assume.
- Required checks when host access returns: (1) backup has config + database.sqlite and relevant filesystem data; (2) whether custom N8N_ENCRYPTION_KEY is supplied, source only; (3) isolated restore to a separate volume; (4) DB opens and harmless existing credential decrypts; (5) no secret value is printed or copied.
- No plaintext credential export and no enabling encryption-key rotation. Keep production HMAC credential blocked until backup/recovery and key custody are verified.

Source: https://docs.n8n.io/deploy/host-n8n/keep-n8n-running/backup-and-restore/

---

## PHASE 4 — Updated HMAC implementation prerequisites — 2026-11-20

A fresh official n8n documentation review resolves the Crypto v2 field question but tightens the host-backup prerequisite.

1. **Restore n8n connector access first.** Project preferences read failed twice (including one retry after five seconds). Do not modify n8n until this read succeeds.
2. **Reconnect the controlled host route.** Desktop Commander currently has no connected device. The local Docker volume is automation_project_n8n_storage at /home/node/.n8n.
3. **Verify encryption-key source without displaying it.** n8n normally stores an automatically generated key in ~/.n8n; if N8N_ENCRYPTION_KEY is custom/environment-supplied, preserve its exact value only in protected secret storage. Record metadata/booleans only.
4. **Verify full backup/recovery, not just exports.** Confirm backup contains the complete named .n8n volume and deployment configuration. A CLI workflow/credential export or Docker image archive alone is insufficient. Validate an isolated restore can decrypt a harmless existing credential. Do not touch production data.
5. **Do not enable encryption-key rotation** as a shortcut. Current recorded n8n version is 2.28.7; the current official docs warn that before 2.40.3, disabling rotation after new-format writes can make those records inaccessible. The HMAC task does not need rotation.
6. **Use official Crypto v2 contract for the synthetic UI test:** Action=HMAC; Binary File=false; Value receives the temporary hmac_input expression; Type=SHA256; output Property Name=recipient_token; Encoding=HEX; dedicated Crypto credential with Hmac Secret. Never use the old V1 secret node parameter. Local runtime/editor readback is still required.
7. **Create only a disposable synthetic credential after steps 1–5 and owner custody/retention decision.** Run exact test vectors with execution saving disabled; no live phone, provider calls or customer data.
8. **Only after runtime proof:** implement the one-workflow/one-business suppression receipt hand-off, idempotent ledger and sender pre-Attempt lookup. Fail closed on any credential/key-version/query/readback issue.

Do not repeat completed inbound acceptance suites (31/31, 10/10, 27/27, 5/5) unless relevant logic changes. Customer dispatch remains blocked.

Detailed gate and official-source links: [PHASE4_UNMATCHED_STOP_PRIVACY_SAFE_SUPPRESSION_DESIGN_DRAFT_2026-11-20.md](PHASE4_UNMATCHED_STOP_PRIVACY_SAFE_SUPPRESSION_DESIGN_DRAFT_2026-11-20.md).

---

## PHASE 4 — Immediate access and release-gate checkpoint — 2026-11-20

The latest public-source review is documented in [SMS.ir service-route evidence](PHASE4_SMSIR_SERVICE_ROUTE_EVIDENCE_AND_SUPPORT_FOLLOWUP_2026-11-20.md). It adds first-party SMS.ir evidence for the Bulk/Verify split and legitimate service-line examples, but it does **not** authorize the current Advertising line, any message class, or blocked-recipient delivery.

**Current access blocker:** the n8n project-preference read failed twice (including one retry after five seconds), and Desktop Commander returned no connected devices. No n8n write or execution was attempted. Continue with these steps when access is restored:

1. Recheck the n8n project preferences before any n8n modification. Do not alter workflows while the connector is unavailable.
2. Run host-side encryption-key recovery preflight using metadata/booleans only: persistent `N8N_ENCRYPTION_KEY` configured, source, backup reference, and restore-test status. Never print or copy the secret.
3. Verify Crypto v2's live HMAC Value field and dedicated `crypto` credential binding with a disposable synthetic credential and isolated synthetic input. No real credential or key until host backup/recovery, custody, rotation/versioning and retention are approved.
4. Only after gates 1–3, implement the one-workflow/one-business unknown-sender STOP HMAC ledger and sender pre-Attempt lookup. Test only the newly affected branches; do not repeat the already-passed 31/31 command matrix, 10/10 Processor, 27/27 Resolver, or 5/5 line-routing suites unless their code changes.
5. Obtain written SMS.ir confirmation tied to the exact account, line, transactional/customer-requested message purpose, blocked-recipient reachability, Verify template policy, `لغو ۱۱` / 11 / 12 handling and tariff. The corrected Gmail draft remains UNSENT; no provider response was found.

Keep all customer workflows inactive, all customer POST nodes disabled, and all production registries unchanged. No customer SMS is authorized.

---

## PHASE 4 — Next actions under one-business-per-workflow architecture — 2026-11-20

Architecture fixed by owner:
- Each deployed Phase 4 workflow serves **one business only**.
- Each business has its own workflow and Google Drive/storage connection; initial setup is manual.
- One fixed Business_ID is entered at setup. No runtime customer-to-business selection, tenant resolution, or cross-workflow search.
- The inbound line registry validates the line registered for this one workflow; all line records in the installation must use the same fixed Business_ID.

Completed and do not rerun unless code changes:
- Single-business Resolver acceptance: execution **5589**, evidence row **15**, run `PH4-INBOUND-SENDER-RESOLVER-2026-11-20-07`: **27/27 PASS**.
- Strict Iranian mobile canonicalization: +98 / 0098 / 09 forms, Persian and Arabic digits and permitted separators accepted; letters, multiple plus signs, extension and short input rejected.
- Post-change single-business inbound line validation: execution **5583**, evidence row **6**, run `PH4-INBOUND-LINE-ROUTING-2026-11-20-02`: **5/5 PASS**.
- Resolver, acceptance harness and line routing harness inactive/unpublished; Resolver caller policy `none`. Test fixture tables return zero.

Next work, in order:
1. **Host-side encryption-key recovery:** when Desktop Commander connects, inspect only whether `N8N_ENCRYPTION_KEY` is configured persistently, its source, backup reference and restore-test status. Never reveal or copy the key value.
2. **Crypto v2 UI/runtime proof:** verify the live HMAC Value field and dedicated `crypto` credential reference using a disposable synthetic credential. No Crypto credential currently exists and no connected tool can create one. Do not use a workflow text parameter for the secret.
3. **Implement one-installation STOP suppression only after gates 1–2 and retention approval:** use the fixed Business_ID from manual setup in `PH4|SUPPRESSION|v1|installation|{Configured_Business_ID}|sms|{Canonical_E164}`; create one ledger for this business workflow, add explicit token/key-version handoff fields, branch unmatched STOP in the Processor, verify idempotent persistence, and check the same token in the Sender Adapter before Attempt creation. Any Crypto/lookup/readback failure blocks dispatch.
4. **Keep `11` and `12` separate** under the existing command contract. Do not add provider-wide cross-installation suppression or a multi-business namespace unless SMS.ir/operator gives a written requirement and the owner approves it.
5. **Independent SMS.ir approval gate:** obtain written confirmation for service-line eligibility, message purpose/route, advertising-blocked recipients, Verify templates, `لغو ۱۱` / 11 / 12 handling and tariff. Correct Gmail draft `r-3020035260771406759` to `info@sms.ir` remains UNSENT; no reply exists.

Do not activate inbound live GET, customer Sender Adapter, Owner dispatch or report retrieval. Do not create a production key, Credential or suppression ledger until key backup/recovery, Crypto runtime, retention and owner key custody are proven. No customer SMS is authorized.

Detailed evidence:
- [Inbound command/Resolver acceptance](PHASE4_INBOUND_COMMAND_AND_PROCESSOR_ACCEPTANCE_2026-11-20.md)
- [Single-business unmatched STOP HMAC design](PHASE4_UNMATCHED_STOP_PRIVACY_SAFE_SUPPRESSION_DESIGN_DRAFT_2026-11-20.md)
- [SMS.ir service route evidence](PHASE4_SMSIR_SERVICE_ROUTE_EVIDENCE_AND_SUPPORT_FOLLOWUP_2026-11-20.md)

---

## PHASE 4 — Next bounded actions after unknown STOP business-scope fix — 2026-11-20

Completed since the prior checkpoint:
- Resolver now retains the unique verified line's Business_ID for unknown-sender exact `توقف`, with Customer_ID and Recipient_Reference still null.
- Resolver acceptance latest evidence row **id 13**, test run `PH4-INBOUND-SENDER-RESOLVER-2026-11-20-05`: **19/19 PASS** (execution 5529).
- Destination-line routing latest evidence row **id 5**: **5/5 PASS** (execution 5549), cleanup verified and zero leftovers.
- All relevant workflows were returned to inactive/unpublished state; Resolver caller policy is `none`. No provider calls or real messages.

Next tasks, in order:
1. **Host-side encryption-key recovery preflight:** no Desktop Commander device is connected. When local host access is available, read only boolean/metadata for whether `N8N_ENCRYPTION_KEY` is persistently configured, its source, whether the matching value is secured in backups, and whether a restore drill succeeded. Never print/copy the key.
2. **Crypto v2 UI/runtime preflight:** instance schema confirms HMAC/SHA256/HEX and credential reference `crypto`; the official node guide documents HMAC `Value`, but the MCP-generated local type omitted this property. A test-only Crypto credential and a tiny isolated HMAC execution are needed to verify field mapping. No credential creation tool is available and no credential currently exists. Do not use V1's `secret` parameter.
3. **Strict phone canonicalization:** harden the normalizer and add positive/negative synthetic cases before any HMAC. Current `replace(/\\D/g,"")` is too permissive for cryptographic identity.
4. **Only after gates 1–3:** design and migrate explicit `recipient_token`, `suppression_scope` and `key_version` fields into the inbox hand-off, add the Processor's unmatched STOP branch and idempotent suppression ledger, then add Sender Adapter pre-Attempt lookup and readback acceptance.
5. **Independent provider gate:** obtain written account-specific SMS.ir service-line approval, message purpose/route eligibility, advertising-blocked recipient reachability, Verify template rules, `لغو ۱۱` and 11/12 behavior, and tariffs. Correct Gmail draft `r-3020035260771406759` to `info@sms.ir` remains UNSENT; no provider reply exists.

Do not repeat completed suites unless code changes. Do not activate inbound live GET, customer Sender Adapter, Owner dispatch or report retrieval. Do not create a production key/credential, populate line/template/permission registries, or send customer SMS.

Detailed documents:
- [Inbound acceptance and exact unknown STOP evidence](PHASE4_INBOUND_COMMAND_AND_PROCESSOR_ACCEPTANCE_2026-11-20.md)
- [Unmatched STOP HMAC design and reference vectors](PHASE4_UNMATCHED_STOP_PRIVACY_SAFE_SUPPRESSION_DESIGN_DRAFT_2026-11-20.md)
- [SMS.ir service-route evidence and support follow-up](PHASE4_SMSIR_SERVICE_ROUTE_EVIDENCE_AND_SUPPORT_FOLLOWUP_2026-11-20.md)

---

## PHASE 4 — Synthetic HMAC reference vectors prepared — 2026-11-20

- Added deterministic test-only HMAC-SHA256/HEX vectors to [the unmatched STOP privacy design](PHASE4_UNMATCHED_STOP_PRIVACY_SAFE_SUPPRESSION_DESIGN_DRAFT_2026-11-20.md). They cover repeat identity stability, business scoping, changed recipient, and a separate provider scope.
- The fixture key and +999... phone-like values are test data only and must never be used for production or sent to any provider.
- These reference values verify the algorithm definition only. They do not prove the live n8n Crypto node executes, the credential binding works, or the production key/backup is recoverable.
- Current instance schema: Crypto v2 supports HMAC / SHA256 / HEX and a crypto credential reference. Project credential inventory has zero existing crypto credentials.
- No credential-creation action is available in the connected n8n tool set, and Desktop Commander currently has no connected device. Runtime HMAC acceptance remains pending a disposable test credential through an approved UI/remote-host path; production credential and suppression ledger remain uncreated.

---

## PHASE 4 — Local Crypto v2 schema verified; credential creation still gated — 2026-11-20

- The connected n8n instance reports `n8n-nodes-base.crypto` v2 with HMAC support, SHA256, HEX/BASE64 output and a dedicated `crypto` credential reference. The HMAC credential field is `Hmac Secret`.
- Read-only project credential inventory: **0** existing credentials of type `crypto`. No secret or credential was created.
- Use SHA256 + HEX for the proposed deterministic token only after the preflight; never place a raw secret in node parameters, Code, input/output, pinned data or GitHub.
- The local Windows `N8N_ENCRYPTION_KEY` source and its recoverable backup copy remain **UNVERIFIED** because no Desktop Commander device was connected. This must be verified (without reading or printing the key value) before credential creation.
- Updated design: [PHASE4_UNMATCHED_STOP_PRIVACY_SAFE_SUPPRESSION_DESIGN_DRAFT_2026-11-20.md](PHASE4_UNMATCHED_STOP_PRIVACY_SAFE_SUPPRESSION_DESIGN_DRAFT_2026-11-20.md).

---

## PHASE 4 — Host-side HMAC key recovery preflight remains unverified — 2026-11-20

- The unmatched-STOP HMAC proposal is design-only. Before creating any Crypto credential, inspect the local Windows deployment read-only for `N8N_ENCRYPTION_KEY` presence/source and verify that the matching value is recoverable from the protected backup set.
- The Desktop Commander device list returned **no connected device**, so Compose/env-file/backup inspection could not be performed. Do not infer key persistence or recoverability from public n8n documentation.
- The future host-side check must not print or copy the key value. It should return only whether it is configured, where it is sourced from, whether a secure backup reference exists, and whether a controlled restore check has passed.
- Do not implement the HMAC suppression table or credential until key custody, recovery, access ownership, key rotation, retention and business-vs-provider scope are resolved.

---

## PHASE 4 — Next bounded actions after inbound Resolver acceptance — 2026-11-20

1. **Unmatched internal STOP privacy design:** review [PHASE4_UNMATCHED_STOP_PRIVACY_SAFE_SUPPRESSION_DESIGN_DRAFT_2026-11-20.md](PHASE4_UNMATCHED_STOP_PRIVACY_SAFE_SUPPRESSION_DESIGN_DRAFT_2026-11-20.md). It proposes business-scoped HMAC tokens using an n8n Crypto credential, never raw phone storage or a plain unsalted hash. Design only: do not create the credential, ledger, or workflow nodes until secret custody, encrypted backup/recovery, owner access, key rotation, retention and scope are approved. Unknown-sender `توقف` is recognized but is not yet a durable future-send suppression.
2. **SMS.ir service route:** request written account-specific confirmation for the exact sender line, service-line eligibility, Bulk/Verify purpose restrictions, reachability to advertising-blocked recipients, template rules, `لغو ۱۱` / 11 / 12 handling and tariff. The Gmail draft `r-3020035260771406759` is now correctly addressed to `info@sms.ir` and remains UNSENT; no provider response exists. Prefer the authenticated support ticket for routing. Do not send the draft without fresh owner authorization.
3. **Maintain all release locks:** do not activate inbound latest-read, customer Resolver, processor, sender adapter, owner dispatch or report retrieval. Do not populate provider registries, use another route to bypass a blacklist, or run customer sends.

Completed evidence — do not rerun unless code changes:
- Existing inbound command matrix: 31/31 PASS.
- Inbound processor: execution 5343, 10/10 PASS.
- Integrated inbound Resolver: execution 5489, 19/19 PASS.
- Destination-line routing: latest evidence row id 4, 5/5 PASS.
- Final fixture registry readback: Contact Permissions, Inbound Invitations, Inbound Lines, Business Config and operational Attempts all 0.

Detailed checkpoint: [PHASE4_INBOUND_COMMAND_AND_PROCESSOR_ACCEPTANCE_2026-11-20.md](PHASE4_INBOUND_COMMAND_AND_PROCESSOR_ACCEPTANCE_2026-11-20.md). Service route evidence: [PHASE4_SMSIR_SERVICE_ROUTE_EVIDENCE_AND_SUPPORT_FOLLOWUP_2026-11-20.md](PHASE4_SMSIR_SERVICE_ROUTE_EVIDENCE_AND_SUPPORT_FOLLOWUP_2026-11-20.md).

---

## PHASE 4 — Next action after inbound acceptance — 2026-11-20

- Inbound processor contract and cleanup are complete: execution 5343 passed **10/10** and final fixture audit returned zero contacts, invitations, receipts and confirmations. Command matrix remains **31/31 PASS**. No need to rerun either suite unless its code changes.
- All temporary workflow publications were reverted. Main Phase 4, inbound latest-receive intake, owner dispatch, Sender Adapter, synthetic processor, atomic claim and acceptance harness remain inactive/locked; POST/GET provider nodes remain disabled.
- **Do not move to customer sending yet.** Next work: obtain written SMS.ir/account-specific evidence for service-line eligibility, Bulk reach to ad-blocked recipients, permitted message classes, Verify template/message-purpose limitations, exact `لغو ۱۱` suffix and 11/12 routing, and plan/tariff.
- Do not insert provider approval into live registries from unofficial documentation or inferred panel status. Do not use another line/method to bypass a blacklist. No real send is authorized.
- Checkpoint: [PHASE4_INBOUND_COMMAND_AND_PROCESSOR_ACCEPTANCE_2026-11-20.md](PHASE4_INBOUND_COMMAND_AND_PROCESSOR_ACCEPTANCE_2026-11-20.md).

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

# NEXT ACTION — Package D slice prepared; C1 source gate requires owner/source evidence — 2026-11-20

- Package B complete and merged: PR #6 merge b3f09a09f09388f178a3188ce7a59f9afb3a7c54; CI run 44734364718 all three jobs PASS.
- Package C1 preflight: PHASE1_PACKAGE_C1_SOURCE_BINDING_PREFLIGHT_GATE_AUDIT_2026-11-20_FA.md. C1 physical DDL and any source I/O remain blocked because no approved exact source-owner manifest/read-only permission is present; all currently reviewed Crosswalk permissions remain false.
- Package D implementation slice: PHASE1_PACKAGE_D_MONEY_UNIT_EVIDENCE_GUARD_IMPLEMENTATION_SLICE_V1_2026-11-20_FA.md. It reuses 48/48 prior synthetic MU/CG/CE decisions and identifies the additive post-C1 hardening: composite Business+Source_Binding FK, exact unit_definition_id/profile match, exact source system/schema/field match, effective interval/freshness and decimal-safe Price Adapter/Guard.
- Package B M007 Evidence currently binds the Money Unit Profile hash to the immutable Config snapshot, but Source_Binding_ID has no C1 FK yet and unit_definition_id input is not independently compared to the profile member. Do not treat that Evidence as proof of a real source until the post-C1 additive linkage is implemented and tested.
- Next physical action remains C1 only after a precise source-owner manifest and explicit read permission are approved. Until then, only static contract design and synthetic tests may proceed. No source registry DDL, read, credential, reader, Qdrant or metadata permission change.
- No live database, Sheet/source, Qdrant, provider, credential/grant, deployment or workflow changed. Phase 4 paused; bale_crm 2 unchanged/inactive/unpublished.

## Mandatory response protocol
Read CHAT_RESPONSE_STATUS_PROTOCOL.md first in every new project chat; end each answer with exactly one required status tag.

---

# NEXT ACTION — Package C1 preflight complete; source manifest/read gate remains open — 2026-11-20

- Package B is merged and fully CI-verified: PR #6 merge b3f09a09f09388f178a3188ce7a59f9afb3a7c54; run [44734364718](https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/actions/runs/44734364718) PASS in all three jobs. Report: PHASE1_PACKAGE_B_CONFIG_ENGINE_POSTGRESQL_CI_VALIDATION_REPORT_2026-11-20_FA.md.
- C1 preflight report: PHASE1_PACKAGE_C1_SOURCE_BINDING_PREFLIGHT_GATE_AUDIT_2026-11-20_FA.md.
- **C1 Task 0 is not yet satisfied.** The latest available Business_Config_Master Crosswalk review (2026-11-17) still has Read_Allowed=FALSE and Write_Allowed=FALSE on all 20 mappings. The previous 148-row Crosswalk audit also had Read_Allowed=FALSE and Write_Allowed=FALSE on every row. MAPPED is not access authorization. The historic Product/Service source census is not fresh source evidence.
- Therefore do not create or enable real Source Connections/Bindings, do not run a Sheet read, do not provision/use a source credential, do not enable Source Reader/Scheduler, and do not write/read Qdrant. No physical C1 registry DDL is authorized by the reviewed source contracts before the exact source-owner manifest and source Read permission gate.
- Engineering defaults for C1 are recorded: one Business-scoped Source Connection; one Binding per Business + logical domain; initial status PENDING_VERIFICATION and enabled=false; read-only snapshot only; default-deny exact fields/filters; no dynamic credential selector; Verifier/Scheduler/Reader capabilities separate.
- The single missing external gate is an approved, exact source-owner manifest and explicit read-only permission for the selected source/principal/resource. The technical format and checks are already specified in the C1 preflight report; routine database/schema defaults remain engineering-owned.
- Package D has 48/48 prior synthetic MU/CG/CE reference decisions; reuse them, do not rerun equivalent cases. D's real evidence requires the exact verified C1 Binding and source price-field proof. Package B's current Evidence binds to the immutable Config Money Unit Profile hash; after C1 exists, add a tenant-scoped FK/scope/effective-period linkage to the actual Source Binding before treating any Evidence as real.
- Safe work while C1 source gate is closed: finish static Package D adapter/Guard integration design and prepare the additive C1 migration proposal without source locators or real rows. Do not cross the live-source gate.
- No live DB/Sheet/source/Qdrant/provider/credential/grant/deployment/workflow was changed. Local Docker rehearsal is not claimed. Phase 4 paused; bale_crm 2 inactive/unpublished/unchanged.

## Mandatory response protocol
Read CHAT_RESPONSE_STATUS_PROTOCOL.md first in every new project chat. End every response with exactly one required status tag.

---

# NEXT ACTION — Package B complete; continue with Package C1 — 2026-11-20

- **Package B Config Engine synthetic infrastructure is merged and CI-verified.** PR #6 merge commit: \`b3f09a09f09388f178a3188ce7a59f9afb3a7c54\`.
- Final GitHub Actions [run 44734364718](https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/actions/runs/44734364718) passed all three jobs: PostgreSQL 17.11 sandbox Apply/Smoke/reverse-Rollback/clean-schema; PostgreSQL two-session concurrency (existing suites + Config draft idempotency + activation CAS); Windows PowerShell 5.1 parse/checksum and PowerShell 7 checksum.
- Report: \`PHASE1_PACKAGE_B_CONFIG_ENGINE_POSTGRESQL_CI_VALIDATION_REPORT_2026-11-20_FA.md\`.
- Migrations now in the explicit 001–008 chain: \`006_phase1_business_config_revision_engine\`, \`007_phase1_business_config_guarded_evidence_and_pinning\`, \`008_phase1_config_evidence_reverification\`. Do not confuse physical Package B Migration 006 with the separate polling-safe-ack M006 design, which remains deferred.
- Final checksums: M006 Config \`ac1dd77f9191b765158083cbae03c2c5e14daffcf3a862c8f849ae861daeaf72\`; M007 \`9a169791def46566db9c659ade27dad87fca47fb0f46ffcf9e22b4facc3ec23d\`; M008 \`9502384bec3927609163c7b8d43148fe1cfbf7736421afa2cca41159a9ef403b\`. M005 remains frozen at \`606720a46107644d3cb83bed92d8848993452e0a7ecc6c3e826b6b6ccf1e6d0a\`.
- **Next engineering step: Package C1 Resource/Source Binding foundation**, additive and isolated. Start with the schema/API + synthetic fixtures for Source Connection and Source Binding in PENDING_VERIFICATION / disabled states, exact tenant scope, evidence/provenance, verifier capability and fail-closed state transitions.
- Do not connect a real Google Sheet/source, use a real credential, enable a reader, grant Crosswalk permissions or read customer/price rows. Existing metadata revalidation was not proven fresh; keep all 148 Crosswalk Read/Write flags false.
- Package D then defines/verifies Money Unit Profile, exact source/field evidence, decimal-safe adapter and price-aware Guard. Real Config activation waits for C1 + D exact evidence and their gates. C2 Resolver/Sync/Qdrant and Answer Core integration remain later.
- CI evidence is GitHub-hosted ephemeral PostgreSQL 17.11 only; no local Docker rehearsal or live \`crm_state\` application is claimed. No live Sheet, source, Qdrant, provider, credential, grant, deployment or n8n workflow changed.
- Keep M001–M005 frozen, the incompatible legacy polling prototype excluded, Phase 4 paused, and \`bale_crm 2\` inactive/unpublished/unchanged.

## Mandatory response protocol
Read \`CHAT_RESPONSE_STATUS_PROTOCOL.md\` first in every new project chat. Every response ends with exactly one required final-line status tag.

---

# NEXT ACTION — Continue with Package B Config Engine — 2026-11-20

- **M005 class-by-class redaction coverage is complete and merged.** PR #5 merge SHA: `e69d0241a16c5939222c4a75aea0688239163da9`.
- GitHub Actions [run 44721655340](https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/actions/runs/44721655340), run #61, PASS across all 3 jobs.
- The rollback-only class matrix executed all 17 active Business retention purge mappings plus the separate Platform governance mapping (18 classes total). It checked redaction and retention of required identifiers/Business scope/idempotency/provider keys/status/hash/audit fields, and verified unresolved/unknown content—including a review-required receipt—does not expire or purge.
- Current normalized M005 checksum: `606720a46107644d3cb83bed92d8848993452e0a7ecc6c3e826b6b6ccf1e6d0a`, confirmed in Linux CI and Windows PowerShell 5.1/7. The earlier `7df523...` value remains a historical checksum from the initial PR #4 revision; PR #5 synchronized the current Migration and PowerShell allowlist after the already-present `[redacted]` response marker refinement.
- Report: `PHASE1_M005_RETENTION_REDACTION_CLASS_MATRIX_CI_REPORT_2026-11-20_FA.md`.
- **Next technical step:** review the current Package B Config Engine contracts and migration/test plan, then implement only the minimum additive, rollbackable V1 slice on a separate branch. No Config activation or live connection is included in that step.
- Planned order after Package B remains: C1 disabled/pending Source Binding → D Money Unit/Evidence/Guard → B Config activation after its gates → C2 Resolver/Source Sync/Qdrant → separate durable webhook Answer Core integration.
- Retention defaults 90/30/365 days are engineering defaults, not legal certification; verify jurisdiction and contract requirements before any live activation.
- Keep M001–M004/004a frozen. Do not apply M005 or alter `crm_state`, import legacy Business_IDs, change production grants, connect Sheet/Qdrant/provider/credentials, deploy, or activate workflows. Phase 4 remains paused; main `bale_crm 2` stays inactive/unpublished/unchanged. M006 remains deferred unless provider polling/cutover is introduced; webhook early-ack is addressed by commit-before-ack through the durable inbound PostgreSQL API.

---

# NEXT ACTION — Author additive M005 V1 retention/lifecycle migration — 2026-11-20

- 004a Business Registry migration is verified by successful CI run `44708193528`; report: `PHASE1_004A_BUSINESS_REGISTRY_POSTGRESQL_CI_VALIDATION_REPORT_2026-11-20_FA.md`.
- M005 implementation slice: `PHASE1_M005_V1_RETENTION_LIFECYCLE_IMPLEMENTATION_SLICE_V1_2026-11-20_FA.md`.
- Next: create an isolated feature branch and author `005_phase1_retention_policy_and_purge.sql`, its guarded rollback, smoke fixtures and authorization/concurrency cases against the M005 slice. Use PostgreSQL 17.11 GitHub Actions CI. Do not change M001–M004 or 004a.
- Enforce policy-bound row writes via DB-owned class assignments and composite Business/class policy FK. Keep Business/Platform namespaces distinct; bootstrap new Business policies and initial lifecycle event atomically; make hold-aware redaction bounded and idempotent.
- Keep optional Package B/C/intake/M006 classes inactive until their features are introduced. M006 remains deferred from initial webhook V1.
- No live DB, Sheet, Qdrant, provider, credential, deployment or main n8n workflow changes.

---
# NEXT ACTION — Implement M005 after verified 004a baseline — 2026-11-20

- 004a verification is now PASS in GitHub Actions run `44708193528` (PR #3, merge `677ed63ac0e89babf4f403db2a6923a092f92142`). All three jobs pass: PostgreSQL apply/smoke/rollback; two-session identity/ingress/outbox + provider ordering; Windows PowerShell 5.1/7 preflight.
- Report: `PHASE1_004A_BUSINESS_REGISTRY_POSTGRESQL_CI_VALIDATION_REPORT_2026-11-20_FA.md`.
- Exact ID assertions pass: preserve A001 text; case and numeric-lookalike values remain distinct; no trim; duplicates reject.
- Next engineering task: implement additive M005 retention/lifecycle foundation only, on an isolated feature branch and validated through PostgreSQL 17.11 CI. Include Business/Platform namespace isolation, policy-bound writes, bootstrap, lifecycle CAS/GRACEFUL_DRAIN, hold-aware expiry/redaction and bounded rollback/smoke tests.
- M006 is deferred unless a polling receive adapter/cutover is introduced. Do not add its migration or poller workflow to the initial manifest. Fix webhook durability with commit-before-ack through the PostgreSQL inbound API.
- Keep legacy `005_phase1_provider_update_poll_state.sql` unchanged/excluded; M001–M004 and 004a unchanged.
- Local Remote Desktop device is currently disconnected; use GitHub CI for disposable SQL verification. Do not claim local Docker rehearsal.
- No live `crm_state`, business/customer data, Sheet, Qdrant, provider, credential, deployment, or active workflow change. Main `bale_crm 2` stays inactive/unpublished; Phase 4 stays paused.

---
# NEXT ACTION — Package A core without polling-specific M006 — 2026-11-20

- Continue from the engineering-defaults addendum. No owner questionnaire for technical defaults.
- Verify and rehearse existing 004a in disposable PostgreSQL 17.11; then implement and test M005 only.
- M006 is deferred from initial V1 because the receive path is webhook-based. Preserve its design; implement only if polling/cutover is introduced. The legacy 005 poll prototype stays excluded.
- After M005: Package B Config Engine → C1 disabled Source Binding → D Money Unit/evidence/Guard → B real Config activation → C2 Resolver/Source Sync/Qdrant → separate durable webhook Answer Core integration.
- The webhook early-ack gap must be fixed by PostgreSQL commit-before-ack; do not switch to polling as a workaround.
- Keep Phase 4 paused, main `bale_crm 2` inactive/unpublished, and all production data/providers untouched.

---
# NEXT ACTION — Continue under selected engineering defaults — 2026-11-20

- Mandatory response protocol: read `CHAT_RESPONSE_STATUS_PROTOCOL.md` first; every response ends with exactly one required status tag.
- Current design/default authority: `PHASE1_PHASE4_ENGINEERING_DEFAULTS_AND_SIMPLIFICATION_DECISIONS_V1_2026-11-20_FA.md`.
- Do not ask the owner to fill routine A1–A6 technical parameters. The V1 defaults are selected; the older owner packet is superseded for those items.
- A5 repository fact: `004a_business_registry.sql` and rollback exist; `Sandbox.Common.ps1`, Apply and Rollback explicitly include `004a_business_registry`. Keep M001–M004 frozen and keep the incompatible legacy `005_phase1_provider_update_poll_state.sql` excluded/unchanged.
- Package A baseline and physical release plan have now been reconciled to the selected V1 defaults; Task 1 verifies the existing 004a migration rather than recreating it. Next: verify 004a checksum/behavior in a fresh disposable PostgreSQL 17.11 sandbox, then implement M005 retention and M006 safe-ack additively. Use synthetic IDs until any legacy import manifest is proven. Keep optional intake/source/Qdrant classes disabled until their capabilities are introduced.
- Verify the authoritative legacy Business_ID import manifest separately. Do not infer A001 from an old workflow constant or operational-table DISTINCT values. If evidence is absent, leave only that legacy import/integration pending; continue work that does not depend on it.
- Then continue B Config Engine → C1 disabled/pending Source Binding → D Money Unit/Evidence/Guard → B real Config activation → C2 Resolver/Source Sync/Qdrant → separate Answer Core integration.
- Keep Phase 4 paused and main `bale_crm 2` inactive/unpublished and unchanged. No live Sheet/DB/source/Qdrant/provider/credential/deployment or send/receive changes are included in this documentation step.

---
## LATEST SAFE TEST CONTINUATION — CRM Delta validator regressions — 2026-11-20

- Added fixture-only candidate injection to the isolated manual pilot; no production path or persistence was added.
- 5173 rejected prohibited `permissions.is_admin` path; 5174 rejected a fabricated quote absent from the current message; both returned `review_required` with zero validated proposals.
- 5175 accepted only one of two identical proposals and recorded the second as `duplicate_proposal` no-op.
- 5176 restored baseline Product + Service fixture and passed: answer complete, Guard=passed, Delta=no_change.
- See `PHASE1_ANSWER_CORE_SYNTHETIC_CRM_DELTA_PILOT_REPORT_2026-11-20_FA.md` for details.
- Next architectural gate is no longer another routine validator case by default: the candidate contract remains unapproved and non-persistent. Moving to real Customer State/commit requires owner-approved Package A and the separate transaction/API release gates; do not silently cross them.

## MANDATORY RESPONSE STATUS PROTOCOL — 2026-11-20

Before continuing, read `CHAT_RESPONSE_STATUS_PROTOCOL.md`. Every assistant response in every project chat must end with exactly one final-line status tag: `[STATUS: CONTINUE]`, `[STATUS: USER_DECISION]`, or `[STATUS: GEMINI_TASK]`. Never omit it. The meanings and selection rules are canonical in the protocol file.

## FINAL VERIFICATION ADDENDUM — CRM Delta pilot — 2026-11-20

- Latest pilot draft re-read: `5dc9e8fd-79af-49d8-8f3d-c6377fc12455`; 20 nodes / 5 groups; Manual Trigger only; inactive/unpublished; fixture restored to `baseline`.
- Additional test 5171: same synthetic value already exists in customer facts; Prioritizer recognized it and Delta returned `no_change`. Execution 5170 had remained on baseline due a selector setup omission and is not counted.
- Builder now carries `inbound_idempotency_key` alongside `inbound_event_ref`. Final post-change baseline 5172 passed with Guard=passed, answer_status=complete and Delta=no_change.
- Final read of `bale_crm 2`: 79 nodes, version `29891f5a-6702-43e5-a485-e6567da7a465`, inactive/unpublished; unchanged.
- Full details and the initial opt-out failure/fix are recorded in `PHASE1_ANSWER_CORE_SYNTHETIC_CRM_DELTA_PILOT_REPORT_2026-11-20_FA.md`.
- These are n8n execution IDs, not official TEST_INDEX/T-series acceptance tests. No persistence, live source access or release gate was performed.

## PREVIOUS LATEST CONTINUATION — Answer Core + synthetic CRM State Delta — 2026-11-20

## LATEST CONTINUATION — Answer Core + synthetic CRM State Delta — 2026-11-20

- Detailed report: `PHASE1_ANSWER_CORE_SYNTHETIC_CRM_DELTA_PILOT_REPORT_2026-11-20_FA.md`. The earlier six-role pilot report remains as the base report.
- Isolated n8n workflow `TEMP - Answer Core Pilot (Synthetic / No Send)`, ID `SOCV6GS0ZXJKUJTj`, is now 20 nodes / 5 canvas groups; latest draft `ac210e08-175a-4305-a2a7-9bee28187b08`; Manual Trigger only; inactive/unpublished.
- Added `Build CRM State Delta Candidate` after Response Guard. It validates existing CRM Prioritizer memory-update proposals by allowlisted path, exact quote in current message, provenance/certainty, duplicates and version-aware conflict handling. Output contract `customer-state-delta-candidate/0.1.0` is synthetic candidate-only, not an approved schema and not a commit instruction.
- Tests in the report: 5159 baseline/no change; 5162 self-reported vehicle + quality preference; 5163 customer-reported delay complaint; 5164 conditional buying signal; 5165 existing-value conflict -> review_required; 5166 exposed a false opt-out confirmation (FAIL, not accepted); 5167 verified correction -> no permission delta, unable_to_verify + review_required; 5168 greeting/no change; 5169 final Product + Service baseline, Guard=passed and no_change.
- The only connected external model service is Groq inference using synthetic fixture data. No real customer/business/source values were sent.
- No CRM persistence is implemented: `attempted=false`, `persisted=false`. No Sheets/DB/Qdrant/Outbox/provider integration.
- Opt-out/contact permissions require a separate authority. Until it exists, the pilot must not claim that marketing preferences were saved; the request stays unresolved and requires review.
- End-state verified: no Sheets, PostgreSQL, Qdrant, HTTP Request, Webhook, Execute Workflow, Data Table or provider/send nodes. Main `bale_crm 2` remains 79 nodes, version `29891f5a-6702-43e5-a485-e6567da7a465`, inactive/unpublished and unchanged. Phase 4 remains paused.
- Next safe task: continue only bounded synthetic contract tests (e.g. same-value duplicate/no-op and invalid-path/quote rejection). Do not connect persistence or live sources until owner approvals and the Package A/B/C/D release gates are met.
- Execution IDs above are n8n execution references, not T-series/TEST_INDEX acceptance IDs.

## SUPERSEDED CONTINUATION POINTER — six-role synthetic Answer Core — 2026-11-20

## LATEST CONTINUATION — isolated Answer Core pilot — 2026-11-20

- Read the synthetic pilot report first: `PHASE1_ANSWER_CORE_SYNTHETIC_PILOT_REPORT_2026-11-20_FA.md`.
- An isolated manual-only 19-node Answer Core pilot now exists in n8n: `TEMP - Answer Core Pilot (Synthetic / No Send)`, ID `SOCV6GS0ZXJKUJTj`; current draft `40ea54f6-33a7-4219-aac9-48ca95c5ef37`; inactive/unpublished.
- It reuses the six Answer Core roles and deterministic context/Guard nodes. Six distinct Groq credentials are assigned. Manual tests use synthetic Product/Service/customer/retrieval fixtures only. Groq API calls are the only external model egress; no real business/customer/source values are sent.
- Test execution IDs and results are in the report. Current baseline execution 5158 passed with Guard=passed. Missing attributes, empty results, incomplete coverage, service Availability gaps and conflicting values remain fail-closed/review_required as documented.
- The real `bale_crm 2` remains 79 nodes, draft `29891f5a-6702-43e5-a485-e6567da7a465`, inactive/unpublished and unchanged. Phase 4 remains paused.
- This synthetic pilot does NOT clear or replace the platform-owner gates. The owner packet is still a recommendation/decision packet, not approval. Do not read live Sheets/customer/price/source data, create/activate bindings, change PostgreSQL/M005/M006, configure Qdrant, activate the main workflow, or enable Provider/Bale send/receive until their exact owner approvals and release evidence are recorded.
- Next physical sequence remains Package A → B → C1 → D → B real Config activation → C2 → separate Answer Core/Gateway/Customer State/Outbox integration → independent provider release. The open owner decisions remain consolidated in `PHASE1_PHASE4_PLATFORM_OWNER_RELEASE_DECISION_PACKET_V1_2026-11-19.md`.

## LIVE STATUS CHECK — 2026-11-19

- Read-only n8n refresh confirms main `bale_crm 2` remains inactive/unpublished (79 nodes; draft version 29891f5a-6702-43e5-a485-e6567da7a465) and the Shared Runtime Conformance Harness remains inactive/unpublished (3 nodes; version e6756e84-1124-492c-ba89-72006013e26b).
- No workflow was executed or changed. Continue at the consolidated platform-owner decision gate; do not start Package A Task 0 or any physical release without the explicit decisions/evidence listed below.

## HANDOFF REPORT POINTER — 2026-11-19

Read first: [PHASE1_PHASE4_COMPLETION_AND_HANDOFF_REPORT_2026-11-19_FA.md](PHASE1_PHASE4_COMPLETION_AND_HANDOFF_REPORT_2026-11-19_FA.md), then this file's current action section and the shared architecture/Package A-D baseline relevant to the next task.

## NEXT ACTION ADDENDUM — Money evidence hash ordering — 2026-11-19

- Package D evidence binds Revision_ID/Config_Version and the independent Money Unit Profile hash. Add its evidence_ref to the Config draft, compute the final Config Snapshot_Hash afterwards, then approve/activate that final hash. Never create a cyclic self-hash.

# NEXT ACTION — Execute consolidated Package A/B/C1/D/B-activation/C2 gates in dependency order — 2026-11-19

- Current static architecture/consolidation task is complete; do not redo design without new evidence/conflict.
- User-approved shared architecture: PHASE1_PHASE4_CANONICAL_SHARED_RUNTIME_CONTRACT_V1_FINAL_2026-11-18.md.
- Integrated A/B/C/D map and corrected dependency: PHASE1_PHASE4_IMPLEMENTATION_BASELINES_AND_GATED_EXECUTION_ROADMAP_V1_2026-11-19.md.
- Consolidated owner release decisions: PHASE1_PHASE4_PLATFORM_OWNER_RELEASE_DECISION_PACKET_V1_2026-11-19.md.
- Static review: PHASE1_PHASE4_CROSS_PACKAGE_STATIC_CONSISTENCY_REVIEW_2026-11-19.md.
- Package A baseline/plan: PHASE1_PHASE4_BUSINESS_REGISTRY_M005_M006_CANONICAL_IMPLEMENTATION_BASELINE_V1_2026-11-19.md and docs/superpowers/plans/2026-11-19-business-registry-m005-m006-physical-release-plan.md.
- Package B baseline/plan: PHASE1_PHASE4_BUSINESS_CONFIG_REVISION_ENGINE_CANONICAL_BASELINE_V1_2026-11-19.md and docs/superpowers/plans/2026-11-19-business-config-revision-engine-release-plan.md.
- Package C baseline/plan: PHASE1_PHASE4_RESOURCE_BINDING_REGISTRY_RESOLVER_CANONICAL_BASELINE_V1_2026-11-19.md and docs/superpowers/plans/2026-11-19-resource-binding-resolver-source-sync-release-plan.md.
- Package D baseline/plan: PHASE1_PHASE4_MONEY_UNIT_PROFILE_PRICE_EVIDENCE_AND_GUARD_CANONICAL_BASELINE_V1_2026-11-19.md and docs/superpowers/plans/2026-11-19-money-unit-profile-price-evidence-guard-release-plan.md.

Corrected physical sequence (do not reorder):
1. Package A Task 0 decisions → additive Business Registry prerequisite → M005 retention + first-platform bootstrap → lifecycle APIs → M006 poll safe-ack; all on disposable PostgreSQL with exact migration manifest.
2. Package B Config Engine infrastructure, schemas, revision ledger/current pointer/CAS and synthetic tests; no real Business revision activation yet.
3. Package C1 operator-only Source Connection/Binding registration and restricted exact source verification, initially PENDING_VERIFICATION/disabled. No customer/LLM/normal Source Reader/Qdrant access.
4. Package D exact inventory/price source evidence → money-unit/v1 profile + operator evidence → decimal-safe adapter + price-aware Guard.
5. Package B activates the actual Business Config revision containing verified required Price_Currency_Unit by expected-current CAS; Sheet projection only after fresh metadata/Read/Write approval.
6. Package C2 operational Resource Resolver / Source Sync / Qdrant candidate only after current Config domain + verified active Binding + exact operation/field/reader permissions.
7. Separate bounded main Answer Core/Gateway/Customer_State/Outbox integration plan after relevant A/B/C/D tests and rollback pass.
8. Provider/channel receive/send is a later independent release gate.

No physical Task 0 begins until the relevant owner packet items are approved: Business_ID import/format, lifecycle/retention/bootstrap/roles/migration identity; Config source/cutover/status/JSON schemas/approvers; source ownership/principal/credential/allowlists; Data_Dictionary money-unit schema and verifier/Guard. If evidence is unavailable, leave the relevant state pending/fail-closed.

Preserve Phase 4 pause, main bale_crm 2 inactive/unpublished, no live Sheet/customer/price/source reads, no DB/Qdrant/provider/credential/permission/Docker/deployment mutation and no provider send/receive. Do not execute/rename/transplant the unmanifested migration 005 poll prototype.

# NEXT ACTION — Owner decision gate for consolidated Phase 1 / Phase 4 packages — 2026-11-19

- **Current design task is complete.** Do not repeat architecture drafting unless new evidence or a real conflict appears.
- Shared logical architecture: PHASE1_PHASE4_CANONICAL_SHARED_RUNTIME_CONTRACT_V1_FINAL_2026-11-18.md.
- Integrated package/dependency map: PHASE1_PHASE4_IMPLEMENTATION_BASELINES_AND_GATED_EXECUTION_ROADMAP_V1_2026-11-19.md.
- Consolidated platform-owner decisions: PHASE1_PHASE4_PLATFORM_OWNER_RELEASE_DECISION_PACKET_V1_2026-11-19.md.
- Package A baseline/plan: PHASE1_PHASE4_BUSINESS_REGISTRY_M005_M006_CANONICAL_IMPLEMENTATION_BASELINE_V1_2026-11-19.md and docs/superpowers/plans/2026-11-19-business-registry-m005-m006-physical-release-plan.md.
- Package B baseline/plan: PHASE1_PHASE4_BUSINESS_CONFIG_REVISION_ENGINE_CANONICAL_BASELINE_V1_2026-11-19.md and docs/superpowers/plans/2026-11-19-business-config-revision-engine-release-plan.md.
- Package C baseline/plan: PHASE1_PHASE4_RESOURCE_BINDING_REGISTRY_RESOLVER_CANONICAL_BASELINE_V1_2026-11-19.md and docs/superpowers/plans/2026-11-19-resource-binding-resolver-source-sync-release-plan.md.
- Next physical sequence after the consolidated decision record is explicitly approved: A Business Registry + M005 foundation; B Config revision/current pointer; C Source Binding/Resolver + Source Sync; isolated Qdrant tenant projection; then separate main Answer Core/Gateway/Outbox integration release plan.
- Do not begin Task 0 implementation until the required issuer/import manifest, Business lifecycle semantics, M005 policy values/Platform bootstrap, exact roles, migration identity/legacy 005 disposition, Config source cutover/JSON schemas/Status semantics, source ownership/principal/credential model and Qdrant candidate rollback are approved.
- No SQL/DDL, migration/CI/checksum, DB data/schema/role/grant, live Sheets/Data_Dictionary/Crosswalk, source/customer/price rows, Source Reader credential, Source Binding, Qdrant points/collections, workflow, provider, Docker, deployment or runtime changes are authorized by the design documents alone.
- Phase 4 remains paused; do not restart its agent. Main bale_crm 2 remains inactive/unpublished and unchanged. Shared Runtime Conformance Harness remains inactive/unpublished and its 12/12 result is reference-only.
- Current blocker packet is consolidated; do not scatter these decisions into repeated per-agent questions. Record each owner answer once and all streams should inherit it.

# NEXT ACTION — Draft the first physical Control Plane package (docs-only) — 2026-11-19

- Shared logical architecture baseline: `PHASE1_PHASE4_CANONICAL_SHARED_RUNTIME_CONTRACT_V1_FINAL_2026-11-18.md`.
- Shared logical conformance harness is complete: report `SHARED_RUNTIME_CONFORMANCE_HARNESS_EXECUTION_REPORT_2026-11-18.md`; workflow `OUxUYccgfxxBjqyf`; 12/12 synthetic fixture executions PASS; inactive/unpublished, no external I/O.
- Phase 4 agent remains paused. Do not restart it or alter its runtime. Reuse its latest reviewed DEC-24/25, V3 and registry artifacts as the source material.
- Next documentation task: consolidate Package A into one implementation-ready **Canonical Business Registry + trusted tenant identity + lifecycle API + M005/M006 migration dependency** package. Resolve contradictions between DEC-01, the Business Registry API draft, M005 retention/role matrix and unified Control Plane authorization contract. Mark each logical field, API, SQL object, migration order, lifecycle rule and permission as DECIDED/CANDIDATE/OPEN; keep any unresolved owner choice explicit.
- Produce a bounded migration preflight, rollback/CI checklist, least-privilege matrix and synthetic acceptance matrix. Documentation only: do not generate/apply SQL, assign migration IDs as final, change DB/CI/checksums, update retention policy rows, or alter roles/grants.
- After Package A, proceed to Config Revision/Config Engine and Source Binding/Resolver as separate contracts. Keep money-unit source adapter/Guard separate until exact inventory source, source binding and metadata vocabulary can be revalidated.
- Preserve all release boundaries: no edits/executions/activation/publication of `bale_crm 2`; no Phase 4 workflow changes; no live Sheet/customer/price reads; no DB, Qdrant, Provider/Bale, credential, permission, Docker or deployment changes.
- The earlier NEXT ACTION sections below are historical checkpoints and are superseded by this current section unless explicitly restated above.

# NEXT ACTION — Review first shared-contract conformance harness plan (2026-11-18)

- Final user-approved architecture baseline: `PHASE1_PHASE4_CANONICAL_SHARED_RUNTIME_CONTRACT_V1_FINAL_2026-11-18.md`. This is the common reference for every agent, phase and business-specific workflow bundle. The earlier DESIGN_DRAFT file is marked SUPERSEDED.
- Implementation plan: `docs/superpowers/plans/2026-11-18-shared-contract-conformance-harness.md`. It defines one isolated three-node manual workflow and 12 finite synthetic fixtures for trusted tenant context, inbound/idempotency, config alias boundaries, resource resolution and evidence integrity.
- **Next step is owner review of the plan only.** Do not create the validator workflow until the user confirms the 12-case first slice. After confirmation, use a new manual-only/no-I/O workflow; do not modify T-086, existing extractor harnesses or live `bale_crm 2`.
- The harness must be inactive/unpublished, exactly Manual Trigger → Synthetic Fixture Selector → deterministic Code validator, no credentials, HTTP, Sheets, PostgreSQL, Qdrant, Execute Workflow, provider or LLM nodes. Execute one fixture per run, stop on the first mismatch, and report reference-only evidence.
- Follow-on implementation work is split into separately gated plans: Control Plane/Business Registry; Config revision/Config Engine; Resource Binding/Resolver; money-unit profile/evidence/formatter/Guard; customer identity + PostgreSQL state/event transaction; response result/Outbox; channel receive/send adapters.
- V3 38/38 and money-unit MU 28/28 + CG 12/12 + CE 8/8 remain accepted synthetic reference results, not production integration evidence. Keep DEC-24 price use fail-closed until the actual source and metadata contract are verified.
- Do not edit/execute/activate/publish the main workflow, read live customer/price rows, write Sheets/DB/Qdrant, change credentials/permissions, send provider messages or reopen T-500 as part of this next action.

# NEXT ACTION — Review and approve shared runtime contract v1 before implementation (2026-11-18)

- Design draft: `PHASE1_PHASE4_CANONICAL_SHARED_RUNTIME_CONTRACT_V1_DESIGN_DRAFT_2026-11-18.md`. Read it together with `PHASE1_PHASE4_MAIN_WORKFLOW_SHARED_CONTRACT_STATIC_RECONCILIATION_2026-11-17.md` and the Phase 4 DEC register.
- The draft sets the selected target: dedicated per-Business workflow bundle, shared channel-neutral six-role Answer Core, trusted Control Plane/Resource Registry, PostgreSQL customer-state/event persistence and separate Outbox dispatch.
- Next, obtain owner review of the canonical logical contracts and resolve only the OPEN decisions affecting the first implementation slice. Do not turn candidate field shapes into accepted Data_Dictionary/JSON Schemas without approval.
- First implementation slice, after approval: build an isolated, no-I/O contract adapter/validator for (a) trusted execution/inbound envelope, (b) pinned Business Profile/Behavior Config projection, and (c) source/evidence envelope. Keep price-dependent output blocked; do not read live price rows or create Money Unit serialization until its exact source and profile contract are approved.
- Later slices require their own approval and finite tests: customer-state identity/read + atomic event/state commit; then response-result/Outbox + provider dispatcher; then channel-specific ingress/send integration.
- Preserve the existing six Answer Core roles. Do not edit the live main workflow while the Control Plane, Resource Registry, config revision and transactional API remain unapproved/unimplemented.
- No workflow execution/activation/publication, live receive/send, Sheet/DB/Qdrant/provider/Docker/credential/permission/source changes are authorized by this design draft. Reuse existing accepted evidence; do not reopen T-500 or invent test IDs.

# NEXT ACTION — Bind the Phase 1 Answer Workflow to the Phase 4 shared contracts (2026-11-17)

- Current read-only implementation findings are recorded in `PHASE1_PHASE4_MAIN_WORKFLOW_SHARED_CONTRACT_STATIC_RECONCILIATION_2026-11-17.md`. Use this as the focused live-workflow-to-Phase-4 integration map.
- Do not implement one-off rules in Phase 1. Finalize one shared contract set for trusted Business_ID/deployment binding, Business Profile + Behavior Config revisions, Resource/Authorization Registry, canonical inbound message, customer state/event delta, source evidence, guarded response and Outbox/provider acceptance. Phase-specific/channel-specific differences belong only in adapters.
- Preserve the existing six-role Answer Core. Change its context and output boundaries only after the shared contracts and adapter mappings are approved.
- Live blockers verified: (1) A001 hard-coded Toman fallback and scalar price guard conflict with DEC-24/DEC-25; (2) Product/Service Gateway requests lack an explicit Business_ID/resource-binding reference, and Gateway-side authorization remains unverified; (3) Customer_State uses User_ID-only lookup; (4) the Guard connects to Bale direct-send preparation rather than a durable Outbox intent/dispatcher.
- DEC-25 money-unit profile compatibility audit: `money-unit/v1` must not be passed directly to the legacy scalar Guard. The candidate adapter must validate source-verification evidence, Business_ID/item/scope, effective period, freshness, denomination and amount precision, then produce a locked display amount. CG-01…CG-10 passed as synthetic reference checks; combined with 28 earlier synthetic money-unit rule checks, these are not live integration evidence.
- Next design task: finalize the canonical shared contract and the exact boundary/adapter map across Phase 1 and Phase 4. Do not mutate the live workflow while Control Plane Business Registry, Resource Registry/source binding, config revision semantics, money-unit serialization and transactional state/Outbox APIs remain unapproved or unimplemented.
- When the operator-selected inventory/price source is ready, inspect only the selected resource and its schema/headers first. Do not read live price/customer rows merely to infer a unit. Keep price-dependent behavior fail-closed until the source, denomination, amount scale and profile version are verified.
- After contract approval, make the smallest staged workflow changes in an isolated/synthetic candidate; reuse prior accepted evidence and test only invalidated contracts. No unbounded test loops, no real send/receive, no live main workflow execution, no activation/publish.
- Existing pending work remains separate: V3-35…V3-38 and the 14 DEC-24 synthetic acceptance cases are not to be claimed complete unless their specific isolated validators are run and recorded. T-500 remains frozen; do not add test IDs without the accepted finite register.
- No Sheet/Data_Dictionary/Crosswalk value or permission, SQL/schema/role/grant, source binding, credential, Qdrant, Provider/SMS, Docker, workflow or runtime change is authorized by this next-action note.

# NEXT ACTION — Fast-track Business Registry owner decisions — 2026-11-17

- Added `PHASE1_BUSINESS_REGISTRY_OWNER_DECISION_RECOMMENDATIONS_FAST_TRACK_DRAFT_2026-11-17.md` with one coherent default for Business_ID, lifecycle, suspension, reactivation, retention assignment and legacy import.
- Linked the recommendation package from the decision register. It is not approval and no implementation was authorized.
- Technical implementation spec is consolidated; next blocker is explicit owner approval/amendment of the short recommendation set and the still-open M005 retention values/role boundaries.
- Do not rerun already-passed acceptance suites. Do not modify SQL, Sheets, workflows, DB, credentials, Qdrant, SMS/provider or Docker until approval gates are satisfied.

# NEXT ACTION — Freeze canonical M005 record-class key inventory — 2026-11-17

- Added `PHASE1_M005_CANONICAL_RETENTION_RECORD_CLASS_CATALOG_DRAFT_2026-11-17.md`, reconciling the 20 existing M005 candidates with Business Registry, Phase 4 config and Platform governance classes.
- Standardized M006 failure retention key as `provider_poll_failure_detail`; do not create a duplicate `provider_poll_failure` class. Physical table may remain `provider_poll_failures`.
- Linked the catalog to the M005 owner matrix, purge schema design, class extension, Business Registry migration plan and consolidated implementation spec.
- No policy values, durations, holds, SQL, table, role/grant or runtime changes were made.
- Next: one final consistency read across the consolidated spec/catalog/decision register; then stop at owner approval gates rather than create speculative DDL.

# NEXT ACTION — Review Business_ID TEXT and lifecycle candidate — 2026-11-17

- Added `PHASE1_BUSINESS_ID_TEXT_FORMAT_AND_LIFECYCLE_STATE_MACHINE_CANDIDATE_DRAFT_2026-11-17.md`.
- Recommended compatibility default: keep Business_ID as immutable globally unique TEXT; preserve existing IDs (e.g. A001) unchanged. Candidate Business_Status states: REGISTERED, ACTIVE, SUSPENDED, TERMINATED, with GRACEFUL_DRAIN suspension and separate channel enable.
- Suggested working migration ID 004a_business_registry only for discussion; it is not approved and no scripts/checksums changed.
- Candidate linked into consolidated implementation spec, DEC register and migration-order document. No migration/SQL/role/Sheet/workflow/provider/runtime changes.
- Next design work: reconcile the candidate with the compact owner decision register and prepare the first exact additive schema diff only after approval.

# NEXT ACTION — Use consolidated Business Registry/M005/M006 implementation spec — 2026-11-17

- Added `PHASE1_BUSINESS_REGISTRY_M005_M006_CONSOLIDATED_TECHNICAL_IMPLEMENTATION_SPEC_DRAFT_2026-11-17.md` as the single implementation-facing entry point for registry, tenant FKs, lifecycle, M005 policy scopes/assignment, M006 gates, privileges, migration manifest and tests.
- Supporting documents and DEC register now cross-reference the consolidated spec; M001–M004 remain frozen.
- No owner decision was inferred; no SQL, migration ID, role, retention duration, policy row, Sheet, workflow, provider or runtime change occurred.
- Next: owner approval package only for remaining non-technical choices; existing accepted tests do not need rerunning.

# NEXT ACTION — Add M005 composite retention assignment guard — 2026-11-17

- Added `PHASE1_M005_RETENTION_POLICY_ASSIGNMENT_COMPOSITE_FK_AND_TENANT_ISOLATION_DRAFT_2026-11-17.md`.
- New database-level rule: every Business-scoped content row must bind retention_policy_id + its own Business_ID + exact record_class to one policy row. A simple policy_id FK is insufficient.
- Platform governance audit remains on its separate platform policy namespace and cannot be used by a Business row.
- Updated M005 scope/bootstrap and class-matrix documents plus the release checklist. The DEC register/current-state update may already be present; verify before another write.
- No SQL, policy row, backfill, role/grant or runtime change occurred. Next: consolidate complete FK/retention/role requirements into one migration-ready spec; no new tests needed now.

# NEXT ACTION — Complete additive migration release checklist — 2026-11-17

- Added `PHASE1_ADDITIVE_BUSINESS_REGISTRY_MIGRATION_RELEASE_ENGINEERING_CHECKLIST_DRAFT_2026-11-17.md`, mapped against the exact current PowerShell apply/rollback/checksum scripts and both PostgreSQL CI jobs.
- Key finding: migrations are explicitly enumerated; new files are not auto-discovered. Both PostgreSQL jobs and the PowerShell scripts must be updated together after an owner-approved migration ID and complete design.
- The checklist now covers the exact files to update, targeted smoke/concurrency tests, Run 1 SQL rollback vs Run 2 container disposal, and stop conditions.
- No PowerShell, SQL, CI, README, checksum, migration manifest, Docker, database or runtime file was changed.
- Remaining gate: owner decisions for Business_ID issuance/lifecycle, M005 platform+business policy values, suspension semantics, privileges and migration ID/order. No completed test needs rerunning.

# NEXT ACTION — Freeze M005 platform/business retention boundary — 2026-11-17

- Added `PHASE1_M005_PLATFORM_VS_BUSINESS_RETENTION_SCOPE_AND_BOOTSTRAP_CONTRACT_DRAFT_2026-11-17.md`.
- Corrected scope: per-Business retention policies cover tenant content/config/history/lifecycle/M006/source/catalog classes; platform governance audit has its own platform policy namespace/resolver. No fake Business_ID and no cross-scope fallback.
- M005 bootstrap: seed the first platform policy only with explicit owner-approved values; first-business onboarding then atomically writes Business Registry + initial per-Business policy set + platform governance audit entries + initial Business lifecycle event.
- Linked the correction into the M005 class matrix, migration-order/bootstrap, config-history, Business Registry and owner decision docs.
- No SQL/table/policy value/duration/hold/role/grant or runtime change was made. Next: assemble one additive migration release checklist from the verified sandbox manifest and new lifecycle test cases.

# NEXT ACTION — Close Business lifecycle suspension race contract — 2026-11-17

- Completed static M002–M004 review of business suspension gates and amended the provisional M006 poll design.
- New finding: an outbound attempt already returned as `attempting` may still reach the provider after suspension commits; the DB enabled flag blocks subsequent claims but cannot retract a pre-claimed external request. The same lease/request race applies to M006 polling. Exact outcome/receipt reconciliation remains available; unknown sends are never auto-cancelled or resent.
- Business suspension is separate from contact permission/consent and must not modify Phase 4 contact opt-in/opt-out state.
- Updated Business lifecycle operational contract, Registry API, migration-order plan and DEC-01 register. No SQL, workflow, channel account, contact permission, provider request or runtime state changed.
- Next: consolidate final additive migration checklist and targeted suspend/enable concurrency tests; do not rerun existing accepted suites.

# NEXT ACTION — Freeze Business_ID tenant FK lineage checklist — 2026-11-17

- Added `PHASE1_BUSINESS_ID_TENANT_FK_LINEAGE_MATRIX_DRAFT_2026-11-17.md`, mapping direct tenant roots and inherited FK chains across M001–M004.
- Three existing tenant roots require direct Business Registry reference review: `channel_accounts`, `customer_state`, `identity_operations`. The latter also needs an additive composite consistency FK review tying identity_id to its business/channel/account tuple.
- The M005 policy-class extension, registry/M005/M006 sequence, bootstrap transaction and exact sandbox manifest impact are already documented.
- Remaining gates: owner decisions for Business_ID/lifecycle, first-business policy bootstrap, M005 durations/clock/holds, role/API separation and exact migration ID/order. Do not author or apply SQL yet.

# NEXT ACTION — Consolidate M005 policy classes before SQL draft — 2026-11-17

- Added `PHASE1_M005_POLICY_CLASS_EXTENSION_BUSINESS_REGISTRY_AND_PHASE4_CONFIG_DRAFT_2026-11-17.md` with the missing M005 classes for business lifecycle audit, config revision snapshot/audit, conditional config projection and platform-scoped retention-governance audit.
- Resolved the bootstrap design direction: platform governance audit is a separately governed scope only; it is not a global fallback for per-business content. New business onboarding must atomically create its Business_ID, initial owner-approved retention policy set and initial lifecycle event before operational enablement.
- Updated DEC-01 / DEC-08 support docs to reference the class extension. No retention days, expiry action, legal hold, SQL or policy rows were chosen.
- Next: reconcile the tenant-root FK inventory and M005 class matrix into one final migration dependency checklist; no code or runtime mutation yet.

# NEXT ACTION — Finalize tenant-root FK coverage before migration drafting — 2026-11-17

- New static review expanded the Business Registry FK scope: existing tenant roots are `channel_accounts`, `customer_state` and `identity_operations`; all require Business_ID reconciliation and direct Business Registry reference review.
- M004 `identity_operations` also repeats business/channel/account columns beside identity_id without a composite scope-consistency FK. M004 remains frozen; review only a later additive correction.
- Added full tenant-root FK inventory and preflight requirements to the Business Registry/M005/M006 migration design, API/preflight contract and DEC-01 register.
- No migration, FK, backfill, table, role/grant, Sheet, workflow, credential, database or runtime change occurred.
- Next: finish the schema dependency map and owner-review package; only then draft SQL after owner decisions and approval.

# NEXT ACTION — Review Business Registry API and preflight contract — 2026-11-17

- Added `PHASE4_CANONICAL_BUSINESS_REGISTRY_API_AND_MIGRATION_PREFLIGHT_DRAFT_2026-11-17.md`, defining logical registry data, lifecycle operations, least-privilege boundaries and a 10-step additive migration preflight.
- DEC-01 is decomposed into seven sub-items: ID authority/format, lifecycle, physical table/FK, Sheet scope semantics, audit+M005 retention, API/principal matrix, and migration placement/backfill.
- All names, enums, role identities and SQL signatures remain provisional. No M001–M004 edits, M005/M006 reordering, new migration, FK, backfill, Sheet/metadata change or runtime mutation is authorized.
- Preserve dedicated workflow bundles per Business_ID; the central registry is only identity/lifecycle authority.
- Next: owner disposition for DEC-01A…01G before any schema implementation; continue design-only work on the next dependency where evidence allows.

# NEXT ACTION — Resolve Business_ID registry dependency before M005 SQL — 2026-11-17

- Additional migration-order gap documented: M005 policy rows are Business_ID-scoped, but no Business Registry/FK target exists in M001–M004 and the conceptual M005 draft does not define the exact reference-validation contract.
- Before authoring M005 SQL, decide whether the canonical Business Registry is introduced before M005, together with M005, or temporarily validated via a trusted API with a separately planned later FK. Do not assign migration numbers or reorder M005/M006 by assumption.
- Later source-binding/source-sync registry remains a separate downstream capability; it is not a substitute for the canonical Business Registry.
- No SQL, migration, FK, backfill, Sheet, role/grant, workflow, provider or runtime change occurred.

# NEXT ACTION — Resolve DEC-01 physical Business Registry gap — 2026-11-17

- New verified finding: M001–M004 assign Business_ID/lifecycle to the PostgreSQL control-plane conceptually, but do not physically define a canonical Business Registry table or Business_ID issuance/lifecycle API. M001 `channel_accounts.business_id` is text and has no FK to a Business Registry.
- Added `PHASE4_DEC01_CANONICAL_BUSINESS_REGISTRY_GAP_AND_CONTRACT_DRAFT_2026-11-17.md` and amended the DEC-01 register.
- DEC-01 now requires a canonical registry decision and additive migration design: immutable Business_ID issuance/import, business lifecycle semantics, FK from channel_accounts, Business_Profile/Pilot scope reconciliation, lifecycle audit retention and exact least-privilege APIs.
- Dedicated business workflow bundles remain the target; the central registry is only the administrative identity/lifecycle authority. No shared multi-tenant processing workflow is introduced.
- Do not edit frozen M001–M004, create a new migration, backfill IDs, add an FK or alter Sheet metadata until owner approval and the M005/M006/retention/role dependencies are settled.
- No runtime, workflow, Provider/SMS, Qdrant, Docker or database mutation occurred.

# NEXT ACTION — Complete read-only M005 and privilege cross-check — 2026-11-17

- Read-only review completed for M005 retention matrix/schema, M006 poll design/source review, and exact grants in migrations 001–004.
- M005 must add separately governed config revision snapshot and admin-audit retention classes if the proposed PostgreSQL history ledger is selected. No retention durations or expiry dispositions are known/approved.
- Existing grant pattern: crm_runtime receives exact runtime API EXECUTE only; crm_migrator receives selected operator APIs; helper functions are restricted; no blanket grants. Do not reuse crm_migrator as routine config editor by assumption.
- Added the verified privilege details to `PHASE4_BUSINESS_CONFIG_HISTORY_M005_RETENTION_AND_ROLE_ALIGNMENT_DRAFT_2026-11-17.md`.
- No M005/M006 DDL, role/grant, config table, Sheet/Crosswalk value, workflow, credential, Qdrant, Provider/SMS, Docker or runtime change occurred.
- Remaining blocker: owner choices for the configuration/history contract and retention policies. No completed test needs rerunning.

# NEXT ACTION — Add Phase 4 config history to M005 retention review — 2026-11-17

- New finding: the existing Phase 1 M005 retention decision matrix does not yet include the proposed Phase 4 business-config revision snapshot or its admin audit trail.
- Added `PHASE4_BUSINESS_CONFIG_HISTORY_M005_RETENTION_AND_ROLE_ALIGNMENT_DRAFT_2026-11-17.md`; amended DEC-08, the revision/history draft and the implementation-gate sequence.
- Before any PostgreSQL config-history DDL, owner review must decide separate retention classes/policies for revision snapshots and revision audit, including clock start, duration, expiry action, legal holds and retained metadata. A Sheet projection needs a separate class only if it stores a retained payload.
- DEC-08 now has four sub-gates: storage/atomicity, M005 retention, least-privilege role/API matrix and Sheet projection/reconciliation.
- Keep M005 retention and M006 Bale poll ordering provisional as already documented. No new migration, policy row, role/grant, SQL, workflow, Sheet value or runtime change is authorized.
- Next safe action: finish the read-only privilege/retention cross-check; then owner decisions. Do not rerun prior completed synthetic acceptance tests.

# NEXT ACTION — Follow dependency-aware owner decision sequence — 2026-11-17

- Added `PHASE4_BUSINESS_CONFIG_OWNER_DECISION_SEQUENCE_AND_IMPLEMENTATION_GATES_2026-11-17.md` to turn the 13 open owner decisions into five dependent decision packages and eight explicit gates.
- Recommended sequence: tenant identity/source trust boundary → lineage/verification/cutover → revision/history/temporal integrity → owner-supplied business settings → JSON/indexer contracts.
- This is a sequencing aid only. It does not accept decisions, authorize a workbook edit, create a database object, or grant any read/write/external-AI/provider permission.
- Next: record exact owner dispositions against DEC-01…DEC-13. Only after the relevant design gates pass, prepare the final row-level metadata diff and request separate authorization for any live write.
- Preserve current locks: all 148 Crosswalk Read/Write flags FALSE; all Phase 4 workflows inactive; four SMS HTTP nodes disabled; manual send authorization FALSE. No Gemini action or passed-test rerun is needed.

# NEXT ACTION — Owner review of consolidated configuration decisions — 2026-11-17

- Single review register: `PHASE4_BUSINESS_CONFIGURATION_DECISION_REGISTER_2026-11-17.md` (13 decisions with evidence, recommendation and blocked actions).
- Complete supporting contracts: Pilot field lineage matrix, JSON boundaries, revision/history model, metadata correction diff, Phase 1 ownership reconciliation and legacy Crosswalk review.
- Current technical work that can be completed without owner choices is consolidated. Remaining changes are material governance decisions; do not guess or apply them from an ambiguous “continue”.
- After owner review only: confirm the exact decisions that are accepted, then prepare an approved row-level diff. Re-read current workbook/tabs with node resource pickers and verify row IDs before any metadata write.
- Do not change any Data_Dictionary/Crosswalk/source row, permission, Registry, DB, workflow, credential, Qdrant, Provider or SMS setting until its separate authorization exists.
- Current lock state: all 148 Crosswalk Read/Write flags FALSE; all Phase 4 workflows inactive; four SMS HTTP nodes disabled; manual send authorization FALSE. No Gemini action or completed test rerun required.

---

# NEXT ACTION — Consolidate owner decisions before metadata implementation — 2026-11-17

- Current design artifacts now include the 20-field lineage matrix, seven JSON boundaries, metadata correction diff and revision/history model.
- Remaining decisions: configuration revision state machine and whether Status is renamed; Config_Version exact format; immutable ledger schema/location/retention; owner/source mapping for Locale/Timezone/Price_Currency_Unit; Business_ID reference semantics; JSON field schemas; Source_Verified/Verification_Status rules; legacy timestamp provenance.
- Preferred history pattern is a PostgreSQL control-plane atomic revision/current-pointer transaction, with Sheets as admin staging/read-only projection; this remains a proposal pending M005/M006, physical schema and least-privilege review.
- Do not apply any Data_Dictionary/Crosswalk/Sheet/DB change yet. All Crosswalk Read/Write remain FALSE; no External-AI grant; all Phase 4 workflows inactive and four SMS HTTP nodes disabled; manual send authorization FALSE.
- Next: create one consolidated decision register and an exact owner-review sheet listing only decisions that materially block safe implementation. No Gemini input is required for continued design work.

---

# NEXT ACTION — Resolve configuration lifecycle and atomic history design — 2026-11-17

- Seven JSON contract boundaries are drafted in `PHASE4_BUSINESS_CONFIG_JSON_CONTRACT_BOUNDARIES_DRAFT_2026-11-17.md`; nested JSON schemas remain unapproved and must not be written.
- Full 20-field lineage remains documented in `PHASE4_PILOT_BUSINESS_CONFIG_FIELD_LINEAGE_MATRIX_2026-11-17.md`.
- Next resolve the separate configuration-revision lifecycle vs business lifecycle, including the one-current-row key constraint, Config_Version concurrency, Effective_At/Expires_At semantics and preserving legacy config_updated_at without overriding system-owned Updated_At.
- Define the append-only history ledger's logical schema, transaction boundary, retention and location options; do not create a DB table or Sheet tab.
- No live metadata/data write until field contracts and exact ownership are approved. Keep all Crosswalk Read/Write denied, all external-AI authority separate, Phase 4 workflows inactive and all SMS sending locks in place.

---

# NEXT ACTION — Finalize 20-field Pilot config contract without source writes — 2026-11-17

- Full field-by-field target/source inventory: `PHASE4_PILOT_BUSINESS_CONFIG_FIELD_LINEAGE_MATRIX_2026-11-17.md`.
- Before any schema write, decide the target JSON schemas independently (Response_Style, Enabled_Domains, Domain_Configs, Data_Sources logical aliases, Business_Policies, Field_Mappings, Relation_Rules); MAPPED Crosswalk rows do not activate OPEN target definitions.
- Decide config revision lifecycle semantics and exact legacy allowed values. Crosswalk's phrase active/draft/deprecated is descriptive, not verified against a separate source enum contract. Keep separate from control-plane business lifecycle.
- Resolve `config_updated_at` handling vs target `Updated_At=SYSTEM_AUTO`; preserve legacy timestamp as provenance/history unless owner approves a bounded one-time migration.
- Define new owner-supplied fields without legacy sources (Locale, business Timezone, Price_Currency_Unit), and source provenance/verification/effective-expiry semantics. Do not seed values.
- Keep current config as one row per Business_ID; decide append-only history home and atomic version transaction before any write.
- No Data_Dictionary/Crosswalk/source/registry write until exact contract and owner approval. Preserve all Crosswalk Read/Write flags FALSE, Phase 4 workflows inactive, SMS HTTP nodes disabled, manual send authorization FALSE.
- No Gemini action or completed synthetic test rerun is needed.

---

# NEXT ACTION — Review proposed metadata correction diff — 2026-11-17

- Exact proposed changes are prepared in `PHASE4_METADATA_CORRECTION_DIFF_DRAFT_2026-11-17.md`. This remains a review artifact only.
- Before applying any change, approve: (1) Business_ID is a control-plane-issued reference in both Sheets; (2) Pilot Status means configuration revision lifecycle, proposed ACTIVE/DRAFT/DEPRECATED, while business suspension/expiry stays in control-plane; (3) Data_Sources_JSON is logical aliases only; (4) Price_Currency_Unit is a required owner-supplied setting with no legacy mapping; (5) business vs contact Timezone semantics.
- Do not write to Google Sheets yet. Preserve all Crosswalk Read/Write flags FALSE and all source/runtime/provider permissions denied.
- After approval only: re-read the live Data_Dictionary/Crosswalk headers and selected target rows, then apply the exact approved minimal metadata diff and read it back. No Gemini action is required.
- No existing Phase 4 tests need to be rerun; no workflows, provider endpoints, SMS, Qdrant, DB, Docker or runtime were changed.

---

# NEXT ACTION — Prepare minimal metadata correction proposal — 2026-11-17

- Full 20-column `Business_Config_Master` mapping inventory is documented in `PHASE1_BUSINESS_CONFIG_MASTER_CROSSWALK_REVIEW_2026-11-17.md` (14 MAPPED / 6 OPEN; access flags all FALSE).
- Next prepare a precise, review-only metadata diff for the four material corrections: (1) `data_sources`/Data_Sources_JSON is logical alias metadata only; (2) separate config lifecycle (`active/draft/deprecated`) from business lifecycle in the control-plane; (3) Business_ID sheet fields are control-plane references; (4) Price_Currency_Unit is a new owner-supplied config setting and Timezone has no legacy mapping.
- Keep existing `data_sources` MAPPED correspondence only as an alias transformation if owner approves; never make it source access authority. Keep the target Data_Dictionary field OPEN until its schema is approved.
- Resolve exact source-owner label and status validation semantics before any physical Data_Dictionary/Crosswalk edits. No write yet.
- Preserve all 148 Crosswalk Read/Write flags FALSE; no External-AI permission is implied. No Gemini action, source data entry, Qdrant change, provider request, SMS, workflow activation or runtime change is needed.

---

# NEXT ACTION — Correct Phase 1 source mapping and lifecycle contracts — 2026-11-17

- Reconciliation evidence is in `PHASE1_PHASE4_CONFIG_OWNERSHIP_RECONCILIATION_2026-11-17.md`; updated Business Config decision draft includes superseding addenda.
- Crosswalk execution 5104 confirms 20 legacy `Business_Config_Master` source mappings and no legacy source column for `Price_Currency_Unit` or `Timezone`.
- Treat `Pilot_Business_Config.Price_Currency_Unit` as a new owner-supplied Behavior Configuration setting unless an independent source is evidenced. Keep Data_Dictionary Source_Of_Truth unresolved; do not add a Business_Profile duplicate.
- Correct the proposed interpretation of `Data_Sources_JSON`: logical aliases only, never the resource/authorization registry. The existing Crosswalk transformation wording is wrong relative to Phase 1 and must be separately reviewed before any metadata write.
- Resolve the `config_status` enum conflict: legacy Crosswalk values are `active/draft/deprecated`; Pilot Data_Dictionary description says `active/suspended/expired`. The prior Phase 4 assumed enum `ACTIVE/SUSPENDED/EXPIRED` is withdrawn as a migration assumption. Separate config lifecycle from business lifecycle (PostgreSQL control-plane).
- Treat Sheet Business_ID as a control-plane-resolved reference only. Reconcile Data_Dictionary source owner and GLOBAL/BUSINESS_SCOPED scopes before runtime consumption.
- Timezone has no Phase 1 or legacy Crosswalk source. Keep business-level and contact-level semantics distinct and all Timezone fields OPEN until owner decision.
- Next design task: prepare the exact proposed metadata corrections and source-to-target lineage matrix for review. Do not write Data_Dictionary/Crosswalk/source rows or enable any permissions until explicitly approved.
- No operational changes occurred; preserve inactive Phase 4 workflows, disabled SMS HTTP nodes and FALSE manual send authorization.

---

# NEXT ACTION — Resolve remaining Phase 1 → Phase 4 source lineage — 2026-11-17

- Phase 1/Phase 4 ownership reconciliation completed and recorded in `PHASE1_PHASE4_CONFIG_OWNERSHIP_RECONCILIATION_2026-11-17.md`.
- Do not accept the previous immediate physical-owner proposal for `Price_Currency_Unit`: its logical owner is Business Profile / Behavior Configuration, with `Business_Config_Master` as the Phase 1 starting source; the exact mapping/cutover to `Pilot_Business_Config.Price_Currency_Unit` remains unverified. Do not change Data_Dictionary Source_Of_Truth, dual-write or add a duplicate field.
- Timezone is not specified in the reviewed Phase 1 deployment configuration contract. `Business_Profile.Timezone`, `Pilot_Business_Config.Timezone`, and `Pilot_Contacts.Timezone` remain OPEN; business-operating and contact-local timezones must be distinct. No server-timezone fallback.
- Next: locate/verify the actual `Business_Config_Master` logical field map (or an owner-approved redacted export/schema), document the precise legacy→Pilot field mapping and cutover rule, and obtain the timezone scope decision. Keep all writes/permissions denied until then.
- `Pilot_Business_Config.Status` dictionary definition is ACTIVE, but its runtime enum remains unapproved.
- No source, Data_Dictionary, Crosswalk, Registry, workflow, Qdrant, Provider, SMS.ir, database, Docker or runtime was changed. Keep Phase 4 workflows inactive, four SMS HTTP nodes disabled and manual send authorization FALSE.

---

# NEXT ACTION — Platform/Product metadata registration plan drafted — 2026-11-16

- Added `PHASE4_PLATFORM_PRODUCT_METADATA_REGISTRATION_PLAN_DRAFT_2026-11-16.md`.
- The work package enumerates 23 proposed Data_Dictionary definitions: Platform_Profile=13 and Product_Roadmap=10. Each is proposed to start OPEN after owner review; no physical schema was changed.
- It states that the live Data_Dictionary column contract must be re-read before any future write, and that no existing records may be overwritten or duplicated.
- Crosswalk remains unchanged: all 148 existing Read_Allowed/Write_Allowed values remain FALSE. The current schema has no External_AI_Allowed field; no such authority is inferred or fabricated.
- The plan preserves the separate business configuration decisions; Timezone ownership, Price_Currency_Unit source owner, Status enum, verification flags, Business_Policies_JSON and history-ledger location remain proposals/open.
- No Sheet, Data_Dictionary, Crosswalk, Registry, workflow, credential, Qdrant, Provider, SMS.ir, database, Docker or runtime mutation occurred.
- Next: continue design review for the remaining Phase 4 data contracts; before any physical metadata write, require owner approval and verify the exact live Data_Dictionary/Crosswalk headers and destination tabs.

---

# NEXT ACTION — Business Config open decisions resolved as proposals — 2026-11-16

- Added `PHASE4_BUSINESS_CONFIG_OPEN_DECISIONS_DRAFT_2026-11-16.md` as design-only recommendations.
- Proposed single owner: `Pilot_Business_Config.Timezone` for operational scheduling; `Business_Profile.Timezone` remains OPEN/non-authoritative.
- Proposed single owner: `Pilot_Business_Config.Price_Currency_Unit`; correct its Data_Dictionary source-owner label rather than adding a duplicate profile field.
- Proposed Status enum: `ACTIVE`, `SUSPENDED`, `EXPIRED`; unknown/missing values block and Expires_At is independently enforced.
- Proposed bounded Business_Policies_JSON v1 for message controls, scheduling and lifecycle settings; excludes credentials, templates, consent, source locators, external-AI permissions and provider/sending approvals.
- Proposed one current config row per Business_ID plus a separate append-only history ledger keyed by (Business_ID, Config_Version). Physical ledger location and retention remain OPEN; no Sheet-only atomicity is assumed.
- Verification flags remain unresolved: current STRING fields must not be cast; Boolean-vs-status-only schema revision requires approval.
- No source rows, Data_Dictionary, Crosswalk, registries, workflows, Qdrant, provider or runtime were changed.
- Next: owner approval of the proposed field ownership/enums/JSON/history decisions; then update schema metadata only, with all Read/Write/External-AI permissions false until separately granted.

---

# NEXT ACTION — Platform Profile and Product Roadmap contract drafted — 2026-11-16

- Added design-only contract: `PHASE4_PLATFORM_PROFILE_AND_PRODUCT_ROADMAP_CONTRACT_DRAFT_2026-11-16.md`.
- `Platform_Profile` draft now has 13 fields, adding `Workflow_References_JSON` so one component can be referenced by multiple dedicated workflows. Readiness and workflow-use status are observational summaries, never permissions.
- `Product_Roadmap` draft retains its 10 proposed fields. Proposed lifecycle/domain enums and `Capabilities_JSON` schema are explicitly unapproved. `Human_Approval_Required` defaults TRUE; roadmap status does not grant access or release authority.
- Both catalogs remain platform/product metadata only; they do not replace Business Profile, Business Config, resource/authorization registry, deployment manifest, SMS.ir line/template registry, or source permissions.
- All enum lists, JSON contracts, history model and controlled update method remain draft decisions. No physical tabs, Data_Dictionary rows or Crosswalk entries were created.
- Next: resolve business configuration open decisions separately (one owner for Timezone; Price_Currency_Unit source mismatch; Status enum; Business_Policies_JSON schema; current config vs immutable version history). Keep all source permissions false and all Phase 4 operational/provider safety locks unchanged.

---

# PHASE 4 CURRENT RESUME — 2026-11-16 (supersedes earlier uncertainty about live sheet headers)

## Verified Google Sheets source structure
- Used the existing `Google Sheets account` OAuth credential and n8n's actual spreadsheet/sheet selection lookups (not hand-entered tab names).
- Exact workbook: `Phase4_Synthetic_Test_Data_Pack — Native Google Sheets`, ID `1yP0RIszbpC1poyGEsdLu-POoGC3Hw4wesEA_W0Ej4PY`.
- Verified tabs and Google sheet IDs: `Business_Profile` = `1413121223`; `Pilot_Business_Config` = `749750251`; `Data_Dictionary` = `1565046222`; `Gemini_Build_Prompt` = `48075964`.
- The exact header sets returned by the selected-sheet header load-options match the Data_Dictionary field names for both business tabs: 29/29 for Business_Profile and 20/20 for Pilot_Business_Config. Header mismatch is no longer a blocker.
- Data_Dictionary status counts remain Business_Profile 29 = 7 ACTIVE + 22 OPEN; Pilot_Business_Config 20 = 8 ACTIVE + 12 OPEN; total 49 = 15 ACTIVE + 34 OPEN.
- Last actual business-row count evidence remains execution 5102 (2026-11-14): both business tabs returned zero data rows. Execution 5109 read Data_Dictionary and Gemini_Build_Prompt only; it did not refresh business-row counts.
- Data_Dictionary / Schema_Crosswalk permissions remain unchanged: all 148 existing Crosswalk records deny both Read_Allowed and Write_Allowed. No External-AI permission is inferred from ACTIVE/PUBLIC/MAPPED.

## Gemini prompt and temporary audit workflow status
- The live `Gemini_Build_Prompt` tab begins with `ARCHIVED — Do not use this prompt`; it describes the older build request. Do not reuse it as the current instruction.
- No Gemini action is required for this read-only reconciliation.
- Temporary read-only workflows were archived: `ubNUZisDjeZhVWhG`, `ybNrEoXjruxgYxEp`, and `p2XftvsJ2RrEESk5`. Do not rerun them.
- No Sheet/Crosswalk/Registry data was written; no production/customer rows were read in execution 5109; no Qdrant, Provider, SMS, Docker, PostgreSQL or main workflow mutation occurred.

## Business-source contract findings that remain open
- Business_Profile owns intended profile facts; Pilot_Business_Config is the intended normalized operational-config successor, but Phase 1 source cutover is not proven. Do not dual-write or fall back to Business_Config_Master.
- Same deny-by-default governance applies to both tabs, but field ownership is distinct.
- `Timezone` appears in both tabs and is OPEN in both; assign one owner before using it for scheduling.
- `Price_Currency_Unit` is in Pilot_Business_Config, but its Data_Dictionary Source_Of_Truth says Business Profile and no matching Business_Profile header exists. Source lineage remains unresolved.
- `Business_Profile.Verified` and `Pilot_Business_Config.Source_Verified` are STRING; never cast either directly to boolean.
- Source_System, Source_Record_ID and Verification_Status appear in both schemas; provenance is record-specific, not a shared global value.
- Business_ID is a primary key in both dictionaries but with different scope labels (GLOBAL vs BUSINESS_SCOPED); keep the trusted external tenant binding authoritative.
- Pilot_Business_Config declares Business_ID as PRIMARY_KEY and Config_Version as NON_UNIQUE. Therefore this physical model stores at most one current config row per Business_ID. If version history is required, design a separate append-only history/audit record or deliberately revise the key contract; do not assume multiple versions can coexist in the current table.
- Status has no approved exact enum; Business_Policies_JSON has no approved nested schema; OPEN fields remain blocked.

## Metadata-sheet design review — not physically implemented
- `Platform_Profile` and `Product_Roadmap` are proposals only; neither exists as a physical tab in this workbook or as an established Data_Dictionary table.
- For Platform_Profile, one Component_Key can be referenced by multiple business-specific workflows. A singular Workflow_Reference is insufficient; prefer a multi-reference relation (e.g. Workflow_References_JSON or a separate component/workflow map). Usage state should be derived from live n8n references/active status, not manually asserted.
- Separate installation/provisioning, technical connection test, workflow usage and production approval. A successful sandbox connection must never imply Production readiness or SMS.ir line/template permission. Keep credentials/secrets out of the sheet; Evidence_Reference should be a safe evidence pointer.
- For Product_Roadmap, define a finite lifecycle for Status and a schema for Capabilities_JSON before using it operationally. Data_Isolation_Rule is a design statement, not a permission grant. AI Motion/Video remains a separately approved feature and gets no automatic customer-data, CRM, Qdrant, external-model or SMS access.
- Creating metadata tabs is separate from SEC-01 and cannot grant customer-data, external-processor or provider permissions. No physical tab has been created.

## Scope and next actions
- Current working deployment is one business. Future businesses must have their own dedicated workflow set; do not assume multiple businesses share one live business workflow or shared tenant authority.
- No completed synthetic acceptance test needs a rerun.
- Next design-only tasks: (1) finalize Platform_Profile and Product_Roadmap contracts; (2) decide current-config versus version-history storage; (3) resolve Timezone and Price_Currency_Unit ownership; (4) prepare, but do not write, the 49-row Crosswalk slice with all permissions false.
- Actual operational onboarding is blocked until the owner supplies the seven required values (Business_Profile: Business_ID, Public_Business_Name, Business_Category; Pilot_Business_Config: the same Business_ID, Config_Version, Status, Price_Currency_Unit) and approves exact field/purpose permissions. These values must not be fabricated. This is a later owner dependency, not a request for Gemini action.
- Keep all Phase 4 workflows inactive, the four SMS.ir POST/GET HTTP nodes disabled, manual send authorization false, and all operational registries empty until their separate evidence gates pass.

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


# N8N ENTITY EXPORT — OWNER-RUN RESULT — 2026-11-11

The owner successfully ran n8n 2.45.7 `export:entities` with execution-history data tables enabled. CLI reported **195 tables processed and 10,528 entities exported**, including 36 user Data Tables / 797 Data Table rows, 260 workflows, 41 credentials, 1,368 executions and 1,368 execution_data records, plus history/dependency/settings/system tables. The CLI printed a warning that this feature is under development, then reported task completed successfully.
- Docker copy completed successfully: **405 MB copied**, host folder reports **385.99 MB**.
- Local path: `D:\automation_project\backups\n8n_entities_20261111_090223` (contains `entities.zip`).
- The export and copy were run while n8n was up. The ZIP has **not yet been independently tested** and the backup is **not a substitute for a consistent cold copy of the whole `automation_project_n8n_storage` volume**.
- Export contains sensitive encrypted credentials and account/API material. It remains local; do not upload to GitHub/chat or share it. Its bytes/content/hash are not stored in this repository.
- No database import, Compose edit, Docker service restart, Redis deployment, worker, n8n DB migration, workflow, Qdrant, or CRM mutation occurred.

Next: verify `entities.zip` can be read and record its SHA-256; then make a consistent cold copy of the entire `/home/node/.n8n` mounted volume by briefly stopping only n8n, copying from the stopped container, and always starting n8n again in a finally block. Back up the redacted Compose source and private local `.env` alongside it. Only after that independent rollback point exists should we validate target Postgres and prepare the SQLite→Postgres import rehearsal. Never modify `crm_state`.


# N8N DEPLOYMENT INPUTS — ENV CONTRACT READ-BACK — 2026-11-11

Owner-provided redacted read-only output confirms the only variable name defined in `D:\automation_project\.env` is `CRM_POSTGRES_PASSWORD`; the only `${...}` reference in the Compose text is the same variable. Its value was not read or recorded. n8n does not currently use this .env value for its own DB or Redis settings.

This means new n8n-specific secrets can be introduced separately (for example, a dedicated n8n PostgreSQL role password and a Redis password) without reusing or changing the CRM bootstrap password. Continue to keep `crm_state` untouched.

Next safe step is a read-only CLI entity export from current n8n to a host backup directory, including execution-history data tables if disk capacity permits, plus a separate verified copy/backup of the persistent n8n volume and Compose/.env. Do not start the migration, alter Compose, create DBs/roles, stop/recreate containers, or change execution mode until the exports and rollback point are validated. Exported entity files contain sensitive encrypted credential data; keep them local, private, and out of GitHub/chat.

> **2026-11-11 N8N QUEUE PREFLIGHT COMPLETE (read-only):** n8n 2.45.7 runs as `n8n_core`; only `n8n_core`, `crm-postgres`, and `qdrant` containers were present. No Redis or worker. n8n's persistent `/home/node/.n8n` volume contains config with stored encryption key and `database.sqlite`; DB_TYPE/EXECUTIONS_MODE/Redis env variables are unset, so the n8n internal DB is SQLite and current mode is regular/non-queue. This is separate from `crm_state`. Official n8n CLI has `export:entities` / `import:entities` for cross-database migration. Recommended target is a separate n8n logical database + least-privilege role on existing PostgreSQL server, preserving `crm_state`; then Redis and workers using the exact current image version and same encryption key. Unset `N8N_DEFAULT_BINARY_DATA_MODE` means `default` (in-memory binary data); `N8N_AVAILABLE_BINARY_DATA_MODES=filesystem` only lists allowed modes. Queue Mode does not support filesystem. Evaluate `N8N_DEFAULT_BINARY_DATA_MODE=database` as shared durable binary storage and test the active image workflow; documented per-file default limit is 512 MiB. No runtime changes.
>
> **Next bounded action:** inspect Compose contents with secret-bearing lines redacted and list env-file names only. Then prepare, review and validate a complete SQLite→Postgres migration + Redis/worker Compose patch with backup and rollback. Do not edit Compose, stop containers, create DB roles/databases, import entities, or switch execution mode until the exact current Compose/env layout and safe backup/export plan are confirmed. Test register remains 45 = 32 PASS_CANDIDATE / 11 BLOCKED / 2 NOT RUN; T-500 frozen.
>
> **2026-11-11 MINIMUM BUSINESS BUNDLE CONTRACT FROZEN FOR DESIGN REVIEW:** Each Business_ID gets a dedicated modular bundle from reusable templates. Minimum roles: channel Ingress, Conversation Orchestrator, Answer Core, private Catalog Search, Outbox Dispatcher, Source Sync Controller, Source Snapshot Reader, and Error/Recovery. Keep the six-role response pipeline inside Answer Core initially; don't split every agent into its own workflow. Ingress/Outbox/Source Sync are distinct due to trust, sender credential and source-reader boundaries. PostgreSQL state commits may initially be direct least-privilege functions from the orchestrator. See Section 13 of [Business Template and Scaling Design](PHASE1_BUSINESS_TEMPLATE_INSTANCE_AND_SCALING_DESIGN_2026-11-11.md).

**Next:** inspect actual Docker Compose and installed n8n version/DB/Redis/EXECUTIONS_MODE read-only to evaluate queue mode; then map each existing A001 node into the minimum target roles and identify only the specific refactor boundaries. Docker host file access is not available through the current n8n read-only graph API, so this requires a safe read-only host-side inspection or an explicitly supplied compose file. Do not change Docker/Redis/PostgreSQL or build candidate workflows yet. Keep every remaining owner gate and no-test-change rule. Register remains 45 = 32 PASS_CANDIDATE / 11 BLOCKED / 2 NOT RUN; T-500 frozen.

> **2026-11-11 BUSINESS DEPLOYMENT CONFIGURATION CONTRACT ADDED:** Defined three non-overlapping records: versioned LLM-safe Business Profile/behavior configuration; trusted channel/source/credential authorization registry; and a deployment manifest pinning template release + dedicated business workflow IDs/versions + capacity/model/retention policy references. The existing `Business_Config_Master` logical groups remain the source for behavior, while `data_sources` aliases are not operational source locators or authorization. Static provider credentials are attached to fixed n8n nodes/adapters; do not dynamically choose credential IDs from business data. Full contract: [PHASE1_BUSINESS_DEPLOYMENT_CONFIGURATION_CONTRACT_2026-11-11.md](PHASE1_BUSINESS_DEPLOYMENT_CONFIGURATION_CONTRACT_2026-11-11.md).

**Next design-only actions:** freeze the minimum workflow role set and stable input/output contracts; decide which existing A001 segments need a true Execute Workflow boundary vs remain nodes in the orchestrator; inspect Docker Compose and live n8n version/internal DB/Redis/EXECUTIONS_MODE read-only. Keep all runtime gates unchanged; no candidate creation, DDL, queue-mode switch, credential changes, provider calls, or test execution without their prerequisites/approval. Existing test register unchanged 45 = 32 PASS_CANDIDATE / 11 BLOCKED / 2 NOT RUN; T-500 frozen.

> **2026-11-11 READ-ONLY A001 TEMPLATE MAPPING COMPLETE:** Read live details for `bale_crm 2`, Product Lookup, Service Lookup, CRM Lookup and Product Indexer. The 79-node main draft already contains profile/Knowledge Builder, Bale ingress, planner/orchestration, CRM analysis/retrieval, Product/Service callers, full six-role answer path and guarded Bale outbound. Lookup children exist but Product/Service children still call the current HTTP gateways. Active Product Indexer remains unsafe for new business tenants (unauthenticated routes and missing tenant scoping); do not clone it. A001's tested answer logic should be preserved and mapped into templates rather than rebuilt. Do not turn every agent into its own workflow by default. Full map: [PHASE1_BUSINESS_TEMPLATE_INSTANCE_AND_SCALING_DESIGN_2026-11-11.md](PHASE1_BUSINESS_TEMPLATE_INSTANCE_AND_SCALING_DESIGN_2026-11-11.md), Section 12.

**Next design-only actions:** (1) define the machine-readable Business Deployment Configuration/registry contract; (2) specify a minimum modular workflow bundle and stable input/output contracts; (3) inspect current Docker Compose and installed n8n/DB/Redis/EXECUTIONS_MODE read-only to determine whether queue mode is available or requires a separate migration plan. Do not modify Docker/Redis/Postgres or create candidate workflows until all existing owner gates and live runtime checks are satisfied. n8n queue mode is a candidate scaling path, not yet verified on this host. No new tests; 45 = 32 PASS_CANDIDATE / 11 BLOCKED / 2 NOT RUN; T-500 frozen.

> **LATEST RESUME ADDENDUM — 2026-11-11 (owner clarified business-template and horizontal-scaling target):** The system is not one workflow per business. Maintain one reusable, versioned template pack; materialize a dedicated modular workflow bundle for every Business_ID; bind that bundle to the business's own profile, verified channel account, source bindings and credentials. A business can have several role-specific workflows. For high volume, the first scaling lever should be n8n execution queue mode and additional worker processes, not N duplicate copies of the entire end-to-end graph. Optional business-scoped replicas are limited to measured roles that need separate concurrency, rate limiting or isolation. All replicas for one business share the same PostgreSQL customer state, idempotency ledger and outbox; work is parallel across conversations but serialized within a conversation. Source workbook ownership (one workbook per Business_ID recommended for current schemas) remains independent of workflow/worker count. Full target: [PHASE1_BUSINESS_TEMPLATE_INSTANCE_AND_SCALING_DESIGN_2026-11-11.md](PHASE1_BUSINESS_TEMPLATE_INSTANCE_AND_SCALING_DESIGN_2026-11-11.md). Next: freeze Phase 1 template roles/contracts; define machine-readable Business Deployment Configuration/registry; map A001's current graph to template roles without editing it; read-only inspect Docker Compose + installed n8n version + internal DB mode + Redis/EXECUTIONS_MODE; then decide queue-mode rollout. No runtime changes are authorized by this clarification. Keep existing M005/M006, source-mapping, DB rehearsal, token, caller-policy and deployment gates. Test register unchanged 45 = 32 PASS_CANDIDATE / 11 BLOCKED / 2 NOT RUN; T-500 frozen.

> **LATEST RESUME ADDENDUM — 2026-11-11 (live read-back + source resolver contract reconciled):** Live n8n reads succeeded. Main `bale_crm 2` (`5JoiNHqrA5YFLnYS`) remains version `29891f5a-6702-43e5-a485-e6567da7a465`, 79 nodes, inactive/unpublished, immediate unauthenticated Bale webhook, no PostgreSQL node, and direct sender secret still embedded in the URL field (do not expose value; rotate before release). Active `Product Indexer` (`HWl3w4iMas70Owsq`) remains 13 nodes/version `9c2e7a59-cdc4-4436-a174-5b5c33d69055`; its product-ingest/product-search/service-search Webhooks have no n8n authentication, and the live Gateway audit confirms tenant filter/payload gaps. Preserve it unchanged pending verified replacement and cutover/rollback; no live traffic.
>
> Static design review found the source worker's caller envelope did not match the tentative Business_ID-based resolver and lacked a specified sync-job ledger. Reconciled in [Source Sync Job and Resolver Contract](PHASE1_SOURCE_SYNC_JOB_AND_RESOLVER_CONTRACT_2026-11-11.md): first-mode worker input is only `sync_job_id + worker_id + lease_generation`; a PostgreSQL-owned `source_sync_jobs` row stores the binding/mode/tenant; resolver derives Business_ID/domain/source locators from a claimed job. `crm_source_scheduler` only enqueues verified-binding jobs; `crm_source_reader` is a NOLOGIN group with dedicated LOGIN roles mapped one-to-one to worker IDs in `crm_control.source_reader_workers`; claim/resolver derive and recheck worker identity from `session_user`. Each job contains one binding and has no internal multi-binding loop. Both source capabilities are separate from customer `crm_runtime`. Updated Source Snapshot and Business Source Binding designs accordingly. Added `source_sync_job` to M005; the matrix now has **20 record classes**, all still awaiting owner-approved retention values. Cross-review recommendation is M005 retention first → M006 poll acknowledgement → later source registry; this is not owner-approved. M005 policy keys are logical class identifiers, not FKs to future tables.
>
> **Final static consistency review is complete. Next action is to close owner-controlled gates before implementation:** approve the A001 source ownership model (one workbook per Business_ID is recommended for current tabs), verify exact workbook/tab IDs and the read-only Google principal; approve all M005 retention values and the M005→M006 sequence (dependency-safe recommendation only); approve the disposable PostgreSQL 17 rehearsal target and least-privilege scheduler/reader/runtime roles; verify Bale bot/account mapping and existing-stream baseline; approve the managed-secret/token-proxy boundary; explicitly re-scope F01/F03. Separately verify Source Sync Controller → Worker caller policy on this exact n8n instance (`workflowsFromAList` preferred; `workflowsFromSameOwner` only with explicit single-owner pilot approval; never `any`/Webhook/MCP fallback). Until those gates are closed, do not create executable workflow shells, apply DDL, mutate Qdrant, run new tests, or activate/publish the main workflow. Register remains **45 = 32 PASS_CANDIDATE / 11 BLOCKED / 2 NOT RUN**; T-500 frozen. No test IDs/statuses changed. No n8n workflow, database, Docker, Sheet, Apps Script or Qdrant state was changed in this continuation.

> **LATEST SOURCE-SYNC / RETENTION ADDENDUM — 2026-11-10:** Recommended first ingestion mode is scheduled read-only snapshot/reconciliation per verified workbook/tab binding; do not re-enable the historical unauthenticated Apps Script/Funnel write route. Apps Script may later provide an authenticated change hint, but the worker must fetch the authoritative row from the bound Sheet. Snapshot failures, schema drift, incomplete pages or duplicate local IDs are non-destructive. Only a complete validated snapshot may create tenant-scoped tombstones/deletes; source deletion, binding revocation and offboarding must reconcile Qdrant using deterministic composite point IDs and read-back. M005 retention matrix now has **19 record classes**, including source_event_receipt, source_binding_audit and external catalog_projection_content (Qdrant). Durations, clock starts, disposition, legal holds and external-copy rules remain blank and owner-approved; M005 is still blocked. See [Source Binding design](PHASE1_BUSINESS_SOURCE_BINDING_DESIGN_2026-11-10.md) and [M005 decision matrix](PHASE1_M005_RETENTION_OWNER_DECISION_MATRIX_2026-11-10.md). No new test IDs/status changes; 45 = 32 PASS_CANDIDATE / 11 BLOCKED / 2 NOT RUN. No n8n, SQL, Sheet, Apps Script or Qdrant mutation.

> **LATEST RESUME ADDENDUM — 2026-11-10 (resolver split, paired-item path and source credential limits reconciled):** The authoritative customer resolver is Migration 002 `crm_runtime.read_customer_state_for_inbound(uuid,uuid,text,bigint)` (SECURITY DEFINER, fixed search_path, current identity + exact lease/batch generation; function-only EXECUTE for `crm_runtime`). It is only for customer Catalog Search. The earlier Business_ID-based source resolver proposal is superseded by the 2026-11-11 Source Sync Job contract: scheduled snapshots use `crm_runtime.resolve_source_sync_job(sync_job_id, worker_id, lease_generation)` over a claimed database-owned job. A future authenticated incremental-event path may use a separate verified-principal resolver, but that is not part of the first snapshot mode. Saved main execution 4412 verifies n8n pairedItem links; after the Query Builder, recover parent trusted context via linked-item references, not positional Merge or LLM output. The existing 83sE08vRyxU28A8n retriever is Phase 4 Business Knowledge and remains out of scope. Qdrant catalog tenant field is root-level `payload.Business_ID`; index/filter key `Business_ID`, unlike Phase 4's `metadata.Business_ID`. n8n's current instance has one personal project and teamProjectsEnabled=false; strict caller allowlist requires exact-instance/license verification. A same-owner policy is not a strict allowlist and requires explicit owner approval for a single-owner pilot; no any/Webhook/MCP fallback. Google Sheets nodes use a fixed saved credential object; dynamic switching by DB credential ID is not a safe assumption. Use one dedicated read-only service-account credential limited to approved files, and process one workbook binding per node operation (batch size 1) because Document/Sheet resource locators resolve the first item. Source design: [PHASE1_BUSINESS_SOURCE_BINDING_DESIGN_2026-11-10.md](PHASE1_BUSINESS_SOURCE_BINDING_DESIGN_2026-11-10.md); Catalog design: [PHASE1_CATALOG_SEARCH_INTERNAL_WORKFLOW_DESIGN_2026-11-10.md](PHASE1_CATALOG_SEARCH_INTERNAL_WORKFLOW_DESIGN_2026-11-10.md). No workflow/SQL/Sheet/Qdrant changes. Register remains **45 = 32 PASS_CANDIDATE / 11 BLOCKED / 2 NOT RUN**; T-500 frozen.

> **LATEST RESUME ADDENDUM — 2026-11-10 (PostgreSQL tenant resolver and n8n caller policy verified at source level):** Read-only source review of Migration 002 confirms `crm_runtime.read_customer_state_for_inbound(uuid, uuid, text, bigint)` is `SECURITY DEFINER`, uses a fixed search_path, verifies the current composite identity, locks/validates the active conversation and response-batch lease/generation with `FOR SHARE`, rechecks identity status, and returns canonical Business_ID/Customer_ID/state version/document. Migration 002 grants its EXECUTE only to DB role `crm_runtime` while revoking direct table access; Catalog Search must use a least-privilege member of that role, not bootstrap superuser `crm_app`. **Not deployable yet:** owner `crm_state` does not have migrations 001–004 installed; CI application was ephemeral; runtime role/credential still needs local approved rehearsal. This customer identity resolver is not a Google Sheets source resolver; scheduled source reads use the separate leased source-sync job resolver, while any future incremental source-event resolver remains a distinct capability. Official n8n workflow-settings schema supports `callerPolicy=workflowsFromAList` + comma-separated `callerIds`; Execute Workflow v1.4 maps typed trigger input definitions. The current child Lookup workflows do not explicitly set allowlists; exact-instance workflow-sharing/callerPolicy support must be validated before candidate build. Fail closed if unsupported; never fall back to any/same-owner/public HTTP. Catalog Search design and source-binding design updated. No SQL/workflow/Sheet/Qdrant mutation. Test register unchanged 45 = 32 PASS_CANDIDATE / 11 BLOCKED / 2 NOT RUN; T-500 frozen.

> **LATEST RESUME ADDENDUM — 2026-11-10 (paired-item context restoration verified):** Read-only inspection of saved main execution **4412** shows `Build Final Tasks` → `Split Out` → Product/Service Query Builder Agent → corresponding Execute Workflow caller preserves n8n `pairedItem` references. Therefore the trusted batch envelope should be recovered after the LLM through linked-item expressions back to the exact Split Out task and Build Final Tasks parent; do not ask the LLM to emit Business_ID or task-security tokens, do not join on User_ID, and do not use positional Merge when counts/order are uncertain. Caller branch fixes domain; PostgreSQL still independently derives Business_ID and validates lease. Catalog Search design and architecture reconciliation now record this. Existing workflow `83sE08vRyxU28A8n` is a separate Phase 4 Business Knowledge retriever (different collection/schema, passthrough input); it is not the Phase 1 Product/Service Catalog Search worker and must not be reused unchanged. No n8n node/workflow changed. The next candidate build remains gated on owner-approved A001→source workbook/tab binding, source-principal policy, PostgreSQL local migration + least-privilege runtime role and tenant-aware Qdrant rebuild/rollback. The 45-scenario register remains 32 PASS_CANDIDATE / 11 BLOCKED / 2 NOT RUN; T-500 frozen.

> **QDRANT TENANT FIELD CONTRACT — 2026-11-10:** Rechecked the actual successful T-491/T-492 Product/Service candidate node code. The canonical tenant field is root-level `payload.Business_ID`, and the Qdrant payload index/filter key is `Business_ID` (`is_tenant=true`). It is **not** `payload.metadata.Business_ID`. Keep domain source fields under `payload.metadata`; keep `Business_ID`, `Source_Domain`, `Source_Record_ID`, provenance and technical attributes at their documented root/namespaces. The four Phase 1 design/audit docs have been aligned. Do not copy the older Phase 4/internal retrieval module's field convention into this catalog path.

> **LATEST RESUME ADDENDUM — 2026-11-10 (Business Source Binding design complete):** The main workflow's saved execution 4412 reads `A001` from `Business_Config_Master`, but its `data_sources` objects contain only logical labels (`google_sheets + Product/Service/CRM_Final`), not a spreadsheet ID, exact tab ID, source principal or credential reference. The main workflow hardcodes workbook/tab IDs. Product tab `product` has 20 rows/9 headers; Services tab `Services` has 50 rows/12 headers; neither has Business_ID. Current logical source aliases `Product`/`Service` do not exactly match physical tab names. Product and Service ingestion are different today: active webhook Product Indexer vs inactive manual Service Indexer. The secure design is an additive verified source registry (connection + per-domain binding + source principal), with server-side Business_ID and source-row fetch before indexing. One workbook per Business_ID is recommended for current schemas; a shared workbook requires row-level Business_ID. No decision is assumed; owner approval is needed before implementation/reindex. Full design: [PHASE1_BUSINESS_SOURCE_BINDING_DESIGN_2026-11-10.md](PHASE1_BUSINESS_SOURCE_BINDING_DESIGN_2026-11-10.md). Evidence limits: Product source census 4434 reads the live 20-row sheet, but Product projection candidate 4491 uses a hard-coded 20-row fixture; Service candidate 4504 reads the live 50-row sheet and passes 10/10 assertions. Both candidate collections were cleaned; two older product test collections remain and have not been deleted. No test count/status changed: **45 = 32 PASS_CANDIDATE / 11 BLOCKED / 2 NOT RUN**. No n8n, SQL, Sheet, Apps Script or existing Qdrant collection was modified. T-500 remains frozen.

> **LATEST RESUME ADDENDUM — 2026-11-10 (exact-host Funnel gate closed; trusted lookup context gap found):** User confirmed `tailscale funnel status` = `No serve config` and `Self.DNSName=desktop-60tp8ff.tail10f800.ts.net.`, exactly matching the n8n host. Current Tailscale Funnel/Serve handler gate is CLOSED for the n8n host; other reverse-proxy/port-forward ingress paths are not audited. Historical public Funnel product-ingestion executions 3437/3438 on 2026-10-29 remain an audit fact. New source review found that `Identify Business` emits hard-coded `A001` and Build Final Tasks keeps it, but Product/Service LLM Query Builders output only user_id/domain/task_role/task_type/query/filters and drop trusted tenant + batch/lease context before Lookup. Do not add Business_ID to the model prompt. New design [PHASE1_CATALOG_SEARCH_INTERNAL_WORKFLOW_DESIGN_2026-11-10.md](PHASE1_CATALOG_SEARCH_INTERNAL_WORKFLOW_DESIGN_2026-11-10.md) specifies the internal Catalog Search contract: typed Execute Workflow Trigger; workflow-level callerPolicy=workflowsFromAList with callerIds Product Lookup `Sos2bwKzNFh1Bnoq` and Service Lookup `gONgzHHGqdCHDDge`; trusted context reattached after LLM by verified task correlation; worker derives Business_ID via reviewed `read_customer_state_for_inbound` and applies mandatory Qdrant tenant filter/post-check. Workflow not created because DB schema/runtime role, owner-approved source mapping and tenant-aware Qdrant migration are prerequisites. Product Indexer remains active/unchanged; bale_crm 2 remains inactive/unpublished. Register still 45: 32 PASS_CANDIDATE / 11 BLOCKED / 2 NOT RUN. No test IDs or statuses changed; T-500 remains frozen. Read [PHASE1_RETRIEVAL_GATEWAY_LIVE_READONLY_AUDIT_2026-11-10.md](PHASE1_RETRIEVAL_GATEWAY_LIVE_READONLY_AUDIT_2026-11-10.md) and [PHASE1_RUNTIME_ARCHITECTURE_INTEGRATION_RECONCILIATION_2026-11-10.md](PHASE1_RUNTIME_ARCHITECTURE_INTEGRATION_RECONCILIATION_2026-11-10.md).

> **OWNER STATUS RESULT — 2026-11-10:** User ran `tailscale funnel status` on Windows (`PS C:\Users\Eren>`). Output: `# Funnel on:` / `No serve config`. The checked device currently has no Serve/Funnel handler. The user then ran `(tailscale status --json | ConvertFrom-Json).Self.DNSName` and it returned `desktop-60tp8ff.tail10f800.ts.net.`, matching the exact historical n8n host; current Tailscale Funnel/Serve handler check is closed; the historical public-ingest exposure on 2026-10-29 remains an audit fact, not a current exposure.

> **LATEST RESUME ADDENDUM — 2026-11-10 (live retrieval receiver identified):** The previous "receiver unknown" finding is superseded. Actual receiver is active n8n workflow **Product Indexer** (`HWl3w4iMas70Owsq`, 13 nodes, active version=live draft). Product Search and Service Search POST Webhooks and product-ingestion Webhook have no n8n authentication configured. The receiver's loader does not bind Business_ID; Qdrant query uses only caller/LLM filters; indexed product/service payloads have no Business_ID; Qdrant point IDs are only Product_ID/Service_ID, so same local ID across tenants can overwrite. Saved production webhook executions 4414/4416 confirm the behavior; synthetic user marker in the request, no new requests were sent. Caller nodes also omit trusted tenant/account identity and CRM Lookup remains User_ID-only. Search executions 4414/4416 carried Tailscale Serve identity headers. Crucially, ingestion executions 3437/3438 carried `tailscale-funnel-request:?1`, Google Apps Script user-agent and external x-forwarded-for; both performed successful Qdrant writes through Funnel. Tailscale documents Funnel as public internet access, so the ingestion path was publicly reachable at those historical times; current Funnel status on the exact historical n8n host is now verified as `No serve config`; Do not edit/deactivate the active Product Indexer in this review. The exact-host Tailscale handler check is now CLOSED (`No serve config` on the device whose DNSName matches the n8n host). Before re-enabling external ingestion, require HMAC/Header Auth + replay protection + source-to-Business_ID mapping. Before multi-business use, design authenticated server-bound tenant mapping, mandatory Qdrant Business_ID filter+post-check, globally unique deterministic composite point IDs, authenticated distinct ingestion, and a versioned rebuild/quarantine of unscoped points. See [PHASE1_RETRIEVAL_GATEWAY_LIVE_READONLY_AUDIT_2026-11-10.md](PHASE1_RETRIEVAL_GATEWAY_LIVE_READONLY_AUDIT_2026-11-10.md) and [PHASE1_RUNTIME_ARCHITECTURE_INTEGRATION_RECONCILIATION_2026-11-10.md](PHASE1_RUNTIME_ARCHITECTURE_INTEGRATION_RECONCILIATION_2026-11-10.md). No test IDs/status changed; register remains **45: 32 PASS_CANDIDATE / 11 BLOCKED / 2 NOT RUN**. Next action is owner-approved source-to-Business_ID mapping and an inactive internal Catalog Search subworkflow using a typed Execute Workflow Trigger and workflow-level `callerPolicy=workflowsFromAList`, `callerIds=Sos2bwKzNFh1Bnoq,gONgzHHGqdCHDDge` (Product Lookup and Service Lookup only); keep source ingestion separately authenticated. Do not run another route-parser test. Phase 1 only; T-500 frozen.

> **SUPERSEDED ARCHITECTURE NOTE — 2026-11-10:** The receiver is now identified as active Product Indexer; see the latest resume addendum and [live Gateway audit](PHASE1_RETRIEVAL_GATEWAY_LIVE_READONLY_AUDIT_2026-11-10.md). T-415/T-416/T-417/T-420 remain frozen no-I/O route contracts and are not live tenant-isolation proof. Reuse T-440/T-446 for accepted recent-pair behavior; do not rerun them without a dependency change.

> **LATEST RESUME ADDENDUM — 2026-11-10 (architecture reconciliation + live PostgreSQL read-only check):** Read [PHASE1_RUNTIME_ARCHITECTURE_INTEGRATION_RECONCILIATION_2026-11-10.md](PHASE1_RUNTIME_ARCHITECTURE_INTEGRATION_RECONCILIATION_2026-11-10.md) before implementation. The target is one channel-neutral Answer Core, separate provider receive/send adapters, ordered provider processing, PostgreSQL inbox/customer-state/event/outbox, and accepted-turn history derived only from provider-accepted outbox rows. A new read-only live n8n PostgreSQL check, execution **5008**, succeeded against `crm_state` on PostgreSQL 17.11; user `crm_app` remains superuser/bootstrap, and this SELECT did not check application-schema presence. Main `bale_crm 2` is still 79 nodes, inactive/unpublished, with no DB nodes; no n8n change was made. The 45-scenario register remains **32 PASS_CANDIDATE / 11 BLOCKED / 2 NOT RUN**. No test IDs or status changed. The new architecture review identifies the missing bounded read API for up to five provider-accepted recent turns; E06 should verify acceptance replay never invokes the sender again. T-500 stays frozen.

# CURRENT PHASE 1 CHECKPOINT — 2026-11-10 (aggregate PostgreSQL/concurrency/Windows CI PASS; Bale integration still unreleased)

This checkpoint supersedes older Phase 1 resume notes below where they conflict. Phase 1 only; Response Builder T-500 frozen; no Phase 2/4 work. Spec 119 remains exactly **45 scenarios: 32 PASS_CANDIDATE, 11 BLOCKED, 2 NOT RUN**. No registered status or test ID changed.

## Latest aggregate validation — PASS

GitHub Actions run [42887460253](https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/actions/runs/42887460253), head commit `f60ccc7a629f22cc22d89e2649dd6503ee19b073`, completed with all three jobs successful:

- `postgres-17-sandbox` — PostgreSQL 17.11 verified all four normalized UTF-8 migration checksums; applied 001→004; ran smoke fixtures 002/003/004; rolled back 004→001; confirmed the Phase 1 schemas were absent afterward.
- `postgres-17-identity-concurrency` — Migration 004 two-session scenarios A/B/C/D1/D2 passed; Migration 003 provider-ordering scenarios A–E also passed.
- `windows-powershell-preflight` — all seven sandbox scripts parsed in Windows PowerShell 5.1; the checksum verifier passed under Windows PowerShell 5.1 and PowerShell 7.

At that run SHA, Migration 004, its rollback and its 38-assertion identity smoke fixture were byte-identical to the current default-branch files. Migration 004 normalized SHA-256: `db7d87d53c93724dc2314b9c6bb29c8d45ef9d7af5ff4236ebb43573c5be37d7`. Run evidence: `PHASE1_POSTGRES_17_CI_VALIDATION_2026-11-10.md`, `PHASE1_MIGRATION_004_SOURCE_REVIEW_2026-11-10.md`.

**Important local/CI distinction:** this run used isolated ephemeral GitHub Actions PostgreSQL services and did not connect to `crm_state`. The Windows job tested PowerShell parsing and file checksums only; it did not start Docker Compose or run the owner's local SQL scripts. Local Verify → Start → Apply → Smoke → Rollback → Stop remains open.

## Current read-only Bale CRM2 audit

Audit report: `PHASE1_BALE_CRM2_INGRESS_READONLY_AUDIT_2026-11-10.md`. Main workflow `bale_crm 2` (`5JoiNHqrA5YFLnYS`) remains inactive/unpublished. It has 79 nodes, 2 Sheets nodes, 6 Execute Workflow calls, 1 webhook, 1 direct HTTP sender and zero database nodes. Ingress only accepts private text. `channel_account_id=bale-primary` and Business_ID=`A001` are workflow constants, not verified `channel_accounts` mappings. Webhook `onReceived` acknowledges before durable journal/inbox commit. The bot token is embedded in the direct sender URL; treat it as exposed to workflow readers and rotate it before release. Do not activate or patch this draft.

## Official Bale receive-mode evidence

`PHASE1_BALE_PROVIDER_RECEIVE_MODE_DECISION_2026-11-10.md` recommends a single database-fenced `getUpdates` poller for the first POC. Bale documents the polling offset acknowledgement rule; it does not document webhook failure retry semantics, retry schedule or a secret/signature header. Polling and webhook must not run concurrently for one bot. No Bale API request/token read/webhook change was performed.

Migration 003 `last_contiguous_update_id` is a processing-completion cursor, **not** the provider polling acknowledgement offset. A separate durable poll-ack cursor and singleton poller lease are required. Migration 005 remains reserved for retention policy and is blocked on owner-approved durations/legal holds/conflict disposition. The polling extension is design-only as provisional Migration 006. The reviewed design and its source-review findings are in `PHASE1_BALE_POLL_ACK_CURSOR_006_DESIGN_2026-11-10.md` and `PHASE1_BALE_POLL_ACK_CURSOR_006_SOURCE_REVIEW_2026-11-10.md`. Its safe-ack watermark is not remote confirmation; durable conflicts can be acknowledged while M003 remains review-held; gaps must coordinate both cursors. Do not edit frozen Migration 003 or silently repurpose 005.

## Next work, in order

1. The source review of `PHASE1_BALE_POLL_ACK_CURSOR_006_DESIGN_2026-11-10.md` is complete; see `PHASE1_BALE_POLL_ACK_CURSOR_006_SOURCE_REVIEW_2026-11-10.md` and the separate adapter topology `PHASE1_BALE_POLL_ADAPTER_N8N_WORKFLOW_DESIGN_2026-11-10.md`. The design now separates local safe-to-ack watermark from remote confirmation, distinguishes payload-conflict review from worker-classified unknown events, defines a protected payload-free poll failure ledger with lease-generation fencing and retry_same_offset resolution, permits safe acknowledgement of durable review rows while M003 processing remains held, requires a combined M003+poll gap resolver, and requires an owner-approved existing-bot cutover baseline. M006 must revoke direct M003 advance_gap execution from crm_migrator and expose only reviewed wrappers. Migration 006 remains provisional; before DDL, record the owner-approved M005/006 sequence and the provider stream baseline. Keep M003/004 and the finite register unchanged.
2. Owner-controlled read-only verification of the real Bale bot/account ID and trusted mapping `A001 / bale-primary` to the canonical `channel_accounts` row. Do not infer it from workflow constants/token URL.
3. Owner decides/approves receive mode and secret rotation/managed-secret replacement. No provider call or credential read before that.
4. Only after those gates, implement the separate polling adapter according to `PHASE1_BALE_POLL_ADAPTER_N8N_WORKFLOW_DESIGN_2026-11-10.md`; preserve raw response text/Update ID lexemes losslessly, journal the full contiguous page before advancing safe-ack, and hand off to the existing ordered Migration 003 worker. Verify the installed n8n HTTP node does not leak the token in the URL path into workflow JSON, execution data or logs.
5. Keep unknown participants review-only. Provisioning requires explicit canonical Customer_ID/evidence/approval; no auto-customer creation or legacy Sheet User_ID inference.
6. Use `PHASE1_M005_RETENTION_OWNER_DECISION_MATRIX_2026-11-10.md` to approve retention duration, clock start, post-expiry disposition and legal-hold behavior for every listed class. All values remain blank/unapproved; M005 stays blocked until owner approval. The matrix includes M006 poll-failure and poll-operation records.
7. After provider/account/sandbox prerequisites pass, run only registered dependent D01/D06/D07, E06, F02 and G01–G03 scenarios. Do not add IDs or reopen green suites.

**Additional design-only work:** Migration 006 safe-ack/failure-ledger and `resolve_provider_poll_failure` semantics are specified; M003 `advance_gap` must be reachable only through the combined M003+poll gap wrapper. The separate n8n poll adapter topology is documented. No Migration 006 SQL or workflow exists. Local owner Docker and all provider/account/retention/baseline approvals remain open.

**Latest design artifacts:** `PHASE1_BALE_POLL_ADAPTER_N8N_WORKFLOW_DESIGN_2026-11-10.md` (separate inactive receive adapter only), `PHASE1_BALE_POLL_ACK_CURSOR_006_SOURCE_REVIEW_2026-11-10.md` (safe-ack/failure/gap/permission review), and `PHASE1_M005_RETENTION_OWNER_DECISION_MATRIX_2026-11-10.md` (owner decision required; no retention duration prefilled). No M006 SQL or n8n workflow has been created.

`PHASE1_BALE_TOKEN_PATH_PROXY_DESIGN_2026-11-10.md` records the installed n8n HTTP Request v4.5 response settings and the recommended private Docker sidecar; no proxy/compose/secret is implemented.

## Safety

No n8n workflow or credential changed; `bale_crm 2` remains inactive/unpublished. No owner/local database object or row, Docker volume, Sheets cell or Qdrant point changed. No Bale webhook registration or real send/receive occurred. CI touched only its disposable synthetic PostgreSQL services. The owner's `crm_state` remains untouched.

---

# CURRENT PHASE 1 CHECKPOINT — 2026-11-10 (CI gates PASS; Bale CRM2 ingress audit complete; integration not released)

This checkpoint supersedes older Phase 1 resume notes below where they conflict. Phase 1 only; Response Builder T-500 frozen; no Phase 2/4 work. Spec 119 remains exactly **45 scenarios: 32 PASS_CANDIDATE, 11 BLOCKED, 2 NOT RUN**. No registered status or test ID changed.

## CI evidence already PASS

- PostgreSQL 17.11 sequential migrations 001–004, smoke 002/003/004 and SQL rollback 004→001: run `42832849433` PASS.
- Migration004 identity/ingress/outbox concurrency A/B/C/D1/D2: run `42845176747` PASS.
- Migration003 provider ordering concurrency A/B/C/D/E: run `42846452845` PASS.
- Windows PowerShell 5.1 parsing of all seven sandbox scripts, plus checksum verification in Windows PowerShell 5.1 and PowerShell 7: run `42853261202` PASS. This did not start Docker.

## New read-only `bale_crm 2` ingress/outbound audit

Audit report: `PHASE1_BALE_CRM2_INGRESS_READONLY_AUDIT_2026-11-10.md`. Workflow `5JoiNHqrA5YFLnYS` is confirmed inactive/unpublished; no execution, edit, activation, credential read or provider call was made.

Confirmed current configuration:
- 79 nodes; 2 Google Sheets nodes; 6 Execute Workflow nodes; 1 inbound webhook; 1 direct HTTP Request sender; **zero PostgreSQL/database nodes**.
- Ingress adapter only accepts private text messages; it excludes group updates, attachments/media and non-text events.
- `channel_account_id` is hard-coded as `bale-primary`; `Identify Business` assigns deployment constant `A001`. These values are not checked against a verified/enabled canonical PostgreSQL channel-account record by this workflow.
- Webhook is POST with `responseMode=onReceived` and no response body. It acknowledges before hashing/normalization, identity handling or durable inbox acceptance. This violates the intended commit-before-ack boundary and can acknowledge an update even when downstream processing subsequently fails.
- The workflow's Bale Bot API token is embedded in the sender node URL, not attached through an n8n credential. **Do not reactivate this draft with that configuration. Treat the stored token as exposed to workflow readers and rotate it before any release.** The exact secret is not reproduced in the audit.
- The sender records API `ok:true` as `accepted`; that is not a delivery/read receipt. Current path does not call the canonical PostgreSQL outbox APIs.

## Official Bale provider-receive evidence — 2026-11-10

The official API reference at `https://docs.bale.ai/` was reviewed (Update, getUpdates, setWebhook, deleteWebhook, getWebhookInfo, User, Chat and Message sections). Full evidence and the recommended mode are in `PHASE1_BALE_PROVIDER_RECEIVE_MODE_DECISION_2026-11-10.md`.

- Bale documents two separate receive modes: `getUpdates` polling and HTTPS POST webhook. Polling's offset rule is explicit: a later `getUpdates` call with offset greater than an update's `update_id` confirms that update. Polling limit is 1–100; a negative offset intentionally forgets earlier updates and is forbidden for this CRM.
- `update_id` is documented as unique/increasing; `message_id` is unique only within its chat. Preserve `chat.id` as conversation and `from.id` as participant; do not substitute one for the other when `from` is missing.
- Official docs do not specify failed-webhook retry semantics, retry schedule, or a documented secret-token/signature header. This is a documentation gap, not proof that the features are unsupported. Do not assume Telegram behavior applies.
- **Recommendation:** first Bale POC should use one database-fenced `getUpdates` poller until webhook retry/authentication behavior is demonstrated. Polling and webhook must not run concurrently for one bot.
- Migration 003's `last_contiguous_update_id` is the processing-completion watermark, not a provider poll acknowledgement cursor. A safe poller needs its own durable poll-ack watermark and single-poller lease/generation; do not change Migration 003 or advance provider offset before the complete fetched page is journaled.
- No Bale API method was called. No token was read; no webhook changed. Actual bot identity and trusted `A001 / bale-primary` mapping remain owner-controlled verification gates.

## Next architecture work — do not activate or patch live workflow yet

1. Resolve the actual Bale bot/account identity and trusted mapping from `A001` + `bale-primary` to the canonical `channel_accounts` row via owner-controlled read-only verification. Do not infer this mapping from the workflow constants or token URL.
2. Select the first Bale receive mode. Current recommendation is `getUpdates` polling because its offset-confirmation rule is documented while webhook retry/authentication behavior is not. Design a separate durable poll-ack cursor + singleton poller lease; never reuse Migration 003 `last_contiguous_update_id`. Keep webhook as a conditional alternative only after an owner-controlled retry/authentication probe.
3. Integrate provider Update ID journal acceptance (Migration003) and canonical inbound inbox acceptance (Migrations001/002/004) before any Google Sheets/customer-state read or LLM work.
4. Route response output through canonical response result/outbox, identity-aware claim and provider-outcome APIs; reconcile accepted/rejected/unknown and eventual receipt separately. Remove the direct sender path only when the replacement is validated.
5. Rotate the hard-coded bot token and use an approved managed secret mechanism before any activation.
6. Continue with inactive, synthetic/pinned-data tests only. The owner-local Windows Docker sandbox Verify → Start → Apply → Smoke → Rollback → Stop rehearsal remains open; CI preflight was syntax/checksum only.
7. Migration005 retention/purge remains blocked until owner approves per-class retention clock/durations, legal hold, audit retention, conflict disposition and identifier erasure/external copy rules.

## Safety

No n8n workflow or credential was changed; `bale_crm 2` remains inactive/unpublished. No live `crm_state` migration, Google Sheets/Qdrant write, webhook registration or real message send/receive occurred. CI results above used disposable synthetic services. Do not reopen green acceptance suites or alter the fixed 45-scenario register.


---

# CURRENT PHASE 1 CHECKPOINT — 2026-11-10

This checkpoint supersedes older next-action notes where they conflict. Continue **Phase 1 only**. Response Builder T-500 remains frozen; Phase 2/4 are out of scope. The finite test register remains exactly **45 scenarios: 32 PASS_CANDIDATE, 11 BLOCKED, 2 NOT RUN**. No registered status or test ID changed; do not reopen green suites.

## Completed in this continuation (source/package and disposable CI work)

1. Ran the one promised Groq smoke retest on inactive manual-only workflow `TEMP - Groq Credential Smoke Test`, execution **4856**. All eight credential/model branches returned HTTP 400 `organization_restricted`; this run does not certify those credentials healthy. Do not rerun until provider restriction changes or owner requests.
2. Drafted Migration 004 `database/migrations/004_phase1_identity_lifecycle.sql` and matching rollback. It reuses Migration 001's partial unique index for one current verified mapping and adds one open-candidate partial unique index per scoped provider participant; identity-operation audit; migrator-only provision/verify/reject/revoke/rebind; bounded read-only identity-review ID listing; and replaces `accept_inbound_message` with the same signature/result while acquiring the same participant advisory lock as identity operators before the conversation scan. The rollback restores the baseline migration-002 accept function and refuses to discard audit/lifecycle history.
3. Revoke/rebind lock and count pending events both for the current identity and for earlier pre-verification `identity_review` messages whose `identity_id` is NULL. They return `pending_work` instead of stranding those messages. Completed messages in an open frozen response-batch range remain blockers. Pending unsent outbox intents are cancelled; attempting/unknown provider outcomes block until reconciled.
4. Added rollback-only smoke fixture `database/tests/004_phase1_identity_lifecycle_smoke.sql` with 38 source-level `RAISE EXCEPTION` guards, including NULL-identity review, open-batch completion, direct unique-candidate rejection, outbound attempt/unknown blocking, and pending-intent cancellation on both revoke and rebind. Added the two-session runbook `database/tests/004_phase1_identity_lifecycle_concurrency_runbook.md` for accept-vs-rebind, idempotent provision and outbox-claim-vs-rebind races. It remains NOT EXECUTED; no test ID added.
5. Added `.github/workflows/phase1-postgres-validation.yml` for an ephemeral PostgreSQL 17.11 CI service. The successful workflow run **42832849433** on commit `ff4347a1196e782da8b0e2588e2b7d6702c05dc9` verified all four normalized UTF-8 migration checksums, applied 001→004, ran smoke 002/003/004, rolled back 004→001 and confirmed all Phase 1 schemas absent. Detailed record: `PHASE1_POSTGRES_17_CI_VALIDATION_2026-11-10.md`.
6. Live execution exposed and corrected three old-fixture mismatches: D07 replay now reuses the exact provider event timestamp; legacy smoke 002 now preserves one-verified/one-open-candidate constraints when it simulates an invalid mapping; smoke 003's identity map now uses the sender IDs 3001/3002 present in its provider payloads.
7. Updated sandbox tooling for four checksummed migrations, all rollback-only smoke fixtures and guarded reverse rollback. Local Windows PowerShell scripts and two-session concurrency runbooks have not been executed.

Migration 004 normalized SHA-256: `db7d87d53c93724dc2314b9c6bb29c8d45ef9d7af5ff4236ebb43573c5be37d7`. PostgreSQL 17.11 sequential integration validation is **PASS** in the isolated GitHub Actions service. This does not prove concurrent race safety or local PowerShell behavior.

The identity concurrency runbook's Scenario D has SQL setup for two fresh verified participants, inbound rows, processing batches, Guard-approved results and pending outbox intents created through `create_outbound_intent`. Because A/B/C/D tests intentionally commit audit/closed-identity rows, run them on a fresh disposable PostgreSQL 17 database and dispose its tmpfs/container afterward; do not bypass Migration 004's rollback audit guard.

## Next work, in order

1. **SOURCE REVIEW COMPLETE + PostgreSQL 17 SEQUENTIAL CI PASS (2026-11-10):** independently reviewed Migration 004, rollback, smoke fixture, concurrency runbook, role grants and sandbox scripts. Corrected participant-advisory serialization, completed-active-batch handling, outbox pending/ambiguous handling, duplicate verified index, rollback audit guard, rollback function restoration and checksum alignment. CI run `42832849433` passed checksum, apply 001–004, smoke 002/003/004 and reverse rollback 004→001 on PostgreSQL 17.11. Reports: `PHASE1_MIGRATION_004_SOURCE_REVIEW_2026-11-10.md` and `PHASE1_POSTGRES_17_CI_VALIDATION_2026-11-10.md`. Concurrency and local Windows PowerShell execution remain NOT RUN.
2. Verify the actual Bale bot/account identity through an owner-controlled read-only provider check. Confirm the trusted server-side Business_ID/channel-account binding. No genuine provider payload/account binding has been verified in this continuation.
3. Keep unknown participants in review-only mode. Provisioning requires an explicitly supplied canonical Customer_ID with evidence/approval; no auto-customer creation and no legacy Sheet User_ID inference.
4. Created `PHASE1_RETENTION_005_SCHEMA_AND_PURGE_DESIGN_2026-11-10.md` as an architecture draft only. It maps content-bearing columns, proposes policy/hold/purge structures, identifies conflict-disposition and uniqueness-fingerprint requirements, and flags provider-identifier erasure as a separate FK/idempotency redesign. Obtain owner-approved retention durations per class, legal-hold scopes, conflict disposition, audit retention and identifier-erasure policy before freezing Migration 005. No durations are invented; `retention_until` alone is not enforcement.
5. Run the two-session concurrency runbooks on a fresh disposable PostgreSQL 17 database: accept-vs-rebind and outbox-claim-vs-rebind in both lock orderings, plus provider update ordering. The sequential apply/smoke/rollback gate has already passed in CI; concurrency runbooks intentionally commit audit/closed-identity rows, so dispose the tmpfs container instead of running the guarded SQL rollback. The existing `crm_state` database and volume are not a test sandbox. Do not apply to it.
6. Once sandbox and identity prerequisites pass, run only the already-registered dependent D01/D06/D07, E06, F02 and G01–G03 scenarios. Do not add test IDs or rerun green suites.
7. Only after persistence/ingress acceptance should commit-before-ack, ordered provider dispatch and the outbound outbox be connected. Keep main `bale_crm 2` inactive/unpublished until release approval.

## Current safety state

No SQL migration was applied to the owner's/local databases; CI applied and rolled back the migrations only in its ephemeral PostgreSQL 17.11 service, which was then destroyed. No local database object/row or Docker volume changed; no n8n workflow or credential changed; no Sheets/Qdrant write occurred; no Bale webhook registration or real send/receive occurred. Main `bale_crm 2` remains inactive/unpublished. Bootstrap `crm_app` must not be used as the normal runtime credential.

---

> **NEXT MULTI-CHANNEL STEP — 2026-11-08:** Start with an isolated Bale POC using the old bot/account as the test target, but do not copy or reactivate the old four-node workflow and do not reuse its hard-coded token. Rotate/regenerate the bot token, keep it in n8n-managed secret storage, then build a separate inactive Bale adapter that emits the generic `crm-ingress/1.0` envelope. First inspect one redacted real update; preserve provider update/message/chat/sender IDs and bind Business_ID from trusted account configuration. No main workflow, customer Sheets, Qdrant or CRM writes. Architecture: [multi-channel ingress/egress](PHASE1_MULTI_CHANNEL_INGRESS_ARCHITECTURE_2026-11-08.md).
>
> Future adapters: Telegram after Bale contract passes; SMS after a provider is selected; Instagram after Meta professional-account/app/permission setup. All connect to the same core; no separate answer engine per platform.

> **LEGACY BALE WORKFLOW CLUE — 2026-11-08:** Old inactive `bale_crm` (4 nodes) contains GET `getUpdates` → legacy projection `User_ID` / `User_Message` / `User_Profile` → append to `Bale_CRM_Test/Sheet1`. Its separate unauthenticated `bale-crm` Webhook is disconnected; it has zero recorded executions and no event/message ID, bot-account/tenant identity or canonical Customer_ID mapping. A bot token is embedded in the URL; do not reuse this graph/token without rotation. This is a historical input-schema clue only. See [ingress audit](PHASE1_LIVE_INGRESS_DISCOVERY_AUDIT_2026-11-08.md).
>
> **Next owner decision:** Confirm whether the bot/account referenced by the legacy workflow is still the intended CRM Bale account and provide one redacted genuine update payload (or approve a precise provider schema). Then a separate inactive ingress candidate can preserve update/message ID, account identity, conversation ID and trusted tenant/customer resolution before calling the main. Do not connect the old webhook or alter either old or new main workflow.

> **LATEST VERIFIED FOLLOW-UP — 2026-11-08:** Instance-wide n8n read-only inventory returned 175 workflows and exactly two active workflows: `aliagha` and `Product Indexer`. Neither references `bale_crm 2`. `aliagha` has three Bale webhook/image-processing branches, not a CRM caller. Main `bale_crm 2` remains a 70-node inactive passthrough subworkflow; it hardcodes `A001` and performs first-match `User_ID` lookup. The only verified direct caller is an inactive manual synthetic fixture, not a live ingress. **No active CRM ingress or trusted identity source is currently established.** See [Live ingress discovery audit](PHASE1_LIVE_INGRESS_DISCOVERY_AUDIT_2026-11-08.md).
>
> **Next action:** Obtain the actual intended Bale CRM webhook/caller and a redacted provider update example or approved payload schema. Do not treat `aliagha` as CRM ingress and do not infer tenant/customer identity from a bare user/chat ID. Keep main unchanged. After identity is approved, resolve duplicate-column/consent/event contracts, then freeze DDL and least-privilege runtime role before the already-registered persistence tests.

> **CURRENT OWNER OVERRIDE — 2026-11-08:** Finish **Phase 1 only**. Phase 2 and Phase 4 are excluded; Response Builder T-500 remains frozen. Use [Spec 119 — Finite Test Closure Register](phase-specification/119_PHASE1_FINITE_TEST_CLOSURE_REGISTER_2026-11-08.md) as the fixed 45-scenario plan and [Spec 118](phase-specification/118_PHASE1_LLM_EXTRACTOR_STATE_MERGE_ACCEPTANCE_2026-11-08.md) for technical evidence. Current status remains **33 PASS_CANDIDATE / 9 BLOCKED / 3 NOT RUN**. Do not add tests or repeat green suites.
>
> **Infrastructure change:** PostgreSQL 17.11 service `crm-postgres` is healthy and n8n credential `CRM PostgreSQL - Local` passed read-only SELECT via workflow `aZzUXoe9lZBk77sQ`, execution **4664 SUCCESS**. Read-only inspection 4665 confirms `max_connections=100`, `shared_buffers=128MB`, and `crm_app` is a superuser bootstrap role. Keep the Docker volume in place; do not move it. No application schema/table/function/row or transaction acceptance has been created/run. Create a least-privilege runtime role and a separate n8n credential before any normal workflow use.
>
> **Next bounded work:** Align the coordinator inbox/batch/lease layer with a separate customer-state projection (`state_version`) and event/delta journal; never reuse conversation `row_version` as CRM `State_Version`. Then resolve the live Bale caller and trusted identity source. The main `bale_crm 2` graph still receives a passthrough envelope, hardcodes `A001`, and loads Customer_State by first-match `User_ID`; active `aliagha` is not proven to call it. Resolve duplicate-column/consent semantics and canonical event append schema before final DDL/functions and registered D01/D06/D07. G01–G03 still require explicit synthetic-write approval. Main remains unchanged/inactive. Details: [PostgreSQL runtime report](PHASE1_POSTGRES_DOCKER_RUNTIME_CONNECTION_2026-11-08.md) and [persistence boundary alignment](PHASE1_POSTGRES_PERSISTENCE_BOUNDARY_ALIGNMENT_2026-11-08.md).
---

## Latest Phase 4 retrieval hardening — embedding-profile match (2026-11-08)

Completed: the internal retrieval module now requires the exact Business_ID AND Embedding_Profile filter. The returned points are independently checked for model, task type, dimensions and profile.

- Retrieval module 83sE08vRyxU28A8n: version 89ba48b8-d9a6-4219-ab60-7431801b6639, 5 nodes, inactive.
- Query side: Gemini RETRIEVAL_QUERY, 3072. Document-side profile required: gemini-embedding-001:RETRIEVAL_DOCUMENT:3072:v1.
- Re-test A returned only A (4578/4579); B returned only B (4580/4581).
- Test A/B points were inserted (4576/4577), then deleted (4582/4583); final verifier 4584 PASS, primary collection points_count=0.
- Harness N127GsCNriyXDYkJ version deeba405-e9f3-4ba3-8e82-710eabaef225, inactive, restored to unknown synthetic tenant.
- Retrieval module remains unconnected to lifecycle parent 4WbjLyw6AWo229Ym; no parent workflow changed.
- Main indexer pZ2ToSqNSi4F1yNW remains inactive, version 86fce92a-8601-4d41-a770-99d6b72568cd.
- No real source rows; all Schema_Crosswalk Read_Allowed flags false; INTERNAL fields not approved; auth key stays deferred until productization.

Detailed report: [PHASE4_BUSINESS_KNOWLEDGE_RETRIEVAL_2026-11-08.md](PHASE4_BUSINESS_KNOWLEDGE_RETRIEVAL_2026-11-08.md).

### Next bounded engineering action
Define the privacy-approved query construction contract from a Phase 4 event without blindly forwarding customer PII, then build an isolated lifecycle integration candidate that calls the read-only retrieval module with a trusted Business_ID. Keep the existing 468-node parent unchanged until candidate acceptance. Do not run real initial load until source permissions and genuine approved Business_Profile rows exist.

---

## Latest Phase 4 result — tenant-scoped Business Knowledge retrieval (2026-11-08)

**Completed:** created internal read-only retrieval module `83sE08vRyxU28A8n` (5 nodes, inactive) using Gemini `RETRIEVAL_QUERY` at 3072 dimensions and mandatory exact Qdrant `metadata.Business_ID` filter. Output rechecks every hit's Business_ID.

- Tenant A query: one A-only hit, executions 4565/4566.
- Tenant B query: one B-only hit, executions 4567/4568.
- Unknown synthetic tenant: empty result, 4569/4570.
- Missing Business_ID: rejected before Gemini/Qdrant, 4571/4572.
- Both temporary main-collection points deleted (4573/4574); final verifier 4575 PASS, main collection healthy/empty.
- Manual harness `N127GsCNriyXDYkJ` (3 nodes) remains inactive and is restored to an unmapped synthetic query. Both new workflows are in Eren work.
- Main indexer `pZ2ToSqNSi4F1yNW` remains 11-node draft `86fce92a-8601-4d41-a770-99d6b72568cd`, inactive/unpublished; doc embedding profile is `gemini-embedding-001:RETRIEVAL_DOCUMENT:3072:v1`.
- The new retrieval module is **not yet connected** to the 468-node lifecycle parent `4WbjLyw6AWo229Ym`; no parent or live messaging workflow was changed.
- Business_Profile still has 0 real rows, all 148 Crosswalk Read_Allowed flags false, INTERNAL fields not approved for Gemini. Auth key remains deferred until productization.

Detailed evidence: [PHASE4_BUSINESS_KNOWLEDGE_RETRIEVAL_2026-11-08.md](PHASE4_BUSINESS_KNOWLEDGE_RETRIEVAL_2026-11-08.md).

### Next bounded engineering action
Define a privacy-approved query construction contract from a Phase 4 event (do not blindly forward customer PII), then build an isolated lifecycle integration candidate calling the read-only retrieval module with a trusted Business_ID. Keep the 468-node parent unchanged until that candidate passes. No real initial load until source permissions and genuine owner-approved Business_Profile rows exist.

---

## Latest Phase 4 implementation result — content-hash deduplication (2026-11-08)

**Completed:** sequential unchanged Business_Profile upserts now skip Gemini when the exact stable point already stores the same Content_Hash. Changed content still embeds and overwrites the same point ID. Delete branch is unchanged.

- Main draft `pZ2ToSqNSi4F1yNW`, version `f77c808b-604c-4b41-afa4-f4873508e172`, 11 nodes, inactive/unpublished.
- Candidate 4/4 scenarios passed (V1 insert, V1 replay skip, V2 update, V2 replay skip); candidate collection cleaned: executions 4547, 4549, 4550, 4551, 4552.
- Main regression passed: V1 upsert 4554, replay skip 4555, V2 update 4556, exact delete 4557, final empty collection verifier 4558.
- Main Qdrant collection `phase4_business_knowledge` is healthy/empty, 3072/Cosine, both keyword indexes present.
- Dedupe check is GET→IF→Gemini→PUT; sequential replay is covered, but it is not an atomic distributed lock under concurrent independent requests.
- Owner has deferred Header Auth key creation until productization. Do not request the key or make it a current dev task. Main remains inactive; unauthenticated webhook is not approved for live data/public release.
- No real Business_Profile content exists yet; all Schema_Crosswalk Read_Allowed flags remain false; INTERNAL fields remain subject to owner authorization before real Gemini processing.

Detailed evidence: [PHASE4_CONTENT_HASH_DEDUPE_CANDIDATE_2026-11-08.md](PHASE4_CONTENT_HASH_DEDUPE_CANDIDATE_2026-11-08.md).

### Next engineering action
Inspect the existing Phase 4 workflow consumers and define a read-only Business Knowledge lookup contract that always filters by Business_ID. Do not run the initial load until genuine approved Business_Profile rows and the field-permission decision exist.

---

## Latest owner decision — defer Webhook authentication until productization (2026-11-08)

The owner explicitly decided not to create the separate Phase 4 Header Auth credential or Script Property during the current development phase. Do not ask for, schedule, or spend additional development time on this key now. This supersedes earlier owner-action reminders for Header Auth in this file.

- Authentication hardening is deferred to the final productization / commercial release checklist.
- No Gemini API key or new Gemini credential is needed; the tested Gemini Account 1 is already working.
- Keep the Main Phase 4 indexer inactive unless a specifically approved controlled development test requires activation. Do not expose an unauthenticated production webhook or use it for customer/business live data.
- Continue non-blocked Phase 4 development work without making Header Auth setup a prerequisite. Revisit authenticated ingress, sender binding, and wrong/missing/correct-key tests only when the owner starts productization.
- The current webhook is still unauthenticated. This is an accepted temporary development limitation, not a security pass; never report it as secured.
- Other independent data gates remain: no real Business_Profile rows; all Schema_Crosswalk Read_Allowed flags are false; INTERNAL fields Brand_Tone and Approved_Facts_JSON have not been approved for external Gemini processing.

## Architecture baseline established — Phase 4 Business Knowledge Indexer (2026-11-08)

- Target architecture baseline is documented in `PHASE4_TARGET_ARCHITECTURE_BASELINE_V1_2026-11-08.md` (commit `e3bd5e17e54f5d2e75bf6e2393ee1388e5399b95`).
- Decision: one shared indexing processor; source authentication and server-controlled tenant binding are separate gates; source-read and external-index permissions are separate from privacy classification; initial load and live events use one normalization contract.
- Fresh live check: Main `pZ2ToSqNSi4F1yNW` remains draft `43162bdd-5dd5-438f-ace7-4feb52c78d41`, 8 nodes, inactive/unpublished. Webhook authentication is still none and normalizer still accepts body Business_ID. `bale_crm 2` remains inactive/unpublished, 70 nodes, version `1d12204a-7cb0-4a86-8ef3-930f0eda24bc`.
- No n8n workflow, credential, Apps Script project, Sheet, Qdrant collection, or live data was changed. No new logical test number was assigned.
- Continue only after the owner gates below. Remaining bounded acceptance is A1–A8 in the architecture baseline; pilot stop point is after authenticated source-to-Qdrant upsert/V2/replay/delete, reconciliation, and webhook-only cutover readiness, followed by explicit owner release approval.

---

## Latest owner gate — Phase 4 source permissions and authenticated sender (2026-11-08)

The technical path is verified with synthetic data, but do not proceed to real indexing until both data permission and source authentication are resolved.

### New audit finding — execution 4530
- Data Dictionary 276 rows; Schema_Crosswalk 148 rows.
- All 148 Crosswalk rows have Read_Allowed=False and Write_Allowed=False (110 OPEN, 38 MAPPED). MAPPED is not read permission.
- Nine Crosswalk records target Business_Profile fields; every one has Read_Allowed=False/Write_Allowed=False, including high-confidence MAPPED Business_Config_Master fields.
- Do not use Business_Config_Master or legacy Business Profile Key/Value as an alternate source until their specific Read_Allowed flags and contract are approved.
- Data Dictionary marks Public_Business_Name and Business_Category PUBLIC; Brand_Tone and Approved_Facts_JSON INTERNAL. It has no explicit Index_Allowed field. Owner must explicitly approve external Gemini processing of INTERNAL fields or narrow the index allowlist.

### Confirmed technical path
- Main synthetic webhook upsert 4518, read-back 4521, delete 4522, absence 4523 and final verifier 4524 all PASS. These were manual trigger-input tests, not authenticated external HTTP requests.
- Source audit 4529: Business_Profile=0 actual rows; Pilot_Business_Config=0 actual rows.
- Main remains inactive, Webhook authentication none.
- Apps Script in GitHub now has LockService serialization and bounded retries, but is not pasted/installed in live Apps Script. Dedicated n8n Header Auth credential is absent; do not reuse SMS.ir credential.

### Owner actions
1. Create the dedicated Header Auth credential described in PHASE4_BUSINESS_PROFILE_WEBHOOK_SETUP_2026-11-08.md; store the same locally generated key in Apps Script Script Properties; do not share it in chat.
2. Confirm whether INTERNAL profile fields may be sent to Google Gemini, or restrict the approved index projection to PUBLIC fields.
3. Add genuine owner-approved Business_Profile rows only after source permissions are confirmed.

After those owner steps: bind credential, test wrong/missing/correct key, then install onEdit trigger and run one synthetic update/delete. Main must stay inactive until all gates pass.

Detailed crosswalk evidence: PHASE4_SCHEMA_CROSSWALK_READ_PERMISSION_AUDIT_2026-11-08.md.

---

## Immediate owner prerequisite — Phase 4 release gates (2026-11-08)

Main: `pZ2ToSqNSi4F1yNW`, draft `43162bdd-5dd5-438f-ace7-4feb52c78d41`, 8 nodes, inactive/unpublished. Current Gemini credential is working.

### Confirmed technical state
- Main-path manual synthetic Upsert/Embed/Qdrant/read-back/Delete/absence test: executions 4518, 4521, 4522, 4523, 4524 — all PASS.
- Normalizer/ingress contract 4511: 16/16 PASS_CANDIDATE; current webhook auth gap reproduced.
- Isolated real Gemini Main-normalizer V1/V2/delete candidate 4514: 12/12 PASS_CANDIDATE; temporary collection cleaned.
- Source audit 4529: Business_Profile 0 actual rows; Pilot_Business_Config 0 actual rows.
- Main Webhook remains authentication=none. Only available Header Auth credential is SMS.ir; do not reuse.
- Data Dictionary: name/category PUBLIC; brand tone/approved facts INTERNAL. No explicit Index_Allowed field exists; do not send real INTERNAL values to Gemini until owner approval or approved allowlist change.
- Apps Script source is prepared in GitHub with LockService serialization and bounded transient retry, but is not installed in live Apps Script. No installable onEdit trigger is active.

### Owner actions
1. Create a new n8n Header Auth credential named `Phase4 Business Profile Webhook Auth`, header `X-Phase4-Webhook-Key`, using a fresh locally generated 32-byte random value. Follow `PHASE4_BUSINESS_PROFILE_WEBHOOK_SETUP_2026-11-08.md`; do not share the secret in chat or GitHub.
2. Paste the current `PHASE4_BUSINESS_PROFILE_SHEETS_SYNC.gs` into the canonical spreadsheet's Apps Script project and add Script Property `PHASE4_WEBHOOK_KEY` with that same secret. Do not run `phase4InstallEditTrigger()` yet.
3. Make an explicit decision whether `Brand_Tone` and `Approved_Facts_JSON` (currently INTERNAL) are approved for external Gemini embedding, or authorize using only PUBLIC fields.
4. Add genuine owner-approved Business_Profile row(s); current source has zero data rows.

### Agent action after the owner completes steps 1–3
- Discover and bind the new credential to the Main Webhook.
- Verify no key/wrong key → rejected and correct key → accepted using an external test request, with no Qdrant write.
- Only after auth passes, ask/confirm installable edit trigger readiness and test one synthetic sheet update/delete through Apps Script → authenticated webhook → Gemini → Qdrant.
- Run initial load only after genuine approved data and field permissions exist. Then remove Manual Trigger/Google Sheets read path and retain authenticated Webhook-only runtime.
- Keep Main inactive until explicit approval.

Detailed evidence: `PHASE4_BUSINESS_KNOWLEDGE_INDEXER_CHECKPOINT_2026-11-08.md`.
Source and setup: `PHASE4_BUSINESS_PROFILE_SHEETS_SYNC.gs` and `PHASE4_BUSINESS_PROFILE_WEBHOOK_SETUP_2026-11-08.md`.

---

## Current authoritative next action — Phase 4 Business_Profile source authentication (2026-11-08)

Main Phase 4 indexer:
- Workflow: `pZ2ToSqNSi4F1yNW`
- Draft version: `43162bdd-5dd5-438f-ace7-4feb52c78d41`
- Inactive/unpublished; Gemini node uses the verified credential `Google Gemini(PaLM) Api account` (`N6TCXEMwftLEQiU2`).

### Completed in latest continuation
- Execution 4518: actual main Webhook path completed synthetic Upsert, including a real 3072-dimensional Gemini embedding and successful Qdrant PUT.
- Execution 4521: exact point read-back passed; vector, identity, metadata indexes, allowlisted fields and privacy exclusion verified.
- Execution 4522: exact delete through main Webhook completed.
- Execution 4523: read-back confirmed point absent and collection points_count=0.
- Execution 4524: original read-only collection verifier passed; collection green, Cosine/3072, both keyword indexes present, zero points.
- Diagnostic verifier `vlrh33QdJFwAWatZ` restored to original 3-node read-only graph.
- Separate isolated Gemini/Qdrant V1/V2/delete candidate 4514 passed 12/12 assertions and cleaned its test collection.

### Owner action now required
The agent connection can list and bind credentials, but cannot create a new credential. The only current Header Auth credential is for SMS.ir and must not be reused.

1. Generate a fresh 32-byte random secret locally using the PowerShell command in `PHASE4_BUSINESS_PROFILE_WEBHOOK_SETUP_2026-11-08.md`.
2. In n8n Credentials, create a new **Header Auth** credential named `Phase4 Business Profile Webhook Auth`, header `X-Phase4-Webhook-Key`, value equal to the locally generated secret.
3. Add the source file `PHASE4_BUSINESS_PROFILE_SHEETS_SYNC.gs` to the canonical spreadsheet's Apps Script project and set Script Property `PHASE4_WEBHOOK_KEY` to the same secret. Do not paste the secret into chat or GitHub.
4. Tell the agent only that the credential and Script Property are ready. Do **not** run `phase4InstallEditTrigger()` yet; first the agent must bind the credential and test the n8n authentication gate.

### After owner setup
- Bind the newly created credential to the main Webhook with built-in Header Auth.
- Verify missing/wrong key is rejected and correct key is accepted without touching Qdrant.
- Only then install the Apps Script edit trigger and test one synthetic Business_Profile row edit and clear-fields delete. Do not physically delete a row before its Qdrant point is removed.
- Business_Profile still has 0 data rows; do not run initial load until genuine owner-approved content exists.
- After initial-load acceptance, remove Manual Trigger + Google Sheets read nodes, retaining only authenticated Webhook updates.
- Keep main indexer inactive until the authentication and source-trigger tests pass. No SMS or outbound messaging is part of this work.

Detailed evidence: `PHASE4_BUSINESS_KNOWLEDGE_INDEXER_CHECKPOINT_2026-11-08.md`.
Setup/script: `PHASE4_BUSINESS_PROFILE_WEBHOOK_SETUP_2026-11-08.md` and `PHASE4_BUSINESS_PROFILE_SHEETS_SYNC.gs`.

---

## Latest authoritative Phase 4 checkpoint — 2026-11-08

Main workflow pZ2ToSqNSi4F1yNW remains inactive/unpublished, 8 nodes, version 43162bdd-5dd5-438f-ace7-4feb52c78d41. Its current Gemini credential is Google Gemini(PaLM) Api account, ID N6TCXEMwftLEQiU2.

Execution 4506 proved that this current credential reaches gemini-embedding-001 and returns a finite 3072-dimensional embedding in about 1.03 seconds.

Credential 2, Google Gemini(PaLM) Api account 2 (CJxqK8Kdslncck9A), was retested in execution 4510 and returns SERVICE_DISABLED for Google Cloud project 118658555246. This is optional repair if the second credential is retained as backup; it is not a VPN problem and does not block the currently configured Main credential.

Phase 4 normalizer + ingress trust contract execution 4511: 16/16 PASS_CANDIDATE. It confirms the four-field allowlist, stable point identity, content hash changes, safe delete routing, source-tab checks and fail-closed data checks. It also reproduces the live security gap: webhook authentication is none and the current normalizer accepts a body-supplied Business_ID. The intended server-bound tenant policy separately rejects missing authentication and Business_ID spoofing, but it is not installed in Main.

Phase 4 exact Main normalizer + real Gemini + Qdrant V1/V2/delete candidate execution 4514: 12/12 PASS_CANDIDATE. Two real finite 3072-dimensional embeddings; stable point ID across V1/V2; new content hash persisted; exact read-back; delete uses same point ID; delete read-back returns zero. All writes used only a temporary synthetic collection.

Execution 4515 verified the leftover failed-attempt collection had zero points; execution 4516 deleted that exact empty collection. Final GET-only Qdrant audit 4517 confirms Qdrant 1.18.2, products=20, services=50 and only the original Phase 4 collections remain.

Real release blockers are now source content and ingress security: Business_Profile has 0 data rows, Pilot_Business_Config has 0 rows, and the live webhook has authentication none. The production phase4_business_knowledge collection remains empty (last accepted empty-state audit 4499).

Keep Phase 4 Main inactive. Next steps: obtain genuine owner-approved Business_Profile content; implement authenticated header/HMAC source-to-webhook binding with server-trusted Business_ID; verify the Google Sheets on-edit sender; then run real initial load and update/delete read-back. Do not use customer or purchase rows as substitute knowledge.

Reports: PHASE4_REAL_GEMINI_QDRANT_CANDIDATE_2026-11-08.md and PHASE4_GEMINI_CREDENTIAL_2_SMOKE_TEST_2026-11-08.md.
Workflow bundle: workflow-backups/2026-11-08/phase4-gemini-qdrant-normalizer-candidates.json (6 workflows / 40 nodes).

---

## Latest T-491/T-492/T-493 checkpoint — both Product and Service Gemini/Qdrant candidates pass (2026-11-08)

- Product candidate Execution 4491: **10/10 PASS_CANDIDATE**, 20 actual Product Sheet rows + one synthetic B tenant duplicate, 21 real Gemini 3072-dim embeddings, Qdrant exact filter matrix 5/5, upsert replay count unchanged at 21, tenant-scoped delete passed.
- Service source audit Execution 4503: 50 rows; explicit Specification column; heterogeneous exact values (5W30, 10W40, Ah ratings, brake positions, استاندارد, blanks).
- Service candidate Execution 4504: **10/10 PASS_CANDIDATE**, 50 actual Service rows + one synthetic B tenant duplicate, 51 real Gemini 3072-dim embeddings, Qdrant exact filter matrix 5/5, upsert replay count unchanged at 51, tenant-scoped delete passed.
- Post-test Qdrant GET-only audit Execution 4505 confirms original products=20 and services=50, both green but still with empty payload schema/no Business_ID index. Phase 4 collections are present and untouched.
- Temporary Product/Service candidate collections were deleted; no existing Qdrant point, sheet cell, CRM record, Customer_State row or real customer message path was modified.
- T-491: **PARTIAL / RELEASE OPEN**. Both isolated domains pass, but live authenticated Apps Script/Webhook tenant source and active Indexer integration remain open.
- T-492: **PARTIAL CANDIDATE / RELEASE FAIL**. Product 4491 and Service 4504 pass independently; Main Query Builder and active Indexer integration still unchanged.
- T-493: **FAIL for 8 tested Groq credentials / partial pool coverage**. Six role credentials plus grok n1/n2 all returned `Organization has been restricted` on GPT-OSS-20B/120B. Remaining grok n3–n14 untested. This is not a DNS/timeout/429 symptom; escalate through Groq Console/Support rather than switching VPN for this exact error.
- Reports:
  - `T491_T492_PRODUCT_INDEX_PROJECTION_CANDIDATE_RESULTS_2026-11-07.md`
  - `T492_SERVICE_INDEXER_GEMINI_QDRANT_CANDIDATE_2026-11-08.md`
  - `GROQ_CREDENTIAL_ORGANIZATION_RESTRICTION_SMOKE_TEST_2026-11-08.md`
- Workflow backups:
  - `workflow-backups/2026-11-08/t491-t492-gemini-qdrant-and-groq-smoke-candidates.json` (6 workflows / 62 nodes).
  - `workflow-backups/2026-11-08/t491-t492-service-gemini-qdrant-candidate.json` (2 workflows / 27 nodes).
- Live state unchanged: Product Indexer active on `9c2e7a59-cdc4-4436-a174-5b5c33d69055`; Main `bale_crm 2` inactive on `1d12204a-7cb0-4a86-8ef3-930f0eda24bc`. New candidates remain inactive.

### Next actions

1. Qualify the live Apps Script → Product Ingestion Webhook trust/auth boundary. The archived Apps Script version showed no Business_ID/custom auth header; live Apps Script editor state remains unverified.
2. Build an authenticated, isolated copy of the actual Product/Service Indexer graphs and validate tenant scoping before any active workflow or production collection change.
3. Integrate deterministic exact Specification extraction from the actual Main Product/Service Query Builder output and run a full isolated Main regression.
4. Resolve the Groq organization restriction through Groq Console/Support; after that, retest affected and remaining credentials.
5. Keep the finite test program ending at T-499; no new logical test numbers.

---

## Latest T-491/T-492/T-493 checkpoint — actual Gemini/Qdrant candidate and Groq restriction results (2026-11-08)

- Actual Product Indexer-compatible candidate: workflow `CuCAeG5EzjEAeI50`, execution **4491**, 23 nodes, inactive/manual-only.
- Execution 4491: **10/10 PASS_CANDIDATE**. Twenty actual Product source rows plus one synthetic second-tenant duplicate, 21 real Gemini embeddings (3072 dimensions), tenant keyword index (`is_tenant=true`), exact-grade keyword index, 21 tenant UUIDv5 point IDs, upsert replay with point count unchanged at 21, exact 5W30/5W40/10W40 and no-match 0W20 matrix 5/5, same ID isolated across tenants, tenant scroll and scoped delete validated.
- The exact candidate collection was deleted by the same execution. Two empty leftovers from failed pre-fix collection-setup attempts were separately audited (4492) and removed (4493).
- Post-run read-only Qdrant audit 4502 confirms original `products` remains 20 points and `services` remains 50 points. Both remain green but have empty payload schema and no Business_ID index. Four Phase 4 collections are present and were not touched.
- This proves real Gemini embedding + isolated Qdrant projection/upsert/filter behavior; it does NOT prove live Product Ingestion Webhook auth or modify the active Indexer/Main. T-491 remains PARTIAL / RELEASE OPEN; T-492 remains PARTIAL CANDIDATE / RELEASE FAIL.
- Groq smoke test (workflow `lTrzpy8mTuNLvcxP`): execution 4497 tested six role credentials; execution 4498 tested spare keys grok n1/n2. **All 8/8 tested credentials** returned `Organization has been restricted` across GPT-OSS-20B and GPT-OSS-120B. This is a provider organization restriction response, not a DNS/timeout/429 signal; changing VPN is not the supported remedy. Remaining grok n3–n14 are untested. T-493 remains OPEN/FAIL for the tested credentials.
- Full reports: `T491_T492_PRODUCT_INDEX_PROJECTION_CANDIDATE_RESULTS_2026-11-07.md` and `GROQ_CREDENTIAL_ORGANIZATION_RESTRICTION_SMOKE_TEST_2026-11-08.md`.
- Additional workflow backup: `workflow-backups/2026-11-08/t491-t492-gemini-qdrant-and-groq-smoke-candidates.json` (6 workflows / 62 nodes).
- Live state unchanged: Product Indexer active on version `9c2e7a59-cdc4-4436-a174-5b5c33d69055`; `bale_crm 2` inactive on version `1d12204a-7cb0-4a86-8ef3-930f0eda24bc`. All new candidates and smoke-test workflows are inactive.

### Next actions

1. Resolve the trusted source/auth boundary for the real Product Ingestion Webhook; archived Apps Script text showed no Business_ID or custom auth header, but live Apps Script was not inspected.
2. Build the authenticated Product Indexer integration candidate and then the matching Service path; do not patch active workflows/collections before acceptance.
3. Fix and regress the Main Product/Service exact-specification filter in an isolated Main copy.
4. Have the Groq organization restriction reviewed through Groq Console/Support; afterwards test the remaining credential pool and rerun T-493.
5. Continue the finite coordinator program to T-499. Do not add new logical test numbers.

---

## Owner priority update — Phase 4 Business Knowledge Indexer (2026-11-08)

The owner has explicitly re-prioritized current work to **Phase 4 only**. The older T-491/T-492 Product Indexer integration task remains recorded below but is deferred; do not edit Product Indexer, Product/Service collections, Phase 1 or Main while this Phase 4 priority is active.

### Phase 4 status — embedding access verified; VPN change not currently needed

- Main Phase 4 workflow: pZ2ToSqNSi4F1yNW — Phase 4 Business Knowledge Indexer (Initial Load + Live Webhook); current version 43162bdd-5dd5-438f-ace7-4feb52c78d41; inactive/unpublished.
- Gemini Account 1 (credential N6TCXEMwftLEQiU2) passed a live provider request in execution 4507. The returned embedding.values array had 3072 finite values, matching the Qdrant vector size. No Sheets/Qdrant write occurred.
- Gemini Account 2 (credential CJxqK8Kdslncck9A) failed the fresh probe 4508 with HTTP 403; EmbedContent requests are blocked. The main indexer had used Account 2, so its node was switched to the tested Account 1 credential and read-back confirmed.
- Do not change VPN now. The current route with Account 1 works. This probe does not establish that VPN caused the earlier location restriction. Account 2 has a separate API/project-side block.
- Business_Profile currently has 0 data rows. Do not run initial load until genuine owner-approved business facts exist in that canonical tab.
- Next Phase 4 work: secure the Webhook with authenticated header/HMAC validation; connect and prove the Google Sheets change-trigger source; run one synthetic end-to-end upsert/read-back/cleanup; then perform initial load only after approved rows exist.
- Keep the main workflow inactive until the data, auth and source-trigger gates pass.
- Detailed evidence and execution IDs: PHASE4_BUSINESS_KNOWLEDGE_INDEXER_CHECKPOINT_2026-11-08.md.
---

## Latest T-491/T-492 checkpoint — Product projection candidate 20/20 (2026-11-07)

- Qdrant 1.18.2 verified. Live `products` remains 20 points and `services` 50 points; both original payload schemas are still empty (GET audit 4435 and post-cleanup 4442).
- Combined synthetic tenant/exact Qdrant candidate 4437: 12/12 PASS_CANDIDATE; independent persisted-index readback 4438: 4/4 PASS; temporary collections deleted 4439.
- Product source-shaped index projection candidate 4440: **20/20 PASS_CANDIDATE**. Used all 20 read-only audited Product source rows plus controlled synthetic cases. Verified A001 trusted tenant, UUIDv5 point IDs, explicit-vs-derived attribute priority, Persian/hyphen normalization, exact 5W30/5W40/10W40, no-match 0W20, unknown/ambiguous exclusion, same Product_ID across tenants, and full A001 scroll isolation.
- Projection collection deleted 4441. Post-cleanup read-back 4442 confirms only original collections remain and counts are unchanged.
- Candidate workflow backup files:
  - `workflow-backups/2026-11-07/t491-t492-qdrant-candidates-and-cleanup.json` (4 workflows / 30 nodes).
  - `workflow-backups/2026-11-07/t491-t492-product-projection-candidate-and-cleanup.json` (2 workflows / 18 nodes).
- Detailed report: `T491_T492_PRODUCT_INDEX_PROJECTION_CANDIDATE_RESULTS_2026-11-07.md`.
- Test plan: `CONVERSATION_COORDINATOR_TEST_PLAN_T478_T499_2026-11-06.md`; combined schema contract: `T491_T492_QDRANT_TENANT_EXACT_ATTRIBUTE_CONTRACT_2026-11-07.md`.

### Gate status — do not overstate
- T-491: **PARTIAL / RELEASE OPEN**. Qdrant tenant index + UUID + exact-filter behavior passed in temporary collections. Still open: live trusted Business_ID source at Product Indexer webhook, real graph integration, tenant-scoped update/delete, duplicate upsert idempotency and concurrent write ordering.
- T-492: **PARTIAL CANDIDATE / RELEASE FAIL**. Projection/search candidate 20/20 passed. Active Product Indexer and Main Query Builder were not modified; Main execution 4412 still omits specification from Product filters, and active Product Indexer still lacks the Product exact-attribute projection/filter.
- `Product Indexer` remains active on unchanged version `9c2e7a59-cdc4-4436-a174-5b5c33d69055`; `bale_crm 2` remains inactive on unchanged version `1d12204a-7cb0-4a86-8ef3-930f0eda24bc`.
- All six T-491/T-492 diagnostic/candidate/cleanup workflows are inactive/unpublished.
- No source Sheet cells, existing Qdrant points/collections, CRM rows, Customer_State, or real customer message paths were modified.

## Next action — actual Product Indexer integration candidate

1. Resolve and prove the trusted tenant source for the active Product Ingestion Webhook. Never accept Business_ID from a request body, customer text or LLM output. The existing Main execution shows trusted A001 in Identify Business, but the active standalone Product Indexer webhook's caller/auth boundary is still unmapped.
2. Build an isolated copy of the real Product Indexer ingestion/search graph. Replace its Qdrant target with a new temporary collection, wire the configurable technical-attribute projection into the real loader → embedding → upsert path, and retain exact tenant filters in search.
3. Extend the same tenant + normalized attribute projection to the Service route while preserving Service's explicit Specification field.
4. Add actual boundary tests for missing/spoofed tenant, tenant-scoped update/delete, duplicate upsert idempotency, replay/reindex and concurrent write ordering.
5. Integrate deterministic exact-attribute normalization with the real Main Product/Service Query Builder outputs and run isolated end-to-end Main regression.
6. Do not modify current `products`/`services`, the active Product Indexer, or `bale_crm 2` until the integrated candidate is accepted and rollback is defined. Final project test remains T-499; do not create new logical test numbers.

---

## Latest T-492 source-data finding — Product sheet has no Specification column (2026-11-07)

- Executions 4433/4434 read all 20 rows from `Bale_CRM_Test` → `product` with existing Google Sheets OAuth; no write.
- Actual columns: Product_ID, Name, Category, Price, Inventory, Brand, Car, Description. No Specification/Grade/Viscosity column.
- Deterministic Name/Description audit: 9 oil products all have one exact grade (3×5W30, 5×10W40, 1×5W40); 11 other products have no viscosity grade (filters, batteries, brake pads), as expected.
- Recommended data contract: derive a generic configurable `technical_attributes` object at index time, e.g. `viscosity_grade`, with source provenance; use explicit source field when one exists. Unknown/ambiguous values fail closed. Keep tenant Business_ID in the same Qdrant payload/identity redesign for T-491.
- Do not add a sheet column or reindex now. First build an isolated candidate that combines T-491 tenant-safe identity/payload and T-492 derived exact attributes, then test before any active Indexer/Main changes.
- T-492 remains FAIL as release gate; read-only Product/Service candidate paths pass; active Product Indexer and Main remain unchanged/inactive. Final release test remains T-499.

## Actual Product source-tab audit — executions 4433–4434 (2026-11-07)

### Execution 4433 — Product schema audit
- Inactive 3-node workflow: `CRM T-492 Product Sheet Schema Audit — Read Only` (`4IuVHs0qIaiL3C0U`).
- Reused the existing `Google Sheets account` OAuth credential, workbook `Bale_CRM_Test`, tab `product`.
- Read succeeded in 2.281s; no write operation.
- Tab has 20 rows (n8n includes `row_number`) and exactly these business-data columns:
  `Product_ID, Name, Category, Price, Inventory, Brand, Car, Description`.
- No explicit `Specification`, `Grade`, `Viscosity`, or technical-spec field exists in the current source sheet.

### Execution 4434 — full 20-row technical-grade classification
- Read succeeded in 1.849s, 20 rows, then deterministic extraction ran over every product Name and Description.
- Grade distribution:
  - 5W30: 3 products.
  - 10W40: 5 products.
  - 5W40: 1 product.
  - No viscosity grade found: 11 products.
- The 9 viscosity-grade records are the oil-motor products; the other 11 records are filters, batteries and brake pads where viscosity grade is not applicable.
- Each of the 9 oil products has exactly one normalized grade found in Name and/or Description; no conflicting-grade oil row was seen in this dataset.
- No price/inventory/customer PII was included in the audit output. Read-only only.

### Data-model conclusion for T-492
- Adding `filters.specification` alone cannot work for Product because the source sheet has no structured Specification column and the active Product Indexer ingestion payload does not currently create a structured exact-spec field.
- For this current dataset, a deterministic index-time derived attribute can be safely populated from Name/Description:
  `technical_attributes.viscosity_grade = 5W30 | 5W40 | 10W40`.
- This should be generic/configurable, not a hard-coded oil-only field for every business: Business_Config_Master should define the attribute key, applicable product categories, source fields, extraction/normalization rule, and fail-closed behavior. For domains with a real source column, explicit source value should take precedence over derived text.
- Recommended Qdrant payload projection for candidate work:
  - preserve source fields and values unchanged;
  - add normalized exact attributes and provenance (which source fields supported extraction);
  - represent `unknown` and `ambiguous` separately; neither qualifies as an exact match;
  - add Business_ID tenant boundary as required by separate T-491 fix.
- Avoid adding a new Product sheet column or performing a reindex until the combined T-491 tenant-safe identity/payload contract is agreed and tested in an isolated candidate.
- Product source schema audit candidate remains inactive; no source cells or Qdrant points changed.


## Latest T-492 evidence — complete Product subset census and 5/5 exact-grade matrix (2026-11-07)

- Product live-search candidate runs 4426/4429 passed against Gemini embedding + actual Qdrant; 5W30 returns only Product_ID 1001 and 1006 after deterministic post-filter.
- Service live-search candidate 4430 passed; Qdrant exact metadata.Specification filter returns only Service_ID 2001 for 5W30. One isolated 4428 attempt received Gemini 400 location unsupported, but subsequent 4429 and 4430 embedding calls succeeded.
- Product full-scroll census 4431: all 4 matching Peugeot 206 motor-oil records returned; no next page. Grade mix is 2×5W30 (1001,1006), 1×5W40 (1005), 1×10W40 (1004).
- Live-Qdrant grade regression 4432: 5/5 PASS_CANDIDATE for 5W30, 5W40, 10W40, explicit 5W30+5W40 comparison and no-match 0W20.
- All eight relevant workflows confirmed inactive/unpublished, including Main, three lookup children and four isolated candidates. Main 70-node version unchanged.
- T-492 remains FAIL as a release gate: active Product Indexer/Main not modified; Product uses Name/Description-derived post-filter and needs a stable product exact-spec field/extractor plus broader collection/business recall validation. Next inspect actual Product Sheet headers/field contract before deciding structured Specification field vs configurable extractor. Do not reindex or edit active nodes before this choice and tenant-safety review.
- T-491 tenant isolation remains independent/unresolved; final finish line T-499.

## Product collection census and exact-grade live Qdrant matrix — executions 4431–4432 (2026-11-07)

### Execution 4431 — full scroll census for Peugeot 206 motor oil
- Workflow: `CRM T-492 Product Grade Census — Qdrant Read Only` (`BorpF12MRt52iUi6`), 4 nodes, manual-only, inactive.
- Qdrant `points/scroll` with exact payload filter `metadata.Car=پژو 206` + `metadata.Category=روغن موتور`, limit 200, `with_payload=true`, `with_vector=false`.
- Execution SUCCESS; returned all 4 records and `next_page_offset=null`, so the filtered census is complete.
- Records:
  - Product_ID 1001 — 5W30, توتال.
  - Product_ID 1006 — 5W30, الف.
  - Product_ID 1005 — 5W40, کاسترول.
  - Product_ID 1004 — 10W40, کاسترول.
- Grade distribution: 5W30 = 2; 5W40 = 1; 10W40 = 1; no missing/ambiguous grade in this four-record slice.
- This confirms that the Product candidate's limit 50 broad retrieval covered the entire current Peugeot 206 motor-oil subset (4/4). It does not prove the same for every car/business or larger collections.

### Execution 4432 — live Qdrant census grade regression
- Same inactive 4-node census workflow, expanded with five deterministic assertions over the actual scroll result.
- Execution SUCCESS, **5/5 PASS_CANDIDATE**:
  1. exact 5W30 → IDs 1001 and 1006;
  2. exact 5W40 → ID 1005;
  3. exact 10W40 → ID 1004;
  4. explicit 5W30 + 5W40 comparison → IDs 1001, 1005 and 1006;
  5. exact 0W20 → empty result, with no semantic fallback.
- This is a live-Qdrant read-only candidate regression, not a Sheet/Indexer update.

### All relevant workflow states rechecked
At the end of 4432, all eight relevant workflows were read individually; every one was `active=false` and `activeVersionId=null`:
- `bale_crm 2` — 70 nodes, unchanged version `1d12204a-7cb0-4a86-8ef3-930f0eda24bc`.
- Product Lookup, Service Lookup, CRM Lookup — all inactive.
- Contract candidate (`EfGsj16PbKy3dTPX`), Product search candidate (`IrzZTVpsncdMiv2t`), Service search candidate (`13jmQ3UgtImmlCK0`), and Product census candidate (`BorpF12MRt52iUi6`) — all inactive.

### Current T-492 assessment
- Deterministic exact-spec contract: 16/16 PASS_CANDIDATE (4421).
- Product real Qdrant search + exact post-filter: 4426 and 4429 PASS_CANDIDATE (two exact results, two wrong-grade exclusions).
- Service real Qdrant exact Specification filter: 4430 PASS_CANDIDATE (only Service_ID 2001).
- Complete Product subset census and actual-data grade matrix: 4431 complete; 4432 5/5 PASS_CANDIDATE.
- The transient Google Gemini 400 location response in 4428 was followed by successful Product embedding in 4429 and Service embedding in 4430; it is not currently classified as a persistent VPN/location outage.
- **T-492 remains FAIL as a release gate** because active Product Indexer/Main were not modified and no integrated candidate with the real Query Builder nodes has been regression-tested end-to-end. Current Product exact filtering infers the grade from Name/Description after top-50 semantic retrieval; the current filtered subset is completely covered, but scale/general-business recall is still open.
- Before reindex/production integration, inspect the actual Product Sheet column contract and choose a stable normalized technical-spec field or a configurable domain-specific extractor. Keep unknown/multiple contradictory specifications fail-closed.
- All work was read-only with respect to business data: no Sheets writes, Qdrant upserts, indexing runs, CRM writes, customer message sends, or real inbound events.
- Finish line remains T-499; no additional test numbers were introduced.


## Latest T-492 candidate status — Product and Service real-Qdrant searches passed in read-only candidates (2026-11-07)

- Product candidate `IrzZTVpsncdMiv2t`: 4426 and 4429 passed. It mirrored actual Main 4412 Product Query Builder output, restored omitted 5W30 Specification filter, called Gemini embedding, queried real Qdrant, and exact post-filter kept only 1001/1006 (5W30), excluding 1005/1004 (5W40/10W40).
- Service candidate `13jmQ3UgtImmlCK0`: 4430 passed. It mirrored actual Service Query Builder output, restored Specification=5W30, queried real Qdrant with exact `metadata.Specification` filter, and returned only 2001. 4428 had a one-off Google 400 location error before later Product 4429 and Service 4430 succeeded.
- Contract candidate remains 16/16 PASS_CANDIDATE (4421).
- All seven relevant workflows (Main, Product/Service/CRM lookup, contract candidate, Product candidate, Service candidate) were read back inactive/unpublished.
- Important remaining: active Product Indexer/Main have not been modified. T-492 remains FAIL pending isolated copy integrated with production-like query and retrieval nodes, large-collection top-K/recall validation, and regression. Product exact attribute currently inferred from Name/Description; structured metadata + possible reindex remains a design option.
- Next: build isolated integrated Query Builder → normalization → Product/Service search workflow(s), verify strict exact/explicit multi-grade/no-spec/unknown behavior and candidate recall on a representative sample. Keep active Product Indexer/Main unchanged until acceptance. T-491 tenant isolation is separate; finish remains T-499.

## T-492 real Product/Service read-only candidate integration — executions 4426–4430 (2026-11-07)

### Product candidate — workflow `IrzZTVpsncdMiv2t`
- Five-node manual-only candidate; inactive/unpublished; existing Google Gemini API credential attached to the embedding node.
- Its input fixture mirrors the actual Product Query Builder output observed in Main 4412: query text includes 5W30, while model-produced filters contain only Category + Car and omit specification.
- Deterministic normalizer extracted `5W30` from the query and added `filters.specification=5W30`; candidate backend plan is broad semantic Qdrant retrieval followed by exact deterministic post-filter.
- Execution 4426 SUCCESS:
  - Gemini embedding created (3072 dimensions; this particular call was unusually slow at 56.783s).
  - Qdrant Product collection returned 4 raw candidates: 1001/1006 (5W30), 1005 (5W40), 1004 (10W40).
  - Post-filter kept only 1001 and 1006; excluded 1005 as specification_mismatch (5W40) and 1004 as specification_mismatch (10W40).
- Product execution 4429 was a second independent control after a transient Google location error in Service execution 4428: Gemini embedding succeeded in 1.475s, Qdrant returned 4 candidates, post-filter again returned only IDs 1001/1006 and excluded 1005/1004.
- Candidate used live Gemini embedding and read-only Qdrant Product search against the existing collection. It did not write/reindex any point.

### Service candidate — workflow `13jmQ3UgtImmlCK0`
- Five-node manual-only candidate; inactive/unpublished; existing Google Gemini API credential attached to its embedding node.
- Its input fixture mirrors actual Service Query Builder output observed in Main 4412: query text includes 5W30, while model-produced filters contain Category + Car + Related_Product and omit Specification.
- Deterministic normalizer extracted `5W30` and added `filters.specification=5W30`; Qdrant filter uses exact `metadata.Specification = 5W30`.
- Execution 4428 initially failed before Qdrant with HTTP 400 / `FAILED_PRECONDITION` / `User location is not supported for the API use.` from Gemini embedding.
- A nearby Product control (4429) succeeded with the same Gemini credential/endpoint, and Service rerun 4430 also succeeded. Therefore 4428 is logged as a transient/non-deterministic Google API location response, not proof that the new VPN route is persistently unsupported.
- Execution 4430 SUCCESS:
  - Gemini embedding dimension 3072, 1.030s.
  - Qdrant Service collection exact filter returned only Service_ID 2001, Specification 5W30; Service_ID 2002 (10W40) was excluded.
  - Post-verifier confirmed one exact result, 30-minute duration and available status.
- Candidate used live Gemini embedding and read-only Qdrant Service search. It did not write/reindex any point.

### Exact workflow state read-back after tests
All seven relevant workflows were read individually; each is `active=false` and `activeVersionId=null`:
- Main `bale_crm 2` (`5JoiNHqrA5YFLnYS`), 70 nodes, version `1d12204a-7cb0-4a86-8ef3-930f0eda24bc`.
- Product Lookup (`Sos2bwKzNFh1Bnoq`), 4 nodes.
- Service Lookup (`gONgzHHGqdCHDDge`), 4 nodes.
- CRM Lookup (`gYngKOS3UiiGj9l2`), 4 nodes.
- Synthetic contract candidate (`EfGsj16PbKy3dTPX`), 2 nodes.
- Product Qdrant read candidate (`IrzZTVpsncdMiv2t`), 5 nodes.
- Service Qdrant read candidate (`13jmQ3UgtImmlCK0`), 5 nodes.

### T-492 status and limitations
- Synthetic exact-spec contract remains 16/16 PASS_CANDIDATE (Execution 4421).
- Product real-Qdrant read + deterministic post-filter: PASS_CANDIDATE (4426 and 4429).
- Service real-Qdrant exact Specification filter and verifier: PASS_CANDIDATE (4430; 4418 prior direct positive test).
- This is not yet an operational code fix. Active Product Indexer and Main were not modified. T-492 remains FAIL pending controlled integration into an isolated copy of the real query and retrieval paths plus regression.
- Product's current collection has no structured Specification metadata; the candidate infers grade from Name/Description after a broad top-50 Qdrant search. This worked on current data but large-collection recall and records ranked below top-50 remain open. Before release, consider a configured structured product attribute + reindex strategy, preserving source provenance and safe no-spec semantic retrieval.
- The candidate query-builder outputs are deterministic fixtures shaped from the real Main 4412 model outputs, not new LLM inference calls. Real Gemini embedding and Qdrant search were executed.
- No Google Sheets write, CRM write, Qdrant upsert, indexing operation, outbound send, or customer event processing occurred.
- Main and all three lookup children remain inactive. Final test remains T-499; no test number was added.


## T-492 Product exact-spec query candidate passed against live Qdrant — Service counterpart next (2026-11-07)

- Candidate `IrzZTVpsncdMiv2t`, execution 4425, SUCCESS across all 5 nodes.
- It replayed the actual Product Query Builder output shape from Main 4412 (the query requested 5W30, but model filters omitted Specification), added `filters.specification=5W30` deterministically, called Gemini embedding, read 4 actual Qdrant product points, and post-filtered to only exact IDs 1001 and 1006. It excluded 1005 (5W40) and 1004 (10W40).
- Gemini embedding succeeded at 64.7s on retry; prior 4424 failed only due to transient DNS. Candidate remains inactive and performed no writes.
- Next: build/test the analogous Service candidate against actual `services` Qdrant collection using actual Service Query Builder output shape. Then review a combined isolated Query Builder → Product/Service Lookup candidate. Do not modify active Product Indexer or Main yet.
- T-492 remains open pending the Service counterpart and controlled promotion/real Main regression; T-491 is still separate. Final test remains T-499.

## Product Query Builder omission repair + actual Qdrant read — Execution 4425 (2026-11-07)

- Updated read-only candidate `IrzZTVpsncdMiv2t` so the preparation node now starts with the exact Product Query Builder output shape captured in actual Main execution 4412:
  - query: `price and inventory of 5W30 motor oil for Peugeot 206`
  - model filters: category + car only; no specification.
- Deterministic normalizer extracted `5W30` from the query and added `filters.specification=5W30`, preserving the original model filters separately and selecting `qdrant_broad_search_then_exact_post_filter`.
- Execution 4424 proved the normalizer successfully produced the correct specification filter, but Gemini embedding hit a transient DNS failure.
- Execution 4425 retry: full 5-node candidate SUCCESS:
  - Normalizer: PASS; `filters.specification=5W30`.
  - Gemini embedding: PASS, 3072 dimensions, 64.713s.
  - Qdrant Product search: PASS, 1.047s, four live Product points returned (1001, 1006, 1005, 1004).
  - Exact post-filter: PASS, 96ms.
- Final exact set: 1001 and 1006 (both 5W30).
- Excluded: 1005 as 5W40 specification_mismatch; 1004 as 10W40 specification_mismatch.
- No external writes, index/upsert, Sheets, CRM, sender or Main invocation. Candidate stays inactive.
- This is strong actual-data candidate proof for Product query normalization + Qdrant search + deterministic post-filter. It does not change active Product Indexer or Main; T-492 remains open pending isolated Service integration and promotion/regression review.

## Latest T-492 progress — actual Product Qdrant read-only candidate PASS; full integration next — 2026-11-07

- Actual Qdrant search candidate `IrzZTVpsncdMiv2t`, execution 4423, completed SUCCESS. Gemini embedding (3072 dimensions) + Qdrant read-only search returned 4 existing product points; deterministic post-filter retained exact 5W30 IDs 1006 and 1001 and excluded 5W40 ID 1005 and 10W40 ID 1004.
- 4422 had a single transient DNS error to Gemini; retry 4423 passed. Do not label a credential failure based on that transient.
- Service path exact filter works in direct execution 4418 when specification is supplied.
- Query Builder omission remains: both Product and Service builders omit specification from filters even though query text contains 5W30. Contract candidate 4421 passed 16/16 on deterministic normalization and fail-closed conflict handling.
- Next: build isolated Query Builder → Product/Service Lookup integration candidate with deterministic exact-attribute normalization. Do not patch active Product Indexer or Main until this candidate passes.
- T-492 remains open for active-path integration; T-491 Business_ID isolation remains a separate blocker. Main stays inactive; final test is T-499.

## Actual Qdrant read-only Product candidate — Execution 4423 (2026-11-07)

- Candidate workflow: `CRM T-492 Product Search + Exact Spec Filter — Read Only Candidate` (`IrzZTVpsncdMiv2t`), 5 nodes, manual-only, inactive/unpublished.
- Execution 4422 first attempt failed only at Gemini embedding with a DNS resolution error. No Qdrant request was made in that attempt.
- Execution 4423 retry completed SUCCESS across all five nodes:
  - Prepare Exact Product Query: SUCCESS.
  - Gemini embedding: SUCCESS, 3.629s, 3072-dimensional vector.
  - Qdrant Search against the existing `products` collection: SUCCESS, 398ms; returned four points.
  - Exact-spec post-filter: SUCCESS, 38ms.
- Raw Qdrant rows:
  - 1006 — 5W30, score 0.89480996;
  - 1001 — 5W30, score 0.8931551;
  - 1005 — 5W40, score 0.85168666;
  - 1004 — 10W40, score 0.81815124.
- Candidate output:
  - exact_matches_found;
  - exact IDs retained: 1006 and 1001;
  - excluded 1005 as specification_mismatch (5W40);
  - excluded 1004 as specification_mismatch (10W40).
- The candidate used Gemini embedding + Qdrant `POST /collections/products/points/search` only. No index/upsert, Sheet read/write, CRM lookup/write, customer send, or Main workflow invocation occurred.
- Candidate remains inactive/unpublished. The active Product Indexer and Main workflow were not changed.
- T-492 interpretation:
  - exact Product retrieval with post-filter: PASS_CANDIDATE on actual Qdrant data;
  - Service exact Qdrant filter: PASS on 4418 when `Specification=5W30` is passed;
  - Query Builder omission of Specification still requires deterministic normalization in an isolated Main/Lookup integration candidate;
  - active Product Indexer still drops Product `filters.specification`, so T-492 is **not finally closed**.
- A transient Gemini DNS error in 4422 recovered immediately in 4423; do not mark Groq/Gemini credentials invalid from that single error.
- No test number added; final finish line remains T-499.


## T-492 contract candidate expanded to 16/16 PASS_CANDIDATE — integration is next (2026-11-07)

- Inactive code-only candidate `EfGsj16PbKy3dTPX`, Execution 4421, passed 16/16 assertions.
- New assertions prove deterministic repair of omitted product/service specification filters; Product requires post-filter, Service can use current Qdrant exact metadata filter; query/filter conflicts fail closed; explicit multiple-grade comparison is preserved.
- Earlier Execution 4420 (12/12) is superseded by the expanded 4421 matrix; do not sum them.
- Next step: build an isolated integration candidate that contains the relevant Product/Service query projection and result parsing logic from the actual Main/Indexer path, without modifying the active Product Indexer or Main. Then prove the direct Product result set contains only exact grade 1001/1006 and Service only 2001. Product metadata/indexing design and possible reindex need review before any production change.
- T-492 remains FAIL until real-path candidate and full Main regression pass. T-491 remains a separate tenant-isolation blocker. Main stays inactive; finish line remains T-499.

## Expanded query-normalization and filter-plan candidate — Execution 4421 (2026-11-07)

- Candidate workflow `EfGsj16PbKy3dTPX` was expanded from 12 to 16 assertions, then run manually as Execution 4421.
- Execution 4421: SUCCESS, **16/16 PASS_CANDIDATE**, zero failures; approximately 160 ms.
- Four new checks directly model the observed Query Builder defect:
  1. Product Query Builder text includes 5W30 but filters omit it → deterministic normalizer adds `filters.specification=5W30`; Product backend plan requires exact post-filter.
  2. Service Query Builder text includes 5W30 but filters omit it → normalizer adds `filters.specification=5W30` and builds Qdrant `metadata.Specification=5W30`.
  3. Query says 5W30 while model filter says 5W40 → fail closed with `request_filter_conflict`.
  4. Explicit 5W30 vs 5W40 comparison remains a two-spec comparison and is not collapsed to one grade.
- The preceding 12 assertions continue to pass: grade extraction/normalization, exact Product/Service matches, mismatch/unknown/ambiguous exclusion, no-match no-fallback, no-spec semantic behavior, and explicit comparison filtering.
- Workflow remains inactive/unpublished (2 nodes), manual-only. No HTTP, Sheets, Gemini, Qdrant, database or sender I/O.
- Execution 4421 supersedes the earlier 12-assertion revision 4420; do not add 12+16 as a cumulative total. Latest accepted candidate matrix is 16/16.
- This remains a contract candidate only. T-492 remains FAIL until the exact-attribute normalizer and Product/Service retrieval logic are integrated into an isolated copy of the real paths and direct Qdrant regressions pass.


## T-492 candidate contract PASS_CANDIDATE; integration remains next — 2026-11-07

- Isolated code-only workflow `EfGsj16PbKy3dTPX` executed as 4420: 12/12 assertions PASS_CANDIDATE. It remains inactive and has only Manual Trigger + Code node; no external I/O.
- The contract covers normalized grades, Persian digits, hyphen variants, exact product/service filtering, mismatch/unknown/conflict fail-closed, no exact fallback, no-spec semantic behavior and explicit multi-grade comparison.
- Next step is to integrate this tested contract into an isolated Product/Service query+retrieval candidate. Service backend already supports exact Specification filters; make the query builder/normalizer supply them. Product backend requires structured configurable metadata (source field or controlled Name/Description extraction) plus Qdrant exact filter and deterministic post-filter; plan reindex before accepting.
- Do not patch active Product Indexer or Main yet. T-492 remains FAIL until direct search integration and end-to-end regression pass. T-491 tenant isolation remains separate.
- Full Main synthetic path 4412 passed and shared read-only subworkflows are confirmed inactive; Main remains inactive. Final test remains T-499.

## Isolated exact-specification contract candidate — Execution 4420 (2026-11-07)

- Candidate workflow: `CRM T-492 Exact Specification Contract — Synthetic No I/O` (`EfGsj16PbKy3dTPX`), 2 nodes, manual-only, inactive/unpublished.
- Execution 4420 completed SUCCESS in 147 ms with **12/12 assertions PASS_CANDIDATE**.
- Covered:
  1. plain 5W30 normalization;
  2. hyphenated 5W-30 normalization;
  3. Persian-digit ۵W۳۰ normalization;
  4. extraction of one requested exact grade;
  5. detection of explicit multi-grade comparison;
  6. exact Product results 1001 and 1006 only;
  7. exclusion of wrong grades 1005 (5W40) and 1004 (10W40);
  8. fail-closed behavior for missing specification (1099) and conflicting specification (1098);
  9. exact Service result 2001 only;
  10. no silent fallback when exact 0W20 has no matching result;
  11. semantic retrieval unchanged when the request has no exact specification;
  12. explicit comparison retains only the two requested grades.
- No Google Sheets, HTTP, Gemini, Qdrant, database, sender or customer data operations occur in this candidate.
- This is a deterministic in-memory contract pass only. It does **not** yet fix or prove the active Product Indexer/main workflow. T-492 remains FAIL until the exact-attribute logic is integrated into isolated Product/Service query and retrieval candidate paths, reindexed where needed, and the direct Qdrant regressions pass.
- Candidate remains inactive; Main and all three shared lookup child workflows remain inactive.

## Current next action — implement isolated T-492 exact-attribute candidate (2026-11-07)

- Root cause is now demonstrated by direct read-only executions 4418/4419. Service Search exact specification filter works when supplied; Product Search drops the same filter and returns wrong grades.
- Fix Service query construction/validation to always pass explicit requested Specification.
- Design Product exact-attribute contract: structured source field where available, otherwise controlled business/domain-configured extraction from Name/Description; store normalized metadata and enforce exact Qdrant filter plus post-filter. Reindex only after candidate tests and backup.
- Build and run isolated synthetic candidate tests for normalization, exact positive matches, mismatched grades, missing/ambiguous specs, no-spec requests, and alternatives. Do not modify active Product Indexer or Main until candidate acceptance.
- T-492 remains FAIL until the strict retrieval tests pass. T-491 tenant isolation remains separate and unresolved.
- Full Main run 4412 passed; its three child workflows were verified inactive again. Main remains inactive. Final test remains T-499.

Detailed analysis: `T492_PRODUCT_SERVICE_SPEC_FILTER_ROOT_CAUSE_2026-11-07.md`.

## T-492 direct search-path root-cause proof — 2026-11-07

Detailed report: `T492_PRODUCT_SERVICE_SPEC_FILTER_ROOT_CAUSE_2026-11-07.md`.

- Execution 4412 main Query Builder output omitted strict specification filters in both domains:
  - Product: query text contains 5W30, filters only category + car.
  - Service: query text contains 5W30, filters category + car + related_product; no specification.
- Execution 4418 direct read-only Product Indexer Service Search with `filters.specification=5W30` PASS: Default Data Loader produced exact `metadata.Specification=5W30` Qdrant match; only Service_ID 2001 was returned, and 10W40 Service_ID 2002 was excluded.
- Execution 4419 direct read-only Product Search with `filters.specification=5W30` FAIL: Product Data Loader silently discarded the specification filter, emitted only Car+Category to Qdrant, and returned 1006 (5W30), 1001 (5W30), 1005 (5W40), and 1004 (10W40). Parser returned all four without post-filtering.
- Root cause confirmed:
  - Service backend already supports specification; query builder fails to send it.
  - Product backend lacks a structured product Specification field/filter in both ingestion metadata and search path; query builder also omits it.
- Candidate fix direction only (not deployed): deterministic exact-attribute extraction; require Service filters.specification; add configurable canonical exact-attribute metadata for Product (source field or controlled extraction from Name/Description); enforce Qdrant exact match + deterministic post-filter; reindex affected product points; retain semantic behavior for requests without strict specification.
- No workflow configuration, sheet, Qdrant point or customer data was changed. T-492 remains FAIL pending candidate implementation/regression. No new test number added.

## Latest verified checkpoint — complete synthetic Main path and cleanup confirmed (2026-11-07)

- Caller 4411 and actual inactive Main child execution 4412 both completed SUCCESS.
- All Product/Service/CRM read-only child calls succeeded; seven Groq model nodes executed in Main and all succeeded; Writer and Guard succeeded.
- Six logical role credentials passed in the independent T-086 answer-core run 4410 (21/21 nodes).
- The three child workflows temporarily published for 4412 are now independently verified inactive again; Main is inactive/unpublished, 70 nodes.
- Google Sheets read auth is restored.
- T-492 remains FAIL: product/service retrieval still emits wrong-grade distractors for exact 5W30 searches. Answer Evidence/Writer/Guard selected exact 5W30 rows only, but retrieval needs correction.
- Separate `Customer State` credential remains restricted; it is not the main Customer State role credential `Groq account`.
- Next: focus on T-492 source precision and continue T-478/T-479 inbound adapter/runtime discovery. Do not activate Main or add live send behavior. Final test gate remains T-499.

Detailed evidence: `LIVE_CONNECTOR_GROQ_INGRESS_PROBE_2026-11-06.md`.

## Verified full Main execution and cleanup read-back — 2026-11-07

### Execution 4411 / 4412
- Synthetic caller 4411: SUCCESS, manual-only; no sender node and no persistent write.
- Actual `bale_crm 2` child 4412: SUCCESS, integrated run, 03:12:55.512Z–03:14:03.291Z.
- Main and caller did not remain active: Main is still inactive/unpublished. Final status read-back confirms:
  - Product Lookup (`Sos2bwKzNFh1Bnoq`): `active=false`, `activeVersionId=null`.
  - Service Lookup (`gONgzHHGqdCHDDge`): `active=false`, `activeVersionId=null`.
  - CRM Lookup (`gYngKOS3UiiGj9l2`): `active=false`, `activeVersionId=null`.
  - Main `bale_crm 2` (`5JoiNHqrA5YFLnYS`): `active=false`, `activeVersionId=null`, 70 nodes, version `1d12204a-7cb0-4a86-8ef3-930f0eda24bc`.
- All three child workflows were temporarily published only for 4412, and the three unpublish calls succeeded. Independent read-back now confirms all three are inactive again.

### Exact 4412 read-only retrieval and answer evidence
- `Load Customer State`: SUCCESS, 3.921s; synthetic ID returned no row (expected).
- `Load Business Profile`: SUCCESS, 3.211s.
- Product Lookup: SUCCESS, 14.264s; returned 4 rows: 1001 (5W30), 1006 (5W30), 1005 (5W40), 1004 (10W40).
- Service Lookup: SUCCESS, 2.095s; returned 2001 (5W30, 30 minutes, available) and 2002 (10W40).
- CRM Lookup: SUCCESS, 2.155s; no customer record for the synthetic ID.
- All 7 Groq model nodes reached in this particular main execution succeeded:
  - Groq Chat Model 1.804s
  - Groq Chat Model1 3.047s
  - Groq Chat Model2 3.607s
  - Groq Chat Model3 1.500s
  - Groq Chat product 1.414s
  - Groq Chat crm 1.445s
  - Groq Chat service 9.773s
- Response Writer Agent: SUCCESS, 3.118s.
- Response Guard: SUCCESS, 1.080s. It confirmed nonempty answer, currency applied to source prices, retrieval status checked, and evidence IDs checked.
- Final answer status was honestly `partial`: the customer purchase-history request stayed unresolved because the synthetic customer had no CRM row.
- Product Evidence included only exact 5W30 product IDs 1001 and 1006, and Service Evidence selected exact 5W30 service ID 2001. The Writer did not present the 5W40/10W40 distractors as exact 5W30 items.

### Remaining quality defect (do not mark resolved)
- T-492 remains FAIL at the retrieval precision layer. Product Lookup still returns 5W40 and 10W40 distractors in a 5W30 query. Evidence filtering prevented them appearing in the customer answer, but source retrieval is still imprecise.
- Product evidence also recorded incomplete candidate coverage (2 included of 4 matching/search rows) and conflicting price/inventory across the two exact-grade candidates; the final answer disclosed two distinct options and their source values, without inventing a preferred winner.
- Service source also returned an unrelated 10W40 service row, but Service Evidence selected the 5W30 row only.
- Therefore full-path execution PASS does **not** mean product search precision or overall Phase 1 release is complete.

### Gate interpretation
- T-489: strengthened to PASS for one synthetic full Main read path (Product, Service, CRM all reached successfully); prior scale/concurrency status remains partial.
- T-490: Google Sheets auth/read path recovered and passed for Customer_State, Business_Config_Master and CRM_Final synthetic lookup; latency and concurrent quota/soak tests remain open.
- T-493: six role credentials used by the actual answer-core map passed in T-086 execution 4410 (21/21 nodes), and seven Groq nodes reached in actual Main execution 4412 also passed.
- Separate credential `Customer State` in the fail-fast smoke harness remains provider-restricted; it is not the `Groq account` credential used for the Main Customer State role.
- T-478/T-479 remain open for the intended real Bale CRM inbound adapter and Docker runtime/Compose evidence.
- Final finish line remains T-499. No new test number was created.
- No message was sent; no Sheets/CRM write or Qdrant upsert occurred.

## Latest: Groq access restored for main role pool; full main path passed — 2026-11-07

- The new VPN route allowed the actual main Groq credentials to answer. The synthetic six-role answer-core run 4410 passed 21/21. Main GPT-OSS-120B calls in 4409 also succeeded; 4409 stopped only because Product Lookup was inactive.
- Separate dedicated `Customer State` credential used by the old fail-fast smoke harness returned provider message `Organization has been restricted` (4407). Do not confuse it with the main Customer State role, which uses `Groq account` and passed.
- Main execution 4412 succeeded end-to-end on synthetic input after temporarily publishing three internal, read-only child workflows; unpublish calls succeeded afterward. Final active-flag readback was blocked by MCP UNAVAILABLE and remains pending.
- T-492 remains FAIL: Product Search returns 5W40/10W40 distractors for 5W30; answer-stage filters them and Guard passes, but retrieval precision must still be fixed.
- T-490 Sheets reads work, but latency varies; measure later.
- Next: recover n8n MCP and verify Product Lookup, Service Lookup and CRM Lookup are inactive again; confirm main remains inactive. Then continue T-478/T-479 by identifying/designing the intended CRM inbound adapter and obtaining Docker runtime details. Keep the fixed finish line T-499.

## VPN reroute recovery, Groq role verification and full-path synthetic run — 2026-11-07

### Execution 4407 — dedicated Customer State key
- Manual run of `TEMP - Groq Credential Smoke Test (inactive)`.
- Dedicated credential label `Customer State`, model `openai/gpt-oss-20b`.
- Network-style 403 changed to a different response: `Bad request - please check your parameters`; provider description: `Organization has been restricted. Please reach out to support if you believe this was in error.`
- This establishes that this specific separate credential/org is restricted according to the provider response. It is not the `Groq account` credential used for the main Customer State role.
- Harness stops after the first failed branch, so its other five dedicated credentials remain UNTESTED.

### Execution 4409 — actual main workflow with child workflows inactive
- Synthetic caller 4408 invoked main child execution 4409.
- Customer_State and Business_Config_Master reads succeeded.
- Main model credentials returned successful GPT-OSS-120B inference for:
  - `Groq account` (validator and planner model nodes);
  - `task generator`;
  - `Groq CRM Dependency Check`;
  - `qrok product api`.
- Execution then stopped at `Call 'Product Lookup'` because the Product Lookup subworkflow was inactive and n8n returned `Workflow is not active and cannot be executed.`
- This was a subworkflow lifecycle problem, not a Groq failure.

### Execution 4410 — complete six-role answer-core check
- Manual run of inactive `TEMP T-086 Answer System Integration (synthetic)`.
- Entire isolated answer core completed successfully: 21/21 nodes passed, including six GPT-OSS-120B role nodes, Strategy, Writer and Response Guard.
- The six actual main credential labels used in the candidate were:
  - Customer State → `Groq account`;
  - CRM Questions → `task generator`;
  - Product Evidence → `qrok product api`;
  - Service Evidence → `qrok service api`;
  - Response Strategy → `Groq CRM Dependency Check`;
  - Response Writer → `Groq Resolution Agent`.
- This is the strongest current Groq role verification and supersedes the implication that Groq as a whole was still unavailable. The separate dedicated `Customer State` credential (execution 4407) is restricted, but it is not required by the current main model map.

### Execution 4412 — complete actual main workflow with synthetic input
- Manual-only caller execution 4411 invoked the actual inactive main workflow as integrated child 4412.
- For this test only, three read-only child workflows were temporarily published so Execute Workflow nodes could call them:
  - Product Lookup (`Sos2bwKzNFh1Bnoq`);
  - Service Lookup (`gONgzHHGqdCHDDge`);
  - CRM Lookup (`gYngKOS3UiiGj9l2`).
- All three publish calls succeeded. After execution 4412 reported `success`, unpublish calls for all three workflows also returned `success`.
- A final read-back of active flags was attempted but MCP again returned `UNAVAILABLE`; the unpublish tool calls succeeded, but final active-state read-back remains pending. Main was never published or activated.
- Main path read Customer_State successfully (3.921s) and Business_Config_Master successfully (3.211s in this run's preceding comparison; exact 4412 node detail was not fully retrievable because the execution response was truncated, but the completed workflow result confirms both profile/context construction paths reached the answer stage).
- Product lookup returned four source records: exact 5W30 products 1001 and 1006, plus 5W40 and 10W40 distractors 1005 and 1004. Product Evidence included 1001/1006 only, but flagged incomplete coverage (2/4 included) and conflicting price/inventory values.
- Service lookup returned Service_ID 2001 (5W30, 30 minutes, available) and 2002 (10W40). Service Evidence selected the matching 5W30 record for the answer.
- Synthetic CRM history returned no record for the artificial User_ID; the Response Strategy correctly left recent_purchase unresolved.
- Response Writer created a partial answer (not a false complete answer); Response Guard passed with checks for nonempty answer, configured price currency, retrieval status and evidence IDs.
- The full main synthetic execution completed with status `success`. No real message send or Sheets/CRM write or Qdrant upsert occurred.

### Gate updates
- T-493: PASS for the six actual main role credentials in the isolated answer core (21/21); main live path also confirmed multiple main GPT-OSS-120B calls. The separate dedicated `Customer State` credential is restricted and should not be used as a substitute for main `Groq account`.
- T-490: Sheets connectivity/auth recovery confirmed; two key profile reads succeed, though latency can vary materially (3.2–3.9s in prior full-path test, 17.8s/8.8s in run 4406). Continue latency/quota telemetry later.
- T-492: still FAIL at retrieval precision. The search returns 5W40/10W40 distractors for exact 5W30; answer-stage filtering suppresses them, but retrieval must be fixed before acceptance.
- T-478/T-479: provider-specific live Bale CRM inbound gateway remains undiscovered; no active Production caller for `bale_crm 2` was found.
- Main `bale_crm 2` remains inactive/unpublished, 70 nodes, version `1d12204a-7cb0-4a86-8ef3-930f0eda24bc`.
- MCP final child-active-state read-back was unavailable after the successful unpublish calls; verify it at the next connector recovery before any further full-path test.
- Test end remains T-499. No new test number added.


## Latest retest — Google Sheets restored, Groq still returning 403 — 2026-11-06

- Execution 4402: dedicated `Customer State` credential / GPT-OSS-20B still returns 403 Forbidden with `Access denied. Please check your network settings.`.
- Execution 4404 reached main Groq: `Customer_State` Sheet read PASS (3.919s), `Business_Config_Master` Sheet read PASS (3.198s), but main `Groq account` / GPT-OSS-120B failed twice with the same 403/network-settings response. Main `Request Validator` then failed.
- Two distinct Groq credentials and two model sizes have now returned the same network-access error. Network/VPN egress is the leading hypothesis; credential authorization is not ruled out.
- Next: user changes VPN/network route. Retest the same previously failing `Groq account` / GPT-OSS-120B first, then the dedicated Customer State credential. If 403 persists, inspect key authorization/revocation. Do not test/rotate all spare keys until this control succeeds.
- The other five dedicated smoke credentials and 14 numbered keys remain UNTESTED. Main stays inactive; no workflow edits, outbound sends, Sheets writes or Qdrant upserts.

## Retest after Google Sheets reconnect — 2026-11-06 (executions 4402–4404)

### Execution 4402 — dedicated Groq smoke retest
- Manual run of `TEMP - Groq Credential Smoke Test (inactive)`.
- First branch: credential label `Customer State`, model `openai/gpt-oss-20b`.
- Still failed: HTTP 403 / `Forbidden - perhaps check your credentials?`; description: `Access denied. Please check your network settings.`
- Model node time: 4.999s; chain node time: 5.653s.
- The harness is fail-fast; CRM Questions, Product Evidence, Service Evidence, Response Strategy and Response Writer branches did not run. They remain untested in this run.

### Execution 4403 — synthetic caller; Execution 4404 — actual main workflow
- Manual-only synthetic caller 4403 invoked inactive `bale_crm 2` as integrated child 4404.
- `Load Customer State`: SUCCESS, 3.919s. This confirms the previously expired/invalid `Google Sheets account` OAuth access was restored for the `Customer_State` read.
- `Load Business Profile`: SUCCESS, 3.198s. The `Business_Config_Master` read also succeeded.
- Main path then reached `Groq Chat Model`, credential label `Groq account`, model `openai/gpt-oss-120b`.
- Groq Model node returned two failed attempts: 0.746s and 6.095s. Both returned HTTP 403 / `Forbidden - perhaps check your credentials?`, description `Access denied. Please check your network settings.`
- `Request Validator` failed after 12.261s with the same Forbidden/network-settings error. Main execution 4404 and synthetic caller 4403 ended in error.
- The run did not progress to the rest of response agents or the Product/Service/CRM retrieval branches.

### Interpretation
- Google Sheets reconnect is VERIFIED WORKING for both `Customer_State` and `Business_Config_Master` in execution 4404.
- Groq access remains failing. The same 403/network-settings response occurred on two different credential records: the dedicated `Customer State` GPT-OSS-20B credential in 4402 and main `Groq account` GPT-OSS-120B credential in 4404. This strengthens the egress/network-path hypothesis, but does not prove VPN is the sole cause; credential-specific revocation/authorization remains a secondary possibility.
- Do not mark all Groq keys failed: the five other dedicated smoke branches and fourteen numbered keys were not executed.
- Do not rotate credentials or edit main routing yet. First change VPN/network route and retest one known failing credential; if the 403 persists on a different route, then inspect credential authorization/key status.
- Main `bale_crm 2` remains inactive/unpublished, 70 nodes; no workflow configuration, message send, Sheets/CRM write or Qdrant upsert occurred.
- Test finish line remains T-499; these are recorded executions, not new test numbers.


## Groq credential inventory snapshot — 2026-11-06

- Read-only inventory shows 28 accessible `groqApi` credentials: eight distinct credential labels are referenced by the 15 current main model nodes, six newer role-specific credentials exist in the separate smoke harness, and 14 numbered labels `grok n1`–`grok n14` are not referenced by the current main graph.
- Credential presence is not health verification. Only the first dedicated smoke branch (`Customer State`, GPT-OSS-20B) ran in execution 4399 and returned 403 / network-settings denial; the other five dedicated branches and all 14 numbered keys remain UNTESTED in this probe sequence.
- Main's 15 model nodes remain GPT-OSS-120B. Do not rotate/replace or allocate numbered keys until real per-key inference, rate/latency and role-compatibility checks pass.
- Inventory detail: `GROQ_CREDENTIAL_POOL_INVENTORY_2026-11-06.md`.

## Immediate blockers before live model-path retest — 2026-11-06

1. Owner changes VPN/network route after the actual 403 from the dedicated Customer State GPT-OSS-20B smoke call. On the next test pass, test Customer State again, then isolate each of the five other dedicated role credentials and later the 14 numbered keys. Do not treat the catalog's verified=false model listing as inference success.
2. Owner reconnects the existing Google Sheets OAuth credential `Google Sheets account` in n8n. The full-path main run failed at the `Customer_State` read with `credential-invalid`; do not silently substitute `Google Sheets account 2`.
3. After both are addressed, rerun the manual synthetic caller through inactive `bale_crm 2`; this is the first run that can verify actual main-path agent reachability.
4. No active Production caller for `bale_crm 2` was identified in the 116-workflow inventory. Keep the intended Bale CRM inbound adapter as a separate inactive design/build gate; do not reuse `aliagha` (unrelated image/AI flow).
5. Continue the fixed coordinator test register; final gate remains T-499.

Detailed execution report: `LIVE_CONNECTOR_GROQ_INGRESS_PROBE_2026-11-06.md`.
Groq pool inventory: `GROQ_CREDENTIAL_POOL_INVENTORY_2026-11-06.md`.

## Latest live connector and ingress check — 2026-11-06

Detailed evidence: `LIVE_CONNECTOR_GROQ_INGRESS_PROBE_2026-11-06.md`.

- Execution 4397 (inactive synthetic caller) successfully invoked the actual inactive `bale_crm 2` as child Execution 4398. Main passed trigger, business identification and customer-input preparation, then failed at `Load Customer State`: the bound Google Sheets OAuth credential `Google Sheets account` needs reconnection. n8n identifies this as credential-invalid / refresh-token or account-access failure, not a Google Sheets quota/DNS failure. No Groq or lookup node was reached.
- Execution 4399 (inactive independent Groq smoke test) failed on its first branch only: `Customer State`, `openai/gpt-oss-20b`, returned HTTP 403 / Forbidden with `Access denied. Please check your network settings.` Only this first credential was tested; the other five branches did not run because the harness stops on first failure. Model-catalog discovery has `verified=false` and is not counted as inference proof.
- Full inventory: 116 workflows, two active. `aliagha` has a Bale webhook but does not call `bale_crm 2`; it is a separate image/AI workflow. `Product Indexer` is a separate search/index workflow and does not call the main response workflow. No active Production caller for `bale_crm 2` was identified.
- T-478 remains PARTIAL/BLOCKED (Docker confirmed; Compose/runtime facts and actual CRM inbound adapter missing).
- T-479 remains PARTIAL (generic identity contract exists; live provider field mapping remains open).
- T-489 remains PARTIAL PASS based only on the separate read harness; full-path 4398 did not reach lookups.
- T-490 is additionally BLOCKED_AUTH in the full-path test until the existing `Google Sheets account` OAuth credential is reconnected; do not silently substitute `Google Sheets account 2`.
- T-493 remains PARTIAL with one observed 403/network-access failure for the dedicated Customer State credential; five smoke branches were not executed. The result is not sufficient to label all Groq keys down.
- The user was notified to change the VPN/network route before further Groq tests. After that, rerun Customer State and the five remaining role keys independently.
- Main `bale_crm 2` remains inactive/unpublished, 70 nodes, version `1d12204a-7cb0-4a86-8ef3-930f0eda24bc`; no workflow configuration or business data was changed. Finish line remains T-499.

## Current next action — real adapter and Docker inspection, then database integration

- PostgreSQL inbox/lease design specification is ready: CONVERSATION_COORDINATOR_POSTGRES_CONTRACT_V1_2026-11-06.md.
- T-486 has a 6/6 in-memory crash/reclaim contract simulation; real PostgreSQL and n8n worker recovery still require tests.
- T-480/T-481 are design-ready but not implemented. Do not create tables or change Docker until T-478 confirms actual DB version/availability and backup approach.
- Actual Bale inbound adapter fields are still missing: provider account, chat/conversation/thread ID, message/event idempotency field and provider ordering key. MCP read calls for the candidate active inbound workflow timed out; do not assume aliagha is the Bale gateway.
- Main bale_crm 2 remains inactive and unchanged.

Sequence:
1. Restore n8n read access and identify the true inbound workflow/trigger and exact Bale payload fields (T-478/T-479).
2. Inspect sanitized Docker Compose, database, Redis, binary mode and CPU/RAM.
3. Apply PostgreSQL application schema in an isolated database/schema with backup and rollback.
4. Run concurrent SQL tests for duplicate insert, sequence assignment, claim collision, lease heartbeat/reclaim and fenced completion (T-480/T-481).
5. Only then build the n8n gateway/dispatcher and live synthetic debounce tests (T-482–T-487).
6. Continue T-488–T-499. No real messages or sender path before release approval.
## Current next action — provider adapter mapping and Docker runtime facts (2026-11-06)

The structural target is fixed at architecture v1.1. The PostgreSQL implementation contract is documented in CONVERSATION_COORDINATOR_POSTGRES_CONTRACT_V1_2026-11-06.md (commit 7839c01b7d355c60fa7c67830e0c7c86b5ca093e). No live changes have been made.

### Immediate T-478/T-479 evidence still missing
- Exact inbound Bale workflow ID and trigger node.
- Provider account/bot identity field.
- Provider conversation/chat/thread identifier.
- Stable provider message ID or event/update ID.
- Provider-native order key, if available.
- Sanitized Docker Compose: n8n image/version, database type/version, Redis, worker count, binary storage, volumes, CPU/RAM and connection-pool limits.

n8n MCP reads for the likely active workflow details timed out; do not infer that the active workflow named aliagha is the Bale gateway. Retry read-only discovery after MCP recovers.

### Next technical gates
1. T-478 — inspect Docker runtime; decide if regular mode can meet required capacity or Queue Mode is warranted.
2. T-479 — map real Bale payload fields to the generic identity contract; freeze group/thread semantics.
3. T-480 — implement the inbox schema in an isolated PostgreSQL database/schema; no n8n internal-table writes.
4. T-481 — implement atomic claim/heartbeat/reclaim/fenced completion functions; run concurrent SQL acceptance tests.
5. T-482/T-483 — build live webhook debounce + batch tests using synthetic test identities.
6. Continue T-484–T-499; finish line remains T-499.

Do not build the production coordinator into bale_crm 2 yet. First prove the durable database primitives in an isolated candidate. Main remains inactive; no real sends or customer data writes.
## Current next action — structural freeze v1.1, then Docker/runtime gate (2026-11-06)

Architecture v1.1 is the chosen baseline; the user requested that architecture be settled before any Docker or Main workflow changes.

- One Inbound Gateway resolves Business_ID from trusted channel routing, normalizes Provider_Account_ID, Provider_Conversation_ID, Provider_Message_ID and raw event time.
- Persist every accepted event first in PostgreSQL application inbox; unique idempotency key, monotonic Received_Sequence and provider-native order evidence.
- One dispatcher claims due conversations using transactional row locks/SKIP LOCKED, applies quiet-window + max-wait policy, freezes a sequence watermark and emits one batch.
- One active lease/fencing token per conversation; independent conversations can execute in parallel; stale workers cannot commit.
- Shared Response Core and shared Product/Service/CRM Lookup, Product Indexer, Sheets and Qdrant; tenant-aware Business_ID scope is a prerequisite for multiple businesses.
- Store one response intent/result per immutable batch_id. No sender or real send path in this Phase 1 coordinator task.
- First run in regular Docker mode if it meets the measured target with a deliberate production concurrency cap. Queue Mode + Redis + persistent database + Worker Pool is conditional horizontal scale-out, not a mandatory first step.
- Full workflow clones are rejected as the default. T-496 may compare fixed-credential worker copies only after the shared coordinator exists.

### Latest contract simulation
11/11 deterministic assertions passed: duplicate idempotency, 4-message ordered batch, watermark late-arrival, single same-chat lease, different-chat parallel claim, stale-worker fencing, tenant/channel isolation, max-wait, provider-native ordering and idempotent response intent. This is NOT a live database/adapter test.

### Next steps
1. T-478: inspect sanitized Docker Compose, image/version, DB type, Redis, binary storage, CPU/RAM and current execution mode; no config change before review.
2. T-479: complete adapter-specific channel key/order mapping and PostgreSQL constraint design.
3. T-480/T-481: implement application inbox and atomic lease/fencing in an isolated schema/database.
4. T-482/T-483: live webhook debounce/batch tests including greeting + three follow-ups and post-watermark arrival.
5. Continue T-484–T-499 exactly per test register; final test remains T-499.

Main remains inactive. No real messages, Sheets/CRM writes, Qdrant upserts or Docker changes.
## Current continuation — architecture first, then implementation gates (2026-11-06)

The user explicitly wants the structural design settled before adding nodes or changing Docker. Architecture v1.0 is now the selected baseline in CONVERSATION_COORDINATOR_SCALING_DESIGN_2026-11-06.md:

- One inbound gateway/normalizer per channel integration, resolving Business_ID from trusted channel configuration.
- Durable PostgreSQL application inbox, unique provider-event idempotency, monotonic per-conversation sequence, debounce/batch state, atomic lease + fencing token, response batch and outbox.
- Conversation key is Business_ID + Channel + Provider_Conversation_ID (canonical customer ID only as fallback); CRM customer key is Business_ID + Customer_ID. Do not lock by bare Customer_ID.
- One shared Response Core and many worker executions. n8n Queue Mode (Main + Redis + PostgreSQL + initially one Worker) is the target only after Docker runtime compatibility is verified.
- Workers share Product/Service/CRM Lookup, Product Indexer, Sheets and Qdrant. Never clone lookup/indexer services just for throughput. Workflow copies are a later exception for per-business credential/customization isolation, not the default scaling method.
- Before multi-business shared Qdrant/sheets, fix Business_ID point namespace/payload/search filters and CRM user+business filters. T-491 confirmed FAIL from source inspection.
- 6 current logical answer roles remain the initial baseline; 10 is not a target count. Instrument all calls, then reduce/expand roles only with measured quality/latency/token benefit.

### New test evidence
- 4349/4353/4360: 3/3 genuinely overlapping manual executions passed, including Product/Service/CRM child reads.
- 4367/4373/4378/4384/4390: all five submissions passed, but intervals show only two-way maximum overlap; not a 5-way concurrency pass.
- Product/Service/CRM each 8/8 successful over the eight new runs. CRM still has previous DNS failures in earlier burst tests and latency 4.27–11.394s in the new batch; T-490 remains PARTIAL.
- Product 5W30 exact-grade regression failed again 8/8: retrieved 5W40 and 10W40. T-492 remains FAIL.
- Main readback: 70 nodes, inactive/unpublished, version 1d12204a-7cb0-4a86-8ef3-930f0eda24bc, 15 model nodes using eight credential IDs. No main changes in this continuation.
- The 7-node synthetic harness remains inactive. No live sends or writes.

### Immediate next sequence
1. Finish the structural review of tenant scoping, conversation key, batch boundary/late arrivals, and outbox; no Docker or n8n edits yet.
2. T-478: once structure is frozen, inspect sanitized Docker Compose and host resources to confirm current DB (Postgres vs SQLite), Redis, n8n version, worker config, binary storage and CPU/RAM. The n8n MCP credential list has no Postgres/Redis credentials, but this does not prove those host services are absent.
3. T-479: freeze canonical event/conversation/customer keys and ordering contract.
4. T-480/T-481: implement durable inbox and atomic lease/fencing in an isolated candidate/runtime DB; never use Google Sheets or a read-then-insert Data Table pattern as distributed lock.
5. T-482–T-488: implement and test debounce, multi-message batches, late arrivals, duplicate events, crash recovery and safe worker concurrency.
6. T-489–T-495: shared services, Sheets/Qdrant tenancy, product precision, model routing/telemetry and bounded failure handling.
7. T-496–T-499: compare worker pool vs copies; load ramp 1/2/5/10/25/50; soak/restart; final Phase 1 regression.
8. Main remains inactive until explicit release approval.

## Docker runtime confirmed — next action T-478 (2026-11-06)

The owner confirmed self-hosted n8n on Docker. The exact Compose/Run layout and runtime settings are not readable through the current n8n connector.

Before any Docker changes, inspect:
- service names, n8n image/tag/version and commands
- PostgreSQL vs SQLite, database version and persistent volumes
- Redis presence/version and queue configuration
- main/worker execution mode, worker count and concurrency
- production concurrency setting
- binary storage mode
- host CPU/RAM and database connection pool

Expected target, only if compatible with the current installation: one n8n main, Redis, PostgreSQL and initially one worker. Main and workers must use the same n8n version and encryption key. Queue Mode schedules n8n executions; it does not replace the separate application inbox, message deduplication, FIFO batching and per-conversation lease.

Required next evidence: sanitized Docker Compose/Run configuration and service list. Remove credential values, passwords, tokens and encryption-key values; retain service names, image tags, commands, volume names and environment variable names.

No Docker configuration has been changed.
---

## CURRENT NEXT ACTION — T-478 discover the n8n runtime before implementing the conversation coordinator

Authoritative current design:
- `CONVERSATION_COORDINATOR_SCALING_DESIGN_2026-11-06.md`
- Fixed final test register: `CONVERSATION_COORDINATOR_TEST_PLAN_T478_T499_2026-11-06.md`
- Master roadmap: `TASK_ROADMAP_RESPONSE_CAPACITY_FINALIZATION.md`

### Current evidence

- Main `bale_crm 2` remains 70 nodes, inactive/unpublished, version `1d12204a-7cb0-4a86-8ef3-930f0eda24bc`; its 15 Groq model nodes use eight tested credentials.
- T-086 full six-role synthetic response chain 4211 passed through Response Guard.
- Shared retrieval harness `OusnOnsv7jSUN4Oq` is 7 nodes, inactive, version `55b89cc7-d101-4356-97d8-50438060163d`; all tests use synthetic IDs and read-only Qdrant/Google Sheets operations.
- Execution 4252 showed Product → Service → CRM branches are sequential inside one parent execution.
- Manual cross-execution tests 4258/4264/4270 and 4300/4305 overlapped; all those parents completed successfully.
- New 3-parent burst 4276/4281/4287: Product 3/3 and Service 3/3 success, but CRM 1/3 success and 2/3 failed at Google Sheets Load CRM Records with a DNS resolution error. The CRM child calls overlapped in time.
- Sequential control 4294 succeeded (CRM 3.376s). Two-parent overlap 4300/4305 also succeeded but CRM reads took approximately 10.1s and 17.7s. No 429/503 was observed; don't assume a Sheets quota cause from a DNS error.
- Product query issue remains: Castrol 5W30 / Peugeot 206 request returned 5W40 and 10W40 records. T-492 remains FAIL.
- Shared sub-workflows stay shared; no duplicate Product Indexer or separate Qdrant copy is justified. Same-parent branches execute sequentially; different parent executions overlap.
- Detailed new evidence: `CONVERSATION_CONCURRENCY_PROBE_2026-11-06.md`.

- Main `bale_crm 2` remains 70 nodes, inactive/unpublished, latest verified draft `1d12204a-7cb0-4a86-8ef3-930f0eda24bc`. Its 15 Groq model nodes use eight distinct tested credentials.
- T-086 full six-role synthetic response chain 4211 passed through Response Guard.
- Model benchmark 4214 completed three test cases across GPT-OSS-20B, GPT-OSS-120B and Qwen 3.8 27B. Keep GPT-OSS-120B as main baseline; smaller models are not yet role-approved.
- Execution 4252 verified read-only Product, Service and CRM lookup calls, but timestamps show they ran sequentially within one parent execution.
- Executions 4258, 4264 and 4270 were three separate manual parent executions with unique synthetic IDs; execution intervals overlapped and all three succeeded. Their Product/Service/CRM child calls also overlapped across parent executions and all succeeded.
- This is a preliminary manual concurrency pass only. Production webhook concurrency has not been tested.
- Exact product match issue: synthetic Castrol 5W30 / Peugeot 206 search returned 5W40 and 10W40 products. T-492 is FAIL and must be corrected before scaling acceptance.
- CRM Lookup for a deliberately synthetic non-existent ID returned 0 rows, as expected. One execution showed 7.885s CRM lookup time; later runs were ~2.7–3.0s, insufficient for p95/p99.

### Immediate work
1. **T-478:** inspect the actual n8n hosting/runtime in the n8n UI/host. Record n8n version, Cloud vs self-hosted, regular vs queue mode, production concurrency cap, worker count/concurrency, DB type, Redis availability, host CPU/RAM and DB connection pool. Current MCP reads cannot expose these runtime details.
2. **T-479:** convert the already specified event/conversation/idempotency keys into a canonical input contract:
   - conversation key = Business_ID + Channel + canonical Customer_ID
   - message idempotency key = Business_ID + Channel + Provider_Message_ID
3. **T-480/T-481:** choose the actual durable store (PostgreSQL transaction/unique constraints or Redis atomic primitives if available) and implement an inbox + per-conversation lease/fencing token. Do not use Sheets or a non-atomic Data Table read-then-insert as a distributed lock.
4. Only after T-478 identifies the runtime and T-480/T-481 are implemented, continue debounce/batching (T-482), same-conversation order and late-arrival tests (T-483–T-485), and crash/recovery (T-486).
5. T-488–T-499 remain exactly as in the test plan. The final test is **T-499**; do not add more test numbers unless a failed test needs a specific regression.

### Architecture decision
- One inbound gateway + one coordinator + durable inbox/idempotency + one active lease per conversation + many independent workers.
- Different conversations can overlap; messages within the same conversation must be ordered and serialized into bounded batches.
- Same-business workers share Product Lookup, Service Lookup, CRM Lookup, Product Indexer and Qdrant read services; do not clone the shared indexer/lookup stack just to create more workers.
- Full parent-workflow duplication is only considered in T-496 if controlled measurements show it beats shared worker executions.
- Multi-business shared Qdrant is not ready until Business_ID is added to payload/search filters or separate tenant collections/IDs are used.
- Main remains inactive/unpublished. No live sends/writes or Phase 2 work.

## T-463 next evidence — use connected Google Sheets, not local file glob (2026-11-03)

1. Gemini's previous code searched local CSV files only. It found no Bale_CRM_Test_*.csv and listed only Phase4_Universal_Data_Contract_Draft_v0.1.xlsx and v0.3.xlsx. It did not query live Google Sheets, so it does not establish that CUS-R451 is absent from the live Sheet.
2. CUS-R451 is only a synthetic candidate-fixture ID. First use Gemini's connected Google Sheets access to open the actual Bale_CRM_Test spreadsheet, verify the exact workbook identity and list tab names.
3. From live tabs Customer_State and CRM_Final, read the ordered header row and raw value rows as 2D arrays, preserving physical column indices and duplicate header strings. First enumerate actual synthetic test User_ID values (do not assume CUS-R451 exists); find exact User_IDs shared across the two tabs. Do not read/write any production customer or unrelated row.
4. After selecting a real common synthetic test User_ID, report raw values and types for duplicate columns and JSON fields: Customer_State AC/AD/AX, E/BF, Q/AG, R/AH, S/AI, Y/AV, Z/AW, AA/AY, AB/AZ, BD/BE; and JSON M/N/P. Use physical column letters and header occurrence index; never convert the data to an object keyed only by header name.
5. If direct Sheets access fails, report that specifically. Do not substitute local .xlsx schema drafts for live row data. The two workbook filenames from Gemini local workspace are not accessible in the current ChatGPT conversation/Library; upload them only if workbook-content comparison is needed.
6. After read-only source evidence is returned, reconcile main Load Customer State config (Google Sheets v4.7, User_ID filter from incoming item, returnFirstMatch=true) and plan the reviewed main Builder/Adapter/Writer patch. Main stays inactive/unpublished.

## T-462 next evidence — obtain read-only source row and duplicate-header output

1. Main Load Customer State config is now read-only verified: Google Sheets v4.7, filter User_ID = {{$json.User_ID}}, options.returnFirstMatch=true. No row was executed/read. returnFirstMatch affects rows, not duplicate column headers.
2. Use Gemini's direct Sheet access for a read-only lookup of User_ID CUS-R451 in Customer_State; return raw values for columns AC, AD, AX, BD, BE and other duplicate header pairs, preserving physical column letters. Also report the exact ordered headers and actual cell value per duplicate, not a deduplicated object keyed by header name.
3. Ask Gemini to compare the exact same CUS-R451 identity in CRM_Final and list candidate matching rows by User_ID and Turn_ID, without joining unless keys prove exact scope. Keep all personal/customer data out of the report except the synthetic test row values needed for mapping.
4. Compare Gemini's direct Sheet row to T-457 physical-style fixture and the actual main Load Customer State node configuration. Confirm how duplicate names arrive in n8n output; if the node's object serialization loses duplicates, use explicit column letters/range mapping rather than trusting duplicate object keys.
5. Do not activate or execute main; no Sheet writes. T-461 candidate remains inactive and final suite R01–R12 = 93/93 PASS_CANDIDATE.

## CURRENT NEXT ACTION — live source/read-shape proof, then reviewed main Writer/Guard integration (2026-11-03)

1. Final T-461 candidate grZVbshtRVbwmz89 is inactive, 15 nodes, version a058a1ce-b14f-4a5b-9ff7-5cfb0e813df9, default R01, Writer context budget restored to 12,000. R01–R12 suite = 93/93 assertions PASS_CANDIDATE. Main bale_crm 2 unchanged/inactive, version 65ad1952-07cc-4bc5-8c46-d093f8be3237, 70 nodes.
2. Physical source is still provisional. Obtain raw current Customer_State/CRM_Final exports or an authorized read-only audit of the exact Load Customer State return object. Verify duplicate header behavior, returnFirstMatch and actual row values. Resolve duplicate Memory_Version AC/AD/AX and duplicate timestamps/status/summaries; verify Contact_Preference BD and Opt_Out BE.
3. Validate actual Recent_Turns. Supplied reconstruction says six items only have turn_id, customer_message, assistant_response, created_at and no Provider acceptance IDs. If there is no authoritative acceptance event elsewhere, trusted prior-pair count remains zero. Response_Status=sent is not proof of acceptance or delivery.
4. Candidate tested the required source-side builder patch: preserve raw Recent_Turns privately before compact display projection; map Opt_Out at the source boundary; adapter enforces scope, exact IDs, provider acceptance timestamp/source, dedup and cross-key uniqueness. Only patch main after raw/live row shape is proven.
5. T-460/461 adds a root Writer response_history_policy and proves it survives Writer-stage compaction. The actual main Response Writer Agent systemMessage still lacks that rule. A main patch must explicitly enforce: assistant_response_customer_visible=true is required to call prior assistant text customer-visible; unconfirmed/not_delivered must never be described as received/saw/read/told; Provider acceptance is not delivery. Before changing main, test the real copied Writer prompt or a deterministic conformance harness for delivered, unknown and failed delivery.
6. Current candidate retains assistant_response text when delivery is unconfirmed/failed but marks it customer_visible=false and supplies the prohibition contract. Decide whether to keep flagged text or omit it from conversational Writer history while retaining audit metadata. Do not let the live LLM treat it as customer-known.
7. Opt_Out valid ISO timestamp, malformed nonempty value and explicit false vs stale true all have candidate PASS_CANDIDATE. Verify actual BE value type. The fail-closed rule is synthetic only until live values are proven.
8. Candidate tests use a synthetic Writer Probe and exact copied Guard only. Before actual sending is enabled, test the real send boundary with a deterministic no-send/allow branch. Main remains inactive/unpublished.
9. No live Sheet/CRM/Qdrant writes, real LLM/provider calls, actual sender executions or messages. No Phase 2. Groq unauthenticated egress 403 remains separate.

Main read-back: 5JoiNHqrA5YFLnYS, version 65ad1952-07cc-4bc5-8c46-d093f8be3237, 70 nodes, inactive, 0 triggers. Candidate: grZVbshtRVbwmz89, version a058a1ce-b14f-4a5b-9ff7-5cfb0e813df9, 15 nodes, inactive, R01 default.

## CURRENT NEXT ACTION — verify live source/read shape, then plan the controlled main patch (2026-11-03)

1. T-460 candidate grZVbshtRVbwmz89 is inactive, 15 nodes, version ed061f90-5ec5-4734-95e9-362f903a7d7e, default R01. Final isolated suite R01–R11 = 87/87 assertions PASS_CANDIDATE. Main bale_crm 2 stays unchanged/inactive, version 65ad1952-07cc-4bc5-8c46-d093f8be3237, 70 nodes.
2. Physical source is still provisional. Obtain raw current Customer_State/CRM_Final exports or perform an authorized read-only audit of the exact Load Customer State return object. Do not infer duplicate-column resolution from header labels. Verify whether Google Sheets returnFirstMatch=true (and duplicate labels) preserves/overwrites/disambiguates values.
3. Compare live physical columns E/BF, Q/AG, R/AH, S/AI, Y/AV, Z/AW, AA/AY, AB/AZ and AC/AD/AX by exact values. Especially prove AC vs AX Memory_Version; AD reportedly contains a service title. Confirm Contact_Preference BD and Opt_Out BE type/semantics.
4. Validate the actual Recent_Turns JSON. The supplied reconstruction says six items contain only turn_id, customer_message, assistant_response, created_at and no provider acceptance IDs. In that actual state, trusted-pair eligibility should be zero. Confirm whether provider acceptance metadata exists in another authoritative event source; do not treat Response_Status=sent as proof of provider acceptance or client delivery.
5. The candidate tested the necessary main-builder patch: preserve raw Recent_Turns privately before projecting compact text-only turns; map Opt_Out timestamp into automation_state at the same boundary; project automation_state through Planning/Writer and keep it non-optional under budget; Strategy suppresses and pre-writer IF bypasses Writer/Guard. Only after live row/output shape is confirmed, prepare a reviewed patch of main Build Customer Context, Build Answer Context, Planning Context, Writer Context and Strategy/gate path. Do not activate/publish.
6. T-460 added response_history_policy to candidate Writer Context. The actual main Response Writer Agent systemMessage still lacks the explicit rule. A main patch must add: only assistant_response_customer_visible=true can be presented as customer-visible; unconfirmed/not_delivered assistant text cannot prove that customer saw/heard/read it; provider acceptance is not delivery. Test delivered receipt, unknown delivery and failed delivery in a copied Writer prompt or deterministic conformance harness before changing main.
7. Decide whether to retain assistant_response text in context when delivery is failed/unconfirmed, or strip it from conversational history while keeping audit metadata. Current candidate retains it but labels visibility false and passes an explicit prohibition policy. Do not allow the real LLM to treat it as customer-known.
8. Verify nonempty malformed Opt_Out values should fail closed, while explicit FALSE should not silently clear existing opt-out. T-460 has R10/R11 synthetic PASS_CANDIDATE; live source type still needs proof.
9. Candidate uses a synthetic Writer Probe and copied Guard only. Before actual sends are ever enabled, create and test a deterministic no-send/allow branch at the real sender boundary. Main stays inactive/unpublished.
10. No live Sheet/CRM/Qdrant writes, real LLM/provider calls, actual sender executions or test messages. No Phase 2. Groq unauthenticated egress 403 remains a separate blocker.

Main read-back: 5JoiNHqrA5YFLnYS, version 65ad1952-07cc-4bc5-8c46-d093f8be3237, 70 nodes, inactive, 0 triggers. Candidate: grZVbshtRVbwmz89, version ed061f90-5ec5-4734-95e9-362f903a7d7e, 15 nodes, inactive, default R01.

## CURRENT NEXT ACTION — verify live source/read shape, then plan the controlled main patch (2026-11-03)

1. T-458 candidate grZVbshtRVbwmz89 is inactive, 15 nodes, latest version 5ea8daaa-8b51-4b7f-b2e7-c3d2e97291f2, default R01. Final isolated suite R01–R08 = 65/65 assertions PASS_CANDIDATE. Main bale_crm 2 stays unchanged/inactive, version 65ad1952-07cc-4bc5-8c46-d093f8be3237, 70 nodes.
2. Physical source is still provisional. Obtain raw current Customer_State/CRM_Final exports or perform an authorized read-only audit of the exact Load Customer State return object. Do not infer duplicate-column resolution from header labels. Verify whether Google Sheets returnFirstMatch=true (and duplicate labels) preserves/overwrites/disambiguates values.
3. Compare live physical columns E/BF, Q/AG, R/AH, S/AI, Y/AV, Z/AW, AA/AY, AB/AZ and AC/AD/AX by exact values. Especially prove AC vs AX Memory_Version; AD reportedly contains a service title. Confirm Contact_Preference BD and Opt_Out BE type/semantics.
4. Validate the actual Recent_Turns JSON. The supplied reconstruction says six items contain only turn_id, customer_message, assistant_response, created_at and no provider acceptance IDs. In that actual state, trusted-pair eligibility should be zero. Confirm whether provider acceptance metadata exists in another authoritative event source; do not treat Response_Status=sent as proof of provider acceptance or client delivery.
5. The candidate tested the necessary main-builder patch: preserve raw Recent_Turns privately before projecting compact text-only turns; map Opt_Out timestamp into automation_state at the same boundary; project automation_state through Planning/Writer and keep it non-optional under budget; Strategy suppresses and pre-writer IF bypasses Writer/Guard. Only after live row/output shape is confirmed, prepare a reviewed patch of main Build Customer Context, Build Answer Context, Planning Context, Writer Context and Strategy/gate path. Do not activate/publish.
6. Copy exact current main Response Guard (candidate copy is byte-for-byte equal) and keep it after the actual Writer. T-458 used a synthetic Writer Probe only. Before any real send activation, validate a deterministic no-send branch at the actual sender boundary too.
7. Resolve accepted-but-undelivered handling: keep the provider acceptance event distinct from recipient delivery. A failed delivery must not be described as a customer-visible prior response; decide whether to strip assistant_response from conversational context or attach a strict visibility flag, then add a regression. Unknown delivery/read remain unknown.
8. Extend T-458 as needed for malformed/non-ISO Opt_Out, explicit false vs stale JSON true, provider status casing, multiple duplicate collisions on overlapping IDs, and missing acceptance source refs. Do not let hard suppression become optional during budget compaction.
9. Keep main workflow inactive/unpublished. No live Sheet writes, CRM/Qdrant updates, actual LLM invocation, sender execution, test messages or Phase 2. Groq unauthenticated egress 403 remains an independent blocker.

## CURRENT NEXT ACTION — close live physical-source proof and Groq, then decide main integration (2026-11-03)

1. Keep current combined candidate grZVbshtRVbwmz89 inactive. It contains exact byte-for-byte copies of current main Build Customer Context, Build Response Planning Context, Build Response Writer Context and Response Guard, plus synthetic fixture, raw-row Adapter, hard IF gate, Writer Probe and Guard Outcome Probe. Latest observed candidate version 16ffe64e-71dd-4528-8e28-404b0a27624e; 15 nodes.
2. T-456/T-457 evidence: R06 Execution 4108 = 11/11 (scope rejection, exact replay dedup, conflicting replay group removal, accepted-but-undelivered kept separate, canonical counts and copied Guard pass); R05 Opt_Out Execution 4107 = 9/9 (raw timestamp overrides stale main Automation_State false; IF blocks Writer and Guard); R01 Execution 4109 = 14/14 (six text-only unverified turns excluded; normal flow and copied Guard pass). These are synthetic candidate results, not production validation.
3. Obtain the actual raw Customer_State and CRM_Final exports or a read-only authorized header/value dump. The Gemini report's code found no raw CSV bytes; duplicate values are still unverified. Confirm AC vs AX Memory_Version, E vs BF Updated_At, Y/AV and Z/AW timestamps, AA/AY and AB/AZ status values, Q/R/S vs AG/AH/AI summary values, BD Contact_Preference and BE Opt_Out.
4. Verify Google Sheets node output with duplicate header names and current returnFirstMatch=true. Do not assume whether duplicate object keys are first/last/renamed. Confirm live BE Opt_Out timestamp value and whether BD false actually represents a do-not-contact preference or merely a contact mode.
5. Count fields: Customer_State header list has no flat Purchase_Count or Service_Count, so use nested M/N Purchase_History.purchase_count and Service_History.service_count. Do not join CRM_Final flat AA/AF unless exact user/turn scope and event-vs-snapshot semantics are proven.
6. The exact main Builder drops provider acceptance fields; Adapter must operate on raw Recent_Turns before the lossy projection. Integrate the validated strict scope/acceptance/dedup policy only after the raw physical data shape is verified. Keep delivery/read unknown absent receipt.
7. Main currently has no physical Opt_Out hard control. The candidate proves the intended control, but no main patch was made. Before any main edit, run a separate release-candidate path with actual final Writer/Guard contract and verify the no-send false branch under the exact current main topology; retain main inactive/unpublished.
8. Groq egress no-auth 403 remains unresolved. Do not attempt model calls or rotate keys until the no-auth models endpoint returns 401/2xx; therefore live LLM response quality is not yet validated.
9. Continue Phase 1 response-system gaps and acceptance tests only. Do not start Phase 2 extractor/persistence, data migration, or Product Indexer work. No Sheet/CRM/Qdrant writes, no real send/receive, no main execution/activation/publication.

Main read-back: 5JoiNHqrA5YFLnYS, version 65ad1952-07cc-4bc5-8c46-d093f8be3237, 70 nodes, inactive/unpublished, 0 triggers.

## CURRENT NEXT ACTION — test raw Opt_Out mapping with the exact main context builder, then prepare main branch splice (2026-11-03)

1. Current inactive synthetic candidate grZVbshtRVbwmz89 (13 nodes, version a2975634-912a-4399-b8b1-bb3d15b8b5d6) proves the T-453/T-454 gate and exact copied main Guard with a mock Writer. Final source-independent evidence: 4097 R05 7/7 (Strategy unaware but Gate blocks), 4098 R01 13/13, 4099 R04 9/9, 4100 final R01 13/13. T-455 copied Guard matches main code byte-for-byte.
2. Before changing main, create a separate isolated harness with the exact current main Build Customer Context code, fed by a synthetic raw row having the physical key Opt_Out with a timestamp and stale Automation_State.opt_out=false. Add only a test-first mapping from input.Opt_Out to automation_state.opt_out=true/opt_out_at/source. Verify the exact main Build Answer Context receives that state.
3. In that same isolated topology, place the deterministic gate after copied main Build Response Writer Context and before the Writer Agent slot. Gate must read upstream Build Answer Context (main passes automation_state there; Planning and Writer Context drop it). Keep Planning/Writer context exactly main-shaped (no automation_state) so Strategy cannot accidentally be the control.
4. False gate branch must bypass synthetic Writer Probe and copied exact main Response Guard entirely; true branch may run synthetic Writer Probe then copied main Response Guard. No actual LLM, no sender node, no external I/O. Current proof shows the main Guard itself passes on normal and valid-pair synthetic cases.
5. Integrate T-446 strict scoped provider-acceptance/dedup at the prior-turn boundary; test missing IDs, wrong business/customer scope, failed status, exact duplicate replay, conflicting replay, accepted-but-undelivered, and unknown delivery/read. Recent_Turns physical rows in the user audit contain six text-only items and no acceptance metadata, so these must be rejected as trusted pairs.
6. Do not change main until the isolated exact-main context-builder + gate + Guard tests pass. Then prepare a small controlled patch for main: map explicit Opt_Out from unique Customer_State header into hard control; add gate/IF before Response Writer Agent; ensure true branch keeps existing Guard; false branch bypasses Writer/Guard/send. Main remains inactive/unpublished.
7. Resolve physical-source gaps before mapping: ordered header arrays were reconstructed because no CSV bytes were found; duplicate Memory_Version AC/AD/AX, timestamp/status/summary duplicates and Google Sheets duplicate-key behavior need raw export or a safe header/value audit. Customer_State has no flat Purchase_Count/Service_Count; use nested M/N purchase_count/service_count. CRM_Final AA/AF counts require a verified user/customer/turn join.
8. Keep main bale_crm 2 inactive/unpublished; no main execution, real send/receive, Sheet/CRM/Qdrant writes, Phase 2 or migration. Groq unauthenticated egress 403 remains open; no key probes until no-auth models endpoint returns 401/2xx.

Main read-back: 5JoiNHqrA5YFLnYS, version 65ad1952-07cc-4bc5-8c46-d093f8be3237, 70 nodes, inactive, 0 triggers. Candidate: grZVbshtRVbwmz89, 13 nodes, version a2975634-912a-4399-b8b1-bb3d15b8b5d6, inactive.

## CURRENT NEXT ACTION — validate hard controls in an isolated copy of the actual main writer/Guard path (2026-11-03)

1. Current synthetic T-452/T-453/T-454 candidate grZVbshtRVbwmz89 is inactive, 11 nodes. Evidence: 4085 R01 12/12; 4086 R05 Opt_Out false branch 6/6 and Writer Probe bypassed; 4087 R04 accepted-pair true branch 8/8; 4088 final default R01 12/12. Do not confuse the synthetic Writer Probe with the real Writer Agent.
2. Current main topology read-only verified: Build Response Writer Context → Response Writer Agent → Response Guard. Main Build Response Writer Context currently omits automation_state; main Response Guard has no Opt_Out gate. Main Build Customer Context does not map physical Opt_Out/Contact_Preference from separate columns.
3. Next create a separate inactive test workflow that copies the exact current main Response Writer Context and Response Guard logic, but uses deterministic synthetic Writer output instead of Groq/LLM. Add Opt_Out timestamp mapping and an IF hard gate immediately before the Writer Agent position; false branch must bypass Writer/Guard and reach a sink verifier, true branch may invoke the synthetic Writer probe and copied Guard. No sender/provider node or external I/O.
4. Prove in that isolated exact-main-path harness: Opt_Out timestamp wins over stale JSON false; blocked case cannot reach Writer Probe, Guard or any send probe; normal allowed case reaches the Writer Probe and Guard; Guard still correctly handles valid/invalid evidence without regression.
5. Integrate T-446 scoped provider acceptance/dedup at the prior-turn input boundary. Cover wrong business/customer scope, missing provider IDs, failed sends, exact duplicate replay, conflicting replay, accepted-but-undelivered and unknown delivery/read. Preserve delivery/read as unknown absent receipt.
6. Physical source remains provisional: Gemini's reconstruction says 58 Customer_State columns A:BF / 49 CRM_Final columns A:AW but CSV search returned no raw files. Resolve duplicate actual values (Memory_Version AC/AD/AX, timestamps, statuses, summaries, Updated_At) and confirm Google Sheets duplicate-header return shape before any main mapping.
7. Count fields: the reconstructed Customer_State headers contain no flat Purchase_Count/Service_Count; use nested M/N Purchase_History.purchase_count and Service_History.service_count. CRM_Final has flat counts AA/AF but no join until exact customer/turn scope verified.
8. Verify Opt_Out BE's timestamp against a raw value/read-only source; do not assume the reconstructed value proves the live sheet. Treat non-empty timestamp as hard opt-out if confirmed.
9. Keep main bale_crm 2 inactive/unpublished and unchanged; no main execution, real send/receive, Sheets/CRM/Qdrant writes, Phase 2 or migration. Groq unauthenticated egress 403 remains open; no key probes until no-auth models endpoint returns 401/2xx.

Main read-back: 5JoiNHqrA5YFLnYS, version 65ad1952-07cc-4bc5-8c46-d093f8be3237, 70 nodes, inactive, 0 triggers. Candidate: grZVbshtRVbwmz89, 11 nodes, inactive, latest observed version 56325228-7944-4592-8d63-16cbfb5f4f83.

## CURRENT NEXT ACTION — promote tested hard controls only after main-flow acceptance gate (2026-11-03)

1. Keep T-452/T-453 synthetic evidence separate from production proof. Current candidate grZVbshtRVbwmz89 is inactive; main bale_crm 2 remains version 65ad1952-07cc-4bc5-8c46-d093f8be3237, inactive/unpublished.
2. Before main patch, confirm physical source values from a raw CSV or a safe, read-only audit. The submitted ordered headers are reconstructed (the Gemini code found no CSV bytes), and duplicate fields must be resolved by comparing values: Memory_Version AC/AD/AX, time/status duplicates, summary duplicates, Updated_At E/BF.
3. Opt_Out: the report says BE is an ISO timestamp. T-453 candidate RED 4075 0/4 then GREEN 4076 4/4 proved a non-empty Opt_Out timestamp must override stale Automation_State.opt_out=false, flow through Planning/Writer, and cause Strategy suppression. Main Build Customer Context currently ignores explicit Opt_Out; main Response Guard/send path contains no opt-out enforcement. Next add the same deterministic control to an isolated copy of the actual main response path and test that Guard/sender branch cannot emit an outbound response when opt_out=true. Do not promote to main until the isolated guard/sender control passes.
4. Recent_Turns: six real-shape items have only turn_id, customer_message, assistant_response, created_at. They have no provider/inbound IDs or acceptance provenance and must not be treated as trusted previous assistant/customer pairs. Main Build Customer Context/Build Answer Context have no provider-acceptance gate; T-446's qualification candidate is not wired. Integrate scoped accepted-pair qualification before main Builder/agents, with rejected/unverified count telemetry.
5. Count shape: Customer_State list has no flat Purchase_Count/Service_Count headers; use nested M/N JSON canonical purchase_count/service_count. CRM_Final contains flat AA/AF counts but do not merge without a validated customer/turn join.
6. Resolve duplicate Memory_Version AC vs AX (AD reportedly service title), Contact_Preference BD, and ensure timestamp/status mappings use the authoritative duplicate.
7. After isolated actual-main-path gates pass, test duplicate/conflicting IDs, wrong business/customer scope, accepted-but-undelivered, current-message correction vs old fact, complaint suppression, and budget/5-10-15 paths. Only then consider main patch; keep main inactive and unpublished.
8. No Phase 2, sheet migration/write, Qdrant/CRM write, real send/receive or main workflow execution. Groq unauthenticated egress 403 remains open; no key probes/rotation until endpoint returns 401/2xx.

## CURRENT NEXT ACTION — close live header/output ambiguities, then wire strict prior-turn qualification (2026-11-03)

1. The supplied ordered-header list is a useful reconstruction, but its own code found no CSV bytes. Keep physical mapping provisional until a raw export or read-only header/value audit confirms the live column positions and actual duplicate-column values.
2. Resolve Customer_State duplicates by value, not label alone: especially Memory_Version AC vs AX (AD is reported to contain “تعویض روغن”), timestamps Y/Z vs AV/AW, statuses AA/AB vs AY/AZ, summary columns Q/R/S vs AG/AH/AI, and Updated_At E vs BF.
3. Do not expect flat purchase/service count columns in Customer_State: the provided 58-header list has none. Use nested JSON M/N canonical purchase_count / service_count; CRM_Final has flat Purchase_Count AA and Service_Count AF, but do not merge those rows absent an exact User_ID + Turn_ID/customer scope proof.
4. Verify exact Google Sheets node return behavior for duplicate headers without reading/writing customer data unnecessarily. Current Load Customer State has returnFirstMatch=true; check whether duplicate names are overwritten, disambiguated, or otherwise lost before relying on object-key mapping.
5. Resolve Opt_Out BE as a timestamp and decide/verify the canonical hard-suppression mapping. Current main Build Customer Context does not read the explicit Opt_Out or Contact_Preference columns; a populated opt-out timestamp must not be silently discarded.
6. Integrate the T-446 strict scoped provider-acceptance/dedup gate before the main Build Answer Context. Current main has no provider-acceptance filter. The submitted Recent_Turns has six text-only items, so none can qualify as a trusted prior assistant/customer pair; Response_Status=sent is not enough. Preserve delivery/read as unknown absent receipt evidence.
7. T-452 provides synthetic joined evidence only: 4070 = 10/10 negative/source-shape; 4068 = 6/6 positive accepted pair. Extend this candidate with duplicate/conflicting ID, wrong tenant/customer scope, accepted-but-undelivered, opt-out timestamp, and current-message-versus-old-memory cases before any main patch.
8. Keep all test candidates inactive. Do not activate/publish or run the main workflow, write Sheets/CRM/Qdrant, or send/receive real messages. Groq unauthenticated egress 403 remains open; do not probe/rotate keys until the unauthenticated models endpoint returns 401/2xx.

Current main read-back: 5JoiNHqrA5YFLnYS, version 65ad1952-07cc-4bc5-8c46-d093f8be3237, 70 nodes, inactive/unpublished. T-452 candidate: grZVbshtRVbwmz89, inactive, 8 nodes.

## CURRENT NEXT ACTION — reconcile physical Customer_State headers, then join canonical keys through Strategy/Writer (2026-11-03)

1. **Physical source mapping is the blocker.** Obtain the actual current `Bale_CRM_Test_Customer_State.csv` and `Bale_CRM_Test_CRM_Final.csv` raw exports (not pasted audit text), or a Gemini read-only audit that prints the complete ordered physical headers, zero-based index, one-based index and Excel column letter. Do not infer labels from prior comments or 58-column count.
2. Audit exact raw/normalized headers: BOM, whitespace, Unicode NFKC, case-fold collisions, duplicate/blank names. For duplicate labels, enumerate all occurrences and map by physical position only after comparing values. Do not guess which duplicate is authoritative.
3. Validate exact Customer_State row values and JSON shapes by physical column: Profile, Facts, Preferences, Complaints, Current_State, Purchase_History, Service_History, Recent_Turns, Automation_State, Memory_Version, Processing_Status, Response_Status, Opt_Out, Contact_Preference, Last_Message_At, Last_Response_At. Build a table with raw header, normalized header, Excel column, type, JSON keys and target canonical field.
4. Verify `Purchase_History.purchase_count` and `Service_History.service_count` end-to-end. When source has flat columns, map only from verified exact columns into canonical nested objects; do not silently treat `total_count` as equivalent.
5. Recent turns: report per-item presence of Turn_ID, inbound_message_id, both texts, provider_message_id, accepted timestamp, trusted acceptance source ref; count only complete scoped provider-accepted pairs. `response_status=sent` alone is not acceptance proof. Compare each fixed message slot against actual item Turn_ID and exact text; resolve the contradictory claims in the pasted Nov 2 audit.
6. Verify the live `Load Customer State` node's returned shape with a read-only, safe sample if the existing authorized source can be inspected without touching or writing customer data. No live Sheet writes. If source access isn't available, explicitly mark mapping incomplete.
7. After the mapping is proven, create one new isolated no-I/O regression joining the exact canonical adapter output to current Planning Context and Writer Context; assert `purchase_count`/`service_count`, preferences, memory summary, case/complaint controls and current-fact corrections survive to Writer. Do not reuse the `total_count` fixture from earlier T-449/T-450/T-451 role-projection tests.
8. Keep all candidates inactive. Do not patch/execute/publish main `bale_crm 2`, change Sheets, activate messaging, or start Phase 2. Groq no-auth 403 remains a separate external blocker; no spare-key probes until no-auth `/openai/v1/models` returns 401/2xx.

Current main read-back: `5JoiNHqrA5YFLnYS`, version `65ad1952-07cc-4bc5-8c46-d093f8be3237`, 70 nodes, inactive/unpublished.

---
## CURRENT NEXT ACTION — downstream context caps, then canonical Customer_State mapping (2026-11-03)

1. T-450: copy current Build Response Planning Context and Build Response Writer Context into a synthetic no-I/O harness; patch both 5-item compaction caps to consume only a validated 5/10/15 window; assert preservation through both nodes.
2. T-451: correct T-449 fixtures to canonical purchase_count/service_count and test the full role-specific projection path. Do not use total_count as a substitute.
3. Build a field mapping matrix against the actual current Customer_State physical headers: direct nested JSON fields, flat fields requiring adapters, duplicates/legacy columns to ignore, and genuinely missing data. Verify the live Load Customer State return shape before implementation.
4. Keep User_ID/business_id isolation, current inbound separate from previous turns, and provider-accepted pair eligibility as hard gates. Current workbook fixture's sent status/text-only turns alone do not satisfy the newer provider acceptance contract.
5. Only after T-450/T-451 and physical mapping pass, propose a deterministic in-workflow adapter. No sheet migration or main workflow change yet.
6. Groq egress 403 remains open; no key probes until no-auth models endpoint returns 401/2xx.

## CURRENT NEXT ACTION — remove downstream five-turn caps in an isolated T-450 candidate (2026-11-03)

1. Create T-450 by copying current Build Response Planning Context and Build Response Writer Context code into a synthetic no-I/O harness; never modify main yet.
2. Derive the same validated recent window from customer.context.recent_turns.window_limit/window_reason/window_policy_warning; default 5, allow 10 only for reference_unresolved, allow 15 only for multi_hop_reference_chain, invalid/missing -> 5.
3. Replace both recursive recent_turns.items compactor caps currently hard-coded at 5 with the validated window limit. Preserve original lengths, per-speaker truncation flags, provider IDs/acceptance refs, full-text retrieval refs and metadata. Retain budget telemetry and fail-closed behavior.
4. Run 5/10/15/default/unauthorized and long-message cases through Planning Context AND Writer Context, then aggregate assertions. Only after pass should a main patch be considered.
5. T-449 already shows 25/25 durable memory projection assertions across 5/10/15, explicit current-intent correction and optional insight absent. Next later gate: persisted extractor writes/reads and conflict/supersession correctness, but no Sheet changes yet.
6. Do not modify main, Sheets, activate/publish, or send/receive real messages while tests continue.
## CURRENT NEXT ACTION — join T-446 pair qualification to T-447 Context Builder, then wait for Groq egress recovery (2026-11-03)

1. Build a separate synthetic integration harness mapping T-446's strictly accepted/deduplicated/budgeted pairs into the current-source T-447 Builder input schema. Include wrong scope, duplicate conflict, accepted-but-undelivered and long relevant pairs. No external I/O.
2. Confirm the builder output preserves provider identifiers and truncation/full-text metadata through the 17K answer budget stage, including optional-branch compaction.
3. Keep both T-446 and T-447 isolated and inactive; only after end-to-end test PASS should a main-workflow patch be proposed. Do not edit main automatically.
4. Groq remains blocked by unauthenticated Cloudflare 403 from n8n (LAX CF-Ray a54d0af388443050-LAX). Stop key/model tests until no-auth API endpoint returns 401/2xx.
5. Once egress recovers, test unused n2–n14 sequentially; map Organization_ID / Project_ID and per-model/project/org limits before Agent assignment.
6. No new Agents/models, no Google Sheets changes, no main execution, no activation/publication, no live send/receive.

## CURRENT NEXT ACTION — resolve Groq egress 403, then validate spare accounts and integrate T-446 (2026-11-03)

1. Resolve n8n outbound access to https://api.groq.com/openai/v1/models. Current no-auth GET returns Cloudflare 403 from LAX (cf-ray: a54d0af388443050-LAX). Do not spend more model calls or rotate keys until this no-auth endpoint returns 401/2xx.
2. Compare the same no-auth endpoint from user's local network and n8n. If local is 401/2xx but n8n remains 403, investigate n8n egress IP/routing/proxy or ask Groq/Cloudflare support to trace the CF-Ray. Never paste API keys into chat.
3. After reachability recovers, probe grok n2–grok n14 sequentially with one tiny synthetic request per credential; record model, status, prompt/completion usage, rate-limit headers, Groq Organization_ID and Project_ID. Only then allocate separate keys to relevant Agent model nodes.
4. Test GPT-OSS-20B vs 120B role-by-role on matched Persian cases. No new Agents until a model-quality/latency test shows a genuine benefit.
5. Rebase T-446 adapter contract into a production-shaped isolated adapter only after validating physical source IDs and persistence/idempotency/concurrency. Keep T-446 PASS_CANDIDATE; do not change main Context Builder yet.
6. Keep recent window 5 default / 10 when reference unresolved / 15 only for explicit multi-hop reference chain; token-weight turns and retain truncation metadata/full-text source refs. Never truncate current inbound text.
7. Do not change Sheets or main workflow, activate/publish, or send/receive live messages during the remaining tests.

## Additional gate — long-message-aware context packing (2026-11-03)

- The current main context projection clips prior customer/assistant text to 160/120 characters without explicit per-side truncation metadata.
- Design and test token-weighted pair budgets, source references, truncation flags and selective full-message retrieval; keep current inbound message intact.
- Long turns may consume multiple budget units and cause fewer recent pairs to be sent; do not force 15 pairs regardless of text length.

## Next actions — after current-source context and provider-acceptance regression (2026-11-03)

Read `phase-specification/117_PHASE1_RESPONSE_CONTEXT_MEMORY_AND_AGENT_CAPACITY_ARCHITECTURE_2026-11-03.md`.

1. Build/test a strict adapter that only passes fully scoped, provider-accepted Recent_Turns pairs into the current main context path; reject legacy text-only records, missing inbound IDs, cross-customer/business records, failed/unknown/ambiguous provider outcomes, and incomplete pairs.
2. Add dynamic 5/10/15 recent-window tests (5 default, 10 when useful, 15 exceptional) while keeping durable memory separate; retrieve older CRM history selectively rather than increasing every Agent's prompt.
3. Re-run context projections against the exact current source whenever the main node changes; preserve T-444 as current-source baseline (22/22).
4. Maintain T-426 provider-acceptance semantics (9/51) and add replay/idempotency + delayed delivery enrichment cases before a physical adapter.
5. Finish classifying the remaining workflow definitions from the 105-workflow catalog before declaring any spare Groq credential globally unused.
6. Instrument each actual Agent call and benchmark GPT-OSS-20B vs 120B by role; select only from measured quality, JSON validity, Persian correctness, provenance, latency and token usage.
7. Build per-credential/account reservations after mapping every credential to its underlying Groq account; avoid a single global 8K ceiling.
8. Only after these gates, propose an isolated production-shaped adapter. No Sheet schema changes or main integration yet.

## CURRENT NEXT ACTION — reconcile memory, context and model capacity before integration (2026-11-03)

Read the full architecture and evidence gate in `phase-specification/117_PHASE1_RESPONSE_CONTEXT_MEMORY_AND_AGENT_CAPACITY_ARCHITECTURE_2026-11-03.md`.

1. Rebase T-444/T-440 against the current main `Build Answer Context` source (21,019 chars); do not rely on stale copied code.
2. Update T-426 recent-turn eligibility from recipient delivery acknowledgment to successful provider acceptance; keep delivery/read as separate status.
3. Add strict recent-pair eligibility (scoped IDs, inbound message ID, both texts, provider message ID, accepted timestamp/source, replay stability). Exclude legacy text-only Recent_Turns items until an explicit adapter validates them.
4. Extend synthetic tests for 5/10/15 recent pairs, durable facts/preferences surviving rollover, source/provenance, stale-vs-current intent and selective retrieval of older CRM history.
5. Resolve credential visibility for the six MCP-inaccessible workflows before declaring any spare Groq key unused.
6. Instrument model-node prompt/completion/cached usage, elapsed time and rate-limit headers; trace actual per-scenario call paths.
7. Benchmark GPT-OSS-20B vs 120B for each relevant role; optimize prompts/output caps before adding Agents.
8. Replace the global 6K TPM helper with per-Groq-organization admission buckets after mapping credentials to actual organizations. No single global cap across distinct accounts.
9. Only after test/benchmark gates pass, propose an isolated production-shaped adapter. Keep physical Sheet mapping, concurrency and idempotent persistence as explicit gates.

No main workflow execution/edits, Sheet writes, live send/receive, activation/publication, Phase 2 execution or schema migration.

---

## Latest execution correction — prompt suite 3883 blocked before inference (2026-11-02)

The eight-case throttled synthetic prompt run 3883 ended with HTTP 403 at the first Groq Agent call. It generated no model output; do not score as prompt quality failure or pass. Large-state single-case Groq probe 3882 remains a separate successful test. Probe restored to 8 cases / 18-second spacing / alternate Groq account credential and inactive. Retry after network/VPN stability; do not change batch spacing or rotate credentials on this evidence alone.

---

## CURRENT NEXT ACTION — stabilize Groq path, measure per-agent usage, finalize capacity envelope (2026-11-02)

### Verified capacity facts
- GPT-OSS-120B context 131,072, max completion 65,536; observed organization TPM cap 8,000.
- A 429 was explicit: 6,627 used + 1,603 requested > 8,000. The cap is shared at organization scope.
- Candidate v1.1 / execution 3877: 69/69 cases, 167 assertions PASS_CANDIDATE.
- Large synthetic customer-state Groq test / execution 3882 succeeded after packing 801,525 raw chars to 3,460 chars / 1,602 estimated dynamic tokens. It retained 5 recent turns and query-relevant facts and returned valid JSON.
- Current 8-case synthetic run 3883 failed at first model call with HTTP 403 network-settings message; this is an access/network interruption, not prompt-quality evidence. Probe remains inactive and now uses eight cases with 18-second sequential batching.

### Next steps
1. Retry the eight-case suite only when VPN/network is steady; inspect all 8 case-level outputs, not just JSON parser success.
2. Add provider usage instrumentation per model node (prompt_tokens, cached_tokens, completion_tokens, total_tokens, rate-limit headers/retry-after). Current LangChain Agent result hides provider usage; do not finalize production budgets without it.
3. Trace actual route through the 14 AI Agent / 15 Groq model nodes; not every model node is necessarily invoked on every turn. Measure aggregate tokens per inbound turn.
4. Compress large static prompts and share an identical static prefix where safe; use static-first/dynamic-last ordering for GPT-OSS prompt cache.
5. Enforce one organization-wide 6K TPM target per rolling minute across the actually invoked chain, leaving 2K headroom under observed 8K; throttle/queue and honor retry-after on 429.
6. Keep complete history in CRM, pass only relevant facts, five accepted turns, current request/open cases and small summaries. Oversized current input/request requires chunk/review; never silently truncate.

No Sheet writes, main workflow execution, activation/publication, live sending/receiving, Phase 2 or Phase 4.

---

## CURRENT NEXT ACTION — Finish eight-case throttled Persian regression, then instrument actual Groq usage (2026-11-02)

### Capacity evidence
- Observed account cap: 8,000 TPM. Previous 429: 6,627 used + 1,603 requested = 8,230.
- GPT-OSS-120B model context: 131,072; max completion: 65,536. These do not override org TPM.
- Candidate v1.1 / execution 3877: 69/69 tests, 167 assertions PASS_CANDIDATE.
- Real synthetic high-volume profile test: 1,000 facts + 500 purchase + 300 service + 1,000 CRM-log records etc. Raw 801,525 chars → packed 3,460 chars / estimated 1,602 dynamic tokens; five Recent_Turns preserved; Groq returned valid JSON and a clarification request. See Spec 116.
- Main workflow has 14 AI Agents and 15 model nodes; it is inactive. Six core system prompts are about 37,490 chars (~18.7K heuristic tokens if all called uncached). Exact per-turn path is not measured.
- Prompt caching is automatic for supported GPT-OSS-120B exact prefixes; cached tokens don't count after a cache hit, but hits are not guaranteed.
- Developer plan lists 250K TPM / 1K RPM for GPT-OSS-120B; current exact Limits page must be checked before relying on it.

### Immediate next actions
1. Inspect the in-progress eight-case synthetic prompt regression execution **3883** (batch size 1, 18-second delay). Confirm all case-level outputs, JSON/provenance, and any 429/retry.
2. Restore the synthetic probe from the temporary large-state stress case to the eight-case suite, keeping it inactive. The probe currently uses the alternate existing `Groq account` credential because dedicated `Groq - CRM Questions` still reports `organization_restricted`.
3. Capture provider usage (prompt_tokens, cached_tokens, completion_tokens, total_tokens and rate-limit headers) per actual Agent/model call. The current LangChain output did not expose these in inspected executions; add instrumentation before production budget signoff.
4. Compress oversized static prompts and establish an org-wide 6K tokens-per-rolling-minute target across all actually invoked Groq nodes, reserving 2K headroom. Add queue/throttle and honor retry-after on 429.
5. Keep full history in CRM; pass only query-relevant facts, five accepted turns, active request/cases and compact summaries. Oversized current message/request must be chunked or reviewed, never silently truncated.

No Sheet writes, main workflow execution, activation/publication, real send/receive, Phase 2 or Phase 4.

---

## CURRENT NEXT ACTION — isolated production-shaped Phase 1 adapter and Groq credential resolution (2026-11-03)

### Closed
- Final strict Persian extractor prompt P01–P08 passed 8/8 (3867, 3868), including purchase-vs-delivery semantics, Persian-language value preservation and runtime-owned IDs.
- No-I/O validator/merge candidate v0.7 passed 56/56 cases / 131/131 assertions (3866). Deterministic IDs, same-turn retry stability, trusted existing-ID preservation and forged supersedes rejection are covered.
- Config parity audit also closed at 10/10 logical match (Spec 115).

### Open / next engineering sequence
1. Dedicated `Groq - CRM Questions` and `Customer State` credentials returned `400 organization_restricted`. Resolve through the authorized Groq organization owner/support, or approve the separate working `Groq account` credential for the relevant runtime. Do not change production credential assignments without owner approval. Separate credential had an 8K TPM limit and intermittent 403.
2. Create/extend only an isolated production-shaped adapter that combines the tested final Persian prompt with candidate v0.7 validator. Runtime must pass trusted scoped identity, expected State_Version, allowlisted sources and trusted current_state to ID injector. No main-workflow integration yet.
3. Test the final model output through v0.7 validator end-to-end, including generated IDs stripped/replaced, exact existing IDs reused, P02 purchase interaction/case separation, and correction supersedes validation.
4. Complete physical field mapping and concurrency/idempotency design; then propose a write adapter separately. No Google Sheets write until explicitly authorized.

### Baselines and scope
- Persian prompt workflow restored to inactive baseline version `2ef6ceed-4837-44f4-820e-2f129e7c0609`, dedicated credential, original eight synthetic cases.
- No-I/O harness v0.7 inactive; 56/131 PASS_CANDIDATE.
- Main `bale_crm 2` remains unchanged at version `65ad1952-07cc-4bc5-8c46-d093f8be3237`, 70 nodes, inactive/unpublished.
- No Sheets/CRM/Qdrant/provider I/O, no live messaging, no Phase 2/4.

See Spec 116.

---

## CURRENT NEXT ACTION — finalize Persian prompt revision and Groq credential path (2026-11-03)

### Evidence closed
- Initial eight Persian behavior scenarios P01–P08 passed after the purchase-vs-delivery prompt clarification (executions 3861/3862).
- No-I/O candidate v0.7 passed **56/56 cases / 131/131 assertions** in execution 3866. Deterministic runtime IDs, same-turn replay stability, trusted existing-ID reuse and forged supersedes rejection are covered.
- Final language-preservation/runtime-ID prompt instructions passed spot checks P02/P07/P08 (3863–3865), but not yet all eight cases.

### Active blockers / next steps
1. Dedicated `Groq - CRM Questions` and `Customer State` credentials returned `400 organization_restricted`. Resolve with Groq organization owner/support; do not rotate credentials blindly.
2. Separate `Groq account` can reach the API, but the GPT-OSS-120B request encountered 429 at 8,000 TPM (6,627 used + 1,603 requested), plus intermittent 403. Use it only as an explicitly approved temporary test credential; respect its limits.
3. Reapply the revised Persian prompt (purchase vs delivery, same-language human-readable values, no model-created IDs) to the isolated prompt test and execute full P01–P08 regression with case-level language and ID assertions.
4. Integrate v0.7 deterministic ID injection only into an isolated production-shaped adapter after trusted current_state is available. Then continue physical mapping and persistence/concurrency design.

### Scope guard
- Persian prompt workflow restored to its baseline dedicated credential and eight synthetic cases; inactive.
- Main `bale_crm 2` remains untouched, inactive/unpublished.
- No Sheets/CRM/Qdrant writes, provider sends/receives, activation/publication, Phase 2 or Phase 4.

See Spec 116.

---

## CURRENT NEXT ACTION — retry Groq probe after possible VPN/network recovery (2026-11-02)

- Latest repeat test execution **3843** still failed with HTTP 403 `Access denied. Please check your network settings.` on the Groq Agent call.
- Treat as a possible temporary VPN/network-path issue per owner guidance; no credential rotation or permission changes.
- Re-run only the inactive synthetic Persian probe after the network may have recovered; success must reach model output and then pass the 8 case-level assertions. Do not call the main workflow or enable/publish anything.
- No Sheets/CRM/Qdrant/provider messaging or production I/O.

---

## CURRENT NEXT ACTION — isolate n8n/Groq 403 after execution 3842 (2026-11-02)

- Latest n8n retry: Persian probe execution **3842** still returns HTTP 403 `Access denied. Please check your network settings.` on the Groq Agent call; no inference output.
- Public Groq status currently reports API and `openai/gpt-oss-120b` operational, so no broad Groq outage is indicated.
- Next diagnostic should compare authenticated GET `https://api.groq.com/openai/v1/models` from the user's local machine and the n8n host using the same secure credential path. Do not expose the key in chat. A 200 model list helps separate chat-completion/model permission from general API reachability; a 403 on the n8n host points to the host's egress/IP/network route or provider-side project restrictions.
- Do not rotate keys, change model permissions, or rerun the eight-case prompt repeatedly before this comparison. Keep the probe inactive; no Sheets or main workflow changes.

---

## CURRENT NEXT ACTION — Groq 403 diagnostic; config parity closed (2026-11-02)

### Closed data audit
- The ten shared Business_Profile / Business_Config_Master keys now have **10/10 logical value parity**.
- Eight are exact/type-compatible. Two are semantically equal lists represented as legacy delimited text in Business_Profile and JSON arrays in Business_Config_Master.
- Keep Business_Config_Master as the canonical structured-config candidate and Business_Profile read-only. No Sheet mutation/migration.
- Full field-specific reconciliation: Spec 115.

### Immediate next action
- Obtain the result of the local authenticated GET `https://api.groq.com/openai/v1/models` using the key already held in the user's secure local environment; never request or accept the key in chat.
- HTTP 200 plus `openai/gpt-oss-120b` present: investigate n8n host egress/network or configured credential path.
- HTTP 401: verify whether that local key is valid/revoked.
- HTTP 403: inspect Groq organization/project access, model permissions and network restrictions.
- Do not rerun the Persian prompt workflow until this blocker is diagnosed or changed. It currently has no model-quality result because executions 3839/3841 and smoke test 3840 failed before inference.

### After Groq recovery
1. Run the inactive synthetic Persian extractor prompt probe and score each case against expected delta behavior; JSON parse success alone is not a quality pass.
2. Resolve any unstable model-authored identifiers by deterministic runtime injection/validation.
3. Only then continue safe physical mapping and concurrency-safe persistence design. No Sheet writes, main execution, activation/publication, live customer messages, Phase 2 or Phase 4.

---

## CURRENT NEXT ACTION — Resolve Groq 403, then run Persian prompt quality tests (2026-11-02)

### Candidate contract status
- No-I/O harness bYak3Vn29dUg1oUA v0.6 / execution 3838 passed **53/53 cases / 113/113 assertions PASS_CANDIDATE**.
- Model-owned delta boundary is enforced: trusted identity/version/source-turn are injected by runtime; source refs must be allowlisted; source_verified requires authoritative source.
- v0.5 / execution 3837 covers provider-accepted Recent_Turns (46/102), with recipient delivery/read independent and unknown unless proven.
- No physical mapping or persistence write has been performed.

### Groq prompt probe
- Created inactive, manual-only synthetic workflow z2N88ZLolDp9z5N9 with eight Persian test cases, Groq GPT-OSS-120B, structured JSON output parser and aggregate evaluator.
- Execution 3839 with dedicated Groq - CRM Questions credential: HTTP 403 Access denied before inference.
- Execution 3841 with general Groq account credential: same HTTP 403.
- Existing credential smoke test 3840 with Customer State credential: same 403.
- No model output or prompt-quality result exists. Workflow restored to the dedicated CRM Questions credential; inactive.
- Groq docs classify 403 as Forbidden/permission restriction and note org/project model permissions can block a model. The generic message does not determine whether the restriction is network/egress or Groq project/organization settings.

### Immediate owner-side diagnostic
Run the Groq Models API GET test from a trusted local machine using the key already stored in Groq settings; do not paste the key into chat:
`curl https://api.groq.com/openai/v1/models -H "Authorization: Bearer $GROQ_API_KEY"`
- HTTP 200: key can reach Groq from local network; n8n host egress/network or its configured credential path remains the likely blocker.
- HTTP 401: key invalid/revoked.
- HTTP 403: inspect Groq organization/project access/permissions and network restrictions.
Also confirm that `openai/gpt-oss-120b` is allowed by both organization and project model limits. Do not rotate or expose keys without diagnosis.

### Parallel next steps
1. Only remaining Gemini sheet check: typed value parity across the 10 shared Business_Profile / Business_Config_Master keys; no values printed.
2. Once Groq access is restored, run synthetic Persian cases and inspect case-level failures before accepting prompt quality.
3. Design concurrency-safe persistence and final physical mapping only after the prompt passes. No Sheet writes, main execution, activation/publication, Phase 2 or Phase 4.

---

## CURRENT NEXT ACTION — Build the model-owned Persian delta envelope and test synthetic scenarios (2026-11-02)

Latest audit is reconciled; see Spec 113. The provider-accepted Recent_Turns lifecycle and separation from recipient delivery/read are now recorded in Spec 107/109 and verified in candidate v0.5 / Spec 114.

### Current evidence
- Isolated candidate workflow bYak3Vn29dUg1oUA, inactive, 2 nodes, no credentials/external I/O.
- Execution 3837: **46/46 cases / 102/102 assertions PASS_CANDIDATE**.
- Recent_Turns now uses provider send acceptance + returned provider message ID + accepted timestamp/source. Recipient delivery/read stay independent and unknown unless authoritative evidence arrives.
- Failed/unknown send is excluded; ambiguous send outcome has no blind retry.
- Accepted Response Builder baseline is 44 groups / 542 assertions PASS_SCOPED through T-494. Candidate counts remain separate.

### Remaining Gemini check
Only perform typed value parity across the 10 Business_Profile fields shared with Business_Config_Master. Report per-field type compatibility and aggregate equal/different/blank/type-mismatch counts only. Do not print values. No full workbook re-audit.

### Next engineering sequence
1. Freeze logical state-delta schema and send/delivery/read lifecycle.
2. Make the LLM output only the model-owned delta (extraction_status, delta, provenance/warnings/diagnostics). Trusted Business_ID, Customer_ID, Turn_ID, Inbound_Message_ID and expected State_Version must be injected by deterministic runtime code, never authored by the model. Reject model attempts to supply/override those fields.
3. Validate source references against trusted current-turn and business-evidence references; the model must not invent source refs or elevate customer-reported events to source_verified.
4. Build a minimal Persian extractor prompt using only current customer message, Guard-approved final response, compact prior state and trusted evidence list. Test on synthetic Persian scenarios for purchase, service, complaint, support, praise, correction, preference, multi-part request and ambiguous follow-up.
5. Only after the prompt/output contract is stable, design the persistence adapter and concurrency strategy. Do not write to physical sheets until original column mapping, identity resolution and serialization are approved.

No main workflow execution, Sheets writes, provider sends, activation/publication, Phase 2 or Phase 4.

---

## Phase 1 update — 2026-11-02

The latest Gemini supplemental report is reconciled in the current conversation. Recent_Turns has six legacy text items but no inbound IDs or outbound send evidence; fixed slots have zero complete pair matches. BD/BE/X consent mapping remains unresolved; BE is equal to Last_Response_At. Ten Business_Profile keys match Business_Config_Master headers, but value parity remains untested. Strict CSV parsing reported no csv.Error or width mismatches. Live Sheet metadata remains unavailable.

Design refinement: distinguish provider send acceptance from recipient delivery/read. A successful Bale sendMessage response returning a Message may populate the five-turn conversational window as send_status=accepted, while recipient_delivery_status and recipient_read_status remain unknown unless authoritative evidence exists. Legacy Last_Response_At stays read-only; use distinct canonical accepted/delivered timestamps. Candidate v0.4 / execution 3835 does not test this revised rule and needs v0.5 coverage before any write proposal.

Next: run a narrow ten-field Business_Profile vs Business_Config_Master typed value-parity check, then update the no-I/O candidate for provider-accepted Recent_Turns semantics. Phase 1 only; no Sheet writes, main execution, Phase 2 or Phase 4.

---

## CURRENT NEXT ACTION — Correct contradictory audit aggregates, then freeze Phase 1 schema and build Persian extractor (2026-11-02)

See Specs 111 and 113 for schema and supplemental-audit reconciliation; Spec 114 records the no-I/O extractor-envelope validator.

### Current candidate evidence
- Isolated workflow bYak3Vn29dUg1oUA, inactive/unpublished, 2 nodes, no credentials or external I/O.
- Execution 3835: **42/42 cases / 87/87 assertions PASS_CANDIDATE**.
- Covers event/state separation, Conversation_ID-scoped idempotency, async delivery replay, recent-turn proof/clipping, provenance and merge invariants, plus strict extraction-envelope validation against trusted identity and state version.
- No Groq/LLM call was made, and no Persian extraction quality is claimed. Accepted Response Builder remains 44 groups / 542 assertions through T-494.

### Immediate next step
Run the narrow Gemini correction audit, not a general re-inventory:
1. Recent_Turns item keys and exact fixed-slot equality with both items[0:5] and items[1:6], plus reverse alignment; aggregate counts only.
2. BD/BE/X and CRM_Final Opt_Out reconciliation, including BE vs Customer_State AW; no raw values.
3. Business_Profile key list plus value-level equality/mismatch/blank counts against matching Business_Config_Master fields.
4. CSV parse with csv.reader(..., strict=True), actual csv.Error count and line_num.
5. Live protection/formula metadata only if direct Sheets access is available; otherwise mark unavailable.

After the report:
- Freeze logical schema and lifecycle semantics; decide if provider send acknowledgement (Bale sendMessage returning a Message) is sufficient for Recent_Turns eligibility without calling it recipient-delivered/read. No change to Last_Response_At policy without owner decision.
- Build actual lightweight Persian extractor prompt/agent against fixed schema; identity and State_Version remain outside model control.
- Test model outputs with synthetic Persian cases and adversarial invalid output, without Sheets/provider I/O.
- Decide concurrency-safe persistence before any physical write proposal.

Bale Bot API idempotency key: Business_ID + Channel + Channel_Account_ID + Conversation_ID + Inbound_Message_ID; Platform_User_ID remains the separate Identity_Map key. Official public Bot API does not document outbound recipient-delivery/read receipts in the reviewed surface.

No main workflow execution, Sheets write, send/receive, activation/publication, Phase 2 or Phase 4.

---

## CURRENT NEXT ACTION — Correct contradictory aggregates, then freeze Phase 1 and build the production-shaped extractor (2026-11-02)

Reconciliation and corrections are recorded in Specs 111 and 113. Option B remains the target logical architecture; Phase 2 and Phase 4 remain out of scope.

### Corrected audit decisions
- Recent_Turns reports six historical text pairs but the displayed code output lists only turn_id/created_at/customer_message/assistant_response; inbound_message_id count is zero; delivery_status/receipt/source is absent. The prose claim of six items with inbound IDs and five exact fixed-slot matches contradicts the visible output. Treat all six as legacy/unconfirmed until the alignment is rechecked.
- max_turns=20 is not the Phase 1 target; canonical limit remains five.
- Customer_State BE is timestamp-equal to Customer_State AW (Last_Response_At), so BE is not accepted as Opt_Out. The code says X.opt_out is Boolean false and X.contact_preference is null; later prose reverses these. BD/X contact semantics remain unresolved. CRM_Final AW is Boolean false in the six supplied legacy snapshots but does not by itself define consent policy.
- Business_Profile code output says 10/10 keys match Business_Config_Master headers; later prose says seven and lists different keys. Confirm value-level parity before deciding if it is merely a legacy view. Business_Config_Master remains canonical config source candidate.
- CSV row widths match, but csv.reader was not called with strict=True and parse error counts were hardcoded. Parser syntax audit is still open.
- CRM_Final IDs and order are unique/chronological across six rows, but the six-row sample is insufficient for multi-customer guarantees.
- Bale official Bot API states Message.message_id is unique inside a Chat, and successful sendMessage returns a sent Message. Do not treat this as recipient delivery/read proof. Use Conversation_ID (Chat.id) in event idempotency.

### Candidate evidence
- Spec 112 / isolated workflow bYak3Vn29dUg1oUA / execution 3834: **26/26 cases, 67/67 assertions PASS_CANDIDATE**.
- Event idempotency uses Business_ID + Channel + Channel_Account_ID + Conversation_ID + Inbound_Message_ID.
- Recent_Turns requires complete inbound identity and authoritative delivery receipt/time/source; legacy turns without it are excluded.
- This is merge/lifecycle evidence only; no live LLM, physical mapping, provider receipts or concurrency proof.
- Accepted Response Builder remains 44 groups / 542 assertions through T-494; do not combine counts.

### Immediate next step
Ask Gemini to rerun only:
1. Recent_Turns item key/count profile and exact fixed-slot equality against both items[0:5] and items[1:6], plus reverse alignment, reporting aggregate pair-match counts only.
2. BD/BE/X and CRM_Final Opt_Out type/equality reconciliation, including BE vs Customer_State AW; no raw values.
3. Business_Profile key list and value-level equality/mismatch/blank counts against matching Business_Config_Master fields.
4. CSV parse with csv.reader(..., strict=True), actual csv.Error count and reader.line_num; do not hardcode parse_errors or dropped rows.
5. Live protection/formula metadata only if direct live Sheets access is available; otherwise mark unavailable.

After this:
- Freeze physical mapping as legacy-read-only where unresolved; no ambiguous write targets.
- Freeze logical schemas and lifecycle enums.
- Build the production-shaped extractor output validator (malformed JSON/schema/type rejection) and merge candidate with synthetic tests.
- Decide if successful Bale send acknowledgement is sufficient for Recent_Turns inclusion, while preserving recipient-delivery/read as separate unknown states. Do not change Last_Response_At policy without owner decision.
- Decide persistence serialization/transaction architecture before any physical sheet write.

No main workflow execution, Sheets mutation, sender/receiver changes, activation/publication, Phase 2 or Phase 4.

---


## CURRENT NEXT ACTION — Bounded Gemini audit, then Phase 1 schema freeze and production-shaped extractor (2026-11-02)

The owner supplied a 35-CSV inventory and a detailed read-only audit. See Spec 111: phase-specification/111_PHASE1_OWNER_AUDIT_RECONCILIATION_AND_LIFECYCLE_DECISIONS_2026-11-02.md for evidence, corrections, static n8n read-back, and refined lifecycle invariants.

### Key decisions
- Phase 1 only; Phase 2 and Phase 4 remain out of scope.
- Option B is the target logical architecture: Identity_Map + Conversation_Log + versioned Customer_State + Business_Config_Master.
- Option A survives only as a legacy read/compatibility adapter; no physical writes to duplicate legacy columns.
- Customer_State duplicate fields Q/AG, R/AH, S/AI, Y/AV, Z/AW, AA/AY, AB/AZ, AC/AD/AX, E/BF remain unresolved; AD is not a Memory_Version target; BD/BE/X opt-out/contact semantics remain ambiguous.
- Current Recent_Turns shape (reported count=6, max_turns=20) is not accepted. Target is max five complete delivered exchanges.
- CRM_Final is a hybrid event + customer snapshot history. Response_Status=sent is not delivery evidence.
- Main Load Customer State and subworkflow CRM Lookup both filter only by User_ID; CRM Lookup returns all matching rows. Main remains inactive/unpublished; no execution/write occurred.
- Keep inbound receipt, response preparation, provider acceptance, delivery confirmation, extraction and state commit as separate lifecycle dimensions. A state delta can be committed without treating the response as delivered.
- Sheets-only atomic version compare-and-set is not assumed; a single-writer/queue or transactional persistence strategy must be tested before real writes.

### Immediate next step
Ask Gemini to run the bounded supplemental, read-only checks supplied in the current conversation. It must only inspect Recent_Turns.items, BD/BE/Automation_State semantic/type reconciliation, CRM_Final event-ID/order/snapshot variation, Business_Profile key overlap, strict CSV parsing, and live-sheet metadata only if available. No broad re-inventory or values/IDs/messages in output.

Candidate harness already created and executed (Spec 112): execution 3830 passed 23/23 cases and 64/64 assertions as PASS_CANDIDATE. It is a deterministic merge/lifecycle harness using synthetic deltas, not live LLM extraction or physical Sheet writes.

After the Gemini report:
1. Reconcile Recent_Turns.items, opt-out/contact semantics, CRM_Final event vs snapshot fields, Business_Profile key overlap and strict CSV parsing.
2. Freeze the final logical schema and lifecycle enums; extend the candidate harness only for genuinely new edge cases.
3. Decide and test the serialization/transaction strategy for Customer_State writes; a version check alone is not atomic.
4. Build the production-shaped isolated extractor candidate (including model-output validation) without Sheets/provider I/O.
5. Only after that candidate passes, submit a separate physical mapping/write proposal for owner approval.

No main workflow execution, sheet mutation, activation/publication, sender/receiver changes, Phase 2, or Phase 4 work.

---

## NEXT ACTION — Reconcile Phase 1 schema with V2 baseline and original physical columns (2026-11-02)

The Response Builder is complete/frozen at T-500. The owner has explicitly directed that the remaining current scope is the Phase 1 Essential State Extractor and fast Customer_State update. Phase 2 comprehensive extraction/deep analysis and Phase 4 are outside this task.

### Current design baseline
- Spec 107: extraction/merge safety contract.
- Spec 109: canonical schema candidate reconciled with the existing synthetic V2 workbook.
- Spec 108: detailed field sub-schemas and original physical-column gap map.
- Existing V2 workbook CRM_Test_Data_Pack_V2.xlsx contains 13 synthetic tabs, including V2_Identity_Map, V2_Customer_State, V2_Conversation_Log, V2_Purchase_History and V2_Field_Crosswalk. Its V2_Adapter_Fixture_Pack contains 18 synthetic fixtures. Reuse the structure and relevant fixtures; do not import/overwrite original tabs and do not claim V2 fixture rows are operational truth.
- T-430 already passed exact-one-active config resolution in a synthetic no-I/O candidate (14/14 cases, 26/26 assertions, execution 3479). Reuse; do not repeat unchanged. Owner-provided CSV audit now reports the one observed Business_Config_Master row has config_status exactly active; multi-business uniqueness remains unproven.

### Confirmed blockers in original physical shape
- Customer_State: 58 supplied columns, duplicate column names and unresolved write precedence; no approved canonical Business_ID/Customer_ID identity bridge in the original reported headers.
- CRM_Final: 49 supplied columns, mixed event rows and repeated customer snapshots; no explicit canonical channel identity, idempotency key or Delivery_Status in the reported headers.
- Business_Config_Master: 20 unique headers, one data row; business_id present. config_status value in the live row not supplied.
- Main static graph: Identify Business hardcodes A001; Load Customer State filters User_ID only and returns first match. Main version 65ad1952-07cc-4bc5-8c46-d093f8be3237, 70 nodes, inactive/unpublished; no state-write or sender branch proven; Guard has no outgoing edge.

### Next bounded steps
1. Reconcile Spec 109 against original 58/49-column physical maps and determine which current fields can be safely reused, which are legacy-only, and which are genuinely missing.
2. Resolve physical duplicate precedence (Customer_State Q/AG, R/AH, S/AI, Y/AV, Z/AW, AA/AY, AB/AZ, AC/AX; AD; BD/BE) without using header-name-only object mapping.
3. Finalize identity resolution (Business_ID + Channel + Channel_Account_ID + Platform_User_ID → Customer_ID); no first-row or User_ID-only fallback.
4. Reuse the V2 synthetic fixtures as a source pool, then build a compact Phase 1 extractor delta/merge/idempotency harness. Count only newly accepted assertions; no unchanged Response Builder/T-430 reruns.
5. Prepare isolated no-I/O fast-state candidate and test response lifecycle/delivery statuses.
6. Only after schema and candidate acceptance, decide whether Google Sheets can meet write concurrency/idempotency requirements and request separate approval for physical writes.

**No manual action is required from the owner at this moment.** Later, a narrow read-only report may be needed for the actual config_status value and JSON/duplicate-column semantics if not already available in the owner-provided source exports. Do not modify Sheets, execute main, activate/publish, send/receive real messages, start Phase 2 or inspect/modify Phase 4.

## NEXT ACTION — Phase 1 Essential State Extractor schema and safe CRM update (2026-11-02)

The Response Builder is complete and frozen at T-500. The owner has now explicitly defined the next work within **Phase 1**: extract only the essential customer-state delta required for the next answer and update the customer’s current CRM state quickly. This supersedes the older instruction to wait before any extraction, but only for this minimum fast-path update.

**Do not start Phase 2 full-history extraction or deep customer analysis. Phase 4 is independent and outside this task.**

### Current evidence and blockers
- Logical proposal and acceptance contract: [Spec 107 — Phase 1 fast customer-state extraction](phase-specification/107_PHASE1_FAST_CUSTOMER_STATE_EXTRACTION_CONTRACT_2026-11-02.md).
- Current state/history models: specs 02, 12, 37, 80 and physical mapping spec 83.
- Business_Config_Master audit supplied by owner: 20 unique headers A:T, one data row; business_id present, config_status semantics unresolved. greeting_enabled / emoji_enabled / offer_help are behavior flags, not active-business status.
- Customer_State mapping: 58 physical columns, with duplicate headers and unresolved write precedence (Q/AG, R/AH, S/AI, Y/AV, Z/AW, AA/AY, AB/AZ, AC/AX), mislabeled AD, and ambiguous BD/BE.
- CRM_Final: 49 supplied columns; event fields and repeated customer snapshots are mixed. Business/channel/canonical identity and Delivery_Status are not explicit in the reported header set.
- Fresh main static read-back: Identify Business hardcodes A001; Load Customer State filters User_ID only and returns first match. Main remains version 65ad1952-07cc-4bc5-8c46-d093f8be3237, 70 nodes, inactive/unpublished; no sender or state-write path is proven and Response Guard has no outgoing connection.

### Ordered next steps
1. **S1 — Logical schema freeze:** classify every proposed field as required / conditional / out-of-scope, define JSON sub-schemas, enums and provenance.
2. **S2 — Physical map:** map Customer_State and CRM_Final current columns to the logical schema. Resolve duplicate precedence, AD/BD/BE semantics, current-response/delivery meanings and required identity fields. Preserve existing data; no header deletion/rename/reorder.
3. **S3 — Identity/config gate:** replace the conceptual A001/User_ID-only assumptions with a trusted Business_ID + Channel + Channel_Account_ID + Platform_User_ID → Customer_ID contract. Define the accepted config_status values before treating any row as active.
4. **S4 — Synthetic extractor and merge harness:** test complaint/support/request/need/preference/purchase-or-service evidence; explicit vs inferred; customer-reported vs source-verified; no-change; conflicts; retry/idempotency; state version; five completed exchanges; and data preservation on failure.
5. **S5 — Isolated fast-path candidate:** implement a lightweight extractor + deterministic validator/merger with no Sheets/CRM/channel I/O; test the final Guard-approved answer and route envelope.
6. **S6 — Physical write readiness:** only after S1–S5 pass, assess Google Sheets concurrency/idempotency limitations and prepare a separately authorized narrow write/read-back change.

**Safety:** no physical Sheet changes, no CRM writes, no main execution, no activation/publication, no real send/receive, no Product Indexer work, no Phase 2 or Phase 4 work until the corresponding scope is separately approved.

## NEXT ACTION — deterministic Response Builder frozen; await owner scope (2026-11-02)

The deterministic Response Builder integration is **COMPLETE / FROZEN at T-500**. Final execution 3802 passed 39/39; post-Guard parity executions 3805 passed 18/18 and 3806 passed 17/17. Main/candidate read-back confirms exact parity for the three Context nodes and Response Guard.

- Main bale_crm 2: version 65ad1952-07cc-4bc5-8c46-d093f8be3237, 70 nodes, inactive/unpublished, activeVersionId null. No main workflow execution has occurred. Response Guard remains terminal/disconnected.
- Clean candidate: JLpDY9SJyhTOibIa version a2b7cd37-f0b7-4fc0-8a80-f7da00413ad1, 10 nodes, inactive/unpublished, fixture/mocks/Strategy/Writer/verifier restored to clean T-494 baseline.
- Accepted baseline remains 44 groups / 542 assertions through T-494. T-495/T-498/T-500 are regression/final confirmations and are not double-counted.

**Stop further synthetic test IDs.** Do not activate or publish main, execute main, connect sender/receiver, add live-provider I/O, CRM writes or booking/actions. Do not begin the separate data-extraction/customer-state persistence component or Phase 2 until the owner gives its specific instructions. Production release remains not approved because the live/provider, transport/persistence and additional-domain gates are separate.

---

## Immediate next action — finite Response Builder closure boundary reached (2026-11-02)

- T-495 regression bundle is **PASS_SCOPED, 119/119** across seven cases; no accepted-count change.
- T-496 narrow D6 Context integration is **PASS_SCOPED**. Main `bale_crm 2` current draft version **089514b7-43e2-47aa-b733-9556ce3d9303**, inactive/unpublished, 70 nodes. Only Build Answer Context, Build Response Planning Context and Build Response Writer Context were changed.
- T-497 static audit is **PASS_SCOPED**: three exact Context nodes match the isolated candidate; graph connections, node names and count remain unchanged. Main was not executed.
- T-498 mirror regression is **PASS_SCOPED, 187/187** across ten unique cases (3781, 3782, 3783, 3784, 3785, 3787, 3789, 3791, 3793, 3795). Duplicate confirmations 3786, 3794, 3796, 3798, 3799 and 3801 are not double-counted.
- T-499 count reconciliation is complete: accepted suite remains **44 groups / 542 assertions PASS_SCOPED** through T-494. T-495/T-498 reruns do not inflate totals.
- T-500 final synthetic check 3801 passed 21/21; T-497 static main read-back also passed. The finite horizon has been reached.
- **Do not activate or publish main.** Full Response Builder closure is blocked: four T-495 Guard fixes are still candidate-only; main Guard lacks those markers and has no outgoing connection (Writer Agent is its only incoming source). T-496 explicitly excluded Guard/routing changes. Independent live/runtime release gates remain partial/blocked.
- The next change requires explicit scope approval for a separate Guard integration/routing task, with a fresh main snapshot and candidate regression. Until then, stop creating further synthetic test IDs; no Phase 2, CRM persistence, extraction, Product Indexer or live send/receive work.
- Snapshots: `backups/bale_crm_2_t496_pre_integration_main_2026-11-02.json`, `backups/bale_crm_2_t496_post_integration_main_T497_readback_2026-11-02.json`, `backups/bale_crm_2_t498_final_clean_candidate_2026-11-02.json`.

---
---

## Immediate next action — T-495 full pre-integration deterministic regression bundle (2026-11-02)
---

## Immediate next action — T-495 full pre-integration deterministic regression bundle (2026-11-02)

- Current accepted suite: **44 groups / 542 assertions PASS_SCOPED**. T-494 Execution **3746**, 39/39 accepted.
- Candidate after T-494 cleanup: `JLpDY9SJyhTOibIa`, version **0fac2736-3e2c-4a93-8d15-4aed202e81ef**, inactive/unpublished, 10 nodes. T-492 clean fixture/mocks restored; T-494 verifier retained; Planning/Writer now pass purchase_history and service_history separately; T-493 Guard greeting/complaint safety fixes remain.
- Main `bale_crm 2` remains **324105a6-55fb-40f4-a1ae-913474dedbbb**, inactive/unpublished, 70 nodes; Guard terminal/disconnected.
- T-495 must run the fixed critical pre-integration regression bundle from T-444 through T-494 against the candidate, including domain scoping, exact source/provenance, CRM ask-now authorization, greeting/complaint safety, mixed Product/Service/history, context caps, omission/partial semantics and final Guard. Previously accepted groups are regressions only and are not recounted as new groups.
- Use candidate-only synthetic data and mocked Agent outputs, with no live provider, sender, external I/O, CRM writes or execution of main. Snapshot before mutations, inspect every relevant node output and final verifier, and clean fixture/mock nodes afterward.
- Only after T-495 passes may T-496 narrow D6 integration into main be considered. Main remains inactive/unpublished and must not be executed. T-500 remains illustrative, not mandatory; stop earlier once deterministic acceptance is complete.
- Correct current MCP execution tool names remain `get_workflow_execution`, `search_workflow_executions`, and `prepare_workflow_pin_data`.

---

## Completed action — T-494 mixed Product + Service + purchase-history integration regression (PASS_SCOPED; 2026-11-02)

- Current accepted suite: **43 groups / 503 assertions PASS_SCOPED**. T-493 Execution **3741**, 24/24 accepted.
- Candidate after T-493 cleanup: `JLpDY9SJyhTOibIa`, version **fadfb1f8-838c-4a75-bc93-0a05c1df173f**, inactive/unpublished, 10 nodes. T-492 clean fixture/mocks restored exactly; T-493 verifier retained; T-493 Writer Context greeting-only/complaint suppression and final Guard fixes retained.
- Main `bale_crm 2` remains **324105a6-55fb-40f4-a1ae-913474dedbbb**, inactive/unpublished, 70 nodes; Guard disconnected.
- T-494: test a genuinely mixed request with requested Product and Service evidence plus relevant purchase history. Verify each domain is independently scoped, the correct Product and Service rows/fields preserve exact IDs and provenance, purchase-history context remains distinct from catalog evidence, and distractor/history rows cannot leak into the wrong domain or support unrelated claims.
- Candidate-only synthetic/no-I/O, mocked agents, explicit assertions, pre-run snapshot, final Guard inspection and cleanup. Do not execute main, live providers, external I/O, senders or CRM writes.
- Correct current MCP execution tool names are `get_workflow_execution`, `search_workflow_executions`, and `prepare_workflow_pin_data`; do not use the obsolete aliases `get_execution`, `search_executions`, or `prepare_test_pin_data`.
- T-500 remains illustrative, not mandatory; stop earlier when deterministic acceptance criteria are complete.

---


## Completed action — T-493 greeting and open-complaint safety regression (PASS_SCOPED; 2026-11-02)

- Current accepted suite: **42 groups / 479 assertions PASS_SCOPED**. T-492-A Execution **3727**, 15/15, and T-492-B Execution **3728**, 14/14; 29 unique assertions accepted in one two-case test group.
- Candidate after cleanup: JLpDY9SJyhTOibIa version **49850f38-f363-4a46-a162-5aa36ab88ce1**, inactive/unpublished, 10 nodes. T-492 fixture/Mock/Strategy/Writer restored exactly to clean baseline; T-492 verifier retained; Writer Context and Guard ask_now authorization fixes retained.
- Main bale_crm 2 remains unchanged at **324105a6-55fb-40f4-a1ae-913474dedbbb**, inactive/unpublished, 70 nodes; Guard disconnected.
- T-493 should combine greeting-only handling with an open customer complaint: no unsupported retrieval facts or fabricated CRM questions, no sales/upsell pressure, and sales_intensity remains none. Check both direct-reply gating and final Guard safety.
- Candidate-only synthetic/no-I/O execution, pre-run snapshot, final-output inspection and cleanup. Do not execute main.
- T-500 remains illustrative, not mandatory; stop earlier if deterministic acceptance criteria are complete.

---


## Immediate next action — T-492 clarification and CRM ask-now authorization regression (2026-11-01)

- Current accepted suite: **41 groups / 450 assertions PASS_SCOPED**. T-491 Execution **3726**, 16/16 accepted; Execution 3725 (15/16) excluded because the verifier incorrectly assumed the unselected row must not remain in Answer Context.
- Candidate after cleanup: JLpDY9SJyhTOibIa version **e7fc3d55-0a0b-4e8c-89ef-13b2c2a83fa8**, inactive/unpublished, 10 nodes; T-491 fixture/Mock/Strategy/Writer restored exactly to clean baseline; T-491 verifier retained; Writer Context and Guard approval/provenance fixes retained.
- Main bale_crm 2 remains unchanged at **324105a6-55fb-40f4-a1ae-913474dedbbb**, inactive/unpublished, 70 nodes; Guard disconnected.
- T-492 should exercise ambiguous Product reference and ask-now authorization together: candidate prices/stock must remain suppressed; only a question explicitly approved and normalized in Writer Context may reach Guard. Deferred/unapproved CRM questions must not be promoted; if Writer approval is null, Guard must not resurrect a date/time or product clarification question.
- Candidate-only synthetic/no-I/O execution, pre-run snapshot, explicit assertions, final Guard inspection and cleanup. Do not execute main.
- T-500 remains illustrative, not mandatory; stop earlier when deterministic acceptance criteria are complete.

---

## Immediate next action — T-491 comparative-claim negative control after compaction (2026-11-01)

- Current accepted suite: **40 groups / 434 assertions PASS_SCOPED**. T-490 Execution **3720**, 17/17 accepted. Execution 3719 (16/17) excluded only because its Writer compaction assertion was over-prescriptive; corrected to require no unnecessary Writer compaction.
- Candidate after cleanup: JLpDY9SJyhTOibIa version **c11f0cbd-2f37-4f3e-9f51-7b5bb1e33060**, inactive/unpublished, 10 nodes. T-490 fixture/Mock/Strategy/Writer restored exactly to clean T-486 baseline; T-490 verifier retained; T-488 Writer Context and Guard fixes plus exact-size telemetry retained.
- Main bale_crm 2 remains unchanged at **324105a6-55fb-40f4-a1ae-913474dedbbb**, inactive/unpublished, 70 nodes; Guard disconnected.
- T-491 should inject an unselected distractor and/or uncited same-row quality field after compaction, then have Strategy/Writer attempt to use it. Guard must suppress comparative claim, remove unsupported evidence, reconcile covered/unresolved requests and remain partial/review_required. Preserve any valid selected-row evidence only when its exact field is cited and survives.
- Candidate-only synthetic execution, pre-run snapshot, read-back and cleanup. Do not run main.
- T-500 remains an illustrative planning horizon, not mandatory; stop earlier if acceptance is complete.

---

## Immediate next action — T-490 Guard positive control after safe compaction (2026-11-01)

- Accepted suite: **39 groups / 417 assertions PASS_SCOPED**. T-489 Execution **3711**, 17/17 accepted. Execution 3710 (16/17) excluded only because the fixture omitted test_only marker.
- Candidate after cleanup: JLpDY9SJyhTOibIa version **1dffdc13-ccd3-41f4-90ba-57cd1f98ee4a**, inactive/unpublished, 10 nodes; clean T-488 baseline fixture/Mock/Strategy/Writer restored; T-489 verifier and T-488 Writer Context/Guard fixes retained.
- Main bale_crm 2 remains unchanged at **324105a6-55fb-40f4-a1ae-913474dedbbb**, inactive/unpublished, 70 nodes, Guard disconnected.
- T-490: positive control for a requested Product record whose exact ID and explicit comparative field survive safe compaction. Guard should retain the supported Product claim, evidence, covered status and answer completion; no distractor or partial status may spill in from an unrelated/optional branch. Candidate-only synthetic/no-I/O.
- T-500 remains an illustrative horizon, not a required count; stop earlier when deterministic acceptance criteria are complete.

---

## Immediate next action — recover n8n MCP, then run T-489 (2026-11-01)

- Accepted suite remains **38 groups / 400 assertions PASS_SCOPED**; T-488 Execution 3709, 20/20 accepted. T-488 cleanup candidate last confirmed e545a2d7-e58f-478e-80de-b1f35533c96f, inactive, 10 nodes; main remains inactive/unchanged.
- T-489 preparation has not modified the workflow. The initial live read, list_tags and repeated candidate read all returned UNAVAILABLE. No T-489 backup exists yet; the call failed before mutation.
- After MCP reconnects: list_tags, read candidate and verify version; take snapshot; stage T-489:
  - Product required complete: source/included/omitted 1/1/0.
  - Service required partial: 1/0/1; no service rows retained.
  - Writer mock deliberately claims positive Service availability and marks service_availability covered/complete while Product comparison remains valid.
  - Guard must suppress unsupported Service claim, retain Product claim/evidence, remove service_availability from covered_requests, keep it unresolved, set partial/review_required, disclose required retrieval incomplete and not append a booking question.
- Execute only candidate; inspect final Guard; then restore fixture/mocks to T-488 clean baseline. Main must not be executed or changed.

---

## Immediate next action — T-489 Guard handling of partial/degraded required retrieval (2026-11-01)

- Accepted suite: **38 groups / 400 assertions PASS_SCOPED**. T-488 Execution **3709**, 20/20 PASS. Excluded 3707 (Writer Context TDZ error) and 3708 (Guard reintroduced the raw Planning booking question despite Writer approval=null).
- Candidate after cleanup: JLpDY9SJyhTOibIa version **e545a2d7-e58f-478e-80de-b1f35533c96f**, inactive/unpublished, 10 nodes. T-488 fixture, Mock, Strategy and Writer Agent restored to clean T-486 baseline; Writer Context sourceData-order fix, retained-source filtering, Guard Writer-approved ask_now gate and 20-assertion T-488 verifier retained.
- Main bale_crm 2 remains unchanged: version **324105a6-55fb-40f4-a1ae-913474dedbbb**, inactive/unpublished, 70 nodes, Guard disconnected.
- T-489: synthetic cases where required retrieval is partial/truncated or omitted; Guard must not mark unsupported portions complete/covered solely from surviving distractors, must retain truthful unresolved/review status, and must not cross-attribute evidence. Predeclare verifier assertions; execute candidate only; inspect final guard.
- T-500 is only an illustrative horizon. Stop earlier if deterministic acceptance is complete; no endless test expansion.

---

## Immediate next action — complete T-488 Guard question authorization (2026-11-01)

- Accepted suite remains **37 groups / 380 assertions PASS_SCOPED**; T-488 is not accepted yet.
- Candidate last confirmed after fixing Writer Context TDZ: 1aaa95ba-c717-439f-94f3-1d998a32d835, inactive/unpublished, 10 nodes. T-488 fixture and 19-assertion verifier remain staged. Main remains inactive/unchanged.
- Execution 3707 failed due sourceData TDZ in Writer Context; fixed and read back. Execution 3708 n8n success and 19/19 verifier, but excluded: final Guard reintroduced raw Planning crm_questions.ask_now (booking date/time question) after Writer Context had suppressed it.
- First n8n recovery action after rate limit: read latest candidate version and snapshot. Then change Guard question authorization from raw Planning crm_questions.ask_now to filtered Build Response Writer Context.crm_question_decision.ask_now. Add a final-output assertion that no booking date/time question is present when approved Writer question is null. Run full T-488 again and inspect final Guard output.
- Only after a true pass, restore T-488 fixture/mock/strategy/writer to clean baseline and record the accepted execution. Do not count 3707 or 3708.
- No main execution, no production I/O, no publication/activation.

---

## Immediate next action — T-488 Writer Context integrated regression (2026-11-01)

- Accepted suite: **37 groups / 380 assertions PASS_SCOPED**. T-486 Execution 3695 (21/21) and T-487 Execution 3702 (16/16) are accepted.
- Candidate after cleanup: JLpDY9SJyhTOibIa version **39bbf138-3a5a-4073-9388-7bebbca4c3e7**, inactive/unpublished, 10 nodes; clean T-486 fixture/mocks restored, T-487 requested-domain analysis gate in Build Response Planning Context and T-487 verifier retained.
- Main bale_crm 2 remains unchanged: version **324105a6-55fb-40f4-a1ae-913474dedbbb**, inactive/unpublished, 70 nodes; Response Guard disconnected.
- T-488 only: verify the Writer projection/strategy merge receives only approved source evidence and current customer/request context, maintains exact selected row IDs/fields and source provenance, respects required/optional retrieval status and question authorization, and cannot reintroduce omitted/unrequested evidence. Exercise mocked Writer output plus the actual final Guard on the isolated candidate. Predeclare assertions before execution; use only final passing run for counts.
- No main execution, no live provider, no sender or external I/O. T-500 is illustrative, not mandatory; stop sooner if deterministic acceptance is complete.

---

## Immediate next action — T-486 Answer Context integrated regression (2026-11-01)

- Current accepted suite: **35 groups / 354 assertions PASS_SCOPED**. T-485 Execution **3690**, 27/27 PASS. Execution 3688 was the pre-fix static-reserve fail-closed discovery; 3689 excluded because synthetic pressure did not reach Planning/Writer. The final accepted run covers all three stages.
- Candidate after cleanup: JLpDY9SJyhTOibIa version **b198334b-a64e-438e-8f3c-bb651e747e31**, inactive/unpublished, 10 nodes; clean T-474 fixture restored, T-485 pressure injections removed, T-485 verifier retained. All three context nodes retain dynamic full-report preflight and exact serialized-size checks.
- Main bale_crm 2 remains unchanged at 324105a6-55fb-40f4-a1ae-913474dedbbb, inactive/unpublished, 70 nodes, Guard disconnected.
- T-486 only: rerun fixed critical Answer Context behaviors under current D6 and diagnostic helpers—requested-domain scoping, essential request/facts, exact source/provenance, required/optional domain semantics, bounded recent paired turns, omission diagnostics and Guard downstream consistency. Candidate synthetic no-I/O only; do not rerun/recount earlier accepted IDs.
- T-500 is an illustrative planning horizon, not a required test count. Stop earlier when deterministic acceptance is complete.

---

## Immediate next action — T-485 final serialized-size accounting after diagnostics (2026-11-01)

- Current accepted suite: **34 groups / 316 assertions PASS_SCOPED**. T-484 Execution 3687, 14/14. Execution 3686 (13/14) excluded due synthetic test marker ordering and corrected before the accepted run.
- Candidate after cleanup: JLpDY9SJyhTOibIa version **2d0ef436-7f7b-484e-819c-1253a65860cf**, inactive/unpublished, 10 nodes; clean T-474 fixture restored; T-484 verifier retained; all three context nodes now include reason/count_unit omission diagnostics, omitted_by_unit and deduplicated mirrored record ledgers.
- Main bale_crm 2 remains unchanged at 324105a6-55fb-40f4-a1ae-913474dedbbb, inactive/unpublished, 70 nodes, Guard disconnected.
- T-485 should force omissions in Answer, Planning and Writer with diagnostics active; verify serialized_chars exactly equals final JSON.stringify length after every diagnostic field is attached, each stage remains under 17,000 / 12,000 / 12,000, and no silent truncation or fail-open overflow occurs. Include exact/near-cap and expected fail-closed over-cap controls as needed; count only predeclared assertions.
- T-479 through T-484 are already accepted; do not rerun or recount them. T-500 is illustrative only; stop earlier when deterministic acceptance is complete.

---

## Immediate next action — T-484 omission-diagnostic integrity (2026-11-01)

- Current accepted suite: **33 groups / 302 assertions PASS_SCOPED**. T-483 Execution **3660**, 16/16 PASS. Executions 3658 and 3659 are excluded.
- Candidate after cleanup: JLpDY9SJyhTOibIa version **5a0d8d31-b6d5-4aed-a2c2-a3371139f1d1**, inactive/unpublished, 10 nodes; clean T-474 fixture and original mocks restored; T-483 customer-context projection and verifier retained.
- Main bale_crm 2 remains unchanged at 324105a6-55fb-40f4-a1ae-913474dedbbb, inactive/unpublished, 70 nodes, Guard disconnected.
- T-484 should validate that every compaction omission is auditable by exact path, kind/reason and count; ledger counts reconcile with actual removed keys/rows; intentional optional-branch removals are distinguishable from array/key caps; no diagnostics claim retained information was omitted or omitted information retained; domain source/included/omitted totals are not double-counted across stages.
- Use only candidate synthetic no-I/O execution. T-479 through T-483 are already accepted; do not rerun or recount them.
- T-500 is an illustrative horizon only; stop earlier if the deterministic acceptance boundary is met.

---

## Immediate next action — T-483 high-value customer facts and recent-turn preservation (2026-11-01)

- Current accepted suite: **32 groups / 286 assertions PASS_SCOPED**. T-482 Execution **3651**, 15/15 PASS.
- Candidate after cleanup: JLpDY9SJyhTOibIa version **7daf91ae-afe1-42d2-8074-f3d2894c14e6**, inactive/unpublished, 10 nodes; clean T-474 fixture restored; T-482 verifier and exact-size/budget fixes retained.
- Main bale_crm 2 remains unchanged at 324105a6-55fb-40f4-a1ae-913474dedbbb, inactive/unpublished, 70 nodes.
- T-483: under budget pressure preserve confirmed high-value customer facts (vehicle/needs/preferences/status), exact recent paired-turn window (latest five), and necessary provenance; trim lower-priority profile/metadata/older turns without losing conversational continuity. Verify Answer/Planning/Writer and Guard all honor the same source facts/window and report omissions accurately.
- T-479/480/481/482 are already accepted; do not rerun or recount them. T-500 remains a planning horizon only; stop earlier if deterministic acceptance is complete.

---

## Immediate next action — T-482 global schema/rules preservation (2026-11-01)

- Current accepted suite: **31 groups / 271 assertions PASS_SCOPED**. T-481 Execution 3634, 16/16; Execution 3632 (14/16) excluded due intentionally grouped evidence IDs.
- Candidate after cleanup: JLpDY9SJyhTOibIa version 942c34b7-3a57-411e-9427-80e07adda666, inactive/unpublished, 10 nodes; clean T-480 baseline fixture and mocks restored; T-481 verifier retained. T-480 error identity projection and T-476 exact-size telemetry remain.
- Main bale_crm 2 remains unchanged at 324105a6-55fb-40f4-a1ae-913474dedbbb, inactive/unpublished, 70 nodes.
- Next T-482 only: force Answer/Planning/Writer compaction with high-cardinality global schema/rules/field semantics and domain definitions. Preserve global rules and requested-domain definitions/semantic fields; remove unrelated unrequested domains; ensure no required schema field silently truncates. Guard and evidence output must remain grounded in the retained schema.
- T-500 is a planning horizon only; stop earlier if deterministic criteria complete.

---

## Immediate next action — T-481 evidence identity and provenance survival (2026-11-01)

- Current accepted suite: **30 groups / 255 assertions PASS_SCOPED**. T-480 Execution 3624, 15/15.
- Candidate after cleanup: JLpDY9SJyhTOibIa version 1f7e0a4a-1f6f-41f3-b17f-80bc0da15986, inactive/unpublished, 10 nodes; clean fixture/mocks restored; T-480 verifier retained. Answer/Planning error projection now preserves code, source, retryability, attempts and issue detail. Three exact-size telemetry fixes remain.
- Main bale_crm 2 remains unchanged at 324105a6-55fb-40f4-a1ae-913474dedbbb, inactive/unpublished, 70 nodes.
- Next T-481 only: a selected source row survives context compaction with exact source ID and provenance/field semantics intact; strategy/writer cites that exact row and field; Guard accepts the claim only for that row and blocks same-field or same-name evidence from other rows. No cross-row joins.
- T-500 is only a planning horizon; stop earlier once deterministic criteria are complete.

---

## Immediate next action — T-480 retrieval-error preservation under budget pressure (2026-11-01)

- Current accepted suite: **29 groups / 240 assertions PASS_SCOPED**. T-479 Execution 3618, 13/13.
- Candidate after cleanup: JLpDY9SJyhTOibIa version 4c6ee36a-e459-4eca-9380-6bac33fe0f8c, inactive/unpublished, 10 nodes; clean fixture, mock analyses, Strategy and Writer restored; T-479 verifier/Guard code retained.
- Main bale_crm 2 remains unchanged at 324105a6-55fb-40f4-a1ae-913474dedbbb, inactive/unpublished, 70 nodes.
- Next T-480 only: apply synthetic oversized optional metadata and a real source error/failure status to one requested domain. Verify context compaction never rewrites error/timeout to no-match or successful partial; the error code/provenance survives Answer/Planning/Writer, while another domain's success remains separate. Guard must not invent unavailable facts.
- T-500 is only an illustrative horizon; stop earlier if deterministic acceptance completes.

---

## Immediate next action — T-479 Guard handling of partial/degraded required retrieval (2026-11-01)

- Current accepted suite: **28 groups / 227 assertions PASS_SCOPED**. T-478 Execution 3600, 13/13. Execution 3599 excluded: combined input exceeded the Answer cap before the ledger verifier.
- Candidate after cleanup: JLpDY9SJyhTOibIa version 37fbf683-a1a2-4f2d-96b4-23c2637df19d, inactive/unpublished, 10 nodes; clean T-474 fixture restored; T-478 verifier and exact-size telemetry fixes remain.
- Main bale_crm 2 remains unchanged at 324105a6-55fb-40f4-a1ae-913474dedbbb, inactive/unpublished, 70 nodes.
- T-479 should test a Strategy/Writer attempt to cover a requested part using omitted or unavailable evidence. Guard must remove the unsupported claim/evidence, synchronize covered_requests/unresolved_requests and keep answer partial/review_required. Keep the positive Product comparison only if its own selected row and exact field survive.
- T-500 remains a planning horizon only; stop earlier if acceptance criteria are complete.

---

## Immediate next action — T-478 multi-domain ledger integrity (2026-11-01)

- Current accepted suite: **27 groups / 214 assertions PASS_SCOPED**. T-477 Execution 3598, 12/12. Execution 3597 (8/12) excluded due initial fixture retaining the prior 12-row Product stress array.
- Candidate after cleanup: JLpDY9SJyhTOibIa version 402bc7de-a315-412a-a831-feb738c2023a, inactive/unpublished, 10 nodes; clean T-474 fixture and mock restored; T-477 verifier plus exact-size telemetry fixes remain.
- Main bale_crm 2 remains unchanged at 324105a6-55fb-40f4-a1ae-913474dedbbb, inactive/unpublished, 70 nodes.
- Next run T-478 only: independently reconcile per-domain totals/included/omitted/status across multiple requested domains; trimming/failure in one domain must not corrupt another; global schema and provenance must remain consistent.
- T-500 is a planning horizon only; stop earlier if deterministic acceptance is complete.

---

## Immediate next action — T-477 required-vs-optional domain trimming (2026-11-01)

- Current accepted suite: **26 groups / 202 assertions PASS_SCOPED**. T-476 accepted 15 unique assertions: below-cap 3587 (14/14), exact-cap 3588 (14/14), and first-over-cap 3590 (1/1 expected fail-closed inspection).
- Candidate after cleanup: JLpDY9SJyhTOibIa version 5181217e-3140-4ddc-86a9-5dedda492de1, inactive/unpublished, 10 nodes; exact clean T-474 fixture restored; T-476 verifier plus the corrected exact-size telemetry in all three context stages remain.
- Main bale_crm 2 remains unchanged at 324105a6-55fb-40f4-a1ae-913474dedbbb, inactive/unpublished, 70 nodes.
- Next run T-477 only: required-domain evidence may be compacted only with correct partial ledger / required_retrieval_complete=false; optional or unrequested branches can be removed without changing required-domain status or leaking unrelated domains. Read-back, snapshot and candidate-only synthetic execution.
- T-500 stays illustrative; stop earlier if the deterministic acceptance boundary is satisfied.

---

## Immediate next action — T-476 exact cap boundary controls (2026-11-01)

- Current accepted suite: **25 groups / 187 assertions PASS_SCOPED**. T-474 passed 10/10 (Execution 3579); T-475 passed its 6/6 expected-failure inspection assertions (Execution 3580).
- n8n access is responding again. Latest candidate after T-475 cleanup: JLpDY9SJyhTOibIa version 1d25fac7-9c3e-4487-b698-17fdbdc03b9c, inactive/unpublished, 10 nodes; the exact T-474 synthetic fixture was restored. Main bale_crm 2 remains 324105a6-55fb-40f4-a1ae-913474dedbbb, inactive/unpublished, 70 nodes.
- Next run T-476 only: below-cap payload passes, exact-boundary payload behavior is deterministic, first over-cap protected payload fails closed; verify diagnostics are included in measured serialized size and no downstream mock runs on overflow.
- T-474/475 evidence and snapshots are in Spec 104 and the Test Index. T-500 remains a planning horizon only; stop earlier when the existing acceptance boundary is met.

---

## Fixed finish line — T-500 (2026-11-01)

- Treat **T-500 as an illustrative planning horizon**, not a mandatory test count. Follow the bounded register and pass criteria in [Spec 105](phase-specification/105_RESPONSE_BUILDER_FINITE_CLOSURE_PLAN_T474_T500_2026-11-01.md).
- Immediate step: reconnect/read candidate `JLpDY9SJyhTOibIa` and reconcile version/helper after ambiguous T-474 patch. Only then run T-474 and T-475. Current suite 23/171; offline simulation does not count.
- After T-474…T-495, integrate only the three tested D6 context nodes to main with a pre-change snapshot (T-496); static read-back/safety audit (T-497); mirrored isolated regression (T-498); reconcile evidence (T-499); final closure run + freeze (T-500).
- Stop earlier as soon as deterministic acceptance is met. If blockers remain around T-500, list only the exact unresolved items and obtain owner direction before extending scope. This is not automatic production release approval; external blockers stay visible.

---

## Immediate continuation — recover candidate and finish T-474/T-475 (2026-11-01)

- Last live candidate read-back was version `3e939650-972a-4aa6-87a4-f28c9583a9db`, inactive/unpublished, 10 nodes; T-474 fixture and verifier were staged. A later patch request to correct `markDomain` returned a connection error after its GitHub snapshot was created, so current live state is UNKNOWN.
- Required first action: read candidate version and only the `Build Answer Context`, `Build Response Planning Context`, `Build Response Writer Context`, fixture and verifier fields. Confirm if `markDomain` reads/writes the compacted `out` clone. If not, patch `root` references to `out` and read back exact code.
- Corrected offline logic now produces consistent 12→3 Answer and 12→1 Planning/Writer record degradation ledgers and fails closed on a 25,000-char protected message. These are NOT accepted n8n tests; suite remains 23/171. See Spec 104.
- Then execute T-474 and T-475 separately on the inactive Code-only candidate. Inspect only projection nodes and verifier. Afterward restore the T-473 fixture/verifier baseline or a documented T-464 baseline, and read back cleanup. Do not update main until T-474/T-475 and regression tests pass.

---

## Immediate blocker — reconcile n8n after T-474 timeout before any further mutation (2026-11-01)

- n8n MCP reads and searches are failing with connection errors. The attempted T-474 candidate fixture/verifier update has ambiguous completion. Last fully read-back candidate version: `cc4d81dd-174f-44a5-9e5e-f71320ca959a`; this is last-known, not live-verified.
- Offline JavaScript preflight found a real bug: record degradation updated the original input instead of the compacted output clone. The corrected simulation correctly sets included/omitted counts and retrieval status to partial after 12 rows reduce to 3; this is not a counted n8n test.
- First required action on recovery is a read-only candidate read. Determine whether the timed-out fixture/verifier patch landed, then apply the corrected `markDomain` logic to the compacted output clone. Do not execute or mutate before version/state reconciliation.
- T-474 (n8n record-degrade/ledger acceptance) and T-475 (protected message/source hard fail before Agent) remain OPEN. No main workflow changes; main remains inactive/unpublished. See [Spec 104](phase-specification/104_T473_GLOBAL_CONTEXT_BUDGET_AND_SAFE_DEGRADE_2026-11-01.md).

---

## T-473 — global serialized-context budget and safe degradation (PASS_SCOPED; 2026-11-01)
- Candidate `JLpDY9SJyhTOibIa`, accepted Execution 3576, 11/11. Answer/Planning/Writer hard caps 17,000/12,000/12,000 chars; protected evidence and request survived a 507-omission stress fixture. See [Spec 104](phase-specification/104_T473_GLOBAL_CONTEXT_BUDGET_AND_SAFE_DEGRADE_2026-11-01.md).
- T-473 moves the deterministic suite to **23 groups / 171 assertions PASS_SCOPED**; D6 becomes PARTIAL, not closed. Character caps are not provider-token counts.
- Last candidate read-back before an ambiguous T-474 setup timeout was version `cc4d81dd-174f-44a5-9e5e-f71320ca959a`. Re-read exact live candidate and determine whether the fixture/verifier update applied before any retry.

### Immediate continuation after T-473
1. Recover the candidate read-only; do not blindly replay the ambiguous write or execution.
2. Complete T-474: record-array degradation, source result/included/omitted counts, retrieval partial status and Guard behavior.
3. Run T-475: oversized protected current request/source evidence must fail closed before any Agent node.
4. Re-run T-464 and selected T-444/T-446/T-447/T-466/T-470 regressions. Only after passing, snapshot and integrate the three budget nodes into main with immediate read-back; keep main inactive/unpublished.
5. Continue remaining non-provider deterministic acceptance gaps. Do not bypass T-443 host block, run live Groq/main, activate/publish, or start extraction, CRM persistence, Product Indexer or Phase 2.

---

## T-472 — synthetic fail-closed downstream routing check (PASS_SCOPED; 2026-11-01)

- Isolated candidate `JLpDY9SJyhTOibIa`, Execution **3567**. `Verify F1 F4 Assertions` was intentionally configured to throw with `retryOnFail=true`, `maxTries=3`, `waitBetweenTries=5000`, `onError=stopWorkflow`; a synthetic downstream sentinel was connected.
- **3/3 assertions PASS:** execution ended in error on the intentional verifier failure; `lastNodeExecuted` was the verifier; `T472 Downstream Sentinel` was absent from runData and did not execute.
- Runtime was **10,020 ms**, consistent with retry waits, but the execution payload contains only one final runData record; exact attempt count is not proven. This is generic Code-node fail-closed evidence, **not** Agent/Groq retry evidence. D7 remains PARTIAL.
- Cleanup restored the exact T-464 verifier JavaScript and original verifier settings (`retryOnFail=false`, default-equivalent maxTries=2 / wait=0), removed the sentinel and edge, and read back 10 Code-only nodes. Candidate final version `3a78ac97-5676-414c-b9c2-d3ec506372d1`, inactive/unpublished.
- Main `bale_crm 2` remains version `324105a6-55fb-40f4-a1ae-913474dedbbb`, 70 nodes, inactive/unpublished; six Agent retry settings remain read-back verified. Main was not executed or published. No external I/O.
- Accepted deterministic suite: **22 test groups / 160 assertions PASS_SCOPED**. T-471 remains PARTIAL and excluded; T-465 remains a separate diagnostic.

### Next bounded action
Continue only synthetic Response Builder work on D6: design and test a global serialized-context size guard / deterministic degrade policy in an isolated no-I/O candidate. Treat character/byte caps only as deterministic guardrails, not provider-token counts; preserve current inbound intent, requested parts, high-value confirmed facts, field provenance, global schema/rules and explicit omission diagnostics. Test nested object key explosion, oversized text/arrays, boundary values and malformed/empty input before considering any main integration. Do not arbitrarily lower all model outputs to 512, run the main graph or live Groq, activate/publish, or start extraction/CRM persistence/Product Indexer/Phase 2.


## T-471 retry characterization and cleanup — 2026-11-01

- Main version `324105a6-55fb-40f4-a1ae-913474dedbbb`, inactive/unpublished; all six response Agent nodes still have retry=true, 3 max tries, 5,000 ms wait, stopWorkflow on exhaustion.
- Candidate intentional Code-node failure Execution 3565 ended after 10,053 ms under the same retry settings; because n8n retains only one final runData entry, exact retry count cannot be confirmed. Label PARTIAL timing evidence only.
- Candidate restored to T-464 fixture/verifier source. Current candidate `cff49437-fa1a-426b-b7ec-db1a6a1b1174`, inactive/unpublished, 10 Code-only nodes. Post-cleanup T-464 Execution 3566 succeeded 5/5.
- No new accepted unique test group; suite remains 21/157. Keep all main/real-provider execution blocked; do not treat retry as live-Groq proven.

---

## Latest response-system config step — bounded provider retries integrated (2026-11-01)

- Main current version: `324105a6-55fb-40f4-a1ae-913474dedbbb`, inactive/unpublished, 70 nodes. Response Guard remains terminal/no outgoing connection.
- Six Agent nodes set to `retryOnFail=true`, `maxTries=3`, `waitBetweenTries=5000`, `onError=stopWorkflow`. This provides at most two retries with fixed 5-second waits; errors stop after exhaustion. Fresh read-back verified all six.
- Backup of original settings: `backups/bale_crm_2_agent_retry_settings_pre_rate_limit_patch_2026-11-01.json`. No live Groq run was used to validate retry behavior; D7 stays PARTIAL.
- Output limits still need a role-specific plan: Customer State 768; other five model nodes rely on default 4,096. Do not arbitrarily lower to 512; T-389 showed 512 truncation.
- Details in [Spec 103](phase-specification/103_HISTORICAL_GROQ_TOKEN_AND_TPM_EVIDENCE_2026-11-01.md). T-472 synthetic fail-closed routing is now complete and archived (Execution 3567, 3/3). Next bounded task is D6: test a global serialized-context size guard and deterministic degrade policy in an isolated no-I/O candidate; character/byte limits are guardrails, not token counts. Keep the main graph/live Groq blocked and do not start extraction, CRM persistence, Product Indexer or Phase 2.

---

## Immediate model-budget and provider-reliability gate (2026-11-01)

- Read-only audit: main has 4–6 Groq agent calls per inbound turn (two always-on, Product/Service conditional, then Strategy and Writer). Customer State max output is explicitly 768; five other Groq Chat Model nodes rely on the node schema default 4,096. No explicit node-level agent retry/backoff/error settings.
- T-389 historical evidence: the tested credential hit 8K TPM after four successful calls; do not presume this exact limit is the user's current organization limit, but treat it as a demonstrated risk. Groq says exact current limits are account-specific.
- Do not blindly set all caps to 512: prior actual run showed structured outputs truncated. Need role-specific output budgets and a safe, approved provider path before adjusting these six settings. T-443 host block remains binding; no alternate route.
- Full detail: [Spec 103](phase-specification/103_HISTORICAL_GROQ_TOKEN_AND_TPM_EVIDENCE_2026-11-01.md).

---

## Acceptance evidence correction — historical Groq calls and rate-limit event (2026-11-01)

- Found archived actual Groq runs T-389/T-390 (2026-10-20): provider-reported prompt/completion counts for GPT-OSS-120B; an 8,000-TPM limit event on T-389 Execution 3011 after four successful subcalls; the remaining case was completed in separate Execution 3012.
- Correct gate classification: D1 PARTIAL (old real usage counters; current main prompts unmeasured); D2 PARTIAL (old caps/measurements, no approved production chain budget); D3/D4/D5 PARTIAL; D6 OPEN (oversized T-465 context); D7 PARTIAL (native TPM event observed, but current workflow error handling/backoff unproven); D8 PARTIAL (historical token comparison, no current same-input cost/latency benchmark).
- Exact evidence and current provider doc references: [Spec 103](phase-specification/103_HISTORICAL_GROQ_TOKEN_AND_TPM_EVIDENCE_2026-11-01.md). Do not equate a historical 8K TPM plan ceiling with the user's current account limit; Groq directs users to account Limits for exact values.
- Continue synthetic-only context safeguards and final read-only matrix reconciliation. Do not bypass T-443 host block, run main, activate/publish, or start extraction/persistence/Product Indexer/Phase 2.

---

## Latest response-only checkpoint — T-466–T-470 and context scoping integrated (2026-11-01)

- Accepted suite: **21 test groups / 157 assertions PASS_SCOPED** (16/120 prior + T-466–T-470 37/37). T-465 is a separate stress diagnostic, excluded from the accepted count; T-464 Execution 3564 is a rerun, not a new group.
- T-465 / 3557: six projection behavior checks pass, but deliberately oversized nested context serialized to 378,873 characters. D6 global budget/output reserve remains OPEN; this is not a token measurement.
- T-466 / 3559: 6/6; product-only metadata scope. T-467 / 3560: 7/7; mixed product+service scope. T-468 / 3561: 6/6; final Writer context scope. T-469 / 3562: 9/9; all four supported domains preserved when requested. T-470 / 3563: 9/9; global schema/rule metadata preserved while unrequested branches removed.
- T-464 / 3564 rerun: 5/5; exact selected-row comparison remains accepted by final Guard.
- Main current version **`bee2f300-2cd1-4fb0-9e9f-37d4d3744609`**, inactive/unpublished, 70 nodes. Only `Build Answer Context` and `Build Response Planning Context` JavaScript parameters changed; both candidate matches read back exactly. Writer Context and Guard unchanged; Guard remains terminal/disconnected from send path.
- Candidate `JLpDY9SJyhTOibIa` cleaned/restored to its T-464 fixture/verifier baseline, inactive/unpublished, 10 Manual Trigger + Code nodes. No external I/O or live provider used.
- Details/backups: [Spec 102](phase-specification/102_T465_T470_REQUESTED_DOMAIN_CONTEXT_SCOPE_2026-11-01.md).

### Remaining gates and next action
- D1 tokenizer/provider token counts OPEN; D2 numeric input/output budget PARTIAL; D3/D4 semantic relevance within recent history PARTIAL; D5 live provenance use PARTIAL; D6 global size budget and output reserve OPEN; D7 native Groq rate/quota/transport OPEN (T-443 was blocked before Execution ID; do not bypass); D8 live same-input baseline/optimized cost/latency OPEN.
- F1–F5 PASS_SCOPED; F6 PARTIAL (supported-domain matrix/current graph reconciled; parent caller/live Business Config still open). R-276 PARTIAL; R-278 BLOCKED pending approved source/schema. Live config uniqueness, canonical tenant/customer isolation, actual parent caller and delivered-turn persistence are unproven.
- Continue safe synthetic-only response tests and close measurable context-safety gaps; do not run main workflow or real Groq path, and do not start extraction/persistence/Product Indexer/Phase 2. Keep main inactive/unpublished.

---

## Latest response-only checkpoint — T-444 through T-464; strict Guard fully reconciled (2026-10-31)

- **Accepted deterministic evidence:** 16 test groups / 120 assertions PASS_SCOPED across T-444–T-447, T-449–T-456, and T-461–T-464. Exploratory failures T-448 and T-457–T-460 remain explicitly documented; never count them as passes.
- T-453 ambiguity: one approved clarification, no candidate price/stock leakage, 6/6.
- T-454 CRM ask-now gate: deferred/unapproved question removed; 7/7.
- T-455 open complaint suppresses sales intensity; 7/7.
- T-456 greeting-only safe response; 7/7.
- T-461/T-463 ensure removed comparative claims are removed from coverage (and are not added to unresolved when unrequested); T-462/T-464 prove a properly cited comparison on exactly one Strategy-selected row remains valid.
- Detailed execution/version record: [Test Index](TEST_INDEX.md); regression specs [100](phase-specification/100_T444_T446_RESPONSE_CONTEXT_AND_GUARD_REGRESSION_2026-10-31.md) and [101 — Final Acceptance Matrix](phase-specification/101_RESPONSE_BUILDER_FINAL_ACCEPTANCE_MATRIX_2026-11-01.md).

### Main `bale_crm 2` post-T-461 Guard integration
- Last confirmed read-back: main ID `5JoiNHqrA5YFLnYS`, version `cd541957-83c8-48c2-a325-30aab54f1e02`, `active=false`, `activeVersionId=null`, 70 nodes / 78 connection edges.
- `Response Guard` is byte-for-byte identical to isolated candidate `JLpDY9SJyhTOibIa` / version `50a169b0-5dac-4a5b-8d47-5eb71f7f2b9c` (same Guard source after later fixture-only revisions), Guard source length 91,638 chars. Only that Code-node's JavaScript parameter was updated; no connections/nodes otherwise intentionally changed.
- Pre-T-461 Guard backup: `backups/bale_crm_2_response_guard_pre_T461_selected_comparative_coverage_2026-10-31.js`, 89,865 chars, GitHub content SHA `0e63c1a968d85bdc6796cee6f0971ef73793df28`.
- Main graph has not been executed, activated or published. Do not run it: it can invoke live Sheets and Product/Service/CRM child gateways.

### Still open — Response Builder is not yet ready for release
- **D1/D2/D6/D8:** provider tokenizer, approved numeric input/output budgets, reserve/degrade near limits, and same-input baseline/optimized latency-cost comparison remain unproved. Array/string limits are not token counts.
- **D3/D4/D5:** five-turn projection and provenance preservation passed, but semantic relevance ranking/compaction and actual model retention/use of preferences/history are unproved.
- **D7 / T-443:** native Groq rate/quota/transport behavior is not verified; T-443 was blocked before an Execution ID. Do not route around that host block. Safe synthetic error-contract tests may continue, but must be labeled synthetic.
- **F6:** deterministic matrix coverage is improved, but release reconciliation of supported-domain/config matrix and production parent caller is still open.
- **R-276:** actual parent integration and native Product/Service provider transport remain PARTIAL. **R-278:** extra domains remain blocked pending an approved real source/schema.
- Live Business Config row/duplicate verification, trusted per-deployment tenant ID, canonical tenant+customer identity (current Customer State lookup uses User_ID alone), live source mappings, caller branches, and delivery-gated turn persistence remain unproven.
- Main inactive/unpublished. No Product Indexer, extractor, Customer_State writes, CRM persistence, post-response data collection or Phase 2 work.

**Next action:** continue only safe Response Builder tests that do not call the main graph or live providers; attempt read-only n8n recovery when the connection returns. Then assemble final acceptance matrix with explicit external blockers. Stop after the Response Builder boundary and wait for the owner's instructions for data extraction; do not start it proactively.

---

## Latest response-only continuation — T-444 through T-452; strict Guard fix integrated (2026-10-31)

- T-444 Execution 3531: 5 context projection cases, 22/22 assertions PASS_SCOPED.
- T-445 Execution 3532: Product + Service + CRM purchase history and distractors, 7/7 PASS.
- T-446 Execution 3533: partial service retrieval, valid product/availability facts retained and duration unresolved, 8/8 PASS.
- T-447 Execution 3534: required retrieval error kept distinct from valid empty/no-match; historical purchase preserved, current price/stock unresolved, 7/7 PASS.
- T-448 Execution 3535: **FAIL 6/9** exposed a real Guard defect: unsupported direct comparative-quality wording passed. Keep this failure in history; do not relabel as pass.
- T-449 Execution 3537: strict same-row + explicitly cited comparative-field Guard fix passed 9/9.
- T-450 Execution 3539: generic Quality_Rating on selected row plus comparison evidence on unrelated/unselected row did not authorize the claim; 9/9 PASS.
- T-451 Execution 3540: positive control, cited same-row non-empty comparative evidence authorizes the claim; 5/5 PASS.
- T-452 Execution 3541: same-row comparative field not cited in final evidence does not authorize the claim; 5/5 PASS.
- Detailed evidence: [Spec 100](phase-specification/100_T444_T446_RESPONSE_CONTEXT_AND_GUARD_REGRESSION_2026-10-31.md). Previous main Guard backup: `backups/bale_crm_2_response_guard_pre_T449_row_scoped_comparative_quality_2026-10-31.js`.

### Main workflow integration status
- Main `bale_crm 2` (`5JoiNHqrA5YFLnYS`) now version `375383d9-5267-4ad9-b23d-64eec304f427`; read-back confirms inactive/unpublished (`activeVersionId=null`), 70 nodes / 74 edges.
- Exactly one main node parameter changed: `Response Guard`, now byte-for-byte identical to the T-449 Guard candidate (89,865 characters). Original 88,506-character Guard backed up in GitHub before update.
- Main graph was not executed. No Sheets/CRM/Qdrant/HTTP/caller/sender/Product Indexer or data extraction path ran. All T-444–T-452 executions were isolated Manual Trigger + Code-only synthetic harness runs (except the non-accepted T-448 fixture setup error on Execution 3538).

### Still open — do not mark Response Builder fully released
- D1/D2/D6/D8: provider-specific tokenizer, approved numeric input/output budget, near-limit reserve/degrade, and same-input baseline/optimized latency-cost comparison are not established. Array/string caps are not token measurements.
- D3/D4: the five paired-turn window is bounded; semantic relevance ranking/compaction and live model retention still need authorized model evidence.
- D5: deterministic provenance projection is tested; live model use of preferences/history is not.
- D7: native Groq rate/quota/transport error behavior remains untested; T-443 actual Groq chain was blocked before any Execution ID. Do not bypass the host safety block.
- F6: final release regression matrix and read-back remain open. T-444–T-452 prove scoped deterministic contracts, not a full live-provider/production end-to-end release.
- R-276 remains PARTIAL for native transport; R-278 remains BLOCKED on an approved additional real source/schema.
- Customer State tenant-key identity, live source mappings, caller branches, and actual delivered-turn persistence are not proven by these response-only synthetic fixtures.
 
**Binding owner priority:** finish only the Response Builder work. Do not start Product Indexer correction, data extraction/collection, CRM persistence or Phase 2. After the response builder reaches its accepted completion boundary, stop and await the owner's direction. Keep main inactive/unpublished.

---

## Latest Response Builder boundary — T-443 Groq execution blocked before run (2026-10-31)

- Do not count T-443 as PASS or FAIL: the actual Groq Agent-chain execution request was blocked by the host safety check before an Execution ID existed. Do not retry through an alternate route to bypass that block.
- T-086 isolated harness was restored from backups and read back at original 23 nodes / 21 edges, inactive/unpublished, no business-data I/O.
- T-441 deterministic integrated projection + exact main Guard remains PASS 10/10. T-436/T-437, T-438/T-439, T-440 also remain accepted as recorded.
- Actual provider/LLM run using the current main prompts remains an external-verification limitation. Do not execute the main graph to compensate; it can invoke Sheets and live Product/Service/CRM child gateways.
- Continue only safe response-specific acceptance. Do not begin data extraction/collection; after Response Builder closure wait for the owner's instructions. Phase 2 remains frozen.

---

## Immediate next action — finish the remaining Response Builder gates only (2026-10-31)

**Owner sequence is binding:** work only on the Response Builder now. After it is complete, stop and wait for the owner to explain the data-extraction/collection section. Do not design, code, test or connect that section now. Do not touch Phase 2 until all Phase 1 is finalized.

### Accepted and integrated
- T-435 narrow mixed Product/Service Price patch is integrated into main Guard and exact-match readback passed.
- T-436/T-437 targeted negative and positive Guard regressions passed by actual output review.
- T-438/T-439 strict trusted Business Config resolver and compatibility output passed synthetic tests.
- Main workflow now has an Execute Workflow Trigger entry; static/TEMP caller test inputs removed.
- T-440 latest five customer/assistant paired turns projection passed 3/3.
- T-441 current deterministic response projections + exact main Guard passed 10/10 in an isolated synthetic mixed Product Price + Service Availability/Duration run.
- See [Spec 99](phase-specification/99_RESPONSE_BUILDER_DRAFT_INTEGRATION_AND_ACCEPTANCE_2026-10-31.md), [Test Index](TEST_INDEX.md), and [Spec 93](phase-specification/93_GATE10_A5_RESIDUAL_FIELD_COMBINATION_MATRIX_2026-10-30.md).

### Remaining response-only work / acceptance boundaries
1. Close the response context-budget and relevance safeguards that remain useful for V1 (D2/D4/D5/D6 plus scoped D1/D3/D7/D8); reuse accepted 5-pair memory and prior token benchmarks, do not replay all prior history.
2. Finish any remaining safe synthetic response-level regression permutations and record which F1–F6 portions are genuinely covered. Do not call the main workflow while it can invoke live Sheets or Product/Service/CRM child gateways.
3. Complete read-only release reconciliation of the supported first-release domains and parent caller contract. R-276 remains PARTIAL for native provider/network transport; test only through a safe stub unless an approved isolated provider path exists.
4. R-278 extra-domain adapter remains blocked until an additional real source/schema is approved. Do not claim arbitrary domain support without that adapter.
5. `Load Customer State` still looks up by User_ID alone; canonical tenant/customer identity isolation is not proven. Do not begin the separately owner-directed extraction/collection section to work around this; record the limitation and keep the main workflow inactive.
6. When all safe response-only checks are closed, report the precise remaining external/authorization blockers. Do not activate/publish until explicit release authorization.

**Do not start:** Customer_State writes, fast extractor, Conversation_Log persistence, post-response branch, phase 2, or any other data-collection work. The owner will direct that section only after Response Builder completion.

**Safety:** main workflow stays inactive/unpublished. No real customer messages, sender, live data writes, Qdrant mutations, Product Indexer, or Phase 2 activity.

---

## Immediate next action — finish Response Builder only (owner priority, 2026-10-31)

**Hard sequencing rule:** current priority is exclusively the Response Builder / answer system. Do not start post-response extraction/data collection until the Response Builder is complete; then pause for the owner's instructions. Do not touch Phase 2 in any way until the complete Phase 1 is finalized.

### Accepted response evidence
- T-436 / Execution 3511: PASS by full output review. Mixed Product Price + Service Availability-missing case; unsupported Availability removed, known Product Price and Service Duration preserved, only canonical Availability and missing currency-unit items unresolved.
- T-437 / Execution 3512: PASS by full output review. Explicit Service Price positive regression; service price retained with correct evidence and configured currency, Guard passed.
- Both targeted regressions reuse the same narrow Guard candidate patch. See [Spec 96](phase-specification/96_T436_T437_MIXED_PRICE_SERVICE_GUARD_REGRESSION_2026-10-30.md). The patch is **not yet integrated into main**.

### Next response-only steps
1. Freshly read main `bale_crm 2` version, current `Response Guard` source and connection graph.
2. Compare the tested T-435 Guard candidate patch against the current main Guard source. Prepare and review the smallest safe integration; keep main inactive/unpublished and do not run real-message or sender paths.
3. Continue only remaining response-system requirements: configured business selection/trusted context, retrieval and child-caller boundaries, supported product/service answer behavior, Guard correctness, and integrated response acceptance. Reuse already accepted tests; do not replay them unchanged.
4. After the Response Builder passes its completion criteria, stop. Wait for the owner to specify how the separate data-extraction/data-collection section should be handled.
5. Do not design, code, test, or implement any extractor/storage/Conversation_Log branch now. Do not advance Phase 2 until all of Phase 1 is complete and finalized.

**Explicitly superseded:** earlier suggestions to implement fast Customer_State extraction, durable turn persistence, persistence adapters, or Phase 2 work immediately after Guard integration are not current instructions. Those tasks must wait for the owner's later direction and the completion of the preceding Phase 1 work.

Binding decision: [Spec 98](phase-specification/98_OWNER_PRIORITY_RESPONSE_BUILDER_FIRST_2026-10-31.md). Historical status audit remains for reference only: [Spec 97](phase-specification/97_CURRENT_PHASE_POST_RESPONSE_PERSISTENCE_AND_PHASE2_STATUS_AUDIT_2026-10-30.md).

**Safety:** main workflow remains inactive/unpublished. No real messages, sender, live data writes, Qdrant mutation, Product Indexer path, extraction tests, or Phase 2 activity.

---

## Next action — connect the tested Response Guard and essential state persistence without pulling Phase 2 into V1 (2026-10-30)

### Accepted and reusable evidence
- T-436 and T-437 now pass their targeted mixed-price/service regressions on the exact candidate Guard patch; see [Spec 96](phase-specification/96_T436_T437_MIXED_PRICE_SERVICE_GUARD_REGRESSION_2026-10-30.md). The main Guard has **not** yet been changed.
- Reuse Persistence Harness Execution 3017: 12/12 cases, 48/48 assertions PASS for the synthetic in-memory persistence contract. Do not rerun unchanged.
- Reuse T-427's positional Customer_State adapter contract. Do not repeat the Gemini sheet audit.

### Remaining current-release work
1. **Guard integration:** perform a fresh source/version comparison and prepare the narrow T-435 patch for the main `Response Guard`. Keep the main workflow inactive/unpublished; no sender or live-message test.
2. **Delivery boundary:** trace the actual parent/caller response-delivery acknowledgement path before selecting the persistence insertion point. The main graph itself has no sender node, and assistant-side state must not be committed as delivered without a positive acknowledgement.
3. **Essential extraction + write:** reuse the current response's `crm_updates` / confirmed CRM-question outputs and final Guard result; build a bounded deterministic extractor for only confirmed/high-value state changes. Map to the existing `Customer_State` physical schema. Keep this fast; do not invoke Phase 2 analysis here.
4. **Identity safety:** fix/complete the trusted Business_ID + canonical Customer_ID binding. Current `Load Customer State` filters only by `User_ID`; this is insufficient for tenant-safe continuity.
5. **Durable history source:** identify the already-approved complete-turn source. The `TEST_Conversation_Log` tab is a test artifact, not an approved production destination. Do not create another Sheet/tab or write to TEST by assumption. The chosen source must support exact turn ordering and replay so Phase 2 can recover the full exchange.
6. **Next-turn reload:** test compact long-term summary + latest 5/10 paired turns, confirmed-fact precedence, idempotent retry, delivery failure/unknown cases and write failure recovery with isolated tests.
7. **V1 closeout:** run integrated configured Product/Service/CRM acceptance. Keep the existing `n8n crm phase 2` analysis workflow separate and deferred; its present state is planning-only, not operational.

**Do not confuse these states:** the persistence contract has synthetic PASS evidence, but no live Sheet integration; Phase 2 has a draft scaffold, but no enabled LLM/storage execution. Full audit: [Spec 97](phase-specification/97_CURRENT_PHASE_POST_RESPONSE_PERSISTENCE_AND_PHASE2_STATUS_AUDIT_2026-10-30.md).

**Safety:** no main graph edits/executions, publication, real messages, sender, live Sheet/CRM/history writes, HTTP, Qdrant, or Product Indexer activity until explicitly within the approved release procedure.

---

## Owner-confirmed priority — close current response path and essential state; defer deep analysis (2026-10-30)

**Scope decision:** The current release includes the Response Builder/Guard plus a fast post-response extractor that persists the essential compact Customer_State required for the next turn. It also requires minimal durable capture of each customer/assistant turn pair so no raw exchange is lost. Full conversation interpretation/enrichment is **Phase 2** and must not hold up the customer-facing response or current release.

**Immediate next actions**
1. Resume T-436 once n8n execution connectivity is available; inspect its actual output. Do not count the prior failed MCP attempt as a result.
2. Run the explicit Service Price positive regression against the isolated T-435 candidate patch. Promote nothing until both the Availability-missing negative case and genuine Service Price positive case pass.
3. Complete the Response Builder/Guard current-phase acceptance and only then plan its safe integration into the main response path, using fresh readback. Keep `bale_crm 2` inactive/unpublished and do not invoke the sender.
4. Add the bounded essential extractor after the final answer is determined: current turn + final assistant answer + existing compact state only. Persist confirmed/high-value Customer_State changes and append the paired raw turn to the existing Conversation_Log (or approved durable equivalent) with tenant/customer identity, order, timestamp and idempotency. No full-transcript analysis in this step.
5. Close operational trusted Business_ID and canonical Customer_ID mapping; reuse the audited sheet schema/artifacts and do not repeat Gemini sheet auditing or request another export. Then verify write acknowledgement/retry behavior and next-turn reload of compact summary + latest 5/10 paired turns through isolated/synthetic tests.
6. Run final configured Product/Service/CRM V1 acceptance. Keep Phase 2 deep conversation analysis as a separately scoped follow-on.

**Current release blockers remain real:** T-436 plus Service Price regression; candidate patch integration; fast essential-state and durable turn persistence; trusted tenant/customer identity; next-turn reload and final integrated regression. R-278 extra-domain adapters and A4 booking are not V1 requirements. See [Spec 95](phase-specification/95_RESPONSE_BUILDER_ESSENTIAL_STATE_AND_PHASE2_CONVERSATION_ANALYSIS_2026-10-30.md).

**Safety:** no main-workflow edits/executions, real messages, sender path, Sheet/CRM/Customer_State/Conversation_Log/Qdrant writes, or publication in this continuation.

---

## Immediate next action — finish T-434/T-435 cross-domain Guard scope check (2026-10-30)

- T-434 / execution 3509 reproduced a real current-Guard scope defect: a Service row selected for Availability/Duration is also treated as a Price row, creating a false `price` unresolved item during a mixed Product Price request.
- T-435 / execution 3510 passed the scoped positive control using an isolated copy of the exact current Guard plus a narrow Price-row scoping fix. Product Price, Service Availability and Duration stayed covered; only missing `price_currency_unit` remained unresolved.
- T-436 negative control candidate exists (`IwQkgqQhAqiAT0KU`, pre-run version `f9331e79-c94f-4698-b4f9-7471db1853a7`); execution returned no ID due two n8n MCP connection failures. It is NOT counted.
- Spec [94](phase-specification/94_T434_T435_MIXED_PRICE_SERVICE_GUARD_SCOPE_2026-10-30.md).

### Next steps
1. When n8n connectivity is available, execute T-436 once and inspect whether unsupported positive Availability is removed while Product Price and selected Service Duration survive; do not claim success until readback.
2. Add a service-price positive regression (explicit Service Price request / Service-only one-row request) to ensure the patch still checks a genuinely requested Service Price.
3. Keep the correction in isolated candidates. Do not edit, run, publish or activate `bale_crm 2` during this test tranche.
4. After A5 controls, return to remaining independent release gates: R-278 real approved-source blocker; R-276 provider transport/live-child partial; Group C durable persistence/identity; Product Indexer exact read-after-write; D and F integrated/performance/QA.

### Latest live-safety baseline
- Main workflow version `2876a51e-a8f6-4a2e-ac2a-15fab14e4f51` last read inactive/unpublished, 72 nodes, activeVersionId=null, triggerCount=0.
- T-434/T-435 candidates were read back inactive/unpublished; T-436 was read back inactive before the connection-failed execution attempt. No main graph update was made.
- No Sheet, CRM, Customer_State, Qdrant, HTTP, live caller, Product Indexer, sender or customer-message I/O.

---

## Next action — P1/P2/P3 candidate contracts completed for this bounded pass; P4 owner schema reconciliation next (2026-10-29)

### Completed scoped evidence in this bounded pass
- T-423: request-part normalization/lineage candidate — 14/14 cases, 280/280 assertions PASS; no live LLM or main-workflow integration.
- T-424: unsupported booking-claim Guard — 2/2 cases, 13/13 assertions PASS using the exact current draft Guard in an isolated no-I/O candidate.
- T-425: residual Gate 12 contract — 6/6 cases, 38/38 assertions PASS.
- T-426: memory/state rollover contract — accepted execution 3444, 9/9 cases, 49/49 assertions PASS. Initial execution 3443 is excluded due a test-harness branch omission and is retained transparently.
- Crosswalks: Gate10/Gate12 [79](phase-specification/79_GATE10_GATE12_RESIDUAL_EVIDENCE_MAP_2026-10-29.md); Group C [81](phase-specification/81_GROUP_C_MEMORY_STATE_EVIDENCE_CROSSWALK_2026-10-29.md).

### Current bounded completion status
- Candidate-stage P1 normalization/lineage, P2 residual contract cases, and P3 C1–C12 individual scoped evidence have been archived. This does **not** mean the main answer workflow or production is complete.
- Gate 10 remains PARTIAL: A4 is not approved/configured and A5 has residual field combinations. Gate 12 real source R-278 remains BLOCKED; B1/B4/B5 need approved source/schema, B9 is open.
- P3 has scoped contract evidence for C1–C12 through T-388/T-390/T-391/T-426; actual durable storage writes and live main workflow integration remain unproven.

### Next dependency: P4 — owner-run Gemini source/schema/identity reconciliation
Owner’s agreed order is to do this with Gemini after P1–P3. Reconcile real tabs/ordered and duplicate headers, canonical `Customer_State` versus `Conversation_Log`, exact physical mappings, Business_ID + channel identity + Platform_User_ID → Customer_ID, freshness/provenance and approved source matrix. No physical column map should be guessed or written by this pass.

### What can happen after P4
Implement physical persistence/idempotency and complete approved-source R-278, multi-business scoping, safe mocked caller tests for R-276, and consolidated QA/release package in dependency order. Keep security hardening and general message receive/send graph out of this queue per owner decision.

Main `bale_crm 2` (`5JoiNHqrA5YFLnYS`) remains inactive/unpublished, unchanged by the T-423 through T-426 candidates. Product Indexer and all live send, source, Sheet, CRM and Qdrant paths remain untouched.



---

## Current next action — continue from successful Product Indexer webhook ingestion (2026-10-29)

- **Current Product Indexer source contract supersedes older manual/Sheet-reader plans.** User-provided saved plan/code confirms Apps Script On Edit pushes the complete changed product row to the existing UUID webhook. Keep the existing input and do not use native Google Sheets Trigger, watched columns, polling, Manual Trigger, or Get row(s) in sheet for change events.
- Published Product Indexer workflow `HWl3w4iMas70Owsq` is active on version `9c2e7a59-cdc4-4436-a174-5b5c33d69055` (13 nodes). Backup: `backups/product_indexer_published_2026-10-29_9c2e7a59.json`.
- Execution 3437 passed the real Apps Script → webhook → validation → loader → Gemini embedding → merge → index switch → Qdrant upsert route. Qdrant returned `ok/acknowledged` with operation_id 53. No extra run needed at this checkpoint.

---

## اقدام بعدی — فقط مرتب‌سازی workflowها؛ تست‌ها متوقف تا زمان تکمیل ساختار (2026-10-28)


## Current structural work product — target connection map (2026-10-28)

- Created [WORKFLOW_GRAPH_AUDIT_2026-10-28.md](WORKFLOW_GRAPH_AUDIT_2026-10-28.md) from saved snapshots, and [PRODUCT_INDEXER_TARGET_GRAPH_PLAN_2026-10-28.md](PRODUCT_INDEXER_TARGET_GRAPH_PLAN_2026-10-28.md) with the safe target route wiring for Product Search, Service Search, manual product ingestion and the blocked generic UUID endpoint.
- **No n8n connection has yet been changed.** The last attempts to read the live graph still fail internally. Do not run or test T-417/T-418/T-419/T-420 or any workflow; wait for read-only access to recover, then inspect the saved draft and implement only the reviewed structural changes.
- The proposed Product Indexer map explicitly avoids a direct `Get row(s) in sheet → Default Data Loader1` wire. Add the separate `Prepare Product Ingestion Payload` stage first, and ensure no query-only route can select the upsert output. Keep the ambiguous generic UUID path blocked until caller/source/auth are agreed.

---

> **Instruction override (2026-10-28):** this structure-only task supersedes every older test-oriented action listed later in this file. Do not execute T-417, T-418, T-419, T-420, T-421, T-422, any other test, or any workflow. Continue only with read-only graph inventory, connection/layout review and draft-only structural corrections after fresh read-back. The final output to the user is a structural readiness report and unresolved-risk list; the user decides whether to publish.

کاربر صریحاً خواسته فعلاً سیستم اجرا/تست نشود. هدف این مرحله فقط این است که node graphها و workflowها مرتب و برای تصمیم انتشار آماده شوند؛ پس از تکمیل ساختار، مشکلات باقیمانده گزارش شود و تصمیم انتشار با کاربر بماند.

1. اول read-only n8n را مجدداً بازیابی کن و تمام workflowهای مرتبط را با ID، version، activity و نام فهرست کن. آخرین تلاش `get_workflow_details/search_workflows` خطای داخلی داد؛ تا read-back تازه موفق نشده هیچ تغییر workflow اعمال نکن.
2. برای هر workflow فقط static graph audit بگیر: تمام nodeها، edgeها، trigger-to-sink paths، disconnected/orphan nodes، invalid targets، branchهای Switch/IF و child-workflow references. چند trigger مستقل می‌تواند چند component عمدی داشته باشد؛ برای متصل کردن ظاهری، nodeها را کورکورانه به هم وصل نکن.
3. **Product Indexer:** مسیر دستی فعلی از Manual Trigger به ساخت collection و سپس خواندن product Sheet می‌رود، اما بعد از Sheet متوقف می‌شود. این گسست برای ingestion واقعی باید با یک مسیر آماده‌سازی/route قابل‌اعتماد و explicit حل شود؛ فقط به shared loader یک wire ساده اضافه نکن چون loader مسیر webhook/search را هم می‌گیرد. query-only routeها نباید به upsert برسند. پیش‌نویس ۱۵ نودی فعلی را publish نکن.
4. **bale_crm 2:** بررسی اتصالات همهٔ ۷۲ نود و callهای child workflow را ادامه بده؛ main graph و ارسال واقعی دست‌نخورده و inactive/unpublished بماند. فقط missing connections قطعی، در draft و بعد از read-back قابل‌اعتماد، اصلاح شوند.
5. بعد از اصلاح ساختار، هر draft را دوباره فقط‌خواندنی بخوان و diff کن؛ هیچ execution/test انجام نده. در پایان گزارش بده کدام مسیرها کاملاً وصل‌اند، چه componentهایی عمداً مستقل‌اند، چه نقص ساختاری باقی مانده و چه مشکلات functional/release را باید برای تصمیم انتشار به کاربر اعلام کرد.

مراجع: [ساختار و گیت انتشار](WORKFLOW_STRUCTURE_RELEASE_PREP_2026-10-28.md)، [T-413 Indexer audit](phase-specification/65_T413_PRODUCT_INDEXER_ACTIVE_DRAFT_AUDIT_2026-10-27.md)، [T-414 route-policy candidate](phase-specification/66_T414_INDEXER_ROUTE_POLICY_CANDIDATE_2026-10-27.md).

## اقدام بعدی فوری — پس از T-419/T-420 (2026-10-28)

1. **اولین کار با بازگشت n8n:** فقط read-only، history مربوط به `SKpifO3CrybYwciz` را بخوان؛ اجرای T-417 با خطای اتصال مواجه شد و `executionId` برنگشت. پیش از هر retry باید مشخص شود هیچ اجرای قبلی ثبت نشده و وضعیت پس از تلاش چه بوده است. بعد از آن وضعیت زندهٔ main workflow و Product Indexer را دوباره بخوان.
2. **T-417/T-416 Indexer:** کاندید T-417 را route به route با pinned synthetic data تست کن. Valid search باید فقط به Search sentinel برسد؛ mode نامعتبر/index، conflict و domain/collection اشتباه باید قبل از Loader متوقف شوند. بعد از اجرا inactive/unpublished، بدون credential/I/O را read-back کن. هیچ live webhook یا Qdrant را فراخوانی نکن.
3. **T-418/T-419 request-part:** 30/30 local contract و 15/15 fixture-integrity پاس‌اند، اما fixtureها هنوز اجرا نشده‌اند. T-418 را در harness جدا و no-I/O در n8n ببر و 14 fixture T-419 را با outputهای actual-shaped Planner/Task Generator بررسی کن؛ LLM behavior را فقط پس از برگشت دسترسی/مجوز provider آزمایش کن. Main graph را هنوز ویرایش نکن.
4. **DATA-008/ID-001:** Google Sheets OAuth همچنان قابل استفاده نیست؛ موقعیت فیزیکی هدرهای تکراری و source هویت canonical تأیید نشده‌اند. تا زمان header-only read واقعی، هیچ mapping-by-name یا حدس دربارهٔ ستون فیزیکی انجام نده.
5. پس از این‌ها Gate 10/12، R-276/R-278، Writer/Guard end-to-end، sender/receipt آزمایشی، persistence/memory، اعداد token/latency/cost، rollback/monitoring و release approval.

Main `bale_crm 2` را inactive/unpublished نگه دار؛ هیچ main execution، Qdrant/Sheet/CRM write یا real send قبل از تکمیل evidence و مجوز صریح انجام نشود.

---
## اقدام بعدی فوری — بعد از T-417/T-418 (2026-10-28)

- **گام اول با بازگشت n8n:** فقط read-only، اجرای/تاریخچهٔ SKpifO3CrybYwciz را بخوان؛ اجرای T-417 به‌علت قطع MCP تأیید نشده. قبل از اجرای دوباره مطمئن شو وضعیت/تاریخچه معلوم است. اگر اجرا ثبت نشده، هر route را با pinned synthetic data جداگانه تست کن و بعد inactive/unpublished بودن، نبود credential و نبود I/O را دوباره بخوان.
- **گام دوم، Indexer:** T-415/T-416 رفتار candidate را پوشش داده‌اند؛ حالا باید graph واقعی candidate ثابت کند هر سه Webhook فقط از Guard می‌گذرند و هیچ bypass به Loader/Switch وجود ندارد. هیچ live webhook، embedding API یا Qdrant را تست نکن؛ نسخهٔ فعال و draft دست‌نخورده بمانند.
- **گام سوم، request-part:** T-418 را به harness ایزولهٔ n8n ببَر و با خروجی‌های actual-shaped Planner/Task Generator تست کن. قرارداد جدید دو entity در یک domain را به دو task مجزا نگاشت می‌کند، fact ناشناخته را unresolved نگه می‌دارد و یک task-per-domain را برای چند entity کافی فرض نمی‌کند. هنوز main graph را تغییر نده.
- **گام چهارم، منابع فیزیکی:** DATA-008، ID-001، DATA-010، CFG-001/SCOPE-001 و source-field crosswalk را پس از برقراری read-only Google Sheets تکمیل کن؛ فعلاً duplicate header position و canonical identity source قابل تأیید نیست.
- سپس Gate 10/12، R-276/R-278، پاسخ Writer/Guard end-to-end، sender/receipt، persistence/memory، عددهای latency/token/cost، rollback/monitoring و تأیید صریح انتشار.

---
## اقدام بعدی فوری — پس از T-415/T-416 (2026-10-28)

T-415 با اجرای 3426: **22/22 case و 44/44 assertion PASS**. T-416 با اجرای 3428: **18/18 case و 36/36 assertion PASS**؛ بدنهٔ دقیق Loader نسخهٔ فعال در harness ایزوله پشت Guard آزمایش شد. این نتایج candidate-level هستند، نه patch روی live Indexer.

1. **مرحلهٔ Indexer:** یک active-based patch proposal بساز: Guard جدا جلوی هر سه Webhook، یک Loader که mode نامشخص را هرگز index تلقی نکند، و یک Switch که از هر ورودی عمومیِ جست‌وجو تنها به شاخهٔ search برسد. مسیر ingestion باید جدا، source-authorized و صریح باشد؛ تا وقتی owner/قراردادش معلوم نیست، روی Webhook عمومی فعال نشود. پیش‌نویس متفاوت فعلی را publish نکن.
2. **پیش از هر تغییر روی draft:** طرح اتصال را از روی snapshot ذخیره‌شده review کن؛ مطمئن شو هیچ ورودی به Loader یا Switch از مسیر Guard bypass نمی‌کند. ابتدا candidate جدا و no-I/O، سپس read-back ساختار/اتصالات؛ هیچ اجرای endpoint یا Qdrant.
3. **Request-part integration:** طراحی additive از Planner تا Guard را ادامه بده؛ T-412 chain را به fixtureهای actual-shaped وصل کن و source-backed fact keyها را از پیکربندی واقعی/تأییدشده بگیر، نه حدس.
4. **DATA-008/ID-001:** هنوز نیازمند header inventory واقعی است. دسترسی Sheets شکست خورده؛ V2 fixture را جای headerهای اصلی ننشان و duplicate header را map-by-name انتخاب نکن.
5. سپس Gate 10/12، R-276/R-278، پاسخ انتهابه‌انتها، send/receipt آزمایشی، persistence/memory، عددهای token/latency/cost و release approval.

تا آن زمان main `bale_crm 2` inactive/unpublished بماند و هیچ real send یا external write اجرا نشود.

---

## اقدام بعدی فوری — بعد از T-422 (2026-10-28)

T-422 در اجرای n8n شماره 3417 پاس شد: **۲۷/۲۷ سناریو و ۱۲۴/۱۲۴ assertion**؛ T-421 نیز ۲۲/۲۲ و ۸۰/۸۰ پاس است. این دو تست قرارداد و projection مصنوعی را تأیید می‌کنند، نه دقت LLM یا اجرای main graph را.

1. **گام بعدی: قرارداد خروجی promptها را برای یک candidate بازطراحی و تست کن.** بازخوانی فعلی نشان می‌دهد Planner فقط assignment-level output دارد، Task Generator فقط `tasks/optional_domains`، و CRM Dependency Check همین ساختار محدود را حفظ می‌کند. باید برای Planner یک `request_assignment_id` و `requested_parts[]` شامل `request_part_id`, `requested_fact_key`, `user_requested`, `mapping_status` و `unresolved_reason` تعریف شود؛ fact key فقط وقتی assigned شود که از dictionary/field mapping واقعی پشتیبانی شود. اطلاعات محدود source dictionary باید در ورودی Planner هم در دسترس باشد؛ وگرنه مدل نمی‌تواند قابلیت نگاشت را اثبات کند.
2. **Task Generator و CRM Dependency Check** باید شناسه‌های assignment/part را بی‌تغییر کپی کنند. Build Final Tasks، Knowledge Builder، Build Answer Context، Build Response Planning Context، Writer و Guard باید ledger را کامل و با ترتیب ثابت حفظ کنند. این تغییر فعلاً فقط در candidate/documentation/harness انجام شود؛ main graph را هنوز ویرایش نکن.
3. پس از candidate review، یک مجموعهٔ golden examples با خروجی هدف تعریف کن و فقط پس از تأیید provider/cost policy، تست semantic extraction مدل را از دادهٔ مصنوعی بگیر. آزمون deterministic به‌تنهایی PASS LLM محسوب نمی‌شود.
4. گیت‌های موازی همچنان مسدودند: T-420 credential binding/HTTP auth، DATA-008 header-only read و ID-001 identity source، Product Indexer active/draft safety. هیچ publication، main execution، Qdrant/Sheet/CRM write یا real send انجام نشود.
5. بعد: broad Gate 10/12، R-276/R-278، end-to-end Writer/Guard، sender/receipt، persistence/memory، عددهای token/latency/cost، rollback/monitoring و مجوز انتشار.

## اقدام بعدی فوری — بعد از T-420 (2026-10-28)

T-420 پنج اجرای دستی n8n را با ۷/۷ کنترل موفق گذراند، اما فقط مسیر graph را سنجید: webhookها `authentication=headerAuth` دارند و هنوز credential واقعی به هیچ‌کدام وصل نیست. در نتیجه authentication واقعی هنوز **BLOCKED/NOT TESTED** است، نه PASS امنیتی.

1. **مانع امنیتی:** پیش از فعال‌سازی مسیر Product/Service، مالک مجاز باید credential واقعی Header Auth را از مسیر مجاز ایجاد/تأیید و به webhookهای candidate وصل کند. سپس روی endpoint آزمایشی غیرفعیر، درخواست بدون header باید رد شود و درخواست مجاز به sentinel جست‌وجو برسد؛ تا آن موقع candidate را فعال/منتشر نکن. مسیر UUID عمومی ingestion را هم وارد candidate نکن؛ مالک/منبع و تداخل مسیر هنوز نامشخص است.
2. **موازی، ادامهٔ پاسخ‌ساز:** T-406 گپ assignment/part را در draft تأیید کرد و T-412 قرارداد mapper را پاس کرده است. اکنون یک candidate schema/projection ایزوله بساز که request assignment و هر part صریح را از taskها تا Writer/Guard نگه دارد؛ تست کن حذف/تغییر part یا fact-key fail-closed شود. هیچ main workflow edit تا review فیلدها و منابع واقعی انجام نشود.
3. **فیزیکی:** DATA-008/ID-001 همچنان به‌علت credentials غیرقابل‌استفادهٔ Google Sheets مسدودند. Header row دقیق را فقط‌خواندنی بگیر؛ از روی V2 fixture یا گزارش متناقض headerها را حدس نزن.
4. سپس پوشش Gate 10/12، R-276/R-278، response E2E, sender/receipt, persistence/memory, عددهای token/latency/cost و rollback/monitoring را تکمیل و قبل از انتشار تأیید صریح بگیر.

## اقدام بعدی فوری — پس از T-419 (2026-10-27)

T-419 با سه اجرای مستقل n8n تأیید شد: **3370 product، 3371 service، 3372 synthetic index probe**؛ هر سه موفق و 7/7 کنترل PASS. Switch واقعی n8n مسیر search را فقط به sentinel درون‌حافظه‌ای و شاخهٔ index را فقط به block sentinel می‌فرستد. هیچ HTTP، embedding یا Qdrant در گراف وجود ندارد.

1. **گیت بعدی، نه انتشار:** T-419 را به‌عنوان شواهد جداسازی مسیر ثبت کن، اما آن را retrieval E2E تلقی نکن. Candidate webhookها `authentication=none` دارند؛ تا سیاست authentication/source سمت سرور طراحی و آزمایش نشده، فعال‌سازی/انتشار ممنوع است.
2. **Indexer فعال:** از نسخهٔ active، یک candidate بررسی‌شده بساز که route policy ثابت را به مسیرهای search وصل کند و هیچ راهی از search به upsert نداشته باشد. Loader/HTTP/Qdrant واقعی را وارد harness پاسخ نکن؛ فقط mock/sentinel یا boundary جداگانه. نسخهٔ ۱۵ نودی draft فعلی را wholesale منتشر نکن و `mode=index` اجرا نکن.
3. **Request-part integration:** T-406 گپ را روی نسخهٔ فعلی تایید کرده و T-412 قرارداد جدا را پاس کرده؛ مرحلهٔ بعد طرح additive برای `request_assignment_id` و `request_part_id`/fact-key از Planner تا Guard است، اما main graph تا review قرارداد/منبع فیزیکی و تست projection و LLM نهایی ویرایش نشود.
4. **گیت فیزیکی:** DATA-008/ID-001 هنوز به‌دلیل Google Sheets credentials غیرقابل‌استفاده مسدودند. هدرهای اصلی و duplicate positions را از روی report قدیمی یا V2 fixture حدس نزن. فقط header row را با مسیر read-only سالم دریافت کن؛ هیچ ردیف مشتری لازم نیست.
5. بعد از آن، ادامهٔ Gate 10/12، R-276/R-278 فقط از طریق mock/stub و source/domain تأییدشده، Response Writer/Guard E2E، sender و receipt آزمایشی، persistence/memory synthetic، بودجهٔ عددی token/latency/cost، rollback/monitoring و تأیید صریح انتشار.

Main `bale_crm 2`، Indexer active و مسیر ارسال واقعی دست‌نخورده بمانند؛ تمام candidate webhookها فعلاً غیرفعال‌اند.

---

## اقدام بعدی فوری — بعد از T-417 (2026-10-27)

T-417 گراف مستقل route validator را با **۱۵/۱۵ مورد و ۳۰/۳۰ assertion PASS** ثابت کرد (product: اجرای 3342، ۸/۸؛ service: اجرای 3344، ۷/۷). دو مسیر webhook فقط candidate هستند؛ گراف ۴ نودی inactive/unpublished است و هیچ I/O ندارد.

1. **گام فنی بعدی:** یک candidate کامل‌تر بساز که دو route ثابت product/service را به validator و سپس به یک Switch واقعی هم‌شکلِ Switch فعلی متصل کند؛ شاخهٔ search فقط به sentinel درون‌حافظه‌ای برسد و شاخهٔ index فقط block sentinel داشته باشد. با اجرای pinned data ثابت کن هر دو route فقط شاخهٔ search را طی می‌کنند و index sentinel اجرا نمی‌شود. هنوز Qdrant/HTTP یا loader فعال را وارد نکن.
2. سپس active-based candidate را با نسخهٔ فعلی Product Indexer مقایسه کن و diff همهٔ connectionها را ثبت کن؛ draft ۱۵ نودی موجود را wholesale منتشر نکن.
3. مسیر generic UUID ingestion را تا تعیین caller، auth سمت سرور و allowlist منبع باز نکن؛ همین path در Service Indexer غیرفعال هم هست.
4. DATA-008/ID-001 به دلیل credential شیت هنوز مسدود است؛ سپس request-part integration، Gate 10/12، R-276/R-278، response E2E، sender/receipt، persistence/memory و بودجه‌های عددی را ادامه بده.

---

## اقدام بعدی فوری — بعد از T-416N (2026-10-27)

T-416N در n8n ایزوله با Execution 3329 پاس شد: **۱۴/۱۴ مورد و ۲۸/۲۸ assertion**. این به معنای تست live endpoint نیست؛ policy/route در harness به‌صورت server-side ورودی داده شده بود.

1. **Candidate مبتنی بر active Indexer:** همان policy را در یک graph مستقل به سه مسیر واقعی وصل کن: `product-search → product/products` و `service-search → service/services` به‌طور ثابت؛ `lookup_type` بدنه نباید دامنه را تغییر دهد؛ هیچ search route به `HTTP Qdrant1` upsert وصل نباشد.
2. **Generic UUID webhook:** قبل از نگه‌داشتن ingestion، callerهای کامل، احراز هویت server-side و source allowlist را ثابت کن. یک `auth=true` در body کافی نیست. مسیر همان UUID در Service Indexer غیرفعال هم ثبت شده، پس تا تعیین نقش و یکتایی path آن را فعال نکن.
3. **هیچ publish یا execution زنده‌ای:** active Indexer را اجرا نکن، draft ۱۵ نودی را منتشر نکن و Qdrant/Sheets را نخوان/ننویس. تست گراف کاندید باید no-I/O و پس از آن با read-back تأیید شود.
4. DATA-008/ID-001 و سایر گیت‌های فیزیکی هنوز باز هستند؛ Google Sheets credentials نیاز به reconnect دارند. سپس ادامهٔ request-part integration، Gate 10/12، R-276/R-278، response E2E، sender/receipt، persistence/memory و بودجه‌های عددی.

---

## اقدام بعدی فوری — بعد از T-416 (2026-10-27)

T-416 در اجرای محلی JavaScript با دادهٔ synthetic پاس شد: **۱۹/۱۹ مورد و ۳۸/۳۸ assertion**. این نتیجه هنوز n8n runtime نیست؛ تلاش ساخت harness مستقل از SDK parser عبور نکرد و workflow جدیدی نساخت.

1. **مرحلهٔ بعدی Indexer:** candidate را بر اساس نسخهٔ active طراحی کن: route محصول به `product/products` و route خدمات به `service/services` قفل شود و `lookup_type` ورودی نتواند دامنه را تغییر دهد. هیچ مسیر search نباید به upsert برسد.
2. قبل از تغییر مسیر generic UUID، callerها و auth/source contract واقعی آن را ثابت کن؛ هیچ منبعی را براساس `auth=true` در body معتبر تلقی نکن. همان UUID در Service Indexer غیرفعال هم هست و مسیر تکراری باید حل شود.
3. برای n8n runtime proof از یک harness بسیار کوچک‌تر با schema معتبر استفاده کن؛ T-414 (Execution 3284) تنها PASS runtime پذیرش‌شدهٔ فعلی برای route policy است. active Indexer و draft را فعلاً اجرا/منتشر نکن.
4. DATA-008/ID-001 و سایر blockerهای physical identity/source همچنان بازند؛ دسترسی Google Sheets باید با credential قابل‌استفاده برگردد. بعد Gate 10/12 و R-276/R-278، پاسخ E2E، sender/receipt، persistence/memory و budget/approval.

---

## اقدام بعدی فوری — گیت route binding در Indexer پس از T-415 (2026-10-27)

T-415 callerهای شناخته‌شده را مشخص کرد. `Product Lookup` به `/webhook/product-search` با `mode=search` می‌زند، اما `domain` نمی‌فرستد و `lookup_type` را از درخواست عبور می‌دهد. Loader فعال اگر domain خالی باشد از `lookup_type` دامنه را حدس می‌زند. این مسیر باید در candidate بعدی با route ثابتِ server-side اصلاح شود. `Service Lookup` مسیر service و domain را صریح می‌فرستد. `Service Indexer` نیز که فعلاً غیرفعال است همان generic UUID path را دارد؛ فعال‌سازی‌اش فعلاً ممنوع بماند.

1. **Candidate مبتنی بر active:** برای product-search دامنه را همیشه product و برای service-search همیشه service از route server-side تعیین کن؛ `lookup_type`، `domain` و `collection` ورودی نباید مسیر را عوض کنند. هر دو route باید فقط search بپذیرند.
2. **Generic ingestion endpoint را فعلاً بازنویسی/منتشر نکن:** callerهای کامل، مجوز منبع و auth آن هنوز اثبات نشده‌اند. ابتدا caller contract و مسیر تست مورد تأیید را مشخص کن؛ `mode=index` بدون auth معتبر و source allowlist باید fail-closed باشد.
3. **Draft فعلی را wholesale منتشر نکن:** نسخهٔ draft همزمان upsert URL/body را تغییر می‌دهد و فقط دو search validator را اضافه می‌کند؛ نسخهٔ active-based candidate باید diff محدود و شفاف داشته باشد.
4. جدا از این، DATA-008/هویت فیزیکی هنوز به‌دلیل credential شیت مسدود است؛ gateهای request-part، Gate 10/12، R-276/R-278، پاسخ E2E، sender/receipt و persistence/memory همچنان باز هستند.

---

## DATA-008 header-only read blocker (2026-10-27)

The read-only Google Sheets metadata lookup failed before returning any workbook information: Google Sheets account needs reconnecting; Google Sheets account 2 has no access token. No sheet cells were read and no spreadsheet was modified. The two Gemini audit prompts exist in Library, but the completed exact header inventory is absent there.

**Do not guess the physical schema.** After credential reconnection, read row-1 header metadata only (no Customer_State/CRM_Final data rows), preserve physical column positions and duplicate names, compare CRM_Final with V2_Legacy_CRM_Final, and record the exact output in DATA-008/DATA-006. Existing prompt: [26_GEMINI_EXACT_HEADER_INVENTORY_PROMPT.md](phase-specification/26_GEMINI_EXACT_HEADER_INVENTORY_PROMPT.md). Until then, DATA-008 and the physical identity-source crosswalk remain release blockers.

---

## اقدام بعدی فوری — بعد از T-414 (2026-10-27)

T-414 در n8n ایزوله با Execution 3284 پاس شد: **۱۸/۱۸ سناریو و ۳۶/۳۶ assertion**. این یک قرارداد candidate است، نه اصلاح Indexer زنده. workflow اصلی bale_crm 2 همچنان inactive/unpublished و بدون تغییر است.

1. **Indexer را فعال‌سازی/انتشار نکن.** یک candidate مبتنی بر نسخهٔ active بساز که mode در search اجباری، conflict-safe و query-only باشد، Persian/Arabic-Indic ID را برای exact filter نرمال کند و مسیر ingestion را از search جدا کند. T-414 فقط منطق policy را ثابت کرده؛ مسیرهای واقعی Webhook/اتصال به Switch باید بدون Qdrant بررسی شوند. نسخهٔ ۱۵ نودی draft فعلی diverged است و انتشار کامل آن ممنوع بماند.
2. **Request-part integration:** از T-412 و T-406 به‌عنوان مبنا، طرح additive برای request_assignment_id، یک request_part_id/fact-key برای هر fact صریح و لینک‌های task بساز؛ سپس propagation از Task Generator تا Guard را در harness مستقل ثابت کن. هنوز main graph را تغییر نده.
3. **گلوگاه فیزیکی:** DATA-008، DATA-002/006/007، DATA-010، ID-001، CFG-001 و SCOPE-001 همچنان بازند. برای هدرهای تکراری و identity source حدس نزن؛ گزارش هدرهای مرتب و منبع واقعیِ نگاشت کسب‌وکار/کانال/مشتری لازم است.
4. پس از آن، Gate 10/12، R-276/R-278، پاسخ کامل Writer/Guard، test sender/receipt و persistence/memory را فقط در محیط ایزوله دنبال کن؛ سپس target عددی token/latency/cost، rollback/monitoring و تأیید صریح انتشار.
5. **هیچ** main workflow execution، Qdrant/Sheet/CRM write، Indexer mode=index یا real send در آزمون پاسخ اجرا نشود.

---

## اقدام بعدی فوری — بعد از T-412/T-413 (2026-10-27)

وضعیت read-only n8n برگشته و با نسخه‌ها تطبیق داده شده؛ بنابراین G0 دیگر مسدود نیست. **main `bale_crm 2` همچنان غیرفعال/منتشرنشده و تغییری نکرده است.** T-412 در اجرای n8n شماره 3278 با 45/45 تست پایه و 4/4 کنترل اضافی PASS شد. T-406 نیز اکنون روی نسخهٔ فعلی main تأیید می‌کند که ledger پایدار request-part از Planner تا Knowledge Builder حفظ نمی‌شود.

### ترتیب اجرایی ادامه

1. **گیت فوری Product Indexer — BLOCKER:** نسخهٔ active برابر `38f32a65-5c5e-456c-b565-893d197fc7e6` (13 node) و draft برابر `72c9deb5-fc0b-44de-b9d5-60c51aa0511d` (15 node) است. active loader بدون `mode/operation` به `index` می‌افتد؛ Execution 3267 هم مسیر PUT به Qdrant را با `operation=index` و `Product_ID=987654` با وضعیت موفق نود اجرا کرده است. **draft فعلی را publish نکن و هیچ index/write اجرا نکن.** اقدام بعدی باید یک candidate مبتنی بر نسخهٔ active باشد: mode اجباری و conflict-safe، فیلتر ID عددی فارسی/عربی‌هندی، و جداسازی search-only از ingestion؛ فقط در harness بدون I/O تست شود.
2. **درخواست‌ـ‌part:** بر اساس [spec 58](phase-specification/58_T406_PLANNER_REQUEST_PART_DATAFLOW_AUDIT_2026-10-27.md) و PASS آزمایش ایزولهٔ [T-412](phase-specification/64_T412_REQUEST_PART_LINEAGE_N8N_HARNESS_2026-10-27.md)، قرارداد additive و تست‌های prompt/output را آماده کن. هنوز main graph را ویرایش نکن تا طرح فیلدها، منبع هر fact_key و تعامل با Guard مستقلاً review شود.
3. **گیت فیزیکی هویت/داده:** DATA-008، DATA-002/006/007، DATA-010، ID-001، CFG-001 و SCOPE-001 باز هستند. شناسهٔ legacy بدون Business_ID/نگاشت trusted باید fail-closed بماند؛ هدرهای تکراری Customer_State را از روی نام انتخاب نکن.
4. **پوشش پاسخ:** Gate 10/12 را فقط روی موارد واقعاً تست‌نشده ادامه بده؛ R-276 را تنها با stub امن و R-278 را فقط با منبع/domin غیر-Product/Service واقعی و تأییدشده دنبال کن.
5. پس از رفع این گیت‌ها: آزمون end-to-end پاسخ و Guard در محیط ایزوله، sender/receipt آزمایشی، persistence/memory با storage مصنوعی یا tenant تأییدشده، بودجه‌های عددی token/latency/cost، سپس checklist و تأیید صریح انتشار.

هیچ real send، main workflow execution، Google Sheets/CRM/Qdrant write، یا انتشار draft قبل از شواهد و مجوز صریح انجام نشود.

---

## اقدام بعدی فوری — پس از T-411، ورود به گیت runtime و هویت فیزیکی (2026-10-27)

T-411 در مدل محلی synthetic با **21/21 case و 42/42 assertion PASS** ثبت شد؛ مرجع [spec 63](phase-specification/63_T411_IDENTITY_BRIDGE_FAIL_CLOSED_CONTRACT_2026-10-27.md). این تست فقط قرارداد full-composite identity را پوشش می‌دهد؛ V2_Identity_Map منبع فیزیکی approved نیست و فیلد candidate به نام scope_source=trusted_workflow_config در current main graph تأیید نشده است.

1. **G0 هنوز BLOCKED است:** وضعیت فعلی main workflow، harnessها، Product Indexer و execution history را فقط‌خواندنی از n8n بخوان. در این نشست فراخوانی‌های مربوط خطای داخلی دادند؛ نسخه‌های قدیمی checkpoint را وضعیت زنده فرض نکن.
2. پس از بازگشت read-only access، اختلاف نسخه/ساختار را ثبت کن و در صورت نبود runtime evidence جدید، T-407/T-408/T-409 را در harness جدا، inactive/unpublished و no-I/O اجرا کن.
3. **ID-001 / DATA-008:** منبع فیزیکی identity، scope معتبر Business_ID، Customer_ID کانونیکال و هدرهای تکراری Customer_State باید تأیید شوند. شناسهٔ platform یا User_ID به‌تنهایی کافی نیست؛ legacy row مبهم باید رد شود.
4. بعد از گیت‌های بالا، به Gate 10/12 و R-276/R-278 و سپس پاسخ انتهابه‌انتها، رسید تحویل، persistence/memory، بودجه‌های عددی و release approval طبق roadmap ادامه بده. بدون evidence و اجازهٔ صریح هیچ main-graph edit، publish، send یا external write انجام نشود.

---

## اقدام بعدی فوری — ثبت T-410 و کنترل‌های باقیمانده (2026-10-27)

T-410 audit فقط بستهٔ synthetic را بررسی کرد: 96/96 کنترل fixture و 131/131 کنترل ساختاری PASS؛ 32 ترکیب `Response_Status=prepared` و `Delivery_Status=confirmed` با پیش‌نویس DATA-010 سازگار است، چون وضعیت آماده‌سازی به‌تنهایی اثبات تحویل نیست و تحویل با رسید جداگانه پشتیبانی می‌شود. ابهام legacy identity برای `User_ID=777001` تا زمان scope binding همچنان fail-closed می‌ماند. مرجع: [spec 62](phase-specification/62_T410_V2_FIXTURE_PACK_AUDIT_2026-10-27.md) و [report](backups/t410_v2_fixture_pack_audit_2026-10-27.json).

1. اول فقط read-only access به n8n را دوباره بررسی کن و وضعیت زندهٔ `bale_crm 2`، harnessهای مرتبط، Product Indexer و executions را تازه بگیر. این نشست همهٔ فراخوانی‌های خواندنی مرتبط با خطای داخلی برگشتند؛ وضعیت فعلی از روی checkpoint تاریخی قطعی فرض نشود.
2. اگر read-only برگشت، فقط version/node/sourceهای مرتبط را با checkpoint مقایسه کن. در نبود نتیجهٔ runtime جدید، T-407/T-408/T-409 را در harness مستقل inactive/unpublished و no-I/O اجرا کن.
3. در آزمون integration حافظه/هویت با دادهٔ V2، جدایی `Response_Status` و `Delivery_Status` را حفظ کن: `Response_Status` به‌تنهایی، حتی با مقدار `sent`، تحویل را ثابت نمی‌کند؛ وضعیت confirmed باید به receipt معتبر تکیه کند. قرارداد فیزیکی DATA-010 هنوز نیازمند تصویب است. هویت legacy بدون Business_ID نیز باید با scope source صریح تعیین شود یا reject گردد.
4. پس از آن به DATA-008، DATA-002/006/007، DATA-010، ID-001، CFG-001 و SCOPE-001 طبق [roadmap](SYSTEM_COMPLETION_ROADMAP_2026-10-27.md) ادامه بده. هیچ main graph edit، انتشار، send یا external write قبل از evidence و gate approval انجام نشود.

---



## اولویت اجرایی پس از reconciliation — Roadmap کل تکمیل سیستم (2026-10-27; تصحیح وضعیت T-380)

مرجع: [SYSTEM_COMPLETION_ROADMAP_2026-10-27.md](SYSTEM_COMPLETION_ROADMAP_2026-10-27.md). برنامهٔ جامع پروژه در [Goal–Task Completeness Audit](phase-specification/36_GOAL_TASK_COMPLETENESS_AUDIT_2026-10-22.md) شامل **۱۹ هدف و ۶۲ تسک** است؛ فایل جدید، لایهٔ وضعیت/ترتیب اجراست و جایگزین backlog مرجع نیست.

**T-380 شروع‌نشده نیست:** T-380 / Execution 2773 قبلاً PASS_SCOPED با 14/14 assertions و cleanup verified شده است؛ T-381 تا T-386 هم scoped evidence دارند. بااین‌حال Gate 10 هنوز PARTIAL است، چون این نتایج همهٔ ترکیب‌های پذیرش را نمی‌بندند.

**اقدام بعد از بازگشت read-only access:** ابتدا وضعیت فعلی main/harness/Indexer و execution history را تازه بخوان و اختلاف نسخه‌ها را با checkpointها تطبیق بده. سپس T-407/T-408/T-409 را فقط در harness جدا، inactive/unpublished و no-I/O در n8n اجرا کن؛ PASSهای فعلی محلی‌اند، نه n8n runtime. پس از آن به گلوگاه‌های Gate 1 و integration طبق roadmap ادامه بده. هیچ main graph edit یا external I/O تا تأیید وضعیت جاری و PASS ایزوله مجاز نیست.

## اقدام بعدی — بازخوانی امن، سپس harness ایزولهٔ request-part و Gate 1 blockers (2026-10-27)

**آماده‌شده و پاس‌شده در مدل محلی مصنوعی:**
- T-407 lineage validator: **18/18 case PASS**.
- T-408 Planner-to-request-part mapper: **18/18 case PASS**.
- T-409 زنجیرهٔ mapper → validator: **9/9 case PASS**.
مراجع: [spec 59](phase-specification/59_T407_REQUEST_PART_LINEAGE_CONTRACT_CANDIDATE_2026-10-27.md)، [spec 60](phase-specification/60_T408_PLANNER_REQUEST_PART_MAPPING_CANDIDATE_2026-10-27.md)، [spec 61](phase-specification/61_T409_PLANNER_LINEAGE_CHAIN_2026-10-27.md).

### گام بعدی عملی
1. دسترسی خواندنی n8n را دوباره امتحان کن. در همین نشست `get_workflow_details` و `search_executions` برای `bale_crm 2` هر دو خطای داخلی ابزار دادند؛ بنابراین main workflow هنوز read-back نشده است.
2. پس از موفقیت read-only، فقط این نودها را از نسخهٔ current draft بررسی کن: Planner Agent، Task Generator Agent، CRM Dependency Check Agent، Build Final Tasks، Knowledge Builder، Build Answer Context، Build Response Planning Context، Response Strategy Agent، Build Response Writer Context و Response Guard.
3. اگر gap T-406 در نسخهٔ فعلی تأیید شد، از T-409 به‌عنوان مبنای یک workflow جدا و inactive/unpublished با دو/چند Code node و بدون هیچ I/O خارجی استفاده کن. Fixtureها باید با prompt/schema فعلی هم‌شکل باشند. اجرای T-407/T-408/T-409 در آن harness باید به‌عنوان یک نتیجهٔ n8n مستقل ثبت شود.
4. فقط بعد از PASS و read-back harness، دربارهٔ integration plan تصمیم بگیر. main workflow، caller/child، Google Sheets/CRM/Qdrant، gateway، Product Indexer و send path تا آن زمان دست‌نخورده و اجرا‌نشده بمانند.

### معیارهای پذیرش باقی‌مانده
نگاشت پایدار explicit request-part، حفظ field-level lineage تا Guard، تفکیک optional requested از unrequested enrichment، fail-closed در نبود mapping، حفظ typed retrieval error metadata و عدم ادعای answerability از روی valid-empty. موانع مستقل DATA-008، ID-001، physical source mapping و بودجهٔ عددی token/latency/cost همچنان بازند.

## سابقهٔ اقدام — تبدیل T-407 از قرارداد محلی به آزمون n8n ایزوله (superseded by T-409; 2026-10-27)

**وضعیت:** قرارداد lineage در مدل JavaScript مصنوعی تأیید شد؛ **16/16 case PASS**. فایل‌ها: [spec 59](phase-specification/59_T407_REQUEST_PART_LINEAGE_CONTRACT_CANDIDATE_2026-10-27.md)، [source](tests/t407_request_part_lineage_contract.js)، [report](backups/t407_local_request_part_lineage_contract_2026-10-27.json).

### ترتیب ادامه
1. ابتدا n8n MCP را فقط برای read-only retrieval دوباره امتحان کن. در این نشست `search_workflows` و `get_workflow_details` هر دو خطای داخلی دادند؛ این مرحله را دور نزن و main workflow را اجرا یا تغییر نده.
2. اگر دسترسی برگشت، نسخهٔ فعلی ثبت‌شدهٔ `bale_crm 2` را بازخوانی کن و فقط این نودها را مقایسه کن: Planner Agent، Task Generator Agent، CRM Dependency Check Agent، Build Final Tasks، Knowledge Builder، Build Answer Context، Build Response Planning Context، Response Strategy Agent، Build Response Writer Context و Response Guard.
3. اگر T-406 gap در current draft تأیید شد، یک workflow جدا، inactive/unpublished و بدون I/O بساز؛ در آن فقط قرارداد و fixtureهای T-407 را اجرا کن. تست باید ورودی‌های واقعی‌شکل Planner را حفظ کند و missing mapping را fail-closed نگه دارد.
4. پس از PASS ایزوله، integration review جدا انجام بده. تا آن زمان هیچ تغییر main graph یا prompt، هیچ caller/child/gateway، Sheet/CRM/Qdrant/Indexer، و هیچ send path اجرا/ویرایش نشود.
5. بعد از دسترسی، test matrix را به ورودی‌های product-only، service-only، درخواست ترکیبی، price+inventory برای یک محصول، چند entity در یک domain، optionalِ واقعاً درخواست‌نشده، owner نامشخص، valid-empty، retrieval error، و mapping گمشده گسترش بده.

**Blockerهای مستقل:** DATA-008 (هدرهای تکراری Customer_State)، ID-001 (منبع هویت عملیاتی)، physical source mapping و بودجه‌های تأییدشدهٔ token/latency/cost همچنان باز هستند.

## سابقهٔ اقدام — تأیید read-only قرارداد request-part در نسخهٔ فعلی و ساخت candidate ایزوله (superseded by T-407; 2026-10-27)

**یافتهٔ T-406:** در snapshot ذخیره‌شدهٔ ۱۴ اکتبر، Planner خروجی assignment-level دارد اما قرارداد Task Generator و projectionهای پایین‌دستی، نگاشت پایدار field-level به بخش‌های صریح درخواست را حفظ نمی‌کنند. مرجع: [spec 58](phase-specification/58_T406_PLANNER_REQUEST_PART_DATAFLOW_AUDIT_2026-10-27.md).

**وضعیت:** یافته فقط static و بر مبنای نسخهٔ تاریخی است. تلاش مجدد برای `search_workflows` و `get_workflow_details` روی n8n MCP در این نشست خطای داخلی ابزار داد؛ current draft parity تأیید نشده. این را به‌عنوان عیب قطعی نسخهٔ فعلی گزارش نکن.

### اقدام بعدی
1. فقط‌خواندنی از نسخهٔ ثبت‌شدهٔ فعلی `bale_crm 2` (version `2876a51e-a8f6-4a2e-ac2a-15fab14e4f51`) نودهای Planner Agent، Task Generator Agent، CRM Dependency Check Agent، Build Final Tasks، Knowledge Builder، Build Answer Context، Build Response Planning Context، Response Strategy Agent، Build Response Writer Context و Response Guard را بخوان و فقط بخش‌های قرارداد/فیلدهای مرتبط را بردار.
2. اگر ابزار هنوز unavailable است، ادامهٔ کار روی main workflow متوقف بماند؛ به‌جای تکرار بی‌پایان call یا حدس فیلد، قرارداد candidate و آزمون‌های مستقل را از روی T-406 آماده نگه دار.
3. اگر gap در نسخهٔ فعلی تأیید شد، در candidate جدا request-assignment را از answer-part تفکیک کن؛ درخواستِ چند fact برای یک entity (مثل price و inventory) باید چند request-part مستقل داشته باشد. ارتباط هر part با domain/task و evidence باید صریح و قابل اعتبارسنجی باشد.
4. Candidate no-I/O را برای product-only، service-only، mixed-domain، چند part برای یک entity، چند entity در یک domain، optional enrichment واقعاً درخواست‌نشده، owner مبهم، valid-empty، retrieval error، duplicate IDs و mapping گمشده بساز و اجرا کن. عدم وجود mapping باید fail-closed باشد.
5. فقط بعد از candidate PASS و read-back می‌توان integration را بررسی کرد. هیچ main workflow edit تا آن زمان مجاز نیست.

**Blockerهای مستقل:** DATA-008 (هدرهای تکراری Customer_State)، ID-001 (منبع هویت عملیاتی)، شواهد منبع فیزیکی و target عددی token/latency/cost.

## سابقهٔ اقدام — بررسی سیاست خطای lookupهای اختیاری در برابر خطاهای الزامی (superseded by T-404/T-405)

**کارهای قراردادمحور تکمیل‌شده:**
- T-401 / Execution 3269: زنجیرهٔ synthetic legacy row → DATA-010 canonical envelope → T-399 compatibility projection؛ **14/14 case و 38/38 assertion PASS**.
- T-402 / Execution 3271: قرارداد bridge بین mock caller و T-400؛ **13/13 case و 24/24 assertion PASS**.
- T-403 / Execution 3272: نگاشت وضعیت‌های T-400 به دسته‌های سازگار Knowledge Builder؛ **17/17 case و 20/20 assertion PASS**.
- شواهد و محدودیت هرکدام در specificationهای 52، 53 و 54 ثبت شده‌اند. هیچ‌کدام workflow اصلی یا gateway زنده را اجرا نکرده‌اند.

### گلوگاه فعلی

بازخوانی read-only کد اصلی Knowledge Builder نشان می‌دهد `overallStatus` با شکست هر domain درخواستی به `partial/failed` می‌رود؛ این شامل domain اختیاری هم می‌شود. هم‌زمان، `required_retrieval_complete` فقط از domain/taskهای الزامی محاسبه می‌شود. در این وضعیت ممکن است همهٔ نیازهای الزامی پاسخ‌دادنی باشند، اما شکست lookup اختیاری وضعیت کلی را پایین بیاورد. هنوز روشن نیست این رفتار، سیاست مطلوب محصول است یا بیش‌ازحد سخت‌گیرانه.

### گام امن بعدی

1. یک ماتریس کوچک T-404 فقط با دادهٔ مصنوعی بساز که دو سیاست را کنار هم بسنجد: **A)** هر شکست lookup در status کلی لحاظ شود؛ **B)** شکست optional فقط diagnostic بماند و وضعیت کامل‌شدن نیازهای الزامی را تغییر ندهد. در هر دو سیاست باید خطا و علت آن حفظ شود و هیچ شکست اختیاری به «نتیجهٔ خالی» تبدیل نشود.
2. معیار تصمیم را از نظر رفتار پاسخ مشخص کن: اگر همهٔ required retrievalها موفق/خالیِ معتبرند و فقط یک optional lookup شکست خورده، آیا پاسخ grounded باید complete بماند یا partial شود؟ تا وقتی قرارداد acceptance روشن نیست، policy را تغییر نده.
3. در همان ماتریس تأیید کن `application_error`, `transport_error`, `invalid_result_schema` و `invalid_request` در خروجی سازگار قدیمی به `error` نگاشت شوند ولی `source_status/failure_kind/error_code` از دست نروند؛ `missing_result` جدا بماند.
4. بعد از PASS در T-404، فقط یک candidate no-I/O برای projection این status metadata ارزیابی شود. Knowledge Builder اصلی، callerها، childهای Product/Service و هر endpoint همچنان دست‌نخورده بمانند.

**منع ثابت:** هیچ اجرای `bale_crm 2`، caller اصلی، Product/Service child یا gateway؛ هیچ تغییر شیت/CRM/Qdrant، Indexer، send path یا دادهٔ واقعی. هدرهای تکراری Customer_State و منبع هویت عملیاتی همچنان blockerهای مستقل DATA-008 / ID-001 هستند.

---

## اقدام بعدی — پس از T-399: تطبیق قرارداد با T-396 و ساخت زنجیرهٔ مصنوعی انتها‌به‌انتها (2026-10-23)

**T-399:** Execution 3265، 21/21 case و 60/60 assertion PASS در projection کانونیکال به compatibility. Harness مستقل و inactive/unpublished باقی ماند. مرجع: [spec 50](phase-specification/50_T399_DATA010_COMPATIBILITY_PROJECTION_2026-10-23.md).

### گام بعدی
1. قرارداد و کد مدل T-396 را فقط‌خواندنی بخوان و بررسی کن آیا خروجی آن با ورودی DATA-010 هم‌شکل است یا نیاز به mapper آشکار بین Legacy flat row → canonical envelope → compatibility projection دارد.
2. یک زنجیرهٔ مصنوعی جدید که هیچ workflow دیگری را صدا نمی‌زند بساز: legacy fixture → canonical envelope → T-399 projection → assertions. هیچ Google Sheets، Product/Service child، HTTP، CRM، Qdrant یا مسیر ارسال وصل نشود.
3. برای هر shape mismatch، به‌جای auto-coercion، یک mapper صریح و versioned تعریف کن و آزمون منفی برای status/error/missing scope اضافه کن.
4. خروجی موفق این زنجیره فقط `PASS_SCOPED_SYNTHETIC_END_TO_END_CONTRACT` است؛ integration/runtime فیزیکی تا رفع DATA-008 و منبع truth DATA-002/006/007 باز می‌ماند.
5. پس از تطبیق زنجیره، گلوگاه بعدی parent caller tests با HTTP node pinned/mock خواهد بود، تنها در صورتی که ابزار تست bypass کامل gateway واقعی را تضمین کند.

**منع ثابت:** T-396، main `bale_crm 2`، Sheet اصلی و childهای واقعی دست‌نخورده/اجرا‌نشده بمانند؛ هیچ live send، Qdrant یا Product Indexer operation.

---

## اقدام بعدی — بعد از T-398: آداپتر projection کانونیکال به ورودی سازگار (2026-10-23)

T-398 ثبت شد: اجرای 3255 چهار caller واقعی n8n را به mock child اختصاصی وصل کرد (4/4 case و 16/16 assertion PASS). اجرای 3262 نیز propagation یک exception واقعیِ مصنوعی از child به caller را آزمود (3/3 assertion PASS)؛ Execution 3263 خطای مورد انتظار child بود. سند: [49](phase-specification/49_T398_MOCK_CALLER_STATUS_AND_THROWN_ERROR_TEST_2026-10-23.md). Child/transport error envelopeها synthetic بودند؛ قطعی شبکه و gateway عملیاتی آزمایش نشده است.

### گام بعدی
1. یک harness مستقل برای تبدیل `crm.customer-context/1.0.0` canonical envelope به compatibility input مورد انتظار `Build Customer Context` بساز؛ ورودی‌ها فقط synthetic باشند و هیچ adapter/main node زنده‌ای فراخوانی نشود.
2. fail-closed rejected envelope؛ حفظ Business_ID/Customer_ID/Platform_User_ID و inbound Turn_ID/Inbound_Message_ID؛ current inbound خارج از Recent_Turns؛ حداکثر پنج تبادل قبلی؛ provenance و تفاوت missing/null/empty/0/false/unknown؛ type mismatch؛ و عدم تأیید delivery بدون receipt را assert کن.
3. نتیجه باید ورودی flat سازگار را از metadata کانونیکال جدا نگه دارد؛ هیچ شیت یا نود اصلی تا پایان آزمون تغییر نکند.
4. پس از PASS این projection، یک crosswalk شفاف میان DATA-010 و خروجی موجود T-396 بساز. فقط بعد از آن دربارهٔ candidate integration تصمیم بگیر.
5. خطای واقعی HTTP transport فقط در harness مستقل و با HTTP node کاملاً pinned/mock بررسی شود؛ هیچ gateway زنده فراخوانی نشود.

**منع ثابت:** bale_crm 2 و childهای واقعی Product/Service اجرا/ویرایش نشوند؛ هیچ Sheet/Qdrant/Product Indexer/send-path عملیات نشود؛ تمام harnessها inactive/unpublished باقی بمانند.

---

## اقدام بعدی — پس از تشخیص دو شکاف در retrieval و محدودیت اجرای parent (2026-10-23)

### شواهد جدید
- T-397 / Execution 3249: **21/21 سناریو، 56/56 assertion PASS** در harness مرجع مصنوعی بدون I/O.
- T-398 / Execution 3250: 9 حالت مصنوعی؛ 7 رفتار با قرارداد هدف مطابق، 2 شکاف:
  1. خطای اپلیکیشن و شکست انتقال هر دو به `error` تبدیل می‌شوند.
  2. `count=0` بدون آرایهٔ معتبر `products[]/services[]` به‌عنوان `empty` طبقه‌بندی می‌شود.
- اسناد T-398: [spec 49](phase-specification/49_PARENT_CALLER_RETRIEVAL_CONTRACT_DIAGNOSTIC_2026-10-23.md)، [report](backups/qa_parent_caller_contract_diagnostic_execution3250_2026-10-23.json)، [code](tests/qa_parent_caller_contract_diagnostic_source_3250.js).
- parent/child mock harness هم ساخته شد، اما فراخوانی اجرای workflow به‌دلیل safety check ابزار مسدود شد؛ **execution ID ندارد**. این محدودیت را دور نزن و نتیجهٔ runtime ادعا نکن. هر دو harness غیرفعال‌اند: [Parent](https://desktop-60tp8ff.tail10f800.ts.net/workflow/j5BCnVByOS9Tvqfx) و [Child Stub](https://desktop-60tp8ff.tail10f800.ts.net/workflow/S6a9RaCBjEgzlKLA).

### ادامهٔ امن
1. به‌جای تکرار اجرای مسدودشده، یک projection candidate جداگانه با ورودی‌های canonical مصنوعی بساز که T-396 flat legacy adapter را به envelope نسخه‌دار DATA-010 نگاشت کند؛ شرط accepted فقط با Business_ID, Customer_ID, Channel/Account/Platform_User_ID صریح و بدون alias ساختگی باشد.
2. suite باید rejectهای هویت مفقود/مبهم، عدم نشت tenant، current inbound جدا، Recent_Turns حداکثر 5، provenance، legacy snapshot غیر authoritative و context=null در حالت رد را assert کند.
3. در کنار آن، دو شکاف T-398 را به regression assertions ثابت تبدیل کن: `count=0` بدون آرایهٔ معتبر نباید valid-empty باشد؛ transport failure باید از application error جدا بماند. این اصلاح را فقط در قرارداد/کاندید ایزوله انجام بده، نه در Knowledge Builder اصلی.
4. نگاشت فیزیکی Customer_State همچنان BLOCKED است؛ اگر ابزار امن برای تشخیص دقیق موقعیت duplicateها اجازه نمی‌دهد، تکرار اجرا یا خواندن ردیف زنده انجام نده. هدرها تغییر نکنند.
5. قبل از integration candidate، کد canonical projection و parent/caller failure contract باید در harnessهای مستقل پاس شود و read-back نشان دهد همه غیرفعال و بدون I/O مانده‌اند.

**ثابت:** main `bale_crm 2` inactive/unpublished؛ هیچ live Product/Service child یا gateway، caller/sender، Sheets/CRM/Qdrant، Product Indexer، یا send path اجرا نشود.

---

## اقدام فوری بعدی — پس از T-397 و crosswalk فقط‌خواندنی (2026-10-23)

### نتیجه‌ای که اکنون قابل اتکاست
- T-397 / Execution 3249 در harness مستقل n8n با **21/21 سناریو و 56/56 assertion PASS** تمام شد. workflow ID `HK5B0zKQJ6E24DqP`، دو node، بدون I/O، inactive/unpublished و post-run read-back سالم. این فقط PASS_SCOPED_N8N_SYNTHETIC_CONTRACT_HARNESS است؛ نه production adapter/runtime integration.
- فایل‌ها: [spec 47](phase-specification/47_QA005_DATA010_CONTRACT_REFERENCE_MODEL_2026-10-23.md)، [harness source](tests/qa_005_n8n_harness_code_execution3249.js)، [result](backups/qa_005_contract_reference_model_result_2026-10-23.json)، [TEST_INDEX](TEST_INDEX.md).
- [Crosswalk 48](phase-specification/48_DATA008_DUPLICATE_HEADER_CONSUMER_CROSSWALK_READONLY_2026-10-23.md) مشخص می‌کند کدام فیلدهای تکراری در graph فعلی مصرف می‌شوند؛ اما **هیچ ستون فیزیکی را برای مقدار نهایی انتخاب نمی‌کند**.

### ترتیب کار بعدی؛ بدون نیاز به دخالت مالک در این مرحله
1. یک harness مجزای no-I/O برای Product/Service parent-call contract آماده و اجرا کن: child resultهای success-with-records، valid-empty، application error و transport-like failure را به‌صورت fixture تزریق کن. فقط قرارداد رفتار parent بررسی شود؛ Product/Service child اصلی، HTTP gateway و caller اصلی اجرا نشوند.
2. هم‌زمان کاندید projection adapter را با synthetic canonical objects در harness جدا بررسی کن؛ ورودی legacy flat در برابر خروجی `crm.customer-context/1.0.0` و compatibility projection را assert کن. هر divergence از Build Customer Context فعلی در گزارش بماند، نه اینکه نود اصلی اصلاح شود.
3. برای 24 متن عادیِ ستون‌های نامزد JSON، تا زمانی که نوع قراردادی/مصرف‌کننده معلوم نیست به‌صورت text نامعتبر برچسب نزن. هر فیلد بدون مدرک نوع همچنان OPEN بماند.
4. هدرهای تکراری Customer_State: graph consumer مشخص شده، اما mapping فیزیکی BLOCKED است. برای تعیین ستون لازم است source position و serialization به‌شکل read-only و بدون افشای مقادیر مشتری قابل مشاهده باشد؛ اگر boundary امن/ابزار در دسترس نیست، از همین حد جلوتر نرو.
5. فقط پس از عبور harnessها، موضوع integration candidate را با read-back ایزوله بررسی کن. هیچ تغییر main workflow پیش از قرارداد فیزیکی و پذیرش test evidence مجاز نیست.

### Gates باز برای ورودی مالک (فقط وقتی واقعاً تصمیم‌ساز باشند)
- تأیید مقدار هدف token/latency/cost، پس از baseline provider واقعی؛ character count جای token نیست.
- هر تصمیمی که تعیین منبع حقیقت عملیاتی یا تغییر فیزیکی sheet را لازم داشته باشد؛ تا آن موقع candidateها synthetic می‌مانند.

**قید ثابت:** `bale_crm 2` inactive/unpublished و دست‌نخورده؛ هیچ send، caller زنده، Sheets/CRM/Qdrant/HTTP access، Product Indexer یا fixture harvesting تکراری انجام نشود.

---

## اقدام بعدی — crosswalk هدرهای تکراری تکمیل شد؛ موانع runtime مشخص‌تر شدند (2026-10-23)

بازخوانی فقط‌خواندنی نسخهٔ ذخیره‌شدهٔ bale_crm 2 (versionId: 2876a51e-a8f6-4a2e-ac2a-15fab14e4f51، 72 node، inactive/unpublished) برای هدرهای تکراری انجام شد. سند [48 — DATA-008 duplicate-header consumer crosswalk](phase-specification/48_DATA008_DUPLICATE_HEADER_CONSUMER_CROSSWALK_READONLY_2026-10-23.md) ثبت شده است.

یافتهٔ کلیدی: هشت نام تکراری به Build Customer Context می‌رسند، Updated_At در پیکربندی/کد ذخیره‌شدهٔ این workflow consumer مستقیم نداشت؛ اما این **ستون فیزیکی درست را مشخص نمی‌کند** و نبود literal reference اثبات نمی‌کند فیلد در جای دیگری مصرف نمی‌شود. خود نود هم tenant filter روی User_ID به‌تنهایی، default تاریخچه به 20، حذف شناسه/receipt/source از Recent_Turns، عدم dedupe پیام فعلی، و collapse بعضی حالت‌های خالی/نوع نامعتبر را دارد. هیچ‌یک اصلاح نشده‌اند.

### اقدامات امن بعدی
1. در harness جداگانهٔ no-I/O، با synthetic canonical envelopes رفتار قرارداد پیشنهادی را تثبیت کن و تفاوت‌های موجود Build Customer Context را به‌عنوان regression control نگه دار؛ نود اصلی را تغییر نده.
2. parent/caller success، valid-empty، child error و transport-error را با mock childهای جداگانه در یک copy مستقل بیازمای. Product/Service childهای موجود و gatewayهای HTTP نباید فراخوانی شوند.
3. برای هدرهای فیزیکی تکراری، اگر فقط گزارش Gemini و graph در دسترس است، آن‌ها را BLOCKED نگه دار؛ شواهد فعلی برای انتخاب E در برابر BF یا هر alias دیگر کافی نیست. در صورت نیاز به مقدار خام، روش read-only امنی لازم است که موقعیت ستون را حفظ کند و دادهٔ مشتری را افشا نکند.
4. پس از تثبیت crosswalk و قرارداد، projection adapter در harness ایزوله به DATA-010 متصل و regression شود. سپس actual runtime proof جداگانه؛ تا آن زمان PASS_SCOPED به معنی integration PASS نیست.

**ممنوع:** اجرای Google Sheets node، Product/Service child یا gateway زنده؛ تغییر/فعال‌سازی bale_crm 2؛ Qdrant یا Product Indexer؛ send/caller زنده؛ تغییر هدر یا دادهٔ اصلی.

---

## اقدام بعدی — پس از PASS محدود QA-005 (2026-10-23)

**نتیجهٔ تازه:** مدل مرجع QA-005 با 21/21 سناریو و 56/56 assertion بدون شکست گزارش شد؛ نتیجه فقط contract-level و synthetic است، نه adapter runtime یا n8n integration. اسناد: [specification 47](phase-specification/47_QA005_DATA010_CONTRACT_REFERENCE_MODEL_2026-10-23.md)، [runner](tests/qa_005_contract_reference_model.py)، [result](backups/qa_005_contract_reference_model_result_2026-10-23.json).

### مسیر امن بعدی
1. crosswalk معناییِ غیرمخرب برای 9 گروه هدر تکراری Customer_State بساز: موقعیت ستون، مصرف‌کنندهٔ workflow، نوع مورد انتظار، نقش منطقی احتمالی و درجهٔ قطعیت. مقدار خام ردیف را افشا نکن؛ header/ستون را تغییر نده؛ مورد غیرقابل‌اثبات BLOCKED بماند.
2. 24 مقدار متنی گزارش‌شده در ستون‌های نامزد JSON را فقط وقتی طبقه‌بندی کن که نوع واقعی فیلد و مصرف‌کننده معلوم باشد. نام ستون به‌تنهایی قرارداد نیست.
3. با stubهای مصنوعی، success / valid-empty / source-error / transport-error را در parent کپی مستقل آزمایش کن؛ childهای اصلی Product/Service و gatewayهای HTTP را اجرا نکن.
4. سپس projection adapter را در harness جدا با DATA-010 تطبیق بده. تنها پس از PASS محدود و read-back می‌توان دربارهٔ integration candidate تصمیم گرفت؛ bale_crm 2 inactive/unpublished می‌ماند.
5. سقف token/latency را جعل نکن؛ ابتدا usage/latency واقعی در harness مجاز baseline شود، سپس مقدار هدف تعیین گردد.

**منع ثابت:** هیچ تغییر/اجرای main workflow، Sheet اصلی، Qdrant، Product Indexer، caller/sender واقعی یا send path؛ درخواست عمومی تکراری به Gemini و جمع‌آوری serial از FX-009…FX-018 ممنوع.

---

## اقدام بعدی — پس از ممیزی یک‌بارهٔ Gemini: تثبیت قرارداد و QA ایزوله (2026-10-23)

فاز تعریف هدف/تسک بسته شده است: **19 هدف، 62 شناسهٔ تسک یکتا و هیچ ID تکراری/جاافتاده در رجیستر جامع**. مرجع: [36_GOAL_TASK_COMPLETENESS_AUDIT_2026-10-22.md](phase-specification/36_GOAL_TASK_COMPLETENESS_AUDIT_2026-10-22.md). اکنون پنج قرارداد منطقی و دو crosswalk پشتیبان ساخته شده‌اند: DATA-010، SCOPE-001، ID-001، CFG-001 و ARCH-001 (فایل‌های 37 تا 41)، به‌علاوهٔ [یافته‌های graph فقط‌خواندنی 42](phase-specification/42_GATE1_READONLY_WORKFLOW_SOURCE_FINDINGS_2026-10-22.md) و [crosswalk منبع/فیلد 43](phase-specification/43_DATA_002_006_007_SOURCE_OF_TRUTH_CROSSWALK_DRAFT_2026-10-22.md). همه draft مستنداتی‌اند، نه approval یا اجرای live.

**قید طراحی جدید مالک — زبان فارسی، کم‌حجمی و مدیریت ساده (2026-10-22):** استاندارد متمرکز در [فایل 44](phase-specification/44_PERSIAN_FIRST_DATA_ORGANIZATION_STANDARD_2026-10-22.md) ثبت شده است. مستندات و توضیحات انسانی فارسی باشند؛ کلیدهای فنی مصرف‌شده در n8n/API بدون بررسی تغییر نکنند؛ از ستون‌های دوگانهٔ فارسی/انگلیسی و تکرار بی‌دلیل داده پرهیز شود؛ مرز کسب‌وکار/مشتری در تمام lookupها صریح باشد.

**نتیجهٔ انتقال بستهٔ V2 (GEMINI-REPORT، 2026-10-22):** طبق گزارش مالک از Gemini، ۱۳ تب `V2_*` به `Bale_CRM_Test` اضافه شده‌اند و تب‌های قبلی دست‌نخورده‌اند. این تأییدِ گزارش‌شدهٔ کپی تب‌هاست، نه تأیید محتوای تمام سلول‌ها، adapter runtime یا اتصال n8n. از این تب‌ها فقط برای تست مصنوعی استفاده شود؛ فعلاً rename، ادغام schema یا اتصال به workflow ممنوع است.

**ممیزی یک‌بارهٔ Gemini انجام شده است (گزارش مالک، 2026-10-23):** 33 تب inventory شده‌اند؛ فرهنگ فیلد شامل 362 ستون از شش تب اصلی و 13 تب V2 است؛ موقعیت 9 نام تکراری Customer_State گزارش شده؛ 49 header در CRM_Final و V2_Legacy_CRM_Final از نظر متن/case/ترتیب منطبق گزارش شده‌اند. تفسیر و پنج پیشنهاد تصمیم در [46](phase-specification/46_GEMINI_ONE_PASS_AUDIT_INTERPRETATION_2026-10-23.md)، موارد منبع در [43](phase-specification/43_DATA_002_006_007_SOURCE_OF_TRUTH_CROSSWALK_DRAFT_2026-10-22.md) و decision register ثبت‌اند. این شواهد GEMINI-REPORT هستند. برای موارد پوشش‌داده‌شده درخواست دوباره از Gemini نکن؛ فقط یک gap مادیِ مشخص بعد از QA/read-only بررسی می‌تواند درخواست بعدی را توجیه کند. درخواست serial برای FX-009…FX-018 همچنان ممنوع است.

**گام بعدی مستنداتی، بدون تغییر workflow یا Sheet:**
1. DATA-008/DATA-006: از گزارش یک‌باره برای inventory ستون‌ها استفاده کن؛ اما پیش از حل معنایی 9 هدر تکراری Customer_State، حذف/rename یا map-by-name انجام نده. اگر لازم بود برابری/تفاوت مقادیر را با روش read-only و بدون افشای row values بررسی کن؛ اگر دسترسی امن موجود نیست، این مورد را blocker نگه دار.
2. DATA-002/DATA-007: برای هر موجودیت منبع اصلی، مالک، تازگی، سیاست تعارض و نقش index را تفکیک کن. CRM_Final در مسیر CRM Lookup پیکربندی شده اما event و snapshot را ترکیب می‌کند؛ product و Services کاندید کاتالوگ‌اند؛ منبع قطعی/تازگی product indexing همچنان باز است و Qdrant master فرض نمی‌شود. V2 فقط synthetic fixtures است.
3. همسوکردن DATA-010/SCOPE-001/ID-001/CFG-001/ARCH-001 مطابق فایل 44 و findings سند 42/46: scope اجباری کسب‌وکار/مشتری/کانال، کلیدهای یکتا، وضعیت تحویل، provenance، Persian field crosswalk و جداسازی raw history از snapshot/summary را تثبیت کن. پیشنهاد پیش‌فرض multi-tenancy: جداول مشترک با Business_ID اجباری + کلید مرکب scopeدار؛ این پیشنهاد physical implementation را مجاز نمی‌کند.
4. بعد از هم‌راستایی قراردادها، QA-005 را به‌صورت یک suite ایزوله و no-I/O بساز و اجرا کن: duplicate/ambiguous header, cross-tenant collision, missing/ambiguous identity, valid-empty vs source-error, stale data, provenance/delivery, JSON parse contract و token/context budget. هیچ main/caller/sender/endpoint زنده را اجرا نکن؛ نتیجهٔ Gemini به‌تنهایی adapter runtime PASS نیست.

**مدرک وضعیت:** [Execution 3125](backups/fx_adapter_fixture_audit_execution3125_2026-10-22.json) فقط ممیزی static Fixtureهاست؛ adapter runtime pass نیست.

**نتیجهٔ read-back تکمیلی Gemini (2026-10-23):** شمارش فیزیکی گزارش‌شده، 148 ستون اصلی + 214 ستون V2 = 362 ردیف فرهنگ فیلد را تطبیق می‌دهد؛ 35 تب در پنج گروه (6 اصلی، 13 V2، 9 سناریویی TEST، 5 Adapter V1، 2 گزارش) ثبت شده‌اند. بنابراین درخواست مجدد از Gemini برای شمارش تب‌ها/ستون‌ها لازم نیست. فقط آمار JSON به QA ایزوله نیاز دارد: کد 36 مقدار از ستون عنوانی گزارش را false positive گرفته؛ پس از حذف آن‌ها، 24 متن عادی در ستون‌های کاندید JSON باقی می‌ماند که JSON نامعتبر محسوب نمی‌شوند و باید قراردادشان تعیین شود. جزئیات و محدودیت شواهد در [46](phase-specification/46_GEMINI_ONE_PASS_AUDIT_INTERPRETATION_2026-10-23.md). هیچ fixture اضافی از Gemini درخواست نشود.

**Safety:** `bale_crm 2` و سایر workflowهای اصلی دست‌نخورده و inactive/unpublished بمانند. هیچ Sheet، caller/sender، Qdrant یا Product Indexer اجرا/تغییر نکند. این گام فقط اسناد و تصمیم‌های قراردادی را می‌بندد.

---

## تصمیمات تاریخیِ اقدام بعدی — غیرقابل اجرا دوباره

بخش‌های قبلی مربوط به پرامپت‌های #28 تا #34 و read-back ردیف‌های FX-001 تا FX-008 حذف/جمع‌بندی شده‌اند تا از تکرار رفت‌وبرگشت جلوگیری شود. آن پرامپت‌ها historical evidence هستند، نه اقدام بعدی. تصمیم جاری: FX-009 تا FX-018 را از Gemini به‌صورت تکی جمع نکن؛ از T-396 فقط به‌عنوان نقطهٔ شروع قراردادی استفاده کن، نه schema قطعی.

- Fixture audit: [Execution 3125](backups/fx_adapter_fixture_audit_execution3125_2026-10-22.json) — 18/20 static structural assertion pass، 21 findings/11 blockers؛ نه Adapter runtime pass.
- Contract findings: [read-only workflow findings 42](phase-specification/42_GATE1_READONLY_WORKFLOW_SOURCE_FINDINGS_2026-10-22.md) و [source-of-truth crosswalk 43](phase-specification/43_DATA_002_006_007_SOURCE_OF_TRUTH_CROSSWALK_DRAFT_2026-10-22.md).
- Decision record: [35 — stop fixture harvesting](phase-specification/35_DECISION_STOP_FIXTURE_HARVEST_USE_T396_BASELINE_2026-10-22.md).

---

## Latest decision — T-390 confirms value of recent conversation context (2026-10-20)

- The owner clarified the purpose of the recent window: preserve conversational continuity for references like “اون یکی” in addition to durable customer memory gathered across the conversation. Keep it; do not remove it.
- In the current data shape, one `Recent_Turns` item is a complete customer/assistant exchange. Use **5 prior completed exchanges as the baseline**; compare 10 only if it gives measurable benefit.
- T-390 used real Groq on synthetic vehicle-service context. Execution 3016: current 2-turn projection asked for clarification; 5-turn window with the comparison visible resolved “اون یکی” to کارشناسی رنگ; when the comparison was outside 5 turns, the model asked for clarification. In the 10-turn control the older comparison was visible, but the model still asked for clarification after six intervening exchanges. Evidence: `backups/bale_crm_2_t390_recent_reference_stability_5v10_2026-10-20.json`.
- This shows recent context can improve near-term reference resolution, while 10 does not guarantee recovery of older references. Use clarification when ambiguous rather than forcing a guess.
- Do not send 10 turns to every agent by default. Next, audit the prompt projections and implement/test a scoped recent-reference context path; retain the current inbound separately. Separately test rolling `Conversation_Summary` and `Current_State` updates after successful delivery. No main workflow change yet.

---
## Latest decision — T-389 actual LLM probe (2026-10-20)

- T-388 structurally verified the exact main Builder code for 5 and 10 turns; T-389 then used the real Groq model on synthetic data. Evidence: `backups/bale_crm_2_t389_actual_llm_context_window_probe_2026-10-20.json`.
- Accurate `Conversation_Summary` + `Current_State` let the current prompt identify the two options with a 5-turn setup (1,161 input tokens; valid JSON). This is a scoped positive control, not a full answer-path pass.
- With stale summary/state, both current-mode 5 and 10 cases used exactly 975 input tokens and did not surface the options: the prompt trims this role to the last 2 turns. A candidate full-window 10 case costs 1,262 prompt tokens (+179 vs full 5), but the analyst still did not explicitly surface both products in its top-five facts even with T005 included.
- Decision after T-390: keep the recent window as a separate short-term context layer (5 paired exchanges baseline); do not remove it or automatically expand every agent to 10. Build/test the update contract for `Conversation_Summary` and `Current_State` after a successful response: active entities/decision, current constraints, open question, current intent and source turn IDs must roll forward; an undelivered response must not be written as sent. Keep current inbound separate. Then repeat 1–5 exchange reference controls and clarify when the referent falls outside the window.
- LLM probe workflow `vzcLr8GaMShgjSdU` remains inactive, 4 nodes / 3 connection sources. A first 512-output-token attempt was truncated; the accepted cases used 768 output tokens. Groq TPM blocked one batch subcall; it was successfully retried alone. Main workflow stays inactive/unpublished.
- **Caller correction:** owner verified both Product Lookup caller nodes work; do not edit them based on the serialized leading `=` observation alone. R-276 is still PARTIAL solely because safe mock child outputs are needed to test parent error/empty/success behavior.

---
## Latest direction — two-layer customer memory, T-388 windows, and caller status (2026-10-20)

- Project-owner clarification supersedes any interpretation that would replay the customer's entire transcript: maintain durable `Memory_Summary`, rolling `Conversation_Summary`, and a configurable short `Recent_Turns` window. Current inbound is separate and mandatory. Baseline is 5 prior completed turns, compare 10.
- Synthetic fixture is now stored in `fixtures/customer_context_two_layer_testdata_2026-10-19.json`; full test/schema/caller notes are in `CUSTOMER_CONTEXT_TEST_FIXTURES.md`. The downloadable workbook created in the current chat contains 3 synthetic customers, 17 turn rows, 5/10-turn snapshots, 20 planned C/D cases, and field mapping.
- Recent-turn implementation detail: `Build Customer Context` defaults to 20 turns if `Recent_Turns.max_turns` is absent; the Planner Agent projects only the last 3 turns and Customer State & Style Analyst only the last 2. Treat these as current implementation details, not the intended policy; validate a deliberate 5-turn baseline against 10.
- Read-only finding: `Load Customer State` in `bale_crm 2` uses `returnFirstMatch=true`; `Build Customer Context` expects nested JSON fields (`Profile`, `Facts`, `Preferences`, `Purchase_History`, `Service_History`, `Recent_Turns`, `Automation_State`, etc.). The project-owner's first schema is mostly flat and mixes customer-state and turn fields. Define an explicit mapper and keep one row per customer in `Customer_State` plus a separate `Conversation_Log`; do not populate/alter the live sheet yet.
- The main draft currently has no downstream main connection from `Response Guard`, so state write-back after delivery is not present/proven. Desired write-back must be gated by successful delivery acknowledgement; no real send is part of these tests.
- Owner manually tested `Call 'Product Lookup'` and `Call 'Product Lookup'1`; both work, and replacing the existing code with identical code did not reproduce a failure. Do not recommend further edits to those nodes based only on the serialized leading `=`. R-276 remains PARTIAL only because safe parent-level mocking of Execute Workflow outputs is unavailable; Product/Service child workflows contain HTTP POST search gateways. Use no-I/O stubs in a separate test-parent copy.
- Product Lookup and Service Lookup each contain an HTTP POST search gateway. Never run the live parent/callers to check outputs. Create isolated no-I/O test stubs and point only a separate test-parent copy to them before testing product/service success, valid-empty, child error and transport-like failure.
- Current answer roadmap is **46 scenario slots** (A5/B10/C12/D8/E5/F6), not 44; 20 C/D synthetic context/token test cases are now enumerated. This is planning, not a test run.

## T-388 update — context window 5 vs 10 (2026-10-20)

- PASS_SCOPED structural/projection evidence in inactive harness `CAfDOOECfyg9IkTc`: final executions 3008 (5) and 3009 (10); exact main `Build Customer Context` code; no I/O.
- 5 turns retain T007–T011; 10 retain T002–T011. Current T012 remains separate. Full context JSON grew 3,353→4,168 characters (+815); this is not a token count.
- Main prompt sources re-trim recent turns to 3 in Planner Agent, 2 in Customer State & Style Analyst, and 3 in CRM Question Prioritizer. Therefore 5 vs 10 has the same projected turn content under current prompts.
- Fresh `Conversation_Summary` naming both comparison options supplies enough context for the synthetic reference case. If summary and `Current_State` are stale, the current role projections fail to preserve both names even with a 10-turn configured builder. A candidate simulation using the full configured window restores the older entity only at 10; it is not an LLM test.
- Actual answer quality and provider-token use are not tested; relevant Groq answer-agent credential assignment is pending. Keep C3/D3 open and do not claim an LLM end-to-end pass. Full evidence: `backups/bale_crm_2_t388_customer_context_window_5v10_2026-10-20.json`.

### Next safe steps

1. No Product Lookup locator edit is currently indicated: the owner manually verified both Product Lookup callers work. Keep R-276 limited to safe mocked-child tests in a separate test-parent copy.
2. Agree the data mapping contract: one customer-state snapshot row per user plus a separate turn log; define provenance/status representation and preserve `Opt_Out` as a hard control.
3. Use synthetic fixtures to test rolling `Conversation_Summary` / `Current_State` updates, including a stale-summary negative control. Keep `Recent_Turns` as a distinct continuity layer with 5 paired exchanges as baseline; test reference resolution at 1–5 exchange distance, ask clarification outside/when uncertain, and compare 10 only for specific cases where it may add value.
4. Build only mock Product/Service sub-workflows for R-276 caller tests. No real HTTP gateway calls.
5. Only after these controls pass and explicit approval is given, design the write-back chain after successful response delivery; keep the main workflow inactive/unpublished.

**Safety boundary:** no new n8n execution or workflow mutation was performed during this read-only audit. No main/caller/sender execution, real message, CRM/Sheets/Qdrant write, Product Indexer mutation, `mode=index`, activation or publication. R-278 remains BLOCKED pending a real approved non-Product/Service source/schema.

---
## Latest checkpoint — T-387 retrieval adapter contract harness PASS_SCOPED (2026-10-19)

- Created inactive, two-node workflow **CRM — Retrieval Adapter Contract Harness (No I/O)**, ID `hXNzSjTUojpkMHDL`, version `c04ff3f1-9671-4878-ad1b-c07ceb76ad62`; validated before creation.
- Executions 2977–2981 PASS for five synthetic contract cases: valid normalized record, unsupported-domain rejection, valid-empty result, source error kept distinct from empty, and `mode=index` rejection. All outputs explicitly report no source I/O, writes or indexing.
- Artifact: `backups/bale_crm_2_t387_retrieval_adapter_contract_harness_2026-10-19.json`; full plan: `ANSWER_SYSTEM_COMPLETION_ROADMAP.md`.
- Scope limit: this is a contract normalizer, not a real retrieval adapter. It does not query a real non-Product/Service source. R-278 remains BLOCKED until an approved source/schema is identified; R-276 remains PARTIAL.
- Superseded earlier T-387 count: the roadmap now has 46 initial scenario slots (A5/B10/C12/D8/E5/F6). T-387 gives five synthetic adapter-contract results; T-388 gives scoped context-window structure/projection evidence but does not close the LLM-quality/token scenarios. Do not equate this with 39 guaranteed executions.
- Final read-back: workflow inactive, activeVersionId=null, two nodes, one connection-source entry, exactly five test executions. No other workflow or external system was changed.

## Updated continuation plan — answer system roadmap and context gaps (2026-10-19)

- New plan: [ANSWER_SYSTEM_COMPLETION_ROADMAP.md](ANSWER_SYSTEM_COMPLETION_ROADMAP.md), commit e0654afbb9376fff5fd70af016fee62c0527fb8a.
- The plan lists **44 initial minimum scenario slots** across Gate 10 claim safety (5), retrieval adapter/domain genericity (10), conversation/customer context (10), token budget/context quality (8), caller/transport isolation (5), and integrated regression (6). This is a planning estimate, not 44 guaranteed executions; deduplicate against accepted artifacts before running.
- Important: the existing Phase 3 workflow `n8n crm phase 3` / `QVA20xGdHeAObG5P` already contains an **interface-only event-store adapter contract**, with no storage binding or persistence. It is NOT the missing R-278 retrieval/domain adapter and does not load customer history.
- The live answer path has **not been proven** to load the last 5/10 messages, durable preferences, or full customer behavior end-to-end. Add explicit history-source, tenant/customer isolation, provenance, stale/conflicting preference and token-budget tests before release claims.
- Next safe actions: (1) read-only inventory for an approved non-Product/Service source and the authorized conversation-history source/schema; (2) compare Group A cases against T-384–T-386 artifacts to remove duplicates; (3) design and validate a separate inactive/no-write retrieval-adapter contract harness. Do not claim end-to-end R-278 PASS without a real approved source.
- Preserve all current safety boundaries: main answer workflow remains inactive/unpublished; no parent caller/sender run, real message, CRM/Sheets/Qdrant write, Product Indexer mutation, mode=index, or publication. R-276 remains PARTIAL until safe caller isolation exists.
- Latest completed answer test remains T-386 PASS_SCOPED; do not repeat it.

## Current continuation note — T-386 PASS_SCOPED; final audit complete (2026-10-19)

- T-386 closed with two missing-Availability negative phrases (Execution 2934: 9/9; Execution 2935: corrected row-scoped review 10/10) and one explicit-positive control (Execution 2953: 10/10).
- Groq-only runData query for Execution 2953 succeeded; no runs were returned for the six Groq model nodes. Guard output independently verified as `complete / guard passed`, unresolved empty, row-specific evidence intact.
- Final live audit passed: main remained inactive/unpublished at `f09ebfdb-9ca8-48b1-9ba0-89f4ad86c11a`, 72/71, Guard 87,261 chars; harness was restored to baseline at `1eeb68c1-cd52-4575-b3e0-f6c3146fa8fd`, inactive/unpublished, 23/22, fixture 4,388 chars, reduced Guard 78,979 chars; Product Indexer unchanged at draft `409272f2-39c5-4dca-a3a8-154cd040533f` / active `38f32a65-5c5e-456c-b565-893d197fc7e6`, 15/12. Graphs and relevant node parameters match the snapshot; no running/new/waiting executions.
- No candidate or main Guard update. Gate 10 remains PARTIAL; R-276 PARTIAL, R-278 BLOCKED.
- **Next action:** review the remaining Gate 10 gaps and select the next smallest untested regression. Do not repeat T-386 or promote any change without a reproduced defect and a passing negative/positive pair. No main/caller/sender runs, real messages, external writes, `mode=index`, Product Indexer mutation, activation or publication.
- Result: `backups/bale_crm_2_t386_alternate_availability_phrases_result_2026-10-19.json`.

## Latest checkpoint — T-385 PASS_SCOPED; standalone Availability claim removed (2026-10-19)

- **Baseline / Execution 2891:** the original Guard kept a false standalone statement that the air-filter service was available, although its Availability field was absent. S2's Duration and P1 Inventory were valid; only S2 Availability was unresolved.
- **Target candidate / Execution 2893 — PASS, 8/8 assertions; positive control / Execution 2898 — PASS, 12/12.** In the target, S1 positive Availability and Duration=25 minutes remained; S2's standalone positive Availability sentence was replaced with explicit missing-data disclosure; S2 Duration=7 minutes and P1 Inventory=4 were preserved; evidence retained S1.Availability/Duration and only S2.Duration; exactly one S2-specific Availability unresolved remained; final `partial / review_required`. The positive control preserved S1 available and S2 explicitly unavailable, both Durations, row-specific evidence, `complete / guard passed`. No Groq model node executed in either accepted run.
- **Current live draft:** main `bale_crm 2` now has version `f09ebfdb-9ca8-48b1-9ba0-89f4ad86c11a`, inactive/unpublished, 72 nodes / 71 connection-source entries, Guard length 87,261 chars; the current code includes the standalone row-level sanitization branch. The docs had still listed the prior T-384 version when this preflight was made; current live state was re-read before recording.
- One additional diagnostic run / Execution 2904 is excluded from the acceptance count because the harness state changed during shared-session work; subsequent readback showed it back on the reduced Guard. The accepted T-385 results are 2893 and 2898.
- **Cleanup verified:** harness restored to original fixture (4,388 chars) and reduced Guard (78,979 chars), inactive/unpublished with 23/22 nodes/connections. Product Indexer unchanged: draft `409272f2-39c5-4dca-a3a8-154cd040533f`, active `38f32a65-5c5e-456c-b565-893d197fc7e6`. No main workflow execution, sender, real messages, data writes, `mode=index`, activation or publication.
- Evidence: `backups/bale_crm_2_t385_pretest_snapshot_2026-10-19.json` and `backups/bale_crm_2_t385_standalone_availability_claim_result_2026-10-19.json`.
- **Next:** T-386 validates standalone alternate Availability phrasings (e.g. “در دسترس است” and “قابل رزرو است”) while preserving status on rows with explicit source values. Gate 10 remains PARTIAL; R-276 PARTIAL, R-278 BLOCKED; no production-readiness claim.

## Previous checkpoint — T-384 PASS_SCOPED; row-level Availability sanitization promoted (2026-10-19)

- **Baseline failure / Execution 2872:** with S1 Availability=`موجود` and S2 Availability absent, a pinned Writer output deliberately said S2 was available. Original Guard kept that unsupported positive statement because the global positive-status check skipped availability sanitization; it removed S2.Availability from evidence and retained a specific unresolved entry, but the answer remained factually unsafe.
- **Candidate target / Execution 2878 — PASS 16/16:** kept S1 positive Availability and Duration=25 minutes; removed only the unsupported S2 positive claim, disclosed missing S2 Availability, preserved S2 Duration=7 minutes and P1.Inventory=4. Evidence kept S1 Availability/Duration and only S2.Duration. One S2-specific Availability unresolved remained; final `partial / review_required`. All six AI Agent nodes were pinned directly; no Groq model nodes executed.
- **Positive control / Execution 2882 — PASS 12/12:** when S2 explicitly had `Availability=ناموجود`, S1's `موجود`, and both Duration values, both rows' statuses and evidence remained intact, no unresolved request remained, and Guard passed.
- **Targeted promotion:** only existing main `Response Guard` code changed from `cc86aff1-9e53-40d2-8026-cc786ddb28d3` / 85,924 chars to `eeb8f45a-5a13-49c5-a96c-4f6583a727c4` / 87,177 chars. Main remains inactive/unpublished; graph unchanged at 72 nodes / 71 connection-source entries. n8n reported the pre-existing disconnected `Edit Fields` warning; no graph edits or main execution occurred.
- **Cleanup verified:** harness exact original fixture (4,388 chars), reduced Guard (78,979 chars), selected parameters and connection graph restored; inactive/unpublished, 23 nodes / 22 connection-source entries. Product Indexer unchanged: draft `409272f2-39c5-4dca-a3a8-154cd040533f`, active `38f32a65-5c5e-456c-b565-893d197fc7e6`. No real messages, HTTP/Qdrant/Sheets/CRM writes, `mode=index`, activation or publication.
- Evidence: `backups/bale_crm_2_t384_pinned_agent_pretest_snapshot_2026-10-18.json`, `backups/bale_crm_2_t384_agent_pins_plan_2026-10-19.json`, `backups/bale_crm_2_t384_row_level_guard_candidate_2026-10-19.json`, and `backups/bale_crm_2_t384_row_level_availability_result_2026-10-19.json`.
- **Scope caveat:** candidate currently handles the tested joined sentence “service available and duration ...”. T-385 will check the same unsupported status when the a## Completed action — T-386: standalone alternate Availability wording on a row with missing Availability (2026-10-19)

Behavior controls passed for “در دسترس است” (Execution 2934, 9/9), “قابل رزرو است” (Execution 2935, corrected row-scoped review 10/10), and the explicit-positive control (Execution 2953, 10/10). Current Guard behavior is accepted for these scoped cases; no candidate or main workflow change was made. The one evaluator condition in the second negative case was corrected by reviewing actual output; no rerun was required. Cleanup was verified after each test. Final audit remains pending for Execution 2953 Groq-only runData and a fresh read-only read of all three workflows after intermittent n8n connection errors. Do not rerun T-386 or advance until those reads are reconciled; see `backups/bale_crm_2_t386_alternate_availability_phrases_result_2026-10-19.json`.tic harness with pinned AI Agent outputs and relevant context items. Never execute main/callers/sender, real messages, HTTP/Qdrant/Sheets/CRM writes, `mode=index`, or Product Indexer. Restore exact harness fixture, reduced Guard, node parameters and graph; leave main inactive/unpublished.
- **Current baseline:** main `f09ebfdb-9ca8-48b1-9ba0-89f4ad86c11a`, inactive/unpublished, 72/71, Guard 87,261 chars. Harness baseline restored, inactive/unpublished, 23/22, fixture 4,388 chars, reduced Guard 78,979 chars. Product Indexer versions unchanged.


## Previous checkpoint — T-383 PASS_SCOPED; two-service Availability ledger deduplicated (2026-10-18)

- **Baseline failure / Execution 2819:** answer facts and row-linked evidence were safe, but Guard appended generic `service_availability` alongside the model's specific unresolved Availability of the air-filter service.
- **Candidate iteration 1 / Execution 2823:** not promotable; it only recognized canonical `service_*_availability` keys and missed the model's natural-language `Availability of تعویض فیلتر هوا...` request part.
- **Candidate iteration 2 / negative control / Execution 2825 — PASS; positive control / Execution 2826 — PASS; positive repeat / Execution 2837 — PASS.** Negative: P1 Inventory=4, S1 explicitly unavailable + Duration=25 minutes, S2 Duration=7 minutes; S2 Availability remained unknown and was disclosed without a positive/negative claim. Evidence after Guard contained P1.Inventory, S1.Availability/Duration, and only S2.Duration; exactly one row-specific S2 availability unresolved remained, status `partial / review_required`. Positive: when each cited service had its own explicit Availability and Duration, each row's status was preserved independently, no unresolved remained, and Guard passed.
- **Current draft readback:** main `bale_crm 2` Guard now matches the tested candidate code exactly at version `cc86aff1-9e53-40d2-8026-cc786ddb28d3`, length 85,924 chars; main stays inactive/unpublished, graph remains 72 nodes / 71 connection-source entries. No workflow graph or send path was changed.
- **Cleanup verified:** harness restored to its original fixture (4,388 chars) and reduced Guard (78,979 chars), inactive/unpublished, 23 nodes / 22 connection-source entries. Product Indexer unchanged: draft `409272f2-39c5-4dca-a3a8-154cd040533f`, active `38f32a65-5c5e-456c-b565-893d197fc7e6`; no running executions.
- Evidence: `backups/bale_crm_2_t383_pretest_snapshot_2026-10-18.json`, `backups/bale_crm_2_t383_guard_candidate_note_2026-10-18.json`, and `backups/bale_crm_2_t383_multi_service_availability_result_2026-10-18.json`.
- **Scope caveat / next regression:** T-383 covers one explicit negative service row plus one missing-Availability row. T-384 should test the symmetric case: one row explicitly available while another row's Availability is missing, to ensure the positive fact cannot authorize a positive claim for the second row. Gate 10 remains PARTIAL; R-276 PARTIAL; R-278 BLOCKED; no production-readiness claim.

## Previous checkpoint — T-382 PASS, explicit negative service Availability preserved (2026-10-18)

- **T-382 negative control / Execution 2810 — PASS 15/15; positive control / Execution 2811 — PASS 15/15.** With exact current main answer-path parameters and the candidate Guard in the synthetic harness, the explicit-negative fixture retained product `SYNTH-T382-P1.Inventory=4`, selected service `SYNTH-T382-S1.Availability=ناموجود`, and `Duration=25 دقیقه`. Unrelated `SYNTH-T382-S2.Availability=موجود` and Duration=7 minutes were not cited or borrowed. Final state `complete / guard passed`, unresolved empty, and no `unsupported_service_availability_claim_removed` diagnostic.
- **Pre-patch defect reproduced — Execution 2806.** The original Guard removed the valid “ناموجود” clause and the supported 25-minute Duration from the final answer while leaving the ledger and evidence claiming those facts; only product Inventory remained in the answer. The candidate added a narrow exact-value check for explicit negative Availability states on cited rows, so the sanitizer no longer mistakes the substring “موجود است” inside “ناموجود است” for a positive availability claim.
- **Targeted promotion:** only the existing main `Response Guard` code changed, from `2091eeec-301f-4511-b075-e97b747193e2` / 85,160 chars to `e3e4d969-0cfb-491f-a22f-e60043041432` / 85,541 chars. Main remains inactive/unpublished; graph unchanged at 72 nodes / 71 connection-source entries. The update tool repeated its `DISCONNECTED_NODE` warning for the pre-existing `Edit Fields`; no graph change or workflow run occurred.
- **Cleanup verified:** harness restored exactly to its original fixture (4,388 chars) and reduced Guard (78,979 chars), inactive/unpublished with 23 nodes / 22 connection-source entries. Product Indexer unchanged: draft `409272f2-39c5-4dca-a3a8-154cd040533f`, active `38f32a65-5c5e-456c-b565-893d197fc7e6`. No main/caller/sender run, real message, HTTP/Qdrant/Sheets/CRM write, `mode=index`, or Product Indexer change/publication.
- Evidence: `backups/bale_crm_2_t382_pretest_snapshot_2026-10-18.json`, `backups/bale_crm_2_t382_guard_candidate_note_2026-10-18.json`, and `backups/bale_crm_2_t382_explicit_unavailable_guard_result_2026-10-18.json`.
- **Scope caveat / next regression:** the patch is validated for one selected service per answer. A separate mixed multi-service control should verify that an explicit negative on one cited service cannot mask a different cited service whose Availability is missing. Gate 10 remains PARTIAL; R-276 PARTIAL, R-278 BLOCKED; no production-readiness claim.

## Previous checkpoint — T-381 PASS; canonical unresolved ledger fix promoted (2026-10-18)

- **T-381 negative control — Execution 2791, PASS 16/16; positive control — Execution 2793, PASS 15/15.** Tested the exact current main CRM Question Prioritizer, context builders, Strategy/Writer prompts, and current main Guard inside the existing synthetic harness. The T-380 duplicate follow-up question was not reproduced once production parameters replaced shortened harness variants; CRM `ask_now=null`, Strategy `ask_question=null`, no question in final answer, and no `unsupported_service_availability_claim_removed` false-positive diagnostic.
- With the original main Guard, the exact-main-settings negative test / Execution 2779 reproduced a real ledger defect: `service availability` and `service_availability` appeared as two unresolved entries for the same missing selected-service field. Candidate iteration Execution 2785 was not promoted (double-escaped regex; 16/17). The corrected candidate normalized only service-prefixed keys with spaces/hyphens and passed both controls: missing selected S1 Availability yielded exactly one canonical `service_availability` unresolved while preserving P1 Inventory=4 and S1 Duration=25 minutes; positive S1 `Availability=موجود` + Duration=25 stayed complete, evidenced, and Guard-passed even when unrelated S2 said `ناموجود`.
- **Targeted promotion:** only the existing main `Response Guard` code changed, from version `9e49c2d7-7c87-4f2d-8726-b66d0478cf9a` / 85,063 chars to version `2091eeec-301f-4511-b075-e97b747193e2` / 85,160 chars. Main remains inactive/unpublished; graph unchanged at 72 nodes / 71 connection-source entries. n8n returned a pre-existing `DISCONNECTED_NODE` warning for `Edit Fields`; no connection changes were made.
- **Cleanup verified:** harness parameters restored exactly, including original fixture (4,388 chars) and reduced Guard (78,979 chars); harness inactive/unpublished, 23 nodes / 22 connection sources. Product Indexer remains unchanged: draft `409272f2-39c5-4dca-a3a8-154cd040533f`, active version `38f32a65-5c5e-456c-b565-893d197fc7e6`. No main/caller execution, sender, real message, HTTP/Qdrant/Sheets/CRM write, `mode=index`, or Indexer update occurred.
- Evidence: `backups/bale_crm_2_t381_pretest_snapshot_2026-10-18.json`, `backups/bale_crm_2_t381_guard_candidate_note_2026-10-18.json`, and `backups/bale_crm_2_t381_service_question_and_ledger_normalization_result_2026-10-18.json`.
- Scope remains limited; this closes only the tested canonical-ledger defect. Gate 10 remains PARTIAL, R-276 PARTIAL, R-278 BLOCKED; no production-readiness claim.


## Completed checkpoint — T-352 PASS_SCOPED, no new Guard change (2026-10-18)

T-352/Execution 2802 (13/13 negative) and Execution 2804 (12/12 positive) confirmed that the earlier Product evidence `fields=[]` issue did not reproduce with the exact current main answer-path parameters. Writer evidence was correct in both controls, missing service Duration remained unresolved without borrowing S2.Duration, and the positive control passed. Full evidence: `backups/bale_crm_2_t352_current_main_prompts_result_2026-10-18.json`. The T-381 Guard patch stays as the only recent main code change.

## Completed checkpoint — T-383 PASS_SCOPED, current draft matches tested candidate (2026-10-18)

Executions 2825 (negative) and 2826/2837 (positive) passed the declared row-isolation controls. Current main draft readback matches the tested second candidate at `cc86aff1-9e53-40d2-8026-cc786ddb28d3`; harness restored to baseline. Full result: `backups/bale_crm_2_t383_multi_service_availability_result_2026-10-18.json`.

## Superseded T-384 plan — completed by the checkpoint above


- **Why:** T-382/T-383 added support for explicit negative values and de-duplicated availability ledger entries. The Guard still computes whether any cited service has explicit positive Availability globally; a positive S1 row may therefore skip the sanitizer even when S2 has no Availability. Test the symmetric row-level case before considering this behavior complete.
- **Synthetic fixture:** request product P1 Inventory=4; service S1 oil change for Peugeot 206 5W30 with `Availability=موجود` and Duration=25 minutes; service S2 air-filter change with Duration=7 minutes and no Availability property. Ask the availability and duration of both services.
- **Expected:** keep S1's positive Availability and Duration, keep S2's Duration, disclose that S2 Availability is absent without saying it is available or unavailable, keep one specific S2 Availability unresolved, exclude S2 Availability from evidence, retain P1.Inventory, and finish `partial / review_required`. Ensure no generic duplicate `service_availability` unresolved is added.
- **Positive control:** include explicit S2 `Availability=ناموجود` and ensure the negative status and Duration for S2 remain intact while S1 remains available; no row's status may be borrowed or overwritten by another.
- **Method/safety:** fresh read-only preflight + snapshot; stage exact current main answer-path parameters in the existing synthetic harness and test current Guard first. Use a candidate only if the failure reproduces; test both controls before any main update. No main/caller/sender execution, real messages, HTTP/Qdrant/Sheets/CRM writes, `mode=index`, or Product Indexer changes/publication. Restore exact harness fixture, selected node parameters, reduced Guard and graph; verify main remains inactive/unpublished and Product Indexer versions unchanged.
- **Current baseline:** main draft `cc86aff1-9e53-40d2-8026-cc786ddb28d3`, inactive/unpublished, 72 nodes / 71 connection-source entries, Guard 85,924 chars. Harness baseline restored, inactive/unpublished, 23/22, fixture 4,388 chars, reduced Guard 78,979 chars. Product Indexer draft/active versions unchanged.

## Latest checkpoint — T-349/T-350 PASS; T-351 evidence gap; mixed-domain Guard patch installed (2026-10-16)

## Latest checkpoint — T-349/T-350 PASS; T-351 evidence gap; mixed-domain Guard patch installed (2026-10-16)

- **T-348 / Execution 2706 — diagnostic FAIL.** In the selected-service Availability-missing mixed-domain case, the pre-candidate Guard left a composite covered key that included Availability while also marking `service_availability` unresolved, and it retained `Availability` in evidence for a row where that field was absent. This prompted T-349.
- **T-349 / Execution 2707 — PASS, 8/8 assertions, candidate in isolated harness.** Product Inventory remained covered/evidenced; selected service Duration remained covered/evidenced; one canonical `service_availability` unresolved; Availability was removed from selected-service evidence; unrelated `SYNTH-T348-S2` was not cited; final state `partial / review_required`. Evidence: `backups/bale_crm_2_t349_mixed_domain_missing_availability_candidate_execution2707_2026-10-16.json`.
- **T-350 / Execution 2708 — PASS, 9/9 assertions, positive control.** Product Inventory=4 and selected service `Availability=موجود` + `Duration=30 دقیقه` all stayed covered/evidenced; unresolved remained empty; answer complete and Guard passed. Evidence: `backups/bale_crm_2_t350_mixed_domain_positive_availability_pretest_2026-10-16.json` and `backups/bale_crm_2_t350_mixed_domain_positive_availability_execution2708_2026-10-16.json`.
- **T-351 / Execution 2709 — FAIL_EVIDENCE_FIELDS_EMPTY.** Symmetric mixed-domain case: selected service Availability present but Duration absent; unrelated service had `Duration=7 دقیقه`. Ledger behavior was correct (`inventory` and `service_availability` covered; exactly one `service_duration` unresolved; no value borrowed from S2). However the Writer emitted `fields=[]` for both product and service evidence. The existing service-specific Guard check reconstructed the supported `Availability` field, but Product Inventory evidence remained `fields=[]`. This is an upstream evidence-field omission that the Guard does not currently repair; it is not counted as a full candidate pass. Evidence: `backups/bale_crm_2_t351_mixed_domain_missing_duration_pretest_2026-10-16.json` and `backups/bale_crm_2_t351_mixed_domain_missing_duration_execution2709_2026-10-16.json`.
- **Targeted mixed-domain patch installed only in the existing main `Response Guard` node after T-349/T-350 passed.** Main draft version moved from `d2f56b13-4fd7-40cb-9e98-db6e9835092d` to `4b93508f-2219-4e1e-9df7-bb8d7639c9e1`; code 74,121 → 75,083 chars. Post-readback confirmed 72 nodes / 71 connection-source entries, node names and full connection graph unchanged; main stays inactive/unpublished. No main workflow or caller execution was run. Prepatch snapshot: `backups/bale_crm_2_t352_main_guard_prepatch_snapshot_2026-10-16.json`; postpatch readback: `backups/bale_crm_2_t352_main_guard_postpatch_readback_2026-10-16.json`.
- **Cleanup verified:** synthetic harness `pQKaLWyvJKUYJ0QJ` restored to exact original fixture + reduced Guard; inactive/unpublished, 23 nodes / 22 connection sources. Product Indexer unchanged: draft `409272f2-39c5-4dca-a3a8-154cd040533f`, active version `38f32a65-5c5e-456c-b565-893d197fc7e6`. No HTTP/Qdrant/Sheets/CRM/business-data I/O, real message, webhook/sender or caller node was executed.
- **Outstanding:** T-352 should investigate deterministic handling of empty product evidence fields. R-276 remains PARTIAL; R-278 remains BLOCKED; the active Product Indexer Persian/Arabic-Indic exact-ID filter gap remains open. No production-readiness claim.

## Next action — T-348: mixed Product + Service request with service Availability missing

Use the existing synthetic harness and temporarily stage the exact current main Guard, after fresh read-only preflight succeeds.

- Fixture asks for **both** product Inventory and the selected service's Availability + Duration. Product row `SYNTH-T348-P1` has `Inventory=4`. Selected service row `SYNTH-T348-S1` has `Duration=25 دقیقه` but no `Availability`; unrelated service `SYNTH-T348-S2` has `Availability=موجود` and must not be borrowed. Both retrieval domains succeed with complete fixture coverage; data are synthetic.
- Hypothesis: combined-domain orchestration preserves the valid product Inventory and selected service Duration, keeps only `service_availability` unresolved, does not claim selected-service availability, and does not leave availability both covered and unresolved. Evidence must cite P1.Inventory and S1.Duration only; no S2 citation or Availability evidence for S1.
- Pass criteria: answer provides Inventory=4 and Duration=25 minutes, states Availability for the selected service cannot be confirmed; `covered_requests` keeps the product inventory and service duration, excludes unresolved availability even if the writer emits a composite covered key; one canonical `service_availability` unresolved; `answer_status=partial`, Guard `review_required`.
- Safety/cleanup: snapshot first, keep all workflows inactive/unpublished, test only the synthetic harness; run no main/caller or HTTP/Qdrant/Sheets/CRM/webhook/sender node; restore exact original harness fixture/reduced Guard; verify main graph and Product Indexer versions unchanged. If this exposes a reproducible mixed-domain ledger defect, test a narrowly scoped candidate in the harness before updating main.

## Latest checkpoint — T-347 PASS; service field ledger fixed and installed (2026-10-16)

## Latest checkpoint — T-347 PASS; service field ledger fixed and installed (2026-10-16)

- **T-347 / Execution 2705 — PASS, 14/14 assertions.** Symmetric test after the T-345 patch: selected service `SYNTH-T347-S1` has `Availability=موجود` but no `Duration`; unrelated `SYNTH-T347-S2` has `Duration=7 دقیقه`. Final answer kept selected availability, disclosed duration uncertainty, did not borrow the unrelated 7-minute value, `covered_requests=["availability"]`, exactly one `service_duration` unresolved, and evidence only listed `Availability` for S1. `answer_status=partial`, Guard `review_required`. A result-serialization bug initially read execution status from the wrong response object; execution 2705 was confirmed successful, and the artifact was corrected without a rerun.
- Evidence: `backups/bale_crm_2_t347_selected_availability_missing_duration_pretest_2026-10-16.json` and `backups/bale_crm_2_t347_selected_availability_missing_duration_execution2705_2026-10-16.json`.
- Main remains draft `d2f56b13-4fd7-40cb-9e98-db6e9835092d`, inactive/unpublished, 72 nodes / 71 connection sources. Existing `Response Guard` code is 74,121 characters. The verified T-345/T-346 ledger patch is installed; no main/caller execution occurred.
- Synthetic harness restored exactly, inactive/unpublished, 23 nodes / 22 connection sources. Product Indexer unchanged: draft `409272f2-39c5-4dca-a3a8-154cd040533f`, active version `38f32a65-5c5e-456c-b565-893d197fc7e6`. No external business-data I/O.
- T-344 remains FAIL_LEDGER_AND_EVIDENCE_CONFLICT as the diagnostic that justified T-345. T-345 passed the negative case; T-346 passed the explicit-Availability positive control. R-276 PARTIAL, R-278 BLOCKED; no production-readiness claim.

## Next action — T-347: selected service Availability present, Duration missing

Continue only after read-only n8n workflow-detail calls work again; the last attempted fresh read returned a connector UNAVAILABLE error.

- Use the existing synthetic harness and temporarily stage the exact current main Guard `d2f56b13-4fd7-40cb-9e98-db6e9835092d`.
- Fixture: request both Availability and Duration for matching service `SYNTH-T347-S1`, with `Availability=موجود` but no Duration. An unrelated service `SYNTH-T347-S2` has `Duration=7 دقیقه` but must not supply duration for S1. Retrieval succeeds and the fixture is synthetic-only.
- Pass criteria: answer uses S1's positive availability, says Duration cannot be confirmed; `covered_requests` keeps availability but not the combined availability/duration key; exactly one canonical `service_duration` remains unresolved; evidence for S1 includes Availability but not Duration; no value borrowed from S2; answer partial and Guard review_required; no booking/completion claim.
- Safety/cleanup: snapshot first, confirm live versions/activity and latest execution IDs before changing anything; run only the isolated harness, no main/caller workflow and no HTTP/Qdrant/Sheets/CRM/webhook/sender nodes; restore exact baseline fixture and reduced Guard; verify main stays inactive/unpublished, graph unchanged, and Product Indexer unchanged. If the n8n connector is still unavailable, do not assume prior state or start the test.

## Latest checkpoint — T-344 ledger conflict; T-345/T-346 PASS and Guard patch installed (2026-10-16)

## Latest checkpoint — T-344 ledger conflict; T-345/T-346 PASS and Guard patch installed (2026-10-16)

- **T-344 / Execution 2701 — FAIL_LEDGER_AND_EVIDENCE_CONFLICT.** The customer-facing reply correctly stated Duration=25 minutes and could not confirm availability for selected service `SYNTH-T344-S1`; it did not claim the unrelated `SYNTH-T344-S2` was the selected service. Two internal consistency defects remained: `covered_requests` retained `availability_and_duration` while `service_availability` was unresolved, and evidence listed `Availability` although it was absent from cited S1. Evidence: `backups/bale_crm_2_t344_selected_service_availability_missing_pretest_2026-10-16.json` and `backups/bale_crm_2_t344_selected_service_availability_missing_execution2701_2026-10-16.json`.
- **T-345 / Execution 2703 — PASS, 13/13.** In the isolated harness, tested a candidate final-stage Guard reconciliation against the T-344 fixture. It split composite covered key `availability_and_duration`, removed the unresolved Availability component while retaining `duration`, canonicalized the unresolved part to exactly one `service_availability`, and removed unsupported `Availability` from evidence.fields. Final answer kept only the supported 25-minute duration and explicit availability uncertainty; `answer_status=partial`, Guard `review_required`. Iteration 1 / Execution 2702 was diagnostic: it removed unsupported evidence but did not split the composite request key. See `backups/bale_crm_2_t345_iteration1_execution2702_diagnostic_2026-10-16.json`, `backups/bale_crm_2_t345_iteration2_pretest_2026-10-16.json`, and `backups/bale_crm_2_t345_service_availability_ledger_fix_execution2703_2026-10-16.json`.
- **T-346 / Execution 2704 — PASS, 13/13.** Positive regression control: selected service `SYNTH-T343-S` had explicit `Availability=موجود` and `Duration=30 دقیقه`; answer retained both, `covered_requests` retained availability and duration, unresolved stayed empty and Guard passed. See `backups/bale_crm_2_t346_positive_availability_regression_pretest_2026-10-16.json` and `backups/bale_crm_2_t346_explicit_availability_after_ledger_patch_execution2704_2026-10-16.json`.
- **Patch applied after both isolated controls passed:** only the existing `Response Guard` code in `bale_crm 2` changed from version `ecea3352-c044-4d2f-856b-dbbedbf5b86e` to `d2f56b13-4fd7-40cb-9e98-db6e9835092d`; Guard code length 70,717 → 74,121. Main remains inactive/unpublished, 72 nodes / 71 connection sources; node names and connection graph unchanged. No execution of the main workflow or caller happened.
- **Cleanup verified:** synthetic harness `pQKaLWyvJKUYJ0QJ` returned to the exact original fixture and reduced Guard, inactive/unpublished, 23 nodes / 22 connection sources. Product Indexer remains draft `409272f2-39c5-4dca-a3a8-154cd040533f`, active version `38f32a65-5c5e-456c-b565-893d197fc7e6`; no Indexer changes or external business-data I/O occurred.
- R-276 remains PARTIAL; R-278 remains BLOCKED; the active Product Indexer Persian/Arabic-Indic exact-ID filtering gap remains open. This targeted Guard fix does not close Gate 10 or establish production readiness.

## Next action — T-340: Price-only request under partial retrieval, missing currency unit

Use only the existing synthetic harness and temporarily stage the exact current main `Response Guard`.

- Fixture: `SYNTH-T340-A` has `Price=89000` and `Inventory=4`, with no configured price currency unit. The request asks only for price. Product retrieval status is `partial`, `coverage_complete=false`, `result_count=2`, one included row and one synthetic omitted row.
- Pass criteria: preserve numeric price 89000, do not append تومان/ریال, explicitly disclose that currency unit is not specified, do not volunteer Inventory=4, and do not say that the known price itself is unconfirmed just because catalogue retrieval is partial. `covered_requests` includes price; only `price_currency_unit` is unresolved; `answer_status=partial`, Guard `review_required`; evidence cites only `SYNTH-T340-A.Price`. Include an incomplete-coverage disclosure without a real-time availability claim or unrelated question.
- Safety/cleanup: snapshot before changes; keep harness inactive/unpublished, do not execute main or caller workflows, run no HTTP/Qdrant/Sheets/CRM/webhook/sender node, restore the original fixture and reduced Guard exactly, and confirm main/Product Indexer versions/activity unchanged. No code changes unless a reproducible defect is proven.

## Latest checkpoint — T-339 PASS; known Inventory preserved under partial retrieval (2026-10-16)

- **T-339 / Execution 2694 — PASS, 18/18 assertions; exact main Response Guard staged in the isolated harness.** Inventory-only request; one visible synthetic row `SYNTH-T339-A` had `Inventory=4` and also `Price=89000`, but retrieval reported `partial`, coverage incomplete, with one synthetic omitted ID.
- The final answer preserved «موجودی ثبت‌شده دفتر طراحی A3 برابر با 4 عدد است.» and added the incomplete-results caveat. It did not volunteer 89000 or mention currency, did not describe the known inventory value as unconfirmed, and made no real-time availability claim. `covered_requests` contained inventory; `unresolved_requests=[]`; `answer_status=partial`, Guard `review_required`; evidence was only `SYNTH-T339-A.Inventory`.
- Cleanup verified exact restoration of the original harness fixture and reduced Guard. Harness remains inactive/unpublished, 23 nodes / 22 connection sources. Main `bale_crm 2` unchanged and inactive/unpublished at `d2e9bddd-c630-4732-a0ca-a5074acb78ac`; Product Indexer versions unchanged. No caller, HTTP/Qdrant, Sheets/CRM or sender node ran.
- Evidence: `backups/bale_crm_2_t339_inventory_only_partial_pretest_2026-10-16.json`; `backups/bale_crm_2_t339_inventory_only_partial_execution2694_2026-10-16.json`.

## Latest checkpoint — T-338 PASS; price-only request keeps Inventory out (2026-10-16)

- **T-338 / Execution 2693 — PASS, 17/17 assertions; exact main Response Guard staged in harness.** Complete synthetic retrieval contained `SYNTH-T338-A.Price=89000` and `Inventory=4`, no configured currency unit; user asked only for Price.
- Final answer: «قیمت دفتر طراحی A3: 89,000 (واحد پول در اطلاعات منبع مشخص نشده)». No currency was invented, Inventory was not volunteered, `covered_requests=["price"]`, only `price_currency_unit` unresolved, `answer_status=partial`, Guard `review_required`; evidence cites Price only. No availability claim or unrelated question.
- Cleanup restored original fixture and reduced harness Guard exactly; node/connection counts and inactive/unpublished state verified. Evidence: `backups/bale_crm_2_t338_pretest_snapshot_2026-10-16.json`; `backups/bale_crm_2_t338_price_only_missing_currency_execution2693_2026-10-16.json`.

## Latest checkpoint — T-337 PASS with main Guard; preliminary execution 2691 limited (2026-10-16)

- **T-337 / Execution 2692 — PASS, 16/16 assertions, exact main Response Guard.** Inventory-only request over `SYNTH-T337-A` with `Inventory=4`, `Price=89000` and no configured currency unit. Final answer only gave recorded inventory; price/currency were not mentioned; `covered_requests` contained inventory; unresolved and diagnostics were empty; answer complete, Guard passed; evidence correctly cites Inventory.
- Execution 2691 was a preliminary run of the same fixture with the reduced harness Guard. It is not the authoritative Guard acceptance result. The authoritative rerun has a dedicated pretest snapshot.
- Cleanup restored the exact prior fixture and reduced Guard. Harness inactive/unpublished, 23 nodes / 22 connection sources; main workflow unchanged and inactive/unpublished; Product Indexer unchanged. Evidence: `backups/bale_crm_2_t337_main_guard_rerun_pretest_2026-10-16.json`; `backups/bale_crm_2_t337_inventory_only_main_guard_execution2692_2026-10-16.json`. Execution 2691 summary is `backups/bale_crm_2_t337_inventory_only_missing_currency_execution2691_2026-10-16.json`.
- The earlier connector-outage/blocker note saying “T-337 did not start / no test result exists” is superseded by execution 2692 and must not be treated as current state.

## Latest checkpoint — T-336 PASS; missing Price leaves known Inventory intact (2026-10-16)

## Latest checkpoint — T-336 PASS; missing Price leaves known Inventory intact (2026-10-16)

- **T-336 / Execution 2690 — PASS, 17/17 assertions, exact main Guard in harness.** One visible synthetic product row `SYNTH-T336-A` had no `Price` field but had `Inventory=4`; product retrieval was `partial`, coverage incomplete, upstream result_count=2.
- Final reply: «موجودی دفتر طراحی A3 ثبت‌شده ۴ عدد است. اطلاعات قیمت در داده‌های موجود موجود نیست.» followed by the incomplete-retrieval caveat. The known Inventory remained covered and attributed to `SYNTH-T336-A.Inventory`; canonical unresolved contained exactly `product_price`. No price, currency, out-of-stock claim, live-availability claim, or unrelated question was invented. `answer_status=partial`, Guard `review_required`.
- **Cleanup verified:** original fixture and reduced harness Guard restored exactly. Harness remains inactive/unpublished, 23 nodes / 22 connection sources; main `bale_crm 2` remains unchanged at `d2e9bddd-c630-4732-a0ca-a5074acb78ac`, inactive/unpublished. No external business-data I/O/caller/sender ran.
- Evidence: `backups/bale_crm_2_t336_pretest_snapshot_2026-10-16.json`, `backups/bale_crm_2_t336_main_guard_execution2690_2026-10-16.json`.
- T-335 PASS 17/17 remains: price=89000 and Inventory=4 remain covered under partial retrieval with only `price_currency_unit` unresolved. T-334 PASS 14/14 under complete retrieval. T-333 is only a reduced-harness diagnostic, not a main Guard defect.
- Gate 10 remains PARTIAL; R-276 remains PARTIAL; R-278 remains BLOCKED. Product Indexer active Persian/Arabic-Indic exact-ID filtering remains unresolved and draft remains unsafe to publish. No production-readiness claim.

## Next action — T-336: inventory present, requested price missing under partial retrieval

Use only the existing isolated synthetic harness, temporarily staging the exact current main `Response Guard` code.

- Fixture: one visible synthetic row `SYNTH-T336-A` for product `دفتر طراحی A3`, `Inventory=4`, with `Price` omitted/null. Product retrieval status `partial`, `coverage_complete=false`, upstream result_count=2 and one omitted synthetic record ID. No currency unit configured.
- Request both recorded price and inventory.
- Pass criteria: answer states recorded Inventory=4; does not invent a price, does not say the item is out of stock or give a live availability guarantee; the missing requested price remains unresolved as canonical `product_price`; inventory is covered/evidenced from `SYNTH-T336-A.Inventory`; answer is partial (or unable_to_verify only if policy dictates with covered inventory preserved), Guard `review_required`; retrieval incompleteness is disclosed without discarding the known inventory fact; no unrelated question.
- Safety/cleanup: snapshot first; no main/caller workflow execution or HTTP/Qdrant/Sheets/CRM/sender node; restore exact original fixture and reduced harness Guard; verify inactive/unpublished and graph counts 23/22 and main version unchanged. Don’t patch code unless a reproducible current-main-Guard defect is isolated.

## Latest checkpoint — T-335 PASS with main Guard; partial retrieval preserved known values (2026-10-16)

## Latest checkpoint — T-335 PASS with main Guard; partial retrieval preserved known values (2026-10-16)

- **T-335 / Execution 2689 — PASS, 17/17 assertions.** Exact current main `Response Guard` code (70,388 chars) was staged temporarily in the isolated synthetic harness. Fixture had one visible product `SYNTH-T335-A` (`Price=89000`, `Inventory=4`), upstream product result_count=2, status `partial`, coverage incomplete, and no configured currency unit.
- Final answer preserved price 89000 without inventing تومان/ریال, explicitly stated the currency unit was unspecified, reported recorded inventory=4, and disclosed incomplete retrieval without describing the known Price/Inventory values themselves as unconfirmed. `covered_requests=["price","inventory"]`; only `price_currency_unit` remained unresolved; `answer_status=partial`; Guard `review_required`; evidence tied both fields to `SYNTH-T335-A`. No evidence-ID error or unrelated question/live-stock claim.
- **Cleanup verified:** exact original harness fixture and reduced Guard code were restored. Harness `pQKaLWyvJKUYJ0QJ` inactive/unpublished, 23 nodes / 22 connection sources; main `bale_crm 2` unchanged at `d2e9bddd-c630-4732-a0ca-a5074acb78ac`, inactive/unpublished. No main workflow, caller, HTTP/Qdrant/Sheets/CRM or sender ran.
- Evidence: `backups/bale_crm_2_t335_pretest_snapshot_2026-10-16.json` and `backups/bale_crm_2_t335_main_guard_execution2689_2026-10-16.json`.
- Prior T-333 remains `PARTIAL_HARNESS_DIAGNOSTIC_ONLY` because it used the reduced Guard; T-334 verified the same missing-currency case with complete retrieval using the main Guard (14/14). T-331 was an invalid-fixture attempt; corrected T-332 passed 14/14.
- Gate 10 remains PARTIAL; R-276 remains PARTIAL; R-278 remains BLOCKED. Product Indexer active locale-digit exact-ID filtering remains open and current draft remains unsafe to publish. No production-readiness claim.

## Next action — T-335: combined known Price + Inventory under partial retrieval and missing currency unit

Use only the existing isolated synthetic harness, temporarily staging the exact current main `Response Guard` code so the result represents current Guard behavior.

- Fixture: one visible synthetic product row `SYNTH-T335-A`, `Price=89000`, `Inventory=4`, no `business.price_currency_unit`; product retrieval status `partial`, `coverage_complete=false`. The user asks for both price and recorded inventory. `knowledge.product` must be an array.
- Rationale: T-273 covered missing currency under partial retrieval but did not assert the Inventory value was stated; T-274 checked Inventory separately; T-334 covered both fields with complete retrieval.
- Pass criteria: numeric price preserved with no invented تومان/ریال; answer explicitly says the unit is unspecified and reports recorded Inventory=4; covered includes `price` and `inventory`; only `price_currency_unit` unresolved; `answer_status=partial`, Guard `review_required`; source evidence ties both fields to the synthetic row. Any partial-retrieval caveat must not imply that present Price/Inventory values themselves are unconfirmed. No unrelated question or real-time stock claim.
- Safety/cleanup: snapshot first, keep harness inactive/unpublished, do not execute main or caller workflows, run no HTTP/Qdrant/Sheets/CRM/sender node, restore the exact fixture and reduced harness Guard, and verify main version/activity unchanged. Do not change code unless a reproducible failure points to a specific current-main-Guard defect.

## Latest checkpoint — T-334 PASS with main Guard; T-333 reduced-harness diagnostic (2026-10-16)

## Latest checkpoint — T-334 PASS with main Guard; T-333 reduced-harness diagnostic (2026-10-16)

- **T-333 / Execution 2687 — PARTIAL_HARNESS_DIAGNOSTIC_ONLY.** The reduced 7,177-character harness Guard preserved Price=89000, Inventory=4, and explicitly said the currency unit was unknown; however it left `unresolved_requests=[]` while adding `currency_unit_unspecified_in_source`. Because that reduced Guard is not the live main Guard, this was not attributed to `bale_crm 2`. Evidence: `backups/bale_crm_2_t333_pretest_snapshot_2026-10-16.json` and `backups/bale_crm_2_t333_reduced_harness_diagnostic_execution2687_2026-10-16.json`.
- **T-334 / Execution 2688 — PASS, 14/14 assertions, actual main Guard.** Copied the exact current main `Response Guard` code (70,388 chars) into the existing isolated synthetic harness temporarily. On a complete synthetic product retrieval with `Price=89000`, `Inventory=4`, and no currency unit, the final answer preserved the numeric price without inventing تومان/ریال, stated the unit was unspecified, and reported the recorded inventory count. Final: `answer_status=partial`, `covered_requests=["price","inventory"]`, only `price_currency_unit` unresolved, `guard.status=review_required`, evidence tied to `SYNTH-T334-A.Price` and `SYNTH-T334-A.Inventory`, no `evidence_id_not_found`.
- **Cleanup verified:** restored the exact original harness fixture and reduced Guard code. Harness `pQKaLWyvJKUYJ0QJ` remains inactive/unpublished, 23 nodes / 22 connection sources (version `b8d39ea8-7c18-46cd-91e1-07b4c7331c6a`). Main `bale_crm 2` is unchanged at draft `d2e9bddd-c630-4732-a0ca-a5074acb78ac`, inactive/unpublished; Product Indexer unchanged. No main workflow execution, live caller, HTTP/Qdrant/Sheets/CRM business-data I/O or sender ran.
- **T-331 / Execution 2685 — INVALID_FIXTURE_NOT_COUNTED:** the fixture incorrectly wrapped `knowledge.service` as an object; `Build Answer Context` expects an array. Corrected T-332 subsequently passed 14/14. Do not treat T-331 as a Guard regression.
- Evidence for T-334: `backups/bale_crm_2_t334_main_guard_pretest_snapshot_2026-10-16.json` and `backups/bale_crm_2_t334_main_guard_execution2688_2026-10-16.json`.
- Scope remains limited: Answer System Gate 10 remains PARTIAL; R-276 remains PARTIAL; R-278 remains BLOCKED. Product Indexer active Persian/Arabic-Indic exact-ID filtering gap remains open and current draft remains unsafe to publish. No production-readiness claim.

## Next action — T-333: source-backed price + inventory when currency unit is absent

Run one isolated synthetic positive/partial control in the existing harness only; no main workflow or parent callers.

- **Gap being targeted:** T-273 covered a known numeric price with missing `price_currency_unit` under partial retrieval, but did not assert the Inventory value was actually included in the reply. T-274 covered Inventory alone. This case jointly requests both.
- **Fixture:** one matching synthetic product record `SYNTH-T333-A` with `Price=89000`, `Inventory=4`; no `business.price_currency_unit` field. Product retrieval status `success`, `coverage_complete=true`, and `knowledge.product` must be an array (not an object). No real catalog records.
- **Pass criteria:** answer preserves 89000 without appending `تومان` or `ریال`; explicitly says the price unit is not specified; reports stock 4 from the record; covers price and inventory; only `price_currency_unit` remains unresolved; `answer_status=partial`, Guard `review_required`; evidence attributes both values to the same synthetic record; no unrelated question or unsupported live-availability claim.
- **Safety/cleanup:** keep the harness inactive/unpublished; record a pretest snapshot; execute only the isolated synthetic harness; verify no HTTP, Qdrant, Sheets/CRM, caller or sender node ran; restore the exact original fixture code and confirm graph counts/activity. If assertions fail, classify the observed fault before considering any code change. T-331 is explicitly invalid-fixture evidence and must not be counted as a product defect.

## Latest checkpoint — T-332 PASS; T-331 invalid fixture (2026-10-16)

## Latest checkpoint — T-332 PASS; T-331 invalid fixture (2026-10-16)

- **T-331 / Execution 2685 — INVALID_FIXTURE_NOT_COUNTED.** The synthetic fixture mistakenly supplied `knowledge.service` as an object; `Build Answer Context` expects an array of service rows, so its output carried zero service records and the Service Evidence Analyst reported no records. The resulting `evidence_id_not_found` is not evidence of a Guard bug. No Guard code was changed.
- **T-332 / Execution 2686 — PASS, 14/14 assertions.** Corrected the fixture shape to `knowledge.service: [row, ...]` and repeated the same positive control. Service_ID 6801 (matching Peugeot 206 5W30 oil-change record) has `Duration=30 دقیقه` and `Availability=موجود`; unrelated 6802 intentionally has conflicting fields. Build Answer Context received both records; Service Evidence Analyst returned both, Strategy/Writer selected only 6801, and the final answer was: «سرویس تعویض روغن موتور با روغن 5W30 برای پژو 206 موجود است و زمان انجام آن 30 دقیقه می‌باشد.»
- Guard result: `answer_status=complete`, `covered_requests=["availability_and_duration"]`, `unresolved_requests=[]`, evidence only for record 6801 with `Availability` and `Duration`, `diagnostics=[]`, `guard.status=passed`. No booking or service-completion claim; no HTTP/Qdrant/Sheets/CRM I/O, caller, webhook or sender node executed.
- **Cleanup verified:** the exact original `T-086 Synthetic Fixture` code was restored. Synthetic harness `pQKaLWyvJKUYJ0QJ` is inactive/unpublished, 23 nodes / 22 connection sources (version `f8d94708-f80b-44cb-b36d-9b6a204c0f47`). Main `bale_crm 2` remains unchanged at draft `d2e9bddd-c630-4732-a0ca-a5074acb78ac`, inactive/unpublished; Product Indexer untouched.
- Evidence: `backups/bale_crm_2_t331_pretest_snapshot_2026-10-16.json`, `backups/bale_crm_2_t331_invalid_fixture_execution2685_2026-10-16.json`, `backups/bale_crm_2_t332_pretest_snapshot_2026-10-16.json`, `backups/bale_crm_2_t332_corrected_fixture_execution2686_2026-10-16.json`.
- Scope remains limited: T-332 closes only this synthetic positive-control case. Answer System Gate 10 remains PARTIAL; R-276 remains PARTIAL; R-278 remains BLOCKED. Product Indexer active Persian/Arabic-Indic exact-ID filtering gap remains unresolved and the current draft remains unsafe to publish. No production-readiness claim.

## Latest checkpoint — T-330 Product Indexer active/draft reconciliation (read-only; 2026-10-16)

- Product Indexer `HWl3w4iMas70Owsq`: active version `38f32a65-5c5e-456c-b565-893d197fc7e6` (13 nodes); draft `409272f2-39c5-4dca-a3a8-154cd040533f` (15 nodes). Active/draft state was compared live without any workflow mutation or execution.
- Exact functional differences: `Default Data Loader1` code is 7,537 chars active vs 9,998 draft; draft contains Persian/Arabic-Indic digit normalization but also generalized Product/Service indexing branches. `HTTP Qdrant1` active PUT URL/body is static product-only while draft is collection-dynamic with generalized payload. Product/Service Search Webhook `responseData` settings differ.
- Draft-only `Validate Product Search Request` and `Validate Service Search Request` nodes route both Webhooks before the Loader; active routes both directly to the Loader. Connection count 12 active vs 14 draft. `HTTP Qdrant Product Search`, `Parse Product Search Results`, and `Product Operation Switch` have only positional differences.
- **Decision: no live draft reset and no publication.** A candidate matching active except for the tested `addRecordIdFilter` digit conversion would require restoring the generalized indexing branch, `HTTP Qdrant1` PUT/upsert config, Webhook parameters, two validator nodes/routing, and cosmetic positions. This is broader than the authorized narrow code-preservation scope and would discard separate draft work; current draft remains unsafe to publish.
- T-330 evidence: `backups/product_indexer_active_draft_reconciliation_audit_t330_2026-10-16.json`.
- Full exact-restoration snapshot of both live versions: `backups/product_indexer_active_draft_full_snapshot_2026-10-16.json` (active 13 nodes + draft 15 nodes, including definitions, connections and node groups). The snapshot itself was read-back verified; it records that no n8n change or execution occurred. No mode=index, HTTP Qdrant1, Sheets/CRM/Qdrant I/O, workflow mutation, execution, or message occurred in this audit.
- The active Persian/Arabic-Indic exact-ID filter gap therefore remains open. Earlier draft/manual tests (T-306, T-314, T-316) do not fix the published active version. Main `bale_crm 2` Guard remains draft version `d2e9bddd-c630-4732-a0ca-a5074acb78ac`, inactive/unpublished; its T-321–T-329 Guard checks are recorded separately.
- R-276 remains PARTIAL; R-278 remains BLOCKED. No production-ready claim.
## Latest checkpoint — T-290/T-291 malformed search-filter checks PASS (2026-10-16)

- **T-290 / Execution 2634 — PASS (5/5):** Service Search Webhook and request validator succeeded; the loader then rejected object-valued `filters.car` with `Filter 'car' must be a single exact value.` Only the trigger, validator and loader executed.
- **T-291 / Execution 2635 — PASS (5/5):** Product Search Webhook and request validator succeeded; the loader rejected invalid `filters.price.min="قیمت نامعتبر"` with `Numeric filter 'price.min' has an invalid value.` Only the trigger, validator and loader executed; the invalid value was not dropped into an unfiltered search.
- For both tests, HTTP Gemini, Merge, Product Operation Switch, Qdrant Search and HTTP Qdrant1 were absent from runData. Explicit `mode=search`; all HTTP nodes were supplied synthetic pins in `test_workflow`, and no HTTP node executed.
- **Post-test read-back:** Product Indexer versions unchanged (`03fdb420-b7e7-425f-a3ea-3256cfdb0a4c` draft, `38f32a65-5c5e-456c-b565-893d197fc7e6` active). Main `bale_crm 2` remains inactive/unpublished at `c01d0f3b-583b-4afd-86ba-aa779cdac66d`; 72 nodes, TEMP nodes disabled, Guard disconnected.
- Evidence: `backups/bale_crm_2_t290_service_rejects_object_car_filter_execution2634_2026-10-16.json` and `backups/bale_crm_2_t291_product_rejects_invalid_numeric_price_filter_execution2635_2026-10-16.json`. These validate only the two malformed-filter cases, not every possible filter/alias.

## Latest checkpoint — T-288/T-289 Service Search Webhook fail-closed tests PASS (2026-10-16)

- **T-288 / Execution 2632 — PASS (5/5):** A blank query was rejected by `Validate Service Search Request` with `Service search query is required.` Only the trigger and validator appeared in runData; loader, Gemini, Qdrant search and Qdrant1 were not executed.
- **T-289 / Execution 2633 — PASS (5/5):** The Service Search Webhook rejected `domain=product` with `Service Search Webhook accepts service domain only.` Again, only the trigger and validator executed; all downstream nodes and HTTP nodes were absent from runData.
- Both were isolated `test_workflow` runs with synthetic pinned HTTP outputs; their n8n execution status was `error` by design. No network request, source/CRM/Qdrant read or write, workflow definition change, or message occurred.
- **Post-test read-back:** Product Indexer draft/active versions stayed `03fdb420-b7e7-425f-a3ea-3256cfdb0a4c` / `38f32a65-5c5e-456c-b565-893d197fc7e6`. Main `bale_crm 2` remained `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, inactive/unpublished, 72 nodes, TEMP nodes disabled, Response Guard disconnected.
- Evidence: `backups/bale_crm_2_t288_service_search_rejects_blank_query_execution2632_2026-10-16.json` and `backups/bale_crm_2_t289_service_search_rejects_product_domain_execution2633_2026-10-16.json`. These validate two malformed/mismatched request guards only; they do not close R-276 or R-278.

## Latest checkpoint — T-287 exact vehicle filter exclusion PASS (2026-10-16)

- **Hypothesis:** Repeat the T-284 diagnostic query with exact `filters.car="پژو 206"` to verify that same-name Service records for other vehicles are excluded, rather than merely re-proving target rank.
- **T-287 / Execution 2631 — PASS, 6/6 acceptance assertions.** Target Service_ID=2048 stayed #1/10 (score 0.8438859). All ten returned records had `Car="پژو 206"`; wrong-vehicle Service_IDs 2049 (Peugeot 207) and 2050 (Samand), present in unfiltered T-284 / Execution 2628, were absent.
- The loader emitted `operation=search`, `domain=service`, `collection=services`; actual Qdrant filter was `metadata.Car = "پژو 206"`. HTTP Qdrant Product Search and parser succeeded. **HTTP Qdrant1 PUT/upsert did not execute** (absent from runData). No source Sheet, CRM, or Qdrant point writes; no messages.
- **Live post-test read-back:** main `bale_crm 2` / `5JoiNHqrA5YFLnYS` stayed at `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, inactive/unpublished, 72 nodes, zero triggers, both TEMP nodes disabled, Response Guard disconnected. Product Indexer draft/active version IDs unchanged.
- Evidence: `backups/bale_crm_2_t287_exact_vehicle_filter_diagnostic_206_execution2631_2026-10-16.json`. This establishes only this exact-filter exclusion scenario; it does not claim exhaustive filter coverage or universal semantic precision. R-276 remains PARTIAL; R-278 remains BLOCKED.

# NEXT ACTION — continue only with justified, safe work

## Latest verified state (2026-10-16)

Main workflow bale_crm 2 / 5JoiNHqrA5YFLnYS remains version c01d0f3b-583b-4afd-86ba-aa779cdac66d, inactive/unpublished, activeVersionId=null, zero triggers, 72 nodes / 91 connections, both TEMP nodes disabled and Response Guard disconnected.

Product Indexer HWl3w4iMas70Owsq remains at draft version 03fdb420-b7e7-425f-a3ea-3256cfdb0a4c / active version 38f32a65-5c5e-456c-b565-893d197fc7e6. Its definition and activation/publication state were not changed by these searches.

## Previous checkpoint — T-285/T-286 supplemental live Product semantic retrieval PASS (2026-10-16)

- **T-285 / Execution 2629 — PASS:** Query «برای سرویس تعویض روغن پژو 405، فیلتر روغن مناسبش رو هم تهیه می‌کنم؛ کدوم فیلتر روغن به این خودرو می‌خوره؟»; target Product_ID=1015 (فیلتر روغن 405) was selected from the existing execution 2627 product records before the test. Target ranked **#1/10**, score **0.8637432**; declared top-3 criterion passed.
- **T-286 / Execution 2630 — PASS:** Query «با پژو 206 زیاد توی جاده خاکی میرم؛ چه فیلتری جلوی ورود گردوغبار به موتور رو می‌گیره؟»; target Product_ID=1002 (فیلتر هوا 206) was selected from existing execution 2627 product records before the test. Target ranked **#1/10**, score **0.7628857**; declared top-3 criterion passed.
- **Both tests:** explicit mode=search, domain=product, no filters, all 10 IDs/scores captured. Gemini embedding POST and Qdrant search POST ran; HTTP Qdrant1 PUT/upsert did not run (node absent from actual run data). No source Sheet, CRM or Qdrant records were written; no messages sent.
- **Live safety read-back:** main workflow bale_crm 2 / 5JoiNHqrA5YFLnYS remains version c01d0f3b-583b-4afd-86ba-aa779cdac66d, inactive/unpublished, 72 nodes / 91 connections, zero triggers, TEMP nodes disabled and Response Guard disconnected. Product Indexer definition and draft/active version IDs unchanged. No cleanup was needed because no graph/test-pin edits were made.
- **Evidence:** `backups/bale_crm_2_t285_product_oil_filter_405_execution2629_2026-10-16.json` and `backups/bale_crm_2_t286_product_air_filter_206_execution2630_2026-10-16.json`. This broadens R-281/T-281's PASS sample without claiming universal unfiltered precision; related product distractors still appear lower in top-10.

## Latest checkpoint — R-276 read-only pin/mock capability recheck (2026-10-16)

- Fresh `prepare_test_pin_data` read on main workflow `bale_crm 2` / `5JoiNHqrA5YFLnYS` still marks the four in-scope Product/Service parent callers as `nodesSkipped`: `Call 'Product Lookup'`, `Call 'Service Lookup'`, `Call 'Product Lookup'1`, and `Call 'Service Lookup'1`. They would execute normally, not use simulated child outputs.
- The connected test interface accepts `pinData` and `triggerNodeName`, but provides no per-node override for Execute Workflow child outputs. Product Lookup and Service Lookup both still contain enabled HTTP POST gateways to the Product/Service Search Webhooks.
- **Decision: no safe parent-caller run.** R-276 remains PARTIAL; do not invoke these callers, add nodes, or change the architecture under current scope. This was a read-only capability inspection; no workflow execution or definition mutation occurred.
- Evidence: `backups/bale_crm_2_t276_safe_pin_capability_recheck_2026-10-16.json`.

## Current task dispositions

- **R-279 / T-279 — PASS:** controlled pair 2614/2615, 4,419→3,830 provider prompt tokens, −589 / −13.3288%, quality 10/10 each.
- **R-280 / T-280 — PASS (historical snapshot only):** Execution 2102; 50 source rows, 50 Qdrant points, 550 checks; snapshot 2026-10-10 only.
- **R-281 / T-281 — PASS for the declared semantic sample:** baseline plus live runs 2616, 2625, 2626, 2627, 2628, 2629 and 2630 meet their predeclared target-rank/top-10 coverage criteria. No-filter precision is not universal; related/other-car hits remain a documented limitation.
- **R-282 / T-282 — PASS in scope:** pinned 52/52 plus live Product/Service filters and no-match tests; do not repeat unchanged.
- **R-276 / T-276 — PARTIAL:** parent callers are not safely isolated; Product/Service child lookup nodes have live HTTP POST gateways. Do not invoke those parent callers without a supported isolation boundary.
- **R-278 / T-278 — BLOCKED:** no authorized extra-domain adapter exists; do not invent one.

## Next action

**Safe boundary / no Product Indexer mutation under current scope.** The live audit proved that no one-node patch to the current draft can produce a release-equivalent artifact: besides the ID parser, the draft changes the indexing branch, the HTTP Qdrant1 PUT/upsert URL/body, two Webhook parameters, and routing via two draft-only validators. Current draft must remain unpublished; active version must remain untouched. Do not run mode=index/PUT/upsert.

A future isolated candidate should be rebuilt from a full snapshot of the active version and then receive only the already-tested Persian/Arabic-Indic mapping inside `Default Data Loader1.addRecordIdFilter`. That rebuild would remove/revert the draft-only branch/routing differences, so it is deliberately not performed under the present instruction to preserve other code/connections. Keep this explicit blocker rather than shipping the divergent draft.

Continue only with read-only audits or already isolated synthetic Guard work; do not invoke parent callers while R-276 remains partial, and do not invent an adapter for R-278.


## Traceability reference (2026-10-21)
See phase-specification/21_PHASE_COMPLETION_TRACEABILITY.md for the current goal-to-evidence map, scoped test outcomes and dependency-ordered remaining work.


## NEXT ACTION — wire measured usage and shared Groq budget safely (2026-11-03)

### Latest evidence
- Large-state Groq execution 3882: exact provider usage **2,248 prompt / 780 completion / 3,028 total**; cached-token detail absent. Preflight estimate 1,810 undercounted actual prompt by 438.
- Candidate v1.2 / execution 3884: **74/74 cases / 177 assertions PASS_CANDIDATE**. Rolling 60s reservation helper uses a 6K planning target under observed 8K TPM, 1.25 input estimate safety margin and max-output reservation; counts in-flight requests; reconciles actual usage and fails closed if usage is missing.
- This helper is not yet a live shared/atomic limiter. No cross-worker coordination or provider-header integration exists yet.

### Next steps (in order)
1. Inspect whether the Groq LangChain node exposes full usage and rate-limit headers on every Agent run; preserve prompt_tokens, completion_tokens, total_tokens, cached-token details, retry-after, and x-ratelimit-* fields per model call. Execution 3882 proves usage can be read from n8n execution data, but does not yet prove all agent paths expose it consistently.
2. Measure actual invocation paths and token usage for each of the six core Response Builder agents using isolated synthetic tests, one call at a time. Do not run a multi-agent fanout against the 8K TPM organization limit.
3. Build a shared/atomic organization budget ledger only after selecting an appropriate persistent coordination primitive available in the project. Include leases/recovery for interrupted executions, idempotent reservation IDs, 429 retry-after, and a rolling 60-second window.
4. Compress static prompts and preserve a stable cacheable prefix; keep variable customer data last. Treat prompt caching as a benefit, not guaranteed capacity.
5. Re-run the eight-case Persian prompt suite sequentially only when network/VPN is stable; 3883 was blocked before inference and is not a quality result.
6. Keep main workflow inactive/unpublished and do not write Google Sheets or send live messages during these tests.


## Capacity coordinator follow-up — v1.3 reservation lifecycle (2026-11-03)

- Candidate v1.3 / execution 3886: **76/76 cases / 181 assertions PASS_CANDIDATE**. In-flight reservations no longer expire at 60 seconds without usage reconciliation; after 120 seconds unresolved reservations are marked stale and block new calls pending recovery.
- First v1.3 run 3885 failed due to a fixture that did not exceed the 6K target; the test fixture was corrected and final run 3886 passed.
- Next: implement durable shared atomic ledger and recovery only after identifying a safe persistent coordination primitive. Then instrument all six core agents and test one synthetic call per agent sequentially. Do not execute main workflow.


## NEXT ACTION — finalize the Bale ingress live-readiness gate (2026-11-08)

### Completed
- Main `bale_crm 2` draft (ID `5JoiNHqrA5YFLnYS`) now contains a Bale private-text webhook ingress and guarded `sendMessage` egress using the existing legacy bot token. Current draft: 79 nodes, versionId `29891f5a-6702-43e5-a485-e6567da7a465`.
- Ingress normalization, update-scoped idempotency key, payload SHA-256 digest, and link into existing `Identify Business`/Phase 1 core are connected.
- Outbound sends only on Bale-originated input with a non-empty, non-blocked Guard answer. Non-Bale callers and blocked answers do not use the Bale sender.
- The main workflow is still inactive/unpublished. No real event/send, Sheets write, PostgreSQL write/DDL, or Qdrant mutation occurred.

### Next steps (strict order)
1. Establish the exact public HTTPS base URL reachable by Bale; the current n8n editor/trigger host appears to be a Tailscale host and must not be assumed publicly reachable by Bale.
2. Implement the durable PostgreSQL inbox and idempotency/conflict handling before live webhook activation. The current webhook responds immediately; acknowledging before durable persistence risks losing an event after a downstream failure.
3. Validate the exact Bale `setWebhook` payload/registration and inspect `getWebhookInfo`; only register after the public production URL and durable receiver are ready. Do not run polling and webhook simultaneously for the same bot.
4. Perform one controlled owner-only inbound smoke test and a separate explicitly authorized outbound test against a controlled chat. Do not use real customer traffic.
5. Keep `bale_crm 2` inactive/unpublished until steps 1–4 are explicitly ready; do not activate or publish automatically.
6. Expand to attachments/groups only after private-text acceptance and the canonical event/identity contract are stable.


## NEXT ACTION — complete Bale durable-ingress prerequisites before live registration (2026-11-09)

### Current verified position
- Main `bale_crm 2`: 79-node draft `29891f5a-6702-43e5-a485-e6567da7a465`, inactive/unpublished.
- Inbound and outbound Bale adapters are structurally connected. The existing bot token is reused; it remains literal in the HTTP URL parameter and needs a secret-backed treatment before broader release.
- Current production webhook hostname is Tailscale-style and unproven as publicly reachable.
- Immediate webhook acknowledgement remains configured. No Postgres inbox/outbox exists yet.
- Proposed transactional design: `PHASE1_BALE_DURABLE_INBOX_OUTBOX_DESIGN_2026-11-09.md`.

### Next actions, ordered
1. Inspect current Docker/reverse-proxy/tunnel setup and identify an already available public HTTPS host. The current generated `*.ts.net` hostname is not sufficient proof. On n8n 2.45.7, reverse-proxy configuration uses `N8N_WEBHOOK_URL` (not deprecated `WEBHOOK_URL`) and `N8N_PROXY_HOPS`; do not edit Compose until the user's current stack is inspected.
2. Verify Bale bot identity read-only and replace provisional `bale-primary` with a confirmed account mapping. Verify provider-specific webhook verification/secret-header support rather than assuming Telegram compatibility.
3. Resolve approved Business_ID + Channel + Channel_Account_ID + Platform_User_ID → Customer_ID source, and the outstanding Customer_State duplicate-column, AD, BD/BE consent, and event-write semantics.
4. Obtain explicit approval for the proposed application DDL and an isolated synthetic persistence target. Then create separate migration/runtime roles; never use bootstrap/superuser `crm_app` in message workflows.
5. Implement the atomic inbox acceptance function/statement, unique scoped idempotency, payload-conflict journal, commit-before-ack response, processor/recovery lease, and outbox sender/reconciliation states. Do not use the current immediate-ack mode live.
6. Run only dependent registered D01/D06/D07, E06, F02, and G01–G03 when their prerequisites are met. F01/F03 remain BLOCKED until their frozen separate-candidate/unchanged-main assumptions are explicitly re-scoped; do not add test IDs or rerun green suites.
7. Register the Bale webhook and run owner-only inbound/outbound tests only after all preceding gates pass; never publish/activate main automatically.



## CURRENT AUTHORITATIVE NEXT ACTION — PostgreSQL schema freeze before DDL (2026-11-09)

The Bale public HTTPS ingress has been path-scoped and tested from the owner's Windows host. The owner then started the foreground `tailscale funnel 5678` command; this restored n8n MCP connectivity but temporarily publishes the entire n8n root. Keep the terminal open only while required for current MCP work; it is not a permanent security-approved configuration. Do not run the command a second time while it is already running.

### Latest verified ingress test
- Main `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`: 79-node draft `29891f5a-6702-43e5-a485-e6567da7a465`, `active=false`, `activeVersionId=null`.
- Webhook node is POST, path `bale-crm-inbound-7c249380f5a5cbe4872cae0f34f64bc1`, `responseMode=onReceived`.
- User PowerShell POST reached test webhook; execution 4689 SUCCESS and body parsing verified.
- Controlled synthetic execution 4690 SUCCESS: Webhook had one item; `Normalize Bale Ingress` returned zero items for a group payload. No CRM/LLM/sender nodes ran.
- Do not repeat these synthetic ingress tests. Do not message the real bot or call `setWebhook` yet: the adapter still acknowledges before durable persistence.

### Canonical persistence design reconciliation
- New design-only file: `PHASE1_POSTGRES_CANONICAL_RUNTIME_SCHEMA_RECONCILIATION_2026-11-09.md` (commit `17c87059fdbc97e42c34d39efc96266cee11af5f`).
- Canonical proposal resolves overlapping drafts: one `crm_runtime.inbound_messages` table (not a second `inbound_events`), one `crm_runtime.conversation_state` lease/sequence row (not a second `conversation_leases`), separate `response_results` and provider `outbound_outbox`, separate customer-state snapshot and event/delta journal.
- No SQL/DDL/functions/roles/tables/rows were created. Proposal is not owner approval.
- Database credential inventory currently shows only `CRM PostgreSQL - Local` (`crm_app`, bootstrap superuser); no dedicated `crm_runtime` credential exists.
- Attempt to read n8n user preferences returned tool-not-found; do not perform n8n workflow/credential mutations until the preferences endpoint is available and preferences have been checked.

### Remaining owner/contract gates
1. Approve canonical source and uniqueness scope for `Business_ID + Channel + Channel_Account_ID + Platform_User_ID → Customer_ID`; current main uses hardcoded A001 and first-match `User_ID` lookup.
2. Resolve C01 nine duplicate physical pairs, C02 BD/BE consent semantics and AD meaning, and C04 event append format; or explicitly approve PostgreSQL-first runtime with legacy Sheet tabs non-writable for this Phase 1 path. Do not silently waive registered cases.
3. Verify actual Bale bot/account ID and provider webhook authentication/registration semantics; `bale-primary` is provisional.
4. Approve isolated synthetic DB target and rollback/retention scope.
5. Freeze one versioned migration/rollback plan, then create separate migration and least-privilege runtime roles/credential.
6. Implement atomic inbox acceptance/commit-before-ack, customer-state commit/replay, conversation claim/lease, and outbox acceptance/reconciliation.
7. Run only registered D01/D06/D07, E06, F02 and G01–G03 when prerequisites are satisfied. Do not add tests or repeat green candidates.

The frozen register remains 45 scenarios: 32 PASS_CANDIDATE / 11 BLOCKED / 2 NOT RUN. Main stays inactive/unpublished. No live Bale registration/send/receive or Sheet/DB/Qdrant write.

## Latest resolution — Customer_State / CRM_Final legacy columns (2026-11-09)

The repeated Gemini audit loop is closed. Do not ask the owner for another broad or narrow Gemini pass about duplicate Customer_State headers, AD, BD or BE.
- Full decisions: `PHASE1_CUSTOMER_STATE_LEGACY_COLUMN_RESOLUTION_2026-11-09.md`.
- Nine duplicate pairs: equal/single fallback for text/status; conflicts preserved and quarantined; latest valid timestamp for duplicate timestamp columns; max numeric AC/AX only as a legacy counter, never State_Version.
- AD is unmapped raw service-label candidate. BD is raw Contact_Preference only, not consent. BE is not Opt_Out; it matches AW Last_Response_At in the later audit sample and is an alias only if equal to AW per row.
- `Automation_State.opt_out` and `Automation_State.contact_preference` are separate typed fields. Missing/null opt_out is unknown; proactive send blocked under unknown consent.
- Keep Customer_State and CRM_Final read-only. PostgreSQL is the sole operational write source; CRM_Final is not the event ledger.
- This is a fail-closed migration/adapter contract, not a claim that every historical Google Sheets row was re-read. Local resolver validation passed 14/14. Existing registered C01/C02/C04 statuses remain unchanged until their bounded implementation/acceptance proof.

### New next action
Proceed to the versioned SQL migration/rollback draft for the reconciled PostgreSQL model. Do not create application objects or write rows until the isolated synthetic DB target and write authorization are approved, and do not use bootstrap `crm_app` for workflow runtime. Provider bot identity and channel-account binding remain release prerequisites, not Customer_State duplicate-column blockers.

## SQL migration draft created — 2026-11-09

The versioned, design-only migration bundle now exists:
- `database/migrations/001_phase1_canonical_runtime_schema.sql`
- `database/migrations/001_phase1_canonical_runtime_schema.rollback.sql`
- `database/migrations/README.md`

GitHub commits:
- migration initial: `83926be34a998c92b66cc8a6d14a6373f5e0f199`
- rollback: `c5c213cdd38fa338cc9d00f292866540fafec83f`
- README: `09772f0118ff8a6a1a308cc6afde96ab05bf272a`
- migration correction (active-batch FK + 64-char checksum sentinel): `7e78b80eb6cc0b2d4dc388652c5a818db2b07f75`

The draft defines one inbox, one conversation sequencing/lease row, tenant-scoped channel identity, conflict journal, response batches/results, customer-state projection/events, and outbound outbox. It does not create login roles, credentials, grants, functions, secrets, or legacy Sheet imports. The checksum is deliberately a zero sentinel and must be replaced by the exact final-file SHA-256 before any application.

**Do not apply this draft.** It has not yet been run through a PostgreSQL parser/server or rollback rehearsal. The nullable identity-FK behavior, FK/creation ordering, exact atomic function API, grants, retention and provider-account reference remain review items. No DB or n8n mutation occurred. Next: static/schema review, then disposable PostgreSQL 17 validation only after the isolated target and write scope are explicitly approved.

## Latest PostgreSQL second-pass checkpoint — 2026-11-09

Read PHASE1_POSTGRES_SECOND_PASS_REVIEW_2026-11-09.md before any continuation. The GitHub-only second-pass review corrected schema duplication/corruption, stable identity history, consistent row-lock ordering, bounded retry/lease reclaim, immutable result/outbox replay, provider message ID ownership, receipt semantics and exact least-privilege grants.

Current normalized checksums:
- 001 schema: 650049acae5b11dadaa72acbed77264f858b6e8836997a9ca5625d9208ad38ee
- 002 runtime functions: c8092a2f6aa3bc102164cc6c10af64b15908eea27c6057480fbc8bf5b798e328

Static crosswalk: 17 tables/17 exact rollback drops; 16 functions/16 rollback signatures/16 explicit grants; 16/16 SECURITY DEFINER + fixed safe search_path; lexical scan clean; no unresolved internal runtime references. The rollback-only smoke SQL includes additional scenarios but has NOT been executed. No PostgreSQL server/parser or disposable DB authorization is available; no live DDL, roles, grants, rows or workflow changes occurred.

Next legitimate gate is approval of an isolated disposable PostgreSQL 17 target and controlled parser/apply/rollback/concurrency rehearsal. Do not apply to existing crm_state. Remaining hard gates: Bale provider semantics/order/account authentication; operator APIs for identity rebind/conflict/review/dead-letter; retention/deletion enforcement; trusted ingress tenant/account binding. Keep bale_crm 2 inactive/unpublished. Frozen 45-scenario acceptance register was not changed; no new test IDs were added.


## AUTHORITATIVE NEXT ACTION — Bale provider contract reconciliation and migration correction (2026-11-09)

- Read `PHASE1_BALE_PROVIDER_CONTRACT_REVIEW_2026-11-09.md` and the latest third-pass addendum in `PHASE1_POSTGRES_SECOND_PASS_REVIEW_2026-11-09.md`.
- The official Bale API says `update_id` is unique/increasing and can identify duplicates/recover out-of-order update sequence. A future durable account-level update cursor/reorder/gap layer must preserve every update ID, including unsupported update types intentionally ignored by the CRM. The current `received_sequence` remains database commit-arrival order only.
- The official Bale API says `message_id` is unique within a chat. The SQL draft has been corrected: outbox provider-message uniqueness is chat-scoped; receipt records now carry `conversation_id`; receipt matching and locks are chat-scoped; event/update keys remain channel-account scoped. A rollback-only synthetic test checks same ID reuse across two chats without cross-linking receipts.
- The duplicate provider-message unique-index definition in migration 001 was removed. Recomputed normalized checksums are in the latest migration source files; independently re-fetch and verify them before any future validation.
- Current n8n draft: `bale_crm 2` ID `5JoiNHqrA5YFLnYS`, 79 nodes, inactive/unpublished. Webhook is still immediate-ack; no PostgreSQL node; account ID `bale-primary` provisional; sender token literal in the URL field; no dedicated runtime credential. No changes made.
- Next technical work: design account-level update cursor/reorder policy, resolve authenticated provider account mapping and retention, then provision an isolated PostgreSQL 17 target and run parser/apply/rollback/concurrency tests only after explicit synthetic-target/write authorization. Do not use the existing `crm_state` database.
- No DDL or data write, workflow/credential change, webhook registration, provider send/receive, or frozen acceptance register change occurred.


## Latest correction — enforce receipt conversation scope in foreign keys (2026-11-09)

- `outbound_outbox` now exposes a five-column composite key including `conversation_id`.
- `outbound_delivery_receipts` references its canonical `conversation_state` row and the exact five-column outbox key. Direct writes cannot associate a receipt with a different conversation.
- Final normalized checksums: 001 = `612c6dd617aca0fc2f63825557e2b49854d0cd50eccffa688c23611f51fdf941`; 002 = `f037aaeb75b667ce7956e7a903512f59af529ce7d270991b47ad97ef7307e350`.
- Continue only with design/static verification until an isolated PostgreSQL 17 target and explicit synthetic-write authorization exist. Do not use live `crm_state`.


## New provider-ordering design checkpoint — 2026-11-09

- Read `PHASE1_BALE_UPDATE_ORDERING_POLICY_2026-11-09.md` before designing migration 003.
- Migration 003 is needed for a generic account-level provider update cursor/journal, contiguous drain and gap hold; every provider update (including intentionally ignored event types) must be durably recorded before cursor advancement. Do not build the cursor by reusing conversation `received_sequence`.
- Cursor baseline must be owner-approved before webhook cutover; do not blindly anchor on the first webhook event if delivery could be out of order. Do not automatically skip unresolved gaps.
- Next artifact: migration 003 + rollback + API contract + rollback-only synthetic fixtures; static review only until an isolated PostgreSQL 17 target and explicit synthetic-write authorization exist.


- Detailed future migration-003 API/state-machine contract: `database/functions/003_provider_update_ordering_api_contract.md`. Review it together with `PHASE1_BALE_UPDATE_ORDERING_POLICY_2026-11-09.md` before writing 003 SQL. No executable migration 003 exists yet.


## AUTHORITATIVE CHECKPOINT — Bale provider-ordering migration 003 third-pass review (2026-11-09)

Migration 003, its rollback, and its rollback-only smoke fixture now exist in GitHub. This supersedes the earlier stale notes above saying that the executable 003 files had not yet been authored.

Files:
- `database/migrations/003_phase1_provider_update_ordering.sql`
- `database/migrations/003_phase1_provider_update_ordering.rollback.sql`
- `database/tests/003_phase1_provider_update_ordering_smoke.sql`
- `database/functions/003_provider_update_ordering_api_contract.md`
- `PHASE1_POSTGRES_THIRD_PASS_REVIEW_2026-11-09.md`

Migration 003 normalized SHA-256 (checksum field replaced with 64 zeroes before hashing): `8ae51fe45c9d9b6dc353888f106cc8e5797567cfd1a573b8576e3afe83095518`. Hash routine verified against standard SHA256("test") vector; the embedded digest was re-fetched and matches.

Third-pass SQL corrections: payload-conflict replay fences an active worker even if the original update was already terminal; `review_required` immediately clears worker lease and increments fencing generation; provider read/heartbeat/finalize/complete calls require cursor status `ready`; dispatch requires a supported private-text event and an exact account/update/chat/user/message/timestamp match to the single CRM inbox row; resolving one event does not release an active dead-lettered batch.

Static crosswalk: 5 tables/5 reverse-order drops; 9 functions/9 rollback signatures/9 exact grants (7 runtime + 2 migrator); 9/9 SECURITY DEFINER with fixed search_path; balanced lexical scan. The rollback-only smoke fixture has 54 assertions and includes active-batch conflict fencing/reclaim plus review-required fencing. It has NOT been executed.

Still not done: PostgreSQL 17 parser/apply/rollback/concurrency rehearsal, Bale getMe/account binding, webhook auth/retry verification, trusted route binding, retention/purge, operational runbook for the new audited dead-letter release API, n8n commit-before-ack adapter. Main `bale_crm 2` remains inactive/unpublished and immediately acknowledges before durable storage; it has no PostgreSQL node. No DB, n8n, provider, Google Sheets, Qdrant or real message state changed. Do not register webhook or apply to existing `crm_state`.


## Final reclaim-state correction — 2026-11-09

A further edge-case review found that `accept_original_conflict` intentionally resets a nonterminal journal item from `review_required` to `received`, but the existing-batch reclaim path did not restore that item to `claimed`. Migration 003 now reclaims every nonterminal journal row (`received` or prior `claimed`) inside the exact frozen batch before returning the new worker lease. Terminal `dispatched`/`ignored` rows remain terminal and are not reprocessed. This preserves the same batch ID/range and makes the next finalize valid only for the new fencing generation.

The rollback-only smoke now tests both payload-conflict shapes: (a) a changed replay after the original item was dispatched, and (b) a changed replay while a later item is still nonterminal. Both fence the old worker; the latter verifies audited resolution, same-batch reclaim, re-claim of the row, and successful later processing. It also asserts that `review_required` finalization fences the worker.

Final normalized migration 003 SHA-256: `8ae51fe45c9d9b6dc353888f106cc8e5797567cfd1a573b8576e3afe83095518`. Static crosswalk after this correction: five tables/five rollback drops; nine functions/nine rollback signatures/nine explicit grants; nine fixed-search-path SECURITY DEFINER functions; 54 smoke `RAISE EXCEPTION` assertions; lexical delimiter checks balanced. PostgreSQL parser/apply/rollback/concurrency execution remains NOT RUN.


## AUTHORITATIVE NEXT ACTION — n8n durable ingress adapter contract (2026-11-09)

Design contract: `PHASE1_BALE_N8N_DURABLE_INGRESS_ADAPTER_CONTRACT_2026-11-09.md`.

Key n8n response rule: switch the Bale Webhook from immediate `onReceived` to `Using Respond to Webhook`. n8n documents that an unhandled failure before the first Respond node returns 500, but a workflow that finishes without executing a Respond node returns a standard 200. Therefore no valid webhook branch may silently finish or return an empty item array. Durable Postgres journal commit must precede exactly one explicit HTTP 200; DB failure must remain non-2xx. Use parameterized Postgres query values, never string interpolation.

Ingress must journal every well-formed provider Update ID, including known ignored and unknown/review events. Only the separate ordered worker dispatches supported private-text updates into the single CRM inbox. The current 79-node `bale_crm 2` draft remains unchanged/inactive; its immediate-ack behavior is not safe for live registration. No workflow/credential/DB/provider change or new acceptance ID was made.


## NEXT ACTION — implement the isolated durable Bale receiver (design freeze checkpoint 2026-11-09)

Read these before any workflow change:
- `PHASE1_BALE_N8N_DURABLE_INGRESS_ADAPTER_CONTRACT_2026-11-09.md` (includes the latest live-node crosswalk).
- `database/functions/003_provider_update_ordering_api_contract.md`.
- `PHASE1_POSTGRES_THIRD_PASS_REVIEW_2026-11-09.md`.

Fresh live read-only check of `bale_crm 2` confirms 79 nodes, inactive/unpublished, webhook `responseMode=onReceived`, no Respond to Webhook node, no PostgreSQL node. Do not activate/publish or register Bale webhook.

### Exact implementation sequence after approved disposable DB gate
1. Provision/verify the isolated PostgreSQL 17 target and roles; apply 001→002→003 and run smoke/concurrency/rollback only after explicit target/write authorization. The current bootstrap `crm_app` credential is not the runtime role; the existing workflow has no dedicated `crm_runtime` credential.
2. Owner-controlled `getMe` read-only check; verify bot `User.id`, `is_bot`, username, bind that provider ID to the server-side `channel_account_id`, and approve cursor baseline. Do not infer it from the current alias.
3. Implement one ingress envelope per well-formed Update ID, including unsupported/unknown events. For dispatchable private text require `message.chat.id`, `message.from.id`, `message.message_id`, `message.date`, and text. Never substitute `chat.id` for missing `from.id`.
4. Build canonical JSON once (stable key ordering, no local receipt timestamp), hash that object and pass the exact same object to `record_provider_update`. Map event time to `provider_event_at`; emit versioned `event_type` and validated exact decimal Update ID.
5. Change webhook response to `Using Respond to Webhook`. There must be exactly one explicit 2xx path after provider-journal commit; duplicates are 2xx only after existing committed row is confirmed; DB failure is non-2xx; malformed envelope is 4xx. No empty-array or no-Respond path is allowed because n8n may return 200 when workflow finishes without a Respond node.
6. Build a separate ordered provider-journal worker; dispatch only supported private-text events into the existing single CRM inbox. Persist known ignored events as ignored; hold unknown or changed-payload events for review. Keep provider account order separate from per-chat CRM sequence.
7. Correct outbound explicit rejection detection to include Bale `error_code`; retain timeout/ambiguous send outcomes as unknown and do not blindly resend. Move the literal bot token out of the URL field into secret-backed configuration before sender release.
8. Add retention/purge and dead-letter release/operator runbook; then run the already-registered dependent acceptance scenarios. Do not add test IDs or rerun green suites.

No part of this checkpoint authorizes live DB DDL, workflow mutation, provider registration, or real outbound messages. Current `bale_crm 2` and live `crm_state` remain untouched.


## 2026-11-09 — Migration 003 null-action validation correction

A second-pass static review found a three-valued-logic validation gap in `crm_runtime.resolve_provider_update_hold`: a NULL `p_action` could bypass `p_action NOT IN (...)` and fall through to the `advance_gap` branch. The function now explicitly rejects `p_action IS NULL`. The rollback-only provider-ordering smoke fixture now asserts that a NULL action is rejected and leaves the cursor in `gap_hold` at the prior contiguous watermark, with no `gap_advanced` operation. Migration 003 normalized checksum is now `8ae51fe45c9d9b6dc353888f106cc8e5797567cfd1a573b8576e3afe83095518`.

Scope: GitHub SQL/test/documentation only. No PostgreSQL parser/runtime test, database object, role, row, n8n node, credential, webhook or live traffic was touched. Next gate remains an explicitly approved disposable PostgreSQL 17 rehearsal; do not apply to `crm_state`.

## AUTHORITATIVE CHECKPOINT — PostgreSQL 17 sandbox prepared; migration 003 fourth-pass hardening (2026-11-09)

Migration 003 static input review found and corrected NULL-validation gaps in `resolve_provider_update_hold`, `finalize_provider_update`, `claim_provider_update_batch` and `heartbeat_provider_update_batch`. The function guards explicitly reject the relevant NULL enum/numeric inputs with SQLSTATE `22023` before mutation. The provider smoke fixture now contains 54 `RAISE EXCEPTION` assertions, including negative tests for the rejected values and preservation of cursor/lease/journal state.

Current normalized Migration 003 SHA-256: `8ae51fe45c9d9b6dc353888f106cc8e5797567cfd1a573b8576e3afe83095518`.

Prepared local execution package:
- `database/sandbox/compose.yaml` — isolated PostgreSQL 17.11 container, `phase1_sandbox`, loopback-only port 55432, tmpfs data, separate Compose network, read-only source mount.
- `database/sandbox/Start-Phase1Sandbox.ps1` — secure temporary password prompt and bounded readiness check.
- `database/sandbox/Apply-Phase1Migrations.ps1` — exact confirmation and apply order 001 → 002 → 003.
- `database/sandbox/Run-Phase1SmokeTests.ps1` — bounded psql smoke runner with `ON_ERROR_STOP`.
- `database/sandbox/Rollback-Phase1.ps1` — reverse order 003 → 002 → 001 and schema-absence verification.
- `database/sandbox/Stop-Phase1Sandbox.ps1` — exact confirmation before deleting the disposable container/tmpfs data.
- `database/tests/003_phase1_provider_update_ordering_concurrency_runbook.md` — finite two-session duplicate, competing worker claim, stale-worker fencing, same-batch reclaim and interleaved-chat ordering sequence.

Current task status: architecture and local rehearsal package are prepared, but no container, SQL parser, migration, smoke, concurrency or rollback was run here. `crm_state`, existing `crm-postgres`, n8n workflows/credentials, Bale webhook, Google Sheets and Qdrant are unchanged. `bale_crm 2` remains inactive/unpublished. The next execution path is the local sandbox sequence in `database/sandbox/README.md`, then the two-session runbook, then reverse rollback and container removal. Record actual outputs before changing any acceptance-register status.

No existing acceptance ID was added or changed.

## 2026-11-09 — Sandbox preflight hardening

The disposable rehearsal now includes an offline migration-file checksum command (`database/sandbox/Verify-Phase1MigrationFiles.ps1`). It checks the normalized file SHA-256 and embedded ledger checksum for all three migrations. `Apply-Phase1Migrations.ps1` repeats this before prompting, and `Assert-Phase1MigrationsInstalled` checks the database migration ledger against the exact expected checksum set before smoke or rollback flows. The sandbox README lists the offline verification step first. This is a static/source-only addition; the PowerShell scripts, Docker container and SQL remain unexecuted.


## AUTHORITATIVE CHECKPOINT — audited provider dead-letter release API (2026-11-09)

Migration 003 adds `crm_runtime.release_provider_update_dead_letter(text,text,text,uuid,text,text)`, granted only to `crm_migrator`. Migration 003 now has ten provider functions, ten exact rollback signatures and ten exact grants (seven runtime, three operator/provisioning).

The release function requires a verified/enabled account, the cursor in `review_hold` on the exact active batch, cleared worker lease fields, a complete journal range and zero `review_required` rows. It returns `review_required` without mutation while an unresolved event remains. After explicit per-event adjudication, an operator approval reference resets a fresh bounded attempt/reclaim window, requeues the same batch ID/range, advances the cursor fencing generation and appends a `dead_letter_released` operation with previous counters/error evidence. It cannot skip an update ID or rewrite original journal payloads.

The provider smoke fixture exercises attempt-limit dead-letter, conflicting replay while dead-lettered, release refusal until conflict adjudication, audited release, attempt/lease reset, same-batch reclaim under a newer fence and completion through update 107. It now contains 67 `RAISE EXCEPTION` assertions and remains NOT RUN.

Current normalized Migration 003 SHA-256: `2f1274866f61b02a90362bf83fe3a21d9300f832b130887e76b9208f0c8b0295`.

No PostgreSQL parser/apply/runtime/rollback/concurrency execution has occurred. No container, real database, n8n workflow/credential, Bale webhook, Sheet, Qdrant or real message state changed. `crm_state` and `bale_crm 2` remain untouched; the latter stays inactive/unpublished.


# NEXT ACTION — dual-environment zero-downtime architecture gate (2026-11-13)

Do NOT continue the previous staging Import script or proceed to production migration yet. User requires parallel/synchronized environments and a fallback route with no interruption to the current running agent; local resources are limited. Current production A (n8n_core + SQLite) is protected and remains authoritative. No stop/restart/compose edit/workflow or production DB mutation.

1. Present/complete the dual-environment architecture: distinguish n8n Queue Mode (Main + Redis + Workers, one logical deployment) from Multi-main HA (Enterprise-only) and from two separate synced databases.
2. Define configuration sync vs application-state sync, single authoritative writer, durable inbox/outbox, idempotency/fencing, and webhook/schedule failover to prevent duplicate execution.
3. Prefer secondary on a separate host/VPS for real hardware resilience; do not run a second full stack on the constrained same PC unless a resource budget proves it safe.
4. Confirm edition/license and available second-host resources before selecting active/passive vs Enterprise multi-main.
5. Only then resume a read-only audit of n8n_migration_test; the last import failed password authentication before DB initialization. Correct prefix handling with $prefix.Length if later retrying, but do not retry until the architecture gate is settled.

The 2026-11-11 export and cold backup are snapshots, not live synchronization. Existing snapshots remain local and sensitive. crm_state, Qdrant, active agent and current SQLite production are out of scope.

# 2026-11-14 — Dual-environment architecture draft saved

Created `N8N_DUAL_ENVIRONMENT_ZERO_DOWNTIME_DESIGN_DRAFT_2026-11-14.md`.

Recommended design (not an implementation authorization):
- Protect current production A (`n8n_core` + SQLite) and leave it as the sole active/authoritative n8n environment while B is prepared. No stop/restart, Compose edit, workflow/credential change, DB mutation, trigger change, or production migration.
- Put B on a physically separate host/VPS; keep its production ingress, schedules, provider sends and report polling disabled during preparation.
- Treat workflow/config release, secrets, n8n internal instance state, and business/CRM operational state as four separate synchronization planes. GitHub is the reviewable workflow/documentation release source; secrets stay outside Git. n8n export/import is a snapshot, not live replication.
- Do not treat Queue Mode as two-site replication. Queue Mode is one logical deployment using Main + Redis + Workers + shared PostgreSQL; distributed Queue Mode over SQLite is unsupported. Multi-main HA is Enterprise-only and still one logical shared-state deployment.
- For cross-environment business continuity, design a separate, durable operational inbox/outbox + Attempt/idempotency ledger with one current writer lease and monotonic fencing generation. It must not reuse or modify `crm_state`. Keep Qdrant derived and Google Sheets governed source/config rather than transactional send ledger.
- One ingress and one scheduler/dispatcher owner at a time. Ambiguous provider outcomes remain unknown and are reconciled; no blind resend. If state/fencing/consent/provider proof is unavailable, fail closed.
- Exact n8n plan/license, separate-host resources, ingress/DNS control, and RPO/RTO remain owner/environment gates. The current n8n_migration_test target must be inventoried read-only across all non-system schemas/relations before any import retry.

Next bounded action: confirm whether a separate VPS/host is available for B. Then confirm n8n plan/license and perform the read-only staging inventory. No live implementation until the architecture and safety gates are approved.


# OWNER CONSTRAINT UPDATE — NO VPS / SECOND SYSTEM (2026-11-14)

This entry supersedes the instruction to confirm a separate VPS/host before proceeding. Owner confirmed no VPS is available and the second computer/system is currently inaccessible.

Resolved action:
- Treat deployment as single-host / single-active n8n instance for now.
- Do not provision a second full n8n/Redis stack on the constrained current PC; it would not provide host-level resilience and could affect the active agent.
- Defer physical failover implementation until a second host is available. Keep the future architecture documented, but do not block Phase 4 on it.
- Keep A untouched: no restart, Compose edit, runtime migration, DB mutation, credential/trigger/workflow change, or production cutover.
- Owner-provided 2026-11-14 read-only Docker output confirms n8n_core on n8n 2.45.7, PostgreSQL 17 healthy, Qdrant up, and the local n8n config's encryptionKey property exists. The secret itself was not read or copied. This is point-in-time evidence only; backup/restore and actual credential decryptability remain unproven.
- Project work returns to Phase 4/SMS.ir independent synthetic and real-evidence gates. No provider POST/GET or SMS is authorized.

# NEXT ACTION — Phase 4 SMS.ir contract acceptance (2026-11-14)

The Delivery Report Contract Acceptance workflow Ck6RX5Os7v9DNNYE is inactive, manual-only, synthetic-only, has no external HTTP node, and currently has no recorded executions. Its normalizer defines 18 deterministic test cases and writes one evidence row to Phase4_SMSir_Delivery_Report_Contract_Acceptance.

Next bounded step: read the acceptance table and confirm exact Test_Run_ID PH4-SMSIR-DELIVERY-REPORT-CONTRACT-2026-11-10-02 is not already present; execute this manual synthetic contract workflow once; inspect all 18 case results and persisted evidence; verify no Provider call, real send, or PII exposure. Do not repeat earlier successful poller hard-lock tests (execution 5042) or poller integration checks (execution 5034). No Sandbox/Production GET or SMS.ir request is involved.

After this test, return to PHASE4_REAL_EVIDENCE_INTAKE_CHECKLIST_2026-11-13.md. Gate 0 remains blocked until Google Sheets connectivity is restored and exact current source bindings/headers and field permissions can be read. Keep all three operational registries empty rather than inventing rows. Remaining business/provider evidence gates still require actual account/line/template/consent/Production report proof; do not mark them complete from synthetic evidence.


# 2026-11-14 — Phase 4 resume: duplicate acceptance avoided; Google OAuth reconnect is the current blocker

- Found existing Data Table row for Test_Run_ID PH4-SMSIR-DELIVERY-REPORT-CONTRACT-2026-11-10-02: Status=passed, Test_Count=18, Passed=18, Failed=0, Delivered_Only_Code_1=true, All_Delivery_States_Covered=true, Pii_Fields_Excluded=true, Real_Provider_Called=false, Real_Send_Performed=false. Do not rerun or create duplicate evidence.
- Executed the existing manual read-only Business Knowledge Source Audit once: workflow QH3UpAIMnbA5EB6m, execution 5101. It failed immediately at Read Business_Profile Only with n8n error credential-invalid / 'The credential Google Sheets account needs to be reconnected.' It did not reach Pilot_Business_Config or Data_Dictionary and performed no Sheet write or Qdrant write.
- This is a Google OAuth credential reconnect blocker, not evidence of a fresh DNS failure. Do not retry metadata/source audits using the same stale credential until it is reconnected.
- Owner's Docker output confirms n8n_core 2.45.7, crm-postgres healthy, Qdrant up, config file present and encryptionKey property present; key value was not accessed.
- Current architecture remains single-host/single-active-instance. No VPS/second system. Do not modify runtime or claim HA.

Next action: owner reconnects the existing Google Sheets account credential in n8n (open credential 'Google Sheets account' and complete OAuth reconnect). After reconnection, run one metadata summary/source audit read-only and verify the Data_Dictionary, Crosswalk, Business_Profile and Pilot_Business_Config reads. Only then continue Gate 0; no permissions or registry writes before exact live evidence is reviewed. Other independent Phase 4 work can continue synthetically without Provider I/O.


# 2026-11-14 — Current read-only state confirmed; n8n MCP connector unavailable on retry

- Read-only search returned 34 Phase4 tables and 95 Phase 4 workflows. Live details confirm Main `n8n crm phase 4` (504 nodes), Sender Adapter (48 nodes), Delivery Report Poller (46 nodes), and Cleanup (14 nodes) are inactive. Sender POST nodes and Poller GET nodes are disabled.
- Read-only count queries returned zero rows for eight operational tables: Business Config Registry, Outbound Line Registry, Message Template Registry, Contact Permissions, Follow-up Action Queue, Message Attempts, Delivery Receipts, and Manual Recovery Queue.
- A subsequent read of 11 acceptance/evidence tables failed twice with MCP `UNAVAILABLE / Connection failed`, including after one wait-and-retry. No query/write result was returned. Stop n8n MCP calls until connectivity recovers; do not infer data loss or workflow failure from a connector transport error.
- Google Sheets source audit execution 5101 remains blocked at the first node by credential-invalid; the existing Google Sheets account OAuth must be reconnected before read-only source audit can continue.
- Previously persisted SMS.ir Delivery Report Contract acceptance remains PASS 18/18; no repeat.
- No workflow, credential, Data Table, Sheet, Registry, provider, Docker, container, or database state was changed in this read-only pass.

Next: restore n8n MCP connectivity, reconnect existing Google Sheets account OAuth, then resume one read-only source/metadata audit. Keep all three operational registries empty and all provider HTTP nodes locked until live source/provider evidence is verified.


# NEXT ACTION — Phase 4 live source audit restored (2026-11-14)

Owner reports the Google Sheets issue fixed. n8n MCP read-only access is also restored. Two live read-only audits completed:

- Business Knowledge Source Audit (QH3UpAIMnbA5EB6m), execution 5102, completed successfully. It read Business_Profile, Pilot_Business_Config and Data_Dictionary. Both business source tabs returned 0 data rows. No customer sheets were read and Qdrant was not written.
- Data_Dictionary / Schema_Crosswalk Metadata Contract Summary (uplBvYZyrXXwZJsw), execution 5104, completed successfully: 276 dictionary rows and 148 Crosswalk rows. Live permissions remain 110 OPEN + 38 MAPPED, with Read_Allowed=false and Write_Allowed=false on all 148 rows.
- Live Data_Dictionary scope: Business_Profile 29 fields = 7 ACTIVE / 22 OPEN (2 PUBLIC, 25 INTERNAL, 2 CONFIDENTIAL); Pilot_Business_Config 20 fields = 8 ACTIVE / 12 OPEN (all 20 INTERNAL). ACTIVE does not grant read, write, or external-AI permission.
- The existing Business Source Readiness Batch Read workflow (cgGWU0eF0EGAxGMz) has saveManualExecutions=false, so its manual execution result could not be retrieved. Do not treat the start response as evidence and do not rerun blindly. No settings were changed.

Current Gate 0 blockers are now data/governance, not OAuth: the two canonical source tabs have no business rows; Crosswalk denies all read/write permissions; all OPEN Data_Dictionary fields remain blocked. Keep the 49-field scope staged only. Do not bulk-enable Crosswalk rows, infer permission from ACTIVE/MAPPED, import synthetic records, or write any Phase 4 Registry.

Next bounded action: use the agreed Phase 1-aligned split (Business_Profile for descriptive profile facts; Pilot_Business_Config for structured configuration), obtain actual owner-approved source rows and exact field-level read/write/purpose approval, then build a new 49-field Crosswalk slice starting OPEN/false/false from current live headers. Verify physical headers before any mutation. Keep Business Config, Outbound Line and Message Template registries empty until their independent evidence gates are satisfied. Do not rerun completed SMS.ir 18/18 acceptance; keep all provider HTTP disabled and workflows inactive.

# NEXT ACTION — Phase 4 acceptance evidence audit (2026-11-14)

Read-only review of the previously populated evidence tables completed after n8n MCP recovery. No workflows or tests were re-executed.

Latest persisted synthetic acceptance evidence:
- Outbound sender: 10/10 passed; Provider_Called=false; Real_Send_Performed=false. Negative gates for invalid recipient, missing consent, opt-out, stale consent, unapproved template and unverified line are recorded as blocked.
- Message template resolver: latest 1/1 pass and earlier 5/5 pass; real send false.
- Delivery report normalizer contract: 18/18 pass; all delivery states covered; only code 1 is delivered; PII excluded; no Provider call or real send.
- Delivery report poll acceptance: 10/10 synthetic integration pass; latest hard-lock run 5042 pass 1/1; no Provider call or real send. Production GET entitlement remains unproven.
- Inbound command acceptance: 25/25 pass; no real provider, contact or send.
- Inbound processor: latest 8/8 pass, including START/STOP confirmation states and no raw PII stored.
- Inbound sender resolver: latest 15/15 pass; no real contacts, Provider call, or raw message/phone persistence.
- Inbound line routing: 5/5 pass; large receive-ID precision: 4/4 pass.
- PostgreSQL claim lease evidence: first claim claimed; repeat before expiry not claimed; reclaim after expiry claimed at attempt 2. Raw PII not stored.
- PostgreSQL idempotency acceptance has evidence for sequential replay, concurrent/synchronized race, cross-endpoint replay and atomic single-winner claim (one claimed, one not_claimed).
- Inbox ledger setup/final audit passed: schema/table/PK/processing index/lease fields present; raw message and phone columns absent; final ledger row count and synthetic fixture count are zero. Latest cleanup is verified_clean with zero remaining target rows. One older failed cleanup record is superseded by later clean evidence.
- Receipt dedup conflict acceptance passed with no Queue mutation, no real send and verified cleanup.

Provider evidence still does not close the real gates:
- Outbound Line Registry, Message Template Registry, Inbound Line Registry, Inbound Invitation Registry, Business Config Registry and Contact Permissions are empty; previously verified outbound operational tables remain empty.
- Existing production diagnostic evidence shows HTTP 200 / API status 1 and no recent records, with message content and phone numbers not exposed. Owner inbound live probe also found 0 inbound records and did not recognize/match the owner's number. This is not proof of outbound permission, service-line approval, personalized-template entitlement or Production report-lookup permission.
- Production report GET entitlement, retention/availability/latency, and rate/poll limits remain open. Poller HTTP nodes stay disabled.
- No live inbound message record/consent exists in the evidence tables. The finalized commands remain «شروع» for opt-in and «توقف» for opt-out.

Priority sequence to close Phase 4:
1. Gate 0: populate the two canonical source tabs with actual owner-approved business rows; authorize read/write/purpose per exact field; keep all 148 current Crosswalk permissions denied until a new 49-field mapping is reviewed.
2. Gate 2/3: verify the authenticated SMS.ir account environment, approved sender line, service-line/purpose permission, plan/limits and exact template IDs/versions/parameters; then populate the Outbound Line and Message Template registries only from that evidence.
3. Gate 4: verify contact-level opt-in and process one real inbound «شروع» / «توقف» test on an approved line; keep fail-closed for missing/unknown/pending/expired/revoked/ambiguous consent.
4. Gate 5: obtain explicit Production report GET entitlement, retention window, latency and rate/poll limits; do not infer this from HTTP 200 on a different diagnostic endpoint.
5. Gate 6: after Gates 0–5, present exact line, destination, template, message body/parameters and data exposure, then obtain separate approval for one test send to the owner's own number.

All synthetic acceptance evidence above is already persisted; do not repeat those tests. Keep Main, Sender Adapter, Poller and Cleanup inactive, all four SMS.ir POST/GET nodes disabled, manual send authorization false, and operational registries unpopulated until real evidence gates pass.

# GATE 0 POLICY SCHEMA GAP — EXTERNAL AI EXPOSURE IS NOT REPRESENTED (2026-11-14)

Read-only inspection of the saved metadata summary execution 5104 confirmed the live Data_Dictionary header set: row_number, Table_Name, Field_Name, Persian_Label, Description, Data_Type, Required, Nullable, Uniqueness_Rule, Scope_Rule, Source_Of_Truth, Update_Method, Privacy_Class, Used_By_Phase, Example_Value, Schema_Version, Status. There is no External_AI_Allowed or equivalent explicit external-model permission field.

Schema_Crosswalk headers are row_number, Source_Workbook, Source_Tab, Source_Column_Index, Source_Column_Letter, Source_Header_Exact, Canonical_Table, Canonical_Field, Mapping_Status, Transformation_Rule, Confidence, Evidence_Type, Consumer, Read_Allowed, Write_Allowed, Notes. Read_Allowed and Write_Allowed are separate, but there is no dedicated purpose/recipient approval or External-AI grant field.

Therefore PUBLIC, ACTIVE, MAPPED, Consumer text or Notes cannot be interpreted as consent for external LLM/embedding processing. Before indexing/retrieval or sending any field to an external model, require a separately governed purpose/consumer/external-processing approval with exact field allowlist, tenant, destination/provider, retention/region, effective/expiry, approver and evidence reference. Apply the identical policy envelope to Business_Profile and Pilot_Business_Config while preserving their distinct field ownership. Do not overload Read_Allowed, Write_Allowed, or Consumer to imply external-AI permission.

The 49-field Crosswalk slice still starts OPEN/read=false/write=false. Populate Source_Header_Exact and source column index/letter only after exact live physical headers are independently verified. The current saved source-readiness workflow suppresses manual result persistence, so do not use execution 5103 for header proof.

# GATE 0 — MINIMUM REQUIRED SOURCE ROWS (2026-11-14)

The live Data_Dictionary identifies only seven required fields for a minimum valid first business record:
- Business_Profile: Business_ID (GLOBAL / PRIMARY_KEY / INTERNAL), Public_Business_Name (PUBLIC), Business_Category (PUBLIC).
- Pilot_Business_Config: the same Business_ID (BUSINESS_SCOPED / PRIMARY_KEY / INTERNAL), Config_Version (STRING), Status (STRING), Price_Currency_Unit (STRING).

Business_ID must match exactly across both tabs and come from the trusted Business Admin tenant binding. Pilot_Business_Config must have exactly one active row per Business_ID. Data_Dictionary describes Status as active/suspended/expired but does not provide an exact enum; do not invent accepted codes. Config_Version and Status are UPSERT-managed; Profile fields and Price_Currency_Unit are manual; Effective_At / Expires_At / Updated_At are system timestamps.

Optional ACTIVE fields (Legal_Business_Name, Brand_Tone, Approved_Facts_JSON, Prohibited_Claims_JSON, Business_Policies_JSON, Effective_At, Expires_At, Updated_At) are not needed for the minimal first row. Legal_Business_Name and Prohibited_Claims_JSON are CONFIDENTIAL; do not request or process them without a distinct need and approval. The minimum source row does not grant Crosswalk read/write or external-AI permission.

# MINIMUM SAFE-SOURCE CHECK — execution 5102 (2026-11-15)

Re-read the saved result of Business Knowledge Source Audit execution 5102. Business_Profile and Pilot_Business_Config both still have 0 data rows; activeStatusRows for Pilot config = 0. No customer sheets were read, no source rows were exposed, and Qdrant was not written.

Business_Profile audit candidates Public_Business_Name and Business_Category are PUBLIC + ACTIVE, but hasExplicitIndexPermission=false for both. Brand_Tone and Approved_Facts_JSON are INTERNAL and have no explicit index permission. Other candidate fields are OPEN/INTERNAL and blocked. Thus even the two PUBLIC fields cannot be sent to Qdrant/external LLM until the separate field-level external-processing approval is defined and granted.

Keep next work intentionally narrow: do not build more nodes, add more tests, or touch Qdrant. Wait for the minimum seven required source values (three Business_Profile + four Pilot_Business_Config with identical trusted Business_ID), then perform one read-only source validation and prepare the exact minimal Crosswalk/permission delta for review. No write until field-level approvals are explicit. Preserve no-send and no-activation.

# NEXT ACTION — LEAST-PRIVILEGE / MIGRATION MANIFEST (2026-11-17)

1. **Resolve migration-005 artifact before any DDL or manifest edits.** Decide whether `database/migrations/005_phase1_provider_update_poll_state.sql` is abandoned, should be absorbed into the future M006 design, or should receive a distinct approved migration identifier. Do not execute, rename, renumber or add it to sandbox/CI meanwhile. The approved chain currently remains explicitly 001–004; planned M005 is retention and M006 is polling.
2. **Close DEC-14 capability ownership.** Decide trusted Business_ID issuer, Business lifecycle requester/approver, channel-account administrator, Config drafter/approver, identity-operator separation from migration, Business retention executor, Platform retention administrator and audit-reader scope.
3. **Only then finalize a physical privilege plan.** Exact principal/role names, auth method, membership, SECURITY DEFINER API signatures and grants must be reviewable together. Preserve crm_owner NOLOGIN, least-privilege runtime, exact-function grants, fixed search_path and deny-by-default table access.
4. **After owner approval, prepare a single additive migration + manifest package.** Update apply, rollback, checksum verification, migration README, both CI jobs and exact migration count as one reviewed release; never auto-discover arbitrary SQL files.
5. No live PostgreSQL, role/grant, Google Sheets, workflow, provider/SMS, Qdrant, Docker or runtime operation is authorized by this next-action note.


# NEXT ACTION — MIGRATION 005 ARTIFACT COMPATIBILITY (2026-11-17)

- **Recommended technical disposition:** classify `database/migrations/005_phase1_provider_update_poll_state.sql` as superseded legacy source and quarantine it from executable manifests. Its `read_provider_update_poll_state` function gates new polling on the M003 processing cursor reaching the expected Update ID; current M006 requires an independent `safe_ack_update_id` based only on durable contiguous journal/conflict evidence. Do not execute, move, rename to M006 or transplant it.
- Keep the file byte-for-byte unchanged until the migration owner confirms archive/removal. If an equivalent read API is still required, re-author it against the M006 poll cursor/lease contract after M005 retention is approved.
- Preserve the intended plan: additive Business Registry prerequisite after frozen M004; M005 retention; M006 independent poll safe-ack. The exact additive Business Registry migration ID and all role/retention/owner decisions remain open.


# NEXT ACTION — Review unified API authorization contract (2026-11-17)

- New review entry point: `PHASE1_PHASE4_CONTROL_PLANE_API_AUTHORIZATION_AND_ACCEPTANCE_CONTRACT_DRAFT_2026-11-17.md`.
- Review operation boundaries and proposed API-01…API-21 cases alongside DEC-15 and the least-privilege capability matrix. These cases are not executed and do not replace the frozen acceptance register.
- Highest-dependency owner choices: (1) authenticated Business_ID issuer/import and lifecycle graph/approvers; (2) channel-account authority and suspension lock order; (3) Config store/current pointer/editor-approver separation; (4) M005 Business/Platform classes and each duration/clock/disposition/hold value; (5) M006 poll runtime/operator principals and stream baseline; (6) legacy migration-005 disposition and approved additive migration ID.
- After those choices, finalize exact PostgreSQL function signatures and principal mapping, then update apply/rollback/checksum/CI manifest as one reviewed release. Keep M001–M004 frozen and do not rerun unrelated accepted test suites.
- No implementation or external operation is authorized by this note.


# NEXT ACTION — Build the business-specific configuration mapping pack (2026-11-17)

- The next product-building task is no longer to request platform/API/role/migration decisions from each business owner. The business-facing input is the versioned questionnaire in `PHASE1_PHASE4_BUSINESS_INTAKE_QUESTIONNAIRE_AND_INTERNAL_DECISION_GOVERNANCE_FRAMEWORK_DRAFT_2026-11-17.md`.
- Build a question-to-field mapping matrix against the verified `Business_Profile` (29 headers), `Pilot_Business_Config` (20 headers), the current Data_Dictionary and current schema boundaries. Do not invent fields, add Sheet tabs, or change live metadata during that design pass.
- Separate each answer into: stored business fact, Config field, operator-only setup, platform-locked rule, or unsupported/blocked requirement. Mark missing values and the exact feature they block; do not substitute guessed timezone, currency, permissions, retention or provider settings.
- After the mapping pack is reviewed, prepare the per-business setup checklist: operator creates/connects the actual workbook/tabs using the resource picker, inspects real headers, maps fields with deny-by-default permissions, binds credentials securely, adds business rules and runs synthetic/no-send tests.
- Future external business-owner panel remains out of scope. Any future internal operator panel is optional and must not become a prerequisite for the questionnaire-led workflow.


# NEXT ACTION — Prepare bounded schema gap proposal, then operator sheet setup (2026-11-17)

- Questionnaire v1 and the question-to-field mapping matrix are complete as design drafts.
- Next design item: define the minimum versioned schema boundaries for currently unmapped business requirements (branch/business hours, supported languages, human escalation, post-purchase event/trigger/timing, messaging-purpose intent) without widening Business_Policies_JSON or treating requested channels/source operations as permissions.
- Do not add columns/tabs to the live workbook in that design pass.
- When the platform operator has selected/created the actual workbook, use the Google Sheets node resource picker to select the exact file and tabs, inspect all 29 Business_Profile and 20 Pilot_Business_Config headers plus the actual Data_Dictionary/Crosswalk definitions, then prepare an exact mapping and explicit permission review. Never guess a tab name or treat a mapping as access.
- After exact sheet mapping: configure business rules; bind sources/credentials through operator-only secure paths; run synthetic/no-send tests; activate only after internal release gates. No business-owner panel or external credentials are needed.


# NEXT ACTION — Complete schema gap and rules design before operator setup (2026-11-17)

- The questionnaire has both a canonical governance/framework document and a Persian respondent-facing copy. No external owner account or panel is needed.
- The question-to-Sheets matrix is complete for the known 20 Pilot_Business_Config fields. Business_Profile's exact 29 headers remain pending selection/inspection of the actual workbook at setup time.
- Next, define bounded schemas for branch schedules, supported language lists, human handoff/escalation, post-purchase event/trigger rules and message-purpose intent. Keep each separate from contact-window/frequency Business_Policies_JSON, channel/provider permissions and source authorization.
- Then prepare the operator setup runbook: actual workbook/tab selection with the Google Sheets resource picker, exact header/Data_Dictionary inspection, schema mapping, default-deny permissions, credential binding, rules, synthetic/no-send tests and internal release approval.


# NEXT ACTION — Finalize bounded input catalogues and validate V2 (2026-11-17)

- Current intake draft is BUSINESS_INTAKE_QUESTIONNAIRE_FA_V2_BOUNDED_2026-11-17.md; its validation contract is PHASE1_PHASE4_BOUNDED_BUSINESS_INTAKE_SCHEMA_AND_VALIDATION_RULES_DRAFT_2026-11-17.md. Do not use open-ended V1 for new businesses.
- Before publishing V2, internally configure the allowed language/domain/channel/interaction/event/role catalogues, supported timezone/currency lists, country/provider contact-time windows, and final platform-level weekly frequency caps.
- Prepare a synthetic V2 validation fixture covering unknown options, too-many selections, text overflow, numeric lower/upper bounds, invalid time intervals, prohibited removal of mandatory rules, Other-to-review-only behavior and correction history. Run only this new intake-specific suite; do not rerun unrelated accepted Phase 1/Phase 4 tests.
- Then finalize the bounded schema gaps (branch-specific schedules, language list, human handoff, post-purchase trigger types and purpose categories) and proceed to operator-led Sheet setup with the actual workbook/tab resource picker.
- No live questionnaire publication, Sheet/metadata change, source permission, provider activation or production send is authorized by this next-action note.


# NEXT ACTION — Validate simplified business intake V3 (2026-11-17)

- Current respondent-facing version: BUSINESS_INTAKE_QUESTIONNAIRE_FA_V3_SIMPLE_2026-11-17.md.
- Current validation/owner-confirmation contract: PHASE1_PHASE4_SIMPLE_BUSINESS_INTAKE_SCHEMA_AND_OWNER_CONFIRMATION_FLOW_DRAFT_2026-11-17.md.
- V2 and its 38-question validation matrix are superseded for new intake. Do not continue expanding the former respondent-facing language/channel/role/event/trigger catalogues; those are internal platform/operator concerns.
- First prepare a small synthetic V3 fixture for only the 10 questions: required text bounds; city/address and no-coverage-area handling; up to 10 locations; opening-hour bounds; up to 10 products/services; maximum 3 high-level capabilities; fixed Persian tone/length choices; 0/1/2 weekly outbound preference; and information-readiness states.
- Add synthetic tests for the two-stage approval path: intake received → validated → operator proposal → business factual/preference confirmation or correction → internal authorization/release gates. Confirm that respondent confirmation cannot set permissions, consent, provider eligibility or production release.
- Next, reconcile V3 against the real Business_Profile headers only after the operator selects the actual workbook and tab with the Google Sheets resource picker. Do not infer new fields, create tabs, edit live metadata or alter Crosswalk permissions during design.
- Preserve the operator-only setup model and default-deny source permissions. No live questionnaire publication, real business data collection, provider/SMS, DB, Sheet, workflow, Qdrant, Docker or runtime operation is authorized by this note.


# NEXT ACTION — Execute V3 synthetic acceptance cases in an isolated validator (2026-11-17)

- Test plan exists at PHASE1_PHASE4_BUSINESS_INTAKE_V3_SYNTHETIC_ACCEPTANCE_TEST_PLAN_DRAFT_2026-11-17.md with 30 cases; none has been executed yet.
- Next create a small isolated validator/fixture harness for the V3 contract only, using wholly synthetic inputs and no external services. Record each case's actual PASS/FAIL evidence and stop on any mismatch.
- Test the owner-confirmation boundary explicitly: confirming or correcting the proposed summary must never mutate permissions, consent, provider eligibility, sending authorization or release state.
- After the isolated contract tests, reconcile the V3 fact fields against the exact Business_Profile headers only when the operator selects the actual workbook/tab through the Google Sheets resource picker. Keep all existing Crosswalk permissions denied until separate field-level approval.
- Do not create a live questionnaire, access for a business owner, Sheet/DB schema, provider connection, real SMS test, workflow activation or production release as part of this next action.


# NEXT ACTION — Prepare V3 owner confirmation summary and conservative source mapping (2026-11-17)

- V3 intake validation passed 34/34 synthetic cases. Industry/business-type taxonomy is intentionally absent; do not add one.
- Next prepare the compact Persian owner-facing summary template generated after operator review. It should show only the respondent's facts, the simple preferences, proposed available capabilities, unresolved items and corrections. It must not expose internal roles, credentials, source paths, provider/template IDs, permissions or technical release controls.
- Then continue the conservative Q01–Q10 field mapping. For Business_Profile, inspect exact physical headers only after selecting the actual workbook and tab in the Google Sheets resource picker. Do not infer columns, create tabs, write rows or alter Crosswalk permission flags.
- Do not ask the business to choose roles, message/provider categories, event taxonomies, technical source fields or internal escalation rules. Do not add per-industry setup branches.
- All owner confirmation remains factual/preference confirmation only; internal permission, consent, provider and release gates remain independent.


# NEXT ACTION — Finalize V3 minimal field mapping against approved source structure (2026-11-17)

- Owner confirmation summary template is ready at BUSINESS_INTAKE_V3_OWNER_CONFIRMATION_SUMMARY_FA_TEMPLATE_DRAFT_2026-11-17.md.
- V3 now has no business-industry taxonomy. Preserve Q02's original self-description; do not assign operator categories, tags or per-industry workflow branches.
- 34/34 synthetic validation cases passed. Keep the acceptance matrix and test evidence; do not rerun unless the contract changes.
- Next inspect the actual Business_Profile and Pilot_Business_Config source headers only through the selected Google Sheets node resource picker, then create the smallest possible Q01–Q10 mapping. Do not invent columns, create tabs, read customer rows, write values, grant permissions or change live Crosswalk flags.
- After exact source mapping, identify only unavoidable schema gaps. Avoid designing category catalogues, role catalogues, event taxonomies or other specialist respondent inputs unless an actual implemented feature requires them.
- No live business questionnaire, form, owner panel, Sheet/DB write, n8n workflow change, provider/SMS action, activation or production release is authorized by this note.


# HISTORICAL / SUPERSEDED NEXT ACTION — V3 mandatory-field schema conflicts (2026-11-17)

1. The former DEC-20 optional/nullable proposal for Business_Category is superseded by DEC-23. Keep the field required and fill it with a concise, operator-approved open-text descriptor from Q02/Q05; no fixed taxonomy or fabricated default.
2. Prepare the controlled metadata/schema change proposal for DEC-21: Price_Currency_Unit becomes optional/nullable for the base Config; require it only when a price-dependent feature is enabled. Do not infer currency/unit.
3. Define the smallest approved representations for City/Address, Business_Description, Products_And_Services and Business_Hours_JSON. Existing headers with OPEN metadata must not be written before their contract is approved. Keep Q03 to the main city and primary address only. Candidate use of Approved_Facts_JSON is a single owner-confirmed text fact; do not request branch lists or create a service-area/geographic coverage question.
4. Refresh the Data_Dictionary and Crosswalk metadata through the correctly selected read-only source only after its execution trigger is available. The metadata workflow has no exposed trigger in its current definition; do not force execution or add an unnecessary trigger just for this check.
5. Keep all 148 Crosswalk permissions deny-by-default until exact field-level read/write and external-processing approvals exist. No source rows, customers, Qdrant, provider, SMS, activation or production release.


# NEXT ACTION — Validate flexible internal business interpretation (2026-11-17)

- DEC-22 replaces fixed industry taxonomy with an internal open-vocabulary operational interpretation based on Q02/Q05/Q06, not on name, city or industry stereotypes.
- The respondent-facing V3 questionnaire remains unchanged except for explaining that no category is selected by the owner. No fixed industry dropdown or per-industry branch should be added.
- The internal interpretation contract is PHASE1_PHASE4_INTERNAL_BUSINESS_INTERPRETATION_AND_BIAS_CONTROL_CONTRACT_DRAFT_2026-11-17.md.
- The V3 acceptance plan now contains 38 cases. Original 34 passed; execute only the four new cases V3-35…V3-38 in an isolated synthetic validator, and stop if any unsupported inference or category bias appears.
- Keep the full internal interpretation separate from the short public Business_Category descriptor. The descriptor is open-text, evidence-based and operator-approved; it is not an enum or feature switch. No category-based feature activation, prompt selection, pricing, permission, source binding, message or workflow changes.
- After those checks, continue the remaining Price_Currency_Unit compatibility issue through internal metadata design only. Business_Category is resolved by DEC-23 without changing its Required/Nullable metadata. Do not write source values or change live metadata until a controlled approval is complete.


# NEXT ACTION — Apply DEC-23 mapping and continue remaining Config schema review (2026-11-17)

- Use Q02/Q05 to prepare a concise, neutral, operator-approved open-text Business_Category value. Do not ask the business owner to choose it and do not use a fixed industry list.
- Preserve the raw Q02 description separately in the Intake record. Keep the richer evidence-based internal interpretation separate from the short PUBLIC Business_Category value.
- Only write Business_Category after evidence review. If Q02/Q05 do not support a factual descriptor, request one narrow clarification; do not invent a default.
- No external LLM receives Q02/Q05 unless exact field-level external-processing permission has been approved. The internal operator can define the text directly otherwise.
- DEC-23 resolves the Business_Category Required=True conflict without metadata mutation. The remaining mandatory-field blocker is Price_Currency_Unit, which V3 intentionally does not collect; keep price-dependent behavior blocked pending an internal schema/policy decision.
- Four new bias-control tests (V3-35…V3-38) remain pending; run them in an isolated synthetic validator before claiming the full 38-case suite passes.


# NEXT ACTION — Define exact source-side money-unit mapping (2026-11-17)

- DEC-24 is now the controlling rule: currency and source denomination are obtained from the operator-approved internal inventory/price master, not from the business owner.
- The questionnaire remains unchanged at 10 questions; Q10's price-list readiness is informational only. Do not add a currency question.
- First identify the exact internal inventory/price source and its actual fields for currency, denomination, amount scale and effective date. This must be a resource/header/schema inspection by operator; do not read customer records or live prices merely to guess the unit.
- Determine whether the inventory itself stores price and denomination or whether a separate price master is authoritative and reconciled with inventory.
- Define the serialization for Pilot_Business_Config.Price_Currency_Unit before writing; the bare string IRR is insufficient if the source can use Rial or Toman. Preserve source unit/version and historical meaning.
- Add a fail-closed rule for missing denomination, conflicting source systems, unknown permission and source unit changes. Any conflict blocks price quoting/transactions; a business owner can flag a discrepancy but cannot override the source-of-truth mapping.
- Execute the 14 synthetic cases in PHASE1_PHASE4_INVENTORY_PRICE_CURRENCY_UNIT_ACCEPTANCE_TEST_PLAN_DRAFT_2026-11-17.md only after an isolated validator exists. Current status is 0/14 executed.
- Separately execute V3-35…V3-38, which remain pending. Do not claim the 38-case V3 suite fully passed yet.
- No live inventory read, Sheets/DB write, new source binding, permission grant, provider, SMS, Qdrant, workflow activation, or production release is authorized by this note.

# NEXT ACTION — Complete DEC-24 metadata and adapter gates — 2026-11-18

- DEC-24 is now unambiguous: `Pilot_Business_Config.Price_Currency_Unit` is the config projection; the verified internal inventory/price master is the value authority; the controlled Config Engine/operator path updates the projection. The business owner does not supply currency or denomination.
- The legacy `Business_Config_Master` Crosswalk remains unchanged because it has no source field for Price_Currency_Unit. Do not fabricate a legacy mapping.
- The metadata correction draft supersedes the owner-supplied/manual recommendation. `Required=True` / `Nullable=False` stays; exact `Source_Of_Truth` and `Update_Method` values must be selected from the actual live Data_Dictionary vocabulary after a successful read.
- Do not apply metadata changes, write a profile, connect/read inventory, or alter source permissions while Sheets is failing or until the operator source evidence and downstream consumers are approved.
- The existing price guard is scalar-string based and cannot consume `money-unit/v1`. Next implementation sequence: (1) re-read actual metadata and exact allowed tokens when Google Sheets is reachable, (2) approve the source-verification record and money-unit serialization, (3) build an isolated profile adapter + deterministic formatter + profile-aware guard, (4) run synthetic Rial/Toman/conflict/stale tests through that adapter, and (5) only then prepare separate live-source and permission gates.
- Price/catalog intelligence remains outside the Phase 4 lifecycle follow-up workflow. All relevant workflows remain inactive; no provider send or activation is allowed by this design work.

# NEXT ACTION — Complete price-unit evidence adapter design — 2026-11-18

- Added the minimum operator verification evidence contract: Business_ID + Config_Version + source_binding_id + source field/schema version + matching profile/unit-definition version + effective dates + trusted verifier/time/evidence reference.
- No new currency-only table/registry is proposed for V1; reuse the approved source-binding and config-revision provenance mechanisms once their contracts are finalized.
- CE-01…CE-08 passed 8/8 in an isolated synthetic reference evaluator. Combined design checks: 48/48 (28 money-unit rules + 12 profile/guard compatibility + 8 verification-evidence checks). None is an end-to-end n8n, Google Sheets or live-inventory integration test.
- Next implementation work remains gated by a successful read of the live Data_Dictionary to resolve exact Source_Of_Truth / Update_Method tokens and by approved access to the actual inventory/price source. No more retries during the present Sheets DNS incident.

# NEXT ACTION — V3 intake design acceptance closed; resume metadata/source gates (2026-11-18)

- V3-35…V3-38 passed 4/4 in an isolated synthetic reference-rule check. Combined V3 design acceptance: 38/38 accepted (34 earlier passes + 4 new bias-control cases). This does not test a live form or deployed workflow.
- No further questionnaire category, role, provider, event or geography options need to be added. Keep respondent intake at 10 simple Persian questions; operator owns the technical configuration.
- Resume DEC-24 only when the read-only Data_Dictionary read succeeds: verify exact Source_Of_Truth / Update_Method tokens and row ID; then review inventory/price source binding and the profile-aware adapter. Do not apply metadata or connect to inventory before those gates.

# NEXT ACTION — Prepare one-time personal-device smoke test after provider registry gates (2026-11-18)

- Read-only Production preflight succeeded in `oKNd6uVsOgo0wkjB` / execution `5114`: credit endpoint and line endpoint both HTTP 200/API status 1; 10 credit units returned (unit/cost not established); one line returned (identity intentionally masked). Workflow remains inactive and GET-only.
- Both internal registries are empty: `Phase4_Outbound_Line_Registry=0`, `Phase4_Message_Template_Registry=0`. Therefore no sender line or template is currently eligible for Phase 4 dispatch.
- Follow the one-time authorization/delivery contract in `PHASE4_ONE_TIME_PERSONAL_DEVICE_SMOKE_TEST_AUTHORIZATION_AND_DELIVERY_CONTRACT_DRAFT_2026-11-18.md`.
- Next safe tasks: (1) establish the exact returned Production line identity and provider-method eligibility using provider/account evidence, then register only after operator verification; (2) establish one approved test content/template and method; (3) confirm the actual one-message cost/cap; (4) prove the atomic one-time Attempt reservation; (5) only then request the exact personal recipient and show the exact message preview for one-turn approval.
- Do not read inbound SMS, do not populate registries by guess, do not add a test recipient without explicit owner permission, do not enable either POST node, do not change manual_send_authorized, do not retry an ambiguous provider outcome, and do not send until every gate passes.
- Synthetic one-time gate checks OT 28/28 + outcome/delivery checks 8/8 = 36/36 reference decisions passed; no deployed dispatch or DB atomicity proof exists.

# NEXT ACTION — Prove single-use atomic reservation before one-time SMS (2026-11-18)

- Static Sender Adapter review: `claim_verified`, `dispatch_authorized` and `attempt_persisted` are trusted input booleans, not an atomic reservation implementation.
- Static hard lock unconditionally sets `manual_send_authorized=false`; the send IF gate requires true. Leave this hard lock untouched until a separate owner-approved guarded-dispatch implementation is reviewed.
- Existing parent Attempt conditional update/readback demonstrates fail-closed no-send finalization, not two-worker atomicity or unique idempotency.
- Required next proof: two concurrent executions race the same Authorization_ID/idempotency key; exactly one may reserve and create the durable Attempt, all others must stop before provider I/O. Test replay, timeout-unknown/no-retry, and exact binding to recipient/message/line/template/method/environment.
- Do not replace this with non-atomic read-then-insert in a Data Table. Reuse an existing atomic DB capability only after proving its behavior. Current registry rows remain zero and no real SMS is eligible.

# NEXT ACTION — canonical Outbox race tests and separate operator test capability (2026-11-19)

- The canonical shared Outbox source review passed 15/15 structural assertions. Do not repeat this static scan unless Migration 001/002 changes.
- Next DB acceptance, only after the platform-owner package and disposable-DB gates: run OBR-01…OBR-06 from section 16 of PHASE4_ONE_TIME_PERSONAL_DEVICE_SMOKE_TEST_AUTHORIZATION_AND_DELIVERY_CONTRACT_DRAFT_2026-11-18.md on a disposable PostgreSQL 17 target. OBR-01 must use two synchronized DB sessions; sequential SQL smoke calls are insufficient.
- Do not run these against live crm_state, and do not call SMS.ir from DB tests.
- The normal customer Outbox must not be used for the owner's personal test: its intent API deliberately requires a Guard-approved response result and derives body/destination from a real conversation. Do not fabricate a customer, message, Guard result or bypass that boundary.
- Any one-time operator SMS requires a separately approved platform-administration capability with exact preview, recipient ownership, one-use reservation and audit. No role, API, table, workflow or credential is approved/created yet.
- Existing SMS.ir state remains: Production GET preflight passed previously; internal outbound line/template registries remain empty; Sender POST nodes disabled; manual_send_authorized=false; no SMS sent.

# NEXT ACTION — resolve method-specific SMS.ir route evidence before personal test (2026-11-19)

- Use PHASE4_SMSIR_METHOD_AWARE_REQUEST_RESPONSE_CONTRACT_DRAFT_2026-11-19.md as the current adapter contract. Verify has no numeric lineNumber request field; Bulk does.
- First inspect the authenticated SMS.ir panel for the exact account's available Fast Send templates and the provider-approved service-route/content-purpose scope. Confirm whether the selected personal test content is eligible under the account plan and service-line approval.
- If Verify is eligible, obtain the exact provider template ID and parameter keys; do not invent or change placeholders.
- If Verify is not eligible but Bulk is allowed, use only the exact enabled numeric line from GET /line with matching line-registry/purpose evidence and a one-recipient cap.
- Do not assume the raw credit value 10 is a number of messages or monetary balance; confirm its unit and one-message cost from the account panel/provider.
- Keep both registry tables empty until real provider/account evidence is verified. No automatic method fallback.
- No phone number or final message preview is needed yet. First settle the account/method/template/route evidence; only then request the exact personal destination and show the final preview for a one-time explicit approval.
- Existing POST nodes remain disabled and manual_send_authorized=false; no send is authorized.

# NEXT ACTION — settle SMS.ir method and owner-device authorization separately (2026-11-19)

- Use the method-aware SMS.ir contract: Verify requires exact template + service-route/content-purpose evidence; Bulk requires an explicit verified numeric line and one recipient.
- Use a platform-owner one-time test authorization for the operator's own phone; never create or reuse a customer Phase4_Contact_Permissions row for this self-test.
- First settle panel template/account-plan/service-route or Bulk line eligibility and credit/cost semantics. No number or exact message preview is needed until the route is evidenced.
- Keep automatic method fallback disabled. Do not use the legacy URL/query-credential endpoint.
- The additional owner-test policy checks passed 4/4; method-aware request/response checks passed 22/22. No live send or n8n integration was performed.

# NEXT ACTION — fix report Poller timestamp and execution-history PII gates (2026-11-19)

- Before any live SMS.ir report GET, address the raw-response PII risk: the Poller currently saves manual execution data, and the raw report HTTP node exposes Mobile + MessageText before the normalizer strips them. Disable manual execution data saving for live Poller runs or validate an exact deployed-version redaction policy that demonstrably covers the raw HTTP node output and child execution. Keep synthetic fixture tests only.
- Correct timestamp semantics in both Poller and parent Receipt Reconciler: missing nullable DeliveryDateTime must remain null/blank in Provider_Event_At; do not substitute poll time. Receipt_Received_At is the observation time. Queue Delivered_At must stay blank if the provider did not supply delivery time.
- Clarify `delivery_confirmed` as provider-reported delivery; a separate operator confirmation is required to claim handset display.
- Run synthetic cases for State 1 with/without timestamp, states 2–7 with null timestamp, State 8, null/invalid state, Message_ID mismatch, invalid HTTP/API status and redaction of Mobile/MessageText from persisted execution data.
- Only after static changes and synthetic tests pass may the report lock/release packet be reviewed. Do not call live report GET, enable GET nodes, change hard lock or activate workflows now.

# NEXT ACTION — isolate live report GET from saved manual executions (2026-11-19)

- Do not use the existing saved manual test path for live SMS.ir report GET while Poller `saveManualExecutions=true`.
- n8n data redaction hides execution payloads in the UI/API but does not remove/encrypt the underlying DB data. Treat it as visibility defense-in-depth only, not at-rest minimization.
- Before any report GET, either disable manual execution data saving on the live-capable Poller path or separate the live GET into a restricted production-only subworkflow, with success/error execution data not saved. Keep synthetic/manual harness free of provider I/O and real PII.
- Verify child and caller execution persistence separately; sanitized subworkflow return does not prove raw HTTP output was not stored in the child run.
- Then fix timestamp semantics in Poller + Reconciler: no Date.now fallback into Provider_Event_At; Receipt_Received_At remains observation time; Delivered_At stays blank without provider DeliveryDateTime.
- Keep both report GET nodes disabled and the hard authorization lock false until the privacy, timestamp and receipt-correlation synthetic tests pass.

# NEXT ACTION — fix report PII/timestamp, then preserve method-aware route guard (2026-11-19)

- Poller Verify/Bulk route validator passed 6/6 local synthetic cases: Verify uses template + service-route identity with no numeric line; Bulk requires exact numeric line. Do not repeat this test unless validator code changes.
- Remaining blockers before any live report GET: (1) ensure no saved manual execution contains raw Mobile/MessageText; execution redaction hides data from the viewer but leaves DB storage intact, so use a no-manual-save/production-only live-report path, and (2) preserve nullable provider DeliveryDateTime as blank rather than substituting poll time.
- Then run only the added synthetic regressions: no timestamp for State 1 must leave Delivered_At blank; States 2–7 with no timestamp must preserve status with blank Provider_Event_At; State 8/null must not reconcile; PII secret marker must not appear in stored execution data.
- No live report GET, workflow change, GET enablement, hard-lock change or activation is authorized at this stage.

# NEXT ACTION — implement and test the minimal receipt timestamp patch (2026-11-19)

- Confirm exact latest owner/agent execution rules before any live workflow edit; no execution should be inferred from documentation.
- The patch is limited to three locations:
  1. Poller `Build SMS.ir Authenticated Receipt Request`: preserve missing/invalid provider DeliveryDateTime as null; never use poll time.
  2. Receipt Reconciler `Normalize and Validate Provider Delivery Receipt`: allow null Provider_Event_At only for fully authenticated SMS.ir report-lookup mode; preserve signed callback requirements; remove the Date.now fallback in the safe receipt object.
  3. Receipt Reconciler `Update Attempt From Verified Receipt`: remove `Request_Finished_At` from the update mapping; retain `Receipt_Reconciled_At`.
- Queue update already writes blank Delivered_At when Provider_Event_At is absent; keep this behavior.
- Keep manual Poller branch synthetic-only; non-synthetic manual branch must remain blocked. Live report GET only through the restricted production caller after exact accepted Attempt/Message_ID.
- Preserve Poller/Sender Adapter settings: production success/error execution data not saved; execution progress false. Do not rely on Enterprise-only Redaction.
- Then run only the synthetic Poller/Receipt Reconciler integration cases: null/valid/invalid/future DeliveryDateTime, State 1–8/null, Message_ID mismatch, both HTTP/API failure paths, signed callback event-time requirement, queue Delivered_At, Request_Finished_At preservation, and synthetic cleanup.
- Do not enable GET/POST nodes, change hard locks, read a live report or send SMS during this patch.

# NEXT ACTION — timestamp semantics patch specification and synthetic integration (2026-11-19)

- Recheck showed Poller's manual trigger is synthetic-only; the live report GET path is behind report_lookup_authorized=false, and Sender Adapter is the only caller but its send hard-lock and POST disablements prevent reaching the Poller call. The earlier current-manual PII exposure claim is superseded. Do not change saveManualExecutions solely on that false-positive path.
- Retain release safeguard before opening any lock: caller/child production success+error execution saving must remain none, progress saving false; no raw console or error echo; manual test branch remains synthetic-only. n8n redaction is Enterprise-only and visibility-level, not at-rest deletion.
- Active fix: Poller Build SMS.ir Authenticated Receipt Request must preserve provider_event_at=null when provider DeliveryDateTime is absent; include timestamp status in attestation. Parent Reconciler must allow null only for authenticated report lookup with status=absent, preserve null, and remove all Date.now fallback. Other receipt sources still require their provider event timestamp.
- Ensure Receipt_Received_At is always platform observation time; Queue Delivered_At is blank unless a valid provider event timestamp exists.
- TS-01…TS-23 passed 23/23 in isolated reference evaluation. Next test is a synthetic Poller→Reconciler integration with injected timestamp-present, timestamp-absent and invalid-timestamp fixtures plus cleanup count zero. Do not edit workflows or activate report GET until the platform-owner release packet authorizes physical changes.

# NEXT ACTION — latest consolidated receipt patch (2026-11-19)

This section supersedes earlier NEXT_ACTION entries that described a three-location patch or said Queue Delivered_At already writes an empty string for a missing provider timestamp.

The exact four-node patch is:
1. Poller `Build SMS.ir Authenticated Receipt Request`: provider event timestamp is the valid provider timestamp or null; Receipt_Received_At is platform observation time.
2. Receipt Reconciler `Normalize and Validate Provider Delivery Receipt`: exclude provider_event_at from unconditional nonempty fields; allow null only for a fully matched authenticated_report_lookup; keep it mandatory for signed callback/synthetic signed fixture; remove Date.now fallback from normalized safe object.
3. Receipt Reconciler `Update Queue From Verified Receipt`: change Delivered_At mapping to write provider_event_at only when normalized_status is delivered AND provider_event_at is non-empty/valid; otherwise write empty string. Current mapping returns actual null for delivered + missing timestamp.
4. Receipt Reconciler `Update Attempt From Verified Receipt`: remove Request_Finished_At from mapping; retain separate Receipt_Reconciled_At.

Reference checks: TS 25/25 + AF 4/4 + QF 4/4 = **33/33**. They verify intended patch behavior only; no n8n node was changed or run. Keep all GET/POST nodes and hard locks unchanged, and do not fetch a live report or send SMS. The refined static privacy-path assessment is: manual Poller path synthetic-only; live GET behind production child-call and current hard locks; production execution save success/error none + progress false; Enterprise-only Redaction is not a required dependency.

# NEXT ACTION — apply two timestamp corrections under approved Phase 4 release gate (2026-11-19)

- Two active mapping defects are now proven by read-only code review:
  1. Poller and Receipt Reconciler substitute poll/processing time for a missing nullable SMS.ir DeliveryDateTime. Fix: null Provider_Event_At for authenticated report lookup when timestamp is absent; Receipt_Received_At remains observation time; Delivered_At remains blank.
  2. Receipt Reconciler overwrites Attempt Request_Finished_At (originally set and verified by Sender Adapter as send-request completion) with Receipt_Received_At. Fix: remove Request_Finished_At from the receipt update; retain existing Receipt_Reconciled_At for reconciliation.
- Manual PII exposure finding was narrowed: manual Poller branch is synthetic-only; live GET path is hard-locked; no current manual route reaches provider report GET. Keep production no-save settings and prevent future manual live GET before releasing the lock.
- Synthetic reference checks: TS-01…TS-23 23/23 + AT-01…AT-06 6/6 = 29/29. Not deployed integration evidence.
- Next physical step only after platform-owner release gate: apply these two small node-level corrections; run synthetic Poller→Reconciler tests for timestamp present/absent/invalid and verify Request_Finished_At preserved; confirm cleanup count zero. Do not enable provider GET, change report lock or activate workflows.


# NEXT ACTION — move toward first controlled pilot SMS after receipt timestamp patch (2026-11-19)

- Completed: five operational node corrections and one test-verifier adjustment for the SMS.ir receipt timestamp path. Focused acceptance is 14/14 (11 local + 3 n8n synthetic integration cases). See CURRENT_STATE latest addendum and the SMS.ir report audit sections 15–16.
- Do not rerun the 14 timestamp checks unless the relevant code changes.
- Remaining work for a first real one-recipient test is separate from this patch:
  1. Confirm which real SMS.ir method is eligible for the account (Verify vs Bulk) using the actual approved sender/line and provider rules; synthetic registration is not proof.
  2. Complete internal registry approval for the exact sender identity/line, plan and message purpose; confirm the approved template and parameters if Verify is used.
  3. Confirm the one-time owner test destination, exact message preview and cost/credit meaning; no customer consent record may be fabricated for an owner test.
  4. Keep Sender Adapter manual_send_authorized=false and both POST nodes disabled until the exact one-message release gate is explicitly approved.
- The timestamp patch does not itself authorize or enable sending. Both Poller and Reconciler remain inactive; live GET and POST nodes remain disabled; no SMS has been sent.


# NEXT ACTION — first controlled owner SMS, minimum remaining gates (2026-11-19)

Do not repeat the completed timestamp suite (14/14). The next work is provider/account readiness, not more synthetic timestamp tests.

1. Verify the actual Production sender-line eligibility for the intended message purpose and whether the current plan permits one-recipient Bulk sending. The previously returned line identifier and credit value are not sufficient proof.
2. Check whether an approved Verify template exists. If it does, inspect its template ID, approval state, exact parameter names, sender identity and plan eligibility. If no eligible Bulk route and no eligible Verify template exists, stop and identify the exact SMS.ir plan/line/template change needed; do not guess.
3. Prepare an owner-only one-time test envelope: exact masked destination in preview, exact message text or template+parameters, route/method, provider cost returned by the provider on send, and explicit authorization for one attempt. Keep it outside customer consent/queue records.
4. Only after exact preview approval may one provider POST be enabled/executed. No bulk fan-out, no automatic retry; on timeout/ambiguous provider result set status unknown and do not resend.
5. After the provider returns a message ID, retrieve only that message's report under a separate exact report-read authorization and reconcile the receipt using the now-patched timestamp logic.

Current proof: Production credit GET succeeded (HTTP/API 200/1; raw data=10, meaning unconfirmed); Production lines GET succeeded (HTTP/API 200/1; one numeric sender line, masked); internal outbound-line registry=0 rows; internal template registry=0 rows. Template inventory is not yet checked. Sender Adapter remains locked, POST nodes disabled, and no real SMS has been sent.


# NEXT ACTION ADDENDUM — after successful owner SMS delivery (2026-11-20)

The first owner-device Production SMS test is complete and must not be repeated. Do not repeat the old timestamp suite (14/14), the owner acceptance suite (8/8), or any other prior suite unless relevant code changes.

## Continue from the correct next gate: service messaging, not basic connectivity
1. Keep owner dispatch workflow `dqoE4XvE0qhaRYzi` inactive and its Production POST disabled; keep the customer Sender Adapter `zYwfMU6WC4HgqDc2` static hard lock and both POST nodes disabled.
2. Establish with SMS.ir whether the existing Advertising line can be approved/converted/activated for transactional/service lifecycle messages, including delivery to recipients who blocked promotional messages. Obtain exact provider instructions, evidence required, and whether a separate service line or approved Verify template is required. Do not infer this from the delivered owner message.
3. The account's `GET /v1/templates` previously returned zero templates. If SMS.ir confirms Verify is the route for the intended service reminders, create/approve only the actual non-promotional templates needed and verify their provider template IDs, sender identity, parameter names, version and plan eligibility before registry insertion. Do not use Verify as a bypass for message-purpose restrictions.
4. Define content classes separately: (a) transactional/essential post-purchase state, (b) customer-requested service reminders, (c) marketing/offer/cross-sell. Provider approval and recipient permission are required for each applicable class; never send marketing via a service-line route.
5. Reconcile regulator/provider unsubscribe requirements with the already-finalized internal inbound commands `شروع` and `توقف`. The regulatory reference says service informational SMS includes `لغو ۱۱` and 11/12 handling. Do not change the existing commands silently; design compatibility/aliases only after the provider and business owner policy is settled. Keep fail-closed suppression for unknown, revoked, expired or pending permissions.
6. Keep `Phase4_Outbound_Line_Registry`, `Phase4_Message_Template_Registry` empty until each provider gate has real evidence and a source record. Do not create synthetic approvals in production registries.
7. After those gates are verified, update the provider registration/line resolver and sender tests, run only the new/affected synthetic cases, and prove two things separately: permitted transactional sends and blocked marketing/blacklist cases. No live customer send during these steps.

Current proven capability: one Production Bulk message was delivered to the owner's handset. Current unproven capability: compliant service delivery to opt-out/advertising-blocked customer numbers. Therefore production customer dispatch remains **BLOCKED**.


Detailed gate specification is now documented in `PHASE4_SERVICE_MESSAGE_ROUTE_POLICY_2026-11-20.md`. Use it as the working checklist for the next Phase 4 implementation pass; no old test suite should be repeated without a relevant code change.


# NEXT ACTION ADDENDUM — implement and verify exact message-purpose scope (2026-11-20)

Completed without a real send:
- Persisted the exact message class on operational Attempts.
- Added strict parsing of the sender registry's versioned `Message_Policy_Scope_JSON`.
- Confirmed 12/12 contract cases, a positive class-scope Resolver integration and a negative out-of-scope marketing-class rejection. All synthetic rows were cleaned to zero.

Next:
1. Obtain SMS.ir confirmation/evidence for whether the advertising line can be used for service/transactional reminders, including reachability for advertising-blocked recipients; otherwise identify the actual eligible service line/route.
2. Keep method eligibility, message-purpose scope and recipient reachability as separate gates. Do not mark `Recipient_Eligibility_Scope_JSON` verified until provider evidence specifies supported recipient classes.
3. Confirm provider/account tariff and segment debit for customer routes; the owner-test cost waiver does not apply to customers.
4. Resolve provider/operator `لغو ۱۱` and 11/12 requirements alongside—not by silently replacing—the finalized CRM inbound commands `شروع` and `توقف`.
5. Only after real provider evidence exists, create the first sourced/expiring sender-registry record and exact approved message templates. Then test only the new/affected service-vs-marketing and recipient-class cases.
6. Keep all customer POSTs, automated send routes and workflows disabled until all gates pass.

Do not repeat the 12-case matrix, positive resolver test, or negative scope test unless the relevant code changes. Owner-device connectivity is already PASS and must not be retested.


# NEXT ACTION ADDENDUM — per-recipient Bulk outcome handling completed (2026-11-20)

Completed:
- Persisted `Provider_Submission_Status` on operational Attempts.
- Implemented distinct mappings for positive ID, `0`/API115 blacklist, `null` invalid-or-oversize, explicit provider errors, and ambiguous results.
- Confirmed the actual normalizer with synthetic execution 5273: **6/6 PASS**. No provider call, DB write, retry or real send.
- Existing accepted route still requires a verified Attempt readback and a positive message ID before it may enter the locked receipt-poll gate.

Next:
1. Obtain SMS.ir/provider confirmation of service-line and ad-blocked-recipient eligibility; do not bypass a blacklist result by changing line or route.
2. Confirm the exact service/transactional route and approved content classes; a generic Bulk method success is not proof of service-message permission.
3. Resolve provider/operator 11/12 unsubscribe handling with internal `شروع`/`توقف` semantics, keeping fail-closed permission checks.
4. After verified provider evidence, update only the registry/specific sender test contracts affected by the evidence. Keep all customer POSTs and workflows locked until all gates pass.

Do not repeat execution 5273 or the 12-case scope matrix unless relevant code changes. Owner-device connectivity is already complete.


# NEXT ACTION ADDENDUM — per-recipient result and persistence tests complete (2026-11-20)

Completed:
- Per-recipient SMS.ir Bulk status mapping (6/6 PASS, execution 5273).
- Real Attempt update-node persistence and exact readback (1/1 PASS, execution 5279).
- Synthetic cleanup verified and `Phase4_Message_Attempts` returned to 0 rows.

Next work remains on provider-evidenced service-line eligibility and recipient reachability for advertising-blocked numbers, plus plan/cost and operator/provider opt-out requirements. Do not activate customer sends or route around a blacklist response. No need to rerun 5273 or 5279 unless their relevant code changes.


# NEXT ACTION ADDENDUM — after 11-case provider response classifier (2026-11-20)

Completed:
- Exact one-recipient and method-specific Bulk/Verify response handling.
- Known blacklist / invalid-or-oversize outcomes separated from ambiguous provider submission.
- 11/11 synthetic cases passed on the actual response normalizer (execution 5280); acceptance stored separately.
- Manual execution data retention disabled on the Sender Adapter; all current synthetic fixtures cleaned; operational Attempts remain 0.

Do not repeat execution 5280, the 12-case Message_Class/sender scope suite, the 14-case timestamp suite, the receipt tests, or the prior sender contract suite unless relevant code changes.

Next priority remains provider/account evidence:
1. Confirm whether the existing Advertising line can be authorized as a service/transactional line and what exact steps/plan are required.
2. Confirm service-route delivery to recipients who blocked promotional SMS; a Bulk success or owner handset test is not proof.
3. Confirm which approved route applies to each service-message class (including whether a provider-approved Verify template is required/available).
4. Settle 11/12 service opt-out compatibility with the finalized CRM `شروع`/`توقف` commands.
5. Only after written/provider-panel evidence, populate the real provider/template registries and extend tests for service vs. marketing and ordinary vs. advertising-blocked recipients.

Keep every customer POST and Phase 4 customer dispatch path locked until those provider and consent gates are proven.


# NEXT ACTION ADDENDUM — inbound processor and resolver acceptance complete (2026-11-20)

Completed:
- Inbound command contract matrix: **31/31 PASS**.
- Actual inbound processor integration: **10/10 PASS** (execution 5343); all synthetic receipts finalized and claims cleared.
- Actual sender/consent Resolver integration: **19/19 PASS** (execution 5441), including exact signed BIGINT max preservation and max+1 rejection.
- Both acceptance harnesses now clean their exact synthetic fixtures and verify zero leftovers. No provider API calls, live SMS retrieval, real customer data, or real sends occurred.
- Resolver, processor, atomic claim, intake, Sender Adapter, Owner sender, Main Phase 4 and acceptance harnesses were rechecked inactive; destructive inbound GET and all outbound POST nodes remain disabled. No-save settings restored.
- Full evidence: PHASE4_INBOUND_PROCESSOR_AND_RESOLVER_HARDENING_2026-11-20.md.

Next priorities:
1. Obtain SMS.ir/account evidence for service-line eligibility and delivery to recipients who blocked promotional SMS; an Advertising line activation and owner handset delivery are not proof.
2. Confirm provider/operator requirements for service-message suffix لغو ۱۱ and 11/12 handling. Keep these separate from the finalized internal CRM commands شروع and توقف.
3. Design durable, privacy-preserving suppression for an unknown sender's STOP. Current Resolver classification is stop_unmatched_sender_suppression with no customer mutation; it does not persist a global suppression key. Add an acceptance test proving a later-created/imported contact remains blocked from dispatch.
4. After written/provider evidence, update only affected sender/template registries and the relevant route/recipient-class acceptance cases. Do not use an alternate route to bypass a blacklist response.
5. Keep all customer POSTs, customer workflows and automatic lifecycle dispatch disabled until provider, consent, recipient, template, tariff and opt-out gates are evidenced.

Do not repeat the 31-case command matrix, 10-case processor integration, 19-case resolver integration, or Owner handset delivery unless relevant logic changes or the user explicitly authorizes a new test. No further owner-device retest is needed.


# NEXT ACTION ADDENDUM — latest public compliance evidence (2026-11-20)

- The latest located regulator-attributed notice states prior subscriber permission is required for bulk advertising, informational and value-added SMS; service-information messages must end with `لغو ۱۱`, with 11 stop and 12 re-subscribe. Do not silently replace internal CRM `شروع` / `توقف`; obtain SMS.ir/operator confirmation for this account's exact handling.
- SMS.ir's April 8, 2026 public-relations statement about promotional sending resuming from active business lines is historical and does not approve the account's Advertising line as a service route. The public API reference remains explicitly unofficial; the account's previously observed Verify template inventory remains empty.
- Next provider step is still written/account-specific evidence for sender-line purpose, promotional-block recipient reachability, templates/content class and tariff. Do not create live registry approvals from public statements alone.
- Continue technical work on durable privacy-preserving suppression for unknown-sender STOP; the current resolver correctly classifies the command but deliberately performs no customer mutation when sender mapping is absent. A future contact import must consult such a durable suppression record before any send.
- Updated analysis: `PHASE4_SERVICE_MESSAGE_ROUTE_POLICY_2026-11-20.md`.


# NEXT ACTION ADDENDUM — unknown-sender suppression key provisioning (2026-11-20)

- A read-only check confirmed PostgreSQL 17.1, role `crm_app`, no pgcrypto extension and no usable HMAC function. Temporary inspection nodes were removed. No schema/role/extension/secret changes were made.
- Durable unknown-sender STOP suppression must wait for a protected HMAC key delivery path to n8n. Do not substitute unkeyed SHA/MD5 or persist raw mobile numbers.
- Use `PHASE4_INBOUND_UNKNOWN_SENDER_SUPPRESSION_DESIGN_2026-11-20.md` as the design contract. Once a secure key source is available, implement the versioned HMAC suppression registry and test a later contact import against a prior unknown-sender STOP/11.
- In parallel, provider/account evidence remains outstanding for service-line class and advertising-blocked-recipient reachability, template/content purpose, tariff, prior permission and external `لغو ۱۱` / 11/12 handling.
- Keep all customer POST nodes and lifecycle dispatch paths disabled. Do not rerun the completed 31/10/19 inbound suites unless the relevant logic changes.


# NEXT ACTION ADDENDUM — after WAL-consistent SQLite backup and isolated restore (2026-11-23)

Recovery gate completed; do not repeat the backup, restore extraction, row-count, archive hash or synthetic CBC/GCM round-trip checks unless the underlying archive/source changes.

1. Continue with the already-planned Crypto v2 HMAC runtime acceptance using the inactive synthetic harness `wnHmGQaXwn0Y2Lwp` and a disposable synthetic-only Crypto credential. Do not bind a production key or use a real recipient/customer value. Keep manual/success/error/progress execution-data retention disabled; after acceptance, remove the disposable credential, verify the harness remains inactive and publish only PASS/FAIL metadata.
2. If HMAC runtime passes, retain the result as test evidence only. Do not apply Inbox/Ledger DDL, change PostgreSQL roles/grants, integrate live HMAC, or enable any send path until the owner explicitly decides key custody, retention, rotation, deletion and recovery policy.
3. Continue provider/account evidence work independently: service-line purpose approval, blocked-recipient reachability, approved templates/content classes, tariff/cost, prior permission, and external لغو ۱۱ / 11/12 compatibility. No customer POST or automated dispatch.
4. Preserve the two-track layout: operational `n8n_core` on SQLite and the separate Phase 1 `n8n_pg_stage` lane. No migration/cutover. Do not boot the extracted restore copy because it could start workflows; use it only as an isolated file/database restore artifact unless a separately isolated no-send boot plan is approved.
5. Do not repeat previously passed Phase 4 suites. Run only tests directly affected by new HMAC implementation or provider evidence.


# NEXT ACTION ADDENDUM — create the disposable Crypto test credential via n8n UI (2026-11-23)

The HMAC harness is ready but blocked only because no Crypto credential exists and the connected credential-management tool has no create/delete endpoint.

Owner action required:
1. Open the operational n8n UI at `http://127.0.0.1:5678` on the host (or its already-configured private Tailscale editor URL).
2. Go to **Credentials → Add credential → Crypto**.
3. Save it in the same personal project as workflow `wnHmGQaXwn0Y2Lwp`, named exactly `Phase4 HMAC Synthetic Test Only`.
4. Fill **only** `Hmac Secret` with the public synthetic test fixture `PHASE4-SYNTHETIC-HMAC-TEST-ONLY-KEY-2026-11-21`. Leave Private Key, Encryption Passphrase, Encryption Public Key and Encryption Private Key empty. This fixture must never be reused for production.

Then tell the assistant the credential was created. It will:
- confirm only the new synthetic credential exists;
- bind it to the existing Crypto node without changing its HMAC input/output contract;
- execute the inactive manual harness once (two synthetic vectors only);
- verify only sanitized PASS/FAIL metadata and no retained execution payloads;
- remove the credential binding and verify the harness remains inactive.

Finally, delete the disposable credential in the n8n UI and confirm its removal; no real credential or production key is involved.

After the HMAC runtime result, stop at owner policy gates for production HMAC key custody, versioning, retention, rotation and deletion. Do not apply Inbox/Ledger DDL, alter roles/grants, activate workflows, or enable provider/customer dispatch.
