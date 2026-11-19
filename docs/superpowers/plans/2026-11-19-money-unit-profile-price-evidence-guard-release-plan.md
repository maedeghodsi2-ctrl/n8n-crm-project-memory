# Money Unit Profile / Price Evidence / Price-aware Guard — Physical Release Plan

> **For agentic workers:** Implement only after Package A/B/C prerequisites and Task 0 approvals are complete. Use synthetic price facts and an isolated disposable test target. Never read real inventory or write live Price_Currency_Unit during this plan unless exact source/permission/metadata gates are explicitly satisfied.

**Goal:** Implement a strict money-unit/v1 profile, trusted operator verification evidence, deterministic decimal-safe price adapter and final price-aware Guard, then safely attach the approved profile to the canonical Config revision.

**Architecture:** Package A Business Registry/M005 supplies tenant identity and retention; Package B supplies immutable Config revisions/current pointer/CAS; Package C1 supplies an exact verified Source Binding for the inventory/price source; Package D validates/locks profile, evidence, price fact, formatter and Guard; then Package B activates the fully valid Config revision, after which Package C2 scheduled Source Sync and price-dependent runtime reads may be enabled.

**Spec:** PHASE1_PHASE4_MONEY_UNIT_PROFILE_PRICE_EVIDENCE_AND_GUARD_CANONICAL_BASELINE_V1_2026-11-19.md

## Global Constraints

- Business respondent is not asked for currency, source denomination, amount scale, price source locator or read permission.
- Price authority is the verified inventory source if it contains price; otherwise a formally designated price master reconciled to inventory by exact item/SKU/variant/location/effective period.
- A001 → Toman or any other hard-coded/scalar assumption is not allowed as proof.
- Price_Currency_Unit was last verified required/non-nullable STRING. Keep that requirement until a fresh Data_Dictionary read proves otherwise; do not use null/default/scalar label to activate a real Config revision.
- Do not write candidate money-unit/v1 serialization to a live Sheet before exact metadata vocabulary, schema, field row and downstream consumers are approved.
- Do not create a currency-only registry/table. Reuse Source Binding and Config revision evidence/audit.
- V1 is one money-unit profile per Business_ID + Config_Version. Mixed/ambiguous profiles block price-dependent behavior; no per-item/per-branch matrix.
- currency_code, source_denomination, base_unit and unit_definition_id are separate. Bare RIAL/TOMAN/IRR is never a denomination/base-unit identifier.
- Use decimal-safe/integer arithmetic only. No binary floating-point or implicit rounding.
- Current scalar Response Guard is incompatible with money-unit/v1 JSON. Never pass JSON object/string directly to it.
- Price, stock quantity/UOM, availability, purchase permission and provider/send permission remain distinct.
- No real inventory/customer/price rows, no live Sheets metadata/source writes, no credentials/roles/permissions/DB/workflow/Qdrant/provider/Docker/runtime changes before exact gates pass.
- Reuse MU 28/28 + CG 12/12 + CE 8/8 reference outcomes; do not rerun identical tests or create global T-series IDs for this package without an approved register change.

## Review Focus

1. Inventory contains IRR but does not prove Rial vs Toman denomination — price use must block.
2. Source Binding is valid but Operator Evidence refers to another Business_ID, Config revision, field or source schema — block.
3. Price source is quantity-only and the price master does not match exact SKU/variant/location/effective period — block.
4. Money-unit profile JSON reaches the existing scalar guard — reject before it can alter output.
5. Writer changes the locked display amount/unit or quotes a stale/out-of-stock availability claim — Guard detects and blocks/reviews the claim.
6. Config revision is activated with a placeholder/null profile to bypass the required field — reject.

---

## Task 0: Close Package A/B/C and source/metadata authority gates

**Files:**
- Review: Package A/B/C canonical baselines.
- Review: Package D canonical baseline.
- Review: current live Data_Dictionary and exact source field manifest, only after Sheets connectivity is restored and owner-approved read permission exists.

**Interfaces:**
- Consumes: canonical Business_ID, M005 policy/retention, Config revision/current-pointer, pending/verified Source Binding, exact source ownership/field/permissions and Data_Dictionary metadata.
- Produces: approved money-unit implementation gate packet.

