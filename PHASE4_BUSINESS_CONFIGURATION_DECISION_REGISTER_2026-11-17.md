

## 11. DEC-01 / M005 migration-order coupling

The M005 retention policy registry is proposed to be scoped by Business_ID, but no canonical Business Registry/FK target exists in M001–M004 and the conceptual M005 design does not specify its exact Business_ID referential validation. Before authoring M005 SQL, decide whether the canonical Business Registry is introduced in a preceding additive migration, co-introduced with M005, or temporarily enforced by a trusted API with a later FK. The last option weakens referential integrity and should not be chosen without explicit justification. Do not infer migration numbers or reorder M005/M006; the approved plan must include preflight/backfill, FK, rollback, checksums, CI and least-privilege grants. Details in `PHASE4_DEC01_CANONICAL_BUSINESS_REGISTRY_GAP_AND_CONTRACT_DRAFT_2026-11-17.md`.
# Phase 4 Business Configuration — Consolidated Decision Register

**Date:** 2026-11-17  
**Status:** REVIEW REGISTER — RECOMMENDATIONS ONLY — NO OWNER APPROVAL / NO IMPLEMENTATION  
**Purpose:** Consolidate the minimum architecture decisions needed before editing live Data_Dictionary, Schema_Crosswalk, configuration sources or runtime.

## 1. Executive position

The current workbook has two business tabs with verified headers (Business_Profile=29, Pilot_Business_Config=20) and no business data rows in the latest source audit. The Data_Dictionary has 276 rows; Schema_Crosswalk has 148 rows, all with Read_Allowed=FALSE and Write_Allowed=FALSE.

The Phase 1 contract establishes three separate planes:
1. Business Profile / Behavior Configuration.
2. Business Resource and Authorization Registry.
3. Business Workflow Deployment Manifest.

It also places canonical Business_ID and business lifecycle in the PostgreSQL control-plane, and says legacy `Business_Config_Master.data_sources` contains logical source aliases only.

**No live metadata, source, permission, workflow, database or provider change is authorized by this register.** No Gemini action is required to continue design.

## 2. Decision register

| ID | Decision needed | Evidence / conflict | Recommendation | What remains blocked until resolved |
|---|---|---|---|---|
| DEC-01 | Canonical Business_ID authority | Phase 1 assigns identity to PostgreSQL control-plane; Data_Dictionary says Business Admin; Sheet keys use different scopes | Treat both Sheet Business_ID cells as references/FKs to one control-plane-issued ID; clarify GLOBAL vs BUSINESS_SCOPED row semantics and Source_Of_Truth label | Any runtime tenant resolution, source migration or activation based on Sheet ID |
| DEC-02 | Meaning/name of Pilot `Status` | Crosswalk describes legacy config_status as active/draft/deprecated; Pilot dictionary description says active/suspended/expired; neither has an independent enum schema | Make it configuration-revision lifecycle only; consider rename to `Config_Revision_Status`. Keep business suspension/expiry in control-plane. Candidate legacy meanings are not an approved enum | Status enum, state transitions, Crosswalk migration and activation logic |
| DEC-03 | Business vs contact Timezone | Business_Profile, Pilot_Business_Config and Pilot_Contacts Timezone are all OPEN; no legacy source mapping; Phase 1 deployment config contract does not assign timezone | Do not use Business_Profile.Timezone. Add/retain business timezone only if business-local schedules need it; keep contact timezone separate for recipient-local schedules. Both require explicit source/owner rules | Any local scheduling, quiet-hours or Phase 4 due-time computation |
| DEC-04 | Business Locale | Pilot Locale is OPEN and no legacy source mapping exists | Decide if locale belongs to business, channel, contact or individual request. Prefer per-channel/contact resolution unless the business has a genuine global language policy | Any fixed locale fallback/default in response generation |
| DEC-05 | Price_Currency_Unit ownership | Last verified Pilot field metadata said required/ACTIVE/manual, Source_Of_Truth=Business Profile; no Business_Profile header and no legacy Business_Config_Master Crosswalk source field. This original owner-supplied recommendation is superseded by DEC-24. | Keep the field required, but derive its value from the operator-verified internal inventory/price authority; the respondent never supplies it. Resolve Source_Of_Truth authority-vs-plane semantics and controlled Config-Engine update after the exact live allowed tokens are reread. | Real business onboarding and price display remain blocked until the internal source profile is verified; no currency may be invented |
| DEC-06 | Data_Sources_JSON meaning | Crosswalk currently calls it an authoritative connection registry; Phase 1 explicitly says aliases only | If retained, logical aliases only. Exact workbook/tab locators, principals, credentials and allowlisted fields stay in Source Binding / Resource Authorization Registry | Any source connection, source read or indexing |
| DEC-07 | JSON field schemas | Seven target JSON fields have distinct purposes; six target definitions are OPEN; Business_Policies parent is ACTIVE but nested contract is absent | Adopt separate versioned schemas; no arbitrary code/SQL/prompts. Business_Policies limited to contact windows and frequency caps; Response_Style holds greeting/emoji/help prefs | Any JSON migration, validation, workflow consumption or LLM projection |
| DEC-08 | Config version/history storage | Pilot table primary key is Business_ID, so one current row per business; duplicate historical rows violate key model; Sheets do not prove atomic CAS | Prefer immutable PostgreSQL control-plane revision ledger + one current pointer transaction; Sheets as admin staging/read-only projection. Physical schema/location remains to be reviewed with M005/M006 and least-privilege roles | Automated config update, concurrent writers, rollback and version history |
| DEC-09 | Updated_At vs legacy config_updated_at | Crosswalk maps legacy config_updated_at to target Updated_At; dictionary says Updated_At is SYSTEM_AUTO | Generate target Updated_At on commit; preserve legacy timestamp as source provenance/history or define a one-time import rule | Timestamp migration and audit lineage |
| DEC-10 | Verification/provenance fields | Source_Verified is STRING and OPEN; Verification_Status, Source_System and Source_Record_ID OPEN | Do not cast strings or infer verification from non-empty. Define trusted verifier, status vocabulary, evidence and freshness. Keep provenance separate from authorization | Any verified/active projection based on these flags |
| DEC-11 | Legacy source cutover | Phase 1 says Business_Config_Master is starting source; Pilot target migration/cutover not proven | Define explicit source→target mapping, one cutover point and no dual-write/fallback. MAPPED is correspondence, not permission. Keep Phase 1 source contract authoritative until cutover evidence exists | Source migration, runtime switch and retirement of legacy source |
| DEC-12 | Effective/expiry timestamps | Pilot Effective_At / Expires_At are SYSTEM_AUTO, but their meaning relative to revision validity is not fully defined | Treat as UTC revision validity instants, checked separately from status. If used for business lifecycle, that would violate the plane separation | Effective config selection and expiry behavior |
| DEC-13 | Indexer configuration location | Legacy indexer_configs is OPEN and current Crosswalk attempts low-confidence mapping into Domain_Configs_JSON | Keep separate from business domain configs. Place technical ingestion/indexer policy in a separately governed technical/deployment registry if still needed | Migration or runtime use of legacy indexer_configs |

## 3. Recommended decision defaults (safe if no answer)

These are conservative defaults, not owner approvals:
- Unknown, missing, stale or contradictory configuration is BLOCKED; do not activate.
- Keep all three Timezone definitions OPEN; never use server timezone as fallback.
- Keep Price_Currency_Unit required for any price answer and populate it only from a verified internal inventory/price profile under DEC-24. If missing or unverified, the response guard must not add a currency symbol/name or quote the price.
- Keep every JSON field OPEN until its exact versioned schema is approved, except the existing parent definition status of Business_Policies_JSON remains unchanged; its nested schema is still not operational.
- Keep all Crosswalk Read/Write flags FALSE; no External-AI permission is inferred or added.
- Treat Data_Sources_JSON as aliases only; never as source access authority.
- Keep all Phase 4 workflows inactive, the four SMS.ir POST/GET HTTP nodes disabled and manual send authorization FALSE.
- Do not read customer sheets, write Qdrant, call Provider/SMS.ir, modify PostgreSQL or change Docker/runtime during this design review.

