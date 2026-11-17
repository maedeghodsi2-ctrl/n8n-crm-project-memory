# Canonical Business Registry — API Boundary and Migration Preflight Draft

**Date:** 2026-11-17  
**Status:** DESIGN DRAFT ONLY — NO OWNER APPROVAL / NO IMPLEMENTATION  
**Depends on:** `PHASE4_DEC01_CANONICAL_BUSINESS_REGISTRY_GAP_AND_CONTRACT_DRAFT_2026-11-17.md`, Phase 1 deployment/source-binding contracts, M005 retention decision matrix.  
**Purpose:** Define the minimum operations and migration checks needed to establish canonical Business_ID authority without editing frozen M001–M004.

## 1. Design boundary

The canonical Business Registry is the authority for:
- whether a Business_ID exists;
- which immutable Business_ID identifies one business;
- the business-level lifecycle state and its audited transitions.

It is not:
- a business profile/configuration store;
- a source resource or credential registry;
- a workflow deployment manifest;
- a customer identity map;
- a permission grant simply because a business exists.

The architecture keeps one central control-plane authority for registration and lifecycle, while each business retains its own dedicated workflow bundle materialized from shared templates. This does not create one shared multi-tenant processing workflow and does not require a separate n8n installation per business by default.

## 2. Logical data model (names provisional)

### 2.1 Business registry

Candidate logical entity: `crm_control.business_registry`.

| Logical field | Required behavior | Decision still open |
|---|---|---|
| `business_id` | Primary key, immutable after registration, opaque outside the trusted onboarding boundary | Existing ID format/import vs server-generated format |
| `business_status` | One business-level lifecycle value; only changed through audited transition API | Exact allowed states, transitions and effective semantics |
| `created_at` | Server-generated UTC timestamp | None for source of time; exact actor/evidence linkage open |
| `updated_at` | Server-generated UTC timestamp for registry mutation | Which operations update it |
| `lifecycle_changed_at` | Server-generated UTC timestamp for last lifecycle transition | Stored column vs derived from event ledger |
| `creation_reference` | Safe pointer to onboarding/approval evidence | Evidence schema and retention |

No business name, locale, currency, response tone, customer data, source locator, channel token, credential ID or workflow ID is required to establish the canonical identity row.

### 2.2 Business lifecycle event ledger

Candidate logical entity: `crm_control.business_lifecycle_events`.

Minimum logical attributes:
- immutable event ID;
- Business_ID reference;
- previous and new business lifecycle state;
- operation type;
- trusted actor principal;
- reason;
- approval/evidence reference;
- request/idempotency key;
- server-generated event timestamp;
- result/outcome.

This event ledger must be append-only while retained, with an independently approved retention policy key (candidate: `business_lifecycle_audit`). Its lifecycle/erasure policy must not inherit identity-operation or provider-operation retention by assumption.

### 2.3 Relationships

- `channel_accounts.business_id` → canonical Business Registry.
- Future deployment manifest → Business_ID, deployment revision and pinned template/config/source/credential references.
- Business Profile and Pilot Business Config → Business_ID as a reference only.
- Source connections and source bindings → Business_ID through separately authorized resource registry rows.
- Customer identity and conversation state → Business_ID as tenant scope, after verified account binding.

The source connection registry and workflow deployment manifest remain different entities from the Business Registry.

## 3. Required API operations (logical only)

The API names below are illustrative. Do not treat them as final SQL function names/signatures.

| Operation | Caller capability | Accepted input | Server-side checks | Output / prohibited behavior |
|---|---|---|---|---|
| Register business | Controlled onboarding administrator | Owner-approved registration request, ID-generation/import mode, request idempotency key, evidence reference | Validate authority, duplicate/idempotency key, allowed ID allocation/import policy, required evidence and initial lifecycle state | Canonical Business_ID and registration result. Must not accept a caller-chosen tenant that overrides the approved issuance policy |
| Read business lifecycle | Narrow authenticated internal/admin reader | Business_ID resolved from trusted internal context | Existence, caller scope and field projection | Minimal ID/lifecycle metadata; no secrets or unrelated profile/config data |
| Change business lifecycle | Controlled lifecycle operator/approver | Business_ID, expected current lifecycle version/state, requested transition, reason, evidence/approval reference, idempotency key | Current-state CAS, approved transition graph, approver authority, unresolved-work restrictions if defined, append-only event write and atomic current-state update | One atomic state transition or structured conflict/blocked outcome; no direct table update |
| Resolve Business_ID from verified channel account | Runtime identity resolver | Trusted channel/account identity from authenticated adapter context | Exact enabled/verified channel account; corresponding registered Business_ID; current business eligibility state | Server-derived Business_ID and minimum lifecycle result. Must ignore any Business_ID supplied in body/LLM/customer content |
| Register/verify channel account | Separate channel-account provisioning capability | Business_ID, provider/channel identity evidence, account credential reference through controlled secret binding | Business exists and is eligible for provisioning; provider identity proof; one-account uniqueness; approval and idempotency | Channel account binding. Business existence alone must not mark the provider account verified |
| Read deployment reference | Narrow internal deployment reader | Business_ID from trusted control-plane context | Resolve one approved current deployment/bundle revision | Deployment reference only; does not return arbitrary workflow or credential selectors to the LLM |

