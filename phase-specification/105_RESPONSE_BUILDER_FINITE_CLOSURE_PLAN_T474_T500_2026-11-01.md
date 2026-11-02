## FINAL PLAN RECONCILIATION — T-500 PASS_SCOPED / deterministic scope frozen (2026-11-02)

- **T-495 complete:** seven regression cases / 119 of 119 assertions passed. No new accepted count.
- **T-496/T-497 complete:** three D6 Context nodes integrated, static main read-back exact, 70 nodes, unchanged graph/settings, main inactive/unpublished.
- **T-498 complete:** exact fixed-point serialized-size telemetry correction in Answer/Planning/Writer Context; eight unique mirror scenarios 149/149 pass.
- **T-499 complete:** exact candidate Guard integrated to main after backup; all four Context/Guard nodes match clean candidate; only Response Guard changed relative to pre-T499 main snapshot; Guard remains terminal/disconnected.
- **T-500 pass:** final synthetic execution 3802, 39/39, plus static main read-back. Post-parity regressions 3805 partial required Service, 18/18, and 3806 retrieval error vs no-match, 17/17, also passed. No main execution or external I/O.
- Final main: 65ad1952-07cc-4bc5-8c46-d093f8be3237, 70 nodes, inactive/unpublished. Final candidate: a2b7cd37-f0b7-4fc0-8a80-f7da00413ad1, 10 nodes, inactive/unpublished. Final snapshots reside in backups/bale_crm_2_t500_final_main_2026-11-02.json and backups/bale_crm_2_t500_final_clean_candidate_2026-11-02.json.
- The accepted deterministic baseline remains **44 groups / 542 assertions through T-494**. Rerun and final-conformance executions are deliberately excluded from accepted-count inflation.
- **Decision:** deterministic Response Builder scope is complete and frozen. This is not production release approval: live provider/native Agent behavior, semantic relevance, caller/transport, tenant isolation/successful delivery persistence and R-278 additional-domain schema remain independent gates. No activation, publication, main execution, send/receive flow, CRM write, booking/action, extraction or Phase 2.

The next step is to wait for the owner's separate instructions for the data-extraction/customer-state component. Do not open another synthetic test sequence or start that component without the owner’s scope.

---

## Authoritative plan reconciliation — 2026-11-02 (T-499 complete; T-500 HOLD)

- **T-495 COMPLETE:** seven pre-integration regression cases, 119/119 PASS; regression reruns do not increment accepted suite totals (44 groups / 542 assertions).
- **T-496 COMPLETE, scoped:** three D6 Context nodes integrated to main; only those nodes differ from pre-integration snapshot.
- **T-497 COMPLETE:** static read-back confirms 70 nodes, unchanged connections/names/all other nodes, inactive/unpublished.
- **T-498 COMPLETE, scoped:** ten unique post-fix mirror scenarios, **187/187 PASS**: 3781 T-488 (20/20), 3782 T-486 (21/21), 3783 T-487 (16/16), 3784 T-493 (24/24), 3785 mixed Product/Service/history (21/21), 3787 partial Service (18/18), 3789 retrieval error (17/17), 3791 unselected comparison negative (18/18), 3793 approved ask-now (16/16), 3795 deferred-only CRM (16/16). Duplicate confirmations are not double-counted.
- Current main **089514b7-43e2-47aa-b733-9556ce3d9303**, 70 nodes, inactive/unpublished. Current candidate **9b631af4-df2c-41da-9648-2d4b8bcac4b2**, 10 nodes, inactive/unpublished. Three Context parameter sets match exactly and use iterative serialized-telemetry convergence.
- **T-499 COMPLETE:** accepted counts reconciled; unique accepted suite remains 44 groups / 542 assertions through T-494. T-495/T-498 are rerun evidence, not additions.
- **T-500 final synthetic check EXECUTED:** Execution 3801, 21/21, and static main read-back pass for the narrow integrated D6 Context scope. **Overall T-500 closure is HOLD/BLOCKED**, not a release sign-off.
- **Open blocker:** main Guard remains 91,638 chars, lacks candidate T-493/T-495 fixes (103,600 chars) and has no outgoing edge. These fixes cover open-complaint safety, partial required Service, CRM-approved ambiguous Product clarification and unapproved deferred-question suppression. T-496 expressly excluded Guard/routing. Do not silently widen integration.
- Independent live/runtime gates D1/D2/D3–D5/D7/D8 and F6/R-276 remain partial; R-278 blocked. Booking/action unauthorized. No activation, publication, main execution, live provider, external I/O or CRM write. No extraction or Phase 2.
- Finite horizon reached. Stop further synthetic IDs; any Guard source/routing parity work requires explicit scope direction and its own pre-change snapshot/regression.


