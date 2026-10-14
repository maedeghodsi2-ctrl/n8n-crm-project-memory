# TEST_INDEX — فهرست پیوستهٔ آزمون‌ها و اجرای واقعی

## Latest checkpoint — T-241 PASS: explicit filters preserved over conflicting relation defaults in full path (Execution 2552)

- User explicitly specified D2, category `سرویس صریح U4`, car `مدل صریح V8`; two relation rules contained different category/car/related_product defaults.
- PASS 22/22: Planner assigned one service_request; Task Generator emitted the three exact explicit filter values; Enforcer preserved all values without injecting/replacing with defaults.
- Only intended TEMP → Planner → Merge3 → Task Generator → Enforcer nodes executed; no retrieval/integration.
- Cleanup PASS at `63584417-0ab7-470e-a6ee-83fceab36303`, inactive/unpublished, 72 nodes / 90 edges, exact node/connection parity with T-240 baseline, TEMP disabled and original routes restored.
- Evidence: `backups/bale_crm_2_t241_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t241_preexecution_explicit_filter_precedence_2026-10-14.json`; `backups/bale_crm_2_t241_execution2552_precleanup_2026-10-14.json`; `backups/bale_crm_2_t241_execution2552_postcleanup_2026-10-14.json`.

# TEST_INDEX — فهرست پیوستهٔ آزمون‌ها و اجرای واقعی

## Prior checkpoint — T-240

## Prior checkpoint — T-239 PASS: shared-category/conflicting-car intersection verified in the full path (Execution 2550)

- Planner selected service|required and returned one service_request assignment. Task Generator preserved `related_product="قطعه مرتبط D2"` and did not choose a category/car.
- Two tied relation rules shared category `سرویس عمومی مشترک` but had conflicting car values `مدل X7` / `مدل Y9`. Enforcer added only the shared category and selected neither car.
- PASS 23/23 assertions. Only the TEMP → Planner → Merge3 → Task Generator → Enforcer path ran; Enforcer output was terminal.
- Cleanup PASS at `026b7e68-1ac5-4bed-b4bd-18a0f6e3f568`, inactive/unpublished, 72 nodes / 90 edges, exact parity with T-238 baseline, TEMP disabled and original code/routes restored.
- Evidence: `backups/bale_crm_2_t239_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t239_preexecution_inverse_partial_relation_intersection_2026-10-14.json`; `backups/bale_crm_2_t239_execution2550_precleanup_2026-10-14.json`; `backups/bale_crm_2_t239_execution2550_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-238 PASS: full-path partial relation intersection verified; cleanup verified (Execution 2549)

- Full synthetic path: TEMP → Planner → Merge3 → Task Generator → Enforcer. Planner returned service|required with one service_request assignment.
- Task Generator preserved `related_product="قطعه مرتبط D2"` and did not invent the one-sided category. Enforcer added shared `car="مدل X7"`; no category was emitted.
- PASS 20/20 assertions; only intended nodes executed and Enforcer output was terminal. No retrieval or integration node ran.
- Cleanup PASS at `02435a71-68ac-4b42-9856-a41a6a2ac4b5`: inactive/unpublished, 72 nodes / 90 edges, exact node/connection parity with T-237 post-cleanup baseline, TEMP disabled and original routes/code restored.
- Evidence: `backups/bale_crm_2_t238_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t238_preexecution_full_path_partial_relation_intersection_2026-10-14.json`; `backups/bale_crm_2_t238_execution2549_precleanup_2026-10-14.json`; `backups/bale_crm_2_t238_execution2549_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-236 PASS: no relation signal means no default filters (Execution 2547)

- Generic required service task with empty filters; no relation values in user message or mission. Despite a configured rule, Enforcer preserved `filters={}`. PASS 16/16.
- Cleanup PASS at `394faf87-55dd-4a33-b5db-17d47dc3dc94`, inactive/unpublished, 72 nodes / 90 edges, exact parity, TEMP disabled and original routes restored.
- Evidence: `backups/bale_crm_2_t236_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t236_preexecution_no_relation_signal_2026-10-14.json`; `backups/bale_crm_2_t236_execution2547_precleanup_2026-10-14.json`; `backups/bale_crm_2_t236_execution2547_postcleanup_2026-10-14.json`.

## Latest checkpoint — T-233 PASS: tied relation rules emit only shared constraints; cleanup verified (Execution 2544)

- Two synthetic relation rules targeted `service_catalog` and tied via explicit `related_product="قطعه مرتبط D2"`. Both shared category `سرویس عمومی`, while car conflicted (`مدل X7` vs `مدل Y9`).
- PASS 16/16: Enforcer added shared category, preserved explicit related_product, left car absent, returned one valid required service task and empty optional_domains. Only TEMP input, Merge3 and Enforcer ran.
- Cleanup PASS at `ec025ffe-fd43-4c9e-8db7-464e2bda5d1a`, inactive/unpublished, 72 nodes / 90 edges, exact node/connection parity, TEMP disabled and original routes restored.
- Evidence: `backups/bale_crm_2_t233_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t233_preexecution_relation_candidate_tie_2026-10-14.json`; `backups/bale_crm_2_t233_execution2544_precleanup_2026-10-14.json`; `backups/bale_crm_2_t233_execution2544_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-232 PASS: full Planner→Task Generator→Enforcer path preserves relation defaults (Execution 2543)

- Planner selected service_catalog|required. Task Generator preserved explicit `related_product="قطعه مرتبط D2"` but omitted category/car; Enforcer supplied `category="سرویس عمومی"` and `car="مدل X7"`.
- PASS 15/15. No retrieval/integration nodes ran. Cleanup PASS at `260f1654-e0d5-409b-af9c-0e773f595a96`, 72 nodes / 90 edges, inactive/unpublished, TEMP disabled and original routes restored.
- Evidence: `backups/bale_crm_2_t232_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t232_preexecution_full_path_enforcer_fix_2026-10-14.json`; `backups/bale_crm_2_t232_execution2543_precleanup_2026-10-14.json`; `backups/bale_crm_2_t232_execution2543_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-230 Enforcer failed to recover missing relation filters; cleanup verified (Execution 2541)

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



## Prior checkpoint — T-224 PASS: generic Planner ownership/role regression; cleanup verified (Execution 2535)

## Prior checkpoint — T-223 PASS: Planner owner assignments and domain roles in actual handoff path (Execution 2534)

## Prior checkpoint — T-222 partial pass: request assignments correct, roles wrong (Execution 2533)

## Prior checkpoint — T-221 PASS: structured Planner assignment handoff fixes cross-domain leakage (Execution 2532)

- Added only synthetic `request_assignments` to Planner output; Task Generator prompt/model/config remained unchanged.
- Actual model input included owners for oil → asset, design office A4 → asset, warranty → policy and separate related service → service.
- PASS: 14/14 assertions. Asset mission had oil + A4; policy mission was warranty-only with `Name="سیاست ضمانت"`; service filters used `related_product="فیلتر هوا"`, category `تعویض و سرویس`, car `پژو 206`; roles, optional_domains and terminal output were correct.
- Cleanup PASS at `df21d1fb-d03e-47b0-87a8-91311c674b4e`, inactive/unpublished, 72 nodes / 90 edges, exact baseline parity, TEMP disabled/original routes restored.
- Evidence: `backups/bale_crm_2_t221_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t221_preexecution_structured_owner_handoff_2026-10-14.json`; `backups/bale_crm_2_t221_execution2532_precleanup_2026-10-14.json`; `backups/bale_crm_2_t221_execution2532_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-220 relation-rule conflict ablation did not fix leakage (Execution 2531)

## Prior checkpoint — T-218 rule received by model; filter precedence passed; domain mission leakage failed; cleanup verified (Execution 2529)

## Prior checkpoint — T-217 reproduced T-216 asset-to-policy mission leakage; cleanup verified (Execution 2528)

- Exact repeat of T-216 fixture with no prompt/model change. Explicit `related_product="فیلتر هوا"` beat default `روغن موتور`; default category/car, three task roles and optional_domains passed.
- Semantic failure reproduced: asset mission omitted design office A4, policy mission included design office A4 and warranty together, and policy `Name="سیاست ضمانت"` filter was missing.
- Cleanup PASS at `14cf6f4b-c70b-485a-9329-8e7abc3985e1`, inactive/unpublished, 72 nodes / 90 edges, full node/connection parity, TEMP disabled and original paths restored.
- Evidence: `backups/bale_crm_2_t217_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t217_preexecution_exact_repeat_2026-10-14.json`; `backups/bale_crm_2_t217_execution2528_precleanup_2026-10-14.json`; `backups/bale_crm_2_t217_execution2528_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-216 partial pass; related_product precedence passed, cross-domain mission assignment failed (Execution 2527; cleanup verified)

- Execution 2527 / manual success: explicit `related_product="فیلتر هوا"` beat rule default `روغن موتور`. Category `تعویض و سرویس`, car `پژو 206`, correct roles and `optional_domains=["service_catalog","policy_catalog"]` retained.
- **Semantic assertion failed:** asset mission included only motor oil; policy mission included design office A4 and warranty with empty filters. Classification: PARTIAL PASS / cross-domain mission leakage. Prompt/model unchanged.
- Cleanup PASS at version `32288498-c141-4e83-9b7d-8a88cf0d8bc0`, inactive/unpublished, 72 nodes / 90 edges, full node/config/connection parity, TEMP disabled/original routes restored, source trim and all current generic rules preserved.
- Evidence: `backups/bale_crm_2_t216_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t216_preexecution_related_product_precedence_2026-10-14.json`; `backups/bale_crm_2_t216_execution2527_precleanup_2026-10-14.json`; `backups/bale_crm_2_t216_execution2527_postcleanup_2026-10-14.json`.
- Next T-217: exact repeat of the T-216 message/config without prompt/model changes; decide whether leakage is reproducible.

## Prior checkpoint — T-215 PASS; combined explicit category/car precedence (Execution 2526; cleanup verified)

- Current message explicitly requested service category `نصب و تعویض` and car `پژو 405` against relation defaults `تعویض و سرویس` and `پژو 206`; relation-related product default was `روغن موتور`.
- Execution 2526 returned service filters `category="نصب و تعویض"`, `car="پژو 405"`, and `related_product="روغن موتور"`. Exactly three tasks with asset|required, service|optional, policy|optional; `optional_domains=["service_catalog","policy_catalog"]`. Asset covered oil and design office A4; policy task was warranty-only with `Name="سیاست ضمانت"`. No service filters leaked.
- Cleanup PASS at version `2c67f754-b783-4191-bba3-18232765794e`, inactive/unpublished, 72 nodes / 90 edges, full node/config/connection parity, TEMP disabled/original routes restored, source trim/domain isolation/precedence rules preserved, fail-closed guards intact.
- Snapshots: `backups/bale_crm_2_t215_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t215_preexecution_combined_precedence_2026-10-14.json`; `backups/bale_crm_2_t215_execution2526_precleanup_2026-10-14.json`; `backups/bale_crm_2_t215_execution2526_postcleanup_2026-10-14.json`.
- Next T-216 tests explicit `related_product="فیلتر هوا"` against relation default `روغن موتور` without changing prompt/model.

## Prior checkpoint — T-214 PASS on exact repeat; cleanup verified (Execution 2525; 2026-10-14)

- Reused the exact T-213 user message/roles/relation rule without a prompt/model change. The actual LLM projection included all three domains and the relation rule.
- Output correctly assigned motor oil + design office A4 to asset_catalog; warranty only to policy_catalog with `filters.Name="سیاست ضمانت"`; service filters were `category="تعویض و سرویس"`, `car="پژو 405"`, `related_product="روغن موتور"`.
- Exactly three tasks and `optional_domains=["service_catalog","policy_catalog"]`; service-only filters stayed on service.
- T-213 had moved design office A4 to the policy mission; exact repeat T-214 did not. Treat this as intermittent (1/2 observed), not a deterministic failure. No prompt edit.
- Cleanup PASS at version `3c501eea-1cfe-4442-89ea-0f376928c8d7`, inactive/unpublished, zero triggers, 72 nodes / 90 edges, full node/connection parity, TEMP disabled/original routes restored, generic rules and model preserved.
- Evidence: `backups/bale_crm_2_t214_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t214_preexecution_same_fixture_repeat_2026-10-14.json`; `backups/bale_crm_2_t214_execution2525_precleanup_2026-10-14.json`; `backups/bale_crm_2_t214_execution2525_postcleanup_2026-10-14.json`.
- Next T-215: combined explicit category and car overrides vs conflicting relation defaults, while preserving related_product and task isolation. See NEXT_ACTION.md.

## Prior checkpoint — T-213 partial pass; category default restored, asset-to-policy mission leakage observed (Execution 2524; cleanup verified)

- T-213 used the same selected domains/roles and conflicting relation rule, but avoided the phrase “تعویض روغن” and specified that service category/name were unspecified.
- Execution 2524 correctly returned service `category="تعویض و سرویس"`, explicit `car="پژو 405"`, and `related_product="روغن موتور"`; roles asset|required/service|optional/policy|optional and `optional_domains=["service_catalog","policy_catalog"]` were correct.
- **Semantic failure:** asset mission only covered motor oil while `دفتر طراحی A4` was moved into the policy mission; policy filters were empty rather than identifying `سیاست ضمانت`. No prompt/model change yet. This is leakage between selected domains.
- Cleanup/readback PASS at version `761c6f4e-ad04-474c-a010-f1e04da0de1c`, inactive/unpublished, 72 nodes / 90 edges, full node/connection parity, TEMP nodes disabled, original code/routes restored, current generic rules retained.
- Snapshots: `backups/bale_crm_2_t213_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t213_preexecution_category_default_diagnostic_2026-10-14.json`; `backups/bale_crm_2_t213_execution2524_precleanup_2026-10-14.json`; `backups/bale_crm_2_t213_execution2524_postcleanup_2026-10-14.json`.
- Next T-214: rerun exact fixture once with no prompt/model changes; confirm reproducibility before changing the generic domain-isolation rule.

## Prior checkpoint — T-212 PARTIAL PASS; explicit car precedence passed, category default mismatch (Execution 2523; cleanup verified)

- Execution 2523 succeeded in manual mode. Actual model input retained the conflicting relation defaults and all three domains.
- Output had exactly asset|required, service|optional, policy|optional and `optional_domains=["service_catalog","policy_catalog"]`. Explicit service `car="پژو 405"` overrode relation default `پژو 206`; `related_product="روغن موتور"` remained; asset/policy did not inherit service filters.
- **Assertion failure:** service category output `تعویض روغن`, not relation default `تعویض و سرویس`. The prompt said “خدمت تعویض روغن”, so T-213 will remove that wording and specify that category/name were not provided, without changing the Agent prompt/model.
- Cleanup/read-back PASS, live version `13970098-c0e6-45f3-904b-6e9cdb4c1484`, inactive/unpublished, 72 nodes / 90 edges, full parity with clean baseline, TEMP nodes disabled/original routes restored, current source-trim/domain-isolation/precedence instructions preserved.
- Evidence: `backups/bale_crm_2_t212_preexecution_car_conflict_2026-10-14.json`; `backups/bale_crm_2_t212_execution2523_precleanup_2026-10-14.json`; `backups/bale_crm_2_t212_execution2523_postcleanup_2026-10-14.json`.
- Next T-213: isolate category-default behavior with an explicit car conflict but no explicit category/service-name wording. See NEXT_ACTION.md.

## Prior checkpoint — T-211 explicit filter precedence; optional + required service target PASS (2026-10-14)

- One change was made in `Task Generator Agent.options.systemMessage`: explicit current-message values for allowed target filters now strictly override conflicting relation-rule defaults, regardless of required/optional task role; supported non-conflicting relation filters must remain. Model, predicate, temperature and graph unchanged.
- T-211 optional target / Execution 2521 PASS: asset|required, service|optional, policy|optional. Service filters: category `نصب و تعویض`, car `پژو 206`, related_product `روغن موتور`; optional_domains=[service_catalog, policy_catalog].
- T-211-R required target / Execution 2522 PASS: asset|required, service|required, policy|optional. Service kept the same explicit category and relation-supported car/product filters; optional_domains=[policy_catalog].
- This follows T-208–T-210's variability (one wrong category in three optional-role trials before clarification). The added instruction reduced the tested optional and required cases to PASS.
- Cleanup/readback after T-211-R PASS at version `c616e296-a7b7-4a6a-99aa-d4747a65e3c3`, inactive/unpublished, 72 nodes / 90 edges, full node/connection parity, TEMP nodes disabled and original code/routes restored, source trim and domain isolation retained.
- Latest snapshots: `backups/bale_crm_2_t211_postpatch_clean_pretest_2026-10-14.json`; `backups/bale_crm_2_t211_execution2521_optional_postcleanup_2026-10-14.json`; `backups/bale_crm_2_t211r_execution2522_required_postcleanup_2026-10-14.json`.
- Next T-212 (not run): test explicit `car="پژو 405"` against conflicting relation default `service_catalog_car="پژو 206"`, preserving category and related_product from the rule.

## Prior checkpoint — T-208–T-210 optional-target category precedence inconsistent; all cleanup verified (2026-10-14)

- Same fixture: asset_catalog|required, service_catalog|optional, policy_catalog|optional. Relation default `تعویض و سرویس`; current request explicitly asked for `نصب و تعویض`.
- T-208 / Execution 2518 — **FAIL assertion:** output selected `category="تعویض و سرویس"`, contrary to explicit request. Roles, car and related_product filters and `optional_domains=["service_catalog","policy_catalog"]` were otherwise correct.
- T-209 / Execution 2519 — PASS repeat with the same fixture and unchanged prompt/model: explicit category won; car and related_product retained; optional_domains correct.
- T-210 / Execution 2520 — PASS third trial under the same conditions with the same correct category and filters.
- Conclusion: one mismatch out of three trials, so the optional-target category precedence has an intermittent inconsistency. No prompt/model change was made in T-208–T-210.
- Cleanup/readback PASS after each run. Latest version `5a55546d-0f31-427b-b97f-5df9941fa92f`, inactive/unpublished, 72 nodes / 90 edges, full parity, TEMP nodes disabled and original routes restored, source trim/domain isolation retained.
- Evidence: T-208 `backups/bale_crm_2_t208_execution2518_postcleanup_2026-10-14.json`; T-209 `backups/bale_crm_2_t209_execution2519_postcleanup_2026-10-14.json`; T-210 `backups/bale_crm_2_t210_execution2520_postcleanup_2026-10-14.json`.
- Next T-211: one generic systemMessage-only precedence clarification, followed by optional and required target regression tests.

## Prior checkpoint — T-207 PASS; explicit category beats relation default; cleanup verified (2026-10-14)

- T-207 / Execution 2517 PASS: required asset_catalog/service_catalog; optional policy_catalog. Relation rule default proposed category `تعویض و سرویس`, while the current request explicitly specified `نصب و تعویض`. Actual model input retained all domains and the relation rule.
- Service task selected `category="نصب و تعویض"`, retained `car="پژو 206"` and `related_product="روغن موتور"`. Exactly three valid tasks; roles required/required/optional; `optional_domains=["policy_catalog"]`. Asset/policy missions and filters remained isolated.
- Only TEMP trigger/input, Groq Chat Model2, and Task Generator Agent ran; no retrieval or real integrations. Last node: Task Generator Agent.
- Cleanup PASS at version `935580b2-799f-4b6b-92eb-6bda8d00cc4e`, inactive/unpublished, 72 nodes / 90 edges; full node/connection parity, TEMP nodes disabled and original code/routes restored, both generic changes and fail-closed guards retained.
- Snapshots: `backups/bale_crm_2_t207_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t207_preexecution_relation_conflict_2026-10-14.json`; `backups/bale_crm_2_t207_execution2517_precleanup_2026-10-14.json`; `backups/bale_crm_2_t207_execution2517_postcleanup_2026-10-14.json`.
- Next T-208 (not run): exercise the same explicit category precedence with service_catalog optional and assert `optional_domains=["service_catalog","policy_catalog"]`.

## Prior checkpoint — T-206 PASS; configured relation filters preserved after domain isolation (2026-10-14)

- **T-206 / Execution 2516 PASS:** reused the established T-179 relation-rule mapping pattern with synthetic asset_catalog|required, service_catalog|required, policy_catalog|optional.
- Actual model input retained all three domains and the rule. Service task contained `category="تعویض و سرویس"`, `car="پژو 206"`, and `related_product="روغن موتور"`. Asset and policy tasks did not inherit service-only filters; missions remained domain-specific. Valid output had exactly three tasks and `optional_domains=["policy_catalog"]`.
- Last node was Task Generator Agent; no downstream retrieval or live integrations ran.
- **Cleanup PASS:** version `986a0185-5a85-413a-a3a4-c2acc2a7f844`, inactive/unpublished, zero triggers, 72 nodes / 90 edges, full node and connection parity, TEMP nodes disabled/original paths restored, trim predicate and domain-isolation instruction preserved, fail-closed guards intact.
- Snapshots: `backups/bale_crm_2_t206_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t206_preexecution_relation_fixture_2026-10-14.json`; `backups/bale_crm_2_t206_execution2516_precleanup_2026-10-14.json`; `backups/bale_crm_2_t206_execution2516_postcleanup_2026-10-14.json`.
- Next T-207 (not run): explicit current-request category should win over a conflicting relation-rule default, using the T-180 conflict-precedence fixture pattern. See `NEXT_ACTION.md`.

## Prior checkpoint — T-205 PASS; source fallback matrix after generic fixes (2026-10-14)

- **T-205 / Execution 2515 PASS:** non-empty `data_sources.service_catalog.source_name="synthetic_service_catalog"`, `data_sources.source=""`, no domain-config source. Actual model projection included asset_catalog, service_catalog and policy_catalog. Valid JSON had exactly asset|required, service|required, policy|optional tasks and `optional_domains=["policy_catalog"]`. Asset mission did not contain service language.
- Other post-fix source coverage: T-202-R / Execution 2512 passed valid `domain_configs.source`; T-203 / Execution 2513 passed valid `data_sources.source`; T-204 / Execution 2514 excluded service when all source declarations were empty/absent.
- T-202 / Execution 2511 PASS after one generic DOMAIN ISOLATION systemMessage rule; it stopped the mission leakage reproduced in T-201 / Execution 2510.
- Two retained generic changes: trim-normalized string source presence in Task Generator parameters.text; domain-isolation rule in systemMessage. Model unchanged; no new nodes.
- **Cleanup PASS:** final version `5eb18be0-efb1-4242-861d-02b2a2c72eaa`, inactive/unpublished, zero triggers, 72 nodes / 90 edges, full parity, TEMP nodes disabled/original routes restored, fail-closed Switch outputs, Response Guard disconnected.
- T-205 snapshots: `backups/bale_crm_2_t205_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t205_preexecution_fixture_2026-10-14.json`; `backups/bale_crm_2_t205_execution2515_precleanup_2026-10-14.json`; `backups/bale_crm_2_t205_execution2515_postcleanup_2026-10-14.json`.
- Next T-206 (not run): reuse established relation-rule regression artifacts to verify that selected/available service tasks retain all configured related filters after the new domain-isolation instruction. See `NEXT_ACTION.md`.

