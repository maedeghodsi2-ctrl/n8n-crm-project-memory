# CURRENT STATE — n8n CRM

## Latest checkpoint — T-241 PASS: explicit service filters survive conflicting relation defaults; cleanup verified (Execution 2552; 2026-10-14)

- Synthetic current message explicitly specified `related_product="قطعه مرتبط D2"`, `category="سرویس صریح U4"`, and `car="مدل صریح V8"`. Two configured service-targeting relation rules proposed conflicting category, car and related_product defaults.
- **PASS — 22/22 assertions.** Planner selected service|required and one assigned service_request. Task Generator emitted exactly the three explicit allowed filters; Enforcer preserved all three values without replacing them with defaults.
- Execution 2552 succeeded (2026-10-14T22:14:30.399Z–22:14:35.455Z). Only TEMP Trigger/Input, Planner/model, Merge3, Task Generator/model and Enforcer ran; no retrieval/integration executed.
- Pretest: `backups/bale_crm_2_t241_pretest_live_snapshot_2026-10-14.json`; pre-execution: `backups/bale_crm_2_t241_preexecution_explicit_filter_precedence_2026-10-14.json`; pre-cleanup evidence: `backups/bale_crm_2_t241_execution2552_precleanup_2026-10-14.json`.
- **Cleanup PASS:** final version `63584417-0ab7-470e-a6ee-83fceab36303`, updatedAt `2026-10-14T22:16:44.138Z`; inactive/unpublished, zero triggers, 72 nodes / 90 edges, exact node/connection parity with T-240 post-cleanup baseline, original If.main order and all main routes restored, TEMP disabled/code restored, fail-closed switches and Response Guard state preserved. Post-cleanup snapshot: `backups/bale_crm_2_t241_execution2552_postcleanup_2026-10-14.json`.

# CURRENT STATE — n8n CRM

## Prior checkpoint — T-240

## Prior checkpoint — T-239 PASS: full-path inverse relation intersection preserves shared category only; cleanup verified (Execution 2550; 2026-10-14)

- Two tied synthetic rules targeted `service_catalog`, both had non-empty related_* signals and shared `category="سرویس عمومی مشترک"`, but their car constraints conflicted (`مدل X7` vs `مدل Y9`). Request: only service related to explicit `قطعه مرتبط D2`.
- **PASS — 23/23 assertions.** Planner returned service|required and one assigned service_request. Task Generator preserved D2 and did not select a category or car. Enforcer added shared category and did not select either conflicting car.
- Execution 2550 succeeded (2026-10-14T22:00:53.638Z–22:00:58.919Z). Only TEMP Trigger/Input, both model nodes, Planner, Merge3, Task Generator and Enforcer ran. Enforcer output terminal; no retrieval/integration.
- Pretest: `backups/bale_crm_2_t239_pretest_live_snapshot_2026-10-14.json`; pre-execution: `backups/bale_crm_2_t239_preexecution_inverse_partial_relation_intersection_2026-10-14.json`; pre-cleanup evidence: `backups/bale_crm_2_t239_execution2550_precleanup_2026-10-14.json`.
- **Cleanup PASS:** final version `026b7e68-1ac5-4bed-b4bd-18a0f6e3f568`, updatedAt `2026-10-14T22:02:34.458Z`; inactive/unpublished, zero triggers, 72 nodes / 90 edges, all node objects and connections exactly equal to T-238 post-cleanup baseline, exact If.main order, TEMP disabled/code/routes restored, guards intact. Snapshot: `backups/bale_crm_2_t239_execution2550_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-238 PASS: full Planner → Task Generator → Enforcer tie-intersection regression; cleanup verified (Execution 2549; 2026-10-14)

- Reused T-237's two synthetic relation rules targeting `service_catalog`: both had non-empty related_* relevance signals and shared `car="مدل X7"`; only the asset-origin rule supplied `category="سرویس عمومی A"`. User request was explicitly only for service related to `قطعه مرتبط D2`.
- **PASS — 20/20 assertions.** Planner emitted `service_catalog|required` and one assigned `service_request`; Task Generator emitted exactly one service task, preserved explicit `related_product="قطعه مرتبط D2"`, and did not invent category. Enforcer added shared `car="مدل X7"` and omitted one-sided category.
- Execution 2549 succeeded (2026-10-14T21:53:47.083Z–21:53:52.059Z). Executed only TEMP Trigger/Input, Groq Chat Model1, Planner Agent, Merge3, Groq Chat Model2, Task Generator Agent and Enforcer. Enforcer output was terminal; no retrieval/integration ran.
- Pretest snapshot: `backups/bale_crm_2_t238_pretest_live_snapshot_2026-10-14.json`; pre-execution snapshot: `backups/bale_crm_2_t238_preexecution_full_path_partial_relation_intersection_2026-10-14.json`; pre-cleanup evidence: `backups/bale_crm_2_t238_execution2549_precleanup_2026-10-14.json`.
- **Cleanup PASS:** final live version `02435a71-68ac-4b42-9856-a41a6a2ac4b5`, updatedAt `2026-10-14T21:55:55.580Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges, full node/connection parity with T-237 post-cleanup baseline including exact If.main order, TEMP disabled/original code/routes restored, Enforcer→Merge4 restored, fail-closed Switch outputs intact and Response Guard output disconnected. Post-cleanup snapshot: `backups/bale_crm_2_t238_execution2549_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-237 PASS: only constraints present in every tied best candidate are emitted; cleanup verified (Execution 2548; 2026-10-14)

- Two synthetic rules tied for a required service task with explicit `related_product="قطعه مرتبط D2"`. Both rules targeted `service_catalog`, had the same car `مدل X7` and non-empty relation signal, but only one supplied a category.
- **PASS — 17/17 assertions.** Enforcer preserved explicit D2, added shared car `مدل X7`, omitted the one-sided category and returned the original one-task/empty-optional-domains contract. Only TEMP Trigger/Input, Merge3 and Enforcer ran.
- Cleanup PASS at version `2c160f01-7b3d-4e57-9b0e-64099705ba64`, updatedAt `2026-10-14T21:43:49.594Z`; inactive/unpublished, 72 nodes / 90 edges, exact node/connection parity with T-236 baseline, TEMP disabled, original code/routes restored, fail-closed Switch outputs and Response Guard preserved.
- Evidence: `backups/bale_crm_2_t237_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t237_preexecution_partial_relation_intersection_2026-10-14.json`; `backups/bale_crm_2_t237_execution2548_precleanup_2026-10-14.json`; `backups/bale_crm_2_t237_execution2548_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-236 PASS: no relation signal means no relation defaults are injected; cleanup verified (Execution 2547; 2026-10-14)

- Generic synthetic service request; one required `service_catalog` task with empty filters; no configured relation values in the current message or mission. Despite a configured rule, Enforcer left the task and `filters={}` unchanged.
- PASS 16/16 assertions. Only TEMP Trigger/Input, Merge3 and Enforcer ran; no model or retrieval/integration node ran.
- Cleanup PASS at `394faf87-55dd-4a33-b5db-17d47dc3dc94`, inactive/unpublished, 72 nodes / 90 edges, exact node/connection parity with T-235 baseline, TEMP disabled and original code/routes restored.
- Evidence: `backups/bale_crm_2_t236_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t236_preexecution_no_relation_signal_2026-10-14.json`; `backups/bale_crm_2_t236_execution2547_precleanup_2026-10-14.json`; `backups/bale_crm_2_t236_execution2547_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-235 PASS: highest-score relation candidate wins over lower ties; cleanup verified (Execution 2546; 2026-10-14)

- Three synthetic rules targeted `service_catalog`. The winning source-name match scored +5 plus the related_* relevance signal +3; two lower candidates scored 3 each. Enforcer applied only the winner's category `سرویس ویژه A` and car `مدل منتخب M1`, preserving explicit D2. PASS 17/17.
- Cleanup PASS at `67aa3151-6047-4a7b-85cf-5055b57030a4`: inactive/unpublished, 72 nodes / 90 edges, exact baseline parity, TEMP disabled and routes/code restored.
- Evidence: `backups/bale_crm_2_t235_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t235_preexecution_candidate_score_precedence_2026-10-14.json`; `backups/bale_crm_2_t235_execution2546_precleanup_2026-10-14.json`; `backups/bale_crm_2_t235_execution2546_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-234 PASS: inverse tie adds shared car and omits conflicting category; cleanup verified (Execution 2545; 2026-10-14)

- Two synthetic service relation rules tied while category differed (`سرویس عمومی A` vs `سرویس عمومی B`) and car matched (`مدل X7`). Enforcer preserved `related_product="قطعه مرتبط D2"`, added only the shared car and omitted category.
- PASS 16/16 assertions. Only TEMP Trigger/Input, Merge3 and Enforcer executed. Cleanup PASS at `27495e9b-4450-4945-b828-959837f27110`, inactive/unpublished, 72 nodes / 90 edges, exact baseline parity, TEMP disabled and routes restored.
- Evidence: `backups/bale_crm_2_t234_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t234_preexecution_inverse_relation_tie_2026-10-14.json`; `backups/bale_crm_2_t234_execution2545_precleanup_2026-10-14.json`; `backups/bale_crm_2_t234_execution2545_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-233 PASS: tied relation rules emit only shared constraints; cleanup verified (Execution 2544; 2026-10-14)

- Two synthetic rules tied on the explicit related_product relevance signal. Both shared category `سرویس عمومی`, but car conflicted (`مدل X7` vs `مدل Y9`). Enforcer added the common category, preserved explicit D2 and left car absent.
- PASS 16/16 assertions. Cleanup PASS at `ec025ffe-fd43-4c9e-8db7-464e2bda5d1a`, inactive/unpublished, 72 nodes / 90 edges, exact graph/config parity and TEMP disabled.

## Prior checkpoint — T-232 PASS: Enforcer fix holds on full Planner→Task Generator path; cleanup verified (Execution 2543; 2026-10-14)

- Reused the synthetic service-only T-229 case with explicit `related_product="قطعه مرتبط D2"`, rule default `کالای نمونه C1`, category `سرویس عمومی`, car `مدل X7`. Planner selected service_catalog|required; Task Generator omitted category/car; patched Enforcer added both and preserved the explicit relation.
- PASS 15/15 assertions. Only TEMP Trigger/Input, both model/agent pairs, Merge3 and Enforcer ran; no retrieval/integration node ran.
- Cleanup PASS at `260f1654-e0d5-409b-af9c-0e773f595a96`, inactive/unpublished, 72 nodes / 90 edges, exact node/connection parity, TEMP disabled and original routes restored.
- Evidence: `backups/bale_crm_2_t232_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t232_preexecution_full_path_enforcer_fix_2026-10-14.json`; `backups/bale_crm_2_t232_execution2543_precleanup_2026-10-14.json`; `backups/bale_crm_2_t232_execution2543_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-231 PASS: Enforcer now restores relation-derived category/car when related_product explicitly overrides its default (Execution 2542; 2026-10-14)

- T-230 isolated the existing `Enforce Configured Relation Filters` with an incomplete synthetic service task containing only `related_product="قطعه مرتبط D2"`. The relation rule supplied category `سرویس عمومی`, car `مدل X7`, and conflicting product default `کالای نمونه C1`. Enforcer selected no candidate and left category/car missing; **9/9 diagnostic assertions correctly confirmed the defect**.
- Root cause in current code: candidate scoring required relation-rule values to already occur in normalized message/mission/filters. With explicit related_product D2 overriding default C1 and source name C1 absent, this provided no match. Additionally, category score required `service_catalog_category` to start with the **source** domain `asset_catalog_`, although it is target-prefixed `service_catalog_`; car had no score branch.
- T-231 changed only `Enforce Configured Relation Filters.parameters.jsCode`: a mapped non-empty `related_*` target filter now signals a relevant relation even when its explicit value differs from the configured default; target-prefixed constraints now use the target domain for scoring. Planner, Task Generator, model, mappings, source config and graph were not changed.
- **PASS — 10/10 assertions** on the exact same incomplete T-230 task. Enforcer added `category="سرویس عمومی"` and `car="مدل X7"`, preserved explicit `related_product="قطعه مرتبط D2"`, emitted valid JSON with one required service task and empty optional_domains. Only TEMP Trigger/Input, Merge3 and Enforcer ran; no model, retrieval or integration node ran.
- Cleanup PASS at live version `41e1c07f-a216-4329-ac61-36f2f5b8400e`: inactive/unpublished, 72 nodes / 90 connections; every other node/config and all connections exactly match the clean T-230 baseline. TEMP nodes disabled, original code/routes restored, fail-closed Switch outputs intact, Response Guard remains disconnected as baseline. The approved Enforcer code change is retained.
- Evidence: `backups/bale_crm_2_t230_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t230_preexecution_enforcer_missing_filters_2026-10-14.json`; `backups/bale_crm_2_t230_execution2541_precleanup_2026-10-14.json`; `backups/bale_crm_2_t230_execution2541_postcleanup_2026-10-14.json`; `backups/bale_crm_2_t231_pretest_enforcer_candidate_selection_2026-10-14.json`; `backups/bale_crm_2_t231_postpatch_preexecution_snapshot_2026-10-14.json`; `backups/bale_crm_2_t231_preexecution_enforcer_fix_verification_2026-10-14.json`; `backups/bale_crm_2_t231_execution2542_precleanup_2026-10-14.json`; `backups/bale_crm_2_t231_execution2542_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-230 FAIL: Enforcer candidate selection skipped mapped relation constraints; cleanup verified (Execution 2541; 2026-10-14)

- Passed an incomplete synthetic Task Generator output directly through Merge3 to the existing Enforcer, with both model agents and downstream integrations bypassed.
- Enforcer returned the input unchanged: explicit `related_product="قطعه مرتبط D2"` was preserved, but configured category `سرویس عمومی` and car `مدل X7` remained absent despite allowed aliases in `service_catalog`.
- **9/9 assertions confirmed the reproduced defect.** Rule-score analysis showed that explicit related_product D2 conflicted with rule default C1, the source-name default C1 was absent, and the category-prefix check incorrectly used sourceDomain. Evidence: `backups/bale_crm_2_t230_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t230_preexecution_enforcer_missing_filters_2026-10-14.json`; `backups/bale_crm_2_t230_execution2541_precleanup_2026-10-14.json`; `backups/bale_crm_2_t230_execution2541_postcleanup_2026-10-14.json`.
- Cleanup PASS at `ffd61871-b164-4c67-9865-a8bbe6298343`, inactive/unpublished, 72 nodes / 90 edges, exact node/connection parity, TEMP disabled and original routes restored.

## Prior checkpoint — T-229 inconclusive full path: Enforcer not exercised against missing filters; cleanup verified (Execution 2540; 2026-10-14)

- Full synthetic path TEMP → Planner → Merge3 → Task Generator → Enforcer ran, with Enforcer output terminal. Task Generator itself already included category `سرویس عمومی`, car `مدل X7` and explicit related_product D2; Enforcer preserved them.
- Because category/car were already present at Enforcer input, this run did not establish whether Enforcer can restore missing fields. Code inspection still identified the candidate-score defect later reproduced in T-230.
- Cleanup PASS at version `f3fa62f6-edca-4484-bcf3-182debca97b6`, inactive/unpublished, 72 nodes / 90 edges, exact baseline node/connection parity and TEMP disabled.
- Evidence: `backups/bale_crm_2_t229_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t229_current_live_pretest_before_route_staging_2026-10-14.json`; `backups/bale_crm_2_t229_preexecution_enforcer_full_path_2026-10-14.json`; `backups/bale_crm_2_t229_execution2540_precleanup_2026-10-14.json`; `backups/bale_crm_2_t229_execution2540_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-227 partial pass: request kind fixed; relation-derived filters omitted; cleanup verified (Execution 2538; 2026-10-14)

- One Planner systemMessage-only change (4128 → 5090 chars) correctly changed `request_kind` to `service_request`; the Planner selected only `service_catalog|required` and no asset/policy task was produced.
- **17/19 assertions passed.** Task Generator preserved explicit related_product but omitted category `سرویس عمومی` and car `مدل X7`, despite both values being present in actual model input.
- Cleanup PASS at `eed063ef-9cff-44de-ad37-f5fef2dbe02a`, inactive/unpublished, 72 nodes / 90 edges, exact parity except approved Planner prompt delta, TEMP disabled and routes restored.
- Evidence: `backups/bale_crm_2_t227_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t227_preexecution_planner_request_kind_2026-10-14.json`; `backups/bale_crm_2_t227_execution2538_precleanup_2026-10-14.json`; `backups/bale_crm_2_t227_execution2538_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-226 partial pass: service-only domain correct; request_kind misclassified; cleanup verified (Execution 2537; 2026-10-14)

- A service-only request produced `required_domains=["service_catalog"]`, `optional_domains=[]`, one required service task and correct explicit related_product plus category/car defaults. No asset/policy task was created.
- **18/19 assertions passed:** Planner incorrectly returned `request_kind="record_request"` instead of `service_request`; this motivated the single Planner prompt change in T-227.
- Cleanup PASS at `ee973158-2472-4da8-9fbd-38c8c0f7f6f7`, inactive/unpublished, 72 nodes / 90 edges, exact configuration and graph parity, TEMP disabled and original routes restored.
- Evidence: `backups/bale_crm_2_t226_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t226_preexecution_service_only_relation_constraint_2026-10-14.json`; `backups/bale_crm_2_t226_execution2537_precleanup_2026-10-14.json`; `backups/bale_crm_2_t226_execution2537_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-225 PASS: unsupported request fails closed; cleanup verified (Execution 2536; 2026-10-14)

- Planner assigned the supported asset/policy requests and returned `owner_domain=null`, `assignment_status="unresolved"` for the unsupported `رویداد رهگیری محموله R9`; Task Generator emitted no task for that record. **16/16 assertions passed.**
- Cleanup PASS at `0cabe13f-cc3b-4bb6-8cd1-fc9c45922da1`, inactive/unpublished, 72 nodes / 90 edges, exact graph parity and TEMP routes restored.
- Evidence: `backups/bale_crm_2_t225_execution2536_precleanup_2026-10-14.json`; `backups/bale_crm_2_t225_execution2536_cleanup_recovery_precleanup_2026-10-14.json`; `backups/bale_crm_2_t225_execution2536_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-224 PASS: generic Planner ownership/role regression; cleanup verified (Execution 2535; 2026-10-14)

- Generic synthetic request used primary asset `کالای نمونه C1`, separately requested service related to `قطعه مرتبط D2`, and policy `بازگشت نمونه R1`.
- Planner returned three correct owner assignments and roles; Task Generator passed 18/18 assertions, including explicit related_product precedence, category/car relation defaults, exact asset/policy filters, optional_domains and no cross-domain leakage.
- Cleanup PASS at version `b129aaf1-4acc-454a-9b34-2c06e8838a33`, inactive/unpublished, 72 nodes / 90 edges, exact configuration/graph parity, TEMP disabled and original code/routes restored.
- Evidence: `backups/bale_crm_2_t224_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t224_preexecution_generic_regression_2026-10-14.json`; `backups/bale_crm_2_t224_execution2535_precleanup_2026-10-14.json`; `backups/bale_crm_2_t224_execution2535_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-223 PASS: Planner generates correct owner assignments and required/optional roles (Execution 2534; 2026-10-14)

- One Planner systemMessage change retained `request_assignments` and added strict main-vs-ancillary role semantics. Actual Planner returned asset|required and service/policy|optional with four correct owner assignments. Task Generator output passed 15/15 assertions.
- Cleanup PASS at `ba811aa0-8eda-4119-89bd-0bca369e733a`, inactive/unpublished, 72 nodes / 90 edges, exact parity with post-prompt baseline, TEMP disabled and original paths restored.
- Evidence: `backups/bale_crm_2_t223_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t223_postprompt_pretest_snapshot_2026-10-14.json`; `backups/bale_crm_2_t223_preexecution_role_classification_2026-10-14.json`; `backups/bale_crm_2_t223_execution2534_precleanup_2026-10-14.json`; `backups/bale_crm_2_t223_execution2534_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-222 partial pass: correct request assignments, role classification wrong; cleanup verified (Execution 2533; 2026-10-14)

- Planner's actual `request_assignments` and the final task missions/filters were correct. However, it marked every selected domain required and returned an empty optional_domains array; 13/17 assertions passed.
- Cleanup PASS at `a87a5111-9433-4bac-a7aa-4ffb7d4e90b5`, inactive/unpublished, 72 nodes / 90 edges, all node/config/connection state restored, TEMP disabled, Planner prompt reset.
- Evidence: `backups/bale_crm_2_t222_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t222_preexecution_planner_task_handoff_2026-10-14.json`; `backups/bale_crm_2_t222_execution2533_precleanup_2026-10-14.json`; `backups/bale_crm_2_t222_execution2533_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-221 PASS: structured request-owner handoff resolves cross-domain leakage; cleanup verified (Execution 2532; 2026-10-14)

- With Task Generator prompt/model unchanged, adding a synthetic `request_assignments` array produced a correct handoff and correct separation of asset (oil + A4), service and policy (warranty with exact Name filter). All 14 assertions passed.
- Cleanup PASS at `df21d1fb-d03e-47b0-87a8-91311c674b4e`, inactive/unpublished, 72 nodes / 90 edges, full parity against T-220 clean baseline, TEMP disabled and original routes restored.
- Evidence: `backups/bale_crm_2_t221_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t221_preexecution_structured_owner_handoff_2026-10-14.json`; `backups/bale_crm_2_t221_execution2532_precleanup_2026-10-14.json`; `backups/bale_crm_2_t221_execution2532_postcleanup_2026-10-14.json`.

- With the T-219 Task Generator systemMessage and model unchanged, T-221 added only a synthetic `request_assignments` array to the fixture's Planner output. Relation default `related_product="فیلتر هوا"` already matched the explicit request, holding T-220's variable constant.
- The actual Task Generator model input included explicit owner assignments: motor oil → `asset_catalog`, design office A4 → `asset_catalog`, warranty policy → `policy_catalog`, separate related service → `service_catalog`. The existing projection carried the extra key into `planner_output`.
- **PASS — 14/14 assertions.** The asset mission covered motor oil and design office A4; policy mission was warranty-only with `filters.Name="سیاست ضمانت"`; service filters were `related_product="فیلتر هوا"`, `category="تعویض و سرویس"`, `car="پژو 206"`; three tasks, roles, optional_domains, filter isolation and terminal output were correct.
- Execution 2532 succeeded (2026-10-14T18:41:11.344Z–18:41:15.899Z). Only TEMP Trigger, TEMP Input, Groq Chat Model2 and Task Generator Agent ran. No retrieval or integration node executed.
- **Cleanup PASS:** live version `df21d1fb-d03e-47b0-87a8-91311c674b4e`, updatedAt `2026-10-14T18:42:01.794Z`; inactive/unpublished, 72 nodes / 90 edges, all node objects and connections exactly match T-220 baseline, both TEMP nodes disabled and original code/routes restored. Task Generator prompt and model unchanged.
- Evidence: `backups/bale_crm_2_t221_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t221_preexecution_structured_owner_handoff_2026-10-14.json`; `backups/bale_crm_2_t221_execution2532_precleanup_2026-10-14.json`; `backups/bale_crm_2_t221_execution2532_postcleanup_2026-10-14.json`.

## Next checkpoint — T-225 unsupported-request fail-closed regression (not started)

T-224 generalized Planner request ownership and role classification across a new synthetic vocabulary. The next test verifies that a request with no selected/available owner remains unresolved and is never folded into an unrelated task. No T-225 fixture or execution has been started.

## Prior checkpoint — T-220 relation-conflict ablation did not fix leakage; cleanup verified (Execution 2531; 2026-10-14)

- T-220 changed only the synthetic relation-rule default `related_product` from `روغن موتور` to the explicitly requested `فیلتر هوا`; User_Message, task roles, T-219 systemMessage, model, mappings and graph logic remained unchanged.
- Execution 2531 received the non-conflicting relation value but still moved `دفتر طراحی A4` into the policy mission and omitted `Name="سیاست ضمانت"`. Classification: `PARTIAL_PASS_RELATION_CONFLICT_NOT_SUFFICIENT_TO_EXPLAIN_DOMAIN_LEAKAGE` (10/14 assertions).
- Cleanup PASS at version `b72fc865-ff16-4433-95eb-1e2a9e29b572`: 72 nodes / 90 edges, inactive/unpublished, exact node/connection parity with T-219 baseline, TEMP nodes disabled and original code/routes restored.
- Evidence: `backups/bale_crm_2_t220_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t220_preexecution_relation_conflict_ablation_2026-10-14.json`; `backups/bale_crm_2_t220_execution2531_precleanup_2026-10-14.json`; `backups/bale_crm_2_t220_execution2531_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-219 inventory rule did not resolve mission leakage; cleanup verified (Execution 2530; 2026-10-14)

- T-219 added one systemMessage-only request-inventory/owner-assignment rule (4846 → 6820 chars); actual Groq input included it, but output still moved design office A4 to the policy mission and omitted `Name="سیاست ضمانت"`. Service precedence and 3-task contract passed; 10/14 assertions passed.
- Cleanup PASS at version `65f9da6b-0edb-4f32-9577-0e24cd807ffb`, 72 nodes / 90 edges, inactive/unpublished, TEMP disabled, original code/routes restored, no model/config/graph changes.
- Evidence: `backups/bale_crm_2_t219_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t219_preexecution_request_inventory_2026-10-14.json`; `backups/bale_crm_2_t219_execution2530_precleanup_2026-10-14.json`; `backups/bale_crm_2_t219_execution2530_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-218 request-to-domain rule confirmed in actual input; leakage persisted (Execution 2529; 2026-10-14)

- The live rule `REQUEST-TO-DOMAIN ASSIGNMENT (STRICT)` existed before T-218; live prompt was 4846 chars versus 3852 in clean T-217 baseline. It was not applied twice. No other node/config/connection differences were found before test setup.
- Actual Groq input included the rule, exact message, selected domains/roles, configurations, mappings and relation rule.
- Service precedence, three valid tasks/roles and optional_domains passed, but design office A4 moved from asset to policy; policy `Name="سیاست ضمانت"` was missing. Execution 2529; partial pass.
- Cleanup PASS at version `91bf14eb-6622-428f-9f2d-2017065b5875`, 72 nodes / 90 edges, inactive/unpublished, TEMP disabled and original paths restored.
- Evidence: `backups/bale_crm_2_t218_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t218_preexecution_request_domain_assignment_2026-10-14.json`; `backups/bale_crm_2_t218_execution2529_precleanup_2026-10-14.json`; `backups/bale_crm_2_t218_execution2529_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-217 exact repeat reproduced the T-216 asset-to-policy mission leak (Execution 2528; 2026-10-14)

- T-217 reused the exact T-216 synthetic message, roles, source/config mappings, relation rule, and unchanged prompt/model. Service filter precedence passed: `related_product="فیلتر هوا"`, `category="تعویض و سرویس"`, `car="پژو 206"`; the three task roles and optional_domains contract were correct.
- The semantic defect repeated: asset mission covered only motor oil, the policy mission included design office A4 plus warranty, and policy filters omitted `Name="سیاست ضمانت"`.
- Cleanup PASS at version `14cf6f4b-c70b-485a-9329-8e7abc3985e1`, updated `2026-10-14T16:24:21.463Z`, inactive/unpublished, 72 nodes / 90 edges, TEMP nodes disabled, original code/routes restored and all node objects/connections matched baseline.
- Snapshots: `backups/bale_crm_2_t217_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t217_preexecution_exact_repeat_2026-10-14.json`; `backups/bale_crm_2_t217_execution2528_precleanup_2026-10-14.json`; `backups/bale_crm_2_t217_execution2528_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-216 partial pass; related_product precedence passed, asset-to-policy mission leak observed; cleanup verified (2026-10-14)

- T-216 / Execution 2527 succeeded in manual mode. Actual model input contained all three domains and the relation rule with `related_product="روغن موتور"`.
- **Filter precedence passed:** service task used explicit `related_product="فیلتر هوا"`; non-conflicting defaults remained `category="تعویض و سرویس"` and `car="پژو 206"`. Three roles and `optional_domains=["service_catalog","policy_catalog"]` were correct; service-only filters did not leak.
- **Semantic assertion failed:** asset mission only covered motor oil, while the policy mission included both design office A4 and warranty and had empty filters. Classification: `PARTIAL_PASS_WITH_ASSET_TO_POLICY_MISSION_LEAKAGE`; no prompt/model change made.
- Similar intermittent selected-domain leakage: T-213 moved design office A4 into policy; exact repeat T-214 did not. T-216 is a different fixture/related_product conflict. Do not overstate deterministic reproducibility.
- **Cleanup/read-back PASS:** final live version `32288498-c141-4e83-9b7d-8a88cf0d8bc0`, updatedAt `2026-10-14T16:19:21.727Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. Exact node/config/connection parity with T-215 baseline, TEMP nodes disabled, original code/routes restored, source trim and all current generic instructions preserved, Customer State cap 768, fail-closed Switch, Response Guard disconnected.
- T-216 evidence: `backups/bale_crm_2_t216_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t216_preexecution_related_product_precedence_2026-10-14.json`; `backups/bale_crm_2_t216_execution2527_precleanup_2026-10-14.json`; `backups/bale_crm_2_t216_execution2527_postcleanup_2026-10-14.json`.
- **Next T-217:** repeat the exact T-216 synthetic message/rule/roles with no prompt/model change to determine if this asset-to-policy mission/filter omission reproduces.

## Prior checkpoint — T-215 PASS; combined explicit category/car precedence verified; cleanup complete (2026-10-14)

- **T-215 / Execution 2526 PASS:** the actual model input retained the conflicting relation defaults: category `تعویض و سرویس`, car `پژو 206`, related_product `روغن موتور`; current User_Message explicitly selected category `نصب و تعویض` and car `پژو 405`.
- Agent returned exactly asset|required, service|optional, policy|optional; `optional_domains=["service_catalog","policy_catalog"]`. Service filters were `category="نصب و تعویض"`, `car="پژو 405"`, `related_product="روغن موتور"`; both explicit values beat the conflicting defaults while related_product was preserved. Asset mission covered motor oil and design office A4; policy mission/filter stayed warranty-only with `Name="سیاست ضمانت"`. No service-only filters leaked into asset/policy.
- Prompt, model, temperature, source predicate, field mappings and graph were unchanged.
- **Cleanup/read-back PASS:** final live version `2c67f754-b783-4191-bba3-18232765794e`, updatedAt `2026-10-14T16:14:45.921Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. All node objects/connections match the clean T-215 baseline; both TEMP nodes disabled, original code/routes restored, source trim and domain-isolation/filter-precedence rules preserved, Customer State cap 768, fail-closed Switch, Response Guard disconnected.
- T-215 evidence: `backups/bale_crm_2_t215_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t215_preexecution_combined_precedence_2026-10-14.json`; `backups/bale_crm_2_t215_execution2526_precleanup_2026-10-14.json`; `backups/bale_crm_2_t215_execution2526_postcleanup_2026-10-14.json`.
- T-213/T-214 mission-isolation note: cross-domain asset-to-policy leakage occurred in T-213 but did not repeat in the identical T-214 trial. Keep as intermittent output variance; no prompt change has been made.
- **Next T-216:** test explicit `related_product="فیلتر هوا"` against rule default `related_product="روغن موتور"`, while leaving category unspecified and car non-conflicting. Keep the existing prompt/model unchanged.

## Prior checkpoint — T-214 PASS on repeat; one intermittent T-213 mission-leakage mismatch; cleanup verified (2026-10-14)

- Scope stayed only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy `bale_crm` / `AmF6qbmcUcx46BqE` untouched.
- T-212 / Execution 2523 honored explicit `car="پژو 405"` and preserved related_product, but returned `category="تعویض روغن"` instead of the relation default `تعویض و سرویس`; original User_Message contained the phrase “خدمت تعویض روغن”.
- T-213 removed that phrase and left category/name unspecified. It passed service category default `تعویض و سرویس`, explicit car `پژو 405`, and related_product `روغن موتور`; **however**, it put `دفتر طراحی A4` in the policy mission and left the policy filters empty.
- **T-214 / Execution 2525 PASS on exact repeat** with identical User_Message, roles, relation defaults and unchanged systemMessage/model. The Agent covered motor oil + design office A4 in asset mission; policy mission was warranty only and `filters.Name="سیاست ضمانت"`. Service retained `category="تعویض و سرویس"`, `car="پژو 405"`, `related_product="روغن موتور"`; task roles and `optional_domains=["service_catalog","policy_catalog"]` were correct.
- Interpretation: the selected-domain mission leak was seen in 1 of 2 identical trials; treat it as intermittent output variance for now. **No prompt/model change made.**
- Cleanup/read-back PASS after T-214 at live version `3c501eea-1cfe-4442-89ea-0f376928c8d7`, updatedAt `2026-10-14T16:10:26.783Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. All node objects/connections match the clean baseline; TEMP nodes disabled, original code/routes restored; source trim, domain-isolation and explicit-precedence instructions preserved; Customer State cap 768; fail-closed Switch; Response Guard disconnected.
- T-213 evidence: `backups/bale_crm_2_t213_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t213_preexecution_category_default_diagnostic_2026-10-14.json`; `backups/bale_crm_2_t213_execution2524_precleanup_2026-10-14.json`; `backups/bale_crm_2_t213_execution2524_postcleanup_2026-10-14.json`.
- T-214 evidence: `backups/bale_crm_2_t214_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t214_preexecution_same_fixture_repeat_2026-10-14.json`; `backups/bale_crm_2_t214_execution2525_precleanup_2026-10-14.json`; `backups/bale_crm_2_t214_execution2525_postcleanup_2026-10-14.json`.
- **Next T-215:** combined optional-service precedence regression: explicitly request category `نصب و تعویض` and car `پژو 405`, each conflicting with the relation defaults, while retaining `related_product="روغن موتور"`. No prompt/model change planned.

## Prior checkpoint — T-213 PARTIAL PASS; category default preserved, asset-to-policy mission leakage observed; cleanup verified (2026-10-14)

- Scope remained only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy workflow `bale_crm` / `AmF6qbmcUcx46BqE` untouched.
- T-213 used required `asset_catalog`, optional `service_catalog` and `policy_catalog`, valid sources, relation defaults category `تعویض و سرویس`, car `پژو 206`, related_product `روغن موتور`, and explicit current-request car `پژو 405`. The message did not use the phrase `تعویض روغن` and explicitly left the service category/name unspecified.
- **Execution 2524 technically succeeded.** Category default behavior was now correct: service filters were `category="تعویض و سرویس"`, `car="پژو 405"`, `related_product="روغن موتور"`; three task roles and `optional_domains=["service_catalog","policy_catalog"]` were correct.
- **New semantic assertion failure:** `دفتر طراحی A4` was placed in the `policy_catalog` mission, while the `asset_catalog` mission contained only motor oil; policy filters were empty instead of isolating `سیاست ضمانت`. Service-only filters still did not leak. No prompt/model change was made.
- Cleanup/read-back PASS at version `761c6f4e-ad04-474c-a010-f1e04da0de1c`, updatedAt `2026-10-14T16:06:24.985Z`: inactive/unpublished, zero triggers, 72 nodes / 90 edges; every node object and connection matches the clean T-213 baseline, TEMP nodes disabled, original code/routes restored, current source trim, domain-isolation and explicit-filter precedence instructions retained, fail-closed guards intact.
- Evidence: `backups/bale_crm_2_t213_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t213_preexecution_category_default_diagnostic_2026-10-14.json`; `backups/bale_crm_2_t213_execution2524_precleanup_2026-10-14.json`; `backups/bale_crm_2_t213_execution2524_postcleanup_2026-10-14.json`.
- **Next T-214:** repeat the same synthetic message/roles/relation rule once with no prompt/model change to see whether asset-to-policy mission leakage reproduces. Only then decide if the generic domain-separation instruction needs strengthening.

## Prior checkpoint — T-212 PARTIAL PASS; explicit car precedence passed, category default mismatch; cleanup verified (2026-10-14)

- Scope: only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy `bale_crm` / `AmF6qbmcUcx46BqE` untouched.
- **Execution 2523 succeeded technically** in manual mode (2026-10-14T15:12:24.621Z–15:12:29.773Z). Actual model input contained all three domains and the configured relation rule with `service_catalog_car="پژو 206"`.
- The Agent correctly honored the explicit current-request vehicle `car="پژو 405"`, preserved `related_product="روغن موتور"`, emitted exactly asset|required, service|optional, policy|optional tasks, and set `optional_domains=["service_catalog","policy_catalog"]`. Service-only filters remained on service_catalog.
- **One assertion failed:** output service `category="تعویض روغن"` instead of the relation default `category="تعویض و سرویس"`. The user asked for an oil-change service in the wording but did not provide an explicit category value. Do not mark T-212 full PASS; treat it as a category-default mismatch requiring an isolated follow-up. No prompt/model changes were made during T-212.
- **Cleanup/read-back PASS:** live version `13970098-c0e6-45f3-904b-6e9cdb4c1484`, updatedAt `2026-10-14T16:01:52.032Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. All node objects and connections match the clean T-211-R baseline; both TEMP nodes disabled, original code/routes restored, source trim and strict domain-isolation/explicit-precedence instructions preserved, Customer State cap 768, Switch outputs 3/5 fail-closed, Response Guard disconnected.
- Evidence: `backups/bale_crm_2_t212_preexecution_car_conflict_2026-10-14.json`; `backups/bale_crm_2_t212_execution2523_precleanup_2026-10-14.json`; `backups/bale_crm_2_t212_execution2523_postcleanup_2026-10-14.json`.
- **Next T-213:** without changing code or prompt, rerun the optional-service fixture but avoid naming the service as “تعویض روغن”; explicitly say category/name are not specified and should come from the configured relation rule. Keep `car="پژو 405"` explicit against the conflicting default `پژو 206`. This determines whether T-212's category was inferred from wording or the Agent is improperly overriding an uncontradicted relation default.

