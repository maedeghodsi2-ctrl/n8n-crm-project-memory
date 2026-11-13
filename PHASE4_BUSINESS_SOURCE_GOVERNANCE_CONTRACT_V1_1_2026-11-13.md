# Phase 4 Business Source Governance Contract — v1.1

**Date:** 2026-11-13  
**Status:** OWNER-DIRECTED DESIGN RULES / PHYSICAL IMPLEMENTATION BLOCKED  
**Supersedes:** `PHASE4_BUSINESS_SOURCE_GOVERNANCE_CONTRACT_V1_2026-11-13.md` for interpretation of Phase 1 authority, transition and field ownership.  
**Implementation status:** NO live Sheet, Crosswalk permission, Data_Dictionary, Registry row or workflow was changed.

## 1. Corrected decision

The owner requested that the same rules govern both Phase 4 business tabs, with the choice made in alignment with Phase 1. The decision is:

**Use one identical security/governance policy for `Business_Profile` and `Pilot_Business_Config`, but preserve distinct domain ownership and the Phase 1 configuration lineage. Do not treat both tabs as interchangeable sources of truth.**

- `Business_Profile` is the intended future source for business profile facts/descriptive attributes only, once the live physical source binding and profile migration are verified.
- `Pilot_Business_Config` is the intended normalized operational-configuration target/successor for the Phase 1 `Business_Config_Master` logical configuration.
- Phase 1 identified `Business_Config_Master` as the configuration-source candidate and an exact one-active-config resolver. It did **not** approve a physical migration to Pilot_Business_Config.
- Phase 1 left the old `Business_Profile` Key/Value tab's authority/overlap unresolved. A 10-key parity comparison treated it as a read-only legacy projection for that comparison; it did not prove that the old tab already matches the 29-field Phase 4 profile schema.
- During transition, do not run Business_Config_Master and Pilot_Business_Config as parallel writers or automatically fall back between them. No operational config is released until one source binding is verified and the cutover/migration reconciliation is approved.
- Legacy `Business_Config_Master` remains migration/history evidence for the Phase 4 build unless the owner explicitly reopens it. This does not rewrite the Phase 1 finding that it was the incumbent config-source candidate.

## 2. Common rules applied identically to both tabs

1. **Trusted tenant binding:** Business_ID is derived from a trusted tenant/source binding outside the row. Values stored in either tab are consistency checks only; caller, LLM, inbound text or row content cannot select tenant/workbook/tab/credential/consumer/target.
2. **Deny by default:** every field starts OPEN; Read=false; Write=false; External-AI=false. These permissions are independent.
3. **Exact field contract:** live workbook ID, tab, exact header, physical column index/letter, canonical table/field, type, required/nullability, privacy, source owner, purpose, consumer, transformation, provenance and lifecycle must match.
4. **No implicit privileges:** Data_Dictionary ACTIVE, PUBLIC, a legacy Crosswalk MAPPED label or a successful source read is not an access grant. LLM/Qdrant access is always a separate permission.
5. **Confidentiality:** confidential fields are excluded from external AI. Internal fields require an explicit minimum-purpose consumer decision. Public classification is not an automatic external disclosure grant.
6. **Field-specific transformation only:** preserve order for ordered lists; no global text-to-JSON conversion, delimiter splitting, boolean casting or similarity-based mapping.
7. **Single active config:** the resolver must return exactly one active, unexpired, verified config for the trusted Business_ID. Zero/multiple/stale/expired/unknown/mismatched rows block; never first-match.
8. **Version-safe writes:** writes require explicit field and target approval, mutation semantics, expected version/revision, concurrency-safe conflict detection, rollback/recovery and read-back proof.
9. **No dual writers / implicit synchronization:** profile and configuration domains stay separate. Exact duplicates require one owner plus optional one-way read-only projection. No bidirectional sync.
10. **Fail closed:** DNS error, timeout, empty/incomplete read, pagination gap, schema drift, permission error, identity mismatch or failed read-back is UNKNOWN/FAILED, never an empty source. No delete, fallback, replacement or partial projection.

## 3. Phase 1 authority and migration constraints

The Phase 1 logical architecture defines `Business_Config_Master` as its configuration resolver independent of Customer_State. The Phase 1 physical audit reported one config row and one active status in the supplied sample, but explicitly limited that evidence to the sample and did not approve multi-tenant production use.

The Phase 1 ten-key parity review found 10/10 values logically equal in the supplied comparison; the two list fields differed in representation, with the structured JSON arrays in Business_Config_Master as the configuration candidate and Business_Profile as a read-only legacy projection for that review. Do not interpret this as approval to globally copy or coerce the old Key/Value tab.

