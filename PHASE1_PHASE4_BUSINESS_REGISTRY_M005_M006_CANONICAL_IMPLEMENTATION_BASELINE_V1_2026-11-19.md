## SUPERSEDING SCOPE DECISION — M006 deferred from initial V1

M006 poll safe-ack is conditional on a polling receive adapter or provider-mode cutover. The current initial Phase 1 receive mode is webhook. Build `004a_business_registry` + M005 now; do not block the rest of Phase 1/Phase 4 or durable webhook integration on M006. Keep M006 design unchanged as future contract; implement it after M005 only if polling is introduced. Fix webhook durability through commit-before-ack on the durable inbound API, not by switching transports.

---
## SUPERSEDING ENGINEERING DEFAULTS — 2026-11-20

The platform owner has instructed engineering to choose routine technical defaults from the existing architecture and structural constraints, selecting the simplest effective V1 without removing required capability. This document's older wording that sends routine A1–A6 settings, retention tiers, role names or migration labels back to the owner is superseded by `PHASE1_PHASE4_ENGINEERING_DEFAULTS_AND_SIMPLIFICATION_DECISIONS_V1_2026-11-20_FA.md`.

Do not ask the owner to complete a technical decision form. Use the selected defaults in that addendum. Only evidence-dependent items (especially a trusted legacy Business_ID import manifest) or a real external legal/business requirement remain gates. No live migration, purge, source access, production activation or provider send/receive is implied.

---
# Phase 1 + Phase 4 — Canonical Business Registry, M005 Retention and M006 Polling Baseline v1

**Date:** 2026-11-19  
**Status:** CONSOLIDATED ENGINEERING BASELINE — DOCUMENTATION COMPLETE; PHYSICAL APPROVAL / IMPLEMENTATION GATES REMAIN OPEN  
**Scope:** Canonical Business_ID authority, business lifecycle, tenant-root integrity, first-business bootstrap, M005 Business/Platform retention, M006 poll safe-ack dependency, least privilege and migration release engineering.  
**Authority:** `PHASE1_PHASE4_CANONICAL_SHARED_RUNTIME_CONTRACT_V1_FINAL_2026-11-18.md`

> This document is the single implementation-facing reconciliation for Package A. It supersedes conflicting *recommendation wording* in earlier drafts, but it does not convert candidate states, retention values, SQL signatures, roles, or migration IDs into owner-approved physical schema. No SQL, migration, manifest, database, role, grant, workflow, Sheet, provider or runtime change is authorized by this document.

---

## 1. Executive decision

The canonical architecture requires one PostgreSQL Control Plane Business Registry to establish the authoritative identity and lifecycle of each Business_ID. Static review of the committed M001–M004 migration sources confirms that no such registry or Business_ID issuance API is physically defined there. Existing channel-account rows contain Business_ID text, but that is a reference value, not proof that the business was registered by an authoritative issuer.

**Recommended additive dependency chain:**

`M001 → M002 → M003 → M004 → additive Business Registry prerequisite → M005 retention → M006 poll safe-ack → later Source Binding / Source Sync registry`

The responsibilities remain separate:

- **Business Registry:** canonical Business_ID and business lifecycle only.
- **M005:** Business-scoped and Platform-scoped retention policies, exact row assignments, hold/disposition controls and purge governance.
- **M006:** provisional provider poll lease, independent safe-ack watermark, sanitized failure/operation evidence and poll recovery.
- **Source Binding / Source Sync Registry:** later resource authority and source lifecycle; it does not issue Business_ID.
- **Business Profile / Behavior Config:** factual profile and versioned behavior configuration; neither is a tenant issuer or resource permission registry.
- **Workflow Deployment Manifest:** references the canonical Business_ID and approved dedicated business bundle; it is not the tenant identity authority.

M001–M004 are frozen. The new Business Registry prerequisite is separate from M005 and M006 in this design. The working migration label `004a_business_registry` is recommended to avoid renumbering the frozen 001–004 chain and preserve the intended M005/M006 responsibilities, but it is **not a finalized manifest ID** until the migration owner approves it and the entire explicit runner/rollback/checksum/CI set is updated together.

## 2. Authority and lifecycle boundaries

### 2.1 Business Registry is a root identity record, not a business profile

Candidate physical object: `crm_control.business_registry`.

It owns only:
- whether a canonical Business_ID exists;
- immutable Business_ID identity;
- current business lifecycle state and monotonic lifecycle version;
- server-generated creation/update/lifecycle timestamps;
- bounded creation/onboarding evidence references.

It must not store:
- owner-provided business description/category, profile facts, locale/timezone or currency;
- Config JSON, source locators, spreadsheet/tab IDs, Qdrant collection names or source principals;
- channel credentials, OAuth tokens, provider/template entitlements or API keys;
- workflow IDs, deployment versions or resource binding details;
- customer data, contact consent/opt-in state, prices or inventory rows;
- retention durations or arbitrary retention class selectors.

The Registry is the central control-plane identity authority. It does **not** introduce one shared multi-tenant business-processing workflow. Each Business_ID still receives its own dedicated workflow bundle materialized from shared versioned templates.

### 2.2 Authority planes remain distinct