## 4. Decision dependencies / critical path

1. DEC-01 and DEC-06 are foundational trust boundaries: canonical tenant identity and source-resource authorization must be separate before any source binding can be activated.
2. DEC-02, DEC-08, DEC-09 and DEC-12 define the configuration version, validity and update semantics. These must be settled together, not one field at a time.
3. DEC-03, DEC-04 and DEC-05 define business-owned settings and any missing owner-supplied values.
4. DEC-07 and DEC-10 define how JSON and verification/provenance fields become safe structured inputs.
5. DEC-11 is the cutover gate: no old/new source dual authority.
6. Only after these decisions should a precise Data_Dictionary/Crosswalk delta be reviewed. A metadata correction still does not grant Read/Write/External-AI permission.

## 5. Artifacts that support this register

- `PHASE1_BUSINESS_DEPLOYMENT_CONFIGURATION_CONTRACT_2026-11-11.md`
- `PHASE1_BUSINESS_SOURCE_BINDING_DESIGN_2026-11-10.md`
- `PHASE1_PHASE4_CONFIG_OWNERSHIP_RECONCILIATION_2026-11-17.md`
- `PHASE1_BUSINESS_CONFIG_MASTER_CROSSWALK_REVIEW_2026-11-17.md`
- `PHASE4_PILOT_BUSINESS_CONFIG_FIELD_LINEAGE_MATRIX_2026-11-17.md`
- `PHASE4_METADATA_CORRECTION_DIFF_DRAFT_2026-11-17.md`
- `PHASE4_BUSINESS_CONFIG_JSON_CONTRACT_BOUNDARIES_DRAFT_2026-11-17.md`
- `PHASE4_BUSINESS_CONFIG_REVISION_LIFECYCLE_AND_HISTORY_DRAFT_2026-11-17.md`

## 6. Current state and authorization boundary

This register is design/review only. No owner decision has been applied to live Google Sheets. No Data_Dictionary or Schema_Crosswalk row, source row, registry entry, PostgreSQL object, workflow, credential, Qdrant collection, Provider/SMS endpoint, Docker file or runtime was changed. The 148 Crosswalk rows continue to deny Read and Write.



## 7. Addendum — DEC-08 dependency on M005 retention and least privilege (2026-11-17)

A review of the Phase 1 M005 retention matrix and M005 schema/purge design found that the proposed Phase 4 business-configuration revision ledger is not currently named as an explicit retention class. If PostgreSQL is selected as the canonical ledger store, this must be resolved before M005 is finalized or before a later migration accepts configuration revision writes.

Required separate logical retention classes for owner review:
- `business_config_revision_snapshot`: validated configuration snapshots, with owner-selected clock start, duration, expiry action, legal-hold rules and retained metadata/hash.
- `business_config_revision_audit`: revision lifecycle/admin approval evidence, with an independent retention period and expiry action.
- `business_config_projection` only if the Sheet/current projection stores a separately retained payload rather than a reproducible pointer.

The snapshot's append-only semantics apply while retained; approved retention may later redact/archive content while preserving the logical revision record, policy version, permitted fingerprint and a redaction audit. A redacted snapshot is not a rollback source. Do not purge a current revision or one in an unresolved activation/rollback, and treat unknown hold state as held.

DEC-08 is therefore split into four sub-gates: (A) store/atomicity/current-pointer/CAS; (B) M005 snapshot + audit retention; (C) exact least-privilege API/role matrix; (D) Sheet projection and reconciliation. The existing Phase 1 privilege contract uses crm_owner (NOLOGIN), crm_migrator and crm_runtime with exact function-level EXECUTE permissions, no runtime direct table DML/DDL and fixed search_path. Do not invent or grant a new role until the complete config-specific privilege matrix is reviewed.

See `PHASE4_BUSINESS_CONFIG_HISTORY_M005_RETENTION_AND_ROLE_ALIGNMENT_DRAFT_2026-11-17.md`. This addendum does not choose a store, duration, role, grant, expiry action or approve a migration.


## 8. Addendum — DEC-01 physical registry gap (2026-11-17)

Static inspection of M001–M004 confirms that the architecture assigns Business_ID/lifecycle to the PostgreSQL control-plane, but the reviewed SQL drafts do not physically define a canonical `business_registry` table or Business_ID issuance/lifecycle API. M001 creates `crm_control.channel_accounts.business_id` as text in its composite key, but no FK to a business registry is present. The channel-account registry therefore binds an account to a Business_ID value; it does not itself issue or establish that Business_ID.

DEC-01 must therefore include a separate decision to approve the canonical registry contract and additive migration path, not merely clarify Sheet column descriptions. Required sub-decisions include immutable ID issuance/import format, business lifecycle enum/transitions, Business_Profile GLOBAL vs Pilot_Business_Config BUSINESS_SCOPED semantics, lifecycle audit/retention, and exact API/role grants. See `PHASE4_DEC01_CANONICAL_BUSINESS_REGISTRY_GAP_AND_CONTRACT_DRAFT_2026-11-17.md`.

This does not alter the dedicated-workflow architecture: the control-plane registry remains the central administrative identity authority, while each Business_ID receives its own dedicated workflow bundle materialized from shared templates. It does not imply a shared multi-tenant processing workflow.

No migration, FK, row, permission, workflow or runtime change was made. DEC-01 remains open until the owner accepts the authority and the complete physical/lifecycle contract.


## 9. Clarification — the three lifecycle dimensions remain separate

For DEC-01/DEC-02, distinguish the business account lifecycle, a configuration revision lifecycle and a dedicated workflow deployment lifecycle. These belong to different control-plane entities and cannot share one generic `Status` field. Business suspension must not be represented by marking a config revision inactive; deprecating a config revision must not automatically terminate a business deployment. Exact enums and transitions remain owner-approved decisions.


## 10. Dedicated workflow architecture clarification

A canonical central Business Registry is compatible with the owner's dedicated-workflow-per-business requirement. The registry provides trusted Business_ID issuance/lifecycle and links verified channel/source accounts and deployment manifests. Processing remains in a dedicated workflow bundle per Business_ID, materialized from shared templates. Do not interpret the registry as authorization to replace dedicated bundles with one shared multi-tenant workflow or to create separate n8n infrastructure per business by default.


## 12. DEC-01 tenant-root inventory expansion

The Business Registry FK/preflight scope includes three existing tenant roots, not only `channel_accounts`: (1) `crm_control.channel_accounts.business_id`; (2) `crm_runtime.customer_state.business_id`; and (3) `crm_identity.identity_operations.business_id`. The latter also repeats identity/business/channel/account scope without a composite FK tying the scope to `identity_id`; M004 is frozen, so any correction must be additive and separately tested. Remaining child tables mostly inherit tenant validity through composite FKs. See the expanded preflight in `PHASE1_BUSINESS_REGISTRY_MIGRATION_ORDER_AND_M005_BOOTSTRAP_CONTRACT_DRAFT_2026-11-17.md`.


## 13. M005 retention class extension and bootstrap audit boundary

The M005 owner-review package must include the additional logical classes in `PHASE1_M005_POLICY_CLASS_EXTENSION_BUSINESS_REGISTRY_AND_PHASE4_CONFIG_DRAFT_2026-11-17.md`:
- per-business `business_lifecycle_audit`;
- per-business `business_config_revision_snapshot` and `business_config_revision_audit`;
- conditional `business_config_projection` only if a materialized payload is retained separately;
- platform-scoped `retention_governance_audit` for policy/hold/disposition/purge administration and bootstrap.

The platform-scoped audit is not a default or fallback for any tenant content class. Per-business content writes remain blocked without the exact approved per-business policy. First-business onboarding must atomically create the canonical identity, the complete initial owner-approved policy set, and the initial lifecycle event under its now-active policy (or use a separately approved bootstrap audit route). No duration or expiry action is preselected.


## 14. DEC-01 business suspension operational enforcement choice

