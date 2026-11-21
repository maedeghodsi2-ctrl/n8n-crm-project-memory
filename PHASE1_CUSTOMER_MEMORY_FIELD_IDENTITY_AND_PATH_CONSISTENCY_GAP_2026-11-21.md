# Customer Memory Field Identity and Storage-Path Consistency Gap — Phase 1

**Date:** 2026-11-21  
**Status:** Design-gap report / no implementation / no persistence authorization  
**Operation:** P1-034  
**Coordination claim:** Issue #8 comment 7062280541  
**Target:** A001 Answer Core Delta Candidate boundary, before any future Customer State commit

## 1. Executive finding

The current interactive pilot accepts an LLM-proposed logical `field_key` and an LLM-proposed storage `path` as separate values, but it has no approved Business-specific schema/mapping contract that binds one logical field identity to exactly one canonical storage path.

Two current six-role executions used the same `field_key=oil_preference` for the positive and negative durable preference concepts, but chose different paths:

| Execution | Input meaning | `field_key` | LLM-proposed path | Proposed value | Candidate result |
|---|---|---|---|---|---|
| 5646 | Negative preference: avoid 5W30 | `oil_preference` | `preferences.oil_type_preference` | `avoid_5W30` | `candidate_ready` |
| 5647 | Positive preference: prefers 5W30 | `oil_preference` | `preferences.oil_preference` | `5W30` | `candidate_ready` |

Both runs used the current pilot draft and extractor `customer-state-delta-proposal/0.1.3`; both remained `persistence.attempted=false` and `persisted=false`. No real customer state was written. The observations therefore demonstrate a **candidate-shape inconsistency**, not an observed production duplicate row or a completed persistence defect.

The implication is material before commit: if storage paths are treated as field identity, equivalent positive/negative preference proposals can be represented as two separate persisted properties. A future reader or merge transaction may fail to recognize that they refer to the same logical customer preference.

## 2. Exact evidence and current validation behavior

### 2.1 Execution evidence

- **Execution 5646:** CRM Question Prioritizer returned `field_key=oil_preference`, `path=preferences.oil_type_preference`, `value=avoid_5W30`, `source=current_message`, `confidence=high`, `provenance=customer_reported`, `certainty=explicit`, and an exact current-message quote. Delta Candidate returned `candidate_ready`.
- **Execution 5647:** CRM Question Prioritizer returned `field_key=oil_preference`, `path=preferences.oil_preference`, `value=5W30`, with the same current-message/customer-reported/explicit/high evidence semantics. Delta Candidate returned `candidate_ready`.
- **Historical execution 5255:** the earlier negative preference was emitted under `preferences.oil_preference`; that older run is not the basis for assuming the correct canonical path.
- The current workflow draft at review time was `5b1e356f-ae5f-45d5-9de1-e793d85af3d9`, 27 nodes, inactive, unpublished. P1-032 and P1-033 handoffs are Issue #8 comments 7062240602 and 7062254867.

### 2.2 Candidate Builder loses the separate logical key

The current `Build CRM State Delta Candidate` Code node maps CRM memory candidates into `mappedCrmProposals` by copying:

- `path`
- `operation`
- `value`
- `provenance`
- `certainty`
- `source_ref`
- `evidence_quote`

It does not copy `field_key` into the validated proposal. The resulting `validated_proposals[]` therefore retains the proposed path/value and evidence but loses the separate logical key originally emitted by the CRM Question Prioritizer. The unmodified `crm_question_decisions.memory_update_candidates[]` still displays the model's source proposal, but that is an agent decision record—not an independently validated canonical mapping.

### 2.3 The current path validator is syntactic, not semantic

The current Delta Code has:

- object prefixes `profile.`, `facts.`, `preferences.`, `current_state.`, and `complaints.`;
- a generic path-leaf syntax check;
- checks for prohibited/sensitive terms, allowed operations, provenance, evidence quote and value shape.

It does **not** compare the path leaf to `field_key`, look up a pinned Business-specific Field Definition, verify an approved alias, or derive the path from a trusted schema/mapping artifact. As a result, both preference paths above satisfy the generic `preferences.*` shape and can become `candidate_ready`.

### 2.4 Existing commit design already requires a versioned path allowlist

The existing technical design `PHASE1_ANSWER_CORE_CUSTOMER_STATE_COMMIT_ADAPTER_DESIGN_2026-11-20_FA.md` states that every committed proposal must have a path in a versioned allowlist, approved operation, typed value, provenance and message evidence. It also states that Candidate is not a source of truth or write authority, and that rejected/suppressed proposals must not enter the Projection.