| Plane | Authority | What it does not grant |
|---|---|---|
| Business identity/lifecycle | PostgreSQL Business Registry | channel verification, Config approval, source access, customer consent or deployment activation |
| Channel account | Verified channel-account binding | Business_ID issuance, source authorization or customer opt-in |
| Business Profile | Verified business facts and operator-approved open text | resource locator, credential, permission or workflow switch |
| Behavior Config revision | Immutable, validated/approved business behavior snapshot | source access, external-AI access, consent or provider entitlement |
| Resource / Authorization Registry | Exact source binding, resource, principal, operation and field permissions | Business_ID issuance or Config ownership |
| Workflow Deployment Manifest | Approved dedicated bundle/template/revision binding | tenant selection from webhook or LLM content |
| Customer permission | Per-contact/channel consent state | Business activation or business lifecycle transition |
| Retention policy | Exact Business or Platform policy namespace | cross-tenant fallback or source permission |

The Business respondent remains questionnaire-only. No external business-owner login, panel, API, Google Sheets, PostgreSQL, n8n, credential or role is provisioned. Business facts/preferences are collected through the bounded questionnaire and translated internally. Respondent confirmation is not approval of platform privileges, retention rules, schema, migrations, provider entitlements or release.

## 3. Business_ID contract

### 3.1 Canonical type and identity semantics

**V1 engineering recommendation:** retain `TEXT` as the canonical Business_ID type.

- Globally unique in the Control Plane and immutable after registration.
- Opaque; never encode business name, phone, address, country, channel, category or a secret.
- Issued or imported only by a trusted onboarding/control-plane operation.
- Reject NULL, empty and whitespace-only values.
- Do not silently trim, uppercase, lowercase, numerically coerce or rewrite an identifier.
- Compare exact canonical text under one deterministic database collation.
- Preserve verified legacy identifiers such as `A001` exactly when an approved import mapping proves their identity.
- Never create registry rows by selecting distinct strings from operational tables, customer Sheets or model output.
- Never reuse an identifier after termination.
- No normal API renames/re-keys a Business_ID. A merge/replacement is a separately audited migration with explicit reference and deployment mapping.

The exact allowed character/length pattern and generation algorithm remain an implementation-owner choice. Do not invent a UUID-only conversion or semantic prefix in DDL. If a new opaque generator is selected, it must emit TEXT and be versioned at the trusted issuer boundary.

### 3.2 Candidate minimum Registry row

| Logical field | Contract | Status |
|---|---|---|
| `business_id` | TEXT primary key, immutable, exact-match | type/immutability recommended; physical DDL open |
| `business_status` | controlled lifecycle value, never free-form caller text | lifecycle set below is the V1 recommendation; approval pending |
| `lifecycle_version` | monotonic BIGINT compare-and-swap version, initialized explicitly | semantics decided; physical constraints open |
| `created_at` | server-generated UTC instant | semantics decided |
| `updated_at` | server-generated UTC instant | update trigger/API coverage to define |
| `lifecycle_changed_at` | server-generated UTC instant for latest lifecycle transition | row-vs-ledger derivation to finalize |
| `creation_reference` | safe pointer to approved onboarding/import evidence; no secrets | requiredness/shape open |
| `created_by_principal_ref` | server-resolved actor/principal reference | identity mapping and physical shape open |

Do not add a redundant full lifecycle event payload to the Registry master row. Immutable event history belongs in the separate lifecycle ledger governed by M005.

## 4. Business lifecycle V1 recommendation

The earlier four-state model and the later fast-track five-state recommendation are reconciled as follows: use five explicit states in the V1 design because offboarding has distinct operational work, but never treat OFFBOARDING as permission to purge immediately.

| State | Meaning | Runtime eligibility |
|---|---|---|
| `REGISTERED` | canonical Business_ID exists; setup/approval is incomplete | non-operational; no channel account may be enabled |
| `ACTIVE` | business is eligible to request approved operations | business-level gate only; each account/source/Config/deployment still needs its own gate |
| `SUSPENDED` | operations are paused under the suspension fence | no new admissions/claims; permitted in-flight work follows GRACEFUL_DRAIN |
| `OFFBOARDING` | controlled closeout, source/provider disconnection, retention and hold review | same operational fence as SUSPENDED; no immediate purge |
| `TERMINATED` | normal business operation is permanently closed | terminal; no normal reactivation and no physical deletion |

### 4.1 Recommended transition graph

- `REGISTERED → ACTIVE`: only after the required platform/business governance and onboarding readiness checks pass.
- `REGISTERED → OFFBOARDING`: cancel an incomplete onboarding through an audited operation.
- `ACTIVE → SUSPENDED`: audited suspension using GRACEFUL_DRAIN.
- `ACTIVE → OFFBOARDING`: same operational fence, with controlled offboarding started.
- `SUSPENDED → ACTIVE`: explicit reactivation after readiness re-check; **does not re-enable any channel account**.
- `SUSPENDED → OFFBOARDING`: controlled permanent closeout.
- `OFFBOARDING → TERMINATED`: only after required external-resource, legal-hold, source-disconnection and retention obligations are resolved.
- `TERMINATED`: terminal in normal APIs; no outgoing transition.

Invalid transitions, missing authority, stale lifecycle version, unresolved required hold or missing retention policy fail closed. No implicit transition is inferred from Config status, workflow activation, Sheet row presence or customer message.

### 4.2 GRACEFUL_DRAIN is the V1 suspension mode