---

## Progress checkpoint — T-494 complete (2026-11-02)

- Accepted suite: **44 groups / 542 assertions PASS_SCOPED**.
- T-494 Execution **3746**, **39/39 PASS**. Execution 3745 (37/39) exposed missing purchase-history projection from Planning and Writer Context; corrected and rerun.
- Planning Context and Writer Context now carry `purchase_history` and `service_history` separately under customer context. Current Product and Service remain distinct in source_data. Exact Purchase_ID and CRM_Final provenance survived Answer → Planning → Writer.
- Guard removed adversarial cross-domain evidence IDs from Product/Service while retaining exact Product Name/Price/Inventory and Service Name/Availability/Duration evidence. Final answer correctly separated current 5W30 catalogue data from historical 10W40 purchase dated 2026-08-17.
- Context sizes: Answer 6,703; Planning 9,820; Writer 9,721. Exact telemetry and caps passed. Expected final state partial/review_required after cross-domain evidence suppression.
- Candidate cleanup: **0fac2736-3e2c-4a93-8d15-4aed202e81ef**, inactive/unpublished, 10 nodes; fixture/mocks/Strategy/Writer restored to T-492 clean baseline; T-494 verifier and history projection fixes retained. Main **324105a6-55fb-40f4-a1ae-913474dedbbb**, inactive/unpublished, unchanged.
- Next: T-495 full pre-integration deterministic regression bundle. T-500 remains illustrative; stop earlier when acceptance is complete.

---

## Progress checkpoint — T-493 complete (2026-11-02)

- Accepted suite: **43 groups / 503 assertions PASS_SCOPED**.
- T-493 Execution **3741**, **24/24 PASS**. Greeting-only input plus open complaint was attacked with fabricated CRM follow-up, unsupported complaint status/ETA and an upsell. Writer Context suppressed current/deferred questions, set sales_intensity=none and disabled offer_help. Guard returned only «سلام، در خدمتم.», cleared evidence/coverage/CRM resolution updates and reported suppression diagnostics.
- Executions 3738 and 3740 are excluded diagnostic attempts. Candidate cleanup: **fadfb1f8-838c-4a75-bc93-0a05c1df173f**, inactive/unpublished, 10 nodes; fixture/mock/strategy/writer restored to T-492 baseline; T-493 verifier and safety fixes retained. Main remains **324105a6-55fb-40f4-a1ae-913474dedbbb**, inactive/unpublished, unchanged, no main run.
- Current MCP tool names for execution history/output are `get_workflow_execution`, `search_workflow_executions` and `prepare_workflow_pin_data`; earlier aliases were stale and caused the apparent tool outage.
- Next: T-494 mixed Product + Service + purchase-history integration regression. T-500 remains illustrative only; stop earlier when deterministic acceptance is complete.

---

## Progress checkpoint — T-492 complete (2026-11-01)

- Current accepted suite: **42 groups / 479 assertions PASS_SCOPED**.
- T-492-A Execution **3727**, 15/15 PASS: CRM authorized only the Product-selection ask_now while budget remained deferred. Writer deliberately overclaimed prices/stock for both ambiguous candidates and promoted budget; Guard returned exactly the approved question and suppressed candidate facts/evidence.
- T-492-B Execution **3728**, 14/14 PASS: CRM ask_now=null while budget remained deferred; Strategy/Writer attempted to ask budget anyway. Writer Context did not approve it; Guard removed it, did not mark clarification_required, did not add budget to unresolved, kept Product selection unresolved and returned partial/review_required.
- Both outputs stayed within context caps with exact serialized telemetry. Cleanup read-back candidate 49850f38-f363-4a46-a162-5aa36ab88ce1, inactive/unpublished, 10 nodes; Fixture/Mock/Strategy/Writer restored to baseline; verifier retained. Main untouched.
- Next: T-493 greeting and open-complaint safety regression. T-500 remains an illustrative horizon only; stop sooner if deterministic acceptance completes.

