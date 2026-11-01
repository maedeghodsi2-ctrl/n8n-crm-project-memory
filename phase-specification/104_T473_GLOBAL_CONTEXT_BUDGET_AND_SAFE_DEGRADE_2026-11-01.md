## T-486 — Answer Context integrated D6 regression (PASS_SCOPED; 2026-11-01)

- Accepted candidate Execution **3695**, **21/21 PASS**. It validates requested Product task/schema/global rules, exact selected Product ID and source system/tab/row/field provenance through Answer, Planning and Writer; confirmed vehicle, need and usage facts; four explicit preferences; and the latest five paired turns (12 source / 5 included / 7 omitted).
- Planning and Writer preserved the same high-value facts and recent conversation window. Guard retained the selected Product row and exact comparative_recommendation field and passed the supported answer.
- Exact sizes: Answer **14,805**, Planning **9,014**, Writer **8,154** characters; all hard caps and exact serialized telemetry passed.
- Cleanup restored the clean pre-T486 synthetic fixture and mock agents. The next T487 candidate lineage began from version 12f4cb83-0180-4d17-a58c-82184fac2b7c, inactive/unpublished, 10 nodes.

## T-487 — Planning Context gates unrequested domain agent analyses (PASS_SCOPED; 2026-11-01)

- Accepted candidate Execution **3702**, **16/16 PASS**. Product only was requested/required; fixture also contained unrequested Service/CRM rows and the mocked service_evidence output deliberately claimed an available Service candidate with duration and unsupported fields.
- Corrected Build Response Planning Context to gate product_evidence/service_evidence assignment by the actual request.requested_domains set. Unrequested Service analysis remains skipped=true / reason=not_requested even when an upstream mock returns a success/candidate payload.
- A deterministic Strategy mock read the actual Planning output and validated that only Product source data, correct Product 1/1/0 ledger and global/Product schema metadata reached it before emitting Product-only strategy.
- Planning source_data held only Product; Service/CRM/Workspace were absent. Product source row ID, comparison field and same-row identity survived. Writer received Product only; Guard passed with exact Product evidence.
- Exact sizes: Answer **15,135**, Planning **8,755**, Writer **8,124** characters. All caps and exact telemetry passed.
- Excluded attempts: 3699 (test patch temporal-dead-zone error); 3700 (fixture retained 12-row Product stress array, so Strategy correctly saw 12/1/11 rather than intended 1/1/0); 3701 (two verifier assertions used incorrect field/fixture-marker expectations). Final corrected run 3702 passed all assertions.
- Cleanup read-back candidate **39bbf138-3a5a-4073-9388-7bebbca4c3e7**, inactive/unpublished, 10 nodes; clean fixture, mock analyses, Strategy and Writer restored; Planning gate and T487 verifier retained. Main unchanged.

Current deterministic suite: **37 groups / 380 assertions PASS_SCOPED**. Next: T-488 Writer Context integrated regression.

---

## T-485 — post-diagnostic serialized-size accounting (PASS_SCOPED; 2026-11-01)

- Accepted candidate Execution **3690**, **27/27 PASS**. Earlier 3688 failed closed under the previous static reserve; 3689 was excluded because test pressure did not propagate to Planning/Writer. The accepted rerun uses a request-message token consumed by all three stages.
- Added a dynamic full-report size preflight in Answer, Planning and Writer. Before reducing a branch or source record, it serializes the prospective output with the complete normalized omission ledger, reason/count-unit fields and omitted_by_unit totals. The final output is measured again and serialized_chars must equal the actual JSON length.
- Under simultaneous pressure, all 3 stages generated audit entries for 12 text fields (800 chars each), 12 metadata keys, and optional metadata branch removals:
  - Answer **11,053 / 17,000**, pre-diagnostic 5,674, 31 diagnostic entries.
  - Planning **10,469 / 12,000**, pre-diagnostic 7,248, 17 diagnostic entries.
  - Writer **10,485 / 12,000**, pre-diagnostic 7,266, 17 diagnostic entries.
- All three sizes exactly matched telemetry and remained within caps. All 27 predeclared assertions passed.
- Cleanup read-back candidate **b198334b-a64e-438e-8f3c-bb651e747e31**, inactive, 10 nodes; clean fixture restored, pressure injections removed, dynamic full-report preflight retained.

Current suite: **35 groups / 343 assertions PASS_SCOPED**. Next T-486 Answer Context integrated regression.

