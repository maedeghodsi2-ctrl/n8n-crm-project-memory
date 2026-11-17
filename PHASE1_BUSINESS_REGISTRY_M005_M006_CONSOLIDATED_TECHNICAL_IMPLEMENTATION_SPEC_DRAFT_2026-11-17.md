# Phase 1 / Phase 4 — Business Registry + M005 + M006 Consolidated Technical Implementation Specification

**Date:** 2026-11-17  
**Status:** CONSOLIDATED ENGINEERING DRAFT — NOT OWNER-APPROVED / NOT IMPLEMENTED  
**Purpose:** One implementation-facing source that combines the verified Business_ID registry gap, tenant FK lineage, lifecycle enforcement, M005 retention design, M006 polling dependencies, least-privilege roles, migration tooling and targeted test plan.

## 1. Executive technical decision

The current architecture assigns Business_ID issuance and business lifecycle to a PostgreSQL control-plane, but migrations M001–M004 do not physically define a canonical Business Registry or Business_ID issuance API. M001's channel_accounts table merely stores Business_ID as text and is not linked to a Business Registry FK.

**Recommended additive order for owner review:**

M001 → M002 → M003 → M004 → **new additive Business Registry prerequisite** → M005 retention → M006 provisional polling → later source-binding/source-sync registry.

M001–M004 remain frozen. The new registry migration ID is intentionally OPEN. M005 remains the retention migration; M006 remains the poll safe-ack migration. No migration number is assigned here.

The Business Registry is a central administrative identity/lifecycle authority. It does not replace the owner's requirement that each business have its own dedicated workflow bundle materialized from reusable templates.

## 2. Verified current-schema findings

Static inspection of committed M001–M004 source confirms:

- M001 creates crm_control, crm_identity and crm_runtime schemas.
- M001 creates crm_control.channel_accounts with business_id in its composite primary key; no Business Registry FK exists.
- M001 creates crm_runtime.customer_state keyed by (business_id, customer_id), with no direct Business Registry FK.
- M004 creates crm_identity.identity_operations, carrying business_id/channel/channel_account_id alongside identity_id, but its identity_id FK alone does not prove the repeated tenant/account tuple matches the referenced identity.
- M002/M003 operational functions generally trust a verified channel-account mapping and its enabled flag. They do not read a canonical Business_Status because no Business Registry currently exists.
- The sandbox and CI tooling explicitly enumerate only migrations 001–004; it does not auto-discover additional migration files.
- M005 is a design-only retention policy/purge plan and has no SQL; M006 is a provisional poll cursor/failure design and has no SQL.

This is a source review of repository files, not a query of a live PostgreSQL database.

## 3. Canonical Business Registry

### 3.1 Logical entity

Candidate table: crm_control.business_registry (name provisional).

Required semantics:
- business_id: canonical immutable primary key, allocated/imported only by trusted onboarding process.
- business_status: one business/deployment lifecycle dimension, not config revision or workflow deployment status.
- lifecycle_version: monotonic expected-current-state version for compare-and-swap.
- created_at / updated_at / lifecycle_changed_at: server-generated UTC timestamps.
- creation_reference: safe pointer to owner/onboarding evidence; no raw credentials or secrets.

Exact Business_ID format/import strategy, Business_Status enum, transition graph and authority remain owner decisions.

Status storage options for final design review:
1. Finite exact database enum/CHECK once owner-approved values and transitions are known.
2. Controlled status catalogue + transition-rule tables if the owner requires versioned/data-driven state transitions.

Do not accept a caller-provided status string, Business_ID or actor name as authority. Runtime and LLM input must never create or alter a Business_ID.

### 3.2 Lifecycle event history

Candidate business_lifecycle_events is a per-business append-only event ledger, created/activated under M005 after its own Business retention policy exists.

Each event should bind:
- Business_ID;
- previous/new business status;
- operation type;
- trusted actor principal;
- reason code;
- owner approval/evidence reference;
- idempotency key/request fingerprint;
- server-generated UTC occurred_at;
- exact retention_policy_id assigned under business_lifecycle_audit.

No lifecycle transition may commit without its required event and policy assignment. The event table belongs to the Business retention namespace, not Platform retention.