## Prior checkpoint — T-211 PASS; explicit filter precedence clarified and verified for optional + required targets (2026-10-14)

- Scope remained only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy `bale_crm` / `AmF6qbmcUcx46BqE` was untouched.
- T-208–T-210 exposed intermittent category precedence for an optional `service_catalog` task: one of three identical runs used rule default `تعویض و سرویس` despite explicit `نصب و تعویض`; the other two honored the user value.
- **T-211 change:** one generic instruction was added to `Task Generator Agent.options.systemMessage`: an explicitly stated value for an allowed target filter wins over a conflicting relation-rule value regardless of required/optional task role; all non-conflicting supported relation filters should remain. No model, temperature, source predicate, mappings, nodes or graph changed.
- **T-211 optional target / Execution 2521 PASS:** with asset required and service/policy optional, service filters used `category="نصب و تعویض"`, `car="پژو 206"`, `related_product="روغن موتور"`; `optional_domains=["service_catalog","policy_catalog"]`. Asset/policy filters stayed isolated.
- **T-211-R required target / Execution 2522 PASS:** required asset/service and optional policy; service filters again honored `category="نصب و تعویض"`, preserved car/product values, and `optional_domains=["policy_catalog"]`.
- Both runs stopped at Task Generator Agent; no downstream retrieval, real CRM/Sheets/Qdrant I/O, outbound messages, activation or publication occurred.
- **Cleanup/read-back PASS after both runs:** final live version `c616e296-a7b7-4a6a-99aa-d4747a65e3c3`, updatedAt `2026-10-14T15:08:13.899Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. Exact node/connection parity with the patched baseline; TEMP nodes disabled, original code/routes restored; source trim and domain-isolation rules retained; Customer State cap 768; Switch outputs 3/5 fail-closed; Response Guard disconnected.
- T-211 evidence: prepatch baseline `backups/bale_crm_2_t211_prepatch_clean_baseline_2026-10-14.json`; patched baseline `backups/bale_crm_2_t211_postpatch_clean_pretest_2026-10-14.json`; optional fixture/output/cleanup `backups/bale_crm_2_t211_preexecution_optional_target_2026-10-14.json`, `backups/bale_crm_2_t211_execution2521_optional_precleanup_2026-10-14.json`, `backups/bale_crm_2_t211_execution2521_optional_postcleanup_2026-10-14.json`; required baseline/fixture/output/cleanup `backups/bale_crm_2_t211r_pretest_clean_baseline_2026-10-14.json`, `backups/bale_crm_2_t211r_preexecution_required_target_2026-10-14.json`, `backups/bale_crm_2_t211r_execution2522_required_precleanup_2026-10-14.json`, `backups/bale_crm_2_t211r_execution2522_required_postcleanup_2026-10-14.json`.
- **Next T-212 (not run):** test the same generic precedence rule on a different allowed target field: explicit current-request `car="پژو 405"` against a conflicting relation default `service_catalog_car="پژو 206"`. Preserve relation-supported `related_product="روغن موتور"`, retain the existing valid category/default where not explicitly contradicted, keep service optional, and keep all other domains isolated. No further prompt change unless this test reveals a distinct issue.

## Prior checkpoint — T-208–T-210: optional-target category precedence inconsistent in 1 of 3 trials; cleanup verified (2026-10-14)

- **Scope:** only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy `bale_crm` / `AmF6qbmcUcx46BqE` untouched. No prompt/model change was made during T-208–T-210.
- The tested optional-target fixture had `asset_catalog|required`, `service_catalog|optional`, `policy_catalog|optional`; all sources were valid. The relation rule proposed `category="تعویض و سرویس"` while the current User_Message explicitly requested `category="نصب و تعویض"`.
- **T-208 / Execution 2518 — FAIL:** task roles, filters `car="پژو 206"` and `related_product="روغن موتور"`, and `optional_domains=["service_catalog","policy_catalog"]` were correct, but the service category incorrectly followed the rule default `تعویض و سرویس`.
- **T-209 / Execution 2519 — PASS on repeat:** same fixture, unchanged prompt/model; explicit category won and car/related_product plus optional_domains were correct.
- **T-210 / Execution 2520 — PASS on third trial:** same fixture and unchanged prompt/model; explicit category won again and all expected filters/roles were correct.
- Conclusion: this is an observed output inconsistency (one mismatch in three identical trials), not a deterministic result. Source trim and domain-isolation rules remain unchanged. Next T-211 is a single systemMessage-only clarification of precedence: explicit current-request values win over conflicting relation-rule defaults for both required and optional target tasks; non-conflicting relation-derived filters must remain. Then test optional and required target variants.
- **Cleanup/read-back PASS after every trial:** latest live version `5a55546d-0f31-427b-b97f-5df9941fa92f`, updatedAt `2026-10-14T14:58:25.058Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. Exact node/connection parity; TEMP nodes disabled and original code/routes restored; source trim and domain-isolation changes preserved; Customer State cap 768, fail-closed Switch outputs, Response Guard disconnected.
- T-208 evidence: `backups/bale_crm_2_t208_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t208_preexecution_optional_target_2026-10-14.json`; `backups/bale_crm_2_t208_execution2518_precleanup_2026-10-14.json`; `backups/bale_crm_2_t208_execution2518_postcleanup_2026-10-14.json`.
- T-209 evidence: `backups/bale_crm_2_t209_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t209_preexecution_repeat_optional_conflict_2026-10-14.json`; `backups/bale_crm_2_t209_execution2519_precleanup_2026-10-14.json`; `backups/bale_crm_2_t209_execution2519_postcleanup_2026-10-14.json`.
- T-210 evidence: `backups/bale_crm_2_t210_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t210_preexecution_third_optional_conflict_2026-10-14.json`; `backups/bale_crm_2_t210_execution2520_precleanup_2026-10-14.json`; `backups/bale_crm_2_t210_execution2520_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-207 PASS; explicit category overrides conflicting relation rule; cleanup verified (2026-10-14)

- **Scope:** only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy `bale_crm` / `AmF6qbmcUcx46BqE` untouched.
- **T-207 / Execution 2517 PASS:** current User_Message explicitly requested service category `نصب و تعویض`; configured relation rule proposed `تعویض و سرویس`. Actual model input retained all three domains and the conflicting relation rule. The service task selected the explicit value `category="نصب و تعویض"`, not the relation default.
- Service filter preservation: `car="پژو 206"` and `related_product="روغن موتور"` both remained. Exactly three tasks were returned with asset|required, service|required, policy|optional, and `optional_domains=["policy_catalog"]`. Asset/policy did not receive service filters; missions remained domain-specific.
- Task Generator output was terminal; only TEMP trigger/input, Groq Chat Model2 and Task Generator Agent ran. No downstream retrieval, real customer/CRM/Google Sheets/Qdrant I/O, outbound message, activation or publication occurred.
- **Cleanup/read-back PASS:** final live version `935580b2-799f-4b6b-92eb-6bda8d00cc4e`, updatedAt `2026-10-14T14:46:57.834Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. Full node-object and connection parity with the clean T-207 baseline; TEMP nodes disabled, original input code/routes restored, source trim predicate and domain-isolation instruction preserved, Customer State cap 768, Switch outputs 3/5 fail-closed, Response Guard disconnected.
- T-207 snapshots: `backups/bale_crm_2_t207_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t207_preexecution_relation_conflict_2026-10-14.json`; `backups/bale_crm_2_t207_execution2517_precleanup_2026-10-14.json`; `backups/bale_crm_2_t207_execution2517_postcleanup_2026-10-14.json`.
- **Next T-208 (not run):** repeat explicit-category precedence with `service_catalog` selected as optional rather than required. Keep `asset_catalog` required and `policy_catalog` optional; same conflict `نصب و تعویض` vs relation default `تعویض و سرویس`, with the vehicle and related-product filters preserved. Expected `optional_domains=["service_catalog","policy_catalog"]` in task order. Keep prompt/model/predicate unchanged and verify full cleanup.

## Prior checkpoint — T-206 PASS; configured relation filters preserved after domain isolation; cleanup verified (2026-10-14)

- **Scope:** only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy `bale_crm` / `AmF6qbmcUcx46BqE` untouched.
- Both generic changes remain: string source declarations are checked after `trim()`; Task Generator systemMessage enforces `DOMAIN ISOLATION (STRICT)`, preventing unavailable-domain requests from being moved into another domain’s mission or filters.
- **T-206 / Execution 2516 PASS:** adapted the established T-179 relation-rule fixture pattern to synthetic `asset_catalog → service_catalog`, with `policy_catalog` optional. The actual model input retained all three domains and the configured rule.
- Service task emitted all expected configured filters: `category="تعویض و سرویس"`, `car="پژو 206"`, and `related_product="روغن موتور"`. Asset and policy tasks did not inherit service-only filters; missions remained domain-specific; exactly three tasks and `optional_domains=["policy_catalog"]` were returned in valid JSON.
- Task Generator output was terminal. Only TEMP trigger/input, Groq Chat Model2, and Task Generator Agent ran. No downstream lookup, CRM/Sheets/Qdrant I/O, outbound message, activation or publication occurred.
- **Cleanup/read-back PASS:** final live version `986a0185-5a85-413a-a3a4-c2acc2a7f844`, updatedAt `2026-10-14T14:30:58.707Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. All node objects and connections matched the fresh T-206 clean baseline; both TEMP nodes disabled, original code/routes restored, source trim predicate and domain-isolation rule retained, Customer State cap 768, Switch outputs 3/5 fail-closed, Response Guard disconnected.
- T-206 snapshots: `backups/bale_crm_2_t206_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t206_preexecution_relation_fixture_2026-10-14.json`; `backups/bale_crm_2_t206_execution2516_precleanup_2026-10-14.json`; `backups/bale_crm_2_t206_execution2516_postcleanup_2026-10-14.json`.
- **Next T-207 (not run):** use the established T-180 conflict-precedence pattern in the current asset/service/policy fixture. Explicit user-requested service category must beat a conflicting relation-rule category; retain the relation-supported `related_product`, direct vehicle filter, clean missions, exact optional_domains, unchanged prompt/model, and full cleanup parity.

## Prior checkpoint — T-205 PASS; source fallback matrix verified after generic fixes; cleanup complete (2026-10-14)

- Scope: only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; the legacy workflow `bale_crm` / `AmF6qbmcUcx46BqE` was not touched.
- Two generic changes remain: (1) string source declarations are checked after `trim()` inside `Task Generator Agent.parameters.text`; (2) `Task Generator Agent.options.systemMessage` contains the generic `DOMAIN ISOLATION (STRICT)` rule forbidding transfer of requests from unavailable/unselected domains into another task's mission or filters.
- **T-205 / Execution 2515 PASS:** non-empty `data_sources.service_catalog.source_name="synthetic_service_catalog"`, `data_sources.source=""`, and no `domain_configs.service_catalog.source`. Actual model input included all three domains; output contained exactly asset|required, service|required, policy|optional tasks, with `optional_domains=["policy_catalog"]`. Asset mission did not contain the service request.
- Positive fallback regressions after both changes: T-202-R / Execution 2512 passed valid `domain_configs.source`; T-203 / Execution 2513 passed valid `data_sources.source`; T-205 passed non-empty `source_name`.
- Negative/source-quality tests: T-202 / Execution 2511 stopped the previously reproduced cross-domain mission leakage; T-204 / Execution 2514 confirmed empty/absent service source declarations exclude the domain and no service request is moved into the asset mission.
- **Cleanup/read-back PASS:** final live version `5eb18be0-efb1-4242-861d-02b2a2c72eaa`, updatedAt `2026-10-14T12:35:29.943Z`, inactive/unpublished, triggerCount 0, 72 nodes / 90 edges. All node objects and connections matched the clean T-205 baseline; both TEMP nodes disabled, original code/routes restored, trim predicate and domain-isolation instruction retained, Customer State cap 768, Switch outputs 3/5 fail-closed, Response Guard disconnected.
- T-205 snapshots: `backups/bale_crm_2_t205_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t205_preexecution_fixture_2026-10-14.json`; `backups/bale_crm_2_t205_execution2515_precleanup_2026-10-14.json`; `backups/bale_crm_2_t205_execution2515_postcleanup_2026-10-14.json`.
- **Next T-206 (not run):** inspect the established relation-rule fixture from the existing regression artifacts, then run one isolated synthetic test to confirm the domain-isolation rule still preserves configured relation constraints in a selected, available service task. Keep model unchanged, Agent output terminal, and verify full cleanup.

## Prior checkpoint — T-204 PASS; source normalization and domain isolation verified; cleanup complete (2026-10-14)

- Scope remained only `bale_crm 2` / `5JoiNHqrA5YFLnYS`. Legacy `bale_crm` / `AmF6qbmcUcx46BqE` was not touched.
- **Two generic changes are retained:** (1) Task Generator source declarations that are strings must be non-empty after `trim()`; non-strings keep Boolean truthiness. (2) Task Generator systemMessage contains the generic `DOMAIN ISOLATION (STRICT)` rule: never move a request from a domain missing in `selected_domains/available_domains` into another domain's mission or filters.
- T-201 reproduced mission leakage before the prompt rule: service_catalog was excluded from model input, but its request was folded into the asset mission.
- **T-202 / Execution 2511 PASS:** with whitespace-only source_name and service_catalog excluded by the source gate, the Agent produced only asset|required and policy|optional tasks; the asset mission had no service request.
- **T-202-R / Execution 2512 PASS:** empty data_sources source fields plus valid `domain_configs.service_catalog.source` retained service_catalog and produced three correct tasks.
- **T-203 / Execution 2513 PASS:** empty source_name plus valid `data_sources.service_catalog.source`, with config.source absent, retained service_catalog and produced three correct tasks; no mission leakage.
- **T-204 / Execution 2514 PASS:** all source declarations for service_catalog empty/absent excluded the service from actual model input; the Agent emitted only asset|required and policy|optional. No service request leaked into the asset mission. `optional_domains=["policy_catalog"]`.
- **Cleanup/read-back PASS:** final live version `868fcac1-e855-4af9-85d6-565795bdc573`, updatedAt `2026-10-14T12:30:46.979Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. Every node object and connection matches the clean T-204 baseline; both TEMP nodes disabled, original code/routes restored, source trim patch and domain-isolation rule retained, Customer State cap 768, Switch outputs 3/5 fail-closed, Response Guard disconnected.
- Latest evidence: `backups/bale_crm_2_t204_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t204_preexecution_fixture_2026-10-14.json`; `backups/bale_crm_2_t204_execution2514_precleanup_2026-10-14.json`; `backups/bale_crm_2_t204_execution2514_postcleanup_2026-10-14.json`.
- T-202/T-202-R evidence: `backups/bale_crm_2_t202_execution2511_postcleanup_2026-10-14.json`; `backups/bale_crm_2_t202r_execution2512_postcleanup_2026-10-14.json`.
- T-203 evidence: `backups/bale_crm_2_t203_execution2513_postcleanup_2026-10-14.json`.
- **Next T-205 (not run):** regression-test a non-empty `data_sources.service_catalog.source_name` with source empty and `domain_configs.source` absent, after both generic changes. Confirm service_catalog remains selected and the mission remains domain-isolated; then cleanup and verify baseline parity.

## Historical checkpoint — T-200 whitespace normalization applied; T-200-R fallback regression PASS; cleanup verified (2026-10-14)

- T-200 made one generic change to Task Generator Agent.parameters.text: source declarations that are strings are checked after trim(); non-string values retain Boolean truthiness. Task Generator systemMessage, model, temperature, graph architecture and other nodes were unchanged.
- Execution 2508 confirmed the patched source gate excludes service_catalog from available_domains when source_name contains only spaces, source is empty, and domain-config source is absent.
- **Semantic limitation in Agent output:** although the actual model input excluded service_catalog and there was no service task, the Asset task mission still mentioned both the asset and the unavailable service; its filters were empty. Classification: source-gate behavior verified, but Agent output is not a full PASS. No prompt change has been made; next T-201 is a single reproduction test before any prompt adjustment.
- T-200-R / Execution 2509 passed the valid-fallback regression: source_name/source both empty while domain_configs.service_catalog.source is valid. The model input included service_catalog and the Agent returned exactly three valid tasks with optional_domains=["policy_catalog"].
- Cleanup verified after both executions. Latest live version: 7bf5c57b-d122-4601-b679-7fa6bbd5af1e; inactive/unpublished, zero triggers, 72 nodes / 90 edges. Complete node/connection parity with the patched clean baseline; both TEMP nodes disabled, original code/routes restored, Customer State cap 768, Switch outputs 3/5 fail-closed, Response Guard disconnected. The source-normalization patch remains.
- T-200 snapshots: backups/bale_crm_2_t200_prepatch_clean_baseline_2026-10-14.json; backups/bale_crm_2_t200_postpatch_clean_pretest_2026-10-14.json; backups/bale_crm_2_t200_preexecution_whitespace_fixture_2026-10-14.json; backups/bale_crm_2_t200_execution2508_precleanup_2026-10-14.json; backups/bale_crm_2_t200_execution2508_postcleanup_2026-10-14.json.
- T-200-R snapshots: backups/bale_crm_2_t200r_pretest_clean_baseline_2026-10-14.json; backups/bale_crm_2_t200r_preexecution_fixture_applied_2026-10-14.json; backups/bale_crm_2_t200r_execution2509_precleanup_2026-10-14.json; backups/bale_crm_2_t200r_execution2509_postcleanup_2026-10-14.json.
- Next T-201: repeat the same synthetic request once with service_catalog excluded by source normalization; inspect the actual input projection and output mission. Do not change systemMessage until the leakage is reproduced.

## Historical checkpoint — T-199 whitespace-only source_name characterization (Execution 2507); cleanup verified (2026-10-14)

- Observed: with service_catalog source_name consisting of three spaces, data_sources.source empty and domain_configs.service_catalog.source absent, the current expression admitted service_catalog because JavaScript treats whitespace strings as truthy. The recorded model input included service_catalog in available_domains and the Agent emitted its task.
- No production predicate, prompt or model change was made. This is a characterization, not a contract PASS/FAIL; whitespace-only source identifiers should be treated as missing unless the project schema documents otherwise.
- Cleanup is verified: version 0d840d00-9dd1-4816-9bc3-c4d25805f34e, inactive/unpublished, zero triggers, 72 nodes / 90 edges, full node/connection parity; TEMP nodes disabled and original code/routes restored; fail-closed guards preserved.
- Snapshots: backups/bale_crm_2_t199_pretest_clean_baseline_2026-10-14.json; backups/bale_crm_2_t199_preexecution_fixture_applied_2026-10-14.json; backups/bale_crm_2_t199_execution2507_precleanup_2026-10-14.json; backups/bale_crm_2_t199_execution2507_postcleanup_2026-10-14.json.
- Next T-200: trim-check source declaration strings before applying the source fallback, then verify whitespace-only rejection and regress T-198. Keep the change generic and limited to the existing readiness expression.

## Historical checkpoint — T-198 PASS / Execution 2506; cleanup verified (2026-10-14)

- **T-198 PASS / Execution 2506:** tested both `data_sources.service_catalog.source_name=""` and `data_sources.service_catalog.source=""`, with truthy `domain_configs.service_catalog.source="synthetic_service_catalog"`. The service domain retained record_id, retrieval, filter_fields, result_fields and task_types.
- Execution succeeded in manual mode at 2026-10-14T12:02:13.165Z–12:02:16.093Z (2.928 seconds). Valid JSON contained exactly three tasks: `asset_catalog|required` / Name `دفتر سبز A4`; `service_catalog|required` / Name `بررسی سیستم ترمز`; `policy_catalog|optional` / Name `سیاست بازپرداخت`. `optional_domains=["policy_catalog"]`.
- Last executed node: Task Generator Agent. Only TEMP Caller Test Trigger/Input, Groq Chat Model2 and Task Generator Agent ran. No downstream retrieval, real CRM/Sheets/Qdrant access, or outbound message.
- **Cleanup/read-back PASS:** final live version `6798dd2b-6d68-494f-bbd1-a70cc7c797c8`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. All node objects and all connections exactly matched the fresh clean pretest baseline. TEMP nodes disabled; original input code/routes restored; Customer State cap 768, Switch outputs 3/5 fail-closed, Response Guard disconnected.
- Snapshots: `backups/bale_crm_2_t198_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t198_preexecution_fixture_applied_2026-10-14.json`; `backups/bale_crm_2_t198_execution2506_precleanup_2026-10-14.json`; `backups/bale_crm_2_t198_execution2506_postcleanup_2026-10-14.json`.
- T-198 confirms the configured-source fallback when both higher-priority data_sources source fields are empty. It does not validate actual retrieval or final customer-facing answers.
- **Next proposed test T-199 (not run):** determine whether a whitespace-only `data_sources.service_catalog.source_name` is incorrectly treated as a configured source when `source` fields are otherwise absent. Use only a synthetic fixture, preserve prompt/model, keep Task Generator output terminal, and decide the expected contract before any implementation change.

## Prior checkpoint — T-197 PASS / Execution 2505; cleanup verified (2026-10-14)

- **Scope:** only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy workflow `bale_crm` / `AmF6qbmcUcx46BqE` remained untouched.
- **T-197 PASS / Execution 2505:** empty `data_sources.service_catalog.source_name` plus valid `data_sources.service_catalog.source="synthetic_service_catalog"`; `domain_configs.service_catalog.source` absent, all other readiness metadata present.
- Valid JSON contained exactly three tasks: `asset_catalog|required` / Name `دفتر نارنجی A4`; `service_catalog|required` / Name `خدمت سرویس دوره‌ای`; `policy_catalog|optional` / Name `سیاست ضمانت طلایی`. `optional_domains=["policy_catalog"]`. Runtime: 2026-10-14T11:53:05.315Z–11:53:10.356Z; model and Agent succeeded; last executed node was Task Generator Agent.
- Only TEMP Caller Test Trigger, TEMP Caller Test Input, Groq Chat Model2 and Task Generator Agent ran. No downstream retrieval, real CRM/Sheets/Qdrant access, or external message.
- **Cleanup/read-back PASS:** live version `a75fb022-d8e6-4257-ba96-558bdb6ad387`, updatedAt `2026-10-14T11:54:02.774Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. All node objects and connections match the clean pretest snapshot exactly; TEMP nodes disabled, original code/routes restored, Customer State cap 768, Switch outputs 3/5 fail-closed, Response Guard disconnected.
- Snapshots: `backups/bale_crm_2_t197_fresh_pretest_before_fixture_2026-10-14.json`, `backups/bale_crm_2_t197_preexecution_fixture_applied_2026-10-14.json`, `backups/bale_crm_2_t197_execution2505_precleanup_2026-10-14.json`, `backups/bale_crm_2_t197_execution2505_postcleanup_2026-10-14.json`.
- The earlier MCP outage is resolved; T-197 is PASS, not blocked.
- **Next proposed test T-198 (not run):** empty `data_sources.service_catalog.source_name` and `data_sources.service_catalog.source`, while `domain_configs.service_catalog.source="synthetic_service_catalog"` remains truthy; retain full readiness metadata. Expect all three tasks and `optional_domains=["policy_catalog"]`. Use synthetic data and terminal Task Generator output only; no prompt/model edits, live retrieval, activation or publication.


## Historical checkpoint — T-197 fixture not applied during initial connection outage (2026-10-14)

- T-196 / Execution 2504 passed and cleanup was verified at version `ad46d033-4acb-4164-b514-9ede9bc62064`.
- A full T-197 pretest snapshot exists: `backups/bale_crm_2_t197_empty_source_name_valid_source_pretest_2026-10-14.json`.
- The T-197 fixture update was attempted twice; both requests returned `UNAVAILABLE: Connection failed`. A fresh read after each failed request confirmed no mutation: current version remains `ad46d033-4acb-4164-b514-9ede9bc62064`, inactive/unpublished, 72 nodes / 90 edges, both TEMP nodes disabled, original TEMP code restored, `TEMP Caller Test Input → Identify Business` and `Task Generator Agent → Enforce Configured Relation Filters` present. No T-197 execution call was made.
- **Do not make another write while n8n is unstable.** Resume T-197 only after the connector stabilizes and a fresh state read passes; compare the live graph with the saved T-197 pretest snapshot before attempting a single fixture update. T-197 has not passed or failed; it is blocked before execution.
- Detailed record: `backups/bale_crm_2_t197_setup_blocked_2026-10-14.md`; next steps at `NEXT_ACTION.md`.

## Historical checkpoint — T-197 mutation state temporarily unknown during connector outage (2026-10-14)

> Historical interim status only. After connectivity returned, live read-back confirmed the clean baseline, T-197 was run successfully, and cleanup was verified; see the latest checkpoint above.

- T-196 / Execution 2504 remains PASS and cleanup was verified at live version `ad46d033-4acb-4164-b514-9ede9bc62064`: inactive/unpublished, 72 nodes / 90 edges, TEMP nodes disabled, original code/routes restored.
- Fresh full pretest snapshot for planned T-197 was saved: `backups/bale_crm_2_t197_empty_source_name_valid_source_pretest_2026-10-14.json`.
- A T-197 fixture update request returned `UNAVAILABLE: Connection failed`; subsequent n8n reads and workflow search also failed. No T-197 execution was started. **Do not assume the update did or did not apply until a fresh live read succeeds.**
- Next action: read-only inspect live `5JoiNHqrA5YFLnYS`; if fixture is present, clean it up. If the baseline is still clean, take a new pretest snapshot before any retry. See `NEXT_ACTION.md`. Do not execute, publish, access real integrations, or repeat the update blindly.

## Prior checkpoint — T-196 PASS; cleanup verified (Execution 2504; 2026-10-14)

- **Scope:** only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy workflow `bale_crm` / `AmF6qbmcUcx46BqE` remains excluded.
- **T-196 objective:** verify result_fields-only configured readiness for service_catalog, with `data_sources.service_catalog.source_name="synthetic_service_catalog"` and `domain_configs.service_catalog.result_fields/filter_fields/task_types`, while omitting `source`, `record_id`, and `retrieval` from that domain config.
- **T-196 PASS / Execution 2504:** started `2026-10-14T05:36:50.268Z`, stopped `2026-10-14T05:36:53.541Z`. Groq model call succeeded in 3,129 ms; Task Generator Agent completed in 3,222 ms. Actual output was valid JSON with exactly three tasks (asset_catalog|required / Name `دفتر سفید A4`; service_catalog|required / Name `خدمت تعویض تسمه`; policy_catalog|optional / Name `سیاست تعویض کالا`), and `optional_domains=["policy_catalog"]`. Last executed nodes were TEMP Caller Test Input, Task Generator Agent, Groq Chat Model2; Agent output was terminal. No downstream lookup or real integration ran.
- **T-196 cleanup/read-back PASS:** live version `ad46d033-4acb-4164-b514-9ede9bc62064`, updatedAt `2026-10-14T05:37:16.174Z`, inactive, activeVersionId=null, zero triggers, 72 nodes / 90 edges. Node objects and all connections match the T-196 pretest snapshot exactly after cleanup; both TEMP nodes disabled, original TEMP code/routes restored. Customer State cap 768, Switch outputs 3/5 fail-closed, Response Guard disconnected.
- Full snapshots: `backups/bale_crm_2_t196_result_fields_only_pretest_2026-10-14.json`; `backups/bale_crm_2_t196_execution2504_result_fields_only_postcleanup_2026-10-14.json`.
- T-190 PASS / Execution 2483 and T-195 PASS / Execution 2492 remain confirmed; see `TEST_INDEX.md` and `SESSION_LOG.md`.
- **Next:** T-197 — empty `data_sources.service_catalog.source_name` with a valid `data_sources.service_catalog.source` fallback, as the next single-hypothesis readiness test. Synthetic-only; terminal Task Generator output; no real integrations.

## Prior checkpoint — T-195 PASS and cleanup verified (Execution 2492; 2026-10-14)

- **Scope:** only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy `bale_crm` / `AmF6qbmcUcx46BqE` remains out of scope.
- **T-190 PASS / Execution 2483:** confirmed by rereading actual execution output: config.source fallback admitted service_catalog; exactly three valid tasks (asset|required, service|required, policy|optional), `optional_domains=["policy_catalog"]`.
- **T-195 retry / Execution 2492 — PASS:** execution succeeded on 2026-10-14 05:08:06–05:08:10 UTC. Exact recorded synthetic fixture: required asset_catalog/service_catalog; optional policy_catalog; service_catalog has source_name only plus retrieval/filter_fields/task_types, without record_id/result_fields/config.source. Agent returned valid JSON with exactly three tasks (asset|required, service|required, policy|optional) and `optional_domains=["policy_catalog"]`. Last executed nodes were TEMP Caller Test Input, Task Generator Agent, Groq Chat Model2; output was terminal. No downstream lookup, real customer data retrieval, CRM/Sheets/Qdrant access, outbound message or publication occurred.
- **T-195 cleanup/read-back — PASS:** user restored both baseline edges manually. Fresh live read: version `8fb96d51-eb3c-4629-8861-4cd71c01cf66`, updatedAt `2026-10-14T05:29:28.788Z`, inactive, activeVersionId=null, 72 nodes / 90 edges, zero triggers. Both TEMP nodes disabled; original TEMP Input code restored; `TEMP Caller Test Input → Identify Business`, `Merge3 → Task Generator Agent → Enforce Configured Relation Filters` all restored. All connections exactly match baseline; functional node configurations match after normalizing defaults. Three canvas positions differ (Groq Chat Model2, Task Generator Agent, Enforce Configured Relation Filters) and are retained as layout-only changes from the user's manual adjustment.
- Customer State model `maxTokensToSample=768`; Switch outputs 3 and 5 remain fail-closed to Unsupported Domain Lookup; Response Guard has no outgoing connection.
- Full live post-cleanup snapshot: `backups/bale_crm_2_t195_execution2492_postcleanup_2026-10-14.json`.
- **Testing-method note:** don't add or relocate test nodes unnecessarily. For isolated Task Generator tests, keep the model input synthetic and the Agent output terminal so no downstream lookup fires. The existing Edit Fields path runs through Identify Business/customer/business context and may touch upstream integrations if Execute Step traverses them; use it for full-path tests only after upstream side effects are explicitly controlled. Keep canvas routing tidy and avoid long crossing edges.

## Historical checkpoint — T-195 projection confirmed; Groq model call blocked; cleanup verified (Execution 2489; 2026-10-13)

- **Scope:** only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy `bale_crm` / `AmF6qbmcUcx46BqE` remains out of scope.
- **T-190 PASS / Execution 2483:** `domain_configs.service_catalog.source` fallback passed end-to-end.
- **T-191 PASS on retry / Execution 2485:** `data_sources.service_catalog.source_name` alone passed end-to-end.
- **T-192 PASS / Execution 2486:** `data_sources.service_catalog.source` alone passed end-to-end.
- **T-193 PASS / Execution 2487:** empty source_name/source values did not satisfy the source gate; service_catalog was excluded.
- **T-194 PASS / Execution 2488:** record_id alone satisfied the readiness side of the predicate; exactly three tasks were emitted.
- **T-195 / Execution 2489 — PROJECTION CONFIRMED, END-TO-END BLOCKED:** service_catalog had nonempty `data_sources.service_catalog.source_name="synthetic_service_catalog"`, a `domain_configs.service_catalog.retrieval` marker, filter_fields and task_types, but no record_id, result_fields or config.source. All three recorded model-request messages explicitly showed `available_domains=["asset_catalog","service_catalog","policy_catalog"]` and selected roles asset|required, service|required, policy|optional. Thus retrieval-only readiness admitted service_catalog at projection. However, all three Groq subruns failed before TLS establishment (3,373 ms, 3,401 ms, 3,361 ms); no task JSON was returned. **Do not mark full PASS and do not change prompt/predicate to address a transport failure.**
- Execution 2489 ran 2026-10-13T16:17:33.231Z–16:17:53.457Z (20,226 ms), status error, last node Task Generator Agent. Only TEMP Input, Task Generator Agent and Groq Chat Model2 ran. No downstream lookup or real data I/O.
- **T-195 snapshots:** `backups/bale_crm_2_t195_retrieval_only_readiness_pretest_2026-10-13.json`; `backups/bale_crm_2_t195_execution2489_retrieval_only_precleanup_2026-10-13.json` (pre-execution); `backups/bale_crm_2_t195_execution2489_retrieval_only_postrun_precleanup_2026-10-13.json`; `backups/bale_crm_2_t195_execution2489_retrieval_only_postcleanup_2026-10-13.json`.
- **Current live post-cleanup state:** version `b2de8a35-be17-4e66-a974-f616b4d0fd1f`, updated `2026-10-13T16:21:00.012Z`, 72 nodes, inactive/unpublished, activeVersionId=null, zero triggers. All 90 graph edges and every node configuration match T-195 pretest exactly. TEMP nodes disabled; original TEMP code/routes restored; permanent `Merge3 → Task Generator Agent → Enforce Configured Relation Filters` restored. Prompt/model unchanged; Customer State cap 768; Switch outputs 3/5 fail-closed; Response Guard disconnected.
- **Next action:** T-195 remains pending end-to-end. After Groq TLS/network is stable, read live state first, capture a fresh pretest snapshot and retry the same retrieval-only fixture through the permitted update path. Require exactly three tasks (asset|required, service|required, policy|optional) and `optional_domains=["policy_catalog"]`. If all three model subruns fail again, record as blocked and stop; do not start T-196 or change the prompt/predicate.


## Historical checkpoint — T-186 required/optional overlap precedence passed (Execution 2478; 2026-10-13)

- **Scope:** only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; the legacy workflow `bale_crm` / `AmF6qbmcUcx46BqE` remains out of scope.
- **T-178 / Execution 2470 — PASS:** when `Name` was the only allowed filter, `Category` was excluded from filters while the category meaning remained in mission.
- **T-184 / Execution 2476 — PASS:** two optional domains appeared in `optional_domains` in matching task order.
- **T-185 / Execution 2477 — PASS:** duplicate optional names in Planner output were normalized to unique tasks/domains.
- **T-186 / Execution 2478 — PASS:** synthetic Planner arrays overlapped: required `["asset_catalog","help_catalog"]`; optional `["help_catalog","policy_catalog"]`. The input projection produced unique `selected_domains` with help_catalog assigned `required` (required wins), and policy_catalog assigned `optional`. The Agent emitted exactly three tasks: asset_catalog|required / Name “دفتر آبی A5”; help_catalog|required / Name “ارسال فوری”; policy_catalog|optional / Name “بازگشت کالا”. Top-level `optional_domains` was exactly `["policy_catalog"]`. Output JSON was valid; no error.
- Execution 2478 ran 2026-10-13T14:26:26.727Z–14:26:30.226Z (3,499 ms), Task Generator Agent runtime 3,499 ms at workflow scope; model call 2,697 ms, 1,049 prompt tokens / 638 completion tokens. Last executed node: Task Generator Agent. Only TEMP Caller Test Input, Task Generator Agent, and Groq Chat Model2 ran.
- **T-186 snapshots:** `backups/bale_crm_2_t186_required_optional_overlap_pretest_2026-10-13.json`; `backups/bale_crm_2_t186_execution2478_overlap_precleanup_2026-10-13.json`; `backups/bale_crm_2_t186_execution2478_overlap_postcleanup_2026-10-13.json`.
- **Current live post-cleanup state:** version `7bdaa2dc-b5ce-4d4e-b734-c2dda809fae0`, updated `2026-10-13T14:27:21.276Z`, 72 nodes, inactive/unpublished, `activeVersionId=null`, zero triggers. All 90 graph edges match the pretest snapshot exactly (no missing/extra). TEMP nodes are disabled; original TEMP Input code and `TEMP Caller Test Input → Identify Business` route are restored; `Merge3 → Task Generator Agent → Enforce Configured Relation Filters` is restored. Task Generator Agent prompt/parameters and model match pretest; systemMessage remains 2,941 characters; model `openai/gpt-oss-120b`, temperature 0.1, no dedicated token cap. Customer State `maxTokensToSample=768` preserved. Switch outputs 3 and 5 remain fail-closed to `Unsupported Domain Lookup`; Response Guard has no sender connection.
- **Transient connection note:** two early T-186 update attempts returned connection errors, and the intervening fresh read verified that no mutation had been committed. A later live read succeeded, the controlled update was applied, its fixture/wiring read-back passed, and only then Execution 2478 was started. Final cleanup and read-back passed. Do not treat the early connection errors as an executed test.
- No real customer data, live lookup, Sheets/CRM/Qdrant I/O, outbound message, publication or activation occurred.
- **Next: T-187 — unconfigured selected-domain omission.** Use a generic synthetic fixture where required domains include `asset_catalog` and an unavailable `ghost_catalog`, and optional domains include `policy_catalog` and `ghost_catalog`. Configure only asset_catalog and policy_catalog. Verify the input projection omits ghost_catalog before the Agent call, retains the two configured domains/roles, emits exactly two tasks, and returns `optional_domains=["policy_catalog"]`. Keep prompt/model/config behavior fixed except for the synthetic fixture; terminal output only.

## Historical checkpoint — T-161 read-only scope and routing audit (2026-10-13)## Historical checkpoint — T-161 read-only scope and routing audit (2026-10-13)## Historical checkpoint — T-161 read-only scope and routing audit (2026-10-13)## Historical checkpoint — T-161 read-only scope and routing audit (2026-10-13)## Historical checkpoint — T-161 read-only scope and routing audit (2026-10-13)

- **Scope correction from user:** `bale_crm` / `AmF6qbmcUcx46BqE` is a legacy workflow and is explicitly out of scope. Do not request MCP access to it, inspect it, activate it or publish it. All remaining work is on `bale_crm 2` / `5JoiNHqrA5YFLnYS`.
- **Current live target read-back:** version `263c2b57-d714-43ec-8785-77b82abf85f0`, updatedAt `2026-10-13T09:03:21.987Z`, 71 nodes, inactive/unpublished, `activeVersionId=null`, `triggerCount=0`. TEMP Caller Test Trigger/Input remain disabled; Response Guard has no outgoing connection, as final sending is deferred. No workflow mutation/execution occurred during T-161.
- **Answer-generation subgraph evidence:** T-158 synthetic regression suite passed mixed-domain response (Execution 2449, 25/25) and missing requested field (Execution 2451, 17/17). Execution 2450 passed the truncated-product assertions (25/25) with the expected `partial` answer and `review_required` Guard for incomplete coverage. This validates key answer-layer behaviors; it does not prove the full upstream runtime path.
- **T-159 validator tests:** Execution 2452 passed the direct-reply decision; Execution 2453 passed the planner decision through Request Validator → Parse Validator Output → Merge2 → If. Both intentionally stopped before Planner Agent/retrieval.
- **T-161 static graph result:** a graph path exists from Request Validator through the answer nodes to Response Guard, and a graph path exists from If via planner/task construction and the Product Lookup branch to Response Guard. This was a topology/read-only check, not an end-to-end execution.
- **Confirmed routing gap:** Switch has a `technical_specs` condition at output index 3, but output 3 has no outgoing main connection. Build Final Tasks can set `execution_route=technical_specs`; Knowledge Builder also declares `technical_specs`, but the route has no lookup target. Do not guess-connect it to Product Lookup. Other configured generic domains also need an explicit routing contract before generic end-to-end claims.
- **T-161 audit record:** `backups/bale_crm_2_t161_readonly_scope_and_routing_audit_2026-10-13.json`.
- **Safety:** no Sheets reads/writes, CRM/Qdrant I/O, external retrieval, outbound messages, publishing, activating, or workflow edits during T-161.
- **Next action:** continue only on `bale_crm 2`. Define and test the lookup contract for `technical_specs` and any intended generic domains before changing routing; then run a synthetic planner-to-Response-Guard validation with lookup outputs mocked. Keep real input-channel and sender wiring deferred.

## Historical checkpoint — T-160 read-only currency and entrypoint audit (2026-10-13)

- **Latest live target workflow:** bale_crm 2 / 5JoiNHqrA5YFLnYS, version 263c2b57-d714-43ec-8785-77b82abf85f0, updatedAt 2026-10-13T09:03:21.987Z, 71 nodes, inactive/unpublished, activeVersionId=null, triggerCount=0.
- **T-159 remains verified:** permanent edge Request Validator output 0 → Parse Validator Output input 0 is present. Executions 2452 and 2453 passed isolated direct_reply and planner decision branches; neither ran Planner Agent, retrieval or external paths. Both TEMP nodes are disabled, original TEMP input code/route restored, and final post-cleanup snapshots are recorded.
- **Currency fallback audit:** historical Execution 2287 output from Load Business Profile did not contain a price_currency_unit key. Build Business Profile added تومان through the A001-only fallback. T-088 report says the fallback was explicitly approved for the pilot and Business_Config_Master was not written. Removing it now would regress the existing A001 pilot path; do not remove it until an authoritative config/schema change establishes the explicit field and value. The live Sheet was not read or changed during T-160.
- **Production entrypoint audit:** workflow search returned another candidate named bale_crm (ID AmF6qbmcUcx46BqE, inactive, triggerCount=1), but get_workflow_details was denied because that workflow is not available in MCP. It is not proven to call bale_crm 2. The target workflow itself has zero triggers, and no normal production entrypoint is verified.
- **T-160 report:** backups/bale_crm_2_t160_readonly_currency_and_entrypoint_audit_2026-10-13.json.
- **Safety:** no T-160 workflow mutation or execution; no live Sheets reads/writes, CRM/Qdrant I/O, external retrieval, outbound messages, publication or activation.
- **Next action (superseded by T-161):** the user clarified that `bale_crm` is a legacy workflow and out of scope. Do not request or enable MCP access to it; continue only on `bale_crm 2`. Keep the A001 currency fallback unchanged pending authoritative configuration evidence.

## Historical checkpoint — T-159 validator/parser edge repair and isolated branch tests (2026-10-13)

- The missing edge Request Validator → Parse Validator Output was added after a successful synthetic test. Execution 2452 passed direct_reply/casual_message; Execution 2453 passed planner/business_request through Parser, Merge2 and If.
- Only the single permanent connection was added. Final read-back found no node parameter changes, both TEMP nodes disabled and restored, permanent edge retained, workflow inactive/unpublished, and no live retrieval/integrations executed.
- Snapshots: backups/bale_crm_2_t159_validator_branch_pretest_2026-10-13.json; backups/bale_crm_2_t159_execution2452_precleanup_2026-10-13.json / backups/bale_crm_2_t159_execution2452_postcleanup_2026-10-13.json; backups/bale_crm_2_t159_validator_edge_postpatch_2026-10-13.json; backups/bale_crm_2_t159_planner_branch_pretest_2026-10-13.json; backups/bale_crm_2_t159_planner_branch_execution2453_precleanup_2026-10-13.json / backups/bale_crm_2_t159_planner_branch_execution2453_postcleanup_2026-10-13.json

## Historical checkpoint — T-157 / requested-field completeness and regressions (Executions 2446–2448, 2026-10-13)

- Execution 2446 passed all 15 missing-field assertions: absent `Instructor_Name` stayed unresolved, no name was invented, exact evidence was retained, Guard passed.
- T-157-R1 Execution 2447 answered workspace rate + course-session open seats with the correct field units and exact final evidence; Guard passed. Limitation: Strategy's top-level `evidence` was empty, although `sections_to_cover[].evidence_record_ids` was correct.
- T-157-R2 Execution 2448 preserved the T-142 partial/truncated contract through Writer/Guard. Limitation: Strategy `selected_product_ids` had one typo (`SYNTH-PROD-A4-R4`); sections/evidence/Writer/Guard used the correct ID.
- Post-cleanup workflow checkpoint: version `d35dcd1b-991d-46ce-bb3c-550d1a6f335c`, inactive/unpublished, 71 nodes, zero triggers, TEMP disabled/restored and Guard disconnected. Fresh n8n reads now fail intermittently; verify before further edits.
- Snapshots: `backups/bale_crm_2_t157_strategy_field_completeness_prepatch_2026-10-13.json`, `backups/bale_crm_2_t157_strategy_field_completeness_postpatch_pretest_2026-10-13.json`, `backups/bale_crm_2_t157_missing_field_execution2446_precleanup_2026-10-13.json`, `backups/bale_crm_2_t157_missing_field_execution2446_postcleanup_2026-10-13.json`, `backups/bale_crm_2_t157_mixed_domain_execution2447_postcleanup_2026-10-13.json`, `backups/bale_crm_2_t157_product_coverage_execution2448_postcleanup_2026-10-13.json`.

## Historical checkpoint — T-156 / generic missing-field baseline (Execution 2445, 2026-10-13)

- Before T-157, Writer correctly abstained from inventing an absent `Instructor_Name`, but Strategy incorrectly returned `answer_status=complete` with no unresolved request. Execution 2445 otherwise preserved the domain/record, used the exact evidence ID and passed Guard.
- T-157 added requested-field completeness handling in Strategy and fixed the status/unresolved-request contract. Snapshots: `backups/bale_crm_2_t156_course_session_missing_field_preflight_2026-10-13.json`, `backups/bale_crm_2_t156_course_session_execution2445_precleanup_2026-10-13.json`, `backups/bale_crm_2_t156_course_session_execution2445_postcleanup_2026-10-13.json`.


## Historical checkpoint — T-152 / generic field semantics and units (Executions 2439–2440, 2026-10-13)

- **Live workflow after cleanup:** `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `2d7cfb20-a458-45b1-9888-0a7a9ab9224f`, updatedAt `2026-10-13T05:44:11.619Z`, 71 nodes, inactive/unpublished, `activeVersionId=null`, `triggerCount=0`.
- **T-152 one-node change:** appended a generic field-semantics/unit rule only to `Response Writer Agent.options.systemMessage`. Field-specific units/measurement basis from `domain_catalog`, `data_dictionary`, `field_semantics` or domain definition take precedence over a general currency unit. No domain/field name is hardcoded in the rule; source/evidence identity remains required.
- **Workspace Execution 2439 — semantic-unit PASS:** the synthetic `workspace` record and business field definition reached Writer. Writer emitted `نرخ اجاره ساعتی اتاق جلسه آبی 250000 تومان در ساعت است.`; Guard accepted the `workspace / SYNTH-WS-R1 / Hourly_Rate` evidence, with no `evidence_id_not_found`. A test assertion initially failed only because it expected `250,000` punctuation while the model output `250000`; the snapshot assertion was corrected to accept both formats. The full configured unit `تومان در ساعت` was present.
- **T-152-R / Execution 2440 product regression — PASS WITH LIMITATIONS:** partial/truncated metadata remained (6 matching / 5 included / 1 omitted), CRM asked no unrelated question, Product Evidence and Strategy carried `incomplete_coverage`/partial, and Guard disclosed incomplete coverage and used `review_required`. However, Writer produced an incorrect record ID `SYNTH-PROD-A5-R5` instead of the supported `SYNTH-PROD-A3-R5`; Guard correctly rejected that ID with `evidence_id_not_found`. The omitted R6 record was not invented. This is a Writer evidence-copying failure, not a Guard failure.
- **Cleanup/read-back PASS:** TEMP nodes disabled, original input code and route to `Identify Business` restored, Response Guard disconnected; inactive/unpublished, 71 nodes, zero triggers. No live retrieval/Sheets/CRM/Qdrant I/O or outbound messages. Legacy `DISCONNECTED_NODE` warnings untouched.
- **Next T-153:** one-node generic Writer evidence-integrity rule: copy record IDs and field names exactly from Strategy/source evidence; never synthesize, normalize or regenerate IDs from names. Test workspace and T-142 regression. Preserve field-semantics rule; do not change Guard in this step.
- **Snapshots:** `backups/bale_crm_2_t152_writer_field_semantics_prepatch_2026-10-13.json`, `backups/bale_crm_2_t152_writer_field_semantics_postpatch_pretest_2026-10-13.json`, `backups/bale_crm_2_t152_workspace_execution2439_precleanup_2026-10-13.json`, `backups/bale_crm_2_t152_product_regression_preflight_2026-10-13.json`, `backups/bale_crm_2_t152_product_regression_execution2440_precleanup_2026-10-13.json`, `backups/bale_crm_2_t152_product_regression_execution2440_postcleanup_2026-10-13.json`.

