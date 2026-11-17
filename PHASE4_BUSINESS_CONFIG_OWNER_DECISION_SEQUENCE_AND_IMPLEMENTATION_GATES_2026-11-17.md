# Phase 4 Business Configuration — Owner Decision Sequence and Implementation Gates

**Date:** 2026-11-17  
**Status:** EXECUTION-ORDER DRAFT — NO OWNER APPROVAL / NO IMPLEMENTATION  
**Scope:** Phase 1 → Phase 4 business configuration governance, schema and controlled metadata implementation.  
**Purpose:** Turn the 13-item owner decision register into a dependency-aware approval and implementation sequence, avoiding repeated workbook reviews and premature runtime changes.

## 1. Executive conclusion

The 13 decisions in `PHASE4_BUSINESS_CONFIGURATION_DECISION_REGISTER_2026-11-17.md` are not 13 independent edits. They form five related decision packages with explicit dependencies.

The safest order is:

1. Establish canonical tenant identity and the separation between logical source aliases and real resource authorization.
2. Resolve source lineage, legacy cutover and verification/provenance.
3. Approve configuration revision lifecycle, version concurrency, history, timestamps and validity as one integrated contract.
4. Resolve owner-supplied business settings (timezone, locale and currency).
5. Freeze the seven JSON contracts and the separate location of indexer configuration.

This order is intended to reduce rework. For example, approving the JSON policy schema before timezone semantics are settled would create a contract that may immediately need revision.

**No recommendation in this document is an owner decision. No live change is authorized by this sequence.**

## 2. Decision packages

### Package A — Tenant identity and source trust boundary

**Decisions:** DEC-01 and DEC-06.

- DEC-01: Both Sheet Business_ID values are references to the one canonical control-plane Business_ID; neither Sheet nor request/LLM input may establish tenant identity.
- DEC-06: Data_Sources_JSON, if retained, contains logical aliases only. It must not identify or authorize a workbook, tab, Drive resource, principal, credential, field allowlist or read operation.

**Why first:** Every later source mapping and runtime lookup depends on knowing who owns the business and keeping business configuration separate from resource authorization.

**Required output:** Approved Business_ID reference semantics and an approved statement of the exact boundary between logical aliases and the Source Binding / Resource Authorization Registry.

**Blocked until accepted:** Any tenant resolution based on Sheet/config content, any operational source selection or any source read.

### Package B — Legacy lineage, verification and cutover

**Decisions:** DEC-10 and DEC-11, with the relevant lineage part of DEC-05.

- DEC-10: Define trusted verification, status vocabulary, evidence reference, freshness and provenance. STRING fields must not be cast to Boolean or treated as verified because they are non-empty.
- DEC-11: Define the exact legacy-to-target field mapping, source authority, one cutover point and retirement/no-fallback rule. No dual-write or indefinite fallback.
- DEC-05 lineage component: Confirm how the owner supplies Price_Currency_Unit; the inspected legacy mapping does not contain a source column for it.

**Why second:** A field correspondence is not evidence that a source is authoritative, verified or approved for migration. The migration contract needs trusted provenance and a cutover rule before data is transferred.

**Required output:** Field-by-field lineage and migration policy, including source record provenance, treatment of unmatched/invalid values, verification semantics and cutover acceptance criteria.

**Blocked until accepted:** Source migration, source switching, validation based on verification fields and any legacy fallback.

### Package C — Configuration revision and temporal integrity

**Decisions:** DEC-02, DEC-08, DEC-09 and DEC-12.

- DEC-02: Define whether Pilot Status remains named `Status` or becomes `Config_Revision_Status`; define exact revision states and transitions independently of business lifecycle.
- DEC-08: Approve the immutable revision-history design, current pointer, physical persistence option, unique constraints, expected-version compare-and-swap and atomic transaction boundary. Review Phase 1 M005/M006 and least-privilege requirements before physical schema selection.
- DEC-09: Generate target Updated_At from the controlled commit; preserve legacy config_updated_at as provenance/history unless a bounded import rule is explicitly approved.
- DEC-12: Define Effective_At and Expires_At as revision validity instants, independently enforced from revision status.

**Why these belong together:** A status enum without atomic history can permit conflicting current revisions. A version string without expected-version checks is not concurrency control. An expiry field without a validity rule is ambiguous. A legacy timestamp must not overwrite a system-owned commit timestamp.

**Required output:** One cohesive revision contract covering state machine, version semantics, immutable history, current pointer, atomic activation, validity interval, timestamp provenance, retention and rollback. Storage choice remains subject to M005/M006 and a separate approved database/schema/role review.

**Blocked until accepted:** Automated config updates, revision activation, concurrent writers, rollback and runtime selection of a current config revision.

### Package D — Business-owned settings