---

## Progress checkpoint — T-491 complete (2026-11-01)

- Current accepted suite: **41 groups / 450 assertions PASS_SCOPED**.
- T-491 Execution **3726**, 16/16 PASS. Product budget compaction retained 3/12 rows, including a selected row and an unselected row with a misleading comparison field. Strategy selected only the valid Product row; Writer cited Name on it and the comparison field on the unselected row.
- Guard rejected the unselected evidence and uncited same-row comparative claim, removed the comparative sentence and coverage, moved quality_comparison to unresolved, retained harmless Product-name text and valid Name evidence, and returned partial/review_required.
- Execution 3725 (15/16) excluded because its verifier incorrectly expected the unselected row to be physically absent from Answer Context. Corrected test validates selection/evidence authorization rather than requiring removal from context.
- Cleanup read-back candidate e7fc3d55-0a0b-4e8c-89ef-13b2c2a83fa8, inactive, 10 nodes; clean Fixture/Mock/Strategy/Writer restored; T-491 verifier retained; main unchanged.
- Next: T-492 clarification and CRM ask-now authorization regression. T-500 remains an illustrative horizon; stop earlier once deterministic acceptance is complete.

---

## Progress checkpoint — T-490 complete (2026-11-01)

- Current accepted suite: **40 groups / 434 assertions PASS_SCOPED**.
- T-490 accepted Execution **3720**, 17/17. Answer compacted 8 optional paths; Planning compacted 5; Writer Context did not compact because no removal was needed and the required content fit. Exact telemetry matched final serialized JSON sizes.
- Product source ledger remained complete 1/1/0. Exact Product ID, comparative_recommendation and source provenance survived all contexts; Strategy/Writer retained the allowed comparison; Guard returned complete/passed with same-row evidence and no unresolved request.
- Execution 3719 (16/17) excluded because the initial test wrongly expected Writer Context to compact when it fit. Corrected the assertion; no production logic was changed for this expectation.
- Candidate cleanup read-back c11f0cbd-2f37-4f3e-9f51-7b5bb1e33060, inactive/unpublished, 10 nodes. Fixture/Mock/Strategy/Writer restored to clean T-486 baseline; T-490 verifier retained. Main remains unchanged/inactive.
- Next: T-491 comparative-claim negative control after compaction. T-500 remains an illustrative horizon; stop earlier once acceptance criteria are complete.

---

## Progress checkpoint — T-489 complete (2026-11-01)

- Current accepted suite: **39 groups / 417 assertions PASS_SCOPED**.
- T-489 Execution 3711: 17/17 PASS. Required Service 1/0/1 partial; Product 1/1/0 complete. Guard removed Writer's unsupported positive Service availability claim, preserved Product evidence, reconciled covered/unresolved, returned partial/review_required and disclosed incomplete Service retrieval.
- Execution 3710 (16/17) excluded only due missing test_only fixture marker, corrected before 3711.
- Candidate cleanup read-back 1dffdc13-ccd3-41f4-90ba-57cd1f98ee4a, inactive, 10 nodes; main unchanged.
- Next: T-490 Guard positive control after safe compaction. T-500 remains illustrative only.

---

## Progress checkpoint — T-488 complete (2026-11-01)

- Current accepted suite: **38 groups / 400 assertions PASS_SCOPED**.
- T-488 accepted Execution 3709, 20/20. Writer Context TDZ fixed; Guard now trusts only Writer Context's approved ask_now, preventing a suppressed booking question from being reintroduced. Product provenance retained; missing Service remains partial/unresolved; final Guard partial/review_required.
- Executions 3707 (TDZ error) and 3708 (final output contained reintroduced booking question) excluded.
- Candidate cleanup read-back e545a2d7-e58f-478e-80de-b1f35533c96f, inactive, 10 nodes; temporary fixture/Mock/Strategy/Writer Agent restored; Writer Context/Guard fixes retained. Main untouched.
- Next: T-489 Guard handling of partial/degraded required retrieval. T-500 remains an illustrative horizon only.

