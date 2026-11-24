# Phase 4 — Suppression ledger lifecycle static gap review — 2026-11-23

**Classification:** DOCS-ONLY / STATIC DESIGN REVIEW  
**Status:** Findings recorded; no schema, workflow, credential, role, key, or retention policy changed.  
**Scope:** unmatched internal STOP suppression ledger and its inbound / Primary / JIT contracts.

## 1. Reviewed canonical artifacts

- `PHASE4_DUAL_SUPPRESSION_GATE_CONTRACT_AND_ACCEPTANCE_2026-11-21.md`
- `PHASE4_UNMATCHED_STOP_PRIVACY_SAFE_SUPPRESSION_DESIGN_DRAFT_2026-11-20.md`
- `database/schemas/2026-11-21_phase4_inbound_suppression_ledger_draft.sql`
- `database/migrations/2026-11-21_phase4_inbox_hmac_token_columns_draft.sql`
- `tests/phase4_hmac_key_version_continuity_reference_model_v1.js`
- `.github/workflows/phase4-hmac-key-version-continuity-reference-model.yml`
- Existing Issue #7 Phase 4 evidence comments 7108763559 and 7108940330.

## 2. Reused evidence — do not rerun without a changed dependency

- HMAC key-version continuity reference model: GitHub Actions run **44899789715**, job **136833077034**, success; **11/11 scenarios, 26/26 assertions**. Its evidence class is `PASS_SYNTHETIC_REFERENCE_MODEL_ONLY`; it uses Node's built-in crypto, public synthetic keys and non-routable recipient strings. It does not invoke n8n Crypto v2, real credentials, PostgreSQL or provider services.
- Dual suppression pure-logic matrix: **21/21** earlier static-model outcomes passed. Its seven installation-scope additions BS-01..BS-07 were a separate later acceptance requirement and were covered by the subsequent 39/39 canonicalizer + business-scope harness, not by the 21-case model.
- The newer n8n_core Online Backup API archive and offline restore were revalidated in the current turn; do not repeat backup/restore work absent a changed dependency.
- Live n8n Crypto v2 HMAC node configuration validates against the current node schema. The inactive HMAC harness remains uncredentialed; `list_credentials(type=crypto)` returned zero.

## 3. Findings

### F1 — Retention deadline is correctly separated from STOP effectiveness, but lifecycle enforcement is incomplete

The contract correctly states that `retain_until` is a data-retention / purge deadline, not an opt-in or STOP expiry. An active matching STOP remains blocking even when the deadline has passed; an overdue active row must return blocked/unavailable, never clear. The key-version continuity reference model already covers one such case (KV-09).

The ledger DDL correctly has a nullable `retain_until` and comments that it must not drive send clearance. Its upsert example is explicitly incomplete: it does not refresh `retain_until`; the final operation must derive the value atomically from an approved active retention policy or fail closed.

**Gap:** the DDL draft does not yet identify the retention policy record/version that supplied a row's deadline, nor define the transaction/locking/readback proof for obtaining and refreshing it. The policy source and duration are intentionally unapproved; no period or clock start is inferred here.

### F2 — Status transitions are specified in prose but not auditable in the proposed physical schema

The contract says `expired` or `superseded` must only be set through a separately approved lifecycle operation with authenticated actor, explicit evidence, idempotency and retention/hold checks. It also says generic upsert must not change lifecycle state.

The proposed ledger table currently stores `status` (`active | expired | superseded`), effective time, retention deadline, and first/last provider event provenance. It does not provide a separate durable lifecycle record or explicit transition evidence fields for:
- lifecycle operation/idempotency identifier;
- authenticated actor identity and actor class;
- transition reason and evidence reference;
- previous and resulting status;
- the retention policy identifier/version and the hold check used;
- the effective transition timestamp distinct from ingestion/update time.

**Gap:** the SQL draft alone cannot demonstrate that a row moved from active to expired/superseded through the authorized lifecycle path. Provider receive provenance (first/last receive IDs and opaque line references) is not a substitute for actor/evidence provenance for an administrative or consent-driven state transition.