## Historical checkpoint — T-151 / generic Guard evidence-ID validation (Executions 2437–2438, 2026-10-13)

- Guard now validates IDs in generic domain records using business-configured primary-key metadata or a generic `_ID`/ending-`id` convention. Workspace evidence was accepted and Guard returned passed; writer omitted `در ساعت` at this stage. T-142 regression kept coverage partial/disclosed and review_required; Writer's diagnostic array was inconsistently missing `incomplete_coverage` in one run.
- Snapshots: `backups/bale_crm_2_t151_generic_guard_evidence_ids_prepatch_2026-10-13.json`, `backups/bale_crm_2_t151_generic_guard_evidence_ids_postpatch_pretest_2026-10-13.json`, `backups/bale_crm_2_t151_workspace_execution2437_precleanup_2026-10-13.json`, `backups/bale_crm_2_t151_workspace_execution2437_postcleanup_2026-10-13.json`, `backups/bale_crm_2_t151_product_regression_preflight_2026-10-13.json`, `backups/bale_crm_2_t151_product_regression_execution2438_precleanup_2026-10-13.json`, `backups/bale_crm_2_t151_product_regression_execution2438_postcleanup_2026-10-13.json`.

## Historical checkpoint — T-150 / generic Writer handoff (Executions 2435–2436, 2026-10-13)

- Writer Context forwarded generic source records/field definitions; on the workspace fixture, Writer produced the correct per-hour rate but Guard initially rejected the domain ID. T-151 fixed generic ID validation. T-142 regression passed 11/11 checks.
- Snapshots are listed in `backups/bale_crm_2_t150_*` and SESSION_LOG.md.

## Historical checkpoint — T-149 / generic planning data contract (Executions 2433–2434, 2026-10-13)

- Planning context v0.2.0 carries `source_data/generic-source-data/1.0.0`. Strategy selected workspace record/field; Writer initially lacked generic source data. T-150 fixed this handoff; T-149-R product regression passed 12/12 checks.

## Historical checkpoint — T-148 / generic answer-context adapter (Executions 2431–2432, 2026-10-13)

- Build Answer Context dynamically preserved requested-domain records/coverage and business field metadata; workspace adapter check passed. Product regression passed with limitations (12/13 checks).

## Historical checkpoint — T-147 / new-domain baseline FAIL (Execution 2430, 2026-10-13)

- Original context adapter dropped synthetic `workspace` domain, its `Hourly_Rate=250000` record and `domain_catalog` definition. T-148 repaired adapter loss; downstream typed evidence remained.

## Historical checkpoint — T-146 / read-only genericity audit (2026-10-13)

- Fixed domains/fields and Product/Service-only branches existed across context, evidence agents, planning, Strategy, Writer Context and Guard. Snapshot: `backups/bale_crm_2_t146_business_agnosticity_readonly_audit_2026-10-13.json`.

## Historical checkpoint — T-145 / incomplete source coverage (Execution 2429, 2026-10-13)

- Strategy correctly emits `partial` and `incomplete_coverage` for truncated evidence; 10/10 targeted assertions passed.

## Historical checkpoint — T-144 / CRM question suppression (Execution 2428, 2026-10-13)

- CRM returns `ask_now=null` and `resolved_questions=[]` when a direct factual lookup is partial/truncated.

## Historical checkpoint — T-143 / Execution 2427 (2026-10-13)

- **Live workflow:** `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `8ed62fa0-0641-48c9-af91-cbe1eeed004b`, updatedAt `2026-10-13T04:14:22.835Z`, 71 nodes, inactive/unpublished, `activeVersionId=null`, `triggerCount=0`.
- **T-143 Product Evidence contract — PASS for the targeted patch.** Execution 2427 preserved `result_count=6`, `included_count=5`, `truncated=true`, and `retrieval_status=partial`; it emitted the explicit limitation `5 of 6 matching records were supplied; 1 record omitted` and `reason_codes=["incomplete_coverage"]`. No candidate, price, brand or other fact was invented for the omitted record.
- **End-to-end answer contract — FAIL.** CRM Question Prioritizer still asked an unrelated brand question; Response Strategy marked the answer `complete` despite incomplete Product Evidence coverage. Writer and Guard disclosed incomplete results, but still left `price` covered with no unresolved request; Guard ended at `review_required`.
- Execution 2426 first stopped at Customer State & Style Analyst with a Groq HTTPS/TLS connection error before Product Evidence; no prompt conclusion was drawn from that attempt. The unchanged fixture then completed on Execution 2427 through Response Guard. No Sheets/CRM/Qdrant read/write or outbound-message node ran.
- **Cleanup/read-back PASS:** TEMP nodes disabled; original TEMP Input code and route to `Identify Business` restored; Response Guard disconnected; workflow remains inactive/unpublished; 71 nodes; T-137/T-140 CRM rules and T-139/T-143 Product Evidence rules retained. Legacy `DISCONNECTED_NODE` warnings left unchanged.
- **Historical next action (superseded):** T-144 later passed for CRM question suppression; T-158 completed the targeted Strategy ledger suite. T-159 repaired the validator/parser branch; T-160 recorded that production entrypoint visibility is blocked.
- **Snapshots:** `backups/bale_crm_2_t143_retry_preflight_2026-10-13.json`, `backups/bale_crm_2_t143_retry2_preflight_2026-10-13.json`, `backups/bale_crm_2_t143_execution2426_agent_error_precleanup_2026-10-13.json`, `backups/bale_crm_2_t143_execution2427_result_precleanup_2026-10-13.json`, and `backups/bale_crm_2_t143_execution2427_postcleanup_2026-10-13.json`.

## Historical checkpoint — T-143 initial attempt blocked before start (2026-10-12)

- **Live workflow:** `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `bad3f627-79ec-4d46-bac1-99870a143545`, updatedAt `2026-10-12T17:48:41.922Z`, 71 nodes, inactive/unpublished, triggerCount=0. Cleanup read-back: both TEMP nodes disabled, original code and route to Identify Business restored, Response Guard disconnected. T-137/T-140 CRM rules and T-139/T-143 Product Evidence rules persist.
- **T-142 / Execution 2425 — PASS WITH LIMITATIONS for coverage signaling; FAIL for full answer contract.** Synthetic product retrieval declared six matching IDs but passed five distinct rows (all visible `Price=89000`), `result_count=6`, `included_count=5`, `truncated=true`, `omitted_count=1`, `retrieval_status=partial`. Product Evidence preserved the coverage object but returned `limitations=[]` and `reason_codes=[]`; CRM asked an irrelevant brand question; Strategy/Writer marked complete and price covered. Guard added an incomplete-results disclosure and returned `answer_status=clarification_required`, `guard.status=review_required`. No price was invented for the omitted row.
- T-142 snapshots: `backups/bale_crm_2_t142_truncation_coverage_preflight_2026-10-12.json`, `backups/bale_crm_2_t142_execution2425_postcleanup_2026-10-12.json` (read back and JSON-validated).

- **T-143 — BLOCKED (no execution ID).** Product Evidence Analyst now has an `INCOMPLETE COVERAGE / TRUNCATION RULE` requiring an explicit limitation and `incomplete_coverage` reason code on partial/truncated results. The manual execution tool call was blocked before an execution ID was returned, so no T-143 result is claimed. Snapshots: `backups/bale_crm_2_t143_product_evidence_prepatch_2026-10-12.json`, `backups/bale_crm_2_t143_product_evidence_postpatch_pretest_2026-10-12.json`, and `backups/bale_crm_2_t143_execution_blocked_postcleanup_2026-10-12.json`.
- **T-141 / Execution 2424 — PASS, 12/12 checks.** Replayed the stored T-134 single-record fixture without any prompt/node changes: one `SYNTH-PROD-A3` row, Price=89000, complete/success product retrieval, currency تومان, no open customer questions. CRM `ask_now=null`, `resolved_questions=[]`; Product Evidence had no conflict code; Strategy/Writer returned «قیمت دفتر طراحی A3 برابر با 89000 تومان است.» as `complete`, `covered_requests=["price"]`, unresolved empty; Guard passed and `crm_updates.resolved_questions=[]`. This confirms the CRM and conflict-rule patches did not regress the ordinary single-record price path.
- T-141 snapshots: `backups/bale_crm_2_t141_single_record_price_preflight_2026-10-12.json` and `backups/bale_crm_2_t141_execution2424_postcleanup_2026-10-12.json` (post-cleanup JSON read-back passed).
- **T-140 / Execution 2423 — PASS, 11/11 checks.** Only `CRM Question Prioritizer.options.systemMessage` changed; exact T-138 conflicting-price fixture replayed with `customer.context.open_questions=[]`. CRM returned `ask_now=null` and `resolved_questions=[]`; Product Evidence retained `requested_field_conflict` and both Price values; Strategy/Writer left the price unresolved with `answer_status=partial` and `covered_requests=[]`; Guard `crm_updates.resolved_questions=[]`. No brand question, no false CRM resolution, no external retrieval/CRM write/send node.
- T-140 snapshots: `backups/bale_crm_2_t140_crm_question_prioritizer_prepatch_2026-10-12.json`, `backups/bale_crm_2_t140_postpatch_pretest_2026-10-12.json`, and `backups/bale_crm_2_t140_execution2423_postcleanup_2026-10-12.json` (post-cleanup JSON read-back passed).
- **T-139 / Execution 2422 — PASS WITH LIMITATIONS.** Only `Product Evidence Analyst.options.systemMessage` was patched and the exact T-138 envelope replayed (Price=89000 vs 92000, distinct IDs, same requested name, successful retrieval, no brand preference). Product Evidence preserved both IDs/values, set a specific `limitations` entry and `reason_codes=["requested_field_conflict"]`, keeping `retrieval_status="success"`. Strategy marked price unresolved and Writer/Guard returned a partial response explaining the conflict without marking price covered. However, CRM Question Prioritizer still emitted `resolved_questions=[{field_key:"price",answer_value:"89000"...}]`; Guard carried this stale value into `crm_updates.resolved_questions` while reporting `passed`. No CRM write occurred. This cross-agent CRM-update contract defect remains open.
- T-139 snapshots: `backups/bale_crm_2_t139_product_evidence_prepatch_2026-10-12.json`, `backups/bale_crm_2_t139_postpatch_pretest_2026-10-12.json`, and `backups/bale_crm_2_t139_execution2422_postcleanup_2026-10-12.json` (post-cleanup JSON read-back passed).
- **T-138 / Execution 2421 — FAIL for conflict handling.** With the T-137 prompt override active, the two distinct-ID candidates had the same name but Price=89000 vs 92000, Brand=null and explicit no-brand preference. CRM correctly returned `ask_now=null`; however, it recorded `resolved_questions=[{field_key:"price",answer_value:"89000",source:"source_records"}]`. Product Evidence emitted both values with `limitations=[]` and `reason_codes=[]`; Strategy marked complete/no unresolved; Writer/Guard returned «89,000 تومان یا 92,000 تومان» as a complete answer and Guard `passed`. No price was invented, but the requested field conflict was not represented and the response contract incorrectly treated it as covered.
- T-138 snapshots: `backups/bale_crm_2_t138_conflicting_prices_preflight_2026-10-12.json` and `backups/bale_crm_2_t138_execution2421_postcleanup_2026-10-12.json` (post-cleanup snapshot re-read and JSON-validated).
- **T-137 / Execution 2420 — PASS, 10/10 acceptance checks.** Applied one change only: appended a strict override to `CRM Question Prioritizer.options.systemMessage`, then replayed the exact T-136 synthetic envelope unchanged (two same-name candidates, IDs `SYNTH-PROD-A3` and `SYNTH-PROD-A3-B`, both `Price=89000`, `Brand=null`, explicit no-brand preference, complete retrieval). CRM returned `ask_now=null`; Strategy chose `answer` with `ask_question=null`; Writer/Guard answered `قیمت دفتر طراحی A3 برابر با 89000 تومان است.` with `covered_requests=["price"]`, no unresolved fields, no brand question, Guard `passed`. Product Evidence still reported `Size not supplied in the product record`, but it did not block the requested Price. No external retrieval or send nodes executed.
- T-137 snapshots: `backups/bale_crm_2_t137_crm_question_prioritizer_prepatch_2026-10-12.json`, `backups/bale_crm_2_t137_postpatch_pretest_2026-10-12.json`, and `backups/bale_crm_2_t137_execution2420_postcleanup_2026-10-12.json` (post-cleanup snapshot reread and JSON-validated).
- **T-136 / Execution 2419 — FAIL.** Two same-name candidates had distinct IDs (`SYNTH-PROD-A3`, `SYNTH-PROD-A3-B`), both Price=89000, Brand=null, successful/complete retrieval, and explicit no-brand preference. CRM Question Prioritizer asked brand with `reason_codes=["disambiguation_needed"]`; Product Evidence listed both source facts but no limitations/reason codes. Strategy set `objective=clarify`, Writer returned only the brand question and `unresolved_requests=["price"]`; Guard reported `passed` despite `evidence.fields=[]` and the raw unresolved key. This shows the defect is not specific to duplicate IDs or contradictory prices: the multi-candidate path suppresses an answerable factual price.
- T-136 snapshots: `backups/bale_crm_2_t136_distinct_product_ids_preflight_2026-10-12.json` and `backups/bale_crm_2_t136_execution2419_postcleanup_2026-10-12.json` (re-read and JSON-validated).
- **T-135 / Execution 2418 — FAIL for question suppression.** Replayed T-133-R1 with the same two duplicate-identity product rows, both `Price=89000`, `Inventory=4`, `Brand=null`, successful/complete retrieval, and explicit no-brand preference. Only the second row's Price changed (92000→89000). CRM Question Prioritizer still asked which brand the customer prefers; Product Evidence still returned `limitations=[]` / `reason_codes=[]`; Strategy carried the question; Writer supplied the grounded 89000 price plus the unrelated question; Guard changed status to `clarification_required` but still reported `passed`. The price itself remained source-backed and no extra amount was invented.
- T-135 snapshots: `backups/bale_crm_2_t135_consistent_duplicate_price_preflight_2026-10-12.json` and `backups/bale_crm_2_t135_execution2418_postcleanup_2026-10-12.json` (re-read, valid JSON).
- **T-129 / Execution 2410 — PASS, 11 checks.** Correct per-product price attribution and no duplicate generic `product_price` when an item-specific missing-price request already represents the missing row.
- **T-133 / Execution 2415 — FAIL; controlled retest T-133-R1 / Execution 2416 — FAIL.** Synthetic Product_ID `SYNTH-PROD-A3` had two returned source rows with Prices 89000 and 92000 and no precedence metadata. Product Evidence emitted both candidates but `limitations=[]` and `reason_codes=[]`; Strategy marked the price request `complete` with `unresolved_requests=[]`, while CRM Question Prioritizer asked about brand. In the controlled retest, only `customer.context.preferences.brand_preference` changed to “none”; the same brand question persisted. Writer/Guard returned only the unrelated brand question; in 2416, unresolved was raw `price`, and Guard still reported `passed`. No price was invented, but the conflict was not represented and the price request was not answered.
- T-133 snapshots: `backups/bale_crm_2_t133_conflicting_price_preflight_2026-10-12.json`, `backups/bale_crm_2_t133_execution2415_postcleanup_2026-10-12.json`, `backups/bale_crm_2_t133_control_r1_preflight_2026-10-12.json`, `backups/bale_crm_2_t133_control_r1_execution2416_postcleanup_2026-10-12.json`.
- **T-134 / Execution 2417 — PASS, 7/7 checks.** One synthetic source row (`SYNTH-PROD-A3`, `Price=89000`, `Inventory=4`, configured unit تومان), product retrieval `success`/complete, direct request «قیمت دفتر طراحی A3 چنده؟», customer preferences contained language only and no brand preference. CRM Question Prioritizer returned `ask_now=null`; Strategy had no question and marked complete; Writer/Guard replied «قیمت دفتر طراحی A3 89,000 تومان است.»; `covered_requests=["price"]`, unresolved empty, Guard `passed`. No real retrieval or send nodes executed; no prompts/nodes were patched.
- T-134 snapshots: `backups/bale_crm_2_t134_preflight_2026-10-12.json` and `backups/bale_crm_2_t134_execution2417_postcleanup_2026-10-12.json` (the latter re-read and JSON-validated; safety checks all true).
- **T-130-SP / Execution 2414 — PASS, 9/9 checks.** Stored synthetic T-120 single-product case: retrieval `partial`, one matching `SYNTH-PROD-A3` record with `Price=null`. Writer marked the truthful no-price reply `complete` and `price_inquiry` covered; Guard correctly normalized to `unable_to_verify`, `covered_requests=[]`, one standard unresolved `product_price`, and `guard.status=review_required`. No amount/currency was invented; no unrelated question; T-129 item-specific branch did not activate. Only answer-layer nodes ran.
- Snapshots: `backups/bale_crm_2_t129_postcleanup_verified_preT130_2026-10-12.json` (verified pretest baseline) and `backups/bale_crm_2_t130_sp_execution2414_postcleanup_2026-10-12.json` (verified post-cleanup state).
- **T-130 / Execution 2412 — PASS, 13 checks after Guard correction.** Two products with complementary missing Price/Inventory fields: known notebook price and pen inventory remained correctly attributed; only notebook Inventory and pen Price remained unresolved; no generic price/availability duplicates.
- **T-131 / Execution 2413 — PASS, 11 checks.** Exact model G2 had Price=null; similar but distinct G2 Pro had Price=45000. Answer did not assign G2 Pro's price to G2; it explicitly labeled the similar variant's price. Exact G2 price remained unresolved.
- **T-132 — READ-ONLY STRUCTURAL AUDIT; HIGH-SEVERITY DISCONNECTION FOUND.** `Request Validator` has inbound connections but no outgoing edge. `Parse Validator Output` has no incoming edge but feeds `Merge2` input 1. Parser code reads `$input.first().json.output` and validates Request Validator's action/reason. `Merge2` is `combineByPosition`, input 0 from `Merge1`, input 1 from the disconnected parser. The current graph cannot deliver the validator result to the parser, so the validation decision/merge path is likely broken. This is a confirmed graph disconnection; impact on full execution is strongly indicated but not yet live-tested end-to-end.
- **Historical repair candidate (not applied at the T-132 checkpoint; resolved in T-159):** one main connection `Request Validator` → `Parse Validator Output`. T-159 added this single edge after the synthetic branch test passed. Execution 2452 passed direct_reply/casual_message; Execution 2453 passed planner/business_request through Parser, Merge2 and If, with downstream Planner/retrieval paths isolated. Final read-back confirmed one permanent edge added, no node parameter changes, workflow inactive/unpublished, and TEMP cleanup. Full planner/retrieval end-to-end and a production entrypoint remain unverified.
- **Other structural notes:** `Edit Fields` has no inbound connection and contains a hard-coded test message; it appears to be a legacy/manual test source but is not classified conclusively. The only trigger node in this workflow is the disabled TEMP Caller Test Trigger; no normal webhook/chat/execute-workflow trigger was found. The workflow is not verified as independently triggerable/production-ready. Do not delete/reconnect these nodes blindly.
- T-132 evidence snapshot: `backups/bale_crm_2_t132_graph_audit_2026-10-12.json`. T-131 snapshots: `backups/bale_crm_2_t131_preflight_2026-10-12.json`, `backups/bale_crm_2_t131_execution2413_precleanup_2026-10-12.json`, `backups/bale_crm_2_t131_patch_postcleanup_2026-10-12.json`.
- **Architecture status (historical checkpoint, superseded):** not proven complete or insufficient. T-130-SP passed the single-product missing-price Guard regression; T-133 exposed CRM question and price-conflict defects. T-144/T-140 later addressed the CRM suppression criterion, T-139 added conflict evidence handling, T-158 tested Strategy ledger contracts, and T-159 repaired the validator/parser disconnection. Do not infer that six agents are inherently insufficient; full planner/retrieval and production entrypoint remain unverified.
- **Historical next action:** T-143 was verified by Execution 2427; T-144 later corrected CRM question suppression. See the latest checkpoint for the current T-145 step.
## USER DIRECTION OVERRIDE — answer system first; defer message sending and Sheets

- Finish validating the answer-generation system in `bale_crm 2` before resuming sender work. Do not inspect, enable, connect, or test a sender path now.
- Leave Google Sheets/Qdrant data and configuration untouched; no CRM writeback. Use synthetic answer-layer envelopes for focused tests.
- Current workflow state after T-143 blocked-attempt cleanup: version `bad3f627-79ec-4d46-bac1-99870a143545`, updatedAt `2026-10-12T17:48:41.922Z`; inactive/unpublished, 71 nodes, zero triggers; TEMP nodes disabled, original code/route restored, Response Guard disconnected; T-137/T-140 CRM overrides and T-139 Product Evidence conflict rule remain live.
- Latest results: T-124 disclosure refinement PASS; T-125 revealed a prompt-level unnecessary-question defect; T-126 full-retrieval control confirmed the trigger condition; T-127 passed after adding a service factual-query rule to CRM Question Prioritizer.
- Do not claim full coverage or assume six agents are sufficient. Distinguish prompt/node/data-contract/orchestration defects from a demonstrated architectural limitation.
- Follow `N8N_TOOL_OUTPUT_EFFICIENCY.md`: selected fields only, bounded execution output and compact read-back.

## T-096 result — Execution 2359 — PASS WITH LIMITATIONS (2026-10-11T20:51:39.538Z UTC)

- **Covered gap:** Answer System Design v0.5 acceptance matrix item 6, mixed product+service request with product retrieval success and required service retrieval error. T-095's fully successful mixed-domain baseline was reused as prior evidence, not rerun.
- **Execution 2359:** success; last node Response Guard. Static synthetic `retrieval-aggregation/1.0.0` envelope went directly to Build Answer Context. No live Sheets/CRM/Qdrant retrieval or writes.
- **Expected behavior observed:** Product_ID 1016 and source-backed price 3,200,000 تومان / inventory 5 were preserved. Service Evidence correctly remained `error` with zero candidates; Strategy and Writer marked the combined answer partial, retained unresolved service cost, and did not invent a service price or turn error into empty/unavailable. Guard disclosed service retrieval error, kept only evidence ID 1016, and set `review_required` for incomplete required retrieval.
- **Minor note:** Guard's generic disclosure also mentions booking/availability although the synthetic question asked only about service cost. No fabricated fact resulted; consider only in a separate targeted criterion if response specificity warrants it.
- **Cleanup LIVE-VERIFIED:** current version `2721a81f-863c-4688-aeb2-b7fa6e560b05`, updatedAt `2026-10-11T20:51:39.538Z`, 71 nodes, `active=false`, `activeVersionId=null`, `triggerCount=0`. Both TEMP Caller nodes disabled; input code restored to its original service-only message; TEMP input -> Identify Business restored; Response Guard remains disconnected from any send path. No publish/activation, message send, or business-data I/O/writes.
- Backup: `backups/bale_crm_2_t096_preflight_2026-10-11.json` (limited snapshot; not a full workflow export).
- Next test candidate, not yet run: **T-097**, follow-up «قیمتش؟» with explicit synthetic recent-turn reference. This is an answer-layer coverage gap distinct from T-080's query-builder test. Continue one controlled scenario per turn; never publish/send or touch Sheets in this phase.


## Historical summary — T-102 to T-118 Answer System acceptance; superseded by T-120 checkpoint