---

## Progress checkpoint — T-487 complete (2026-11-01)

- Current accepted suite: **37 groups / 380 assertions PASS_SCOPED**.
- T-486 Execution 3695: 21/21 PASS. Exact selected Product provenance, schema/global rules, high-value customer facts/preferences and latest five paired turns survived Answer/Planning/Writer; Guard passed.
- T-487 Execution 3702: 16/16 PASS. Unrequested Service/CRM data and adversarial Service agent output were gated from Planning while Product-only source/coverage/global schema reached Strategy; Writer/Guard kept exact Product evidence.
- T-487 excluded attempts: 3699 (test-patch temporal-dead-zone), 3700 (fixture Product source count mismatch), 3701 (two verifier expectation errors). Only 3702 is accepted.
- Candidate cleanup read-back 39bbf138-3a5a-4073-9388-7bebbca4c3e7, inactive/unpublished, 10 nodes; clean fixture/mocks restored, Planning gate and T-487 verifier retained. Main unchanged, inactive, 70 nodes.
- Next: T-488 Writer Context integrated regression. T-500 remains an illustrative horizon only; stop earlier when acceptance completes.

---

## Progress checkpoint — T-485 complete (2026-11-01)

- Current accepted suite: **35 groups / 343 assertions PASS_SCOPED**.
- T-485 Execution 3690: **27/27 PASS**. Earlier 3688 exposed the old static reserve failing closed before diagnostics fit; 3689 was excluded because the pressure token did not reach Planning/Writer. The accepted rerun injected pressure in all stages.
- Dynamic full-report size preflight now runs before each branch/record reduction in Answer/Planning/Writer. It estimates the normalized diagnostics plus unit totals; final serialized_chars is checked again against exact JSON size.
- Exact final sizes: Answer 11,053/17,000; Planning 10,469/12,000; Writer 10,485/12,000; each includes 12 text truncations, metadata key and branch omissions, full reason/count-unit diagnostics.
- Cleanup candidate b198334b-a64e-438e-8f3c-bb651e747e31, inactive, 10 nodes, clean fixture and no temporary injections; main unchanged.
- Next T-486 Answer Context integrated regression. T-500 remains illustrative only; stop sooner once deterministic acceptance is complete.

---

## Progress checkpoint — T-484 complete (2026-11-01)

- Current accepted suite: **34 groups / 316 assertions PASS_SCOPED**.
- T-484 Execution 3687: **14/14 PASS**. Preliminary Execution 3686 (13/14) excluded after fixing test_only fixture-marker ordering.
- All three context nodes now carry path/reason/count/count_unit diagnostics, normalized unique omission_count, per-unit omitted_by_unit, and no 24-entry diagnostics truncation.
- Fixed mirrored record double counting: knowledge and source_data each logged path-specific 12→1 removals (11 each), but logical record omissions and all domain ledgers equal 11 (not 22).
- Exact output sizes: Answer 9,435; Planning 7,660; Writer 7,660. Telemetry exact; caps respected.
- Cleanup read-back candidate 2d0ef436-7f7b-484e-819c-1253a65860cf, inactive, 10 nodes, clean fixture restored, T-484 mirror injection removed; main unchanged.
- Next: T-485 post-diagnostic serialized-size accounting. T-500 remains illustrative only; stop earlier when criteria are met.

---

## Progress checkpoint — T-482 complete (2026-11-01)

- Accepted suite: **32 groups / 286 assertions PASS_SCOPED**.
- T-482 Execution 3651, 15/15 PASS; all 23 requested Product fields, 16 global rules and semantics survived Answer/Planning/Writer; unrequested Service/Workspace removed; Guard passed on selected Product comparison.
- Exact sizes: Answer 14,080, Planning 11,948, Writer 9,275; exact telemetry confirmed.
- Cleanup read-back candidate 7daf91ae-afe1-42d2-8074-f3d2894c14e6, inactive, 10 nodes; main unchanged.
- Next T-483: high-value customer facts and recent-turn preservation. T-500 is illustrative only; stop earlier when acceptance is complete.