This review does not prescribe a particular table shape. A separate append-only lifecycle audit relation or another equivalently durable, access-controlled audit mechanism must be designed and reviewed before the status values can safely affect outbound clearance.

### F3 — The meaning of `expired` needs an explicit non-time-based definition

The contract says a past `retain_until` never expires STOP. The table's status enum nevertheless includes `expired`.

**Gap:** without a precise definition, implementers could mistake `expired` for "retention deadline elapsed". The canonical contract should state that any non-active status is the result of an authorized lifecycle transition with evidence, and is never inferred from a timestamp alone. The exact release/reactivation semantics remain an owner policy decision.

### F4 — START / opt-in does not yet have an implementable reactivation evidence contract

The contract says a later START / opt-in may end suppression only through an approved reactivation process and must not overwrite/delete the old STOP just because a new Contact Permission row exists. The model tests key retirement and overdue suppression, but not a durable authorized reactivation/audit flow.

**Gap:** the artifacts do not yet bind the reactivation transition to a canonical event/evidence source, authenticated actor class, idempotency key, legal/retention hold check, and readback result. A newly created contact permission row is not by itself proof that the earlier STOP was legitimately superseded.

### F5 — Key-version model is stronger than the initial-release rotation policy; keep the distinction explicit

The documented first release uses one fixed per-installation key version (initial label `k1`) and no automatic rotation. The synthetic model additionally tests a future overlap scenario (`k1` + `k2`) and requires every retained key to be readable before returning clear.

**Clarification:** the CI model proves a future continuity rule; it does not authorize introducing `k2`, rotating a production key, or retiring `k1`. Initial release remains single-version until the owner separately approves a custody, backup/recovery, rotation, compromise and retirement policy.

### F6 — The new Inbox columns and ledger are still design-only

The live schema audit recorded that `suppression_scope`, `recipient_token`, `key_version` and the suppression ledger table do not exist in the current database. The proposed additive Inbox migration and ledger DDL remain drafts. No DDL or DML was run for this review.

### F7 — Composite primary key prevents a second suppression episode after a prior lifecycle transition

The ledger draft uses the logical HMAC identity `(business_id, suppression_scope, channel, key_version, recipient_token)` as its primary key. The example STOP upsert also sets `status='active'` on conflict.

This makes a second episode impossible to represent after an old row becomes `superseded` or otherwise non-active:

- Keeping the old row means the new STOP conflicts with the primary key.
- Setting the conflicting row back to active overwrites the old episode's lifecycle state and defeats the separate, evidence-backed transition rule.
- Refusing the conflict means a new STOP cannot be recorded as a fresh episode.
- Deleting the old row would erase history and cannot be assumed under the unapproved retention/deletion policy.

**Gap:** the current physical key and the lifecycle contract are mutually inconsistent for a later STOP after an authorized release/supersession.

**Candidate repair (not approved or implemented):** give each suppression episode a surrogate `suppression_id` primary key; enforce at most one active episode per exact logical HMAC key using a partial unique index; retain prior non-active episodes as history; and link an append-only event journal containing provider receive observations and authenticated lifecycle transitions. Repeated STOP while active appends a new observation and refreshes retention only from an approved policy. A STOP after a prior authorized transition creates a new episode and never reactivates/rewrites the old one. The detailed candidate and synthetic matrix are in `PHASE4_SUPPRESSION_EPISODE_AND_LIFECYCLE_AUDIT_DESIGN_CANDIDATE_2026-11-24.md`.

This is a structural design defect, not an owner policy choice. The choice of retention period, authorized reactivation source/actor, holds and deletion schedule remains reserved for the owner. Do not patch the physical DDL or apply any migration until the episode/event model and owner-policy contract are both reviewed.

### F7 reference-model evidence update — 2026-11-24