---

## T-484 — omission-diagnostic integrity and mirrored-record de-duplication (PASS_SCOPED; 2026-11-01)

- Accepted candidate Execution **3687**, **14/14 PASS**. Preliminary 3686 (13/14) excluded because test_only was overwritten when the stress fixture replaced customer metadata; the marker was placed after fixture generation and the complete rerun passed.
- All three context stages now emit omission entries with path, kind, reason, count and count_unit. Count units distinguish keys, characters, array items, optional branches and records. omission_count is the number of normalized unique path/kind diagnostics; omitted_by_unit provides per-unit totals. No silent 24-entry slice remains.
- Fixed mirrored record-ledger double counting: trim the knowledge and source_data paths first, then update the logical domain ledger once from source totals and actual included rows. Mirrored record paths retain their own audit diagnostics, but omitted_by_unit.records counts the shared logical records once.
- The mirror fixture validated two copies each 12→1; each path recorded 11 removed rows, while the logical record total was **11**, not 22. knowledge/source_data/retrieval ledgers all reconciled 12/1/11.
- Key-cap removals reconciled to source key counts; optional-branch drops were separately classified; no omission diagnostic contradicted retained facts or output structure.
- Final sizes Answer/Planning/Writer: **9,435 / 7,660 / 7,660**; serialized-size telemetry exact and under hard caps.
- Cleanup: candidate **2d0ef436-7f7b-484e-819c-1253a65860cf**, inactive, 10 nodes; clean fixture restored, T-484-only mirror injection removed. Main unchanged/inactive.

Current accepted suite: **34 groups / 316 assertions PASS_SCOPED**. Next T-485 final size accounting after diagnostics.

---

## T-483 — customer facts, preferences and recent paired-turn continuity (PASS_SCOPED; 2026-11-01)

- Candidate Execution **3660**, **16/16 PASS**. Earlier 3658 (13/16) and 3659 (15/16) excluded.
- Answer preserves confirmed facts/provenance: Peugeot 206, primary need quality comparison, urban-driving pattern. Four explicit preferences survive: friendly tone, Shell, 5W30 and short/friendly style.
- Recent-turn window contains exactly the last five paired turns (T483-08…T483-12); explicit ledger source/included/omitted = **12/5/7**, truncated=true. Older seven turns are not present.
- Planning and Writer now carry the same structured facts/preferences/current state/needs/recent-turn context and do not restore low-priority profile/metadata branches.
- Guard answer references Peugeot 206 and the prior 5W30 exchange; selected same-row Product comparison evidence remains and Guard passes.
- Exact final sizes: Answer **13,083**, Planning **7,397**, Writer **7,170**; all within hard limits and exact serialized-size telemetry.
- Candidate cleanup read-back 5a0d8d31-b6d5-4aed-a2c2-a3371139f1d1, inactive, 10 nodes; clean fixture/mocks restored. Main unchanged.

Current accepted suite: **33 groups / 302 assertions PASS_SCOPED**. Next T-484 omission-diagnostic integrity.

---

## T-482 — global schema/rules/field-semantics preservation (PASS_SCOPED; 2026-11-01)

- Candidate Execution **3651**, **15/15 PASS**. Answer preserved 23 Product fields in domain_catalog, data_dictionary and field_semantics, 16 global rules and all schema versions. Planning and Writer preserved the same requested-domain schema and metadata; unrequested Service/Workspace branches were removed.
- Selected Product row T482-SCHEMA-P1, source row PRD-482, exact comparative_recommendation field and source semantics survived; Guard passed with selected Product evidence only.
- Exact final sizes: Answer **14,080**, Planning **11,948**, Writer **9,275**; all under hard caps and every serialized_chars value exactly equaled the final JSON serialized length.
- Necessary compaction without assertion weakening: customer.preferences key cap 4 (explicit tone first/highest priority); Planning source_data.definition reduced to a canonical schema path + field count because full schema already appears in business context; remove redundant custom definition source_field_key copies from domain_catalog while retaining complete exact source_field_key in field_semantics; shorten duplicated global rule text but preserve all 16 keys.
- Cleanup read-back candidate 7daf91ae-afe1-42d2-8074-f3d2894c14e6, inactive/unpublished, 10 nodes, clean T-474 fixture restored; main unchanged.
- Suite now **32 groups / 286 assertions PASS_SCOPED**. Next T-483: preserve high-value customer facts and recent paired turns.