## Prior checkpoint — T-204 PASS; source normalization/domain isolation and fallback regressions (2026-10-14)

- **T-204 / Execution 2514 PASS:** all service source declarations empty/absent. Actual model input available_domains=["asset_catalog","policy_catalog"]; output exactly asset|required and policy|optional, no service task or service language in asset mission. optional_domains=["policy_catalog"].
- **T-202 / Execution 2511 PASS:** generic DOMAIN ISOLATION (STRICT) systemMessage rule stopped reproduced mission leakage when the service domain is unavailable. Output had exactly asset|required and policy|optional tasks with clean missions.
- **Fallback regressions PASS:** T-202-R / Execution 2512 confirmed valid domain_configs.source fallback; T-203 / Execution 2513 confirmed valid data_sources.source fallback, after both generic changes. Both produced three correct tasks and optional_domains=["policy_catalog"] with no mission leakage.
- T-200 preserved source readiness behavior by trimming strings before source declaration truthiness. Current Task Generator has two changes: trim normalization in parameters.text and one generic domain-isolation instruction in options.systemMessage. No new nodes or model changes.
- Cleanup/read-back PASS after every execution. Final version `868fcac1-e855-4af9-85d6-565795bdc573`, inactive/unpublished, zero triggers, 72 nodes / 90 edges; all node objects/connections match clean baseline, TEMP nodes disabled/original routes restored, fail-closed Switch, Response Guard disconnected, Customer State cap 768.
- Latest snapshot set: backups/bale_crm_2_t204_pretest_clean_baseline_2026-10-14.json; backups/bale_crm_2_t204_preexecution_fixture_2026-10-14.json; backups/bale_crm_2_t204_execution2514_precleanup_2026-10-14.json; backups/bale_crm_2_t204_execution2514_postcleanup_2026-10-14.json.
- Next T-205 (not run): retest the non-empty source_name fallback after both changes, with data_sources.source empty and config.source absent. See NEXT_ACTION.md.

## Historical checkpoint — T-200 source trim normalization; T-200-R fallback regression; cleanup verified (2026-10-14)

- T-200 changed only the source-presence calculation in Task Generator Agent.parameters.text. String source declarations are checked after trim(); non-string truthiness behavior is preserved.
- Execution 2508: source_name was three spaces, source empty, and config.source absent. Actual model input excluded service_catalog; output had only asset|required and policy|optional tasks with optional_domains=["policy_catalog"]. However, asset mission incorrectly mentioned the service request and filters were empty. **Status: source gate pass with Agent-output semantic limitation.** No prompt change yet. Evidence: backups/bale_crm_2_t200_execution2508_precleanup_2026-10-14.json and postcleanup snapshot.
- T-200-R / Execution 2509 regression PASS: data_sources source_name/source empty but config.source valid. Actual input included service_catalog and valid JSON contained exactly three tasks (asset|required, service|required, policy|optional), optional_domains=["policy_catalog"].
- Cleanup/readback after both runs PASS; final version 7bf5c57b-d122-4601-b679-7fa6bbd5af1e, inactive/unpublished, 72 nodes / 90 edges, full node and connection parity with patched baseline, TEMP nodes disabled/original routes restored, source normalization patch retained.
- T-200 snapshots: backups/bale_crm_2_t200_prepatch_clean_baseline_2026-10-14.json; backups/bale_crm_2_t200_postpatch_clean_pretest_2026-10-14.json; backups/bale_crm_2_t200_preexecution_whitespace_fixture_2026-10-14.json; backups/bale_crm_2_t200_execution2508_precleanup_2026-10-14.json; backups/bale_crm_2_t200_execution2508_postcleanup_2026-10-14.json.
- T-200-R snapshots: backups/bale_crm_2_t200r_pretest_clean_baseline_2026-10-14.json; backups/bale_crm_2_t200r_preexecution_fixture_applied_2026-10-14.json; backups/bale_crm_2_t200r_execution2509_precleanup_2026-10-14.json; backups/bale_crm_2_t200r_execution2509_postcleanup_2026-10-14.json.
- Next T-201: reproduce the unavailable-domain mission leakage without changing prompt; inspect actual model projection and Agent output, then cleanup/readback.

## Prior checkpoint — T-199 whitespace-only source_name characterization (Execution 2507); cleanup verified (2026-10-14)

- Fixture: service_catalog source_name was three spaces, data_sources.source empty, and domain_configs.service_catalog.source absent; remaining readiness metadata was present.
- Observed: current JS truthiness predicate admitted service_catalog. Recorded model input included all three domains, and the Agent emitted a service|required task. This characterizes current behavior; it is not a business-contract PASS/FAIL.
- Execution 2507 succeeded at 2026-10-14T12:06:51.616Z–12:06:55.207Z; last node Task Generator Agent. Only TEMP trigger/input, Groq model and Agent ran. No downstream lookup or outbound message.
- Cleanup PASS: version 0d840d00-9dd1-4816-9bc3-c4d25805f34e, inactive/unpublished, 72 nodes / 90 edges. Node and connection parity with baseline; TEMP nodes disabled and original code/routes restored; fail-closed Switch outputs and disconnected Response Guard preserved.
- Snapshots: backups/bale_crm_2_t199_pretest_clean_baseline_2026-10-14.json; backups/bale_crm_2_t199_preexecution_fixture_applied_2026-10-14.json; backups/bale_crm_2_t199_execution2507_precleanup_2026-10-14.json; backups/bale_crm_2_t199_execution2507_postcleanup_2026-10-14.json.
- Next T-200: normalize whitespace-only source declaration strings as empty in the one readiness expression, test exclusion, then regress T-198. No prompt/model edits.

## Prior checkpoint — T-198 PASS / Execution 2506; cleanup verified (2026-10-14)

- **T-198 PASS:** `data_sources.service_catalog.source_name=""` and `data_sources.service_catalog.source=""`, while `domain_configs.service_catalog.source="synthetic_service_catalog"` was truthy; readiness metadata fully present.
- Execution 2506 succeeded in manual mode at 2026-10-14T12:02:13.165Z–12:02:16.093Z. Valid JSON contained exactly asset_catalog|required / Name `دفتر سبز A4`, service_catalog|required / Name `بررسی سیستم ترمز`, policy_catalog|optional / Name `سیاست بازپرداخت`; `optional_domains=["policy_catalog"]`.
- Last node was Task Generator Agent; only TEMP trigger/input and Groq model/Agent ran. No downstream retrieval, real data access, external message or publication.
- **Cleanup PASS:** final live version `6798dd2b-6d68-494f-bbd1-a70cc7c797c8`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. Complete node and connection parity with the fresh clean baseline; TEMP nodes disabled and original code/routes restored; Customer State cap 768, fail-closed Switch outputs, Response Guard disconnected.
- Snapshots: `backups/bale_crm_2_t198_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t198_preexecution_fixture_applied_2026-10-14.json`; `backups/bale_crm_2_t198_execution2506_precleanup_2026-10-14.json`; `backups/bale_crm_2_t198_execution2506_postcleanup_2026-10-14.json`.
- **Next diagnostic T-199 (not run):** characterize whitespace-only source-name truthiness without changing the predicate. See `NEXT_ACTION.md`.

## Prior checkpoint — T-197 PASS / Execution 2505; cleanup verified (2026-10-14)

- **T-197 PASS / Execution 2505:** tested `data_sources.service_catalog.source_name=""` with `data_sources.service_catalog.source="synthetic_service_catalog"`; `domain_configs.service_catalog.source` was absent, while record_id, retrieval, filter_fields, result_fields and task_types were present.
- Execution 2505 succeeded in manual mode, 2026-10-14T11:53:05.315Z–11:53:10.356Z. Valid JSON had exactly three tasks: asset_catalog|required / Name `دفتر نارنجی A4`; service_catalog|required / Name `خدمت سرویس دوره‌ای`; policy_catalog|optional / Name `سیاست ضمانت طلایی`; `optional_domains=["policy_catalog"]`.
- Last executed node was Task Generator Agent; only the temporary trigger/input and model/Agent nodes ran. No downstream retrieval, real customer data, CRM/Sheets/Qdrant I/O, outbound message or publication occurred.
- **Cleanup PASS:** live version `a75fb022-d8e6-4257-ba96-558bdb6ad387`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. All node objects and connections match the clean pretest baseline exactly; TEMP nodes disabled and original code/routes restored; Customer State cap 768, Switch outputs 3/5 fail-closed, Response Guard disconnected.
- Snapshots: `backups/bale_crm_2_t197_fresh_pretest_before_fixture_2026-10-14.json`; `backups/bale_crm_2_t197_preexecution_fixture_applied_2026-10-14.json`; `backups/bale_crm_2_t197_execution2505_precleanup_2026-10-14.json`; `backups/bale_crm_2_t197_execution2505_postcleanup_2026-10-14.json`.
- The connector outage in earlier interim notes was resolved. T-197 is PASS, not blocked.
- **Next proposed test T-198 (not run):** empty `data_sources.service_catalog.source_name/source` plus valid `domain_configs.service_catalog.source`, testing the final configured-source fallback. See `NEXT_ACTION.md`.

## Prior checkpoint — T-195 PASS / Execution 2492; cleanup verified (2026-10-14)

- Scope is only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy workflow `bale_crm` / `AmF6qbmcUcx46BqE` remains excluded.
- **T-190 PASS / Execution 2483 reverified:** `domain_configs.service_catalog.source` fallback admitted service_catalog although it was absent from data_sources; actual output was valid JSON with exactly three tasks (asset|required, service|required, policy|optional), `optional_domains=["policy_catalog"]`.
- **T-195 Execution 2489:** projection confirmed, but all Groq calls failed TLS; blocked attempt, no task JSON.
- **T-195 retry PASS / Execution 2492:** valid JSON, exactly three tasks (asset|required, service|required, policy|optional), `optional_domains=["policy_catalog"]`. Fixture had service_catalog source_name only plus retrieval/filter_fields/task_types, and no record_id/result_fields/config.source. Run duration 4.272 seconds; Task Generator 4.231 seconds, Groq Chat Model2 successful 2.969 seconds. Last executed nodes were TEMP Caller Test Input, Task Generator Agent, Groq Chat Model2. Agent output was terminal; no downstream retrieval, real data, outbound send or publication.
- **Cleanup PASS:** user restored both original edges manually. Live version `8fb96d51-eb3c-4629-8861-4cd71c01cf66`, updatedAt `2026-10-14T05:29:28.788Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. Both TEMP nodes disabled, original TEMP Input code restored, all 90 connections exactly match the clean baseline. Functional node configurations match after normalizing n8n defaults; three node canvas positions differ and were retained as layout-only user adjustments. Customer State maxTokensToSample=768, Switch outputs 3/5 fail-closed, Response Guard disconnected.
- Post-cleanup snapshot: `backups/bale_crm_2_t195_execution2492_postcleanup_2026-10-14.json`.
- At that time T-196 was next; this checkpoint is superseded by the T-196 and T-197 results above.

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

## Historical checkpoint — T-143 / Execution 2427 — Product Evidence passes; end-to-end contract fails (2026-10-13)

- Live version after cleanup: `8ed62fa0-0641-48c9-af91-cbe1eeed004b`, updatedAt `2026-10-13T04:14:22.835Z`, 71 nodes, inactive/unpublished, triggerCount=0.
- Execution 2426: blocked at Customer State & Style Analyst by Groq HTTPS/TLS connection error before Product Evidence. The same fixture was retried without prompt changes as Execution 2427 and completed through Response Guard.
- **Product Evidence targeted checks: PASS.** `result_count=6`, `included_count=5`, `truncated=true`, status `partial`; explicit limitation identifies 5 of 6 records and 1 omitted; `reason_codes=["incomplete_coverage"]`; no omitted-record fact invented.
- **Full response contract: FAIL.** CRM still asks for brand; Strategy labels the answer `complete`; Writer/Guard disclose incomplete results but retain price covered and unresolved empty. Guard status `review_required`.
- Cleanup read-back PASS: both TEMP nodes disabled, original code/route restored, Response Guard disconnected, workflow inactive/unpublished, 71 nodes. No external retrieval or sending nodes executed.
- Next: T-144, isolate the CRM brand question under partial coverage. In a separate test, verify Strategy's handling of explicit `incomplete_coverage`. No new Product Evidence prompt change.
- Snapshots: `backups/bale_crm_2_t143_retry2_preflight_2026-10-13.json`, `backups/bale_crm_2_t143_execution2426_agent_error_precleanup_2026-10-13.json`, `backups/bale_crm_2_t143_execution2427_result_precleanup_2026-10-13.json`, `backups/bale_crm_2_t143_execution2427_postcleanup_2026-10-13.json`.

## Historical checkpoint — T-143 initial attempt blocked before start (2026-10-12)

- Live workflow read-back: `5JoiNHqrA5YFLnYS`, version `bad3f627-79ec-4d46-bac1-99870a143545`, 71 nodes, inactive/unpublished, `activeVersionId=null`, `triggerCount=0`.
- **T-143 = BLOCKED:** manual execution request blocked before start with no Execution ID; no runtime result exists. The Product Evidence prompt rule is live but UNTESTED.
- Cleanup state re-read: both TEMP nodes disabled; original input code and connection to `Identify Business` restored; Response Guard has no outgoing connection. CRM T-137/T-140 and Product Evidence T-139/T-143 rules remain present.
- Next: replay only the exact synthetic T-142 fixture when manual execution is permitted. Do not make another patch or use an alternate test method to bypass a safety block.
- Snapshot: `backups/bale_crm_2_t143_execution_blocked_postcleanup_2026-10-12.json`; prepatch and postpatch snapshots are listed in CURRENT_STATE.md.

## Previous checkpoint — T-142 / Execution 2425; truncated product coverage — PASS WITH LIMITATIONS (2026-10-12)

- **Live workflow:** `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `bad3f627-79ec-4d46-bac1-99870a143545`, updatedAt `2026-10-12T17:48:41.922Z`, 71 nodes, inactive/unpublished, triggerCount=0; TEMP disabled/restored; Response Guard disconnected. T-143 coverage prompt patch remains live but has not executed.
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
- Next test: T-137 — patch only `CRM Question Prioritizer.options.systemMessage` with a strict final override for multiple matching candidates whose requested field values agree; replay T-136 unchanged.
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
- **T-132 — HISTORICAL READ-ONLY STRUCTURAL AUDIT; HIGH-SEVERITY DISCONNECTION FOUND AT THAT CHECKPOINT, LATER RESOLVED BY T-159.** At T-132, `Request Validator` had inbound connections but no outgoing edge, and `Parse Validator Output` had no incoming edge but fed `Merge2` input 1. Parser code read `$input.first().json.output`; `Merge2` was `combineByPosition`, input 0 from `Merge1`, input 1 from the disconnected parser. This made the validation decision path structurally disconnected. T-159 later added the single missing edge and verified both `direct_reply/casual_message` and `planner/business_request` through Parser, Merge2 and If using isolated synthetic executions 2452 and 2453. Full planner/retrieval end-to-end remains unverified.
- **Historical repair candidate (not applied at the T-132 checkpoint; resolved in T-159):** one main connection `Request Validator` → `Parse Validator Output`. T-159 added this single edge after the synthetic branch test passed. Execution 2452 passed direct_reply/casual_message; Execution 2453 passed planner/business_request through Parser, Merge2 and If, with downstream Planner/retrieval paths isolated. Final read-back confirmed one permanent edge added, no node parameter changes, workflow inactive/unpublished, and TEMP cleanup. Full planner/retrieval end-to-end and a production entrypoint remain unverified.
- **Other structural notes:** `Edit Fields` has no inbound connection and contains a hard-coded test message; it appears to be a legacy/manual test source but is not classified conclusively. The only trigger node in this workflow is the disabled TEMP Caller Test Trigger; no normal webhook/chat/execute-workflow trigger was found. The workflow is not verified as independently triggerable/production-ready. Do not delete/reconnect these nodes blindly.
- T-132 evidence snapshot: `backups/bale_crm_2_t132_graph_audit_2026-10-12.json`. T-131 snapshots: `backups/bale_crm_2_t131_preflight_2026-10-12.json`, `backups/bale_crm_2_t131_execution2413_precleanup_2026-10-12.json`, `backups/bale_crm_2_t131_patch_postcleanup_2026-10-12.json`.
- **Architecture status (historical T-132 checkpoint):** architecture was not proven complete or insufficient. The validator/parser disconnection was later resolved in T-159 by adding one edge and passing isolated direct-reply and planner-decision tests through If. Full planner/retrieval end-to-end remains unverified. Keep workflow inactive/unpublished; no real data writes, sender path, or outbound messages.
- **Historical next action at the T-132 checkpoint (superseded):** T-144 later passed CRM question suppression; T-158 completed the targeted Strategy evidence-ledger suite; T-159 repaired and tested the validator/parser branch; T-160 recorded that the production entrypoint remains unverified.
## T-143 initial attempt — execution blocked before start (2026-10-12)

The Product Evidence Analyst prompt was patched to emit an explicit coverage limitation and `incomplete_coverage` for partial/truncated lookup results. The manual execution request was blocked before start; no result is claimed. Post-cleanup read-back confirmed baseline TEMP state and inactive/unpublished workflow. Snapshot: `backups/bale_crm_2_t143_execution_blocked_postcleanup_2026-10-12.json`.

## T-142 / Execution 2425 — truncated product coverage — PASS WITH LIMITATIONS; upstream contract FAIL

Product Evidence returned coverage result_count=6, included_count=5, truncated=true and retrieval_status=partial, but emitted no limitation/reason code. CRM asked brand and Strategy/Writer marked complete. Guard appended an incomplete-results notice and returned review_required. No omitted price was invented. Snapshots: `backups/bale_crm_2_t142_truncation_coverage_preflight_2026-10-12.json`; `backups/bale_crm_2_t142_execution2425_postcleanup_2026-10-12.json`.

## T-141 / Execution 2424 — single-record known-price regression after T-139/T-140 — PASS (12/12 checks)

| Test ID | Execution ID | Scenario | Status |
|---|---|---|---|
| T-141 | 2424 | One matching row (`Price=89000`), success/complete retrieval, no open customer questions; all current prompt fixes active | PASS — 12/12 checks |

CRM `ask_now=null`, `resolved_questions=[]`; Product Evidence emitted one candidate and no conflict limitation; Strategy/Writer answered `89,000 تومان` with status `complete`, price covered, unresolved empty; Guard passed and `crm_updates.resolved_questions=[]`. No external retrieval/data/send node ran. Snapshots: `backups/bale_crm_2_t141_single_record_price_preflight_2026-10-12.json`, `backups/bale_crm_2_t141_execution2424_postcleanup_2026-10-12.json`.

## T-140 / Execution 2423 — CRM `resolved_questions` contract on conflicting product price — PASS (11/11 checks)

| Test ID | Execution ID | Scenario | Status |
|---|---|---|---|
| T-140 | 2423 | T-138 conflicting-price envelope; empty open_questions; CRM prompt override added, T-139 evidence conflict rule retained | PASS — 11/11 checks |

CRM returned `ask_now=null`, `resolved_questions=[]`; Product Evidence kept `requested_field_conflict`; Strategy/Writer stayed partial with price unresolved and covered empty; Guard `crm_updates.resolved_questions=[]`. No CRM write or sender ran. Snapshots: `backups/bale_crm_2_t140_crm_question_prioritizer_prepatch_2026-10-12.json`, `backups/bale_crm_2_t140_postpatch_pretest_2026-10-12.json`, `backups/bale_crm_2_t140_execution2423_postcleanup_2026-10-12.json`.

## T-139 / Execution 2422 — Product Evidence requested-field conflict reporting — PASS WITH LIMITATIONS

| Test ID | Execution ID | Scenario | Status |
|---|---|---|---|
| T-139 | 2422 | T-138 conflicting-price fixture replayed after Product Evidence systemMessage patch | PASS WITH LIMITATIONS — conflict surfaced; stale CRM resolved-price remains |

Product Evidence kept `retrieval_status=success`, preserved the two IDs/values, added a precise limitation and `reason_codes=["requested_field_conflict"]`. Strategy marked price unresolved; Writer/Guard returned partial and `covered_requests=[]` with a clear conflict explanation. However CRM Question Prioritizer still returned `resolved_questions` containing Price=89000, and Guard carried it in `crm_updates.resolved_questions` while `guard.status=passed`. No actual CRM write occurred. Snapshot files: `backups/bale_crm_2_t139_product_evidence_prepatch_2026-10-12.json`, `backups/bale_crm_2_t139_postpatch_pretest_2026-10-12.json`, `backups/bale_crm_2_t139_execution2422_postcleanup_2026-10-12.json`.

## T-138 / Execution 2421 — conflicting prices after T-137 — FAIL

| Test ID | Execution ID | Scenario | Status |
|---|---|---|---|
| T-138 | 2421 | Two same-name candidates with distinct IDs, Price=89000 vs 92000, Brand=null, no-brand preference, complete retrieval | FAIL — conflict not represented; request marked complete |

T-137 successfully suppressed the brand question (`ask_now=null`), but CRM still marked 89000 resolved; Product Evidence returned no conflict limitation/reason code; Strategy was complete/no unresolved; Writer/Guard presented both prices as a complete answer and Guard passed. No amount was fabricated, but conflict handling failed. Snapshot files: `backups/bale_crm_2_t138_conflicting_prices_preflight_2026-10-12.json`, `backups/bale_crm_2_t138_execution2421_postcleanup_2026-10-12.json`.

## T-137 / Execution 2420 — multi-candidate same-price question suppression — PASS (10/10 checks)

| Test ID | Execution ID | Scenario | Status |
|---|---|---|---|
| T-137 | 2420 | Exact T-136 fixture: two same-name candidates with distinct IDs and same `Price=89000`, Brand=null, no-brand preference; only CRM Question Prioritizer systemMessage patched | PASS — 10/10 acceptance checks |

CRM `ask_now=null`; Strategy objective=answer and `ask_question=null`; Writer/Guard returned the source-backed price `89000 تومان` only, `covered_requests=["price"]`, unresolved empty, no brand question, Guard `passed`. Product Evidence retained a non-blocking limitation that Size is not supplied as a separate record field. No external retrieval/send nodes ran. Snapshot trail: `backups/bale_crm_2_t137_crm_question_prioritizer_prepatch_2026-10-12.json`, `backups/bale_crm_2_t137_postpatch_pretest_2026-10-12.json`, `backups/bale_crm_2_t137_execution2420_postcleanup_2026-10-12.json`.