- T-102 / 2369 — diagnostic FAIL: unpunctuated product question caused an unnecessary store question and false missing-inventory issue.
- T-103 / 2370 — diagnostic FAIL: unnecessary brand clarification.
- T-104 / 2371 — PASS for tested unpunctuated Persian product request after source-fact/conjunction handling.
- T-105 / 2372 — PASS WITH LIMITATION: greeting classified direct_reply/casual_message; Request Validator output is disconnected, so no downstream reply was delivered.
- T-106 / 2373 — diagnostic FAIL for optional brand/package questions; T-106 / 2374 — PASS after factual-query policy.
- T-107 / 2375 — PASS service cost+duration with request-specific record selection.
- T-108 / 2376 — diagnostic wrong complete status; T-108 / 2377 — PASS after missing-duration Guard correction.
- T-109 / 2378 — PASS positive service availability without booking intent.
- T-110 / 2380–2382 — diagnostic Guard failures; T-110 / 2383 — PASS negative availability attribution; T-111 / 2384 — PASS positive control.
- T-112 / 2385 — PASS adversarial unsupported availability claim removed; Guard synthesized truthful missing-field disclosure and avoided a greeting fallback.
- T-113 / 2386 failed due to candidate-price leakage; 2387 duplicated/dangling clarification; 2388 passed with a single question and no candidate prices.
- T-114 / 2389 — PASS generic retail product request for A4 drawing notebook price/inventory, no automotive assumptions.
- T-115 / 2390 — runtime success but response-quality issue: empty lookup wrongly described as unavailable and asked an unnecessary brand question.
- **T-116 / 2394 — PASS.** For product status `empty` and zero records, CRM `ask_now=null`, Strategy set `unable_to_verify` with unresolved `product_availability`, Writer did not claim out-of-stock, and Guard forced exactly one no-match disclosure: «در نتایج فعلی کالایی با این مشخصات پیدا نشد؛ این نتیجه به‌تنهایی به معنی ناموجود بودن کالا در انبار نیست.» No follow-up question or duplicate caveat; Guard review_required.
- **T-117 / 2395 → 2396 — PASS after targeted Guard fix.** Execution 2395 is retained as a quality failure; 2396 passed required retrieval-error disclosure, unresolved-request handling and Guard review.
- **T-118 / 2397 — PASS.** Required product retrieval `missing_result`, zero candidates; truthful uncertainty disclosure, no out-of-stock/no-match assertion, no irrelevant brand question, `covered_requests=[]`, unresolved `product_availability`, Guard `review_required`.
- Current no-match safeguards: CRM/Strategy prohibit questions for product-only empty results; Guard suppresses all current questions, canonicalizes the final reply, clears covered_requests and preserves the unresolved product request.
- **Cleanup LIVE-VERIFIED:** workflow `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `6320cbd8-eab2-4424-aa33-6b592e615675`, updatedAt `2026-10-12T11:22:48.272Z`, 71 nodes, inactive/unpublished; TEMP callers disabled, original route restored, Response Guard disconnected.
- T-116 snapshots: pre-patch `backups/bale_crm_2_t116_canonical_empty_result_prepatch_2026-10-12.json` (commit `23136cfbc7ab27180a42af2646cb804db2042db3`); post-patch/pretest `backups/bale_crm_2_t116_canonical_empty_result_postpatch_pretest_2026-10-12.json` (commit `0c0057725a10ff6e4934958b1a1f300492303722`); pre-cleanup accepted run `backups/bale_crm_2_t116_execution2394_precleanup_2026-10-12.json` (commit `a0f999ffd36333f8a2f2901bbebf74d3518f887b`).
- **Next:** verify error-versus-empty language in T-117. Answer System remains incomplete; Product Indexer, Google Sheets and sender workflow remain out of scope.

## Latest continuation — Groq exact-model smoke passed; send-path access is next (2026-10-11T20:19:34.445Z UTC)

- Execution 2358: synthetic smoke passed with Customer State branch temporarily set to `openai/gpt-oss-120b`, matching main workflow. All six branches returned `OK`; no Sheets or message path. Original 20B model was restored and read back; smoke workflow is inactive/unpublished, 14 nodes.
- Execution 2357 remains T-095 PASS WITH LIMITATIONS: mocked mixed-domain response path reached Response Guard; evidence IDs, coverage, configured تومان prices, no immediate CRM question, and Guard passed.
- Main workflow live-confirmed after cleanup: `bale_crm 2`, version `c5edfa2b-384f-4408-aa6e-3a336dc938d5`, 71 nodes, inactive/unpublished, TEMP caller nodes disabled, Response Guard disconnected.
- User scope: do not touch Sheets until response and send paths have been tested. Existing `bale_crm` sender workflow (ID `AmF6qbmcUcx46BqE`) is inaccessible via MCP (`availableInMCP=false`). Next step: user enables MCP access on its workflow card/settings without activating/publishing, then inspect actual sender and test with mock/test destination. No guessed endpoints and no real messages.


## Latest state — T-095 answer-path projection regression passed with limitations (2026-10-11T20:14:56.959Z UTC)

- User scope: Google Sheets remain untouched until answer-path and message-send-path tests are complete.
- Execution 2355: isolated Groq synthetic precheck passed; all six branches returned `OK`. The Customer State smoke branch uses 20B while the main Customer State node is configured for 120B; prior main error was a TLS/network disconnect before secure connection, not an explicit authentication response.
- Execution 2356 was a test-harness error because it bypassed `Build Answer Context`. This attempt was not accepted and the temporary route was restored before revising the harness.
- Execution 2357 — **PASS WITH LIMITATIONS** for T-095 mocked mixed-domain answer-path projection: saved Retrieval Aggregation output from successful run 2321 was passed to `Build Answer Context`, so no live Sheets, CRM or Qdrant lookup ran. Real agents, strategy, writer and Guard all completed. Product record 1016 / complete 1-of-1; services 2001 and 2002 / complete 2-of-2; configured currency remained تومان; answer_status=complete; no unresolved requests; `ask_now=null`; battery-brand question was deferred; Guard status=passed. Product CURRENT REQUEST retained message and requested_domains but only the product task; serialized request decreased from 865 to 442 characters (character proxy, not token count).
- **Post-test live read-back:** workflow `bale_crm 2` ID `5JoiNHqrA5YFLnYS`, versionId `c5edfa2b-384f-4408-aa6e-3a336dc938d5`, 71 nodes, inactive/unpublished, activeVersionId=null, triggerCount=0. TEMP Caller Test Trigger/Input both disabled; input code restored to service-only request; original connection to Identify Business restored. Response Guard has no outgoing/send connection. No messages sent and no Sheet/business-data writes.
- Next: enable MCP access on the existing `bale_crm` workflow (without activating/publishing), inspect its actual sender, and test with a mock/test destination. Only revisit Sheets after the send-path test.

## Outbound-send path blocker — 2026-10-11T20:17:08.114Z UTC

- `bale_crm 2` (the tested answer workflow) has no send node and `Response Guard` has no outgoing connection. Keep it inactive/unpublished.
- Existing `bale_crm` workflow ID `AmF6qbmcUcx46BqE` is listed but `availableInMCP=false`; its detail-read was rejected until MCP access is enabled on its workflow card/settings. It remains inactive; no activation/publish action was made.
- No native Bale send node appeared in node search; generic HTTP Request is available, but no endpoint or credential is known safely. No messages sent.
- Next required step: user enables MCP access on the existing `bale_crm` workflow (without publishing/activating); then inspect the existing sender and conduct a mock/test-destination send test. Google Sheets remain deferred.

## Historical checkpoint before executions 2355/2357 — 2026-10-11T18:39:54.117Z UTC

- **LIVE_VERIFIED:** Product Evidence Analyst CURRENT REQUEST projection remains applied. Main workflow `bale_crm 2` (ID `5JoiNHqrA5YFLnYS`) has current versionId `9e1a96dd-7c17-4ccf-8f6b-9ebfa791ff09`; it remains inactive/unpublished (`active=false`, `activeVersionId=null`, `triggerCount=0`), with 71 nodes.
- **EXECUTION_VERIFIED — Execution 2349:** `error`, `2026-10-11T17:42:36.316Z`–`2026-10-11T17:43:58.834Z`; `Groq - Customer State [GPT-OSS-120B]` / `Customer State & Style Analyst` failed with `Connection error.` before Product Evidence Analyst or Response Guard.
- **EXECUTION_VERIFIED — Execution 2354:** `error`, `2026-10-11T18:36:00.819Z`–`2026-10-11T18:36:28.842Z`; `Load Business Profile` failed with `The connection to the server was closed unexpectedly, perhaps it is offline.` before Product Evidence Analyst or Response Guard.
- **OFFLINE STRUCTURAL CHECK:** existing `Build Answer Context` input from Execution 2349 had two request tasks (product + service). Applying the exact projection logic to that saved payload retains `message`, `requested_domains=["product","service"]`, and one product task (domain/role/type/mission/filters), omitting the service task. Serialized request projection decreased from 798 to 386 characters. This is an offline evaluation of existing data, not an invocation of Product Evidence Analyst and not a regression PASS.
- **Credential diagnosis limit:** a read-only credential inventory found Google Sheets and Groq credential records, but the workflow details do not expose a reliable mapping from these nodes to exact credential IDs, and the tools available here do not confirm credential authentication/connectivity. No credentials were modified.
- **Result:** T-095 remains **BLOCKED/INCONCLUSIVE** — there is evidence the expression performs the intended structural projection, but no successful live run reached Product Evidence Analyst or Response Guard. Do not call it PASS/FAIL and do not start a third workflow execution before independently verifying the upstream connections.
- **LIVE_VERIFIED restoration:** TEMP Caller Test Trigger and TEMP Caller Test Input are both `disabled=true`; TEMP input is restored to the service-only request `تعویض روغن موتور برای پژو 206`. Response Guard has no outgoing connection. Workflow inactive/unpublished.
- **Next:** use the n8n UI to verify the exact Google Sheets credential used by Load Business Profile and Groq credential used by Customer State are correctly attached and healthy; do not change credentials blindly. Once both upstream connections are confirmed stable, resume the same T-095 scenario once and check the live Product Evidence output.
- No activation, outbound message, or deliberate CRM/Google Sheets/Qdrant write occurred as part of this audit.
> نقطهٔ ادامهٔ مشترک برای هر چت. این checkpoint وضعیت را تا آخرین read-back تأییدشده نشان می‌دهد و وضعیت پس از timeout را قطعی جلوه نمی‌دهد.

- Last update: 2026-10-11T17:44:13.823Z UTC.
- Canonical repo: https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory
- Phase: **T-091/T-092 exact-code source gap and Guard behavior are closed within source limits; T-093/T-094 regressions passed. T-095 role-specific input audit has a concrete projection redundancy, but the last n8n update outcome needs live read-back before testing.**
- Closed exact-code source result: Google Sheet `product` has 20 rows and only headers `Product_ID, Name, Category, Price, Inventory, Brand, Car, Description`. Product_ID 1016 is “باتری 55 آمپر”, Price=3200000, Inventory=5, Brand=سپاهان, Car=پژو 206, Description=“باتری 55 آمپر مناسب پژو 206”. No SKU/Product_Code/Model_Code source field exists.
- Exact-code response regression: Execution 2346 accepted. P-206-55 was not attributed to Product_ID 1016; similar candidate was labeled separately; price and inventory appear once; response stays `partial/review_required`.
- Latest mixed-domain baseline for T-095: Execution 2321 succeeded through Response Guard (2026-10-11T16:23:21.353Z–16:25:09.089Z). All six Answer System agents and Guard succeeded.
- T-095 audit report: `backups/bale_crm_2_t095_projection_audit_2026-10-11.json`. Baseline sizes are character-count proxies, not actual token use: Customer State 5,142 combined; CRM Question Prioritizer 6,096; Product Evidence 4,548; Service Evidence 4,828; Response Strategy 8,124; Response Writer 10,959.
- Concrete redundancy: Product Evidence Analyst and Service Evidence Analyst both receive all task details from the entire request object, including the opposite domain's task. Planned first change: narrow only Product Evidence Analyst's CURRENT REQUEST projection to current message + requested domains + product tasks (domain/role/type/mission/filters). Product status/records/customer preferences and the system prompt must stay unchanged.
- Pre-change sanitized snapshot committed: `backups/bale_crm_2_t095_pre_product_evidence_projection_2026-10-11.json`, commit `6e0c69d693a710f6bb7849ce26e12b62ec8658da`, captured from workflow version `629926f7-2822-44bf-8270-9d2f4c8b0730`.
- **Unconfirmed live-operation state:** the tool call attempting the one-field Product Evidence prompt update timed out before returning its validation/update/read-back result. Subsequent read-only n8n calls returned connection failure. Therefore the exact current workflow version and whether that one property changed are **not currently verified after the attempt**. No post-attempt test was started. Do not assume success or retry the write until read-back is available.
- Last confirmed pre-attempt live state: main workflow `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`, versionId `629926f7-2822-44bf-8270-9d2f4c8b0730`, 71 nodes, inactive/unpublished, no production triggers, TEMP caller nodes disabled, Response Guard disconnected.
- Immediate next action: reconnect to n8n, read current version and Product Evidence Analyst text, compare against the pre-change snapshot, then either validate/apply the single projection change if unchanged or verify the intended new text if already applied. Only then run one mixed-domain regression and verify evidence, coverage/status, Toman, CRM question semantics, and Guard.
- T-088 currency propagation, T-089 product-only, T-090 vehicle-filter normalization, and T-091–T-094 tests remain closed within their recorded scopes; do not rerun them without contradictory evidence.
- Safety constraints: keep workflow inactive/unpublished; no outbound message; no Google Sheets/Qdrant/CRM writes; no Product Indexer inline Gemini key or Qdrant auth/network/TLS changes. Preserve evidence, retrieval coverage/status, configured price currency, customer active cases/open questions, and approved `ask_now`.
- References: `NEXT_ACTION.md`, `TEST_INDEX.md`, `SESSION_COORDINATION.md`, `SESSION_LOG.md`.

## آخرین تست‌های بسته‌شده

- **T-082 / Execution 2223 — PASS:** تجمیع هم‌زمان product و service؛ Product_ID 1004/1005 و Service_ID 2001/2002؛ هر دو status=success، `retrieval.status=complete` و `required_retrieval_complete=true`. شمارش خام پس از اصلاح mirror double-count درست است (۲ برای هر دامنه).
- **T-082 / Execution 2218 — initial run:** منطق آرایه‌ها و وضعیت درست بود اما مقدار `raw_result_count` در اثر دریافت دوبارهٔ همان آیتم از Merge دوبرابر شده بود؛ اصلاح شد و Execution 2223 به‌عنوان rerun پذیرفته شد.
- **T-083 / Execution 2228 — PASS:** فیلتر دقیق برند ساختگی، صفر نتیجهٔ معتبر؛ product status=empty، count=0، بدون issue.
- **T-084 / Execution 2231 — PASS:** خطای کنترل‌شدهٔ «Workflow does not exist» در Product Lookup به‌جای متوقف‌کردن workflow به aggregator رسید؛ product status=error، کلی status=failed، `required_retrieval_complete=false` و issue از نوع `lookup_error`. Workflow execution خودش success بود تا diagnostics قابل خواندن بماند. شناسهٔ زیرworkflow بلافاصله restore شد.
- **T-081 / Execution 2215 — PASS:** direct Product Query Builder regression؛ Product_ID 1004 رتبهٔ اول.

## قرارداد تجمیع و رفتار

- یک خروجی با envelope پایدار `request`, `business`, `customer`, `retrieval`, `knowledge` ساخته می‌شود.
- آرایه‌های داده فقط در `knowledge.<domain>` هستند؛ `retrieval.domains.<domain>` فقط وضعیت، task/search metadata، شمارنده و خطا را نگه می‌دارد.
- وضعیت domain می‌تواند `not_requested`, `success`, `empty`, `error`, `missing_result`, `partial`, یا `unexpected_result` باشد؛ empty با error/missing یکی نیست.
- شش Execute Workflow lookup call برای ادامه‌دادن روی error و خروجی‌دادن هنگام نبود item پیکربندی شده‌اند. مسیر خطا به‌صورت کنترل‌شده روی Product Lookup واقعاً تست شده؛ پنج call دیگر جداگانه با خطای تزریقی تست نشده‌اند.
- رکوردهای تکراری از payload نهایی حذف می‌شوند؛ شمارش raw از تکرار همان execution item که صرفاً از Merge دوباره دیده می‌شود دوباره افزایش نمی‌یابد.
- Relation filter از business config می‌آید؛ اگر match پیکربندی‌شده پیدا نشود، safeguard قدیمی نتایج خدمات را یک‌باره حذف نمی‌کند.

## سلامت پایه و محدودیت‌ها

- Product coverage: PASS برای IDs 1001–1020 در snapshot خوانده‌شده.
- Service source/Qdrant parity: PASS برای IDs 2001–2050 در snapshot Execution 2101/2102.
- Semantic ranking روی smoke set: PASS برای رتبهٔ هدف در queryهای آزموده‌شده؛ specificity بدون فیلتر PARTIAL.
- Relation rules: PASS روی سه مثال؛ generic support برای domainهای آینده اثبات نشده.
- Product follow-up + direct query: PASS برای نمونه‌های ثبت‌شده، نه تمام follow-upها.
- Token savings فقط با character-count proxy سنجیده شده، نه token count دقیق.
- CRM-assisted با تاریخچهٔ واقعی مشتری DEFERRED؛ `technical_specs` خارج از محدودهٔ فعال است.
- هشدار غیرمسدودکنندهٔ disconnected `Edit Fields` همچنان وجود دارد؛ در این مرحله تغییر نکرد.



## Answer System checkpoint — Draft v0.1 recorded
- Updated: 2026-10-11T06:39:21.249Z UTC; local 2026-10-11T09:39:21.249+03:00 Europe/Helsinki.
- Phase: Answer System goals and architecture documented; implementation has not yet changed n8n.
- Design file: `ANSWER_SYSTEM_DESIGN.md` v0.1. It specifies factual grounding, all-question coverage, correct handling of success/empty/error/partial/missing, generic business configuration, context projections, token measurement, a bounded acceptance suite, and staged implementation.
- Retrieval baseline is already closed to its documented bounds: T-082/2223 multi-domain aggregation PASS; T-083/2228 empty-result handling PASS; T-084/2231 controlled lookup-error reporting PASS. Product IDs 1001–1020 and service IDs 2001–2050 parity are documented; do not re-run them without contradictory evidence.
- Prior context optimization: Task Generator fixed-case combined character proxy 5403→4662 (−13.7%); Product Query Builder systemMessage 2233→1445 (−35.3%) with target rank #1 in Execution 2212. These are character proxies, not exact token usage.
- User constraints: current Qdrant semantic limits accepted; structured SQL improvements are future scope. `technical_specs` is future scope. Real-history CRM Lookup validation is deferred until real CRM history data is ready. Give each AI node enough task-relevant input without passing unrelated full payloads or deleting useful context.
- Preflight now verified live: workflow versionId=3283a019-01b6-4264-b67a-12f5823058ed, updatedAt=2026-10-11T06:14:36.275Z, 50 nodes, active=false, activeVersionId=null; sanitized backup `backups/bale_crm_2_retrieval_aggregation_v1_2026-10-11.json` has the same versionId and node_count=50 (GitHub blob SHA 369ac2ba484cfd5e69236b2c12af87d61311b4eb). No workflow write occurred. Next: add and test only deterministic answer-context projection in the inactive draft before adding the first Answer Agent. No publish, outbound send, or business-data writes.
- Resume rule: if interrupted, continue from this checkpoint and `NEXT_ACTION.md`; do not re-audit retrieval or recreate its aggregator.

## Guardrails

- Workflow غیرفعال و منتشرنشده بماند؛ طراحی پاسخ‌گو آغاز شده، اما هنوز نود پاسخ‌گو ساخته نشده است.
- هر پیاده‌سازی فقط در draft و پس از read-back نسخهٔ زنده و snapshot sanitized انجام شود؛ هر بار یک تغییر، یک تست.
- هیچ پیام واقعی Bale ارسال نشود و هیچ write به Google Sheets/Qdrant/CRM جز با برنامهٔ مشخص و تأییدشده انجام نشود.
- CRM واقعی، technical_specs و SQL در محدودهٔ این گام نیستند.


## Latest checkpoint — CRM-aware multi-agent response scaffold (2026-10-11)
- Live workflow read-back: `bale_crm 2`, ID=`5JoiNHqrA5YFLnYS`, versionId=`40169ac5-1944-4d4c-8f02-ddc4f1e9da02`, **71 nodes**, `active=false`, `activeVersionId=null`, `triggerCount=0`.
- Added deterministic `Build Answer Context` after `Knowledge Builder`, 6 named Agent nodes, 6 named Groq Chat Model nodes, conditional product/service analysis branches, a 4-input parallel-analyses merge, deterministic context-builder nodes and deterministic `Response Guard`.
- Parallel analysis roles: Customer State & Style; CRM Question Prioritizer; Product Evidence (runs only when product requested); Service Evidence (runs only when service requested). Then Response Strategy Agent and one Response Writer Agent.
- All 21 new node configurations passed `validate_node_config`. Main graph connections were read back and matched the expected topology. No node execution has been run.
- **Credentials pending:** all six new Groq Chat Model nodes have no credential assigned. Wait for user-side credential setup before any execution; API secrets must be entered in n8n Credentials, not pasted in chat.
- No Send/Bale connection. No workflow publication/activation, no external message sent, and no Google Sheets/Qdrant/CRM writes.
- CRM Question Prioritizer proposes at most one material current question, recognizes direct answers to open questions and emits structured update candidates. These are not yet written back to the customer sheet; sheet writeback needs a schema-aware follow-on step.
- Survey/satisfaction collection and proactive follow-up/lifecycle automation explicitly remain a later separate phase.
- Snapshot: `backups/bale_crm_2_answer_agents_scaffold_2026-10-11.json` (sanitized; no credentials/execution history; not guaranteed importable).
- Next action: user configures Groq credentials for the named model nodes; then verify model availability and run a controlled draft-only test. Do not publish or send.

 
## Corrected live checkpoint — 2026-10-11 (supersedes stale workflow pointer)
- Main workflow `bale_crm 2` now read back as versionId=`c1b1416a-b68c-4009-bdf0-1848a0bf1102`, 71 nodes, inactive, `activeVersionId=null`, zero triggers. The previous read had 49 nodes, did not contain the Answer System, used the old 5,923-character Knowledge Builder, and had both TEMP test nodes enabled. That state was backed up to `backups/bale_crm_2_live_pre_recovery_49nodes_2026-10-11.json`, then restored from the prior verified scaffold snapshot. Current read-back confirms the retrieval aggregation contract, Enforce Configured Relation Filters, all six Agent nodes, all six Groq model nodes and both TEMP nodes disabled.
- Schema validation: all 21 answer-scaffold/model/guard node configs pass. The main workflow remains inactive/unpublished and no Response Guard -> Send connection exists. Groq model credentials are still absent; no Answer Agent runtime test was executed. T-085 remains unrun.
- Product Indexer draft is versionId=`03fdb420-b7e7-425f-a3ea-3256cfdb0a4c`, active=true, activeVersionId=`38f32a65-5c5e-456c-b565-893d197fc7e6`, 15 draft nodes, 3 webhook triggers. The active and draft versions differ in four node parameters: Default Data Loader1, HTTP Qdrant1, Product Search Webhook and Service Search Webhook. Do not assume the draft's recent changes are serving production.
- Added two draft-only validation nodes so the product-search and service-search webhook routes accept only `mode=search`; schema validation passed. Because the workflow's published version remains unchanged and active, these guards are not yet in production. No publish/activation occurred.
- Product Lookup and Service Lookup explicitly call `/webhook/product-search` and `/webhook/service-search`; these are live dependencies and must not be deleted as test inputs. The extra UUID webhook has no caller reference among workflows available to MCP, but an external ingestion client is not ruled out, so it was not disabled.
- Important security finding: the active Product Indexer has no authentication configured on its three webhook nodes. A recorded production webhook request carried a Tailscale Funnel marker. The loader chooses `index` by default if neither mode nor operation is specified, and both search and index routes share the same loader/switch; therefore the public search endpoints must be protected from indexing requests before the guarded draft is published. The UUID indexing webhook also needs authentication or an explicit decision to disable it.
- Important security finding: the `HTTP Gemini` node stores an inline `x-goog-api-key` value in its parameters. Do not copy it to other locations or paste it in chat; revoke/rotate it in Google AI Studio / Google Cloud and replace the inline key with a protected credential-based setup. The secret is not included in the snapshot.
- Qdrant is accessed using HTTP REST on `host.docker.internal:6333`; HTTP REST itself is supported, but requests currently contain no Qdrant authentication header. Verify Qdrant binds only to a trusted/private interface and is not publicly reachable. For multi-host/production access, configure authentication and TLS as recommended by Qdrant.
- Product Indexer audit backup: `backups/product_indexer_draft_search_guards_2026-10-11.json` (current draft plus active-version graph, secrets redacted).


## Latest checkpoint — Groq credentials and model choice (2026-10-11T12:50:30Z)
- Live read-back after model routing: main workflow versionId=`990155a5-a9bd-495a-9122-b4c09ba9ab77`, 71 nodes, inactive/unpublished, no active version or production triggers.
- Six named Groq credential assignments were applied to the six matching model nodes. Separate credential smoke workflow `lTrzpy8mTuNLvcxP`, execution 2234, independently verified all six exact credentials against their chosen model IDs; all six returned exactly `OK`.
- Model comparison workflow `vmGkabR135pTgfPi`: execution 2232 showed correct CRM routing and fact boundaries for GPT-OSS-20B/120B, but Qwen hit 429 due the 1000-token output reservation. Execution 2233 reduced the cap to 250 so all three returned outputs; this truncated GPT-OSS results and is not suitable for a fair speed ranking. Model routing decision is practical and provisional: GPT-OSS-120B for CRM prioritization, product evidence, strategy and writing; GPT-OSS-20B for customer-state/style and service evidence.
- T-085 is marked PASS WITH LIMITATIONS for dedicated credential availability and benchmark smoke coverage; T-086 is the next new logical test: controlled main-draft integration only.
- The temporary benchmark and credential smoke workflows remain inactive/manual-only. No user-facing sends, production activation, or business-data writes were performed.
- User specifically instructed not to change the Gemini key and Qdrant security/configuration; these remain untouched.


## Latest checkpoint — T-086 Answer System integration and grounding fixes (2026-10-11T13:20:30Z)
- Main live read-back: versionId=`0a629870-85a9-4a0c-931b-6a2e44b8c975`, 71 nodes, inactive/unpublished, activeVersionId=null, triggerCount=0.
- Current main-draft model routing read back as all six nodes = `openai/gpt-oss-120b`; all six roles remain wired to their matching Agent. No Qwen in main.
- Execution 2235 (service-only) passed through Guard but exposed ungrounded claims about high quality and preference for 5W30. Fixed downstream prompts/guard rules.
- Execution 2238 (product + service) passed through Guard but exposed inaccurate Service Evidence status=partial despite full coverage, invented currency “ریال”, and a current question copied from deferred candidates. Fixed the evidence status rule; deterministic writer context now passes only the exact `ask_now` question; Writer/Guard prohibit ungrounded comparisons and currency guesses.
- Execution 2249 (service-only after first fixes): Service Evidence returned success 2/2 and writer emitted prices with explicit unknown currency, with no unsupported grade recommendation.
- Execution 2252 (product + service after final fixes) success, final node Response Guard. Product 1016 / price 3,200,000 / inventory 5; Services 2001 and 2002 / price 250,000 / 30 minutes / explicit availability / grades 5W30 and 10W40. Both domain retrievals completed, all answer roles executed, and evidence IDs matched. Since no currency unit exists in source/config, Guard correctly set answer_status=partial, guard.status=review_required, diagnostic currency_unit_unspecified_in_source. This is a safe limitation, not a guessed currency.
- Source and configuration were only read; no business rows changed. No outbound message, workflow publish/activation, Sheet/Qdrant/CRM write. TEMP caller nodes were disabled and input restored after the tests.
- Backups:
  - `backups/bale_crm_2_t086_pre_fixes_2026-10-11.json` — pre-fix (version `e3610279-f009-45d0-825a-21a440f711b5`).
  - `backups/bale_crm_2_t086_after_evidence_fix_2026-10-11.json` — after service-status fix, before final deterministic writer/guard amendments.
  - `backups/bale_crm_2_t086_final_2026-10-11.json` — final live draft snapshot (version `0a629870-85a9-4a0c-931b-6a2e44b8c975`), sanitized and not guaranteed importable.
- Next logical test: T-087, resolve official currency-unit configuration (ask user/business owner; do not assume), then verify price formatting and edge cases for ask_now null, no stock, empty/error/partial retrieval.


## Latest checkpoint — T-088 currency propagation (supersedes earlier T-087 currency blocker)
- Updated: 2026-10-11T15:42:38.699Z.
- Test verdict: **PASS WITH LIMITATIONS for the currency path**. Execution 2287 succeeded through Response Guard after the initial acceptance failure in Execution 2282 exposed two missing currency-propagation points.
- Current main workflow: `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`, versionId `c68f8bff-dcc9-42b4-a5cf-957eab3939ec`, 71 nodes, `active=false`, `activeVersionId=null`, `triggerCount=0`.
- Currency: business `A001` is temporarily configured to use `تومان`. An explicit `row.price_currency_unit` value takes precedence. This fallback is scoped only to A001; other businesses are not defaulted to Toman. No Google Sheet was changed.
- Verified propagation path: Build Business Profile → Knowledge Builder → Build Answer Context → Build Response Planning Context → Build Response Writer Context → Response Guard. On Execution 2287, the product price 3,200,000 and service price 250,000 were emitted as `3,200,000 تومان` and `250,000 تومان`. No currency-unresolved diagnostic remained and Guard status was `passed`.
- Output status was `clarification_required` because the CRM prioritizer approved one question about a previous oil complaint; it was not a currency failure. The retrieved battery record did not contain exact model code `P-206-55`, and the answer disclosed that limitation.
- Execution 2282 is retained as a failed acceptance attempt even though n8n itself returned success: writer context lacked the unit and Guard still marked currency unresolved. Two fixes were applied and the scenario was rerun as 2287.
- Final live safety state: 71 nodes; workflow inactive/unpublished; no production triggers; TEMP caller trigger/input disabled and input code restored; Response Guard has no outgoing connection. No Google Sheets/Qdrant/CRM writes and no outbound message occurred. Product Indexer Gemini key and Qdrant auth/network/TLS were unchanged.
- Snapshots/reports: `backups/bale_crm_2_pre_t088_currency_2026-10-11.json`, `backups/bale_crm_2_t088_currency_final_2026-10-11.json`, and `backups/bale_crm_2_t088_currency_test_2026-10-11.json`.
- Next action: **T-089 — live draft-only product-only and service-only acceptance tests**, then summarize any remaining blockers before discussing activation.


## Latest checkpoint — T-089/T-090 single-domain acceptance and filter-key normalization
- Updated: 2026-10-11T15:56:38.622Z.
- T-089 product-only Execution 2292 passed: Product_ID 1016, battery 55Ah for Peugeot 206, Price 3,200,000, Inventory 5; answer used 3,200,000 تومان, and Guard passed.
- T-089 service-only Executions 2295/2298 exposed that the final answer was correct but raw service lookup returned IDs 2001–2005 across Peugeot 206, Peugeot 207, Peugeot 405 and Samand. Task Generator emitted filter keys with mixed casing (Category, Car, Related_Product). The previous relation normalizer added some lowercase keys, but Build Final Tasks later dropped unsupported mixed-case keys and lost the car constraint.
- Fix in Enforce Configured Relation Filters: case-insensitive filter key canonicalization against the exact aliases configured per domain. Conflicting duplicate aliases now throw explicitly rather than silently choosing a value.
- T-090 Execution 2301 passed: normalized service filters retained category=تعویض و سرویس, car=پژو 206, related_product=روغن موتور; Service Lookup returned exactly two records, IDs 2001 and 2002, both for Peugeot 206. Answer: 250,000 تومان, 30 minutes, two grades 5W30/10W40 available; Response Guard status passed and evidence fields included Availability.
- T-089/T-090 structured report: backups/bale_crm_2_t089_t090_acceptance_2026-10-11.json.
- Final sanitized snapshot after cleanup: backups/bale_crm_2_t090_filter_normalization_final_2026-10-11.json.
- Final live workflow: bale_crm 2, versionId 01b2ab6a-0967-45e1-a712-7fa63cdce5f6, 71 nodes, inactive/unpublished, no production triggers; TEMP caller nodes disabled, input restored, Response Guard disconnected. No Sheets/Qdrant/CRM writes, no outgoing customer messages, no publish/activation.
- Currency remains a temporary pilot fallback only for business A001; explicit row.price_currency_unit takes precedence. No business configuration sheet was edited.
- Remaining issue: Product_ID 1016 does not provide exact source evidence for code P-206-55. Next action is T-091, tracing that code through the source row, indexer metadata, and lookup output without inventing an alias.


## Latest checkpoint — T-091 through T-094 (supersedes the T-090 next-action pointer)
- Updated: 2026-10-11T16:29:00.090Z.
- T-091 source audit: live read-only Google Sheets execution 2304 returned 20 product rows. Headers are Product_ID, Name, Category, Price, Inventory, Brand, Car, Description. Product_ID 1016 is “باتری 55 آمپر”, Price=3200000, Inventory=5, Brand=سپاهان, Car=پژو 206, Description=“باتری 55 آمپر مناسب پژو 206”. There is no SKU/Product_Code/Model_Code column.
- The active Product Indexer payload carries only Product_ID, Name, Category, Price, Inventory, Description, Brand, Car; no exact-code metadata. The query for P-206-55 was preserved upstream; returned record 1016 is a semantic match, not proof of that code.
- T-092 Execution 2314: when explicit identifier P-206-55 was absent from source, Guard rewrote unsupported exact-match wording to the actual candidate record, marked answer partial, recorded unresolved product_identifier, set clarification_required=true and guard review_required, and downgraded the associated CRM memory candidate to mentioned.
- T-093 Execution 2317 PASS: normal battery query without explicit code returned 3,200,000 تومان and inventory 5; answer complete and Guard passed.
- T-094 Execution 2321 PASS: product lookup returned Product_ID 1016 for Peugeot 206; service lookup returned only Service_IDs 2002 and 2001 for the same car. Final answer used 3,200,000 تومان, 250,000 تومان, duration 30 minutes and source-backed availability/specifications. Guard passed, no unresolved request.
- Do not invent a value for P-206-55; source/index schema lacks an authoritative exact-code field.
- Currency pilot remains A001 → تومان, with explicit row.price_currency_unit taking precedence. No Google Sheet has been modified.
- Final sanitized snapshot: backups/bale_crm_2_t093_identifier_guard_final_2026-10-11.json; structured report: backups/bale_crm_2_t091_t094_source_and_guard_acceptance_2026-10-11.json.
- Final live workflow: bale_crm 2, versionId ae943831-65da-4f32-b73a-312554b8c61c, 71 nodes, inactive/unpublished, no production triggers; caller test nodes disabled/input restored, temporary source probes removed/archived, Response Guard disconnected. No Sheets/Qdrant/CRM writes or outgoing messages.
- Next: T-095 audit each Answer System agent’s input projection and character volume from execution 2321; reduce only demonstrably irrelevant context while preserving evidence.


## Latest checkpoint — T-091/T-092 closed; T-095 next
- recorded_at_utc: 2026-10-11T16:52:05.585Z.
- recorded_at_local: 2026-10-11T19:52:05.585+03:00 Europe/Helsinki.
- T-091 direct source audit Execution 2304 confirmed no SKU/Product_Code/Model_Code field in the 20-row Product sheet. Product_ID 1016’s actual record is battery 55Ah for Peugeot 206, price 3,200,000 تومان, inventory 5, brand Sepahan.
- T-092 exact-code Guard final regression Execution 2346: query explicitly requested P-206-55; Qdrant semantically returned Product_ID 1016 without a code. Final answer labeled it as a similar catalog record, preserved greeting, showed price/inventory once, disclosed exact-code absence, answer_status=partial, guard=review_required, unresolved product_identifier. Do not claim an exact match.
- Intermediate regression trail remains in SESSION_LOG.md: 2326 had duplicated price/stock; 2329 fixed duplication but had greeting/punctuation issue; 2343 corrected separation but lost greeting; 2346 fixed both and passed acceptance.
- T-094 mixed product+service reruns Execution 2330 and 2337 passed: battery price/stock and Peugeot 206 oil-change price, duration and availability remained correctly grounded; Guard passed.
- Final live safety read-back: workflow versionId `629926f7-2822-44bf-8270-9d2f4c8b0730`, 71 nodes, inactive/unpublished, no production triggers. TEMP caller trigger/input disabled; input restored to `تعویض روغن موتور برای پژو 206`; temporary source probe nodes removed/archived; Response Guard disconnected. No Sheets/Qdrant/CRM writes, no outbound messages, no activation.
- Backup immediately before cleanup: `backups/bale_crm_2_t091_final_pre_cleanup_2026-10-11.json`; last Guard-code backup: `backups/bale_crm_2_t091_pre_guard_greeting_2026-10-11.json`.
- Next: T-095 audit role-specific input projections and rendered input character counts from Execution 2321. Character count is a proxy, not exact token usage.
## Prior checkpoint — T-239 PASS: full-path inverse relation intersection preserves shared category only; cleanup verified (Execution 2550; 2026-10-14)

- Two tied synthetic rules targeted `service_catalog`, both had non-empty related_* signals and shared `category="سرویس عمومی مشترک"`, but their car constraints conflicted (`مدل X7` vs `مدل Y9`). Request: only service related to explicit `قطعه مرتبط D2`.
- **PASS — 23/23 assertions.** Planner returned service|required and one assigned service_request. Task Generator preserved D2 and did not select a category or car. Enforcer added shared category and did not select either conflicting car.
- Execution 2550 succeeded (2026-10-14T22:00:53.638Z–22:00:58.919Z). Only TEMP Trigger/Input, both model nodes, Planner, Merge3, Task Generator and Enforcer ran. Enforcer output terminal; no retrieval/integration.
- Pretest: `backups/bale_crm_2_t239_pretest_live_snapshot_2026-10-14.json`; pre-execution: `backups/bale_crm_2_t239_preexecution_inverse_partial_relation_intersection_2026-10-14.json`; pre-cleanup evidence: `backups/bale_crm_2_t239_execution2550_precleanup_2026-10-14.json`.
- **Cleanup PASS:** final version `026b7e68-1ac5-4bed-b4bd-18a0f6e3f568`, updatedAt `2026-10-14T22:02:34.458Z`; inactive/unpublished, zero triggers, 72 nodes / 90 edges, all node objects and connections exactly equal to T-238 post-cleanup baseline, exact If.main order, TEMP disabled/code/routes restored, guards intact. Snapshot: `backups/bale_crm_2_t239_execution2550_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-238 PASS: full Planner → Task Generator → Enforcer tie-intersection regression; cleanup verified (Execution 2549; 2026-10-14)