- [ ] **Step 1: Verify Package A readiness.** Business Registry and exact M005 retention/audit classes for Config snapshots/audit and Source Binding evidence must be available in the disposable target.
- [ ] **Step 2: Verify Package B APIs.** Immutable Config revision, revision hash/schema version, current pointer and expected-previous CAS are present and tested synthetically.
- [ ] **Step 3: Verify Package C1 Source Binding.** Exact Business_ID, source connection/resource/tab/schema/price field and read permission are approved. Binding is verified but operational sync/customer/LLM access remains disabled until Config activation and Package C2 gates.
- [ ] **Step 4: Re-read live Data_Dictionary only after DNS/read connectivity is confirmed restored.** Verify exact row ID, required/nullability, field type, current controlled Source_Of_Truth/Update_Method vocabulary and current sheet header. If EAI_AGAIN or incomplete read recurs, mark UNKNOWN and stop; do not guess.
- [ ] **Step 5: Approve money-unit/v1 exact schema.** Confirm key names, version support, allowed currency/denomination/base-unit definitions, identifier registry, decimal factor representation, precision bounds and canonical serialization.
- [ ] **Step 6: Approve freshness policy and amount parser/rounding rules.** These are platform-controlled source policies, not respondent choices.
- [ ] **Step 7: Approve authenticated operator verifier and evidence reference semantics.** No caller-supplied verified_by/status/evidence URL.
- [ ] **Step 8: Approve the Price-aware Guard behavior and exact integration point.** Existing scalar Guard must not be considered compatible.
- [ ] **Step 9: Record gate pass or stop.** No profile is written, no real price is read, and no real business Config is activated before every applicable gate passes.

## Task 1: Verify exact inventory/price source and field contract through approved operator path

**Files:**
- Source manifest: exact approved Business_ID / Source_Binding_ID / source record schema.
- Evidence: bounded source verification summary (no raw price/customer content in report).

**Interfaces:**
- Consumes: approved operator read permission and exact source binding.
- Produces: verified source-system/field/schema/effective-scope evidence required for the profile.

- [ ] **Step 1: Confirm whether the inventory contains the actual sale price.** If yes, use its exact price/currency/denomination/scale fields.
- [ ] **Step 2: If inventory contains quantity only, select the platform-designated price master.** Verify exact SKU/item key, variant, branch/location where applicable, and effective period match against inventory.
- [ ] **Step 3: Inspect exact headers/types and numeric precision** only through the approved restricted verifier. Do not expose raw price values, source rows, private URLs or tokens in n8n execution logs/report.
- [ ] **Step 4: Verify denomination, currency identity, base-unit definition and effective period** from authoritative source metadata/evidence. Bare IRR is insufficient when it does not distinguish source denomination.
- [ ] **Step 5: Check the entire approved Business_ID + Config_Version scope** for mixed currencies/denominations/scales. If mixed/ambiguous, stop price enablement and require source normalization or a later approved scoped-profile schema.
- [ ] **Step 6: Record bounded verification outcome**: Business_ID, Config_Version target, Source_Binding_ID, exact source system/field/schema version, item-key/scope model, unit identifiers, precision, effective interval, verifier, time and evidence reference. Do not include raw customer or price row values.

## Task 2: Implement strict money-unit profile validator and serialization

**Files:**
- Create: versioned money-unit/v1 schema/validator in the approved contract/schema directory.
- Test: synthetic profile schema fixture suite.

**Interfaces:**
- Consumes: exact approved profile schema and versioned identifier catalogue.
- Produces: canonical validated profile and stable error/status codes.

- [ ] **Step 1: Write failing fixtures first** for scalar-only input, missing fields, unknown keys, unknown schema, bare denomination, bare base unit, missing unit_definition_id, invalid factor, invalid precision and invalid effective interval.
- [ ] **Step 2: Enforce exact schema = money-unit/v1** and exact key set/size bounds.
- [ ] **Step 3: Validate currency_code separately from source_denomination/base_unit.**
- [ ] **Step 4: Require exact versioned unit_definition_id and verify its definition against the approved catalogue.**
- [ ] **Step 5: Parse factor_to_base as a decimal string into the selected decimal-safe arithmetic representation.** Never parse through binary float.
- [ ] **Step 6: Match amount_precision to the exact source schema/field.**
- [ ] **Step 7: Require an effective interval and immutable profile_version.**
- [ ] **Step 8: Canonicalize and hash the profile**; the exact snapshot/hash is what operator approval and Config revision store.
- [ ] **Step 9: Do not write the live STRING field** until Data_Dictionary exact tokens and field compatibility gates pass.