Use GRACEFUL_DRAIN rather than HARD_STOP because the existing Phase 1 runtime already has bounded graceful behavior and an external request already claimed for dispatch cannot be recalled reliably.

The additive suspension transaction must:
1. Lock the Business Registry row and validate the expected `lifecycle_version` and legal transition.
2. Lock all channel-account rows for that Business_ID in a deterministic stable order.
3. Set every currently enabled account to `enabled=false`; preserve verification status, provider identity and credential reference.
4. Append the Business lifecycle event with the exact active `business_lifecycle_audit` retention assignment.
5. Change Business_Status and increment `lifecycle_version`.
6. Commit the account fence, lifecycle state and audit event atomically, or roll everything back.

Expected behavior:
- New inbound acceptance and new provider Update admission are blocked after the account disable fence; exact replay remains idempotent where the existing API explicitly supports it.
- New conversation/provider batch claims are blocked when no already-active batch exists.
- Existing M002 active conversation batches may be reclaimed/continued under their existing batch lease semantics; they may finish internal state/result work.
- A pending Outbox intent is held; no new outbound attempt may be claimed after disablement.
- An outbound attempt already claimed as `attempting` may still reach the provider. Do not call it cancelled and do not automatically resend an unknown result.
- Provider outcomes and delivery/read receipts remain reconcilable under their existing verified-account rules.
- M003 provider-update batches already claimed before disablement are not newly claimable/reclaimable after the account is disabled. Their exact in-flight finalization behavior must be covered by the additive concurrency test; do not claim general draining unless the exact lease/finalize path proves it.
- For M006, no new poll lease, heartbeat or safe-ack progression after account disablement. An already in-flight HTTP request cannot be recalled; only narrowly scoped sanitized diagnostic/release handling for its exact lease generation may be allowed.
- Business lifecycle never changes customer/contact consent. «توقف» remains effective; Business activation never manufactures «شروع».

HARD_STOP is not part of V1. It would require a broader fence across already-claimed state commits, result/outbound attempts, provider outcome reconciliation, poll request races and identity operations. Do not advertise account disablement alone as hard cancellation.

### 4.3 Reactivation and account enablement are separate operations

Business reactivation only changes the Business lifecycle state after checks pass. It does not set `channel_accounts.enabled=true`.

A separate exact channel-account enable operation requires:
- Business_Status = ACTIVE;
- the exact channel account exists and is independently verified;
- credential/secret binding readiness is proven without returning the secret;
- required Business retention policy classes are active;
- current approved Config revision and required resource/template/provider gates are valid;
- explicit authorized actor and audit/idempotency evidence;
- the exact selected channel account only.

Independently disabled accounts remain disabled. Business existence or ACTIVE status does not verify a provider account.

## 5. Tenant-root FK and identity consistency contract

Static inspection of the committed M001–M004 source identifies three tenant roots that need direct Business Registry reference controls:

| Existing object | Current gap | Required additive control |
|---|---|---|
| `crm_control.channel_accounts` (M001) | `business_id` participates in composite PK but has no Business Registry FK | direct FK to `business_registry.business_id` |
| `crm_runtime.customer_state` (M001) | PK is `(business_id, customer_id)`; no Business Registry parent FK | direct FK to Business Registry; do not require a channel account because customer state may be imported/created under a registered business independently |
| `crm_identity.identity_operations` (M004) | stores Business_ID/channel/account alongside identity_id, but identity_id FK alone does not bind the repeated tuple | direct Business Registry FK plus an additive composite identity/scope consistency FK |

For `identity_operations`, the additive constraint should reference a unique candidate key on `customer_channel_identities(identity_id, business_id, channel, channel_account_id)`. Preflight every current operation row for exact tuple equality first. M004 stays byte-for-byte frozen; no edit to its SQL/checksum is permitted.

All direct business-root relationships use non-cascading deletion semantics such as RESTRICT/NO ACTION. Business termination is a lifecycle operation, not a DELETE. Existing child composite-FK chains remain intact. Do not add redundant direct Business Registry FKs to every child table without a demonstrated scope-integrity requirement.

### 5.1 Required import/backfill preflight

Before validating the new root FKs:
1. Verify the exact 001–004 migration ledger IDs/checksums in the approved target.
2. Obtain an authoritative Business_ID registration/import manifest from the trusted provisioning source, with approval/evidence references.
3. Inspect only the necessary distinct tenant identifiers and counts in the approved disposable target; do not expose channel tokens, customer payloads or unnecessary provider identifiers.
4. Reconcile every Business_ID in channel_accounts, customer_state and identity_operations to exactly one manifest/Registry row.
5. Validate identity_operations composite tuple equality against customer_channel_identities.
6. Stop on any missing, duplicate, malformed or ambiguous mapping.
7. Seed/import canonical Business Registry rows under the approved process, then add/validate FKs.
8. Never use operational-table DISTINCT values, Business_Profile/Pilot_Business_Config Sheet rows, names, LLM output or questionnaire responses as the Business_ID issuer.

This is a static design preflight. No live PostgreSQL row count or actual production Business_ID inventory was inspected in this task.

## 6. Lifecycle event ledger and atomic state change

Candidate object: `crm_control.business_lifecycle_events`. Its creation and write activation belong to M005 so every event has its own Business retention assignment.

