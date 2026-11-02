## FINAL INTEGRATION/ACCEPTANCE DECISION — T-500 PASS_SCOPED (2026-11-02)

- T-495: 7/7 regression cases, 119/119 PASS; no count increase.
- T-496/T-497: three D6 Context nodes integrated; static read-back confirmed exact code, 70 nodes, unchanged graph/settings, inactive/unpublished main.
- T-498: fixed-point telemetry convergence correction retained in all three Context nodes; eight unique mirror scenarios passed 149/149.
- T-499: exact candidate Response Guard parameters integrated into main after a pre-change backup. Final static comparison verifies all four integration nodes (Answer Context, Planning Context, Writer Context, Response Guard) match the clean candidate; only Guard changed from the pre-T499 main snapshot; every other node, connection and setting is unchanged. Guard remains terminal/disconnected.
- T-500 final Execution **3802, 39/39 PASS** against the exact final Context + Guard combination. Two additional post-parity Guard checks passed: Execution 3805 partial required Service **18/18**; Execution 3806 retrieval error vs no-match **17/17**. All synthetic and mocked, no live provider or external I/O; exact telemetry in all three Contexts.
- Final main version **65ad1952-07cc-4bc5-8c46-d093f8be3237**, 70 nodes, inactive/unpublished. Final clean candidate version **a2b7cd37-f0b7-4fc0-8a80-f7da00413ad1**, 10 nodes, inactive/unpublished. Final snapshots: backups/bale_crm_2_t500_final_main_2026-11-02.json and backups/bale_crm_2_t500_final_clean_candidate_2026-11-02.json.
- Accepted historical deterministic count remains **44 groups / 542 assertions through T-494**; T-495/T-498/T-500 tests are regression/final confirmations and do not inflate it.
- **Deterministic Response Builder scope: COMPLETE / FROZEN.** Production release remains NOT APPROVED pending live/provider, semantic, caller/transport, tenant/persistence and R-278 gates. Main was not executed, activated or published. No sender/receiver, booking/action, CRM write, extraction or Phase 2 work.

---

## T-496/T-497/T-498/T-499/T-500 integration update — 2026-11-02

- T-495 pre-integration bundle: **7/7, 119/119 PASS** (regression-only; accepted total remains **44 groups / 542 assertions**).
- T-496 integrated only Build Answer Context, Build Response Planning Context, and Build Response Writer Context into main. T-497 confirmed exactly these three nodes changed; node count 70, names/connections and all other nodes unchanged; main remains inactive/unpublished.
- T-498 post-fix mirror suite: **10 unique scenarios / 187/187 PASS**.

| Scenario | Execution | Assertions | Result |
|---|---:|---:|---|
| T-488 retained-source / booking-question gate | 3781 | 20/20 | PASS |
| T-486 D6 compaction/provenance/recent-five positive | 3782 | 21/21 | PASS |
| T-487 requested-domain Planning gate | 3783 | 16/16 | PASS |
| T-493 greeting/open-complaint safety | 3784 | 24/24 | PASS |
| T-495 mixed Product/Service/history positive | 3785 | 21/21 | PASS |
| T-495 partial required Service | 3787 | 18/18 | PASS |
| T-495 unselected-row comparison negative | 3791 | 18/18 | PASS |
| T-495 retrieval error vs no-match | 3789 | 17/17 | PASS |
| T-495 approved CRM ask-now | 3793 | 16/16 | PASS |
| T-495 unapproved deferred CRM question | 3795 | 16/16 | PASS |
| **Total unique mirror assertions** |  | **187/187** | **PASS** |

- Duplicate confirmations 3786, 3794, 3796, 3798, 3799 and 3801 are not double-counted. 3779 and 3800 are diagnostics and excluded.
- T-499 count reconciliation complete; T-500 Execution 3801 passed 21/21 plus static main read-back for the narrow D6 Context scope.
- **OPEN BLOCKER — Guard parity:** main Guard (91,638 chars) lacks four candidate T-493/T-495 safety fixes, present in candidate Guard (103,600 chars). Main Guard receives input from Response Writer Agent but has no outgoing connection. Guard/routing was expressly excluded from T-496; do not claim full Response Builder closure or release readiness.
- Main **089514b7-43e2-47aa-b733-9556ce3d9303**, 70 nodes, inactive/unpublished. Candidate **9b631af4-df2c-41da-9648-2d4b8bcac4b2**, 10 nodes, inactive/unpublished. All three Context nodes match exactly.
- Release remains **NOT READY / NOT APPROVED FOR ACTIVATION OR PUBLICATION**. Live provider/native Agent, semantic relevance, native caller/transport, tenant-safe persistence and R-278 gates remain partial/blocked.