Therefore `Pilot_Business_Config` is the Phase 4 successor/target schema, not a second independent authority. A cutover must reconcile every migrated Business_ID and config version, prove exactly one active row, and explicitly disable the old source from runtime use. Until then, no source fallback is permitted.

## 4. Field ownership and known unresolved collisions

- Profile-only fields belong to the future Business_Profile domain, subject to verified live source mapping.
- Structured JSON/domain/mapping/rule/source binding settings and config lifecycle belong to the future Pilot_Business_Config domain, subject to the Phase 1 migration gate.
- Business_ID is outside both tabs' authority: trusted binding only.
- Timezone appears in both tables and both Data_Dictionary contracts are OPEN with no source owner/update method. Keep both denied until one owner is explicitly selected.
- Source_System, Source_Record_ID and Verification_Status appear in both tables as record-level provenance. They refer to their own record, not the same global value.
- Business_Profile.Verified and Pilot_Business_Config.Source_Verified are STRING in the schema snapshot; do not cast either to boolean or treat as equal.
- Price_Currency_Unit exists only in Pilot_Business_Config while its Data_Dictionary Source_Of_Truth says Business Profile. The source path/owner is unresolved.
- Profile_Version and Config_Version have different semantics and may not be synchronized.
- `business_type`, `business_goals`, `greeting_enabled`, `emoji_enabled`, `offer_help` and `indexer_configs` remain unmapped until their own schema/semantics are approved.

## 5. Crosswalk implementation status

The 2026-11-08 snapshot contains 148 existing Crosswalk rows, no source rows exactly for the two new canonical tabs, and no direct Phase4 registry target rows. All existing permissions are denied. The old Business_Config_Master slice has 14 MAPPED/HIGH and 6 OPEN/LOW candidates, still Read=false and Write=false.

The 49-field Phase 4 Data_Dictionary inventory (29 profile + 20 config) is only a schema staging list. Exact live workbook ID, physical source headers, column positions, formulas/protections and current Business_ID rows are not verified because the 2026-11-13 Google Sheets read-only executions failed at DNS. Do not import a 49-row Crosswalk slice until a fresh live read verifies these fields. Once verified, all 49 new rows still begin OPEN/read=false/write=false/external-AI=false.

## 6. Registry projection boundaries

The three operational registries are distinct:

- **Business Config Registry:** only from the verified/cut-over Pilot_Business_Config configuration contract; Config_JSON is a deterministic allowlisted projection, not a dump of the full source row.
- **Outbound Line Registry:** only from verified provider-line evidence and provider approval/line-policy documentation.
- **Message Template Registry:** only from verified provider-template evidence and exact content/class/parameter/sender-line approval.

A business profile/config row cannot establish SMS.ir line permission, provider report capability, message class authorization or template approval.

The actual Business Config Registry currently stores Effective_At, Expires_At and Updated_At as strings, while the Data_Dictionary snapshot defines TIMESTAMP. The mapping must specify and test a canonical RFC3339 serialization and parser before any write.

## 7. Fresh evidence on 2026-11-13

- Read-only schema inspection confirmed the actual Registry columns.
- Fresh row reads returned 0 rows in each of Business Config Registry, Outbound Line Registry and Message Template Registry. Zero rows in a Registry does not establish that the source Sheets are empty.
- Google Sheets read-only executions 5098, 5099 and 5100 failed at the first Google Sheets nodes with DNS resolver errors. Current live Business_Profile/Pilot_Business_Config row counts and headers remain UNKNOWN. The last known live audit on 2026-11-10 found zero Business_ID rows at that time only.
- No Google Sheet, Crosswalk, Data_Dictionary, Registry row, workflow, credential, Provider state or SMS.ir setting was changed. No HTTP or SMS call occurred.

## 8. Next steps

1. Restore Google Sheets read access; do not repeat the same DNS probe until connectivity changes.
2. Re-read exact workbook/tab/header positions, business IDs, row counts, formula/protection metadata and Data_Dictionary.
3. Prove the single-source Phase1-to-Phase4 config migration/cutover.
4. Create the 49 live Crosswalk rows from live headers, all denied at creation.
5. Resolve open field contracts and explicit read purpose/consumer; keep external AI separate.
6. Test Business Config Registry projection in an isolated synthetic target: allowlisted Config_JSON, timestamp serialization, active-version uniqueness, version conflict, rollback and read-back.
7. Keep the four SMS HTTP nodes disabled and all Phase 4 workflows inactive until their separate gates pass.

**Safety lock remains unchanged:** main Due Worker, Sender Adapter, Poller and Cleanup inactive; all four SMS.ir HTTP nodes disabled; manual send authorization false.