This report makes that path requirement precise: a generic prefix check is not a substitute for a Business-scoped field identity/path mapping.

## 3. Distinctions the future contract must preserve

These concepts must not be collapsed into one free-form string:

1. **Logical `field_key`:** stable identity of the Business-specific customer fact or preference, e.g. the logical preference represented in these examples.
2. **Canonical Field Definition:** approved Business + schema-profile scoped field identity, with type, nullability, validation, sensitivity, durability and permitted operations.
3. **Storage `path`:** the exact projection path selected by the trusted schema/adapter for that canonical Field Definition.
4. **Source mapping:** the separately governed mapping from physical source columns into canonical Business fields. It must not be confused with the storage path used by Customer State.
5. **Version pin:** exact immutable Business schema/profile and mapping/config revision consumed by this response/commit. No mutable `latest` lookup during execution.

A model may suggest what the customer fact means and its value. It must not decide an arbitrary persistent storage path or invent an unapproved alias.

## 4. Recommended contract

Use one authoritative Business-scoped, immutable, versioned Memory/Canonical Field Profile (or the equivalent approved portion of the Business schema profile). For each logical field, the profile should bind:

- exact stable `field_key`;
- exact canonical Field Definition ID/version;
- exact storage `path` (or an exact versioned alias set with one designated canonical path);
- type/nullability and bounded value validation;
- allowed operation (`set`, `append`, or explicitly governed manual-review `supersede`);
- durability class and any explicit evidence/retention rules;
- Business ID, domain/profile version and exact Config revision or immutable artifact pin.

The trusted deterministic Candidate/Commit Validator should resolve `field_key` against that pinned profile and derive the canonical path. If the incoming LLM path is retained for diagnostics, compare it exactly to the resolved path; do not use it as the authority.

**Fail-closed rule:** missing field definition, wrong Business/profile version, path mismatch, unapproved alias, multiple canonical paths for one logical field, or type/operation mismatch must prevent automatic merge and set `review_required`. Do not fuzzy-match, silently rename, coerce to a neighbouring key, or create a second property to preserve an uncertain model path.

For an explicitly approved alias, the mapping must be versioned, same-Business scoped, one-to-one for the affected operation and pinned to the exact profile. A legacy alias must not be auto-merged or deleted without an explicit migration/reconciliation decision.

The validated proposal should retain both the resolved canonical field identity and its exact path/version reference so that audit, merge, readback and future context projection use the same semantic identity. This is a proposal for a future contract; this report does not change the current Candidate node or commit adapter.

## 5. Interaction with Universal Data Contract v0.3 and Package B

Phase 4 has reported that its v0.3 draft distinguishes `Schema_Definitions`, `Field_Definitions`, and Business-scoped `Source_Mappings`, with reusable `Domain_Packs` where appropriate. That vocabulary is a useful home for the future canonical field identity/path profile, provided the storage authority is single and immutable.

**Provenance boundary:** Phase 1 has not directly inspected or edited the v0.3 workbook. The above is a reconciliation target based on Phase 4's reported workbook findings. The workbook remains DRAFT and is not production DDL/schema approval.

Current M006 / Package B implementation remains behind the owner-directed Data Analyzer target:

- `business-config/v1` is the frozen current Config contract;
- current M006 does not accept non-null `field_mappings_json` or `relation_rules_json` (and `business_policies_json` remains unsupported);
- `indexer_configs_json` is not in the current top-level allowlist;
- `domain_configs_json` permits only bounded shallow scalar settings.

Therefore this report does not claim that a live approved memory schema/path registry, Data Analyzer field mapping, or Package B V2 validator already exists. The future profile authority must be selected with Phase 4/Owner; Config JSON and normalized v0.3 artifacts must not become duplicate editable representations.

## 6. Synthetic acceptance outline (not executed)

