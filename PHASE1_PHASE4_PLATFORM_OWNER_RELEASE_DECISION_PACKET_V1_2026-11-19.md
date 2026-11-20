## SUPERSEDING UPDATE — Engineering defaults selected, 2026-11-20

The platform owner clarified that routine technical choices must be made by engineering from the existing architecture and structural constraints, choosing the simplest effective V1 without discarding required capability. Do not send A1–A6 back as a questionnaire or treat every unresolved technical parameter as an owner decision.

Current A1–A6 decisions and retention defaults are recorded in `PHASE1_PHASE4_ENGINEERING_DEFAULTS_AND_SIMPLIFICATION_DECISIONS_V1_2026-11-20_FA.md`. That addendum supersedes the recommendation/open-question wording in Package A below. In particular, `004a_business_registry` is already present in the SQL/checksum/Apply/Rollback repository manifests; it is not merely a working label.

Only evidence-dependent tasks remain open (for example, proving a legacy import manifest) and genuine external/legal requirements that cannot safely be inferred. This does not authorize a live migration, backfill, purge, source read, credential/grant change or production release.

---
# Phase 1 + Phase 4 — Consolidated Platform Owner Release Decision Packet v1

**Date:** 2026-11-19  
**Status:** DECISION PACKET — RECOMMENDATIONS ARE NOT APPROVAL; NO PHYSICAL IMPLEMENTATION AUTHORIZED  
**Purpose:** Give the platform owner one consolidated place to decide the cross-package prerequisites for Business Registry/M005/M006, Config Revision Engine and Resource Binding/Resolver. All agents must use the same approved answers; do not ask the owner the same question separately in each phase.

## 1. How to use this packet

Each item contains:
- the exact decision that blocks implementation;
- the current evidence or conflict;
- a recommended default where a technically safe choice exists;
- what remains blocked until an explicit answer/approval is recorded.

A recommendation in this packet is not an approved owner decision. The platform owner can approve the recommendation, select another option and record it, or defer the capability. If a decision is deferred, the affected feature remains disabled/fail-closed.

## 2. Package A — Business Registry / lifecycle / M005 / M006

### A1. New Business_ID issuance and legacy import

**Decision:** Approve canonical Business_ID TEXT semantics, new-ID issuance rule and exact legacy import authority.

**Recommendation:** Preserve verified legacy IDs exactly (e.g. A001); all new IDs are opaque globally unique TEXT; no normalization, numeric coercion or semantic encoding of business name/phone/location. Import only from an approved trusted manifest. The exact character/length rule and generator must be fixed before DDL.

**Blocked:** Registry registration API, authoritative backfill and tenant-root FK validation.

### A2. Business lifecycle states and transition authority

**Decision:** Approve or amend the five-state V1 recommendation: REGISTERED, ACTIVE, SUSPENDED, OFFBOARDING, TERMINATED, including transition requester/approver authority.

**Recommendation:** Keep OFFBOARDING separate from TERMINATED; TERMINATED is terminal in normal APIs. Business lifecycle is separate from Config revision, deployment and channel-account state.

**Blocked:** Business lifecycle enum, state machine, transition API and release readiness checks.

### A3. Suspension mode and in-flight work semantics

**Decision:** Approve GRACEFUL_DRAIN as the V1 suspension behavior and accept its limitations.

**Recommendation:** Suspending Business atomically fences currently enabled channel accounts and prevents new admissions/claims. Already-attempting provider sends cannot be recalled and remain unknown until reconciled; do not label them cancelled. Business reactivation never automatically enables channels or changes contact START/STOP consent.

**Blocked:** Safe suspension transaction, M002/M003/M006 race contract and API claims about cancellation.

### A4. M005 Business and Platform retention values/bootstrap

**Decision:** Approve each class's positive duration, clock-start event, expiry disposition, minimum retained metadata, legal-hold applicability/release and purge/rollback rule. Separately approve the first Platform retention policy bootstrap proof.

**Recommendation:** No guessed TTL/default/unlimited retention. Business and Platform namespaces stay separate. Use the existing canonical class catalog; provider poll failure key is provider_poll_failure_detail. The conditional business_intake_answer_snapshot and business_intake_decision_audit classes require explicit approval before durable intake storage.

**Blocked:** M005 policy seeding, lifecycle event writes, Config history, Source Binding/Sync, purge and first-business bootstrap.

### A5. Migration identity and legacy poll prototype

**Decision:** Approve the exact additive Business Registry migration ID/file name and the disposition of the unmanifested database/migrations/005_phase1_provider_update_poll_state.sql file.

**Recommendation:** Keep M001–M004 frozen; a separate post-004 Business Registry migration is preferred (004a_business_registry is only a working label, not final). Keep the legacy 005 prototype unchanged and excluded from the explicit manifest; do not rename/transplant it into M006 because it reuses the M003 processing cursor instead of an independent safe-ack cursor.

**Blocked:** Authoring migration files and updating Apply/Rollback/checksum/CI lists.

### A6. Exact principals and capability matrix

**Decision:** Approve authenticated actor mapping and separation for onboarding, lifecycle request/approval, channel provision/verify/enable, Business and Platform retention admin/executor, audit reader, poll runtime and source scheduler/reader.