No API should let a customer, workflow body or LLM:
- create/register a business;
- select or override Business_ID;
- change business lifecycle;
- attach a channel/source/credential;
- approve or activate configuration;
- alter source bindings or workflow deployment references.

## 4. Lifecycle state design requirements (no enum selected)

Business lifecycle must answer one question only: may this business account/deployment perform its approved operations?

The approved state machine must define:
- all allowed states;
- all allowed from→to transitions;
- whether activation requires channel/source/deployment/config prerequisites;
- who may suspend, reactivate or terminate;
- whether suspension blocks new ingress, background lifecycle processing, sends, source reads, or all of them;
- how already accepted/claimed work drains or enters review;
- what happens to outbound attempts with unknown provider outcome;
- whether termination is reversible;
- effective timestamps, reasons, approver and evidence;
- how a failed transition rolls back without a partial audit/current-state update.

Do not copy values from `Pilot_Business_Config.Status`, `Business_Config_Master.config_status` or deployment-manifest `lifecycle_status`. Those are three different state domains. No candidate enum is adopted by this document.

## 5. Atomicity and idempotency

A lifecycle transition should use one control-plane transaction:
1. Resolve Business_ID from trusted scope.
2. Acquire the business registry row lock or approved per-business lock.
3. Compare expected current revision/state.
4. Validate the exact requested transition and actor permission.
5. Apply any defined drain/hold preconditions before the state change.
6. Append the lifecycle event with unique idempotency key.
7. Update current business lifecycle and timestamp.
8. Commit both event and current row together.
9. Return bounded outcome.

A lost DB response followed by exact retry must return the original committed outcome, not create a duplicate lifecycle transition. Stale state must return a conflict and must not overwrite a newer state.

## 6. Least-privilege/API separation

Do not reuse `crm_migrator` as a routine business administrator. Its current purpose is controlled migration/operator operations.

The future privilege matrix must separately address:
- schema owner / DDL;
- migration executor;
- business onboarding administrator;
- business lifecycle operator/approver;
- channel account provisioner/verifier;
- runtime tenant resolver;
- deployment administrator;
- read-only auditor;
- M005 retention worker.

The actual principal/role names are not selected. The final design must:
- revoke direct table access from runtime and ordinary application principals;
- expose only exact reviewed SECURITY DEFINER functions where appropriate;
- use a fixed safe search_path;
- avoid blanket future-function grants;
- bind caller authority to authenticated database/session identity, not a caller-provided actor string;
- prevent the same actor from both requesting and approving a sensitive transition unless an approved policy explicitly permits it;
- include exact function signatures in grants and rollback;
- ensure config reads do not return full history to normal runtime or external AI.

## 7. M005 and audit retention dependencies

If `business_lifecycle_events` is implemented:
- add an explicit `business_lifecycle_audit` retention class to the M005 owner decision matrix;
- approve duration, clock start, expiry action, legal-hold scope, minimum retained metadata and evidence-reference handling;
- no default or inherited retention duration;
- M005 fail-closed acceptance must apply before durable lifecycle audit writes are enabled.

Business registry master row retention and lifecycle event audit retention are separate. Do not delete the canonical Business_ID row simply because lifecycle events or configuration snapshots expire.

## 8. Additive migration preflight (no SQL prepared)

M001–M004 are frozen. A new additive migration package must not begin before the owner approves Business_ID issuer/format, lifecycle semantics, audit retention, migration placement relative to M005/M006 and exact privileges.

Preflight before adding a registry FK to `channel_accounts`:

1. Inspect only the approved disposable target or explicitly authorized database; never query or alter `crm_state` during design review.
2. Capture the actual target schema/migration ledger/checksums and verify the expected M001–M004 version without changing it.
3. Count channel-account rows by Business_ID and check NULL/empty/whitespace, duplicate or malformed values under the approved ID policy.
4. Obtain the authoritative list of existing Business_IDs from the owner-approved provisioning source; do not create registry rows by blindly selecting distinct Business_IDs from channel_accounts.
5. Reconcile every channel account to exactly one approved business record; produce an orphan/ambiguous report before any FK validation.
6. Confirm business lifecycle values and pending channel-account activation rules under the approved state machine.
7. Confirm retention policy references exist for business lifecycle audit and any other newly durable record classes.
8. Confirm role owners and exact function grants, with no runtime direct DML/DDL.
9. In an isolated PostgreSQL 17 sandbox, test additive apply, backfill, FK validation, duplicate/orphan rejection, idempotent API replay, stale lifecycle transition, role denial/allow tests, concurrency and rollback.
10. Only after successful review and explicit authorization, apply the additive migration to the approved target; read back constraints, indexes, rows, grants and checksums.

No production migration number, file name or SQL is chosen in this draft.