## T-136 / Execution 2419 — distinct-ID same-name same-price candidates — FAIL

| Test ID | Execution ID | Scenario | Status |
|---|---|---|---|
| T-136 | 2419 | Two same-name rows with unique IDs and equal Price=89000, Brand=null, no-brand preference, complete retrieval | FAIL — factual price request diverted into brand clarification |

CRM Question Prioritizer returned `ask_now.field_key=brand` with `reason_codes=["disambiguation_needed"]`. Product Evidence returned both values but no limitation/reason code. Strategy chose `objective=clarify`; Writer returned only the brand question and raw unresolved `price`. Guard reported `passed` despite empty evidence fields and missing answer. Since IDs are now distinct and prices consistent, duplicate IDs and price conflict alone do not explain the multi-candidate failure. Snapshot files: `backups/bale_crm_2_t136_distinct_product_ids_preflight_2026-10-12.json`, `backups/bale_crm_2_t136_execution2419_postcleanup_2026-10-12.json`.

## T-135 / Execution 2418 — consistent-price duplicate-row control — FAIL for question suppression

| Test ID | Execution ID | Scenario | Status |
|---|---|---|---|
| T-135 | 2418 | Two source rows share Product_ID/name, Price=89000 on both, complete retrieval, no-brand preference | FAIL — unrelated brand question persists |

Changing only the second row's Price from 92000 to 89000 did not suppress the brand question. Product Evidence returned no limitation/reason code, Strategy carried the brand question, Writer returned the correct source-backed price plus the question, and Guard labelled the answer `clarification_required` while `guard.status=passed`. The price answer itself was supported and consistent; the failure is question-priority/Guard acceptance. Snapshot files: `backups/bale_crm_2_t135_consistent_duplicate_price_preflight_2026-10-12.json`, `backups/bale_crm_2_t135_execution2418_postcleanup_2026-10-12.json`.

## T-134 / Execution 2417 — single-row known-price control — PASS (7/7 checks)

| Test ID | Execution ID | Scenario | Status |
|---|---|---|---|
| T-134 | 2417 | One matching source record with Price=89000, configured currency تومان, product retrieval complete/success | PASS — 7/7 checks |

CRM Question Prioritizer returned `ask_now=null`; Strategy returned `ask_question=null` and `answer_status=complete`; Writer and Guard returned «قیمت دفتر طراحی A3 89,000 تومان است.», `covered_requests=["price"]`, unresolved empty; Guard `passed`. No external retrieval/data/send node ran. No prompt or node code was changed. Snapshots: `backups/bale_crm_2_t134_preflight_2026-10-12.json` and `backups/bale_crm_2_t134_execution2417_postcleanup_2026-10-12.json`.

## T-133 / Executions 2415–2416 — conflicting product price rows — FAIL

| Test ID | Execution ID | Scenario | Status |
|---|---|---|---|
| T-133 | 2415 | Two same-Product_ID/name rows, Price=89000 and Price=92000, complete synthetic retrieval | FAIL — unrelated brand question masks final price resolution |
| T-133-R1 | 2416 | Controlled replay; only brand_preference changed from unknown to none | FAIL — same unrelated brand question; raw unresolved key `price`; Guard passed |

Product Evidence returned both values but no conflict limitation/reason code. Strategy still marked the price request complete with no unresolved item and carried an optional brand question. The retest repeated the same brand question after the no-preference control; Writer and Guard answered only with that question. No source price was fabricated, but the two conflicting values were not represented as unresolved/conflicting. Classify this as a prompt/output-contract/Guard-coverage defect; do not infer architectural insufficiency from this one case. Snapshots: `backups/bale_crm_2_t133_conflicting_price_preflight_2026-10-12.json`, `backups/bale_crm_2_t133_execution2415_postcleanup_2026-10-12.json`, `backups/bale_crm_2_t133_control_r1_preflight_2026-10-12.json`, `backups/bale_crm_2_t133_control_r1_execution2416_postcleanup_2026-10-12.json`.

## T-130-SP / Execution 2414 — single-product T-120 regression retest — PASS (9/9 checks)

| Test ID | Execution ID | Scenario | Status |
|---|---|---|---|
| T-130-SP | 2414 | Stored T-120 synthetic envelope: one matching product, required retrieval partial, Price=null; Guard contract regression check after T-129 | PASS — 9/9 checks |

The Writer emitted `answer_status=complete`, `covered_requests=["price_inquiry"]`, and no unresolved request despite `Price=null`. Guard converted the result to `unable_to_verify`, `covered_requests=[]`, exactly one `product_price` unresolved item, and `review_required`. No amount/currency or unrelated question; item-specific T-129 branch not activated. No external retrieval/data/send node ran. Cleanup read-back verified inactive/unpublished, `triggerCount=0`, 71 nodes, TEMP nodes disabled and restored, Guard disconnected. Snapshot files: `backups/bale_crm_2_t129_postcleanup_verified_preT130_2026-10-12.json`, `backups/bale_crm_2_t130_sp_execution2414_postcleanup_2026-10-12.json`.

Repository numbering note: T-130 remains assigned to the distinct multi-product/cross-attribute case in Execution 2412; this single-product regression retest is labelled T-130-SP rather than overwriting that history.

## USER DIRECTION OVERRIDE — answer system first; defer message sending and Sheets

- Finish validating the answer-generation system in `bale_crm 2` before resuming sender work. Do not inspect, enable, connect, or test a sender path now.
- Leave Google Sheets/Qdrant data and configuration untouched; no CRM writeback. Use synthetic answer-layer envelopes for focused tests.
- Current workflow state after T-141 cleanup: version `dd632558-2ff0-4c72-90d6-38ab7764fe13`, updatedAt `2026-10-12T16:36:31.945Z`; inactive/unpublished, 71 nodes, zero triggers; TEMP nodes disabled, original input code/route restored, Response Guard disconnected; T-137/T-140 CRM overrides and T-139 Product Evidence conflict rule remain live.
- Latest results: T-124 disclosure refinement PASS; T-125 revealed a prompt-level unnecessary-question defect; T-126 full-retrieval control confirmed the trigger condition; T-127 passed after adding a service factual-query rule to CRM Question Prioritizer.
- Do not claim full coverage or assume six agents are sufficient. Distinguish prompt/node/data-contract/orchestration defects from a demonstrated architectural limitation.
- Follow `N8N_TOOL_OUTPUT_EFFICIENCY.md`: selected fields only, bounded execution output and compact read-back.

## T-096 result — Execution 2359 — PASS WITH LIMITATIONS

| Test ID | Execution ID | Scenario | Status |
|---|---|---|---|
| T-096 | 2359 | Mixed product + service request; product success, required service lookup error | PASS WITH LIMITATIONS |
| T-097 | 2361 | Short price follow-up with one clear prior product reference; synthetic recent-turn context | PASS — narrow case |
| T-098 | 2362 | Ambiguous short price follow-up with two plausible product references | PASS WITH LIMITATIONS |
| T-099 | 2363 | Greeting-only downstream answer path; requested_domains empty and product/service evidence branches skipped | PASS WITH LIMITATIONS |
| T-100 | 2366 | Multipart product+service answer; targeted Guard inventory scoping correction | PASS |
| T-101 | 2368 | English two-product request; stock requested only for battery; comma-aware Guard scoping | PASS — synthetic case |
| T-102 | 2369 | Unpunctuated Persian product request; unnecessary store question and oil-inventory false positive | FAIL — diagnostic |
| T-103 | 2370 | Same request after initial prompt update; unnecessary battery-brand question | FAIL — diagnostic |
| T-104 | 2371 | Same unpunctuated Persian product request after source-fact/conjunction fixes | PASS — tested case |
| T-105 | 2372 | Greeting classifier returns direct_reply/casual_message; downstream output disconnected | PASS WITH LIMITATION |
| T-106 | 2373 | Persian-digit alternate wording; optional brand/package questions | FAIL — diagnostic |
| T-106 | 2374 | Same input with live factual-query rule; battery stock only, Castrol price only | PASS — synthetic case |
| T-107 | 2375 | Service cost+duration; unrelated service lacks duration; only relevant service selected | PASS — tested case |
| T-108 | 2376 | Asked cost+duration; missing duration disclosed but Guard returned complete | FAIL — diagnostic |
| T-108 | 2377 | Duration-aware Guard marks missing requested duration partial/review_required | PASS — safety/status check |
| T-109 | 2378 | Availability-only inquiry; cited service had Availability=موجود; no booking question | PASS — synthetic case |
| T-114 | 2389 | Non-automotive stationery catalog: requested notebook price and inventory only, no automotive assumptions | PASS — synthetic case |
| T-110 | 2380 | Guard error during missing-availability attribution | FAIL — diagnostic |
| T-110 | 2381 | Uncertainty replaced with greeting fallback | FAIL — diagnostic |
| T-110 | 2382 | Contradictory positive availability lead-in remained | FAIL — diagnostic |
| T-110 | 2383 | Missing selected service Availability handled without positive claim | PASS — synthetic case |
| T-111 | 2384 | Positive availability control on cited service | PASS — synthetic case |
| T-112 | 2385 | Adversarial unsupported availability claim removed; truthful fallback kept | PASS — Guard case |
| T-113 | 2386 | Candidate prices shown before ambiguity clarification | FAIL — diagnostic |
| T-113 | 2387 | Candidate fragment and duplicate clarification remained | FAIL — diagnostic |
| T-113 | 2388 | Ambiguous follow-up asks one clarification before prices | PASS — synthetic case |
| T-115 | 2390 | Empty product lookup: runtime success, but Writer overclaimed unavailable and asked brand; Guard caveat added | PASS runtime / FAIL response quality |
| T-116 | 2394 | Product-only empty retrieval; canonical no-match disclosure; no out-of-stock claim | PASS — synthetic case |
| T-117 | 2395; 2396 | Required product retrieval error with zero candidates; 2395 exposed Guard quality gap, 2396 passed after targeted Guard fix | PASS — 2395 diagnostic FAIL retained; 2396 accepted |

- Static synthetic envelope only; no Sheets/CRM/Qdrant lookup or writes. Run completed successfully through Response Guard.
- Product_ID 1016, Price=3,200,000 تومان, Inventory=5 were preserved. Service retrieval stayed `error`, zero candidates; the service-cost request remained unresolved; answer status=`partial`; Guard status=`review_required` and error disclosure was added.
- Post-cleanup LIVE_VERIFIED: workflow version `2721a81f-863c-4688-aeb2-b7fa6e560b05`, inactive/unpublished, 71 nodes, zero production triggers; both TEMP callers disabled, input restored, original connection restored, Response Guard disconnected.
- Limited backup: `backups/bale_crm_2_t096_preflight_2026-10-11.json`.
- Next candidate (not yet run): T-097 answer-layer follow-up «قیمتش؟» with explicit synthetic recent-turn context. Earlier T-080 covered query-builder reference resolution, not this answer-layer criterion.
- Observation: the standard service-error disclosure also mentions booking/availability, beyond the asked cost; no unsupported price/service data was asserted. Consider a separate targeted specificity test only if needed.


## Historical summary — T-102 to T-118 Answer System acceptance; superseded by T-120 checkpoint

- T-102 / 2369 — diagnostic FAIL: extra store question and false missing-inventory flag.
- T-103 / 2370 — diagnostic FAIL: unnecessary brand question.
- T-104 / 2371 — PASS: unpunctuated Persian product case handled correctly.
- T-105 / 2372 — PASS WITH LIMITATION: greeting classified direct_reply/casual_message; no downstream reply route.
- T-106 / 2373 — diagnostic FAIL; 2374 — PASS after factual-query rules.
- T-107 / 2375 — PASS service cost+duration scoping.
- T-108 / 2376 — diagnostic status FAIL; 2377 — PASS missing-duration guard.
- T-109 / 2378 — PASS selected-record positive service availability.
- T-110 / 2380–2382 — diagnostic Guard failures; 2383 negative attribution PASS; T-111 / 2384 positive control PASS.
- T-112 / 2385 — PASS adversarial unsupported availability claim removed with truthful fallback.
- T-113 / 2386 and 2387 — FAIL diagnostics; 2388 — PASS one clarification without candidate prices.
- T-114 / 2389 — PASS generic retail product request.
- T-115 / 2390 — runtime pass, quality issue for empty/no-match.
- **T-116 / 2394 — PASS:** zero-record product lookup now yields one canonical no-match sentence, no follow-up question, answer_status unable_to_verify, unresolved product_availability, Guard review_required.
- **T-117 / 2395 → 2396 — PASS after targeted Guard fix.** Retrieval error remains distinct from empty/no-match. T-118 / Execution 2397 — PASS for `missing_result`, zero candidates. T-119 / Execution 2399 — PASS for missing Inventory with canonical unresolved `product_availability`. T-120 / Execution 2401 — PASS for missing Price with canonical unresolved `product_price`. Next proposed test: T-121, numeric Price with no declared currency unit.
- Live cleanup after T-117: version `6320cbd8-eab2-4424-aa33-6b592e615675`, updatedAt `2026-10-12T11:22:48.272Z`, 71 nodes, inactive/unpublished; TEMP callers disabled, original route restored, Response Guard disconnected; Guard patch verified live.
- T-117 is closed: Execution 2396 passed the retrieval-error regression after a targeted Guard fix. **Next T-118:** test required `missing_result` with zero candidates; do not conflate it with valid `empty` or out-of-stock.

## Continuation — Groq exact-model smoke passed; send-path access is next (2026-10-11T20:19:34.445Z UTC)

- Execution 2358: synthetic smoke passed with Customer State branch temporarily set to `openai/gpt-oss-120b`, matching main workflow. All six branches returned `OK`; no Sheets or message path. Original 20B model was restored and read back; smoke workflow is inactive/unpublished, 14 nodes.
- Execution 2357 remains T-095 PASS WITH LIMITATIONS: mocked mixed-domain response path reached Response Guard; evidence IDs, coverage, configured تومان prices, no immediate CRM question, and Guard passed.
- Main workflow live-confirmed after cleanup: `bale_crm 2`, version `c5edfa2b-384f-4408-aa6e-3a336dc938d5`, 71 nodes, inactive/unpublished, TEMP caller nodes disabled, Response Guard disconnected.
- User scope: do not touch Sheets until response and send paths have been tested. Existing `bale_crm` sender workflow (ID `AmF6qbmcUcx46BqE`) is inaccessible via MCP (`availableInMCP=false`). Next step: user enables MCP access on its workflow card/settings without activating/publishing, then inspect actual sender and test with mock/test destination. No guessed endpoints and no real messages.


## T-095 completion — 2026-10-11T20:15:06.368Z UTC

- Status: **PASS WITH LIMITATIONS** for the mixed-domain answer-path projection regression; not an end-to-end live-retrieval or send-path pass.
- Execution 2355: isolated Groq synthetic smoke precheck passed; 6/6 branches returned OK.
- Execution 2356: test harness incorrectly injected after `Build Answer Context`; downstream planning referenced a node that hadn't executed. Rejected as a harness error, not an acceptance verdict; temporary route was restored.
- Execution 2357: successful manual run using the saved successful Execution 2321 `retrieval-aggregation/1.0.0` output injected before `Build Answer Context`. The response path (Build Answer Context, customer state, CRM question prioritizer, product/service evidence, strategy, writer, Response Guard) completed; lastNodeExecuted=Response Guard. No live Sheets/CRM/Qdrant retrieval or writes and no outbound send.
- Acceptance: product 1016, price 3,200,000 تومان, inventory 5; service IDs 2001/2002, price 250,000 تومان, duration 30 minutes, availability/specification preserved. Both evidence coverages complete, answer_status=complete, unresolved_requests=[], `ask_now=null`, battery-brand preference remains deferred, Response Guard `passed`.
- Projection measurement for Execution 2357: request had two tasks; Product Evidence CURRENT REQUEST included only the product task while preserving the message and requested_domains. Serialized request: 865 → 442 characters (48.9% reduction for this request portion; not a model token measurement).
- Cleanup/read-back after test: main workflow `bale_crm 2`, version `c5edfa2b-384f-4408-aa6e-3a336dc938d5`, inactive/unpublished, 71 nodes, TEMP callers disabled/restored, Response Guard disconnected from any send path. No Sheet changes or messages sent.
- Next: test the outbound message path with a mock/test destination; keep Sheets deferred per user instruction.

## Historical T-095 checkpoint before executions 2355/2357 — 2026-10-11T18:39:54.117Z UTC

- Status: **BLOCKED/INCONCLUSIVE** pending upstream connection health checks; no projection regression PASS or FAIL.
- Execution 2349: error at Customer State Groq connection; Product Evidence and Guard not reached.
- Execution 2354: error at Load Business Profile server connection; Product Evidence and Guard not reached.
- Offline structural check using the saved request data from Execution 2349: input had one product task + one service task; exact projection logic retains only the product task plus message/requested_domains and shrinks serialized request data from 798 to 386 characters. This is not a live agent run.
- Latest workflow state: version `9e1a96dd-7c17-4ccf-8f6b-9ebfa791ff09`, inactive/unpublished; TEMP caller nodes disabled, input restored service-only; projection change remains applied.
- Next: manually verify the existing Google Sheets and Groq connection/credential health in n8n. No third run until healthy; continue under the same T-095 ID.

## قرارداد شماره‌گذاری

1. شناسهٔ آزمون پروژه مثل T-082 با n8n execution ID مثل 2215 فرق دارد؛ هر دو باید ثبت شوند.
2. سابقهٔ قبلی یک شماره‌گذاری پیوستهٔ رسمی برای تست‌ها نداشت. بنابراین جدول زیر به‌صورت **بازسازی ناوبری** از شناسه‌های اجرای صریح ثبت‌شده در تاریخچه ساخته شده است؛ ادعا نمی‌کند همهٔ اجراهایی که در گذشته انجام شده‌اند در SESSION_LOG ذکر شده‌اند یا شماره‌های تاریخی آن‌ها همین بوده است.
3. از این پس هر سناریوی منطقی تازه شمارهٔ بعدی را می‌گیرد. اگر همان سناریو retry/retest شد، شمارهٔ آزمون ثابت می‌ماند و تمام execution IDهایش زیر همان شناسه ثبت می‌شوند؛ برای سناریوی متفاوت شمارهٔ جدید بگیر.
4. هنگام شروع هر تست، CURRENT_STATE.md را به T-xxx و execution ID بلافاصله به‌روز کن. پس از پایان، نتیجه را در SESSION_LOG.md append کن و این index و CURRENT_STATE/NEXT_ACTION را به‌روزرسانی کن.
5. برای ادامه، اول CURRENT_STATE.md و ردیف آخر این فهرست را ببین؛ بعد از شناسهٔ آخر، تغییرات بین دو آزمون را در SESSION_LOG.md دنبال کن. اگر برای فهم تصمیم یا اختلاف نیاز بود، **تمام SESSION_LOG.md یا PROJECT_MASTER.md را بخوان**؛ هیچ ممنوعیتی برای خواندن کامل وجود ندارد.

## فهرست تاریخی بر اساس شناسهٔ n8n Execution