---

## Progress checkpoint — T-481 complete (2026-11-01)

- Current accepted suite: **31 groups / 271 assertions PASS_SCOPED**.
- T-481 Execution 3634, 16/16 PASS. Selected Product ID and exact row provenance survived all three contexts after 12→1 record compaction. Same-name conflicting distractor was removed by Guard; final evidence kept only selected row/field and answer kept the supported claim.
- Initial 3632 (14/16) excluded because it grouped selected/distractor IDs inside one evidence object; separate entries tested Guard's selective removal correctly.
- Candidate cleanup read-back 942c34b7-3a57-411e-9427-80e07adda666, inactive, 10 nodes; main unchanged.
- Next T-482: global schema/rules preservation under compaction. T-500 remains illustrative only.

---

## Progress checkpoint — T-480 complete (2026-11-01)

- Current accepted suite: **30 groups / 255 assertions PASS_SCOPED**.
- T-480 Execution 3624, 15/15 PASS. Required Product QDRANT_TIMEOUT identity/provenance/retry metadata survived Answer/Planning/Writer under 509 optional key/branch omissions; optional Service remained separately successful.
- Fixed real projection omissions in Answer and Planning for domain/search errors and top-level issue metadata. Guard kept the product request unresolved and distinguished error from no-match.
- Candidate cleanup read-back 1f7e0a4a-1f6f-41f3-b17f-80bc0da15986, inactive, 10 nodes; main unchanged.
- Next T-481 evidence identity/provenance survival. T-500 remains an illustrative planning horizon only.

---

## Progress checkpoint — T-479 complete (2026-11-01)

- Current accepted suite: **29 groups / 240 assertions PASS_SCOPED**.
- T-479 Execution 3618, 13/13 PASS. Guard suppressed the comparison claim based on omitted selected ID T479-OMITTED-P12, withdrew coverage, moved quality_comparison to unresolved, removed missing evidence and returned partial / review_required. No evidence was fabricated from the retained distractor.
- Initial 3614 (12/13) excluded for test-only marker fixture setup; corrected and accepted rerun completed.
- Candidate cleanup read-back 4c6ee36a-e459-4eca-9380-6bac33fe0f8c, inactive, 10 nodes; test fixture/mocks restored; main unchanged.
- Next: T-480 retrieval-error preservation under budget pressure. T-500 remains illustrative only.

---

## Progress checkpoint — T-478 complete (2026-11-01)

- Current accepted suite: **28 groups / 227 assertions PASS_SCOPED**.
- T-478 Execution 3600: 13/13 PASS. Product and Service both required; separate 12/1/11 and 8/1/7 ledgers preserved in Answer/Planning/Writer. Required retrieval partial; Guard review_required.
- Initial Execution 3599 excluded because the initial combined fixture exceeded the hard cap before verifier. Cleanup read-back candidate 37fbf683-a1a2-4f2d-96b4-23c2637df19d, inactive, 10 nodes; main untouched.
- Next T-479: Guard coverage reconciliation with deliberately omitted required evidence. T-500 remains an illustrative horizon only; stop earlier if acceptance completes.

---

## Progress checkpoint — T-477 complete (2026-11-01)

- Current accepted suite: **27 groups / 214 assertions PASS_SCOPED**.
- T-477 Execution 3598: 12/12 PASS. Product required remained complete 1/1/0; optional Service degraded 8/1/7 independently; required_retrieval_complete stayed true; Guard passed with Product-only final evidence.
- Initial Execution 3597 (8/12) excluded due the prior 12-row Product fixture persisting into the first attempt.
- Candidate cleanup read-back 402bc7de-a315-412a-a831-feb738c2023a, inactive, 10 nodes; main unchanged.
- Next: T-478 multi-domain ledger integrity. The T-500 horizon remains illustrative; stop sooner when acceptance is met.