- Reused T-237's two synthetic relation rules targeting `service_catalog`: both had non-empty related_* relevance signals and shared `car="مدل X7"`; only the asset-origin rule supplied `category="سرویس عمومی A"`. User request was explicitly only for service related to `قطعه مرتبط D2`.
- **PASS — 20/20 assertions.** Planner emitted `service_catalog|required` and one assigned `service_request`; Task Generator emitted exactly one service task, preserved explicit `related_product="قطعه مرتبط D2"`, and did not invent category. Enforcer added shared `car="مدل X7"` and omitted one-sided category.
- Execution 2549 succeeded (2026-10-14T21:53:47.083Z–21:53:52.059Z). Executed only TEMP Trigger/Input, Groq Chat Model1, Planner Agent, Merge3, Groq Chat Model2, Task Generator Agent and Enforcer. Enforcer output was terminal; no retrieval/integration ran.
- Pretest snapshot: `backups/bale_crm_2_t238_pretest_live_snapshot_2026-10-14.json`; pre-execution snapshot: `backups/bale_crm_2_t238_preexecution_full_path_partial_relation_intersection_2026-10-14.json`; pre-cleanup evidence: `backups/bale_crm_2_t238_execution2549_precleanup_2026-10-14.json`.
- **Cleanup PASS:** final live version `02435a71-68ac-4b42-9856-a41a6a2ac4b5`, updatedAt `2026-10-14T21:55:55.580Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges, full node/connection parity with T-237 post-cleanup baseline including exact If.main order, TEMP disabled/original code/routes restored, Enforcer→Merge4 restored, fail-closed Switch outputs intact and Response Guard output disconnected. Post-cleanup snapshot: `backups/bale_crm_2_t238_execution2549_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-237 PASS: only constraints present in every tied best candidate are emitted; cleanup verified (Execution 2548; 2026-10-14)

- Two synthetic rules tied for a required service task with explicit `related_product="قطعه مرتبط D2"`. Both rules targeted `service_catalog`, had the same car `مدل X7` and non-empty relation signal, but only one supplied a category.
- **PASS — 17/17 assertions.** Enforcer preserved explicit D2, added shared car `مدل X7`, omitted the one-sided category and returned the original one-task/empty-optional-domains contract. Only TEMP Trigger/Input, Merge3 and Enforcer ran.
- Cleanup PASS at version `2c160f01-7b3d-4e57-9b0e-64099705ba64`, updatedAt `2026-10-14T21:43:49.594Z`; inactive/unpublished, 72 nodes / 90 edges, exact node/connection parity with T-236 baseline, TEMP disabled, original code/routes restored, fail-closed Switch outputs and Response Guard preserved.
- Evidence: `backups/bale_crm_2_t237_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t237_preexecution_partial_relation_intersection_2026-10-14.json`; `backups/bale_crm_2_t237_execution2548_precleanup_2026-10-14.json`; `backups/bale_crm_2_t237_execution2548_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-236 PASS: no relation signal means no relation defaults are injected; cleanup verified (Execution 2547; 2026-10-14)

- Generic synthetic service request; one required `service_catalog` task with empty filters; no configured relation values in the current message or mission. Despite a configured rule, Enforcer left the task and `filters={}` unchanged.
- PASS 16/16 assertions. Only TEMP Trigger/Input, Merge3 and Enforcer ran; no model or retrieval/integration node ran.
- Cleanup PASS at `394faf87-55dd-4a33-b5db-17d47dc3dc94`, inactive/unpublished, 72 nodes / 90 edges, exact node/connection parity with T-235 baseline, TEMP disabled and original code/routes restored.
- Evidence: `backups/bale_crm_2_t236_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t236_preexecution_no_relation_signal_2026-10-14.json`; `backups/bale_crm_2_t236_execution2547_precleanup_2026-10-14.json`; `backups/bale_crm_2_t236_execution2547_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-235 PASS: highest-score relation candidate wins over lower ties; cleanup verified (Execution 2546; 2026-10-14)

- Three synthetic rules targeted `service_catalog`. The winning source-name match scored +5 plus the related_* relevance signal +3; two lower candidates scored 3 each. Enforcer applied only the winner's category `سرویس ویژه A` and car `مدل منتخب M1`, preserving explicit D2. PASS 17/17.
- Cleanup PASS at `67aa3151-6047-4a7b-85cf-5055b57030a4`: inactive/unpublished, 72 nodes / 90 edges, exact baseline parity, TEMP disabled and routes/code restored.
- Evidence: `backups/bale_crm_2_t235_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t235_preexecution_candidate_score_precedence_2026-10-14.json`; `backups/bale_crm_2_t235_execution2546_precleanup_2026-10-14.json`; `backups/bale_crm_2_t235_execution2546_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-234 PASS: inverse tie adds shared car and omits conflicting category; cleanup verified (Execution 2545; 2026-10-14)

- Two synthetic service relation rules tied while category differed (`سرویس عمومی A` vs `سرویس عمومی B`) and car matched (`مدل X7`). Enforcer preserved `related_product="قطعه مرتبط D2"`, added only the shared car and omitted category.
- PASS 16/16 assertions. Only TEMP Trigger/Input, Merge3 and Enforcer executed. Cleanup PASS at `27495e9b-4450-4945-b828-959837f27110`, inactive/unpublished, 72 nodes / 90 edges, exact baseline parity, TEMP disabled and routes restored.
- Evidence: `backups/bale_crm_2_t234_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t234_preexecution_inverse_relation_tie_2026-10-14.json`; `backups/bale_crm_2_t234_execution2545_precleanup_2026-10-14.json`; `backups/bale_crm_2_t234_execution2545_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-233 PASS: tied relation rules emit only shared constraints; cleanup verified (Execution 2544; 2026-10-14)

- Two synthetic rules tied on the explicit related_product relevance signal. Both shared category `سرویس عمومی`, but car conflicted (`مدل X7` vs `مدل Y9`). Enforcer added the common category, preserved explicit D2 and left car absent.
- PASS 16/16 assertions. Cleanup PASS at `ec025ffe-fd43-4c9e-8db7-464e2bda5d1a`, inactive/unpublished, 72 nodes / 90 edges, exact graph/config parity and TEMP disabled.

## Prior checkpoint — T-232 PASS: Enforcer fix holds on full Planner→Task Generator path; cleanup verified (Execution 2543; 2026-10-14)

- Reused the synthetic service-only T-229 case with explicit `related_product="قطعه مرتبط D2"`, rule default `کالای نمونه C1`, category `سرویس عمومی`, car `مدل X7`. Planner selected service_catalog|required; Task Generator omitted category/car; patched Enforcer added both and preserved the explicit relation.
- PASS 15/15 assertions. Only TEMP Trigger/Input, both model/agent pairs, Merge3 and Enforcer ran; no retrieval/integration node ran.
- Cleanup PASS at `260f1654-e0d5-409b-af9c-0e773f595a96`, inactive/unpublished, 72 nodes / 90 edges, exact node/connection parity, TEMP disabled and original routes restored.
- Evidence: `backups/bale_crm_2_t232_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t232_preexecution_full_path_enforcer_fix_2026-10-14.json`; `backups/bale_crm_2_t232_execution2543_precleanup_2026-10-14.json`; `backups/bale_crm_2_t232_execution2543_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-231 PASS: Enforcer now restores relation-derived category/car when related_product explicitly overrides its default (Execution 2542; 2026-10-14)

- T-230 isolated the existing `Enforce Configured Relation Filters` with an incomplete synthetic service task containing only `related_product="قطعه مرتبط D2"`. The relation rule supplied category `سرویس عمومی`, car `مدل X7`, and conflicting product default `کالای نمونه C1`. Enforcer selected no candidate and left category/car missing; **9/9 diagnostic assertions correctly confirmed the defect**.
- Root cause in current code: candidate scoring required relation-rule values to already occur in normalized message/mission/filters. With explicit related_product D2 overriding default C1 and source name C1 absent, this provided no match. Additionally, category score required `service_catalog_category` to start with the **source** domain `asset_catalog_`, although it is target-prefixed `service_catalog_`; car had no score branch.
- T-231 changed only `Enforce Configured Relation Filters.parameters.jsCode`: a mapped non-empty `related_*` target filter now signals a relevant relation even when its explicit value differs from the configured default; target-prefixed constraints now use the target domain for scoring. Planner, Task Generator, model, mappings, source config and graph were not changed.
- **PASS — 10/10 assertions** on the exact same incomplete T-230 task. Enforcer added `category="سرویس عمومی"` and `car="مدل X7"`, preserved explicit `related_product="قطعه مرتبط D2"`, emitted valid JSON with one required service task and empty optional_domains. Only TEMP Trigger/Input, Merge3 and Enforcer ran; no model, retrieval or integration node ran.
- Cleanup PASS at live version `41e1c07f-a216-4329-ac61-36f2f5b8400e`: inactive/unpublished, 72 nodes / 90 connections; every other node/config and all connections exactly match the clean T-230 baseline. TEMP nodes disabled, original code/routes restored, fail-closed Switch outputs intact, Response Guard remains disconnected as baseline. The approved Enforcer code change is retained.
- Evidence: `backups/bale_crm_2_t230_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t230_preexecution_enforcer_missing_filters_2026-10-14.json`; `backups/bale_crm_2_t230_execution2541_precleanup_2026-10-14.json`; `backups/bale_crm_2_t230_execution2541_postcleanup_2026-10-14.json`; `backups/bale_crm_2_t231_pretest_enforcer_candidate_selection_2026-10-14.json`; `backups/bale_crm_2_t231_postpatch_preexecution_snapshot_2026-10-14.json`; `backups/bale_crm_2_t231_preexecution_enforcer_fix_verification_2026-10-14.json`; `backups/bale_crm_2_t231_execution2542_precleanup_2026-10-14.json`; `backups/bale_crm_2_t231_execution2542_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-230 FAIL: Enforcer candidate selection skipped mapped relation constraints; cleanup verified (Execution 2541; 2026-10-14)

- Passed an incomplete synthetic Task Generator output directly through Merge3 to the existing Enforcer, with both model agents and downstream integrations bypassed.
- Enforcer returned the input unchanged: explicit `related_product="قطعه مرتبط D2"` was preserved, but configured category `سرویس عمومی` and car `مدل X7` remained absent despite allowed aliases in `service_catalog`.
- **9/9 assertions confirmed the reproduced defect.** Rule-score analysis showed that explicit related_product D2 conflicted with rule default C1, the source-name default C1 was absent, and the category-prefix check incorrectly used sourceDomain. Evidence: `backups/bale_crm_2_t230_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t230_preexecution_enforcer_missing_filters_2026-10-14.json`; `backups/bale_crm_2_t230_execution2541_precleanup_2026-10-14.json`; `backups/bale_crm_2_t230_execution2541_postcleanup_2026-10-14.json`.
- Cleanup PASS at `ffd61871-b164-4c67-9865-a8bbe6298343`, inactive/unpublished, 72 nodes / 90 edges, exact node/connection parity, TEMP disabled and original routes restored.

## Prior checkpoint — T-229 inconclusive full path: Enforcer not exercised against missing filters; cleanup verified (Execution 2540; 2026-10-14)

- Full synthetic path TEMP → Planner → Merge3 → Task Generator → Enforcer ran, with Enforcer output terminal. Task Generator itself already included category `سرویس عمومی`, car `مدل X7` and explicit related_product D2; Enforcer preserved them.
- Because category/car were already present at Enforcer input, this run did not establish whether Enforcer can restore missing fields. Code inspection still identified the candidate-score defect later reproduced in T-230.
- Cleanup PASS at version `f3fa62f6-edca-4484-bcf3-182debca97b6`, inactive/unpublished, 72 nodes / 90 edges, exact baseline node/connection parity and TEMP disabled.
- Evidence: `backups/bale_crm_2_t229_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t229_current_live_pretest_before_route_staging_2026-10-14.json`; `backups/bale_crm_2_t229_preexecution_enforcer_full_path_2026-10-14.json`; `backups/bale_crm_2_t229_execution2540_precleanup_2026-10-14.json`; `backups/bale_crm_2_t229_execution2540_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-227 partial pass: request kind fixed; relation-derived filters omitted; cleanup verified (Execution 2538; 2026-10-14)

- One Planner systemMessage-only change (4128 → 5090 chars) correctly changed `request_kind` to `service_request`; the Planner selected only `service_catalog|required` and no asset/policy task was produced.
- **17/19 assertions passed.** Task Generator preserved explicit related_product but omitted category `سرویس عمومی` and car `مدل X7`, despite both values being present in actual model input.
- Cleanup PASS at `eed063ef-9cff-44de-ad37-f5fef2dbe02a`, inactive/unpublished, 72 nodes / 90 edges, exact parity except approved Planner prompt delta, TEMP disabled and routes restored.
- Evidence: `backups/bale_crm_2_t227_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t227_preexecution_planner_request_kind_2026-10-14.json`; `backups/bale_crm_2_t227_execution2538_precleanup_2026-10-14.json`; `backups/bale_crm_2_t227_execution2538_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-226 partial pass: service-only domain correct; request_kind misclassified; cleanup verified (Execution 2537; 2026-10-14)

- A service-only request produced `required_domains=["service_catalog"]`, `optional_domains=[]`, one required service task and correct explicit related_product plus category/car defaults. No asset/policy task was created.
- **18/19 assertions passed:** Planner incorrectly returned `request_kind="record_request"` instead of `service_request`; this motivated the single Planner prompt change in T-227.
- Cleanup PASS at `ee973158-2472-4da8-9fbd-38c8c0f7f6f7`, inactive/unpublished, 72 nodes / 90 edges, exact configuration and graph parity, TEMP disabled and original routes restored.
- Evidence: `backups/bale_crm_2_t226_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t226_preexecution_service_only_relation_constraint_2026-10-14.json`; `backups/bale_crm_2_t226_execution2537_precleanup_2026-10-14.json`; `backups/bale_crm_2_t226_execution2537_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-225 PASS: unsupported request fails closed; cleanup verified (Execution 2536; 2026-10-14)

- Planner assigned the supported asset/policy requests and returned `owner_domain=null`, `assignment_status="unresolved"` for the unsupported `رویداد رهگیری محموله R9`; Task Generator emitted no task for that record. **16/16 assertions passed.**
- Cleanup PASS at `0cabe13f-cc3b-4bb6-8cd1-fc9c45922da1`, inactive/unpublished, 72 nodes / 90 edges, exact graph parity and TEMP routes restored.
- Evidence: `backups/bale_crm_2_t225_execution2536_precleanup_2026-10-14.json`; `backups/bale_crm_2_t225_execution2536_cleanup_recovery_precleanup_2026-10-14.json`; `backups/bale_crm_2_t225_execution2536_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-224 PASS: generic Planner ownership/role regression; cleanup verified (Execution 2535; 2026-10-14)

- Generic synthetic request used primary asset `کالای نمونه C1`, separately requested service related to `قطعه مرتبط D2`, and policy `بازگشت نمونه R1`.
- Planner returned three correct owner assignments and roles; Task Generator passed 18/18 assertions, including explicit related_product precedence, category/car relation defaults, exact asset/policy filters, optional_domains and no cross-domain leakage.
- Cleanup PASS at version `b129aaf1-4acc-454a-9b34-2c06e8838a33`, inactive/unpublished, 72 nodes / 90 edges, exact configuration/graph parity, TEMP disabled and original code/routes restored.
- Evidence: `backups/bale_crm_2_t224_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t224_preexecution_generic_regression_2026-10-14.json`; `backups/bale_crm_2_t224_execution2535_precleanup_2026-10-14.json`; `backups/bale_crm_2_t224_execution2535_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-223 PASS: Planner generates correct owner assignments and required/optional roles (Execution 2534; 2026-10-14)

- One Planner systemMessage change retained `request_assignments` and added strict main-vs-ancillary role semantics. Actual Planner returned asset|required and service/policy|optional with four correct owner assignments. Task Generator output passed 15/15 assertions.
- Cleanup PASS at `ba811aa0-8eda-4119-89bd-0bca369e733a`, inactive/unpublished, 72 nodes / 90 edges, exact parity with post-prompt baseline, TEMP disabled and original paths restored.
- Evidence: `backups/bale_crm_2_t223_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t223_postprompt_pretest_snapshot_2026-10-14.json`; `backups/bale_crm_2_t223_preexecution_role_classification_2026-10-14.json`; `backups/bale_crm_2_t223_execution2534_precleanup_2026-10-14.json`; `backups/bale_crm_2_t223_execution2534_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-222 partial pass: correct request assignments, role classification wrong; cleanup verified (Execution 2533; 2026-10-14)

- Planner's actual `request_assignments` and the final task missions/filters were correct. However, it marked every selected domain required and returned an empty optional_domains array; 13/17 assertions passed.
- Cleanup PASS at `a87a5111-9433-4bac-a7aa-4ffb7d4e90b5`, inactive/unpublished, 72 nodes / 90 edges, all node/config/connection state restored, TEMP disabled, Planner prompt reset.
- Evidence: `backups/bale_crm_2_t222_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t222_preexecution_planner_task_handoff_2026-10-14.json`; `backups/bale_crm_2_t222_execution2533_precleanup_2026-10-14.json`; `backups/bale_crm_2_t222_execution2533_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-221 PASS: structured request-owner handoff resolves cross-domain leakage; cleanup verified (Execution 2532; 2026-10-14)

- With Task Generator prompt/model unchanged, adding a synthetic `request_assignments` array produced a correct handoff and correct separation of asset (oil + A4), service and policy (warranty with exact Name filter). All 14 assertions passed.
- Cleanup PASS at `df21d1fb-d03e-47b0-87a8-91311c674b4e`, inactive/unpublished, 72 nodes / 90 edges, full parity against T-220 clean baseline, TEMP disabled and original routes restored.
- Evidence: `backups/bale_crm_2_t221_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t221_preexecution_structured_owner_handoff_2026-10-14.json`; `backups/bale_crm_2_t221_execution2532_precleanup_2026-10-14.json`; `backups/bale_crm_2_t221_execution2532_postcleanup_2026-10-14.json`.

- With the T-219 Task Generator systemMessage and model unchanged, T-221 added only a synthetic `request_assignments` array to the fixture's Planner output. Relation default `related_product="فیلتر هوا"` already matched the explicit request, holding T-220's variable constant.
- The actual Task Generator model input included explicit owner assignments: motor oil → `asset_catalog`, design office A4 → `asset_catalog`, warranty policy → `policy_catalog`, separate related service → `service_catalog`. The existing projection carried the extra key into `planner_output`.
- **PASS — 14/14 assertions.** The asset mission covered motor oil and design office A4; policy mission was warranty-only with `filters.Name="سیاست ضمانت"`; service filters were `related_product="فیلتر هوا"`, `category="تعویض و سرویس"`, `car="پژو 206"`; three tasks, roles, optional_domains, filter isolation and terminal output were correct.
- Execution 2532 succeeded (2026-10-14T18:41:11.344Z–18:41:15.899Z). Only TEMP Trigger, TEMP Input, Groq Chat Model2 and Task Generator Agent ran. No retrieval or integration node executed.
- **Cleanup PASS:** live version `df21d1fb-d03e-47b0-87a8-91311c674b4e`, updatedAt `2026-10-14T18:42:01.794Z`; inactive/unpublished, 72 nodes / 90 edges, all node objects and connections exactly match T-220 baseline, both TEMP nodes disabled and original code/routes restored. Task Generator prompt and model unchanged.
- Evidence: `backups/bale_crm_2_t221_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t221_preexecution_structured_owner_handoff_2026-10-14.json`; `backups/bale_crm_2_t221_execution2532_precleanup_2026-10-14.json`; `backups/bale_crm_2_t221_execution2532_postcleanup_2026-10-14.json`.

## Next checkpoint — T-225 unsupported-request fail-closed regression (not started)

T-224 generalized Planner request ownership and role classification across a new synthetic vocabulary. The next test verifies that a request with no selected/available owner remains unresolved and is never folded into an unrelated task. No T-225 fixture or execution has been started.

## Prior checkpoint — T-220 relation-conflict ablation did not fix leakage; cleanup verified (Execution 2531; 2026-10-14)

- T-220 changed only the synthetic relation-rule default `related_product` from `روغن موتور` to the explicitly requested `فیلتر هوا`; User_Message, task roles, T-219 systemMessage, model, mappings and graph logic remained unchanged.
- Execution 2531 received the non-conflicting relation value but still moved `دفتر طراحی A4` into the policy mission and omitted `Name="سیاست ضمانت"`. Classification: `PARTIAL_PASS_RELATION_CONFLICT_NOT_SUFFICIENT_TO_EXPLAIN_DOMAIN_LEAKAGE` (10/14 assertions).
- Cleanup PASS at version `b72fc865-ff16-4433-95eb-1e2a9e29b572`: 72 nodes / 90 edges, inactive/unpublished, exact node/connection parity with T-219 baseline, TEMP nodes disabled and original code/routes restored.
- Evidence: `backups/bale_crm_2_t220_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t220_preexecution_relation_conflict_ablation_2026-10-14.json`; `backups/bale_crm_2_t220_execution2531_precleanup_2026-10-14.json`; `backups/bale_crm_2_t220_execution2531_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-219 inventory rule did not resolve mission leakage; cleanup verified (Execution 2530; 2026-10-14)

- T-219 added one systemMessage-only request-inventory/owner-assignment rule (4846 → 6820 chars); actual Groq input included it, but output still moved design office A4 to the policy mission and omitted `Name="سیاست ضمانت"`. Service precedence and 3-task contract passed; 10/14 assertions passed.
- Cleanup PASS at version `65f9da6b-0edb-4f32-9577-0e24cd807ffb`, 72 nodes / 90 edges, inactive/unpublished, TEMP disabled, original code/routes restored, no model/config/graph changes.
- Evidence: `backups/bale_crm_2_t219_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t219_preexecution_request_inventory_2026-10-14.json`; `backups/bale_crm_2_t219_execution2530_precleanup_2026-10-14.json`; `backups/bale_crm_2_t219_execution2530_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-218 request-to-domain rule confirmed in actual input; leakage persisted (Execution 2529; 2026-10-14)

- The live rule `REQUEST-TO-DOMAIN ASSIGNMENT (STRICT)` existed before T-218; live prompt was 4846 chars versus 3852 in clean T-217 baseline. It was not applied twice. No other node/config/connection differences were found before test setup.
- Actual Groq input included the rule, exact message, selected domains/roles, configurations, mappings and relation rule.
- Service precedence, three valid tasks/roles and optional_domains passed, but design office A4 moved from asset to policy; policy `Name="سیاست ضمانت"` was missing. Execution 2529; partial pass.
- Cleanup PASS at version `91bf14eb-6622-428f-9f2d-2017065b5875`, 72 nodes / 90 edges, inactive/unpublished, TEMP disabled and original paths restored.
- Evidence: `backups/bale_crm_2_t218_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t218_preexecution_request_domain_assignment_2026-10-14.json`; `backups/bale_crm_2_t218_execution2529_precleanup_2026-10-14.json`; `backups/bale_crm_2_t218_execution2529_postcleanup_2026-10-14.json`.



## Prior checkpoint — T-217 exact repeat reproduced the T-216 asset-to-policy mission leak (Execution 2528; 2026-10-14)

- T-217 reused the exact T-216 synthetic message, roles, source/config mappings, relation rule, and unchanged prompt/model. Service filter precedence passed: `related_product="فیلتر هوا"`, `category="تعویض و سرویس"`, `car="پژو 206"`; the three task roles and optional_domains contract were correct.
- The semantic defect repeated: asset mission covered only motor oil, the policy mission included design office A4 plus warranty, and policy filters omitted `Name="سیاست ضمانت"`.
- Cleanup PASS at version `14cf6f4b-c70b-485a-9329-8e7abc3985e1`, updated `2026-10-14T16:24:21.463Z`, inactive/unpublished, 72 nodes / 90 edges, TEMP nodes disabled, original code/routes restored and all node objects/connections matched baseline.
- Snapshots: `backups/bale_crm_2_t217_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t217_preexecution_exact_repeat_2026-10-14.json`; `backups/bale_crm_2_t217_execution2528_precleanup_2026-10-14.json`; `backups/bale_crm_2_t217_execution2528_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-216 partial pass; related_product precedence passed, asset-to-policy mission leak observed; cleanup verified (2026-10-14)

- T-216 / Execution 2527 succeeded in manual mode. Actual model input contained all three domains and the relation rule with `related_product="روغن موتور"`.
- **Filter precedence passed:** service task used explicit `related_product="فیلتر هوا"`; non-conflicting defaults remained `category="تعویض و سرویس"` and `car="پژو 206"`. Three roles and `optional_domains=["service_catalog","policy_catalog"]` were correct; service-only filters did not leak.
- **Semantic assertion failed:** asset mission only covered motor oil, while the policy mission included both design office A4 and warranty and had empty filters. Classification: `PARTIAL_PASS_WITH_ASSET_TO_POLICY_MISSION_LEAKAGE`; no prompt/model change made.
- Similar intermittent selected-domain leakage: T-213 moved design office A4 into policy; exact repeat T-214 did not. T-216 is a different fixture/related_product conflict. Do not overstate deterministic reproducibility.
- **Cleanup/read-back PASS:** final live version `32288498-c141-4e83-9b7d-8a88cf0d8bc0`, updatedAt `2026-10-14T16:19:21.727Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. Exact node/config/connection parity with T-215 baseline, TEMP nodes disabled, original code/routes restored, source trim and all current generic instructions preserved, Customer State cap 768, fail-closed Switch, Response Guard disconnected.
- T-216 evidence: `backups/bale_crm_2_t216_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t216_preexecution_related_product_precedence_2026-10-14.json`; `backups/bale_crm_2_t216_execution2527_precleanup_2026-10-14.json`; `backups/bale_crm_2_t216_execution2527_postcleanup_2026-10-14.json`.
- **Next T-217:** repeat the exact T-216 synthetic message/rule/roles with no prompt/model change to determine if this asset-to-policy mission/filter omission reproduces.

## Prior checkpoint — T-215 PASS; combined explicit category/car precedence verified; cleanup complete (2026-10-14)

- **T-215 / Execution 2526 PASS:** the actual model input retained the conflicting relation defaults: category `تعویض و سرویس`, car `پژو 206`, related_product `روغن موتور`; current User_Message explicitly selected category `نصب و تعویض` and car `پژو 405`.
- Agent returned exactly asset|required, service|optional, policy|optional; `optional_domains=["service_catalog","policy_catalog"]`. Service filters were `category="نصب و تعویض"`, `car="پژو 405"`, `related_product="روغن موتور"`; both explicit values beat the conflicting defaults while related_product was preserved. Asset mission covered motor oil and design office A4; policy mission/filter stayed warranty-only with `Name="سیاست ضمانت"`. No service-only filters leaked into asset/policy.
- Prompt, model, temperature, source predicate, field mappings and graph were unchanged.
- **Cleanup/read-back PASS:** final live version `2c67f754-b783-4191-bba3-18232765794e`, updatedAt `2026-10-14T16:14:45.921Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. All node objects/connections match the clean T-215 baseline; both TEMP nodes disabled, original code/routes restored, source trim and domain-isolation/filter-precedence rules preserved, Customer State cap 768, fail-closed Switch, Response Guard disconnected.
- T-215 evidence: `backups/bale_crm_2_t215_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t215_preexecution_combined_precedence_2026-10-14.json`; `backups/bale_crm_2_t215_execution2526_precleanup_2026-10-14.json`; `backups/bale_crm_2_t215_execution2526_postcleanup_2026-10-14.json`.
- T-213/T-214 mission-isolation note: cross-domain asset-to-policy leakage occurred in T-213 but did not repeat in the identical T-214 trial. Keep as intermittent output variance; no prompt change has been made.
- **Next T-216:** test explicit `related_product="فیلتر هوا"` against rule default `related_product="روغن موتور"`, while leaving category unspecified and car non-conflicting. Keep the existing prompt/model unchanged.

## Prior checkpoint — T-214 PASS on repeat; one intermittent T-213 mission-leakage mismatch; cleanup verified (2026-10-14)

- Scope stayed only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy `bale_crm` / `AmF6qbmcUcx46BqE` untouched.
- T-212 / Execution 2523 honored explicit `car="پژو 405"` and preserved related_product, but returned `category="تعویض روغن"` instead of the relation default `تعویض و سرویس`; original User_Message contained the phrase “خدمت تعویض روغن”.
- T-213 removed that phrase and left category/name unspecified. It passed service category default `تعویض و سرویس`, explicit car `پژو 405`, and related_product `روغن موتور`; **however**, it put `دفتر طراحی A4` in the policy mission and left the policy filters empty.
- **T-214 / Execution 2525 PASS on exact repeat** with identical User_Message, roles, relation defaults and unchanged systemMessage/model. The Agent covered motor oil + design office A4 in asset mission; policy mission was warranty only and `filters.Name="سیاست ضمانت"`. Service retained `category="تعویض و سرویس"`, `car="پژو 405"`, `related_product="روغن موتور"`; task roles and `optional_domains=["service_catalog","policy_catalog"]` were correct.
- Interpretation: the selected-domain mission leak was seen in 1 of 2 identical trials; treat it as intermittent output variance for now. **No prompt/model change made.**
- Cleanup/read-back PASS after T-214 at live version `3c501eea-1cfe-4442-89ea-0f376928c8d7`, updatedAt `2026-10-14T16:10:26.783Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. All node objects/connections match the clean baseline; TEMP nodes disabled, original code/routes restored; source trim, domain-isolation and explicit-precedence instructions preserved; Customer State cap 768; fail-closed Switch; Response Guard disconnected.
- T-213 evidence: `backups/bale_crm_2_t213_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t213_preexecution_category_default_diagnostic_2026-10-14.json`; `backups/bale_crm_2_t213_execution2524_precleanup_2026-10-14.json`; `backups/bale_crm_2_t213_execution2524_postcleanup_2026-10-14.json`.
- T-214 evidence: `backups/bale_crm_2_t214_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t214_preexecution_same_fixture_repeat_2026-10-14.json`; `backups/bale_crm_2_t214_execution2525_precleanup_2026-10-14.json`; `backups/bale_crm_2_t214_execution2525_postcleanup_2026-10-14.json`.
- **Next T-215:** combined optional-service precedence regression: explicitly request category `نصب و تعویض` and car `پژو 405`, each conflicting with the relation defaults, while retaining `related_product="روغن موتور"`. No prompt/model change planned.

## Prior checkpoint — T-213 PARTIAL PASS; category default preserved, asset-to-policy mission leakage observed; cleanup verified (2026-10-14)

- Scope remained only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy workflow `bale_crm` / `AmF6qbmcUcx46BqE` untouched.
- T-213 used required `asset_catalog`, optional `service_catalog` and `policy_catalog`, valid sources, relation defaults category `تعویض و سرویس`, car `پژو 206`, related_product `روغن موتور`, and explicit current-request car `پژو 405`. The message did not use the phrase `تعویض روغن` and explicitly left the service category/name unspecified.
- **Execution 2524 technically succeeded.** Category default behavior was now correct: service filters were `category="تعویض و سرویس"`, `car="پژو 405"`, `related_product="روغن موتور"`; three task roles and `optional_domains=["service_catalog","policy_catalog"]` were correct.
- **New semantic assertion failure:** `دفتر طراحی A4` was placed in the `policy_catalog` mission, while the `asset_catalog` mission contained only motor oil; policy filters were empty instead of isolating `سیاست ضمانت`. Service-only filters still did not leak. No prompt/model change was made.
- Cleanup/read-back PASS at version `761c6f4e-ad04-474c-a010-f1e04da0de1c`, updatedAt `2026-10-14T16:06:24.985Z`: inactive/unpublished, zero triggers, 72 nodes / 90 edges; every node object and connection matches the clean T-213 baseline, TEMP nodes disabled, original code/routes restored, current source trim, domain-isolation and explicit-filter precedence instructions retained, fail-closed guards intact.
- Evidence: `backups/bale_crm_2_t213_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t213_preexecution_category_default_diagnostic_2026-10-14.json`; `backups/bale_crm_2_t213_execution2524_precleanup_2026-10-14.json`; `backups/bale_crm_2_t213_execution2524_postcleanup_2026-10-14.json`.
- **Next T-214:** repeat the same synthetic message/roles/relation rule once with no prompt/model change to see whether asset-to-policy mission leakage reproduces. Only then decide if the generic domain-separation instruction needs strengthening.

## Prior checkpoint — T-212 PARTIAL PASS; explicit car precedence passed, category default mismatch; cleanup verified (2026-10-14)

- Scope: only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy `bale_crm` / `AmF6qbmcUcx46BqE` untouched.
- **Execution 2523 succeeded technically** in manual mode (2026-10-14T15:12:24.621Z–15:12:29.773Z). Actual model input contained all three domains and the configured relation rule with `service_catalog_car="پژو 206"`.
- The Agent correctly honored the explicit current-request vehicle `car="پژو 405"`, preserved `related_product="روغن موتور"`, emitted exactly asset|required, service|optional, policy|optional tasks, and set `optional_domains=["service_catalog","policy_catalog"]`. Service-only filters remained on service_catalog.
- **One assertion failed:** output service `category="تعویض روغن"` instead of the relation default `category="تعویض و سرویس"`. The user asked for an oil-change service in the wording but did not provide an explicit category value. Do not mark T-212 full PASS; treat it as a category-default mismatch requiring an isolated follow-up. No prompt/model changes were made during T-212.
- **Cleanup/read-back PASS:** live version `13970098-c0e6-45f3-904b-6e9cdb4c1484`, updatedAt `2026-10-14T16:01:52.032Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. All node objects and connections match the clean T-211-R baseline; both TEMP nodes disabled, original code/routes restored, source trim and strict domain-isolation/explicit-precedence instructions preserved, Customer State cap 768, Switch outputs 3/5 fail-closed, Response Guard disconnected.
- Evidence: `backups/bale_crm_2_t212_preexecution_car_conflict_2026-10-14.json`; `backups/bale_crm_2_t212_execution2523_precleanup_2026-10-14.json`; `backups/bale_crm_2_t212_execution2523_postcleanup_2026-10-14.json`.
- **Next T-213:** without changing code or prompt, rerun the optional-service fixture but avoid naming the service as “تعویض روغن”; explicitly say category/name are not specified and should come from the configured relation rule. Keep `car="پژو 405"` explicit against the conflicting default `پژو 206`. This determines whether T-212's category was inferred from wording or the Agent is improperly overriding an uncontradicted relation default.