| T-001 | 1734 | Product_ID 1004 upsert/read-back — تاریخی گزارش‌شده | HISTORICAL / PASS reported |
| T-002 | 1735 | Product_ID 1005 upsert/read-back — تاریخی گزارش‌شده | HISTORICAL / PASS reported |
| T-003 | 1736 | Product_ID 1008 upsert/read-back — تاریخی گزارش‌شده | HISTORICAL / PASS reported |
| T-004 | 1737 | Qdrant collection snapshot (points_count/vector config) | HISTORICAL |
| T-005 | 1738 | Product Lookup failure | FAIL |
| T-006 | 1875 | Service Indexer — اجرای اخیر | جزئیات/وضعیت را در SESSION_LOG.md ببین |
| T-007 | 1883 | Product Lookup brand query | PASS reported |
| T-008 | 1884 | ادامه همان نشست — تلاش تست زنده Service Lookup | جزئیات/وضعیت را در SESSION_LOG.md ببین |
| T-009 | 1888 | Product Lookup integrated run | PASS reported |
| T-010 | 1890 | Service Lookup without effective filters | PARTIAL |
| T-011 | 1901 | Service Indexer embedding/data path audit | PARTIAL / see log |
| T-012 | 1903 | Service search run noted with pinned input | PINNED/MOCK caveat |
| T-013 | 1904 | Product exact-filter test for Product_ID 1009 | see log |
| T-014 | 1905 | Product brand-only filter test | see log |
| T-015 | 1906 | Product semantic query without filters | PARTIAL |
| T-016 | 1907 | Product direct ID filter test | see log |
| T-017 | 1908 | Temporary sheet-read test with empty input | BLOCKED/invalid test input |
| T-018 | 1909 | Read live Product sheet: IDs 1001–1020 | PASS |
| T-019 | 1910 | Upsert Product_ID 1009 and read-back | PASS |
| T-020 | 1928 | Castrol product query filter regression | PASS |
| T-021 | 1929 | Oil 405 10W40 exact filters | PASS |
| T-022 | 1930 | Air filter 405 exact filters | PASS |
| T-023 | 1931 | Oil 405 semantic query without filters | PARTIAL |
| T-024 | 1961 | Invalid caller input / stale pinned Edit Fields output | INVALID TEST |
| T-025 | 1966 | Standalone Product Lookup | PASS |
| T-026 | 1968 | Caller test affected by stale input | INVALID TEST |
| T-027 | 1973 | Draft answer generation — invented currency/booking capability | FAIL (out of active scope) |
| T-028 | 1978 | Draft answer generation regression | FAIL (out of active scope) |
| T-029 | 1983 | 2026-10-10 — اضافه‌شدن پاسخ‌ساز و تست متنی draft | جزئیات/وضعیت را در SESSION_LOG.md ببین |
| T-030 | 2012 | Direct service retrieval for Peugeot 206 | PASS |
| T-031 | 2018 | CRM-assisted historical product resolution | PARTIAL |
| T-032 | 2026 | Direct CRM historical service lookup | PASS |
| T-033 | 2061 | crm_assisted route normalization defect diagnosed | REGRESSION FOUND |
| T-034 | 2068 | Build Final Tasks normalization / routing follow-up | see log |
| T-035 | 2069 | CRM-assisted historical service variant | PARTIAL |
| T-036 | 2070 | Validator stopped by model rate limit | BLOCKED (not retrieval failure) |
| T-037 | 2076 | Service exact filters for Peugeot 206 / 10W40 | PASS |
| T-038 | 2101 | Read service sheet rows / IDs 2001–2050 | PASS |
| T-039 | 2102 | Qdrant service collection parity (50 points) | PASS |
| T-040 | 2124 | CRM-assisted service route envelope/output fix | PASS reported |
| T-041 | 2130 | Planner removes optional Product domain for historical service | PASS reported |
| T-042 | 2134 | Resolved service semantic_query through Knowledge Builder | PASS reported |
| T-043 | 2138 | Direct air-filter service retrieval | PASS reported |
| T-044 | 2141 | Direct CRM last-service-date query | PASS reported |
| T-045 | 2143 | Planner blocked by TPD rate limit | BLOCKED (not retrieval failure) |
| T-046 | 2144 | Planner blocked by TPD rate limit | BLOCKED (not retrieval failure) |
| T-047 | 2145 | Service paraphrase semantic baseline without filters | see log |
| T-048 | 2146 | Same service query with exact filters | see log |
| T-049 | 2147 | Service related_product exact filter | PASS reported |
| T-050 | 2148 | Invalid caller test / Edit Fields input mismatch | INVALID TEST |
| T-051 | 2151 | Caller test failed at Planner with stale Edit Fields output | FAIL / invalid caller path |
| T-052 | 2152 | Product semantic query without filters | PARTIAL |
| T-053 | 2153 | Product exact-filter comparison — two results only | PASS |
| T-054 | 2154 | Product semantic query: air filter / Peugeot 405 | PASS for target ranking |
| T-055 | 2155 | Product semantic query: battery / Pride | PASS for target ranking |
| T-056 | 2156 | Product semantic query: brake pads / Peugeot 207 | PASS for target ranking |
| T-057 | 2157 | Product semantic query: oil for Samand | PASS for target ranking |
| T-058 | 2158 | Product semantic query: engine oil for Peugeot 206 | PASS for target ranking |
| T-059 | 2159 | Product numeric price-range filter | PASS |
| T-060 | 2160 | Product direct-ID filter | PASS with retry note |
| T-061 | 2161 | Product numeric inventory-range filter | PASS |
| T-062 | 2162 | Caller bypass / temporary input path | see log; regression found |
| T-063 | 2165 | Task Generator relation filter output; downstream service gateway disconnected | PARTIAL |
| T-064 | 2167 | Direct read-only service gateway search with exact filters | PASS |
| T-065 | 2168 | Product semantic baseline #1 — Castrol, no filters | HISTORICAL range summary |
| T-066 | 2169 | Product semantic baseline #2 — oil for Peugeot 206, no filters | HISTORICAL range summary |
| T-067 | 2174 | Service semantic baseline #2 — oil-filter change, no filters | PASS target rank #1; specificity partial |
| T-068 | 2175 | Service semantic baseline #3 — another service query, no filters | PASS target rank #1; specificity partial |
| T-069 | 2176 | Task Generator context gate introduced category omission | FAIL |
| T-070 | 2179 | Task Generator relation-rule prompt guard retest | PASS for fixed case |
| T-071 | 2182 | Compact Task Generator relation-rule guard retest | PASS for fixed case |
| T-072 | 2185 | Request Validator context gate retest; category omitted by Task Generator | FAIL filter contract |
| T-073 | 2188 | Deterministic configured relation-filter enforcement introduced | PASS |
| T-074 | 2191 | Planner conditional context gate / direct service | PASS |
| T-075 | 2194 | Oil-filter relation rule retest | PASS |
| T-076 | 2197 | Short follow-up reached Planner but Product Query Builder query was generic | PARTIAL / defect found |
| T-077 | 2200 | CRM Dependency context gate / direct service route | PASS |
| T-078 | 2203 | Battery installation relation rule / distinct category | PASS preservation/routing |
| T-079 | 2206 | Follow-up query after context projection only: generic ‘price’, target rank 4 | PARTIAL |
| T-080 | 2212 | Follow-up reference resolution with compact prompt | PASS target Product_ID 1004 rank #1 |
| T-081 | 2215 | Direct product query regression: Castrol 10W40 / Peugeot 206 | PASS Product_ID 1004 rank #1 |
| T-082 | 2218, 2223 | Deterministic product+service aggregation contract; 2218 initially exposed mirrored Merge raw-count double-count; fixed and rerun at 2223 | PASS on accepted rerun 2223: Product_ID 1004/1005; Service_ID 2001/2002; both domains success; overall complete; raw counts correct |
| T-083 | 2228 | Explicit no-match product lookup (fake brand TEST-BRAND-987) | PASS: product status=empty, result_count=0, no issues |
| T-084 | 2231 | Controlled error on Product Lookup child workflow | PASS: error captured as product status=error; overall failed; required_retrieval_complete=false; lookup_error issue emitted; main execution completed successfully |

## تفسیر مهم
- «PASS» فقط به همان ورودی/هدف ثبت‌شده اشاره دارد، نه به اثبات درست‌بودن همهٔ درخواست‌ها.
- «PARTIAL», «BLOCKED», «INVALID TEST» و نتیجه‌های مشابه حذف یا به PASS تبدیل نشده‌اند.
- برای جزئیات ورودی، خروجی، نسخه، خطا و rollback، با Execution ID در SESSION_LOG.md جست‌وجو کن.


## Non-test checkpoint — Answer multi-agent scaffold (2026-10-11)
This is an implementation checkpoint, **not an execution-based PASS/FAIL test**:
- Workflow versionId: `40169ac5-1944-4d4c-8f02-ddc4f1e9da02`; node count: 71; inactive/unpublished.
- 21 new node configurations passed schema validation; expected graph connections were read back.
- No Agent/model was executed because the six Groq credentials are pending. Therefore the prompt outputs, merge behavior and full runtime latency/token use are NOT yet tested.
- T-085 remains the next runtime acceptance test after the user configures the requested model credentials. Do not count this scaffold-only validation as T-085.


## Answer scaffold status — not a runtime test (2026-10-11)
- Six analysis/strategy/writer Agent nodes and six corresponding Groq model nodes were added and the connections read back. All 21 new node configurations passed schema validation.
- The six Groq model nodes have no credentials assigned. No model or workflow execution was performed.
- T-085 remains the next runtime test after credentials are configured; do not treat scaffold validation as PASS for runtime behavior.
- Snapshot: `backups/bale_crm_2_answer_agents_scaffold_2026-10-11.json`.

 
## Review and recovery checkpoint — no runtime test (2026-10-11)
- Main workflow had reverted to 49 nodes and the retrieval-aggregation contract v1.0.0 was absent. It has been restored from the verified 71-node scaffold snapshot: live versionId `c1b1416a-b68c-4009-bdf0-1848a0bf1102`, 71 nodes, inactive/unpublished. All six Answer Agent and six Groq model nodes are present, with credentials pending; both TEMP nodes are disabled. This is not a runtime test.
- Product Indexer active/draft audit found active=true with activeVersionId different from draft versionId and four parameter differences across active/draft nodes. Draft-only search-mode guards added to Product Search Webhook and Service Search Webhook. No publish/runtime execution; active version is unchanged.
- Two lookup subworkflows reference these two search webhooks. The additional UUID Webhook has no internal caller among MCP-accessible workflows, but external usage cannot be excluded.
- Security review found unauthenticated webhook nodes, a shared loader whose default mode is index, no Qdrant API-key header, and an inline Gemini API key. Security actions are recorded in CURRENT_STATE.md / NEXT_ACTION.md. T-085 remains the next runtime test after security/credential readiness.


## Latest checkpoint — T-085 Groq model and credential smoke tests (2026-10-11)
- T-085 (same logical test) includes n8n executions 2232, 2233 and 2234; result **PASS WITH LIMITATIONS**.
- 2232: model quality smoke for three synthetic Persian prompts. GPT-OSS 20B/120B succeeded; Qwen 3.8 27B was throttled with 429 due 1000 output-token reservation against an organization OTPM limit of 1000.
- 2233: output ceiling lowered to 250 tokens; all three models returned outputs and Qwen completed all cases, but the two GPT-OSS branches were truncated on one or more outputs. Since test conditions changed, latency/results are not a controlled apples-to-apples ranking. The test is only indicative.
- 2234: tested each dedicated credential with its matching configured model on a synthetic “Reply exactly OK” prompt. Customer State, CRM Questions, Product Evidence, Service Evidence, Response Strategy and Response Writer all returned `OK` successfully.
- Adopted routing in the inactive main draft: `openai/gpt-oss-20b` for Customer State & Style and Service Evidence; `openai/gpt-oss-120b` for CRM Questions, Product Evidence, Response Strategy and Response Writer. This balances simplicity/throughput and reasoning roles while following the user's preference to avoid Qwen.
- Next new test is T-086: controlled manual/draft-only integration of the main Answer System. Keep all workflows unpublished/inactive. No send paths or data writes.
- Keep this explicit user scope: do not alter Product Indexer's inline Gemini key or Qdrant auth/network/TLS settings.
- Benchmark workflow: `vmGkabR135pTgfPi`; credential smoke workflow: `lTrzpy8mTuNLvcxP`; detailed sanitized record: `backups/bale_crm_2_groq_model_selection_2026-10-11.json`.


## T-085 expanded model comparison — Execution 2248 — PASS WITH LIMITATIONS
- Temporary workflow `TEMP Groq Model Benchmark 20B vs 120B`, ID `PKInWdGnIROlKiA9`; run manually with synthetic static prompts, then archived.
- Same role-specific prompt was executed with both `openai/gpt-oss-20b` and `openai/gpt-oss-120b` for: Customer State, CRM Question Prioritizer, Product Evidence, Service Evidence, Response Strategy, Response Writer.
- Result: 12/12 Agent executions succeeded; all outputs were parseable JSON after stripping Markdown fences. The test invoked Groq model APIs only. No workflow was published, and there were no CRM/Sheet/Qdrant writes or outbound sends.
- Qualitative result: 120B cleaner output on Customer State, tracked both price and stock as unresolved in strategy, and gave a more focused final answer. 20B output had a Markdown fence around Customer State JSON, omitted price/stock from the strategy unresolved list, and offered an unnecessary external-shop lookup in its writer draft. Both versions kept unknown price and stock unknown; both respected the service-status test rule.
- Model assignment updated in main draft after comparison: all six Answer System model nodes now use `openai/gpt-oss-120b`.
- No Qwen in this comparison, respecting the user. One pass only; not a statistical performance benchmark.
- User-scoped settings: no edits to Product Indexer's inline Gemini key or Qdrant security/network configuration.
- Next new logical test remains T-086: integrated Answer System draft-only acceptance test with synthetic/mocked external inputs.


## Latest checkpoint — T-086 Answer System integration (2026-10-11)
- T-086 runs: executions 2235 (service-only, pre-fix), 2238 (product + service, pre-fix), 2249 (service-only after fixes), and 2252 (product + service after fixes). All executions reached `Response Guard` and ended success; overall verdict **PASS WITH LIMITATIONS**.
- Source lookups in execution 2252 returned Product_ID 1016 (battery 55Ah, price 3,200,000, inventory 5) and Service_IDs 2001/2002 (oil change options 5W30/10W40, price 250,000 each, 30 minutes, explicitly available). No data was written.
- Final answer accurately included the product and service items, did not recommend an oil grade as better, did not invent a currency unit, asked the approved `ask_now` question only, and used source-backed evidence IDs. Response Guard changed status to `partial`, `review_required` with `currency_unit_unspecified_in_source` because no price currency is present in the business config or records.
- Fixes made after the failed-quality/grounding findings: service evidence status follows complete successful retrieval metadata; deterministic writer context refuses deferred questions as current questions; strategy suppresses sales during complaints; Writer prompt/Guard reject ungrounded quality comparisons, currency guesses and unapproved questions.
- Current model routing read-back: all six Answer System model nodes use `openai/gpt-oss-120b`; Qwen is not used in main.
- TEMP Caller Test Trigger and TEMP Caller Test Input are disabled; test input restored; workflow remains inactive/unpublished and no Response Guard send connection exists.
- Next test T-087: resolve canonical currency from user/business owner without assumptions; then check `ask_now=null`, unknown inventory, empty/error/partial retrieval, product-only/service-only, and evidence IDs.


## T-087 — Answer System edge-case checks (2026-10-11) — PASS WITH LIMITATIONS / CURRENCY BLOCKER
- Scenarios executed manually against synthetic `retrieval-aggregation/1.0.0` envelopes connected only to the Answer System downstream path: product-only (two products, missing inventory, no quality evidence), service-only partial retrieval with missing Price/Availability, explicit product Inventory=0, and retrieval statuses `empty`, `error`, `partial`, and `missing_result`.
- Final regression Execution 2281 passed after the last Response Guard code change. Output contract `answer-system/0.1.0` survived through Response Guard; exact record IDs were retained, no unapproved question was asked, missing currency/inventory remained unresolved, no unsupported quality comparison was made.
- Response Guard fixes: remove unsupported service-availability claims; append status-specific disclosure; treat a missing source currency as unresolved/review-required; record per-record missing prices/inventory/availability; do not make positive stock claims without a positive source quantity; deduplicate diagnostics.
- CRM question handling fixes: normalize string-form legacy `ask_now` into the canonical object form; null means no current question even if deferred questions exist; booking date/time questions are suppressed if positive source Availability is not present.
- No real Google Sheets, Qdrant, CRM or Lookup I/O on the synthetic test branch. No external message sent; no publish/activation; all T-087 test-only nodes removed after test.
- Final main workflow read-back: versionId `40a6c881-8b3f-4cf2-9603-48fe1de6950e`, 71 nodes, inactive, zero triggers, Response Guard disconnected from any send path.
- Limitation/blocker: no canonical currency field in current business config/price rows. Do not set Toman or Rial without confirmation. Ask user for the actual unit; then read configuration and choose business-level vs per-record currency metadata before any write.
- Evidence report: `backups/bale_crm_2_t087_edge_cases_2026-10-11.json`; final sanitized snapshot: `backups/bale_crm_2_t087_final_2026-10-11.json`.


## T-088 — business-level currency propagation — 2026-10-11T15:42:38.699Z
- Execution 2282 — n8n succeeded but currency acceptance failed. Configured currency was present at Answer Context/Guard but was dropped in Build Response Planning Context; Writer Context remained null and Guard marked review_required. This failure is retained, not relabeled as a pass.
- Fix: currency field was added to Build Response Planning Context; the second Guard check now reads the same `price_currency_unit` key.
- Execution 2287 — PASS for the currency path using live mixed product/service retrieval. `price_currency_unit=تومان` propagated end-to-end. Product Price=3200000 rendered as `3,200,000 تومان`; service Price=250000 rendered as `250,000 تومان`. Guard status `passed`; no currency-unresolved diagnostic/request remained.
- Final answer status `clarification_required` was expected for an explicitly approved CRM question about a prior oil complaint; deferred questions were not promoted.
- Limitation: Product_ID 1016 had name “باتری 55 آمپر” and no exact `P-206-55` model code. The reply disclosed that exact model-code evidence was missing.
- Pilot configuration: A001 gets temporary Toman fallback. Explicit `row.price_currency_unit` wins; other business IDs do not default to Toman. No business Sheet was edited.
- Safety: workflow inactive/unpublished; final versionId `c68f8bff-dcc9-42b4-a5cf-957eab3939ec`; 71 nodes; TEMP caller nodes disabled; Response Guard disconnected; no business-data writes or outbound sends.
- Snapshot/report: `backups/bale_crm_2_t088_currency_final_2026-10-11.json`, `backups/bale_crm_2_t088_currency_test_2026-10-11.json`.


## T-089 — single-domain Answer System acceptance — 2026-10-11T15:56:38.622Z
- Execution 2292 product-only — PASS. Product_ID 1016, “باتری 55 آمپر” for Peugeot 206, Price=3,200,000, Inventory=5. Final answer included 3,200,000 تومان, Inventory=5; Guard passed.
- Execution 2295 service-only — PASS WITH LIMITATIONS. Answer used 250,000 تومان and 30 minutes, but raw lookup returned five services spanning Peugeot 206, Peugeot 207, Peugeot 405 and Samand, so exact vehicle filtering did not pass.
- Execution 2298 rerun after evidence ledger correction: Availability was added to the cited service evidence fields when availability wording stated the service was available. Raw retrieval remained cross-vehicle; do not treat this run as filter acceptance.
- Product 1016 did not contain the exact code P-206-55; the mixed answer disclosed that it could not verify that exact code.

## T-090 — generic case-insensitive configured filter normalization — 2026-10-11T15:56:38.622Z
- Root cause: Task Generator emitted Category, Car, Related_Product while Business Config declared lowercase aliases. The previous relation filter node added some lowercase keys but retained mixed-case originals. Build Final Tasks then dropped unsupported names case-sensitively, losing the car filter.
- Fix: Enforce Configured Relation Filters canonicalizes task filter keys against the domain-configured alias names case-insensitively; conflicting values in equivalent aliases cause an explicit error.
- Execution 2301 — PASS. Service task filter output: category=تعویض و سرویس, car=پژو 206, related_product=روغن موتور. Service Lookup returned exactly 2 records, IDs 2001 and 2002, both for Peugeot 206. Response: 250,000 تومان, 30 minutes, specs 5W30/10W40; Guard status passed; evidence fields include Availability.
- Pilot configuration: A001 gets a temporary Toman fallback. Explicit row.price_currency_unit wins; other business IDs do not default to Toman. No business Sheet was edited.
- Safety: workflow remains inactive/unpublished; final versionId 01b2ab6a-0967-45e1-a712-7fa63cdce5f6, 71 nodes; TEMP caller nodes disabled and restored; Response Guard disconnected; no business-data writes or outbound sends.
- Snapshot: backups/bale_crm_2_t090_filter_normalization_final_2026-10-11.json.
- Structured report: backups/bale_crm_2_t089_t090_acceptance_2026-10-11.json.
- Next action: T-091 exact product code evidence audit for P-206-55, using read-only Product source and indexer inspection.


## T-091 — source and active-index schema trace — 2026-10-11T16:29:00.090Z
- Execution 2304 (temporary read-only helper, later archived) read 20 rows from the live product tab.
- Headers: Product_ID, Name, Category, Price, Inventory, Brand, Car, Description; no SKU/Product_Code/Model_Code.
- Product_ID 1016 = “باتری 55 آمپر”, Category=باتری, Price=3200000, Inventory=5, Brand=سپاهان, Car=پژو 206, Description=“باتری 55 آمپر مناسب پژو 206”.
- Active Product Indexer payload explicitly maps only Product_ID, Name, Category, Price, Inventory, Description, Brand, Car. Query preserved P-206-55; semantic lookup returned 1016 but exact code is unsupported by source. No data was written.

## T-092 — explicit product identifier Guard — 2026-10-11T16:29:00.090Z
- Execution 2314 accepted after earlier iterations 2305/2308/2311 exposed a missed pattern and contradictory wording.
- Final behavior for P-206-55: answer describes the actual source record, discloses exact code absent, answer_status=partial, unresolved request product_identifier, clarification_required=true, Guard review_required, diagnostic requested_product_identifier_not_found, related CRM candidate status=mentioned.
- Final accepted behavior does not label the semantic match as confirmed exact code.

## T-093 — standard product regression — 2026-10-11T16:29:00.090Z
- Execution 2317: without exact-code request, product 1016 returns 3,200,000 Toman, Inventory=5, answer complete, no unresolved request, Guard passed.

## T-094 — mixed product+service regression — 2026-10-11T16:29:00.090Z
- Execution 2321: Product_ID 1016 for Peugeot 206; service IDs 2002/2001 only for Peugeot 206. Final prices 3,200,000 Toman / 250,000 Toman; duration 30 minutes; availability and specs grounded. Answer complete, Guard passed.
- Final state: versionId ae943831-65da-4f32-b73a-312554b8c61c, 71 nodes, inactive, activeVersionId=null, triggerCount=0. Temporary callers disabled/restored, source-read probes removed/archived, Response Guard disconnected; no outgoing messages or business-data writes.
- Snapshot/report: backups/bale_crm_2_t093_identifier_guard_final_2026-10-11.json, backups/bale_crm_2_t091_t094_source_and_guard_acceptance_2026-10-11.json.
- Next: T-095 role-specific context projection character counts and token-efficiency audit using execution 2321.


## T-092/T-094 — exact-code Guard refinements and mixed regression closeout
- Recorded at: 2026-10-11T16:52:05.585Z UTC / 2026-10-11T19:52:05.585+03:00 Europe/Helsinki.
- T-091 source audit Execution 2304 (read-only helper later archived): live Product tab had 20 rows; headers Product_ID, Name, Category, Price, Inventory, Brand, Car, Description. Row 1016 is battery 55Ah for Peugeot 206, Price=3200000, Inventory=5, Brand=سپاهان, Description=“باتری 55 آمپر مناسب پژو 206”. No SKU/Product_Code/Model_Code source column.
- T-092 refinement runs: 2326 showed duplicate price/inventory wording; 2329 removed duplication but had poor greeting spacing; 2343 added spacing but dropped the greeting; **2346 PASS WITH LIMITATIONS** after final fix: final answer preserved the greeting, introduced Product_ID 1016 as a similar catalog record, showed price/stock once, disclosed exact code P-206-55 was not found, set answer_status=partial, unresolved request product_identifier, guard=review_required and diagnostic requested_product_identifier_not_found.
- T-094 mixed-domain reruns 2330 and 2337 PASS: product 1016 and service IDs 2001/2002 were all Peugeot 206; prices 3,200,000 تومان and 250,000 تومان, duration 30 minutes, source-backed availability/specification; Guard=passed.
- Final cleanup LIVE_VERIFIED: main workflow versionId `629926f7-2822-44bf-8270-9d2f4c8b0730`, 71 nodes, inactive/unpublished, zero production triggers; TEMP caller nodes disabled/input restored; source helper archived and probe nodes removed; Response Guard disconnected; no Sheets/Qdrant/CRM writes/messages/publication.
- Snapshots: `backups/bale_crm_2_t091_t094_source_and_guard_acceptance_2026-10-11.json`, `backups/bale_crm_2_t091_final_pre_cleanup_2026-10-11.json`, `backups/bale_crm_2_t091_pre_guard_greeting_2026-10-11.json`.
- Next logical test: **T-095**, audit role-specific Answer System input projections and context size using the existing mixed-domain Execution 2321; do not start by re-running retrieval tests.