**Decisions:** DEC-03, DEC-04 and DEC-05.

- DEC-03: Separate business-operating timezone from recipient/contact-local timezone; specify source and owner for each. No server-timezone fallback.
- DEC-04: Decide whether Locale is business-wide, channel-specific, contact-specific or request-specific. No implicit global default unless owner-approved.
- DEC-05: Decide how Price_Currency_Unit is provided and validated. Do not infer it from IRR example text, address, country or locale.

**Why after A/B:** These settings need clear business ownership and source lineage, but they do not determine the tenant identity or resource-access model.

**Required output:** Explicit owner, scope, source, validation format and missing-value behavior for each setting.

**Blocked until accepted:** Business-local scheduling, locale fallback in response generation and price output containing a currency unit/symbol.

### Package E — Structured JSON and indexer boundaries

**Decisions:** DEC-07 and DEC-13, informed by Packages A–D.

- DEC-07: Approve each JSON field independently: Response_Style_JSON, Enabled_Domains_JSON, Domain_Configs_JSON, Data_Sources_JSON, Business_Policies_JSON, Field_Mappings_JSON and Relation_Rules_JSON. Each needs a versioned schema, null/empty semantics, bounded size/depth, strict unknown-key handling and a deterministic validation policy.
- DEC-13: Keep indexer_configs separate from business domain configuration. Decide whether it belongs in a separately governed technical/deployment registry or is retired after legacy migration.

**Why last:** These contracts depend on the earlier decisions about tenant identity, resource authorization, timezone, revision versioning and source ownership. In particular, Business_Policies_JSON cannot safely define local contact windows before business/contact timezone ownership is settled.

**Required output:** Versioned JSON Schemas and ownership/validation rules for each field; explicit disposition of legacy indexer_configs.

**Blocked until accepted:** JSON migration, config-engine validation/consumption, workflow behavior driven by these values and any indexing policy migration.

## 3. Dependency order and implementation gates

| Gate | Approval / evidence needed | Work unlocked only after gate passes |
|---|---|---|
| G-A Tenant and alias boundary | DEC-01 + DEC-06 accepted | Finalize tenant-reference and alias-only contracts |
| G-B Lineage and cutover | DEC-10 + DEC-11 accepted; DEC-05 source ownership resolved | Approve source-to-target import map and no-fallback cutover plan |
| G-C Revision integrity | DEC-02 + DEC-08 + DEC-09 + DEC-12 accepted; M005/M006 reviewed | Prepare revision ledger/current-pointer design for separate schema approval |
| G-D Business settings | DEC-03 + DEC-04 + DEC-05 accepted | Validate timezone, locale and currency contract |
| G-E Structured contracts | DEC-07 + DEC-13 accepted, with G-A/G-C/G-D dependencies satisfied | Freeze JSON Schemas and technical registry boundary |
| G-F Metadata delta | G-A through G-E complete; exact target rows and workbook identity refreshed | Produce final row-level Data_Dictionary/Crosswalk diff for review |
| G-G Metadata write | Separate explicit owner authorization for exact workbook, tabs, rows and fields | Apply only approved metadata edits, then read back and verify |
| G-H Runtime/source use | Independent source-read, external-AI, write, workflow and/or provider permissions for the exact purposes | Consider source binding/runtime implementation under the applicable separate gates |

Passing a design gate does not grant any read, write, external-AI, Qdrant, channel, consent, provider, template, send or production permission.

## 4. Required approval record for each decision

For each DEC ID, record all of the following before treating it as accepted:

1. Exact disposition: `ACCEPT_AS_PROPOSED`, `ACCEPT_WITH_CHANGE`, `REJECT` or `DEFER`.
2. Exact chosen meaning/value or the requested change; “looks good” without an identified DEC ID is not sufficient.
3. Scope: table/field, business vs contact vs platform, and whether the decision is design-only or authorizes a later implementation step.
4. Decision owner and date.
5. Evidence/approval reference where the decision changes a controlled permission, source authority or retention rule.

An approval of a design recommendation is not approval to write the live workbook, create a database object, change a workflow, read customer data or call an external provider. Those actions require their own exact authorization where applicable.

## 5. Post-approval implementation sequence

Once the required decisions are recorded:

1. Re-read the current workbook and select the exact spreadsheet and target tabs through the actual Google Sheets node resource pickers. Do not assume a previous selection remains current.
2. Reconfirm exact headers, row IDs and the live Data_Dictionary/Crosswalk records involved. Do not rely on row positions from an earlier execution.
3. Generate a minimal row-level diff limited to approved definitions and mapping descriptions. Do not alter any source data rows or permissions as a side effect.
4. Obtain review of that exact diff and a separate authorization to apply it.
5. Apply only the approved rows and fields.
6. Read the changed records back from the same selected workbook/tabs. Verify the exact new values, unchanged unrelated rows, row counts and workbook/tab identity.
7. Reconfirm every Crosswalk Read_Allowed and Write_Allowed value remains FALSE unless a distinct field/purpose authorization explicitly changes a specific row. No External_AI_Allowed field is to be invented in the current schema.
8. Keep runtime, source bindings, Qdrant and provider operations blocked until their separate authorizations are evidenced.