**Recommendation:** No direct Runtime DML/DDL, no PUBLIC execute, no blanket/future-function grants, no superuser/bootstrap login for runtime. Exact function grants only.

**Blocked:** Control Plane APIs, SQL SECURITY DEFINER/grants, runtime activation.

## 3. Package B — Business Profile / Behavior Config Revision Engine

### B1. Single configuration source and cutover

**Decision:** Confirm the one-way cutover from the Phase 1 incumbent candidate Business_Config_Master to the Phase 4 Pilot_Business_Config target, including timing and legacy source disablement.

**Recommendation:** No dual writers and no automatic fallback. Pilot is a proposed normalized successor, not a proven live replacement. A cutover needs fresh exact source/header/row read, canonical Business_ID reconciliation, field mapping, null/transform rules, one-time import and full read-back.

**Blocked:** Config migration, current Sheet projection writes and operational Config resolution.

### B2. Configuration Status semantics

**Decision:** Resolve the conflict between Crosswalk legacy active/draft/deprecated and Pilot Data_Dictionary description active/suspended/expired. Decide whether Status is renamed Config_Revision_Status.

**Recommendation:** Use a Config revision-only lifecycle separate from Business_Status. Candidate DRAFT → VALIDATED → APPROVED → ACTIVE; prior active becomes SUPERSEDED; REJECTED/CANCELLED remain non-current. Expires_At can be a derived temporal condition. Do not turn a Config Status into Business suspension.

**Blocked:** Physical enum, legacy value conversion and activation transition API.

### B3. Seven JSON schemas and catalogue ownership

**Decision:** Approve exact Schema_Version, keys/types/null-vs-empty/size/depth limits for the seven JSON fields, platform domain catalogue, domain-specific schemas, deterministic transform catalogue and relation catalogue.

**Recommendation:** Response_Style is Boolean preferences only; Enabled_Domains is feature selection only; Domain_Configs are domain-versioned bounded settings; Data_Sources are logical aliases only (and may be removed after legacy consumers migrate); Business_Policies are limited to contact windows/frequency caps; Field_Mappings and Relation_Rules are declarative only. Indexer_Config remains a separately owned technical contract; never merge into Domain_Configs.

**Blocked:** JSON Schema publication, Config writes/consumption, domain-based source resolver routing.

### B4. Config approval, activation and version format

**Decision:** Approve editor/validator/approver/activator/current-reader roles and exact Config_Version label format. Decide whether separate approver and activator are mandatory.

**Recommendation:** Config_Version remains string and is never sorted lexicographically; Schema_Version, Profile_Version, Revision_ID and template release remain separate. PostgreSQL immutable revision ledger + one current pointer + expected-revision CAS; Google Sheets is staging/read-only projection after canonical commit.

**Blocked:** Config ledger/API/roles/current pointer and Sheet projection.

### B5. Profile/Locale/Timezone scope

**Decision:** Confirm Business_Profile source/schema/version/cardinality and the meaning of its last-known GLOBAL scope against Pilot's BUSINESS_SCOPED config scope. Decide whether Locale and business Timezone are required and how they differ from channel/contact timezone.

**Recommendation:** One canonical Business_ID only; Profile_Version separate from Config_Version. Do not infer timezone or locale from address/phone/country/message/server. Business timezone is required only for approved business-local scheduling; contact timezone remains separate.

**Blocked:** Profile/config cutover and business-local scheduling.

### B6. Price_Currency_Unit and DEC-24 metadata

**Decision:** Approve the controlled Config projection contract and exact Data_Dictionary Source_Of_Truth/Update_Method values after a successful live metadata read.

**Recommendation:** Verified internal inventory/price source is value authority; Pilot_Business_Config.Price_Currency_Unit is controlled versioned projection only. Do not invent legacy Business_Config_Master mapping or use example IRR. Preserve one active money-unit profile per Business_ID/config revision in V1; mixed/ambiguous unit blocks price.

**Blocked:** Metadata diff, Config field write, money-unit source adapter and price Guard. Latest Sheets revalidation was EAI_AGAIN; exact tokens/row ID remain unknown.

## 4. Package C — Resource Binding / Source Resolver / Qdrant

### C1. Source ownership model

**Decision:** Choose separate workbook per Business or shared workbook with authoritative row-level Business_ID mapping.

**Recommendation:** Separate workbook per Business is compatible with the current Product/Service source schemas and simpler to verify. Existing Product and Service tabs have no Business_ID column; therefore do not treat a shared workbook as multi-tenant without row-level authority.

**Blocked:** Source Connection registration, tenant binding and legacy Qdrant ownership/backfill.

### C2. First source manifest (including A001)

**Decision:** Approve exact Business_ID → source account/principal → workbook/document → tab ID/name → schema/record-ID/field map for each domain.

**Recommendation:** Treat A001 → one workbook → Product tab product and Service tab Services as an operator-reviewed candidate only. The old A001 workflow constant is not proof of ownership. CRM remains a separate read-only source contract until its own identity/source migration is approved.

**Blocked:** Binding enablement and any source read/sync.