## T-095 — Answer System input-projection audit (IN PROGRESS; no test verdict)
- recorded_at_utc: 2026-10-11T17:26:18.749Z.
- Baseline: Execution 2321, already recorded under T-094; it is reused as evidence, not counted as a new T-095 execution.
- All six model-backed answer agents and Response Guard succeeded on the baseline mixed-domain request.
- Read-only rendered-input character-count proxy report written to `backups/bale_crm_2_t095_projection_audit_2026-10-11.json`.
- Pre-change backup committed before a one-field Product Evidence projection update attempt: `backups/bale_crm_2_t095_pre_product_evidence_projection_2026-10-11.json`.
- The n8n update/read-back call timed out; subsequent n8n reads returned connection failure. Whether the single property update committed is not yet known. No test was run after it. **Status: BLOCKED_PENDING_LIVE_READBACK, not PASS/FAIL.**
- Immediate continuation: read the live version and Product Evidence Analyst text, reconcile with the saved snapshot, then validate/apply only if still unchanged; run one controlled mixed-domain regression only after the live state is known.
## Prior checkpoint — T-239 PASS: shared-category/conflicting-car intersection verified in the full path (Execution 2550)

- Planner selected service|required and returned one service_request assignment. Task Generator preserved `related_product="قطعه مرتبط D2"` and did not choose a category/car.
- Two tied relation rules shared category `سرویس عمومی مشترک` but had conflicting car values `مدل X7` / `مدل Y9`. Enforcer added only the shared category and selected neither car.
- PASS 23/23 assertions. Only the TEMP → Planner → Merge3 → Task Generator → Enforcer path ran; Enforcer output was terminal.
- Cleanup PASS at `026b7e68-1ac5-4bed-b4bd-18a0f6e3f568`, inactive/unpublished, 72 nodes / 90 edges, exact parity with T-238 baseline, TEMP disabled and original code/routes restored.
- Evidence: `backups/bale_crm_2_t239_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t239_preexecution_inverse_partial_relation_intersection_2026-10-14.json`; `backups/bale_crm_2_t239_execution2550_precleanup_2026-10-14.json`; `backups/bale_crm_2_t239_execution2550_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-238 PASS: full-path partial relation intersection verified; cleanup verified (Execution 2549)

- Full synthetic path: TEMP → Planner → Merge3 → Task Generator → Enforcer. Planner returned service|required with one service_request assignment.
- Task Generator preserved `related_product="قطعه مرتبط D2"` and did not invent the one-sided category. Enforcer added shared `car="مدل X7"`; no category was emitted.
- PASS 20/20 assertions; only intended nodes executed and Enforcer output was terminal. No retrieval or integration node ran.
- Cleanup PASS at `02435a71-68ac-4b42-9856-a41a6a2ac4b5`: inactive/unpublished, 72 nodes / 90 edges, exact node/connection parity with T-237 post-cleanup baseline, TEMP disabled and original routes/code restored.
- Evidence: `backups/bale_crm_2_t238_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t238_preexecution_full_path_partial_relation_intersection_2026-10-14.json`; `backups/bale_crm_2_t238_execution2549_precleanup_2026-10-14.json`; `backups/bale_crm_2_t238_execution2549_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-236 PASS: no relation signal means no default filters (Execution 2547)

- Generic required service task with empty filters; no relation values in user message or mission. Despite a configured rule, Enforcer preserved `filters={}`. PASS 16/16.
- Cleanup PASS at `394faf87-55dd-4a33-b5db-17d47dc3dc94`, inactive/unpublished, 72 nodes / 90 edges, exact parity, TEMP disabled and original routes restored.
- Evidence: `backups/bale_crm_2_t236_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t236_preexecution_no_relation_signal_2026-10-14.json`; `backups/bale_crm_2_t236_execution2547_precleanup_2026-10-14.json`; `backups/bale_crm_2_t236_execution2547_postcleanup_2026-10-14.json`.

## Latest checkpoint — T-233 PASS: tied relation rules emit only shared constraints; cleanup verified (Execution 2544)

- Two synthetic relation rules targeted `service_catalog` and tied via explicit `related_product="قطعه مرتبط D2"`. Both shared category `سرویس عمومی`, while car conflicted (`مدل X7` vs `مدل Y9`).
- PASS 16/16: Enforcer added shared category, preserved explicit related_product, left car absent, returned one valid required service task and empty optional_domains. Only TEMP input, Merge3 and Enforcer ran.
- Cleanup PASS at `ec025ffe-fd43-4c9e-8db7-464e2bda5d1a`, inactive/unpublished, 72 nodes / 90 edges, exact node/connection parity, TEMP disabled and original routes restored.
- Evidence: `backups/bale_crm_2_t233_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t233_preexecution_relation_candidate_tie_2026-10-14.json`; `backups/bale_crm_2_t233_execution2544_precleanup_2026-10-14.json`; `backups/bale_crm_2_t233_execution2544_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-232 PASS: full Planner→Task Generator→Enforcer path preserves relation defaults (Execution 2543)

- Planner selected service_catalog|required. Task Generator preserved explicit `related_product="قطعه مرتبط D2"` but omitted category/car; Enforcer supplied `category="سرویس عمومی"` and `car="مدل X7"`.
- PASS 15/15. No retrieval/integration nodes ran. Cleanup PASS at `260f1654-e0d5-409b-af9c-0e773f595a96`, 72 nodes / 90 edges, inactive/unpublished, TEMP disabled and original routes restored.
- Evidence: `backups/bale_crm_2_t232_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t232_preexecution_full_path_enforcer_fix_2026-10-14.json`; `backups/bale_crm_2_t232_execution2543_precleanup_2026-10-14.json`; `backups/bale_crm_2_t232_execution2543_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-230 Enforcer failed to recover missing relation filters; cleanup verified (Execution 2541)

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



## Prior checkpoint — T-224 PASS: generic Planner ownership/role regression; cleanup verified (Execution 2535)

## Prior checkpoint — T-223 PASS: Planner owner assignments and domain roles in actual handoff path (Execution 2534)

## Prior checkpoint — T-222 partial pass: request assignments correct, roles wrong (Execution 2533)

## Prior checkpoint — T-221 PASS: structured Planner assignment handoff fixes cross-domain leakage (Execution 2532)

- Added only synthetic `request_assignments` to Planner output; Task Generator prompt/model/config remained unchanged.
- Actual model input included owners for oil → asset, design office A4 → asset, warranty → policy and separate related service → service.
- PASS: 14/14 assertions. Asset mission had oil + A4; policy mission was warranty-only with `Name="سیاست ضمانت"`; service filters used `related_product="فیلتر هوا"`, category `تعویض و سرویس`, car `پژو 206`; roles, optional_domains and terminal output were correct.
- Cleanup PASS at `df21d1fb-d03e-47b0-87a8-91311c674b4e`, inactive/unpublished, 72 nodes / 90 edges, exact baseline parity, TEMP disabled/original routes restored.
- Evidence: `backups/bale_crm_2_t221_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t221_preexecution_structured_owner_handoff_2026-10-14.json`; `backups/bale_crm_2_t221_execution2532_precleanup_2026-10-14.json`; `backups/bale_crm_2_t221_execution2532_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-220 relation-rule conflict ablation did not fix leakage (Execution 2531)

## Prior checkpoint — T-218 rule received by model; filter precedence passed; domain mission leakage failed; cleanup verified (Execution 2529)

## Prior checkpoint — T-217 reproduced T-216 asset-to-policy mission leakage; cleanup verified (Execution 2528)

- Exact repeat of T-216 fixture with no prompt/model change. Explicit `related_product="فیلتر هوا"` beat default `روغن موتور`; default category/car, three task roles and optional_domains passed.
- Semantic failure reproduced: asset mission omitted design office A4, policy mission included design office A4 and warranty together, and policy `Name="سیاست ضمانت"` filter was missing.
- Cleanup PASS at `14cf6f4b-c70b-485a-9329-8e7abc3985e1`, inactive/unpublished, 72 nodes / 90 edges, full node/connection parity, TEMP disabled and original paths restored.
- Evidence: `backups/bale_crm_2_t217_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t217_preexecution_exact_repeat_2026-10-14.json`; `backups/bale_crm_2_t217_execution2528_precleanup_2026-10-14.json`; `backups/bale_crm_2_t217_execution2528_postcleanup_2026-10-14.json`.

## Prior checkpoint — T-216 partial pass; related_product precedence passed, cross-domain mission assignment failed (Execution 2527; cleanup verified)

- Execution 2527 / manual success: explicit `related_product="فیلتر هوا"` beat rule default `روغن موتور`. Category `تعویض و سرویس`, car `پژو 206`, correct roles and `optional_domains=["service_catalog","policy_catalog"]` retained.
- **Semantic assertion failed:** asset mission included only motor oil; policy mission included design office A4 and warranty with empty filters. Classification: PARTIAL PASS / cross-domain mission leakage. Prompt/model unchanged.
- Cleanup PASS at version `32288498-c141-4e83-9b7d-8a88cf0d8bc0`, inactive/unpublished, 72 nodes / 90 edges, full node/config/connection parity, TEMP disabled/original routes restored, source trim and all current generic rules preserved.
- Evidence: `backups/bale_crm_2_t216_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t216_preexecution_related_product_precedence_2026-10-14.json`; `backups/bale_crm_2_t216_execution2527_precleanup_2026-10-14.json`; `backups/bale_crm_2_t216_execution2527_postcleanup_2026-10-14.json`.
- Next T-217: exact repeat of the T-216 message/config without prompt/model changes; decide whether leakage is reproducible.

## Prior checkpoint — T-215 PASS; combined explicit category/car precedence (Execution 2526; cleanup verified)

- Current message explicitly requested service category `نصب و تعویض` and car `پژو 405` against relation defaults `تعویض و سرویس` and `پژو 206`; relation-related product default was `روغن موتور`.
- Execution 2526 returned service filters `category="نصب و تعویض"`, `car="پژو 405"`, and `related_product="روغن موتور"`. Exactly three tasks with asset|required, service|optional, policy|optional; `optional_domains=["service_catalog","policy_catalog"]`. Asset covered oil and design office A4; policy task was warranty-only with `Name="سیاست ضمانت"`. No service filters leaked.
- Cleanup PASS at version `2c67f754-b783-4191-bba3-18232765794e`, inactive/unpublished, 72 nodes / 90 edges, full node/config/connection parity, TEMP disabled/original routes restored, source trim/domain isolation/precedence rules preserved, fail-closed guards intact.
- Snapshots: `backups/bale_crm_2_t215_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t215_preexecution_combined_precedence_2026-10-14.json`; `backups/bale_crm_2_t215_execution2526_precleanup_2026-10-14.json`; `backups/bale_crm_2_t215_execution2526_postcleanup_2026-10-14.json`.
- Next T-216 tests explicit `related_product="فیلتر هوا"` against relation default `روغن موتور` without changing prompt/model.

## Prior checkpoint — T-214 PASS on exact repeat; cleanup verified (Execution 2525; 2026-10-14)

- Reused the exact T-213 user message/roles/relation rule without a prompt/model change. The actual LLM projection included all three domains and the relation rule.
- Output correctly assigned motor oil + design office A4 to asset_catalog; warranty only to policy_catalog with `filters.Name="سیاست ضمانت"`; service filters were `category="تعویض و سرویس"`, `car="پژو 405"`, `related_product="روغن موتور"`.
- Exactly three tasks and `optional_domains=["service_catalog","policy_catalog"]`; service-only filters stayed on service.
- T-213 had moved design office A4 to the policy mission; exact repeat T-214 did not. Treat this as intermittent (1/2 observed), not a deterministic failure. No prompt edit.
- Cleanup PASS at version `3c501eea-1cfe-4442-89ea-0f376928c8d7`, inactive/unpublished, zero triggers, 72 nodes / 90 edges, full node/connection parity, TEMP disabled/original routes restored, generic rules and model preserved.
- Evidence: `backups/bale_crm_2_t214_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t214_preexecution_same_fixture_repeat_2026-10-14.json`; `backups/bale_crm_2_t214_execution2525_precleanup_2026-10-14.json`; `backups/bale_crm_2_t214_execution2525_postcleanup_2026-10-14.json`.
- Next T-215: combined explicit category and car overrides vs conflicting relation defaults, while preserving related_product and task isolation. See NEXT_ACTION.md.

## Prior checkpoint — T-213 partial pass; category default restored, asset-to-policy mission leakage observed (Execution 2524; cleanup verified)

- T-213 used the same selected domains/roles and conflicting relation rule, but avoided the phrase “تعویض روغن” and specified that service category/name were unspecified.
- Execution 2524 correctly returned service `category="تعویض و سرویس"`, explicit `car="پژو 405"`, and `related_product="روغن موتور"`; roles asset|required/service|optional/policy|optional and `optional_domains=["service_catalog","policy_catalog"]` were correct.
- **Semantic failure:** asset mission only covered motor oil while `دفتر طراحی A4` was moved into the policy mission; policy filters were empty rather than identifying `سیاست ضمانت`. No prompt/model change yet. This is leakage between selected domains.
- Cleanup/readback PASS at version `761c6f4e-ad04-474c-a010-f1e04da0de1c`, inactive/unpublished, 72 nodes / 90 edges, full node/connection parity, TEMP nodes disabled, original code/routes restored, current generic rules retained.
- Snapshots: `backups/bale_crm_2_t213_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t213_preexecution_category_default_diagnostic_2026-10-14.json`; `backups/bale_crm_2_t213_execution2524_precleanup_2026-10-14.json`; `backups/bale_crm_2_t213_execution2524_postcleanup_2026-10-14.json`.
- Next T-214: rerun exact fixture once with no prompt/model changes; confirm reproducibility before changing the generic domain-isolation rule.

## Prior checkpoint — T-212 PARTIAL PASS; explicit car precedence passed, category default mismatch (Execution 2523; cleanup verified)

- Execution 2523 succeeded in manual mode. Actual model input retained the conflicting relation defaults and all three domains.
- Output had exactly asset|required, service|optional, policy|optional and `optional_domains=["service_catalog","policy_catalog"]`. Explicit service `car="پژو 405"` overrode relation default `پژو 206`; `related_product="روغن موتور"` remained; asset/policy did not inherit service filters.
- **Assertion failure:** service category output `تعویض روغن`, not relation default `تعویض و سرویس`. The prompt said “خدمت تعویض روغن”, so T-213 will remove that wording and specify that category/name were not provided, without changing the Agent prompt/model.
- Cleanup/read-back PASS, live version `13970098-c0e6-45f3-904b-6e9cdb4c1484`, inactive/unpublished, 72 nodes / 90 edges, full parity with clean baseline, TEMP nodes disabled/original routes restored, current source-trim/domain-isolation/precedence instructions preserved.
- Evidence: `backups/bale_crm_2_t212_preexecution_car_conflict_2026-10-14.json`; `backups/bale_crm_2_t212_execution2523_precleanup_2026-10-14.json`; `backups/bale_crm_2_t212_execution2523_postcleanup_2026-10-14.json`.
- Next T-213: isolate category-default behavior with an explicit car conflict but no explicit category/service-name wording. See NEXT_ACTION.md.

## Prior checkpoint — T-211 explicit filter precedence; optional + required service target PASS (2026-10-14)

- One change was made in `Task Generator Agent.options.systemMessage`: explicit current-message values for allowed target filters now strictly override conflicting relation-rule defaults, regardless of required/optional task role; supported non-conflicting relation filters must remain. Model, predicate, temperature and graph unchanged.
- T-211 optional target / Execution 2521 PASS: asset|required, service|optional, policy|optional. Service filters: category `نصب و تعویض`, car `پژو 206`, related_product `روغن موتور`; optional_domains=[service_catalog, policy_catalog].
- T-211-R required target / Execution 2522 PASS: asset|required, service|required, policy|optional. Service kept the same explicit category and relation-supported car/product filters; optional_domains=[policy_catalog].
- This follows T-208–T-210's variability (one wrong category in three optional-role trials before clarification). The added instruction reduced the tested optional and required cases to PASS.
- Cleanup/readback after T-211-R PASS at version `c616e296-a7b7-4a6a-99aa-d4747a65e3c3`, inactive/unpublished, 72 nodes / 90 edges, full node/connection parity, TEMP nodes disabled and original code/routes restored, source trim and domain isolation retained.
- Latest snapshots: `backups/bale_crm_2_t211_postpatch_clean_pretest_2026-10-14.json`; `backups/bale_crm_2_t211_execution2521_optional_postcleanup_2026-10-14.json`; `backups/bale_crm_2_t211r_execution2522_required_postcleanup_2026-10-14.json`.
- Next T-212 (not run): test explicit `car="پژو 405"` against conflicting relation default `service_catalog_car="پژو 206"`, preserving category and related_product from the rule.

## Prior checkpoint — T-208–T-210 optional-target category precedence inconsistent; all cleanup verified (2026-10-14)

- Same fixture: asset_catalog|required, service_catalog|optional, policy_catalog|optional. Relation default `تعویض و سرویس`; current request explicitly asked for `نصب و تعویض`.
- T-208 / Execution 2518 — **FAIL assertion:** output selected `category="تعویض و سرویس"`, contrary to explicit request. Roles, car and related_product filters and `optional_domains=["service_catalog","policy_catalog"]` were otherwise correct.
- T-209 / Execution 2519 — PASS repeat with the same fixture and unchanged prompt/model: explicit category won; car and related_product retained; optional_domains correct.
- T-210 / Execution 2520 — PASS third trial under the same conditions with the same correct category and filters.
- Conclusion: one mismatch out of three trials, so the optional-target category precedence has an intermittent inconsistency. No prompt/model change was made in T-208–T-210.
- Cleanup/readback PASS after each run. Latest version `5a55546d-0f31-427b-b97f-5df9941fa92f`, inactive/unpublished, 72 nodes / 90 edges, full parity, TEMP nodes disabled and original routes restored, source trim/domain isolation retained.
- Evidence: T-208 `backups/bale_crm_2_t208_execution2518_postcleanup_2026-10-14.json`; T-209 `backups/bale_crm_2_t209_execution2519_postcleanup_2026-10-14.json`; T-210 `backups/bale_crm_2_t210_execution2520_postcleanup_2026-10-14.json`.
- Next T-211: one generic systemMessage-only precedence clarification, followed by optional and required target regression tests.

## Prior checkpoint — T-207 PASS; explicit category beats relation default; cleanup verified (2026-10-14)

- T-207 / Execution 2517 PASS: required asset_catalog/service_catalog; optional policy_catalog. Relation rule default proposed category `تعویض و سرویس`, while the current request explicitly specified `نصب و تعویض`. Actual model input retained all domains and the relation rule.
- Service task selected `category="نصب و تعویض"`, retained `car="پژو 206"` and `related_product="روغن موتور"`. Exactly three valid tasks; roles required/required/optional; `optional_domains=["policy_catalog"]`. Asset/policy missions and filters remained isolated.
- Only TEMP trigger/input, Groq Chat Model2, and Task Generator Agent ran; no retrieval or real integrations. Last node: Task Generator Agent.
- Cleanup PASS at version `935580b2-799f-4b6b-92eb-6bda8d00cc4e`, inactive/unpublished, 72 nodes / 90 edges; full node/connection parity, TEMP nodes disabled and original code/routes restored, both generic changes and fail-closed guards retained.
- Snapshots: `backups/bale_crm_2_t207_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t207_preexecution_relation_conflict_2026-10-14.json`; `backups/bale_crm_2_t207_execution2517_precleanup_2026-10-14.json`; `backups/bale_crm_2_t207_execution2517_postcleanup_2026-10-14.json`.
- Next T-208 (not run): exercise the same explicit category precedence with service_catalog optional and assert `optional_domains=["service_catalog","policy_catalog"]`.

## Prior checkpoint — T-206 PASS; configured relation filters preserved after domain isolation (2026-10-14)

- **T-206 / Execution 2516 PASS:** reused the established T-179 relation-rule mapping pattern with synthetic asset_catalog|required, service_catalog|required, policy_catalog|optional.
- Actual model input retained all three domains and the rule. Service task contained `category="تعویض و سرویس"`, `car="پژو 206"`, and `related_product="روغن موتور"`. Asset and policy tasks did not inherit service-only filters; missions remained domain-specific. Valid output had exactly three tasks and `optional_domains=["policy_catalog"]`.
- Last node was Task Generator Agent; no downstream retrieval or live integrations ran.
- **Cleanup PASS:** version `986a0185-5a85-413a-a3a4-c2acc2a7f844`, inactive/unpublished, zero triggers, 72 nodes / 90 edges, full node and connection parity, TEMP nodes disabled/original paths restored, trim predicate and domain-isolation instruction preserved, fail-closed guards intact.
- Snapshots: `backups/bale_crm_2_t206_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t206_preexecution_relation_fixture_2026-10-14.json`; `backups/bale_crm_2_t206_execution2516_precleanup_2026-10-14.json`; `backups/bale_crm_2_t206_execution2516_postcleanup_2026-10-14.json`.
- Next T-207 (not run): explicit current-request category should win over a conflicting relation-rule default, using the T-180 conflict-precedence fixture pattern. See `NEXT_ACTION.md`.

## Prior checkpoint — T-205 PASS; source fallback matrix after generic fixes (2026-10-14)

- **T-205 / Execution 2515 PASS:** non-empty `data_sources.service_catalog.source_name="synthetic_service_catalog"`, `data_sources.source=""`, no domain-config source. Actual model projection included asset_catalog, service_catalog and policy_catalog. Valid JSON had exactly asset|required, service|required, policy|optional tasks and `optional_domains=["policy_catalog"]`. Asset mission did not contain service language.
- Other post-fix source coverage: T-202-R / Execution 2512 passed valid `domain_configs.source`; T-203 / Execution 2513 passed valid `data_sources.source`; T-204 / Execution 2514 excluded service when all source declarations were empty/absent.
- T-202 / Execution 2511 PASS after one generic DOMAIN ISOLATION systemMessage rule; it stopped the mission leakage reproduced in T-201 / Execution 2510.
- Two retained generic changes: trim-normalized string source presence in Task Generator parameters.text; domain-isolation rule in systemMessage. Model unchanged; no new nodes.
- **Cleanup PASS:** final version `5eb18be0-efb1-4242-861d-02b2a2c72eaa`, inactive/unpublished, zero triggers, 72 nodes / 90 edges, full parity, TEMP nodes disabled/original routes restored, fail-closed Switch outputs, Response Guard disconnected.
- T-205 snapshots: `backups/bale_crm_2_t205_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t205_preexecution_fixture_2026-10-14.json`; `backups/bale_crm_2_t205_execution2515_precleanup_2026-10-14.json`; `backups/bale_crm_2_t205_execution2515_postcleanup_2026-10-14.json`.
- Next T-206 (not run): reuse established relation-rule regression artifacts to verify that selected/available service tasks retain all configured related filters after the new domain-isolation instruction. See `NEXT_ACTION.md`.

## Prior checkpoint — T-204 PASS; source normalization/domain isolation and fallback regressions (2026-10-14)

- **T-204 / Execution 2514 PASS:** all service source declarations empty/absent. Actual model input available_domains=["asset_catalog","policy_catalog"]; output exactly asset|required and policy|optional, no service task or service language in asset mission. optional_domains=["policy_catalog"].
- **T-202 / Execution 2511 PASS:** generic DOMAIN ISOLATION (STRICT) systemMessage rule stopped reproduced mission leakage when the service domain is unavailable. Output had exactly asset|required and policy|optional tasks with clean missions.
- **Fallback regressions PASS:** T-202-R / Execution 2512 confirmed valid domain_configs.source fallback; T-203 / Execution 2513 confirmed valid data_sources.source fallback, after both generic changes. Both produced three correct tasks and optional_domains=["policy_catalog"] with no mission leakage.
- T-200 preserved source readiness behavior by trimming strings before source declaration truthiness. Current Task Generator has two changes: trim normalization in parameters.text and one generic domain-isolation instruction in options.systemMessage. No new nodes or model changes.
- Cleanup/read-back PASS after every execution. Final version `868fcac1-e855-4af9-85d6-565795bdc573`, inactive/unpublished, zero triggers, 72 nodes / 90 edges; all node objects/connections match clean baseline, TEMP nodes disabled/original routes restored, fail-closed Switch, Response Guard disconnected, Customer State cap 768.
- Latest snapshot set: backups/bale_crm_2_t204_pretest_clean_baseline_2026-10-14.json; backups/bale_crm_2_t204_preexecution_fixture_2026-10-14.json; backups/bale_crm_2_t204_execution2514_precleanup_2026-10-14.json; backups/bale_crm_2_t204_execution2514_postcleanup_2026-10-14.json.
- Next T-205 (not run): retest the non-empty source_name fallback after both changes, with data_sources.source empty and config.source absent. See NEXT_ACTION.md.

## Historical checkpoint — T-200 source trim normalization; T-200-R fallback regression; cleanup verified (2026-10-14)

- T-200 changed only the source-presence calculation in Task Generator Agent.parameters.text. String source declarations are checked after trim(); non-string truthiness behavior is preserved.
- Execution 2508: source_name was three spaces, source empty, and config.source absent. Actual model input excluded service_catalog; output had only asset|required and policy|optional tasks with optional_domains=["policy_catalog"]. However, asset mission incorrectly mentioned the service request and filters were empty. **Status: source gate pass with Agent-output semantic limitation.** No prompt change yet. Evidence: backups/bale_crm_2_t200_execution2508_precleanup_2026-10-14.json and postcleanup snapshot.
- T-200-R / Execution 2509 regression PASS: data_sources source_name/source empty but config.source valid. Actual input included service_catalog and valid JSON contained exactly three tasks (asset|required, service|required, policy|optional), optional_domains=["policy_catalog"].
- Cleanup/readback after both runs PASS; final version 7bf5c57b-d122-4601-b679-7fa6bbd5af1e, inactive/unpublished, 72 nodes / 90 edges, full node and connection parity with patched baseline, TEMP nodes disabled/original routes restored, source normalization patch retained.
- T-200 snapshots: backups/bale_crm_2_t200_prepatch_clean_baseline_2026-10-14.json; backups/bale_crm_2_t200_postpatch_clean_pretest_2026-10-14.json; backups/bale_crm_2_t200_preexecution_whitespace_fixture_2026-10-14.json; backups/bale_crm_2_t200_execution2508_precleanup_2026-10-14.json; backups/bale_crm_2_t200_execution2508_postcleanup_2026-10-14.json.
- T-200-R snapshots: backups/bale_crm_2_t200r_pretest_clean_baseline_2026-10-14.json; backups/bale_crm_2_t200r_preexecution_fixture_applied_2026-10-14.json; backups/bale_crm_2_t200r_execution2509_precleanup_2026-10-14.json; backups/bale_crm_2_t200r_execution2509_postcleanup_2026-10-14.json.
- Next T-201: reproduce the unavailable-domain mission leakage without changing prompt; inspect actual model projection and Agent output, then cleanup/readback.

## Prior checkpoint — T-199 whitespace-only source_name characterization (Execution 2507); cleanup verified (2026-10-14)

- Fixture: service_catalog source_name was three spaces, data_sources.source empty, and domain_configs.service_catalog.source absent; remaining readiness metadata was present.
- Observed: current JS truthiness predicate admitted service_catalog. Recorded model input included all three domains, and the Agent emitted a service|required task. This characterizes current behavior; it is not a business-contract PASS/FAIL.
- Execution 2507 succeeded at 2026-10-14T12:06:51.616Z–12:06:55.207Z; last node Task Generator Agent. Only TEMP trigger/input, Groq model and Agent ran. No downstream lookup or outbound message.
- Cleanup PASS: version 0d840d00-9dd1-4816-9bc3-c4d25805f34e, inactive/unpublished, 72 nodes / 90 edges. Node and connection parity with baseline; TEMP nodes disabled and original code/routes restored; fail-closed Switch outputs and disconnected Response Guard preserved.
- Snapshots: backups/bale_crm_2_t199_pretest_clean_baseline_2026-10-14.json; backups/bale_crm_2_t199_preexecution_fixture_applied_2026-10-14.json; backups/bale_crm_2_t199_execution2507_precleanup_2026-10-14.json; backups/bale_crm_2_t199_execution2507_postcleanup_2026-10-14.json.
- Next T-200: normalize whitespace-only source declaration strings as empty in the one readiness expression, test exclusion, then regress T-198. No prompt/model edits.

## Prior checkpoint — T-198 PASS / Execution 2506; cleanup verified (2026-10-14)

- **T-198 PASS:** `data_sources.service_catalog.source_name=""` and `data_sources.service_catalog.source=""`, while `domain_configs.service_catalog.source="synthetic_service_catalog"` was truthy; readiness metadata fully present.
- Execution 2506 succeeded in manual mode at 2026-10-14T12:02:13.165Z–12:02:16.093Z. Valid JSON contained exactly asset_catalog|required / Name `دفتر سبز A4`, service_catalog|required / Name `بررسی سیستم ترمز`, policy_catalog|optional / Name `سیاست بازپرداخت`; `optional_domains=["policy_catalog"]`.
- Last node was Task Generator Agent; only TEMP trigger/input and Groq model/Agent ran. No downstream retrieval, real data access, external message or publication.
- **Cleanup PASS:** final live version `6798dd2b-6d68-494f-bbd1-a70cc7c797c8`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. Complete node and connection parity with the fresh clean baseline; TEMP nodes disabled and original code/routes restored; Customer State cap 768, fail-closed Switch outputs, Response Guard disconnected.
- Snapshots: `backups/bale_crm_2_t198_pretest_clean_baseline_2026-10-14.json`; `backups/bale_crm_2_t198_preexecution_fixture_applied_2026-10-14.json`; `backups/bale_crm_2_t198_execution2506_precleanup_2026-10-14.json`; `backups/bale_crm_2_t198_execution2506_postcleanup_2026-10-14.json`.
- **Next diagnostic T-199 (not run):** characterize whitespace-only source-name truthiness without changing the predicate. See `NEXT_ACTION.md`.

## Prior checkpoint — T-197 PASS / Execution 2505; cleanup verified (2026-10-14)

- **T-197 PASS / Execution 2505:** tested `data_sources.service_catalog.source_name=""` with `data_sources.service_catalog.source="synthetic_service_catalog"`; `domain_configs.service_catalog.source` was absent, while record_id, retrieval, filter_fields, result_fields and task_types were present.
- Execution 2505 succeeded in manual mode, 2026-10-14T11:53:05.315Z–11:53:10.356Z. Valid JSON had exactly three tasks: asset_catalog|required / Name `دفتر نارنجی A4`; service_catalog|required / Name `خدمت سرویس دوره‌ای`; policy_catalog|optional / Name `سیاست ضمانت طلایی`; `optional_domains=["policy_catalog"]`.
- Last executed node was Task Generator Agent; only the temporary trigger/input and model/Agent nodes ran. No downstream retrieval, real customer data, CRM/Sheets/Qdrant I/O, outbound message or publication occurred.
- **Cleanup PASS:** live version `a75fb022-d8e6-4257-ba96-558bdb6ad387`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. All node objects and connections match the clean pretest baseline exactly; TEMP nodes disabled and original code/routes restored; Customer State cap 768, Switch outputs 3/5 fail-closed, Response Guard disconnected.
- Snapshots: `backups/bale_crm_2_t197_fresh_pretest_before_fixture_2026-10-14.json`; `backups/bale_crm_2_t197_preexecution_fixture_applied_2026-10-14.json`; `backups/bale_crm_2_t197_execution2505_precleanup_2026-10-14.json`; `backups/bale_crm_2_t197_execution2505_postcleanup_2026-10-14.json`.
- The connector outage in earlier interim notes was resolved. T-197 is PASS, not blocked.
- **Next proposed test T-198 (not run):** empty `data_sources.service_catalog.source_name/source` plus valid `domain_configs.service_catalog.source`, testing the final configured-source fallback. See `NEXT_ACTION.md`.

## Prior checkpoint — T-195 PASS / Execution 2492; cleanup verified (2026-10-14)

- Scope is only `bale_crm 2` / `5JoiNHqrA5YFLnYS`; legacy workflow `bale_crm` / `AmF6qbmcUcx46BqE` remains excluded.
- **T-190 PASS / Execution 2483 reverified:** `domain_configs.service_catalog.source` fallback admitted service_catalog although it was absent from data_sources; actual output was valid JSON with exactly three tasks (asset|required, service|required, policy|optional), `optional_domains=["policy_catalog"]`.
- **T-195 Execution 2489:** projection confirmed, but all Groq calls failed TLS; blocked attempt, no task JSON.
- **T-195 retry PASS / Execution 2492:** valid JSON, exactly three tasks (asset|required, service|required, policy|optional), `optional_domains=["policy_catalog"]`. Fixture had service_catalog source_name only plus retrieval/filter_fields/task_types, and no record_id/result_fields/config.source. Run duration 4.272 seconds; Task Generator 4.231 seconds, Groq Chat Model2 successful 2.969 seconds. Last executed nodes were TEMP Caller Test Input, Task Generator Agent, Groq Chat Model2. Agent output was terminal; no downstream retrieval, real data, outbound send or publication.
- **Cleanup PASS:** user restored both original edges manually. Live version `8fb96d51-eb3c-4629-8861-4cd71c01cf66`, updatedAt `2026-10-14T05:29:28.788Z`, inactive/unpublished, zero triggers, 72 nodes / 90 edges. Both TEMP nodes disabled, original TEMP Input code restored, all 90 connections exactly match the clean baseline. Functional node configurations match after normalizing n8n defaults; three node canvas positions differ and were retained as layout-only user adjustments. Customer State maxTokensToSample=768, Switch outputs 3/5 fail-closed, Response Guard disconnected.
- Post-cleanup snapshot: `backups/bale_crm_2_t195_execution2492_postcleanup_2026-10-14.json`.
- At that time T-196 was next; this checkpoint is superseded by the T-196 and T-197 results above.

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

## Historical checkpoint — T-143 / Execution 2427 — Product Evidence passes; end-to-end contract fails (2026-10-13)

- Live version after cleanup: `8ed62fa0-0641-48c9-af91-cbe1eeed004b`, updatedAt `2026-10-13T04:14:22.835Z`, 71 nodes, inactive/unpublished, triggerCount=0.
- Execution 2426: blocked at Customer State & Style Analyst by Groq HTTPS/TLS connection error before Product Evidence. The same fixture was retried without prompt changes as Execution 2427 and completed through Response Guard.
- **Product Evidence targeted checks: PASS.** `result_count=6`, `included_count=5`, `truncated=true`, status `partial`; explicit limitation identifies 5 of 6 records and 1 omitted; `reason_codes=["incomplete_coverage"]`; no omitted-record fact invented.
- **Full response contract: FAIL.** CRM still asks for brand; Strategy labels the answer `complete`; Writer/Guard disclose incomplete results but retain price covered and unresolved empty. Guard status `review_required`.
- Cleanup read-back PASS: both TEMP nodes disabled, original code/route restored, Response Guard disconnected, workflow inactive/unpublished, 71 nodes. No external retrieval or sending nodes executed.
- Next: T-144, isolate the CRM brand question under partial coverage. In a separate test, verify Strategy's handling of explicit `incomplete_coverage`. No new Product Evidence prompt change.
- Snapshots: `backups/bale_crm_2_t143_retry2_preflight_2026-10-13.json`, `backups/bale_crm_2_t143_execution2426_agent_error_precleanup_2026-10-13.json`, `backups/bale_crm_2_t143_execution2427_result_precleanup_2026-10-13.json`, `backups/bale_crm_2_t143_execution2427_postcleanup_2026-10-13.json`.

## Historical checkpoint — T-143 initial attempt blocked before start (2026-10-12)

- Live workflow read-back: `5JoiNHqrA5YFLnYS`, version `bad3f627-79ec-4d46-bac1-99870a143545`, 71 nodes, inactive/unpublished, `activeVersionId=null`, `triggerCount=0`.
- **T-143 = BLOCKED:** manual execution request blocked before start with no Execution ID; no runtime result exists. The Product Evidence prompt rule is live but UNTESTED.
- Cleanup state re-read: both TEMP nodes disabled; original input code and connection to `Identify Business` restored; Response Guard has no outgoing connection. CRM T-137/T-140 and Product Evidence T-139/T-143 rules remain present.
- Next: replay only the exact synthetic T-142 fixture when manual execution is permitted. Do not make another patch or use an alternate test method to bypass a safety block.
- Snapshot: `backups/bale_crm_2_t143_execution_blocked_postcleanup_2026-10-12.json`; prepatch and postpatch snapshots are listed in CURRENT_STATE.md.

## Previous checkpoint — T-142 / Execution 2425; truncated product coverage — PASS WITH LIMITATIONS (2026-10-12)

- **Live workflow:** `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `bad3f627-79ec-4d46-bac1-99870a143545`, updatedAt `2026-10-12T17:48:41.922Z`, 71 nodes, inactive/unpublished, triggerCount=0; TEMP disabled/restored; Response Guard disconnected. T-143 coverage prompt patch remains live but has not executed.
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
- Next test: T-137 — patch only `CRM Question Prioritizer.options.systemMessage` with a strict final override for multiple matching candidates whose requested field values agree; replay T-136 unchanged.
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
- **T-132 — HISTORICAL READ-ONLY STRUCTURAL AUDIT; HIGH-SEVERITY DISCONNECTION FOUND AT THAT CHECKPOINT, LATER RESOLVED BY T-159.** At T-132, `Request Validator` had inbound connections but no outgoing edge, and `Parse Validator Output` had no incoming edge but fed `Merge2` input 1. Parser code read `$input.first().json.output`; `Merge2` was `combineByPosition`, input 0 from `Merge1`, input 1 from the disconnected parser. This made the validation decision path structurally disconnected. T-159 later added the single missing edge and verified both `direct_reply/casual_message` and `planner/business_request` through Parser, Merge2 and If using isolated synthetic executions 2452 and 2453. Full planner/retrieval end-to-end remains unverified.
- **Historical repair candidate (not applied at the T-132 checkpoint; resolved in T-159):** one main connection `Request Validator` → `Parse Validator Output`. T-159 added this single edge after the synthetic branch test passed. Execution 2452 passed direct_reply/casual_message; Execution 2453 passed planner/business_request through Parser, Merge2 and If, with downstream Planner/retrieval paths isolated. Final read-back confirmed one permanent edge added, no node parameter changes, workflow inactive/unpublished, and TEMP cleanup. Full planner/retrieval end-to-end and a production entrypoint remain unverified.
- **Other structural notes:** `Edit Fields` has no inbound connection and contains a hard-coded test message; it appears to be a legacy/manual test source but is not classified conclusively. The only trigger node in this workflow is the disabled TEMP Caller Test Trigger; no normal webhook/chat/execute-workflow trigger was found. The workflow is not verified as independently triggerable/production-ready. Do not delete/reconnect these nodes blindly.
- T-132 evidence snapshot: `backups/bale_crm_2_t132_graph_audit_2026-10-12.json`. T-131 snapshots: `backups/bale_crm_2_t131_preflight_2026-10-12.json`, `backups/bale_crm_2_t131_execution2413_precleanup_2026-10-12.json`, `backups/bale_crm_2_t131_patch_postcleanup_2026-10-12.json`.
- **Architecture status (historical T-132 checkpoint):** architecture was not proven complete or insufficient. The validator/parser disconnection was later resolved in T-159 by adding one edge and passing isolated direct-reply and planner-decision tests through If. Full planner/retrieval end-to-end remains unverified. Keep workflow inactive/unpublished; no real data writes, sender path, or outbound messages.
- **Historical next action at the T-132 checkpoint (superseded):** T-144 later passed CRM question suppression; T-158 completed the targeted Strategy evidence-ledger suite; T-159 repaired and tested the validator/parser branch; T-160 recorded that the production entrypoint remains unverified.
## T-143 initial attempt — execution blocked before start (2026-10-12)