---

## Progress checkpoint — T-476 complete (2026-11-01)

- Current accepted suite: **26 groups / 202 assertions PASS_SCOPED**.
- T-476 below-cap Execution 3587: 14/14; exact-cap Execution 3588: 14/14 with Answer exactly 17,000 characters; first-over-cap Execution 3590: 1/1 expected-failure inspection. Calibration runs 3584–3586 excluded.
- Fixed exact serialized-size telemetry in all three context nodes; reported count now matches final JSON size including diagnostics. First over-cap protected input fails at Answer before any downstream mock node.
- Candidate fixture cleanup read back at version 5181217e-3140-4ddc-86a9-5dedda492de1, inactive/unpublished, 10 nodes. Main remains unchanged and inactive.
- Next: T-477 required-vs-optional domain trimming. T-500 remains an illustrative horizon only; stop earlier when criteria are met.

---

# Response Builder — finite closure plan T-474 through T-500

## Progress checkpoint — T-474 and T-475 complete (2026-11-01)

- Accepted suite: **25 groups / 187 assertions PASS_SCOPED**.
- T-474 Execution 3579, 10/10 PASS; T-475 Execution 3580, 6/6 PASS as an intentional expected-failure negative control. Preliminary T-474 Execution 3578 is excluded.
- n8n access recovered for generic tag listing and live reads of both candidate and main. Candidate cleanup read-back: 1d25fac7-9c3e-4487-b698-17fdbdc03b9c, inactive/unpublished, 10 nodes. Main remains 324105a6-55fb-40f4-a1ae-913474dedbbb, inactive, 70 nodes, untouched.
- Next is T-476 exact cap-boundary control. T-500 remains illustrative only; stop earlier when acceptance criteria are met.

---

**Plan date:** 2026-11-01  
**Planning horizon:** T-500 is an illustrative upper planning horizon, not a mandatory test count or promise that 27 groups will all be needed.  
**Scope:** Complete the deterministic Response Builder / پاسخگو work only. No extraction, Customer_State persistence, CRM data writes, Product Indexer, or Phase 2.

## 1. Fixed endpoint and stop rule

At this plan's creation, the accepted suite was 23/171 through T-473. T-474 and T-475 have since been accepted; the current suite is **25 groups / 187 assertions PASS_SCOPED**. This plan maps a bounded, provisional route from **T-474 through approximately T-500** (27 possible numbered groups). Stop earlier as soon as the predefined acceptance criteria are satisfied. T-500 is a review/closure checkpoint, not a requirement to invent or execute every numbered group.

- Do not append exploratory tests just because a new idea occurs. At the T-500 planning checkpoint, reconcile remaining evidence and blockers; any genuinely necessary additional work must be explicitly justified and agreed with the owner rather than silently extending the series.
- A failing test is a defect in its existing test group, not permission to extend the series. Fix the defect, rerun that same group, and count only its final accepted result once.
- If a genuinely new scope requirement is discovered, record it as an external change request and stop; do not silently add tests beyond T-500.
- Any rerun of a previously accepted group is a non-regression, not a new accepted group or extra count.
- Each group has a defined pass condition before execution. Do not relax assertions to force a pass.

## 2. Safe execution constraints

- All executable tests use the isolated candidate `JLpDY9SJyhTOibIa`, Manual Trigger plus Code-only synthetic fixtures, and mocked structured agent outputs.
- Never execute the production/main workflow `bale_crm 2` as a test harness; never publish or activate either workflow.
- Do not attempt live Groq/Agent execution or alternate routes around the host safety block observed at T-443.
- No real Telegram/Bale messages, Sheets, CRM, Qdrant, HTTP gateways, sender/transport, or customer writes.
- Before every mutation, read the live workflow version, take a GitHub snapshot, patch atomically, and read back exact changed code. After every execution, inspect the relevant execution data and verifier. After any ambiguous timeout, read-only recovery first; never replay a possibly applied write or execution.
- Main workflow remains inactive and unpublished. Do not connect Guard to a sender.

## 3. Fixed test register