### C3. Google credential / Reader architecture

**Decision:** Approve the exact read-only Google service principal, Drive ACL and Reader credential mode. Choose fixed-credential per-business adapter or an approved broker if independent OAuth isolation is required.

**Recommendation:** One static Google service credential on a dedicated Source Reader adapter can be the initial controlled integration identity only if Drive ACL limits access to the exact registered source workbooks. It is not cryptographic per-tenant OAuth isolation. Never dynamically select n8n credential IDs from DB/JSON/caller.

**Blocked:** Source Reader credential, Source Sync workflow and Google source access.

### C4. Source operation/field/External-AI permissions

**Decision:** Approve exact operations, fields, filters, row limits and purpose/consumer per binding. Decide separately whether any field may ever be sent to External AI.

**Recommendation:** V1 source snapshot is read-only. Field read, External-AI disclosure, Qdrant projection and provider/send permission remain independent. Default deny; no access inferred from MAPPED/ACTIVE/Enabled_Domain.

**Blocked:** Source reads, source projections and LLM source evidence.

### C5. Qdrant tenant design and cutover

**Decision:** Approve a versioned tenant-aware candidate collection design, payload/index/point-ID strategy, per-tenant counts and rollback route after a fresh live Qdrant audit.

**Recommendation:** Shared versioned collections for many small tenants can use root Business_ID keyword tenant index plus mandatory server-side must filter on every read/write/delete. Point ID is deterministic UUID over Business_ID + Domain + Source_Record_ID. Existing untagged products/services collections remain unchanged until a separate tenant-safe cutover passes.

**Blocked:** Any Qdrant collection/point mutation, reindex or Gateway route switch. T-491 production integration remains open; prior candidate results are not active integration proof.

### C6. Incremental source event mode

**Decision:** Whether/when to approve Apps Script/HMAC signed incremental change hints as a separate future capability.

**Recommendation:** Keep disabled in V1. Use scheduled read-only Source Sync Job first. If later approved, HMAC timestamp/nonce/replay validation happens before source lookup; event body is only a row/revision hint; authoritative row is fetched from the bound source.

**Blocked:** Apps Script/webhook event ingress or incremental source write path.

## 5. Decisions that must not be pushed onto the external business respondent

The business respondent supplies factual business answers/preferences through the bounded questionnaire. They do not approve:
- Business_ID generation or import;
- Registry/lifecycle state machine;
- Platform/Business retention duration/hold/disposition;
- schema/Status enum/migration ID/roles/grants;
- source workbook ownership, service principal, credential, field permission or Qdrant tenant route;
- External-AI, provider line/template entitlement or send permission;
- live cutover, database migration or release.

Those are platform-owner, operator, engineering and governance decisions. Intake confirmation is not platform privilege authorization.

## 6. Existing automatic safety locks

Until the relevant items above are explicitly approved and tested:
- Phase 4 agent remains paused.
- Main bale_crm 2 stays inactive/unpublished and unchanged.
- No live Google Sheets metadata/source/customer/price read or write.
- All 148 Crosswalk Read/Write flags remain FALSE.
- No SQL/migration/role/grant or live PostgreSQL data change.
- No Source Binding/Google Reader/Qdrant write or existing collection modification.
- No Provider/Bale/SMS send/receive, credentials, Docker, deployment or runtime changes.
- Price-dependent output remains fail-closed.
- No unmanifested migration 005 poll prototype execution or migration.

**Classification:** Consolidated platform-owner decision packet. No owner approval is inferred by its existence.


## 7. Package D — Money Unit Profile / Price Evidence / Price-aware Guard

### D1. Exact live metadata and Price_Currency_Unit serialization

**Decision:** After Sheets connectivity is restored, approve the exact Data_Dictionary row, required/nullability/type and allowed Source_Of_Truth/Update_Method tokens; approve a strict money-unit/v1 serialization for the existing STRING field.

**Recommendation:** Preserve the last-verified required/non-nullable constraint until a fresh read proves otherwise. No null, scalar guessed label or placeholder may be used to activate a real Config revision. No live Sheet write until exact metadata and downstream readers are approved.

**Blocked:** Production Config activation and Price_Currency_Unit write.

### D2. Operator verification and source evidence process

**Decision:** Approve the authenticated platform-verifier principal/process for exact source/field/schema/denomination/effective-period proof and its evidence reference/retention mapping.

**Recommendation:** Reuse the already-governed Source Binding and Config revision audit/provenance; no currency-only registry. A pending Binding is not permission for customer or normal Source Reader access.

**Blocked:** Verified money-unit profile and any real price quote.

### D3. Decimal-safe Price Adapter and final Guard

**Decision:** Approve amount grammar/precision, source freshness, effective period, decimal arithmetic and any explicit rounding rules; approve the price-aware final Guard contract.

**Recommendation:** Keep source denomination as default display. Never let the LLM convert/round/append a unit. Existing scalar Guard cannot consume money-unit/v1 JSON; never pass the object/string to it. No price-dependent output until a profile-aware adapter and Guard are released.

**Blocked:** Current price quotation, price totals and price-dependent purchase/booking flows.