### 3.3 Three independent lifecycle dimensions

Never combine these status domains:

1. Business lifecycle — business account/tenant eligibility in Business Registry.
2. Configuration revision lifecycle — one immutable Business Config revision.
3. Workflow deployment lifecycle — one dedicated per-business workflow bundle/revision.

Suspending a business must not be represented by deprecating its configuration revision. Deprecating a config revision must not terminate the business. A workflow bundle can be inactive while the business identity still exists.

## 4. Tenant-root referential integrity

### 4.1 Direct root FK targets

The future Business Registry migration must review/enforce direct Business_ID FKs on these three tenant roots:

| Existing table | Current state | Required additive control |
|---|---|---|
| crm_control.channel_accounts | business_id text part of composite PK; no Business Registry FK | FK business_id → business_registry.business_id |
| crm_runtime.customer_state | PK (business_id, customer_id); no business parent FK | FK business_id → business_registry.business_id |
| crm_identity.identity_operations | identity_id FK exists, but no direct Business Registry FK or tuple-consistency FK | Direct Business_ID FK plus additive composite identity/scope consistency FK |

Use ON DELETE RESTRICT / NO ACTION semantics; never cascade-delete a business and its operational records. Business termination/offboarding is a controlled lifecycle operation, not physical deletion. Business_ID itself is immutable.

### 4.2 M004 identity_operations correction

M004 is frozen and must not be edited.

A later additive migration should:
1. Add a unique candidate key on customer_channel_identities(identity_id, business_id, channel, channel_account_id).
2. Add a composite FK from identity_operations(identity_id, business_id, channel, channel_account_id) to that candidate key.
3. Preflight every existing row for exact tuple match; stop on any mismatch.
4. Add direct identity_operations.business_id → Business Registry FK.
5. Preserve/replace the current identity_id-only FK only as decided in the rollback/dependency review.

This prevents an identity_operation row from carrying a Business_ID or channel_account tuple different from the referenced identity.

### 4.3 Child FK lineage

Most other M001/M003 operational rows inherit tenant validity via composite FKs to channel_accounts, conversation_state, inbound_messages, response_batches, customer_state or provider cursors. Do not add redundant direct Business Registry FKs indiscriminately; include a table-by-table lineage map and add direct FKs only to true tenant roots or where an independently stored Business_ID requires consistency enforcement.

See PHASE1_BUSINESS_ID_TENANT_FK_LINEAGE_MATRIX_DRAFT_2026-11-17.md.

## 5. Business lifecycle runtime enforcement

### 5.1 Current M002/M003 behavior confirmed

Static review found:
- M002 accept_inbound_message permits exact duplicate replay but rejects new inbound when channel_accounts.enabled=false.
- M002 resolve_inbound_identity requires an enabled, verified account.
- M002 claim_due_conversation_batch will not open a new batch when disabled, but an already active batch may still be reclaimed/continued.
- M002 state-read/state-commit and immutable response-result operations rely on the active batch/lease and verified identity, so already claimed work may complete internal CRM processing.
- M002 create_outbound_intent can stage a pending outbox intent for an already active batch; M002 claim_outbound_intent requires enabled + verified account.
- M002 record_provider_outcome and record_delivery_receipt remain usable for final/late reconciliation while the account is disabled, provided the account remains verified.
- M003 record_provider_update permits exact duplicate replay but rejects new Update IDs after account disablement. M003 claim_provider_update_batch requires enabled + verified account.
- M004 identity operator APIs generally require verified account identity, not the enabled flag; whether identity administration remains allowed during business suspension is an owner decision.

### 5.2 Recommended suspension: GRACEFUL_DRAIN

A business suspension API should, in one transaction:
1. Lock the Business Registry row and compare expected lifecycle version/state.
2. Lock all channel_accounts for that Business_ID in deterministic order.
3. Set every currently enabled account to enabled=false; do not change verification_status or credential/provider identity.
4. Append the business lifecycle event using an active business_lifecycle_audit policy.
5. Update Business_Status and lifecycle_version.
6. Commit all together, or roll back all.