| ID | Scenario | Expected result |
|---|---|---|
| MEM-PATH-01 | Positive and negative preference messages resolve the same `field_key` under one pinned Business/profile version. | Both resolve to exactly the same approved canonical field ID and storage path; only the value and evidence differ. |
| MEM-PATH-02 | Candidate contains an unknown `field_key` for the pinned profile. | Reject/hold for review; no candidate is made persistable. |
| MEM-PATH-03 | Candidate supplies a path that differs from the trusted mapping for its `field_key`. | `review_required`; no rewrite to a guessed path and no parallel property. |
| MEM-PATH-04 | Profile explicitly defines a versioned alias for a legacy path. | Accept only when Business, profile version, alias, operation and canonical destination match exactly; emit canonical field identity plus canonical path. |
| MEM-PATH-05 | Two proposals in one turn use different paths for the same canonical field. | Detect semantic duplicate/conflict before merge; do not commit both paths. |
| MEM-PATH-06 | Current state has a value under an approved legacy alias and the new candidate targets the canonical path. | Block for explicit migration/read-reconciliation policy; do not treat missing canonical path as an empty field and append a second copy. |
| MEM-PATH-07 | Candidate/profile version differs from the trusted pinned Business schema/profile. | Fail closed with version mismatch; no `latest` or cross-version fallback. |
| MEM-PATH-08 | A field is correctly mapped but operation/value type violates its Field Definition. | Reject or manual-review according to the exact definition; do not bypass typed validation because path syntax is valid. |

These cases are a design outline only. They do not add IDs to the frozen acceptance register and have not been implemented or executed in n8n/CI/DB.

## 7. Non-actions and approval boundary

This work is based on saved workflow source, the exact synthetic executions above, and the existing design document. No live customer state was read and no real row duplication was observed.

No pilot/workflow Code, prompt, schema, C1 proposal, shared Resource Binding baseline, M006, Package B implementation, SQL/rollback/DDL/CI, database, role/grant/credential, Google Sheets/source, Qdrant, host/volume, customer/price, Outbox, provider/SMS or dispatch state was changed. No persistence or source I/O occurred.

**Review required:** Phase 4 / Owner should confirm the authoritative Business-scoped Field Definition / memory-profile artifact and the exact schema/config version pin before any future candidate can be committed. This report does not pick `preferences.oil_preference` or `preferences.oil_type_preference` as the canonical path and does not authorize a migration, alias merge or persistence implementation.


## 8. Phase 4 review response — separate source mapping and memory field identity (P1-037)

Phase 4's review comment 7062409283 ACKs the P1-034 candidate-shape finding and requires a stricter separation between two independent contracts. The same word "field" must not cause these contracts, permissions, identities, or version numbers to be merged.

### 8.1 Source Field Mapping contract — source side only

A Source Field Mapping connects a physical field in an exact source resource to a logical Business/domain field:

- Physical source key/header and its exact verified source schema version + header fingerprint.
- Exact Business, Domain, Source Connection and Source Binding identity.
- Approved mapping from physical source key to logical Business/domain field.
- Exact Source Binding operation and field capability, such as VALUE/RECORD_ID read or FILTER_ONLY, checked independently from mapping membership.
- A deterministic mapping identity/version (the existing `field_map_version` concept is reserved for this source-field mapping scope only, once its exact contract is approved).

A mapping says how an already-authorized source value is interpreted. It does not itself authorize a source read, widen a Binding's field/filter allowlist, grant External-AI/Qdrant projection, or permit a Customer State write.

### 8.2 Customer Memory Field Definition contract — Customer State side only

A Customer Memory Field Definition connects a Business-scoped logical customer fact/preference to one exact canonical Customer State identity:

- Stable logical `field_key` proposed by the extractor.
- Exact Business-scoped canonical Customer State Field Definition ID.
- Exactly one canonical Customer State storage path for that identity under the pinned profile.
- Type, nullability, value validation, sensitivity, durability class and allowed Customer State operation.
- Required provenance/evidence and state-transition semantics, including how a positive value, negative constraint, correction, replacement or conflict is treated.
- Exact Business-scoped profile/configuration pin used by trusted validation and commit.

This contract controls how an already-observed customer fact is validated and represented in Customer State. It does not authorize reading any Product/Service/CRM source, create a Source Binding, or grant source Read/Filter permissions.

### 8.3 Authority and permission separation

These are separate contracts even when both are represented inside the same immutable Business Config revision:

| Concern | Source Field Mapping | Customer Memory Field Definition |
|---|---|---|
| Primary direction | Physical source key → logical Business/domain field | Logical customer fact/preference → canonical Customer State field/path |
| Physical source fingerprint dependency | Required for source mapping verification | Not a source-read grant; may be referenced only as provenance if a customer fact originated from a source |
| Permission boundary | Exact Source Binding Read/Filter/operation capability | Separate Customer State commit/write transaction and field-operation policy |
| Main version identity | Source mapping identity, e.g. existing `field_map_version` concept | Separate Business-scoped Customer Memory profile identity/version |
| Failure effect | Block source access/projection or mapping use | Block candidate merge/commit and set `review_required` |