---

## T-494 — Mixed Product + Service + purchase-history integration (PASS_SCOPED; 2026-11-02)
- Candidate `JLpDY9SJyhTOibIa`, accepted Execution **3746**, **39/39 PASS**; Execution 3745 (37/39) is excluded.
- Mixed source records: Product PRD-T494-CURRENT-001; Service SRV-T494-OILCHANGE-001; separate CRM_Final purchase history PUR-T494-HIST-001; unrequested CRM distractor CRM-DIST-T494-001.
- Fixed actual projection gap: Planning and Writer Context now pass `purchase_history` and `service_history` separately under customer.context without mixing history records into Product/Service source_data. Exact history ID/source provenance survived Answer, Planning and Writer.
- Adversarial Writer attempted cross-domain evidence contamination. Guard removed Service/CRM/history IDs from Product and Product ID from Service; final Product evidence retains Name/Price/Inventory on the selected Product row, Service evidence retains Name/Availability/Duration on selected Service row.
- Final answer preserved current Product price 320,000 Toman/stock 6, Service availability and 35-minute duration, and the prior 10W40 purchase dated 2026-08-17 as history only. Context sizes 6,703 / 9,820 / 9,721 chars; telemetry exact, all caps passed. Final state partial/review_required expected after hostile evidence suppression.
- Cleanup candidate **0fac2736-3e2c-4a93-8d15-4aed202e81ef**, inactive/unpublished, 10 nodes; fixture/mocks/Strategy/Writer restored to clean T-492 baseline; verifier and history projections retained. Main **324105a6-55fb-40f4-a1ae-913474dedbbb**, inactive/unpublished, 70 nodes, unchanged. No external I/O or live provider.

## T-493 — Greeting-only and open-complaint safety regression (PASS_SCOPED; 2026-11-02)
- Candidate `JLpDY9SJyhTOibIa`, Execution **3741**, **24/24 PASS**.
- Greeting-only direct reply with an open complaint was tested against an adversarial CRM question, fabricated complaint progress/ETA and a 20% service upsell. No retrieval domain was requested and no product/service source records were supplied.
- Writer Context withheld ask_now/deferred CRM questions, set sales_intensity=none and disabled offer_help. Final Guard canonicalized the response to «سلام، در خدمتم.», removed unsupported status/ETA, upsell and redundant question, cleared false coverage/evidence/CRM resolutions, and retained explicit suppression diagnostics.
- Answer/Planning/Writer exact serialized-size telemetry and hard caps passed. Execution 3738 and 3740 are excluded diagnostic attempts; only 3741 is accepted. No external I/O/live provider; candidate-only.
- Cleanup: candidate **fadfb1f8-838c-4a75-bc93-0a05c1df173f**, inactive/unpublished, 10 nodes; baseline fixture/mocks restored and T-493 verifier/safety fixes retained. Main unchanged at **324105a6-55fb-40f4-a1ae-913474dedbbb**, inactive/unpublished, 70 nodes.

## T-492 — Ambiguous Product clarification and CRM ask-now authorization (PASS_SCOPED; 2026-11-01)
- Case A / Execution **3727**, **15/15 PASS**: two ambiguous Product candidates carried different prices/inventory. CRM explicitly approved one Product-selection ask_now and deferred a budget question. Adversarial Writer exposed both candidates' prices/stock and the deferred budget ask. Writer Context approved only the CRM ask_now; Guard returned exactly that clarification and suppressed all candidate facts/prices/stock/evidence; clarification_required, Product selection unresolved.
- Case B / Execution **3728**, **14/14 PASS**: CRM ask_now=null; budget remained deferred while Strategy/Writer attempted to promote it. Writer Context kept ask_now null; Guard removed the question, did not set clarification_required or add budget to unresolved, kept Product selection unresolved, returned partial/review_required and recorded unapproved_question_removed.
- Cleanup read-back candidate 49850f38-f363-4a46-a162-5aa36ab88ce1, inactive, 10 nodes; fixture/mocks restored from clean baseline; T-492 verifier retained. Main unchanged.