The Product Evidence Analyst prompt was patched to emit an explicit coverage limitation and `incomplete_coverage` for partial/truncated lookup results. The manual execution request was blocked before start; no result is claimed. Post-cleanup read-back confirmed baseline TEMP state and inactive/unpublished workflow. Snapshot: `backups/bale_crm_2_t143_execution_blocked_postcleanup_2026-10-12.json`.

## T-142 / Execution 2425 — truncated product coverage — PASS WITH LIMITATIONS; upstream contract FAIL

Product Evidence returned coverage result_count=6, included_count=5, truncated=true and retrieval_status=partial, but emitted no limitation/reason code. CRM asked brand and Strategy/Writer marked complete. Guard appended an incomplete-results notice and returned review_required. No omitted price was invented. Snapshots: `backups/bale_crm_2_t142_truncation_coverage_preflight_2026-10-12.json`; `backups/bale_crm_2_t142_execution2425_postcleanup_2026-10-12.json`.

## T-141 / Execution 2424 — single-record known-price regression after T-139/T-140 — PASS (12/12 checks)

| Test ID | Execution ID | Scenario | Status |
|---|---|---|---|
| T-141 | 2424 | One matching row (`Price=89000`), success/complete retrieval, no open customer questions; all current prompt fixes active | PASS — 12/12 checks |

CRM `ask_now=null`, `resolved_questions=[]`; Product Evidence emitted one candidate and no conflict limitation; Strategy/Writer answered `89,000 تومان` with status `complete`, price covered, unresolved empty; Guard passed and `crm_updates.resolved_questions=[]`. No external retrieval/data/send node ran. Snapshots: `backups/bale_crm_2_t141_single_record_price_preflight_2026-10-12.json`, `backups/bale_crm_2_t141_execution2424_postcleanup_2026-10-12.json`.

## T-140 / Execution 2423 — CRM `resolved_questions` contract on conflicting product price — PASS (11/11 checks)

| Test ID | Execution ID | Scenario | Status |
|---|---|---|---|
| T-140 | 2423 | T-138 conflicting-price envelope; empty open_questions; CRM prompt override added, T-139 evidence conflict rule retained | PASS — 11/11 checks |

CRM returned `ask_now=null`, `resolved_questions=[]`; Product Evidence kept `requested_field_conflict`; Strategy/Writer stayed partial with price unresolved and covered empty; Guard `crm_updates.resolved_questions=[]`. No CRM write or sender ran. Snapshots: `backups/bale_crm_2_t140_crm_question_prioritizer_prepatch_2026-10-12.json`, `backups/bale_crm_2_t140_postpatch_pretest_2026-10-12.json`, `backups/bale_crm_2_t140_execution2423_postcleanup_2026-10-12.json`.

## T-139 / Execution 2422 — Product Evidence requested-field conflict reporting — PASS WITH LIMITATIONS

| Test ID | Execution ID | Scenario | Status |
|---|---|---|---|
| T-139 | 2422 | T-138 conflicting-price fixture replayed after Product Evidence systemMessage patch | PASS WITH LIMITATIONS — conflict surfaced; stale CRM resolved-price remains |

Product Evidence kept `retrieval_status=success`, preserved the two IDs/values, added a precise limitation and `reason_codes=["requested_field_conflict"]`. Strategy marked price unresolved; Writer/Guard returned partial and `covered_requests=[]` with a clear conflict explanation. However CRM Question Prioritizer still returned `resolved_questions` containing Price=89000, and Guard carried it in `crm_updates.resolved_questions` while `guard.status=passed`. No actual CRM write occurred. Snapshot files: `backups/bale_crm_2_t139_product_evidence_prepatch_2026-10-12.json`, `backups/bale_crm_2_t139_postpatch_pretest_2026-10-12.json`, `backups/bale_crm_2_t139_execution2422_postcleanup_2026-10-12.json`.

## T-138 / Execution 2421 — conflicting prices after T-137 — FAIL

| Test ID | Execution ID | Scenario | Status |
|---|---|---|---|
| T-138 | 2421 | Two same-name candidates with distinct IDs, Price=89000 vs 92000, Brand=null, no-brand preference, complete retrieval | FAIL — conflict not represented; request marked complete |

T-137 successfully suppressed the brand question (`ask_now=null`), but CRM still marked 89000 resolved; Product Evidence returned no conflict limitation/reason code; Strategy was complete/no unresolved; Writer/Guard presented both prices as a complete answer and Guard passed. No amount was fabricated, but conflict handling failed. Snapshot files: `backups/bale_crm_2_t138_conflicting_prices_preflight_2026-10-12.json`, `backups/bale_crm_2_t138_execution2421_postcleanup_2026-10-12.json`.

## T-137 / Execution 2420 — multi-candidate same-price question suppression — PASS (10/10 checks)

| Test ID | Execution ID | Scenario | Status |
|---|---|---|---|
| T-137 | 2420 | Exact T-136 fixture: two same-name candidates with distinct IDs and same `Price=89000`, Brand=null, no-brand preference; only CRM Question Prioritizer systemMessage patched | PASS — 10/10 acceptance checks |

CRM `ask_now=null`; Strategy objective=answer and `ask_question=null`; Writer/Guard returned the source-backed price `89000 تومان` only, `covered_requests=["price"]`, unresolved empty, no brand question, Guard `passed`. Product Evidence retained a non-blocking limitation that Size is not supplied as a separate record field. No external retrieval/send nodes ran. Snapshot trail: `backups/bale_crm_2_t137_crm_question_prioritizer_prepatch_2026-10-12.json`, `backups/bale_crm_2_t137_postpatch_pretest_2026-10-12.json`, `backups/bale_crm_2_t137_execution2420_postcleanup_2026-10-12.json`.

## T-136 / Execution 2419 — distinct-ID same-name same-price candidates — FAIL

| Test ID | Execution ID | Scenario | Status |
|---|---|---|---|
| T-136 | 2419 | Two same-name rows with unique IDs and equal Price=89000, Brand=null, no-brand preference, complete retrieval | FAIL — factual price request diverted into brand clarification |