The proposed episode/event design was exercised in a dedicated synthetic reference model:
- GitHub Actions run **45325152176**, job **138212848043** — success.
- **15/15 scenarios; 53 assertions; zero failures.**
- Includes repeated STOP, new episode after authorized supersession, fail-closed retention/hold, lifecycle replay fingerprint, provider receive ID payload-conflict handling and business-scope isolation.
- The first run (45325049886, 14/48) was superseded by the hardened 15/53 run; do not add totals.
- Model and workflow: `tests/phase4_suppression_episode_lifecycle_reference_model_v1.js` and `.github/workflows/phase4-suppression-episode-lifecycle-reference-model.yml`.
- Detailed evidence: `PHASE4_SUPPRESSION_EPISODE_LIFECYCLE_REFERENCE_MODEL_EVIDENCE_2026-11-24.md`.

**Evidence class remains reference-model only.** It is not a PostgreSQL concurrency/partial-index/FK/grant proof, not actual n8n Crypto credential/runtime proof, and not owner policy approval. SE-05 is sequential serialized interleaving; SE-12 is in-memory API immutability only. Keep real DDL, Processor/Primary/JIT HMAC wiring and customer dispatch blocked until PostgreSQL integration/privilege tests and owner policy gates pass.

### F8 — Existing Runtime Inbox DML grants can bypass the proposed atomic Episode/Event API

The provisioned phase4_smsir_runtime role currently has direct SELECT, INSERT and UPDATE on the whole inbound_receipt_ledger table. Existing inactive Intake and Atomic Claim workflows also issue direct INSERT/UPDATE SQL.

The proposed Episode/Event function alone is therefore not a complete security boundary:
- Direct Inbox INSERT can bypass the approved sanitized receipt/line/business/token handoff.
- Direct Inbox UPDATE can bypass the claim-token and atomic finalization checks, including setting processing_status to processed without a committed Episode/Event.
- Restricting writes only on the new Episode/Event tables does not protect the Inbox half of the transaction invariant.

**Required future architecture (not applied):** move all operational Inbox writes behind dedicated SECURITY DEFINER transaction functions owned by a NOLOGIN Phase 4 owner. This includes minimized receipt ingestion, claim acquisition, known-command processing/finalization/retry and unmatched STOP Episode/Event/Inbox finalization. Runtime should receive EXECUTE only on approved API functions and safe read access, not direct Inbox INSERT/UPDATE or Episode/Event DML.

The existing Intake and Atomic Claim workflows must be converted from direct SQL nodes before the restricted Runtime credential is bound. The current broad grants are deliberately not revoked now because those inactive workflows still depend on direct SQL and the replacement APIs are not yet implemented or validated. Do not bind the current direct-SQL workflows to a restricted Runtime role unchanged.

Detailed future boundary and conversion gates: `PHASE4_SUPPRESSION_POSTGRES_ATOMIC_API_AND_PRIVILEGE_CONTRACT_DRAFT_2026-11-24.md`.



**Specific finalizer evidence:** the inactive synthetic Processor's `Finalize Inbound Receipt Under Claim Token` query uses `SET processing_status=$4::text`. It checks claim ownership/expiry but does not independently authorize the supplied terminal status against an Episode/Event/read-back. The claim token is a stale-worker fence, not proof that suppression processing committed. This is a concrete example of why direct Inbox UPDATE bypasses the future API boundary.

This is a structural privilege gap, not permission to mutate current roles. No grant/role/schema/workflow was changed by this review.

### F9 — Intake's ON CONFLICT DO NOTHING hides changed-payload reuse of a provider Receive ID

The live inactive Intake SQL in workflow pTxJ40js8cVlNUTb inserts the minimized Inbox receipt with the composite key (provider_name, provider_environment, provider_receive_id) and uses ON CONFLICT DO NOTHING. Its result treats any conflict as duplicate; it does not compare the incoming approved minimized receipt projection to the stored row.

Therefore an exact replay and a reused provider Receive ID with changed command, Business_ID, opaque line reference, source endpoint, received timestamp, identity/consent evidence or token metadata are indistinguishable at the current ingress boundary.

**Gap:** a changed provider event can be silently reported as duplicate rather than review_required. This is a static SQL observation; no such conflicting live receipt was found or tested.