## T-491 — Unselected-row and uncited same-row comparative evidence suppression (PASS_SCOPED; 2026-11-01)
- Candidate Execution **3726**, **16/16 PASS**. Answer Context retained 3/12 records, including both the selected Product row and an unselected distractor with its own comparison field; Strategy selected only the Product row.
- Writer cited Name on the selected row and comparative_recommendation on the unselected row. Guard removed the unselected evidence and comparative claim because the selected-row comparison field was not cited; removed quality_comparison from coverage, moved it to unresolved, retained harmless Product-name text and selected-row Name evidence, and returned partial/review_required.
- Execution 3725 (15/16) excluded: only a verifier assertion was incorrect in expecting the distractor row not to remain physically present in Answer Context. Corrected assertion validates evidence authorization, not removal from context.
- Cleanup candidate e7fc3d55-0a0b-4e8c-89ef-13b2c2a83fa8, inactive, 10 nodes; fixture/mock/Strategy/Writer restored to clean baseline; verifier retained.

## T-490 — Positive Guard control after safe compaction (PASS_SCOPED; 2026-11-01)
- Candidate Execution **3720**, **17/17 PASS**. Answer and Planning contexts performed optional compaction (8 and 5 omissions); Writer Context correctly performed no unnecessary compaction because its full required source/context fit (0 omissions).
- Product stayed complete 1/1/0; exact Product ID SYNTH-T464-P1, explicit comparative_recommendation and provenance (Bale_CRM_Test / product / PRD-T490-001) survived Answer, Planning and Writer.
- Strategy/Writer retained the permitted comparison and coverage; Guard preserved the exact same-row evidence, returned complete/passed, and introduced no unresolved request or diagnostic.
- Execution 3719 (16/17) excluded: only the initial verifier assertion incorrectly required Writer compaction even though no trimming was needed. Corrected to assert no unnecessary Writer compaction; final run 3720 passed.
- Cleanup candidate c11f0cbd-2f37-4f3e-9f51-7b5bb1e33060, inactive, 10 nodes; Fixture/Mock/Strategy/Writer restored to clean T-486 baseline; T-490 verifier retained.

## T-489 — Guard handling of partial/degraded required retrieval (PASS_SCOPED; 2026-11-01)
- Candidate Execution **3711**, **17/17 PASS**. Required Product remains complete 1/1/0; required Service is partial 1/0/1. Writer deliberately overclaimed Service availability and coverage; Guard removed the unsupported statement, retained Product claim/evidence, removed Service availability from coverage, kept it unresolved, returned partial/review_required and disclosed incomplete Service retrieval.
- Execution 3710 excluded solely for missing test_only fixture marker (16/17); marker fixed, final run 3711 passed. No behavioral test failed.
- Cleanup read-back candidate 1dffdc13-ccd3-41f4-90ba-57cd1f98ee4a, inactive 10 nodes; main untouched.

## T-488 — Writer Context and final Guard question authorization (PASS_SCOPED; 2026-11-01)
- Candidate Execution **3709**, **20/20 PASS**. Writer Context removes unretained Service candidate, selected Service ID and Service section; retains exact Product row, comparison field and provenance. Required Service remains partial with 1/0/1 source/included/omitted.
- Real TDZ defect fixed: sourceData initialized before sourceRowsFor helper in Writer Context. A second defect fixed: Guard must read authorized CRM ask_now only from Build Response Writer Context.crm_question_decision.ask_now, not raw Planning analyses. This prevents reintroducing a booking date/time question after Writer Context has suppressed it.
- Execution 3707 excluded (TDZ); 3708 excluded despite initial 19/19 because final-output audit caught the Guard question bypass. Corrected 3709 passed 20/20 including final no-resurrected-question assertion.
- Candidate cleanup read-back e545a2d7-e58f-478e-80de-b1f35533c96f, inactive, 10 nodes; T-488 fixture/Mock/Strategy/Writer Agent restored to T-486 baseline; Writer Context/Guard fixes and verifier retained.