Owner review must choose GRACEFUL_DRAIN vs HARD_STOP. Static M002/M003 review shows that setting `channel_accounts.enabled=false` blocks new inbound/provider updates, new conversation/provider batch claims and new outbound claims, while existing active conversation batches may still be reclaimed/finished; provider outcomes and receipts remain reconcilable. This is a graceful admission/send stop, not a hard stop. The recommended GRACEFUL_DRAIN behavior and its exact M006 poll lease/heartbeat/safe-ack gates are defined in `PHASE1_BUSINESS_LIFECYCLE_OPERATIONAL_ENFORCEMENT_AND_DRAIN_CONTRACT_DRAFT_2026-11-17.md`.

Reactivation must not auto-enable any account; each channel account is explicitly re-enabled only after readiness checks. Owner must also decide if identity admin actions remain available while the business is suspended. M006's first approved implementation must require verified+enabled account for poll lease claim, reject heartbeat/safe-ack after disablement, and permit exact lease release.


## 15. Suspension cannot promise cancellation of pre-claimed sends

Under current M002 semantics, `claim_outbound_intent` commits an `attempting` state and returns the payload before the external HTTP request. If suspension happens after that claim, the request may still be sent. Therefore GRACEFUL_DRAIN means “no new claims after the suspension fence; pre-claimed attempts may settle,” not “zero messages can reach the provider after the status changes.” Exact provider outcomes/receipts remain reconcilable; unknown attempts are not auto-cancelled or resent. A hard-stop needs a separate dispatch fence and still cannot recall provider-accepted requests. Business suspension must never mutate per-contact opt-in/opt-out state.


## 16. M005 scope boundary — no fake system Business_ID

The proposed `retention_governance_audit` is platform-scoped and must not be inserted in the per-business `retention_policies` namespace. Use an explicit platform policy namespace and resolver, separate from all Business_ID + record_class policy rows. It cannot be a fallback for missing tenant policies. Business lifecycle/config snapshot/config audit/M006/source-sync/catalog classes remain Business-scoped. The first platform policy must be bootstrapped with owner-approved values in M005; first-business onboarding then atomically creates the Business_ID, initial Business policies, platform governance audit entries and initial Business lifecycle event. Details: `PHASE1_M005_PLATFORM_VS_BUSINESS_RETENTION_SCOPE_AND_BOOTSTRAP_CONTRACT_DRAFT_2026-11-17.md`.


## 18. Consolidated implementation reference

The implementation-facing contracts have now been consolidated in `PHASE1_BUSINESS_REGISTRY_M005_M006_CONSOLIDATED_TECHNICAL_IMPLEMENTATION_SPEC_DRAFT_2026-11-17.md`. It is the single technical entry point for the proposed Business Registry migration, tenant-root FKs, business lifecycle enforcement, M005 Business/Platform policy scopes, composite policy-assignment FK, M006 suspension gates, role model, migration tooling and targeted tests. The detailed source documents remain supporting evidence. This does not close any owner decision or authorize SQL/DDL.


## 19. DEC-01 candidate to reduce migration rework

A compatible candidate recommends: retain Business_ID as immutable globally unique TEXT (M001–M004 already use TEXT; preserve approved existing identifiers such as A001), and use a minimal separate Business_Status state machine with REGISTERED, ACTIVE, SUSPENDED and terminal TERMINATED semantics. ACTIVE only permits separate readiness-checked channel enablement; it does not auto-enable accounts. SUSPENDED uses GRACEFUL_DRAIN unless the owner expressly requests HARD_STOP. A working migration identifier 004a_business_registry is suggested only to place the additive registry after M004 and before reserved M005/M006; it is not selected. Full definitions and targeted tests: `PHASE1_BUSINESS_ID_TEXT_FORMAT_AND_LIFECYCLE_STATE_MACHINE_CANDIDATE_DRAFT_2026-11-17.md`.


## 19. Fast-track recommended defaults (not approved)

A concise owner recommendation package is available in `PHASE1_BUSINESS_REGISTRY_OWNER_DECISION_RECOMMENDATIONS_FAST_TRACK_DRAFT_2026-11-17.md`. It recommends: immutable opaque TEXT Business_ID issued only by trusted onboarding; preserve verified legacy IDs such as A001; lifecycle states REGISTERED → ACTIVE → SUSPENDED / OFFBOARDING → TERMINATED; GRACEFUL_DRAIN v1; no cascade deletion; and explicit readiness checks before reactivation. These remain recommendations only. Owner approval is still required for every item, exact transition authority, import rules, migration order, retention values and role grants. No SQL or live metadata was changed.


## 20. DEC-14 — Least-privilege capability separation and migration-005 artifact

A static review of M001–M004 confirms the current principal split (`crm_owner` NOLOGIN, controlled `crm_migrator`, exact-EXECUTE `crm_runtime`) and the exact function-grant groups. It also confirms that `crm_migrator` currently holds the M003 provider operator APIs and M004 identity lifecycle APIs. That existing grant pattern must not be expanded into general Business administration, Config editing/approval or retention purge.

A capability matrix is now recorded in `PHASE1_BUSINESS_REGISTRY_AND_PHASE4_CONFIG_LEAST_PRIVILEGE_CAPABILITY_MATRIX_DRAFT_2026-11-17.md`. It separates schema deployment, Business_ID issuance, Business lifecycle administration, channel-account administration, Config draft/approval/runtime-read, identity operations, Business retention execution, Platform retention administration, audit reading and workflow deployment. Capability labels are proposals only; no physical role name or grant is approved.

**Additional release blocker:** repository path `database/migrations/005_phase1_provider_update_poll_state.sql` exists and embeds migration identifier `005_phase1_provider_update_poll_state`, but the current README/sandbox/CI manifest enumerates only 001–004. The migration plan reserves M005 for retention and M006 for polling. Do not run, register, renumber or rename this file until the migration owner resolves its disposition and the approved ordered manifest. The static review did not inspect live PostgreSQL state.

DEC-14 remains OPEN. Owner approval is required for trusted principals, separation of duties, physical roles/memberships, API surfaces, exact grants and the migration-005 artifact disposition. No role, grant, SQL, CI, Sheet, workflow, provider or runtime change was made.


### DEC-14 technical addendum — disposition recommendation for legacy poll-state SQL

The unmanifested `005_phase1_provider_update_poll_state.sql` is more than a numbering conflict. Its read function computes `next_offset` from M003 `last_contiguous_update_id + 1` and blocks another poll when the next journal item is present but still `received`/pending CRM processing. The newer M006 contract instead uses an independent `safe_ack_update_id` and may acknowledge a durably journaled contiguous prefix while CRM business processing remains pending. The old function therefore couples provider polling to a different cursor and is not safe to transplant directly into M006.

**Recommended, not approved:** quarantine it as a superseded unmanifested prototype; exclude it from all manifests; do not execute, simply rename it to M006, or merge its function into the new design. If an equivalent read API is still needed, re-author it over the authoritative M006 poll cursor and its safe-ack semantics. Preserve the old file for audit until the migration owner decides archive/removal. DEC-14 remains OPEN.


## 21. DEC-15 — Unified control-plane API and authorization contract (2026-11-17)

A new operation-level contract consolidates the Business Registry, channel-account, Config revision, M005 retention and M006 polling API boundaries: `PHASE1_PHASE4_CONTROL_PLANE_API_AUTHORIZATION_AND_ACCEPTANCE_CONTRACT_DRAFT_2026-11-17.md`.

It defines trusted actor/Business_ID rules, atomic/idempotent operation outcomes, separate editor/approver/runtime-reader/retention/poll capabilities, channel enablement and graceful suspension behavior, Business-vs-Platform policy enforcement, M006 safe-ack/gap semantics, and focused proposed security cases API-01…API-21. These labels are local to the draft and are not changes to the frozen acceptance register.

The contract records that M006's current assignments (crm_runtime for poll execution and crm_migrator for selected provider-ingress operator actions) remain provisional and must not become grants by assumption. It preserves the existing exact M002/M003/M004 grants and denies direct runtime table access.