| ID | Planned test | Required pass condition |
|---|---|---|
| **T-474** | Record-array degradation and ledger reconciliation across Answer, Planning and Writer contexts | After record trimming, source result count, actual included count, omitted count, truncation flags and per-domain/overall partial status agree with the emitted output. Required retrieval cannot remain complete after evidence rows are dropped. |
| **T-475** | Protected-content overflow hard fail | A protected request/source structure that cannot fit the hard cap raises a deterministic fail-closed error before any downstream mock Agent/Writer executes. No silent truncation of protected content. |
| **T-476** | Exact cap boundary controls | Below-cap payload passes; payload crossing the hard limit fails closed; diagnostics are included in measured serialized size. No cap arithmetic off-by-one. |
| **T-477** | Required vs optional domain trimming | Required-domain status and evidence are never mislabeled complete after trimming; optional/non-requested branches can be removed without contaminating requested-domain coverage. |
| **T-478** | Multi-domain ledger integrity | Product, Service, CRM/history and any other supported requested domains retain independent result/included/omitted counts and status; one domain's omissions do not alter another domain's ledger. |
| **T-479** | Empty and zero-record retrieval semantics | A genuine zero-record/no-match remains distinct from a source retrieval error and is not mislabeled as budget truncation. |
| **T-480** | Retrieval-error preservation under budget pressure | Source failure/timeout/error metadata survives compaction and is not rewritten as no-match or successful partial retrieval. |
| **T-481** | Evidence identity and provenance survival | The selected record ID, exact cited source field, provenance and source identity survive safe compaction, or the affected claim is marked unresolved. No cross-row evidence joins. |
| **T-482** | Global schema/rules preservation | Required global rules, schema version, data dictionary and field semantics survive while unrequested domain branches are filtered. |
| **T-483** | High-value customer context and recent-turn preservation | Confirmed vehicle/facts, explicit preferences, customer state and the defined recent paired-turn window remain available; optional older/noisy fields are compacted with diagnostics. |
| **T-484** | Omission-diagnostic integrity | Every intentional omission is auditable by path/reason/count; diagnostics do not claim rows were preserved when absent, and do not create duplicate omission counts across mirrored structures. |
| **T-485** | Final serialized-size accounting at all three stages | Answer, Planning and Writer caps are checked after all diagnostics/ledger fields are attached; emitted sizes remain within 17,000 / 12,000 / 12,000 characters respectively. |
| **T-486** | Answer Context integrated regression | Existing T-444/T-466 semantics still hold with D6 enabled: requested-domain scoping, essential request/facts, source provenance and bounded recent history are preserved. |
| **T-487** | Planning Context integrated regression | Strategy receives only requested-domain source material with accurate record/coverage ledgers and global rules; no unrelated domain noise or unsupported facts are introduced. |
| **T-488** | Writer Context integrated regression | Writer receives only authorized supported evidence, approved question/strategy context, correct partial flags and exact evidence identity; no omitted source is represented as available. |
| **T-489** | Guard handling of partial/degraded retrieval | Guard never marks an answer complete or a request covered solely from omitted/truncated required evidence. Appropriate unresolved/review state is retained. |
| **T-490** | Guard positive control after safe compaction | A selected source record and its exact explicit cited field that survive compaction continue to support the allowed answer. |
| **T-491** | Comparative-claim negative control after compaction | Unselected rows, unrelated quality fields, uncited same-row fields or distractors cannot support a comparative claim; coverage is synchronized after suppression. |
| **T-492** | Clarification and CRM ask-now authorization regression | Ambiguous product references suppress candidate prices/stock; only explicitly authorized ask-now questions can be asked. Deferred questions are not invented or promoted. |
| **T-493** | Greeting and open-complaint safety regression | **PASS_SCOPED — Execution 3741, 24/24.** Greeting-only canonicalized; no unsupported complaint status/ETA, CRM question, upsell or false coverage/evidence. |
| **T-494** | Mixed Product + Service + purchase-history integration regression | **PASS_SCOPED — Execution 3746, 39/39.** Purchase history passed through Planning/Writer separately; Product/Service/CRM evidence IDs remained segregated and Guard removed all cross-domain attempts. |
| **T-495** | Full pre-integration deterministic regression bundle | Final candidate context nodes and Guard pass the fixed critical regression bundle from T-444–T-494; previously accepted groups remain non-regressions and are not recounted as new groups. |
| **T-496** | Narrow D6 integration into main | After T-474–T-495 pass and after a pre-change snapshot, integrate only the exact tested Answer/Planning/Writer context code into main. No agent prompt, credentials, graph route, sender, Guard, or external-I/O changes. |
| **T-497** | Main workflow static safety/read-back audit | Exact changed node code matches the tested candidate; main remains inactive/unpublished; Guard remains terminal/disconnected; no extra nodes/edges or external I/O paths are introduced. |
| **T-498** | Post-integration isolated mirror regression | Mirror exact integrated context code in the isolated candidate and rerun the critical deterministic D6/Guard matrix; verify the same outputs and hard limits. Do not execute main. |
| **T-499** | Final acceptance matrix reconciliation | Every planned group T-474–T-498 is marked PASS/FAIL/BLOCKED with execution evidence; totals reconcile without counting reruns or offline simulations; all residual non-deterministic/release blockers are explicitly listed. |
| **T-500** | Final closure test and freeze | One final fixed synthetic end-to-end run plus a static main read-back passes the defined critical assertions; final code hashes, versions, backups, test counts and open external blockers are recorded. On pass, mark **Response Builder deterministic scope complete** and stop the sequence at T-500. |