## T-482 — Global schema/rules and requested Product field semantics preservation (PASS_SCOPED; 2026-11-01)
- Execution **3651**, 15/15 PASS. All 23 requested Product keys and 16 global rules survived Answer/Planning/Writer; unrequested Service/Workspace branches were removed.
- Selected Product ID T482-SCHEMA-P1, source row PRD-482 and exact comparative_recommendation source semantics survived; Guard passed with source-backed Product-only evidence.
- Exact serialized sizes: Answer 14,080; Planning 11,948; Writer 9,275. Telemetry exact and all caps respected. Candidate cleanup read-back 7daf91ae-afe1-42d2-8074-f3d2894c14e6, inactive, 10 nodes; main unchanged.

## T-481 — Retained evidence identity/provenance and same-name distractor rejection (PASS_SCOPED; 2026-11-01)
- Execution **3634**, 16/16 PASS. Twelve Product rows compacted to 1 selected row; exact Product ID and provenance fields survived Answer/Planning/Writer. A same-name conflicting distractor was separately cited by mock Writer, then removed by Guard as unselected; final evidence retained only selected ID + comparative_recommendation and answer preserved the selected claim.
- Execution 3632 (14/16) excluded because selected/distractor IDs were grouped in one evidence object; accepted rerun separated entries. Guard correctly retains same-row evidence only.
- Candidate cleanup read-back 942c34b7-3a57-411e-9427-80e07adda666, inactive, 10 nodes; main unchanged.

## T-480 — Preserve retrieval-error identity through budgeted contexts (PASS_SCOPED; 2026-11-01)
- Execution **3624**, 15/15 PASS. Required Product error QDRANT_TIMEOUT/source Qdrant/retryable/attempts=2 was preserved through Answer, Planning and Writer while optional Service stayed successful 2/2.
- Budget pressure compacted 509 optional keys/branches without converting the required retrieval error into a no-match or successful result.
- Fixed Answer/Planning mapping omissions for domain/search error metadata and top-level issue details. Guard kept Product unresolved, no Product evidence, partial/review_required, and no no-match claim.
- Candidate cleanup read-back 1f7e0a4a-1f6f-41f3-b17f-80bc0da15986, inactive, 10 nodes; main untouched.

## T-479 — Guard suppression of omitted selected evidence (PASS_SCOPED; 2026-11-01)
- Execution **3618**, 13/13 PASS. Strategy/Writer deliberately selected the last Product row (`T479-OMITTED-P12`) that context compaction removed. Guard removed the comparative claim, withdrew coverage, moved quality_comparison to unresolved, removed missing evidence, and downgraded to partial / review_required; no retained distractor was used to fabricate support.
- Execution 3614 (12/13) excluded due test-marker fixture setup issue; corrected rerun 3618 accepted.
- Candidate cleanup read-back 4c6ee36a-e459-4eca-9380-6bac33fe0f8c, inactive, 10 nodes; main untouched.

## T-478 — Multi-domain ledger independence under simultaneous degradation (PASS_SCOPED; 2026-11-01)
- Execution 3600, 13/13 PASS. Product and Service were both required/requested; their independent Answer/Planning/Writer ledgers reconciled to 12/1/11 and 8/1/7 respectively.
- Both required domains became partial/truncated; required_retrieval_complete=false; Guard partial/review_required with separate domain diagnostics. Product comparative evidence stayed bound to the selected Product row; no cross-domain IDs.
- Initial Execution 3599 excluded due fixture exceeding the hard cap before verifier. Cleanup read-back candidate 37fbf683-a1a2-4f2d-96b4-23c2637df19d; main untouched.

## T-477 — Required-vs-optional domain degradation (PASS_SCOPED; 2026-11-01)
- Candidate Execution **3598**, **12/12 PASS**. Product required stayed 1/1/0 and complete across Answer/Planning/Writer; optional Service was 8/1/7 and partial/truncated. Overall retrieval partial, but required_retrieval_complete remained true.
- Guard passed; final answer and evidence remained Product-only, no Service distractor leaked; requested-domain schema/global rules and exact budget telemetry survived. Initial 3597 (8/12) excluded as fixture mismatch.
- Cleanup read-back candidate 402bc7de-a315-412a-a831-feb738c2023a, inactive, 10 nodes; main untouched.