---

## T-481 — selected evidence identity/provenance survives compaction; same-name distractor rejected (PASS_SCOPED; 2026-11-01)

- Candidate Execution **3634**, **16/16 PASS**. Preliminary 3632 (14/16) is excluded because Writer supplied selected and distractor IDs inside one evidence object; Guard intentionally rejects grouped multi-ID quality evidence. The accepted rerun uses two separate evidence entries.
- Twelve Product rows compacted to the selected first row T481-SELECTED-P1 (source/included/omitted 12/1/11). Exact row provenance survived Answer, Planning and Writer: Bale_CRM_Test / product / PRD-081 / comparative_recommendation, source timestamp and nested Evidence_Provenance.
- A same-name distractor T481-DISTRACTOR-SAME-NAME carried a conflicting comparison. Strategy selected only T481-SELECTED-P1. Writer supplied separate selected and distractor evidence objects; Guard retained selected ID + exact field, removed the nonselected distractor with unselected_evidence_record_removed, retained quality_comparison coverage and the selected-row claim, and did not cross-join the conflicting value.
- Since 11 of 12 Product rows were omitted, final answer_status remained partial and Guard review_required with incomplete retrieval disclosure. The selected-row evidence remained independently supported.
- Cleanup restored the clean T-480 baseline fixture/mocks; candidate final version 942c34b7-3a57-411e-9427-80e07adda666, inactive/unpublished, 10 nodes. T-481 verifier retained.

Current suite: **31 groups / 271 assertions PASS_SCOPED**. Next T-482.

---

## T-480 — retrieval error identity/provenance survives context budget pressure (PASS_SCOPED; 2026-11-01)

- Candidate Execution **3624**, **15/15 PASS**.
- Required Product domain remained status=error, has_failures=true, error_code=QDRANT_TIMEOUT, source=Qdrant, retryable=true, attempts=2, result/included/omitted=0/0/0, with matching search-level and top-level issue metadata.
- Optional Service remained independently successful at 2/2 records. A 509-key/branch optional metadata compaction occurred under budget pressure, but did not rewrite Product error to no-match/empty/success or mutate Service status.
- Fixed projection loss: Answer and Planning now carry domain/search error_code, error text, source/provider, retryable and attempts; top-level issue mappings preserve code/status/domain/error_code/message/source/retryable/attempts. Writer forwards these fields through retrieval and source_data.
- Guard retained Product as unresolved, added required_retrieval_error_requires_review, did not create Product evidence or claim a no-match, and returned partial/review_required.
- Cleanup restored clean T-479 baseline fixture and four mock nodes; candidate final version `1f7e0a4a-1f6f-41f3-b17f-80bc0da15986`, inactive/unpublished, 10 nodes. T-480 verifier and Answer/Planning projection fixes retained.

Current suite: **30 groups / 255 assertions PASS_SCOPED**. Next T-481.

---

## T-479 — Guard rejects a selected source record removed by context compaction (PASS_SCOPED; 2026-11-01)

- Candidate Execution **3618**, **13/13 PASS**. Initial Execution 3614, 12/13, is excluded because the test-only marker was overwritten by stress metadata construction; the fixture was corrected and rerun.
- Product result set: 12 source records; Answer compaction retained only `T479-DISTRACTOR-0` and omitted Strategy-selected `T479-OMITTED-P12`. The omitted ID was also absent in Planning and Writer source contexts.
- Mock Strategy and Writer intentionally selected/cited the omitted ID and attempted to claim a completed quality comparison. Guard removed that sentence, removed quality_comparison from covered_requests, moved it to unresolved_requests, removed the missing evidence ID and did not substitute the retained distractor row as evidence.
- Final answer_status=partial; guard.status=review_required. Diagnostics include unsupported_quality_claim_removed, evidence_id_not_found, and evidence_source_record_missing_after_compaction; incomplete required retrieval was also disclosed.
- All Answer/Planning/Writer outputs stayed within 17K/12K/12K caps and exact serialized-size telemetry remained correct.
- Cleanup restored fixture, mock analyses, Strategy and Writer from the clean T-478 baseline; candidate final version `4c6ee36a-e459-4eca-9380-6bac33fe0f8c`, inactive/unpublished, 10 nodes. T-479 verifier and Guard retained. Main unchanged.
- Backups: `backups/bale_crm_2_t479_pre_execution_2026-11-01.json`; `backups/bale_crm_2_t479_pass_3618_pre_cleanup_2026-11-01.json`.