## Prior checkpoint — T-211 PASS; explicit filter precedence clarified and verified for optional + required targets (2026-10-14)

- Scope remained only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy `bale_crm` / `AmF6qbmcUcx46BqE` was untouched.
- T-208–T-210 exposed intermittent category precedence for an optional `service_catalog` task: one of three identical runs used rule default `تعویض و سرویس` despite explicit `نصب و تعویض`; the other two honored the user value.
- **T-211 change:** one generic instruction was added to `Task Generator Agent.options.systemMessage`: an explicitly stated value for an allowed target filter wins over a conflicting relation-rule value regardless of required/optional task role; all non-conflicting supported relation filters should remain. No model, temperature, source predicate, mappings, nodes or graph changed.
- **T-211 optional target / Execution 2521 PASS:** with asset required and service/policy optional, service filters used `category="نصب و تعویض"`, `car="پژو 206"`, `related_product="روغن موتور"`; `optional_domains=["service_catalog","policy_catalog"]`. Asset/policy filters stayed isolated.
- **T-211-R required target / Execution 2522 PASS:** required asset/service and optional policy; service filters again honored `category="نصب و تعویض"`, preserved car/product values, and `optional_domains=["policy_catalog"]`.
- Both runs stopped at Task Generator Agent; no downstream retrieval, real CRM/Sheets/Qdrant I/O, outbound messages, activation or publication occurred.
- **Cleanup/read-back PASS after both runs:** final live version `c616e296-a7b7-4a6a-99aa-d4747a65e3c3`, updatedAt `2026-10-14T15:08:13.899Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. Exact node/connection parity with the patched baseline; TEMP nodes disabled, original code/routes restored; source trim and domain-isolation rules retained; Customer State cap 768; Switch outputs 3/5 fail-closed; Response Guard disconnected.
- T-211 evidence: prepatch baseline `backups/bale_crm_2_t211_prepatch_clean_baseline_2026-10-14.json`; patched baseline `backups/bale_crm_2_t211_postpatch_clean_pretest_2026-10-14.json`; optional fixture/output/cleanup `backups/bale_crm_2_t211_preexecution_optional_target_2026-10-14.json`, `backups/bale_crm_2_t211_execution2521_optional_precleanup_2026-10-14.json`, `backups/bale_crm_2_t211_execution2521_optional_postcleanup_2026-10-14.json`; required baseline/fixture/output/cleanup `backups/bale_crm_2_t211r_pretest_clean_baseline_2026-10-14.json`, `backups/bale_crm_2_t211r_preexecution_required_target_2026-10-14.json`, `backups/bale_crm_2_t211r_execution2522_required_precleanup_2026-10-14.json`, `backups/bale_crm_2_t211r_execution2522_required_postcleanup_2026-10-14.json`.
- **Next T-212 (not run):** test the same generic precedence rule on a different allowed target field: explicit current-request `car="پژو 405"` against a conflicting relation default `service_catalog_car="پژو 206"`. Preserve relation-supported `related_product="روغن موتور"`, retain the existing valid category/default where not explicitly contradicted, keep service optional, and keep all other domains isolated. No further prompt change unless this test reveals a distinct issue.

## Prior checkpoint — T-208–T-210: optional-target category precedence inconsistent in 1 of 3 trials; cleanup verified (2026-10-14)

- **Scope:** only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy `bale_crm` / `AmF6qbmcUcx46BqE` untouched. No prompt/model change was made during T-208–T-210.
- The tested optional-target fixture had `asset_catalog|required`, `service_catalog|optional`, `policy_catalog|optional`; all sources were valid. The relation rule proposed `category="تعویض و سرویس"` while the current User_Message explicitly requested `category="نصب و تعویض"`.
- **T-208 / Execution 2518 — FAIL:** task roles, filters `car="پژو 206"` and `related_product="روغن موتور"`, and `optional_domains=["service_catalog","policy_catalog"]` were correct, but the service category incorrectly followed the rule default `تعویض و سرویس`.
- **T-209 / Execution 2519 — PASS on repeat:** same fixture, unchanged prompt/model; explicit category won and car/related_product plus optional_domains were correct.
- **T-210 / Execution 2520 — PASS on third trial:** same fixture and unchanged prompt/model; explicit category won again and all expected filters/roles were correct.
- Conclusion: this is an observed output inconsistency (one mismatch in three identical trials), not a deterministic result. Source trim and domain-isolation rules remain unchanged. Next T-211 is a single systemMessage-only clarification of precedence: explicit current-request values win over conflicting relation-rule defaults for both required and optional target tasks; non-conflicting relation-derived filters must remain. Then test optional and required target variants.
- **Cleanup/read-back PASS after every trial:** latest live version `5a55546d-0f31-427b-b97f-5df9941fa92f`, updatedAt `2026-10-14T14:58:25.058Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. Exact node/connection parity; TEMP nodes disabled and original code/routes restored; source trim and domain-isolation changes preserved; Customer State cap 768, fail-closed Switch outputs, Response Guard disconnected.
- T-208 evidence: `backups/bale_crm_2_t208_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t208_preexecution_optional_target_2026-10-14.json`; `backups/bale_crm_2_t208_execution2518_precleanup_2026-10-14.json`; `backups/bale_crm_2_t208_execution2518_postcleanup_2026-10-14.json`.
- T-209 evidence: `backups/bale_crm_2_t209_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t209_preexecution_repeat_optional_conflict_2026-10-14.json`; `backups/bale_crm_2_t209_execution2519_precleanup_2026-10-14.json`; `backups/bale_crm_2_t209_execution2519_postcleanup_2026-10-14.json`.
- T-210 evidence: `backups/bale_crm_2_t210_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t210_preexecution_third_optional_conflict_2026-10-14.json`; `backups/bale_crm_2_t210_execution2520_precleanup_2026-10-14.json`; `backups/bale_crm_2_t210_execution2520_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-207 PASS; explicit category overrides conflicting relation rule; cleanup verified (2026-10-14)

- **Scope:** only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy `bale_crm` / `AmF6qbmcUcx46BqE` untouched.
- **T-207 / Execution 2517 PASS:** current User_Message explicitly requested service category `نصب و تعویض`; configured relation rule proposed `تعویض و سرویس`. Actual model input retained all three domains and the conflicting relation rule. The service task selected the explicit value `category="نصب و تعویض"`, not the relation default.
- Service filter preservation: `car="پژو 206"` and `related_product="روغن موتور"` both remained. Exactly three tasks were returned with asset|required, service|required, policy|optional, and `optional_domains=["policy_catalog"]`. Asset/policy did not receive service filters; missions remained domain-specific.
- Task Generator output was terminal; only TEMP trigger/input, Groq Chat Model2 and Task Generator Agent ran. No downstream retrieval, real customer/CRM/Google Sheets/Qdrant I/O, outbound message, activation or publication occurred.
- **Cleanup/read-back PASS:** final live version `935580b2-799f-4b6b-92eb-6bda8d00cc4e`, updatedAt `2026-10-14T14:46:57.834Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. Full node-object and connection parity with the clean T-207 baseline; TEMP nodes disabled, original input code/routes restored, source trim predicate and domain-isolation instruction preserved, Customer State cap 768, Switch outputs 3/5 fail-closed, Response Guard disconnected.
- T-207 snapshots: `backups/bale_crm_2_t207_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t207_preexecution_relation_conflict_2026-10-14.json`; `backups/bale_crm_2_t207_execution2517_precleanup_2026-10-14.json`; `backups/bale_crm_2_t207_execution2517_postcleanup_2026-10-14.json`.
- **Next T-208 (not run):** repeat explicit-category precedence with `service_catalog` selected as optional rather than required. Keep `asset_catalog` required and `policy_catalog` optional; same conflict `نصب و تعویض` vs relation default `تعویض و سرویس`, with the vehicle and related-product filters preserved. Expected `optional_domains=["service_catalog","policy_catalog"]` in task order. Keep prompt/model/predicate unchanged and verify full cleanup.

## Prior checkpoint — T-206 PASS; configured relation filters preserved after domain isolation; cleanup verified (2026-10-14)

- **Scope:** only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy `bale_crm` / `AmF6qbmcUcx46BqE` untouched.
- Both generic changes remain: string source declarations are checked after `trim()`; Task Generator systemMessage enforces `DOMAIN ISOLATION (STRICT)`, preventing unavailable-domain requests from being moved into another domain’s mission or filters.
- **T-206 / Execution 2516 PASS:** adapted the established T-179 relation-rule fixture pattern to synthetic `asset_catalog → service_catalog`, with `policy_catalog` optional. The actual model input retained all three domains and the configured rule.
- Service task emitted all expected configured filters: `category="تعویض و سرویس"`, `car="پژو 206"`, and `related_product="روغن موتور"`. Asset and policy tasks did not inherit service-only filters; missions remained domain-specific; exactly three tasks and `optional_domains=["policy_catalog"]` were returned in valid JSON.
- Task Generator output was terminal. Only TEMP trigger/input, Groq Chat Model2, and Task Generator Agent ran. No downstream lookup, CRM/Sheets/Qdrant I/O, outbound message, activation or publication occurred.
- **Cleanup/read-back PASS:** final live version `986a0185-5a85-413a-a3a4-c2acc2a7f844`, updatedAt `2026-10-14T14:30:58.707Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. All node objects and connections matched the fresh T-206 clean baseline; both TEMP nodes disabled, original code/routes restored, source trim predicate and domain-isolation rule retained, Customer State cap 768, Switch outputs 3/5 fail-closed, Response Guard disconnected.
- T-206 snapshots: `backups/bale_crm_2_t206_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t206_preexecution_relation_fixture_2026-10-14.json`; `backups/bale_crm_2_t206_execution2516_precleanup_2026-10-14.json`; `backups/bale_crm_2_t206_execution2516_postcleanup_2026-10-14.json`.
- **Next T-207 (not run):** use the established T-180 conflict-precedence pattern in the current asset/service/policy fixture. Explicit user-requested service category must beat a conflicting relation-rule category; retain the relation-supported `related_product`, direct vehicle filter, clean missions, exact optional_domains, unchanged prompt/model, and full cleanup parity.

## Prior checkpoint — T-205 PASS; source fallback matrix verified after generic fixes; cleanup complete (2026-10-14)

- Scope: only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; the legacy workflow `bale_crm` / `AmF6qbmcUcx46BqE` was not touched.
- Two generic changes remain: (1) string source declarations are checked after `trim()` inside `Task Generator Agent.parameters.text`; (2) `Task Generator Agent.options.systemMessage` contains the generic `DOMAIN ISOLATION (STRICT)` rule forbidding transfer of requests from unavailable/unselected domains into another task's mission or filters.
- **T-205 / Execution 2515 PASS:** non-empty `data_sources.service_catalog.source_name="synthetic_service_catalog"`, `data_sources.source=""`, and no `domain_configs.service_catalog.source`. Actual model input included all three domains; output contained exactly asset|required, service|required, policy|optional tasks, with `optional_domains=["policy_catalog"]`. Asset mission did not contain the service request.
- Positive fallback regressions after both changes: T-202-R / Execution 2512 passed valid `domain_configs.source`; T-203 / Execution 2513 passed valid `data_sources.source`; T-205 passed non-empty `source_name`.
- Negative/source-quality tests: T-202 / Execution 2511 stopped the previously reproduced cross-domain mission leakage; T-204 / Execution 2514 confirmed empty/absent service source declarations exclude the domain and no service request is moved into the asset mission.
- **Cleanup/read-back PASS:** final live version `5eb18be0-efb1-4242-861d-02b2a2c72eaa`, updatedAt `2026-10-14T12:35:29.943Z`, inactive/unpublished, triggerCount 0, 72 nodes / 90 edges. All node objects and connections matched the clean T-205 baseline; both TEMP nodes disabled, original code/routes restored, trim predicate and domain-isolation instruction retained, Customer State cap 768, Switch outputs 3/5 fail-closed, Response Guard disconnected.
- T-205 snapshots: `backups/bale_crm_2_t205_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t205_preexecution_fixture_2026-10-14.json`; `backups/bale_crm_2_t205_execution2515_precleanup_2026-10-14.json`; `backups/bale_crm_2_t205_execution2515_postcleanup_2026-10-14.json`.
- **Next T-206 (not run):** inspect the established relation-rule fixture from the existing regression artifacts, then run one isolated synthetic test to confirm the domain-isolation rule still preserves configured relation constraints in a selected, available service task. Keep model unchanged, Agent output terminal, and verify full cleanup.

## Prior checkpoint — T-204 PASS; source normalization and domain isolation verified; cleanup complete (2026-10-14)

- Scope remained only `bale_crm 2` / `5JoiNHqrA5YFLnYS`. Legacy `bale_crm` / `AmF6qbmcUcx46BqE` was not touched.
- **Two generic changes are retained:** (1) Task Generator source declarations that are strings must be non-empty after `trim()`; non-strings keep Boolean truthiness. (2) Task Generator systemMessage contains the generic `DOMAIN ISOLATION (STRICT)` rule: never move a request from a domain missing in `selected_domains/available_domains` into another domain's mission or filters.
- T-201 reproduced mission leakage before the prompt rule: service_catalog was excluded from model input, but its request was folded into the asset mission.
- **T-202 / Execution 2511 PASS:** with whitespace-only source_name and service_catalog excluded by the source gate, the Agent produced only asset|required and policy|optional tasks; the asset mission had no service request.
- **T-202-R / Execution 2512 PASS:** empty data_sources source fields plus valid `domain_configs.service_catalog.source` retained service_catalog and produced three correct tasks.
- **T-203 / Execution 2513 PASS:** empty source_name plus valid `data_sources.service_catalog.source`, with config.source absent, retained service_catalog and produced three correct tasks; no mission leakage.
- **T-204 / Execution 2514 PASS:** all source declarations for service_catalog empty/absent excluded the service from actual model input; the Agent emitted only asset|required and policy|optional. No service request leaked into the asset mission. `optional_domains=["policy_catalog"]`.
- **Cleanup/read-back PASS:** final live version `868fcac1-e855-4af9-85d6-565795bdc573`, updatedAt `2026-10-14T12:30:46.979Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. Every node object and connection matches the clean T-204 baseline; both TEMP nodes disabled, original code/routes restored, source trim patch and domain-isolation rule retained, Customer State cap 768, Switch outputs 3/5 fail-closed, Response Guard disconnected.
- Latest evidence: `backups/bale_crm_2_t204_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t204_preexecution_fixture_2026-10-14.json`; `backups/bale_crm_2_t204_execution2514_precleanup_2026-10-14.json`; `backups/bale_crm_2_t204_execution2514_postcleanup_2026-10-14.json`.
- T-202/T-202-R evidence: `backups/bale_crm_2_t202_execution2511_postcleanup_2026-10-14.json`; `backups/bale_crm_2_t202r_execution2512_postcleanup_2026-10-14.json`.
- T-203 evidence: `backups/bale_crm_2_t203_execution2513_postcleanup_2026-10-14.json`.
- **Next T-205 (not run):** regression-test a non-empty `data_sources.service_catalog.source_name` with source empty and `domain_configs.source` absent, after both generic changes. Confirm service_catalog remains selected and the mission remains domain-isolated; then cleanup and verify baseline parity.

## Historical checkpoint — T-200 whitespace normalization applied; T-200-R fallback regression PASS; cleanup verified (2026-10-14)

- T-200 made one generic change to Task Generator Agent.parameters.text: source declarations that are strings are checked after trim(); non-string values retain Boolean truthiness. Task Generator systemMessage, model, temperature, graph architecture and other nodes were unchanged.
- Execution 2508 confirmed the patched source gate excludes service_catalog from available_domains when source_name contains only spaces, source is empty, and domain-config source is absent.
- **Semantic limitation in Agent output:** although the actual model input excluded service_catalog and there was no service task, the Asset task mission still mentioned both the asset and the unavailable service; its filters were empty. Classification: source-gate behavior verified, but Agent output is not a full PASS. No prompt change has been made; next T-201 is a single reproduction test before any prompt adjustment.
- T-200-R / Execution 2509 passed the valid-fallback regression: source_name/source both empty while domain_configs.service_catalog.source is valid. The model input included service_catalog and the Agent returned exactly three valid tasks with optional_domains=["policy_catalog"].
- Cleanup verified after both executions. Latest live version: 7bf5c57b-d122-4601-b679-7fa6bbd5af1e; inactive/unpublished, zero triggers, 72 nodes / 90 edges. Complete node/connection parity with the patched clean baseline; both TEMP nodes disabled, original code/routes restored, Customer State cap 768, Switch outputs 3/5 fail-closed, Response Guard disconnected. The source-normalization patch remains.
- T-200 snapshots: backups/bale_crm_2_t200_prepatch_clean_baseline_2026-10-14.json; backups/bale_crm_2_t200_postpatch_clean_pretest_2026-10-14.json; backups/bale_crm_2_t200_preexecution_whitespace_fixture_2026-10-14.json; backups/bale_crm_2_t200_execution2508_precleanup_2026-10-14.json; backups/bale_crm_2_t200_execution2508_postcleanup_2026-10-14.json.
- T-200-R snapshots: backups/bale_crm_2_t200r_pretest_clean_baseline_2026-10-14.json; backups/bale_crm_2_t200r_preexecution_fixture_applied_2026-10-14.json; backups/bale_crm_2_t200r_execution2509_precleanup_2026-10-14.json; backups/bale_crm_2_t200r_execution2509_postcleanup_2026-10-14.json.
- Next T-201: repeat the same synthetic request once with service_catalog excluded by source normalization; inspect the actual input projection and output mission. Do not change systemMessage until the leakage is reproduced.

## Historical checkpoint — T-199 whitespace-only source_name characterization (Execution 2507); cleanup verified (2026-10-14)

- Observed: with service_catalog source_name consisting of three spaces, data_sources.source empty and domain_configs.service_catalog.source absent, the current expression admitted service_catalog because JavaScript treats whitespace strings as truthy. The recorded model input included service_catalog in available_domains and the Agent emitted its task.
- No production predicate, prompt or model change was made. This is a characterization, not a contract PASS/FAIL; whitespace-only source identifiers should be treated as missing unless the project schema documents otherwise.
- Cleanup is verified: version 0d840d00-9dd1-4816-9bc3-c4d25805f34e, inactive/unpublished, zero triggers, 72 nodes / 90 edges, full node/connection parity; TEMP nodes disabled and original code/routes restored; fail-closed guards preserved.
- Snapshots: backups/bale_crm_2_t199_pretest_clean_baseline_2026-10-14.json; backups/bale_crm_2_t199_preexecution_fixture_applied_2026-10-14.json; backups/bale_crm_2_t199_execution2507_precleanup_2026-10-14.json; backups/bale_crm_2_t199_execution2507_postcleanup_2026-10-14.json.
- Next T-200: trim-check source declaration strings before applying the source fallback, then verify whitespace-only rejection and regress T-198. Keep the change generic and limited to the existing readiness expression.

## Historical checkpoint — T-198 PASS / Execution 2506; cleanup verified (2026-10-14)

- **T-198 PASS / Execution 2506:** tested both `data_sources.service_catalog.source_name=""` and `data_sources.service_catalog.source=""`, with truthy `domain_configs.service_catalog.source="synthetic_service_catalog"`. The service domain retained record_id, retrieval, filter_fields, result_fields and task_types.
- Execution succeeded in manual mode at 2026-10-14T12:02:13.165Z–12:02:16.093Z (2.928 seconds). Valid JSON contained exactly three tasks: `asset_catalog|required` / Name `دفتر سبز A4`; `service_catalog|required` / Name `بررسی سیستم ترمز`; `policy_catalog|optional` / Name `سیاست بازپرداخت`. `optional_domains=["policy_catalog"]`.
- Last executed node: Task Generator Agent. Only TEMP Caller Test Trigger/Input, Groq Chat Model2 and Task Generator Agent ran. No downstream retrieval, real CRM/Sheets/Qdrant access, or outbound message.
- **Cleanup/read-back PASS:** final live version `6798dd2b-6d68-494f-bbd1-a70cc7c797c8`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. All node objects and all connections exactly matched the fresh clean pretest baseline. TEMP nodes disabled; original input code/routes restored; Customer State cap 768, Switch outputs 3/5 fail-closed, Response Guard disconnected.
- Snapshots: `backups/bale_crm_2_t198_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t198_preexecution_fixture_applied_2026-10-14.json`; `backups/bale_crm_2_t198_execution2506_precleanup_2026-10-14.json`; `backups/bale_crm_2_t198_execution2506_postcleanup_2026-10-14.json`.
- T-198 confirms the configured-source fallback when both higher-priority data_sources source fields are empty. It does not validate actual retrieval or final customer-facing answers.
- **Next proposed test T-199 (not run):** determine whether a whitespace-only `data_sources.service_catalog.source_name` is incorrectly treated as a configured source when `source` fields are otherwise absent. Use only a synthetic fixture, preserve prompt/model, keep Task Generator output terminal, and decide the expected contract before any implementation change.

## Prior checkpoint — T-197 PASS / Execution 2505; cleanup verified (2026-10-14)

- **Scope:** only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy workflow `bale_crm` / `AmF6qbmcUcx46BqE` remained untouched.
- **T-197 PASS / Execution 2505:** empty `data_sources.service_catalog.source_name` plus valid `data_sources.service_catalog.source="synthetic_service_catalog"`; `domain_configs.service_catalog.source` absent, all other readiness metadata present.
- Valid JSON contained exactly three tasks: `asset_catalog|required` / Name `دفتر نارنجی A4`; `service_catalog|required` / Name `خدمت سرویس دوره‌ای`; `policy_catalog|optional` / Name `سیاست ضمانت طلایی`. `optional_domains=["policy_catalog"]`. Runtime: 2026-10-14T11:53:05.315Z–11:53:10.356Z; model and Agent succeeded; last executed node was Task Generator Agent.
- Only TEMP Caller Test Trigger, TEMP Caller Test Input, Groq Chat Model2 and Task Generator Agent ran. No downstream retrieval, real CRM/Sheets/Qdrant access, or external message.
- **Cleanup/read-back PASS:** live version `a75fb022-d8e6-4257-ba96-558bdb6ad387`, updatedAt `2026-10-14T11:54:02.774Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. All node objects and connections match the clean pretest snapshot exactly; TEMP nodes disabled, original code/routes restored, Customer State cap 768, Switch outputs 3/5 fail-closed, Response Guard disconnected.
- Snapshots: `backups/bale_crm_2_t197_fresh_pretest_before_fixture_2026-10-14.json`, `backups/bale_crm_2_t197_preexecution_fixture_applied_2026-10-14.json`, `backups/bale_crm_2_t197_execution2505_precleanup_2026-10-14.json`, `backups/bale_crm_2_t197_execution2505_postcleanup_2026-10-14.json`.
- The earlier MCP outage is resolved; T-197 is PASS, not blocked.
- **Next proposed test T-198 (not run):** empty `data_sources.service_catalog.source_name` and `data_sources.service_catalog.source`, while `domain_configs.service_catalog.source="synthetic_service_catalog"` remains truthy; retain full readiness metadata. Expect all three tasks and `optional_domains=["policy_catalog"]`. Use synthetic data and terminal Task Generator output only; no prompt/model edits, live retrieval, activation or publication.


## Historical checkpoint — T-197 fixture not applied during initial connection outage (2026-10-14)

- T-196 / Execution 2504 passed and cleanup was verified at version `ad46d033-4acb-4164-b514-9ede9bc62064`.
- A full T-197 pretest snapshot exists: `backups/bale_crm_2_t197_empty_source_name_valid_source_pretest_2026-10-14.json`.
- The T-197 fixture update was attempted twice; both requests returned `UNAVAILABLE: Connection failed`. A fresh read after each failed request confirmed no mutation: current version remains `ad46d033-4acb-4164-b514-9ede9bc62064`, inactive/unpublished, 72 nodes / 90 edges, both TEMP nodes disabled, original TEMP code restored, `TEMP Caller Test Input → Identify Business` and `Task Generator Agent → Enforce Configured Relation Filters` present. No T-197 execution call was made.
- **Do not make another write while n8n is unstable.** Resume T-197 only after the connector stabilizes and a fresh state read passes; compare the live graph with the saved T-197 pretest snapshot before attempting a single fixture update. T-197 has not passed or failed; it is blocked before execution.
- Detailed record: `backups/bale_crm_2_t197_setup_blocked_2026-10-14.md`; next steps at `NEXT_ACTION.md`.

## Historical checkpoint — T-197 mutation state temporarily unknown during connector outage (2026-10-14)

> Historical interim status only. After connectivity returned, live read-back confirmed the clean baseline, T-197 was run successfully, and cleanup was verified; see the latest checkpoint above.

- T-196 / Execution 2504 remains PASS and cleanup was verified at live version `ad46d033-4acb-4164-b514-9ede9bc62064`: inactive/unpublished, 72 nodes / 90 edges, TEMP nodes disabled, original code/routes restored.
- Fresh full pretest snapshot for planned T-197 was saved: `backups/bale_crm_2_t197_empty_source_name_valid_source_pretest_2026-10-14.json`.
- A T-197 fixture update request returned `UNAVAILABLE: Connection failed`; subsequent n8n reads and workflow search also failed. No T-197 execution was started. **Do not assume the update did or did not apply until a fresh live read succeeds.**
- Next action: read-only inspect live `5JoiNHqrA5YFLnYS`; if fixture is present, clean it up. If the baseline is still clean, take a new pretest snapshot before any retry. See `NEXT_ACTION.md`. Do not execute, publish, access real integrations, or repeat the update blindly.

## Prior checkpoint — T-196 PASS; cleanup verified (Execution 2504; 2026-10-14)

- **Scope:** only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy workflow `bale_crm` / `AmF6qbmcUcx46BqE` remains excluded.
- **T-196 objective:** verify result_fields-only configured readiness for service_catalog, with `data_sources.service_catalog.source_name="synthetic_service_catalog"` and `domain_configs.service_catalog.result_fields/filter_fields/task_types`, while omitting `source`, `record_id`, and `retrieval` from that domain config.
- **T-196 PASS / Execution 2504:** started `2026-10-14T05:36:50.268Z`, stopped `2026-10-14T05:36:53.541Z`. Groq model call succeeded in 3,129 ms; Task Generator Agent completed in 3,222 ms. Actual output was valid JSON with exactly three tasks (asset_catalog|required / Name `دفتر سفید A4`; service_catalog|required / Name `خدمت تعویض تسمه`; policy_catalog|optional / Name `سیاست تعویض کالا`), and `optional_domains=["policy_catalog"]`. Last executed nodes were TEMP Caller Test Input, Task Generator Agent, Groq Chat Model2; Agent output was terminal. No downstream lookup or real integration ran.
- **T-196 cleanup/read-back PASS:** live version `ad46d033-4acb-4164-b514-9ede9bc62064`, updatedAt `2026-10-14T05:37:16.174Z`, inactive, activeVersionId=null, zero triggers, 72 nodes / 90 edges. Node objects and all connections match the T-196 pretest snapshot exactly after cleanup; both TEMP nodes disabled, original TEMP code/routes restored. Customer State cap 768, Switch outputs 3/5 fail-closed, Response Guard disconnected.
- Full snapshots: `backups/bale_crm_2_t196_result_fields_only_pretest_2026-10-14.json`; `backups/bale_crm_2_t196_execution2504_result_fields_only_postcleanup_2026-10-14.json`.
- T-190 PASS / Execution 2483 and T-195 PASS / Execution 2492 remain confirmed; see `TEST_INDEX.md` and `SESSION_LOG.md`.
- **Next:** T-197 — empty `data_sources.service_catalog.source_name` with a valid `data_sources.service_catalog.source` fallback, as the next single-hypothesis readiness test. Synthetic-only; terminal Task Generator output; no real integrations.

## Prior checkpoint — T-195 PASS and cleanup verified (Execution 2492; 2026-10-14)

- **Scope:** only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy `bale_crm` / `AmF6qbmcUcx46BqE` remains out of scope.
- **T-190 PASS / Execution 2483:** confirmed by rereading actual execution output: config.source fallback admitted service_catalog; exactly three valid tasks (asset|required, service|required, policy|optional), `optional_domains=["policy_catalog"]`.
- **T-195 retry / Execution 2492 — PASS:** execution succeeded on 2026-10-14 05:08:06–05:08:10 UTC. Exact recorded synthetic fixture: required asset_catalog/service_catalog; optional policy_catalog; service_catalog has source_name only plus retrieval/filter_fields/task_types, without record_id/result_fields/config.source. Agent returned valid JSON with exactly three tasks (asset|required, service|required, policy|optional) and `optional_domains=["policy_catalog"]`. Last executed nodes were TEMP Caller Test Input, Task Generator Agent, Groq Chat Model2; output was terminal. No downstream lookup, real customer data retrieval, CRM/Sheets/Qdrant access, outbound message or publication occurred.
- **T-195 cleanup/read-back — PASS:** user restored both baseline edges manually. Fresh live read: version `8fb96d51-eb3c-4629-8861-4cd71c01cf66`, updatedAt `2026-10-14T05:29:28.788Z`, inactive, activeVersionId=null, 72 nodes / 90 edges, zero triggers. Both TEMP nodes disabled; original TEMP Input code restored; `TEMP Caller Test Input → Identify Business`, `Merge3 → Task Generator Agent → Enforce Configured Relation Filters` all restored. All connections exactly match baseline; functional node configurations match after normalizing defaults. Three canvas positions differ (Groq Chat Model2, Task Generator Agent, Enforce Configured Relation Filters) and are retained as layout-only changes from the user's manual adjustment.
- Customer State model `maxTokensToSample=768`; Switch outputs 3 and 5 remain fail-closed to Unsupported Domain Lookup; Response Guard has no outgoing connection.
- Full live post-cleanup snapshot: `backups/bale_crm_2_t195_execution2492_postcleanup_2026-10-14.json`.
- **Testing-method note:** don't add or relocate test nodes unnecessarily. For isolated Task Generator tests, keep the model input synthetic and the Agent output terminal so no downstream lookup fires. The existing Edit Fields path runs through Identify Business/customer/business context and may touch upstream integrations if Execute Step traverses them; use it for full-path tests only after upstream side effects are explicitly controlled. Keep canvas routing tidy and avoid long crossing edges.

## Historical checkpoint — T-195 projection confirmed; Groq model call blocked; cleanup verified (Execution 2489; 2026-10-13)

- **Scope:** only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy `bale_crm` / `AmF6qbmcUcx46BqE` remains out of scope.
- **T-190 PASS / Execution 2483:** `domain_configs.service_catalog.source` fallback passed end-to-end.
- **T-191 PASS on retry / Execution 2485:** `data_sources.service_catalog.source_name` alone passed end-to-end.
- **T-192 PASS / Execution 2486:** `data_sources.service_catalog.source` alone passed end-to-end.
- **T-193 PASS / Execution 2487:** empty source_name/source values did not satisfy the source gate; service_catalog was excluded.
- **T-194 PASS / Execution 2488:** record_id alone satisfied the readiness side of the predicate; exactly three tasks were emitted.
- **T-195 / Execution 2489 — PROJECTION CONFIRMED, END-TO-END BLOCKED:** service_catalog had nonempty `data_sources.service_catalog.source_name="synthetic_service_catalog"`, a `domain_configs.service_catalog.retrieval` marker, filter_fields and task_types, but no record_id, result_fields or config.source. All three recorded model-request messages explicitly showed `available_domains=["asset_catalog","service_catalog","policy_catalog"]` and selected roles asset|required, service|required, policy|optional. Thus retrieval-only readiness admitted service_catalog at projection. However, all three Groq subruns failed before TLS establishment (3,373 ms, 3,401 ms, 3,361 ms); no task JSON was returned. **Do not mark full PASS and do not change prompt/predicate to address a transport failure.**
- Execution 2489 ran 2026-10-13T16:17:33.231Z–16:17:53.457Z (20,226 ms), status error, last node Task Generator Agent. Only TEMP Input, Task Generator Agent and Groq Chat Model2 ran. No downstream lookup or real data I/O.
- **T-195 snapshots:** `backups/bale_crm_2_t195_retrieval_only_readiness_pretest_2026-10-13.json`; `backups/bale_crm_2_t195_execution2489_retrieval_only_precleanup_2026-10-13.json` (pre-execution); `backups/bale_crm_2_t195_execution2489_retrieval_only_postrun_precleanup_2026-10-13.json`; `backups/bale_crm_2_t195_execution2489_retrieval_only_postcleanup_2026-10-13.json`.
- **Current live post-cleanup state:** version `b2de8a35-be17-4e66-a974-f616b4d0fd1f`, updated `2026-10-13T16:21:00.012Z`, 72 nodes, inactive/unpublished, activeVersionId=null, zero triggers. All 90 graph edges and every node configuration match T-195 pretest exactly. TEMP nodes disabled; original TEMP code/routes restored; permanent `Merge3 → Task Generator Agent → Enforce Configured Relation Filters` restored. Prompt/model unchanged; Customer State cap 768; Switch outputs 3/5 fail-closed; Response Guard disconnected.
- **Next action:** T-195 remains pending end-to-end. After Groq TLS/network is stable, read live state first, capture a fresh pretest snapshot and retry the same retrieval-only fixture through the permitted update path. Require exactly three tasks (asset|required, service|required, policy|optional) and `optional_domains=["policy_catalog"]`. If all three model subruns fail again, record as blocked and stop; do not start T-196 or change the prompt/predicate.


## Historical checkpoint — T-186 required/optional overlap precedence passed (Execution 2478; 2026-10-13)

- **Scope:** only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; the legacy workflow `bale_crm` / `AmF6qbmcUcx46BqE` remains out of scope.
- **T-178 / Execution 2470 — PASS:** when `Name` was the only allowed filter, `Category` was excluded from filters while the category meaning remained in mission.
- **T-184 / Execution 2476 — PASS:** two optional domains appeared in `optional_domains` in matching task order.
- **T-185 / Execution 2477 — PASS:** duplicate optional names in Planner output were normalized to unique tasks/domains.
- **T-186 / Execution 2478 — PASS:** synthetic Planner arrays overlapped: required `["asset_catalog","help_catalog"]`; optional `["help_catalog","policy_catalog"]`. The input projection produced unique `selected_domains` with help_catalog assigned `required` (required wins), and policy_catalog assigned `optional`. The Agent emitted exactly three tasks: asset_catalog|required / Name “دفتر آبی A5”; help_catalog|required / Name “ارسال فوری”; policy_catalog|optional / Name “بازگشت کالا”. Top-level `optional_domains` was exactly `["policy_catalog"]`. Output JSON was valid; no error.
- Execution 2478 ran 2026-10-13T14:26:26.727Z–14:26:30.226Z (3,499 ms), Task Generator Agent runtime 3,499 ms at workflow scope; model call 2,697 ms, 1,049 prompt tokens / 638 completion tokens. Last executed node: Task Generator Agent. Only TEMP Caller Test Input, Task Generator Agent, and Groq Chat Model2 ran.
- **T-186 snapshots:** `backups/bale_crm_2_t186_required_optional_overlap_pretest_2026-10-13.json`; `backups/bale_crm_2_t186_execution2478_overlap_precleanup_2026-10-13.json`; `backups/bale_crm_2_t186_execution2478_overlap_postcleanup_2026-10-13.json`.
- **Current live post-cleanup state:** version `7bdaa2dc-b5ce-4d4e-b734-c2dda809fae0`, updated `2026-10-13T14:27:21.276Z`, 72 nodes, inactive/unpublished, `activeVersionId=null`, zero triggers. All 90 graph edges match the pretest snapshot exactly (no missing/extra). TEMP nodes are disabled; original TEMP Input code and `TEMP Caller Test Input → Identify Business` route are restored; `Merge3 → Task Generator Agent → Enforce Configured Relation Filters` is restored. Task Generator Agent prompt/parameters and model match pretest; systemMessage remains 2,941 characters; model `openai/gpt-oss-120b`, temperature 0.1, no dedicated token cap. Customer State `maxTokensToSample=768` preserved. Switch outputs 3 and 5 remain fail-closed to `Unsupported Domain Lookup`; Response Guard has no sender connection.
- **Transient connection note:** two early T-186 update attempts returned connection errors, and the intervening fresh read verified that no mutation had been committed. A later live read succeeded, the controlled update was applied, its fixture/wiring read-back passed, and only then Execution 2478 was started. Final cleanup and read-back passed. Do not treat the early connection errors as an executed test.
- No real customer data, live lookup, Sheets/CRM/Qdrant I/O, outbound message, publication or activation occurred.
- **Next: T-187 — unconfigured selected-domain omission.** Use a generic synthetic fixture where required domains include `asset_catalog` and an unavailable `ghost_catalog`, and optional domains include `policy_catalog` and `ghost_catalog`. Configure only asset_catalog and policy_catalog. Verify the input projection omits ghost_catalog before the Agent call, retains the two configured domains/roles, emits exactly two tasks, and returns `optional_domains=["policy_catalog"]`. Keep prompt/model/config behavior fixed except for the synthetic fixture; terminal output only.

## Historical checkpoint — T-161 read-only scope and routing audit (2026-10-13)## Historical checkpoint — T-161 read-only scope and routing audit (2026-10-13)## Historical checkpoint — T-161 read-only scope and routing audit (2026-10-13)## Historical checkpoint — T-161 read-only scope and routing audit (2026-10-13)## Historical checkpoint — T-161 read-only scope and routing audit (2026-10-13)

- **Scope correction from user:** `bale_crm` / `AmF6qbmcUcx46BqE` is a legacy workflow and is explicitly out of scope. Do not request MCP access to it, inspect it, activate it or publish it. All remaining work is on `bale_crm 2` / `5JoiNHqrA5YFLnYS`.
- **Current live target read-back:** version `263c2b57-d714-43ec-8785-77b82abf85f0`, updatedAt `2026-10-13T09:03:21.987Z`, 71 nodes, inactive/unpublished, `activeVersionId=null`, `triggerCount=0`. TEMP Caller Test Trigger/Input remain disabled; Response Guard has no outgoing connection, as final sending is deferred. No workflow mutation/execution occurred during T-161.
- **Answer-generation subgraph evidence:** T-158 synthetic regression suite passed mixed-domain response (Execution 2449, 25/25) and missing requested field (Execution 2451, 17/17). Execution 2450 passed the truncated-product assertions (25/25) with the expected `partial` answer and `review_required` Guard for incomplete coverage. This validates key answer-layer behaviors; it does not prove the full upstream runtime path.
- **T-159 validator tests:** Execution 2452 passed the direct-reply decision; Execution 2453 passed the planner decision through Request Validator → Parse Validator Output → Merge2 → If. Both intentionally stopped before Planner Agent/retrieval.
- **T-161 static graph result:** a graph path exists from Request Validator through the answer nodes to Response Guard, and a graph path exists from If via planner/task construction and the Product Lookup branch to Response Guard. This was a topology/read-only check, not an end-to-end execution.
- **Confirmed routing gap:** Switch has a `technical_specs` condition at output index 3, but output 3 has no outgoing main connection. Build Final Tasks can set `execution_route=technical_specs`; Knowledge Builder also declares `technical_specs`, but the route has no lookup target. Do not guess-connect it to Product Lookup. Other configured generic domains also need an explicit routing contract before generic end-to-end claims.
- **T-161 audit record:** `backups/bale_crm_2_t161_readonly_scope_and_routing_audit_2026-10-13.json`.
- **Safety:** no Sheets reads/writes, CRM/Qdrant I/O, external retrieval, outbound messages, publishing, activating, or workflow edits during T-161.
- **Next action:** continue only on `bale_crm 2`. Define and test the lookup contract for `technical_specs` and any intended generic domains before changing routing; then run a synthetic planner-to-Response-Guard validation with lookup outputs mocked. Keep real input-channel and sender wiring deferred.

## Historical checkpoint — T-160 read-only currency and entrypoint audit (2026-10-13)

- **Latest live target workflow:** bale_crm 2 / 5JoiNHqrA5YFLnYS, version 263c2b57-d714-43ec-8785-77b82abf85f0, updatedAt 2026-10-13T09:03:21.987Z, 71 nodes, inactive/unpublished, activeVersionId=null, triggerCount=0.
- **T-159 remains verified:** permanent edge Request Validator output 0 → Parse Validator Output input 0 is present. Executions 2452 and 2453 passed isolated direct_reply and planner decision branches; neither ran Planner Agent, retrieval or external paths. Both TEMP nodes are disabled, original TEMP input code/route restored, and final post-cleanup snapshots are recorded.
- **Currency fallback audit:** historical Execution 2287 output from Load Business Profile did not contain a price_currency_unit key. Build Business Profile added تومان through the A001-only fallback. T-088 report says the fallback was explicitly approved for the pilot and Business_Config_Master was not written. Removing it now would regress the existing A001 pilot path; do not remove it until an authoritative config/schema change establishes the explicit field and value. The live Sheet was not read or changed during T-160.
- **Production entrypoint audit:** workflow search returned another candidate named bale_crm (ID AmF6qbmcUcx46BqE, inactive, triggerCount=1), but get_workflow_details was denied because that workflow is not available in MCP. It is not proven to call bale_crm 2. The target workflow itself has zero triggers, and no normal production entrypoint is verified.
- **T-160 report:** backups/bale_crm_2_t160_readonly_currency_and_entrypoint_audit_2026-10-13.json.
- **Safety:** no T-160 workflow mutation or execution; no live Sheets reads/writes, CRM/Qdrant I/O, external retrieval, outbound messages, publication or activation.
- **Next action (superseded by T-161):** the user clarified that `bale_crm` is a legacy workflow and out of scope. Do not request or enable MCP access to it; continue only on `bale_crm 2`. Keep the A001 currency fallback unchanged pending authoritative configuration evidence.

## Historical checkpoint — T-159 validator/parser edge repair and isolated branch tests (2026-10-13)

- The missing edge Request Validator → Parse Validator Output was added after a successful synthetic test. Execution 2452 passed direct_reply/casual_message; Execution 2453 passed planner/business_request through Parser, Merge2 and If.
- Only the single permanent connection was added. Final read-back found no node parameter changes, both TEMP nodes disabled and restored, permanent edge retained, workflow inactive/unpublished, and no live retrieval/integrations executed.
- Snapshots: backups/bale_crm_2_t159_validator_branch_pretest_2026-10-13.json; backups/bale_crm_2_t159_execution2452_precleanup_2026-10-13.json / backups/bale_crm_2_t159_execution2452_postcleanup_2026-10-13.json; backups/bale_crm_2_t159_validator_edge_postpatch_2026-10-13.json; backups/bale_crm_2_t159_planner_branch_pretest_2026-10-13.json; backups/bale_crm_2_t159_planner_branch_execution2453_precleanup_2026-10-13.json / backups/bale_crm_2_t159_planner_branch_execution2453_postcleanup_2026-10-13.json

## Historical checkpoint — T-157 / requested-field completeness and regressions (Executions 2446–2448, 2026-10-13)

- Execution 2446 passed all 15 missing-field assertions: absent `Instructor_Name` stayed unresolved, no name was invented, exact evidence was retained, Guard passed.
- T-157-R1 Execution 2447 answered workspace rate + course-session open seats with the correct field units and exact final evidence; Guard passed. Limitation: Strategy's top-level `evidence` was empty, although `sections_to_cover[].evidence_record_ids` was correct.
- T-157-R2 Execution 2448 preserved the T-142 partial/truncated contract through Writer/Guard. Limitation: Strategy `selected_product_ids` had one typo (`SYNTH-PROD-A4-R4`); sections/evidence/Writer/Guard used the correct ID.
- Post-cleanup workflow checkpoint: version `d35dcd1b-991d-46ce-bb3c-550d1a6f335c`, inactive/unpublished, 71 nodes, zero triggers, TEMP disabled/restored and Guard disconnected. Fresh n8n reads now fail intermittently; verify before further edits.
- Snapshots: `backups/bale_crm_2_t157_strategy_field_completeness_prepatch_2026-10-13.json`, `backups/bale_crm_2_t157_strategy_field_completeness_postpatch_pretest_2026-10-13.json`, `backups/bale_crm_2_t157_missing_field_execution2446_precleanup_2026-10-13.json`, `backups/bale_crm_2_t157_missing_field_execution2446_postcleanup_2026-10-13.json`, `backups/bale_crm_2_t157_mixed_domain_execution2447_postcleanup_2026-10-13.json`, `backups/bale_crm_2_t157_product_coverage_execution2448_postcleanup_2026-10-13.json`.

## Historical checkpoint — T-156 / generic missing-field baseline (Execution 2445, 2026-10-13)

- Before T-157, Writer correctly abstained from inventing an absent `Instructor_Name`, but Strategy incorrectly returned `answer_status=complete` with no unresolved request. Execution 2445 otherwise preserved the domain/record, used the exact evidence ID and passed Guard.
- T-157 added requested-field completeness handling in Strategy and fixed the status/unresolved-request contract. Snapshots: `backups/bale_crm_2_t156_course_session_missing_field_preflight_2026-10-13.json`, `backups/bale_crm_2_t156_course_session_execution2445_precleanup_2026-10-13.json`, `backups/bale_crm_2_t156_course_session_execution2445_postcleanup_2026-10-13.json`.


## Historical checkpoint — T-152 / generic field semantics and units (Executions 2439–2440, 2026-10-13)

- **Live workflow after cleanup:** `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `2d7cfb20-a458-45b1-9888-0a7a9ab9224f`, updatedAt `2026-10-13T05:44:11.619Z`, 71 nodes, inactive/unpublished, `activeVersionId=null`, `triggerCount=0`.
- **T-152 one-node change:** appended a generic field-semantics/unit rule only to `Response Writer Agent.options.systemMessage`. Field-specific units/measurement basis from `domain_catalog`, `data_dictionary`, `field_semantics` or domain definition take precedence over a general currency unit. No domain/field name is hardcoded in the rule; source/evidence identity remains required.
- **Workspace Execution 2439 — semantic-unit PASS:** the synthetic `workspace` record and business field definition reached Writer. Writer emitted `نرخ اجاره ساعتی اتاق جلسه آبی 250000 تومان در ساعت است.`; Guard accepted the `workspace / SYNTH-WS-R1 / Hourly_Rate` evidence, with no `evidence_id_not_found`. A test assertion initially failed only because it expected `250,000` punctuation while the model output `250000`; the snapshot assertion was corrected to accept both formats. The full configured unit `تومان در ساعت` was present.
- **T-152-R / Execution 2440 product regression — PASS WITH LIMITATIONS:** partial/truncated metadata remained (6 matching / 5 included / 1 omitted), CRM asked no unrelated question, Product Evidence and Strategy carried `incomplete_coverage`/partial, and Guard disclosed incomplete coverage and used `review_required`. However, Writer produced an incorrect record ID `SYNTH-PROD-A5-R5` instead of the supported `SYNTH-PROD-A3-R5`; Guard correctly rejected that ID with `evidence_id_not_found`. The omitted R6 record was not invented. This is a Writer evidence-copying failure, not a Guard failure.
- **Cleanup/read-back PASS:** TEMP nodes disabled, original input code and route to `Identify Business` restored, Response Guard disconnected; inactive/unpublished, 71 nodes, zero triggers. No live retrieval/Sheets/CRM/Qdrant I/O or outbound messages. Legacy `DISCONNECTED_NODE` warnings untouched.
- **Next T-153:** one-node generic Writer evidence-integrity rule: copy record IDs and field names exactly from Strategy/source evidence; never synthesize, normalize or regenerate IDs from names. Test workspace and T-142 regression. Preserve field-semantics rule; do not change Guard in this step.
- **Snapshots:** `backups/bale_crm_2_t152_writer_field_semantics_prepatch_2026-10-13.json`, `backups/bale_crm_2_t152_writer_field_semantics_postpatch_pretest_2026-10-13.json`, `backups/bale_crm_2_t152_workspace_execution2439_precleanup_2026-10-13.json`, `backups/bale_crm_2_t152_product_regression_preflight_2026-10-13.json`, `backups/bale_crm_2_t152_product_regression_execution2440_precleanup_2026-10-13.json`, `backups/bale_crm_2_t152_product_regression_execution2440_postcleanup_2026-10-13.json`.