DEC-15 remains OPEN. API labels are not SQL signatures; physical roles, actor mapping, lifecycle values, store selection, M005 policy values, poll baseline, migration ID and legacy migration-005 disposition remain owner decisions. No tests were run and no implementation was authorized.


## 22. DEC-16 — Questionnaire-only business onboarding; no external owner access (2026-11-17)

The business interaction model is now defined as **questionnaire-only**. A business owner/respondent supplies business facts and preferences through a versioned question list; the platform operator validates and personalizes a bounded Config for that business. The respondent receives no account, role, panel, API, n8n, PostgreSQL, Sheet, credential or provider access.

The business respondent does not approve platform security, role/grant, tenant isolation, source Read/Write/External-AI, consent/STOP handling, retention framework, provider entitlement, workflow activation or production release. Confirmation of an intake summary validates business facts/preferences only.

Earlier "owner decisions" are reclassified into Business Intake Inputs, Operator Setup Tasks, Platform Governance Decisions and Internal Architecture Decisions. Business Intake Inputs (such as business timezone, services, hours, language, goals, source-of-truth descriptions, preferred follow-ups and escalation rules) are collected using the versioned questionnaire and mapped within approved schemas. Platform and architecture decisions remain internal to the platform owner/operator and must not be delegated to a business respondent.

The canonical questionnaire and governance framework is `PHASE1_PHASE4_BUSINESS_INTAKE_QUESTIONNAIRE_AND_INTERNAL_DECISION_GOVERNANCE_FRAMEWORK_DRAFT_2026-11-17.md`. It defines the v1 question bank, no-secret/no-customer-data boundary, internal Decision Packet, immutable answer/change history, operator-led Sheet/provider setup sequence and internal release gates.

DEC-16 records the platform's intended interaction model. It does not authorize a form/panel, data collection, persistent storage, source connection, Sheet/DB/workflow change or production release. Business-specific intake answers remain unavailable until the questionnaire is actually sent and returned.


## 23. DEC-17 — Bounded-choice business intake V2 (2026-11-17)

The respondent questionnaire is changed from open-ended V1 to a closed-choice/range-based V2. The current Persian draft is `BUSINESS_INTAKE_QUESTIONNAIRE_FA_V2_BOUNDED_2026-11-17.md`; the technical validation contract is `PHASE1_PHASE4_BOUNDED_BUSINESS_INTAKE_SCHEMA_AND_VALIDATION_RULES_DRAFT_2026-11-17.md`. V1 is retained as history only and is superseded for new intake.

V2 uses allowlisted choices, multi-select ceilings, exact character limits, structured repeat limits, numeric ranges and time steps. There is no unlimited contact-frequency option. Business contact preferences remain subordinate to platform-approved windows, per-contact permissions, provider/country restrictions and internal policy. "Other" is review-only and never mutates catalogues or grants permissions.

DEC-17 is a platform intake-design decision only. The actual option catalogues and platform ceilings must be internally approved before publishing a live questionnaire. No form/panel was created, no live workbook/metadata changed, and no business data was collected.


## 24. DEC-18 — Simplified Persian respondent intake V3; specialist configuration remains operator-owned (2026-11-17)

The respondent-facing intake is simplified from the 38-question bounded V2 to a 10-question Persian-only V3:
- BUSINESS_INTAKE_QUESTIONNAIRE_FA_V3_SIMPLE_2026-11-17.md
- Validation and owner-confirmation contract: PHASE1_PHASE4_SIMPLE_BUSINESS_INTAKE_SCHEMA_AND_OWNER_CONFIRMATION_FLOW_DRAFT_2026-11-17.md

V2 and its validation matrix are superseded for new business intake and retained only as design history.

Business respondents provide only basic facts/preferences: business name and description; city and address (no geographic service radius/coverage area); operating hours; principal products/services; high-level expected system help; preferred response tone/length; a conservative weekly preference for automated business-initiated follow-up; and whether official information is ready. Persian is the only current language and is fixed by the platform.

The respondent does not select channels, providers, sender lines/templates, human roles or escalation routes, exact post-purchase events/triggers/offsets, message-purpose classifications, customer groups, technical source types/IDs/fields/relations, access permissions, execution rules, stop rules or release parameters. The platform operator derives these from the approved internal catalogue and verified business context. A narrow additional question may be sent only when a real implementation dependency requires it.

The platform first creates a proposed configuration. Only after this is prepared does the business receive a human-readable summary and confirm/correct business facts and preferences. This confirmation is not technical authorization, source permission, customer consent, provider entitlement, outbound send permission or release approval.

DEC-18 supersedes DEC-17 for the respondent-facing question set and control surface. The existing V2 limits remain historical and must not be interpreted as extra questions or owner decisions in V3. All specialist decisions and safety gates remain internal.

No live form, respondent account, panel, Sheet/DB/schema/role/grant/workflow/credential/provider/Qdrant/Docker/runtime mutation or real data collection was performed. No tests were executed.


## 25. DEC-19 — No respondent-selected or fixed business-industry taxonomy in initial intake (2026-11-17)

For the current onboarding stage, the respondent does not select an industry/business-type category, and the platform does not depend on a fixed sector list or one-category-per-business taxonomy. The business describes itself in its own words, and the original description is preserved.

The later DEC-22 clarifies that this does not prohibit an internal evidence-based and operator-reviewed descriptive interpretation of the business. That interpretation is not a fixed taxonomy, does not need one label per business, and must not automatically drive capabilities or policies. DEC-22 supersedes the earlier wording only where DEC-19 could be read as prohibiting all internal interpretation.

No schema, column, category catalogue, role, permission, workflow, provider, database or live form was created or changed. No real business data was collected.


## 26. DEC-20 — Do not require a fixed/public Business_Category for V3 onboarding (2026-11-17)

V3 does not collect an industry/business-type/category choice from the respondent and does not depend on a fixed taxonomy. DEC-23 defines the required Business_Category value as a concise, neutral, open-text descriptor created by the platform/operator from Q02/Q05 and reviewed before writing. The existing field remains Required=True and Nullable=False; no fixed enum or default is introduced.

If evidence is insufficient to define a factual descriptor, obtain one focused clarification rather than guessing. The full internal interpretation remains separate from the short public-facing Business_Category phrase. DEC-23 supersedes the earlier optional/nullable proposal in this section.

DEC-20 changes only the intake/schema compatibility contract. No live Data_Dictionary, Sheet or database metadata was changed.

## 27. DEC-21 — Historical proposal: Price_Currency_Unit optional for base Config (superseded by DEC-24)

This was the earlier proposal because the simple questionnaire did not ask respondents for currency/unit. It is now superseded. The respondent still does not supply currency/unit, but the internal inventory/price master becomes the source of truth under DEC-24. Keep Price_Currency_Unit required and populate it only from verified source metadata. Do not use an owner statement or an inferred default.

## 28. DEC-22 — Flexible internal business interpretation without fixed taxonomy or category bias (2026-11-17)

The user clarified the intended approach: the platform team determines how to understand and describe a business internally, but must not tie that understanding to a narrow list of predefined industry categories. This refines DEC-19 and DEC-20.

Adopted design:
- The business owner continues to provide a natural-language description and short list of actual products/services; no category question is added.
- Preserve the respondent's original description verbatim.
- When helpful, the platform/operator creates a concise internal operational interpretation based on Q02, Q05 and Q06. It may be multi-faceted, descriptive and open-vocabulary; no forced single label or closed industry taxonomy.
- Every meaningful assertion must be traceable to the actual respondent answer. Uncertain details remain unknown or are sent for clarification.
- Do not infer business model, customer behavior, prices, opening practices, warranties, return policies, urgency, service level or other traits from business name, city, geography or stereotypes about an industry.
- The operator may correct or reject the proposed interpretation. It is not shown as a definitive category to the business owner unless a factual summary specifically needs it.
- A concise operator-approved descriptor may populate the existing public Business_Category string field as open text; the full internal interpretation remains separate. Neither the descriptor nor the full interpretation by itself enables a workflow, feature, data source, provider, permission, outbound message, pricing rule or business policy.
- No separate fixed category list or per-industry setup branch is created. Only demonstrated operational needs may lead to a narrowly scoped future configuration.