Minimum logical event content:
- immutable event reference;
- Business_ID;
- previous/new Business_Status;
- operation/transition key;
- trusted actor principal reference;
- reason code;
- approval/evidence reference where policy requires;
- idempotency key and request fingerprint;
- server-generated UTC occurrence time;
- exact `retention_policy_id` assigned to `business_lifecycle_audit`.

The event table must be append-only while retained. A normal transition commits only with its event and exact policy assignment in the same database transaction. No direct runtime UPDATE/DELETE is permitted.

For every registry mutation:
- actor identity is derived from authenticated DB/session principal or an independently verified control-plane identity mapping;
- a body-supplied actor name, approver label, Boolean approved flag or evidence URL is not authority;
- an admin-supplied Business_ID is still subject to server-side authorization for that business;
- runtime tenant scope is derived from verified channel-account plus protected deployment binding, never from webhook body, customer text, Sheets, model output or the workflow name;
- same scoped idempotency key + same fingerprint returns the original result;
- same key + changed fingerprint returns conflict/review and never overwrites the original event;
- `expected_lifecycle_version` is mandatory for transitions; concurrent stale changes return `version_conflict`;
- one API operation is one PostgreSQL transaction. n8n must not split BEGIN/COMMIT across nodes.

Exact SQL function names/signatures, role names, actor mapping and request/approver split remain subject to the physical authorization package.

## 7. M005 — strict Business vs Platform retention namespaces

### 7.1 Business retention namespace

Keep `crm_control.retention_policies` strictly Business-scoped:
- Business_ID NOT NULL, direct FK to Business Registry;
- fixed `record_class`;
- positive explicit duration and immutable policy version;
- server/owner-approved clock-start event;
- explicit expiry disposition and retained metadata;
- legal-hold applicability and effective interval;
- approval principal/evidence reference.

Required candidate constraints:
- primary key on `policy_id`;
- unique `(policy_id, business_id, record_class)` for row-assignment FK;
- unique `(business_id, record_class, policy_version)`;
- at most one approved active/effective policy per Business_ID + record class using an exact state/interval constraint;
- no policy row for unknown Business_ID;
- no implicit default/unlimited retention;
- missing, inactive, expired, unapproved, held/unknown-hold or wrong-scope policy blocks the governed write/purge.

### 7.2 Platform retention namespace

Use a separate platform-only namespace/table, recommended `crm_control.platform_retention_policies`, for `retention_governance_audit`.

- No Business_ID column in the platform policy row.
- Fixed allowlisted Platform record classes only.
- Separate Platform policy resolver, admin capability, purge/hold path and audit projection.
- A Platform governance audit event may carry optional `affected_business_id` for reference, but its retention scope remains Platform.
- Never use a fake/system Business_ID.
- A Platform policy can never satisfy a missing Business policy and a Business policy can never satisfy a Platform audit write.

### 7.3 Composite row assignment — non-negotiable

A simple FK on `retention_policy_id` alone is insufficient. Every Business-scoped retained row must bind the exact same Business_ID and record class:

```sql
FOREIGN KEY (retention_policy_id, business_id, retention_record_class)
REFERENCES crm_control.retention_policies (policy_id, business_id, record_class)
```

The row's `retention_record_class` must be a fixed table-to-class constant or a constrained allowlisted value, never selected by an LLM/caller. The Business policy table must expose a UNIQUE candidate key on `(policy_id, business_id, record_class)`.

Platform governance rows use only a separate `platform_policy_id + platform_record_class` assignment. No cross-scope FK/fallback is permitted.

### 7.4 Canonical candidate class keys

Use `PHASE1_M005_CANONICAL_RETENTION_RECORD_CLASS_CATALOG_DRAFT_2026-11-17.md` as the single candidate class-key inventory. The canonical M006 sanitized poll-failure key is **`provider_poll_failure_detail`**; the older `provider_poll_failure` label is superseded and must not be duplicated.

Business-scoped classes include (conditional classes are required only when their corresponding capability stores the data):
- `business_lifecycle_audit`;
- `business_config_revision_snapshot`;
- `business_config_revision_audit`;
- conditional `business_config_projection`;
- `provider_poll_failure_detail`;
- `provider_poll_operation_audit`;
- source receipt/binding/sync and catalog projection classes;
- the existing message/provider/customer-state/conflict/identity classes;
- candidate `business_intake_answer_snapshot` and `business_intake_decision_audit` if durable questionnaire answers/decisions are stored.

Platform-scoped class:
- `retention_governance_audit`.

The two intake classes are candidates, not frozen production classes. No class duration, clock start, expiry disposition, legal-hold duration or raw answer retention is inferred here. Update the canonical class catalog before any persistent intake write is designed.

### 7.5 First platform policy bootstrap

The first platform retention policy cannot be audited by a policy that does not yet exist. The one-time bootstrap must be evidenced by the explicitly approved migration artifact plus `schema_migrations` ledger record (or another separately approved bootstrap channel). Once the first platform policy is installed and verified, every later policy/hold/disposition/purge governance event uses it.

Whether the migration artifact + migration ledger is sufficient proof for that one bootstrap event remains an explicit platform-governance approval. Do not silently retain governance audit forever or use a fake tenant.

## 8. First-business bootstrap — resolve the retention cycle

A Business lifecycle event must have an active Business retention policy. But M005's Business policy row itself requires an existing canonical Business_ID. The correct first-business bootstrap is one controlled transaction **after the Registry prerequisite and M005 structures are installed, and after the first Platform retention policy has been seeded and verified**:

1. Authenticate the trusted platform onboarding principal; validate request idempotency, allowed create/import mode and required approval/evidence.
2. Allocate a new opaque Business_ID or import an existing one exactly under the approved import manifest.
3. Insert the Business Registry master row in `REGISTERED` state with lifecycle version initialized explicitly.
4. Insert the complete initial Business retention policy set required for the base platform and the approved features/bundle. Include `business_lifecycle_audit`; add config/source/catalog/intake classes only when those capabilities store the corresponding records.
5. Record policy administration/activation events in `retention_governance_audit` using the already-active Platform policy. The audit is Platform-scoped; affected_business_id may reference the new Business.
6. Append the initial `BUSINESS_REGISTERED` lifecycle event under the just-created Business `business_lifecycle_audit` policy.
7. Validate that every required class for the requested capability set has exactly one approved active policy and no duplicate/ambiguous active version.
8. Commit Business row + initial Business policies + Platform governance audit entries + initial Business lifecycle event atomically. If any prerequisite fails, roll back all of these changes.
9. Keep the business non-operational until the separate ACTIVE transition and channel/config/resource/deployment readiness checks pass.

No customer message, live provider request, profile/config snapshot, source row or Outbox item is accepted during bootstrap. No Platform policy fallback is allowed for the first Business lifecycle event.

A pre-seeded/imported Registry row created before M005 for controlled reconciliation remains non-operational and cannot use ordinary lifecycle transition APIs until the required Business retention policy exists. The first-business online bootstrap is not an exception to the policy gate.

## 9. Control Plane API contract and capability boundaries

The following are operation labels, not final SQL function names/signatures:

| Operation | Trusted capability | Required invariants |
|---|---|---|
| Register / import Business | restricted onboarding administrator | authenticated issuer; approved create/import mode; uniqueness; request idempotency; evidence; exact import manifest; initial policy bootstrap when operational onboarding is used |
| Read Business status | narrow admin/audit reader | actor scope and field projection; return minimal identity/lifecycle data only |
| Request lifecycle transition | lifecycle requester | authorized Business scope; valid requested transition; expected lifecycle version; reason; idempotency key |
| Approve/apply lifecycle transition | separate lifecycle approver/activator by default | independent approver principal; current state/version CAS; exact policy and readiness gates; atomic account disable + event + state change when suspending |
| Provision/verify channel account | separate channel-account provisioner/verifier | business exists and eligible for provisioning; exact provider identity proof; secret binding; verification evidence; does not auto-enable |
| Enable exact account | channel enable authority | Business ACTIVE; account verified; required policy/config/credential/provider/template gates; explicit actor/evidence; one account only |
| Disable/retire account | channel-account administrator or controlled lifecycle transaction | exact account; reason/idempotency; preserve cursor/history and late outcome reconciliation |
| Administer Business retention policy | Business retention administrator | exact Business_ID + fixed class; immutable approved version; positive duration; no table/class injection |
| Administer Platform retention | Platform retention administrator | Platform class only; separate policy/bootstrap evidence; no tenant content fallback |
| Execute retention purge | separate Business or Platform retention executor | approved policy version; expiry; exact scope; hold check; bounded/idempotent run and audit |

Actor identity always comes from the authenticated session/principal or verified control-plane assertion. A free-form actor string, caller-chosen role, approval Boolean, supplied evidence URL or Business_ID alone does not prove authority.

One administrative Business_ID parameter must be authorized server-side against the authenticated principal's scope. For normal runtime, Business_ID is derived by the trusted adapter/control-plane from verified channel-account and dedicated deployment binding. Any conflict across accepted inbound, account registry and deployment manifest enters review.

### 9.1 Physical privilege model

Logical capabilities (physical role names still open):
- `crm_owner`: existing NOLOGIN object/schema owner only; no runtime login or routine admin use.
- `crm_migrator`: only the exact approved migration/deployment path and explicitly existing operator functions; do not infer broad Business lifecycle, Config or retention rights.
- `crm_runtime`: exact existing runtime API functions plus only separately approved future read/processing functions; no direct DML/DDL, registration, lifecycle, retention or platform governance administration.
- Business onboarding administrator.
- Business lifecycle requester and separate approver.
- Channel-account provisioner, verifier and enabler.
- Business retention administrator/executor.
- Platform retention administrator/executor.
- Restricted audit reader.
- Poll runtime and provider-ingress operator only after M006 identity split is approved.

Exact principal names, authentication mapping, role membership and grants remain open. Requirements:
- Revoke PUBLIC by default.
- Grant only exact reviewed function signatures.
- Fixed search_path and schema-qualified objects for SECURITY DEFINER functions.
- No blanket `GRANT EXECUTE ON ALL FUNCTIONS`, future-function grant or runtime direct table SELECT/DML/DDL.
- Config, lifecycle, resource authorization, consent, provider delivery and retention administration remain separate capabilities.
- Identity mutation during SUSPENDED/OFFBOARDING is not inherited from M004; default-deny new identity mutation until its narrow incident/review rule is approved. Read-only investigation may use a bounded audit projection.

## 10. Migration and release engineering contract

### 10.1 Recommended migration responsibilities