Expected behavior:
- new inbound and provider Update admission stop;
- new conversation/provider processing batches stop;
- new outbound claims stop;
- exact duplicate replay remains idempotent;
- already active conversation batches may drain and complete state/result processing;
- pending outbox intents remain held;
- provider outcomes and delivery/read receipts can still reconcile;
- no customer/contact consent or Phase 4 opt-in/opt-out state is changed.

Do not describe this as a hard stop. Owner must choose GRACEFUL_DRAIN or HARD_STOP. A hard stop requires additive replacement/fencing behavior across multiple M002/M003 APIs and explicit resolution of already claimed state changes.

### 5.3 Already-claimed send race

claim_outbound_intent commits an attempting state and returns the payload before the external HTTP request. If suspension commits after that claim, the request may still reach the provider. The database flag blocks later claims but cannot retract a pre-claimed request.

Therefore:
- no new send claim after the suspension fence;
- any already attempting send is an in-flight previously authorized attempt and may still reach the provider;
- do not report it cancelled;
- unknown remains unknown; never auto-resend;
- exact provider outcome and delivery/read receipt remain reconcilable.

The same race applies to a getUpdates request already authorized by an M006 poll lease before suspension. A request already accepted by the provider cannot be recalled through Business_Status.

### 5.4 Reactivation

Changing Business_Status back to an eligible state must **not** automatically set channel_accounts.enabled=true.

Each channel-account enable is a separate operation requiring:
- Business_Status eligible;
- account still verified;
- exact active M005 retention policies for required adapter/feature record classes;
- approved current business configuration within validity window;
- resource/credential/template/deployment readiness as applicable;
- exact selected account and actor/approval evidence.

Independently disabled accounts remain disabled.

### 5.5 M006 polling gates

The first approved M006 API version must:
- require verified + enabled channel account for claim_provider_poll_lease;
- refuse heartbeat renewal after account disablement;
- refuse safe-ack advancement while disabled;
- allow exact lease release while disabled;
- allow an already in-flight request to return, but prevent new M003 journal writes and safe-ack advancement after disablement.

Exact M006 source/design addendum is in PHASE1_BALE_POLL_ACK_CURSOR_006_DESIGN_2026-11-10.md.

## 6. M005 — separate Business and Platform retention scopes

### 6.1 Business policy namespace

Keep crm_control.retention_policies strictly Business-scoped:
- Business_ID NOT NULL, FK to Business Registry;
- record_class;
- positive explicit retention_days (no default);
- immutable policy_version;
- approved actor/reference and effective interval;
- explicit clock-start and expiry disposition;
- legal-hold applicability.

Constraints:
- unique (business_id, record_class, policy_version);
- at most one approved active version per (business_id, record_class);
- no global fallback;
- no policy row for an unregistered Business_ID;
- no default/unlimited duration.

Classes include business_lifecycle_audit, business_config_revision_snapshot, business_config_revision_audit, conditional business_config_projection, M006 poll failure/operation, source event/binding/sync and catalog projection, plus all existing message/provider/customer-state/conflict classes.

### 6.2 Platform policy namespace

retention_governance_audit is platform-scoped. Keep its policy separate, e.g. crm_control.platform_retention_policies:
- no Business_ID column;
- exact platform record-class allowlist;
- positive owner-approved duration, clock start and expiry action;
- immutable policy version and approval evidence;
- separate resolver and purge/hold capabilities.

Do not use a fake/system Business_ID. Do not put platform governance policy in the Business retention table. It must never act as a fallback for a missing tenant policy.

The initial platform policy must be seeded by the M005 migration only after the owner supplies exact approved values and a concrete approval reference. The initial bootstrap evidence is the signed/approved migration artifact plus schema_migrations record or another expressly approved platform bootstrap channel.

### 6.3 Composite policy assignment — critical database constraint

A simple FK from a content row's retention_policy_id to policy_id is insufficient. It does not prove that the policy belongs to the same Business_ID or record_class.

The Business policy registry must expose:
- PRIMARY KEY (policy_id);
- UNIQUE (policy_id, business_id, record_class);
- UNIQUE (business_id, record_class, policy_version).

Every Business-scoped governed row must use a composite assignment:
(retention_policy_id, business_id, retention_record_class) → retention_policies(policy_id, business_id, record_class).