Current accepted suite: **29 groups / 240 assertions PASS_SCOPED**. Next T-480.

---

## T-478 — independent multi-domain ledger preservation under simultaneous degradation (PASS_SCOPED; 2026-11-01)

- Candidate Execution **3600**, **13/13 PASS**. Product and Service were both requested and required; each had independent bulky source arrays.
- Answer compaction retained Product source/included/omitted **12/1/11** and Service **8/1/7**. Both domain ledgers independently became partial/truncated; overall retrieval partial and required_retrieval_complete=false.
- Planning and Writer preserved the two source totals, included counts, omissions and record IDs independently. No domain's omitted count or record ID was assigned to the other domain.
- The exact selected Product ID and comparative field survived; the Service row's identity survived without being used as Product evidence. Global rules and both requested domain schemas remained; unrequested Workspace was excluded.
- Guard returned partial/review_required and independently reported Product and Service incomplete retrieval. All stages remained within hard caps and exact-size telemetry passed.
- Initial Execution 3599 is excluded: the first combined fixture exceeded the hard Answer cap before verifier. Reduced only the filler field length so both domains still degraded while the final context fit; accepted run 3600.
- Cleanup read-back candidate 37fbf683-a1a2-4f2d-96b4-23c2637df19d, inactive, 10 nodes; clean T-474 fixture restored. Main unchanged.

Current suite: **28 groups / 227 assertions PASS_SCOPED**. Next T-479.

---

## T-477 — required-vs-optional domain degradation (PASS_SCOPED; 2026-11-01)

- Candidate Execution **3598**, **12/12 PASS**. Initial Execution 3597 (8/12) is excluded because the first fixture retained the old 12-row Product stress set; corrected fixture used exactly one required Product row and eight bulky optional Service records.
- The budget reducer preserved Product source/included/omitted as **1/1/0**, success and complete, through Answer, Planning and Writer.
- Optional Service was reduced **8/1/7**, status partial/truncated, required=false, consistently through all three stages.
- Overall retrieval status became partial, but required_retrieval_complete remained true. Guard passed; final answer/evidence retained the source-backed Product comparison only and no Service distractor leaked into the claim.
- Workspace/unrequested schema branch remained excluded; global rules and both requested Product/Service definitions survived. All context caps and exact serialized-size telemetry passed.
- Cleanup restored the clean baseline fixture and mock node. Candidate final version `402bc7de-a315-412a-a831-feb738c2023a`, inactive/unpublished, 10 nodes; main unchanged.

Accepted suite now: **27 groups / 214 assertions PASS_SCOPED**. Next: T-478 multi-domain ledger integrity.

---

## T-476 — exact serialized-character cap boundary and telemetry integrity (PASS_SCOPED; 2026-11-01)

The exact boundary was calibrated using a protected synthetic request message, without external I/O.

| Scenario | Execution | Outcome |
|---|---:|---|
| Below cap | **3587** | **14/14 PASS**; Answer 16,246 chars, Planning 8,101, Writer 8,101 |
| Exact cap | **3588** | **14/14 PASS**; Answer exactly **17,000/17,000**; Planning 8,855, Writer 8,855 |
| First over cap | **3590** | Expected n8n error; **1/1 inspection assertion PASS**. A 17,001-character final Answer Context failed at Build Answer Context; no downstream mock node ran. |

A real defect was found and fixed across all three context projections: context_budget.serialized_chars had been calculated before its own numeric field reached its final digit width, under-reporting final JSON size by four characters. Each helper now assigns the measured size twice, computes finalSerializedChars, verifies the reported field equals JSON.stringify(out).length, and applies the hard limit after diagnostics. Verified both below cap and exactly at cap in Answer/Planning/Writer, and the first over-cap Answer output fails closed.

Calibration executions 3584–3586 are excluded. Accepted suite now: **26 groups / 202 assertions PASS_SCOPED** (prior 25/187 plus 15 T-476 assertions). Final cleanup restored the exact T-474 synthetic fixture; candidate read-back 5181217e-3140-4ddc-86a9-5dedda492de1, inactive/unpublished, 10 nodes. Main remains unchanged at 324105a6-55fb-40f4-a1ae-913474dedbbb, inactive/unpublished, 70 nodes.