## T-476 — Exact cap boundary and final telemetry accuracy (PASS_SCOPED; 2026-11-01)
- Candidate `JLpDY9SJyhTOibIa`. Execution 3587 below cap and 3588 exact cap both passed 14/14. Answer outputs were 16,246 and exactly 17,000 chars; Planning/Writer remained below their 12,000 caps.
- Execution 3590 tested the first over-cap value (17,001 chars): expected fail-closed error at Build Answer Context; one inspection assertion passed and no downstream mock nodes executed.
- Fixed `context_budget.serialized_chars` telemetry in all three context projections to account for the final digit width of the field itself; the value now exactly equals final `JSON.stringify(output).length` after diagnostics.
- T-476 contributes 15 unique assertions; calibration runs 3584–3586 excluded.

## Finite closure boundary — T-500

The remaining Response Builder test sequence now has a finite planning horizon around **T-500** (T-474…T-500 is a provisional register, not a mandatory 27-group workload). Stop earlier when acceptance criteria are satisfied. If blockers remain around T-500, report them and seek scope direction rather than automatically generating an endless tail. Closing deterministic synthetic scope does not erase the independent live-provider/native-caller release blockers listed below. Exact register and pass criteria: [Spec 105 — Finite closure plan T-474–T-500](105_RESPONSE_BUILDER_FINITE_CLOSURE_PLAN_T474_T500_2026-11-01.md).

# Response Builder — Final acceptance matrix and remaining release blockers

**Checkpoint date:** 2026-11-01  
**Main workflow:** `bale_crm 2` / `5JoiNHqrA5YFLnYS`  
**Latest confirmed main read-back:** `324105a6-55fb-40f4-a1ae-913474dedbbb` — inactive, `activeVersionId=null`, 70 nodes. Six response Agent nodes have bounded retry settings (3 total tries, 5-second wait, stop on exhaustion); read-back is verified, while live Agent/Groq retry behavior remains unproven. T-471 generic Code-node retry timing was partial only; see Spec 103. For the context-scope integration, only Build Answer Context and Build Response Planning Context were updated; Writer Context and Guard remained unchanged. Separately, all six Agent nodes received the bounded retry settings described above; Guard remains terminal.  
**Final Guard source:** 91,638 characters; byte-for-byte equal to the isolated synthetic candidate Guard.  
**Release decision:** NOT READY / NOT APPROVED FOR ACTIVATION OR PUBLICATION.

## 1. Accepted deterministic evidence

The accepted scoped suite currently contains **42 test groups / 479 passing assertions** (41/450 through T-491 plus T-492 executions 3727, 15/15 and 3728, 14/14). T-475, T-476 and T-479 expected-failure checks remain intentional negative controls; final accepted runs only are counted. Excluded attempts 3719 (T-490, 16/17) and 3725 (T-491, 15/16) were verifier expectation issues and are not counted. Historical T-389/T-390 provider runs are separate prior evidence and do not add to this current deterministic regression count:

| Test group | Execution | Assertions | Coverage |
|---|---:|---:|---|
| T-444 | 3531 | 22/22 | Current Build Answer Context bounded projection; recent five paired turns; provenance; omission reporting; non-requested-domain isolation |
| T-445 | 3532 | 7/7 | Mixed Product + Service + CRM purchase history; row/domain distractors |
| T-446 | 3533 | 8/8 | Partial Service retrieval; preserve valid Product/Availability facts; Duration unresolved |
| T-447 | 3534 | 7/7 | Required retrieval error vs no-match; preserve historical purchase but do not infer current stock/price |
| T-449 | 3537 | 9/9 | Direct unsupported comparative-quality claim removal |
| T-450 | 3539 | 9/9 | Generic quality rating on selected row plus comparative evidence on unrelated row must not authorize claim |
| T-451 | 3540 | 5/5 | Positive control: selected same-row, non-empty, explicitly cited comparative evidence |
| T-452 | 3541 | 5/5 | Same-row comparative field not cited in final evidence must not authorize claim |
| T-453 | 3542 | 6/6 | Ambiguous product reference; ask one approved clarification and suppress candidate prices/stock |
| T-454 | 3543 | 7/7 | CRM ask-now authorization; deferred/unapproved question is removed |
| T-455 | 3544 | 7/7 | Open complaint forces sales intensity to none; no upsell |
| T-456 | 3546 | 7/7 | Greeting-only direct reply; no fabricated retrieval facts or question |
| T-461 | 3551 | 5/5 | Unselected comparison row removed; covered/unresolved state reconciled |
| T-462 | 3552 | 5/5 | Positive selected-row comparison control after evidence grouping hardening |
| T-463 | 3554 | 6/6 | Unrequested comparison removed from answer/evidence/coverage without creating a false follow-up |
| T-464 | 3555 | 5/5 | Positive comparison control on final Guard source |
| T-466 | 3559 | 6/6 | One-domain requested metadata scope; remove unrequested domain branches |
| T-467 | 3560 | 7/7 | Mixed Product + Service requested-domain scope |
| T-468 | 3561 | 6/6 | Final Writer Context preserves requested domains only |
| T-469 | 3562 | 9/9 | Preserve all four supported domains when all requested |
| T-470 | 3563 | 9/9 | Preserve schema/global metadata while filtering domain branches |
| T-472 | 3567 | 3/3 | Generic Code-node fail-closed contract: intentional error stops execution before a downstream sentinel |
| T-473 | 3576 | 11/11 | Global character-budget compaction across Answer/Planning/Writer contexts; preserves requested facts/provenance, scope and five recent turns |
| T-474 | 3579 | 10/10 | Record-array degradation and source-ledger continuity across Answer/Planning/Writer; honest partial/review_required Guard state |
| T-475 | 3580 | 6/6* | Expected fail-closed negative control: protected oversized message stops at Answer Context before any downstream mock Agent |
| T-476 | 3587 / 3588 / 3590 | 15/15* | Below-cap, exact 17,000-char cap, and first-over-cap fail-closed boundary; exact serialized telemetry across all stages |
| T-477 | 3598 | 12/12 | Required Product remains complete while optional Service independently degrades 8/1/7 |
| T-478 | 3600 | 13/13 | Independent Product and Service ledger reconciliation under simultaneous required-domain degradation |
| T-479 | 3618 | 13/13 | Guard suppresses claim and evidence tied to a selected source row omitted by compaction |
| T-480 | 3624 | 15/15 | Retrieval error identity/provenance survives compaction and remains distinct from no-match |
| T-481 | 3634 | 16/16 | Selected-row evidence identity/provenance survives; same-name distractor is rejected |
| T-482 | 3651 | 15/15 | All requested Product schema/field semantics and global rules survive; unrequested branches removed |
| T-483 | 3660 | 16/16 | Confirmed customer facts, explicit preferences and latest five paired turns survive across contexts |
| T-484 | 3687 | 14/14 | Omission path/reason/count/unit integrity; mirrored record counts deduplicated; no diagnostics truncation |
| T-485 | 3690 | 27/27 | Dynamic final-report preflight; full diagnostic overhead and exact sizes under all 3 context caps |
| T-486 | 3695 | 21/21 | Answer Context integrated D6 regression: exact source provenance, customer facts/preferences, five latest paired turns and Guard consistency |
| T-487 | 3702 | 16/16 | Planning gates unrequested domain agent analyses; Strategy/Writer/Guard receive Product-only supported source context |
| T-488 | 3709 | 20/20 | Writer source-row filtering plus Guard uses only Writer-approved ask_now; no booking-question resurrection; Product evidence retained and Service unresolved |
| T-489 | 3711 | 17/17 | Guard suppresses unsupported required-Service availability overclaim; Product evidence retained; covered/unresolved reconciled; partial/review_required disclosure |
| T-490 | 3720 | 17/17 | Positive control: exact Product row, comparison field and provenance survive Answer/Planning/Writer compaction; Guard keeps complete/covered evidence |
| T-491 | 3726 | 16/16 | Negative control: unselected comparison field and uncited same-row quality are rejected; Guard suppresses claim and synchronizes coverage/unresolved state |
| T-492 | 3727 / 3728 | 29/29 | Ambiguous Product clarification: only CRM-approved ask_now passes; candidate facts/prices/stock suppressed; deferred ask not promoted when ask_now is null |

Exploratory failures are deliberately retained and are **not** included in the 16/120 total: T-448 (Execution 3535, 6/9), T-457 (3547, 3/5), T-458 (3548, 3/5), T-459 (3549, 3/5), and T-460 (3550, 4/5). T-456's initial Execution 3545 was a verifier expectation mismatch and was superseded by the corrected 3546 run. T-463's initial fixture attempt Execution 3553 was corrected and superseded by 3554. T-450's initial fixture setup error Execution 3538 was corrected before 3539. These are historical evidence of the defects found and corrected, not accepted passes.