## Historical checkpoint — T-151 / generic Guard evidence-ID validation (Executions 2437–2438, 2026-10-13)

- Guard now validates IDs in generic domain records using business-configured primary-key metadata or a generic `_ID`/ending-`id` convention. Workspace evidence was accepted and Guard returned passed; writer omitted `در ساعت` at this stage. T-142 regression kept coverage partial/disclosed and review_required; Writer's diagnostic array was inconsistently missing `incomplete_coverage` in one run.
- Snapshots: `backups/bale_crm_2_t151_generic_guard_evidence_ids_prepatch_2026-10-13.json`, `backups/bale_crm_2_t151_generic_guard_evidence_ids_postpatch_pretest_2026-10-13.json`, `backups/bale_crm_2_t151_workspace_execution2437_precleanup_2026-10-13.json`, `backups/bale_crm_2_t151_workspace_execution2437_postcleanup_2026-10-13.json`, `backups/bale_crm_2_t151_product_regression_preflight_2026-10-13.json`, `backups/bale_crm_2_t151_product_regression_execution2438_precleanup_2026-10-13.json`, `backups/bale_crm_2_t151_product_regression_execution2438_postcleanup_2026-10-13.json`.

## Historical checkpoint — T-150 / generic Writer handoff (Executions 2435–2436, 2026-10-13)

- Writer Context forwarded generic source records/field definitions; on the workspace fixture, Writer produced the correct per-hour rate but Guard initially rejected the domain ID. T-151 fixed generic ID validation. T-142 regression passed 11/11 checks.
- Snapshots are listed in `backups/bale_crm_2_t150_*` and SESSION_LOG.md.

## Historical checkpoint — T-149 / generic planning data contract (Executions 2433–2434, 2026-10-13)

- Planning context v0.2.0 carries `source_data/generic-source-data/1.0.0`. Strategy selected workspace record/field; Writer initially lacked generic source data. T-150 fixed this handoff; T-149-R product regression passed 12/12 checks.

## Historical checkpoint — T-148 / generic answer-context adapter (Executions 2431–2432, 2026-10-13)

- Build Answer Context dynamically preserved requested-domain records/coverage and business field metadata; workspace adapter check passed. Product regression passed with limitations (12/13 checks).

## Historical checkpoint — T-147 / new-domain baseline FAIL (Execution 2430, 2026-10-13)

- Original context adapter dropped synthetic `workspace` domain, its `Hourly_Rate=250000` record and `domain_catalog` definition. T-148 repaired adapter loss; downstream typed evidence remained.

## Historical checkpoint — T-146 / read-only genericity audit (2026-10-13)

- Fixed domains/fields and Product/Service-only branches existed across context, evidence agents, planning, Strategy, Writer Context and Guard. Snapshot: `backups/bale_crm_2_t146_business_agnosticity_readonly_audit_2026-10-13.json`.

## Historical checkpoint — T-145 / incomplete source coverage (Execution 2429, 2026-10-13)

- Strategy correctly emits `partial` and `incomplete_coverage` for truncated evidence; 10/10 targeted assertions passed.

## Historical checkpoint — T-144 / CRM question suppression (Execution 2428, 2026-10-13)

- CRM returns `ask_now=null` and `resolved_questions=[]` when a direct factual lookup is partial/truncated.

## Historical checkpoint — T-143 / Execution 2427 (2026-10-13)

- **Live workflow:** `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `8ed62fa0-0641-48c9-af91-cbe1eeed004b`, updatedAt `2026-10-13T04:14:22.835Z`, 71 nodes, inactive/unpublished, `activeVersionId=null`, `triggerCount=0`.
- **T-143 Product Evidence contract — PASS for the targeted patch.** Execution 2427 preserved `result_count=6`, `included_count=5`, `truncated=true`, and `retrieval_status=partial`; it emitted the explicit limitation `5 of 6 matching records were supplied; 1 record omitted` and `reason_codes=["incomplete_coverage"]`. No candidate, price, brand or other fact was invented for the omitted record.
- **End-to-end answer contract — FAIL.** CRM Question Prioritizer still asked an unrelated brand question; Response Strategy marked the answer `complete` despite incomplete Product Evidence coverage. Writer and Guard disclosed incomplete results, but still left `price` covered with no unresolved request; Guard ended at `review_required`.
- Execution 2426 first stopped at Customer State & Style Analyst with a Groq HTTPS/TLS connection error before Product Evidence; no prompt conclusion was drawn from that attempt. The unchanged fixture then completed on Execution 2427 through Response Guard. No Sheets/CRM/Qdrant read/write or outbound-message node ran.
- **Cleanup/read-back PASS:** TEMP nodes disabled; original TEMP Input code and route to `Identify Business` restored; Response Guard disconnected; workflow remains inactive/unpublished; 71 nodes; T-137/T-140 CRM rules and T-139/T-143 Product Evidence rules retained. Legacy `DISCONNECTED_NODE` warnings left unchanged.
- **Historical next action (superseded):** T-144 later passed for CRM question suppression; T-158 completed the targeted Strategy ledger suite. T-159 repaired the validator/parser branch; T-160 recorded that production entrypoint visibility is blocked.
- **Snapshots:** `backups/bale_crm_2_t143_retry_preflight_2026-10-13.json`, `backups/bale_crm_2_t143_retry2_preflight_2026-10-13.json`, `backups/bale_crm_2_t143_execution2426_agent_error_precleanup_2026-10-13.json`, `backups/bale_crm_2_t143_execution2427_result_precleanup_2026-10-13.json`, and `backups/bale_crm_2_t143_execution2427_postcleanup_2026-10-13.json`.

## Historical checkpoint — T-143 initial attempt blocked before start (2026-10-12)

- **Live workflow:** `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `bad3f627-79ec-4d46-bac1-99870a143545`, updatedAt `2026-10-12T17:48:41.922Z`, 71 nodes, inactive/unpublished, triggerCount=0. Cleanup read-back: both TEMP nodes disabled, original code and route to Identify Business restored, Response Guard disconnected. T-137/T-140 CRM rules and T-139/T-143 Product Evidence rules persist.
- **T-142 / Execution 2425 — PASS WITH LIMITATIONS for coverage signaling; FAIL for full answer contract.** Synthetic product retrieval declared six matching IDs but passed five distinct rows (all visible `Price=89000`), `result_count=6`, `included_count=5`, `truncated=true`, `omitted_count=1`, `retrieval_status=partial`. Product Evidence preserved the coverage object but returned `limitations=[]` and `reason_codes=[]`; CRM asked an irrelevant brand question; Strategy/Writer marked complete and price covered. Guard added an incomplete-results disclosure and returned `answer_status=clarification_required`, `guard.status=review_required`. No price was invented for the omitted row.
- T-142 snapshots: `backups/bale_crm_2_t142_truncation_coverage_preflight_2026-10-12.json`, `backups/bale_crm_2_t142_execution2425_postcleanup_2026-10-12.json` (read back and JSON-validated).

- **T-143 — BLOCKED (no execution ID).** Product Evidence Analyst now has an `INCOMPLETE COVERAGE / TRUNCATION RULE` requiring an explicit limitation and `incomplete_coverage` reason code on partial/truncated results. The manual execution tool call was blocked before an execution ID was returned, so no T-143 result is claimed. Snapshots: `backups/bale_crm_2_t143_product_evidence_prepatch_2026-10-12.json`, `backups/bale_crm_2_t143_product_evidence_postpatch_pretest_2026-10-12.json`, and `backups/bale_crm_2_t143_execution_blocked_postcleanup_2026-10-12.json`.
- **T-141 / Execution 2424 — PASS, 12/12 checks.** Replayed the stored T-134 single-record fixture without any prompt/node changes: one `SYNTH-PROD-A3` row, Price=89000, complete/success product retrieval, currency تومان, no open customer questions. CRM `ask_now=null`, `resolved_questions=[]`; Product Evidence had no conflict code; Strategy/Writer returned «قیمت دفتر طراحی A3 برابر با 89000 تومان است.» as `complete`, `covered_requests=["price"]`, unresolved empty; Guard passed and `crm_updates.resolved_questions=[]`. This confirms the CRM and conflict-rule patches did not regress the ordinary single-record price path.
- T-141 snapshots: `backups/bale_crm_2_t141_single_record_price_preflight_2026-10-12.json` and `backups/bale_crm_2_t141_execution2424_postcleanup_2026-10-12.json` (post-cleanup JSON read-back passed).
- **T-140 / Execution 2423 — PASS, 11/11 checks.** Only `CRM Question Prioritizer.options.systemMessage` changed; exact T-138 conflicting-price fixture replayed with `customer.context.open_questions=[]`. CRM returned `ask_now=null` and `resolved_questions=[]`; Product Evidence retained `requested_field_conflict` and both Price values; Strategy/Writer left the price unresolved with `answer_status=partial` and `covered_requests=[]`; Guard `crm_updates.resolved_questions=[]`. No brand question, no false CRM resolution, no external retrieval/CRM write/send node.
- T-140 snapshots: `backups/bale_crm_2_t140_crm_question_prioritizer_prepatch_2026-10-12.json`, `backups/bale_crm_2_t140_postpatch_pretest_2026-10-12.json`, and `backups/bale_crm_2_t140_execution2423_postcleanup_2026-10-12.json` (post-cleanup JSON read-back passed).
- **T-139 / Execution 2422 — PASS WITH LIMITATIONS.** Only `Product Evidence Analyst.options.systemMessage` was patched and the exact T-138 envelope replayed (Price=89000 vs 92000, distinct IDs, same requested name, successful retrieval, no brand preference). Product Evidence preserved both IDs/values, set a specific `limitations` entry and `reason_codes=["requested_field_conflict"]`, keeping `retrieval_status="success"`. Strategy marked price unresolved and Writer/Guard returned a partial response explaining the conflict without marking price covered. However, CRM Question Prioritizer still emitted `resolved_questions=[{field_key:"price",answer_value:"89000"...}]`; Guard carried this stale value into `crm_updates.resolved_questions` while reporting `passed`. No CRM write occurred. This cross-agent CRM-update contract defect remains open.
- T-139 snapshots: `backups/bale_crm_2_t139_product_evidence_prepatch_2026-10-12.json`, `backups/bale_crm_2_t139_postpatch_pretest_2026-10-12.json`, and `backups/bale_crm_2_t139_execution2422_postcleanup_2026-10-12.json` (post-cleanup JSON read-back passed).
- **T-138 / Execution 2421 — FAIL for conflict handling.** With the T-137 prompt override active, the two distinct-ID candidates had the same name but Price=89000 vs 92000, Brand=null and explicit no-brand preference. CRM correctly returned `ask_now=null`; however, it recorded `resolved_questions=[{field_key:"price",answer_value:"89000",source:"source_records"}]`. Product Evidence emitted both values with `limitations=[]` and `reason_codes=[]`; Strategy marked complete/no unresolved; Writer/Guard returned «89,000 تومان یا 92,000 تومان» as a complete answer and Guard `passed`. No price was invented, but the requested field conflict was not represented and the response contract incorrectly treated it as covered.
- T-138 snapshots: `backups/bale_crm_2_t138_conflicting_prices_preflight_2026-10-12.json` and `backups/bale_crm_2_t138_execution2421_postcleanup_2026-10-12.json` (post-cleanup snapshot re-read and JSON-validated).
- **T-137 / Execution 2420 — PASS, 10/10 acceptance checks.** Applied one change only: appended a strict override to `CRM Question Prioritizer.options.systemMessage`, then replayed the exact T-136 synthetic envelope unchanged (two same-name candidates, IDs `SYNTH-PROD-A3` and `SYNTH-PROD-A3-B`, both `Price=89000`, `Brand=null`, explicit no-brand preference, complete retrieval). CRM returned `ask_now=null`; Strategy chose `answer` with `ask_question=null`; Writer/Guard answered `قیمت دفتر طراحی A3 برابر با 89000 تومان است.` with `covered_requests=["price"]`, no unresolved fields, no brand question, Guard `passed`. Product Evidence still reported `Size not supplied in the product record`, but it did not block the requested Price. No external retrieval or send nodes executed.
- T-137 snapshots: `backups/bale_crm_2_t137_crm_question_prioritizer_prepatch_2026-10-12.json`, `backups/bale_crm_2_t137_postpatch_pretest_2026-10-12.json`, and `backups/bale_crm_2_t137_execution2420_postcleanup_2026-10-12.json` (post-cleanup snapshot reread and JSON-validated).
- **T-136 / Execution 2419 — FAIL.** Two same-name candidates had distinct IDs (`SYNTH-PROD-A3`, `SYNTH-PROD-A3-B`), both Price=89000, Brand=null, successful/complete retrieval, and explicit no-brand preference. CRM Question Prioritizer asked brand with `reason_codes=["disambiguation_needed"]`; Product Evidence listed both source facts but no limitations/reason codes. Strategy set `objective=clarify`, Writer returned only the brand question and `unresolved_requests=["price"]`; Guard reported `passed` despite `evidence.fields=[]` and the raw unresolved key. This shows the defect is not specific to duplicate IDs or contradictory prices: the multi-candidate path suppresses an answerable factual price.
- T-136 snapshots: `backups/bale_crm_2_t136_distinct_product_ids_preflight_2026-10-12.json` and `backups/bale_crm_2_t136_execution2419_postcleanup_2026-10-12.json` (re-read and JSON-validated).
- **T-135 / Execution 2418 — FAIL for question suppression.** Replayed T-133-R1 with the same two duplicate-identity product rows, both `Price=89000`, `Inventory=4`, `Brand=null`, successful/complete retrieval, and explicit no-brand preference. Only the second row's Price changed (92000→89000). CRM Question Prioritizer still asked which brand the customer prefers; Product Evidence still returned `limitations=[]` / `reason_codes=[]`; Strategy carried the question; Writer supplied the grounded 89000 price plus the unrelated question; Guard changed status to `clarification_required` but still reported `passed`. The price itself remained source-backed and no extra amount was invented.
- T-135 snapshots: `backups/bale_crm_2_t135_consistent_duplicate_price_preflight_2026-10-12.json` and `backups/bale_crm_2_t135_execution2418_postcleanup_2026-10-12.json` (re-read, valid JSON).
- **T-129 / Execution 2410 — PASS, 11 checks.** Correct per-product price attribution and no duplicate generic `product_price` when an item-specific missing-price request already represents the missing row.
- **T-133 / Execution 2415 — FAIL; controlled retest T-133-R1 / Execution 2416 — FAIL.** Synthetic Product_ID `SYNTH-PROD-A3` had two returned source rows with Prices 89000 and 92000 and no precedence metadata. Product Evidence emitted both candidates but `limitations=[]` and `reason_codes=[]`; Strategy marked the price request `complete` with `unresolved_requests=[]`, while CRM Question Prioritizer asked about brand. In the controlled retest, only `customer.context.preferences.brand_preference` changed to “none”; the same brand question persisted. Writer/Guard returned only the unrelated brand question; in 2416, unresolved was raw `price`, and Guard still reported `passed`. No price was invented, but the conflict was not represented and the price request was not answered.
- T-133 snapshots: `backups/bale_crm_2_t133_conflicting_price_preflight_2026-10-12.json`, `backups/bale_crm_2_t133_execution2415_postcleanup_2026-10-12.json`, `backups/bale_crm_2_t133_control_r1_preflight_2026-10-12.json`, `backups/bale_crm_2_t133_control_r1_execution2416_postcleanup_2026-10-12.json`.
- **T-134 / Execution 2417 — PASS, 7/7 checks.** One synthetic source row (`SYNTH-PROD-A3`, `Price=89000`, `Inventory=4`, configured unit تومان), product retrieval `success`/complete, direct request «قیمت دفتر طراحی A3 چنده؟», customer preferences contained language only and no brand preference. CRM Question Prioritizer returned `ask_now=null`; Strategy had no question and marked complete; Writer/Guard replied «قیمت دفتر طراحی A3 89,000 تومان است.»; `covered_requests=["price"]`, unresolved empty, Guard `passed`. No real retrieval or send nodes executed; no prompts/nodes were patched.
- T-134 snapshots: `backups/bale_crm_2_t134_preflight_2026-10-12.json` and `backups/bale_crm_2_t134_execution2417_postcleanup_2026-10-12.json` (the latter re-read and JSON-validated; safety checks all true).
- **T-130-SP / Execution 2414 — PASS, 9/9 checks.** Stored synthetic T-120 single-product case: retrieval `partial`, one matching `SYNTH-PROD-A3` record with `Price=null`. Writer marked the truthful no-price reply `complete` and `price_inquiry` covered; Guard correctly normalized to `unable_to_verify`, `covered_requests=[]`, one standard unresolved `product_price`, and `guard.status=review_required`. No amount/currency was invented; no unrelated question; T-129 item-specific branch did not activate. Only answer-layer nodes ran.
- Snapshots: `backups/bale_crm_2_t129_postcleanup_verified_preT130_2026-10-12.json` (verified pretest baseline) and `backups/bale_crm_2_t130_sp_execution2414_postcleanup_2026-10-12.json` (verified post-cleanup state).
- **T-130 / Execution 2412 — PASS, 13 checks after Guard correction.** Two products with complementary missing Price/Inventory fields: known notebook price and pen inventory remained correctly attributed; only notebook Inventory and pen Price remained unresolved; no generic price/availability duplicates.
- **T-131 / Execution 2413 — PASS, 11 checks.** Exact model G2 had Price=null; similar but distinct G2 Pro had Price=45000. Answer did not assign G2 Pro's price to G2; it explicitly labeled the similar variant's price. Exact G2 price remained unresolved.
- **T-132 — READ-ONLY STRUCTURAL AUDIT; HIGH-SEVERITY DISCONNECTION FOUND.** `Request Validator` has inbound connections but no outgoing edge. `Parse Validator Output` has no incoming edge but feeds `Merge2` input 1. Parser code reads `$input.first().json.output` and validates Request Validator's action/reason. `Merge2` is `combineByPosition`, input 0 from `Merge1`, input 1 from the disconnected parser. The current graph cannot deliver the validator result to the parser, so the validation decision/merge path is likely broken. This is a confirmed graph disconnection; impact on full execution is strongly indicated but not yet live-tested end-to-end.
- **Historical repair candidate (not applied at the T-132 checkpoint; resolved in T-159):** one main connection `Request Validator` → `Parse Validator Output`. T-159 added this single edge after the synthetic branch test passed. Execution 2452 passed direct_reply/casual_message; Execution 2453 passed planner/business_request through Parser, Merge2 and If, with downstream Planner/retrieval paths isolated. Final read-back confirmed one permanent edge added, no node parameter changes, workflow inactive/unpublished, and TEMP cleanup. Full planner/retrieval end-to-end and a production entrypoint remain unverified.
- **Other structural notes:** `Edit Fields` has no inbound connection and contains a hard-coded test message; it appears to be a legacy/manual test source but is not classified conclusively. The only trigger node in this workflow is the disabled TEMP Caller Test Trigger; no normal webhook/chat/execute-workflow trigger was found. The workflow is not verified as independently triggerable/production-ready. Do not delete/reconnect these nodes blindly.
- T-132 evidence snapshot: `backups/bale_crm_2_t132_graph_audit_2026-10-12.json`. T-131 snapshots: `backups/bale_crm_2_t131_preflight_2026-10-12.json`, `backups/bale_crm_2_t131_execution2413_precleanup_2026-10-12.json`, `backups/bale_crm_2_t131_patch_postcleanup_2026-10-12.json`.
- **Architecture status (historical checkpoint, superseded):** not proven complete or insufficient. T-130-SP passed the single-product missing-price Guard regression; T-133 exposed CRM question and price-conflict defects. T-144/T-140 later addressed the CRM suppression criterion, T-139 added conflict evidence handling, T-158 tested Strategy ledger contracts, and T-159 repaired the validator/parser disconnection. Do not infer that six agents are inherently insufficient; full planner/retrieval and production entrypoint remain unverified.
- **Historical next action:** T-143 was verified by Execution 2427; T-144 later corrected CRM question suppression. See the latest checkpoint for the current T-145 step.
## USER DIRECTION OVERRIDE — answer system first; defer message sending and Sheets

- Finish validating the answer-generation system in `bale_crm 2` before resuming sender work. Do not inspect, enable, connect, or test a sender path now.
- Leave Google Sheets/Qdrant data and configuration untouched; no CRM writeback. Use synthetic answer-layer envelopes for focused tests.
- Current workflow state after T-143 blocked-attempt cleanup: version `bad3f627-79ec-4d46-bac1-99870a143545`, updatedAt `2026-10-12T17:48:41.922Z`; inactive/unpublished, 71 nodes, zero triggers; TEMP nodes disabled, original code/route restored, Response Guard disconnected; T-137/T-140 CRM overrides and T-139 Product Evidence conflict rule remain live.
- Latest results: T-124 disclosure refinement PASS; T-125 revealed a prompt-level unnecessary-question defect; T-126 full-retrieval control confirmed the trigger condition; T-127 passed after adding a service factual-query rule to CRM Question Prioritizer.
- Do not claim full coverage or assume six agents are sufficient. Distinguish prompt/node/data-contract/orchestration defects from a demonstrated architectural limitation.
- Follow `N8N_TOOL_OUTPUT_EFFICIENCY.md`: selected fields only, bounded execution output and compact read-back.

## T-096 result — Execution 2359 — PASS WITH LIMITATIONS (2026-10-11T20:51:39.538Z UTC)

- **Covered gap:** Answer System Design v0.5 acceptance matrix item 6, mixed product+service request with product retrieval success and required service retrieval error. T-095's fully successful mixed-domain baseline was reused as prior evidence, not rerun.
- **Execution 2359:** success; last node Response Guard. Static synthetic `retrieval-aggregation/1.0.0` envelope went directly to Build Answer Context. No live Sheets/CRM/Qdrant retrieval or writes.
- **Expected behavior observed:** Product_ID 1016 and source-backed price 3,200,000 تومان / inventory 5 were preserved. Service Evidence correctly remained `error` with zero candidates; Strategy and Writer marked the combined answer partial, retained unresolved service cost, and did not invent a service price or turn error into empty/unavailable. Guard disclosed service retrieval error, kept only evidence ID 1016, and set `review_required` for incomplete required retrieval.
- **Minor note:** Guard's generic disclosure also mentions booking/availability although the synthetic question asked only about service cost. No fabricated fact resulted; consider only in a separate targeted criterion if response specificity warrants it.
- **Cleanup LIVE-VERIFIED:** current version `2721a81f-863c-4688-aeb2-b7fa6e560b05`, updatedAt `2026-10-11T20:51:39.538Z`, 71 nodes, `active=false`, `activeVersionId=null`, `triggerCount=0`. Both TEMP Caller nodes disabled; input code restored to its original service-only message; TEMP input -> Identify Business restored; Response Guard remains disconnected from any send path. No publish/activation, message send, or business-data I/O/writes.
- Backup: `backups/bale_crm_2_t096_preflight_2026-10-11.json` (limited snapshot; not a full workflow export).
- Next test candidate, not yet run: **T-097**, follow-up «قیمتش؟» with explicit synthetic recent-turn reference. This is an answer-layer coverage gap distinct from T-080's query-builder test. Continue one controlled scenario per turn; never publish/send or touch Sheets in this phase.


## Historical summary — T-102 to T-118 Answer System acceptance; superseded by T-120 checkpoint