**Required future repair:** replace direct Inbox INSERT with one atomic ingress API that compares the exact approved minimized projection:
- exact key + exact projection => duplicate_noop;
- same provider/environment/Receive BIGINT key + changed approved field => review_required, preserve original receipt, no actionable mutation;
- invalid or untrusted fields => unavailable/rejected.

Return only safe changed-field names, never incoming values, raw mobile/message, HMAC input/token or secret. Any durable conflict journal needs separate privacy/retention review; do not silently persist raw or hashed full provider payloads. Keep Receive ID as exact BIGINT/decimal text, never JavaScript Number.

The synthetic reference model covers SE-16: exact replay, changed line reference conflict, immutable original receipt, PostgreSQL BIGINT max preservation, Number/overflow rejection and unapproved PII-field rejection. A follow-up clarified that replay comparison excludes mutable processing/claim state and uses immutable ingress fields only. Latest GitHub Actions run **45326275260**, job **138216510741**, passed **16/16 scenarios and 63 assertions**. Earlier 16/62 run 45326032272 was superseded by this refinement. This is model-only evidence, not an actual PostgreSQL function/integration test.

Detailed API/acceptance design: `PHASE4_SUPPRESSION_POSTGRES_ATOMIC_API_AND_PRIVILEGE_CONTRACT_DRAFT_2026-11-24.md`; model evidence: `PHASE4_SUPPRESSION_EPISODE_LIFECYCLE_REFERENCE_MODEL_EVIDENCE_2026-11-24.md`.

No live Inbox rows, workflow, database schema or grant was changed.

### F10 — Resolver-derived Business_ID is not yet an immutable installation guard at Intake

The inactive Intake workflow `pTxJ40js8cVlNUTb` calls resolver `KVcYjDlzmSp90ebx`. The resolver's `Resolve Unique Verified Inbound Business Line` node derives Business_ID from a Data Table line-registry row and returns it as `business_line_resolution.business_id`. The parent then copies that value into `inbound_resolution.business_id` and inserts it directly as `$9::text` into Inbox.

This proves unique verified line mapping logic in the current resolver, but it does not prove that the Business_ID equals an immutable installation ID for this deployed workflow/database. Runtime has direct Inbox INSERT and can bypass a resolver-only guard. A database-resident immutable installation binding must be checked before insert and again by the Processor; direct INSERT must not bypass it (API function or trusted DB trigger/constraint).

The existing business-scope reference model is synthetic evidence only; it does not prove this check is physically present in the live resolver/Intake graph. See §4.2 of `database/functions/2026-11-24_phase4_suppression_episode_atomic_api_contract.md`.

**Storage/PG17 evidence update — 2026-11-24:**

A separate candidate DDL now defines `phase4_smsir.installation_binding` with a singleton `business_id` key and a guard rejecting row UPDATE/DELETE and table TRUNCATE. It is in `database/schemas/2026-11-24_phase4_suppression_episode_event_draft.sql`; the DDL inserts no real Business_ID.

Disposable PostgreSQL 17 run **45328255629**, job **138222948846**, passed the DDL apply, synthetic binding insert/read, mutation-guard attempts, and Runtime/Audit direct-access denial; final rollback/cleanup returned zero binding rows. Full evidence: `PHASE4_SUPPRESSION_EPISODE_EVENT_PG17_DISPOSABLE_SCHEMA_SMOKE_EVIDENCE_2026-11-24.md`.

This is storage-shape and disposable privilege evidence only. It does **not** close F10: the operational database still has no verified installation binding row, no real owner provisioning procedure has been approved, `read_installation_business_binding()` is not implemented, Resolver/Intake/Processor checks are not wired, and direct Runtime Inbox INSERT remains a bypass until API conversion. No real Business_ID value is written to GitHub or chat.

**Status:** static workflow/graph inspection; no edits or executions.