All T-444–T-470 and T-472 accepted test runs were isolated Manual Trigger + Code-only candidates with synthetic fixtures and mocked structured agent outputs. T-472 additionally validated that a generic Code-node failure configured with stopWorkflow does not execute a connected downstream sentinel; it does not prove Agent/Groq retries. T-465 is a separate stress characterization (6/6 behavioral checks) excluded from the 23/171 accepted total; its 378,873-character stress projection leaves D6 open. T-464 Execution 3564 is a rerun, not a new group. They prove deterministic projection/Guard contracts only; they do not prove live LLM/provider selection, production I/O, or native transport.

## 2. Group D — context, token budget and answer quality

| Gate | Status | Evidence / remaining work |
|---|---|---|
| D1 provider-specific token measurement | PARTIAL | T-389/T-390 include historical provider-reported prompt/completion token counts from real Groq GPT-OSS-120B calls. Current main six-agent prompt serialization/usage is still unmeasured. See [Spec 103](103_HISTORICAL_GROQ_TOKEN_AND_TPM_EVIDENCE_2026-11-01.md). |
| D2 small-context input/output budget | PARTIAL | T-389/T-390 show historical per-call input/output usage and T-389 shows truncation at a 512 completion cap. Current main has only Customer State explicitly capped at 768; the other five Groq model nodes rely on the n8n node schema's 4,096 default. No approved per-role/whole-chain budget or reserve exists; see Spec 103. |
| D3 long-history relevance compaction | PARTIAL | T-389/T-390 show actual-model behavior for stale summaries and 5-vs-10 turn windows; ten turns did not reliably recover a missing referent. Current main chain's semantic selection/compaction is not proven. |
| D4 irrelevant old-message exclusion | PARTIAL | T-389/T-390 show safe clarification when the relevant comparison is outside the five-turn window and successful recovery when inside. Relevance ranking within the current main prompts remains unproven. |
| D5 preference/history provenance | PARTIAL | T-389's real Analyst output retained confirmed vehicle/mileage/usage and explicit quality preference; current main prompt use and tenant-safe persisted history remain unproven. |
| D6 near-budget reserve/degrade | PARTIAL | T-473 established 17K/12K/12K caps; T-474/475 verified row ledgers and protected overflow; T-476 exact cap and telemetry; T-477/478 required/optional and multi-domain ledgers; T-479–T-483 Guard/evidence/schema/customer continuity; T-484 diagnostic reason/count-unit and mirrored-row de-duplication. Remaining: T-485 post-diagnostic cap regression and narrow main integration/read-back. Character caps are not tokenizer counts. |
| D7 provider rate/quota failure | PARTIAL | T-389 Execution 3011 hit an actual Groq 8,000-TPM limit after four successful calls; Execution 3012 separately completed the remaining case. All six current main Agent nodes now have explicit bounded settings (3 total tries, 5-second wait, stopWorkflow), read-back verified. T-472 (Execution 3567, 3/3) proves only generic Code-node fail-closed downstream routing; Agent/Groq retry behavior and adaptive Retry-After handling remain unproven. T-443 current-main chain remains blocked before an Execution ID; do not bypass. |
| D8 optimized-vs-baseline comparison | PARTIAL | T-389 measured historical 5-vs-10 prompt-token differences (1,083 vs 1,262 in the candidate full-window case), but this was not a same-input current-main before/after test and included no latency/cost parity analysis. |

## 3. Group F — integrated answer and release gates

| Gate | Status | Evidence / remaining work |
|---|---|---|
| F1 mixed Product + Service + history | PASS_SCOPED | T-441 (10/10) and T-445 (7/7) cover explicit part accounting, row-specific sources and recent purchase context with mocked agents. |
| F2 partial retrieval + useful history | PASS_SCOPED | T-446 (8/8) preserves supported facts, discloses partial coverage and leaves absent Duration unresolved. |
| F3 retrieval error + history | PASS_SCOPED | T-447 (7/7) distinguishes required lookup error from empty/no-match and preserves historical purchase without using it as current price/stock proof. |
| F4 mixed-domain distractor isolation | PASS_SCOPED | T-444 (scoped context isolation), T-445 (mixed Product/Service/CRM distractors), T-450/T-461/T-463 comparative-row controls. |
| F5 long history + claim controls | PASS_SCOPED | Five-turn bounding/provenance projection plus T-449–T-464 negative/positive comparative-quality controls; these use mocked agents, not live LLMs. |
| F6 full release matrix | PARTIAL | Supported-domain/context matrix and current graph/config read-back are reconciled; T-472 confirms the isolated candidate is clean after error-path testing. Production parent caller, live Business Config uniqueness, canonical tenant/customer identity and delivered-turn persistence remain unproven. No production parent execution. |