The internal design contract is PHASE1_PHASE4_INTERNAL_BUSINESS_INTERPRETATION_AND_BIAS_CONTROL_CONTRACT_DRAFT_2026-11-17.md.

DEC-22 supersedes the broad "no internal interpretation" reading of DEC-19/DEC-20 while preserving the rule that respondents never choose a fixed category and the system never depends on a closed industry taxonomy.

No schema, field, workflow, source permission, DB, provider, live form or operational behavior was changed by this decision.


## 29. DEC-23 — Operator-defined open-text Business_Category; no fixed industry list (2026-11-17)

The user clarified that category selection is removed from the respondent-facing form, but the platform team still defines the business descriptor. The platform must not depend on a narrow, preselected list of industries or business types.

Adopted rule:
- Keep the existing Business_Profile.Business_Category field (STRING, PUBLIC, Required=True, Nullable=False in the last verified metadata snapshot).
- The respondent never selects or supplies this value.
- The platform/operator defines a short, neutral, open-vocabulary descriptor from the explicit Q02 business description and Q05 products/services.
- The descriptor may combine multiple aspects (for example, selling and repairing a product type) and is not restricted to a single fixed industry enum.
- A model may propose wording only where exact field-level external-processing permission exists; otherwise the operator determines the phrase directly from the submitted business facts. In every case, the operator reviews and approves the final value before it is written.
- The original Q02 text remains preserved separately in the Intake record. The optional Business_Description field remains OPEN and is not written until its own contract/permission is approved.
- If the source answers are not sufficient to define a neutral factual descriptor, ask one focused clarification; do not default to OTHER, UNCLASSIFIED, or an invented label.
- The descriptor is public-facing, so it must be factual, concise and safe to display. It must not encode stereotypes, sensitive assumptions, customer behavior, geography-based inference, or speculative service promises.
- The descriptor is not a feature switch, pricing input, policy, permission, workflow selector or source authorization. Business behavior continues to be derived from explicit needs, verified facts and separate release gates.

This supersedes the optional/nullable Business_Category proposal in DEC-20. Keep Required=True and Nullable=False; no metadata/schema mutation is needed solely to support the new interpretation, provided the operator-approved descriptor is available.

No live Business_Profile row or Data_Dictionary metadata was written or changed by this decision.


## 30. DEC-24 — Inventory/price master is authoritative for currency and denomination (2026-11-17)

The user clarified that prices and their currency/unit must always align with the platform's own inventory/stock and pricing records. The business owner's claim about whether values are Rial or Toman is not authoritative.

Adopted rules:
- Do not ask the business owner to choose or declare the currency/denomination in the intake form.
- The operator identifies and verifies the authoritative internal inventory/price master and its actual currency, denomination and amount scale fields.
- If inventory itself stores price and its unit, use those exact values. If the inventory system stores quantities only, use the designated authoritative price master reconciled with inventory; do not use a verbal business-owner claim as a source of record.
- Pilot_Business_Config.Price_Currency_Unit remains required and non-nullable. It is populated only from verified source metadata/mapping, never from an example value or country guess.
- The unit contract must preserve at least the ISO currency identity, source denomination, amount scale/precision, unit-profile version, source field/system, effective-from date and verification evidence. The current STRING column must not be populated until the approved serialization is defined.
- A bare currency code such as IRR is insufficient where source amounts can be recorded in different denominations. Rial/Toman must be distinguished; conversion must be explicit, reversible and version-aware.
- If inventory and price sources conflict, or the source lacks an unambiguous unit, block price quoting and transactions until the operator reconciles the source. Do not choose based on the owner statement.
- A source-unit change creates a new effective-dated configuration revision. Historical prices retain the unit/version under which they were recorded.
- This source-of-truth rule does not grant source read permission, external AI processing, provider access or a send permission. Exact field-level source authorization remains independent.

DEC-24 supersedes the earlier optional/nullable proposal in DEC-21. It also clarifies that Q10 price-list readiness is only an availability statement, not currency evidence.

No live inventory, source rows, Sheet values, Data_Dictionary, Crosswalk permissions or production configuration were changed.

## 31. DEC-24 — operational validation contract and test scope (2026-11-17)

DEC-24 remains the accepted source-of-truth rule: the verified internal inventory/stock and price source controls currency identity, stored denomination and amount scale; the business respondent does not.

The implementation-facing detail is now recorded in `PHASE1_PHASE4_AUTHORITATIVE_INVENTORY_MONEY_UNIT_AND_PRICE_VALIDATION_CONTRACT_DRAFT_2026-11-17.md`. It defines:
- source precedence when inventory carries price vs. when a separate price master is required;
- exact item/variant/location/effective-period reconciliation;
- distinct ISO currency, source denomination, amount scale and stock UOM;
- versioned and effective-dated money-unit profiles;
- source-preserving display, decimal-safe arithmetic and explicit-only conversion;
- stale/missing/conflicting/ambiguous-source fail-closed behavior;
- 28 synthetic MU-* acceptance fixtures.

**Status:** the 28 fixtures passed an isolated local synthetic reference-rule check (28/28 expected outcomes). This is not an n8n/Sheets/DB/provider integration test. No actual inventory values were read. No live Sheet/Data_Dictionary/Crosswalk, source binding, permission, credential, database, workflow or provider state was changed. `Price_Currency_Unit` remains Required=True / Nullable=False in the last verified metadata snapshot and must be populated only from the verified internal profile using a separately approved serialization. The last verified `Source_Of_Truth=Business Profile` and manual update metadata no longer match DEC-24; a future approved metadata diff must correct the logical source owner and derived update path after checking the actual allowed metadata values.

## 32. DEC-24 metadata revalidation blocker (2026-11-17)

A read-only inspection confirmed the existing metadata-summary workflow is bound to the native Google Sheets resource picker entries for the correct workbook and the `Data_Dictionary` / `Schema_Crosswalk` tabs. Two manual read-only execution attempts failed on the first Google Sheets request with DNS `EAI_AGAIN` for `sheets.googleapis.com`. No rows were returned. The workflow configuration was not changed and no business/profile/customer data was read in this revalidation attempt. Do not make a third retry in this task. Treat the previous metadata snapshot as last-known evidence; no metadata correction or serialization write is authorized until a successful read and downstream-consumer review.

## 33. DEC-25 — Money-unit profile requires a profile-aware adapter; legacy response guard is not compatible (2026-11-17)

A read-only static review compared the `money-unit/v1` contract with the existing synthetic price-response guard harnesses and the main Phase 4 lifecycle workflow.

Findings:
- T-434 (`GmrJ9z5XGYxiQtPQ`) and T-436 (`IwQkgqQhAqiAT0KU`) use null legacy currency fields in their synthetic contexts. Their Response Guard reads `price_currency_unit` / `currency_unit` / `currency` / `price_currency` as scalar display text.
- T-437 (`h4eX4E067KXzZeyr`) hardcodes `"تومان"` in a synthetic context and does not include source-verification evidence. It is not evidence that a verified inventory controls the amount denomination.
- The current scalar guard does not parse `money-unit/v1`, bind the profile to a source verification record or enforce denomination/effective-version consistency. Passing a JSON profile to it is unsafe.
- The Main Phase 4 lifecycle workflow uses approved-fact boundaries for material claims and its business-knowledge query prohibits inferring prices. Price/catalog intelligence remains a separate parked extension and must not be added to the lifecycle path as part of this change.

Required boundary:
- A separate strict profile-aware adapter must validate profile schema, source evidence, Business_ID/item/variant/scope, effective period, freshness, amount precision and denomination before price facts are exposed to response generation.
- The adapter must emit a preformatted, source-preserving display value plus auditable source record/profile references. The LLM must not calculate, convert, round or infer amounts/units.
- The current response guard must not receive a profile JSON string/object as if it were a simple label. Until an approved adapter and guard integration exist, legacy scalar-only price use is blocked under DEC-24.
- Version 1 remains one active money-unit profile per business/config revision. Mixed or ambiguous units block price-dependent behavior; do not create per-item/per-branch matrices now.
- The illustrative base identifier is versioned (`IRR_PRE_REDENOMINATION`), not a timeless `RIAL`. Any future Iranian new-Rial/Qiran denomination requires an authoritative effective-date notice and an explicit new profile version; ambiguous old/new Rial records block price use during any dual-circulation period.