## 6. Work explicitly not repeated or required

- No Gemini action is required; the Gemini_Build_Prompt tab is archived.
- Do not rerun synthetic acceptance suites already evidenced as passing unless an approved change invalidates a specific test.
- Do not re-run the complete workbook audit merely to restate verified headers. Refresh only the exact workbook/tabs/rows needed immediately before an authorized write.
- Do not read customer sheets, write Qdrant, call SMS.ir/Provider APIs, activate/publish workflows, alter credentials, modify PostgreSQL, touch crm_state, change Docker or restart n8n as part of this decision sequence.
- Do not change the dedicated-workflow-per-business architecture into a shared multi-tenant workflow model.

## 7. Current locked state

Based on the latest verified state recorded in the canonical repository:

- 148 existing Crosswalk rows continue to deny Read and Write.
- No independent External-AI permission field exists in the current Crosswalk schema; no external-model permission is inferred.
- Phase 4 workflows remain inactive.
- Four SMS HTTP nodes (Sandbox/Production POST and Sandbox/Production GET) remain disabled.
- Manual send authorization remains FALSE.
- No source/config row, Data_Dictionary/Crosswalk row, registry, PostgreSQL object, workflow, credential, Qdrant point, provider setting or runtime change is authorized by this document.

## 8. Source artifacts

- `PHASE4_BUSINESS_CONFIGURATION_DECISION_REGISTER_2026-11-17.md`
- `PHASE4_PILOT_BUSINESS_CONFIG_FIELD_LINEAGE_MATRIX_2026-11-17.md`
- `PHASE4_BUSINESS_CONFIG_JSON_CONTRACT_BOUNDARIES_DRAFT_2026-11-17.md`
- `PHASE4_BUSINESS_CONFIG_REVISION_LIFECYCLE_AND_HISTORY_DRAFT_2026-11-17.md`
- `PHASE4_METADATA_CORRECTION_DIFF_DRAFT_2026-11-17.md`
- `PHASE1_PHASE4_CONFIG_OWNERSHIP_RECONCILIATION_2026-11-17.md`
- `PHASE1_BUSINESS_CONFIG_MASTER_CROSSWALK_REVIEW_2026-11-17.md`




## 9. Addendum — DEC-08 retention and privilege sub-gates (2026-11-17)

The Phase 1 M005 owner matrix does not yet list the proposed Phase 4 business-configuration revision snapshot or its admin audit trail as separate retention classes. Therefore DEC-08 / Gate G-C also requires:
- M005 policy coverage for `business_config_revision_snapshot` and `business_config_revision_audit` (plus a separate projection class only if the Sheet mirror stores retained payload); no duration/disposition is assumed.
- Approved append-only-while-retained semantics, expiry redaction/archive behavior, legal-hold handling and rollback eligibility after redaction.
- A config-specific least-privilege API/role matrix consistent with crm_owner, crm_migrator and crm_runtime: exact API grants, no runtime direct table DML/DDL, no blanket future-function grants.

Until these pass, G-C is not complete even if a PostgreSQL table and CAS transaction are otherwise designed. Details are in `PHASE4_BUSINESS_CONFIG_HISTORY_M005_RETENTION_AND_ROLE_ALIGNMENT_DRAFT_2026-11-17.md`.


## 10. Addendum — canonical Business Registry is a prerequisite to final M005 ordering

The DEC-01 source review confirmed that M001–M004 do not physically define a canonical Business Registry table or Business_ID issuance API. M005 is planned to register per-business retention policies but its conceptual schema does not yet state the FK/authority mechanism for proving that each Business_ID exists.

Therefore Gate G-A has a physical-schema sub-gate before any M005 DDL:
- approve the canonical Business Registry contract and Business_ID issuance/import semantics;
- choose whether registry DDL precedes M005 or is co-introduced in the same additive migration package;
- if a temporary trusted-API-only reference is chosen, record the risk, expiry/removal plan and exact later FK gate;
- add lifecycle audit retention coverage before enabling business lifecycle operations;
- keep the later source connection/source binding/source sync registry downstream and separate.

This dependency does not change the existing recommended M005-before-M006 relationship for retention-before-polling. It means the full migration chain must be designed as **canonical business identity → approved M005 retention policy registry → provisional M006 poll cursor**, unless the owner approves a coherent co-introduction arrangement. No migration number is assigned here.