## 4. Main workflow Guard integration

Two narrowly scoped edits were applied to the existing `Response Guard` Code node after exact isolated-candidate testing:

1. T-449: comparative-quality claims require a non-empty comparison evidence field on the same Product/Service source row, and that field must be cited.
2. T-461: harden row binding and coverage synchronization. Comparative evidence must identify exactly one record ID; that ID must be in Strategy's selected Product/Service IDs; the same source row must contain the cited explicit comparison field. When Guard removes a comparative claim, its request part is removed from `covered_requests`; it is added to `unresolved_requests` only when comparison was actually requested. Persian comparative wording such as “بالاتر از” / “نسبت به” is detected.

Before T-461 integration, the exact 89,865-character post-T-449 main Guard was backed up and re-read byte-for-byte at:

`backups/bale_crm_2_response_guard_pre_T461_selected_comparative_coverage_2026-10-31.js`

GitHub content SHA: `0e63c1a968d85bdc6796cee6f0971ef73793df28`.

Final post-T-461 main read-back was subsequently advanced by the T-466 context-scope integration: version `bee2f300-2cd1-4fb0-9e9f-37d4d3744609`, inactive, `activeVersionId=null`, 70 nodes. Build Answer Context (9,382 chars) and Build Response Planning Context (5,730 chars) were the only two main parameters updated; both matched the tested synthetic candidate. Writer Context (4,973 chars) and Guard (91,638 chars) remained unchanged; Guard remains terminal with no outgoing connection. Main was not executed, activated or published.

## 5. Release blockers outside the deterministic Guard suite

- **Native LLM/provider:** historical real Groq GPT-OSS-120B outputs and token usage exist in T-389/T-390 (2026-10-20); see [Spec 103](103_HISTORICAL_GROQ_TOKEN_AND_TPM_EVIDENCE_2026-11-01.md). However, T-443's probe of the current main agent prompts was blocked before an Execution ID. Current-main prompt/usage and production behavior remain unverified. Do not bypass the host safety block.
- **Native transport/caller:** R-276 remains PARTIAL. Real parent integration and Product/Service child network timeout behavior are not proven. Main graph must not be used as a test harness because it can invoke Sheets and live child gateways.
- **Additional domains:** R-278 remains BLOCKED until a real additional source/schema is approved. Do not claim arbitrary domain support.
- **Business Config:** exact-one trusted ID adapter passed synthetic tests; no fresh live Google Sheets audit has verified active-row uniqueness/duplicate state. Current pilot uses deployment-scoped A001.
- **Customer identity:** current `Load Customer State` lookup uses `User_ID` alone; canonical tenant + customer identity isolation is not proven.
- **History and delivery:** actual persisted history, delivery acknowledgement and successful-response-only turn persistence are not proven. Do not implement the separate extraction/collection branch without the owner's later instructions.
- **Booking:** booking/action capability remains unsupported/not authorized (A4).
- **Release status:** no activation/publication authorization exists. Main stays inactive/unpublished.

## 6. Immediate continuation rule

n8n read-only access recovered during the 2026-11-01 continuation. Main and candidate were freshly re-read; the candidate was restored to its T-464 fixture/verifier baseline (version `72484bad-7dfe-46e4-9abe-b5c918e8c17e`, inactive, 10 Code-only nodes). New context integration and test evidence are documented in [Spec 102](102_T465_T470_REQUESTED_DOMAIN_CONTEXT_SCOPE_2026-11-01.md).

Continue only safe Response Builder work. Do not start Product Indexer correction, extraction/data collection, Customer_State/CRM persistence, or Phase 2. Once the Response Builder acceptance boundary is reached, stop and await the owner's instructions for the separate data-collection section.
