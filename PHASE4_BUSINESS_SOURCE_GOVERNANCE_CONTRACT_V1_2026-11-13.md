> **SUPERSEDED:** For the corrected Phase 1 authority and transition model, use [Governance Contract v1.1](PHASE4_BUSINESS_SOURCE_GOVERNANCE_CONTRACT_V1_1_2026-11-13.md). This v1 text is retained as historical decision context; the 2026-11-13 alignment correction means the legacy Business_Profile Key/Value authority was unresolved in Phase 1, and Pilot_Business_Config is a target successor rather than a verified live source. No implementation permissions are granted by this historical file.

---

# Phase 4 Business Source Governance Contract — v1

**Date:** 2026-11-13  
**Decision status:** OWNER-DIRECTED DESIGN DECISION — governance model accepted for Phase 4 design.  
**Physical implementation status:** NOT IMPLEMENTED. Crosswalk permissions, Google Sheets, Data_Dictionary, operational registries and workflows were not changed.

## 1. Decision

Use the two named tabs as the canonical Phase 4 business-source pair, with distinct field ownership:

- `Business_Profile`: canonical source for business identity/profile facts and descriptive business information (for example public display name, category, business description, service area, and brand tone, subject to each field's Data_Dictionary contract).
- `Pilot_Business_Config`: canonical source for operational configuration (for example enabled domains, domain configuration, field mappings, relation rules, data-source configuration, configuration version/status and update metadata, subject to each field's Data_Dictionary contract).
- `Business_ID` is a trusted tenant identity, not a value either tab may independently establish. The source-binding/tenant authority supplies it. Both tabs must match that trusted Business_ID; mismatch, missing binding or ambiguous scope blocks the read/projection.
- `Business_Config_Master` is legacy migration/history evidence only. Its prior MAPPED rows do not grant runtime authority. Do not use it as a Phase 4 operational source unless a later, explicit owner decision reopens that source.
  
The two tabs therefore follow **the same governance and permission rules**, but they are not interchangeable and must not compete to own the same field. This preserves the Phase 1 separation between business profile facts and structured operational configuration.

## 2. Phase 1 alignment

The decision follows the Phase 1 contracts and findings:

- Phase 1 separates the business configuration resolver from customer state and requires trusted Business_ID scope and an exact configuration resolver rather than first-match selection.
- The Phase 1 owner audit treated `Business_Config_Master` as a configuration-source candidate and left the authority/overlap of `Business_Profile` unresolved at that stage.
- The Phase 1 typed-parity review found 10 shared keys equal in the supplied comparison. For the two list fields, the structured JSON-array representation was the canonical configuration candidate; `Business_Profile` was treated as a read-only legacy projection for that comparison. That is a narrow comparison result, not permission to copy every legacy field or to globally coerce text to JSON.
- In Phase 4, the corresponding operational configuration contract is held by `Pilot_Business_Config`; profile-only fields remain owned by `Business_Profile`. Where an exact field overlap exists, a one-owner field-authority entry is required before any use. Never infer a match from similar names.

References:
- `phase-specification/109_PHASE1_CANONICAL_FAST_STATE_SCHEMA_V2_RECONCILIATION_2026-11-02.md`
- `phase-specification/111_PHASE1_OWNER_AUDIT_RECONCILIATION_AND_LIFECYCLE_DECISIONS_2026-11-02.md`
- `phase-specification/115_BUSINESS_PROFILE_BCM_TYPED_VALUE_PARITY_2026-11-02.md`
- `PHASE1_BUSINESS_SOURCE_BINDING_DESIGN_2026-11-10.md`

## 3. One common policy for both tabs

Apply the following exact same controls to reads and writes from either tab:

1. **Trusted tenant scope:** every operation is bound to one verified Business_ID and one approved workbook/tab source binding. A caller, LLM, message body, row value or arbitrary workflow input cannot choose Business_ID, workbook, tab, credential or target registry.
2. **Deny by default:** each field starts `Mapping_Status=OPEN`, `Read_Allowed=false`, `Write_Allowed=false`. Read and write are separate decisions. A read grant never implies a write grant; a write grant never implies permission to send a field to an external model or index.
3. **Field-level contract:** require exact source header, canonical table/field, data type, nullability, privacy class, owner, purpose, consumer, transformation and target projection. Unknown, duplicate, blank, mismatched or unresolved headers fail closed.
4. **Data_Dictionary is necessary, not sufficient:** `ACTIVE` means a schema contract exists; it does not grant source permission, external-AI access, Qdrant indexing or Registry write permission. `OPEN` target contracts remain blocked. `PUBLIC` is not an automatic external retrieval grant; `INTERNAL` and `CONFIDENTIAL` require narrower purpose/consumer approvals. Confidential fields must not flow to external AI.
5. **Provenance:** retain the exact source workbook/tab, source record ID, source header, source revision or snapshot reference, observed/verified time, transformation version and approval reference. Do not log or expose raw sensitive values where metadata/fingerprints suffice.
6. **Deterministic transformations only:** normalize only fields with explicit field-specific rules. Preserve order for ordered lists. Do not globally parse arbitrary text as JSON, split arbitrary text on commas, or equate similarly named fields.
7. **Version and lifecycle:** configuration resolution must return exactly one active configuration for a Business_ID. Zero or multiple active configurations block. Updates require expected version/revision and conflict-safe handling; a stale writer must not overwrite a newer value. The profile resolver must reject ambiguous duplicate authoritative records rather than choosing the first row.
8. **Controlled writes:** no automated writes to either canonical tab until the exact field's write permission, mutation semantics, owner approval, version rule, rollback/recovery and read-back assertions are documented and approved.
9. **No implicit cross-tab writes:** no automatic bidirectional synchronization. Any projection between the two tabs must be an explicit, versioned, one-way mapping with one owner for the field and a read-back check.
10. **Safe failure:** incomplete reads, DNS/timeouts, missing rows, partial pagination, schema drift, identity mismatch, permission ambiguity or failed read-back must not be treated as an empty source and must not trigger deletes, replacement, partial projection or fallback to legacy data.

## 4. Field ownership boundary

The source pair has a shared governance envelope but distinct responsibilities.

### Business_Profile owns
Business descriptive/profile attributes defined in its current 29-field Data_Dictionary contract. This includes profile-specific values such as public display identity, category, description, service-area information and brand tone only where the exact field contract confirms that mapping.

### Pilot_Business_Config owns
Machine-readable operational settings defined in its current 20-field Data_Dictionary contract. This includes the structured enabled-domain/configuration/mapping/rule/data-source JSON fields and configuration lifecycle/version fields.

### Shared identity and collisions
- The trusted tenant binding is the authority for Business_ID. Any Business_ID stored in either tab is a consistency value and must match the binding.
- If an exact business fact is duplicated in both tabs, the Crosswalk must designate exactly one canonical owner and the other location as a derived/read-only projection or rejected legacy value. Do not allow two independent writers.
- If a legacy field does not have an exact semantic/type match, leave it OPEN. Examples already identified in the legacy audit include business_type versus business_category; business_goals versus generic Notes; greeting/emoji/offer flags versus a structured response-style contract; and indexer_configs versus domain_configs.
- Similarity of names, parity in a small sample, or a legacy `MAPPED` status is not enough to approve a field.

## 5. Crosswalk and Registry implementation boundary

The stored 2026-11-08 workbook snapshot contains 148 existing Crosswalk data rows and no rows whose source tab is exactly `Business_Profile` or `Pilot_Business_Config`; it also contains no direct targets in the Phase 4 operational Registry namespace. All 148 existing rows remain read/write denied in that snapshot.

Prepare a new 49-field source slice (29 Business_Profile + 20 Pilot_Business_Config) from the exact canonical headers. Initially all 49 are OPEN/read-denied/write-denied. This is a schema inventory, not an access grant.

Keep these three mappings separate from the source Crosswalk:
- canonical business/profile/config fields → Business Config Registry;
- verified provider-line evidence → Outbound Line Registry, including policy-scope evidence;
- verified provider template evidence → Message Template Registry.

No provider or registry record may be fabricated from synthetic fixtures, the legacy tab, or a plausible field-name match.

## 6. Current blocked dependencies

- Live Google Sheets re-read failed on 2026-11-13 with DNS errors in read-only executions 5098, 5099 and 5100. The workbook snapshot is not a live refresh.
- The last known live Business_Profile/Pilot_Business_Config audit on 2026-11-10 found zero Business_ID records; current live row counts are unknown until connectivity is restored.
- Data_Dictionary snapshot: Business_Profile 7 ACTIVE / 22 OPEN (2 PUBLIC, 25 INTERNAL, 2 CONFIDENTIAL); Pilot_Business_Config 8 ACTIVE / 12 OPEN (all INTERNAL). These counts are snapshot evidence, not today's live read.
- The three operational Phase 4 registries were freshly read on 2026-11-13 and each contained zero rows.
- No Google Sheet/Crosswalk changes, registry writes, n8n workflow activations, Provider HTTP calls or SMS.ir requests are authorized or performed by this design document.

## 7. Next execution sequence

1. Restore Google Sheets read connectivity and re-read exact live headers, Business_ID values, row counts, formulas/protections and Data_Dictionary contracts.
2. Build the 49-row Crosswalk slice from the live exact headers; preserve deny-by-default values.
3. Resolve all OPEN field contracts and document the one-owner field-authority map, including Business_ID consistency.
4. Approve only the precise field/purpose read grants needed for Phase 4; keep external-AI access separate.
5. Define, review and test the three distinct Registry projection maps.
6. Approve any writes per field and per target only after synthetic read/write/read-back and rollback tests on an isolated target.
7. Keep main, Sender Adapter, Poller and Cleanup inactive; keep all four SMS.ir HTTP nodes disabled and manual send authorization false until the separate release gate is explicitly approved.

**No live implementation or access change is implied by this contract.**