Backup snapshots:
- backups/bale_crm_2_t476_pre_cap_boundary_2026-11-01.json
- backups/bale_crm_2_t476_final_candidate_pre_cleanup_2026-11-01.json

Next: T-477 required-vs-optional domain trimming.

---

## T-474 and T-475 — accepted n8n executions (2026-11-01)

The earlier offline preflight sections below are historical and are superseded by the live candidate executions documented here.

| Test | Execution | Accepted evidence |
|---|---:|---|
| T-474 | **3579** | **10/10 PASS**. Answer/Planning/Writer each reconciled source total/included/omitted as 12/1/11. Final serialized outputs 12,731 / 4,586 / 4,586 chars. Required retrieval stayed partial; Guard downgraded to partial / review_required and disclosed incomplete retrieval. |
| T-475 | **3580** | **6/6 PASS** as an intentional negative control. n8n execution status error is expected: protected input failed closed at 35,939 chars versus the 17,000 Answer cap at Build Answer Context; no downstream mock Agent/Planning/Writer/Guard executed. |

T-474 Execution 3578 (7/8) is excluded and superseded by 3579. The verifier initially expected guard.status=passed, but the Guard's review_required state was correct; a second real issue was fixed in Planning: source_record_count must preserve the pre-compaction total (12), not be recomputed from the retained row count (1). The final run validates both source-ledger continuity and honest Guard disclosure.

After T-475, the oversized fixture was restored exactly to the T-474 baseline and read back in candidate version 1d25fac7-9c3e-4487-b698-17fdbdc03b9c (inactive, 10 nodes). Main bale_crm 2 remains unchanged at 324105a6-55fb-40f4-a1ae-913474dedbbb, inactive/unpublished, 70 nodes.

The suite now contains **25 groups / 187 assertions PASS_SCOPED** (23/171 prior + T-474 10/10 + T-475 6/6 expected-failure negative control). Execution 3580's expected error is counted as a passed fail-closed negative control, not as a failed workflow test.

---

# T-473 — deterministic global context budget and safe degradation (2026-11-01)

**Scope:** isolated, inactive Manual Trigger + Code-only candidate `JLpDY9SJyhTOibIa`; no provider, Sheets, CRM, Qdrant, HTTP, parent caller or sender I/O.

## Implementation candidate

A candidate-only `applyContextBudget` stage was added at the end of each of the three projections:

- `Build Answer Context`: hard serialized JSON cap 17,000 characters.
- `Build Response Planning Context`: hard cap 12,000 characters.
- `Build Response Writer Context`: hard cap 12,000 characters.

Each output reports `response-context-budget/1.0.0`, cap, reserve, actual serialized size, pre-diagnostic size, compaction flag, omission count and bounded omission paths. A 1,000-character reserve is held inside each stage's hard cap. If a protected request/retrieval/evidence structure cannot be made to fit safely, the Code node throws before the downstream Agent rather than silently exceeding the limit.

The deterministic compactor caps oversized optional objects/arrays and descriptive strings, retains protected request/retrieval/source/evidence structures, and removes optional customer/business context branches only after key caps. The Answer Context also applies requested-domain filtering to `domain_catalog`, `data_dictionary`, and `field_semantics`, retaining global schema/rules and the requested domain while excluding unrequested domains.

Backups:
- `backups/bale_crm_2_d6_budget_pre_T473_candidate_2026-11-01.json`
- `backups/bale_crm_2_d6_budget_post_patch_pre_T473_stress_2026-11-01.json`

## Test evidence

| Execution | Result | Treatment |
|---:|---|---|
| 3569 | Code parse error, `Illegal return statement` from first wrapper draft | Excluded; repaired before execution 3570 |
| 3570 | T-464 positive Guard control, 5/5 | Accepted as non-regression only; not a new test group |
| 3571 | First oversized stress fixture exceeded Answer Context budget and failed closed at 137,657 chars | Initial stress-policy defect; not accepted |
| 3574 | T-473 stress run, 11/11 | Preliminary pass before final reserve/size telemetry refinement |
| 3576 | **T-473 PASS, 11/11** | Accepted final run after size telemetry and reserve refinement |