| Recommended order | Working responsibility | Must not absorb |
|---|---|---|
| M001–M004 | Existing frozen base/runtime/provider/identity migrations | No changes or checksum rewrites |
| `004a_business_registry` (working label only) | canonical Business Registry, root FKs, identity tuple FK preflight and minimum safe registration/status representation | M005 retention policy values/audit bootstrap; Config JSON; Resource Binding registry |
| M005 | Business and Platform retention namespaces, class catalog, composite row assignment, holds/disposition/purge and lifecycle audit storage | Business ID issuance as a hidden side effect; polling cursor/safe-ack |
| M006 | independent provider poll cursor/lease/safe-ack, sanitized failure and poll-operation audit | M003 processing cursor reuse; retention policy; Business_ID issuance |
| later | Source Connection / Source Binding / Source Sync registry | Canonical Business Registry authority |

The exact schema_migrations IDs and filenames remain pending the migration owner. The working label is not authorization to create a file or alter the explicit manifest.

### 10.2 The existing migration toolchain is explicit, not auto-discovered

Verified repository facts:
- `Apply-Phase1Migrations.ps1` explicitly lists 001–004.
- `Rollback-Phase1.ps1` explicitly reverses 004→001 and verifies installed checksums.
- `Sandbox.Common.ps1` hard-codes paths, expected normalized SHA-256 values and installed migration list.
- `Verify-Phase1MigrationFiles.ps1` delegates to the explicit verifier.
- `Run-Phase1SmokeTests.ps1` has an explicit fixture list.
- `.github/workflows/phase1-postgres-validation.yml` duplicates the checksum list, apply order, expected migration count, smoke fixtures and reverse rollback in both PostgreSQL jobs; it also checks Windows PowerShell 5.1 and PowerShell 7 parsing/checksum behavior.
- The runner does not auto-discover every SQL file. Adding a file alone does not make it part of Apply/Rollback/CI.

Once all physical decisions are accepted, update as one reviewed set:
1. new additive migration + matching guarded rollback;
2. `Sandbox.Common.ps1` exact ID/path/checksum/ledger arrays;
3. Apply exact order (new registry immediately after 004, M005, then M006);
4. Rollback exact reverse order and reference-preservation guards;
5. smoke-test runner and focused test fixtures;
6. checksum-only verifier;
7. both PostgreSQL jobs (checksums, apply order, expected count, smoke, reverse rollback and clean-schema verification);
8. migration/sandbox READMEs and checkpoint files.

Never use wildcard discovery. Never partially update only some of the manifests. A manifest mismatch must fail preflight.

### 10.3 Legacy unmanifested file — explicit warning

The repository contains `database/migrations/005_phase1_provider_update_poll_state.sql` with an embedded ledger identifier `005_phase1_provider_update_poll_state`. It is absent from the current explicit 001–004 Apply/Rollback/CI manifest and is **not** the approved M005 retention migration.

Static review shows its `read_provider_update_poll_state` derives its next offset from M003's processing cursor and returns `journal_pending`/blocks polling while the expected journal row is still `received`. The M006 design deliberately separates provider safe-ack from downstream CRM processing and uses a separate poll lease/generation and sanitized failure/operation evidence.

Disposition:
- do not execute the legacy file;
- do not add it to any runner/manifest;
- do not rename it directly to M006;
- do not transplant its M003-cursor logic into M006;
- preserve it unchanged and outside the approved chain until the migration owner records archive/removal disposition;
- re-author any required M006 poll-state read against the M006 safe-ack cursor.

### 10.4 Sandbox rehearsal

Run 1 — disposable PostgreSQL 17.11 tmpfs target:
- checksum verify without Docker first;
- start isolated sandbox on loopback only, with container-local tmpfs;
- prove target clean and migration ledger state exact;
- apply the entire explicit manifest;
- run only targeted rollback-only smoke fixtures;
- verify synthetic rows cleaned;
- execute exact reverse SQL rollback;
- verify all Phase 1 schemas/objects/ledger entries are absent;
- stop/remove the disposable container.

Run 2 — fresh sandbox:
- checksum verify and apply the same manifest;
- run smoke prerequisites and two-session concurrency harnesses;
- do not delete committed lifecycle/audit/history records to force SQL rollback;
- dispose by stopping/removing the disposable container;
- record that rollback was proved only in Run 1.

CI must mirror exact apply/rollback/checksum order. Tests must prove both Windows PowerShell 5.1 and PowerShell 7 script parsing/checksum behavior where current workflow does so.

### 10.5 Rollback safety

- M001–M004 source/checksums remain byte-for-byte frozen.
- Registry migration rollback must refuse if Business_ID rows or account/customer/identity/policy/event references exist; never use CASCADE to erase business history.
- M005/M006 rollback must follow reverse dependency order and refuse destructive removal when policy assignments, holds, lifecycle events, poll failures/operations or retained content refer to them.
- For a migration already carrying durable/operational business data, a forward corrective migration is safer than destructive schema rollback. SQL rollback proof is limited to the clean disposable rehearsal.
- No production rollback can delete canonical Business_ID values or make retained policy/audit history disappear.

## 11. Bounded acceptance plan after physical approval

These are proposed Package A/M005/M006 test cases, not existing PASS evidence and not global T-series acceptance IDs.