The table's retention_record_class must be a generated constant or CHECK-constrained/allowlisted value based on fixed table-to-class mapping. Do not let caller/LLM select the class or table.

Platform governance rows use only platform_policy_id + platform_record_class to the Platform namespace; no cross-scope FK is allowed.

### 6.4 Existing-row backfill

Before setting assignment columns NOT NULL or validating FKs:
1. enumerate existing governed rows by Business_ID + class in the approved disposable target;
2. reconcile all Business_IDs with the canonical Business Registry;
3. ensure every Business + class has an owner-approved active policy;
4. assign each row to the exact policy version and calculate expiry from its approved clock-start rule;
5. validate same Business_ID + class through the composite FK;
6. stop on any missing policy, orphan Business_ID or mismatch.

No unlimited retention default and no Platform-policy fallback.

### 6.5 First-business bootstrap transaction

After Business Registry and M005 are installed:
1. authenticate owner/onboarding principal, request idempotency and approval evidence;
2. allocate/import canonical Business_ID;
3. insert Business Registry row as non-operational;
4. insert complete initial owner-approved per-Business policy set;
5. insert Platform retention-governance audit events for the committed policy administration (using the already active platform policy);
6. append initial BUSINESS_REGISTERED lifecycle event using its newly inserted business_lifecycle_audit policy;
7. commit Business row + policy set + platform governance audit entries + lifecycle event atomically;
8. keep business non-operational until channel/config/source/deployment readiness passes.

The platform audit can reference the newly created Business_ID after the Business row exists; its retention namespace remains platform-wide. A failed onboarding transaction creates no committed state-change event. Failed-attempt security logging is a separate owner choice.

## 7. Least privilege

Preserve the existing Phase 1 model:
- crm_owner — NOLOGIN schema/object owner;
- crm_migrator — controlled migration and explicitly granted operator actions;
- crm_runtime — exact runtime API EXECUTE only;
- no direct runtime table DML/DDL;
- exact function-signature GRANT/REVOKE;
- fixed safe search_path for SECURITY DEFINER functions;
- no blanket GRANT EXECUTE ON ALL FUNCTIONS.

Do not reuse crm_migrator as routine Business Config editor by assumption. Business registration, lifecycle approver, channel account enablement, config editor/approver, runtime current-config reader, historical config auditor and retention purge worker are separate capabilities. Actual principals/role names and grants are owner/schema decisions.

## 8. Migration release engineering

Existing tooling explicitly pins 001–004 and does not discover files automatically.

After owner approval of the migration ID and design, update together:
- new additive registry migration + rollback;
- database/sandbox/Sandbox.Common.ps1 checksum/path/ledger maps;
- Apply-Phase1Migrations.ps1 exact order;
- Rollback-Phase1.ps1 exact reverse order and checksum checks;
- Run-Phase1SmokeTests.ps1 targeted fixtures;
- Verify-Phase1MigrationFiles.ps1 via common map;
- both PostgreSQL jobs in .github/workflows/phase1-postgres-validation.yml (checksum arrays, apply order, expected count, smoke, rollback, clean schema, concurrency);
- database/migrations/README.md and database/sandbox/README.md;
- CURRENT_STATE.md, NEXT_ACTION.md and exact source contracts.

Run 1: checksum verify → isolated PostgreSQL 17.11 tmpfs sandbox → apply → rollback-only smoke → exact reverse SQL rollback → verify clean schemas → stop container.

Run 2: fresh sandbox → apply → smoke prerequisites → two-session concurrency tests → dispose container; do not delete committed audit/history to force SQL rollback. SQL rollback evidence is from Run 1 only.

## 9. New targeted tests — no prior suite reruns

- Business_ID registry uniqueness/immutability/idempotent registration.
- channel_accounts, customer_state and identity_operations reject unknown Business_ID.
- identity_operations tuple mismatch rejects.
- child composite FKs remain intact.
- Business suspend vs account enable concurrency: no account enabled under suspended business.
- suspend vs inbound acceptance: event commits before fence or is rejected after, never partial.
- suspend vs batch claim: new batch blocked; active batch follows owner-selected drain policy.
- suspend vs outbound claim: prior attempting send is not silently cancelled; no subsequent claim.
- reactivation does not auto-enable any account.
- Runtime cannot register/suspend/reactivate or edit Business lifecycle tables.
- Missing Business retention policy blocks content write even if platform policy exists.
- Platform governance write blocks if platform policy absent, even if Business policy exists.
- Business retention composite FK rejects wrong tenant or wrong class.
- Platform and Business purge APIs cannot cross scopes.
- first platform policy bootstrap evidence is verified.
- first-business registry + policy set + audit + lifecycle event commits atomically.
- M006 poll lease/heartbeat/safe-ack disabled behavior and duplicate replay on reactivation.
- exact role-denial/allow matrix for each function and table.