Execution 3576 produced:
- Answer Context: **15,184 chars / 17,000 cap**.
- Planning Context: **7,839 chars / 12,000 cap**.
- Writer Context: **7,828 chars / 12,000 cap**.
- Answer projection compacted a 121-key profile, 101-key preference map, 101-key state map and 120-key business/customer metadata maps with nested stress values. It reported **507 omitted keys/branches**.
- Preserved exact current request, Product domain/task, Product ID `SYNTH-T464-P1`, exact `comparative_recommendation` source field, global rules and requested Product definition, confirmed vehicle fact, explicit professional tone and latest five paired turns.
- Removed unrequested Service/workspace schema branches.
- Final Guard retained the source-backed comparison, `answer_status=complete`, Guard passed.
- No live provider or external I/O.

Accepted deterministic suite: **23 groups / 171 assertions PASS_SCOPED**. T-473 is one unique group; executions 3570 and 3574 are non-regression/preliminary runs and do not add groups.


## T-474/T-475 offline preflight — not accepted n8n executions

A pure-JavaScript preflight using the saved candidate helper exposed a defect in the first record-degrade implementation: `markDomain` updated the original input object instead of the compacted output clone. As a result, the retained rows could be reduced while retrieval metadata still appeared complete. This is a real contract defect; do not mark T-474 passed.

The corrected helper was then exercised in an offline JavaScript simulation (not n8n):
- A 12-row Product context compacted to 3 rows.
- `result_count=12`, `included_count=3`, `omitted_count=9`, `truncated=true`, domain status `partial`, overall retrieval status `partial`, and `required_retrieval_complete=false` were consistent.
- A 25,000-character protected current message failed closed at 25,364 serialized characters against a 17,000-character Answer Context cap.

This is only a local logic/preflight result. No T-474/T-475 n8n execution or candidate read-back was completed. The live candidate was being staged when n8n connection failures/timeout occurred; its current version and whether the attempted fixture/verifier update landed remain **UNKNOWN**. First recover by read-only live workflow inspection, then apply the corrected `markDomain` implementation to the candidate if absent. Do not execute or mutate main until candidate state is reconciled.

## T-474/T-475 offline logic preflight (NOT ACCEPTED as n8n tests; 2026-11-01)

- The live candidate was read at version `3e939650-972a-4aa6-87a4-f28c9583a9db`, inactive/unpublished, 10 nodes. Its T-474 fixture (`source_extra_` distractor fields) and T-474 verifier were present. At that read-back, the helper still referenced the original `root` input in `markDomain`. Exact targeted snapshot: `backups/bale_crm_2_t474_current_candidate_pre_ledger_fix_2026-11-01.json`.
- A subsequent backup + candidate patch attempt returned an n8n connection error after the backup was created. The current live candidate state after that ambiguous request is UNKNOWN; do not assume patch landed. Re-read before any mutation or execution.
- Corrected offline simulation changed `markDomain` to update the compacted output clone (`out`) consistently. Answer Context degraded 12 Product records to 3: result_count=12, included_count=3, omitted_count=9, truncated=true, domain/overall status=partial and required_retrieval_complete=false.
- The same offline simulation on Planning and Writer source_data contexts degraded 12 records to 1: source_record_count=12, record_count=1, omitted_count=11, domain status partial, overall retrieval partial, required_retrieval_complete=false.
- T-475 offline negative control: a 25,000-character protected current message failed closed before output at 29,756 serialized characters against a 12,000-character Planning Context cap. This is local JavaScript logic evidence, not an n8n execution.
- **No T-474/T-475 accepted n8n execution IDs exist.** Do not add these offline checks to the accepted test count. Main workflow was not touched.

## Remaining limitations / next actions

- T-473 proves deterministic character-budget compaction, not an exact provider-token limit. Character counts are not tokenizer counts.
- The record-array degrade branch and retrieval-count/partial-status reconciliation still require T-474.
- T-475 must prove that a protected request/source object that cannot fit fails closed before any Agent node.
- n8n connection became intermittently unavailable during attempted T-474 setup. The attempted update may or may not have completed; **do not retry the write or execute until a fresh workflow read establishes exact version and fixture state**. The last known fully read-back candidate version before that ambiguous call was `cc4d81dd-174f-44a5-9e5e-f71320ca959a`; this is not a current-state claim.
- Main `bale_crm 2` was not modified, executed or published for T-473. Last read-back remains `324105a6-55fb-40f4-a1ae-913474dedbbb`, inactive/unpublished, 70 nodes. The D6 helper has not yet been integrated into main.
