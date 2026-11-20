## Implementation progress addendum — 2026-11-20

The minimum synthetic infrastructure slice is now implemented and merged via PR #6, merge commit \`b3f09a09f09388f178a3188ce7a59f9afb3a7c54\`. Final PostgreSQL 17.11 / Windows CI run [44734364718](https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/actions/runs/44734364718) passed all three jobs.

Implemented physical migration IDs:
- \`006_phase1_business_config_revision_engine\`
- \`007_phase1_business_config_guarded_evidence_and_pinning\`
- \`008_phase1_config_evidence_reverification\`

CI covers migration Apply and reverse rollback, strict Config snapshot validation, Draft/Validate/Approve/Activation gates, synthetic Source Evidence, Evidence stale/replacement, Response Batch pin/read and direct runtime storage denial, the expanded 21-class retention matrix, two-session idempotent draft creation and competing Activation CAS.

**This does not close Task 0 or the full release plan.** Current live Sheets metadata and source/cutover contract remain UNKNOWN/not revalidated; no real Source Binding or Money Unit verification exists. Package C1 and D must provide exact trusted evidence before any actual Business Config activation. Sheet projection/reconciliation, runtime adoption and C2/Answer Core integration remain separate follow-on work. Do not treat this implementation milestone as production authorization or as a completion mark for those open tasks.

---

# Business Config Revision Engine — Physical Release Plan

> **For agentic workers:** Implement only after Task 0's owner/source/retention gates are satisfied. Use a disposable PostgreSQL sandbox and synthetic Config snapshots. Never write active Google Sheets or live runtime state during this plan.

**Goal:** Implement one versioned, immutable Business Behavior Config revision stream per canonical Business_ID, with exact schema validation, independent approval, current-pointer CAS, bounded runtime projection and reconcilable Sheet mirror.

**Architecture:** Business Profile and Behavior Config remain separate domains. The Config Engine writes the canonical PostgreSQL revision ledger/current pointer after Package A's Business Registry and M005 retention foundation exist. The existing Pilot_Business_Config Sheet may remain a one-row-per-Business_ID current projection/staging UI; it is not the current-pointer authority, immutable history or concurrent write primitive. Resource Binding/Authorization remains a separate plane and is not implemented by this plan.

**Spec:** PHASE1_PHASE4_BUSINESS_CONFIG_REVISION_ENGINE_CANONICAL_BASELINE_V1_2026-11-19.md

## Global Constraints

- Do not modify M001–M004. Do not choose the final migration ID until the migration owner approves the full explicit manifest.
- No current Google Sheets/Data_Dictionary/Crosswalk access until the Sheets DNS/read path is genuinely restored and a new exact read proves current headers/rows/tokens. Do not retry the same failing DNS request or guess a token/row ID.
- Do not grant any of the 148 Crosswalk rows Read/Write/External-AI permission as part of Config schema work.
- Do not set Pilot_Business_Config.Status enum by assumption. Preserve the exact active/draft/deprecated vs active/suspended/expired conflict as an explicit blocker until source semantics are approved.
- Never conflate Business_Status, Config_Revision_Status, deployment lifecycle, source-binding lifecycle, provider/contact permission or Config valid-time interval.
- No Business_ID in Config JSON establishes tenant identity; the server derives Business_ID from the canonical Registry/trusted runtime context.
- Config Version, Schema Version, Profile Version, Revision ID and deployment template release are separate values.
- No JSON field carries code, SQL, JavaScript, formulas, prompt templates, credentials, source locator, principal, row-level access grant, External-AI grant or provider entitlement.
- No dual writer or automatic fallback between Business_Config_Master and Pilot_Business_Config. No operational cutover until exact mapping/import/readback is approved.
- A Sheet update is never treated as PostgreSQL CAS. Do not split one database transaction across n8n nodes.
- LLMs can read only approved bounded projections; they cannot author, validate-and-activate, approve or mutate config.
- No main bale_crm 2 or Phase 4 lifecycle workflow edit/execution/activation/publication, no real sends, no customer/price/source row reads.

## Review Focus

1. Two concurrent activations use the same Previous_Revision_ID — exactly one current pointer advances, the other gets version_conflict and no history/current partial write.
2. A valid DRAFT is edited after it was validated/approved — hash changes, prior validation/approval cannot be reused and it cannot activate.
3. A Pilot Status or Legacy config_status value is translated from one lifecycle to another — operation must block until exact source enum mapping is approved; Business suspension is never created by config status.
4. A Sheet projection fails after the canonical DB transaction commits — canonical current pointer remains correct; projection becomes pending/reconcilable; no old Sheet value becomes fallback.
5. A Config snapshot attempts to embed workbook/tab/credential/principal/External-AI/consent/provider permission — schema/ownership validator rejects it.

---

## Task 0: Close source, schema, lifecycle, actor and M005 gates

**Files:**
- Review: Package B canonical Config baseline.
- Review: Package A Business Registry/M005 canonical baseline.
- Review: current live Data_Dictionary/Crosswalk only after connectivity is restored and a fresh exact read is successful.
- Review: approved legacy Business_Config_Master source/Business_ID import manifest.

**Interfaces:**
- Consumes: approved Business_ID authority, one Config source/cutover direction, exact field ownership, JSON Schema versions, Config revision transition/approver rules, timestamps, roles and M005 policy values.
- Produces: an implementation gate packet and exact physical migration proposal.

- [ ] **Step 1: Verify canonical tenant identity.** Package A's Business Registry schema and Business_ID mapping/import must be approved before Config ledger FK creation.
- [ ] **Step 2: Approve the single config-source/cutover direction.** Determine if and when Business_Config_Master is migrated to Pilot_Business_Config. No parallel writer/fallback. Record the one cutover point.
- [ ] **Step 3: Reverify live metadata.** Only after Sheets connectivity is known restored, read exact workbook/tab/header/column/required/nullability/Data_Dictionary and current Business/Profile/Config records. The read is read-only and narrowly scoped. If DNS fails or read is incomplete, mark UNKNOWN and stop all metadata/migration operations.
- [ ] **Step 4: Approve Config revision states and transitions.** Resolve DRAFT/VALIDATED/APPROVED/ACTIVE/SUPERSEDED/REJECTED/CANCELLED candidate semantics, whether current Status is renamed, and how EXPIRED is derived from Expires_At.
- [ ] **Step 5: Approve actor and capability split.** Separate Config editor, validator service, approver, activator, current reader, history auditor, Policy Admin and projection worker. Bind actors to authenticated principals; no caller-supplied role/approver string.
- [ ] **Step 6: Freeze JSON Schema catalogue.** Approve exact supported Schema_Version and field-level schemas/size/depth/list bounds/null semantics/domain catalogue/transform catalogue/relation catalogue. Keep indexer_configs separate.
- [ ] **Step 7: Approve Business_Policies nested policy rules.** Clarify time basis, timezone dependency, DST/cross-midnight behavior, counter scope/window and atomic frequency enforcement store. If not approved, keep Business_Policies non-operational and do not enforce scheduled sends from this field.
- [ ] **Step 8: Approve M005 Config retention.** Provide distinct positive duration/clock/disposition/hold/metadata rules for business_config_revision_snapshot and business_config_revision_audit; decide if business_config_projection is a separate retained payload or pointer/hash only.
- [ ] **Step 9: Approve migration identity/order/rollback/CI.** Only after Package A and M005 are physically approved. Exact ID/file/checksum remains open; do not invent a sequence number.
- [ ] **Step 10: Record gate pass or stop.** No DDL or Sheet write until every required gate has an explicit approved record.

## Task 1: Define and test the exact versioned Config schema catalogue

**Files:**
- Create: approved JSON Schema artifacts in the designated canonical schema path (path/layout to be approved with the platform schema owner).
- Test: synthetic schema validation fixtures for each field.

**Interfaces:**
- Consumes: exact approved Schema_Version and field-owner catalogue.
- Produces: deterministic schema validation results for the Config Engine.

- [ ] **Step 1: Write failing synthetic tests first** for missing schema_version, unsupported schema_version, unknown keys, wrong types, null versus omitted versus empty/false, size/depth/list limits, duplicate prohibited keys and executable fragments.
- [ ] **Step 2: Define one envelope** for each JSON field with exact schema_version and bounded payload. Business_ID is injected by the server and is not carried inside the JSON object as tenant authority.
- [ ] **Step 3: Define seven separate schemas**: Response_Style_JSON, Enabled_Domains_JSON, Domain_Configs_JSON, Data_Sources_JSON (if retained), Business_Policies_JSON, Field_Mappings_JSON and Relation_Rules_JSON.
- [ ] **Step 4: Define per-domain schema versions** inside Domain_Configs_JSON and the separate platform domain catalogue for Enabled_Domains_JSON.
- [ ] **Step 5: Define deterministic Transform_Key catalogue** for Field_Mappings_JSON; transformations are code/schema-owned, never user scripts.
- [ ] **Step 6: Keep indexer_configs outside Behavior Config** until the separate technical ingestion schema owner approves it.
- [ ] **Step 7: Add cross-field validation rules** that can verify Config consistency but cannot grant source/provider permissions.
- [ ] **Step 8: Run schema fixtures and verify stable error codes**; no live business row or Sheet value is used.

## Task 2: Author the immutable Config revision/current-pointer additive migration

**Files:**
- Create: an approved post-Registry/post-M005 additive Config migration (exact ID/file name OPEN until Task 0).
- Create: matching guarded rollback.
- Test: focused synthetic SQL fixtures for revision invariants.

**Interfaces:**
- Consumes: Package A Business Registry + M005 retention namespaces and approved Config schemas/transition rules.
- Produces: immutable Config revision store, one current pointer per Business_ID/config stream, audit/projection outbox references and exact retention assignment.

- [ ] **Step 1: Write failing tests first** for duplicate version within one Business, same version across different Businesses, immutable snapshot/hash, no second current pointer, missing Business ID FK, wrong revision state and missing retention policy.
- [ ] **Step 2: Create the revision ledger.** Include immutable Revision_ID, Business_ID FK, Config_Version string, Revision_Status, Schema_Version, canonical Config_Snapshot/protected immutable ref, Snapshot_Hash, Previous_Revision_ID, source provenance, bounded reason, trusted actor/approval refs and system UTC timestamps.
- [ ] **Step 3: Create the current pointer.** One authoritative current revision per Business_ID and approved stream key. Unique/partial constraint or transactional locking must prove at most one current.
- [ ] **Step 4: Add M005 composite policy assignment.** Every revision snapshot and audit row must point to its same Business_ID and exact fixed class key; no Platform policy fallback.
- [ ] **Step 5: Add immutable audit event table/contract** for draft creation, validation, approval, activation, supersede, rollback and projection reconciliation.
- [ ] **Step 6: Add projection outbox.** Canonical transaction enqueues one allowlisted current Sheet projection event; worker state is separate from canonical pointer.
- [ ] **Step 7: Add indexes/constraints** for (Business_ID, Config_Version), revision references, one current pointer, idempotency keys and safe bounded schema/hash lookups.
- [ ] **Step 8: Add rollback guards.** Never drop revisions/audit/pointers with retained Business references; no CASCADE; use forward corrective migration after durable production data exists.
- [ ] **Step 9: Run targeted migration fixtures** against disposable PostgreSQL only; leave migration manifest update until entire runner/CI package is ready.

## Task 3: Implement Config Engine operations and authorization

**Files:**
- Implement only exact owner-approved database APIs/security contracts in the approved additive migration.
- Test: Config API idempotency, CAS, status, hash/approval and permission matrix.

**Interfaces:**
- Consumes: immutable revision schema/current pointer, schema catalogue, authenticated actor mapping and M005 retention.
- Produces: draft/validate/approve/activate/current-read/history/rollback operations.

- [ ] **Step 1: Write failing API tests** for unauthorized callers, Business_ID spoofing, stale expected revision, changed-payload idempotency conflict, wrong approval hash and invalid transition.
- [ ] **Step 2: Implement create_config_draft.** Business_ID from trusted actor scope, immutable Revision_ID, expected prior revision, idempotency and bounded reason.
- [ ] **Step 3: Implement validate_config_draft.** Exact JSON Schema and ownership checks; return bounded field errors; do not approve/activate.
- [ ] **Step 4: Implement approve_config_revision.** Independent approver verifies exact snapshot hash/schema version and reason; hash mismatch requires new approval.
- [ ] **Step 5: Implement activate_config_revision as one transaction.** Lock Business/Config pointer in global lock order; check Business ACTIVE/eligible and retention; CAS expected prior revision; verify approved hash/effective interval; supersede prior revision, update pointer and enqueue projection event atomically.
- [ ] **Step 6: Implement read_current_config.** Runtime scope is derived from accepted inbound + verified channel account + dedicated deployment binding. Return only the pinned current revision and explicit configured/not_configured/unsupported/denied states. No secrets, resource locators, arbitrary history or other tenant.
- [ ] **Step 7: Implement history/audit reader separately.** Apply M005 retention/holds and minimal field projection; runtime reader cannot read history.
- [ ] **Step 8: Implement rollback as a new revision.** Copy a retained prior approved snapshot into a new draft; rerun schema validation/approval/current-pointer CAS; never update historical rows.
- [ ] **Step 9: Verify exact GRANT/REVOKE.** No PUBLIC execute, no direct runtime table DML/DDL, no broad function grants. Schema owner/migrator/runtime/editor/approver/activator/reader/auditor are separate.
- [ ] **Step 10: Run two-session concurrent activation tests** and check only one winner and one conflict.

## Task 4: Implement the Sheet staging/current projection boundary

**Files:**
- Update only approved Sheet projection adapter/callable after metadata has been re-read and read/write permission separately granted.
- Test: projection drift/retry/re-readback and no stale fallback.

**Interfaces:**
- Consumes: committed canonical Config pointer + projection outbox event.
- Produces: one-row-per-Business_ID current Pilot projection and reconciliation status.

- [ ] **Step 1: Keep Sheet direct edits staging-only.** A user edit creates a draft request; no direct edit of an active revision.
- [ ] **Step 2: Map exact physical headers and columns only from a fresh live read.** No guessed fields or assumed row position.
- [ ] **Step 3: Apply the projection with an expected projection revision** and server-generated Updated_At; do not copy legacy config_updated_at into it.
- [ ] **Step 4: Read back exact Business_ID/Config_Version/Revision_ID/Snapshot_Hash.**
- [ ] **Step 5: On failure, mark projection_pending/reconciliation_required.** Do not revert current pointer, fall back to Business_Config_Master or overwrite newer Sheet state.
- [ ] **Step 6: Keep all unrelated Data_Dictionary/Crosswalk rows and their deny flags untouched.** Any metadata correction is a separate, minimal, independently approved task.

## Task 5: Complete targeted release verification and checkpoint

**Files:**
- Test: schema fixtures, Config API SQL fixtures, permission matrix, concurrency tests, projection reconciliation fixtures.
- Update: migration manifest only after the full migration package is reviewed.
- Update: CURRENT_STATE.md / NEXT_ACTION.md / execution report.

- [ ] **Step 1: Run schema fixtures** (Task 1) in local deterministic validator.
- [ ] **Step 2: Run PostgreSQL smoke/replay/CAS/rollback tests** on a disposable PostgreSQL 17.11 tmpfs database with synthetic Business IDs only.
- [ ] **Step 3: Run two-session activation/current-pointer tests.**
- [ ] **Step 4: Run exact role/function negative tests** including runtime direct table SELECT/DML/DDL denial and config editor/approver capability separation.
- [ ] **Step 5: Run Sheet projection tests** only after fresh metadata/permission gates pass; otherwise mark NOT RUN and preserve Data_Dictionary/Crosswalk deny flags.
- [ ] **Step 6: Verify M001–M004 checksums unchanged** and migration Apply/Rollback/CI manifest coherent.
- [ ] **Step 7: Record each result class separately:** schema-only, SQL synthetic, concurrency, permissions, Sheet projection and live cutover; do not combine into one PASS label.
- [ ] **Step 8: Stop before runtime integration.** Main Answer Core adapter and source resolver are separate release packages.

---

## Out of scope

- Canonical Business Registry/M005/M006 implementation (Package A plan).
- Resource Binding Registry/Source Resolver/Source Sync/Qdrant tenant projection (Package C plan).
- Price-money-unit profile-aware source adapter/formatter/Guard until actual inventory source and live Data_Dictionary contract are verified.
- Business Profile source migration/revision ledger, unless separately approved.
- Main bale_crm 2, T-086, extractor harnesses, Phase 4 workflows, Provider/Bale/SMS send/receive and production cutover.
- Any real customer/business/price/source data read or write, credential/permission change, Docker/deployment/runtime change during this documentation stage.

**Execution gate:** Task 0 is not yet satisfied. No physical implementation may begin based only on this plan.


## Dependency correction — Package D and real Config activation

The base Config Engine infrastructure/schema validator/CAS/current-pointer APIs can be built and tested with synthetic snapshots after Package A/M005. However, the last verified Data_Dictionary snapshot marks Price_Currency_Unit required/non-nullable STRING. Therefore do not activate a real Business Config revision using null, placeholder, scalar guess or unverified money-unit data.

Before a real Business Config revision is approved/activated, complete Package C1's operator-approved Source Binding verification and Package D:
- Canonical money-unit contract: PHASE1_PHASE4_MONEY_UNIT_PROFILE_PRICE_EVIDENCE_AND_GUARD_CANONICAL_BASELINE_V1_2026-11-19.md
- Physical plan: docs/superpowers/plans/2026-11-19-money-unit-profile-price-evidence-guard-release-plan.md

Package D produces the exact profile + matching operator evidence; Config Engine then stores it in a new revision and activates through the same expected-current CAS. Package C2 Source Sync/runtime resolver remains gated until that active Config revision and its enabled domain exist.