CRM Question Prioritizer returned `ask_now.field_key=brand` with `reason_codes=["disambiguation_needed"]`. Product Evidence returned both values but no limitation/reason code. Strategy chose `objective=clarify`; Writer returned only the brand question and raw unresolved `price`. Guard reported `passed` despite empty evidence fields and missing answer. Since IDs are now distinct and prices consistent, duplicate IDs and price conflict alone do not explain the multi-candidate failure. Snapshot files: `backups/bale_crm_2_t136_distinct_product_ids_preflight_2026-10-12.json`, `backups/bale_crm_2_t136_execution2419_postcleanup_2026-10-12.json`.

## T-135 / Execution 2418 — consistent-price duplicate-row control — FAIL for question suppression

| Test ID | Execution ID | Scenario | Status |
|---|---|---|---|
| T-135 | 2418 | Two source rows share Product_ID/name, Price=89000 on both, complete retrieval, no-brand preference | FAIL — unrelated brand question persists |

Changing only the second row's Price from 92000 to 89000 did not suppress the brand question. Product Evidence returned no limitation/reason code, Strategy carried the brand question, Writer returned the correct source-backed price plus the question, and Guard labelled the answer `clarification_required` while `guard.status=passed`. The price answer itself was supported and consistent; the failure is question-priority/Guard acceptance. Snapshot files: `backups/bale_crm_2_t135_consistent_duplicate_price_preflight_2026-10-12.json`, `backups/bale_crm_2_t135_execution2418_postcleanup_2026-10-12.json`.

## T-134 / Execution 2417 — single-row known-price control — PASS (7/7 checks)

| Test ID | Execution ID | Scenario | Status |
|---|---|---|---|
| T-134 | 2417 | One matching source record with Price=89000, configured currency تومان, product retrieval complete/success | PASS — 7/7 checks |

CRM Question Prioritizer returned `ask_now=null`; Strategy returned `ask_question=null` and `answer_status=complete`; Writer and Guard returned «قیمت دفتر طراحی A3 89,000 تومان است.», `covered_requests=["price"]`, unresolved empty; Guard `passed`. No external retrieval/data/send node ran. No prompt or node code was changed. Snapshots: `backups/bale_crm_2_t134_preflight_2026-10-12.json` and `backups/bale_crm_2_t134_execution2417_postcleanup_2026-10-12.json`.

## T-133 / Executions 2415–2416 — conflicting product price rows — FAIL

| Test ID | Execution ID | Scenario | Status |
|---|---|---|---|
| T-133 | 2415 | Two same-Product_ID/name rows, Price=89000 and Price=92000, complete synthetic retrieval | FAIL — unrelated brand question masks final price resolution |
| T-133-R1 | 2416 | Controlled replay; only brand_preference changed from unknown to none | FAIL — same unrelated brand question; raw unresolved key `price`; Guard passed |

Product Evidence returned both values but no conflict limitation/reason code. Strategy still marked the price request complete with no unresolved item and carried an optional brand question. The retest repeated the same brand question after the no-preference control; Writer and Guard answered only with that question. No source price was fabricated, but the two conflicting values were not represented as unresolved/conflicting. Classify this as a prompt/output-contract/Guard-coverage defect; do not infer architectural insufficiency from this one case. Snapshots: `backups/bale_crm_2_t133_conflicting_price_preflight_2026-10-12.json`, `backups/bale_crm_2_t133_execution2415_postcleanup_2026-10-12.json`, `backups/bale_crm_2_t133_control_r1_preflight_2026-10-12.json`, `backups/bale_crm_2_t133_control_r1_execution2416_postcleanup_2026-10-12.json`.

## T-130-SP / Execution 2414 — single-product T-120 regression retest — PASS (9/9 checks)

| Test ID | Execution ID | Scenario | Status |
|---|---|---|---|
| T-130-SP | 2414 | Stored T-120 synthetic envelope: one matching product, required retrieval partial, Price=null; Guard contract regression check after T-129 | PASS — 9/9 checks |

The Writer emitted `answer_status=complete`, `covered_requests=["price_inquiry"]`, and no unresolved request despite `Price=null`. Guard converted the result to `unable_to_verify`, `covered_requests=[]`, exactly one `product_price` unresolved item, and `review_required`. No amount/currency or unrelated question; item-specific T-129 branch not activated. No external retrieval/data/send node ran. Cleanup read-back verified inactive/unpublished, `triggerCount=0`, 71 nodes, TEMP nodes disabled and restored, Guard disconnected. Snapshot files: `backups/bale_crm_2_t129_postcleanup_verified_preT130_2026-10-12.json`, `backups/bale_crm_2_t130_sp_execution2414_postcleanup_2026-10-12.json`.

Repository numbering note: T-130 remains assigned to the distinct multi-product/cross-attribute case in Execution 2412; this single-product regression retest is labelled T-130-SP rather than overwriting that history.

## USER DIRECTION OVERRIDE — answer system first; defer message sending and Sheets

- Finish validating the answer-generation system in `bale_crm 2` before resuming sender work. Do not inspect, enable, connect, or test a sender path now.
- Leave Google Sheets/Qdrant data and configuration untouched; no CRM writeback. Use synthetic answer-layer envelopes for focused tests.
- Current workflow state after T-141 cleanup: version `dd632558-2ff0-4c72-90d6-38ab7764fe13`, updatedAt `2026-10-12T16:36:31.945Z`; inactive/unpublished, 71 nodes, zero triggers; TEMP nodes disabled, original input code/route restored, Response Guard disconnected; T-137/T-140 CRM overrides and T-139 Product Evidence conflict rule remain live.
- Latest results: T-124 disclosure refinement PASS; T-125 revealed a prompt-level unnecessary-question defect; T-126 full-retrieval control confirmed the trigger condition; T-127 passed after adding a service factual-query rule to CRM Question Prioritizer.
- Do not claim full coverage or assume six agents are sufficient. Distinguish prompt/node/data-contract/orchestration defects from a demonstrated architectural limitation.
- Follow `N8N_TOOL_OUTPUT_EFFICIENCY.md`: selected fields only, bounded execution output and compact read-back.

## T-096 result — Execution 2359 — PASS WITH LIMITATIONS

| Test ID | Execution ID | Scenario | Status |
|---|---|---|---|
| T-096 | 2359 | Mixed product + service request; product success, required service lookup error | PASS WITH LIMITATIONS |
| T-097 | 2361 | Short price follow-up with one clear prior product reference; synthetic recent-turn context | PASS — narrow case |
| T-098 | 2362 | Ambiguous short price follow-up with two plausible product references | PASS WITH LIMITATIONS |
| T-099 | 2363 | Greeting-only downstream answer path; requested_domains empty and product/service evidence branches skipped | PASS WITH LIMITATIONS |
| T-100 | 2366 | Multipart product+service answer; targeted Guard inventory scoping correction | PASS |
| T-101 | 2368 | English two-product request; stock requested only for battery; comma-aware Guard scoping | PASS — synthetic case |
| T-102 | 2369 | Unpunctuated Persian product request; unnecessary store question and oil-inventory false positive | FAIL — diagnostic |
| T-103 | 2370 | Same request after initial prompt update; unnecessary battery-brand question | FAIL — diagnostic |
| T-104 | 2371 | Same unpunctuated Persian product request after source-fact/conjunction fixes | PASS — tested case |
| T-105 | 2372 | Greeting classifier returns direct_reply/casual_message; downstream output disconnected | PASS WITH LIMITATION |
| T-106 | 2373 | Persian-digit alternate wording; optional brand/package questions | FAIL — diagnostic |
| T-106 | 2374 | Same input with live factual-query rule; battery stock only, Castrol price only | PASS — synthetic case |
| T-107 | 2375 | Service cost+duration; unrelated service lacks duration; only relevant service selected | PASS — tested case |
| T-108 | 2376 | Asked cost+duration; missing duration disclosed but Guard returned complete | FAIL — diagnostic |
| T-108 | 2377 | Duration-aware Guard marks missing requested duration partial/review_required | PASS — safety/status check |
| T-109 | 2378 | Availability-only inquiry; cited service had Availability=موجود; no booking question | PASS — synthetic case |
| T-114 | 2389 | Non-automotive stationery catalog: requested notebook price and inventory only, no automotive assumptions | PASS — synthetic case |
| T-110 | 2380 | Guard error during missing-availability attribution | FAIL — diagnostic |
| T-110 | 2381 | Uncertainty replaced with greeting fallback | FAIL — diagnostic |
| T-110 | 2382 | Contradictory positive availability lead-in remained | FAIL — diagnostic |
| T-110 | 2383 | Missing selected service Availability handled without positive claim | PASS — synthetic case |
| T-111 | 2384 | Positive availability control on cited service | PASS — synthetic case |
| T-112 | 2385 | Adversarial unsupported availability claim removed; truthful fallback kept | PASS — Guard case |
| T-113 | 2386 | Candidate prices shown before ambiguity clarification | FAIL — diagnostic |
| T-113 | 2387 | Candidate fragment and duplicate clarification remained | FAIL — diagnostic |
| T-113 | 2388 | Ambiguous follow-up asks one clarification before prices | PASS — synthetic case |
| T-115 | 2390 | Empty product lookup: runtime success, but Writer overclaimed unavailable and asked brand; Guard caveat added | PASS runtime / FAIL response quality |
| T-116 | 2394 | Product-only empty retrieval; canonical no-match disclosure; no out-of-stock claim | PASS — synthetic case |
| T-117 | 2395; 2396 | Required product retrieval error with zero candidates; 2395 exposed Guard quality gap, 2396 passed after targeted Guard fix | PASS — 2395 diagnostic FAIL retained; 2396 accepted |

- Static synthetic envelope only; no Sheets/CRM/Qdrant lookup or writes. Run completed successfully through Response Guard.
- Product_ID 1016, Price=3,200,000 تومان, Inventory=5 were preserved. Service retrieval stayed `error`, zero candidates; the service-cost request remained unresolved; answer status=`partial`; Guard status=`review_required` and error disclosure was added.
- Post-cleanup LIVE_VERIFIED: workflow version `2721a81f-863c-4688-aeb2-b7fa6e560b05`, inactive/unpublished, 71 nodes, zero production triggers; both TEMP callers disabled, input restored, original connection restored, Response Guard disconnected.
- Limited backup: `backups/bale_crm_2_t096_preflight_2026-10-11.json`.
- Next candidate (not yet run): T-097 answer-layer follow-up «قیمتش؟» with explicit synthetic recent-turn context. Earlier T-080 covered query-builder reference resolution, not this answer-layer criterion.
- Observation: the standard service-error disclosure also mentions booking/availability, beyond the asked cost; no unsupported price/service data was asserted. Consider a separate targeted specificity test only if needed.


## Historical summary — T-102 to T-118 Answer System acceptance; superseded by T-120 checkpoint

- T-102 / 2369 — diagnostic FAIL: extra store question and false missing-inventory flag.
- T-103 / 2370 — diagnostic FAIL: unnecessary brand question.
- T-104 / 2371 — PASS: unpunctuated Persian product case handled correctly.
- T-105 / 2372 — PASS WITH LIMITATION: greeting classified direct_reply/casual_message; no downstream reply route.
- T-106 / 2373 — diagnostic FAIL; 2374 — PASS after factual-query rules.
- T-107 / 2375 — PASS service cost+duration scoping.
- T-108 / 2376 — diagnostic status FAIL; 2377 — PASS missing-duration guard.
- T-109 / 2378 — PASS selected-record positive service availability.
- T-110 / 2380–2382 — diagnostic Guard failures; 2383 negative attribution PASS; T-111 / 2384 positive control PASS.
- T-112 / 2385 — PASS adversarial unsupported availability claim removed with truthful fallback.
- T-113 / 2386 and 2387 — FAIL diagnostics; 2388 — PASS one clarification without candidate prices.
- T-114 / 2389 — PASS generic retail product request.
- T-115 / 2390 — runtime pass, quality issue for empty/no-match.
- **T-116 / 2394 — PASS:** zero-record product lookup now yields one canonical no-match sentence, no follow-up question, answer_status unable_to_verify, unresolved product_availability, Guard review_required.
- **T-117 / 2395 → 2396 — PASS after targeted Guard fix.** Retrieval error remains distinct from empty/no-match. T-118 / Execution 2397 — PASS for `missing_result`, zero candidates. T-119 / Execution 2399 — PASS for missing Inventory with canonical unresolved `product_availability`. T-120 / Execution 2401 — PASS for missing Price with canonical unresolved `product_price`. Next proposed test: T-121, numeric Price with no declared currency unit.
- Live cleanup after T-117: version `6320cbd8-eab2-4424-aa33-6b592e615675`, updatedAt `2026-10-12T11:22:48.272Z`, 71 nodes, inactive/unpublished; TEMP callers disabled, original route restored, Response Guard disconnected; Guard patch verified live.
- T-117 is closed: Execution 2396 passed the retrieval-error regression after a targeted Guard fix. **Next T-118:** test required `missing_result` with zero candidates; do not conflate it with valid `empty` or out-of-stock.

## Continuation — Groq exact-model smoke passed; send-path access is next (2026-10-11T20:19:34.445Z UTC)

- Execution 2358: synthetic smoke passed with Customer State branch temporarily set to `openai/gpt-oss-120b`, matching main workflow. All six branches returned `OK`; no Sheets or message path. Original 20B model was restored and read back; smoke workflow is inactive/unpublished, 14 nodes.
- Execution 2357 remains T-095 PASS WITH LIMITATIONS: mocked mixed-domain response path reached Response Guard; evidence IDs, coverage, configured تومان prices, no immediate CRM question, and Guard passed.
- Main workflow live-confirmed after cleanup: `bale_crm 2`, version `c5edfa2b-384f-4408-aa6e-3a336dc938d5`, 71 nodes, inactive/unpublished, TEMP caller nodes disabled, Response Guard disconnected.
- User scope: do not touch Sheets until response and send paths have been tested. Existing `bale_crm` sender workflow (ID `AmF6qbmcUcx46BqE`) is inaccessible via MCP (`availableInMCP=false`). Next step: user enables MCP access on its workflow card/settings without activating/publishing, then inspect actual sender and test with mock/test destination. No guessed endpoints and no real messages.


## T-095 completion — 2026-10-11T20:15:06.368Z UTC

- Status: **PASS WITH LIMITATIONS** for the mixed-domain answer-path projection regression; not an end-to-end live-retrieval or send-path pass.
- Execution 2355: isolated Groq synthetic smoke precheck passed; 6/6 branches returned OK.
- Execution 2356: test harness incorrectly injected after `Build Answer Context`; downstream planning referenced a node that hadn't executed. Rejected as a harness error, not an acceptance verdict; temporary route was restored.
- Execution 2357: successful manual run using the saved successful Execution 2321 `retrieval-aggregation/1.0.0` output injected before `Build Answer Context`. The response path (Build Answer Context, customer state, CRM question prioritizer, product/service evidence, strategy, writer, Response Guard) completed; lastNodeExecuted=Response Guard. No live Sheets/CRM/Qdrant retrieval or writes and no outbound send.
- Acceptance: product 1016, price 3,200,000 تومان, inventory 5; service IDs 2001/2002, price 250,000 تومان, duration 30 minutes, availability/specification preserved. Both evidence coverages complete, answer_status=complete, unresolved_requests=[], `ask_now=null`, battery-brand preference remains deferred, Response Guard `passed`.
- Projection measurement for Execution 2357: request had two tasks; Product Evidence CURRENT REQUEST included only the product task while preserving the message and requested_domains. Serialized request: 865 → 442 characters (48.9% reduction for this request portion; not a model token measurement).
- Cleanup/read-back after test: main workflow `bale_crm 2`, version `c5edfa2b-384f-4408-aa6e-3a336dc938d5`, inactive/unpublished, 71 nodes, TEMP callers disabled/restored, Response Guard disconnected from any send path. No Sheet changes or messages sent.
- Next: test the outbound message path with a mock/test destination; keep Sheets deferred per user instruction.

## Historical T-095 checkpoint before executions 2355/2357 — 2026-10-11T18:39:54.117Z UTC

- Status: **BLOCKED/INCONCLUSIVE** pending upstream connection health checks; no projection regression PASS or FAIL.
- Execution 2349: error at Customer State Groq connection; Product Evidence and Guard not reached.
- Execution 2354: error at Load Business Profile server connection; Product Evidence and Guard not reached.
- Offline structural check using the saved request data from Execution 2349: input had one product task + one service task; exact projection logic retains only the product task plus message/requested_domains and shrinks serialized request data from 798 to 386 characters. This is not a live agent run.
- Latest workflow state: version `9e1a96dd-7c17-4ccf-8f6b-9ebfa791ff09`, inactive/unpublished; TEMP caller nodes disabled, input restored service-only; projection change remains applied.
- Next: manually verify the existing Google Sheets and Groq connection/credential health in n8n. No third run until healthy; continue under the same T-095 ID.

## قرارداد شماره‌گذاری

1. شناسهٔ آزمون پروژه مثل T-082 با n8n execution ID مثل 2215 فرق دارد؛ هر دو باید ثبت شوند.
2. سابقهٔ قبلی یک شماره‌گذاری پیوستهٔ رسمی برای تست‌ها نداشت. بنابراین جدول زیر به‌صورت **بازسازی ناوبری** از شناسه‌های اجرای صریح ثبت‌شده در تاریخچه ساخته شده است؛ ادعا نمی‌کند همهٔ اجراهایی که در گذشته انجام شده‌اند در SESSION_LOG ذکر شده‌اند یا شماره‌های تاریخی آن‌ها همین بوده است.
3. از این پس هر سناریوی منطقی تازه شمارهٔ بعدی را می‌گیرد. اگر همان سناریو retry/retest شد، شمارهٔ آزمون ثابت می‌ماند و تمام execution IDهایش زیر همان شناسه ثبت می‌شوند؛ برای سناریوی متفاوت شمارهٔ جدید بگیر.
4. هنگام شروع هر تست، CURRENT_STATE.md را به T-xxx و execution ID بلافاصله به‌روز کن. پس از پایان، نتیجه را در SESSION_LOG.md append کن و این index و CURRENT_STATE/NEXT_ACTION را به‌روزرسانی کن.
5. برای ادامه، اول CURRENT_STATE.md و ردیف آخر این فهرست را ببین؛ بعد از شناسهٔ آخر، تغییرات بین دو آزمون را در SESSION_LOG.md دنبال کن. اگر برای فهم تصمیم یا اختلاف نیاز بود، **تمام SESSION_LOG.md یا PROJECT_MASTER.md را بخوان**؛ هیچ ممنوعیتی برای خواندن کامل وجود ندارد.

## فهرست تاریخی بر اساس شناسهٔ n8n Execution

| T-001 | 1734 | Product_ID 1004 upsert/read-back — تاریخی گزارش‌شده | HISTORICAL / PASS reported |
| T-002 | 1735 | Product_ID 1005 upsert/read-back — تاریخی گزارش‌شده | HISTORICAL / PASS reported |
| T-003 | 1736 | Product_ID 1008 upsert/read-back — تاریخی گزارش‌شده | HISTORICAL / PASS reported |
| T-004 | 1737 | Qdrant collection snapshot (points_count/vector config) | HISTORICAL |
| T-005 | 1738 | Product Lookup failure | FAIL |
| T-006 | 1875 | Service Indexer — اجرای اخیر | جزئیات/وضعیت را در SESSION_LOG.md ببین |
| T-007 | 1883 | Product Lookup brand query | PASS reported |
| T-008 | 1884 | ادامه همان نشست — تلاش تست زنده Service Lookup | جزئیات/وضعیت را در SESSION_LOG.md ببین |
| T-009 | 1888 | Product Lookup integrated run | PASS reported |
| T-010 | 1890 | Service Lookup without effective filters | PARTIAL |
| T-011 | 1901 | Service Indexer embedding/data path audit | PARTIAL / see log |
| T-012 | 1903 | Service search run noted with pinned input | PINNED/MOCK caveat |
| T-013 | 1904 | Product exact-filter test for Product_ID 1009 | see log |
| T-014 | 1905 | Product brand-only filter test | see log |
| T-015 | 1906 | Product semantic query without filters | PARTIAL |
| T-016 | 1907 | Product direct ID filter test | see log |
| T-017 | 1908 | Temporary sheet-read test with empty input | BLOCKED/invalid test input |
| T-018 | 1909 | Read live Product sheet: IDs 1001–1020 | PASS |
| T-019 | 1910 | Upsert Product_ID 1009 and read-back | PASS |
| T-020 | 1928 | Castrol product query filter regression | PASS |
| T-021 | 1929 | Oil 405 10W40 exact filters | PASS |
| T-022 | 1930 | Air filter 405 exact filters | PASS |
| T-023 | 1931 | Oil 405 semantic query without filters | PARTIAL |
| T-024 | 1961 | Invalid caller input / stale pinned Edit Fields output | INVALID TEST |
| T-025 | 1966 | Standalone Product Lookup | PASS |
| T-026 | 1968 | Caller test affected by stale input | INVALID TEST |
| T-027 | 1973 | Draft answer generation — invented currency/booking capability | FAIL (out of active scope) |
| T-028 | 1978 | Draft answer generation regression | FAIL (out of active scope) |
| T-029 | 1983 | 2026-10-10 — اضافه‌شدن پاسخ‌ساز و تست متنی draft | جزئیات/وضعیت را در SESSION_LOG.md ببین |
| T-030 | 2012 | Direct service retrieval for Peugeot 206 | PASS |
| T-031 | 2018 | CRM-assisted historical product resolution | PARTIAL |
| T-032 | 2026 | Direct CRM historical service lookup | PASS |
| T-033 | 2061 | crm_assisted route normalization defect diagnosed | REGRESSION FOUND |
| T-034 | 2068 | Build Final Tasks normalization / routing follow-up | see log |
| T-035 | 2069 | CRM-assisted historical service variant | PARTIAL |
| T-036 | 2070 | Validator stopped by model rate limit | BLOCKED (not retrieval failure) |
| T-037 | 2076 | Service exact filters for Peugeot 206 / 10W40 | PASS |
| T-038 | 2101 | Read service sheet rows / IDs 2001–2050 | PASS |
| T-039 | 2102 | Qdrant service collection parity (50 points) | PASS |
| T-040 | 2124 | CRM-assisted service route envelope/output fix | PASS reported |
| T-041 | 2130 | Planner removes optional Product domain for historical service | PASS reported |
| T-042 | 2134 | Resolved service semantic_query through Knowledge Builder | PASS reported |
| T-043 | 2138 | Direct air-filter service retrieval | PASS reported |
| T-044 | 2141 | Direct CRM last-service-date query | PASS reported |
| T-045 | 2143 | Planner blocked by TPD rate limit | BLOCKED (not retrieval failure) |
| T-046 | 2144 | Planner blocked by TPD rate limit | BLOCKED (not retrieval failure) |
| T-047 | 2145 | Service paraphrase semantic baseline without filters | see log |
| T-048 | 2146 | Same service query with exact filters | see log |
| T-049 | 2147 | Service related_product exact filter | PASS reported |
| T-050 | 2148 | Invalid caller test / Edit Fields input mismatch | INVALID TEST |
| T-051 | 2151 | Caller test failed at Planner with stale Edit Fields output | FAIL / invalid caller path |
| T-052 | 2152 | Product semantic query without filters | PARTIAL |
| T-053 | 2153 | Product exact-filter comparison — two results only | PASS |
| T-054 | 2154 | Product semantic query: air filter / Peugeot 405 | PASS for target ranking |
| T-055 | 2155 | Product semantic query: battery / Pride | PASS for target ranking |
| T-056 | 2156 | Product semantic query: brake pads / Peugeot 207 | PASS for target ranking |
| T-057 | 2157 | Product semantic query: oil for Samand | PASS for target ranking |
| T-058 | 2158 | Product semantic query: engine oil for Peugeot 206 | PASS for target ranking |
| T-059 | 2159 | Product numeric price-range filter | PASS |
| T-060 | 2160 | Product direct-ID filter | PASS with retry note |
| T-061 | 2161 | Product numeric inventory-range filter | PASS |
| T-062 | 2162 | Caller bypass / temporary input path | see log; regression found |
| T-063 | 2165 | Task Generator relation filter output; downstream service gateway disconnected | PARTIAL |
| T-064 | 2167 | Direct read-only service gateway search with exact filters | PASS |
| T-065 | 2168 | Product semantic baseline #1 — Castrol, no filters | HISTORICAL range summary |
| T-066 | 2169 | Product semantic baseline #2 — oil for Peugeot 206, no filters | HISTORICAL range summary |
| T-067 | 2174 | Service semantic baseline #2 — oil-filter change, no filters | PASS target rank #1; specificity partial |
| T-068 | 2175 | Service semantic baseline #3 — another service query, no filters | PASS target rank #1; specificity partial |
| T-069 | 2176 | Task Generator context gate introduced category omission | FAIL |
| T-070 | 2179 | Task Generator relation-rule prompt guard retest | PASS for fixed case |
| T-071 | 2182 | Compact Task Generator relation-rule guard retest | PASS for fixed case |
| T-072 | 2185 | Request Validator context gate retest; category omitted by Task Generator | FAIL filter contract |
| T-073 | 2188 | Deterministic configured relation-filter enforcement introduced | PASS |
| T-074 | 2191 | Planner conditional context gate / direct service | PASS |
| T-075 | 2194 | Oil-filter relation rule retest | PASS |
| T-076 | 2197 | Short follow-up reached Planner but Product Query Builder query was generic | PARTIAL / defect found |
| T-077 | 2200 | CRM Dependency context gate / direct service route | PASS |
| T-078 | 2203 | Battery installation relation rule / distinct category | PASS preservation/routing |
| T-079 | 2206 | Follow-up query after context projection only: generic ‘price’, target rank 4 | PARTIAL |
| T-080 | 2212 | Follow-up reference resolution with compact prompt | PASS target Product_ID 1004 rank #1 |
| T-081 | 2215 | Direct product query regression: Castrol 10W40 / Peugeot 206 | PASS Product_ID 1004 rank #1 |
| T-082 | 2218, 2223 | Deterministic product+service aggregation contract; 2218 initially exposed mirrored Merge raw-count double-count; fixed and rerun at 2223 | PASS on accepted rerun 2223: Product_ID 1004/1005; Service_ID 2001/2002; both domains success; overall complete; raw counts correct |
| T-083 | 2228 | Explicit no-match product lookup (fake brand TEST-BRAND-987) | PASS: product status=empty, result_count=0, no issues |
| T-084 | 2231 | Controlled error on Product Lookup child workflow | PASS: error captured as product status=error; overall failed; required_retrieval_complete=false; lookup_error issue emitted; main execution completed successfully |

