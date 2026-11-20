## Implementation progress addendum — 2026-11-20

**Status:** Package B infrastructure slice implemented and CI-verified; source binding, real Config activation, Sheet projection and runtime adoption remain gated.

PR #6 merged as \`b3f09a09f09388f178a3188ce7a59f9afb3a7c54\`. Final CI run [44734364718](https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/actions/runs/44734364718) passed PostgreSQL 17.11 apply/smoke/reverse rollback/concurrency and Windows PowerShell 5.1/7 preflight.

Physical additions:
- \`006_phase1_business_config_revision_engine\`: revision ledger, strict V1 snapshot validator, Revision lifecycle APIs, audit, expected-current CAS, rollback-draft creation and Response Batch Config pin/read.
- \`007_phase1_business_config_guarded_evidence_and_pinning\`: Evidence retention, bounded redaction, source-verifier write path and transaction-bound pin authorization.
- \`008_phase1_config_evidence_reverification\`: restrictive Evidence status API and re-verification/replacement for the same immutable revision.
- Retention matrix: 21 classes covered by rollback-only fixture and synthetic CI.

This completes the **infrastructure + synthetic SQL/API acceptance slice**, not the whole Package B release plan. Still gated/not implemented:
1. Exact live Data_Dictionary/Crosswalk/header/row/token revalidation and approved single source/cutover mapping.
2. Package C1 real Source Connection/Binding ownership, principal, credential and resource/field allowlists. Binding must initially be disabled and PENDING_VERIFICATION.
3. Package D verified Money Unit Profile/source evidence, decimal-safe adapter and price-aware Guard.
4. Real Business Config Revision approval/activation with exact C1/D evidence and owner/source release gates.
5. Pilot Sheet current projection/outbox/reconciliation and any runtime reader integration.
6. C2 Resolver/Sync/Qdrant and separate Answer Core/Gateway/Customer State/Outbox integration.

Do not interpret CI synthetic evidence as a live Source Binding or as approval to activate Config. No live DB, Sheet, source, Qdrant, provider, credential, grant, workflow, or deployment was changed.

---

# Phase 1 + Phase 4 — Business Profile / Behavior Config Revision Engine Baseline v1

**Date:** 2026-11-19  
**Status:** CONSOLIDATED ENGINEERING BASELINE — LOGICAL CONTRACT COMPLETE; PHYSICAL SCHEMAS / ENUMS / PERMISSIONS / SOURCE CUTOVER REMAIN GATED  
**Scope:** Business Profile versus Behavior Configuration ownership, seven JSON field boundaries, immutable Config revisions, current pointer, schema validation, approval/activation, UTC validity, retention, Sheet projection and Phase 1 legacy cutover.  
**Authority:** PHASE1_PHASE4_CANONICAL_SHARED_RUNTIME_CONTRACT_V1_FINAL_2026-11-18.md and PHASE1_PHASE4_BUSINESS_REGISTRY_M005_M006_CANONICAL_IMPLEMENTATION_BASELINE_V1_2026-11-19.md.

> This is the canonical Package B design baseline. It consolidates inconsistent recommendation wording in older drafts where identified below. It does not approve physical JSON Schemas, Status enums, Google Sheets metadata tokens, PostgreSQL tables/functions/roles, source reads/writes, dual-write, cutover or runtime changes.

---

## 1. Executive decision

Keep Business Profile and Business Behavior Configuration as separate logical domains, under one common tenant and security contract:

- **Business Profile** contains factual, verified or owner-confirmed business identity and descriptive facts: public name, factual description, service area, brand facts and an operator-approved open-text descriptor. It is not source-access policy, customer permission, workflow switch or provider entitlement.
- **Business Behavior Configuration** contains immutable, versioned preferences and bounded business-specific behavior: enabled platform domains, versioned domain settings, logical source aliases, declared field mappings, declared relation rules, limited contact-window/frequency preferences and approved response-style flags.
- **Business_ID** comes only from the canonical PostgreSQL Business Registry / trusted deployment context. Both Sheet domains may carry a Business_ID reference for joins and consistency, but neither is an issuer or runtime tenant authority.
- **Resource / Authorization Registry** separately defines exact source connection, workbook/document, tab, source principal, static credential boundary, operations, fields and filters. No Business Config JSON grants any of these.
- **Workflow Deployment Manifest** separately controls template release and dedicated per-Business workflow bundle. Config revision activation does not publish or activate a workflow.
- **Provider/contact consent and entitlements** remain independent. Config cannot create START consent, override STOP, approve a template or enable a sender line.

The target Config persistence model is a PostgreSQL control-plane immutable revision ledger + one current revision pointer per Business_ID, with a bounded current projection only if the Sheet interface remains useful. Google Sheets is staging/read-only projection, not a multi-node transaction or concurrent write authority.

## 2. Authority and source precedence

Precedence for any field in the execution context:

1. Explicit platform-owner/user decision and approved governance contract.
2. Canonical Business Registry / trusted deployment identity for Business_ID and business lifecycle.
3. The single approved current Config revision pinned by the Config Engine for this response/sync batch.
4. Verified Business Profile source and its own approved profile projection.
5. Exact Source Binding / Authorization Registry for physical resources and access.
6. Legacy source records only through a time-bounded, explicit migration adapter while cutover remains unapproved; they are not an indefinite fallback.
7. Model output, caller input, customer text, guessed source aliases and Sheet row position are never authority.

### 2.1 Legacy cutover rule

Phase 1 historically identifies Business_Config_Master as its incumbent configuration-source candidate. Phase 4 Pilot_Business_Config is the proposed normalized successor/target, but a physical cutover was **not approved** by the reviewed source contracts.

Therefore:
- Do not run Business_Config_Master and Pilot_Business_Config as parallel runtime writers.
- Do not add an automatic fallback from an unavailable/empty Pilot row to the legacy source.
- Do not infer that a MAPPED Crosswalk row is permission to read or migrate.
- A cutover requires a fresh read of exact workbook/tab/headers/rows, canonical Business_ID reconciliation, per-field mapping and null/transform policy, one-time import, exact count/hash/read-back, one cutover point, and explicit disablement of the old runtime source.
- DNS/read timeout, empty/partial read, header drift or failed read-back is UNKNOWN/FAILED, not an empty config and not authorization to fallback.

The last verified metadata audit returned 276 Data_Dictionary rows, 148 Crosswalk rows, zero profile/config rows in that read, and all Crosswalk Read/Write flags false. Later revalidation failed with EAI_AGAIN; current live headers, rows, protected ranges and metadata token vocabulary remain UNKNOWN. Do not treat the historical row/header snapshot as a current live read.

### 2.2 Business_Profile versus Pilot_Business_Config

Use one shared governance/security policy for both tabs but do not treat them as interchangeable stores:
- Business_Profile: profile facts and descriptive attributes only, once its actual source and profile field contract are reverified.
- Pilot_Business_Config: normalized operational Behavior Config target, subject to Phase 1 legacy migration/cutover approval.
- Business_Profile.Business_ID last known Data_Dictionary scope GLOBAL and Pilot_Business_Config.Business_ID scope BUSINESS_SCOPED are different dictionary descriptions, not permission for two tenant identities. Both must reference the same external canonical Business_ID. Exact table row/cardinality semantics are OPEN.
- Profile_Version and Config_Version represent different domains and must never be synchronized merely because the same Business_ID is involved.

A combined Answer Core context may pin both a verified profile reference/version and one Config revision reference/version, but those remain separate provenance objects. Do not combine them into one mutable source-of-truth row.

## 3. Config revision identity and version semantics

The following identifiers have non-interchangeable meanings:

| Identifier | Meaning | Owner |
|---|---|---|
| Business_ID | Immutable tenant identity | Business Registry |
| Revision_ID | Server-generated immutable identity for one stored Config revision | Config Engine / revision ledger |
| Config_Version | Human/operator-facing revision label within one Business_ID | Approved Config revision contract |
| Schema_Version | Exact JSON/config schema contract used to validate the snapshot | Versioned schema catalogue |
| Previous_Revision_ID | The exact current revision on which a draft is based | Revision ledger/current pointer |
| Snapshot_Hash | Fingerprint of canonical serialized immutable snapshot | Config Engine |

Rules:
- Config_Version remains a string until its exact format is approved. Do not infer numeric semantics from it.
- Enforce uniqueness of (Business_ID, Config_Version) within the revision ledger, but not uniqueness of Config_Version globally.
- Never compare versions lexicographically to choose latest/current.
- Schema_Version increments independently from Config_Version.
- Revision_ID is generated by the trusted persistence service, never selected by caller, respondent or LLM.
- Current revision is selected only through a server-owned current pointer and expected-revision comparison. Sheet order, timestamp sorting, last row and status text are not current-pointer authority.
- A response batch pins exactly one immutable Config revision for its lifetime; an activation cannot silently change Config halfway through a response.

### 3.1 Recommended logical state machine (physical enum OPEN)

Candidate states for one immutable revision:

| State | Meaning | Runtime current-reader eligibility |
|---|---|---|
| DRAFT | Editor-created, mutable draft; not yet validated | No |
| VALIDATED | Exact schema and deterministic integrity validation passed | No |
| APPROVED | Required independent approvals are recorded for this snapshot hash | No, until effective/activated |
| ACTIVE | Current pointer references this revision and the effective interval contains now | Yes, subject to Business lifecycle and deployment gates |
| SUPERSEDED | Former current revision, retained as immutable history | No |
| REJECTED | Approval/validation rejected; immutable decision evidence retained | No |
| CANCELLED | Draft was withdrawn before activation | No |

EXPIRED should be derived from the validity interval (Expires_At elapsed) rather than used as a substitute for Business suspension or as an assumed legacy enum. A revision explicit Status and its valid-time interval are separate checks.

Candidate transitions:
- DRAFT → VALIDATED or CANCELLED.
- VALIDATED → REJECTED or APPROVED. Any edit creates a new draft revision; do not mutate the validated snapshot.
- APPROVED → ACTIVE only through the atomic activation operation and only when effective-time/policy gates pass.
- Prior ACTIVE → SUPERSEDED in the same transaction that activates its replacement.
- Rejected/cancelled/superseded snapshots never become current without a new revision and new approval/validation process.
- Rollback does not rewrite a prior revision; it creates a new revision derived from the prior approved snapshot and repeats validation/approval/CAS.

The old Crosswalk describes config_status with active/draft/deprecated; the Pilot Data_Dictionary description says active/suspended/expired. No exhaustive source-side enum was inspected. Neither set is adopted as the physical enum here. Do not map legacy draft to Business SUSPENDED or deprecated to EXPIRED. Rename target to Config_Revision_Status or clarify the existing Status dictionary definition in a future approved metadata change. This naming decision remains OPEN.

## 4. Revision ledger and current pointer

### 4.1 Candidate immutable revision record

The logical revision record needs at minimum:

| Logical field | Rule |
|---|---|
| revision_id | Server-generated immutable UUID |
| business_id | FK to canonical Business Registry |
| config_version | Owner-facing string label, exact format OPEN |
| revision_status | Controlled revision-only state |
| schema_version | Exact supported config schema version |
| config_snapshot | Canonical validated snapshot or protected immutable object reference |
| snapshot_hash | Hash of canonical serialization and schema version |
| previous_revision_id | Exact revision the draft expects to replace |
| source_system / source_record_id | Non-secret origin/provenance, not source locator |
| legacy_source_updated_at | Original legacy timestamp preserved as provenance, not canonical Updated_At |
| change_reason | Bounded human-authored reason |
| requested_by | Trusted actor/principal reference |
| approved_by / approval_reference | Required approval evidence where policy demands |
| created_at, validated_at, approved_at, activated_at | Server-generated UTC instants |
| effective_at / expires_at | UTC validity interval |
| supersedes_revision_id | Revision replaced after activation |

The snapshot must never contain secrets, n8n credential IDs, tokens, OAuth values, exact workbook/tab IDs, source principals, customer rows, contact consent state or provider entitlements. Exact physical serialization, whether JSONB or immutable protected object reference, and physical schema remain OPEN pending Package A DB schema/roles/retention approval.

### 4.2 Current pointer

Maintain one authoritative current Config pointer per canonical Business_ID / Config stream. The pointer references one immutable revision and is updated only by the Config Engine atomic activation operation.

If more than one independent Config stream per Business_ID is needed later (for example a separately owned policy stream), define the stream key explicitly and approve its uniqueness model. V1 should start with one current Behavior Config revision per Business_ID; do not invent per-channel/per-branch/per-item matrices to compensate for unresolved field ownership.

The current Pilot_Business_Config row, if kept, is a controlled projection of the pointer:
- exactly one current projection row per Business_ID;
- no duplicate rows to store history;
- contains only approved fields and the current Config_Version/reference;
- never establishes Business_ID authority or source permissions;
- read-only at runtime unless a separately approved Config projection writer updates it after canonical commit.

## 5. Atomic Config Engine operations

Operation names are logical API labels, not final SQL function signatures.

1. **create_config_draft**: authenticated Config editor, trusted Business_ID scope, allowed change-request type, idempotency key, expected current revision, schema version and bounded source/evidence reference. Caller cannot set tenant, approval status, source locator or role.
2. **read_config_draft**: returns only draft data within authorized Business scope. No secret/resource locator projection.
3. **validate_config_draft**: deterministic schema and cross-field validation; emits structured errors/warnings tied to exact Revision_ID + Snapshot_Hash + Schema_Version. It does not approve or activate.
4. **approve_config_revision**: independent authorized approver confirms exact immutable revision hash and change reason. Approval of a different hash invalidates/requires new approval.
5. **activate_config_revision**: one PostgreSQL transaction:
   - lock Business Registry and current pointer in approved global lock order;
   - verify Business lifecycle permits Config activation;
   - compare expected_previous_revision_id / Config_Version against current pointer;
   - verify revision is VALIDATED/APPROVED as required, exact schema still supported and actor/approval evidence matches exact hash;
   - verify Effective_At / Expires_At interval and all required M005 retention policies;
   - atomically supersede prior current revision, update current pointer, persist audit event and one projection-outbox event;
   - commit all or none.
6. **read_current_config**: runtime read-only operation deriving Business_ID from trusted execution context, returns exactly approved current revision reference + minimal allowed projection; one response batch pins it.
7. **list_config_history / read_config_revision**: separate auditor/admin capabilities with retention/hold checks; runtime current-reader cannot read arbitrary history or another Business.
8. **rollback_config_revision**: creates a new revision from a prior approved snapshot; validates and obtains approvals; uses expected-current CAS; never rewrites/deletes historical revisions.

### 5.1 Idempotency and concurrency

- Same scoped request key + same request fingerprint returns original operation/result (duplicate_noop).
- Same key with changed fingerprint returns conflict/review and creates no second revision or event.
- Two drafts/activations with the same expected previous revision: exactly one activation wins; the other receives version_conflict and must re-read/rebase.
- Failed validation, stale pointer, approval mismatch, missing policy, expired revision or failed actor authorization cannot advance current pointer.
- No multi-node Google Sheets read/modify/write is accepted as compare-and-swap. No BEGIN/COMMIT is split across n8n nodes.
- One control-plane API call is one database transaction; n8n invokes one approved function/API.

### 5.2 Post-commit Sheet projection

After canonical activation commit, an idempotent projection/outbox worker may update the current Pilot Config Sheet row:
- write only explicitly approved/allowlisted fields;
- use target schema version and exact expected current projection version;
- read back exact row and compare Revision_ID/Config_Version/Snapshot_Hash;
- if projection fails, mark projection_pending / projection_failed and retry/reconcile from canonical DB pointer;
- Sheet failure does not roll back a committed canonical revision;
- stale Sheet content never overwrites canonical current pointer;
- no legacy source fallback or dual writer is started during projection failure.

If Google Sheets remains the administrator UI, edits stage a draft request; they do not directly mutate an active Config revision. Physical API/permission/projection details remain gated.

## 6. Timestamp and valid-time rules

- Canonical event instants are stored as UTC TIMESTAMPTZ in PostgreSQL.
- Any Sheet projection uses explicit RFC3339 serialization with offset; parser and exact write/read-back are tested before a live metadata/data contract is approved.
- Created_At, Validated_At, Approved_At, Activated_At, Effective_At, Expires_At and current projection Updated_At are system-generated.
- Updated_At means when canonical current projection was committed/updated. It is not legacy config_updated_at.
- Preserve legacy config_updated_at as Legacy_Source_Updated_At or source provenance. Do not blindly copy it into system-generated Updated_At.
- Require Effective_At to be valid and before Expires_At where expiry is supplied.
- Runtime checks both revision state/current pointer and valid-time interval. ACTIVE does not override an expired effective interval.
- Contact windows/timezones are a separate Business_Policies validator. Business operating timezone and recipient timezone are still OPEN; no server timezone fallback.

## 7. Seven JSON field contracts — boundaries, not approved schemas

Every JSON field must use a mandatory schema_version when present, exact supported key set, bounded size/depth/list counts, null-vs-empty semantics, exact types and explicit unknown-key rejection. Unsupported schema version, invalid enum, wrong type, unknown key or executable fragment fails validation. No implicit default is generated from missing/null. JSON validation never grants Read/Write/External-AI, Qdrant, provider, consent, template, channel or send permissions.

| Field | Logical content | Invariant / non-goal | Status |
|---|---|---|---|
| Response_Style_JSON | Optional flags greeting_enabled, emoji_enabled, offer_help; booleans only | Omitted ≠ false; no unrestricted prompt/tone text; not sender/template/send permission | Schema OPEN |
| Enabled_Domains_JSON | List from separate platform domain catalogue | Configured feature only; does not prove source binding, workflow activation or permission | Catalogue/format OPEN |
| Domain_Configs_JSON | Domain-keyed bounded settings with per-domain config_schema_version | Each domain has separate schema/version; no node parameters/code/credential/resource ID; no indexer_configs merge | Schemas OPEN |
| Data_Sources_JSON | Logical domain/source aliases only, if still needed | Never workbook/tab/document IDs, principal, credentials, allowed fields, access mode or permissions; may be removable after legacy consumers migrate | Target necessity/schema OPEN |
| Business_Policies_JSON | Narrow contact windows and frequency limits only | Not consent, STOP/START, provider/template/line/quota, source access, external AI, follow-up rules or send authority; frequency cap is restriction, never permission | Parent dictionary ACTIVE; nested schema and counter enforcement OPEN |
| Field_Mappings_JSON | Declarative source_field_key → canonical_field_key + transform_key | Source key must exist in authorized source schema; target key in approved domain schema; transforms from fixed deterministic allowlist, never executable text; mapping does not grant read access | Schema/transform catalogue OPEN |
| Relation_Rules_JSON | Declarative rule_key/domain/relation/cardinality/missing-reference policy | No SQL/JS/regex execution, arbitrary predicates, network or dynamic node selection; referenced schema must be supported | Schema/rule catalogue OPEN |

### 7.1 Additional field rules

- **Business_Policies:** if a window is enabled, time_basis must be explicitly BUSINESS_LOCAL or RECIPIENT_LOCAL and the corresponding approved timezone must exist; otherwise scheduled action blocks. No fallback to server time or inference from phone/address/country/locale. Cross-midnight windows, DST behavior, fixed vs rolling frequency counters and channel aggregation need explicit rules. The enforcement counter/store requires an atomic policy gate separate from outbound/provider consent.
- **Domain_Config vs Indexer_Config:** keep ingestion/indexer settings outside the seven business-behavior JSON fields until technical schema/owner is explicitly approved. No field mapping should copy indexer_configs into Domain_Configs_JSON.
- **Locale/Timezone:** optional fields currently OPEN, no legacy source mapping. Decide whether locale is per-channel/contact/request; business timezone only if business-local schedules are required; contact timezone is separate. Never infer.
- **Price_Currency_Unit:** target remains in Pilot_Business_Config as a controlled projection only. Its value is determined by verified internal inventory/price authority under DEC-24. No legacy Business_Config_Master mapping. It must not be supplied by respondent, defaulted to example IRR or passed as raw money-unit/v1 JSON to legacy scalar Guard. Profile-aware adapter/price Guard is a separate gated package; keep price use fail-closed until source/evidence/metadata exactness is verified.
- **Provenance:** Source_System, Source_Record_ID, Source_Verified and Verification_Status are not authority unless their field-specific schema/owner/freshness is approved. Existing STRING flags are never cast to Boolean or trusted merely because non-empty. Provenance is tied to this exact Config revision/source record; no credential/source locator is embedded.
- **Business_Profile:** profile facts, public name, description and open-text category remain separately owned. Business_Category is not a fixed industry enum and cannot activate a workflow or grant access. Profile version and Config Version are separate.

## 8. Config and Profile field ownership / lineage disposition

### 8.1 Candidate Pilot_Business_Config 20-field handling

| Field | Disposition |
|---|---|
| Business_ID | Exact reference to Registry; never selected from sheet/caller/model |
| Config_Version | Owner-visible revision label; CAS uses Revision_ID/current pointer, not lexical comparison |
| Status | OPEN physical name/enum: clarify as revision status only or rename Config_Revision_Status; no business lifecycle meaning |
| Locale | OPEN, optional, no legacy mapping; no inferred locale |
| Timezone | OPEN, optional; no server/phone/address fallback |
| Price_Currency_Unit | Required in last verified dictionary snapshot; controlled projection from DEC-24 verified source, exact metadata token/row still unreadable |
| Response_Style_JSON | Optional, schema OPEN; exact Boolean/null semantics |
| Enabled_Domains_JSON | Optional, schema/domain catalogue OPEN; capability selection only |
| Domain_Configs_JSON | Optional, separate per-domain schemas; no indexer configs |
| Data_Sources_JSON | Optional logical aliases only; review whether needed at all |
| Business_Policies_JSON | Parent field dictionary ACTIVE; nested policy schema/enforcement OPEN |
| Field_Mappings_JSON | Declarative mappings only, field schema OPEN |
| Relation_Rules_JSON | Declarative relation metadata only, schema OPEN |
| Source_System / Source_Record_ID | Provenance only, scope/owner/open |
| Source_Verified / Verification_Status | Do not cast; define trusted verifier, status/freshness/evidence or remove redundant flag |
| Effective_At / Expires_At | System-generated UTC validity; separate from revision state |
| Updated_At | System-generated commit time; legacy timestamp preserved separately |

### 8.2 Business_Profile and Profile_Version

- Business_Profile fields are factual profile statements, not operational config or resource authority.
- Business_Profile has its own candidate Profile_Version; it must not be copied to Config_Version or treated as Config schema version.
- A combined response context may pin exact Business Profile revision and Config Revision independently.
- Physical profile source/header, one-record-per-business versus global catalog, and any profile-revision history are not resolved because current live Sheets read failed. Do not invent a profile ledger/table in this Config package.
- Business_Profile GLOBAL vs Pilot Config BUSINESS_SCOPED Data_Dictionary scope needs explicit reference/cardinality semantics against the single canonical Business_ID; do not mutate current dictionary.

### 8.3 Legacy Crosswalk and timestamp rules

Candidate field correspondence (not migration authorization):
- business_id → Business_ID (reference only, registry-authoritative).
- config_version → Config_Version.
- supported_domains → Enabled_Domains_JSON after schema/catalogue.
- domain_configs → Domain_Configs_JSON after schema.
- data_sources → Data_Sources_JSON aliases only, if kept.
- field_mappings → Field_Mappings_JSON after allowlist.
- relation_rules → Relation_Rules_JSON after schema.
- greeting_enabled / emoji_enabled / offer_help → Response_Style_JSON only after null/Boolean schema.
- config_status → Status only after exact source enum/target transition mapping; existing descriptions conflict.
- config_updated_at → Legacy_Source_Updated_At / provenance, not automatic system Updated_At.
- no Crosswalk source mapping for Price_Currency_Unit or Timezone.
- business_type is not equivalent to business_category; business_goals is not general Notes; indexer_configs is not domain_configs.

MAPPED is a correspondence label only. It does not authorize source read, target write, External-AI or cutover.

## 9. Approval, retention and least-privilege model

- Config editor can create/update mutable DRAFT only.
- Validator performs deterministic schema and field-owner checks, not approval.
- Independent approver approves exact revision/hash; approval cannot be reused after snapshot change.
- Activator applies an approved revision through expected-current CAS; by default keep edit/approve/activate as separate capabilities unless platform-owner policy explicitly approves a combined low-risk role.
- Policy Admin may administer bounded Business_Policies values under its own policy process; this cannot grant consent, provider permission, source read or send capability.
- Runtime Config reader can read only exact current revision for trusted Business context and a bounded Answer Core projection; no draft, history, secrets, resource locators or other Business access.
- Audit reader receives minimal authorized event projection.
- Config JSON may be LLM-visible only as an explicitly approved bounded projection; the LLM cannot author, validate-and-activate, approve, change schema or persist Config.
- No direct runtime table DML/DDL, no PUBLIC EXECUTE, no broad/future-function grants; use exact API signatures, safe search_path and authenticated actor mapping.

M005 retention requirements:
- business_config_revision_snapshot: immutable Business-scoped validated snapshot; current/active and pending activation/rollback snapshots are not purge-eligible.
- business_config_revision_audit: distinct Business-scoped create/validate/approve/activate/supersede/rollback/redact evidence; audit retention is separate from snapshot.
- business_config_projection: conditional only if Sheet mirror stores independently retained payload; omit if it is just pointer/hash/read-only projection.
- Active Config pointer/history, unresolved activation/rollback and active/unknown legal hold block redaction/purge.
- Redaction makes snapshot unusable as rollback source. Rollback requires a prior retained approved snapshot; if redacted, a separately approved recovery process is needed.
- No TTL/retention duration, expiry action, legal-hold policy or audit metadata is chosen here; use Package A M005 approval path.

## 10. Failure taxonomy and runtime reader behavior

Candidate bounded result categories:
- current: exact approved revision returned and valid now.
- not_configured: no current revision or required feature block.
- denied: actor/role/field/projection access not permitted.
- invalid_schema: unsupported schema, missing required field, unknown key or invalid type.
- version_conflict: expected current Revision_ID is stale.
- not_yet_effective / expired: valid-time interval does not permit consumption.
- review_required: ambiguous source lineage, duplicate active revision, provenance mismatch, unknown Status semantics or current pointer conflict.
- source_unavailable: required read/projection cannot be verified; no fallback.
- projection_pending: canonical commit succeeded; Sheet mirror remains reconciling.

Missing/unknown Config is never replaced with another Business row, first matching Sheet row, a legacy source after cutover, an LLM default or server local timezone. Main Answer Core receives a pinned, bounded snapshot plus explicit field/domain availability; it never receives DB secrets or arbitrary Config history.

## 11. Bounded acceptance plan after physical approvals

These are proposed Package B cases, not existing PASS evidence or global T-series additions.

1. Schema-version required when JSON present; null/omitted/false/empty semantics remain distinct.
2. Unknown key, wrong type, duplicate prohibited key, excessive size/depth/list and unsupported schema version fail closed.
3. Response_Style Boolean string "true" is rejected; omitted remains unconfigured, explicit false remains false.
4. Enabled domain with no Resource Binding does not authorize source; unsupported/free-form domain rejected.
5. Domain Config rejects embedded credential/locator/JavaScript/SQL/node parameter and indexer_configs merge.
6. Data_Sources aliases cannot carry workbook/tab/Drive/credential/principal/allowlist.
7. Business_Policies cannot grant consent/provider/template/send; enabled time window with missing timezone blocks; frequency cap is enforced atomically as a restriction.
8. Field mapping source field must exist in bound schema and destination key in domain schema; unknown transform code rejected.
9. Relation rule unknown schema/cardinality or executable fragment rejected.
10. Business_Status cannot be changed by a Config revision; Config revision Status cannot suspend Business.
11. Business_ID mismatch between snapshot and trusted context rejected; Sheet GLOBAL/BUSINESS_SCOPED metadata cannot create a second tenant authority.
12. Legacy config_status enum collision prevents import until exact source enum contract is approved.
13. config_updated_at remains provenance; system Updated_At generated at import/commit.
14. Same expected Revision_ID activated concurrently: one winner; second receives version conflict.
15. Same idempotency key/same fingerprint replay is duplicate_noop; same key/changed fingerprint is review_required, no overwrite.
16. Invalid/current pointer/approval hash/effective time cannot advance pointer.
17. Sheet mirror timeout after DB commit yields projection_pending/reconcile; no fallback and no stale overwrite.
18. Rollback creates a new revision; no historical record rewritten; redacted snapshot cannot be used.
19. M005 missing/inactive policy or unknown hold blocks revision/history write and blocks purge.
20. Runtime reader returns only exact current pinned revision, never draft/history/another Business or secrets.

Run only targeted tests in the approved disposable PostgreSQL environment after Package A physical prereqs. Reuse existing test-register cases and do not create new T-series IDs unless a separately approved register adds them.

## 12. Open gates and prohibited assumptions

| Open gate | Why it remains open | Blocked action |
|---|---|---|
| Exact live Data_Dictionary/header/read/write permission and current rows | Latest Sheets revalidation EAI_AGAIN | Any live metadata, source, field row or projection update |
| Legacy Business_Config_Master authoritative source ownership and one-time cutover mapping | Static Crosswalk is correspondence only; no read/write permissions | Runtime use/migration/retirement of legacy source |
| Exact Status enum/source semantics | active/draft/deprecated vs active/suspended/expired conflict | Physical enum and status conversion |
| Seven nested JSON Schemas and domain/transform/relation catalogues | Existing field schemas OPEN | Operational validation/write/LLM consumption of these fields |
| Physical revision ledger/current pointer/store and exact API signatures | Only logical model exists | SQL/table/function creation or Config Engine runtime |
| Exact actor identities, role/grant split and approval quorum | Logical capabilities only | Authenticated Config APIs |
| M005 durations/clocks/expiry/hold/metadata | Package A owner gates remain open | Durable history, retention/purge |
| Profile schema/version and GLOBAL-vs-BUSINESS_SCOPED semantics | Live source/header unavailable | Profile migration/revision integration |
| Timezone and Locale ownership / time policy | Multiple distinct scopes OPEN | Schedule activation/fallback |
| Price metadata exact controlled tokens and verified inventory binding | Live Data_Dictionary unavailable; no legacy mapping | Price unit projection/write/price-dependent output |

Do not create a Config_Version fallback to timestamps, Business Profile version, deployment release or lexicographic max. Do not use JSON Config to choose a source, grant external AI, authorize Qdrant or send SMS. Do not mark any JSON field ACTIVE merely because its parent dictionary record was historically ACTIVE.

## 13. Physical implementation plan boundary

Package B physical implementation must be its own gated plan after Package A Business Registry/M005 control-plane decisions. The minimal sequence is:
1. approve Business/Profile/Config source owners and Business_Config_Master cutover/retirement proof;
2. approve exact revision schema/JSON schema catalogue/state machine/roles;
3. finalize M005 retention coverage for snapshot/audit/projection;
4. author an additive Config ledger/current-pointer migration after approved Business Registry and before source-dependent runtime;
5. implement draft/validate/approve/activate/current-read APIs with expected-version CAS and audit;
6. implement post-commit Sheet projection/outbox worker only if Sheets stays as admin/read model;
7. add targeted synthetic SQL/permission/concurrency tests and disposable PostgreSQL rehearsal;
8. leave main n8n Answer Core unchanged until its exact input adapter and Config reader contracts are separately approved.

This document does not authorize any step above by itself.

## 14. Source artifacts reconciled

- PHASE4_BUSINESS_CONFIG_JSON_CONTRACT_BOUNDARIES_DRAFT_2026-11-17.md
- PHASE4_BUSINESS_CONFIG_REVISION_LIFECYCLE_AND_HISTORY_DRAFT_2026-11-17.md
- PHASE4_PILOT_BUSINESS_CONFIG_FIELD_LINEAGE_MATRIX_2026-11-17.md
- PHASE1_BUSINESS_CONFIG_MASTER_CROSSWALK_REVIEW_2026-11-17.md
- PHASE1_PHASE4_CONFIG_OWNERSHIP_RECONCILIATION_2026-11-17.md
- PHASE4_BUSINESS_SOURCE_GOVERNANCE_CONTRACT_V1_1_2026-11-13.md
- PHASE1_PHASE4_BUSINESS_REGISTRY_M005_M006_CANONICAL_IMPLEMENTATION_BASELINE_V1_2026-11-19.md
- PHASE1_PHASE4_CANONICAL_SHARED_RUNTIME_CONTRACT_V1_FINAL_2026-11-18.md

**Classification:** Documentation-only consolidation. No live Sheet/Data_Dictionary/Crosswalk, database, schema, policy, role/grant, workflow, credential, Qdrant, provider, Docker or runtime state was changed.


## 15. Dependency clarification — required Price_Currency_Unit and Package D (2026-11-19)

The last verified Pilot Data_Dictionary snapshot marks Price_Currency_Unit required/non-nullable. The generic Config Revision Engine and its synthetic schema/ledger/CAS tests may be implemented independently, but this does **not** authorize a real business Config revision to activate with a null, scalar guess, placeholder or unverified profile.

The actual money-unit profile needs an exact verified Source Binding (Package C1) and is governed by the separate canonical Package D baseline: PHASE1_PHASE4_MONEY_UNIT_PROFILE_PRICE_EVIDENCE_AND_GUARD_CANONICAL_BASELINE_V1_2026-11-19.md and its plan docs/superpowers/plans/2026-11-19-money-unit-profile-price-evidence-guard-release-plan.md.

Dependency order for a real Business activation:
1. Package A Business Registry + M005 policy authority.
2. Package B Config Revision Engine infrastructure and schemas (synthetic implementation/tests only; no real activation).
3. Package C1 operator-only Source Connection/Binding registration and restricted verification, with Binding remaining PENDING_VERIFICATION/disabled until proof passes.
4. Package D exact money-unit profile + source/operator evidence + deterministic adapter + price-aware Guard.
5. Package B creates/validates/approves/activates the real Config revision containing the verified required Price_Currency_Unit by expected-current CAS.
6. Package C2 operational Source Sync/Resolver enablement only after the active Config and relevant Binding gates pass.

If a fresh live Data_Dictionary read changes the required/non-nullable contract, record that as an explicit owner-approved schema version update; do not weaken it by assumption. Non-price answers still require their own current Config/domain/source gates.