These are future migration-specific tests, not existing PASS evidence. Do not rerun unrelated accepted suites.

## 10. Owner approvals still blocking implementation

- Business_ID issuer, immutable format and import/backfill source.
- Business_Status allowed values, transitions, approval authority and GLOBAL vs BUSINESS_SCOPED Sheet semantics.
- GRACEFUL_DRAIN vs HARD_STOP and whether identity admin is allowed while suspended.
- Exact Business Registry schema/migration ID and placement relative to M005/M006.
- M005 Business and Platform policy class lists, durations, clock starts, expiry actions, holds, metadata retention and external copy rules.
- First platform policy bootstrap evidence and first-business onboarding transaction.
- Composite retention assignment rollout/backfill plan.
- Config history physical store, atomicity, status/version/history semantics and M005 policy requirements.
- Exact role/API/approver separation.
- JSON nested schemas, timezone/locale/currency semantics, legacy source cutover and indexer config disposition.

No decision is inferred or accepted here.

## 11. Current state

Consolidated engineering draft only. No SQL/migration/rollback, table/FK/index, checksum/manifest/CI/PowerShell file, database, role/grant, Business_ID, Sheet/Data_Dictionary/Crosswalk, workflow, credential, Qdrant, Provider/SMS, Docker or runtime state was changed. M001–M004 remain frozen; M005 remains un-authored/unapplied; M006 remains provisional; all Phase 4 operational locks remain unchanged.

## 12. Source documents

- PHASE4_BUSINESS_CONFIGURATION_DECISION_REGISTER_2026-11-17.md
- PHASE4_DEC01_CANONICAL_BUSINESS_REGISTRY_GAP_AND_CONTRACT_DRAFT_2026-11-17.md
- PHASE4_CANONICAL_BUSINESS_REGISTRY_API_AND_MIGRATION_PREFLIGHT_DRAFT_2026-11-17.md
- PHASE1_BUSINESS_ID_TENANT_FK_LINEAGE_MATRIX_DRAFT_2026-11-17.md
- PHASE1_BUSINESS_REGISTRY_MIGRATION_ORDER_AND_M005_BOOTSTRAP_CONTRACT_DRAFT_2026-11-17.md
- PHASE1_BUSINESS_LIFECYCLE_OPERATIONAL_ENFORCEMENT_AND_DRAIN_CONTRACT_DRAFT_2026-11-17.md
- PHASE1_M005_POLICY_CLASS_EXTENSION_BUSINESS_REGISTRY_AND_PHASE4_CONFIG_DRAFT_2026-11-17.md
- PHASE1_M005_PLATFORM_VS_BUSINESS_RETENTION_SCOPE_AND_BOOTSTRAP_CONTRACT_DRAFT_2026-11-17.md
- PHASE1_M005_RETENTION_POLICY_ASSIGNMENT_COMPOSITE_FK_AND_TENANT_ISOLATION_DRAFT_2026-11-17.md
- PHASE4_BUSINESS_CONFIG_HISTORY_M005_RETENTION_AND_ROLE_ALIGNMENT_DRAFT_2026-11-17.md
- PHASE1_ADDITIVE_BUSINESS_REGISTRY_MIGRATION_RELEASE_ENGINEERING_CHECKLIST_DRAFT_2026-11-17.md
- PHASE1_BALE_POLL_ACK_CURSOR_006_DESIGN_2026-11-10.md
- database/migrations/README.md
- database/sandbox/README.md
- .github/workflows/phase1-postgres-validation.yml


## 13. Candidate Business_ID and Business_Status semantics