**Storage-draft follow-up — 2026-11-24:** the newer unexecuted storage draft now defines `phase4_smsir.installation_binding` with one `business_id` binding key and UPDATE/DELETE/TRUNCATE guard triggers. It deliberately inserts no actual Business_ID. A disposable PostgreSQL 17 CI run (45328255629) inserted a synthetic value, verified the three mutations are rejected, verified Runtime/Audit have no direct table access, and rolled the fixture back (residual binding rows = 0). This improves the proposed physical mechanism but does not close F10 in the live graph: there is no verified operational binding row, no implemented `read_installation_business_binding()` function, and no Intake/Processor function enforcing the comparison. The real value and evidence reference remain an owner-controlled out-of-band provisioning step; do not put them in GitHub or chat.

### F11 — Inbound resolver discards canonical mobile without producing the HMAC handoff

The inactive resolver `KVcYjDlzmSp90ebx` normalizes the inbound sender mobile and uses it for an exact Contact lookup. Its final `inbound_resolution` output deliberately contains neither normalized mobile nor `recipient_token`/key version. The workflow node inventory contains no Crypto/HMAC node. The parent Intake receives only minimized resolver fields and inserts no suppression token/key-version fields. Thus the existing graph has no HMAC handoff to the future suppression Processor after privacy-safe mobile discard.

Required: after canonicalization and before discarding the mobile, run the approved n8n Crypto v2 HMAC operation inside the trusted resolver boundary; expose only the HMAC-SHA256 hex token and key version to the parent; never expose or persist raw/canonical mobile, HMAC input, or secret. Verify execution payload retention remains disabled for parent and child. The current metadata confirms `saveExecutionProgress=false`, `saveManualExecutions=false`, `saveDataErrorExecution='none'` and `saveDataSuccessExecution='none'` on both workflows; keep these settings and re-verify them before testing.

The actual Crypto v2 credential/runtime and token columns remain unimplemented/unverified. See §1.1 of `database/functions/2026-11-24_phase4_suppression_episode_atomic_api_contract.md`.

**Status:** static workflow metadata/code review only; no HMAC was run and no credential was created/bound.

### F12 — Resolver subworkflow allowlist excludes the current Intake caller

Resolver `KVcYjDlzmSp90ebx` currently uses `callerPolicy=workflowsFromAList` with only:
- `JCFoBa08yPxjsoOF` — Inbound Sender Resolver Acceptance;
- `ISWeJFRH6QF63oHG` — Inbound Destination Line Routing Acceptance (Synthetic Only).

The inactive Intake parent `pTxJ40js8cVlNUTb` contains an Execute Workflow node that calls Resolver `KVcYjDlzmSp90ebx`, but its ID is not in the Resolver `callerIds` list. This is a metadata-level caller-policy mismatch and is expected to prevent the configured parent from invoking the child under the current allowlist. No execution was attempted; do not claim an observed runtime error.

Before a synthetic invocation, explicitly review and add only the intended parent caller ID, then read back the policy. Do not broaden the child to all workflows. Detailed routing/I/O contract: `PHASE4_INBOUND_ROUTING_AND_HMAC_HANDOFF_CONTRACT_CANDIDATE_2026-11-24.md`, §5.

**Status:** read-only workflow metadata inspection; no settings changed.

### F13 — Known STOP route uses uniqueness instead of verified permission identity

The Resolver code computes `sender_resolution.permission_verified` from the contact row's `Verified=true` and `Verification_Status='verified'`. However, its `Evaluate Inbound Command Eligibility` STOP branch checks `sender_resolution.verified_identity`, which only requires one matching row with non-empty Business_ID, Customer_ID and Recipient_Reference; it does not require `permission_verified=true`.

The downstream inactive synthetic Processor also requires exactly one Contact permission row but does not re-check `Verified` or `Verification_Status` before it mutates the Consent_Status/Opt_Out/Suppressed fields for `stop_internal_opt_out`.

Therefore a uniquely matched but unverified contact mapping can be routed as a known-customer STOP and mutated. The safe route contract is:
- known-customer STOP only when the exact mapping is verified;
- unique-but-unverified mapping => blocked/review, no CRM mutation, no automatic unmatched ledger episode until owner policy defines this edge; keep outbound blocked while unresolved;
- genuinely not-found sender + unique verified line => dedicated unmatched suppression path;
- ambiguous mapping remains blocked/review and never becomes not-found.