The implementation audit is `PHASE1_PHASE4_PRICE_UNIT_PROFILE_TO_EXISTING_RESPONSE_GUARDS_COMPATIBILITY_AUDIT_DRAFT_2026-11-17.md`. Its isolated synthetic adapter reference-check CG-01…CG-12 passed 12/12, including rejection of bare `RIAL` and mismatched `unit_definition_id`. This is not an n8n/Google Sheets/database/provider integration test.

No n8n workflow was edited, executed or published during this audit. No live Sheet, Data_Dictionary, Crosswalk, inventory/customer data, credentials, permissions, database objects, Qdrant or provider state changed.

## 34. DEC-24 clarification — inventory authority vs. configuration storage/update ownership (2026-11-18)

The earlier wording that `Price_Currency_Unit` is logically in the Business Profile / Behavior Configuration plane must not be confused with the authority for the amount unit.

- **Storage/custody:** keep the approved projection in `Pilot_Business_Config.Price_Currency_Unit`; do not add a duplicate field to `Business_Profile`.
- **Value authority:** the platform/operator-verified internal inventory price field is authoritative when it contains the price and explicit unit/scale metadata. Where inventory stores quantity only, use a formally designated price master reconciled to the exact inventory item/SKU/variant/location/effective period.
- **Update path:** the operator selects/verifies the source; the controlled Config Engine/system writes the approved versioned projection. The respondent does not supply the value and cannot override a source discrepancy.
- **Legacy mapping:** the inspected 20-column `Business_Config_Master` Crosswalk contains no `Price_Currency_Unit` source. Keep it unmapped there; do not fabricate a mapping. Internal inventory/price is a separate source and requires its own independently inspected/authorized binding.
- **Data_Dictionary semantics:** last verified `Source_Of_Truth=Business Profile` / `Update_Method=MANUAL` is stale against DEC-24. Replace its semantics with verified inventory/price authority and controlled update. Whether `Source_Of_Truth` denotes authority vs. logical plane must be explicit. Exact allowed tokens and current row ID remain blocked until a successful live Data_Dictionary read; do not invent a token or apply the diff now.
- **V1 simplification:** exactly one active money-unit profile per Business_ID/config revision. Mixed/ambiguous denominations block price-dependent use; do not build per-product/per-branch profiles now.
- **Intake:** V3 Q10 is price-list readiness only. The old V1 Q11 asking the owner for currency/unit is historical and must not be used.

The metadata diff, field-lineage matrix, Crosswalk review and ownership-reconciliation document now carry this replacement. The actual Google Sheets revalidation failed again with `EAI_AGAIN`; no live Sheet/metadata, inventory values, customer/business rows, permissions, workflow or database was changed.

## 35. DEC-24 minimal operator evidence contract (2026-11-18)

The money-unit profile requires a matching internal evidence object, but V1 should not create a new currency-only table or registry. A logical evidence payload is now defined in `PHASE1_PHASE4_AUTHORITATIVE_INVENTORY_MONEY_UNIT_AND_PRICE_VALIDATION_CONTRACT_DRAFT_2026-11-17.md`. It binds the profile to exact Business_ID + Config_Version + approved source_binding_id + source field/schema version + versioned unit definition + effective period + trusted verifier/time/evidence reference. It contains no raw customer data, raw price rows, secrets or connection URLs.

The implementation should reuse the already-governed source-binding and config-revision evidence mechanisms once their contracts are finalized. A new physical registry is not justified unless those existing mechanisms cannot represent the required evidence and a separate owner-approved schema decision is made.

Synthetic evidence reference checks CE-01…CE-08 passed 8/8 locally. Combined reference-rule counts: MU-01…MU-28 (28/28), CG-01…CG-12 (12/12), CE-01…CE-08 (8/8) = 48/48 isolated reference decisions. This is not an end-to-end n8n/Sheets/inventory/DB integration test.

## 36. DEC-26 — one-time personal-device SMS smoke-test authorization (2026-11-18)

The Production read-only account preflight workflow `oKNd6uVsOgo0wkjB` completed successfully in execution `5114`: credit API HTTP 200/status 1 with numeric value 10; sender-line API HTTP 200/status 1 with one line returned. The number and raw response are intentionally not copied into the decision register. The workflow remains inactive and contains only GET credit, GET lines and a sanitized summary. No inbound receive, POST, provider write or SMS send occurred.

The internal `Phase4_Outbound_Line_Registry` and `Phase4_Message_Template_Registry` each currently contain zero rows. API line visibility is not internal eligibility or approval. The 10-credit response does not prove cost or that one SMS is affordable.

A single-use approval contract is defined in `PHASE4_ONE_TIME_PERSONAL_DEVICE_SMOKE_TEST_AUTHORIZATION_AND_DELIVERY_CONTRACT_DRAFT_2026-11-18.md`. It binds the final owner approval to one exact recipient reference, exact message fingerprint, one verified line, one approved template/method, current one-off permission, exact one-message cost, one durable Attempt and one atomic reservation. It requires one message and one attempt only, with no retries/fallback/bulk. Provider acceptance, provider-reported delivery and operator-confirmed handset receipt remain distinct states.

The local synthetic reference checks OT-01…OT-28 (28 cases) and OS-01…OS-04 / DR-01…DR-04 (8 cases) passed 36/36. These do not exercise deployed n8n dispatch, provider APIs, the live line/template/permission rows or the atomic DB reservation mechanism.

**Stop/go:** provider API read access PASS; internal sender-line registration BLOCKED (0 rows); approved template BLOCKED (0 rows); one-message cost NOT VERIFIED; personal recipient/one-off permission NOT ESTABLISHED; atomic one-time reservation NOT PROVEN; Sender POST nodes remain disabled; manual send authorization remains false. No actual message is authorized by this decision.

## 37. DEC-26 implementation audit — static send lock and atomic reservation are different controls (2026-11-18)

Read-only review of Sender Adapter `zYwfMU6WC4HgqDc2` found:
- The input validator trusts supplied booleans `claim_verified`, `dispatch_authorized` and `attempt_persisted`; it does not itself perform an atomic single-use reservation.
- `Hard Lock — Send Authorization Forced False` unconditionally writes `manual_send_authorized=false`; the IF gate requires it to be true, so the POST branches remain unreachable.
- The parent Attempt no-send path conditionally updates a matching `Phase4_Message_Attempts` row by Attempt_ID + Business_ID + Action_Candidate_ID + Claim_Token + prepared status, then reads it back. This proves no-send finalization, not concurrent atomicity.
- The synthetic parent harness inserts one fixture and verifies the blocked status; it does not race concurrent claims or prove unique idempotency/compare-and-set semantics.

Consequently, atomic one-time reservation remains **NOT PROVEN**. No send lock, node, credential, workflow or Data Table was changed. The detailed audit and required concurrency cases are in `PHASE4_ONE_TIME_PERSONAL_DEVICE_SMOKE_TEST_AUTHORIZATION_AND_DELIVERY_CONTRACT_DRAFT_2026-11-18.md` section 12. A separate owner-approved implementation and concurrency acceptance are required before any real send.

## 38. DEC-26 claim evidence update — sequential replay passed, simultaneous race remains open (2026-11-19)

The pre-existing synthetic Concurrent Claim A/B branch in `n8n crm phase 4` was executed with one synthetic queue row.
- Execution 5127 (Owner A) and 5128 (Owner B) overlapped at workflow level.
- The claim Data Table update nodes themselves did not overlap: A ran 18:15:30.664–18:15:33.633Z; B ran 18:15:34.279–18:15:34.514Z, starting 646 ms after A completed.
- A updated one row and persisted its token. B updated zero rows and read back A's unchanged token. The row remained `dispatch_claimed` / `not_sent`.
- Cleanup execution 5129 succeeded; zero synthetic rows remained, confirmed by an independent exact-filter query.