### Business Registry and tenant integrity
1. TEXT exact-match; blank/whitespace-only values rejected; no silent trim/case/numeric coercion.
2. Approved legacy ID `A001` imports unchanged; unapproved/missing mapping blocks.
3. Duplicate registration rejected; exact idempotent retry returns original result; same key with changed fingerprint returns conflict.
4. Business_ID cannot be updated/re-keyed/deleted through normal APIs.
5. Unknown Business_ID rejected by channel_accounts, customer_state and identity_operations FKs.
6. identity_operations tuple mismatch rejected by composite FK.
7. Existing child composite FK chains remain intact.
8. Runtime/LLM/customer cannot register, select or change tenant Business_ID.

### Lifecycle, channel fence and concurrency
9. Only approved lifecycle transitions pass; terminal state has no normal outgoing transition.
10. Two transitions with the same expected lifecycle_version produce one winner and one stale conflict.
11. Suspension vs inbound acceptance: an inbound either commits before account fence or is rejected after; no partial outcome.
12. Suspension vs account enable: no channel remains enabled under SUSPENDED/OFFBOARDING.
13. Suspension vs conversation batch claim: no new batch; already-active M002 batch behavior matches GRACEFUL_DRAIN.
14. Suspension vs M003 provider Update admission/claim: new Update/claim/reclaim is blocked; exact previously claimed finalization behavior is proven before it is promised.
15. Suspension vs outbound claim: no new attempt after disable; already-attempting external outcome remains unknown until reconciled, never marked cancelled automatically.
16. Reactivation does not automatically re-enable accounts.
17. Business lifecycle does not alter contact «شروع»/«توقف» consent or Config/deployment status.

### M005/M006 namespace and bootstrap
18. Business policy cannot be assigned to another Business_ID or wrong record_class (composite FK).
19. Platform policy cannot be assigned to Business content; Business policy cannot satisfy Platform governance audit.
20. Missing, inactive, expired, unapproved or wrong-scope policy fails closed; Platform fallback does not exist.
21. Missing first Platform policy blocks policy administration/audit API; bootstrap proof is the approved migration artifact + ledger or a separately approved channel.
22. First Business bootstrap with missing Platform or Business policy rolls back completely.
23. First Business bootstrap creates Registry row + complete required policy set + governance audit entries + initial lifecycle event atomically.
24. Current Config/pending activation/rollback and unknown legal hold block purge/redaction.
25. M006 safe-ack only advances a contiguous durable M003 journal/conflict prefix; it does not wait for downstream CRM terminal processing.
26. Disabled account blocks new M006 lease/heartbeat/ack; exact lease release remains allowed.
27. In-flight poll after suspension cannot create new M003 journal entries or advance safe-ack; only permitted sanitized failure handling is allowed.
28. M003/M006 numeric gap resolution updates both cursor domains and audit records in one transaction or neither.

### Permissions and release
29. crm_runtime has no direct table DML/DDL or broad future-function EXECUTE.
30. crm_migrator does not gain Business lifecycle, Config, retention or poll-disposition rights by inheritance.
31. No PUBLIC access or unreviewed function signature is available.
32. Rollback refuses when Business rows, policies, lifecycle events, retained rows or holds still reference the schema.

Run only changed/new targeted tests. Reuse accepted M002/M003/M004 evidence unless an actual dependency edit invalidates it. All tests use synthetic IDs in an isolated disposable PostgreSQL target.

## 12. Explicitly open decisions and what they block

| Open item | Why it cannot be guessed | Blocked work |
|---|---|---|
| Authoritative existing Business_ID import manifest and mapping evidence | Static sources/Sheets do not prove live DB registrations | Backfill and root FK validation against actual data |
| Exact accepted Business_ID character/length pattern and trusted issuer algorithm | TEXT type is compatible, but issuer format is not established | Production registration implementation |
| Final approval of the five Business_Status values/transition authorities | Technical candidate needs internal platform-owner approval | Lifecycle enum/transition DDL |
| Whether identity mutation is permitted during SUSPENDED/OFFBOARDING | M004 functions generally rely on verified identity, not Business lifecycle | Identity API lifecycle integration |
| Platform first-policy duration/clock/disposition and one-time bootstrap evidence | No retention values or legal-hold rule may be invented | M005 authoring/bootstrap |
| Each Business class duration/clock/disposition/metadata/hold | Different records have different needs | M005 policy seed and governed write activation |
| Final M005 class set including candidate intake classes | Persistence decision is not final | Intake evidence persistence |
| Physical role names, authenticated actor mapping and exact grants | Existing role names do not imply new capabilities | Control Plane SQL/API security |
| Migration ID/filename and disposition of unmanifested 005 poll prototype | Existing explicit scripts/CI are pinned to 001–004 | Migration authoring and runner/CI updates |
| Global lock ordering, especially lifecycle suspension vs account/poll/provider processing cursors | Existing M002/M003 functions have established lock sequences | Safe concurrent suspend/enable/poll implementation |
| M006 provider baseline/cutover and poller principal | Poll/ack design is provisional and separate from M003 | Provider receive release |
| Business_Profile GLOBAL vs Pilot_Business_Config BUSINESS_SCOPED meaning | A schema/scope conflict remains in Data_Dictionary | Sheet metadata/crosswalk edits, not Business Registry logical ownership |

The questionnaire respondent (external business owner) cannot approve these platform items. They are internal platform-owner/engineering/governance decisions. This consolidated document supplies a recommended technical baseline, not an inferred external respondent approval.