The route contract and proposed test ROUTE-03b now record this distinction: `PHASE4_INBOUND_ROUTING_AND_HMAC_HANDOFF_CONTRACT_CANDIDATE_2026-11-24.md`.

**Status:** static code review only; no resolver/processor edit or execution.

### F14 — Carrier/operator 11 is not implemented end-to-end as provider-global suppression

Static graph comparison shows:
- Resolver labels a mapped 11 event with action `apply_global_provider_suppression_and_block_dispatch` and status `provider_stop_candidate`.
- Parent Intake's actionable allowlist includes `provider_stop_candidate`, so a mapped 11 event can reach the existing synthetic customer Processor.
- The Processor's classifier handles `carrier_stop_11` like internal `stop_internal_opt_out` and changes the matched Contact's Consent_Status/Opt_Out/Suppressed fields. That is not a separate provider-global suppression mechanism.
- An unmapped 11 yields `provider_stop_unmapped_sender`, which is not in the parent actionable allowlist and is therefore inserted as blocked; it does not create a provider-global suppression record.
- Carrier 12 remains `provider_reactivation_requires_verification`, outside the actionable list; it is blocked and does not grant CRM consent or release an internal episode in the inspected graph.

The Resolver's early branch also exempts 11/12 from the ordinary destination-line status gate. Exact SMS.ir semantics and service-line/recipient effects therefore need written provider evidence before this branch is used. Keep 11/12 outside the internal unknown-sender ledger and known-customer consent route until separately designed and approved.

Detailed routing plan and new ROUTE-08b/09b cases: `PHASE4_INBOUND_ROUTING_AND_HMAC_HANDOFF_CONTRACT_CANDIDATE_2026-11-24.md`.

**Status:** read-only inactive workflow inspection; no execution or state change.

### F15 — Invalid Provider Receive ID / timestamp is silently filtered before Inbox

In parent Intake's `Build PII-Minimized Idempotent Inbox Record` code, invalid/out-of-range provider Receive ID or invalid/missing received_at executes `continue`, returning no Inbox row and no sanitized aggregate count/reason. This correctly avoids creating a non-idempotent receipt, but it also makes the drop invisible in the workflow's output because execution-data saving is disabled.

Required before live Intake:
- continue to reject invalid/non-BIGINT Receive IDs and invalid timestamps before Inbox INSERT;
- add only sanitized count/reason metrics (no mobile/message/line values), or explicitly document the deliberate silent discard and its retry/monitoring consequence;
- test 19-digit BIGINT upper boundary, one-above-max, zero/negative/non-numeric IDs, and invalid/missing times;
- do not coerce IDs through JavaScript Number or scientific notation.

Detailed route acceptance case ROUTE-05b: `PHASE4_INBOUND_ROUTING_AND_HMAC_HANDOFF_CONTRACT_CANDIDATE_2026-11-24.md`.

**Status:** code review only; no malformed provider event was executed.

### F16 — Resolver unmatched STOP status is absent from Intake's actionable status set

The inactive Resolver returns status `stop_unmatched_sender_suppression` for the genuine not-found sender + unique valid business-line branch. The parent Intake's `Build PII-Minimized Idempotent Inbox Record` currently considers only:
- `start_opt_in_candidate_ready`;
- `stop_opt_out_candidate_ready`;
- `stop_internal_opt_out_candidate_ready`;
- `provider_stop_candidate`.

It does not include `stop_unmatched_sender_suppression`. Consequently, even a valid unmatched STOP candidate currently becomes `processing_status='blocked'` in the parent builder and is not claimable by the suppression worker. The absence is fail-closed today, but it also means there is no implemented end-to-end suppression path.

Do not fix this by blindly adding the status string to the generic actionable set. A separate guarded branch must require exact STOP command, genuine not-found sender, unique verified destination line, immutable installation Business_ID acceptance, valid 64-hex HMAC token and approved key version, all customer/consent/source fields NULL, and exact Provider idempotency acceptance before creating a claimable Inbox item. Known-customer STOP remains a separate path.