## 9. Decision items to add under DEC-01

- DEC-01A: Control-plane Business_ID issuance authority and format/import strategy.
- DEC-01B: Business lifecycle states, transitions, effective behavior and approval authority.
- DEC-01C: Physical registry table and relationship/FK to channel_accounts.
- DEC-01D: Business_Profile GLOBAL vs Pilot_Business_Config BUSINESS_SCOPED semantics.
- DEC-01E: Business lifecycle audit event schema, M005 retention and legal-hold rules.
- DEC-01F: Exact least-privilege API/principal matrix and operational caller identities.
- DEC-01G: Migration placement relative to M005/M006 and controlled backfill/preflight.

These sub-items expand DEC-01; they do not add new live approvals or imply that any one sub-item has been accepted.

## 10. Current state

Design only. No Business_ID row, registry table, lifecycle event, SQL migration, FK, index, role, grant, credential, Data_Dictionary/Crosswalk edit, Google Sheet value, workflow, source binding, Qdrant point, Provider/SMS operation, Docker change or runtime update was made.

## 11. Source artifacts

- `PHASE1_BUSINESS_DEPLOYMENT_CONFIGURATION_CONTRACT_2026-11-11.md`
- `PHASE1_BUSINESS_TEMPLATE_INSTANCE_AND_SCALING_DESIGN_2026-11-11.md`
- `PHASE1_BUSINESS_SOURCE_BINDING_DESIGN_2026-11-10.md`
- `PHASE1_M005_RETENTION_OWNER_DECISION_MATRIX_2026-11-10.md`
- `PHASE1_BALE_POLL_ACK_CURSOR_006_DESIGN_2026-11-10.md`
- `database/migrations/001_phase1_canonical_runtime_schema.sql`
- `database/migrations/002_phase1_atomic_runtime_functions.sql`
- `database/migrations/003_phase1_provider_update_ordering.sql`
- `database/migrations/004_phase1_identity_lifecycle.sql`


## 12. Tenant-root FK inventory addendum

The static M001–M004 table scan shows that the additive Business Registry migration must cover more than `channel_accounts`:

- `crm_control.channel_accounts.business_id`: direct Business Registry FK required.
- `crm_runtime.customer_state.business_id`: direct Business Registry FK required; a customer-state record may exist without a channel identity, but not without a registered Business_ID.
- `crm_identity.identity_operations.business_id`: direct Business Registry FK required. M004 currently stores repeated business/channel/account scope beside an `identity_id` FK without a composite consistency FK. Review and, only through a later additive migration after preflight, consider enforcing that the identity_id belongs to the same business/channel/account tuple. M004 remains frozen.

The remaining child tables in M001/M003 generally inherit tenant validity through composite FKs to channel_accounts, conversation_state, inbound_messages, response_batches, customer_state or provider cursors. The final migration should include a table-by-table FK lineage map and should not add redundant FKs blindly.

Preflight must reconcile Business_ID values from all three existing roots, not just channel_accounts. Never populate the canonical Business Registry automatically from operational table values; reconcile against an owner-approved authoritative onboarding/import list.


## 13. Business suspend/reactivate API interaction with existing runtime

For the recommended GRACEFUL_DRAIN behavior, the Business Registry suspension operation must set every currently enabled channel account to `enabled=false` in the same transaction as the lifecycle state/event update. Existing M002/M003 APIs then block new inbound, new provider updates, new batch claims and new outbound claims. Exact replays and provider outcome/receipt reconciliation remain available. Already active conversation batches may drain; they must not be described as hard-stopped.

M006 first-version contract must require verified+enabled account for poll lease claim, refuse heartbeat renewal and safe-ack advancement after disablement, but continue to allow exact lease release. This prevents a suspended business from continuing provider polling. Details are in the M006 review addendum and `PHASE1_BUSINESS_LIFECYCLE_OPERATIONAL_ENFORCEMENT_AND_DRAIN_CONTRACT_DRAFT_2026-11-17.md`.

Reactivation changes Business_Status only. It does not set any `channel_accounts.enabled=true`; each channel account requires a separate exact enablement/readiness authorization so independently disabled accounts are not accidentally re-enabled.


## 14. Suspension race and independent contact-permission boundary

The operational lifecycle contract is `PHASE1_BUSINESS_LIFECYCLE_OPERATIONAL_ENFORCEMENT_AND_DRAIN_CONTRACT_DRAFT_2026-11-17.md`. It clarifies that channel-account disablement stops new claims, not an outbound attempt already returned as `attempting`; that pre-authorized attempt may still reach the provider and remains subject to exact outcome/receipt reconciliation. M006 polling has the same in-flight lease/request boundary. A hard stop requires a separate sender/poller dispatch fence and cannot recall a request already accepted by a provider.

Business suspension must not mutate per-contact permission/consent state. It is not an opt-out command and does not replace the Phase 4 contact-level permission/START-STOP handling. Business_Status, channel-account enabled, contact permission, provider/template eligibility and actual send-attempt state remain independent gates.