## Task 3: Implement matching Operator Verification Evidence

**Files:**
- Extend only approved Source Binding / Config revision audit/provenance objects; no money-only table.
- Test: CE-01…CE-08 logical and SQL/API integration fixtures using synthetic Business IDs.

**Interfaces:**
- Consumes: validated profile/hash, exact verified Source Binding and authenticated operator/approver.
- Produces: evidence record/reference proving exact profile/source/scope/version agreement.

- [ ] **Step 1: Write failing evidence-match fixtures**: Business_ID mismatch, Config_Version mismatch, source_binding_id mismatch, wrong source field/schema, profile/unit_definition mismatch, stale/unverified status and invalid effective interval.
- [ ] **Step 2: Bind all exact identifiers and versions** in one trusted evidence object/reference.
- [ ] **Step 3: Derive actor from authenticated platform principal.** Reject respondent, source row, workflow JSON or LLM-supplied verifier identity.
- [ ] **Step 4: Store only metadata/proof reference.** No raw inventory/pricing/customer values, OAuth tokens, secrets or private URLs.
- [ ] **Step 5: Use approved M005 class assignments** for Config snapshot/audit and Source Binding audit. If evidence storage is not covered by the approved retention contract, do not persist it.
- [ ] **Step 6: Ensure evidence revocation/profile replacement invalidates dependent price facts and requires a new Config revision/evidence approval.**

## Task 4: Implement deterministic price adapter and locked display formatter

**Files:**
- Create: isolated deterministic price-adapter module/service in the approved project location.
- Test: synthetic amount/precision/freshness/source-join/stock-independence fixtures.

**Interfaces:**
- Consumes: trusted request/Business_ID, pinned Config revision, verified Source Binding, current source price fact, validated profile and matching operator evidence.
- Produces: bounded VerifiedPriceFact with exact source amount and locked display amount.

- [ ] **Step 1: Validate provenance before amount parsing.** Missing or mismatched tenant/config/binding/field/evidence blocks.
- [ ] **Step 2: Parse exact source amount** under the approved decimal grammar and amount precision. Ambiguous separators or malformed values block.
- [ ] **Step 3: Preserve explicit zero; block missing/null.** Negative ordinary sale price blocks unless an explicit adjustment record type is approved.
- [ ] **Step 4: Enforce internally approved freshness and effective dates.**
- [ ] **Step 5: Validate item/SKU/variant/location/effective-period join.**
- [ ] **Step 6: Preserve source denomination for display by default.** Do not convert unless an exact approved conversion is required for reconciliation and exact arithmetic/rounding rules pass.
- [ ] **Step 7: Return canonical decimal string + locked display_amount + source/evidence references.**
- [ ] **Step 8: Keep stock quantity/UOM and availability separate.** A valid price never proves stock or sale authorization.
- [ ] **Step 9: Verify no binary float and no model amount/unit mutation** in all adapter paths.

## Task 5: Implement price-aware final Guard and legacy consumer isolation

**Files:**
- Create: dedicated price-aware Guard stage or approved extension behind a separate contract version.
- Test: altered price/unit/source/evidence/display, stale price, [object Object], JSON-as-label, legacy scalar and unavailable-source cases.

**Interfaces:**
- Consumes: candidate response claims + exact VerifiedPriceFact + locked display + profile/evidence/source/config provenance.
- Produces: passed / review_required / blocked price validation and exact evidence refs.

- [ ] **Step 1: Write failing tests first** for altered amount, different denomination, unsupported unit ID, wrong item, wrong tenant, stale/expired profile, missing evidence and unsupported display.
- [ ] **Step 2: Reject the JSON profile from the legacy scalar Guard.** No object/string conversion fallback.
- [ ] **Step 3: Implement deterministic quoted amount/unit matching** against the exact locked VerifiedPriceFact.
- [ ] **Step 4: Reject price claim changes introduced by the writer**; preserve exact platform display value.
- [ ] **Step 5: Separate price visibility from availability/sale/transaction permission.**
- [ ] **Step 6: Keep non-price messages answerable** when their independent evidence is valid; unresolved price must remain explicitly unresolved.
- [ ] **Step 7: Verify the A001 hard-coded unit fallback is not reachable** in the tested candidate path.