## 13. Current implementation boundary

This package is now the canonical **design baseline for Package A**. The following remain prohibited until their own gates pass:
- no SQL or rollback file authoring;
- no migration ID or checksum/manifest changes;
- no live PostgreSQL query, schema, policy, data, role or grant change;
- no migration apply/rollback/CI run;
- no live Google Sheets/Data_Dictionary/Crosswalk update or permission change;
- no n8n Phase 1 or Phase 4 workflow modification/execution/activation/publication;
- no Qdrant/source binding/provider/Bale/SMS request or write;
- no credential, Docker, container or runtime change.

The only verified evidence in this package is static source/document reconciliation of committed repository files and previously recorded designs. It does not prove the current live PostgreSQL state or production readiness.

## 14. Source hierarchy and reconciled references

Precedence:
1. Explicit user/platform-owner decisions.
2. `PHASE1_PHASE4_CANONICAL_SHARED_RUNTIME_CONTRACT_V1_FINAL_2026-11-18.md`.
3. This Package A canonical implementation baseline for Business Registry/M005/M006.
4. The Phase 4 DEC register and accepted clarifications (including DEC-24/25, where relevant).
5. Supporting technical drafts and source migrations.

Reconciled supporting artifacts:
- `PHASE4_DEC01_CANONICAL_BUSINESS_REGISTRY_GAP_AND_CONTRACT_DRAFT_2026-11-17.md`
- `PHASE4_CANONICAL_BUSINESS_REGISTRY_API_AND_MIGRATION_PREFLIGHT_DRAFT_2026-11-17.md`
- `PHASE1_BUSINESS_REGISTRY_OWNER_DECISION_RECOMMENDATIONS_FAST_TRACK_DRAFT_2026-11-17.md`
- `PHASE1_BUSINESS_ID_TEXT_FORMAT_AND_LIFECYCLE_STATE_MACHINE_CANDIDATE_DRAFT_2026-11-17.md`
- `PHASE1_BUSINESS_ID_TENANT_FK_LINEAGE_MATRIX_DRAFT_2026-11-17.md`
- `PHASE1_BUSINESS_REGISTRY_MIGRATION_ORDER_AND_M005_BOOTSTRAP_CONTRACT_DRAFT_2026-11-17.md`
- `PHASE1_BUSINESS_LIFECYCLE_OPERATIONAL_ENFORCEMENT_AND_DRAIN_CONTRACT_DRAFT_2026-11-17.md`
- `PHASE1_M005_CANONICAL_RETENTION_RECORD_CLASS_CATALOG_DRAFT_2026-11-17.md`
- `PHASE1_M005_PLATFORM_VS_BUSINESS_RETENTION_SCOPE_AND_BOOTSTRAP_CONTRACT_DRAFT_2026-11-17.md`
- `PHASE1_M005_RETENTION_POLICY_ASSIGNMENT_COMPOSITE_FK_AND_TENANT_ISOLATION_DRAFT_2026-11-17.md`
- `PHASE1_BUSINESS_REGISTRY_AND_PHASE4_CONFIG_LEAST_PRIVILEGE_CAPABILITY_MATRIX_DRAFT_2026-11-17.md`
- `PHASE1_ADDITIVE_BUSINESS_REGISTRY_MIGRATION_RELEASE_ENGINEERING_CHECKLIST_DRAFT_2026-11-17.md`
- `PHASE1_PHASE4_CONTROL_PLANE_API_AUTHORIZATION_AND_ACCEPTANCE_CONTRACT_DRAFT_2026-11-17.md`
- `PHASE1_BUSINESS_REGISTRY_M005_M006_CONSOLIDATED_TECHNICAL_IMPLEMENTATION_SPEC_DRAFT_2026-11-17.md`
- `database/migrations/001_phase1_canonical_runtime_schema.sql` through `004_phase1_identity_lifecycle.sql`
- `database/sandbox/Apply-Phase1Migrations.ps1`, `Rollback-Phase1.ps1`, `Sandbox.Common.ps1`, `.github/workflows/phase1-postgres-validation.yml`

**Classification:** Documentation-only reconciliation. No runtime/database/source/provider mutation occurred.


## 15. Migration responsibility clarification — Registry root versus lifecycle writes

The additive Business Registry prerequisite migration and M005 have a strict write-order boundary:
- The Registry prerequisite creates the Business identity root, approved minimum lifecycle-state representation, registration/import preflight, and tenant-root FK relationships. It does not create ordinary Business lifecycle events or enable lifecycle transition APIs that require a retained lifecycle ledger.
- M005 creates the Business lifecycle event ledger, exact business_lifecycle_audit policy assignment and Platform/Business retention namespaces/bootstrap.
- No ordinary Business_Status transition, channel-account suspension fence, ACTIVE transition or first-business operational onboarding may execute until M005's required policy set is present and the lifecycle event + exact retention assignment can commit atomically.
- The first operational Business registration is bootstrapped only after the first Platform policy exists and includes Registry row + required initial Business policies + Platform policy audit + BUSINESS_REGISTERED event in the single approved transaction.
- Imported legacy Business_ID rows may exist as non-operational identity roots for controlled FK reconciliation, but remain blocked from normal runtime/lifecycle APIs until M005 policy bootstrap is complete.

This prevents the Registry migration from creating audit events before their retention authority exists.