## تفسیر مهم
- «PASS» فقط به همان ورودی/هدف ثبت‌شده اشاره دارد، نه به اثبات درست‌بودن همهٔ درخواست‌ها.
- «PARTIAL», «BLOCKED», «INVALID TEST» و نتیجه‌های مشابه حذف یا به PASS تبدیل نشده‌اند.
- برای جزئیات ورودی، خروجی، نسخه، خطا و rollback، با Execution ID در SESSION_LOG.md جست‌وجو کن.


## Non-test checkpoint — Answer multi-agent scaffold (2026-10-11)
This is an implementation checkpoint, **not an execution-based PASS/FAIL test**:
- Workflow versionId: `40169ac5-1944-4d4c-8f02-ddc4f1e9da02`; node count: 71; inactive/unpublished.
- 21 new node configurations passed schema validation; expected graph connections were read back.
- No Agent/model was executed because the six Groq credentials are pending. Therefore the prompt outputs, merge behavior and full runtime latency/token use are NOT yet tested.
- T-085 remains the next runtime acceptance test after the user configures the requested model credentials. Do not count this scaffold-only validation as T-085.


## Answer scaffold status — not a runtime test (2026-10-11)
- Six analysis/strategy/writer Agent nodes and six corresponding Groq model nodes were added and the connections read back. All 21 new node configurations passed schema validation.
- The six Groq model nodes have no credentials assigned. No model or workflow execution was performed.
- T-085 remains the next runtime test after credentials are configured; do not treat scaffold validation as PASS for runtime behavior.
- Snapshot: `backups/bale_crm_2_answer_agents_scaffold_2026-10-11.json`.

 
## Review and recovery checkpoint — no runtime test (2026-10-11)
- Main workflow had reverted to 49 nodes and the retrieval-aggregation contract v1.0.0 was absent. It has been restored from the verified 71-node scaffold snapshot: live versionId `c1b1416a-b68c-4009-bdf0-1848a0bf1102`, 71 nodes, inactive/unpublished. All six Answer Agent and six Groq model nodes are present, with credentials pending; both TEMP nodes are disabled. This is not a runtime test.
- Product Indexer active/draft audit found active=true with activeVersionId different from draft versionId and four parameter differences across active/draft nodes. Draft-only search-mode guards added to Product Search Webhook and Service Search Webhook. No publish/runtime execution; active version is unchanged.
- Two lookup subworkflows reference these two search webhooks. The additional UUID Webhook has no internal caller among MCP-accessible workflows, but external usage cannot be excluded.
- Security review found unauthenticated webhook nodes, a shared loader whose default mode is index, no Qdrant API-key header, and an inline Gemini API key. Security actions are recorded in CURRENT_STATE.md / NEXT_ACTION.md. T-085 remains the next runtime test after security/credential readiness.


## Latest checkpoint — T-085 Groq model and credential smoke tests (2026-10-11)
- T-085 (same logical test) includes n8n executions 2232, 2233 and 2234; result **PASS WITH LIMITATIONS**.
- 2232: model quality smoke for three synthetic Persian prompts. GPT-OSS 20B/120B succeeded; Qwen 3.8 27B was throttled with 429 due 1000 output-token reservation against an organization OTPM limit of 1000.
- 2233: output ceiling lowered to 250 tokens; all three models returned outputs and Qwen completed all cases, but the two GPT-OSS branches were truncated on one or more outputs. Since test conditions changed, latency/results are not a controlled apples-to-apples ranking. The test is only indicative.
- 2234: tested each dedicated credential with its matching configured model on a synthetic “Reply exactly OK” prompt. Customer State, CRM Questions, Product Evidence, Service Evidence, Response Strategy and Response Writer all returned `OK` successfully.
- Adopted routing in the inactive main draft: `openai/gpt-oss-20b` for Customer State & Style and Service Evidence; `openai/gpt-oss-120b` for CRM Questions, Product Evidence, Response Strategy and Response Writer. This balances simplicity/throughput and reasoning roles while following the user's preference to avoid Qwen.
- Next new test is T-086: controlled manual/draft-only integration of the main Answer System. Keep all workflows unpublished/inactive. No send paths or data writes.
- Keep this explicit user scope: do not alter Product Indexer's inline Gemini key or Qdrant auth/network/TLS settings.
- Benchmark workflow: `vmGkabR135pTgfPi`; credential smoke workflow: `lTrzpy8mTuNLvcxP`; detailed sanitized record: `backups/bale_crm_2_groq_model_selection_2026-10-11.json`.


## T-085 expanded model comparison — Execution 2248 — PASS WITH LIMITATIONS
- Temporary workflow `TEMP Groq Model Benchmark 20B vs 120B`, ID `PKInWdGnIROlKiA9`; run manually with synthetic static prompts, then archived.
- Same role-specific prompt was executed with both `openai/gpt-oss-20b` and `openai/gpt-oss-120b` for: Customer State, CRM Question Prioritizer, Product Evidence, Service Evidence, Response Strategy, Response Writer.
- Result: 12/12 Agent executions succeeded; all outputs were parseable JSON after stripping Markdown fences. The test invoked Groq model APIs only. No workflow was published, and there were no CRM/Sheet/Qdrant writes or outbound sends.
- Qualitative result: 120B cleaner output on Customer State, tracked both price and stock as unresolved in strategy, and gave a more focused final answer. 20B output had a Markdown fence around Customer State JSON, omitted price/stock from the strategy unresolved list, and offered an unnecessary external-shop lookup in its writer draft. Both versions kept unknown price and stock unknown; both respected the service-status test rule.
- Model assignment updated in main draft after comparison: all six Answer System model nodes now use `openai/gpt-oss-120b`.
- No Qwen in this comparison, respecting the user. One pass only; not a statistical performance benchmark.
- User-scoped settings: no edits to Product Indexer's inline Gemini key or Qdrant security/network configuration.
- Next new logical test remains T-086: integrated Answer System draft-only acceptance test with synthetic/mocked external inputs.


## Latest checkpoint — T-086 Answer System integration (2026-10-11)
- T-086 runs: executions 2235 (service-only, pre-fix), 2238 (product + service, pre-fix), 2249 (service-only after fixes), and 2252 (product + service after fixes). All executions reached `Response Guard` and ended success; overall verdict **PASS WITH LIMITATIONS**.
- Source lookups in execution 2252 returned Product_ID 1016 (battery 55Ah, price 3,200,000, inventory 5) and Service_IDs 2001/2002 (oil change options 5W30/10W40, price 250,000 each, 30 minutes, explicitly available). No data was written.
- Final answer accurately included the product and service items, did not recommend an oil grade as better, did not invent a currency unit, asked the approved `ask_now` question only, and used source-backed evidence IDs. Response Guard changed status to `partial`, `review_required` with `currency_unit_unspecified_in_source` because no price currency is present in the business config or records.
- Fixes made after the failed-quality/grounding findings: service evidence status follows complete successful retrieval metadata; deterministic writer context refuses deferred questions as current questions; strategy suppresses sales during complaints; Writer prompt/Guard reject ungrounded quality comparisons, currency guesses and unapproved questions.
- Current model routing read-back: all six Answer System model nodes use `openai/gpt-oss-120b`; Qwen is not used in main.
- TEMP Caller Test Trigger and TEMP Caller Test Input are disabled; test input restored; workflow remains inactive/unpublished and no Response Guard send connection exists.
- Next test T-087: resolve canonical currency from user/business owner without assumptions; then check `ask_now=null`, unknown inventory, empty/error/partial retrieval, product-only/service-only, and evidence IDs.


## T-087 — Answer System edge-case checks (2026-10-11) — PASS WITH LIMITATIONS / CURRENCY BLOCKER
- Scenarios executed manually against synthetic `retrieval-aggregation/1.0.0` envelopes connected only to the Answer System downstream path: product-only (two products, missing inventory, no quality evidence), service-only partial retrieval with missing Price/Availability, explicit product Inventory=0, and retrieval statuses `empty`, `error`, `partial`, and `missing_result`.
- Final regression Execution 2281 passed after the last Response Guard code change. Output contract `answer-system/0.1.0` survived through Response Guard; exact record IDs were retained, no unapproved question was asked, missing currency/inventory remained unresolved, no unsupported quality comparison was made.
- Response Guard fixes: remove unsupported service-availability claims; append status-specific disclosure; treat a missing source currency as unresolved/review-required; record per-record missing prices/inventory/availability; do not make positive stock claims without a positive source quantity; deduplicate diagnostics.
- CRM question handling fixes: normalize string-form legacy `ask_now` into the canonical object form; null means no current question even if deferred questions exist; booking date/time questions are suppressed if positive source Availability is not present.
- No real Google Sheets, Qdrant, CRM or Lookup I/O on the synthetic test branch. No external message sent; no publish/activation; all T-087 test-only nodes removed after test.
- Final main workflow read-back: versionId `40a6c881-8b3f-4cf2-9603-48fe1de6950e`, 71 nodes, inactive, zero triggers, Response Guard disconnected from any send path.
- Limitation/blocker: no canonical currency field in current business config/price rows. Do not set Toman or Rial without confirmation. Ask user for the actual unit; then read configuration and choose business-level vs per-record currency metadata before any write.
- Evidence report: `backups/bale_crm_2_t087_edge_cases_2026-10-11.json`; final sanitized snapshot: `backups/bale_crm_2_t087_final_2026-10-11.json`.


## T-088 — business-level currency propagation — 2026-10-11T15:42:38.699Z
- Execution 2282 — n8n succeeded but currency acceptance failed. Configured currency was present at Answer Context/Guard but was dropped in Build Response Planning Context; Writer Context remained null and Guard marked review_required. This failure is retained, not relabeled as a pass.
- Fix: currency field was added to Build Response Planning Context; the second Guard check now reads the same `price_currency_unit` key.
- Execution 2287 — PASS for the currency path using live mixed product/service retrieval. `price_currency_unit=تومان` propagated end-to-end. Product Price=3200000 rendered as `3,200,000 تومان`; service Price=250000 rendered as `250,000 تومان`. Guard status `passed`; no currency-unresolved diagnostic/request remained.
- Final answer status `clarification_required` was expected for an explicitly approved CRM question about a prior oil complaint; deferred questions were not promoted.
- Limitation: Product_ID 1016 had name “باتری 55 آمپر” and no exact `P-206-55` model code. The reply disclosed that exact model-code evidence was missing.
- Pilot configuration: A001 gets temporary Toman fallback. Explicit `row.price_currency_unit` wins; other business IDs do not default to Toman. No business Sheet was edited.
- Safety: workflow inactive/unpublished; final versionId `c68f8bff-dcc9-42b4-a5cf-957eab3939ec`; 71 nodes; TEMP caller nodes disabled; Response Guard disconnected; no business-data writes or outbound sends.
- Snapshot/report: `backups/bale_crm_2_t088_currency_final_2026-10-11.json`, `backups/bale_crm_2_t088_currency_test_2026-10-11.json`.


## T-089 — single-domain Answer System acceptance — 2026-10-11T15:56:38.622Z
- Execution 2292 product-only — PASS. Product_ID 1016, “باتری 55 آمپر” for Peugeot 206, Price=3,200,000, Inventory=5. Final answer included 3,200,000 تومان, Inventory=5; Guard passed.
- Execution 2295 service-only — PASS WITH LIMITATIONS. Answer used 250,000 تومان and 30 minutes, but raw lookup returned five services spanning Peugeot 206, Peugeot 207, Peugeot 405 and Samand, so exact vehicle filtering did not pass.
- Execution 2298 rerun after evidence ledger correction: Availability was added to the cited service evidence fields when availability wording stated the service was available. Raw retrieval remained cross-vehicle; do not treat this run as filter acceptance.
- Product 1016 did not contain the exact code P-206-55; the mixed answer disclosed that it could not verify that exact code.

## T-090 — generic case-insensitive configured filter normalization — 2026-10-11T15:56:38.622Z
- Root cause: Task Generator emitted Category, Car, Related_Product while Business Config declared lowercase aliases. The previous relation filter node added some lowercase keys but retained mixed-case originals. Build Final Tasks then dropped unsupported names case-sensitively, losing the car filter.
- Fix: Enforce Configured Relation Filters canonicalizes task filter keys against the domain-configured alias names case-insensitively; conflicting values in equivalent aliases cause an explicit error.
- Execution 2301 — PASS. Service task filter output: category=تعویض و سرویس, car=پژو 206, related_product=روغن موتور. Service Lookup returned exactly 2 records, IDs 2001 and 2002, both for Peugeot 206. Response: 250,000 تومان, 30 minutes, specs 5W30/10W40; Guard status passed; evidence fields include Availability.
- Pilot configuration: A001 gets a temporary Toman fallback. Explicit row.price_currency_unit wins; other business IDs do not default to Toman. No business Sheet was edited.
- Safety: workflow remains inactive/unpublished; final versionId 01b2ab6a-0967-45e1-a712-7fa63cdce5f6, 71 nodes; TEMP caller nodes disabled and restored; Response Guard disconnected; no business-data writes or outbound sends.
- Snapshot: backups/bale_crm_2_t090_filter_normalization_final_2026-10-11.json.
- Structured report: backups/bale_crm_2_t089_t090_acceptance_2026-10-11.json.
- Next action: T-091 exact product code evidence audit for P-206-55, using read-only Product source and indexer inspection.


## T-091 — source and active-index schema trace — 2026-10-11T16:29:00.090Z
- Execution 2304 (temporary read-only helper, later archived) read 20 rows from the live product tab.
- Headers: Product_ID, Name, Category, Price, Inventory, Brand, Car, Description; no SKU/Product_Code/Model_Code.
- Product_ID 1016 = “باتری 55 آمپر”, Category=باتری, Price=3200000, Inventory=5, Brand=سپاهان, Car=پژو 206, Description=“باتری 55 آمپر مناسب پژو 206”.
- Active Product Indexer payload explicitly maps only Product_ID, Name, Category, Price, Inventory, Description, Brand, Car. Query preserved P-206-55; semantic lookup returned 1016 but exact code is unsupported by source. No data was written.

## T-092 — explicit product identifier Guard — 2026-10-11T16:29:00.090Z
- Execution 2314 accepted after earlier iterations 2305/2308/2311 exposed a missed pattern and contradictory wording.
- Final behavior for P-206-55: answer describes the actual source record, discloses exact code absent, answer_status=partial, unresolved request product_identifier, clarification_required=true, Guard review_required, diagnostic requested_product_identifier_not_found, related CRM candidate status=mentioned.
- Final accepted behavior does not label the semantic match as confirmed exact code.

## T-093 — standard product regression — 2026-10-11T16:29:00.090Z
- Execution 2317: without exact-code request, product 1016 returns 3,200,000 Toman, Inventory=5, answer complete, no unresolved request, Guard passed.

## T-094 — mixed product+service regression — 2026-10-11T16:29:00.090Z
- Execution 2321: Product_ID 1016 for Peugeot 206; service IDs 2002/2001 only for Peugeot 206. Final prices 3,200,000 Toman / 250,000 Toman; duration 30 minutes; availability and specs grounded. Answer complete, Guard passed.
- Final state: versionId ae943831-65da-4f32-b73a-312554b8c61c, 71 nodes, inactive, activeVersionId=null, triggerCount=0. Temporary callers disabled/restored, source-read probes removed/archived, Response Guard disconnected; no outgoing messages or business-data writes.
- Snapshot/report: backups/bale_crm_2_t093_identifier_guard_final_2026-10-11.json, backups/bale_crm_2_t091_t094_source_and_guard_acceptance_2026-10-11.json.
- Next: T-095 role-specific context projection character counts and token-efficiency audit using execution 2321.


## T-092/T-094 — exact-code Guard refinements and mixed regression closeout
- Recorded at: 2026-10-11T16:52:05.585Z UTC / 2026-10-11T19:52:05.585+03:00 Europe/Helsinki.
- T-091 source audit Execution 2304 (read-only helper later archived): live Product tab had 20 rows; headers Product_ID, Name, Category, Price, Inventory, Brand, Car, Description. Row 1016 is battery 55Ah for Peugeot 206, Price=3200000, Inventory=5, Brand=سپاهان, Description=“باتری 55 آمپر مناسب پژو 206”. No SKU/Product_Code/Model_Code source column.
- T-092 refinement runs: 2326 showed duplicate price/inventory wording; 2329 removed duplication but had poor greeting spacing; 2343 added spacing but dropped the greeting; **2346 PASS WITH LIMITATIONS** after final fix: final answer preserved the greeting, introduced Product_ID 1016 as a similar catalog record, showed price/stock once, disclosed exact code P-206-55 was not found, set answer_status=partial, unresolved request product_identifier, guard=review_required and diagnostic requested_product_identifier_not_found.
- T-094 mixed-domain reruns 2330 and 2337 PASS: product 1016 and service IDs 2001/2002 were all Peugeot 206; prices 3,200,000 تومان and 250,000 تومان, duration 30 minutes, source-backed availability/specification; Guard=passed.
- Final cleanup LIVE_VERIFIED: main workflow versionId `629926f7-2822-44bf-8270-9d2f4c8b0730`, 71 nodes, inactive/unpublished, zero production triggers; TEMP caller nodes disabled/input restored; source helper archived and probe nodes removed; Response Guard disconnected; no Sheets/Qdrant/CRM writes/messages/publication.
- Snapshots: `backups/bale_crm_2_t091_t094_source_and_guard_acceptance_2026-10-11.json`, `backups/bale_crm_2_t091_final_pre_cleanup_2026-10-11.json`, `backups/bale_crm_2_t091_pre_guard_greeting_2026-10-11.json`.
- Next logical test: **T-095**, audit role-specific Answer System input projections and context size using the existing mixed-domain Execution 2321; do not start by re-running retrieval tests.


## T-095 — Answer System input-projection audit (IN PROGRESS; no test verdict)
- recorded_at_utc: 2026-10-11T17:26:18.749Z.
- Baseline: Execution 2321, already recorded under T-094; it is reused as evidence, not counted as a new T-095 execution.
- All six model-backed answer agents and Response Guard succeeded on the baseline mixed-domain request.
- Read-only rendered-input character-count proxy report written to `backups/bale_crm_2_t095_projection_audit_2026-10-11.json`.
- Pre-change backup committed before a one-field Product Evidence projection update attempt: `backups/bale_crm_2_t095_pre_product_evidence_projection_2026-10-11.json`.
- The n8n update/read-back call timed out; subsequent n8n reads returned connection failure. Whether the single property update committed is not yet known. No test was run after it. **Status: BLOCKED_PENDING_LIVE_READBACK, not PASS/FAIL.**
- Immediate continuation: read the live version and Product Evidence Analyst text, reconcile with the saved snapshot, then validate/apply only if still unchanged; run one controlled mixed-domain regression only after the live state is known.