**Interpretation:** this proves bounded sequential replay exclusion for the current conditional Data Table update. It does **not** prove simultaneous database-update atomicity because the update operations did not overlap, and the harness does not perform a two-run aggregate assertion. It also does not consume a separate one-time Authorization_ID bound to the final message/recipient/line/template/method preview.

Accordingly, the earlier blanket phrase "no queue claim behavior demonstrated" is narrowed: sequential queue claim exclusion is demonstrated; true concurrent claim race remains OPEN. The separate one-time authorization reservation remains NOT PROVEN / NOT IMPLEMENTED. No live send, provider call, workflow activation or send-lock change occurred.

Detailed timing and scope are recorded in section 13 of `PHASE4_ONE_TIME_PERSONAL_DEVICE_SMOKE_TEST_AUTHORIZATION_AND_DELIVERY_CONTRACT_DRAFT_2026-11-18.md`.

## 39. DEC-26 compatibility with shared canonical Outbox (2026-11-19)

Read-only source review found that the shared Phase 1/Phase 4 PostgreSQL Outbox SQL already specifies scoped idempotency constraints, Guard-approved-only intent creation, recipient/body derivation from the trusted conversation/result, conditional `pending → attempting` transition with attempt_count increment, stale attempt to `unknown`, and row-locked provider outcome reconciliation.

A source-level checker passed **15/15 structural assertions** over Migration 001, Migration 002 and the atomic API contract. This is source inspection only; no PostgreSQL parser/server, migration, role/grant or two-session concurrency test was executed.

**Important compatibility boundary:** the canonical `create_outbound_intent` requires a persisted Guard-approved response_result and derives its destination/body from a real trusted conversation. The operator's personal one-time smoke test has neither a customer conversation nor a Guard-approved response. Do not insert fake inbound/customer/Guard records or widen the normal Outbox function to accept an arbitrary recipient/message. A separate owner-approved platform-administration test capability would be needed, but no role/table/API is approved or created now.

Two-session acceptance cases OBR-01…OBR-06 are now defined in the DEC-26 contract and remain NOT RUN. They must use an approved disposable PostgreSQL 17 database after Package A/DB release gates; no SMS.ir request is part of those tests.

## 40. DEC-27 — SMS.ir method-specific sender routing and one-time test adapter (2026-11-19)

A live documentation review of SMS.ir's own OTP feature page and its first-party IPeCompany TypeScript/Laravel SDKs confirms two different request shapes:
- **Verify:** template-based service routing, request uses mobile + numeric templateId + named parameters. No numeric lineNumber appears in the Verify method signature/body. SMS.ir describes Verify/OTP as using service lines and panel-created templates.
- **Bulk:** free-text send takes a numeric lineNumber, message text and mobiles array. For a personal smoke test, the adapter must hard-cap the mobiles array to exactly one destination.

Therefore the one-time smoke-test authorization must use method-specific route evidence:
- Verify requires the exact panel template/parameter schema plus approved service-route, audience and content-purpose evidence. A provider line reference may attest that route, but it is not a lineNumber request field.
- Bulk requires an exact numeric line returned by current GET /v1/line, a matching enabled/verified internal line record, and purpose approval; exactly one recipient is allowed.
- Never assume a numeric line returned by GET /line is sufficient for Verify, and never inject it into the Verify request body.
- Do not switch methods after a rejection; do not use the legacy URL/query-credential method.

The isolated method-aware reference evaluator passed **22/22** synthetic checks: Verify/Bulk request shapes, template/parameter checks, service-route vs numeric-line requirements, one-recipient cap, cost/message-ID semantics, provider rejection/timeout handling, and report-state classification. This is not a live SMS.ir/n8n test.

The method-aware contract is PHASE4_SMSIR_METHOD_AWARE_REQUEST_RESPONSE_CONTRACT_DRAFT_2026-11-19.md; the one-time contract section 17 supersedes earlier generic wording that required a numeric sender line for all methods. No provider request, registry row, workflow, credential, DB or permission was changed.

## 41. DEC-27 clarification — operator self-test permission is not customer consent (2026-11-19)

The personal-device connectivity test has a separate permission basis:
- Confirm the destination is the platform operator's own device.
- Obtain a one-time approval bound to the exact destination, message, SMS.ir method, method-specific route/template and cost cap.
- Keep that owner-test authorization separate from customer contact permission and marketing consent.
- Do not create or borrow a Phase4_Contact_Permissions row for the operator's own device.
- Provider account, service-route/content-purpose and suppression rules remain independent gates.
- The generic instruction to continue design is not approval of a specific send preview.

The one-time contract section 18 now records this boundary. Four additional isolated reference assertions passed 4/4; together with the 22 method-aware SMS.ir checks, 26/26 new method/owner-policy checks passed. No provider request, customer permission row, workflow or registry was changed.

## 42. DEC-28 — Poller report PII retention and nullable provider event time (2026-11-19)

Read-only audit of Poller `2rlMlzo1YZHG0Swq` and Receipt Reconciler `H1yPYnB5CYSSmrNz` identified two release blockers:

1. **Execution-history PII risk:** The provider report returns Mobile and MessageText. Poller strips these in a downstream Code node, but the raw HTTP node output occurs earlier. Workflow settings currently have `saveManualExecutions=true`, `saveDataSuccessExecution=none`, `saveDataErrorExecution=none`, `saveExecutionProgress=false`, with no explicit redactionPolicy. n8n exposes manual execution saving separately from production success/error saving. A manual live report poll may therefore retain raw Mobile/MessageText in the child execution history. No live report was fetched in this audit. Before any real report GET, disable manual execution data saving for the Poller or verify an exact-version redaction policy that demonstrably redacts the raw HTTP node output. Synthetic manual fixtures contain no real PII and remain suitable for testing.
2. **Fabricated provider-event timestamp:** Poller correctly maps a missing nullable `DeliveryDateTime` to null, but `Build SMS.ir Authenticated Receipt Request` replaces it with the current poll time. Parent Receipt Reconciler also requires non-empty `provider_event_at` and falls back to Date.now(). This can write an incorrect Provider_Event_At and, for State 1, an incorrect Queue Delivered_At. Preserve provider event time as null when the provider has not supplied it; Receipt_Received_At remains the platform observation time. Update the parent validator only for authenticated-report lookup mode; retain other receipt-source requirements. The existing receipt table's Provider_Event_At column is optional string, and the insert mapping already permits blank.
3. **Semantic naming:** Poller emits `delivery_confirmed=true` for provider State 1. This means provider-reported delivered, not an owner-confirmed handset display. Future output/UI should use explicit `provider_reported_delivered` and keep owner confirmation separate.

An isolated 10-case review of valid/invalid MessageId, HTTP/API envelope, state 1–8/null and event timestamp conditions passed 10/10 as a defect-detection/reference suite. PR-02…PR-08 reproduced the poll-time fallback; State 8 remains unreconciled and null state blocks. This is not an n8n workflow integration test.

Audit file: `PHASE4_SMSIR_REPORT_POLL_PII_RETENTION_AND_EVENT_TIMESTAMP_AUDIT_DRAFT_2026-11-19.md`.

**Status:** Two code/config fixes are required before any live report GET. No workflow, node, setting, credential, hard lock, data table, provider endpoint or report record was changed. All relevant workflows remain inactive; report GET nodes remain disabled and report lookup lock remains closed.

## 43. DEC-27 implementation check — Poller route validator preserves Verify/Bulk separation (2026-11-19)

Read-only inspection of Poller `Verify Unique Provider Account and Sender Registration` confirmed the method-aware route contract is implemented in the validator:
- Verify requires Pattern_Eligible, provider template ID and exact template-sender identity/route-reference equality; it rejects a Bulk numeric line number in the Attempt.
- Bulk requires Bulk_Eligible, a valid numeric line number and exact match with the Attempt's stored line.
- Shared provider account, plan, report entitlement, state-map, opt-out, enablement and effective-period checks apply to both.