Detailed route corrections and R-08/R-09/R-22/R-24 tests: `PHASE4_RESOLVER_DECISION_LOGIC_CORRECTION_CANDIDATE_2026-11-24.md`.

**Status:** static Resolver/Intake code inspection only; no execution or edit.

### F17 — Existing synthetic Processor is customer-bound and cannot implement unknown-sender STOP

The live metadata/query inspection of inactive workflow `FBj2RpyGHzu9bnmT` shows its current `Classify Claimed Inbound Command` requires a non-empty Business_ID, Customer_ID and sender_reference plus exactly one matching CRM Contact permission row. For `stop_internal_opt_out`, it changes that contact's consent/opt-out/suppressed state. Its related nodes also reference `inbound_action_confirmation`.

That is not the Phase 4 unknown-sender privacy suppression use case. A sender without a verified customer must not be sent through a CRM Contact lookup, have a customer Consent row mutated, or create/read an action-confirmation challenge. The present path fails closed when identity/contact permission is missing, but it does not create a suppression episode.

The same workflow's `Read Claimed Inbound Receipt` does not select `destination_line_reference` or HMAC token fields. Its `Finalize Inbound Receipt Under Claim Token` query trusts upstream parameter `$4::text` for `processing_status` and only fences by the claim fields; it does not require an episode/event/read-back proof. This adds concrete implementation evidence to F8.

Required separation:
- implement unknown-sender internal STOP as a dedicated branch/API before customer-contact/consent lookup;
- allow `customer_id=NULL` and keep customer, consent, sender-phone and permission-source fields untouched;
- do not use `inbound_action_confirmation` for internal unknown STOP;
- leave the known-customer CRM consent workflow and carrier/operator 11/12 handling separate;
- finalizer must be within the same atomic SQL transaction as the episode/event/read-back and must not accept a caller-selected terminal status.

**Status:** inactive workflow metadata/query review only; no execution, edit or DB mutation.


## 4. Required closure evidence before any DDL

1. Owner-approved retention policy: data class, legal/business basis, retention duration, clock start, refresh rule for repeated STOP, hold conditions, and deletion/archive disposition. No duration is proposed by this review.
2. Owner-approved lifecycle authority: which exact event/source can reactivate or supersede a STOP, who/what may authorize it, and what evidence makes the event valid.
3. Physical lifecycle audit design: immutable/idempotent transition record or equivalent; authenticated actor, evidence reference, previous/new state, policy/hold evaluation, and exact readback semantics.
4. SQL/application contract: atomic STOP upsert that refreshes retention from the approved policy or fails closed; separately authorized lifecycle transition; no generic status-changing upsert; active overdue rows never clear.
5. Key policy: per-installation key custody and recovery; one initial version; no retirement while dependent suppression rows remain; all retained-version calculations and reads must succeed before clear.
6. Least-privilege roles and grants, using the reviewed runtime/audit separation draft; do not use the existing `CRM PostgreSQL - Local` superuser credential in a new operational worker.
7. Only after these gates: synthetic Crypto v2 credential binding/runtime test, then isolated SQL parsing/application tests, resolver integration tests, and outbound fail-closed tests. Keep every production workflow inactive and provider POST disabled.

## 5. Explicit non-actions

- No PostgreSQL table, index, column, role, grant, credential, password or key was created or changed.
- No n8n workflow or node was modified or executed.
- No source phone, canonical mobile, message text, customer data, HMAC input, production token or credential value was read or emitted.
- No SMS.ir GET/POST, customer send, provider action, workflow activation, migration or cutover occurred.
- No Phase 1 resource was modified.

## 6. Next bounded action

The immediate technical prerequisite remains the disposable synthetic Crypto credential UI step for harness `wnHmGQaXwn0Y2Lwp`. Separately, the retention and lifecycle points above require owner decisions before the physical ledger schema can be finalized. The two gates must not be conflated: passing the HMAC smoke test does not authorize retention policy or DDL.