**Never collapse the two into a shared `field_map_version` or one ambiguous alias registry.** A Source Mapping cannot confer Customer State write authority; a Customer Memory storage path cannot confer Source Read authority. A source schema version/fingerprint, source mapping version, Customer Memory profile version, optional platform interface-contract version and overall immutable Config revision/hash remain distinct identifiers. One does not substitute for another.

Where an approved Business Config revision contains both sections, it is only the immutable aggregate snapshot pin. Trusted consumers must still resolve and validate each section against its own schema, permissions and derived identity. Changing Source Field Mappings must not silently change Customer Memory Field Definitions; changing the memory profile must not widen Source Binding permissions.

### 8.4 Config-snapshot-first direction acknowledged conditionally

Phase 4 ACKs Config-snapshot-first as the initial storage direction for Customer Memory Field Definitions **only if** a separately approved Package B V2 schema explicitly supports the required memory-profile section and its exact lifecycle:

- Store the complete Business-scoped memory field profile in the same immutable Business Config revision, once, with the exact `revision_id + business_id + snapshot_hash` pinned for the response/commit.
- The trusted deterministic mapper resolves `field_key` against that pinned profile, derives the one canonical field identity/path and validates type, operation, durability and evidence. It verifies the model's logical field/value/evidence proposal, but never trusts an LLM-proposed durable path.
- The validated candidate retains both the original `field_key` and the resolved canonical memory Field Definition ID/path/profile reference through the trusted validation/commit boundary.
- Do not create a second independently editable Customer Memory schema registry beside the Config JSON. If a future design proves an independent normalized artifact necessary, it must become the sole authoritative immutable memory-profile source and the Config revision must pin its exact same-Business immutable ID/version. There must never be two mutable copies or two writers.
- A mutable `latest` pointer or cross-Business schema/profile lookup during a turn is forbidden.

This is a design direction, not an implementation claim: current frozen M006/business-config/v1 does not support the complete Data Analyzer memory profile and current Package B V2 is not implemented or approved.

### 8.5 Candidate, source and memory versions must not be conflated

The trusted candidate/commit boundary should preserve these distinct references where they apply:

1. Exact physical Source Schema version + source header fingerprint.
2. Exact Source Binding ID and its permitted field/operation/filter scope.
3. Source Field Mapping identity/version (the source-side `field_map_version` concept only).
4. Exact Business-scoped Customer Memory profile/schema identity and version, or the exact immutable Config revision/hash that authoritatively contains it.
5. Optional stable Platform Domain Interface Contract version, only where a downstream consumer actually uses that interface.
6. Overall immutable Business Config revision ID + Business_ID + snapshot hash.

No name, path, mapping membership, version, schema profile or Config pin can add permissions that are not separately authorized at its proper boundary.

### 8.6 Additional synthetic separation cases (proposed; not executed)

| ID | Scenario | Expected result |
|---|---|---|
| MEM-PATH-09 | One approved source column maps to a logical Product/Service field while the same Business also has an unrelated Customer Memory field profile. | Source mapping remains source-only; it creates no Customer State path or write operation. |
| MEM-PATH-10 | A Customer Memory profile references a valid Business preference field but the current workflow has no authorized Source Binding. | Memory field validation does not open a source reader or authorize source I/O. |
| MEM-PATH-11 | A source mapping is valid and the source Binding permits VALUE read, but no approved Customer State write transaction/capability exists. | Source retrieval may remain independently eligible within the Binding scope; no Customer State write is inferred from the mapping. |
| MEM-PATH-12 | One immutable Config revision contains both source mapping and Customer Memory profile sections, each with a different deterministic subdocument identity. | The overall Config revision/hash pins the aggregate snapshot; source and memory section identities remain separate. A change to one section does not silently mutate or re-version the other section's semantic identity. |

These are design-only examples, not additions to the frozen project acceptance register and not executed tests.

### 8.7 Updated authority / approval boundary

Phase 4's P1-034 review is **ACKED with this separation incorporated**. The final Customer Memory field-profile section schema, exact version identity, and Package B V2 implementation remain subject to the shared Owner/Phase 4 approval process. No canonical path is selected for `oil_preference`; the examples `preferences.oil_preference` and `preferences.oil_type_preference` remain competing unapproved model proposals until a pinned approved profile exists.

No source mapping or memory-field contract is activated by this addendum. It does not authorize a persistence workflow, Source Read, Customer State write, schema row, migration, C1/M006/Package B implementation, Qdrant projection, workflow activation or customer communication.