Local synthetic reference checks PRM-01…PRM-06 passed 6/6. This does not prove a real registry row or provider account is eligible. No live rows, workflows, settings or provider endpoints were changed. This closes the static route-shape question; it does not close the report PII-retention or missing-event-timestamp blockers in DEC-28.

## 44. DEC-29 — receipt event timestamps and execution PII controls refined (2026-11-19)

A complete read-only review of Poller `2rlMlzo1YZHG0Swq`, Receipt Reconciler `H1yPYnB5CYSSmrNz` and Sender Adapter `zYwfMU6WC4HgqDc2` refined DEC-28:

1. **No current manual live-report route:** Poller's manual trigger enters a synthetic fixture path; the non-synthetic manual branch is blocked by `Hard Lock — Provider Report Lookup Authorization False`. The live report GET is reachable only from the Sender Adapter's Execute Workflow Trigger after exact accepted Attempt/Message_ID persistence. Both workflows are inactive, the report GET and sender POST nodes are disabled, and the send/report hard locks remain closed. No live PII exposure was observed.
2. **Production persistence controls:** Poller and Sender Adapter currently set manual saving true, success/error production saving none and progress false. A future live production path must retain success/error none and progress false. Manual triggers must remain synthetic-only. If a future one-time manual live-send path is approved, it needs a no-save/restricted execution path and a separate privacy review.
3. **Redaction availability corrected:** Official n8n documentation states execution-data redaction is Enterprise-only for both Cloud and self-hosted. It also redacts when reading/viewing, not by deleting or encrypting the stored DB payload. Do not use redaction as a required mitigation or assume this instance has it.
4. **Timestamp correction:** authenticated report mode may have nullable Provider_Event_At; neither Poller nor Receipt Reconciler may substitute poll/processing time. Receipt_Received_At is platform observation time; Queue Delivered_At stays blank without a provider event time.
5. **Attempt lifecycle correction:** `Update Attempt From Verified Receipt` currently overwrites `Request_Finished_At` with `Receipt_Received_At`. Remove that field from the receipt update; keep `Receipt_Reconciled_At` as the separate receipt-processing timestamp.

The refined audit contains 25 timestamp/lifecycle reference cases TS-01…TS-25, four Attempt timestamp ownership checks AF-01…AF-04 and four Queue Delivered_At mapping checks QF-01…QF-04; **33/33 passed in isolated local evaluation**. These are intended-patch contract tests, not current workflow execution. The actual node changes remain open.

Detailed evidence is in `PHASE4_SMSIR_REPORT_POLL_PII_RETENTION_AND_EVENT_TIMESTAMP_AUDIT_DRAFT_2026-11-19.md` sections 11–13. No n8n workflow, setting, provider endpoint, execution record, DB row, registry, credential or permission was changed.

## 44. DEC-28 correction — Poller manual PII path is synthetic-only under current locks (2026-11-19)

A full graph/control-flow recheck narrows the previous PII finding:
- Poller's own manual trigger always creates synthetic fixtures and sets the exact authenticated-report test scenario. Its branch calls a local synthetic response builder, not the provider GET.
- The non-synthetic Execute Workflow Trigger path passes through the hard-lock node that sets report_lookup_authorized=false; the next IF requires true and fails closed.
- Poller caller allowlist is Sender Adapter only. Sender Adapter hard-locks manual_send_authorized=false; the IF requires true; both POST nodes are disabled; the report-poller call is downstream of a verified provider-accepted Attempt after that path.
- Thus no current manual trigger can reach a live report GET under the inspected graph. saveManualExecutions=true is not evidence of a current raw-PII exposure, because manual Poller executions use synthetic payloads only.
- Keep the release condition: before any lock/GET is enabled, preserve success/error execution saving none and execution progress false on child/caller, prohibit raw console/error echo, and prove child+caller persistence with synthetic secret markers. n8n redaction is Enterprise-only and viewer-level, not at-rest minimization; do not depend on it.

The active defect remains the timestamp fallback: Poller builder substitutes poll time when DeliveryDateTime is absent, and parent Reconciler requires non-empty event time then falls back to Date.now(). A local reference evaluator passed TS-01…TS-23 (23/23) for the proposed semantics: nullable provider event time only for authenticated report lookup, strict invalid timestamp rejection, platform Receipt_Received_At, and no false Delivered_At.

Updated detail: PHASE4_SMSIR_REPORT_POLL_PII_RETENTION_AND_EVENT_TIMESTAMP_AUDIT_DRAFT_2026-11-19.md sections 11–13. No n8n workflow, node, provider endpoint, permission or registry was changed.

## 45. DEC-28 timestamp ownership correction — preserve Request_Finished_At (2026-11-19)

Read-only review of Sender Adapter and Receipt Reconciler confirms a second independent timestamp mapping defect:
- Sender Adapter writes Request_Started_At and Request_Finished_At from the actual outbound provider request and its completion; its readback validator checks Request_Finished_At against the response-normalized value.
- Receipt Reconciler later overwrites Request_Finished_At with Receipt_Received_At. This incorrectly changes the meaning of the field from “send request completed” to “delivery report received.”
- Required fix: remove Request_Finished_At assignment from Update Attempt From Verified Receipt. Preserve the original request times; use Receipt_Received_At in the Receipt row and Receipt_Reconciled_At on the Attempt for their respective events. Do not add columns.
- Synthetic reference checks AT-01…AT-06 passed 6/6. Combined event-time and Attempt-time reference checks TS-01…TS-23 (23/23) + AT-01…AT-06 (6/6) = **29/29**. Not a deployed workflow test.
- Both timestamp defects remain in current code; no node/workflow change has been applied. Detailed exact mapping is in the report audit, section 14.


## 46. DEC-30 — Apply and accept the SMS.ir receipt timestamp provenance patch (2026-11-19)

Platform owner approved the exact existing-node corrections and synthetic-only acceptance scope. Five operational nodes were corrected: Poller snapshot timestamp classification; Poller authenticated receipt request; Reconciler source-scoped nullable event-time validation; Queue Delivered_At conditional mapping; Attempt update removal of Request_Finished_At. A sixth existing node was adjusted only to make the synthetic integration verifier recognize the expected invalid-time fail-closed branch.

Acceptance completed: U01…U11 local reference checks 11/11; three n8n synthetic scenarios 3/3 (valid, absent, invalid timestamp); total 14/14. All fixture cleanup counts were zero. The absent timestamp is permitted only for authenticated report lookup with explicit status=absent; signed callback remains strict. Invalid timestamp is blocked before reconciliation. Request_Finished_At is preserved; Receipt_Reconciled_At remains distinct.

This closes the receipt timestamp patch for the inactive synthetic path. It does not authorize Production GET/POST, message sending, provider line/template approval, or workflow activation. Poller and Reconciler remain inactive; all relevant GET/POST nodes and hard locks remain unchanged. See the SMS.ir report audit sections 15–16.


## 47. DEC-31 — Owner-only one-time SMS test is separate from customer consent (2026-11-19)

For the first pilot proof, the platform may support one explicitly authorized test message to the platform owner's own verified destination. This is not a customer communication and must not be represented by a synthetic Customer_ID, customer opt-in, Contact_Permissions row, invitation record, or customer business queue event.

The one-time authorization is bound to the exact destination, message text or approved template ID+parameters, sender identity/line, provider method, provider environment and one dispatch attempt. Any change to one of those values invalidates the authorization and requires a new preview/approval. No retry is allowed after a provider timeout or ambiguous result; status remains unknown until a report is checked.

Method precedence is conditional, not permissive: Bulk is the first candidate for a custom free-text owner test only if the real Production line and plan are confirmed eligible for that message purpose. Verify is allowed only when an already approved template and exact parameter schema are verified and the plan/purpose permits it. Verify must never be used to bypass line, plan, content or message-class restrictions.

This decision does not open the Sender Adapter hard lock or authorize a provider POST. The exact one-time preview and authorization remain a later gate.