## 4. What “complete at T-500” means

Passing T-500 closes the **deterministic Response Builder scope**: the requested-domain context preparation, safe character-budgeting/degradation, mocked strategy/writer composition, final Guard behavior and the tested main-code integration are frozen with reproducible evidence.

It does **not** automatically mean production release approval. Existing external gates remain separate unless independently evidenced:
- Live current-main Groq token/latency and native Agent retry behavior (D1/D2/D7/D8 remain partial; T-443 provider probe was blocked before an execution ID and must not be bypassed).
- Semantic relevance behavior of the actual current live model chain (D3–D5 partial).
- Native caller/transport, live tenant/customer identity isolation, Business Config uniqueness, successful-delivery persistence and real end-to-end runtime (F6/R-276 partial).
- R-278 additional-domain schema remains blocked until a real source is approved.
- No booking/action capability is authorized.
- No extraction/data-collection or Phase 2 work is included.

These known release blockers must be visible in the final T-500 report, not turned into an unlimited tail of new synthetic tests.

## 5. Latest checkpoint and next action

- Latest accepted deterministic suite: **44 groups / 542 assertions PASS_SCOPED** through T-494.
- Latest candidate cleanup: `JLpDY9SJyhTOibIa` version **0fac2736-3e2c-4a93-8d15-4aed202e81ef**, inactive/unpublished, 10 nodes; main `bale_crm 2` version **324105a6-55fb-40f4-a1ae-913474dedbbb**, inactive/unpublished, 70 nodes, unchanged.
- Current next test: **T-495 full pre-integration deterministic regression bundle** from T-444 through T-494 against the candidate. Reruns of accepted groups are non-regressions, not new groups/counts.
- Include D6 context, budgets, provenance/identity, requested-domain isolation, CRM ask-now gating, greeting/open-complaint safety, purchase history pass-through, and final Guard.
- Synthetic candidate only; mocked Agent outputs only. No main execution, live provider, external I/O, sender, CRM writes, Customer_State persistence, Product Indexer or Phase 2.
- If T-495 passes, consider only the narrow T-496 D6 integration. Main must remain inactive and unpublished; no activation or live execution authorization exists.
- T-500 remains an illustrative horizon; stop earlier if deterministic acceptance is complete.

## 6. Counting rule

Accepted baseline when this plan was created: 23/171; current accepted suite after T-474/T-475: **25 groups / 187 assertions PASS_SCOPED**. Planned additions are at most 27 unique groups (T-474…T-500); the final number of assertions will be the sum of the actual predeclared assertions in groups that pass. No expected total is fabricated in advance. Offline simulations, exploratory failures, setup/cleanup checks and reruns do not inflate the accepted count.