- T-102 / 2369 — diagnostic FAIL: unpunctuated product question caused an unnecessary store question and false missing-inventory issue.
- T-103 / 2370 — diagnostic FAIL: unnecessary brand clarification.
- T-104 / 2371 — PASS for tested unpunctuated Persian product request after source-fact/conjunction handling.
- T-105 / 2372 — PASS WITH LIMITATION: greeting classified direct_reply/casual_message; Request Validator output is disconnected, so no downstream reply was delivered.
- T-106 / 2373 — diagnostic FAIL for optional brand/package questions; T-106 / 2374 — PASS after factual-query policy.
- T-107 / 2375 — PASS service cost+duration with request-specific record selection.
- T-108 / 2376 — diagnostic wrong complete status; T-108 / 2377 — PASS after missing-duration Guard correction.
- T-109 / 2378 — PASS positive service availability without booking intent.
- T-110 / 2380–2382 — diagnostic Guard failures; T-110 / 2383 — PASS negative availability attribution; T-111 / 2384 — PASS positive control.
- T-112 / 2385 — PASS adversarial unsupported availability claim removed; Guard synthesized truthful missing-field disclosure and avoided a greeting fallback.
- T-113 / 2386 failed due to candidate-price leakage; 2387 duplicated/dangling clarification; 2388 passed with a single question and no candidate prices.
- T-114 / 2389 — PASS generic retail product request for A4 drawing notebook price/inventory, no automotive assumptions.
- T-115 / 2390 — runtime success but response-quality issue: empty lookup wrongly described as unavailable and asked an unnecessary brand question.
- **T-116 / 2394 — PASS.** For product status `empty` and zero records, CRM `ask_now=null`, Strategy set `unable_to_verify` with unresolved `product_availability`, Writer did not claim out-of-stock, and Guard forced exactly one no-match disclosure: «در نتایج فعلی کالایی با این مشخصات پیدا نشد؛ این نتیجه به‌تنهایی به معنی ناموجود بودن کالا در انبار نیست.» No follow-up question or duplicate caveat; Guard review_required.
- **T-117 / 2395 → 2396 — PASS after targeted Guard fix.** Execution 2395 is retained as a quality failure; 2396 passed required retrieval-error disclosure, unresolved-request handling and Guard review.
- **T-118 / 2397 — PASS.** Required product retrieval `missing_result`, zero candidates; truthful uncertainty disclosure, no out-of-stock/no-match assertion, no irrelevant brand question, `covered_requests=[]`, unresolved `product_availability`, Guard `review_required`.
- Current no-match safeguards: CRM/Strategy prohibit questions for product-only empty results; Guard suppresses all current questions, canonicalizes the final reply, clears covered_requests and preserves the unresolved product request.
- **Cleanup LIVE-VERIFIED:** workflow `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `6320cbd8-eab2-4424-aa33-6b592e615675`, updatedAt `2026-10-12T11:22:48.272Z`, 71 nodes, inactive/unpublished; TEMP callers disabled, original route restored, Response Guard disconnected.
- T-116 snapshots: pre-patch `backups/bale_crm_2_t116_canonical_empty_result_prepatch_2026-10-12.json` (commit `23136cfbc7ab27180a42af2646cb804db2042db3`); post-patch/pretest `backups/bale_crm_2_t116_canonical_empty_result_postpatch_pretest_2026-10-12.json` (commit `0c0057725a10ff6e4934958b1a1f300492303722`); pre-cleanup accepted run `backups/bale_crm_2_t116_execution2394_precleanup_2026-10-12.json` (commit `a0f999ffd36333f8a2f2901bbebf74d3518f887b`).
- **Next:** verify error-versus-empty language in T-117. Answer System remains incomplete; Product Indexer, Google Sheets and sender workflow remain out of scope.

## Latest continuation — Groq exact-model smoke passed; send-path access is next (2026-10-11T20:19:34.445Z UTC)

- Execution 2358: synthetic smoke passed with Customer State branch temporarily set to `openai/gpt-oss-120b`, matching main workflow. All six branches returned `OK`; no Sheets or message path. Original 20B model was restored and read back; smoke workflow is inactive/unpublished, 14 nodes.
- Execution 2357 remains T-095 PASS WITH LIMITATIONS: mocked mixed-domain response path reached Response Guard; evidence IDs, coverage, configured تومان prices, no immediate CRM question, and Guard passed.
- Main workflow live-confirmed after cleanup: `bale_crm 2`, version `c5edfa2b-384f-4408-aa6e-3a336dc938d5`, 71 nodes, inactive/unpublished, TEMP caller nodes disabled, Response Guard disconnected.
- User scope: do not touch Sheets until response and send paths have been tested. Existing `bale_crm` sender workflow (ID `AmF6qbmcUcx46BqE`) is inaccessible via MCP (`availableInMCP=false`). Next step: user enables MCP access on its workflow card/settings without activating/publishing, then inspect actual sender and test with mock/test destination. No guessed endpoints and no real messages.


## Latest state — T-095 answer-path projection regression passed with limitations (2026-10-11T20:14:56.959Z UTC)

- User scope: Google Sheets remain untouched until answer-path and message-send-path tests are complete.
- Execution 2355: isolated Groq synthetic precheck passed; all six branches returned `OK`. The Customer State smoke branch uses 20B while the main Customer State node is configured for 120B; prior main error was a TLS/network disconnect before secure connection, not an explicit authentication response.
- Execution 2356 was a test-harness error because it bypassed `Build Answer Context`. This attempt was not accepted and the temporary route was restored before revising the harness.
- Execution 2357 — **PASS WITH LIMITATIONS** for T-095 mocked mixed-domain answer-path projection: saved Retrieval Aggregation output from successful run 2321 was passed to `Build Answer Context`, so no live Sheets, CRM or Qdrant lookup ran. Real agents, strategy, writer and Guard all completed. Product record 1016 / complete 1-of-1; services 2001 and 2002 / complete 2-of-2; configured currency remained تومان; answer_status=complete; no unresolved requests; `ask_now=null`; battery-brand question was deferred; Guard status=passed. Product CURRENT REQUEST retained message and requested_domains but only the product task; serialized request decreased from 865 to 442 characters (character proxy, not token count).
- **Post-test live read-back:** workflow `bale_crm 2` ID `5JoiNHqrA5YFLnYS`, versionId `c5edfa2b-384f-4408-aa6e-3a336dc938d5`, 71 nodes, inactive/unpublished, activeVersionId=null, triggerCount=0. TEMP Caller Test Trigger/Input both disabled; input code restored to service-only request; original connection to Identify Business restored. Response Guard has no outgoing/send connection. No messages sent and no Sheet/business-data writes.
- Next: enable MCP access on the existing `bale_crm` workflow (without activating/publishing), inspect its actual sender, and test with a mock/test destination. Only revisit Sheets after the send-path test.

## Outbound-send path blocker — 2026-10-11T20:17:08.114Z UTC

- `bale_crm 2` (the tested answer workflow) has no send node and `Response Guard` has no outgoing connection. Keep it inactive/unpublished.
- Existing `bale_crm` workflow ID `AmF6qbmcUcx46BqE` is listed but `availableInMCP=false`; its detail-read was rejected until MCP access is enabled on its workflow card/settings. It remains inactive; no activation/publish action was made.
- No native Bale send node appeared in node search; generic HTTP Request is available, but no endpoint or credential is known safely. No messages sent.
- Next required step: user enables MCP access on the existing `bale_crm` workflow (without publishing/activating); then inspect the existing sender and conduct a mock/test-destination send test. Google Sheets remain deferred.

## Historical checkpoint before executions 2355/2357 — 2026-10-11T18:39:54.117Z UTC

- **LIVE_VERIFIED:** Product Evidence Analyst CURRENT REQUEST projection remains applied. Main workflow `bale_crm 2` (ID `5JoiNHqrA5YFLnYS`) has current versionId `9e1a96dd-7c17-4ccf-8f6b-9ebfa791ff09`; it remains inactive/unpublished (`active=false`, `activeVersionId=null`, `triggerCount=0`), with 71 nodes.
- **EXECUTION_VERIFIED — Execution 2349:** `error`, `2026-10-11T17:42:36.316Z`–`2026-10-11T17:43:58.834Z`; `Groq - Customer State [GPT-OSS-120B]` / `Customer State & Style Analyst` failed with `Connection error.` before Product Evidence Analyst or Response Guard.
- **EXECUTION_VERIFIED — Execution 2354:** `error`, `2026-10-11T18:36:00.819Z`–`2026-10-11T18:36:28.842Z`; `Load Business Profile` failed with `The connection to the server was closed unexpectedly, perhaps it is offline.` before Product Evidence Analyst or Response Guard.
- **OFFLINE STRUCTURAL CHECK:** existing `Build Answer Context` input from Execution 2349 had two request tasks (product + service). Applying the exact projection logic to that saved payload retains `message`, `requested_domains=["product","service"]`, and one product task (domain/role/type/mission/filters), omitting the service task. Serialized request projection decreased from 798 to 386 characters. This is an offline evaluation of existing data, not an invocation of Product Evidence Analyst and not a regression PASS.
- **Credential diagnosis limit:** a read-only credential inventory found Google Sheets and Groq credential records, but the workflow details do not expose a reliable mapping from these nodes to exact credential IDs, and the tools available here do not confirm credential authentication/connectivity. No credentials were modified.
- **Result:** T-095 remains **BLOCKED/INCONCLUSIVE** — there is evidence the expression performs the intended structural projection, but no successful live run reached Product Evidence Analyst or Response Guard. Do not call it PASS/FAIL and do not start a third workflow execution before independently verifying the upstream connections.
- **LIVE_VERIFIED restoration:** TEMP Caller Test Trigger and TEMP Caller Test Input are both `disabled=true`; TEMP input is restored to the service-only request `تعویض روغن موتور برای پژو 206`. Response Guard has no outgoing connection. Workflow inactive/unpublished.
- **Next:** use the n8n UI to verify the exact Google Sheets credential used by Load Business Profile and Groq credential used by Customer State are correctly attached and healthy; do not change credentials blindly. Once both upstream connections are confirmed stable, resume the same T-095 scenario once and check the live Product Evidence output.
- No activation, outbound message, or deliberate CRM/Google Sheets/Qdrant write occurred as part of this audit.
> نقطهٔ ادامهٔ مشترک برای هر چت. این checkpoint وضعیت را تا آخرین read-back تأییدشده نشان می‌دهد و وضعیت پس از timeout را قطعی جلوه نمی‌دهد.

- Last update: 2026-10-11T17:44:13.823Z UTC.
- Canonical repo: https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory
- Phase: **T-091/T-092 exact-code source gap and Guard behavior are closed within source limits; T-093/T-094 regressions passed. T-095 role-specific input audit has a concrete projection redundancy, but the last n8n update outcome needs live read-back before testing.**
- Closed exact-code source result: Google Sheet `product` has 20 rows and only headers `Product_ID, Name, Category, Price, Inventory, Brand, Car, Description`. Product_ID 1016 is “باتری 55 آمپر”, Price=3200000, Inventory=5, Brand=سپاهان, Car=پژو 206, Description=“باتری 55 آمپر مناسب پژو 206”. No SKU/Product_Code/Model_Code source field exists.
- Exact-code response regression: Execution 2346 accepted. P-206-55 was not attributed to Product_ID 1016; similar candidate was labeled separately; price and inventory appear once; response stays `partial/review_required`.
- Latest mixed-domain baseline for T-095: Execution 2321 succeeded through Response Guard (2026-10-11T16:23:21.353Z–16:25:09.089Z). All six Answer System agents and Guard succeeded.
- T-095 audit report: `backups/bale_crm_2_t095_projection_audit_2026-10-11.json`. Baseline sizes are character-count proxies, not actual token use: Customer State 5,142 combined; CRM Question Prioritizer 6,096; Product Evidence 4,548; Service Evidence 4,828; Response Strategy 8,124; Response Writer 10,959.
- Concrete redundancy: Product Evidence Analyst and Service Evidence Analyst both receive all task details from the entire request object, including the opposite domain's task. Planned first change: narrow only Product Evidence Analyst's CURRENT REQUEST projection to current message + requested domains + product tasks (domain/role/type/mission/filters). Product status/records/customer preferences and the system prompt must stay unchanged.
- Pre-change sanitized snapshot committed: `backups/bale_crm_2_t095_pre_product_evidence_projection_2026-10-11.json`, commit `6e0c69d693a710f6bb7849ce26e12b62ec8658da`, captured from workflow version `629926f7-2822-44bf-8270-9d2f4c8b0730`.
- **Unconfirmed live-operation state:** the tool call attempting the one-field Product Evidence prompt update timed out before returning its validation/update/read-back result. Subsequent read-only n8n calls returned connection failure. Therefore the exact current workflow version and whether that one property changed are **not currently verified after the attempt**. No post-attempt test was started. Do not assume success or retry the write until read-back is available.
- Last confirmed pre-attempt live state: main workflow `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`, versionId `629926f7-2822-44bf-8270-9d2f4c8b0730`, 71 nodes, inactive/unpublished, no production triggers, TEMP caller nodes disabled, Response Guard disconnected.
- Immediate next action: reconnect to n8n, read current version and Product Evidence Analyst text, compare against the pre-change snapshot, then either validate/apply the single projection change if unchanged or verify the intended new text if already applied. Only then run one mixed-domain regression and verify evidence, coverage/status, Toman, CRM question semantics, and Guard.
- T-088 currency propagation, T-089 product-only, T-090 vehicle-filter normalization, and T-091–T-094 tests remain closed within their recorded scopes; do not rerun them without contradictory evidence.
- Safety constraints: keep workflow inactive/unpublished; no outbound message; no Google Sheets/Qdrant/CRM writes; no Product Indexer inline Gemini key or Qdrant auth/network/TLS changes. Preserve evidence, retrieval coverage/status, configured price currency, customer active cases/open questions, and approved `ask_now`.
- References: `NEXT_ACTION.md`, `TEST_INDEX.md`, `SESSION_COORDINATION.md`, `SESSION_LOG.md`.

## آخرین تست‌های بسته‌شده

- **T-082 / Execution 2223 — PASS:** تجمیع هم‌زمان product و service؛ Product_ID 1004/1005 و Service_ID 2001/2002؛ هر دو status=success، `retrieval.status=complete` و `required_retrieval_complete=true`. شمارش خام پس از اصلاح mirror double-count درست است (۲ برای هر دامنه).
- **T-082 / Execution 2218 — initial run:** منطق آرایه‌ها و وضعیت درست بود اما مقدار `raw_result_count` در اثر دریافت دوبارهٔ همان آیتم از Merge دوبرابر شده بود؛ اصلاح شد و Execution 2223 به‌عنوان rerun پذیرفته شد.
- **T-083 / Execution 2228 — PASS:** فیلتر دقیق برند ساختگی، صفر نتیجهٔ معتبر؛ product status=empty، count=0، بدون issue.
- **T-084 / Execution 2231 — PASS:** خطای کنترل‌شدهٔ «Workflow does not exist» در Product Lookup به‌جای متوقف‌کردن workflow به aggregator رسید؛ product status=error، کلی status=failed، `required_retrieval_complete=false` و issue از نوع `lookup_error`. Workflow execution خودش success بود تا diagnostics قابل خواندن بماند. شناسهٔ زیرworkflow بلافاصله restore شد.
- **T-081 / Execution 2215 — PASS:** direct Product Query Builder regression؛ Product_ID 1004 رتبهٔ اول.

## قرارداد تجمیع و رفتار

- یک خروجی با envelope پایدار `request`, `business`, `customer`, `retrieval`, `knowledge` ساخته می‌شود.
- آرایه‌های داده فقط در `knowledge.<domain>` هستند؛ `retrieval.domains.<domain>` فقط وضعیت، task/search metadata، شمارنده و خطا را نگه می‌دارد.
- وضعیت domain می‌تواند `not_requested`, `success`, `empty`, `error`, `missing_result`, `partial`, یا `unexpected_result` باشد؛ empty با error/missing یکی نیست.
- شش Execute Workflow lookup call برای ادامه‌دادن روی error و خروجی‌دادن هنگام نبود item پیکربندی شده‌اند. مسیر خطا به‌صورت کنترل‌شده روی Product Lookup واقعاً تست شده؛ پنج call دیگر جداگانه با خطای تزریقی تست نشده‌اند.
- رکوردهای تکراری از payload نهایی حذف می‌شوند؛ شمارش raw از تکرار همان execution item که صرفاً از Merge دوباره دیده می‌شود دوباره افزایش نمی‌یابد.
- Relation filter از business config می‌آید؛ اگر match پیکربندی‌شده پیدا نشود، safeguard قدیمی نتایج خدمات را یک‌باره حذف نمی‌کند.

## سلامت پایه و محدودیت‌ها

- Product coverage: PASS برای IDs 1001–1020 در snapshot خوانده‌شده.
- Service source/Qdrant parity: PASS برای IDs 2001–2050 در snapshot Execution 2101/2102.
- Semantic ranking روی smoke set: PASS برای رتبهٔ هدف در queryهای آزموده‌شده؛ specificity بدون فیلتر PARTIAL.
- Relation rules: PASS روی سه مثال؛ generic support برای domainهای آینده اثبات نشده.
- Product follow-up + direct query: PASS برای نمونه‌های ثبت‌شده، نه تمام follow-upها.
- Token savings فقط با character-count proxy سنجیده شده، نه token count دقیق.
- CRM-assisted با تاریخچهٔ واقعی مشتری DEFERRED؛ `technical_specs` خارج از محدودهٔ فعال است.
- هشدار غیرمسدودکنندهٔ disconnected `Edit Fields` همچنان وجود دارد؛ در این مرحله تغییر نکرد.



## Answer System checkpoint — Draft v0.1 recorded
- Updated: 2026-10-11T06:39:21.249Z UTC; local 2026-10-11T09:39:21.249+03:00 Europe/Helsinki.
- Phase: Answer System goals and architecture documented; implementation has not yet changed n8n.
- Design file: `ANSWER_SYSTEM_DESIGN.md` v0.1. It specifies factual grounding, all-question coverage, correct handling of success/empty/error/partial/missing, generic business configuration, context projections, token measurement, a bounded acceptance suite, and staged implementation.
- Retrieval baseline is already closed to its documented bounds: T-082/2223 multi-domain aggregation PASS; T-083/2228 empty-result handling PASS; T-084/2231 controlled lookup-error reporting PASS. Product IDs 1001–1020 and service IDs 2001–2050 parity are documented; do not re-run them without contradictory evidence.
- Prior context optimization: Task Generator fixed-case combined character proxy 5403→4662 (−13.7%); Product Query Builder systemMessage 2233→1445 (−35.3%) with target rank #1 in Execution 2212. These are character proxies, not exact token usage.
- User constraints: current Qdrant semantic limits accepted; structured SQL improvements are future scope. `technical_specs` is future scope. Real-history CRM Lookup validation is deferred until real CRM history data is ready. Give each AI node enough task-relevant input without passing unrelated full payloads or deleting useful context.
- Preflight now verified live: workflow versionId=3283a019-01b6-4264-b67a-12f5823058ed, updatedAt=2026-10-11T06:14:36.275Z, 50 nodes, active=false, activeVersionId=null; sanitized backup `backups/bale_crm_2_retrieval_aggregation_v1_2026-10-11.json` has the same versionId and node_count=50 (GitHub blob SHA 369ac2ba484cfd5e69236b2c12af87d61311b4eb). No workflow write occurred. Next: add and test only deterministic answer-context projection in the inactive draft before adding the first Answer Agent. No publish, outbound send, or business-data writes.
- Resume rule: if interrupted, continue from this checkpoint and `NEXT_ACTION.md`; do not re-audit retrieval or recreate its aggregator.

## Guardrails

- Workflow غیرفعال و منتشرنشده بماند؛ طراحی پاسخ‌گو آغاز شده، اما هنوز نود پاسخ‌گو ساخته نشده است.
- هر پیاده‌سازی فقط در draft و پس از read-back نسخهٔ زنده و snapshot sanitized انجام شود؛ هر بار یک تغییر، یک تست.
- هیچ پیام واقعی Bale ارسال نشود و هیچ write به Google Sheets/Qdrant/CRM جز با برنامهٔ مشخص و تأییدشده انجام نشود.
- CRM واقعی، technical_specs و SQL در محدودهٔ این گام نیستند.


## Latest checkpoint — CRM-aware multi-agent response scaffold (2026-10-11)
- Live workflow read-back: `bale_crm 2`, ID=`5JoiNHqrA5YFLnYS`, versionId=`40169ac5-1944-4d4c-8f02-ddc4f1e9da02`, **71 nodes**, `active=false`, `activeVersionId=null`, `triggerCount=0`.
- Added deterministic `Build Answer Context` after `Knowledge Builder`, 6 named Agent nodes, 6 named Groq Chat Model nodes, conditional product/service analysis branches, a 4-input parallel-analyses merge, deterministic context-builder nodes and deterministic `Response Guard`.
- Parallel analysis roles: Customer State & Style; CRM Question Prioritizer; Product Evidence (runs only when product requested); Service Evidence (runs only when service requested). Then Response Strategy Agent and one Response Writer Agent.
- All 21 new node configurations passed `validate_node_config`. Main graph connections were read back and matched the expected topology. No node execution has been run.
- **Credentials pending:** all six new Groq Chat Model nodes have no credential assigned. Wait for user-side credential setup before any execution; API secrets must be entered in n8n Credentials, not pasted in chat.
- No Send/Bale connection. No workflow publication/activation, no external message sent, and no Google Sheets/Qdrant/CRM writes.
- CRM Question Prioritizer proposes at most one material current question, recognizes direct answers to open questions and emits structured update candidates. These are not yet written back to the customer sheet; sheet writeback needs a schema-aware follow-on step.
- Survey/satisfaction collection and proactive follow-up/lifecycle automation explicitly remain a later separate phase.
- Snapshot: `backups/bale_crm_2_answer_agents_scaffold_2026-10-11.json` (sanitized; no credentials/execution history; not guaranteed importable).
- Next action: user configures Groq credentials for the named model nodes; then verify model availability and run a controlled draft-only test. Do not publish or send.

 
## Corrected live checkpoint — 2026-10-11 (supersedes stale workflow pointer)
- Main workflow `bale_crm 2` now read back as versionId=`c1b1416a-b68c-4009-bdf0-1848a0bf1102`, 71 nodes, inactive, `activeVersionId=null`, zero triggers. The previous read had 49 nodes, did not contain the Answer System, used the old 5,923-character Knowledge Builder, and had both TEMP test nodes enabled. That state was backed up to `backups/bale_crm_2_live_pre_recovery_49nodes_2026-10-11.json`, then restored from the prior verified scaffold snapshot. Current read-back confirms the retrieval aggregation contract, Enforce Configured Relation Filters, all six Agent nodes, all six Groq model nodes and both TEMP nodes disabled.
- Schema validation: all 21 answer-scaffold/model/guard node configs pass. The main workflow remains inactive/unpublished and no Response Guard -> Send connection exists. Groq model credentials are still absent; no Answer Agent runtime test was executed. T-085 remains unrun.
- Product Indexer draft is versionId=`03fdb420-b7e7-425f-a3ea-3256cfdb0a4c`, active=true, activeVersionId=`38f32a65-5c5e-456c-b565-893d197fc7e6`, 15 draft nodes, 3 webhook triggers. The active and draft versions differ in four node parameters: Default Data Loader1, HTTP Qdrant1, Product Search Webhook and Service Search Webhook. Do not assume the draft's recent changes are serving production.
- Added two draft-only validation nodes so the product-search and service-search webhook routes accept only `mode=search`; schema validation passed. Because the workflow's published version remains unchanged and active, these guards are not yet in production. No publish/activation occurred.
- Product Lookup and Service Lookup explicitly call `/webhook/product-search` and `/webhook/service-search`; these are live dependencies and must not be deleted as test inputs. The extra UUID webhook has no caller reference among workflows available to MCP, but an external ingestion client is not ruled out, so it was not disabled.
- Important security finding: the active Product Indexer has no authentication configured on its three webhook nodes. A recorded production webhook request carried a Tailscale Funnel marker. The loader chooses `index` by default if neither mode nor operation is specified, and both search and index routes share the same loader/switch; therefore the public search endpoints must be protected from indexing requests before the guarded draft is published. The UUID indexing webhook also needs authentication or an explicit decision to disable it.
- Important security finding: the `HTTP Gemini` node stores an inline `x-goog-api-key` value in its parameters. Do not copy it to other locations or paste it in chat; revoke/rotate it in Google AI Studio / Google Cloud and replace the inline key with a protected credential-based setup. The secret is not included in the snapshot.
- Qdrant is accessed using HTTP REST on `host.docker.internal:6333`; HTTP REST itself is supported, but requests currently contain no Qdrant authentication header. Verify Qdrant binds only to a trusted/private interface and is not publicly reachable. For multi-host/production access, configure authentication and TLS as recommended by Qdrant.
- Product Indexer audit backup: `backups/product_indexer_draft_search_guards_2026-10-11.json` (current draft plus active-version graph, secrets redacted).


## Latest checkpoint — Groq credentials and model choice (2026-10-11T12:50:30Z)
- Live read-back after model routing: main workflow versionId=`990155a5-a9bd-495a-9122-b4c09ba9ab77`, 71 nodes, inactive/unpublished, no active version or production triggers.
- Six named Groq credential assignments were applied to the six matching model nodes. Separate credential smoke workflow `lTrzpy8mTuNLvcxP`, execution 2234, independently verified all six exact credentials against their chosen model IDs; all six returned exactly `OK`.
- Model comparison workflow `vmGkabR135pTgfPi`: execution 2232 showed correct CRM routing and fact boundaries for GPT-OSS-20B/120B, but Qwen hit 429 due the 1000-token output reservation. Execution 2233 reduced the cap to 250 so all three returned outputs; this truncated GPT-OSS results and is not suitable for a fair speed ranking. Model routing decision is practical and provisional: GPT-OSS-120B for CRM prioritization, product evidence, strategy and writing; GPT-OSS-20B for customer-state/style and service evidence.
- T-085 is marked PASS WITH LIMITATIONS for dedicated credential availability and benchmark smoke coverage; T-086 is the next new logical test: controlled main-draft integration only.
- The temporary benchmark and credential smoke workflows remain inactive/manual-only. No user-facing sends, production activation, or business-data writes were performed.
- User specifically instructed not to change the Gemini key and Qdrant security/configuration; these remain untouched.


## Latest checkpoint — T-086 Answer System integration and grounding fixes (2026-10-11T13:20:30Z)
- Main live read-back: versionId=`0a629870-85a9-4a0c-931b-6a2e44b8c975`, 71 nodes, inactive/unpublished, activeVersionId=null, triggerCount=0.
- Current main-draft model routing read back as all six nodes = `openai/gpt-oss-120b`; all six roles remain wired to their matching Agent. No Qwen in main.
- Execution 2235 (service-only) passed through Guard but exposed ungrounded claims about high quality and preference for 5W30. Fixed downstream prompts/guard rules.
- Execution 2238 (product + service) passed through Guard but exposed inaccurate Service Evidence status=partial despite full coverage, invented currency “ریال”, and a current question copied from deferred candidates. Fixed the evidence status rule; deterministic writer context now passes only the exact `ask_now` question; Writer/Guard prohibit ungrounded comparisons and currency guesses.
- Execution 2249 (service-only after first fixes): Service Evidence returned success 2/2 and writer emitted prices with explicit unknown currency, with no unsupported grade recommendation.
- Execution 2252 (product + service after final fixes) success, final node Response Guard. Product 1016 / price 3,200,000 / inventory 5; Services 2001 and 2002 / price 250,000 / 30 minutes / explicit availability / grades 5W30 and 10W40. Both domain retrievals completed, all answer roles executed, and evidence IDs matched. Since no currency unit exists in source/config, Guard correctly set answer_status=partial, guard.status=review_required, diagnostic currency_unit_unspecified_in_source. This is a safe limitation, not a guessed currency.
- Source and configuration were only read; no business rows changed. No outbound message, workflow publish/activation, Sheet/Qdrant/CRM write. TEMP caller nodes were disabled and input restored after the tests.
- Backups:
  - `backups/bale_crm_2_t086_pre_fixes_2026-10-11.json` — pre-fix (version `e3610279-f009-45d0-825a-21a440f711b5`).
  - `backups/bale_crm_2_t086_after_evidence_fix_2026-10-11.json` — after service-status fix, before final deterministic writer/guard amendments.
  - `backups/bale_crm_2_t086_final_2026-10-11.json` — final live draft snapshot (version `0a629870-85a9-4a0c-931b-6a2e44b8c975`), sanitized and not guaranteed importable.
- Next logical test: T-087, resolve official currency-unit configuration (ask user/business owner; do not assume), then verify price formatting and edge cases for ask_now null, no stock, empty/error/partial retrieval.


## Latest checkpoint — T-088 currency propagation (supersedes earlier T-087 currency blocker)
- Updated: 2026-10-11T15:42:38.699Z.
- Test verdict: **PASS WITH LIMITATIONS for the currency path**. Execution 2287 succeeded through Response Guard after the initial acceptance failure in Execution 2282 exposed two missing currency-propagation points.
- Current main workflow: `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`, versionId `c68f8bff-dcc9-42b4-a5cf-957eab3939ec`, 71 nodes, `active=false`, `activeVersionId=null`, `triggerCount=0`.
- Currency: business `A001` is temporarily configured to use `تومان`. An explicit `row.price_currency_unit` value takes precedence. This fallback is scoped only to A001; other businesses are not defaulted to Toman. No Google Sheet was changed.
- Verified propagation path: Build Business Profile → Knowledge Builder → Build Answer Context → Build Response Planning Context → Build Response Writer Context → Response Guard. On Execution 2287, the product price 3,200,000 and service price 250,000 were emitted as `3,200,000 تومان` and `250,000 تومان`. No currency-unresolved diagnostic remained and Guard status was `passed`.
- Output status was `clarification_required` because the CRM prioritizer approved one question about a previous oil complaint; it was not a currency failure. The retrieved battery record did not contain exact model code `P-206-55`, and the answer disclosed that limitation.
- Execution 2282 is retained as a failed acceptance attempt even though n8n itself returned success: writer context lacked the unit and Guard still marked currency unresolved. Two fixes were applied and the scenario was rerun as 2287.
- Final live safety state: 71 nodes; workflow inactive/unpublished; no production triggers; TEMP caller trigger/input disabled and input code restored; Response Guard has no outgoing connection. No Google Sheets/Qdrant/CRM writes and no outbound message occurred. Product Indexer Gemini key and Qdrant auth/network/TLS were unchanged.
- Snapshots/reports: `backups/bale_crm_2_pre_t088_currency_2026-10-11.json`, `backups/bale_crm_2_t088_currency_final_2026-10-11.json`, and `backups/bale_crm_2_t088_currency_test_2026-10-11.json`.
- Next action: **T-089 — live draft-only product-only and service-only acceptance tests**, then summarize any remaining blockers before discussing activation.


## Latest checkpoint — T-089/T-090 single-domain acceptance and filter-key normalization
- Updated: 2026-10-11T15:56:38.622Z.
- T-089 product-only Execution 2292 passed: Product_ID 1016, battery 55Ah for Peugeot 206, Price 3,200,000, Inventory 5; answer used 3,200,000 تومان, and Guard passed.
- T-089 service-only Executions 2295/2298 exposed that the final answer was correct but raw service lookup returned IDs 2001–2005 across Peugeot 206, Peugeot 207, Peugeot 405 and Samand. Task Generator emitted filter keys with mixed casing (Category, Car, Related_Product). The previous relation normalizer added some lowercase keys, but Build Final Tasks later dropped unsupported mixed-case keys and lost the car constraint.
- Fix in Enforce Configured Relation Filters: case-insensitive filter key canonicalization against the exact aliases configured per domain. Conflicting duplicate aliases now throw explicitly rather than silently choosing a value.
- T-090 Execution 2301 passed: normalized service filters retained category=تعویض و سرویس, car=پژو 206, related_product=روغن موتور; Service Lookup returned exactly two records, IDs 2001 and 2002, both for Peugeot 206. Answer: 250,000 تومان, 30 minutes, two grades 5W30/10W40 available; Response Guard status passed and evidence fields included Availability.
- T-089/T-090 structured report: backups/bale_crm_2_t089_t090_acceptance_2026-10-11.json.
- Final sanitized snapshot after cleanup: backups/bale_crm_2_t090_filter_normalization_final_2026-10-11.json.
- Final live workflow: bale_crm 2, versionId 01b2ab6a-0967-45e1-a712-7fa63cdce5f6, 71 nodes, inactive/unpublished, no production triggers; TEMP caller nodes disabled, input restored, Response Guard disconnected. No Sheets/Qdrant/CRM writes, no outgoing customer messages, no publish/activation.
- Currency remains a temporary pilot fallback only for business A001; explicit row.price_currency_unit takes precedence. No business configuration sheet was edited.
- Remaining issue: Product_ID 1016 does not provide exact source evidence for code P-206-55. Next action is T-091, tracing that code through the source row, indexer metadata, and lookup output without inventing an alias.


## Latest checkpoint — T-091 through T-094 (supersedes the T-090 next-action pointer)
- Updated: 2026-10-11T16:29:00.090Z.
- T-091 source audit: live read-only Google Sheets execution 2304 returned 20 product rows. Headers are Product_ID, Name, Category, Price, Inventory, Brand, Car, Description. Product_ID 1016 is “باتری 55 آمپر”, Price=3200000, Inventory=5, Brand=سپاهان, Car=پژو 206, Description=“باتری 55 آمپر مناسب پژو 206”. There is no SKU/Product_Code/Model_Code column.
- The active Product Indexer payload carries only Product_ID, Name, Category, Price, Inventory, Description, Brand, Car; no exact-code metadata. The query for P-206-55 was preserved upstream; returned record 1016 is a semantic match, not proof of that code.
- T-092 Execution 2314: when explicit identifier P-206-55 was absent from source, Guard rewrote unsupported exact-match wording to the actual candidate record, marked answer partial, recorded unresolved product_identifier, set clarification_required=true and guard review_required, and downgraded the associated CRM memory candidate to mentioned.
- T-093 Execution 2317 PASS: normal battery query without explicit code returned 3,200,000 تومان and inventory 5; answer complete and Guard passed.
- T-094 Execution 2321 PASS: product lookup returned Product_ID 1016 for Peugeot 206; service lookup returned only Service_IDs 2002 and 2001 for the same car. Final answer used 3,200,000 تومان, 250,000 تومان, duration 30 minutes and source-backed availability/specifications. Guard passed, no unresolved request.
- Do not invent a value for P-206-55; source/index schema lacks an authoritative exact-code field.
- Currency pilot remains A001 → تومان, with explicit row.price_currency_unit taking precedence. No Google Sheet has been modified.
- Final sanitized snapshot: backups/bale_crm_2_t093_identifier_guard_final_2026-10-11.json; structured report: backups/bale_crm_2_t091_t094_source_and_guard_acceptance_2026-10-11.json.
- Final live workflow: bale_crm 2, versionId ae943831-65da-4f32-b73a-312554b8c61c, 71 nodes, inactive/unpublished, no production triggers; caller test nodes disabled/input restored, temporary source probes removed/archived, Response Guard disconnected. No Sheets/Qdrant/CRM writes or outgoing messages.
- Next: T-095 audit each Answer System agent’s input projection and character volume from execution 2321; reduce only demonstrably irrelevant context while preserving evidence.


## Latest checkpoint — T-091/T-092 closed; T-095 next
- recorded_at_utc: 2026-10-11T16:52:05.585Z.
- recorded_at_local: 2026-10-11T19:52:05.585+03:00 Europe/Helsinki.
- T-091 direct source audit Execution 2304 confirmed no SKU/Product_Code/Model_Code field in the 20-row Product sheet. Product_ID 1016’s actual record is battery 55Ah for Peugeot 206, price 3,200,000 تومان, inventory 5, brand Sepahan.
- T-092 exact-code Guard final regression Execution 2346: query explicitly requested P-206-55; Qdrant semantically returned Product_ID 1016 without a code. Final answer labeled it as a similar catalog record, preserved greeting, showed price/inventory once, disclosed exact-code absence, answer_status=partial, guard=review_required, unresolved product_identifier. Do not claim an exact match.
- Intermediate regression trail remains in SESSION_LOG.md: 2326 had duplicated price/stock; 2329 fixed duplication but had greeting/punctuation issue; 2343 corrected separation but lost greeting; 2346 fixed both and passed acceptance.
- T-094 mixed product+service reruns Execution 2330 and 2337 passed: battery price/stock and Peugeot 206 oil-change price, duration and availability remained correctly grounded; Guard passed.
- Final live safety read-back: workflow versionId `629926f7-2822-44bf-8270-9d2f4c8b0730`, 71 nodes, inactive/unpublished, no production triggers. TEMP caller trigger/input disabled; input restored to `تعویض روغن موتور برای پژو 206`; temporary source probe nodes removed/archived; Response Guard disconnected. No Sheets/Qdrant/CRM writes, no outbound messages, no activation.
- Backup immediately before cleanup: `backups/bale_crm_2_t091_final_pre_cleanup_2026-10-11.json`; last Guard-code backup: `backups/bale_crm_2_t091_pre_guard_greeting_2026-10-11.json`.
- Next: T-095 audit role-specific input projections and rendered input character counts from Execution 2321. Character count is a proxy, not exact token usage.