## Task 6: Commit the approved profile into Config and enable only after all gates

**Files:**
- Use: Package B Config Engine API; no direct Sheet or table mutation.
- Update: only the approved Config revision snapshot/projection, after Task 0 and preceding tasks pass.

**Interfaces:**
- Consumes: profile hash + evidence ref, approved Business Config draft, Schema_Version and expected previous Revision_ID.
- Produces: new validated/approved/active Config revision where the required Price_Currency_Unit is a verified profile.

- [ ] **Step 1: Add the exact profile to a new Config draft.** Do not mutate an already activated revision.
- [ ] **Step 2: Validate the complete Config schema** including required Price_Currency_Unit and exact source evidence.
- [ ] **Step 3: Obtain approval for the exact snapshot hash/profile/evidence.**
- [ ] **Step 4: Activate using Config Engine expected-current CAS.** One winner, stale revision conflict; no multi-node Sheet write.
- [ ] **Step 5: Update the Pilot Sheet only as the post-commit projection** if metadata/Read/Write permission has been independently approved; compare/read back exact Config_Version/revision/hash.
- [ ] **Step 6: Enable Package C2 source sync/runtime domain only after current Config revision and matching Source Binding are active.**
- [ ] **Step 7: Keep price-dependent Answer Core output disabled until the new price-aware Guard is deployed in the approved candidate integration.**

## Task 7: Bounded integration rehearsal and checkpoint

**Files:**
- Test: approved synthetic reference cases plus targeted adapter/Guard integration fixtures.
- Update: CURRENT_STATE.md / NEXT_ACTION.md / release report.

- [ ] **Step 1: Reuse MU 28/28, CG 12/12 and CE 8/8 accepted cases** without rerunning identical local evaluators.
- [ ] **Step 2: Run only changed integration tests** on disposable/synthetic targets.
- [ ] **Step 3: Verify exact Config CAS, profile/evidence matching, source freshness and locked display.**
- [ ] **Step 4: Verify final Guard rejects altered price/unit and legacy profile-to-scalar misuse.**
- [ ] **Step 5: Verify no real inventory, customer or price values were copied to logs/model prompts/test artifacts.**
- [ ] **Step 6: Record each gate separately:** source verification, profile schema, evidence, adapter, Guard, Config activation, Sheet projection and Qdrant/runtime integration.
- [ ] **Step 7: Stop before main Answer Core production integration.** This requires a separate bounded integration/release plan after A/B/C/D are green.

---

## Out of scope

- Business Registry/M005/M006 physical implementation.
- Config Revision Engine base physical implementation.
- Source Binding/Resolver/Source Sync physical implementation.
- Any live source read before explicit owner permission and exact binding.
- Main bale_crm 2 / T-086 / Phase 4 workflows modification or execution.
- Provider/Bale/SMS calls, purchase/booking/payment/stock mutation, Qdrant collection changes, credential rotation, Docker/deployment/runtime changes.

**Execution gate:** Task 0 remains unsatisfied. No production price quote or physical money-unit implementation is authorized by this plan alone.


## Evidence/hash ordering correction — avoid self-reference

The evidence contract binds exact Business_ID + Config_Version + Revision_ID (once allocated) + Source_Binding_ID + source system/field/schema + profile_version + unit_definition_id + the canonical Money Unit Profile hash + effective interval + trusted verifier/time/evidence reference. It must not require the final Config Snapshot_Hash where doing so creates a self-reference.

Safe ordering:
1. Create the Config draft/Revision_ID and canonical money-unit profile.
2. Compute the profile hash independently.
3. Create operator evidence against Revision_ID/Config_Version + profile hash + exact Binding/source metadata.
4. Add the returned evidence_ref to the Config draft.
5. Compute final Config Snapshot_Hash over the completed snapshot including the evidence_ref.
6. Approve and activate that exact final hash by expected-current CAS.
7. Record the final snapshot hash as a one-way post-activation audit link if required.

Do not build a cyclic hash dependency between evidence and the Config snapshot.