For a low-risk implementation, a separate candidate now recommends preserving Business_ID as TEXT (matching every reviewed M001–M004 tenant key and existing IDs such as A001), immutable and globally unique, with no silent trim/case/numeric coercion. The candidate Business_Status model is REGISTERED → ACTIVE ↔ SUSPENDED → TERMINATED (TERMINATED terminal), with GRACEFUL_DRAIN as the recommended suspension policy. Exact states, ID generation/import and transitions remain owner-approved. See `PHASE1_BUSINESS_ID_TEXT_FORMAT_AND_LIFECYCLE_STATE_MACHINE_CANDIDATE_DRAFT_2026-11-17.md`.


## 14. Canonical M005 class key catalogue

Use `PHASE1_M005_CANONICAL_RETENTION_RECORD_CLASS_CATALOG_DRAFT_2026-11-17.md` as the single candidate key inventory. The M006 failure ledger key is `provider_poll_failure_detail`; do not create both provider_poll_failure and provider_poll_failure_detail. Platform governance audit remains in the Platform namespace; all message/config/lifecycle/M006/source/catalog classes remain Business-scoped. No durations or dispositions are selected.


## 13. Legacy migration-005 poll-state file is not compatible with the M006 safe-ack contract

Static inspection found `database/migrations/005_phase1_provider_update_poll_state.sql`, which is absent from the current explicit 001–004 README/sandbox/CI manifest. It contains an embedded `005_phase1_provider_update_poll_state` ledger identifier and grants `read_provider_update_poll_state` to `crm_runtime`.

The function reads M003's `provider_update_cursors` and derives its next offset from `last_contiguous_update_id + 1`. If the expected journal item exists but remains `received`, the function reports `journal_pending` and blocks further polling until CRM processing. The current M006 design deliberately separates provider confirmation from business processing through its own `safe_ack_update_id`, advanced only after durable contiguous journal/conflict evidence. These cursor meanings are not interchangeable.

**Recommended disposition for owner review:** quarantine the 005 file as a superseded unmanifested prototype; do not execute it, add it to the runner, rename it directly as M006 or transplant its function. If a poll-state read API is required, re-author it against the M006 poll cursor and safe-ack contract, under the M005-approved retention dependency. Preserve the old file unchanged pending owner decision about archiving/removal. This correction is static-source analysis only; it does not change the approved migration order or authorize DDL.


## 13. Control-plane API and authorization contract addendum — 2026-11-17

The operation-level API surface, trusted actor/Business_ID context, bounded result codes, capability separation and focused security cases are consolidated in `PHASE1_PHASE4_CONTROL_PLANE_API_AUTHORIZATION_AND_ACCEPTANCE_CONTRACT_DRAFT_2026-11-17.md`. It covers Business Registry, channel-account administration, Config revision create/validate/approve/activate/current-read, M005 policy/bootstrap/purge, and M006 poll lease/safe-ack/failure/gap operations.

This is a logical contract only. It does not supersede detailed schema/retention/cursor contracts, decide physical function signatures or role names, or authorize implementation. DEC-15 records the review dependency.


## 14. Questionnaire-only onboarding and internal decision governance — 2026-11-17

The customer interaction model is questionnaire-only. A business owner/respondent receives no platform principal, panel, API, Sheet, database, n8n, credential or provider access. The operator collects a versioned set of business facts/preferences, validates them, creates a proposed business-specific Config, establishes source connections and mapping internally, applies approved rules, runs synthetic tests and controls release.

See `PHASE1_PHASE4_BUSINESS_INTAKE_QUESTIONNAIRE_AND_INTERNAL_DECISION_GOVERNANCE_FRAMEWORK_DRAFT_2026-11-17.md` for the v1 question bank, answer classification, immutable Decision Packet/change procedure and operator-led setup sequence. Treat the former broad "owner decisions" list as two different things: business intake questions that can be answered by the respondent, and internal platform/architecture decisions retained by the platform owner. Respondent confirmation is not a permission, security, retention, provider or production approval.

The questionnaire framework proposes two additional Business-scoped M005 retention classes for durable intake evidence: `business_intake_answer_snapshot` and `business_intake_decision_audit`. They are candidate names only; update the class catalog and owner matrix before production persistence. No TTL or storage target is inferred.
