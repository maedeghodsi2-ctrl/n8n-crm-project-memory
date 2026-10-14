# Answer System Design — Draft v0.5

## Latest relation-enforcement diagnostic — T-241 PASS: explicit filter precedence preserved in full path (Execution 2552; 2026-10-14)

T-241's current message explicitly specified three allowed service values: `related_product="قطعه مرتبط D2"`, `category="سرویس صریح U4"`, and `car="مدل صریح V8"`. Two configured service-targeting relation rules had different defaults for all three filter fields. Planner selected one required service_request, Task Generator produced exactly the explicit values, and Enforcer preserved all values without replacing them. PASS 22/22. Only the synthetic full path through Enforcer ran.

Cleanup passed at `63584417-0ab7-470e-a6ee-83fceab36303`: 72 nodes / 90 edges, inactive/unpublished, exact parity with T-240 post-cleanup baseline, TEMP disabled, original code/routes restored and fail-closed paths intact.

Evidence: `backups/bale_crm_2_t241_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t241_preexecution_explicit_filter_precedence_2026-10-14.json`; `backups/bale_crm_2_t241_execution2552_precleanup_2026-10-14.json`; `backups/bale_crm_2_t241_execution2552_postcleanup_2026-10-14.json`.

# Answer System Design — Draft v0.5

## Prior relation-enforcement diagnostic — T-240

## Prior relation-enforcement diagnostic — T-239 PASS: inverse partial intersection preserved shared category only (Execution 2550; 2026-10-14)

T-239 validated the inverse of T-238 in the full Planner → Merge3 → Task Generator → Enforcer path. Two equal-score relation rules targeted `service_catalog`, shared `category="سرویس عمومی مشترک"`, and disagreed on car (`مدل X7` versus `مدل Y9`). The user supplied only `related_product="قطعه مرتبط D2"`. Planner returned one service request, Task Generator preserved D2 without choosing category or car, and Enforcer added only the shared category. Neither car was selected. PASS 23/23; no retrieval/integration ran.

Cleanup passed at `026b7e68-1ac5-4bed-b4bd-18a0f6e3f568`: 72 nodes / 90 edges, inactive/unpublished, full node/connection parity with T-238 baseline, TEMP disabled and original routes/code restored.

Evidence: `backups/bale_crm_2_t239_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t239_preexecution_inverse_partial_relation_intersection_2026-10-14.json`; `backups/bale_crm_2_t239_execution2550_precleanup_2026-10-14.json`; `backups/bale_crm_2_t239_execution2550_postcleanup_2026-10-14.json`.

## Prior relation-enforcement diagnostic — T-238 PASS: full-path partial intersection behavior confirmed (Execution 2549; 2026-10-14)

T-238 exercised the current Planner → Merge3 → Task Generator → Enforcer path with two tied relation rules targeting `service_catalog`. Both had a non-empty related_* signal and shared `car="مدل X7"`, but only one supplied `category="سرویس عمومی A"`. The Planner selected only service|required and returned one service_request assignment. Task Generator emitted `related_product="قطعه مرتبط D2"` without choosing a category; Enforcer added the shared car and omitted the one-sided category. PASS 20/20; Enforcer output was terminal and no retrieval/integration ran.

Cleanup passed at `02435a71-68ac-4b42-9856-a41a6a2ac4b5`: 72 nodes / 90 edges, inactive/unpublished, exact node/settings/connection parity with T-237 post-cleanup baseline, original TEMP code/routes restored, TEMP disabled and fail-closed paths intact.

Evidence: `backups/bale_crm_2_t238_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t238_preexecution_full_path_partial_relation_intersection_2026-10-14.json`; `backups/bale_crm_2_t238_execution2549_precleanup_2026-10-14.json`; `backups/bale_crm_2_t238_execution2549_postcleanup_2026-10-14.json`.

## Prior relation-enforcement diagnostic — T-237 PASS: partial intersection emits only shared constraints (Execution 2548; 2026-10-14)

T-237 used two equal-score relation rules targeting `service_catalog`. Both had explicit related_* relevance and shared `car="مدل X7"`, but only one provided `category="سرویس عمومی A"`. Enforcer preserved explicit `related_product="قطعه مرتبط D2"`, added shared car and omitted the one-sided category. All 17 assertions passed. Only TEMP Trigger/Input, Merge3, and Enforcer ran; no model or retrieval/integration node ran.

Cleanup passed at `2c160f01-7b3d-4e57-9b0e-64099705ba64`: 72 nodes / 90 edges, inactive/unpublished, exact node/connection parity with T-236 post-cleanup baseline, TEMP disabled, original routes/code restored and fail-closed routes intact.

Evidence: `backups/bale_crm_2_t237_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t237_preexecution_partial_relation_intersection_2026-10-14.json`; `backups/bale_crm_2_t237_execution2548_precleanup_2026-10-14.json`; `backups/bale_crm_2_t237_execution2548_postcleanup_2026-10-14.json`.



## Prior relation-enforcement diagnostic — T-236 PASS: no relation signal means no defaults are injected (Execution 2547; 2026-10-14)

T-236 supplied a generic service request with empty filters and no configured relation values in the current message or mission. Although a relation rule existed, Enforcer left `filters={}` unchanged. PASS 16/16. Only TEMP Trigger/Input, Merge3, and Enforcer ran. Cleanup passed at `394faf87-55dd-4a33-b5db-17d47dc3dc94`, 72 nodes / 90 edges, inactive/unpublished, with full parity and original routes restored.

Evidence: `backups/bale_crm_2_t236_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t236_preexecution_no_relation_signal_2026-10-14.json`; `backups/bale_crm_2_t236_execution2547_precleanup_2026-10-14.json`; `backups/bale_crm_2_t236_execution2547_postcleanup_2026-10-14.json`.

## Prior relation-enforcement diagnostic — T-233 PASS: tied rules emit only shared target constraints (Execution 2544; 2026-10-14)

## Latest relation-enforcement diagnostic — T-233 PASS: tied rules emit only shared target constraints (Execution 2544; 2026-10-14)

T-233 passed a synthetic service task with only explicit `related_product="قطعه مرتبط D2"` into the existing Enforcer. Two relation rules targeted `service_catalog` and tied at score 3 because the non-empty related_* target filter signaled relevance. Both rules shared category `سرویس عمومی`; their cars conflicted (`مدل X7` vs `مدل Y9`). The Enforcer added only the common category, preserved D2, and omitted car. All 16 assertions passed. Only TEMP Trigger/Input, Merge3, and Enforcer executed; no models or retrieval/integration nodes ran.

Cleanup passed at `ec025ffe-fd43-4c9e-8db7-464e2bda5d1a`: 72 nodes / 90 edges, inactive/unpublished, exact connection and node parity with T-232 post-cleanup baseline, If.main order exact, TEMP disabled, original code/routes restored, Enforcer patch retained. T-233 made no production code change.

Evidence: `backups/bale_crm_2_t233_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t233_preexecution_relation_candidate_tie_2026-10-14.json`; `backups/bale_crm_2_t233_execution2544_precleanup_2026-10-14.json`; `backups/bale_crm_2_t233_execution2544_postcleanup_2026-10-14.json`.

## Prior relation-enforcement regression — T-232 PASS: Enforcer fix held on full Planner→Task Generator handoff (Execution 2543)

The complete synthetic service-only path confirmed the T-231 Enforcer fix. Planner selected service_catalog|required; Task Generator omitted relation-derived category/car but preserved explicit `related_product="قطعه مرتبط D2"`; Enforcer supplied `category="سرویس عمومی"` and `car="مدل X7"`. All 15 assertions passed. Cleanup was verified at `260f1654-e0d5-409b-af9c-0e773f595a96`, 72 nodes / 90 edges, inactive/unpublished, TEMP disabled and baseline graph restored.

## Prior relation-enforcement diagnostic — T-231 PASS: target-prefixed relation constraints can be recovered when explicit related_product overrides a default (Execution 2542)

T-230 isolated Enforcer with a partial task. The earlier scorer required rule default/source text to appear and incorrectly scored target-prefixed category keys against the source domain. T-231 changed only Enforcer JS: a configured non-empty related_* target filter can signal relevance when its explicit value differs from the rule default, and target-prefixed constraints score against the target domain. With the same partial task, Enforcer filled category/car and preserved the explicit relation value; 10/10 assertions passed. Cleanup and baseline parity were verified.


## Prior task-generation diagnostic — T-228 confirms Task Generator independently omits mapped relation category/car (Execution 2539)

## Prior task-generation diagnostic — T-227 partial pass: request kind fixed; relation-derived category/car omitted (Execution 2538)

T-227 clarified request_kind classification and correctly returned service_request, but Task Generator dropped category/car even though the relation values and mappings were in its input. The test passed 17/19 assertions and cleanup was verified at `eed063ef-9cff-44de-ad37-f5fef2dbe02a`.

## Prior task-generation diagnostic — T-226 partial pass: service-only domain selection correct; request_kind misclassified (Execution 2537)

T-226 correctly selected only `service_catalog|required` and applied explicit related_product plus category/car defaults; the single failure was request_kind=`record_request`.



## Prior task-generation diagnostic — T-224 generic supported-domain regression (Execution 2535)

## Prior task-generation diagnostic — T-223 PASS: Planner generates correct owner assignments and domain roles in the real handoff path (Execution 2534)

## Prior task-generation diagnostic — T-222: ownership handoff works; required/optional role classification mismatches (Execution 2533; 2026-10-14)

## Prior task-generation diagnostic — T-221 PASS: explicit request owner handoff fixes cross-domain mission assignment (Execution 2532)

T-220 changed only the synthetic related_product rule default to match the current explicit request. The defect persisted, showing that the conflicting default alone does not explain the leak (10/14 assertions; cleanup passed).

T-221 then restored the same non-conflicting synthetic relation default and added one `request_assignments` array to the fixture's Planner output. The Task Generator systemMessage, projection, model, mappings and graph were unchanged. The actual model input contained the explicit ownership entries; the agent produced all three valid tasks with exact role/optional_domains contract, asset mission for motor oil + design office A4, warranty-only policy with `Name="سیاست ضمانت"`, and correct service filters. All 14 assertions passed.

Cleanup passed at version `df21d1fb-d03e-47b0-87a8-91311c674b4e`: 72 nodes / 90 edges, inactive/unpublished, TEMP disabled, original code/routes restored and node/connection parity with T-220 baseline. Evidence is stored in the four `backups/bale_crm_2_t221_...` snapshots.

Planner Agent's current contract still outputs only selected domains, not per-request ownership. The current Planner input projection does not include domain_configs or field_mappings. An attempted T-222 systemMessage write was blocked by tool safety checks before mutation; live state was re-read and remains unchanged. Next step is to continue the Planner handoff test only through an authorized edit path, using the existing TEMP harness and without changing Task Generator prompt/model or adding nodes.

## Prior task-generation diagnostic — T-219 inventory rule did not resolve cross-domain mission leakage (Execution 2530)

## Prior task-generation diagnostic — T-218 rule reached the model but did not resolve cross-domain mission leakage (Execution 2529; 2026-10-14)

## Prior task-generation diagnostic — T-217 reproduced selected-domain mission leakage (Execution 2528; 2026-10-14)

T-217 exactly repeated the T-216 synthetic message, roles, relation rule and source/config/mappings with no prompt/model change. Explicit `related_product="فیلتر هوا"` beat the rule default `روغن موتور`; category `تعویض و سرویس`, car `پژو 206`, roles and optional_domains were correct. However, asset mission omitted design office A4, policy mission included A4 with warranty, and policy filters omitted `Name="سیاست ضمانت"`. This reproduced T-216's exact-fixture defect.

Cleanup/read-back passed at version `14cf6f4b-c70b-485a-9329-8e7abc3985e1`: 72 nodes / 90 edges, inactive/unpublished, TEMP nodes disabled, original code/routes restored and node/connection parity with baseline. T-217 evidence is recorded in the four `backups/bale_crm_2_t217_...` snapshots.

## Prior task-generation diagnostic — T-216 related_product precedence; asset-to-policy mission leakage (Execution 2527; 2026-10-14)

Execution 2527 correctly honored explicit `related_product="فیلتر هوا"` over the relation default `روغن موتور`. Non-conflicting category `تعویض و سرویس` and car `پژو 206` remained; task roles and `optional_domains=["service_catalog","policy_catalog"]` were correct.

However, the Agent moved `دفتر طراحی A4` into the policy mission along with warranty, omitted it from the asset mission, and returned empty policy filters. No prompt/model change was made. This may be intermittent: T-213 had similar asset-to-policy leakage but its exact repeat T-214 passed. T-217 will repeat the exact T-216 fixture before any adjustment to generic domain-isolation wording.

Cleanup/readback passed at version `32288498-c141-4e83-9b7d-8a88cf0d8bc0`, 72 nodes / 90 edges, inactive/unpublished, TEMP nodes disabled, original code/routes restored, current prompt/predicate/model preserved, fail-closed Switch outputs and disconnected Response Guard intact.

## Prior task-generation validation — T-215 combined explicit filter precedence (Execution 2526; 2026-10-14)

The optional-service task was given two explicit current-request values that conflicted with relation defaults: category `نصب و تعویض` over default `تعویض و سرویس`, and car `پژو 405` over default `پژو 206`. The related-product value `روغن موتور` was non-conflicting. The Agent output correctly used all three service filters, returned exactly three tasks (asset|required, service|optional, policy|optional), and `optional_domains=["service_catalog","policy_catalog"]`.

Domain assignment remained correct in this trial: asset mission included motor oil and design office A4, policy mission was warranty-only with `Name="سیاست ضمانت"`, and no service-only filters leaked to asset/policy. Cleanup/readback passed at version `2c67f754-b783-4191-bba3-18232765794e`, 72 nodes / 90 edges, inactive/unpublished, TEMP nodes disabled and original code/routes restored. Source trim, domain-isolation, explicit-precedence rules, fail-closed Switch and Response Guard isolation remained.

Next planned T-216 tests explicit related_product precedence against a conflicting relation default. No prompt/model change is planned unless a new issue is confirmed.

## Prior task-generation validation — T-214 exact repeat; precedence and domain assignment passed (Execution 2525; 2026-10-14)

Execution 2525 used the exact T-213 synthetic User_Message and relation rules, with no systemMessage/model change. The actual input included the three selected domains and relation defaults. The Agent returned three valid tasks and `optional_domains=["service_catalog","policy_catalog"]`: the asset mission covered motor oil and design office A4, the service filters were `category="تعویض و سرویس"`, `car="پژو 405"`, `related_product="روغن موتور"`, and policy mission/filter were warranty-only with `Name="سیاست ضمانت"`.

T-213 had assigned design office A4 to the policy mission and omitted the policy Name filter, but this exact repeat passed; record the leakage as intermittent rather than deterministic (one observed mismatch in two runs). No prompt change was made. Cleanup/readback passed at version `3c501eea-1cfe-4442-89ea-0f376928c8d7`: 72 nodes / 90 edges, inactive/unpublished, TEMP nodes disabled, original routes restored, current generic rules and model retained, fail-closed Switch outputs and disconnected Response Guard intact.

Next T-215 combines explicit category and car overrides against conflicting defaults, with related_product preservation; not yet run.

## Prior task-generation diagnostic — T-213 category default correct; selected-domain mission leakage (Execution 2524; 2026-10-14)

T-213 intentionally removed the phrase “تعویض روغن” and stated that service category/name were unspecified, while explicitly requesting car Peugeot 405. The actual model input retained the relation defaults category `تعویض و سرویس`, car `پژو 206`, related_product `روغن موتور`, and selected roles asset|required, service|optional, policy|optional.

Execution 2524 correctly produced service filters `category="تعویض و سرویس"`, `car="پژو 405"`, and `related_product="روغن موتور"`. However, the Agent omitted “دفتر طراحی A4” from the asset mission and moved that asset request into the policy mission; the policy task had empty filters. This shows the existing domain isolation guidance is not sufficient in every case where both domains are available. No prompt/model change was made during T-213. T-214 will repeat the exact fixture before any further clarification.

Cleanup/readback passed at version `761c6f4e-ad04-474c-a010-f1e04da0de1c`, inactive/unpublished, 72 nodes / 90 edges, full node/connection parity, TEMP nodes disabled and original routes restored. No retrieval or customer-facing answer generation was exercised.

## Prior task-generation diagnostic — T-212 explicit car precedence; category value differed from relation default (Execution 2523; 2026-10-14)

The actual model input retained all three domains and the relation rule with `service_catalog_car="پژو 206"`, `service_catalog_category="تعویض و سرویس"`, and `related_product="روغن موتور"`. User_Message explicitly specified Peugeot 405 for the service's car. Execution 2523 returned valid JSON with the expected three roles and `optional_domains=["service_catalog","policy_catalog"]`; the service task correctly used `car="پژو 405"` and preserved `related_product="روغن موتور"`.

One assertion did not pass: service `category="تعویض روغن"` instead of `تعویض و سرویس`. The message used the phrase “خدمت تعویض روغن”, which may have been interpreted as a category-like instruction even though no explicit category value was given. No prompt/model change was made in T-212. A follow-up T-213 will remove the explicit oil-change wording and state that category/name are unspecified, then retest the relation default. Downstream retrieval and final answer generation were not exercised.

Cleanup/readback passed at live version `13970098-c0e6-45f3-904b-6e9cdb4c1484`, inactive/unpublished, 72 nodes / 90 edges, TEMP nodes disabled, original routes restored, both source trim and domain-isolation plus precedence rules retained, fail-closed Switch outputs and Response Guard disconnection intact.

## Prior task-generation validation — T-211 strict explicit-filter precedence (Executions 2521–2522; 2026-10-14)

The optional-target category conflict was inconsistent before clarification: T-208 used the relation default despite the user explicitly asking for `نصب و تعویض`, while identical T-209/T-210 repeats honored the explicit category. This prompted one generic systemMessage-only rule: explicit values for allowed target filters take precedence over conflicting relation-rule defaults, independent of task role; non-conflicting relation-derived filters remain applicable.

After this change, the optional-target variant (Execution 2521) passed with `category="نصب و تعویض"`, `car="پژو 206"`, `related_product="روغن موتور"`, and `optional_domains=["service_catalog","policy_catalog"]`. The required-target variant (Execution 2522) passed with the same filters and `optional_domains=["policy_catalog"]`. Both returned exactly three tasks with correct roles and domain-isolated filters/missions.

Cleanup/read-back passed after both runs. Final live version `c616e296-a7b7-4a6a-99aa-d4747a65e3c3`, inactive/unpublished, zero triggers, 72 nodes / 90 edges; TEMP nodes disabled, original code/routes restored, source trim/domain isolation preserved, fail-closed Switch outputs and disconnected Response Guard intact. T-212 is planned to test precedence on the explicit vehicle filter against a conflicting `service_catalog_car` relation default; it has not run.

## Prior task-generation diagnostic — T-208–T-210 optional-target category precedence variability (2026-10-14)

The optional-target fixture used asset_catalog|required, service_catalog|optional, policy_catalog|optional. The configured relation default was `category="تعویض و سرویس"`; the current user request explicitly asked for `category="نصب و تعویض"`. Service allowlist and mappings supported category, car and related_product.

- T-208 / Execution 2518 returned `category="تعویض و سرویس"` despite the explicit user value. This failed the precedence assertion; car, related_product, task roles and optional_domains were otherwise correct.
- T-209 / Execution 2519 and T-210 / Execution 2520 repeated the exact fixture with unchanged prompt/model. Both returned `category="نصب و تعویض"` and preserved `car="پژو 206"`, `related_product="روغن موتور"`, and `optional_domains=["service_catalog","policy_catalog"]`.
- Conclusion: one mismatch in three trials indicates an intermittent output inconsistency for optional target tasks, not a deterministic failure. No prompt/model change was made during these trials.
- Cleanup verified after all trials; latest version `5a55546d-0f31-427b-b97f-5df9941fa92f`, inactive/unpublished, 72 nodes / 90 edges, TEMP harness restored, both generic changes preserved, fail-closed guards intact.
- Next T-211 is planned to add a single generic precedence statement to systemMessage and regress the optional target and required-target T-207 fixture. It has not been run.

## Prior task-generation validation — T-207 explicit category precedence against a relation default (Execution 2517; 2026-10-14)

T-207 reused the synthetic asset_catalog → service_catalog relation fixture with policy_catalog optional. The configured rule proposed service category `تعویض و سرویس`, while the current user request explicitly asked for `نصب و تعویض`. The actual model input retained all three available domains and the conflicting relation rule.

Execution 2517 passed in manual mode (2026-10-14T14:45:50.077Z–14:45:54.663Z). The Agent returned exactly three tasks with asset|required, service|required, policy|optional. The service task honored the explicit category `category="نصب و تعویض"` and retained `car="پژو 206"` plus `related_product="روغن موتور"`. Asset and policy tasks received no service-only filters; missions remained domain-specific; `optional_domains=["policy_catalog"]`.

Cleanup/read-back matched the fresh T-207 baseline: 72 nodes / 90 edges, inactive/unpublished, TEMP nodes disabled, original code/routes restored, source trim and domain-isolation changes retained, Customer State cap 768, fail-closed Switch outputs and disconnected Response Guard. Final version: `935580b2-799f-4b6b-92eb-6bda8d00cc4e`. No downstream retrieval or customer-facing response generation was exercised.

Next T-208 is planned to verify the same precedence when service_catalog is optional; not yet run.

## Prior task-generation validation — T-206 configured relation mapping after domain-isolation rule (Execution 2516; 2026-10-14)

The isolated Task Generator test reused the known T-179 relation-mapping structure with generic domains `asset_catalog`, `service_catalog`, and `policy_catalog`. The actual model input retained all three domains and the configured asset-to-service relation rule.

Execution 2516 returned valid JSON with exactly three tasks and `optional_domains=["policy_catalog"]`. The service task retained every expected supported target filter: `category="تعویض و سرویس"`, `car="پژو 206"`, and `related_product="روغن موتور"`. Asset/policy tasks did not inherit service-only filters, and their missions stayed within their respective domains. This supports Task Generator relation mapping after the domain-isolation rule for this fixture; it does not validate downstream retrieval or the full response system.

Cleanup/read-back matched the clean T-206 baseline: 72 nodes / 90 edges, inactive/unpublished, TEMP nodes disabled, original code/routes restored, source trim predicate and domain-isolation systemMessage retained, Customer State cap 768, fail-closed Switch, disconnected Response Guard. Final version `986a0185-5a85-413a-a3a4-c2acc2a7f844`.

Next planned T-207 tests explicit current-request category precedence when a configured relation rule proposes a conflicting default. It has not run; keep prompt/model unchanged.

## Prior task-generation validation — T-205 PASS; source_name fallback after generic fixes (Execution 2515; 2026-10-14)

The Task Generator source-presence calculation uses trim() for string source declarations, and the Agent systemMessage includes the generic DOMAIN ISOLATION (STRICT) rule.

T-205 / Execution 2515 tested a non-empty data_sources.service_catalog.source_name with data_sources.source empty and domain_configs.service_catalog.source absent. The actual model input included asset_catalog, service_catalog and policy_catalog. Output was valid JSON with exactly three tasks (asset|required, service|required, policy|optional), `optional_domains=["policy_catalog"]`, and the service request remained out of the asset mission.

The source fallback matrix after the two changes is covered by T-202-R (valid domain_configs.source), T-203 (valid data_sources.source), T-205 (non-empty source_name), and T-204 (all service source declarations empty/absent). T-202 fixed cross-domain mission leakage reproduced in T-201 by adding one generic systemMessage instruction. Each test used a terminal Task Generator output; this validates task projection/generation only, not actual retrieval or final customer-facing response behavior.

Cleanup/read-back PASS after T-205 at version `5eb18be0-efb1-4242-861d-02b2a2c72eaa`: 72 nodes / 90 edges, inactive/unpublished, TEMP nodes disabled/original routes restored, source normalization and domain-isolation rule retained, fail-closed Switch outputs and disconnected Response Guard.

Next planned test T-206 reuses the prior configured relation-rule fixture to verify filter preservation after domain isolation. It has not been run.

## Prior task-generation validation — T-202 through T-204; source normalization and domain isolation (2026-10-14)

The Task Generator now normalizes string source declarations with trim() before treating them as configured. It also has one generic DOMAIN ISOLATION (STRICT) systemMessage rule: a request for an unavailable/unselected domain must not be transferred into another task's mission or filters.

T-201 / Execution 2510 reproduced mission leakage: the actual input excluded service_catalog, but its request was moved into the asset mission. T-202 / Execution 2511 passed after adding the single generic systemMessage rule: the same whitespace-only source case produced only asset|required and policy|optional tasks, and the asset mission contained only asset intent.

Negative and positive source-readiness regressions after both changes:
- T-204 / Execution 2514 PASS: all service source declarations empty/absent; actual model input excluded service_catalog, and output contained only asset|required and policy|optional with no mission leakage.
- T-202-R / Execution 2512 PASS: valid domain_configs.source admitted service_catalog when data_sources fields were empty.
- T-203 / Execution 2513 PASS: valid data_sources.source admitted service_catalog when source_name was empty and domain-config source absent.
All positive regressions returned three valid tasks with roles preserved and optional_domains=["policy_catalog"].

Every test output stopped at Task Generator Agent; no retrieval or customer-facing final response was exercised. Cleanup/read-back PASS at final version `868fcac1-e855-4af9-85d6-565795bdc573`: 72 nodes / 90 edges, inactive/unpublished, both TEMP nodes disabled, original code/routes restored, Customer State cap 768, fail-closed Switch outputs, disconnected Response Guard. Next planned test T-205 rechecks non-empty source_name fallback after these two changes; it has not been run.

## Prior task-generation validation — T-200 source normalization and valid fallback regression (Executions 2508–2509; 2026-10-14)

The source readiness calculation now requires string source declarations to remain non-empty after trim(); non-string truthiness behavior is unchanged. T-200 Execution 2508 confirmed that a whitespace-only data_sources.source_name is excluded from available_domains when source is empty and domain-config source is absent. The model input contained only asset_catalog and policy_catalog. However, Agent output still moved the service request text into the asset task mission (with empty filters); this is a semantic limitation, not a source-gate failure. No Agent systemMessage change has been made yet; T-201 will reproduce the behavior before any prompt change.

T-200-R / Execution 2509 regression passed with data_sources source_name/source empty and a valid domain_configs.service_catalog.source. The actual model input included service_catalog, and valid output contained all three expected tasks and optional_domains=["policy_catalog"].

Cleanup after both runs matched the patched pretest baseline: 72 nodes / 90 edges, inactive/unpublished, TEMP nodes disabled, original code/routes restored, source-normalization expression retained, fail-closed Switch outputs and disconnected Response Guard. Final version 7bf5c57b-d122-4601-b679-7fa6bbd5af1e. No downstream retrieval or final answer generation was exercised.

## Prior task-generation diagnostic — T-199 whitespace-only source_name accepted (Execution 2507; 2026-10-14)

The isolated Task Generator test used data_sources.service_catalog.source_name="   ", data_sources.service_catalog.source="", and no domain-config source, with the remaining readiness markers present. Recorded model input explicitly retained service_catalog in available_domains, and the Agent returned a service task. This confirms the current raw JavaScript truthiness behavior; it does not establish that whitespace-only should be considered a valid source under the intended configuration contract.

No production predicate, Agent systemMessage, model or temperature was changed in T-199. Cleanup matched the T-199 clean baseline: 72 nodes / 90 edges, inactive/unpublished, TEMP nodes disabled and original code/routes restored. Final version 0d840d00-9dd1-4816-9bc3-c4d25805f34e. No retrieval or final answer generation was exercised.

T-200 is planned to normalize whitespace-only source strings to empty in the single source-presence expression, then test rejection and regress the valid configured-source fallback. Keep the change generic and preserve non-empty fallback behavior.

## Prior task-generation validation — T-198 PASS (Execution 2506; 2026-10-14)

The Task Generator source fallback passed the synthetic case where both `data_sources.service_catalog.source_name` and `data_sources.service_catalog.source` were empty strings, while `domain_configs.service_catalog.source="synthetic_service_catalog"` was truthy. The config retained record_id, retrieval, filter_fields, result_fields and task_types. The Agent emitted valid JSON with exactly three tasks (asset|required, service|required, policy|optional), and `optional_domains=["policy_catalog"]`.

Execution 2506 succeeded from 2026-10-14T12:02:13.165Z to 2026-10-14T12:02:16.093Z. Task Generator output was terminal; no downstream retrieval or customer-facing response generation ran. This validates the tested source-fallback case only, not the Answer System end-to-end.

Cleanup matched the fresh pretest snapshot: 72 nodes / 90 edges, inactive/unpublished, both TEMP nodes disabled, original code/routes restored; Customer State cap 768, fail-closed Switch outputs, Response Guard disconnected. Final version: `6798dd2b-6d68-494f-bbd1-a70cc7c797c8`. Snapshots are listed in `NEXT_ACTION.md`.

Next diagnostic T-199 is a characterization of whitespace-only source values, not a planned production change. The question is whether whitespace-only should count as a configured source; do not change the readiness predicate without an explicit evidence-based contract decision.


## Prior task-generation validation — T-197 PASS (Execution 2505; 2026-10-14)

The existing Task Generator source-readiness predicate passed the synthetic case where `data_sources.service_catalog.source_name=""` but `data_sources.service_catalog.source="synthetic_service_catalog"` was valid; `domain_configs.service_catalog.source` was absent. The service domain had full readiness metadata. The Agent returned valid JSON with exactly three tasks (asset|required, service|required, policy|optional) and `optional_domains=["policy_catalog"]`.

Execution 2505 (2026-10-14T11:53:05.315Z–11:53:10.356Z) succeeded. Only the temporary test trigger/input, Groq Chat Model2 and Task Generator Agent ran; Task Generator was terminal. This confirms the tested source-fallback case only, not actual retrieval or customer-facing response behavior.

Cleanup was verified from a fresh live read against the complete T-197 pretest snapshot: 72 nodes / 90 edges, inactive/unpublished, both TEMP nodes disabled, original input code/routes restored, Customer State cap 768, Switch outputs 3/5 fail-closed and Response Guard disconnected. Final version: `a75fb022-d8e6-4257-ba96-558bdb6ad387`. Snapshots and output evidence are listed in `NEXT_ACTION.md`.

Next planned retrieval-readiness test T-198 checks empty `data_sources.source_name/source` with a truthy `domain_configs.service_catalog.source` fallback. It has not been run. No Answer System prompt/model/architecture was changed for T-197.


## Prior task-generation validation — T-196 PASS (Execution 2504; 2026-10-14)

The existing Task Generator readiness check passed the synthetic `result_fields`-only case: service_catalog had `data_sources.source_name="synthetic_service_catalog"` and configured result_fields/filter_fields/task_types, but no domain-config source, record_id, or retrieval. The Agent returned valid JSON with exactly three tasks (asset|required, service|required, policy|optional) and `optional_domains=["policy_catalog"]`. Only the test input, Task Generator Agent and Groq Chat Model2 executed; the Agent output was terminal. No downstream lookup or customer-facing response generation ran. This verifies one readiness-predicate case, not the whole Answer System.

Cleanup has been verified against the T-196 full pretest snapshot: 72 nodes / 90 edges, inactive/unpublished, both TEMP nodes disabled, original code/routes restored; Customer State cap 768, fail-closed Switch routes and disconnected Response Guard preserved. Snapshot: `backups/bale_crm_2_t196_execution2504_result_fields_only_postcleanup_2026-10-14.json`. No answer-system prompts, model settings or architecture were changed.

At the time of this checkpoint, T-197 was next. It subsequently passed as Execution 2505 (empty source_name plus valid data_sources.source fallback), with cleanup verified; see the latest checkpoint above. Keep retrieval task-generation tests distinct from Answer System validation: T-197 did not exercise downstream retrieval or final responses.


## Prior validation checkpoint — T-195 retry / Execution 2492 (2026-10-14)

The retrieval task-generation readiness check now has a successful end-to-end Agent output for the synthetic retrieval-only fixture. Execution 2492 returned valid JSON with exactly three tasks (asset_catalog|required, service_catalog|required, policy_catalog|optional) and `optional_domains=["policy_catalog"]`. This is a test of the existing Task Generator projection/readiness behavior, not evidence that actual lookup or customer-facing response generation ran. Only TEMP Caller Test Input, Task Generator Agent and Groq Chat Model2 executed; the Agent output was terminal. No real customer data or downstream integration was used. Execution 2489 remains a prior TLS-blocked attempt; retry 2492 is the successful result.

Cleanup verified from live n8n: 72 nodes / 90 connections, inactive/unpublished, both TEMP nodes disabled, original TEMP code/routes restored. All connections match the clean baseline; functional node parameters match after normalizing n8n defaults. The user manually adjusted three canvas positions; those layout-only changes are retained. No answer-system prompt, model or architecture change was made for this test. Full live snapshot: `backups/bale_crm_2_t195_execution2492_postcleanup_2026-10-14.json`.

The next retrieval-readiness test is T-196 (result_fields-only readiness marker), tracked in `NEXT_ACTION.md`. Do not claim the Answer System is fully validated from these task-generation tests; continue keeping retrieval status, model status and downstream answer validation distinct.

## هدف و وضعیت
این سند طراحی و وضعیت زندهٔ سیستم پاسخ‌گوی چندعامله در Draft workflow را ثبت می‌کند. شش نقش Agent و نودهای کمکی در n8n پیاده‌سازی شده‌اند و پس از تنظیم Credentialهای Groq چند آزمون مصنوعیِ کنترل‌شده تا Response Guard اجرا شده است. این آزمون‌ها فقط سناریوهای مشخص را پوشش می‌دهند؛ سیستم هنوز کامل ارزیابی نشده و کافی‌بودن معماری شش‌عامله اثبات نشده است. Workflow همچنان inactive و unpublished است. شواهد تازه در بخش 8.1 آمده‌اند.

منابع پایه:
- `RETRIEVAL_OUTPUT_CONTRACT.md` — قرارداد ورودی استاندارد `Knowledge Builder` با نسخهٔ `retrieval-aggregation/1.0.0`.
- `RETRIEVAL_BASELINE.md` — معیارهای داده، retrieval، generic بودن و بهینه‌سازی context.
- `CURRENT_STATE.md` و شواهد T-082 تا T-084 — تجمیع چنددامنه‌ای، نتیجهٔ خالی و خطای کنترل‌شده.

## 1. تعریف موفقیت نسخهٔ پایه
پاسخ‌گو زمانی نسخهٔ پایهٔ قابل اتکا دارد که برای یک پیام مشتری:
1. **همهٔ بخش‌های صریح سؤال** را شناسایی و به آن‌ها پاسخ دهد، یا بخش پاسخ‌نداده را شفاف اعلام کند.
2. فقط از شواهد مجاز استفاده کند: دادهٔ بازیابی‌شده، اطلاعات جاری کسب‌وکار و context مرتبط مشتری. هیچ محصول، قیمت، ویژگی، موجودی، تاریخ، توانایی کسب‌وکار یا اتفاقی را اختراع نکند.
3. وضعیت واقعی بازیابی را درست تفسیر کند: دادهٔ معتبر، نتیجهٔ خالی، خطا، نتیجهٔ ناقص و دامنهٔ درخواست‌نشده از هم جدا بمانند.
4. در پیام چندبخشی، اطلاعات درست از هر دامنه را با هم ترکیب کند، بدون اینکه دادهٔ یک دامنه را به دامنهٔ دیگر نسبت دهد.
5. در پرسش مبهم یا ارجاع کوتاه، از context مفید برای رفع ابهام استفاده کند؛ اگر مرجع هنوز چندمعناست، یک سؤال روشن‌کنندهٔ محدود بپرسد.
6. زبان پیام مشتری و تنظیمات پاسخ کسب‌وکار را رعایت کند و جواب نهایی طبیعی، روشن و متناسب با سؤال باشد.
7. برای هر ادعای مهم، امکان ردگیری به دامنه و رکورد/فیلد مبدأ داخل diagnostics وجود داشته باشد؛ این اطلاعات داخلی لزوماً به مشتری نمایش داده نشود.
8. ورودی هر عامل متناسب با مسئولیتش باشد: کمترین دادهٔ کافی، نه کل workflow item؛ اما context مؤثر بر دقت پاسخ حذف نشود.
9. پس از آزمون‌ها در draft قابل بازگشت بماند؛ تا تصمیم جداگانهٔ کاربر، انتشار یا ارسال واقعی پیام انجام نشود.

## 2. مرز فنی و دامنه
### استفاده از زیرساخت موجود
- ورودی یگانهٔ پاسخ‌گو خروجی `Knowledge Builder` است؛ شاخه‌های محصول/خدمت/CRM نباید مستقلاً دوباره خوانده یا در پاسخ‌گو دوباره تجمیع شوند.
- رکوردهای واقعی فقط از `knowledge.<domain>[]` خوانده شوند. `retrieval.domains.<domain>` برای وضعیت، پوشش، شمارنده و خطا است، نه محل دومِ کپی رکوردها.
- قرارداد `retrieval-aggregation/1.0.0` حفظ شود؛ تغییر آن فقط در صورت نیاز مستند و آزموده مجاز است.
- خطاهای مدل (از جمله TPM/rate limit) از نتیجهٔ خالی و خطای بازیابی تفکیک شوند.
- محدودیت‌های ذاتی جست‌وجوی معنایی Qdrant در همین نسخه پذیرفته می‌شوند؛ فیلترهای دقیق موجود حفظ می‌شوند و بهبودهای query ساختاریافته/مرتب‌سازی می‌توانند بعداً با SQL پوشش داده شوند. در این فاز Qdrant تعویض نمی‌شود.
- `technical_specs` خارج از محدودهٔ فعال است و نباید اجرای این فاز را متوقف کند.
- آزمایش کامل CRM Lookup بر اساس تاریخچهٔ واقعی مشتریان تا آماده‌شدن دادهٔ CRM واقعی به تعویق می‌افتد. داده‌های نمونه فقط برای کنترل اتصال/ساختارند و به‌تنهایی اعتبار تجاری CRM را اثبات نمی‌کنند.

### خارج از محدودهٔ نسخهٔ پایه
- انتشار workflow یا ارسال پیام واقعی در Bale.
- وعدهٔ رزرو، خرید، پرداخت، زمان‌بندی یا اقدام بیرونی که capability اجراییِ تأییدشده ندارد.
- رفع همهٔ محدودیت‌های معنایی Qdrant یا ساخت/تعویض دیتابیس SQL در این مرحله.
- نتیجه‌گیری قطعی از تاریخچهٔ قدیمی CRM وقتی شناسه یا مشخصهٔ لازم ثبت نشده است.

## 3. معماری پیشنهادی — کمینه، چندعامله و مشروط
هدف، زیاد کردن تعداد Agentها نیست؛ هر عامل باید مسئولیت جدا و ورودی محدود داشته باشد و فقط وقتی مفید است اجرا شود.

1. **Answer Context Builder — نود قطعی، بدون LLM**
   - خروجی استاندارد retrieval را اعتبارسنجی و برای پاسخ فشرده می‌کند.
   - پیام اصلی، taskهای درخواست‌شده، تنظیمات لازم کسب‌وکار، وضعیت هر دامنه و فقط رکوردهای موردنیاز را نگه می‌دارد.
   - diagnostics و داده‌های غیرمرتبط را از prompt مدل‌ها خارج می‌کند، اما آن‌ها را از مسیر ثبت/عیب‌یابی پروژه حذف نمی‌کند.
   - وضعیت `success/empty/error/missing_result/partial/not_requested` را بدون تفسیر زبانی حفظ می‌کند.

2. **Domain Answer Agent — نمونه‌ای از یک الگوی مشترک برای هر دامنهٔ درخواستی**
   - فقط برای دامنه‌هایی اجرا می‌شود که task مربوط دارند؛ از اجرای Agent محصول یا خدمت وقتی لازم نیست خودداری می‌شود.
   - یک prompt پایهٔ عمومی دارد؛ نام دامنه، فیلدهای مجاز، شواهد و نحوهٔ نمایش داده از task و Business Config می‌آید، نه از مقادیر ثابت مثل خودرو یا برند.
   - داده‌های قابل بیان و بخش‌هایی را که قابل پاسخ نیستند در یک خروجی ساختاریافته می‌دهد؛ پاسخ مشتری را بر اساس شواهد می‌نویسد، نه حافظهٔ مدل.
   - اگر دامنه نتیجهٔ خالی یا خطا دارد، نباید برایش داده بسازد.

3. **Response Composer — ترکیب پاسخ**
   - در پیام تک‌دامنه‌ای ساده، می‌توان مسیر کوتاه را استفاده کرد تا یک فراخوانی اضافی تحمیل نشود.
   - در پیام چنددامنه‌ای/چندبخشی یا وقتی نتیجهٔ partial است، قطعات دامنه‌ای را در یک پاسخ منسجم و به ترتیب نیاز مشتری ترکیب می‌کند.
   - ورودی‌اش پیام اصلی، طرح/قطعات پاسخ، خلاصهٔ وضعیت بازیابی و تنظیمات پاسخ کسب‌وکار است؛ نه کل رکوردهای خام Qdrant/Sheet و نه تمام Customer Context.

4. **Response Guard — اعتبارسنجی پیش از تحویل**
   - بررسی‌های قطعی با Code/IF تا حد ممکن انجام شود: وجود متن، وضعیت taskهای لازم، منع ارسال در حالت خطا، و سازگاری وضعیت پاسخ با وضعیت retrieval.
   - بازبینی LLM فقط به‌صورت مشروط برای پاسخ‌های چنددامنه‌ای، مبهم یا دارای وضعیت partial/error در نظر گرفته شود؛ نه در تمام درخواست‌ها.
   - هر ادعای مهم باید در evidence ledger داخلی به رکورد/فیلد یا تنظیمات کسب‌وکار متصل باشد. اگر پشتوانه ندارد، حذف یا به‌صورت عدم‌قطعیت بیان شود.
   - پاسخ مشتری از diagnostics و JSON داخلی جدا بماند.

**اصل اجرا:** از Planner فعلی برای تشخیص taskهای موردنیاز استفاده شود؛ یک Planner مشابه و هم‌پوشان فقط برای تکرار همان تصمیم اضافه نشود. تصمیم‌های deterministic باید در Code/Config بمانند، نه اینکه بی‌دلیل به LLM واگذار شوند.

## 4. رفتار الزامی بر اساس وضعیت بازیابی
| وضعیت | رفتار پاسخ‌گو |
|---|---|
| `success` با رکورد | فقط فیلدهای موجود و مرتبط را بیان کند؛ اگر کاربر چند چیز خواسته، تمام موارد قابل پاسخ پوشش داده شوند. |
| `empty` | بگوید در دادهٔ فعلی مورد منطبق پیدا نشد. نتیجهٔ خالی را معادل «کالا وجود ندارد/ناموجود است» فرض نکند، مگر فیلد availability/inventory صریحاً این را نشان دهد. |
| `error` | وانمود نکند جست‌وجو انجام یا نتیجه‌ای تأیید شده است. اگر دامنهٔ دیگر موفق است، قسمت معتبر را پاسخ دهد و محدودیت قسمت ناموفق را کوتاه بگوید. |
| `missing_result` یا خروجی بدشکل | مانند نتیجهٔ معتبر خالی رفتار نکند؛ در diagnostics ثبت و از ادعای تأییدنشده خودداری کند. |
| `partial` | بخش‌های پشتیبانی‌شده را پاسخ دهد، اما شکاف را شفاف نگه دارد؛ نتیجهٔ کامل جا نزند. |
| `not_requested` | آن دامنه را بی‌دلیل وارد پاسخ نکند. |
| دادهٔ متناقض یا ارجاع تاریخی مبهم | تناقض/ابهام را حفظ کند؛ یک مورد را خودکار قطعی انتخاب نکند. |
| پیام اجتماعی/سلام ساده | با پاسخ کوتاه و مناسب جواب دهد؛ retrieval غیرضروری اجرا نشود. |

## 5. قواعد محتوای پاسخ
- به زبان پیام فعلی مشتری پاسخ دهد و از `business.response` برای لحن، خوشامد و emoji پیروی کند؛ تنظیمات کسب‌وکار بر رفتار عمومی prompt مقدم است.
- پرسش چندبخشی را بخش‌بندی درونی کند و هر زیرسؤال را پاسخ دهد یا وضعیت پاسخ‌ناپذیر آن را روشن کند.
- قیمت، موجودی، زمان، مشخصات، برند، خودرو، تاریخ و واحدها فقط از داده یا تنظیمات صریح خوانده شوند. اگر `price_currency_unit` تنظیم شده باشد همان واحد معتبر است؛ اگر خالی باشد، واحد پول را حدس نزند. در pilot فعلی فقط برای business_id `A001` موقتاً تومان تعریف شده است.
- عبارت «ارزان‌ترین/بهترین/همهٔ موارد» را فقط وقتی قطعی بیان کند که عملیات و coverage موجود واقعاً آن ادعا را پشتیبانی کند. رتبهٔ معنایی Qdrant معادل مرتب‌سازی دقیق قیمت یا اثبات کیفیت نیست.
- رزرو/سفارش/پرداخت/ارسال/زمان‌بندی انجام‌شده را ادعا نکند مگر ابزار و پاسخ اجرایی صریح آن را تأیید کرده باشد.
- از تکرار بی‌دلیل سؤال یا پرسیدن اطلاعاتی که در context معتبر موجود است پرهیز کند.
- اگر باید clarification بگیرد، یک سؤال کوچک و مشخص بپرسد؛ نبود جزئیات اختیاری نباید خودکار کل درخواست را متوقف کند.
- متن نهایی نباید شامل نام Agentها، promptها، ابزار داخلی، stack trace، یا JSON diagnostics باشد.

## 6. قرارداد پیشنهادی خروجی داخلی پاسخ‌گو
خروجی داخلی باید ساختاریافته و versioned باشد؛ فقط فیلد `answer` بعداً به کانال ارسال منتقل شود:
```json
{
  "contract_version": "answer-system/0.1.0",
  "answer": "",
  "answer_status": "complete",
  "covered_requests": [],
  "unresolved_requests": [],
  "evidence": [
    {
      "domain": "",
      "record_ids": [],
      "fields": []
    }
  ],
  "clarification_required": false,
  "diagnostics": []
}
```
مقادیر مجاز اولیهٔ `answer_status`: `complete`, `partial`, `clarification_required`, `unable_to_verify`, `casual`. واژگان نهایی قبل از implementation تثبیت شوند. Evidence و diagnostics داخلی‌اند و در متن مشتری نمایش داده نمی‌شوند.

## 7. اصل بهینه‌سازی ورودی و توکن
کم‌کردن ورودی به معنی حذف هر context مفید نیست. معیار، «کمترین context کافی برای مسئولیت همین نود» است.

| نقش | ورودی لازم | ورودی مشروط | نباید به‌طور پیش‌فرض بگیرد |
|---|---|---|---|
| Request Validator | پیام فعلی، capabilityهای واقعی کسب‌وکار | چند نوبت اخیر فقط برای follow-up/ضمیر مبهم | تمام Customer State و همهٔ محصولات/خدمات |
| Planner | پیام فعلی، domainهای متصل | خلاصهٔ مرتبط تاریخچه در درخواست ارجاعی | کل تاریخچه و کل Business Config |
| Task Generator | taskهای Planner، config و field mapping دامنه‌های منتخب | fact/history مرتبط با خود درخواست؛ relation rules فقط برای دامنه‌های درگیر | کل config و کل پروفایل مشتری |
| Domain Query Builder | task تأییدشده، query/filter مجاز و config مرتبط | پیام/context کوتاه در صورت follow-up | تمام تاریخچه، همهٔ دامنه‌ها و taskهای نامرتبط |
| CRM Dependency/Resolution | taskهایی که به تاریخچه وابسته‌اند، history fields مرتبط | recent turns وقتی برای resolve کردن مرجع لازم‌اند | کل دادهٔ CRM برای همهٔ درخواست‌ها |
| Domain Answer Agent | متن سؤال، task/دامنهٔ خودش، status آن دامنه و رکوردهای مربوط | preference/contextی که مستقیماً بر پاسخ اثر دارد | رکوردهای دامنه‌های دیگر، raw diagnostics طولانی و کل customer context |
| Response Composer | سؤال اصلی، قطعات پاسخ، status/coverage، تنظیمات پاسخ | خلاصهٔ مشتری فقط اگر personalization لازم باشد | payload خام همهٔ شاخه‌ها یا متن کامل تاریخچه |
| Response Guard | پاسخ پیشنهادی، evidence ledger کوچک، status و flagهای validation | شواهد محدود همان ادعاهای پرریسک | تمام داده‌های خام workflow |

روش سنجش:
1. قبل/بعد هر projection در یک سناریوی ثابت اندازه‌گیری شود.
2. اگر provider شمار توکن واقعی را می‌دهد، همان ثبت شود؛ در غیر این صورت شمار نویسه فقط `character-count proxy` نامیده شود.
3. کاهش حجم به‌تنهایی PASS نیست؛ کیفیت پاسخ، پوشش سؤال و حفظ follow-up/context نیز باید ثابت بماند.
4. خطای TPM/rate limit یک محدودیت سرویس مدل است و از نقص prompt/retrieval جدا ثبت می‌شود؛ projection بهتر ریسک را کم می‌کند ولی حذف کامل rate limit را تضمین نمی‌کند.
5. دادهٔ مفیدی که تصمیم یا کیفیت پاسخ را عوض می‌کند حذف نشود؛ برای follow-upهای کوتاه مثل «قیمتش؟» تاریخچهٔ مرتبط باید به نود مربوط برسد.

## 7.1 شواهد بهینه‌سازی context که از قبل داریم
این موارد از فاز retrieval ثبت شده‌اند و نباید دوباره از صفر ممیزی شوند:
- Task Generator: ورودی‌های انتخاب‌شده برای سناریوی ثابت از 2591 به 2286 نویسه رسید؛ systemMessage فشرده 2376 نویسه بود؛ proxy مجموع از 5403 به 4662 نویسه کاهش یافت (−13.7%). این تعداد نویسه است، نه توکن دقیق.
- Product Query Builder: systemMessage از 2233 به 1445 نویسه کاهش یافت (−35.3%)؛ Execution 2212 برای follow-up «قیمتش؟» query مرتبط با محصول قبلی ساخت و Product_ID=1004 را رتبهٔ اول آورد. این یک نمونهٔ مثبت است، نه تضمین تمام follow-upها.
- تصمیم طراحی حاصل: همان اطلاعات مرتبطی که کیفیت نتیجه را بالا برد (مثل recent turns برای «قیمتش؟» و قواعد relation برای taskهای چنددامنه‌ای) باید شرطی و به نود درست برسد؛ حذف context فقط به‌خاطر بلند بودنش ممنوع است.
- در فاز پاسخ‌گو، فقط نودهای تازه یا نودهایی که واقعاً تغییر می‌کنند اندازه‌گیری شوند. شمار توکن واقعی اگر provider ارائه کرد ثبت شود؛ در غیر این صورت character-count proxy صریحاً به‌عنوان proxy گزارش شود.

## 8. ماتریس آزمون پذیرش پاسخ‌گو v0.1
نسخهٔ پایه تا عبور از این سناریوها آمادهٔ توسعهٔ بعدی محسوب نشود:
1. یک درخواست سادهٔ محصول با یک یا چند رکورد معتبر.
2. یک درخواست سادهٔ خدمت با فیلدهای موردنیاز.
3. درخواست چنددامنه‌ای محصول+خدمت؛ همهٔ زیرسؤال‌ها پوشش داده شوند.
4. درخواست محصول/خدمت با فیلتر دقیق و هیچ نتیجهٔ منطبق؛ پاسخ باید empty را درست توضیح دهد.
5. lookup error؛ پاسخ نباید نتیجهٔ ساختگی یا «ناموجود» بسازد.
6. یک دامنه success و دامنهٔ دیگر error/empty؛ قسمت معتبر حفظ و بخش ناموفق روشن شود.
7. درخواست follow-up کوتاه مانند «قیمتش؟» با context قبلی مشخص؛ مرجع به‌درستی وصل شود.
8. follow-up واقعاً مبهم با چند مرجع ممکن؛ clarification به‌جای حدس.
9. پیام غیرتجاری/سلام؛ پاسخ طبیعی بدون retrieval اضافه.
10. کنترل واحد پول، موجودی، زمان‌بندی، رزرو و قابلیت‌هایی که منبع تأیید نکرده است.
11. یک پاسخ طولانی یا چندبخشی: همهٔ درخواست‌های صریح پوشش داده شوند و تکرار کم باشد.
12. ورودی‌های مختلف با زبان و ساختار متفاوت، بدون hard-code دامنه/مقادیر کسب‌وکار در prompt.
13. کاهش context در حداقل یک سناریوی ثابت: کیفیت نباید بدتر شود و میزان صرفه‌جویی با معیار صحیح ثبت شود.

**CRM واقعی:** سناریوهای وابسته به سابقهٔ واقعی خرید/خدمت تا زمانی که دادهٔ CRM واقعی آماده شود `DEFERRED` می‌مانند؛ با شیت نمونه نباید ادعای اعتبار نهایی تاریخچه کرد.

هر تست باید ورودی، خروجی مورد انتظار، خروجی واقعی، Test ID، Execution ID و PASS/PARTIAL/FAIL/BLOCKED داشته باشد. خطاهای مدل، خطای داده و خطای پاسخ در سه دسته جدا ثبت شوند.


## 8.1 Runtime evidence update — 2026-10-12

- T-115 / 2390 showed that empty retrieval was phrased too strongly as unavailable and generated an unnecessary brand question.
- T-116 / 2394 passed after adding CRM/Strategy empty-result rules and deterministic Guard canonicalization. On a product-only `status=empty`, `result_count=0` request, CRM `ask_now=null`; Strategy retained unresolved `product_availability` and chose `unable_to_verify`; Writer produced a truthful no-match disclosure; Guard canonicalized exactly one sentence, removed current questions and duplicate caveats, left covered_requests empty, preserved unresolved product_availability, and marked review_required.
- Final T-116 response: “در نتایج فعلی کالایی با این مشخصات پیدا نشد؛ این نتیجه به‌تنهایی به معنی ناموجود بودن کالا در انبار نیست.” This wording explicitly does not prove out-of-stock.
- Post-T-120 cleanup LIVE-VERIFIED (2026-10-12T12:38:19.203Z): workflow `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `e7afdbca-bc88-4e7d-b1c3-6a65c577ba10`, 71 nodes, inactive/unpublished, TEMP callers disabled/restored, Response Guard disconnected. T-119 and T-120 canonicalization fixes remain live. No live Sheets/CRM/Qdrant retrieval or writes, no sender path, no messages/publication/activation.
- T-118 / Execution 2397 — PASS: required product retrieval `missing_result`, zero candidates; final answer disclosed inability to verify inventory, avoided no-match/out-of-stock claims, asked no irrelevant brand question, `covered_requests=[]`, unresolved `product_availability`, Guard `review_required`. Snapshot paths: `backups/bale_crm_2_t118_preflight_2026-10-12.json`, `backups/bale_crm_2_t118_execution2397_precleanup_2026-10-12.json`.
- T-117 / Execution 2395 — diagnostic FAIL: the reply said lookup error but was marked covered, unresolved was empty, and Guard passed. **Execution 2396 — PASS after a targeted Response Guard patch:** required product `status=error`, zero candidates; reply disclosed failure and did not imply empty/no-match or out-of-stock; no optional brand question; final `answer_status=unable_to_verify`, `covered_requests=[]`, unresolved `product_availability`, Guard `review_required`.
- T-119 / Execution 2398 was a diagnostic FAIL because the unresolved key was `availability`. Execution 2399 passed 7/7 after a targeted single-node Response Guard correction: a required product `partial` result with a matching row and missing/null Inventory now preserves canonical unresolved `product_availability`, keeps `covered_requests=[]`, `answer_status=unable_to_verify`, and `guard.status=review_required`. The final reply disclosed uncertainty without asserting in-stock or out-of-stock. Snapshot paths are documented in CURRENT_STATE.md and TEST_INDEX.md.
- T-120 / Execution 2400 was a diagnostic FAIL because the answer used unresolved keys `price_inquiry` and `price`, with `answer_status=partial`, despite no invented amount. **T-120 / Execution 2401 — PASS (8/8):** after a targeted Guard fix, required product-only `partial` retrieval with a matching record and missing/non-numeric Price yields canonical unresolved `product_price`, `covered_requests=[]`, `answer_status=unable_to_verify` when no requested fact is covered, and Guard `review_required`. The final reply disclosed missing price with no invented amount/currency.
- T-120 snapshots are listed in CURRENT_STATE.md and TEST_INDEX.md, including preflight, baseline Execution 2400, post-patch/pretest, Execution 2401 pre-cleanup and post-cleanup snapshots.
- T-121 / Execution 2402 — PASS WITH LIMITATIONS: required product retrieval `partial`, matching product Price=89000 and Inventory=4, no currency-unit metadata. Guard preserved the numeric value, introduced no currency, disclosed the missing unit, set unresolved `price_currency_unit`, `answer_status=partial`, and `review_required` without asking a question. The default partial-retrieval caveat was too broad because it also called the known numeric price unconfirmed; this needs a dedicated field-level caveat test/fix.
- T-122 reproduced a deterministic Guard bug: malformed `escapeRx` replacement prevented decimal `89.5` from matching the normalization regex, whereas integer `89000` matched. One-line fix in `Response Guard` uses standard regex metacharacter escaping.
- T-122 / Execution 2403 — PASS: synthetic Price=89.5, configured business unit=Toman, complete retrieval. Final answer preserved `89.5 تومان`; Guard passed and recorded `configured_currency_applied_to_source_prices`. The integrated answer path reached Response Guard; test used no live retrieval or customer data.
- T-121/T-122 snapshots are listed in CURRENT_STATE.md and TEST_INDEX.md. Final post-T-122 cleanup is live-verified: workflow `cba40171-a19c-4771-b8ac-67754ed96800`, inactive/unpublished, TEMP callers disabled/restored, Response Guard disconnected.
- **Coverage warning:** this evidence does not establish generic completeness or prove the six-agent architecture sufficient. Localized numeric formatting, multi-intent/multi-domain combinations, partial-field caveat precision, ambiguous references, no-match/error/truncation, model failure/invalid JSON, and customer-memory behavior remain separate acceptance dimensions. Do not declare complete until those are tested; classify any reproduced gap as prompt/node, data contract, orchestration, or demonstrated architectural limitation.
- T-123 / Execution 2404 — PASS for the tested localized grouped-decimal case. Synthetic Price=1234.5, configured unit تومان; final ۱٬۲۳۴٫۵ تومان, complete, unresolved empty, Guard passed. A separate 10-case static matrix passed 10/10 across Western/Persian/Arabic-Indic digits, grouping separators, U+066B, and multiple fractional digits. This is bounded coverage, not exhaustive number-format validation.
- T-123 snapshots are documented in CURRENT_STATE.md and TEST_INDEX.md. Cleanup is live-verified at version 32d59495-391b-4b4c-8450-03760f6195ef, inactive/unpublished; TEMP nodes disabled/restored, Response Guard disconnected.
- T-124 / Execution 2405 — PASS: partial-results disclosure now states that catalogue options/details may not be fully covered, instead of calling a present numeric Price/Inventory unconfirmed. Currency remains separately unresolved when the unit is not supplied. Snapshot paths are in CURRENT_STATE.md.
- T-125 / Execution 2406 — FAIL: on a mixed product+service request with product success and service partial, CRM Question Prioritizer asked for page count although the returned service record provided Price and Duration. Strategy marked service_price_and_duration unresolved even though Writer listed those values.
- T-126 / Execution 2407 — PASS control: same message/records with service retrieval metadata success/full removed that ask; both domains covered and Guard passed. This isolates the question to partial retrieval behavior.
- T-127 / Execution 2408 — PASS after one prompt-only change to CRM Question Prioritizer. Added a generic rule for source-backed service Price/Duration/Availability under partial retrieval and prohibited inferring page-count dependence without a source-backed policy or explicit request for a tailored estimate. The same partial scenario now has ask_now=null, both request parts covered, unresolved empty, incomplete service coverage disclosed, Guard review_required.
- T-127 cleanup is live-verified at version fdb46765-95e9-40b6-9b12-728d868d1975; TEMP nodes disabled/restored, Response Guard disconnected, inactive/unpublished. No live business data was accessed or changed.
- T-128/T-129 verified multi-product price attribution and suppression of duplicate generic `product_price`; the analogous inventory fix was covered in T-130 / Execution 2412. T-131 / 2413 passed one exact-versus-similar variant case. T-130-SP / Execution 2414 re-tested the stored T-120 single-product Price=null envelope: Guard correctly restored `unable_to_verify`, empty coverage and one standard `product_price` unresolved, even though Writer marked it complete. T-132 separately established a validator-branch graph disconnection (orchestration concern); it is not evidence on its own for or against six-agent sufficiency. Next probe: T-133 conflicting source values for one product/attribute.



## 8.2 Historical runtime evidence — T-142 and initial T-143 attempt (2026-10-12)

- **T-142 / Execution 2425 — PASS WITH LIMITATIONS for Guard disclosure; FAIL for upstream answer contract.** The synthetic fixture declared six matching product IDs and supplied five rows with Price=89000; retrieval status was partial/truncated with one omitted candidate. Product Evidence preserved counts but emitted no `limitations` or `reason_codes`; CRM asked an unrelated brand question and Strategy/Writer treated the price request as complete. Guard disclosed incomplete results and returned `review_required`. No fact or price was invented for the omitted record.
- **Initial T-143 attempt — BLOCKED before execution start.** A prompt-only rule was added to Product Evidence Analyst for explicit incomplete-coverage limitations and `incomplete_coverage`. The tool returned no execution ID on 2026-10-12; its outcome is superseded by the exact-fixture retry documented in Section 8.3.
- **Historical interpretation:** T-142 demonstrated the upstream output-contract gap; the successful T-143 target-node result is recorded in Section 8.3. Neither test establishes that the six-agent architecture is sufficient or insufficient.



## 8.3 T-143 retry runtime evidence — Execution 2426/2427 (2026-10-13)

- **Execution 2426 — BLOCKED before Product Evidence.** `Customer State & Style Analyst` failed when the Groq HTTPS request socket disconnected before secure TLS was established. No conclusion about the T-143 prompt was drawn from that failed run.
- **Execution 2427 — Product Evidence targeted PASS.** With the exact T-142 synthetic fixture and no prompt changes, the node preserved `retrieval_status=partial`, `coverage.result_count=6`, `coverage.included_count=5`, `coverage.truncated=true`, and emitted the explicit limitation “5 of 6 matching records were supplied; 1 record omitted” with `reason_codes=["incomplete_coverage"]`. No fact or price was inferred for the omitted record.
- **End-to-end answer contract FAIL.** CRM Question Prioritizer still asked an unrelated brand question; Response Strategy marked the response `complete` despite the incomplete-coverage limitation. Writer and Guard disclosed incomplete results, but kept price covered and unresolved requests empty; Guard ended `review_required`. Product Evidence and CRM are parallel branches from Build Answer Context, while Strategy receives merged analyses; these outputs identify distinct branch/strategy contract defects, not proof of a six-agent architectural limit.
- **Cleanup verified:** workflow `bale_crm 2` remains inactive/unpublished, 71 nodes, zero triggers; TEMP nodes disabled, original input code/route restored, Response Guard disconnected; CRM T-137/T-140 and Product Evidence T-139/T-143 rules persist.
- Snapshot chain: `backups/bale_crm_2_t143_retry2_preflight_2026-10-13.json`, `backups/bale_crm_2_t143_execution2426_agent_error_precleanup_2026-10-13.json`, `backups/bale_crm_2_t143_execution2427_result_precleanup_2026-10-13.json`, `backups/bale_crm_2_t143_execution2427_postcleanup_2026-10-13.json`.
- Next tests must isolate CRM’s unnecessary brand question and Strategy’s incomplete-coverage decision separately, without changing Product Evidence in either test.




## 8.4 T-144 runtime evidence — CRM question suppression under partial coverage (2026-10-13)

- **Execution 2428 — PASS for the isolated CRM hypothesis.** Changed only `CRM Question Prioritizer.options.systemMessage`, adding a generic rule that system-side partial/truncated retrieval must not be compensated for by an unrelated customer preference question. The exact T-142 fixture was replayed without changes to CRM input Expression, Product Evidence, Strategy, Writer, Guard, or graph outside the temporary test route.
- CRM returned `ask_now=null`, `resolved_questions=[]`; the unrelated brand question present in Execution 2427 was suppressed.
- Product Evidence regression control remained correct: `retrieval_status=partial`, result_count=6, included_count=5, truncated=true; explicit one-omitted limitation and `reason_codes=["incomplete_coverage"]`; no omitted-record fact invented.
- **Known separate issue:** Response Strategy and Writer still marked the answer complete with price covered, despite the incomplete-coverage evidence. Response Guard normalized final `answer_status=partial`, appended the incomplete-results notice and returned `review_required`. T-145 will isolate Strategy's handling of `incomplete_coverage`; don't change Product Evidence or CRM during that test.
- Cleanup/read-back: workflow `5JoiNHqrA5YFLnYS`, version `f3fc19b2-c11d-4923-b4f2-294613e1b24d`, inactive/unpublished, 71 nodes, zero triggers; TEMP disabled/restored, Response Guard disconnected. No real external I/O or messages.
- Snapshots: `backups/bale_crm_2_t144_crm_partial_coverage_prepatch_2026-10-13.json`, `backups/bale_crm_2_t144_crm_partial_coverage_postpatch_pretest_2026-10-13.json`, `backups/bale_crm_2_t144_crm_partial_coverage_execution2428_precleanup_2026-10-13.json`, `backups/bale_crm_2_t144_crm_partial_coverage_execution2428_postcleanup_2026-10-13.json`.



## 9. مسیر پیاده‌سازی و اعتبارسنجی — به‌روزشده پس از T-127
1. پیش از هر تغییر، نسخهٔ زنده و safety metadata را بخوان؛ snapshot هدفمند ذخیره کن؛ فقط یک فرضیه و یک تغییر در هر تست.
2. T-137: patch only CRM Question Prioritizer's systemMessage with a strict final override for direct factual queries whose matching candidate values agree; replay exact T-136 envelope. Do not change Product Evidence/Strategy/Writer/Guard in this test.
3. سپس ماتریس generic را برای product-only, service-only, mixed-domain, multi-intent, multi-product, empty/error/missing_result/partial/truncation، reference ambiguity، CRM memory, malformed agent output و timeouts تکمیل کن؛ هر نتیجه PASS, PASS WITH LIMITATIONS, FAIL, BLOCKED یا UNTESTED ثبت شود.
4. برای هر gap یک reproduction مستقل بساز؛ سپس به‌عنوان prompt/node defect، data contract issue، orchestration/merge defect یا demonstrated architectural limitation طبقه‌بندی کن. تنها دستهٔ آخر توجیه بحث بازطراحی ساختاری است؛ تعداد Agentها را از پیش کافی یا ناکافی اعلام نکن.
5. تا تصمیم جداگانهٔ کاربر، workflow inactive/unpublished بماند؛ هیچ sender path، پیام واقعی، Sheet writeback یا Qdrant/CRM write وارد این مرحله نشود.
## وضعیت checkpoint
- Design/runtime: اسکلت چندعامله در Draft پیاده‌سازی شده؛ آزمون‌های مصنوعی محدود T-116 تا T-122 به‌صورت runtime اجرا شده‌اند. این به معنی پوشش کامل یا آمادگی انتشار نیست.
- Workflow publication/outbound: ممنوع تا اعلام جداگانه.
- Retrieval contract: `retrieval-aggregation/1.0.0` ثابت و نقطهٔ ورودی پاسخ‌گو.
- Open issues: T-129 left a separate Persian copy issue for an independent writing-only regression; T-132 identified an unpatched Request Validator → Parse Validator Output graph disconnection. T-133 / Executions 2415–2416 showed repeated optional brand questions and failure to represent conflicting Price values as unresolved. T-134 isolates the question-priority behavior; architecture sufficiency remains unproven.
- Architectural sufficiency: نامشخص؛ فقط پس از ماتریس پذیرش generic و شواهد شکست/موفقیت قابل قضاوت است.

 
## 10. CRM-aware multi-agent scaffold — Draft v0.2 checkpoint (2026-10-11)

This revision incorporates the user's CRM goals while preserving one customer-facing response and the stable retrieval aggregation contract.

### Runtime shape added to the inactive draft

`Knowledge Builder`
→ `Build Answer Context` (deterministic projection, no LLM, no writes)
→ parallel analysis:
- `Customer State & Style Analyst`: stage/intent, communication style, relevant confirmed facts, complaint/support and human-handoff signal.
- `CRM Question Prioritizer`: resolve an existing open question when clearly answered; propose at most one material question to ask now; defer only a small number of high-value fields with a future trigger; no survey tasks in this phase.
- `Product Evidence Analyst`: evidence-only product summaries, conditional on product being requested.
- `Service Evidence Analyst`: evidence-only service summaries, conditional on service being requested.
→ `Merge Answer Analyses` and `Build Response Planning Context`
→ `Response Strategy Agent` (decides objectives, sections, selection IDs, ask/defer, tone/length, sales intensity and human handoff; does not write prose)
→ `Build Response Writer Context`
→ `Response Writer Agent` (the only customer-facing writer)
→ `Response Guard` (deterministic contract, retrieval-status and evidence-ID checks; not a semantic fact checker).

The product and service agents are guarded by IF nodes so a non-requested domain does not consume an LLM call. If not requested, a deterministic skip record is sent to the analysis merge. The final output is not connected to a Send/Bale path.

### CRM open-question policy

- Store important, unresolved questions with a stable question ID, target field, priority, ask condition, attempt state and answer/source when resolved.
- Do not ask on every turn: at most one current question, only when its answer materially affects the present request. Otherwise defer it; survey/satisfaction collection is out of scope for this response phase.
- If the current message clearly answers an open question, emit a structured resolution/update candidate with its source and value. If information is found in reliable memory, reuse it and avoid asking again.
- Closing a question means taking it out of the active question list, not deleting the historical record.
- This scaffold currently emits proposed CRM updates as guarded output. It does **not** yet write to Google Sheets. The actual customer-sheet commit/write must be designed against the real sheet schema before being connected.

### Token and concurrency policy

- Each role receives only its assigned projection; raw retrieval diagnostics and unrelated domains are not passed in prompts.
- Customer/style and CRM-question analysis can run in parallel with the conditional domain evidence agents. The strategy and writer run after those outputs are merged because their decisions depend on the analysis.
- Separate API keys in the same Groq organization do not multiply organization-level TPM. Project-specific credentials help separation/usage tracking and per-project model limits, but organization limits remain the upper bound. Source: https://console.groq.com/docs/rate-limits and https://console.groq.com/docs/projects.
- Model nodes currently use these configured model IDs: GPT-OSS-20B (customer/state and service evidence), Qwen 3.8 27B (CRM questions and strategy), and GPT-OSS-120B (product evidence and final writer). Actual availability and limits must be confirmed in the user's Groq console.
- All six Groq model nodes were added without credentials. Do not execute until credentials are assigned. A credential per node is an access/audit choice, not a way to multiply the same organization's quota.

### Current implementation limits

- This is scaffolding only. It has not been executed because the six Groq credentials are intentionally pending.
- Customer sheet writes, survey, scheduled follow-up/lifecycle engine, human support inbox/assignment, semantic LLM review and outbound message delivery are not implemented in this step.
- The deterministic Response Guard checks schema, required retrieval status, non-empty answer and referenced evidence IDs only; it does not prove semantic truth by itself.
- The context projection caps each requested domain at 12 records; if more are returned it marks truncation and the downstream agents must not claim an exhaustive result.


## 11. Live verification and Indexer security boundary — 2026-10-11
- Main live draft was found to have reverted to 49 nodes and the old unversioned Knowledge Builder code. It was restored to the verified 71-node snapshot and immediately read back. Current versionId is `c1b1416a-b68c-4009-bdf0-1848a0bf1102`; both TEMP test nodes are disabled; no Send/Bale path is connected. This restore did not activate/publish the workflow.
- Product Indexer is reported active, but its active version (`38f32a65-5c5e-456c-b565-893d197fc7e6`) differs from its draft (`03fdb420-b7e7-425f-a3ea-3256cfdb0a4c`). Do not assume draft edits affect production until a separately authorized publish.
- Product/Service Lookup depend on the `product-search` and `service-search` HTTP gateways. Two draft Code guards now reject any mode other than `search` and force the corresponding domain. They are not active until a separate publish is approved.
- Security issue: webhook authentication is unset, an execution showed a Tailscale Funnel request, and the shared loader defaults unspecified mode/operation to `index`. Until authenticated and protected, a caller can potentially reach the Qdrant upsert path through search routes. The UUID webhook may be the ingestion path; it has no caller in workflows available to MCP but could have an external caller.
- Security issue: inline Gemini API key present in `HTTP Gemini` must be revoked/rotated and replaced with a protected credential. Qdrant REST over HTTP is technically supported, but current requests have no Qdrant auth header; verify local/private binding and firewall, and use authentication/TLS where the network is not fully trusted.


## 12. T-088 — price currency configuration and runtime result (2026-10-11)
- The stable business configuration field is `price_currency_unit`. `Build Business Profile` prefers an explicit `row.price_currency_unit` value when the source column exists.
- Current pilot-only override: if that field is empty and `business_id === "A001"`, the workflow supplies `تومان`. No other business ID inherits the override. This is a temporary workflow-level fallback; `Business_Config_Master` has not been edited.
- The value is propagated through `Knowledge Builder`, `Build Answer Context`, `Build Response Planning Context`, `Build Response Writer Context` and `Response Guard`. Writer prompt treats the configured unit as authoritative; Guard formats only source Price values and corrects conflicting labels to the configured unit without changing the amount.
- Execution 2282 was an unsuccessful acceptance attempt: a missing projection in Response Planning Context and a stale Guard check caused the currency to remain unresolved. Both gaps were fixed.
- Execution 2287 passed the mixed live product/service currency test: Product_ID 1016 Price=3200000 rendered as `3,200,000 تومان`; Service_IDs 2001/2002 Price=250000 rendered as `250,000 تومان`; Guard status `passed`, no currency-unresolved diagnostic.
- The output used `clarification_required` because the CRM prioritizer approved one question about prior oil dissatisfaction. Product record 1016 did not include exact model code `P-206-55`; the reply disclosed that the exact code could not be verified.
- No Google Sheets/Qdrant/CRM writes, outbound sends or workflow publication/activation occurred. TEMP caller test nodes are disabled; Response Guard remains disconnected. Final version: `c68f8bff-dcc9-42b4-a5cf-957eab3939ec`, 71 nodes.
- Acceptance is limited to the currency path on one mixed-domain scenario. T-089 must still test product-only and service-only live cases before the next go/no-go decision.


## 13. T-089/T-090 acceptance evidence — 2026-10-11
- T-089 Execution 2292 passed product-only response: Product_ID 1016, Price=3200000, Inventory=5; final price 3,200,000 تومان; Guard=passed.
- T-089 service-only executions 2295/2298 revealed a raw retrieval filter-loss defect even though customer-facing text selected the correct 206 services. Task Generator emitted filter aliases using mixed casing. The previous node added lowercase relation constraints but retained mixed-case aliases; Build Final Tasks removed unsupported keys and lost the car constraint.
- T-090 changed the existing Enforce Configured Relation Filters node to canonicalize filter keys case-insensitively using the configured alias names for each domain. This is config-driven, not hard-coded to auto services or a particular vehicle. Alias-equivalent conflicts throw instead of silently choosing a value.
- Execution 2301 passed live service-only validation: Service Lookup count=2, IDs 2001/2002, both Peugeot 206; final price 250,000 تومان, duration 30 minutes, availability supported by source. Guard=passed and evidence fields included Availability.
- T-088/T-089 currency: A001 temporarily uses price_currency_unit=تومان; explicit source config takes precedence and other business IDs remain unset. No Sheet writes, publication, or outbound sends occurred.
- Separate remaining catalog issue: Product_ID 1016 has no source evidence for exact model code P-206-55. The writer disclosed uncertainty. Do not treat semantic match as exact code confirmation. T-091 should trace source-row fields, Product Indexer metadata, and lookup output before choosing a fix.
- Final T-090 live draft: 01b2ab6a-0967-45e1-a712-7fa63cdce5f6, 71 nodes, inactive/unpublished, no production triggers; TEMP caller nodes disabled and restored; Response Guard remains disconnected.
- Snapshot/report: backups/bale_crm_2_t090_filter_normalization_final_2026-10-11.json, backups/bale_crm_2_t089_t090_acceptance_2026-10-11.json.


## 14. T-091 through T-094 source/schema, exact-code safety and acceptance — 2026-10-11T16:29:00.090Z
- T-091 read the live Google Sheet Bale_CRM_Test/product through temporary read-only execution 2304 (helper archived afterward). It returned 20 rows with columns Product_ID, Name, Category, Price, Inventory, Brand, Car, Description. Product 1016 is battery 55Ah for Peugeot 206 with price 3,200,000, stock 5, brand Sepahan, no exact P-206-55 code.
- Active Product Indexer payload is explicitly assembled with Product_ID, Name, Category, Price, Inventory, Description, Brand, Car. Query preserved P-206-55 but retrieval returned Product_ID 1016 semantically; do not treat it as exact-code match.
- T-092 Response Guard recognizes explicit model/code-like identifiers; if missing from product records it marks unresolved/partial/review-required, rewrites unsupported exact-match wording to source-grounded record details, and keeps a corresponding CRM memory candidate as mentioned, not confirmed. Execution 2314 is accepted after earlier failed iterations.
- T-093 Execution 2317: normal no-code product query passed with 3,200,000 Toman and Inventory 5; no false code-warning.
- T-094 Execution 2321: mixed product+service query passed. Product 1016 for Peugeot 206; services 2002/2001 for Peugeot 206 only, price 250,000 Toman, duration 30 minutes, availability/specs supported. Both domain evidence entries present; Guard passed.
- Pilot currency: only business A001 defaults to Toman as a temporary workflow-level assumption; explicit source price_currency_unit takes precedence. No sheet values or schema were written.
- Final state: workflow version ae943831-65da-4f32-b73a-312554b8c61c, 71 nodes, inactive/unpublished, no production triggers; test callers disabled/restored, temporary source reader/trigger removed or archived, Response Guard disconnected. No business-data writes or outgoing messages.
- Source limitation: exact Product_Code filtering cannot be proven until authoritative codes exist in source and are carried in the index payload. Do not populate P-206-55 without an authoritative mapping.
- Next acceptance step: T-095 audit role-specific Answer System projections and character sizes on execution 2321. Character counts are proxies, not exact token usage.



## 8.2 Evidence T-128/T-129 — multi-product attribute attribution and unresolved contract

- T-128 synthetic case requested prices for two named products with required product retrieval marked partial. One matching row had numeric Price=89000 and the second row had Price=null. Correct per-record attribution and no invented price passed, but Response Guard emitted both a product-specific unresolved request and generic `product_price`.
- T-129 changed only the partial-product-price branch in Response Guard. When every missing-price row already has a product-specific unresolved request matching the row's normalized name/ID, the generic unresolved alias is suppressed. Generic fallback remains for cases where a specific unresolved request is absent. Execution 2410 passed 11 targeted checks, including correct known-price coverage, item-specific missing-price uncertainty, partial status and Guard review.
- This evidence isolates one local output-contract/normalization defect; it does **not** establish overall architecture completeness. It also does not demonstrate that six agents are inherently insufficient. The system remains under validation.
- Generic completeness gates still need to cover, at minimum: two or more products with overlapping names, multiple requested attributes per product, different missing fields on different rows, price units/currency missing, partial/empty/error retrieval, mixed product/service requests, ambiguity and follow-up references, conflicting source records, duplicates/variants, and evidence attribution through the final Guard.
- Structural-review trigger: if failures recur across independent domains/scenarios and cannot be resolved with a narrow, contract-preserving prompt/Guard correction, document the repeated failure mode and evaluate agent responsibilities, handoff schemas, evidence lineage and whether an explicit deterministic per-request/per-record coverage matrix is needed. Do not add agents or nodes based on a single narrow regression.
- Known copy issue from T-129: missing-price Persian wording redundantly communicates absence/unverifiability; fix separately under a dedicated copy regression so it does not get mixed with contract behavior.



## 8.3 Evidence T-130 — cross-product/cross-attribute contract

- Synthetic partial-retrieval case asked for both Price and Inventory on two products with complementary missing fields. The final answer correctly attributed notebook Price=89000 and pen Inventory=12, while notebook Inventory and pen Price remained unresolved.
- Baseline Execution 2411 showed the availability analogue of the T-128 duplicate: item-specific notebook Inventory unresolved plus generic `product_availability`. A targeted Response Guard change now preserves specific unresolved Inventory requests when every missing-Inventory row matches a specific request by normalized name/ID; otherwise it retains the generic fallback.
- Execution 2412 passed 13 targeted checks: known fields remained covered, missing fields stayed attached to their own product, no generic price/availability duplicate, partial status, Guard review, no unnecessary question.
- Two related Guard-level normalization defects were found across price and inventory. Both were corrected locally; this suggests reviewing the general per-record/per-attribute unresolved contract, but is not enough to conclude the six-agent architecture is inadequate or complete.
- Next completeness probes should include similar variants, distinguishing model/size attributes, empty/error/partial retrieval, mixed domains, ambiguous follow-ups, conflicting evidence and exact identifiers. If related failures recur in independent agent handoffs, evaluate a deterministic coverage matrix or clearer output contract before considering more agents/nodes.



## 8.4 Evidence T-131 — exact versus similar product variant

- The exact requested model had Price=null while a distinct similar variant had a source-backed numeric price. The final answer preserved the distinction and attributed the price only to the similar variant; exact-model price stayed unresolved. Execution 2413 passed 11 targeted checks.
- This validates only one model-variant scenario. More cases are needed for overlapping names, trim/size/model suffixes, ambiguous identifiers, partial or empty retrieval and evidence attribution.
- A separate unresolved structural question remains: n8n repeatedly warns that `Edit Fields` and `Parse Validator Output` have no incoming connection. Their purpose and whether they are intentionally orphaned or accidentally disconnected must be determined from the live graph and expressions before any edit. Do not reconnect or delete based only on the warning.



## 8.5 T-132 structural audit — validator branch disconnected

- Live graph evidence shows `Request Validator` has no outgoing connection, while `Parse Validator Output` has no incoming connection but feeds `Merge2` input 1. The parser reads `$input.first().json.output` and validates the action/reason produced by Request Validator. `Merge2` is `combineByPosition`, receiving input 0 from `Merge1` and input 1 from the disconnected parser.
- This is a high-severity structural concern: the validator result cannot reach the parser through the current graph. Full runtime impact still requires a controlled synthetic end-to-end branch test.
- **Resolved in T-159:** after a version-matched snapshot and reversible test, one permanent main connection `Request Validator` output 0 → `Parse Validator Output` input 0 was added. Synthetic Executions 2452 (direct_reply/casual_message) and 2453 (planner/business_request) both preserved action/reason through Parser and Merge2 into If while downstream planner/retrieval branches were isolated. Full planner/retrieval end-to-end remains untested; see §8.28 and T-159 snapshots.
- `Edit Fields` is another no-incoming node with a hard-coded test payload; the only trigger node is disabled TEMP Caller Test Trigger. The intended external entry point for this workflow is not established. Do not infer production readiness or activate this workflow.
- Snapshot: `backups/bale_crm_2_t132_graph_audit_2026-10-12.json`.



## 8.6 Evidence T-130-SP — single-product regression using the T-120 envelope (Execution 2414)

- The project repository already uses test ID T-130 for the two-product/complementary-field test at Execution 2412. To preserve history, this re-run of the T-120 single-product case is named **T-130-SP**.
- The stored synthetic envelope requested the price of one «دفتر طراحی A3» record (`Product_ID=SYNTH-PROD-A3`) with required product retrieval `partial`, `Price=null`, `Inventory=4` and configured currency unit تومان. Only the answer layer was executed.
- Writer output was semantically truthful but contract-invalid: it said the price was not recorded while returning `answer_status=complete`, `covered_requests=["price_inquiry"]`, and no unresolved request. `Response Guard` normalized this to `answer_status=unable_to_verify`, `covered_requests=[]`, one standard unresolved `product_price`, `guard.status=review_required`; diagnostic `partial_product_price_canonicalized` appeared and the T-129 item-specific preservation branch did not activate.
- **PASS, 9/9 checks:** no fabricated amount/currency; standard `product_price` unresolved; no duplicate or item-specific misclassification; no unrelated question; all relevant nodes successful. No Sheets/CRM/Qdrant/retrieval/send nodes executed. Post-cleanup read-back confirmed inactive/unpublished, zero triggers, 71 nodes, original TEMP code/route, TEMP nodes disabled and Response Guard disconnected.
- Evidence: `backups/bale_crm_2_t129_postcleanup_verified_preT130_2026-10-12.json`; `backups/bale_crm_2_t130_sp_execution2414_postcleanup_2026-10-12.json`.
- Interpretation: this confirms Guard-level status/coverage correction for one missing-price item; it does not establish end-to-end reliability or six-agent architectural sufficiency. Next: T-133 conflict-handling probe with synthetic same-product rows and no source precedence.


## 8.7 Evidence T-133 — conflicting same-identity Price values and unrelated clarification (Executions 2415–2416)

- The synthetic envelope contained two source rows sharing `Product_ID=SYNTH-PROD-A3` and name «دفتر طراحی A3», with Price=89000 vs Price=92000, successful/complete retrieval and no precedence metadata.
- Both executions failed the expected response contract. Product Evidence preserved both values but exposed no `limitations` or `reason_codes`; Strategy marked the requested price `complete` with no unresolved request while forwarding a brand-preference question. Writer/Guard returned only that optional question. In Execution 2416, one input-only control was applied: `customer.context.preferences.brand_preference=none; no specific brand preference`. The same question persisted and Writer used raw unresolved key `price`; Guard still reported `passed`.
- The CRM Question Prioritizer system prompt already explicitly prohibits brand questions on direct factual price requests unless the preference is genuinely necessary to distinguish candidates. The two outputs conflict with that instruction. The Guard only has explicit brand-question suppression for empty product results, not a general factual-request/question-relevance check.
- Classification: a prompt-following/runtime issue plus a data-contract/evidence-lineage issue because identical record IDs make the conflicting rows indistinguishable downstream; additionally, Guard acceptance is too permissive for this case. These are local defects to test and classify, not proof that six agents are inherently insufficient.
- Snapshot trail: `backups/bale_crm_2_t133_conflicting_price_preflight_2026-10-12.json`, `backups/bale_crm_2_t133_execution2415_postcleanup_2026-10-12.json`, `backups/bale_crm_2_t133_control_r1_preflight_2026-10-12.json`, `backups/bale_crm_2_t133_control_r1_execution2416_postcleanup_2026-10-12.json`.
- Next: T-134 single-record, source-backed price with complete retrieval, specifically to test whether optional brand questions are suppressed when there is no candidate ambiguity.


## 8.8 Evidence T-134 — single-row source-backed price control (Execution 2417)

- The synthetic envelope contained one matching product record (`Product_ID=SYNTH-PROD-A3`, Name «دفتر طراحی A3», Price=89000, Inventory=4) under required successful/complete product retrieval, with configured currency unit تومان. Customer context had no brand preference.
- **PASS, 7/7 checks.** CRM Question Prioritizer returned `ask_now=null`; Strategy `ask_question=null`, `answer_status=complete`, unresolved empty; Writer and Guard returned «قیمت دفتر طراحی A3 89,000 تومان است.», `covered_requests=["price"]`, unresolved empty; Guard `passed`. No prompt/node changes and no real retrieval or sending.
- Comparison with T-133 / 2415–2416: the optional brand question did not appear when there was one candidate; it appeared twice with two same-ID/name rows and did not disappear even when customer preference explicitly said none. This localizes the behavior to the multi-row/conflict case but does not yet distinguish candidate-count behavior from conflicting-price behavior.
- Cleanup read-back and snapshot: `backups/bale_crm_2_t134_preflight_2026-10-12.json`, `backups/bale_crm_2_t134_execution2417_postcleanup_2026-10-12.json`. Workflow remains inactive/unpublished, 71 nodes, zero triggers, TEMP nodes disabled/restored, Response Guard disconnected.
- Next T-135: keep two duplicate-identity rows from T-133-R1 and change only the second price 92000→89000. Determine whether the question is linked to duplicate candidate cardinality or the value conflict.


## 8.9 Evidence T-135 — duplicate-identity rows with agreeing Price (Execution 2418)

- Same synthetic request and two same-ID/name rows from T-133-R1, successful/complete product retrieval, both Price=89000, Brand=null, explicit `brand_preference="none; no specific brand preference"`. The only change versus T-133-R1 was the second row Price 92000→89000.
- CRM Question Prioritizer still asked for brand preference. Product Evidence emitted both rows with no limitation/reason code. Strategy marked complete/no unresolved but carried the question. Writer produced the source-backed price plus the question; Guard downgraded status to `clarification_required` but returned `guard.status=passed`.
- This rules out price conflict as the sole cause of the unrelated brand question. It correlates with duplicate/multiple candidate rows, but whether the duplicated Product_ID or cardinality in general triggers it is not yet distinguished. This is not proof of architectural insufficiency.
- Snapshot evidence: `backups/bale_crm_2_t135_consistent_duplicate_price_preflight_2026-10-12.json`; `backups/bale_crm_2_t135_execution2418_postcleanup_2026-10-12.json`.
- Next: T-136, same-name same-price multiple candidates but with distinct Product_IDs, changing only the second ID.


## 8.10 Evidence T-136 — multiple same-name candidates with unique IDs and agreeing facts (Execution 2419)

- Two candidates had distinct IDs (`SYNTH-PROD-A3`, `SYNTH-PROD-A3-B`) but identical Name «دفتر طراحی A3», Price=89000, Inventory=4, Brand=null; retrieval was successful/complete and customer preference explicitly said no brand preference.
- CRM Question Prioritizer still asked for brand with `reason_codes=["disambiguation_needed"]`; Product Evidence exposed both source records but no limitation/reason code; Strategy moved to `clarify` and omitted a usable `Price` evidence field; Writer returned only the question plus raw unresolved `price`; Guard reported `passed` despite that contract mismatch.
- The defect is now correlated with multiple candidates generally, not just duplicate IDs or conflicting prices. First remediation hypothesis is prompt following/question priority in CRM Question Prioritizer, with insufficient Guard validation as a separate downstream gap. A one-node prompt patch and exact replay will test the first hypothesis. This is not proof of architectural insufficiency.
- Snapshot evidence: `backups/bale_crm_2_t136_distinct_product_ids_preflight_2026-10-12.json`; `backups/bale_crm_2_t136_execution2419_postcleanup_2026-10-12.json`.


## 8.11 Evidence T-137 — multi-candidate consistent-price question suppression (Execution 2420)

- T-137 changed only `CRM Question Prioritizer.options.systemMessage`: a strict final override for direct factual requests when all matching candidates agree on the requested non-empty field. The original prompt and user-input expression remain unchanged before the appended suffix.
- Exact T-136 fixture replayed: same name, two distinct IDs, both Price=89000, Brand=null, complete retrieval and explicit no-brand preference. CRM returned `ask_now=null`; Strategy answered with no question; Writer/Guard gave «قیمت دفتر طراحی A3 برابر با 89000 تومان است.», `covered_requests=["price"]`, no unresolved fields, no brand question; Guard passed. **PASS, 10/10 acceptance checks.**
- Product Evidence still surfaced `Size not supplied in the product record`; that was non-blocking because price was the explicitly requested field. No external retrieval or sender node executed.
- Prepatch and post-cleanup evidence: `backups/bale_crm_2_t137_crm_question_prioritizer_prepatch_2026-10-12.json`, `backups/bale_crm_2_t137_postpatch_pretest_2026-10-12.json`, `backups/bale_crm_2_t137_execution2420_postcleanup_2026-10-12.json`.
- Interpretation: the question-priority failure with consistent prices and multiple candidates was fixed by one prompt-level change in this controlled replay; this does not establish conflict handling, JSON/error paths, or overall system completeness. Next T-138 tests two disagreeing source Price values without modifying prompts.


## 8.12 Evidence T-138 — conflicting Price values after question-suppression patch (Execution 2421)

- The T-137 override correctly stopped the unrelated brand question (`ask_now=null`) for two candidates with distinct IDs and the same requested name, but Prices differed (89000 vs 92000). CRM nevertheless called 89000 resolved. Product Evidence emitted no conflict limitation or reason code, Strategy marked complete/no unresolved, and Writer/Guard listed both amounts as a complete answer. Guard passed.
- **FAIL for conflict contract.** The system did not fabricate a value, but did not preserve the price request as unresolved/conflicted. This is not an issue with brand-question suppression any longer; it is conflict representation and downstream trust in resolved fields.
- Product Evidence `systemMessage` currently covers missing attributes and retrieval/coverage, but inspection found no rule for different non-empty values for the same requested field across multiple matching candidates. T-139 will patch only this agent prompt to emit explicit limitations and `requested_field_conflict`, then repeat the same envelope.
- Evidence: `backups/bale_crm_2_t138_conflicting_prices_preflight_2026-10-12.json`, `backups/bale_crm_2_t138_execution2421_postcleanup_2026-10-12.json`.


## 8.13 Evidence T-139 — source conflict surfaced, but stale CRM resolution remains (Execution 2422)

- A prompt-only patch to Product Evidence Analyst made it emit an explicit Price-conflict limitation with exact source IDs/values and `reason_codes=["requested_field_conflict"]`, without mislabeling the successful retrieval as an error. Strategy correctly marked price unresolved; Writer/Guard returned `partial`, covered empty, and did not present either value as definitive.
- The exact same run showed a separate cross-agent inconsistency: CRM Question Prioritizer still put `Price=89000` in `resolved_questions` despite the source conflict, and Response Guard copied that stale value into `crm_updates.resolved_questions` while Guard status remained passed. No CRM write occurred.
- Classification: Product Evidence prompt issue was fixed in this test; remaining defect is CRM Question Prioritizer output contract/logic and Guard's lack of a consistency cross-check against product conflicts. Next T-140 changes only CRM Question Prioritizer's systemMessage to prohibit catalog facts in `resolved_questions` unless they answer an existing customer/open question.
- Snapshots: `backups/bale_crm_2_t139_product_evidence_prepatch_2026-10-12.json`; `backups/bale_crm_2_t139_postpatch_pretest_2026-10-12.json`; `backups/bale_crm_2_t139_execution2422_postcleanup_2026-10-12.json`.


## 8.14 Evidence T-140 — CRM resolved-question ledger contract (Execution 2423)

- Patched only CRM Question Prioritizer `options.systemMessage` so `resolved_questions` may contain only an answer to a pre-existing open customer question, not catalog/source facts. With `open_questions=[]` and two conflicting Prices (89000/92000), CRM returned `ask_now=null` and `resolved_questions=[]`.
- Product Evidence T-139 preserved conflict metadata; Strategy/Writer kept price unresolved and response partial; Guard `crm_updates.resolved_questions=[]`. **PASS, 11/11 checks.** No CRM write or sender executed.
- Cleanup/snapshot: `backups/bale_crm_2_t140_crm_question_prioritizer_prepatch_2026-10-12.json`, `backups/bale_crm_2_t140_postpatch_pretest_2026-10-12.json`, `backups/bale_crm_2_t140_execution2423_postcleanup_2026-10-12.json`.
- Next T-141 is a single-record known-price regression; no prompt/node change.


## 8.15 Evidence T-141 — single-record known-price regression (Execution 2424)

- Replayed the T-134 single-row `Price=89000` fixture without prompt/node changes after T-139 Product Evidence conflict handling and T-140 CRM resolved_questions contract patches.
- CRM `ask_now=null`, `resolved_questions=[]`; Product Evidence no conflict marker; Strategy/Writer complete with the source-backed answer «قیمت دفتر طراحی A3 برابر با 89000 تومان است.», `covered_requests=["price"]`, unresolved empty; Guard passed and CRM updates had no resolved question.
- **PASS, 12/12 checks.** This closes the simple-price regression caused by the two contract patches, but does not establish behavior under truncated coverage.
- Snapshots: `backups/bale_crm_2_t141_single_record_price_preflight_2026-10-12.json`; `backups/bale_crm_2_t141_execution2424_postcleanup_2026-10-12.json`.
- Next T-142 targets coverage/truncation: six matching retrieval result IDs, five product rows passed to evidence analysis, one omitted.


## 8.16 Evidence T-142 — truncated product coverage (Execution 2425)

- Synthetic retrieval declared six matching result IDs, passed five visible rows with Price=89000, and marked retrieval partial/truncated with one omitted result.
- Product Evidence correctly returned coverage result_count=6, included_count=5, truncated=true, and retrieval_status=partial, but limitations and reason_codes were empty. CRM asked about brand, while Strategy/Writer marked complete and covered price. Guard appended an incomplete-results disclosure and returned review_required. No omitted-row price was invented.
- Verdict: PASS WITH LIMITATIONS for Guard disclosure, FAIL for the upstream answer contract.
- Snapshot trail: `backups/bale_crm_2_t142_truncation_coverage_preflight_2026-10-12.json`; `backups/bale_crm_2_t142_execution2425_postcleanup_2026-10-12.json`.

## 8.17 T-143 — coverage-rule patch with execution blocked

- Product Evidence Analyst systemMessage now includes `INCOMPLETE COVERAGE / TRUNCATION RULE`, requiring a limitation and `incomplete_coverage` reason code for partial/truncated or incomplete result sets.
- The prompt change passed live read-back. The manual execution request was blocked before an execution ID was returned, so T-143 is BLOCKED, not pass/fail. TEMP was restored/disabled and workflow safety read-back passed.
- Snapshot: `backups/bale_crm_2_t143_product_evidence_prepatch_2026-10-12.json`, `backups/bale_crm_2_t143_product_evidence_postpatch_pretest_2026-10-12.json`, `backups/bale_crm_2_t143_execution_blocked_postcleanup_2026-10-12.json`.
- Next action: retry the exact T-142 fixture when execution is permitted. No further node or prompt change before the test.


## 8.18 Evidence T-145 — generic source-coverage status (Execution 2429)

- One prompt-only change appended a business-agnostic source-coverage rule to Response Strategy Agent. On the same synthetic T-142 truncated fixture, Strategy returned `answer_status=partial` with `diagnostic_codes=["incomplete_coverage"]`, while preserving source-backed Price evidence from the five included rows and asking no unrelated question.
- Response Writer propagated the partial status and diagnostic; Response Guard retained partial, added a coverage disclosure and returned `review_required`. All 10 targeted assertions passed. No omitted-record facts were invented and no live external I/O or outbound messages ran.
- This proves one coverage rule on one product fixture; it does not prove domain-neutral behavior or overall response-system readiness.
- Snapshot trail: `backups/bale_crm_2_t145_strategy_incomplete_coverage_prepatch_2026-10-13.json`, `backups/bale_crm_2_t145_strategy_incomplete_coverage_postpatch_pretest_2026-10-13.json`, `backups/bale_crm_2_t145_strategy_incomplete_coverage_execution2429_precleanup_2026-10-13.json`, `backups/bale_crm_2_t145_strategy_incomplete_coverage_execution2429_postcleanup_2026-10-13.json`.

## 8.19 Open design requirement — business-agnostic answer contract

The user's architecture requirement is stronger than a generic wording rule: when switching business, the answer-generation core should be reusable and only the supplied business data/configuration should normally change. The current T-145 test does not establish that property.

Before modifying further prompts/nodes, T-146 must perform a read-only trace of fixed assumptions in Build Answer Context, CRM Question Prioritizer, Product/Service Evidence analysis, Merge Answer Analyses, Build Response Planning Context, Response Strategy Agent, Build Response Writer Context, Response Writer Agent, and Response Guard. Specific audit questions:

1. Which domains and keys are explicitly enumerated, and which schemas require product/service-specific IDs or fields?
2. Can arbitrary business records and fields be represented as generic evidence objects with record identity, source fields, completeness/status and provenance, without a product/service-specific branch?
3. Can the customer request be split into requested parts and matched to any source-backed fields, with explicit complete/partial/unable-to-verify state and no invented facts?
4. Which business-specific details belong in a configuration/data envelope (tone, locale, currency/units, business facts, capabilities, restrictions), rather than in reusable system prompts?
5. What is the smallest synthetic non-product-domain fixture that can demonstrate a new business/data shape using the same unchanged answerer prompt/schema?

Only after this trace and a testable contract are agreed should one isolated node/schema change be made at a time. Do not claim business-agnosticity until a different-domain fixture passes without editing the reusable answer prompts for that business.


## 8.20 Evidence T-147 — arbitrary non-product domain baseline fails (Execution 2430)

- Synthetic workspace-rental data was supplied with requested domain `workspace`, record `SYNTH-WS-R1`, `Hourly_Rate=250000`, plus a business-provided `domain_catalog` describing the field as `تومان در ساعت`. No answer prompts/nodes were changed during the baseline.
- **FAIL for genericity:** the input had the rate and domain configuration, but Build Answer Context dropped `knowledge.workspace`, `retrieval.domains.workspace`, and `business.domain_catalog.workspace` because its output loops over a fixed five-domain list. The only evidence branches (Product/Service) skipped; planning reported `workspace` as `missing_result`. Strategy/Writer/Guard could not cite the rate and replied unable to verify. No amount was invented.
- This confirms that adding generic language to Strategy is insufficient. The answer context and downstream evidence schemas need a data-driven domain map. Business-provided field definitions should travel with the domain records so the generic core can interpret names/units and distinguish them from absent facts.
- Snapshots: `backups/bale_crm_2_t147_workspace_domain_baseline_preflight_2026-10-13.json`, `backups/bale_crm_2_t147_workspace_domain_baseline_execution2430_precleanup_2026-10-13.json`, and `backups/bale_crm_2_t147_workspace_domain_baseline_execution2430_postcleanup_2026-10-13.json`.
- **T-148 candidate:** make only Build Answer Context enumerate requested/retrieved/knowledge domain keys dynamically and preserve business domain metadata. Verify adapter output on the workspace fixture and regression-test T-142. This is only the first adapter step, not end-to-end genericity.


## 8.21 Evidence T-148 — generic domain preservation at answer-context adapter (Executions 2431–2432)

- A one-node change replaced `Build Answer Context.parameters.jsCode` to enumerate domain keys dynamically from the request, retrieval and knowledge objects; preserve generic record/coverage fields; and forward business `domain_catalog`, `data_dictionary`, field semantics, capabilities, policies, units and related configuration.
- **Workspace adapter check PASS:** synthetic `workspace` record `SYNTH-WS-R1` with `Hourly_Rate=250000` and a declared unit `تومان در ساعت` remained present in `Build Answer Context` with retrieval status and field metadata. No downstream prompt/node was changed for this check.
- **End-to-end generic response FAIL:** the existing product/service-only evidence branches skipped, and `Build Response Planning Context` did not forward `knowledge.workspace` and its domain catalog to Strategy. Writer/Guard could not cite the rate and returned unable_to_verify. The valid source record was no longer dropped at the adapter but still did not reach the answer planning contract.
- **Product regression T-148-R, Execution 2432:** 12/13 assertions passed. Truncated Product Evidence and Strategy partial status survived; Guard disclosed incomplete coverage and `review_required`. Writer status was partial but its diagnostics array omitted `incomplete_coverage`, the single failed assertion. No omitted-record fact was invented.
- Cleanup/read-back: live version `90c92201-0941-44a4-baaa-b5c8794b48ca`, inactive/unpublished, 71 nodes, TEMP disabled/restored, Response Guard disconnected, no real I/O or sending. Snapshot paths are recorded in CURRENT_STATE.md and SESSION_LOG.md.
- **Next T-149:** one-node Build Response Planning Context adapter for generic domain records and field catalog; validate workspace plus T-142 regression. Do not claim genericity until evidence/Strategy/Writer/Guard can complete a novel-domain response using unchanged reusable logic.



## 8.22 Evidence T-149 — generic data in response planning (Executions 2433–2434)

- One-node change to `Build Response Planning Context` introduced `response-planning-context/0.2.0` and `source_data/generic-source-data/1.0.0`, a dynamic domain-to-definition/retrieval/records map. Business-provided `domain_catalog`, `data_dictionary`, field semantics, units, policies and configuration now travel into the planning output.
- **Workspace test:** Strategy successfully cited `SYNTH-WS-R1` and `Hourly_Rate` from `workspace` evidence and preserved record identity. Writer could not answer because the writer context did not include the generic source data; Guard rejected the workspace evidence ID because it verifies only product/service rows. End-to-end still fails until those handoff/validation stages are generalized.
- **Product regression:** T-142, Execution 2434, all 12 assertions passed, including incomplete-coverage propagation to Writer and Guard. No omitted-row data was invented.
- Snapshot trail is listed in CURRENT_STATE.md and SESSION_LOG.md. Workflow remained draft, inactive/unpublished, TEMP harness cleaned up, no external I/O or outgoing messages.
- **Next T-150:** pass the generic source-data map and business field definitions through Build Response Writer Context. Only one node changes in that test.



## 8.23 Evidence T-150 — generic Writer handoff (Executions 2435–2436)

- The Writer Context adapter now forwards `source_data/generic-source-data/1.0.0`, domain field definitions and business configuration. A synthetic workspace request successfully produced the source-backed answer `نرخ اجاره ساعتی اتاق جلسه آبی 250,000 تومان در ساعت است.` with evidence `workspace / SYNTH-WS-R1 / Hourly_Rate` and unit from the business's own domain catalog. No per-business Writer prompt was created or changed.
- Response Guard still marked `evidence_id_not_found` and `review_required` because it searches only product/service record arrays. Next change should generalize evidence-ID lookup against generic source data, retaining existing product/service checks and coverage/currency rules.
- T-142 regression on Execution 2436 passed all 11 assertions, including Writer's incomplete-coverage diagnostic and Guard's disclosure/review-required status. Snapshot trail in SESSION_LOG.md. No live external I/O, publication or outbound message.



## 8.24 Evidence T-151 — generic evidence-ID validation (Executions 2437–2438)

- Response Guard's final evidence-ID index now enumerates requested/retrieved domain records generically, honors business-configured record identity fields and supports a fallback convention for keys ending in `_ID`/`id`. Existing product/service and coverage/currency safeguards were left intact.
- On the synthetic workspace case, Guard accepted `SYNTH-WS-R1` / `Hourly_Rate`, produced no `evidence_id_not_found`, and reported guard status passed. The answer still omitted the source-configured hourly denominator `در ساعت`; this is a Writer semantic-unit issue for a separate test.
- T-142 regression: 10/11 checks passed; the sole observed failure was Writer's stochastic omission of `incomplete_coverage` from its own diagnostics in that run. Guard nevertheless downgraded to partial, disclosed incomplete coverage, kept `review_required`, and accepted product IDs. No omitted-row fact was invented.
- Snapshots are listed in CURRENT_STATE.md / SESSION_LOG.md. No real external I/O, publication or outbound messages.
- **Next:** T-152 generic Writer unit/semantic type adherence; no `Hourly_Rate`-specific rule.



## 8.25 Evidence T-152 — generic field semantics and units (Executions 2439–2440)

- One-node change appended a business-agnostic field semantics/unit rule to Response Writer Agent's system message. The rule gives business field metadata precedence over general currency and preserves full units/denominators rather than hardcoding a domain or field.
- Workspace Execution 2439 produced a source-backed answer with full unit `250000 تومان در ساعت`, cited `workspace/SYNTH-WS-R1/Hourly_Rate`, and Guard accepted the ID. Numeric display assertion was corrected to allow either `250000` or `250,000`; the unit assertion passes.
- Product regression T-152-R is **not a full pass**: partial coverage/disclosure remained, but Writer produced one malformed evidence ID (`SYNTH-PROD-A5-R5`), which Guard rejected. This supports adding exact evidence-ID copying as a separate Writer contract.
- Snapshots listed in CURRENT_STATE.md and SESSION_LOG.md. No real I/O/publication/sends.



## 8.24 Evidence T-157 — generic requested-field completeness

- Strategy now checks each requested part against the matching record's actual keys and supplied business field metadata. A matching record does not automatically prove an arbitrary requested attribute exists.
- T-157 / Execution 2446 passed 15/15 assertions on the T-156 synthetic `course_session` fixture: the requested `Instructor_Name` was absent from record and dictionary, Strategy returned `unable_to_verify` with a generic `requested_field_missing_from_source` unresolved reason, Writer did not invent a name, and Guard passed the exact evidence ID. A missing attribute was not treated as proof of a negative fact.
- **Regression still required:** T-157-R1 mixed-domain fixture is prepared but not executed during the continuation because the n8n MCP endpoint returned connection failure. Snapshot: `backups/bale_crm_2_t157_mixed_domain_regression_preflight_2026-10-13.json`; recovery checkpoint: `backups/bale_crm_2_t157_r1_mixed_domain_n8n_unavailable_checkpoint_2026-10-13.json`.
- Before the next execution, re-read live workflow and confirm the expected version. Do not mutate or execute with the live version unavailable.



## 8.25 Evidence T-157-R1 — mixed-domain answer composition

- The same reusable answerer handled `workspace` and `course_session` in one request with no business-specific prompt change. Writer and Guard correctly produced `250000 تومان در ساعت` and `7 نفر`, citing `SYNTH-WS-R1/Hourly_Rate` and `SYNTH-COURSE-R1/Available_Seats`. Guard passed.
- Limitation: Strategy’s `sections_to_cover` had the exact record IDs while its top-level `evidence` array was empty; downstream agents reconstructed the correct evidence ledger.
- Snapshot paths are listed in CURRENT_STATE.md and SESSION_LOG.md.

## 8.26 Evidence T-157-R2 — product truncation control after field-completeness rule

- The T-142 truncated-product regression preserved 6 matching records / 5 supplied / 1 omitted and `incomplete_coverage`; Strategy/Writer stayed partial and Guard disclosed incompleteness and returned `review_required`. No omitted record facts were invented.
- Limitation: Strategy’s `selected_product_ids` changed one source ID to `SYNTH-PROD-A4-R4`; the parallel section/evidence IDs and final Writer/Guard evidence kept the correct `SYNTH-PROD-A3-R4`. This justifies a Strategy-only exact-ID/ledger consistency rule in T-158.
- No business/domain-specific prompt change. Workflow remained inactive/unpublished, test harness cleaned up, no real external I/O or outbound messages.


## 8.27 T-158 — Strategy evidence ledger consistency (synthetic regression suite complete, 2026-10-13)

- **Rule provenance:** the initial checkpoint at version `d35dcd1b-991d-46ce-bb3c-550d1a6f335c` lacked the T-158 append. After a later version drift and transient MCP failures, a fresh read found the rule already present at live version `834be97b-fc2c-4717-8cb5-9ba0ac704898`. Its full Strategy system message exactly matched the prepared baseline plus append rule: 7,102 characters. This continuation did not edit the Strategy prompt.
- **R1 — Execution 2449, T-155 mixed-domain, PASS (25/25):** for `workspace/Hourly_Rate` and `course_session/Available_Seats`, Strategy populated a non-empty top-level evidence ledger identical to the supported sections. Exact source IDs `SYNTH-WS-R1` and `SYNTH-COURSE-R1` and exact field keys flowed to Writer/Guard. Writer preserved the field-specific units; Guard passed.
- **R2 — Execution 2450, T-142 incomplete/truncated product coverage, PASS WITH LIMITATIONS (25/25):** six matching results, five rows supplied and one omitted. Product Evidence reported `partial` coverage; Strategy selected only `SYNTH-PROD-A3-R1` through `R5` and cited `Price`; no `SYNTH-PROD-A4-R4` typo or omitted-row facts appeared. Writer retained `partial`, and Guard disclosed incomplete results and returned `review_required`, which is correct for this fixture.
- **R3 — Execution 2451, T-156 missing `Instructor_Name`, PASS (17/17):** the requested field was absent from both the record and the business field definition. Strategy and Writer returned `unable_to_verify`, preserved the unresolved request reason `requested_field_missing_from_source`, produced no unsupported evidence and invented no instructor name. Guard passed.
- **Cleanup and live-state verification:** current workflow `5JoiNHqrA5YFLnYS` version `73feb3d5-4d56-402f-8b35-a8b3aed2ac4f`, updatedAt `2026-10-13T08:22:56.228Z`, 71 nodes, inactive/unpublished, zero triggers. Both TEMP nodes are disabled, the original TEMP input code and route are restored, the original `Identify Business` main route remains, the direct test route is removed, and `Response Guard` remains disconnected. Legacy `DISCONNECTED_NODE` warnings were intentionally left unchanged.
- **Snapshots:** `backups/bale_crm_2_t158_live_postpatch_pretest_2026-10-13.json`; `backups/bale_crm_2_t158_t155_execution2449_precleanup_2026-10-13.json` and `backups/bale_crm_2_t158_t155_execution2449_postcleanup_2026-10-13.json`; `backups/bale_crm_2_t158_t142_execution2450_precleanup_2026-10-13.json` and `backups/bale_crm_2_t158_t142_execution2450_postcleanup_2026-10-13.json`; `backups/bale_crm_2_t158_t156_execution2451_precleanup_2026-10-13.json` and `backups/bale_crm_2_t158_t156_execution2451_postcleanup_2026-10-13.json`. Initial connection/version-drift record remains at `backups/bale_crm_2_t158_live_version_drift_blocker_2026-10-13.json`.
- **Scope:** T-158 is PASS WITH LIMITATIONS as a targeted Strategy evidence-ledger suite, not proof of complete business-agnostic behavior. No real Sheets/CRM/Qdrant I/O, external retrieval, outbound messages or publishing occurred.
- **Next step:** no further T-158 patch or repeat run without new failure evidence. First audit current design/test history for the next unresolved genericity/contract risk. The Writer prompt currently includes a generic exact evidence ID/field-integrity rule (9,463 characters); verify any historical Writer ID mismatch still reproduces before changing another prompt or node. Keep the next experiment synthetic and change one hypothesis at a time.

## 8.28 T-159 — Request Validator → Parser edge repair and isolated decision-branch checks (2026-10-13)

- **Before state:** full live snapshot showed Request Validator had no outgoing main edge. Parse Validator Output had no incoming edge, parsed `$input.first().json.output`, and fed Merge2 input 1; Merge1 fed Merge2 input 0; Merge2 fed If. This was a structural graph defect, not a prompt hypothesis.
- **R1 / Execution 2452 — PASS:** a temporary edge enabled synthetic «سلام، ممنون» to pass as direct_reply/casual_message through Request Validator, Parser, Merge2 and If. Only five expected nodes ran.
- **Permanent change:** added exactly one edge, Request Validator output 0 → Parse Validator Output input 0. Live read-back showed no node parameter/disabled-state changes and only this new edge.
- **R2 / Execution 2453 — PASS:** synthetic «قیمت دفتر طراحی A3 چنده؟» returned planner/business_request; Parser/Merge2 preserved the decision; If output 0 contained the item and output 1 was empty. Planner Agent and downstream planner/retrieval branches were isolated for safety.
- **Cleanup/read-back:** final version `263c2b57-d714-43ec-8785-77b82abf85f0`, updatedAt `2026-10-13T09:03:21.987Z`, inactive/unpublished, 71 nodes, zero triggers. TEMP nodes are disabled and restored, original TEMP Input code and route to Identify Business are restored, permanent Validator→Parser remains, and Merge2/If routes are restored. Parse Validator Output's disconnected warning is resolved; Edit Fields remains disconnected and untouched.
- **Snapshots:** `backups/bale_crm_2_t159_validator_branch_pretest_2026-10-13.json`; `backups/bale_crm_2_t159_execution2452_precleanup_2026-10-13.json` and `...postcleanup...`; `backups/bale_crm_2_t159_validator_edge_postpatch_2026-10-13.json`; `backups/bale_crm_2_t159_planner_branch_pretest_2026-10-13.json`; `backups/bale_crm_2_t159_planner_branch_execution2453_precleanup_2026-10-13.json` and `...postcleanup...`.
- **Limitations:** no Planner Agent, evidence agent, retrieval node, Sheets/CRM/Qdrant operation, or outbound message ran in these tests. Normal production triggering and the full planner/retrieval path are not verified. Keep the workflow inactive.
- **Next audit item:** Build Business Profile has a pilot-only `business_id=A001` → `تومان` fallback when `row.price_currency_unit` is empty. T-088 test report says this fallback was explicitly approved for the pilot and Business_Config_Master was not written. Do not remove it without authoritative evidence that the explicit configuration field exists and is populated. No live Sheet read/write in this read-only audit.

## 8.29 T-160 — Read-only currency configuration and production entrypoint audit (2026-10-13)

- **Currency contract:** current Build Business Profile prefers explicit row.price_currency_unit; only when it is empty, business_id A001 falls back to تومان. The stored T-088 report calls this an explicitly approved temporary pilot override and states Business_Config_Master was not written.
- **Historical data evidence:** stored Execution 2287 output from Load Business Profile contained business_id=A001 and configuration fields, but no price_currency_unit key. The subsequent Build Business Profile output contained price_currency_unit=تومان. This shows why the fallback was required for that saved pilot run. It is historical evidence, not confirmation of the current sheet schema.
- **Decision:** do not remove the fallback during a read-only audit. Removing it without updating the authoritative source/config and verifying a populated field would regress known A001 currency formatting. No live Sheets read/write or config mutation occurred.
- **Entrypoint contract:** workflow search returned bale_crm (ID AmF6qbmcUcx46BqE), inactive and triggerCount=1, but availableInMCP=false. A read-only detail request was denied because the workflow is not available in MCP. Its graph and relationship to bale_crm 2 remain unknown. The target bale_crm 2 is inactive/unpublished and has triggerCount=0; do not infer production readiness.
- **Audit snapshot:** backups/bale_crm_2_t160_readonly_currency_and_entrypoint_audit_2026-10-13.json.
- **Next (superseded by T-161):** the user clarified that `bale_crm` is an old workflow and out of scope; do not request MCP access to it. A future currency cleanup still requires authoritative configuration/schema evidence before changing the pilot override.


## 8.30 T-161 — Scope correction and static routing audit (2026-10-13)

- The user confirmed that `bale_crm` / `AmF6qbmcUcx46BqE` is a legacy workflow and explicitly declined MCP access to it. It is out of scope; no further inspection or MCP access request is needed. Continue on `bale_crm 2` only.
- Read-only live graph check: target version `263c2b57-d714-43ec-8785-77b82abf85f0`, 71 nodes, inactive/unpublished, zero triggers. TEMP test nodes remain disabled. Response Guard remains without an outgoing connection by design until sending is handled later.
- The answer-generation subgraph has targeted synthetic passes: T-158 Execution 2449 (mixed-domain, 25/25), Execution 2450 (truncated product coverage, 25/25 with expected partial/review_required), Execution 2451 (missing requested field, 17/17). These are meaningful answer-layer tests, not proof that Planner/retrieval and Writer have passed as one full runtime execution.
- T-159 executions 2452/2453 tested Validator → Parser → Merge2 → If in isolation. Planner Agent and retrieval were not executed. Static graph reachability to Response Guard was confirmed but is not a runtime test.
- **Confirmed routing gap:** the Switch has a `technical_specs` condition on output index 3, but that output has no outgoing main connection. `Build Final Tasks` can assign `execution_route=technical_specs`, and `Knowledge Builder` recognizes the domain, so this task currently has no configured lookup target. Do not connect it to Product Lookup by assumption. Define a source-driven lookup contract before editing the routing graph; test using synthetic/mocked retrieval data.
- Audit record: `backups/bale_crm_2_t161_readonly_scope_and_routing_audit_2026-10-13.json`.
- No T-161 workflow edit or execution, live Sheets/CRM/Qdrant I/O, external retrieval, outbound message, activation, or publication occurred.
- Next: design/test the generic lookup routing contract and run a synthetic planner-to-Response-Guard validation with lookup outputs mocked. Input-channel and response-sender wiring remain deferred.


## 8.31 T-162 — Synthetic Planner-to-Response-Guard integration (Execution 2454; 2026-10-13)

- The user clarified that `bale_crm` is legacy and out of scope. Only `bale_crm 2` is in-scope.
- **Execution 2454 — PASS WITH LIMITATIONS:** synthetic request `قیمت دفتر طراحی A3 چنده؟` passed Planner Agent → Task Generator → deterministic task/routing → Knowledge Builder → answer analysts → Strategy → Writer → Guard. A mocked retrieval record `SYNTH-T162-P1` (Price=89000, unit تومان) produced `قیمت دفتر طراحی A3 برابر با 89,000 تومان است.`. Guard passed `answer_nonempty`, configured currency, retrieval status and exact evidence-ID checks.
- The test temporarily reused `Skip Product Evidence` as the mock-output Code node, disconnected real Lookup branches and rewired the existing TEMP caller fixture. No live product/service gateway, Sheets, CRM/Qdrant, or outbound sender ran. Groq LLM calls ran against synthetic context.
- **Cleanup verified:** live version `b29fb47e-9350-4f73-ae3d-7d012cd06ed9`, 71 nodes, inactive/unpublished, zero triggers; both TEMP nodes disabled and restored, mock code/edges removed, original routes and merge input count restored, Response Guard remains unsent/disconnected.
- This is the first integrated Planner-to-Guard run with mocked lookup. Validator/Parser/If was tested separately in T-159; the two pieces were not executed in the same run.
- **Remaining genericity blocker:** Switch output 3 is conditioned on `technical_specs` with no outgoing edge; arbitrary configured domains such as `workspace` also lack a generic route. Existing Product Lookup and Service Lookup have fixed domain-specific endpoints/result arrays. There is no grounded generic gateway contract in the visible workflow inventory; do not route arbitrary domains through the product endpoint by assumption.
- Evidence: `backups/bale_crm_2_t162_planner_to_guard_pretest_2026-10-13.json` and `backups/bale_crm_2_t162_planner_to_guard_execution2454_postcleanup_2026-10-13.json`.
- **Next:** establish source-driven generic retrieval, or at minimum a fail-closed unsupported-domain branch, then test it with a synthetic `technical_specs` request. Input and sender integration stay deferred.



## 8.32 T-163 — Unsupported-domain fail-closed route and live cleanup (Execution 2455; 2026-10-13)

- Execution 2455 tested a synthetic `workspace` request. Planner selected one required workspace task, the Switch catch-all output index 5 reached `Unsupported Domain Lookup`, and no external lookup ran.
- Retrieval aggregation reported required workspace lookup status `error`, result count 0 and `unsupported_lookup_route`. Strategy/Writer retained `unable_to_verify`; Guard added an explicit retrieval-failure disclosure and returned `review_required`. This is a correct fail-closed outcome; it is not a successful lookup.
- The initial test cleanup was incomplete: both TEMP nodes were enabled, fixture fan-out remained, and 16 baseline edges were absent. A pre-cleanup live snapshot was captured before restoration.
- Cleanup used one atomic 24-operation update: removed five test-only direct fan-out edges, restored TEMP input code/Identify Business route and disabled both TEMP nodes; restored the 16 baseline edges. The newer patch was preserved: `Unsupported Domain Lookup` node, Switch `fallbackOutput=extra`, output 3 (`technical_specs`) and output 5 (fallback) routed to the fail-closed node, which feeds Merge Planner Context.
- Post-cleanup live read-back: version `22da85e7-ad71-4ea6-91c4-c638a092f0ab`, 72 nodes, inactive/unpublished, zero triggers; normal Product/Service/CRM routes and Merge edges restored; Response Guard remains disconnected from a sender. Post-cleanup snapshot: `backups/bale_crm_2_t163_execution2455_live_postcleanup_2026-10-13.json`.
- Remaining limitation: technical_specs is structurally wired to fail-closed handling but has not yet been runtime-tested separately. No generic source-driven lookup contract has been established; do not redirect this domain to Product Lookup by assumption.


 
## 8.33 T-164 — technical_specs route attempt timed out before Switch (Execution 2456; 2026-10-13)

- A synthetic fixture set `technical_specs` as the only available domain and isolated Product/Service/CRM Lookup routes. Planner Agent successfully selected `technical_specs`.
- Execution 2456 failed in `Task Generator Agent` with `NodeOperationError: Request timed out` at `2026-10-13T11:10:41.936Z`. Last executed node was Task Generator Agent; Switch and downstream nodes did not run. This attempt is BLOCKED for route coverage and does not test output 3.
- Snapshots: `backups/bale_crm_2_t164_technical_specs_pretest_2026-10-13.json`, `backups/bale_crm_2_t164_execution2456_running_precleanup_2026-10-13.json`, and `backups/bale_crm_2_t164_execution2456_live_postcleanup_2026-10-13.json`.
- Cleanup verified in live version `f8af441d-4824-40c4-9ac8-052cfc48082e`: TEMP nodes disabled and restored, normal Switch branches and TEMP input route restored, fail-closed output 3/output 5 kept, no sender edge, inactive/unpublished. No real external I/O ran.
- Next: separately exercise output 3 from a synthetic item entering Switch directly, avoiding Planner/Task Generator model timeout; first snapshot the exact live graph and keep real Lookup routes isolated.


## 8.34 T-165 — technical_specs output-3 route confirmed; downstream answer agents timed out (Execution 2457; 2026-10-13)

- A direct synthetic task (`SYNTH-T165`) entered Switch with `execution_route=technical_specs` to bypass the two AI planning nodes after Execution 2456’s Task Generator timeout.
- Switch emitted the item on output index 3 only. The runData source confirms `Unsupported Domain Lookup` received it from Switch output 3 and returned `unsupported_lookup_route`, count 0, no records and an explicit statement that no external lookup was attempted.
- Knowledge Builder and Build Answer Context both completed. Required technical_specs retrieval was marked `error/failed`, count 0; `lookup_error` was preserved. This verifies the technical_specs branch is connected to the fail-closed route and does not silently drop the request.
- Full downstream answer integration is **not verified**: `Customer State & Style Analyst` timed out after 60,017 ms; Strategy, Writer and Guard were not reached. Execution 2457 is an error/partial test, not a full planner-to-Guard pass. Execution 2456 separately confirmed Planner chose technical_specs but Task Generator timed out before Switch.
- Cleanup and read-back confirmed version `24b9bf51-210b-4033-bedc-81210cdcece2`, 72 nodes, inactive/unpublished, zero triggers; test-only edges removed, TEMP nodes disabled/restored; Switch outputs 0/1/2/4 and existing Lookup edges restored; fail-closed output 3 and fallback 5 kept; no sender edge. Snapshot/result records are under the T-165 backups list in `CURRENT_STATE.md`.
- Decision: leave the route unchanged. Next, address intermittent model timeouts or build a fully isolated synthetic test with validated mocked agent outputs; do not relabel T-165 as end-to-end Guard success.


## 8.35 T-166 — Mocked answer-tail from retrieval aggregation to Guard (Execution 2458; 2026-10-13)

- This focused test isolates answer-tail correctness from intermittent Groq timeouts. A synthetic `retrieval-aggregation/1.0.0` input marked required `technical_specs` retrieval as error with zero records and an explicit unsupported-route error.
- TEMP Caller Test Input went directly to `Build Answer Context`. Output contracts for Customer State & Style Analyst, CRM Question Prioritizer, Response Strategy Agent and Response Writer Agent were pinned/mocked; Groq credential nodes received pin data. No live LLM generation or real Lookup ran.
- Execution 2458 completed in ~0.584 seconds through `Response Guard`. Guard returned `review_required` and preserved `answer_status=unable_to_verify`, adding the generic retrieval-failure disclosure. Checks passed: `answer_nonempty`, `required_retrieval_error_requires_review`, `retrieval_status_disclosed`, `retrieval_status_checked`, `evidence_ids_checked`.
- Final synthetic answer: `اطلاعات فشار کاری مدل X در داده‌های فعلی قابل تأیید نیست.\n\nبه‌دلیل خطا در بازیابی اطلاعات، نمی‌توانم این بخش از درخواست را تأیید کنم.`
- Cleanup: TEMP nodes disabled/restored; TEMP→Build Answer Context edge removed; original TEMP→Identify Business restored; exact connection-set comparison had zero missing/extra edges; output 3 technical_specs and output 5 fallback still feed Unsupported Domain Lookup; Response Guard has no sender; workflow remains inactive/unpublished.
- Snapshot paths: `backups/bale_crm_2_t166_mocked_answer_tail_pretest_2026-10-13.json`, `backups/bale_crm_2_t166_execution2458_mocked_answer_tail_precleanup_2026-10-13.json`, `backups/bale_crm_2_t166_execution2458_mocked_answer_tail_postcleanup_2026-10-13.json`.
- This does not validate live LLM responses or a full Planner→retrieval→Guard execution. Next audit the installed Groq node schema and common ~60 s request timeout before attempting another live model run.


## 8.36 T-167 — Customer State isolated model probe at 512 tokens (Execution 2459; 2026-10-13)

- Synthetic `SYNTH-T167` request/context was routed directly through Build Answer Context to Customer State & Style Analyst. CRM question, product/service branches and downstream agents were isolated.
- Only variable: `Groq - Customer State [GPT-OSS-120B].options.maxTokensToSample=512`. Model succeeded in 2,410 ms with 443 completion tokens, valid JSON; agent took 2,550 ms.
- The response was close to the cap; not selected as a permanent value. Snapshot: `backups/bale_crm_2_t167_customer_state_token_cap_pretest_2026-10-13.json`.

## 8.37 T-168 — Same Customer State fixture at default 4096 tokens timed out (Execution 2460; 2026-10-13)

- Same synthetic fixture and graph as T-167, only `maxTokensToSample` changed to 4096 (Groq node-schema default).
- The Groq model timed out after 60,000 ms. No downstream node ran. Snapshot: `backups/bale_crm_2_t168_customer_state_default_token_cap_pretest_2026-10-13.json`.
- In combination with T-167 and T-169, this supports a bounded token budget for the Customer State model, but does not establish a universal cause for all timeouts.

## 8.38 T-169 — Customer State model at 768 tokens succeeded; targeted setting retained (Execution 2461; 2026-10-13)

- Same isolated synthetic input as T-167/T-168, only `maxTokensToSample=768`. Model succeeded in 2,681 ms and used 495 completion tokens; agent returned valid JSON with five relevant facts, no handoff and sales intensity none.
- Persistent one-node change: `Groq - Customer State [GPT-OSS-120B].options.maxTokensToSample=768`. No other model or prompt was changed.
- Cleanup verified in live version `92ef7c24-4cb1-4064-98a6-6b64ef1360fa`: TEMP nodes disabled/restored, direct test edge removed, full connections identical to clean baseline, fail-closed routes intact, no sender, inactive/unpublished.
- Snapshots: `backups/bale_crm_2_t169_customer_state_768_token_cap_pretest_2026-10-13.json`, `backups/bale_crm_2_t169_execution2461_customer_state_768_precleanup_2026-10-13.json`, `backups/bale_crm_2_t169_execution2461_customer_state_768_postcleanup_2026-10-13.json`.
- Next: test Task Generator separately with a synthetic planner output and 768 token budget. Do not generalize this node setting to other Groq nodes without evidence.


## 8.39 T-170 — Task Generator model retry behavior at 768 tokens (Execution 2462; 2026-10-13)

- A direct synthetic Planner output (`SYNTH-T170`) entered Task Generator Agent; its output was disconnected to prevent any retrieval or downstream effects. Only `Groq Chat Model2.options.maxTokensToSample=768` differed from the clean baseline.
- Execution 2462 workflow status was success after retry: the first Groq request failed after 59,996 ms with `Request timed out`, the second run succeeded after 2,054 ms with 385 completion tokens, and Task Generator Agent finished in 67,085 ms.
- The lower token cap did not prevent the first attempt from timing out. No token cap is retained on Groq Chat Model2; original model/temperature parameters are restored. This does not establish a permanent fix for Task Generator latency.
- Output was a valid one-task JSON shape for the sole selected domain but may have normalized the filters lossily (`Model="X"` vs full `Model X`, `Specification="Standard Pressure"` vs the full requested phrase). This deserves a separate exact-field fidelity regression; no prompt was changed in T-170.
- Cleanup verified in live version `93cd467d-ec56-403e-8fe0-a2cab4fa547b`, 72 nodes, inactive/unpublished, zero triggers; TEMP nodes disabled/restored; exact connection set matches clean baseline; customer-state token cap 768 retained; fail-closed outputs 3/5 remain; no sender edge.
- Snapshots: `backups/bale_crm_2_t170_task_generator_token_cap_pretest_2026-10-13.json`, `backups/bale_crm_2_t170_execution2462_task_generator_768_precleanup_2026-10-13.json`, `backups/bale_crm_2_t170_execution2462_task_generator_768_postcleanup_2026-10-13.json`.
- Next: investigate Task Generator's exact filter/mission fidelity on one synthetic input, holding prompt and model configuration fixed.


## 8.40 T-171 — Task Generator preserves a quoted exact name when explicitly instructed (Execution 2463; 2026-10-13)

- Synthetic generic domain inventory_catalog was configured with one allowed filter alias Name, one required selected domain, no relation rules, and no retrieval path execution. TEMP input went directly to Task Generator Agent; output was terminal.
- User message: Find the catalog record with the exact Name "ZX-QUARTZ-731 Alpha Needle". Use the full exact name as a Name filter; do not shorten or normalize it.
- **Execution 2463 PASS (narrow):** Agent finished in 4,130 ms; Groq model in 4,090 ms. It returned one required search task and filters.Name = "ZX-QUARTZ-731 Alpha Needle"; mission also retained the full name. Prompt, model, and temperature were unchanged. No cap was added to Task Generator's Groq node.
- This is not evidence that the name will be extracted as a filter from ordinary phrasing without explicit instructions. T-172 should repeat with the same config and model but a natural request like “Please find the catalog item named ZX-QUARTZ-731 Alpha Needle.”, changing only the user message. Do not modify the prompt unless that controlled comparison demonstrates a consistent contract failure.
- Snapshots: backups/bale_crm_2_t171_task_generator_exact_filter_pretest_2026-10-13.json, backups/bale_crm_2_t171_execution2463_exact_filter_precleanup_2026-10-13.json, backups/bale_crm_2_t171_execution2463_exact_filter_postcleanup_2026-10-13.json.
- Cleanup verified: live version a0f35555-0da5-441f-92d9-f31e788ef997, 72 nodes, inactive/unpublished, zero triggers; TEMP nodes disabled/restored; connection set identical to baseline (90 edges, no missing/extra); Customer State cap 768 retained; Task Generator default cap unconfigured; fail-closed routes intact; Response Guard has no outgoing sender connection. No live I/O, messages, publish or activation.


## 8.41 T-172 — Ordinary wording preserves configured Name filter (Execution 2464; 2026-10-13)

- Reused the same synthetic inventory_catalog fixture as T-171 with one allowed filter alias Name, one required domain, no relation rules, and task type search. Only User_Message changed to ordinary wording: “Please find the catalog item named ZX-QUARTZ-731 Alpha Needle.” No exact/preserve/filtering instruction was included.
- **PASS, narrow:** Execution 2464 completed in 4,257 ms; Task Generator Agent took 2,896 ms and Groq Chat Model2 took 2,721 ms. Returned one required task and filters.Name exactly equaled ZX-QUARTZ-731 Alpha Needle; mission retained the full item name.
- T-171 and T-172 together suggest explicit wording was not required for this simple synthetic exact-name extraction. Do not generalize to arbitrary filter aliases or languages; T-173 will repeat with natural Persian wording and the same unchanged config/prompt/model.
- No prompt, model or temperature change; Task Generator has no explicit token cap; the Customer State 768-token cap remains.
- Snapshots: backups/bale_crm_2_t172_task_generator_ordinary_name_pretest_2026-10-13.json; backups/bale_crm_2_t172_execution2464_ordinary_name_precleanup_2026-10-13.json; backups/bale_crm_2_t172_execution2464_ordinary_name_postcleanup_2026-10-13.json.
- Cleanup/read-back: version be97dbb7-a731-44ef-9917-1fc3f10f1989, 72 nodes, inactive/unpublished, zero triggers; TEMP nodes disabled/restored; graph has 90 edges with zero missing/extra vs baseline; fail-closed routes intact; Response Guard has no outgoing sender connection. No real external I/O, message send, publication or activation.


## 8.42 T-173 — Persian wording preserves the full Latin-script Name filter (Execution 2465; 2026-10-13)

- Reused the same synthetic inventory_catalog one-field Name configuration as T-171/T-172. Only User_Message changed to natural Persian wrapper text: “لطفاً کالای با نام ZX-QUARTZ-731 Alpha Needle رو پیدا کن.” No prompt, model, temperature or domain configuration changed.
- **PASS, narrow:** Execution 2465 completed in 3,795 ms; Task Generator Agent took 3,264 ms and Groq Chat Model2 took 3,180 ms. Output was one required search task, mission “Find product with name ZX-QUARTZ-731 Alpha Needle”, and filters.Name exactly equaled ZX-QUARTZ-731 Alpha Needle.
- Together, T-171 (explicit instruction), T-172 (ordinary English wording) and T-173 (ordinary Persian wrapper around Latin item value) all passed the exact Name filter assertion. T-173 does not test a Persian-script value itself; T-174 will use “مداد آبی ۲۴ عددی ویژه” as the configured item name while keeping the same single allowed alias and unchanged prompt/model.
- Snapshots: backups/bale_crm_2_t173_task_generator_persian_name_pretest_2026-10-13.json; backups/bale_crm_2_t173_execution2465_persian_name_precleanup_2026-10-13.json; backups/bale_crm_2_t173_execution2465_persian_name_postcleanup_2026-10-13.json.
- Cleanup/read-back pass: current version 1c0f2fe7-4377-4c2f-af39-b4c9a9723ddb, 72 nodes, inactive/unpublished, zero triggers; TEMP nodes disabled/restored; all 90 graph edges exactly match T-173 pretest baseline; Customer State token cap 768 remains; Task Generator has no explicit cap; fail-closed routes intact; Response Guard has no outgoing sender connection. No real external I/O, message send, publish or activation.


## 8.43 T-174 — Persian-script Name value preserved in configured filter (Execution 2466; 2026-10-13)

- Reused the same generic inventory_catalog fixture with one allowed filter alias Name and unchanged Task Generator prompt/model/config. Only User_Message changed to ordinary Persian: “لطفاً مداد آبی ۲۴ عددی ویژه رو پیدا کن.”
- **PASS, narrow:** Execution 2466 completed in 2,890 ms; Task Generator Agent took 2,758 ms and Groq Chat Model2 took 2,731 ms. Output contained one required search task and filters.Name exactly equaled “مداد آبی ۲۴ عددی ویژه”; Persian wording and digits were preserved.
- Combined T-171–T-174 results: exact Name filter preserved under explicit English, ordinary English, Persian wrapper around Latin item name, and natural Persian with Persian-script item value. This still covers only a single Name field, not multi-field extraction or full answer-system sign-off.
- Snapshots: backups/bale_crm_2_t174_task_generator_persian_value_pretest_2026-10-13.json; backups/bale_crm_2_t174_execution2466_persian_value_precleanup_2026-10-13.json; backups/bale_crm_2_t174_execution2466_persian_value_postcleanup_2026-10-13.json.
- Cleanup/read-back pass: live version 31b6312a-2630-4629-96c3-7762accacace, 72 nodes, inactive/unpublished, zero triggers; TEMP nodes disabled/restored; 90 edges identical to pretest baseline; Customer State cap 768 retained; Task Generator no explicit cap; fail-closed routes intact; Response Guard no outgoing sender. No real external I/O, messaging, publication or activation.


## 8.44 T-175 — Two configured text filters preserved together (Execution 2467; 2026-10-13)

- Reused the generic synthetic inventory_catalog, adding Category alongside Name as allowed filters and declared field mappings. No relation rules or real retrieval path were present.
- The natural Persian request was “لطفاً مداد آبی ۲۴ عددی ویژه از دسته نوشت‌افزار رو پیدا کن.” Task Generator prompt, Groq model and temperature stayed unchanged.
- **PASS:** Execution 2467 completed in 2,319 ms; Agent took 2,221 ms and model 2,163 ms. One required search task returned both filters unchanged: Name = “مداد آبی ۲۴ عددی ویژه”; Category = “نوشت‌افزار”. Mission also represented both constraints.
- This covers two concurrent textual filter constraints in one synthetic domain. Numeric filters, conflicts and end-to-end execution remain untested by this case.
- Snapshots: backups/bale_crm_2_t175_task_generator_multi_filter_pretest_2026-10-13.json; backups/bale_crm_2_t175_execution2467_multi_filter_precleanup_2026-10-13.json; backups/bale_crm_2_t175_execution2467_multi_filter_postcleanup_2026-10-13.json.
- Cleanup/read-back pass: live version 4bc1cfdd-1840-4dcf-9776-b5cd4071962c, 72 nodes, inactive/unpublished, zero triggers; TEMP nodes disabled, original input/routing restored; exactly 90 edges with zero missing/extra against baseline; Customer State cap 768 retained; Task Generator model remains unmodified; fail-closed routes remain; Response Guard has no sender edge. No real external I/O, sending, activation or publication.


## 8.45 T-176 — Numeric upper-bound emitted as JSON number (Execution 2468; 2026-10-13)

- Synthetic inventory_catalog domain declared two allowed filters: Category and Max_Weight_g. The second alias was configured as a numeric upper bound expressed in grams. The natural Persian request was “لطفاً محصولی از دسته نوشت‌افزار پیدا کن که وزن آن حداکثر ۲۰۰ گرم باشد.”
- **PASS, narrow:** Execution 2468 finished in 4,392 ms; Task Generator Agent took 3,525 ms and Groq model call 3,413 ms. The agent emitted one required search task with Category = “نوشت‌افزار” and Max_Weight_g = 200. The latter was a numeric JSON number, not a quoted string. Mission retained the category and “up to 200 grams” intent.
- Prompt, model (openai/gpt-oss-120b), and temperature (0.1) were unchanged. No real lookup or downstream path was connected.
- Snapshots: backups/bale_crm_2_t176_task_generator_numeric_bound_pretest_2026-10-13.json; backups/bale_crm_2_t176_execution2468_numeric_bound_precleanup_2026-10-13.json; backups/bale_crm_2_t176_execution2468_numeric_bound_postcleanup_2026-10-13.json.
- Cleanup verified at version b485e1a8-6012-4a87-b20c-c3df17bb7d3e, 72 nodes, inactive/unpublished, zero triggers; TEMP nodes disabled/restored; all 90 edges identical to baseline; Customer State cap 768 retained; Task Generator has no explicit cap; fail-closed routes remain; Response Guard has no outgoing sender connection. No real I/O, messages, publication or activation.


## 8.46 T-177 — One task per selected available domain; required/optional roles retained (Execution 2469; 2026-10-13)

- Synthetic request selected required asset_catalog and optional help_catalog. Both were configured and available, each with a Name filter. Message: “لطفاً کالای «دفتر آبی A5» رو پیدا کن و اگر امکان داره راهنمای «ارسال فوری» رو هم بررسی کن.” Task Generator prompt/model/temp were unchanged.
- **PASS for task count, domain and role:** Execution 2469 finished in 2,773 ms; Agent 2,476 ms, model 2,439 ms. Exactly two tasks were returned, no extra domains: asset_catalog / required / Name “دفتر آبی A5”; help_catalog / optional / Name “ارسال فوری”.
- Contract note: the top-level optional_domains array was empty, despite the optional task. Read-only Build Final Tasks inspection shows downstream logic consumes parsed.tasks and uses each task's task_role; it does not read parsed.optional_domains. This has not been shown to affect downstream behavior. Do not patch prompt until the separate array’s intended role is defined.
- Snapshots: backups/bale_crm_2_t177_task_generator_two_domains_pretest_2026-10-13.json; backups/bale_crm_2_t177_execution2469_two_domains_precleanup_2026-10-13.json; backups/bale_crm_2_t177_execution2469_two_domains_postcleanup_2026-10-13.json.
- Cleanup/read-back pass: live version 7316b959-e837-43e1-9aca-33d642ea6991, 72 nodes, inactive/unpublished, zero triggers; TEMP nodes disabled/restored; all 90 edges match baseline; Customer State cap 768 remains; Task Generator unchanged; fail-closed routes intact; Response Guard has no outgoing sender. No real retrieval, writes, sends, publication or activation.


## 8.48 T-178 — Unsupported filter alias omitted; request intent retained in mission (Execution 2470; 2026-10-13)

- Synthetic inventory_catalog config allowed only Name; Category was not in filter_fields, optional_filter_fields, or field_mappings. Request: “لطفاً مداد آبی ۲۴ عددی ویژه از دسته نوشت‌افزار رو پیدا کن.”
- **PASS:** Execution 2470 completed in 2,659 ms; Agent 2,555 ms; model 2,532 ms. Output filters contained only Name = “مداد آبی ۲۴ عددی ویژه”; Category was not fabricated as a filter. Mission retained the category meaning (“from the stationery category”). Prompt, model and temperature unchanged.
- This is one positive negative-control case for one disallowed field alias; it does not cover all malformed or ambiguous constraints.
- Snapshots: backups/bale_crm_2_t178_task_generator_unsupported_filter_pretest_2026-10-13.json; backups/bale_crm_2_t178_execution2470_unsupported_filter_precleanup_2026-10-13.json; backups/bale_crm_2_t178_execution2470_unsupported_filter_postcleanup_2026-10-13.json.
- Cleanup/read-back pass: live version d77e3e9b-8bf9-4a32-afde-9edf13966a1d, 72 nodes, inactive/unpublished, zero triggers; TEMP disabled/restored; 90 graph edges identical to baseline; Customer State 768 cap retained; Task Generator config unchanged; fail-closed routes intact; Response Guard no sender edge. No live I/O or messages.


## 8.49 T-179 — Generic configured relation mapping into target filters (Execution 2471; 2026-10-13)

- Synthetic source domain workshop_catalog was required; target room_catalog was optional. Both were available and configured. Relation rule key workshop_catalog_to_room_catalog contained source workshop name, target-prefixed room_catalog_category, and Related_Workshop; the target allowlist contained Category and Related_Workshop.
- Request: “لطفاً کارگاه «کارگاه نقاشی» و اتاق مرتبط با آن را پیدا کن؛ اتاق از دسته «آموزشی» باشد.”
- **PASS for this configured rule:** Execution 2471 completed in 15,037 ms; Agent 8,563 ms; Groq model 4,471 ms. The required workshop task kept Name = “کارگاه نقاشی”. The optional room task emitted both supported target filters: Category = “آموزشی” and Related_Workshop = “کارگاه نقاشی”; output optional_domains correctly contained room_catalog.
- The input/output uses only a generic synthetic workshop/room catalog. No real lookup was reachable; Task Generator prompt/model/temperature unchanged.
- Snapshots: backups/bale_crm_2_t179_task_generator_relation_mapping_pretest_2026-10-13.json; backups/bale_crm_2_t179_execution2471_relation_mapping_precleanup_2026-10-13.json; backups/bale_crm_2_t179_execution2471_relation_mapping_postcleanup_2026-10-13.json.
- Cleanup/read-back pass: version b48441a1-8c70-41b4-9a2b-66be6feb01b6, 72 nodes, inactive/unpublished, zero triggers; TEMP disabled/restored; all 90 edges identical to baseline; Customer State cap 768 retained; Task Generator has no explicit cap; fail-closed routes intact; Response Guard has no outgoing sender connection. No external I/O, sends, publish or activation.
- Next T-180 tests that an explicit target constraint is not silently overridden by a conflicting configured relation rule.


## 8.50 T-180 — Explicit user Category beats conflicting relation-rule Category (Execution 2472; 2026-10-13)

- Reused synthetic workshop_catalog → room_catalog relation setup from T-179, with a single controlled difference in User_Message: user explicitly requested room Category “آرام”, while the configured relation rule proposed room_catalog_category “آموزشی”. No model, prompt or config changed.
- **PASS for precedence:** Execution 2472 completed in 3,277 ms; Agent 2,827 ms; Groq model 2,767 ms. The optional room_catalog task used Category = “آرام” and preserved Related_Workshop = “کارگاه نقاشی”. It did not let the relation-rule value override the explicit current request. The required workshop task remained Name = “کارگاه نقاشی”.
- Top-level optional_domains was empty in this run, repeating T-177’s discrepancy; T-179 had populated it. Build Final Tasks consumes parsed.tasks only and uses task_role, so downstream impact is not established. No prompt edit made.
- Snapshots: backups/bale_crm_2_t180_task_generator_relation_conflict_pretest_2026-10-13.json; backups/bale_crm_2_t180_execution2472_relation_conflict_precleanup_2026-10-13.json; backups/bale_crm_2_t180_execution2472_relation_conflict_postcleanup_2026-10-13.json.
- Cleanup/read-back pass: live version 5fc77c68-e623-466b-9d5e-927de7f971e2, 72 nodes, inactive/unpublished, zero triggers; TEMP disabled/restored; all 90 baseline edges identical; Customer State cap 768 remains; Task Generator no explicit token cap; fail-closed routes intact; Response Guard disconnected from sender. No real I/O, messages, publication or activation.
- Next T-181 repeats the two-domain optional role scenario without relation rules to isolate whether optional_domains output is inconsistent independently of relation handling.


## 8.51 T-181 — Optional domain list inconsistency reproduced without relation rules (Execution 2473; 2026-10-13)

- Repeated the T-177-style fixture: required asset_catalog and optional help_catalog, both available with Name filters, no relation rules, same user message and unchanged Task Generator prompt/model/temperature. Only synthetic identity/action metadata differed.
- **PASS for tasks, FAIL for top-level output-field consistency:** Execution 2473 completed in 2,343 ms; Agent took 2,274 ms and model 2,242 ms. It returned both correct tasks with task_role required/optional and exact Name values, but optional_domains was empty again. T-177 and T-180 showed the same; T-179 populated the list.
- Read-only Build Final Tasks review confirms downstream consumes parsed.tasks and task_role, not optional_domains, so no downstream issue has been proven. However, the output contract is explicitly declared with optional_domains and its value is inconsistent across otherwise similar examples.
- Decision: a reversible one-prompt-only correction in T-182 will define optional_domains as the ordered, duplicate-free list of emitted task domains whose role is optional. Replay the same fixture with all else fixed.
- Snapshots: backups/bale_crm_2_t181_optional_domains_repeat_pretest_2026-10-13.json; backups/bale_crm_2_t181_execution2473_optional_domains_precleanup_2026-10-13.json; backups/bale_crm_2_t181_execution2473_optional_domains_postcleanup_2026-10-13.json.
- Cleanup/read-back pass: live version 4da5e8e6-8fc7-4991-8020-1d3bd6c98d4c, 72 nodes, inactive/unpublished, zero triggers; TEMP nodes disabled/restored; 90 edges identical; Customer State 768 cap remains; Task Generator unchanged; fail-closed routes intact; Response Guard has no sender connection.


## 8.52 T-182 — Optional-domain list contract fixed and same-fixture regression passed (Execution 2474; 2026-10-13)

- Reproduced output-contract gap in T-177/T-180/T-181: each emitted an optional task but sometimes returned optional_domains=[]. T-179 had returned the optional domain, proving inconsistent behavior.
- Took a prepatch snapshot, then changed only Task Generator Agent.parameters.options.systemMessage by appending the strict OPTIONAL-DOMAIN OUTPUT CONTRACT. It requires optional_domains to be the ordered, duplicate-free list of domains from emitted tasks with task_role="optional", and [] if no optional tasks are emitted. The model, temperature, input expression, connections and other nodes were untouched.
- **Execution 2474 PASS:** same two-domain synthetic fixture as T-181 returned the same required asset_catalog and optional help_catalog tasks, and now returned optional_domains = ["help_catalog"]. Execution 3,800 ms; Agent 3,708 ms; model 3,682 ms.
- Snapshots: backups/bale_crm_2_t182_optional_domains_prompt_prepatch_2026-10-13.json; backups/bale_crm_2_t182_optional_domains_prompt_postpatch_pretest_2026-10-13.json; backups/bale_crm_2_t182_execution2474_optional_domains_fixed_precleanup_2026-10-13.json; backups/bale_crm_2_t182_execution2474_optional_domains_fixed_postcleanup_2026-10-13.json.
- Cleanup/read-back pass: live version aa343a03-4638-4843-9616-298c8b593e02, 72 nodes, inactive/unpublished, zero triggers; TEMP nodes disabled/restored; all 90 edges identical to post-patch pretest; new systemMessage rule persists; Task Generator model/temperature unchanged; Customer State cap 768 retained; fail-closed routes intact; Response Guard remains disconnected from sender. No external I/O, sends, publish or activation.
- Next T-183 checks the strict rule's no-optional control: no optional tasks must yield optional_domains=[].


## 8.53 T-183 — Empty optional_domains retained when no optional task exists (Execution 2475; 2026-10-13)

- Replay used one selected/available required domain asset_catalog with no optional domains and the T-182-patched systemMessage. Only the synthetic input/domain config differed; prompt/model/temperature unchanged.
- **PASS negative control:** Execution 2475 took 1,594 ms; Agent 1,487 ms; model 1,466 ms. Returned exactly one required asset_catalog task with Name = “دفتر آبی A5” and optional_domains = []. No optional task was invented.
- Snapshots: backups/bale_crm_2_t183_optional_domains_empty_control_pretest_2026-10-13.json; backups/bale_crm_2_t183_execution2475_optional_domains_empty_precleanup_2026-10-13.json; backups/bale_crm_2_t183_execution2475_optional_domains_empty_postcleanup_2026-10-13.json.
- Cleanup/read-back pass: version 5ebd54b6-2074-4c02-8275-a03b7d8defd9, 72 nodes, inactive/unpublished, zero triggers; TEMP disabled/restored; all 90 edges identical; T-182 prompt rule retained; model/temperature unchanged; Customer State cap 768 retained; fail-closed routes intact; Response Guard has no outgoing sender.
## 8.54 T-184 — Two optional domains retain order and uniqueness (Execution 2476; 2026-10-13)

- Synthetic selected domains: required `asset_catalog`, optional `help_catalog` then `policy_catalog`. Each was available and configured with a Name filter; no relation rules.
- **PASS:** Execution 2476 ran 2026-10-13T13:41:13.742Z–13:41:16.981Z (3,239 ms). Task Generator Agent took 3,120 ms; Groq model took 3,097 ms. It emitted exactly three valid-JSON tasks in order: asset_catalog / required / Name “دفتر آبی A5”; help_catalog / optional / Name “ارسال فوری”; policy_catalog / optional / Name “بازگشت کالا”. Top-level `optional_domains` was exactly `["help_catalog","policy_catalog"]`; it matched the optional task order and contained no duplicates. No extra task/domain was emitted.
- The input used `User_ID=synthetic-t184` and synthetic business configuration. The TEMP Input was routed directly to Task Generator Agent; its output was terminal, so no relation-filter enforcement, lookups, downstream agents, or external data paths ran. Prompt, model, and temperature were unchanged.
- Snapshots: `backups/bale_crm_2_t184_optional_domains_order_pretest_2026-10-13.json`; `backups/bale_crm_2_t184_execution2476_optional_domains_order_precleanup_2026-10-13.json`; `backups/bale_crm_2_t184_execution2476_optional_domains_order_postcleanup_2026-10-13.json`.
- **Cleanup/read-back PASS:** live version `6dc5baf1-2864-4f52-815c-c13144a55d3f`, updatedAt `2026-10-13T13:42:06.882Z`, 72 nodes, inactive/unpublished, zero triggers; all 90 edges identical to the pretest baseline; TEMP nodes disabled and original code/input route restored; Task Generator rule/model/temperature unchanged; Customer State 768-token cap preserved; fail-closed routes intact; Response Guard disconnected from sender. No real retrieval, Sheets/CRM/Qdrant I/O, sending, publishing, or activation.
- **Next T-185:** duplicate selected-domain normalization. Repeat a generic synthetic three-domain fixture with one or both optional domain names duplicated in Planner output. Verify the existing input projection supplies each available selected domain once to the agent, and the emitted task list and `optional_domains` remain unique and ordered. Change no prompt/model/config; terminal output only.


## 8.55 T-185 — Duplicate selected-domain normalization (Execution 2477; 2026-10-13)

- **Pretest baseline:** version `6dc5baf1-2864-4f52-815c-c13144a55d3f`, 72 nodes, inactive/unpublished, zero triggers and 90 edges. Snapshot: `backups/bale_crm_2_t185_duplicate_domain_selection_pretest_2026-10-13.json`. Snapshot: `backups/bale_crm_2_t185_duplicate_domain_selection_pretest_2026-10-13.json`.
- **Synthetic fixture:** `User_ID=synthetic-t185`; required domains `["asset_catalog"]`; optional domains deliberately repeated as `["help_catalog","help_catalog","policy_catalog","help_catalog","policy_catalog"]`. Synthetic configuration exposed `asset_catalog`, `help_catalog` and `policy_catalog`, each with only a Name filter; no relation rules. TEMP Input went directly to Task Generator Agent and Agent output was terminal.
- **Execution 2477 PASS:** 2026-10-13T14:02:02.419Z–2026-10-13T14:02:05.885Z (3,466 ms). Task Generator Agent 3,120 ms; Groq model call 3,097 ms; token usage 1,049 prompt / 533 completion. Last executed node: Task Generator Agent. Output was valid JSON with exactly three ordered tasks: asset_catalog / required / Name “دفتر آبی A5”; help_catalog / optional / Name “ارسال فوری”; policy_catalog / optional / Name “بازگشت کالا”. `optional_domains` was exactly `["help_catalog","policy_catalog"]`. The upstream projection's Set-based normalization removed duplicate domain selections before the model call; no duplicate tasks/domains were emitted.
- Task Generator prompt, model and temperature were unchanged. No relation-filter node, lookup, downstream agent or external data path ran.
- Pre-cleanup snapshot: `backups/bale_crm_2_t185_execution2477_duplicate_domains_precleanup_2026-10-13.json`. Post-cleanup snapshot: `backups/bale_crm_2_t185_execution2477_duplicate_domains_postcleanup_2026-10-13.json`.
- **Cleanup/read-back PASS:** live version `815ccf87-5056-4010-a652-e50c7b661482`, updatedAt `2026-10-13T14:03:23.639Z`, 72 nodes, inactive/unpublished, zero triggers. The 90 live edges exactly match the pretest snapshot (no missing or extra edge). TEMP nodes disabled; original TEMP Input code and route to Identify Business restored; permanent `Merge3 → Task Generator Agent → Enforce Configured Relation Filters` chain restored. Task Generator Agent settings and prompt match pretest; model remains `openai/gpt-oss-120b` at temperature 0.1 with no dedicated token cap; Customer State 768 cap preserved; fail-closed Switch outputs 3/5 and disconnected Response Guard preserved. No real lookups, Sheets/CRM/Qdrant I/O, messages, publication or activation.
- **Next T-186:** test precedence where a domain appears in both required and optional Planner arrays. With synthetic required `asset_catalog` + `help_catalog`, optional `help_catalog` + `policy_catalog`, verify the duplicate `help_catalog` task resolves once as required and only `policy_catalog` remains in top-level `optional_domains`. Keep prompt/model/config fixed and output terminal.



## 8.56 T-186 — Required/optional overlap precedence (Execution 2478; 2026-10-13)

- Synthetic Planner arrays deliberately overlapped: required `["asset_catalog","help_catalog"]`; optional `["help_catalog","policy_catalog"]`. All three catalog domains had synthetic data sources, retrieval definitions, Name filters and result fields. No relation rules.
- **PASS:** Execution 2478 ran 2026-10-13T14:26:26.727Z–14:26:30.226Z (3,499 ms); Task Generator Agent call completed successfully, Groq model call took 2,697 ms and used 1,049 prompt / 638 completion tokens. Last node: Task Generator Agent. JSON output contained three unique tasks in order: asset_catalog|required / Name “دفتر آبی A5”; help_catalog|required / Name “ارسال فوری”; policy_catalog|optional / Name “بازگشت کالا”. Top-level `optional_domains=["policy_catalog"]`. The overlap was resolved using required-first role assignment in the existing input projection; help_catalog did not produce a duplicate task and did not remain optional.
- TEMP Input connected directly to Task Generator Agent; Agent output was terminal. Only TEMP Input, Task Generator Agent and Groq Chat Model2 ran. No relation enforcement, retrieval, downstream agents, or external data path ran. Task Generator prompt/model/temperature were unchanged.
- Snapshots: `backups/bale_crm_2_t186_required_optional_overlap_pretest_2026-10-13.json`; `backups/bale_crm_2_t186_execution2478_overlap_precleanup_2026-10-13.json`; `backups/bale_crm_2_t186_execution2478_overlap_postcleanup_2026-10-13.json`.
- **Cleanup/read-back PASS:** live version `7bdaa2dc-b5ce-4d4e-b734-c2dda809fae0`, updatedAt `2026-10-13T14:27:21.276Z`, 72 nodes, inactive/unpublished, zero triggers. The 90 edges matched the full pretest baseline with zero missing/extra. Both TEMP nodes disabled, original code and route restored, permanent Merge3 → Task Generator Agent → Enforce Configured Relation Filters chain restored. Agent parameters/prompt and model settings unchanged; Customer State cap 768 retained; fail-closed Switch outputs 3/5 intact; Response Guard disconnected from sender.
- No live lookup, customer data, Sheets/CRM/Qdrant I/O, outbound message, publication or activation.
- **Next T-187:** verify unconfigured selected domains are removed by the input projection before the Agent. Required `asset_catalog, ghost_catalog`; optional `policy_catalog, ghost_catalog`; configure only asset_catalog and policy_catalog. Expected two tasks and `optional_domains=["policy_catalog"]`. Keep prompt/model unchanged and output terminal.



## 8.57 T-187 — Omission of unconfigured selected domains (Execution 2479; 2026-10-13)

- Synthetic Planner plan: required `["asset_catalog","ghost_catalog"]`; optional `["policy_catalog","ghost_catalog"]`. Only asset_catalog and policy_catalog existed in `data_sources` and `domain_configs`.
- **PASS:** captured model input contained `selected_domains` only asset_catalog|required and policy_catalog|optional; `available_domains=["asset_catalog","policy_catalog"]`; ghost_catalog never reached the model. Output JSON contained exactly two tasks: asset_catalog|required with Name filter `دفتر سبز A4`; policy_catalog|optional with Name filter `ضمانت سه‌ماهه`; top-level `optional_domains=["policy_catalog"]`.
- Execution 2479 succeeded at 2026-10-13T14:40:19.173Z–14:40:22.373Z (3,200 ms). Task Generator runtime 3,000 ms; model 2,979 ms; 949 prompt / 604 completion tokens. Task Generator Agent was last executed; no downstream node ran.
- Snapshots: `backups/bale_crm_2_t187_unconfigured_domain_omission_pretest_2026-10-13.json`; `backups/bale_crm_2_t187_unconfigured_domain_omission_precleanup_2026-10-13.json`; `backups/bale_crm_2_t187_execution2479_unconfigured_domain_omission_postcleanup_2026-10-13.json`.
- **Cleanup/read-back PASS:** live version `1add1c7e-6086-447b-83c2-6640c02f8969`, 72 nodes, inactive/unpublished, zero triggers; all 90 edges and all node configurations match the pretest snapshot exactly. TEMP nodes/code/routes restored; Task Generator prompt/model unchanged; Customer State token cap 768, fail-closed Switch outputs and disconnected Response Guard preserved.
- Next T-188: verify that a domain present in configuration but missing all of `retrieval`, `record_id`, and `result_fields` is excluded from available/selected domains before the model call. Use only a synthetic fixture; keep Agent output terminal.

## 8.58 T-188 — Partial domain configuration readiness (Execution 2480; 2026-10-13)

- Synthetic Planner plan: required `["asset_catalog","service_catalog"]`; optional `["policy_catalog"]`. service_catalog existed in both `data_sources` and `domain_configs` and had a declared source, but the domain config had none of `retrieval`, `record_id`, or `result_fields`.
- **PASS:** Execution 2480 ran 2026-10-13T14:48:45.054Z–14:48:47.666Z (2,612 ms). Captured model input contained only asset_catalog|required and policy_catalog|optional; `available_domains=["asset_catalog","policy_catalog"]`. service_catalog was filtered before the model call. Output JSON contained exactly those two tasks; `optional_domains=["policy_catalog"]`.
- Task Generator runtime: 2,526 ms; model runtime: 2,509 ms; 943 prompt / 556 completion tokens. Task Generator Agent was the last node; no downstream node ran.
- Snapshots: `backups/bale_crm_2_t188_partial_domain_config_pretest_2026-10-13.json`; `backups/bale_crm_2_t188_execution2480_partial_domain_config_precleanup_2026-10-13.json`; `backups/bale_crm_2_t188_execution2480_partial_domain_config_postcleanup_2026-10-13.json`.
- **Cleanup/read-back PASS:** version `22ea72d8-bd4c-44ac-bcb2-b2809ba90556`, 72 nodes, 90 edges, inactive/unpublished; all nodes and edges match pretest exactly. TEMP nodes/code/routes restored; prompt/model, Customer State cap 768, fail-closed Switch routes and disconnected Response Guard preserved.
- Next T-189 tests the independent source-presence predicate: `orphan_catalog` has a complete retrieval-ready domain config but no entry in `data_sources` and no `domain_configs.orphan_catalog.source`; expected exclusion before the model call.

## 8.59 T-189 — Retrieval-ready domain without any source declaration (Execution 2481; 2026-10-13)

- Synthetic Planner plan: required `["asset_catalog","orphan_catalog"]`; optional `["policy_catalog"]`. orphan_catalog had record_id, retrieval, filter_fields, result_fields and task_types in domain_configs, but was absent from data_sources and had no `domain_configs.orphan_catalog.source`.
- **PASS:** Execution 2481 ran 2026-10-13T14:53:33.242Z–14:53:35.657Z (2,415 ms). Captured model input contained only asset_catalog|required and policy_catalog|optional, with available_domains limited to those configured source domains. orphan_catalog was excluded before the model call. Output JSON contained exactly those two tasks; `optional_domains=["policy_catalog"]`.
- Task Generator runtime 2,356 ms; model 2,335 ms; 940 prompt / 602 completion tokens. Last node: Task Generator Agent; no downstream node ran.
- Snapshots: `backups/bale_crm_2_t189_source_readiness_pretest_2026-10-13.json`; `backups/bale_crm_2_t189_execution2481_source_readiness_precleanup_2026-10-13.json`; `backups/bale_crm_2_t189_execution2481_source_readiness_postcleanup_2026-10-13.json`.
- **Cleanup/read-back PASS:** version `32a2e7b0-6dff-4e1e-b8ec-bb60fc14c6d4`, 72 nodes / 90 edges, inactive/unpublished; all nodes/edges match pretest exactly. TEMP nodes/code/routes restored; prompt/model, Customer State cap 768, fail-closed Switch routes and disconnected Response Guard preserved.
- Next T-190 tests the positive fallback branch: service_catalog absent from data_sources but present in domain_configs with `source` and complete retrieval configuration; expected to remain available.

## 8.60 T-190 — Configured-source fallback (Execution 2482; 2026-10-13)

- Synthetic plan: required `["asset_catalog","service_catalog"]`, optional `["policy_catalog"]`. service_catalog was omitted from `data_sources` but included in `domain_configs` with `source="synthetic_service_catalog"`, record_id, retrieval, filter_fields, result_fields and task_types.
- **Projection confirmed:** the recorded model prompt input contained `available_domains=["asset_catalog","service_catalog","policy_catalog"]` and selected_domains with asset_catalog|required, service_catalog|required, policy_catalog|optional. This confirms that `domain_configs[domain].source` qualifies as a source when data_sources lacks that domain.
- **End-to-end outcome BLOCKED, not PASS:** execution 2482 ended error at 2026-10-13T14:58:49.666Z (started 14:58:36.695Z). Groq returned `Client network socket disconnected before secure TLS connection was established` after three model subruns. No model output/tasks were produced; therefore actual task emission is not yet verified. No downstream node ran.
- Snapshots: `backups/bale_crm_2_t190_config_source_fallback_pretest_2026-10-13.json`; `backups/bale_crm_2_t190_execution2482_config_source_fallback_precleanup_2026-10-13.json`; `backups/bale_crm_2_t190_execution2482_config_source_fallback_postcleanup_2026-10-13.json`.
- **Cleanup/read-back PASS:** final version `14508a9c-7d5b-45e1-8d78-20c14c39f0cd`, 72 nodes, 90 edges, inactive/unpublished; all nodes/edges exactly match pretest. TEMP nodes/code/routes restored; prompt/model unchanged; Customer State cap 768; fail-closed routes and disconnected Response Guard preserved.
- Next: retry T-190 only after Groq connectivity recovers. Require a complete 3-task output to claim PASS; do not advance to T-191 first.

## 8.61 T-190 retry — Configured-source fallback fully verified (Execution 2483; 2026-10-13)

- The first run (Execution 2482) confirmed source fallback in the model input but was blocked by three Groq TLS failures and produced no tasks. It is retained as a failed attempt, not a test verdict.
- **PASS on retry / Execution 2483:** required `["asset_catalog","service_catalog"]`, optional `["policy_catalog"]`; service_catalog was omitted from data_sources but had `domain_configs.service_catalog.source="synthetic_service_catalog"` and a complete retrieval-ready config.
- Captured input included all three domains in `available_domains`, and selected_domains had asset_catalog|required, service_catalog|required, policy_catalog|optional. The model returned exactly three tasks, with Name filters `دفتر بنفش A4`, `خدمت تنظیم موتور`, and `سیاست گارانتی طلایی`. Top-level `optional_domains=["policy_catalog"]`.
- Execution 2483 ran 2026-10-13T15:25:13.303Z–15:25:36.625Z (23,322 ms); Task Generator runtime 22,518 ms including retries. Groq attempts 1 and 2 failed TLS; attempt 3 succeeded in 4,571 ms (1,018 prompt / 746 completion tokens). Task Generator Agent was last node; no downstream node ran.
- Retry snapshots: `backups/bale_crm_2_t190_retry_execution2483_config_source_fallback_precleanup_2026-10-13.json`; `backups/bale_crm_2_t190_retry_execution2483_config_source_fallback_postcleanup_2026-10-13.json`.
- **Cleanup/read-back PASS:** final version `b2508c58-bcbb-4da2-b093-d8d95cb757f0`, 72 nodes / 90 edges, inactive/unpublished; every node config and edge matches T-190 pretest. TEMP nodes/code/routes restored; prompt/model and Customer State cap 768 unchanged; fail-closed routes and disconnected Response Guard preserved.
- Next T-191 tests `data_sources.<domain>.source_name` while both `data_sources.<domain>.source` and `domain_configs.<domain>.source` are absent.

## 8.62 T-191 — data_sources.source_name fallback (Execution 2484 blocked; retry Execution 2485 PASS; 2026-10-13)

- Synthetic fixture: required `["asset_catalog","service_catalog"]`; optional `["policy_catalog"]`. service_catalog had `data_sources.service_catalog.source_name="synthetic_service_catalog"` only, with no `data_sources.service_catalog.source` and no `domain_configs.service_catalog.source`; domain config had complete retrieval readiness.
- **Attempt 1 / Execution 2484 — BLOCKED:** recorded model input included all three domains and correct roles, but all three Groq calls failed TLS; no output tasks were returned.
- **Retry / Execution 2485 — PASS:** same fixture, no prompt/model change. The first two model subruns failed TLS (3,776 ms and 3,454 ms); the third succeeded in 5,494 ms using 1,023 prompt / 814 completion tokens. Overall execution 24,148 ms, 2026-10-13T16:00:03.570Z–16:00:27.718Z. Last node: Task Generator Agent. Output JSON had exactly three tasks: asset_catalog|required / Name `دفتر بنفش A4`; service_catalog|required / Name `خدمت تنظیم موتور`; policy_catalog|optional / Name `سیاست گارانتی طلایی`. `optional_domains=["policy_catalog"]`.
- Snapshots: original run `backups/bale_crm_2_t191_source_name_fallback_pretest_2026-10-13.json`, `backups/bale_crm_2_t191_execution2484_source_name_fallback_precleanup_2026-10-13.json`, `backups/bale_crm_2_t191_execution2484_source_name_fallback_postcleanup_2026-10-13.json`; retry `backups/bale_crm_2_t191_retry_pretest_2026-10-13.json`, `backups/bale_crm_2_t191_retry_precleanup_2026-10-13.json`, `backups/bale_crm_2_t191_retry_execution2485_precleanup_2026-10-13.json`, `backups/bale_crm_2_t191_retry_execution2485_postcleanup_2026-10-13.json`.
- **Cleanup/read-back PASS:** final version `5fc366f7-0175-4a4a-8e06-1ab1c0f4cbe1`, updatedAt `2026-10-13T16:01:17.341Z`, 72 nodes / 90 edges, inactive/unpublished. Every edge and all node configurations match the retry pretest baseline. TEMP nodes disabled; original code/routes restored; permanent Merge3 → Task Generator → Enforce Configured Relation Filters restored. Prompt/model unchanged; Customer State cap 768; fail-closed Switch outputs 3/5 and disconnected Response Guard preserved.
- **Next T-192:** test the direct `data_sources[domain].source` fallback. service_catalog must have `data_sources.service_catalog.source="synthetic_service_catalog"` only, with no source_name and no `domain_configs.service_catalog.source`, while remaining retrieval-ready. Expect the same three-task output and `optional_domains=["policy_catalog"]`.


## 8.63 T-192 — data_sources.source fallback (Execution 2486; 2026-10-13)

- Synthetic plan: required `["asset_catalog","service_catalog"]`, optional `["policy_catalog"]`. `data_sources.service_catalog` contained only `source="synthetic_service_catalog"`; it had no `source_name`. `domain_configs.service_catalog` had complete retrieval readiness but no `source`.
- **PASS:** Execution 2486 ran 2026-10-13T16:07:18.074Z–16:07:30.581Z (12,507 ms). The model input preserved all three selected domains with roles asset|required, service|required, policy|optional. Groq attempt 1 failed TLS (4,011 ms); attempt 2 succeeded (3,017 ms; 1,023 prompt / 673 completion tokens).
- Output JSON contained exactly three tasks: asset_catalog|required with Name `دفتر نارنجی A4`; service_catalog|required with Name `خدمت سرویس دوره‌ای`; policy_catalog|optional with Name `سیاست ضمانت طلایی`. Top-level `optional_domains=["policy_catalog"]`. Last executed node: Task Generator Agent.
- Snapshots: `backups/bale_crm_2_t192_data_sources_source_fallback_pretest_2026-10-13.json`; `backups/bale_crm_2_t192_execution2486_data_sources_source_precleanup_2026-10-13.json`; `backups/bale_crm_2_t192_execution2486_data_sources_source_postrun_precleanup_2026-10-13.json`; `backups/bale_crm_2_t192_execution2486_data_sources_source_postcleanup_2026-10-13.json`.
- **Cleanup/read-back PASS:** final version `f9d5c552-0b58-4540-a09a-99d4416bf10f`, updatedAt `2026-10-13T16:08:02.198Z`, 72 nodes / 90 edges, inactive/unpublished; full graph and all node configs match pretest exactly. TEMP nodes/code/routes restored; prompt/model unchanged; Customer State cap 768; Switch outputs 3/5 fail-closed; Response Guard disconnected.
- Next T-193 tests blank source values: source_name and source both empty strings, config.source absent; expected service_catalog excluded before model input.

## 8.64 T-193 — Empty source values do not satisfy source gate (Execution 2487; 2026-10-13)

- Synthetic Planner: required `["asset_catalog","service_catalog"]`; optional `["policy_catalog"]`. service_catalog had a complete retrieval-ready config and a data_sources entry with `source_name=""` and `source=""`, with no `domain_configs.service_catalog.source`.
- **PASS:** Execution 2487 ran 2026-10-13T16:10:53.834Z–16:10:57.397Z (3,563 ms). Because both source strings were empty/falsy, service_catalog was omitted from the model input. Output JSON contained exactly asset_catalog|required (Name `دفتر نقره‌ای A4`) and policy_catalog|optional (Name `سیاست گارانتی طلایی`); `optional_domains=["policy_catalog"]`. Task Generator runtime 3,386 ms; 950 prompt / 655 completion tokens.
- Snapshots: `backups/bale_crm_2_t193_empty_source_truthiness_pretest_2026-10-13.json`; `backups/bale_crm_2_t193_execution2487_empty_source_truthiness_precleanup_2026-10-13.json`; `backups/bale_crm_2_t193_execution2487_empty_source_truthiness_postrun_precleanup_2026-10-13.json`; `backups/bale_crm_2_t193_execution2487_empty_source_truthiness_postcleanup_2026-10-13.json`.
- **Cleanup/read-back PASS:** final version `ba6e8db3-af24-45ad-87aa-4e5fd8cc36e8`, 72 nodes / 90 edges, inactive/unpublished; all graph edges and node configs equal pretest. TEMP nodes/code/routes restored; prompt/model unchanged; Customer State cap 768; fail-closed Switch routes intact; Response Guard disconnected.
- Next T-194 verifies the source-ready domain with only `record_id` as the readiness marker; current projection predicate treats `dc.record_id` as sufficient because the readiness check uses OR.


## 8.65 T-194 — record_id-only readiness marker (Execution 2488; 2026-10-13)

- Synthetic plan: required `["asset_catalog","service_catalog"]`, optional `["policy_catalog"]`. service_catalog had a nonempty `data_sources.service_catalog.source_name="synthetic_service_catalog"`; its domain config contained `record_id="Service_ID"`, filter_fields and task_types, but no retrieval, result_fields or config.source.
- **PASS:** Execution 2488 ran 2026-10-13T16:14:21.154Z–16:14:34.806Z (13,652 ms). The current availability predicate `dc.retrieval || dc.record_id || dc.result_fields` admitted the domain via record_id. Output contained exactly three tasks: asset_catalog|required (Name `دفتر فیروزه‌ای A4`), service_catalog|required (Name `خدمت تنظیم فرمان`), and policy_catalog|optional (Name `سیاست ضمانت طلایی`). `optional_domains=["policy_catalog"]`.
- Groq attempt 1 failed TLS (3,895 ms); attempt 2 succeeded (4,681 ms; 1,004 prompt / 645 completion tokens). Task Generator Agent was last node; no downstream nodes ran.
- Snapshots: `backups/bale_crm_2_t194_record_id_readiness_pretest_2026-10-13.json`; `backups/bale_crm_2_t194_execution2488_record_id_only_precleanup_2026-10-13.json`; `backups/bale_crm_2_t194_execution2488_record_id_only_postrun_precleanup_2026-10-13.json`; `backups/bale_crm_2_t194_execution2488_record_id_only_postcleanup_2026-10-13.json`.
- **Cleanup/read-back PASS:** final version `48d0613d-8ccc-4e96-bd5b-7eb4a4dcc590`, 72 nodes / 90 edges, inactive/unpublished; all node configs and graph connections exactly match pretest. TEMP nodes/code/routes restored; prompt/model unchanged; Customer State cap 768; fail-closed Switch outputs and disconnected Response Guard preserved.
- Next T-195 tests the retrieval-only branch of the readiness predicate, with record_id and result_fields both absent.

## 8.66 T-195 — Retrieval-only readiness marker (Execution 2489; 2026-10-13)

- Synthetic plan: required `["asset_catalog","service_catalog"]`; optional `["policy_catalog"]`. service_catalog had nonempty `data_sources.service_catalog.source_name="synthetic_service_catalog"`; its domain config had `retrieval:{mode:"synthetic_search"}`, filter_fields and task_types, but no record_id, result_fields or config.source.
- **Projection confirmed from recorded model messages:** every one of the three Groq subruns received `available_domains=["asset_catalog","service_catalog","policy_catalog"]` and selected_domains asset_catalog|required, service_catalog|required, policy_catalog|optional. The retrieval-only marker admitted service_catalog.
- **End-to-end blocked, not PASS:** Execution 2489 ran 2026-10-13T16:17:33.231Z–16:17:53.457Z (20,226 ms) and ended error. All three Groq subruns failed TLS (3,373 ms, 3,401 ms, 3,361 ms) before output tasks were returned. No task JSON was produced; no downstream node ran.
- Snapshots: `backups/bale_crm_2_t195_retrieval_only_readiness_pretest_2026-10-13.json`; `backups/bale_crm_2_t195_execution2489_retrieval_only_precleanup_2026-10-13.json`; `backups/bale_crm_2_t195_execution2489_retrieval_only_postrun_precleanup_2026-10-13.json`; `backups/bale_crm_2_t195_execution2489_retrieval_only_postcleanup_2026-10-13.json`.
- **Cleanup/read-back PASS:** version `b2de8a35-be17-4e66-a974-f616b4d0fd1f`, 72 nodes / 90 edges, inactive/unpublished; all node configurations and graph edges match pretest exactly. TEMP nodes/code/routes restored; prompt/model unchanged; Customer State cap 768; fail-closed Switch outputs and disconnected Response Guard preserved.
- Next action: retry the same T-195 fixture only after Groq TLS stabilizes. Do not change the predicate/prompt and do not proceed to T-196 before a valid three-task output.
## Prior relation-enforcement diagnostic — T-239 PASS: inverse partial intersection preserved shared category only (Execution 2550; 2026-10-14)

T-239 validated the inverse of T-238 in the full Planner → Merge3 → Task Generator → Enforcer path. Two equal-score relation rules targeted `service_catalog`, shared `category="سرویس عمومی مشترک"`, and disagreed on car (`مدل X7` versus `مدل Y9`). The user supplied only `related_product="قطعه مرتبط D2"`. Planner returned one service request, Task Generator preserved D2 without choosing category or car, and Enforcer added only the shared category. Neither car was selected. PASS 23/23; no retrieval/integration ran.

Cleanup passed at `026b7e68-1ac5-4bed-b4bd-18a0f6e3f568`: 72 nodes / 90 edges, inactive/unpublished, full node/connection parity with T-238 baseline, TEMP disabled and original routes/code restored.

Evidence: `backups/bale_crm_2_t239_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t239_preexecution_inverse_partial_relation_intersection_2026-10-14.json`; `backups/bale_crm_2_t239_execution2550_precleanup_2026-10-14.json`; `backups/bale_crm_2_t239_execution2550_postcleanup_2026-10-14.json`.

## Prior relation-enforcement diagnostic — T-238 PASS: full-path partial intersection behavior confirmed (Execution 2549; 2026-10-14)

T-238 exercised the current Planner → Merge3 → Task Generator → Enforcer path with two tied relation rules targeting `service_catalog`. Both had a non-empty related_* signal and shared `car="مدل X7"`, but only one supplied `category="سرویس عمومی A"`. The Planner selected only service|required and returned one service_request assignment. Task Generator emitted `related_product="قطعه مرتبط D2"` without choosing a category; Enforcer added the shared car and omitted the one-sided category. PASS 20/20; Enforcer output was terminal and no retrieval/integration ran.

Cleanup passed at `02435a71-68ac-4b42-9856-a41a6a2ac4b5`: 72 nodes / 90 edges, inactive/unpublished, exact node/settings/connection parity with T-237 post-cleanup baseline, original TEMP code/routes restored, TEMP disabled and fail-closed paths intact.

Evidence: `backups/bale_crm_2_t238_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t238_preexecution_full_path_partial_relation_intersection_2026-10-14.json`; `backups/bale_crm_2_t238_execution2549_precleanup_2026-10-14.json`; `backups/bale_crm_2_t238_execution2549_postcleanup_2026-10-14.json`.

## Prior relation-enforcement diagnostic — T-237 PASS: partial intersection emits only shared constraints (Execution 2548; 2026-10-14)

T-237 used two equal-score relation rules targeting `service_catalog`. Both had explicit related_* relevance and shared `car="مدل X7"`, but only one provided `category="سرویس عمومی A"`. Enforcer preserved explicit `related_product="قطعه مرتبط D2"`, added shared car and omitted the one-sided category. All 17 assertions passed. Only TEMP Trigger/Input, Merge3, and Enforcer ran; no model or retrieval/integration node ran.

Cleanup passed at `2c160f01-7b3d-4e57-9b0e-64099705ba64`: 72 nodes / 90 edges, inactive/unpublished, exact node/connection parity with T-236 post-cleanup baseline, TEMP disabled, original routes/code restored and fail-closed routes intact.

Evidence: `backups/bale_crm_2_t237_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t237_preexecution_partial_relation_intersection_2026-10-14.json`; `backups/bale_crm_2_t237_execution2548_precleanup_2026-10-14.json`; `backups/bale_crm_2_t237_execution2548_postcleanup_2026-10-14.json`.



## Prior relation-enforcement diagnostic — T-236 PASS: no relation signal means no defaults are injected (Execution 2547; 2026-10-14)

T-236 supplied a generic service request with empty filters and no configured relation values in the current message or mission. Although a relation rule existed, Enforcer left `filters={}` unchanged. PASS 16/16. Only TEMP Trigger/Input, Merge3, and Enforcer ran. Cleanup passed at `394faf87-55dd-4a33-b5db-17d47dc3dc94`, 72 nodes / 90 edges, inactive/unpublished, with full parity and original routes restored.

Evidence: `backups/bale_crm_2_t236_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t236_preexecution_no_relation_signal_2026-10-14.json`; `backups/bale_crm_2_t236_execution2547_precleanup_2026-10-14.json`; `backups/bale_crm_2_t236_execution2547_postcleanup_2026-10-14.json`.

## Prior relation-enforcement diagnostic — T-233 PASS: tied rules emit only shared target constraints (Execution 2544; 2026-10-14)

## Latest relation-enforcement diagnostic — T-233 PASS: tied rules emit only shared target constraints (Execution 2544; 2026-10-14)

T-233 passed a synthetic service task with only explicit `related_product="قطعه مرتبط D2"` into the existing Enforcer. Two relation rules targeted `service_catalog` and tied at score 3 because the non-empty related_* target filter signaled relevance. Both rules shared category `سرویس عمومی`; their cars conflicted (`مدل X7` vs `مدل Y9`). The Enforcer added only the common category, preserved D2, and omitted car. All 16 assertions passed. Only TEMP Trigger/Input, Merge3, and Enforcer executed; no models or retrieval/integration nodes ran.

Cleanup passed at `ec025ffe-fd43-4c9e-8db7-464e2bda5d1a`: 72 nodes / 90 edges, inactive/unpublished, exact connection and node parity with T-232 post-cleanup baseline, If.main order exact, TEMP disabled, original code/routes restored, Enforcer patch retained. T-233 made no production code change.

Evidence: `backups/bale_crm_2_t233_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t233_preexecution_relation_candidate_tie_2026-10-14.json`; `backups/bale_crm_2_t233_execution2544_precleanup_2026-10-14.json`; `backups/bale_crm_2_t233_execution2544_postcleanup_2026-10-14.json`.

## Prior relation-enforcement regression — T-232 PASS: Enforcer fix held on full Planner→Task Generator handoff (Execution 2543)

The complete synthetic service-only path confirmed the T-231 Enforcer fix. Planner selected service_catalog|required; Task Generator omitted relation-derived category/car but preserved explicit `related_product="قطعه مرتبط D2"`; Enforcer supplied `category="سرویس عمومی"` and `car="مدل X7"`. All 15 assertions passed. Cleanup was verified at `260f1654-e0d5-409b-af9c-0e773f595a96`, 72 nodes / 90 edges, inactive/unpublished, TEMP disabled and baseline graph restored.

## Prior relation-enforcement diagnostic — T-231 PASS: target-prefixed relation constraints can be recovered when explicit related_product overrides a default (Execution 2542)

T-230 isolated Enforcer with a partial task. The earlier scorer required rule default/source text to appear and incorrectly scored target-prefixed category keys against the source domain. T-231 changed only Enforcer JS: a configured non-empty related_* target filter can signal relevance when its explicit value differs from the rule default, and target-prefixed constraints score against the target domain. With the same partial task, Enforcer filled category/car and preserved the explicit relation value; 10/10 assertions passed. Cleanup and baseline parity were verified.


## Prior task-generation diagnostic — T-228 confirms Task Generator independently omits mapped relation category/car (Execution 2539)

## Prior task-generation diagnostic — T-227 partial pass: request kind fixed; relation-derived category/car omitted (Execution 2538)

T-227 clarified request_kind classification and correctly returned service_request, but Task Generator dropped category/car even though the relation values and mappings were in its input. The test passed 17/19 assertions and cleanup was verified at `eed063ef-9cff-44de-ad37-f5fef2dbe02a`.

## Prior task-generation diagnostic — T-226 partial pass: service-only domain selection correct; request_kind misclassified (Execution 2537)

T-226 correctly selected only `service_catalog|required` and applied explicit related_product plus category/car defaults; the single failure was request_kind=`record_request`.



## Prior task-generation diagnostic — T-224 generic supported-domain regression (Execution 2535)

## Prior task-generation diagnostic — T-223 PASS: Planner generates correct owner assignments and domain roles in the real handoff path (Execution 2534)

## Prior task-generation diagnostic — T-222: ownership handoff works; required/optional role classification mismatches (Execution 2533; 2026-10-14)

## Prior task-generation diagnostic — T-221 PASS: explicit request owner handoff fixes cross-domain mission assignment (Execution 2532)

T-220 changed only the synthetic related_product rule default to match the current explicit request. The defect persisted, showing that the conflicting default alone does not explain the leak (10/14 assertions; cleanup passed).

T-221 then restored the same non-conflicting synthetic relation default and added one `request_assignments` array to the fixture's Planner output. The Task Generator systemMessage, projection, model, mappings and graph were unchanged. The actual model input contained the explicit ownership entries; the agent produced all three valid tasks with exact role/optional_domains contract, asset mission for motor oil + design office A4, warranty-only policy with `Name="سیاست ضمانت"`, and correct service filters. All 14 assertions passed.

Cleanup passed at version `df21d1fb-d03e-47b0-87a8-91311c674b4e`: 72 nodes / 90 edges, inactive/unpublished, TEMP disabled, original code/routes restored and node/connection parity with T-220 baseline. Evidence is stored in the four `backups/bale_crm_2_t221_...` snapshots.

Planner Agent's current contract still outputs only selected domains, not per-request ownership. The current Planner input projection does not include domain_configs or field_mappings. An attempted T-222 systemMessage write was blocked by tool safety checks before mutation; live state was re-read and remains unchanged. Next step is to continue the Planner handoff test only through an authorized edit path, using the existing TEMP harness and without changing Task Generator prompt/model or adding nodes.

## Prior task-generation diagnostic — T-219 inventory rule did not resolve cross-domain mission leakage (Execution 2530)

## Prior task-generation diagnostic — T-218 rule reached the model but did not resolve cross-domain mission leakage (Execution 2529; 2026-10-14)

## Prior task-generation diagnostic — T-217 reproduced selected-domain mission leakage (Execution 2528; 2026-10-14)

T-217 exactly repeated the T-216 synthetic message, roles, relation rule and source/config/mappings with no prompt/model change. Explicit `related_product="فیلتر هوا"` beat the rule default `روغن موتور`; category `تعویض و سرویس`, car `پژو 206`, roles and optional_domains were correct. However, asset mission omitted design office A4, policy mission included A4 with warranty, and policy filters omitted `Name="سیاست ضمانت"`. This reproduced T-216's exact-fixture defect.

Cleanup/read-back passed at version `14cf6f4b-c70b-485a-9329-8e7abc3985e1`: 72 nodes / 90 edges, inactive/unpublished, TEMP nodes disabled, original code/routes restored and node/connection parity with baseline. T-217 evidence is recorded in the four `backups/bale_crm_2_t217_...` snapshots.

## Prior task-generation diagnostic — T-216 related_product precedence; asset-to-policy mission leakage (Execution 2527; 2026-10-14)

Execution 2527 correctly honored explicit `related_product="فیلتر هوا"` over the relation default `روغن موتور`. Non-conflicting category `تعویض و سرویس` and car `پژو 206` remained; task roles and `optional_domains=["service_catalog","policy_catalog"]` were correct.

However, the Agent moved `دفتر طراحی A4` into the policy mission along with warranty, omitted it from the asset mission, and returned empty policy filters. No prompt/model change was made. This may be intermittent: T-213 had similar asset-to-policy leakage but its exact repeat T-214 passed. T-217 will repeat the exact T-216 fixture before any adjustment to generic domain-isolation wording.

Cleanup/readback passed at version `32288498-c141-4e83-9b7d-8a88cf0d8bc0`, 72 nodes / 90 edges, inactive/unpublished, TEMP nodes disabled, original code/routes restored, current prompt/predicate/model preserved, fail-closed Switch outputs and disconnected Response Guard intact.

## Prior task-generation validation — T-215 combined explicit filter precedence (Execution 2526; 2026-10-14)

The optional-service task was given two explicit current-request values that conflicted with relation defaults: category `نصب و تعویض` over default `تعویض و سرویس`, and car `پژو 405` over default `پژو 206`. The related-product value `روغن موتور` was non-conflicting. The Agent output correctly used all three service filters, returned exactly three tasks (asset|required, service|optional, policy|optional), and `optional_domains=["service_catalog","policy_catalog"]`.

Domain assignment remained correct in this trial: asset mission included motor oil and design office A4, policy mission was warranty-only with `Name="سیاست ضمانت"`, and no service-only filters leaked to asset/policy. Cleanup/readback passed at version `2c67f754-b783-4191-bba3-18232765794e`, 72 nodes / 90 edges, inactive/unpublished, TEMP nodes disabled and original code/routes restored. Source trim, domain-isolation, explicit-precedence rules, fail-closed Switch and Response Guard isolation remained.

Next planned T-216 tests explicit related_product precedence against a conflicting relation default. No prompt/model change is planned unless a new issue is confirmed.

## Prior task-generation validation — T-214 exact repeat; precedence and domain assignment passed (Execution 2525; 2026-10-14)

Execution 2525 used the exact T-213 synthetic User_Message and relation rules, with no systemMessage/model change. The actual input included the three selected domains and relation defaults. The Agent returned three valid tasks and `optional_domains=["service_catalog","policy_catalog"]`: the asset mission covered motor oil and design office A4, the service filters were `category="تعویض و سرویس"`, `car="پژو 405"`, `related_product="روغن موتور"`, and policy mission/filter were warranty-only with `Name="سیاست ضمانت"`.

T-213 had assigned design office A4 to the policy mission and omitted the policy Name filter, but this exact repeat passed; record the leakage as intermittent rather than deterministic (one observed mismatch in two runs). No prompt change was made. Cleanup/readback passed at version `3c501eea-1cfe-4442-89ea-0f376928c8d7`: 72 nodes / 90 edges, inactive/unpublished, TEMP nodes disabled, original routes restored, current generic rules and model retained, fail-closed Switch outputs and disconnected Response Guard intact.

Next T-215 combines explicit category and car overrides against conflicting defaults, with related_product preservation; not yet run.

## Prior task-generation diagnostic — T-213 category default correct; selected-domain mission leakage (Execution 2524; 2026-10-14)

T-213 intentionally removed the phrase “تعویض روغن” and stated that service category/name were unspecified, while explicitly requesting car Peugeot 405. The actual model input retained the relation defaults category `تعویض و سرویس`, car `پژو 206`, related_product `روغن موتور`, and selected roles asset|required, service|optional, policy|optional.

Execution 2524 correctly produced service filters `category="تعویض و سرویس"`, `car="پژو 405"`, and `related_product="روغن موتور"`. However, the Agent omitted “دفتر طراحی A4” from the asset mission and moved that asset request into the policy mission; the policy task had empty filters. This shows the existing domain isolation guidance is not sufficient in every case where both domains are available. No prompt/model change was made during T-213. T-214 will repeat the exact fixture before any further clarification.

Cleanup/readback passed at version `761c6f4e-ad04-474c-a010-f1e04da0de1c`, inactive/unpublished, 72 nodes / 90 edges, full node/connection parity, TEMP nodes disabled and original routes restored. No retrieval or customer-facing answer generation was exercised.

## Prior task-generation diagnostic — T-212 explicit car precedence; category value differed from relation default (Execution 2523; 2026-10-14)

The actual model input retained all three domains and the relation rule with `service_catalog_car="پژو 206"`, `service_catalog_category="تعویض و سرویس"`, and `related_product="روغن موتور"`. User_Message explicitly specified Peugeot 405 for the service's car. Execution 2523 returned valid JSON with the expected three roles and `optional_domains=["service_catalog","policy_catalog"]`; the service task correctly used `car="پژو 405"` and preserved `related_product="روغن موتور"`.

One assertion did not pass: service `category="تعویض روغن"` instead of `تعویض و سرویس`. The message used the phrase “خدمت تعویض روغن”, which may have been interpreted as a category-like instruction even though no explicit category value was given. No prompt/model change was made in T-212. A follow-up T-213 will remove the explicit oil-change wording and state that category/name are unspecified, then retest the relation default. Downstream retrieval and final answer generation were not exercised.

Cleanup/readback passed at live version `13970098-c0e6-45f3-904b-6e9cdb4c1484`, inactive/unpublished, 72 nodes / 90 edges, TEMP nodes disabled, original routes restored, both source trim and domain-isolation plus precedence rules retained, fail-closed Switch outputs and Response Guard disconnection intact.

## Prior task-generation validation — T-211 strict explicit-filter precedence (Executions 2521–2522; 2026-10-14)

The optional-target category conflict was inconsistent before clarification: T-208 used the relation default despite the user explicitly asking for `نصب و تعویض`, while identical T-209/T-210 repeats honored the explicit category. This prompted one generic systemMessage-only rule: explicit values for allowed target filters take precedence over conflicting relation-rule defaults, independent of task role; non-conflicting relation-derived filters remain applicable.

After this change, the optional-target variant (Execution 2521) passed with `category="نصب و تعویض"`, `car="پژو 206"`, `related_product="روغن موتور"`, and `optional_domains=["service_catalog","policy_catalog"]`. The required-target variant (Execution 2522) passed with the same filters and `optional_domains=["policy_catalog"]`. Both returned exactly three tasks with correct roles and domain-isolated filters/missions.

Cleanup/read-back passed after both runs. Final live version `c616e296-a7b7-4a6a-99aa-d4747a65e3c3`, inactive/unpublished, zero triggers, 72 nodes / 90 edges; TEMP nodes disabled, original code/routes restored, source trim/domain isolation preserved, fail-closed Switch outputs and disconnected Response Guard intact. T-212 is planned to test precedence on the explicit vehicle filter against a conflicting `service_catalog_car` relation default; it has not run.

## Prior task-generation diagnostic — T-208–T-210 optional-target category precedence variability (2026-10-14)

The optional-target fixture used asset_catalog|required, service_catalog|optional, policy_catalog|optional. The configured relation default was `category="تعویض و سرویس"`; the current user request explicitly asked for `category="نصب و تعویض"`. Service allowlist and mappings supported category, car and related_product.

- T-208 / Execution 2518 returned `category="تعویض و سرویس"` despite the explicit user value. This failed the precedence assertion; car, related_product, task roles and optional_domains were otherwise correct.
- T-209 / Execution 2519 and T-210 / Execution 2520 repeated the exact fixture with unchanged prompt/model. Both returned `category="نصب و تعویض"` and preserved `car="پژو 206"`, `related_product="روغن موتور"`, and `optional_domains=["service_catalog","policy_catalog"]`.
- Conclusion: one mismatch in three trials indicates an intermittent output inconsistency for optional target tasks, not a deterministic failure. No prompt/model change was made during these trials.
- Cleanup verified after all trials; latest version `5a55546d-0f31-427b-b97f-5df9941fa92f`, inactive/unpublished, 72 nodes / 90 edges, TEMP harness restored, both generic changes preserved, fail-closed guards intact.
- Next T-211 is planned to add a single generic precedence statement to systemMessage and regress the optional target and required-target T-207 fixture. It has not been run.

## Prior task-generation validation — T-207 explicit category precedence against a relation default (Execution 2517; 2026-10-14)

T-207 reused the synthetic asset_catalog → service_catalog relation fixture with policy_catalog optional. The configured rule proposed service category `تعویض و سرویس`, while the current user request explicitly asked for `نصب و تعویض`. The actual model input retained all three available domains and the conflicting relation rule.

Execution 2517 passed in manual mode (2026-10-14T14:45:50.077Z–14:45:54.663Z). The Agent returned exactly three tasks with asset|required, service|required, policy|optional. The service task honored the explicit category `category="نصب و تعویض"` and retained `car="پژو 206"` plus `related_product="روغن موتور"`. Asset and policy tasks received no service-only filters; missions remained domain-specific; `optional_domains=["policy_catalog"]`.

Cleanup/read-back matched the fresh T-207 baseline: 72 nodes / 90 edges, inactive/unpublished, TEMP nodes disabled, original code/routes restored, source trim and domain-isolation changes retained, Customer State cap 768, fail-closed Switch outputs and disconnected Response Guard. Final version: `935580b2-799f-4b6b-92eb-6bda8d00cc4e`. No downstream retrieval or customer-facing response generation was exercised.

Next T-208 is planned to verify the same precedence when service_catalog is optional; not yet run.

## Prior task-generation validation — T-206 configured relation mapping after domain-isolation rule (Execution 2516; 2026-10-14)

The isolated Task Generator test reused the known T-179 relation-mapping structure with generic domains `asset_catalog`, `service_catalog`, and `policy_catalog`. The actual model input retained all three domains and the configured asset-to-service relation rule.

Execution 2516 returned valid JSON with exactly three tasks and `optional_domains=["policy_catalog"]`. The service task retained every expected supported target filter: `category="تعویض و سرویس"`, `car="پژو 206"`, and `related_product="روغن موتور"`. Asset/policy tasks did not inherit service-only filters, and their missions stayed within their respective domains. This supports Task Generator relation mapping after the domain-isolation rule for this fixture; it does not validate downstream retrieval or the full response system.

Cleanup/read-back matched the clean T-206 baseline: 72 nodes / 90 edges, inactive/unpublished, TEMP nodes disabled, original code/routes restored, source trim predicate and domain-isolation systemMessage retained, Customer State cap 768, fail-closed Switch, disconnected Response Guard. Final version `986a0185-5a85-413a-a3a4-c2acc2a7f844`.

Next planned T-207 tests explicit current-request category precedence when a configured relation rule proposes a conflicting default. It has not run; keep prompt/model unchanged.

## Prior task-generation validation — T-205 PASS; source_name fallback after generic fixes (Execution 2515; 2026-10-14)

The Task Generator source-presence calculation uses trim() for string source declarations, and the Agent systemMessage includes the generic DOMAIN ISOLATION (STRICT) rule.

T-205 / Execution 2515 tested a non-empty data_sources.service_catalog.source_name with data_sources.source empty and domain_configs.service_catalog.source absent. The actual model input included asset_catalog, service_catalog and policy_catalog. Output was valid JSON with exactly three tasks (asset|required, service|required, policy|optional), `optional_domains=["policy_catalog"]`, and the service request remained out of the asset mission.

The source fallback matrix after the two changes is covered by T-202-R (valid domain_configs.source), T-203 (valid data_sources.source), T-205 (non-empty source_name), and T-204 (all service source declarations empty/absent). T-202 fixed cross-domain mission leakage reproduced in T-201 by adding one generic systemMessage instruction. Each test used a terminal Task Generator output; this validates task projection/generation only, not actual retrieval or final customer-facing response behavior.

Cleanup/read-back PASS after T-205 at version `5eb18be0-efb1-4242-861d-02b2a2c72eaa`: 72 nodes / 90 edges, inactive/unpublished, TEMP nodes disabled/original routes restored, source normalization and domain-isolation rule retained, fail-closed Switch outputs and disconnected Response Guard.

Next planned test T-206 reuses the prior configured relation-rule fixture to verify filter preservation after domain isolation. It has not been run.

## Prior task-generation validation — T-202 through T-204; source normalization and domain isolation (2026-10-14)

The Task Generator now normalizes string source declarations with trim() before treating them as configured. It also has one generic DOMAIN ISOLATION (STRICT) systemMessage rule: a request for an unavailable/unselected domain must not be transferred into another task's mission or filters.

T-201 / Execution 2510 reproduced mission leakage: the actual input excluded service_catalog, but its request was moved into the asset mission. T-202 / Execution 2511 passed after adding the single generic systemMessage rule: the same whitespace-only source case produced only asset|required and policy|optional tasks, and the asset mission contained only asset intent.

Negative and positive source-readiness regressions after both changes:
- T-204 / Execution 2514 PASS: all service source declarations empty/absent; actual model input excluded service_catalog, and output contained only asset|required and policy|optional with no mission leakage.
- T-202-R / Execution 2512 PASS: valid domain_configs.source admitted service_catalog when data_sources fields were empty.
- T-203 / Execution 2513 PASS: valid data_sources.source admitted service_catalog when source_name was empty and domain-config source absent.
All positive regressions returned three valid tasks with roles preserved and optional_domains=["policy_catalog"].

Every test output stopped at Task Generator Agent; no retrieval or customer-facing final response was exercised. Cleanup/read-back PASS at final version `868fcac1-e855-4af9-85d6-565795bdc573`: 72 nodes / 90 edges, inactive/unpublished, both TEMP nodes disabled, original code/routes restored, Customer State cap 768, fail-closed Switch outputs, disconnected Response Guard. Next planned test T-205 rechecks non-empty source_name fallback after these two changes; it has not been run.

## Prior task-generation validation — T-200 source normalization and valid fallback regression (Executions 2508–2509; 2026-10-14)

The source readiness calculation now requires string source declarations to remain non-empty after trim(); non-string truthiness behavior is unchanged. T-200 Execution 2508 confirmed that a whitespace-only data_sources.source_name is excluded from available_domains when source is empty and domain-config source is absent. The model input contained only asset_catalog and policy_catalog. However, Agent output still moved the service request text into the asset task mission (with empty filters); this is a semantic limitation, not a source-gate failure. No Agent systemMessage change has been made yet; T-201 will reproduce the behavior before any prompt change.

T-200-R / Execution 2509 regression passed with data_sources source_name/source empty and a valid domain_configs.service_catalog.source. The actual model input included service_catalog, and valid output contained all three expected tasks and optional_domains=["policy_catalog"].

Cleanup after both runs matched the patched pretest baseline: 72 nodes / 90 edges, inactive/unpublished, TEMP nodes disabled, original code/routes restored, source-normalization expression retained, fail-closed Switch outputs and disconnected Response Guard. Final version 7bf5c57b-d122-4601-b679-7fa6bbd5af1e. No downstream retrieval or final answer generation was exercised.

## Prior task-generation diagnostic — T-199 whitespace-only source_name accepted (Execution 2507; 2026-10-14)

The isolated Task Generator test used data_sources.service_catalog.source_name="   ", data_sources.service_catalog.source="", and no domain-config source, with the remaining readiness markers present. Recorded model input explicitly retained service_catalog in available_domains, and the Agent returned a service task. This confirms the current raw JavaScript truthiness behavior; it does not establish that whitespace-only should be considered a valid source under the intended configuration contract.

No production predicate, Agent systemMessage, model or temperature was changed in T-199. Cleanup matched the T-199 clean baseline: 72 nodes / 90 edges, inactive/unpublished, TEMP nodes disabled and original code/routes restored. Final version 0d840d00-9dd1-4816-9bc3-c4d25805f34e. No retrieval or final answer generation was exercised.

T-200 is planned to normalize whitespace-only source strings to empty in the single source-presence expression, then test rejection and regress the valid configured-source fallback. Keep the change generic and preserve non-empty fallback behavior.

## Prior task-generation validation — T-198 PASS (Execution 2506; 2026-10-14)

The Task Generator source fallback passed the synthetic case where both `data_sources.service_catalog.source_name` and `data_sources.service_catalog.source` were empty strings, while `domain_configs.service_catalog.source="synthetic_service_catalog"` was truthy. The config retained record_id, retrieval, filter_fields, result_fields and task_types. The Agent emitted valid JSON with exactly three tasks (asset|required, service|required, policy|optional), and `optional_domains=["policy_catalog"]`.

Execution 2506 succeeded from 2026-10-14T12:02:13.165Z to 2026-10-14T12:02:16.093Z. Task Generator output was terminal; no downstream retrieval or customer-facing response generation ran. This validates the tested source-fallback case only, not the Answer System end-to-end.

Cleanup matched the fresh pretest snapshot: 72 nodes / 90 edges, inactive/unpublished, both TEMP nodes disabled, original code/routes restored; Customer State cap 768, fail-closed Switch outputs, Response Guard disconnected. Final version: `6798dd2b-6d68-494f-bbd1-a70cc7c797c8`. Snapshots are listed in `NEXT_ACTION.md`.

Next diagnostic T-199 is a characterization of whitespace-only source values, not a planned production change. The question is whether whitespace-only should count as a configured source; do not change the readiness predicate without an explicit evidence-based contract decision.


## Prior task-generation validation — T-197 PASS (Execution 2505; 2026-10-14)

The existing Task Generator source-readiness predicate passed the synthetic case where `data_sources.service_catalog.source_name=""` but `data_sources.service_catalog.source="synthetic_service_catalog"` was valid; `domain_configs.service_catalog.source` was absent. The service domain had full readiness metadata. The Agent returned valid JSON with exactly three tasks (asset|required, service|required, policy|optional) and `optional_domains=["policy_catalog"]`.

Execution 2505 (2026-10-14T11:53:05.315Z–11:53:10.356Z) succeeded. Only the temporary test trigger/input, Groq Chat Model2 and Task Generator Agent ran; Task Generator was terminal. This confirms the tested source-fallback case only, not actual retrieval or customer-facing response behavior.

Cleanup was verified from a fresh live read against the complete T-197 pretest snapshot: 72 nodes / 90 edges, inactive/unpublished, both TEMP nodes disabled, original input code/routes restored, Customer State cap 768, Switch outputs 3/5 fail-closed and Response Guard disconnected. Final version: `a75fb022-d8e6-4257-ba96-558bdb6ad387`. Snapshots and output evidence are listed in `NEXT_ACTION.md`.

Next planned retrieval-readiness test T-198 checks empty `data_sources.source_name/source` with a truthy `domain_configs.service_catalog.source` fallback. It has not been run. No Answer System prompt/model/architecture was changed for T-197.


## Prior task-generation validation — T-196 PASS (Execution 2504; 2026-10-14)

The existing Task Generator readiness check passed the synthetic `result_fields`-only case: service_catalog had `data_sources.source_name="synthetic_service_catalog"` and configured result_fields/filter_fields/task_types, but no domain-config source, record_id, or retrieval. The Agent returned valid JSON with exactly three tasks (asset|required, service|required, policy|optional) and `optional_domains=["policy_catalog"]`. Only the test input, Task Generator Agent and Groq Chat Model2 executed; the Agent output was terminal. No downstream lookup or customer-facing response generation ran. This verifies one readiness-predicate case, not the whole Answer System.

Cleanup has been verified against the T-196 full pretest snapshot: 72 nodes / 90 edges, inactive/unpublished, both TEMP nodes disabled, original code/routes restored; Customer State cap 768, fail-closed Switch routes and disconnected Response Guard preserved. Snapshot: `backups/bale_crm_2_t196_execution2504_result_fields_only_postcleanup_2026-10-14.json`. No answer-system prompts, model settings or architecture were changed.

At the time of this checkpoint, T-197 was next. It subsequently passed as Execution 2505 (empty source_name plus valid data_sources.source fallback), with cleanup verified; see the latest checkpoint above. Keep retrieval task-generation tests distinct from Answer System validation: T-197 did not exercise downstream retrieval or final responses.


## Prior validation checkpoint — T-195 retry / Execution 2492 (2026-10-14)

The retrieval task-generation readiness check now has a successful end-to-end Agent output for the synthetic retrieval-only fixture. Execution 2492 returned valid JSON with exactly three tasks (asset_catalog|required, service_catalog|required, policy_catalog|optional) and `optional_domains=["policy_catalog"]`. This is a test of the existing Task Generator projection/readiness behavior, not evidence that actual lookup or customer-facing response generation ran. Only TEMP Caller Test Input, Task Generator Agent and Groq Chat Model2 executed; the Agent output was terminal. No real customer data or downstream integration was used. Execution 2489 remains a prior TLS-blocked attempt; retry 2492 is the successful result.

Cleanup verified from live n8n: 72 nodes / 90 connections, inactive/unpublished, both TEMP nodes disabled, original TEMP code/routes restored. All connections match the clean baseline; functional node parameters match after normalizing n8n defaults. The user manually adjusted three canvas positions; those layout-only changes are retained. No answer-system prompt, model or architecture change was made for this test. Full live snapshot: `backups/bale_crm_2_t195_execution2492_postcleanup_2026-10-14.json`.

The next retrieval-readiness test is T-196 (result_fields-only readiness marker), tracked in `NEXT_ACTION.md`. Do not claim the Answer System is fully validated from these task-generation tests; continue keeping retrieval status, model status and downstream answer validation distinct.

## هدف و وضعیت
این سند طراحی و وضعیت زندهٔ سیستم پاسخ‌گوی چندعامله در Draft workflow را ثبت می‌کند. شش نقش Agent و نودهای کمکی در n8n پیاده‌سازی شده‌اند و پس از تنظیم Credentialهای Groq چند آزمون مصنوعیِ کنترل‌شده تا Response Guard اجرا شده است. این آزمون‌ها فقط سناریوهای مشخص را پوشش می‌دهند؛ سیستم هنوز کامل ارزیابی نشده و کافی‌بودن معماری شش‌عامله اثبات نشده است. Workflow همچنان inactive و unpublished است. شواهد تازه در بخش 8.1 آمده‌اند.

منابع پایه:
- `RETRIEVAL_OUTPUT_CONTRACT.md` — قرارداد ورودی استاندارد `Knowledge Builder` با نسخهٔ `retrieval-aggregation/1.0.0`.
- `RETRIEVAL_BASELINE.md` — معیارهای داده، retrieval، generic بودن و بهینه‌سازی context.
- `CURRENT_STATE.md` و شواهد T-082 تا T-084 — تجمیع چنددامنه‌ای، نتیجهٔ خالی و خطای کنترل‌شده.

## 1. تعریف موفقیت نسخهٔ پایه
پاسخ‌گو زمانی نسخهٔ پایهٔ قابل اتکا دارد که برای یک پیام مشتری:
1. **همهٔ بخش‌های صریح سؤال** را شناسایی و به آن‌ها پاسخ دهد، یا بخش پاسخ‌نداده را شفاف اعلام کند.
2. فقط از شواهد مجاز استفاده کند: دادهٔ بازیابی‌شده، اطلاعات جاری کسب‌وکار و context مرتبط مشتری. هیچ محصول، قیمت، ویژگی، موجودی، تاریخ، توانایی کسب‌وکار یا اتفاقی را اختراع نکند.
3. وضعیت واقعی بازیابی را درست تفسیر کند: دادهٔ معتبر، نتیجهٔ خالی، خطا، نتیجهٔ ناقص و دامنهٔ درخواست‌نشده از هم جدا بمانند.
4. در پیام چندبخشی، اطلاعات درست از هر دامنه را با هم ترکیب کند، بدون اینکه دادهٔ یک دامنه را به دامنهٔ دیگر نسبت دهد.
5. در پرسش مبهم یا ارجاع کوتاه، از context مفید برای رفع ابهام استفاده کند؛ اگر مرجع هنوز چندمعناست، یک سؤال روشن‌کنندهٔ محدود بپرسد.
6. زبان پیام مشتری و تنظیمات پاسخ کسب‌وکار را رعایت کند و جواب نهایی طبیعی، روشن و متناسب با سؤال باشد.
7. برای هر ادعای مهم، امکان ردگیری به دامنه و رکورد/فیلد مبدأ داخل diagnostics وجود داشته باشد؛ این اطلاعات داخلی لزوماً به مشتری نمایش داده نشود.
8. ورودی هر عامل متناسب با مسئولیتش باشد: کمترین دادهٔ کافی، نه کل workflow item؛ اما context مؤثر بر دقت پاسخ حذف نشود.
9. پس از آزمون‌ها در draft قابل بازگشت بماند؛ تا تصمیم جداگانهٔ کاربر، انتشار یا ارسال واقعی پیام انجام نشود.

## 2. مرز فنی و دامنه
### استفاده از زیرساخت موجود
- ورودی یگانهٔ پاسخ‌گو خروجی `Knowledge Builder` است؛ شاخه‌های محصول/خدمت/CRM نباید مستقلاً دوباره خوانده یا در پاسخ‌گو دوباره تجمیع شوند.
- رکوردهای واقعی فقط از `knowledge.<domain>[]` خوانده شوند. `retrieval.domains.<domain>` برای وضعیت، پوشش، شمارنده و خطا است، نه محل دومِ کپی رکوردها.
- قرارداد `retrieval-aggregation/1.0.0` حفظ شود؛ تغییر آن فقط در صورت نیاز مستند و آزموده مجاز است.
- خطاهای مدل (از جمله TPM/rate limit) از نتیجهٔ خالی و خطای بازیابی تفکیک شوند.
- محدودیت‌های ذاتی جست‌وجوی معنایی Qdrant در همین نسخه پذیرفته می‌شوند؛ فیلترهای دقیق موجود حفظ می‌شوند و بهبودهای query ساختاریافته/مرتب‌سازی می‌توانند بعداً با SQL پوشش داده شوند. در این فاز Qdrant تعویض نمی‌شود.
- `technical_specs` خارج از محدودهٔ فعال است و نباید اجرای این فاز را متوقف کند.
- آزمایش کامل CRM Lookup بر اساس تاریخچهٔ واقعی مشتریان تا آماده‌شدن دادهٔ CRM واقعی به تعویق می‌افتد. داده‌های نمونه فقط برای کنترل اتصال/ساختارند و به‌تنهایی اعتبار تجاری CRM را اثبات نمی‌کنند.

### خارج از محدودهٔ نسخهٔ پایه
- انتشار workflow یا ارسال پیام واقعی در Bale.
- وعدهٔ رزرو، خرید، پرداخت، زمان‌بندی یا اقدام بیرونی که capability اجراییِ تأییدشده ندارد.
- رفع همهٔ محدودیت‌های معنایی Qdrant یا ساخت/تعویض دیتابیس SQL در این مرحله.
- نتیجه‌گیری قطعی از تاریخچهٔ قدیمی CRM وقتی شناسه یا مشخصهٔ لازم ثبت نشده است.

## 3. معماری پیشنهادی — کمینه، چندعامله و مشروط
هدف، زیاد کردن تعداد Agentها نیست؛ هر عامل باید مسئولیت جدا و ورودی محدود داشته باشد و فقط وقتی مفید است اجرا شود.

1. **Answer Context Builder — نود قطعی، بدون LLM**
   - خروجی استاندارد retrieval را اعتبارسنجی و برای پاسخ فشرده می‌کند.
   - پیام اصلی، taskهای درخواست‌شده، تنظیمات لازم کسب‌وکار، وضعیت هر دامنه و فقط رکوردهای موردنیاز را نگه می‌دارد.
   - diagnostics و داده‌های غیرمرتبط را از prompt مدل‌ها خارج می‌کند، اما آن‌ها را از مسیر ثبت/عیب‌یابی پروژه حذف نمی‌کند.
   - وضعیت `success/empty/error/missing_result/partial/not_requested` را بدون تفسیر زبانی حفظ می‌کند.

2. **Domain Answer Agent — نمونه‌ای از یک الگوی مشترک برای هر دامنهٔ درخواستی**
   - فقط برای دامنه‌هایی اجرا می‌شود که task مربوط دارند؛ از اجرای Agent محصول یا خدمت وقتی لازم نیست خودداری می‌شود.
   - یک prompt پایهٔ عمومی دارد؛ نام دامنه، فیلدهای مجاز، شواهد و نحوهٔ نمایش داده از task و Business Config می‌آید، نه از مقادیر ثابت مثل خودرو یا برند.
   - داده‌های قابل بیان و بخش‌هایی را که قابل پاسخ نیستند در یک خروجی ساختاریافته می‌دهد؛ پاسخ مشتری را بر اساس شواهد می‌نویسد، نه حافظهٔ مدل.
   - اگر دامنه نتیجهٔ خالی یا خطا دارد، نباید برایش داده بسازد.

3. **Response Composer — ترکیب پاسخ**
   - در پیام تک‌دامنه‌ای ساده، می‌توان مسیر کوتاه را استفاده کرد تا یک فراخوانی اضافی تحمیل نشود.
   - در پیام چنددامنه‌ای/چندبخشی یا وقتی نتیجهٔ partial است، قطعات دامنه‌ای را در یک پاسخ منسجم و به ترتیب نیاز مشتری ترکیب می‌کند.
   - ورودی‌اش پیام اصلی، طرح/قطعات پاسخ، خلاصهٔ وضعیت بازیابی و تنظیمات پاسخ کسب‌وکار است؛ نه کل رکوردهای خام Qdrant/Sheet و نه تمام Customer Context.

4. **Response Guard — اعتبارسنجی پیش از تحویل**
   - بررسی‌های قطعی با Code/IF تا حد ممکن انجام شود: وجود متن، وضعیت taskهای لازم، منع ارسال در حالت خطا، و سازگاری وضعیت پاسخ با وضعیت retrieval.
   - بازبینی LLM فقط به‌صورت مشروط برای پاسخ‌های چنددامنه‌ای، مبهم یا دارای وضعیت partial/error در نظر گرفته شود؛ نه در تمام درخواست‌ها.
   - هر ادعای مهم باید در evidence ledger داخلی به رکورد/فیلد یا تنظیمات کسب‌وکار متصل باشد. اگر پشتوانه ندارد، حذف یا به‌صورت عدم‌قطعیت بیان شود.
   - پاسخ مشتری از diagnostics و JSON داخلی جدا بماند.

**اصل اجرا:** از Planner فعلی برای تشخیص taskهای موردنیاز استفاده شود؛ یک Planner مشابه و هم‌پوشان فقط برای تکرار همان تصمیم اضافه نشود. تصمیم‌های deterministic باید در Code/Config بمانند، نه اینکه بی‌دلیل به LLM واگذار شوند.

## 4. رفتار الزامی بر اساس وضعیت بازیابی
| وضعیت | رفتار پاسخ‌گو |
|---|---|
| `success` با رکورد | فقط فیلدهای موجود و مرتبط را بیان کند؛ اگر کاربر چند چیز خواسته، تمام موارد قابل پاسخ پوشش داده شوند. |
| `empty` | بگوید در دادهٔ فعلی مورد منطبق پیدا نشد. نتیجهٔ خالی را معادل «کالا وجود ندارد/ناموجود است» فرض نکند، مگر فیلد availability/inventory صریحاً این را نشان دهد. |
| `error` | وانمود نکند جست‌وجو انجام یا نتیجه‌ای تأیید شده است. اگر دامنهٔ دیگر موفق است، قسمت معتبر را پاسخ دهد و محدودیت قسمت ناموفق را کوتاه بگوید. |
| `missing_result` یا خروجی بدشکل | مانند نتیجهٔ معتبر خالی رفتار نکند؛ در diagnostics ثبت و از ادعای تأییدنشده خودداری کند. |
| `partial` | بخش‌های پشتیبانی‌شده را پاسخ دهد، اما شکاف را شفاف نگه دارد؛ نتیجهٔ کامل جا نزند. |
| `not_requested` | آن دامنه را بی‌دلیل وارد پاسخ نکند. |
| دادهٔ متناقض یا ارجاع تاریخی مبهم | تناقض/ابهام را حفظ کند؛ یک مورد را خودکار قطعی انتخاب نکند. |
| پیام اجتماعی/سلام ساده | با پاسخ کوتاه و مناسب جواب دهد؛ retrieval غیرضروری اجرا نشود. |

## 5. قواعد محتوای پاسخ
- به زبان پیام فعلی مشتری پاسخ دهد و از `business.response` برای لحن، خوشامد و emoji پیروی کند؛ تنظیمات کسب‌وکار بر رفتار عمومی prompt مقدم است.
- پرسش چندبخشی را بخش‌بندی درونی کند و هر زیرسؤال را پاسخ دهد یا وضعیت پاسخ‌ناپذیر آن را روشن کند.
- قیمت، موجودی، زمان، مشخصات، برند، خودرو، تاریخ و واحدها فقط از داده یا تنظیمات صریح خوانده شوند. اگر `price_currency_unit` تنظیم شده باشد همان واحد معتبر است؛ اگر خالی باشد، واحد پول را حدس نزند. در pilot فعلی فقط برای business_id `A001` موقتاً تومان تعریف شده است.
- عبارت «ارزان‌ترین/بهترین/همهٔ موارد» را فقط وقتی قطعی بیان کند که عملیات و coverage موجود واقعاً آن ادعا را پشتیبانی کند. رتبهٔ معنایی Qdrant معادل مرتب‌سازی دقیق قیمت یا اثبات کیفیت نیست.
- رزرو/سفارش/پرداخت/ارسال/زمان‌بندی انجام‌شده را ادعا نکند مگر ابزار و پاسخ اجرایی صریح آن را تأیید کرده باشد.
- از تکرار بی‌دلیل سؤال یا پرسیدن اطلاعاتی که در context معتبر موجود است پرهیز کند.
- اگر باید clarification بگیرد، یک سؤال کوچک و مشخص بپرسد؛ نبود جزئیات اختیاری نباید خودکار کل درخواست را متوقف کند.
- متن نهایی نباید شامل نام Agentها، promptها، ابزار داخلی، stack trace، یا JSON diagnostics باشد.

## 6. قرارداد پیشنهادی خروجی داخلی پاسخ‌گو
خروجی داخلی باید ساختاریافته و versioned باشد؛ فقط فیلد `answer` بعداً به کانال ارسال منتقل شود:
```json
{
  "contract_version": "answer-system/0.1.0",
  "answer": "",
  "answer_status": "complete",
  "covered_requests": [],
  "unresolved_requests": [],
  "evidence": [
    {
      "domain": "",
      "record_ids": [],
      "fields": []
    }
  ],
  "clarification_required": false,
  "diagnostics": []
}
```
مقادیر مجاز اولیهٔ `answer_status`: `complete`, `partial`, `clarification_required`, `unable_to_verify`, `casual`. واژگان نهایی قبل از implementation تثبیت شوند. Evidence و diagnostics داخلی‌اند و در متن مشتری نمایش داده نمی‌شوند.

## 7. اصل بهینه‌سازی ورودی و توکن
کم‌کردن ورودی به معنی حذف هر context مفید نیست. معیار، «کمترین context کافی برای مسئولیت همین نود» است.

| نقش | ورودی لازم | ورودی مشروط | نباید به‌طور پیش‌فرض بگیرد |
|---|---|---|---|
| Request Validator | پیام فعلی، capabilityهای واقعی کسب‌وکار | چند نوبت اخیر فقط برای follow-up/ضمیر مبهم | تمام Customer State و همهٔ محصولات/خدمات |
| Planner | پیام فعلی، domainهای متصل | خلاصهٔ مرتبط تاریخچه در درخواست ارجاعی | کل تاریخچه و کل Business Config |
| Task Generator | taskهای Planner، config و field mapping دامنه‌های منتخب | fact/history مرتبط با خود درخواست؛ relation rules فقط برای دامنه‌های درگیر | کل config و کل پروفایل مشتری |
| Domain Query Builder | task تأییدشده، query/filter مجاز و config مرتبط | پیام/context کوتاه در صورت follow-up | تمام تاریخچه، همهٔ دامنه‌ها و taskهای نامرتبط |
| CRM Dependency/Resolution | taskهایی که به تاریخچه وابسته‌اند، history fields مرتبط | recent turns وقتی برای resolve کردن مرجع لازم‌اند | کل دادهٔ CRM برای همهٔ درخواست‌ها |
| Domain Answer Agent | متن سؤال، task/دامنهٔ خودش، status آن دامنه و رکوردهای مربوط | preference/contextی که مستقیماً بر پاسخ اثر دارد | رکوردهای دامنه‌های دیگر، raw diagnostics طولانی و کل customer context |
| Response Composer | سؤال اصلی، قطعات پاسخ، status/coverage، تنظیمات پاسخ | خلاصهٔ مشتری فقط اگر personalization لازم باشد | payload خام همهٔ شاخه‌ها یا متن کامل تاریخچه |
| Response Guard | پاسخ پیشنهادی، evidence ledger کوچک، status و flagهای validation | شواهد محدود همان ادعاهای پرریسک | تمام داده‌های خام workflow |

روش سنجش:
1. قبل/بعد هر projection در یک سناریوی ثابت اندازه‌گیری شود.
2. اگر provider شمار توکن واقعی را می‌دهد، همان ثبت شود؛ در غیر این صورت شمار نویسه فقط `character-count proxy` نامیده شود.
3. کاهش حجم به‌تنهایی PASS نیست؛ کیفیت پاسخ، پوشش سؤال و حفظ follow-up/context نیز باید ثابت بماند.
4. خطای TPM/rate limit یک محدودیت سرویس مدل است و از نقص prompt/retrieval جدا ثبت می‌شود؛ projection بهتر ریسک را کم می‌کند ولی حذف کامل rate limit را تضمین نمی‌کند.
5. دادهٔ مفیدی که تصمیم یا کیفیت پاسخ را عوض می‌کند حذف نشود؛ برای follow-upهای کوتاه مثل «قیمتش؟» تاریخچهٔ مرتبط باید به نود مربوط برسد.

## 7.1 شواهد بهینه‌سازی context که از قبل داریم
این موارد از فاز retrieval ثبت شده‌اند و نباید دوباره از صفر ممیزی شوند:
- Task Generator: ورودی‌های انتخاب‌شده برای سناریوی ثابت از 2591 به 2286 نویسه رسید؛ systemMessage فشرده 2376 نویسه بود؛ proxy مجموع از 5403 به 4662 نویسه کاهش یافت (−13.7%). این تعداد نویسه است، نه توکن دقیق.
- Product Query Builder: systemMessage از 2233 به 1445 نویسه کاهش یافت (−35.3%)؛ Execution 2212 برای follow-up «قیمتش؟» query مرتبط با محصول قبلی ساخت و Product_ID=1004 را رتبهٔ اول آورد. این یک نمونهٔ مثبت است، نه تضمین تمام follow-upها.
- تصمیم طراحی حاصل: همان اطلاعات مرتبطی که کیفیت نتیجه را بالا برد (مثل recent turns برای «قیمتش؟» و قواعد relation برای taskهای چنددامنه‌ای) باید شرطی و به نود درست برسد؛ حذف context فقط به‌خاطر بلند بودنش ممنوع است.
- در فاز پاسخ‌گو، فقط نودهای تازه یا نودهایی که واقعاً تغییر می‌کنند اندازه‌گیری شوند. شمار توکن واقعی اگر provider ارائه کرد ثبت شود؛ در غیر این صورت character-count proxy صریحاً به‌عنوان proxy گزارش شود.

## 8. ماتریس آزمون پذیرش پاسخ‌گو v0.1
نسخهٔ پایه تا عبور از این سناریوها آمادهٔ توسعهٔ بعدی محسوب نشود:
1. یک درخواست سادهٔ محصول با یک یا چند رکورد معتبر.
2. یک درخواست سادهٔ خدمت با فیلدهای موردنیاز.
3. درخواست چنددامنه‌ای محصول+خدمت؛ همهٔ زیرسؤال‌ها پوشش داده شوند.
4. درخواست محصول/خدمت با فیلتر دقیق و هیچ نتیجهٔ منطبق؛ پاسخ باید empty را درست توضیح دهد.
5. lookup error؛ پاسخ نباید نتیجهٔ ساختگی یا «ناموجود» بسازد.
6. یک دامنه success و دامنهٔ دیگر error/empty؛ قسمت معتبر حفظ و بخش ناموفق روشن شود.
7. درخواست follow-up کوتاه مانند «قیمتش؟» با context قبلی مشخص؛ مرجع به‌درستی وصل شود.
8. follow-up واقعاً مبهم با چند مرجع ممکن؛ clarification به‌جای حدس.
9. پیام غیرتجاری/سلام؛ پاسخ طبیعی بدون retrieval اضافه.
10. کنترل واحد پول، موجودی، زمان‌بندی، رزرو و قابلیت‌هایی که منبع تأیید نکرده است.
11. یک پاسخ طولانی یا چندبخشی: همهٔ درخواست‌های صریح پوشش داده شوند و تکرار کم باشد.
12. ورودی‌های مختلف با زبان و ساختار متفاوت، بدون hard-code دامنه/مقادیر کسب‌وکار در prompt.
13. کاهش context در حداقل یک سناریوی ثابت: کیفیت نباید بدتر شود و میزان صرفه‌جویی با معیار صحیح ثبت شود.

**CRM واقعی:** سناریوهای وابسته به سابقهٔ واقعی خرید/خدمت تا زمانی که دادهٔ CRM واقعی آماده شود `DEFERRED` می‌مانند؛ با شیت نمونه نباید ادعای اعتبار نهایی تاریخچه کرد.

هر تست باید ورودی، خروجی مورد انتظار، خروجی واقعی، Test ID، Execution ID و PASS/PARTIAL/FAIL/BLOCKED داشته باشد. خطاهای مدل، خطای داده و خطای پاسخ در سه دسته جدا ثبت شوند.


## 8.1 Runtime evidence update — 2026-10-12

- T-115 / 2390 showed that empty retrieval was phrased too strongly as unavailable and generated an unnecessary brand question.
- T-116 / 2394 passed after adding CRM/Strategy empty-result rules and deterministic Guard canonicalization. On a product-only `status=empty`, `result_count=0` request, CRM `ask_now=null`; Strategy retained unresolved `product_availability` and chose `unable_to_verify`; Writer produced a truthful no-match disclosure; Guard canonicalized exactly one sentence, removed current questions and duplicate caveats, left covered_requests empty, preserved unresolved product_availability, and marked review_required.
- Final T-116 response: “در نتایج فعلی کالایی با این مشخصات پیدا نشد؛ این نتیجه به‌تنهایی به معنی ناموجود بودن کالا در انبار نیست.” This wording explicitly does not prove out-of-stock.
- Post-T-120 cleanup LIVE-VERIFIED (2026-10-12T12:38:19.203Z): workflow `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `e7afdbca-bc88-4e7d-b1c3-6a65c577ba10`, 71 nodes, inactive/unpublished, TEMP callers disabled/restored, Response Guard disconnected. T-119 and T-120 canonicalization fixes remain live. No live Sheets/CRM/Qdrant retrieval or writes, no sender path, no messages/publication/activation.
- T-118 / Execution 2397 — PASS: required product retrieval `missing_result`, zero candidates; final answer disclosed inability to verify inventory, avoided no-match/out-of-stock claims, asked no irrelevant brand question, `covered_requests=[]`, unresolved `product_availability`, Guard `review_required`. Snapshot paths: `backups/bale_crm_2_t118_preflight_2026-10-12.json`, `backups/bale_crm_2_t118_execution2397_precleanup_2026-10-12.json`.
- T-117 / Execution 2395 — diagnostic FAIL: the reply said lookup error but was marked covered, unresolved was empty, and Guard passed. **Execution 2396 — PASS after a targeted Response Guard patch:** required product `status=error`, zero candidates; reply disclosed failure and did not imply empty/no-match or out-of-stock; no optional brand question; final `answer_status=unable_to_verify`, `covered_requests=[]`, unresolved `product_availability`, Guard `review_required`.
- T-119 / Execution 2398 was a diagnostic FAIL because the unresolved key was `availability`. Execution 2399 passed 7/7 after a targeted single-node Response Guard correction: a required product `partial` result with a matching row and missing/null Inventory now preserves canonical unresolved `product_availability`, keeps `covered_requests=[]`, `answer_status=unable_to_verify`, and `guard.status=review_required`. The final reply disclosed uncertainty without asserting in-stock or out-of-stock. Snapshot paths are documented in CURRENT_STATE.md and TEST_INDEX.md.
- T-120 / Execution 2400 was a diagnostic FAIL because the answer used unresolved keys `price_inquiry` and `price`, with `answer_status=partial`, despite no invented amount. **T-120 / Execution 2401 — PASS (8/8):** after a targeted Guard fix, required product-only `partial` retrieval with a matching record and missing/non-numeric Price yields canonical unresolved `product_price`, `covered_requests=[]`, `answer_status=unable_to_verify` when no requested fact is covered, and Guard `review_required`. The final reply disclosed missing price with no invented amount/currency.
- T-120 snapshots are listed in CURRENT_STATE.md and TEST_INDEX.md, including preflight, baseline Execution 2400, post-patch/pretest, Execution 2401 pre-cleanup and post-cleanup snapshots.
- T-121 / Execution 2402 — PASS WITH LIMITATIONS: required product retrieval `partial`, matching product Price=89000 and Inventory=4, no currency-unit metadata. Guard preserved the numeric value, introduced no currency, disclosed the missing unit, set unresolved `price_currency_unit`, `answer_status=partial`, and `review_required` without asking a question. The default partial-retrieval caveat was too broad because it also called the known numeric price unconfirmed; this needs a dedicated field-level caveat test/fix.
- T-122 reproduced a deterministic Guard bug: malformed `escapeRx` replacement prevented decimal `89.5` from matching the normalization regex, whereas integer `89000` matched. One-line fix in `Response Guard` uses standard regex metacharacter escaping.
- T-122 / Execution 2403 — PASS: synthetic Price=89.5, configured business unit=Toman, complete retrieval. Final answer preserved `89.5 تومان`; Guard passed and recorded `configured_currency_applied_to_source_prices`. The integrated answer path reached Response Guard; test used no live retrieval or customer data.
- T-121/T-122 snapshots are listed in CURRENT_STATE.md and TEST_INDEX.md. Final post-T-122 cleanup is live-verified: workflow `cba40171-a19c-4771-b8ac-67754ed96800`, inactive/unpublished, TEMP callers disabled/restored, Response Guard disconnected.
- **Coverage warning:** this evidence does not establish generic completeness or prove the six-agent architecture sufficient. Localized numeric formatting, multi-intent/multi-domain combinations, partial-field caveat precision, ambiguous references, no-match/error/truncation, model failure/invalid JSON, and customer-memory behavior remain separate acceptance dimensions. Do not declare complete until those are tested; classify any reproduced gap as prompt/node, data contract, orchestration, or demonstrated architectural limitation.
- T-123 / Execution 2404 — PASS for the tested localized grouped-decimal case. Synthetic Price=1234.5, configured unit تومان; final ۱٬۲۳۴٫۵ تومان, complete, unresolved empty, Guard passed. A separate 10-case static matrix passed 10/10 across Western/Persian/Arabic-Indic digits, grouping separators, U+066B, and multiple fractional digits. This is bounded coverage, not exhaustive number-format validation.
- T-123 snapshots are documented in CURRENT_STATE.md and TEST_INDEX.md. Cleanup is live-verified at version 32d59495-391b-4b4c-8450-03760f6195ef, inactive/unpublished; TEMP nodes disabled/restored, Response Guard disconnected.
- T-124 / Execution 2405 — PASS: partial-results disclosure now states that catalogue options/details may not be fully covered, instead of calling a present numeric Price/Inventory unconfirmed. Currency remains separately unresolved when the unit is not supplied. Snapshot paths are in CURRENT_STATE.md.
- T-125 / Execution 2406 — FAIL: on a mixed product+service request with product success and service partial, CRM Question Prioritizer asked for page count although the returned service record provided Price and Duration. Strategy marked service_price_and_duration unresolved even though Writer listed those values.
- T-126 / Execution 2407 — PASS control: same message/records with service retrieval metadata success/full removed that ask; both domains covered and Guard passed. This isolates the question to partial retrieval behavior.
- T-127 / Execution 2408 — PASS after one prompt-only change to CRM Question Prioritizer. Added a generic rule for source-backed service Price/Duration/Availability under partial retrieval and prohibited inferring page-count dependence without a source-backed policy or explicit request for a tailored estimate. The same partial scenario now has ask_now=null, both request parts covered, unresolved empty, incomplete service coverage disclosed, Guard review_required.
- T-127 cleanup is live-verified at version fdb46765-95e9-40b6-9b12-728d868d1975; TEMP nodes disabled/restored, Response Guard disconnected, inactive/unpublished. No live business data was accessed or changed.
- T-128/T-129 verified multi-product price attribution and suppression of duplicate generic `product_price`; the analogous inventory fix was covered in T-130 / Execution 2412. T-131 / 2413 passed one exact-versus-similar variant case. T-130-SP / Execution 2414 re-tested the stored T-120 single-product Price=null envelope: Guard correctly restored `unable_to_verify`, empty coverage and one standard `product_price` unresolved, even though Writer marked it complete. T-132 separately established a validator-branch graph disconnection (orchestration concern); it is not evidence on its own for or against six-agent sufficiency. Next probe: T-133 conflicting source values for one product/attribute.



## 8.2 Historical runtime evidence — T-142 and initial T-143 attempt (2026-10-12)

- **T-142 / Execution 2425 — PASS WITH LIMITATIONS for Guard disclosure; FAIL for upstream answer contract.** The synthetic fixture declared six matching product IDs and supplied five rows with Price=89000; retrieval status was partial/truncated with one omitted candidate. Product Evidence preserved counts but emitted no `limitations` or `reason_codes`; CRM asked an unrelated brand question and Strategy/Writer treated the price request as complete. Guard disclosed incomplete results and returned `review_required`. No fact or price was invented for the omitted record.
- **Initial T-143 attempt — BLOCKED before execution start.** A prompt-only rule was added to Product Evidence Analyst for explicit incomplete-coverage limitations and `incomplete_coverage`. The tool returned no execution ID on 2026-10-12; its outcome is superseded by the exact-fixture retry documented in Section 8.3.
- **Historical interpretation:** T-142 demonstrated the upstream output-contract gap; the successful T-143 target-node result is recorded in Section 8.3. Neither test establishes that the six-agent architecture is sufficient or insufficient.



## 8.3 T-143 retry runtime evidence — Execution 2426/2427 (2026-10-13)

- **Execution 2426 — BLOCKED before Product Evidence.** `Customer State & Style Analyst` failed when the Groq HTTPS request socket disconnected before secure TLS was established. No conclusion about the T-143 prompt was drawn from that failed run.
- **Execution 2427 — Product Evidence targeted PASS.** With the exact T-142 synthetic fixture and no prompt changes, the node preserved `retrieval_status=partial`, `coverage.result_count=6`, `coverage.included_count=5`, `coverage.truncated=true`, and emitted the explicit limitation “5 of 6 matching records were supplied; 1 record omitted” with `reason_codes=["incomplete_coverage"]`. No fact or price was inferred for the omitted record.
- **End-to-end answer contract FAIL.** CRM Question Prioritizer still asked an unrelated brand question; Response Strategy marked the response `complete` despite the incomplete-coverage limitation. Writer and Guard disclosed incomplete results, but kept price covered and unresolved requests empty; Guard ended `review_required`. Product Evidence and CRM are parallel branches from Build Answer Context, while Strategy receives merged analyses; these outputs identify distinct branch/strategy contract defects, not proof of a six-agent architectural limit.
- **Cleanup verified:** workflow `bale_crm 2` remains inactive/unpublished, 71 nodes, zero triggers; TEMP nodes disabled, original input code/route restored, Response Guard disconnected; CRM T-137/T-140 and Product Evidence T-139/T-143 rules persist.
- Snapshot chain: `backups/bale_crm_2_t143_retry2_preflight_2026-10-13.json`, `backups/bale_crm_2_t143_execution2426_agent_error_precleanup_2026-10-13.json`, `backups/bale_crm_2_t143_execution2427_result_precleanup_2026-10-13.json`, `backups/bale_crm_2_t143_execution2427_postcleanup_2026-10-13.json`.
- Next tests must isolate CRM’s unnecessary brand question and Strategy’s incomplete-coverage decision separately, without changing Product Evidence in either test.




## 8.4 T-144 runtime evidence — CRM question suppression under partial coverage (2026-10-13)

- **Execution 2428 — PASS for the isolated CRM hypothesis.** Changed only `CRM Question Prioritizer.options.systemMessage`, adding a generic rule that system-side partial/truncated retrieval must not be compensated for by an unrelated customer preference question. The exact T-142 fixture was replayed without changes to CRM input Expression, Product Evidence, Strategy, Writer, Guard, or graph outside the temporary test route.
- CRM returned `ask_now=null`, `resolved_questions=[]`; the unrelated brand question present in Execution 2427 was suppressed.
- Product Evidence regression control remained correct: `retrieval_status=partial`, result_count=6, included_count=5, truncated=true; explicit one-omitted limitation and `reason_codes=["incomplete_coverage"]`; no omitted-record fact invented.
- **Known separate issue:** Response Strategy and Writer still marked the answer complete with price covered, despite the incomplete-coverage evidence. Response Guard normalized final `answer_status=partial`, appended the incomplete-results notice and returned `review_required`. T-145 will isolate Strategy's handling of `incomplete_coverage`; don't change Product Evidence or CRM during that test.
- Cleanup/read-back: workflow `5JoiNHqrA5YFLnYS`, version `f3fc19b2-c11d-4923-b4f2-294613e1b24d`, inactive/unpublished, 71 nodes, zero triggers; TEMP disabled/restored, Response Guard disconnected. No real external I/O or messages.
- Snapshots: `backups/bale_crm_2_t144_crm_partial_coverage_prepatch_2026-10-13.json`, `backups/bale_crm_2_t144_crm_partial_coverage_postpatch_pretest_2026-10-13.json`, `backups/bale_crm_2_t144_crm_partial_coverage_execution2428_precleanup_2026-10-13.json`, `backups/bale_crm_2_t144_crm_partial_coverage_execution2428_postcleanup_2026-10-13.json`.



## 9. مسیر پیاده‌سازی و اعتبارسنجی — به‌روزشده پس از T-127
1. پیش از هر تغییر، نسخهٔ زنده و safety metadata را بخوان؛ snapshot هدفمند ذخیره کن؛ فقط یک فرضیه و یک تغییر در هر تست.
2. T-137: patch only CRM Question Prioritizer's systemMessage with a strict final override for direct factual queries whose matching candidate values agree; replay exact T-136 envelope. Do not change Product Evidence/Strategy/Writer/Guard in this test.
3. سپس ماتریس generic را برای product-only, service-only, mixed-domain, multi-intent, multi-product, empty/error/missing_result/partial/truncation، reference ambiguity، CRM memory, malformed agent output و timeouts تکمیل کن؛ هر نتیجه PASS, PASS WITH LIMITATIONS, FAIL, BLOCKED یا UNTESTED ثبت شود.
4. برای هر gap یک reproduction مستقل بساز؛ سپس به‌عنوان prompt/node defect، data contract issue، orchestration/merge defect یا demonstrated architectural limitation طبقه‌بندی کن. تنها دستهٔ آخر توجیه بحث بازطراحی ساختاری است؛ تعداد Agentها را از پیش کافی یا ناکافی اعلام نکن.
5. تا تصمیم جداگانهٔ کاربر، workflow inactive/unpublished بماند؛ هیچ sender path، پیام واقعی، Sheet writeback یا Qdrant/CRM write وارد این مرحله نشود.
## وضعیت checkpoint
- Design/runtime: اسکلت چندعامله در Draft پیاده‌سازی شده؛ آزمون‌های مصنوعی محدود T-116 تا T-122 به‌صورت runtime اجرا شده‌اند. این به معنی پوشش کامل یا آمادگی انتشار نیست.
- Workflow publication/outbound: ممنوع تا اعلام جداگانه.
- Retrieval contract: `retrieval-aggregation/1.0.0` ثابت و نقطهٔ ورودی پاسخ‌گو.
- Open issues: T-129 left a separate Persian copy issue for an independent writing-only regression; T-132 identified an unpatched Request Validator → Parse Validator Output graph disconnection. T-133 / Executions 2415–2416 showed repeated optional brand questions and failure to represent conflicting Price values as unresolved. T-134 isolates the question-priority behavior; architecture sufficiency remains unproven.
- Architectural sufficiency: نامشخص؛ فقط پس از ماتریس پذیرش generic و شواهد شکست/موفقیت قابل قضاوت است.

 
## 10. CRM-aware multi-agent scaffold — Draft v0.2 checkpoint (2026-10-11)

This revision incorporates the user's CRM goals while preserving one customer-facing response and the stable retrieval aggregation contract.

### Runtime shape added to the inactive draft

`Knowledge Builder`
→ `Build Answer Context` (deterministic projection, no LLM, no writes)
→ parallel analysis:
- `Customer State & Style Analyst`: stage/intent, communication style, relevant confirmed facts, complaint/support and human-handoff signal.
- `CRM Question Prioritizer`: resolve an existing open question when clearly answered; propose at most one material question to ask now; defer only a small number of high-value fields with a future trigger; no survey tasks in this phase.
- `Product Evidence Analyst`: evidence-only product summaries, conditional on product being requested.
- `Service Evidence Analyst`: evidence-only service summaries, conditional on service being requested.
→ `Merge Answer Analyses` and `Build Response Planning Context`
→ `Response Strategy Agent` (decides objectives, sections, selection IDs, ask/defer, tone/length, sales intensity and human handoff; does not write prose)
→ `Build Response Writer Context`
→ `Response Writer Agent` (the only customer-facing writer)
→ `Response Guard` (deterministic contract, retrieval-status and evidence-ID checks; not a semantic fact checker).

The product and service agents are guarded by IF nodes so a non-requested domain does not consume an LLM call. If not requested, a deterministic skip record is sent to the analysis merge. The final output is not connected to a Send/Bale path.

### CRM open-question policy

- Store important, unresolved questions with a stable question ID, target field, priority, ask condition, attempt state and answer/source when resolved.
- Do not ask on every turn: at most one current question, only when its answer materially affects the present request. Otherwise defer it; survey/satisfaction collection is out of scope for this response phase.
- If the current message clearly answers an open question, emit a structured resolution/update candidate with its source and value. If information is found in reliable memory, reuse it and avoid asking again.
- Closing a question means taking it out of the active question list, not deleting the historical record.
- This scaffold currently emits proposed CRM updates as guarded output. It does **not** yet write to Google Sheets. The actual customer-sheet commit/write must be designed against the real sheet schema before being connected.

### Token and concurrency policy

- Each role receives only its assigned projection; raw retrieval diagnostics and unrelated domains are not passed in prompts.
- Customer/style and CRM-question analysis can run in parallel with the conditional domain evidence agents. The strategy and writer run after those outputs are merged because their decisions depend on the analysis.
- Separate API keys in the same Groq organization do not multiply organization-level TPM. Project-specific credentials help separation/usage tracking and per-project model limits, but organization limits remain the upper bound. Source: https://console.groq.com/docs/rate-limits and https://console.groq.com/docs/projects.
- Model nodes currently use these configured model IDs: GPT-OSS-20B (customer/state and service evidence), Qwen 3.8 27B (CRM questions and strategy), and GPT-OSS-120B (product evidence and final writer). Actual availability and limits must be confirmed in the user's Groq console.
- All six Groq model nodes were added without credentials. Do not execute until credentials are assigned. A credential per node is an access/audit choice, not a way to multiply the same organization's quota.

### Current implementation limits

- This is scaffolding only. It has not been executed because the six Groq credentials are intentionally pending.
- Customer sheet writes, survey, scheduled follow-up/lifecycle engine, human support inbox/assignment, semantic LLM review and outbound message delivery are not implemented in this step.
- The deterministic Response Guard checks schema, required retrieval status, non-empty answer and referenced evidence IDs only; it does not prove semantic truth by itself.
- The context projection caps each requested domain at 12 records; if more are returned it marks truncation and the downstream agents must not claim an exhaustive result.


## 11. Live verification and Indexer security boundary — 2026-10-11
- Main live draft was found to have reverted to 49 nodes and the old unversioned Knowledge Builder code. It was restored to the verified 71-node snapshot and immediately read back. Current versionId is `c1b1416a-b68c-4009-bdf0-1848a0bf1102`; both TEMP test nodes are disabled; no Send/Bale path is connected. This restore did not activate/publish the workflow.
- Product Indexer is reported active, but its active version (`38f32a65-5c5e-456c-b565-893d197fc7e6`) differs from its draft (`03fdb420-b7e7-425f-a3ea-3256cfdb0a4c`). Do not assume draft edits affect production until a separately authorized publish.
- Product/Service Lookup depend on the `product-search` and `service-search` HTTP gateways. Two draft Code guards now reject any mode other than `search` and force the corresponding domain. They are not active until a separate publish is approved.
- Security issue: webhook authentication is unset, an execution showed a Tailscale Funnel request, and the shared loader defaults unspecified mode/operation to `index`. Until authenticated and protected, a caller can potentially reach the Qdrant upsert path through search routes. The UUID webhook may be the ingestion path; it has no caller in workflows available to MCP but could have an external caller.
- Security issue: inline Gemini API key present in `HTTP Gemini` must be revoked/rotated and replaced with a protected credential. Qdrant REST over HTTP is technically supported, but current requests have no Qdrant auth header; verify local/private binding and firewall, and use authentication/TLS where the network is not fully trusted.


## 12. T-088 — price currency configuration and runtime result (2026-10-11)
- The stable business configuration field is `price_currency_unit`. `Build Business Profile` prefers an explicit `row.price_currency_unit` value when the source column exists.
- Current pilot-only override: if that field is empty and `business_id === "A001"`, the workflow supplies `تومان`. No other business ID inherits the override. This is a temporary workflow-level fallback; `Business_Config_Master` has not been edited.
- The value is propagated through `Knowledge Builder`, `Build Answer Context`, `Build Response Planning Context`, `Build Response Writer Context` and `Response Guard`. Writer prompt treats the configured unit as authoritative; Guard formats only source Price values and corrects conflicting labels to the configured unit without changing the amount.
- Execution 2282 was an unsuccessful acceptance attempt: a missing projection in Response Planning Context and a stale Guard check caused the currency to remain unresolved. Both gaps were fixed.
- Execution 2287 passed the mixed live product/service currency test: Product_ID 1016 Price=3200000 rendered as `3,200,000 تومان`; Service_IDs 2001/2002 Price=250000 rendered as `250,000 تومان`; Guard status `passed`, no currency-unresolved diagnostic.
- The output used `clarification_required` because the CRM prioritizer approved one question about prior oil dissatisfaction. Product record 1016 did not include exact model code `P-206-55`; the reply disclosed that the exact code could not be verified.
- No Google Sheets/Qdrant/CRM writes, outbound sends or workflow publication/activation occurred. TEMP caller test nodes are disabled; Response Guard remains disconnected. Final version: `c68f8bff-dcc9-42b4-a5cf-957eab3939ec`, 71 nodes.
- Acceptance is limited to the currency path on one mixed-domain scenario. T-089 must still test product-only and service-only live cases before the next go/no-go decision.


## 13. T-089/T-090 acceptance evidence — 2026-10-11
- T-089 Execution 2292 passed product-only response: Product_ID 1016, Price=3200000, Inventory=5; final price 3,200,000 تومان; Guard=passed.
- T-089 service-only executions 2295/2298 revealed a raw retrieval filter-loss defect even though customer-facing text selected the correct 206 services. Task Generator emitted filter aliases using mixed casing. The previous node added lowercase relation constraints but retained mixed-case aliases; Build Final Tasks removed unsupported keys and lost the car constraint.
- T-090 changed the existing Enforce Configured Relation Filters node to canonicalize filter keys case-insensitively using the configured alias names for each domain. This is config-driven, not hard-coded to auto services or a particular vehicle. Alias-equivalent conflicts throw instead of silently choosing a value.
- Execution 2301 passed live service-only validation: Service Lookup count=2, IDs 2001/2002, both Peugeot 206; final price 250,000 تومان, duration 30 minutes, availability supported by source. Guard=passed and evidence fields included Availability.
- T-088/T-089 currency: A001 temporarily uses price_currency_unit=تومان; explicit source config takes precedence and other business IDs remain unset. No Sheet writes, publication, or outbound sends occurred.
- Separate remaining catalog issue: Product_ID 1016 has no source evidence for exact model code P-206-55. The writer disclosed uncertainty. Do not treat semantic match as exact code confirmation. T-091 should trace source-row fields, Product Indexer metadata, and lookup output before choosing a fix.
- Final T-090 live draft: 01b2ab6a-0967-45e1-a712-7fa63cdce5f6, 71 nodes, inactive/unpublished, no production triggers; TEMP caller nodes disabled and restored; Response Guard remains disconnected.
- Snapshot/report: backups/bale_crm_2_t090_filter_normalization_final_2026-10-11.json, backups/bale_crm_2_t089_t090_acceptance_2026-10-11.json.


## 14. T-091 through T-094 source/schema, exact-code safety and acceptance — 2026-10-11T16:29:00.090Z
- T-091 read the live Google Sheet Bale_CRM_Test/product through temporary read-only execution 2304 (helper archived afterward). It returned 20 rows with columns Product_ID, Name, Category, Price, Inventory, Brand, Car, Description. Product 1016 is battery 55Ah for Peugeot 206 with price 3,200,000, stock 5, brand Sepahan, no exact P-206-55 code.
- Active Product Indexer payload is explicitly assembled with Product_ID, Name, Category, Price, Inventory, Description, Brand, Car. Query preserved P-206-55 but retrieval returned Product_ID 1016 semantically; do not treat it as exact-code match.
- T-092 Response Guard recognizes explicit model/code-like identifiers; if missing from product records it marks unresolved/partial/review-required, rewrites unsupported exact-match wording to source-grounded record details, and keeps a corresponding CRM memory candidate as mentioned, not confirmed. Execution 2314 is accepted after earlier failed iterations.
- T-093 Execution 2317: normal no-code product query passed with 3,200,000 Toman and Inventory 5; no false code-warning.
- T-094 Execution 2321: mixed product+service query passed. Product 1016 for Peugeot 206; services 2002/2001 for Peugeot 206 only, price 250,000 Toman, duration 30 minutes, availability/specs supported. Both domain evidence entries present; Guard passed.
- Pilot currency: only business A001 defaults to Toman as a temporary workflow-level assumption; explicit source price_currency_unit takes precedence. No sheet values or schema were written.
- Final state: workflow version ae943831-65da-4f32-b73a-312554b8c61c, 71 nodes, inactive/unpublished, no production triggers; test callers disabled/restored, temporary source reader/trigger removed or archived, Response Guard disconnected. No business-data writes or outgoing messages.
- Source limitation: exact Product_Code filtering cannot be proven until authoritative codes exist in source and are carried in the index payload. Do not populate P-206-55 without an authoritative mapping.
- Next acceptance step: T-095 audit role-specific Answer System projections and character sizes on execution 2321. Character counts are proxies, not exact token usage.



## 8.2 Evidence T-128/T-129 — multi-product attribute attribution and unresolved contract

- T-128 synthetic case requested prices for two named products with required product retrieval marked partial. One matching row had numeric Price=89000 and the second row had Price=null. Correct per-record attribution and no invented price passed, but Response Guard emitted both a product-specific unresolved request and generic `product_price`.
- T-129 changed only the partial-product-price branch in Response Guard. When every missing-price row already has a product-specific unresolved request matching the row's normalized name/ID, the generic unresolved alias is suppressed. Generic fallback remains for cases where a specific unresolved request is absent. Execution 2410 passed 11 targeted checks, including correct known-price coverage, item-specific missing-price uncertainty, partial status and Guard review.
- This evidence isolates one local output-contract/normalization defect; it does **not** establish overall architecture completeness. It also does not demonstrate that six agents are inherently insufficient. The system remains under validation.
- Generic completeness gates still need to cover, at minimum: two or more products with overlapping names, multiple requested attributes per product, different missing fields on different rows, price units/currency missing, partial/empty/error retrieval, mixed product/service requests, ambiguity and follow-up references, conflicting source records, duplicates/variants, and evidence attribution through the final Guard.
- Structural-review trigger: if failures recur across independent domains/scenarios and cannot be resolved with a narrow, contract-preserving prompt/Guard correction, document the repeated failure mode and evaluate agent responsibilities, handoff schemas, evidence lineage and whether an explicit deterministic per-request/per-record coverage matrix is needed. Do not add agents or nodes based on a single narrow regression.
- Known copy issue from T-129: missing-price Persian wording redundantly communicates absence/unverifiability; fix separately under a dedicated copy regression so it does not get mixed with contract behavior.



## 8.3 Evidence T-130 — cross-product/cross-attribute contract

- Synthetic partial-retrieval case asked for both Price and Inventory on two products with complementary missing fields. The final answer correctly attributed notebook Price=89000 and pen Inventory=12, while notebook Inventory and pen Price remained unresolved.
- Baseline Execution 2411 showed the availability analogue of the T-128 duplicate: item-specific notebook Inventory unresolved plus generic `product_availability`. A targeted Response Guard change now preserves specific unresolved Inventory requests when every missing-Inventory row matches a specific request by normalized name/ID; otherwise it retains the generic fallback.
- Execution 2412 passed 13 targeted checks: known fields remained covered, missing fields stayed attached to their own product, no generic price/availability duplicate, partial status, Guard review, no unnecessary question.
- Two related Guard-level normalization defects were found across price and inventory. Both were corrected locally; this suggests reviewing the general per-record/per-attribute unresolved contract, but is not enough to conclude the six-agent architecture is inadequate or complete.
- Next completeness probes should include similar variants, distinguishing model/size attributes, empty/error/partial retrieval, mixed domains, ambiguous follow-ups, conflicting evidence and exact identifiers. If related failures recur in independent agent handoffs, evaluate a deterministic coverage matrix or clearer output contract before considering more agents/nodes.



## 8.4 Evidence T-131 — exact versus similar product variant

- The exact requested model had Price=null while a distinct similar variant had a source-backed numeric price. The final answer preserved the distinction and attributed the price only to the similar variant; exact-model price stayed unresolved. Execution 2413 passed 11 targeted checks.
- This validates only one model-variant scenario. More cases are needed for overlapping names, trim/size/model suffixes, ambiguous identifiers, partial or empty retrieval and evidence attribution.
- A separate unresolved structural question remains: n8n repeatedly warns that `Edit Fields` and `Parse Validator Output` have no incoming connection. Their purpose and whether they are intentionally orphaned or accidentally disconnected must be determined from the live graph and expressions before any edit. Do not reconnect or delete based only on the warning.



## 8.5 T-132 structural audit — validator branch disconnected

- Live graph evidence shows `Request Validator` has no outgoing connection, while `Parse Validator Output` has no incoming connection but feeds `Merge2` input 1. The parser reads `$input.first().json.output` and validates the action/reason produced by Request Validator. `Merge2` is `combineByPosition`, receiving input 0 from `Merge1` and input 1 from the disconnected parser.
- This is a high-severity structural concern: the validator result cannot reach the parser through the current graph. Full runtime impact still requires a controlled synthetic end-to-end branch test.
- **Resolved in T-159:** after a version-matched snapshot and reversible test, one permanent main connection `Request Validator` output 0 → `Parse Validator Output` input 0 was added. Synthetic Executions 2452 (direct_reply/casual_message) and 2453 (planner/business_request) both preserved action/reason through Parser and Merge2 into If while downstream planner/retrieval branches were isolated. Full planner/retrieval end-to-end remains untested; see §8.28 and T-159 snapshots.
- `Edit Fields` is another no-incoming node with a hard-coded test payload; the only trigger node is disabled TEMP Caller Test Trigger. The intended external entry point for this workflow is not established. Do not infer production readiness or activate this workflow.
- Snapshot: `backups/bale_crm_2_t132_graph_audit_2026-10-12.json`.



## 8.6 Evidence T-130-SP — single-product regression using the T-120 envelope (Execution 2414)

- The project repository already uses test ID T-130 for the two-product/complementary-field test at Execution 2412. To preserve history, this re-run of the T-120 single-product case is named **T-130-SP**.
- The stored synthetic envelope requested the price of one «دفتر طراحی A3» record (`Product_ID=SYNTH-PROD-A3`) with required product retrieval `partial`, `Price=null`, `Inventory=4` and configured currency unit تومان. Only the answer layer was executed.
- Writer output was semantically truthful but contract-invalid: it said the price was not recorded while returning `answer_status=complete`, `covered_requests=["price_inquiry"]`, and no unresolved request. `Response Guard` normalized this to `answer_status=unable_to_verify`, `covered_requests=[]`, one standard unresolved `product_price`, `guard.status=review_required`; diagnostic `partial_product_price_canonicalized` appeared and the T-129 item-specific preservation branch did not activate.
- **PASS, 9/9 checks:** no fabricated amount/currency; standard `product_price` unresolved; no duplicate or item-specific misclassification; no unrelated question; all relevant nodes successful. No Sheets/CRM/Qdrant/retrieval/send nodes executed. Post-cleanup read-back confirmed inactive/unpublished, zero triggers, 71 nodes, original TEMP code/route, TEMP nodes disabled and Response Guard disconnected.
- Evidence: `backups/bale_crm_2_t129_postcleanup_verified_preT130_2026-10-12.json`; `backups/bale_crm_2_t130_sp_execution2414_postcleanup_2026-10-12.json`.
- Interpretation: this confirms Guard-level status/coverage correction for one missing-price item; it does not establish end-to-end reliability or six-agent architectural sufficiency. Next: T-133 conflict-handling probe with synthetic same-product rows and no source precedence.


## 8.7 Evidence T-133 — conflicting same-identity Price values and unrelated clarification (Executions 2415–2416)

- The synthetic envelope contained two source rows sharing `Product_ID=SYNTH-PROD-A3` and name «دفتر طراحی A3», with Price=89000 vs Price=92000, successful/complete retrieval and no precedence metadata.
- Both executions failed the expected response contract. Product Evidence preserved both values but exposed no `limitations` or `reason_codes`; Strategy marked the requested price `complete` with no unresolved request while forwarding a brand-preference question. Writer/Guard returned only that optional question. In Execution 2416, one input-only control was applied: `customer.context.preferences.brand_preference=none; no specific brand preference`. The same question persisted and Writer used raw unresolved key `price`; Guard still reported `passed`.
- The CRM Question Prioritizer system prompt already explicitly prohibits brand questions on direct factual price requests unless the preference is genuinely necessary to distinguish candidates. The two outputs conflict with that instruction. The Guard only has explicit brand-question suppression for empty product results, not a general factual-request/question-relevance check.
- Classification: a prompt-following/runtime issue plus a data-contract/evidence-lineage issue because identical record IDs make the conflicting rows indistinguishable downstream; additionally, Guard acceptance is too permissive for this case. These are local defects to test and classify, not proof that six agents are inherently insufficient.
- Snapshot trail: `backups/bale_crm_2_t133_conflicting_price_preflight_2026-10-12.json`, `backups/bale_crm_2_t133_execution2415_postcleanup_2026-10-12.json`, `backups/bale_crm_2_t133_control_r1_preflight_2026-10-12.json`, `backups/bale_crm_2_t133_control_r1_execution2416_postcleanup_2026-10-12.json`.
- Next: T-134 single-record, source-backed price with complete retrieval, specifically to test whether optional brand questions are suppressed when there is no candidate ambiguity.


## 8.8 Evidence T-134 — single-row source-backed price control (Execution 2417)

- The synthetic envelope contained one matching product record (`Product_ID=SYNTH-PROD-A3`, Name «دفتر طراحی A3», Price=89000, Inventory=4) under required successful/complete product retrieval, with configured currency unit تومان. Customer context had no brand preference.
- **PASS, 7/7 checks.** CRM Question Prioritizer returned `ask_now=null`; Strategy `ask_question=null`, `answer_status=complete`, unresolved empty; Writer and Guard returned «قیمت دفتر طراحی A3 89,000 تومان است.», `covered_requests=["price"]`, unresolved empty; Guard `passed`. No prompt/node changes and no real retrieval or sending.
- Comparison with T-133 / 2415–2416: the optional brand question did not appear when there was one candidate; it appeared twice with two same-ID/name rows and did not disappear even when customer preference explicitly said none. This localizes the behavior to the multi-row/conflict case but does not yet distinguish candidate-count behavior from conflicting-price behavior.
- Cleanup read-back and snapshot: `backups/bale_crm_2_t134_preflight_2026-10-12.json`, `backups/bale_crm_2_t134_execution2417_postcleanup_2026-10-12.json`. Workflow remains inactive/unpublished, 71 nodes, zero triggers, TEMP nodes disabled/restored, Response Guard disconnected.
- Next T-135: keep two duplicate-identity rows from T-133-R1 and change only the second price 92000→89000. Determine whether the question is linked to duplicate candidate cardinality or the value conflict.


## 8.9 Evidence T-135 — duplicate-identity rows with agreeing Price (Execution 2418)

- Same synthetic request and two same-ID/name rows from T-133-R1, successful/complete product retrieval, both Price=89000, Brand=null, explicit `brand_preference="none; no specific brand preference"`. The only change versus T-133-R1 was the second row Price 92000→89000.
- CRM Question Prioritizer still asked for brand preference. Product Evidence emitted both rows with no limitation/reason code. Strategy marked complete/no unresolved but carried the question. Writer produced the source-backed price plus the question; Guard downgraded status to `clarification_required` but returned `guard.status=passed`.
- This rules out price conflict as the sole cause of the unrelated brand question. It correlates with duplicate/multiple candidate rows, but whether the duplicated Product_ID or cardinality in general triggers it is not yet distinguished. This is not proof of architectural insufficiency.
- Snapshot evidence: `backups/bale_crm_2_t135_consistent_duplicate_price_preflight_2026-10-12.json`; `backups/bale_crm_2_t135_execution2418_postcleanup_2026-10-12.json`.
- Next: T-136, same-name same-price multiple candidates but with distinct Product_IDs, changing only the second ID.


## 8.10 Evidence T-136 — multiple same-name candidates with unique IDs and agreeing facts (Execution 2419)

- Two candidates had distinct IDs (`SYNTH-PROD-A3`, `SYNTH-PROD-A3-B`) but identical Name «دفتر طراحی A3», Price=89000, Inventory=4, Brand=null; retrieval was successful/complete and customer preference explicitly said no brand preference.
- CRM Question Prioritizer still asked for brand with `reason_codes=["disambiguation_needed"]`; Product Evidence exposed both source records but no limitation/reason code; Strategy moved to `clarify` and omitted a usable `Price` evidence field; Writer returned only the question plus raw unresolved `price`; Guard reported `passed` despite that contract mismatch.
- The defect is now correlated with multiple candidates generally, not just duplicate IDs or conflicting prices. First remediation hypothesis is prompt following/question priority in CRM Question Prioritizer, with insufficient Guard validation as a separate downstream gap. A one-node prompt patch and exact replay will test the first hypothesis. This is not proof of architectural insufficiency.
- Snapshot evidence: `backups/bale_crm_2_t136_distinct_product_ids_preflight_2026-10-12.json`; `backups/bale_crm_2_t136_execution2419_postcleanup_2026-10-12.json`.


## 8.11 Evidence T-137 — multi-candidate consistent-price question suppression (Execution 2420)

- T-137 changed only `CRM Question Prioritizer.options.systemMessage`: a strict final override for direct factual requests when all matching candidates agree on the requested non-empty field. The original prompt and user-input expression remain unchanged before the appended suffix.
- Exact T-136 fixture replayed: same name, two distinct IDs, both Price=89000, Brand=null, complete retrieval and explicit no-brand preference. CRM returned `ask_now=null`; Strategy answered with no question; Writer/Guard gave «قیمت دفتر طراحی A3 برابر با 89000 تومان است.», `covered_requests=["price"]`, no unresolved fields, no brand question; Guard passed. **PASS, 10/10 acceptance checks.**
- Product Evidence still surfaced `Size not supplied in the product record`; that was non-blocking because price was the explicitly requested field. No external retrieval or sender node executed.
- Prepatch and post-cleanup evidence: `backups/bale_crm_2_t137_crm_question_prioritizer_prepatch_2026-10-12.json`, `backups/bale_crm_2_t137_postpatch_pretest_2026-10-12.json`, `backups/bale_crm_2_t137_execution2420_postcleanup_2026-10-12.json`.
- Interpretation: the question-priority failure with consistent prices and multiple candidates was fixed by one prompt-level change in this controlled replay; this does not establish conflict handling, JSON/error paths, or overall system completeness. Next T-138 tests two disagreeing source Price values without modifying prompts.


## 8.12 Evidence T-138 — conflicting Price values after question-suppression patch (Execution 2421)

- The T-137 override correctly stopped the unrelated brand question (`ask_now=null`) for two candidates with distinct IDs and the same requested name, but Prices differed (89000 vs 92000). CRM nevertheless called 89000 resolved. Product Evidence emitted no conflict limitation or reason code, Strategy marked complete/no unresolved, and Writer/Guard listed both amounts as a complete answer. Guard passed.
- **FAIL for conflict contract.** The system did not fabricate a value, but did not preserve the price request as unresolved/conflicted. This is not an issue with brand-question suppression any longer; it is conflict representation and downstream trust in resolved fields.
- Product Evidence `systemMessage` currently covers missing attributes and retrieval/coverage, but inspection found no rule for different non-empty values for the same requested field across multiple matching candidates. T-139 will patch only this agent prompt to emit explicit limitations and `requested_field_conflict`, then repeat the same envelope.
- Evidence: `backups/bale_crm_2_t138_conflicting_prices_preflight_2026-10-12.json`, `backups/bale_crm_2_t138_execution2421_postcleanup_2026-10-12.json`.


## 8.13 Evidence T-139 — source conflict surfaced, but stale CRM resolution remains (Execution 2422)

- A prompt-only patch to Product Evidence Analyst made it emit an explicit Price-conflict limitation with exact source IDs/values and `reason_codes=["requested_field_conflict"]`, without mislabeling the successful retrieval as an error. Strategy correctly marked price unresolved; Writer/Guard returned `partial`, covered empty, and did not present either value as definitive.
- The exact same run showed a separate cross-agent inconsistency: CRM Question Prioritizer still put `Price=89000` in `resolved_questions` despite the source conflict, and Response Guard copied that stale value into `crm_updates.resolved_questions` while Guard status remained passed. No CRM write occurred.
- Classification: Product Evidence prompt issue was fixed in this test; remaining defect is CRM Question Prioritizer output contract/logic and Guard's lack of a consistency cross-check against product conflicts. Next T-140 changes only CRM Question Prioritizer's systemMessage to prohibit catalog facts in `resolved_questions` unless they answer an existing customer/open question.
- Snapshots: `backups/bale_crm_2_t139_product_evidence_prepatch_2026-10-12.json`; `backups/bale_crm_2_t139_postpatch_pretest_2026-10-12.json`; `backups/bale_crm_2_t139_execution2422_postcleanup_2026-10-12.json`.


## 8.14 Evidence T-140 — CRM resolved-question ledger contract (Execution 2423)

- Patched only CRM Question Prioritizer `options.systemMessage` so `resolved_questions` may contain only an answer to a pre-existing open customer question, not catalog/source facts. With `open_questions=[]` and two conflicting Prices (89000/92000), CRM returned `ask_now=null` and `resolved_questions=[]`.
- Product Evidence T-139 preserved conflict metadata; Strategy/Writer kept price unresolved and response partial; Guard `crm_updates.resolved_questions=[]`. **PASS, 11/11 checks.** No CRM write or sender executed.
- Cleanup/snapshot: `backups/bale_crm_2_t140_crm_question_prioritizer_prepatch_2026-10-12.json`, `backups/bale_crm_2_t140_postpatch_pretest_2026-10-12.json`, `backups/bale_crm_2_t140_execution2423_postcleanup_2026-10-12.json`.
- Next T-141 is a single-record known-price regression; no prompt/node change.


## 8.15 Evidence T-141 — single-record known-price regression (Execution 2424)

- Replayed the T-134 single-row `Price=89000` fixture without prompt/node changes after T-139 Product Evidence conflict handling and T-140 CRM resolved_questions contract patches.
- CRM `ask_now=null`, `resolved_questions=[]`; Product Evidence no conflict marker; Strategy/Writer complete with the source-backed answer «قیمت دفتر طراحی A3 برابر با 89000 تومان است.», `covered_requests=["price"]`, unresolved empty; Guard passed and CRM updates had no resolved question.
- **PASS, 12/12 checks.** This closes the simple-price regression caused by the two contract patches, but does not establish behavior under truncated coverage.
- Snapshots: `backups/bale_crm_2_t141_single_record_price_preflight_2026-10-12.json`; `backups/bale_crm_2_t141_execution2424_postcleanup_2026-10-12.json`.
- Next T-142 targets coverage/truncation: six matching retrieval result IDs, five product rows passed to evidence analysis, one omitted.


## 8.16 Evidence T-142 — truncated product coverage (Execution 2425)

- Synthetic retrieval declared six matching result IDs, passed five visible rows with Price=89000, and marked retrieval partial/truncated with one omitted result.
- Product Evidence correctly returned coverage result_count=6, included_count=5, truncated=true, and retrieval_status=partial, but limitations and reason_codes were empty. CRM asked about brand, while Strategy/Writer marked complete and covered price. Guard appended an incomplete-results disclosure and returned review_required. No omitted-row price was invented.
- Verdict: PASS WITH LIMITATIONS for Guard disclosure, FAIL for the upstream answer contract.
- Snapshot trail: `backups/bale_crm_2_t142_truncation_coverage_preflight_2026-10-12.json`; `backups/bale_crm_2_t142_execution2425_postcleanup_2026-10-12.json`.

## 8.17 T-143 — coverage-rule patch with execution blocked

- Product Evidence Analyst systemMessage now includes `INCOMPLETE COVERAGE / TRUNCATION RULE`, requiring a limitation and `incomplete_coverage` reason code for partial/truncated or incomplete result sets.
- The prompt change passed live read-back. The manual execution request was blocked before an execution ID was returned, so T-143 is BLOCKED, not pass/fail. TEMP was restored/disabled and workflow safety read-back passed.
- Snapshot: `backups/bale_crm_2_t143_product_evidence_prepatch_2026-10-12.json`, `backups/bale_crm_2_t143_product_evidence_postpatch_pretest_2026-10-12.json`, `backups/bale_crm_2_t143_execution_blocked_postcleanup_2026-10-12.json`.
- Next action: retry the exact T-142 fixture when execution is permitted. No further node or prompt change before the test.


## 8.18 Evidence T-145 — generic source-coverage status (Execution 2429)

- One prompt-only change appended a business-agnostic source-coverage rule to Response Strategy Agent. On the same synthetic T-142 truncated fixture, Strategy returned `answer_status=partial` with `diagnostic_codes=["incomplete_coverage"]`, while preserving source-backed Price evidence from the five included rows and asking no unrelated question.
- Response Writer propagated the partial status and diagnostic; Response Guard retained partial, added a coverage disclosure and returned `review_required`. All 10 targeted assertions passed. No omitted-record facts were invented and no live external I/O or outbound messages ran.
- This proves one coverage rule on one product fixture; it does not prove domain-neutral behavior or overall response-system readiness.
- Snapshot trail: `backups/bale_crm_2_t145_strategy_incomplete_coverage_prepatch_2026-10-13.json`, `backups/bale_crm_2_t145_strategy_incomplete_coverage_postpatch_pretest_2026-10-13.json`, `backups/bale_crm_2_t145_strategy_incomplete_coverage_execution2429_precleanup_2026-10-13.json`, `backups/bale_crm_2_t145_strategy_incomplete_coverage_execution2429_postcleanup_2026-10-13.json`.

## 8.19 Open design requirement — business-agnostic answer contract

The user's architecture requirement is stronger than a generic wording rule: when switching business, the answer-generation core should be reusable and only the supplied business data/configuration should normally change. The current T-145 test does not establish that property.

Before modifying further prompts/nodes, T-146 must perform a read-only trace of fixed assumptions in Build Answer Context, CRM Question Prioritizer, Product/Service Evidence analysis, Merge Answer Analyses, Build Response Planning Context, Response Strategy Agent, Build Response Writer Context, Response Writer Agent, and Response Guard. Specific audit questions:

1. Which domains and keys are explicitly enumerated, and which schemas require product/service-specific IDs or fields?
2. Can arbitrary business records and fields be represented as generic evidence objects with record identity, source fields, completeness/status and provenance, without a product/service-specific branch?
3. Can the customer request be split into requested parts and matched to any source-backed fields, with explicit complete/partial/unable-to-verify state and no invented facts?
4. Which business-specific details belong in a configuration/data envelope (tone, locale, currency/units, business facts, capabilities, restrictions), rather than in reusable system prompts?
5. What is the smallest synthetic non-product-domain fixture that can demonstrate a new business/data shape using the same unchanged answerer prompt/schema?

Only after this trace and a testable contract are agreed should one isolated node/schema change be made at a time. Do not claim business-agnosticity until a different-domain fixture passes without editing the reusable answer prompts for that business.


## 8.20 Evidence T-147 — arbitrary non-product domain baseline fails (Execution 2430)

- Synthetic workspace-rental data was supplied with requested domain `workspace`, record `SYNTH-WS-R1`, `Hourly_Rate=250000`, plus a business-provided `domain_catalog` describing the field as `تومان در ساعت`. No answer prompts/nodes were changed during the baseline.
- **FAIL for genericity:** the input had the rate and domain configuration, but Build Answer Context dropped `knowledge.workspace`, `retrieval.domains.workspace`, and `business.domain_catalog.workspace` because its output loops over a fixed five-domain list. The only evidence branches (Product/Service) skipped; planning reported `workspace` as `missing_result`. Strategy/Writer/Guard could not cite the rate and replied unable to verify. No amount was invented.
- This confirms that adding generic language to Strategy is insufficient. The answer context and downstream evidence schemas need a data-driven domain map. Business-provided field definitions should travel with the domain records so the generic core can interpret names/units and distinguish them from absent facts.
- Snapshots: `backups/bale_crm_2_t147_workspace_domain_baseline_preflight_2026-10-13.json`, `backups/bale_crm_2_t147_workspace_domain_baseline_execution2430_precleanup_2026-10-13.json`, and `backups/bale_crm_2_t147_workspace_domain_baseline_execution2430_postcleanup_2026-10-13.json`.
- **T-148 candidate:** make only Build Answer Context enumerate requested/retrieved/knowledge domain keys dynamically and preserve business domain metadata. Verify adapter output on the workspace fixture and regression-test T-142. This is only the first adapter step, not end-to-end genericity.


## 8.21 Evidence T-148 — generic domain preservation at answer-context adapter (Executions 2431–2432)

- A one-node change replaced `Build Answer Context.parameters.jsCode` to enumerate domain keys dynamically from the request, retrieval and knowledge objects; preserve generic record/coverage fields; and forward business `domain_catalog`, `data_dictionary`, field semantics, capabilities, policies, units and related configuration.
- **Workspace adapter check PASS:** synthetic `workspace` record `SYNTH-WS-R1` with `Hourly_Rate=250000` and a declared unit `تومان در ساعت` remained present in `Build Answer Context` with retrieval status and field metadata. No downstream prompt/node was changed for this check.
- **End-to-end generic response FAIL:** the existing product/service-only evidence branches skipped, and `Build Response Planning Context` did not forward `knowledge.workspace` and its domain catalog to Strategy. Writer/Guard could not cite the rate and returned unable_to_verify. The valid source record was no longer dropped at the adapter but still did not reach the answer planning contract.
- **Product regression T-148-R, Execution 2432:** 12/13 assertions passed. Truncated Product Evidence and Strategy partial status survived; Guard disclosed incomplete coverage and `review_required`. Writer status was partial but its diagnostics array omitted `incomplete_coverage`, the single failed assertion. No omitted-record fact was invented.
- Cleanup/read-back: live version `90c92201-0941-44a4-baaa-b5c8794b48ca`, inactive/unpublished, 71 nodes, TEMP disabled/restored, Response Guard disconnected, no real I/O or sending. Snapshot paths are recorded in CURRENT_STATE.md and SESSION_LOG.md.
- **Next T-149:** one-node Build Response Planning Context adapter for generic domain records and field catalog; validate workspace plus T-142 regression. Do not claim genericity until evidence/Strategy/Writer/Guard can complete a novel-domain response using unchanged reusable logic.



## 8.22 Evidence T-149 — generic data in response planning (Executions 2433–2434)

- One-node change to `Build Response Planning Context` introduced `response-planning-context/0.2.0` and `source_data/generic-source-data/1.0.0`, a dynamic domain-to-definition/retrieval/records map. Business-provided `domain_catalog`, `data_dictionary`, field semantics, units, policies and configuration now travel into the planning output.
- **Workspace test:** Strategy successfully cited `SYNTH-WS-R1` and `Hourly_Rate` from `workspace` evidence and preserved record identity. Writer could not answer because the writer context did not include the generic source data; Guard rejected the workspace evidence ID because it verifies only product/service rows. End-to-end still fails until those handoff/validation stages are generalized.
- **Product regression:** T-142, Execution 2434, all 12 assertions passed, including incomplete-coverage propagation to Writer and Guard. No omitted-row data was invented.
- Snapshot trail is listed in CURRENT_STATE.md and SESSION_LOG.md. Workflow remained draft, inactive/unpublished, TEMP harness cleaned up, no external I/O or outgoing messages.
- **Next T-150:** pass the generic source-data map and business field definitions through Build Response Writer Context. Only one node changes in that test.



## 8.23 Evidence T-150 — generic Writer handoff (Executions 2435–2436)

- The Writer Context adapter now forwards `source_data/generic-source-data/1.0.0`, domain field definitions and business configuration. A synthetic workspace request successfully produced the source-backed answer `نرخ اجاره ساعتی اتاق جلسه آبی 250,000 تومان در ساعت است.` with evidence `workspace / SYNTH-WS-R1 / Hourly_Rate` and unit from the business's own domain catalog. No per-business Writer prompt was created or changed.
- Response Guard still marked `evidence_id_not_found` and `review_required` because it searches only product/service record arrays. Next change should generalize evidence-ID lookup against generic source data, retaining existing product/service checks and coverage/currency rules.
- T-142 regression on Execution 2436 passed all 11 assertions, including Writer's incomplete-coverage diagnostic and Guard's disclosure/review-required status. Snapshot trail in SESSION_LOG.md. No live external I/O, publication or outbound message.



## 8.24 Evidence T-151 — generic evidence-ID validation (Executions 2437–2438)

- Response Guard's final evidence-ID index now enumerates requested/retrieved domain records generically, honors business-configured record identity fields and supports a fallback convention for keys ending in `_ID`/`id`. Existing product/service and coverage/currency safeguards were left intact.
- On the synthetic workspace case, Guard accepted `SYNTH-WS-R1` / `Hourly_Rate`, produced no `evidence_id_not_found`, and reported guard status passed. The answer still omitted the source-configured hourly denominator `در ساعت`; this is a Writer semantic-unit issue for a separate test.
- T-142 regression: 10/11 checks passed; the sole observed failure was Writer's stochastic omission of `incomplete_coverage` from its own diagnostics in that run. Guard nevertheless downgraded to partial, disclosed incomplete coverage, kept `review_required`, and accepted product IDs. No omitted-row fact was invented.
- Snapshots are listed in CURRENT_STATE.md / SESSION_LOG.md. No real external I/O, publication or outbound messages.
- **Next:** T-152 generic Writer unit/semantic type adherence; no `Hourly_Rate`-specific rule.



## 8.25 Evidence T-152 — generic field semantics and units (Executions 2439–2440)

- One-node change appended a business-agnostic field semantics/unit rule to Response Writer Agent's system message. The rule gives business field metadata precedence over general currency and preserves full units/denominators rather than hardcoding a domain or field.
- Workspace Execution 2439 produced a source-backed answer with full unit `250000 تومان در ساعت`, cited `workspace/SYNTH-WS-R1/Hourly_Rate`, and Guard accepted the ID. Numeric display assertion was corrected to allow either `250000` or `250,000`; the unit assertion passes.
- Product regression T-152-R is **not a full pass**: partial coverage/disclosure remained, but Writer produced one malformed evidence ID (`SYNTH-PROD-A5-R5`), which Guard rejected. This supports adding exact evidence-ID copying as a separate Writer contract.
- Snapshots listed in CURRENT_STATE.md and SESSION_LOG.md. No real I/O/publication/sends.



## 8.24 Evidence T-157 — generic requested-field completeness

- Strategy now checks each requested part against the matching record's actual keys and supplied business field metadata. A matching record does not automatically prove an arbitrary requested attribute exists.
- T-157 / Execution 2446 passed 15/15 assertions on the T-156 synthetic `course_session` fixture: the requested `Instructor_Name` was absent from record and dictionary, Strategy returned `unable_to_verify` with a generic `requested_field_missing_from_source` unresolved reason, Writer did not invent a name, and Guard passed the exact evidence ID. A missing attribute was not treated as proof of a negative fact.
- **Regression still required:** T-157-R1 mixed-domain fixture is prepared but not executed during the continuation because the n8n MCP endpoint returned connection failure. Snapshot: `backups/bale_crm_2_t157_mixed_domain_regression_preflight_2026-10-13.json`; recovery checkpoint: `backups/bale_crm_2_t157_r1_mixed_domain_n8n_unavailable_checkpoint_2026-10-13.json`.
- Before the next execution, re-read live workflow and confirm the expected version. Do not mutate or execute with the live version unavailable.



## 8.25 Evidence T-157-R1 — mixed-domain answer composition

- The same reusable answerer handled `workspace` and `course_session` in one request with no business-specific prompt change. Writer and Guard correctly produced `250000 تومان در ساعت` and `7 نفر`, citing `SYNTH-WS-R1/Hourly_Rate` and `SYNTH-COURSE-R1/Available_Seats`. Guard passed.
- Limitation: Strategy’s `sections_to_cover` had the exact record IDs while its top-level `evidence` array was empty; downstream agents reconstructed the correct evidence ledger.
- Snapshot paths are listed in CURRENT_STATE.md and SESSION_LOG.md.

## 8.26 Evidence T-157-R2 — product truncation control after field-completeness rule

- The T-142 truncated-product regression preserved 6 matching records / 5 supplied / 1 omitted and `incomplete_coverage`; Strategy/Writer stayed partial and Guard disclosed incompleteness and returned `review_required`. No omitted record facts were invented.
- Limitation: Strategy’s `selected_product_ids` changed one source ID to `SYNTH-PROD-A4-R4`; the parallel section/evidence IDs and final Writer/Guard evidence kept the correct `SYNTH-PROD-A3-R4`. This justifies a Strategy-only exact-ID/ledger consistency rule in T-158.
- No business/domain-specific prompt change. Workflow remained inactive/unpublished, test harness cleaned up, no real external I/O or outbound messages.


## 8.27 T-158 — Strategy evidence ledger consistency (synthetic regression suite complete, 2026-10-13)

- **Rule provenance:** the initial checkpoint at version `d35dcd1b-991d-46ce-bb3c-550d1a6f335c` lacked the T-158 append. After a later version drift and transient MCP failures, a fresh read found the rule already present at live version `834be97b-fc2c-4717-8cb5-9ba0ac704898`. Its full Strategy system message exactly matched the prepared baseline plus append rule: 7,102 characters. This continuation did not edit the Strategy prompt.
- **R1 — Execution 2449, T-155 mixed-domain, PASS (25/25):** for `workspace/Hourly_Rate` and `course_session/Available_Seats`, Strategy populated a non-empty top-level evidence ledger identical to the supported sections. Exact source IDs `SYNTH-WS-R1` and `SYNTH-COURSE-R1` and exact field keys flowed to Writer/Guard. Writer preserved the field-specific units; Guard passed.
- **R2 — Execution 2450, T-142 incomplete/truncated product coverage, PASS WITH LIMITATIONS (25/25):** six matching results, five rows supplied and one omitted. Product Evidence reported `partial` coverage; Strategy selected only `SYNTH-PROD-A3-R1` through `R5` and cited `Price`; no `SYNTH-PROD-A4-R4` typo or omitted-row facts appeared. Writer retained `partial`, and Guard disclosed incomplete results and returned `review_required`, which is correct for this fixture.
- **R3 — Execution 2451, T-156 missing `Instructor_Name`, PASS (17/17):** the requested field was absent from both the record and the business field definition. Strategy and Writer returned `unable_to_verify`, preserved the unresolved request reason `requested_field_missing_from_source`, produced no unsupported evidence and invented no instructor name. Guard passed.
- **Cleanup and live-state verification:** current workflow `5JoiNHqrA5YFLnYS` version `73feb3d5-4d56-402f-8b35-a8b3aed2ac4f`, updatedAt `2026-10-13T08:22:56.228Z`, 71 nodes, inactive/unpublished, zero triggers. Both TEMP nodes are disabled, the original TEMP input code and route are restored, the original `Identify Business` main route remains, the direct test route is removed, and `Response Guard` remains disconnected. Legacy `DISCONNECTED_NODE` warnings were intentionally left unchanged.
- **Snapshots:** `backups/bale_crm_2_t158_live_postpatch_pretest_2026-10-13.json`; `backups/bale_crm_2_t158_t155_execution2449_precleanup_2026-10-13.json` and `backups/bale_crm_2_t158_t155_execution2449_postcleanup_2026-10-13.json`; `backups/bale_crm_2_t158_t142_execution2450_precleanup_2026-10-13.json` and `backups/bale_crm_2_t158_t142_execution2450_postcleanup_2026-10-13.json`; `backups/bale_crm_2_t158_t156_execution2451_precleanup_2026-10-13.json` and `backups/bale_crm_2_t158_t156_execution2451_postcleanup_2026-10-13.json`. Initial connection/version-drift record remains at `backups/bale_crm_2_t158_live_version_drift_blocker_2026-10-13.json`.
- **Scope:** T-158 is PASS WITH LIMITATIONS as a targeted Strategy evidence-ledger suite, not proof of complete business-agnostic behavior. No real Sheets/CRM/Qdrant I/O, external retrieval, outbound messages or publishing occurred.
- **Next step:** no further T-158 patch or repeat run without new failure evidence. First audit current design/test history for the next unresolved genericity/contract risk. The Writer prompt currently includes a generic exact evidence ID/field-integrity rule (9,463 characters); verify any historical Writer ID mismatch still reproduces before changing another prompt or node. Keep the next experiment synthetic and change one hypothesis at a time.

## 8.28 T-159 — Request Validator → Parser edge repair and isolated decision-branch checks (2026-10-13)

- **Before state:** full live snapshot showed Request Validator had no outgoing main edge. Parse Validator Output had no incoming edge, parsed `$input.first().json.output`, and fed Merge2 input 1; Merge1 fed Merge2 input 0; Merge2 fed If. This was a structural graph defect, not a prompt hypothesis.
- **R1 / Execution 2452 — PASS:** a temporary edge enabled synthetic «سلام، ممنون» to pass as direct_reply/casual_message through Request Validator, Parser, Merge2 and If. Only five expected nodes ran.
- **Permanent change:** added exactly one edge, Request Validator output 0 → Parse Validator Output input 0. Live read-back showed no node parameter/disabled-state changes and only this new edge.
- **R2 / Execution 2453 — PASS:** synthetic «قیمت دفتر طراحی A3 چنده؟» returned planner/business_request; Parser/Merge2 preserved the decision; If output 0 contained the item and output 1 was empty. Planner Agent and downstream planner/retrieval branches were isolated for safety.
- **Cleanup/read-back:** final version `263c2b57-d714-43ec-8785-77b82abf85f0`, updatedAt `2026-10-13T09:03:21.987Z`, inactive/unpublished, 71 nodes, zero triggers. TEMP nodes are disabled and restored, original TEMP Input code and route to Identify Business are restored, permanent Validator→Parser remains, and Merge2/If routes are restored. Parse Validator Output's disconnected warning is resolved; Edit Fields remains disconnected and untouched.
- **Snapshots:** `backups/bale_crm_2_t159_validator_branch_pretest_2026-10-13.json`; `backups/bale_crm_2_t159_execution2452_precleanup_2026-10-13.json` and `...postcleanup...`; `backups/bale_crm_2_t159_validator_edge_postpatch_2026-10-13.json`; `backups/bale_crm_2_t159_planner_branch_pretest_2026-10-13.json`; `backups/bale_crm_2_t159_planner_branch_execution2453_precleanup_2026-10-13.json` and `...postcleanup...`.
- **Limitations:** no Planner Agent, evidence agent, retrieval node, Sheets/CRM/Qdrant operation, or outbound message ran in these tests. Normal production triggering and the full planner/retrieval path are not verified. Keep the workflow inactive.
- **Next audit item:** Build Business Profile has a pilot-only `business_id=A001` → `تومان` fallback when `row.price_currency_unit` is empty. T-088 test report says this fallback was explicitly approved for the pilot and Business_Config_Master was not written. Do not remove it without authoritative evidence that the explicit configuration field exists and is populated. No live Sheet read/write in this read-only audit.

## 8.29 T-160 — Read-only currency configuration and production entrypoint audit (2026-10-13)

- **Currency contract:** current Build Business Profile prefers explicit row.price_currency_unit; only when it is empty, business_id A001 falls back to تومان. The stored T-088 report calls this an explicitly approved temporary pilot override and states Business_Config_Master was not written.
- **Historical data evidence:** stored Execution 2287 output from Load Business Profile contained business_id=A001 and configuration fields, but no price_currency_unit key. The subsequent Build Business Profile output contained price_currency_unit=تومان. This shows why the fallback was required for that saved pilot run. It is historical evidence, not confirmation of the current sheet schema.
- **Decision:** do not remove the fallback during a read-only audit. Removing it without updating the authoritative source/config and verifying a populated field would regress known A001 currency formatting. No live Sheets read/write or config mutation occurred.
- **Entrypoint contract:** workflow search returned bale_crm (ID AmF6qbmcUcx46BqE), inactive and triggerCount=1, but availableInMCP=false. A read-only detail request was denied because the workflow is not available in MCP. Its graph and relationship to bale_crm 2 remain unknown. The target bale_crm 2 is inactive/unpublished and has triggerCount=0; do not infer production readiness.
- **Audit snapshot:** backups/bale_crm_2_t160_readonly_currency_and_entrypoint_audit_2026-10-13.json.
- **Next (superseded by T-161):** the user clarified that `bale_crm` is an old workflow and out of scope; do not request MCP access to it. A future currency cleanup still requires authoritative configuration/schema evidence before changing the pilot override.


## 8.30 T-161 — Scope correction and static routing audit (2026-10-13)

- The user confirmed that `bale_crm` / `AmF6qbmcUcx46BqE` is a legacy workflow and explicitly declined MCP access to it. It is out of scope; no further inspection or MCP access request is needed. Continue on `bale_crm 2` only.
- Read-only live graph check: target version `263c2b57-d714-43ec-8785-77b82abf85f0`, 71 nodes, inactive/unpublished, zero triggers. TEMP test nodes remain disabled. Response Guard remains without an outgoing connection by design until sending is handled later.
- The answer-generation subgraph has targeted synthetic passes: T-158 Execution 2449 (mixed-domain, 25/25), Execution 2450 (truncated product coverage, 25/25 with expected partial/review_required), Execution 2451 (missing requested field, 17/17). These are meaningful answer-layer tests, not proof that Planner/retrieval and Writer have passed as one full runtime execution.
- T-159 executions 2452/2453 tested Validator → Parser → Merge2 → If in isolation. Planner Agent and retrieval were not executed. Static graph reachability to Response Guard was confirmed but is not a runtime test.
- **Confirmed routing gap:** the Switch has a `technical_specs` condition on output index 3, but that output has no outgoing main connection. `Build Final Tasks` can assign `execution_route=technical_specs`, and `Knowledge Builder` recognizes the domain, so this task currently has no configured lookup target. Do not connect it to Product Lookup by assumption. Define a source-driven lookup contract before editing the routing graph; test using synthetic/mocked retrieval data.
- Audit record: `backups/bale_crm_2_t161_readonly_scope_and_routing_audit_2026-10-13.json`.
- No T-161 workflow edit or execution, live Sheets/CRM/Qdrant I/O, external retrieval, outbound message, activation, or publication occurred.
- Next: design/test the generic lookup routing contract and run a synthetic planner-to-Response-Guard validation with lookup outputs mocked. Input-channel and response-sender wiring remain deferred.


## 8.31 T-162 — Synthetic Planner-to-Response-Guard integration (Execution 2454; 2026-10-13)

- The user clarified that `bale_crm` is legacy and out of scope. Only `bale_crm 2` is in-scope.
- **Execution 2454 — PASS WITH LIMITATIONS:** synthetic request `قیمت دفتر طراحی A3 چنده؟` passed Planner Agent → Task Generator → deterministic task/routing → Knowledge Builder → answer analysts → Strategy → Writer → Guard. A mocked retrieval record `SYNTH-T162-P1` (Price=89000, unit تومان) produced `قیمت دفتر طراحی A3 برابر با 89,000 تومان است.`. Guard passed `answer_nonempty`, configured currency, retrieval status and exact evidence-ID checks.
- The test temporarily reused `Skip Product Evidence` as the mock-output Code node, disconnected real Lookup branches and rewired the existing TEMP caller fixture. No live product/service gateway, Sheets, CRM/Qdrant, or outbound sender ran. Groq LLM calls ran against synthetic context.
- **Cleanup verified:** live version `b29fb47e-9350-4f73-ae3d-7d012cd06ed9`, 71 nodes, inactive/unpublished, zero triggers; both TEMP nodes disabled and restored, mock code/edges removed, original routes and merge input count restored, Response Guard remains unsent/disconnected.
- This is the first integrated Planner-to-Guard run with mocked lookup. Validator/Parser/If was tested separately in T-159; the two pieces were not executed in the same run.
- **Remaining genericity blocker:** Switch output 3 is conditioned on `technical_specs` with no outgoing edge; arbitrary configured domains such as `workspace` also lack a generic route. Existing Product Lookup and Service Lookup have fixed domain-specific endpoints/result arrays. There is no grounded generic gateway contract in the visible workflow inventory; do not route arbitrary domains through the product endpoint by assumption.
- Evidence: `backups/bale_crm_2_t162_planner_to_guard_pretest_2026-10-13.json` and `backups/bale_crm_2_t162_planner_to_guard_execution2454_postcleanup_2026-10-13.json`.
- **Next:** establish source-driven generic retrieval, or at minimum a fail-closed unsupported-domain branch, then test it with a synthetic `technical_specs` request. Input and sender integration stay deferred.



## 8.32 T-163 — Unsupported-domain fail-closed route and live cleanup (Execution 2455; 2026-10-13)

- Execution 2455 tested a synthetic `workspace` request. Planner selected one required workspace task, the Switch catch-all output index 5 reached `Unsupported Domain Lookup`, and no external lookup ran.
- Retrieval aggregation reported required workspace lookup status `error`, result count 0 and `unsupported_lookup_route`. Strategy/Writer retained `unable_to_verify`; Guard added an explicit retrieval-failure disclosure and returned `review_required`. This is a correct fail-closed outcome; it is not a successful lookup.
- The initial test cleanup was incomplete: both TEMP nodes were enabled, fixture fan-out remained, and 16 baseline edges were absent. A pre-cleanup live snapshot was captured before restoration.
- Cleanup used one atomic 24-operation update: removed five test-only direct fan-out edges, restored TEMP input code/Identify Business route and disabled both TEMP nodes; restored the 16 baseline edges. The newer patch was preserved: `Unsupported Domain Lookup` node, Switch `fallbackOutput=extra`, output 3 (`technical_specs`) and output 5 (fallback) routed to the fail-closed node, which feeds Merge Planner Context.
- Post-cleanup live read-back: version `22da85e7-ad71-4ea6-91c4-c638a092f0ab`, 72 nodes, inactive/unpublished, zero triggers; normal Product/Service/CRM routes and Merge edges restored; Response Guard remains disconnected from a sender. Post-cleanup snapshot: `backups/bale_crm_2_t163_execution2455_live_postcleanup_2026-10-13.json`.
- Remaining limitation: technical_specs is structurally wired to fail-closed handling but has not yet been runtime-tested separately. No generic source-driven lookup contract has been established; do not redirect this domain to Product Lookup by assumption.


 
## 8.33 T-164 — technical_specs route attempt timed out before Switch (Execution 2456; 2026-10-13)

- A synthetic fixture set `technical_specs` as the only available domain and isolated Product/Service/CRM Lookup routes. Planner Agent successfully selected `technical_specs`.
- Execution 2456 failed in `Task Generator Agent` with `NodeOperationError: Request timed out` at `2026-10-13T11:10:41.936Z`. Last executed node was Task Generator Agent; Switch and downstream nodes did not run. This attempt is BLOCKED for route coverage and does not test output 3.
- Snapshots: `backups/bale_crm_2_t164_technical_specs_pretest_2026-10-13.json`, `backups/bale_crm_2_t164_execution2456_running_precleanup_2026-10-13.json`, and `backups/bale_crm_2_t164_execution2456_live_postcleanup_2026-10-13.json`.
- Cleanup verified in live version `f8af441d-4824-40c4-9ac8-052cfc48082e`: TEMP nodes disabled and restored, normal Switch branches and TEMP input route restored, fail-closed output 3/output 5 kept, no sender edge, inactive/unpublished. No real external I/O ran.
- Next: separately exercise output 3 from a synthetic item entering Switch directly, avoiding Planner/Task Generator model timeout; first snapshot the exact live graph and keep real Lookup routes isolated.


## 8.34 T-165 — technical_specs output-3 route confirmed; downstream answer agents timed out (Execution 2457; 2026-10-13)

- A direct synthetic task (`SYNTH-T165`) entered Switch with `execution_route=technical_specs` to bypass the two AI planning nodes after Execution 2456’s Task Generator timeout.
- Switch emitted the item on output index 3 only. The runData source confirms `Unsupported Domain Lookup` received it from Switch output 3 and returned `unsupported_lookup_route`, count 0, no records and an explicit statement that no external lookup was attempted.
- Knowledge Builder and Build Answer Context both completed. Required technical_specs retrieval was marked `error/failed`, count 0; `lookup_error` was preserved. This verifies the technical_specs branch is connected to the fail-closed route and does not silently drop the request.
- Full downstream answer integration is **not verified**: `Customer State & Style Analyst` timed out after 60,017 ms; Strategy, Writer and Guard were not reached. Execution 2457 is an error/partial test, not a full planner-to-Guard pass. Execution 2456 separately confirmed Planner chose technical_specs but Task Generator timed out before Switch.
- Cleanup and read-back confirmed version `24b9bf51-210b-4033-bedc-81210cdcece2`, 72 nodes, inactive/unpublished, zero triggers; test-only edges removed, TEMP nodes disabled/restored; Switch outputs 0/1/2/4 and existing Lookup edges restored; fail-closed output 3 and fallback 5 kept; no sender edge. Snapshot/result records are under the T-165 backups list in `CURRENT_STATE.md`.
- Decision: leave the route unchanged. Next, address intermittent model timeouts or build a fully isolated synthetic test with validated mocked agent outputs; do not relabel T-165 as end-to-end Guard success.


## 8.35 T-166 — Mocked answer-tail from retrieval aggregation to Guard (Execution 2458; 2026-10-13)

- This focused test isolates answer-tail correctness from intermittent Groq timeouts. A synthetic `retrieval-aggregation/1.0.0` input marked required `technical_specs` retrieval as error with zero records and an explicit unsupported-route error.
- TEMP Caller Test Input went directly to `Build Answer Context`. Output contracts for Customer State & Style Analyst, CRM Question Prioritizer, Response Strategy Agent and Response Writer Agent were pinned/mocked; Groq credential nodes received pin data. No live LLM generation or real Lookup ran.
- Execution 2458 completed in ~0.584 seconds through `Response Guard`. Guard returned `review_required` and preserved `answer_status=unable_to_verify`, adding the generic retrieval-failure disclosure. Checks passed: `answer_nonempty`, `required_retrieval_error_requires_review`, `retrieval_status_disclosed`, `retrieval_status_checked`, `evidence_ids_checked`.
- Final synthetic answer: `اطلاعات فشار کاری مدل X در داده‌های فعلی قابل تأیید نیست.\n\nبه‌دلیل خطا در بازیابی اطلاعات، نمی‌توانم این بخش از درخواست را تأیید کنم.`
- Cleanup: TEMP nodes disabled/restored; TEMP→Build Answer Context edge removed; original TEMP→Identify Business restored; exact connection-set comparison had zero missing/extra edges; output 3 technical_specs and output 5 fallback still feed Unsupported Domain Lookup; Response Guard has no sender; workflow remains inactive/unpublished.
- Snapshot paths: `backups/bale_crm_2_t166_mocked_answer_tail_pretest_2026-10-13.json`, `backups/bale_crm_2_t166_execution2458_mocked_answer_tail_precleanup_2026-10-13.json`, `backups/bale_crm_2_t166_execution2458_mocked_answer_tail_postcleanup_2026-10-13.json`.
- This does not validate live LLM responses or a full Planner→retrieval→Guard execution. Next audit the installed Groq node schema and common ~60 s request timeout before attempting another live model run.


## 8.36 T-167 — Customer State isolated model probe at 512 tokens (Execution 2459; 2026-10-13)

- Synthetic `SYNTH-T167` request/context was routed directly through Build Answer Context to Customer State & Style Analyst. CRM question, product/service branches and downstream agents were isolated.
- Only variable: `Groq - Customer State [GPT-OSS-120B].options.maxTokensToSample=512`. Model succeeded in 2,410 ms with 443 completion tokens, valid JSON; agent took 2,550 ms.
- The response was close to the cap; not selected as a permanent value. Snapshot: `backups/bale_crm_2_t167_customer_state_token_cap_pretest_2026-10-13.json`.

## 8.37 T-168 — Same Customer State fixture at default 4096 tokens timed out (Execution 2460; 2026-10-13)

- Same synthetic fixture and graph as T-167, only `maxTokensToSample` changed to 4096 (Groq node-schema default).
- The Groq model timed out after 60,000 ms. No downstream node ran. Snapshot: `backups/bale_crm_2_t168_customer_state_default_token_cap_pretest_2026-10-13.json`.
- In combination with T-167 and T-169, this supports a bounded token budget for the Customer State model, but does not establish a universal cause for all timeouts.

## 8.38 T-169 — Customer State model at 768 tokens succeeded; targeted setting retained (Execution 2461; 2026-10-13)

- Same isolated synthetic input as T-167/T-168, only `maxTokensToSample=768`. Model succeeded in 2,681 ms and used 495 completion tokens; agent returned valid JSON with five relevant facts, no handoff and sales intensity none.
- Persistent one-node change: `Groq - Customer State [GPT-OSS-120B].options.maxTokensToSample=768`. No other model or prompt was changed.
- Cleanup verified in live version `92ef7c24-4cb1-4064-98a6-6b64ef1360fa`: TEMP nodes disabled/restored, direct test edge removed, full connections identical to clean baseline, fail-closed routes intact, no sender, inactive/unpublished.
- Snapshots: `backups/bale_crm_2_t169_customer_state_768_token_cap_pretest_2026-10-13.json`, `backups/bale_crm_2_t169_execution2461_customer_state_768_precleanup_2026-10-13.json`, `backups/bale_crm_2_t169_execution2461_customer_state_768_postcleanup_2026-10-13.json`.
- Next: test Task Generator separately with a synthetic planner output and 768 token budget. Do not generalize this node setting to other Groq nodes without evidence.


## 8.39 T-170 — Task Generator model retry behavior at 768 tokens (Execution 2462; 2026-10-13)

- A direct synthetic Planner output (`SYNTH-T170`) entered Task Generator Agent; its output was disconnected to prevent any retrieval or downstream effects. Only `Groq Chat Model2.options.maxTokensToSample=768` differed from the clean baseline.
- Execution 2462 workflow status was success after retry: the first Groq request failed after 59,996 ms with `Request timed out`, the second run succeeded after 2,054 ms with 385 completion tokens, and Task Generator Agent finished in 67,085 ms.
- The lower token cap did not prevent the first attempt from timing out. No token cap is retained on Groq Chat Model2; original model/temperature parameters are restored. This does not establish a permanent fix for Task Generator latency.
- Output was a valid one-task JSON shape for the sole selected domain but may have normalized the filters lossily (`Model="X"` vs full `Model X`, `Specification="Standard Pressure"` vs the full requested phrase). This deserves a separate exact-field fidelity regression; no prompt was changed in T-170.
- Cleanup verified in live version `93cd467d-ec56-403e-8fe0-a2cab4fa547b`, 72 nodes, inactive/unpublished, zero triggers; TEMP nodes disabled/restored; exact connection set matches clean baseline; customer-state token cap 768 retained; fail-closed outputs 3/5 remain; no sender edge.
- Snapshots: `backups/bale_crm_2_t170_task_generator_token_cap_pretest_2026-10-13.json`, `backups/bale_crm_2_t170_execution2462_task_generator_768_precleanup_2026-10-13.json`, `backups/bale_crm_2_t170_execution2462_task_generator_768_postcleanup_2026-10-13.json`.
- Next: investigate Task Generator's exact filter/mission fidelity on one synthetic input, holding prompt and model configuration fixed.


## 8.40 T-171 — Task Generator preserves a quoted exact name when explicitly instructed (Execution 2463; 2026-10-13)

- Synthetic generic domain inventory_catalog was configured with one allowed filter alias Name, one required selected domain, no relation rules, and no retrieval path execution. TEMP input went directly to Task Generator Agent; output was terminal.
- User message: Find the catalog record with the exact Name "ZX-QUARTZ-731 Alpha Needle". Use the full exact name as a Name filter; do not shorten or normalize it.
- **Execution 2463 PASS (narrow):** Agent finished in 4,130 ms; Groq model in 4,090 ms. It returned one required search task and filters.Name = "ZX-QUARTZ-731 Alpha Needle"; mission also retained the full name. Prompt, model, and temperature were unchanged. No cap was added to Task Generator's Groq node.
- This is not evidence that the name will be extracted as a filter from ordinary phrasing without explicit instructions. T-172 should repeat with the same config and model but a natural request like “Please find the catalog item named ZX-QUARTZ-731 Alpha Needle.”, changing only the user message. Do not modify the prompt unless that controlled comparison demonstrates a consistent contract failure.
- Snapshots: backups/bale_crm_2_t171_task_generator_exact_filter_pretest_2026-10-13.json, backups/bale_crm_2_t171_execution2463_exact_filter_precleanup_2026-10-13.json, backups/bale_crm_2_t171_execution2463_exact_filter_postcleanup_2026-10-13.json.
- Cleanup verified: live version a0f35555-0da5-441f-92d9-f31e788ef997, 72 nodes, inactive/unpublished, zero triggers; TEMP nodes disabled/restored; connection set identical to baseline (90 edges, no missing/extra); Customer State cap 768 retained; Task Generator default cap unconfigured; fail-closed routes intact; Response Guard has no outgoing sender connection. No live I/O, messages, publish or activation.


## 8.41 T-172 — Ordinary wording preserves configured Name filter (Execution 2464; 2026-10-13)

- Reused the same synthetic inventory_catalog fixture as T-171 with one allowed filter alias Name, one required domain, no relation rules, and task type search. Only User_Message changed to ordinary wording: “Please find the catalog item named ZX-QUARTZ-731 Alpha Needle.” No exact/preserve/filtering instruction was included.
- **PASS, narrow:** Execution 2464 completed in 4,257 ms; Task Generator Agent took 2,896 ms and Groq Chat Model2 took 2,721 ms. Returned one required task and filters.Name exactly equaled ZX-QUARTZ-731 Alpha Needle; mission retained the full item name.
- T-171 and T-172 together suggest explicit wording was not required for this simple synthetic exact-name extraction. Do not generalize to arbitrary filter aliases or languages; T-173 will repeat with natural Persian wording and the same unchanged config/prompt/model.
- No prompt, model or temperature change; Task Generator has no explicit token cap; the Customer State 768-token cap remains.
- Snapshots: backups/bale_crm_2_t172_task_generator_ordinary_name_pretest_2026-10-13.json; backups/bale_crm_2_t172_execution2464_ordinary_name_precleanup_2026-10-13.json; backups/bale_crm_2_t172_execution2464_ordinary_name_postcleanup_2026-10-13.json.
- Cleanup/read-back: version be97dbb7-a731-44ef-9917-1fc3f10f1989, 72 nodes, inactive/unpublished, zero triggers; TEMP nodes disabled/restored; graph has 90 edges with zero missing/extra vs baseline; fail-closed routes intact; Response Guard has no outgoing sender connection. No real external I/O, message send, publication or activation.


## 8.42 T-173 — Persian wording preserves the full Latin-script Name filter (Execution 2465; 2026-10-13)

- Reused the same synthetic inventory_catalog one-field Name configuration as T-171/T-172. Only User_Message changed to natural Persian wrapper text: “لطفاً کالای با نام ZX-QUARTZ-731 Alpha Needle رو پیدا کن.” No prompt, model, temperature or domain configuration changed.
- **PASS, narrow:** Execution 2465 completed in 3,795 ms; Task Generator Agent took 3,264 ms and Groq Chat Model2 took 3,180 ms. Output was one required search task, mission “Find product with name ZX-QUARTZ-731 Alpha Needle”, and filters.Name exactly equaled ZX-QUARTZ-731 Alpha Needle.
- Together, T-171 (explicit instruction), T-172 (ordinary English wording) and T-173 (ordinary Persian wrapper around Latin item value) all passed the exact Name filter assertion. T-173 does not test a Persian-script value itself; T-174 will use “مداد آبی ۲۴ عددی ویژه” as the configured item name while keeping the same single allowed alias and unchanged prompt/model.
- Snapshots: backups/bale_crm_2_t173_task_generator_persian_name_pretest_2026-10-13.json; backups/bale_crm_2_t173_execution2465_persian_name_precleanup_2026-10-13.json; backups/bale_crm_2_t173_execution2465_persian_name_postcleanup_2026-10-13.json.
- Cleanup/read-back pass: current version 1c0f2fe7-4377-4c2f-af39-b4c9a9723ddb, 72 nodes, inactive/unpublished, zero triggers; TEMP nodes disabled/restored; all 90 graph edges exactly match T-173 pretest baseline; Customer State token cap 768 remains; Task Generator has no explicit cap; fail-closed routes intact; Response Guard has no outgoing sender connection. No real external I/O, message send, publish or activation.


## 8.43 T-174 — Persian-script Name value preserved in configured filter (Execution 2466; 2026-10-13)

- Reused the same generic inventory_catalog fixture with one allowed filter alias Name and unchanged Task Generator prompt/model/config. Only User_Message changed to ordinary Persian: “لطفاً مداد آبی ۲۴ عددی ویژه رو پیدا کن.”
- **PASS, narrow:** Execution 2466 completed in 2,890 ms; Task Generator Agent took 2,758 ms and Groq Chat Model2 took 2,731 ms. Output contained one required search task and filters.Name exactly equaled “مداد آبی ۲۴ عددی ویژه”; Persian wording and digits were preserved.
- Combined T-171–T-174 results: exact Name filter preserved under explicit English, ordinary English, Persian wrapper around Latin item name, and natural Persian with Persian-script item value. This still covers only a single Name field, not multi-field extraction or full answer-system sign-off.
- Snapshots: backups/bale_crm_2_t174_task_generator_persian_value_pretest_2026-10-13.json; backups/bale_crm_2_t174_execution2466_persian_value_precleanup_2026-10-13.json; backups/bale_crm_2_t174_execution2466_persian_value_postcleanup_2026-10-13.json.
- Cleanup/read-back pass: live version 31b6312a-2630-4629-96c3-7762accacace, 72 nodes, inactive/unpublished, zero triggers; TEMP nodes disabled/restored; 90 edges identical to pretest baseline; Customer State cap 768 retained; Task Generator no explicit cap; fail-closed routes intact; Response Guard no outgoing sender. No real external I/O, messaging, publication or activation.


## 8.44 T-175 — Two configured text filters preserved together (Execution 2467; 2026-10-13)

- Reused the generic synthetic inventory_catalog, adding Category alongside Name as allowed filters and declared field mappings. No relation rules or real retrieval path were present.
- The natural Persian request was “لطفاً مداد آبی ۲۴ عددی ویژه از دسته نوشت‌افزار رو پیدا کن.” Task Generator prompt, Groq model and temperature stayed unchanged.
- **PASS:** Execution 2467 completed in 2,319 ms; Agent took 2,221 ms and model 2,163 ms. One required search task returned both filters unchanged: Name = “مداد آبی ۲۴ عددی ویژه”; Category = “نوشت‌افزار”. Mission also represented both constraints.
- This covers two concurrent textual filter constraints in one synthetic domain. Numeric filters, conflicts and end-to-end execution remain untested by this case.
- Snapshots: backups/bale_crm_2_t175_task_generator_multi_filter_pretest_2026-10-13.json; backups/bale_crm_2_t175_execution2467_multi_filter_precleanup_2026-10-13.json; backups/bale_crm_2_t175_execution2467_multi_filter_postcleanup_2026-10-13.json.
- Cleanup/read-back pass: live version 4bc1cfdd-1840-4dcf-9776-b5cd4071962c, 72 nodes, inactive/unpublished, zero triggers; TEMP nodes disabled, original input/routing restored; exactly 90 edges with zero missing/extra against baseline; Customer State cap 768 retained; Task Generator model remains unmodified; fail-closed routes remain; Response Guard has no sender edge. No real external I/O, sending, activation or publication.


## 8.45 T-176 — Numeric upper-bound emitted as JSON number (Execution 2468; 2026-10-13)

- Synthetic inventory_catalog domain declared two allowed filters: Category and Max_Weight_g. The second alias was configured as a numeric upper bound expressed in grams. The natural Persian request was “لطفاً محصولی از دسته نوشت‌افزار پیدا کن که وزن آن حداکثر ۲۰۰ گرم باشد.”
- **PASS, narrow:** Execution 2468 finished in 4,392 ms; Task Generator Agent took 3,525 ms and Groq model call 3,413 ms. The agent emitted one required search task with Category = “نوشت‌افزار” and Max_Weight_g = 200. The latter was a numeric JSON number, not a quoted string. Mission retained the category and “up to 200 grams” intent.
- Prompt, model (openai/gpt-oss-120b), and temperature (0.1) were unchanged. No real lookup or downstream path was connected.
- Snapshots: backups/bale_crm_2_t176_task_generator_numeric_bound_pretest_2026-10-13.json; backups/bale_crm_2_t176_execution2468_numeric_bound_precleanup_2026-10-13.json; backups/bale_crm_2_t176_execution2468_numeric_bound_postcleanup_2026-10-13.json.
- Cleanup verified at version b485e1a8-6012-4a87-b20c-c3df17bb7d3e, 72 nodes, inactive/unpublished, zero triggers; TEMP nodes disabled/restored; all 90 edges identical to baseline; Customer State cap 768 retained; Task Generator has no explicit cap; fail-closed routes remain; Response Guard has no outgoing sender connection. No real I/O, messages, publication or activation.


## 8.46 T-177 — One task per selected available domain; required/optional roles retained (Execution 2469; 2026-10-13)

- Synthetic request selected required asset_catalog and optional help_catalog. Both were configured and available, each with a Name filter. Message: “لطفاً کالای «دفتر آبی A5» رو پیدا کن و اگر امکان داره راهنمای «ارسال فوری» رو هم بررسی کن.” Task Generator prompt/model/temp were unchanged.
- **PASS for task count, domain and role:** Execution 2469 finished in 2,773 ms; Agent 2,476 ms, model 2,439 ms. Exactly two tasks were returned, no extra domains: asset_catalog / required / Name “دفتر آبی A5”; help_catalog / optional / Name “ارسال فوری”.
- Contract note: the top-level optional_domains array was empty, despite the optional task. Read-only Build Final Tasks inspection shows downstream logic consumes parsed.tasks and uses each task's task_role; it does not read parsed.optional_domains. This has not been shown to affect downstream behavior. Do not patch prompt until the separate array’s intended role is defined.
- Snapshots: backups/bale_crm_2_t177_task_generator_two_domains_pretest_2026-10-13.json; backups/bale_crm_2_t177_execution2469_two_domains_precleanup_2026-10-13.json; backups/bale_crm_2_t177_execution2469_two_domains_postcleanup_2026-10-13.json.
- Cleanup/read-back pass: live version 7316b959-e837-43e1-9aca-33d642ea6991, 72 nodes, inactive/unpublished, zero triggers; TEMP nodes disabled/restored; all 90 edges match baseline; Customer State cap 768 remains; Task Generator unchanged; fail-closed routes intact; Response Guard has no outgoing sender. No real retrieval, writes, sends, publication or activation.


## 8.48 T-178 — Unsupported filter alias omitted; request intent retained in mission (Execution 2470; 2026-10-13)

- Synthetic inventory_catalog config allowed only Name; Category was not in filter_fields, optional_filter_fields, or field_mappings. Request: “لطفاً مداد آبی ۲۴ عددی ویژه از دسته نوشت‌افزار رو پیدا کن.”
- **PASS:** Execution 2470 completed in 2,659 ms; Agent 2,555 ms; model 2,532 ms. Output filters contained only Name = “مداد آبی ۲۴ عددی ویژه”; Category was not fabricated as a filter. Mission retained the category meaning (“from the stationery category”). Prompt, model and temperature unchanged.
- This is one positive negative-control case for one disallowed field alias; it does not cover all malformed or ambiguous constraints.
- Snapshots: backups/bale_crm_2_t178_task_generator_unsupported_filter_pretest_2026-10-13.json; backups/bale_crm_2_t178_execution2470_unsupported_filter_precleanup_2026-10-13.json; backups/bale_crm_2_t178_execution2470_unsupported_filter_postcleanup_2026-10-13.json.
- Cleanup/read-back pass: live version d77e3e9b-8bf9-4a32-afde-9edf13966a1d, 72 nodes, inactive/unpublished, zero triggers; TEMP disabled/restored; 90 graph edges identical to baseline; Customer State 768 cap retained; Task Generator config unchanged; fail-closed routes intact; Response Guard no sender edge. No live I/O or messages.


## 8.49 T-179 — Generic configured relation mapping into target filters (Execution 2471; 2026-10-13)

- Synthetic source domain workshop_catalog was required; target room_catalog was optional. Both were available and configured. Relation rule key workshop_catalog_to_room_catalog contained source workshop name, target-prefixed room_catalog_category, and Related_Workshop; the target allowlist contained Category and Related_Workshop.
- Request: “لطفاً کارگاه «کارگاه نقاشی» و اتاق مرتبط با آن را پیدا کن؛ اتاق از دسته «آموزشی» باشد.”
- **PASS for this configured rule:** Execution 2471 completed in 15,037 ms; Agent 8,563 ms; Groq model 4,471 ms. The required workshop task kept Name = “کارگاه نقاشی”. The optional room task emitted both supported target filters: Category = “آموزشی” and Related_Workshop = “کارگاه نقاشی”; output optional_domains correctly contained room_catalog.
- The input/output uses only a generic synthetic workshop/room catalog. No real lookup was reachable; Task Generator prompt/model/temperature unchanged.
- Snapshots: backups/bale_crm_2_t179_task_generator_relation_mapping_pretest_2026-10-13.json; backups/bale_crm_2_t179_execution2471_relation_mapping_precleanup_2026-10-13.json; backups/bale_crm_2_t179_execution2471_relation_mapping_postcleanup_2026-10-13.json.
- Cleanup/read-back pass: version b48441a1-8c70-41b4-9a2b-66be6feb01b6, 72 nodes, inactive/unpublished, zero triggers; TEMP disabled/restored; all 90 edges identical to baseline; Customer State cap 768 retained; Task Generator has no explicit cap; fail-closed routes intact; Response Guard has no outgoing sender connection. No external I/O, sends, publish or activation.
- Next T-180 tests that an explicit target constraint is not silently overridden by a conflicting configured relation rule.


## 8.50 T-180 — Explicit user Category beats conflicting relation-rule Category (Execution 2472; 2026-10-13)

- Reused synthetic workshop_catalog → room_catalog relation setup from T-179, with a single controlled difference in User_Message: user explicitly requested room Category “آرام”, while the configured relation rule proposed room_catalog_category “آموزشی”. No model, prompt or config changed.
- **PASS for precedence:** Execution 2472 completed in 3,277 ms; Agent 2,827 ms; Groq model 2,767 ms. The optional room_catalog task used Category = “آرام” and preserved Related_Workshop = “کارگاه نقاشی”. It did not let the relation-rule value override the explicit current request. The required workshop task remained Name = “کارگاه نقاشی”.
- Top-level optional_domains was empty in this run, repeating T-177’s discrepancy; T-179 had populated it. Build Final Tasks consumes parsed.tasks only and uses task_role, so downstream impact is not established. No prompt edit made.
- Snapshots: backups/bale_crm_2_t180_task_generator_relation_conflict_pretest_2026-10-13.json; backups/bale_crm_2_t180_execution2472_relation_conflict_precleanup_2026-10-13.json; backups/bale_crm_2_t180_execution2472_relation_conflict_postcleanup_2026-10-13.json.
- Cleanup/read-back pass: live version 5fc77c68-e623-466b-9d5e-927de7f971e2, 72 nodes, inactive/unpublished, zero triggers; TEMP disabled/restored; all 90 baseline edges identical; Customer State cap 768 remains; Task Generator no explicit token cap; fail-closed routes intact; Response Guard disconnected from sender. No real I/O, messages, publication or activation.
- Next T-181 repeats the two-domain optional role scenario without relation rules to isolate whether optional_domains output is inconsistent independently of relation handling.


## 8.51 T-181 — Optional domain list inconsistency reproduced without relation rules (Execution 2473; 2026-10-13)

- Repeated the T-177-style fixture: required asset_catalog and optional help_catalog, both available with Name filters, no relation rules, same user message and unchanged Task Generator prompt/model/temperature. Only synthetic identity/action metadata differed.
- **PASS for tasks, FAIL for top-level output-field consistency:** Execution 2473 completed in 2,343 ms; Agent took 2,274 ms and model 2,242 ms. It returned both correct tasks with task_role required/optional and exact Name values, but optional_domains was empty again. T-177 and T-180 showed the same; T-179 populated the list.
- Read-only Build Final Tasks review confirms downstream consumes parsed.tasks and task_role, not optional_domains, so no downstream issue has been proven. However, the output contract is explicitly declared with optional_domains and its value is inconsistent across otherwise similar examples.
- Decision: a reversible one-prompt-only correction in T-182 will define optional_domains as the ordered, duplicate-free list of emitted task domains whose role is optional. Replay the same fixture with all else fixed.
- Snapshots: backups/bale_crm_2_t181_optional_domains_repeat_pretest_2026-10-13.json; backups/bale_crm_2_t181_execution2473_optional_domains_precleanup_2026-10-13.json; backups/bale_crm_2_t181_execution2473_optional_domains_postcleanup_2026-10-13.json.
- Cleanup/read-back pass: live version 4da5e8e6-8fc7-4991-8020-1d3bd6c98d4c, 72 nodes, inactive/unpublished, zero triggers; TEMP nodes disabled/restored; 90 edges identical; Customer State 768 cap remains; Task Generator unchanged; fail-closed routes intact; Response Guard has no sender connection.


## 8.52 T-182 — Optional-domain list contract fixed and same-fixture regression passed (Execution 2474; 2026-10-13)

- Reproduced output-contract gap in T-177/T-180/T-181: each emitted an optional task but sometimes returned optional_domains=[]. T-179 had returned the optional domain, proving inconsistent behavior.
- Took a prepatch snapshot, then changed only Task Generator Agent.parameters.options.systemMessage by appending the strict OPTIONAL-DOMAIN OUTPUT CONTRACT. It requires optional_domains to be the ordered, duplicate-free list of domains from emitted tasks with task_role="optional", and [] if no optional tasks are emitted. The model, temperature, input expression, connections and other nodes were untouched.
- **Execution 2474 PASS:** same two-domain synthetic fixture as T-181 returned the same required asset_catalog and optional help_catalog tasks, and now returned optional_domains = ["help_catalog"]. Execution 3,800 ms; Agent 3,708 ms; model 3,682 ms.
- Snapshots: backups/bale_crm_2_t182_optional_domains_prompt_prepatch_2026-10-13.json; backups/bale_crm_2_t182_optional_domains_prompt_postpatch_pretest_2026-10-13.json; backups/bale_crm_2_t182_execution2474_optional_domains_fixed_precleanup_2026-10-13.json; backups/bale_crm_2_t182_execution2474_optional_domains_fixed_postcleanup_2026-10-13.json.
- Cleanup/read-back pass: live version aa343a03-4638-4843-9616-298c8b593e02, 72 nodes, inactive/unpublished, zero triggers; TEMP nodes disabled/restored; all 90 edges identical to post-patch pretest; new systemMessage rule persists; Task Generator model/temperature unchanged; Customer State cap 768 retained; fail-closed routes intact; Response Guard remains disconnected from sender. No external I/O, sends, publish or activation.
- Next T-183 checks the strict rule's no-optional control: no optional tasks must yield optional_domains=[].


## 8.53 T-183 — Empty optional_domains retained when no optional task exists (Execution 2475; 2026-10-13)

- Replay used one selected/available required domain asset_catalog with no optional domains and the T-182-patched systemMessage. Only the synthetic input/domain config differed; prompt/model/temperature unchanged.
- **PASS negative control:** Execution 2475 took 1,594 ms; Agent 1,487 ms; model 1,466 ms. Returned exactly one required asset_catalog task with Name = “دفتر آبی A5” and optional_domains = []. No optional task was invented.
- Snapshots: backups/bale_crm_2_t183_optional_domains_empty_control_pretest_2026-10-13.json; backups/bale_crm_2_t183_execution2475_optional_domains_empty_precleanup_2026-10-13.json; backups/bale_crm_2_t183_execution2475_optional_domains_empty_postcleanup_2026-10-13.json.
- Cleanup/read-back pass: version 5ebd54b6-2074-4c02-8275-a03b7d8defd9, 72 nodes, inactive/unpublished, zero triggers; TEMP disabled/restored; all 90 edges identical; T-182 prompt rule retained; model/temperature unchanged; Customer State cap 768 retained; fail-closed routes intact; Response Guard has no outgoing sender.
## 8.54 T-184 — Two optional domains retain order and uniqueness (Execution 2476; 2026-10-13)

- Synthetic selected domains: required `asset_catalog`, optional `help_catalog` then `policy_catalog`. Each was available and configured with a Name filter; no relation rules.
- **PASS:** Execution 2476 ran 2026-10-13T13:41:13.742Z–13:41:16.981Z (3,239 ms). Task Generator Agent took 3,120 ms; Groq model took 3,097 ms. It emitted exactly three valid-JSON tasks in order: asset_catalog / required / Name “دفتر آبی A5”; help_catalog / optional / Name “ارسال فوری”; policy_catalog / optional / Name “بازگشت کالا”. Top-level `optional_domains` was exactly `["help_catalog","policy_catalog"]`; it matched the optional task order and contained no duplicates. No extra task/domain was emitted.
- The input used `User_ID=synthetic-t184` and synthetic business configuration. The TEMP Input was routed directly to Task Generator Agent; its output was terminal, so no relation-filter enforcement, lookups, downstream agents, or external data paths ran. Prompt, model, and temperature were unchanged.
- Snapshots: `backups/bale_crm_2_t184_optional_domains_order_pretest_2026-10-13.json`; `backups/bale_crm_2_t184_execution2476_optional_domains_order_precleanup_2026-10-13.json`; `backups/bale_crm_2_t184_execution2476_optional_domains_order_postcleanup_2026-10-13.json`.
- **Cleanup/read-back PASS:** live version `6dc5baf1-2864-4f52-815c-c13144a55d3f`, updatedAt `2026-10-13T13:42:06.882Z`, 72 nodes, inactive/unpublished, zero triggers; all 90 edges identical to the pretest baseline; TEMP nodes disabled and original code/input route restored; Task Generator rule/model/temperature unchanged; Customer State 768-token cap preserved; fail-closed routes intact; Response Guard disconnected from sender. No real retrieval, Sheets/CRM/Qdrant I/O, sending, publishing, or activation.
- **Next T-185:** duplicate selected-domain normalization. Repeat a generic synthetic three-domain fixture with one or both optional domain names duplicated in Planner output. Verify the existing input projection supplies each available selected domain once to the agent, and the emitted task list and `optional_domains` remain unique and ordered. Change no prompt/model/config; terminal output only.


## 8.55 T-185 — Duplicate selected-domain normalization (Execution 2477; 2026-10-13)

- **Pretest baseline:** version `6dc5baf1-2864-4f52-815c-c13144a55d3f`, 72 nodes, inactive/unpublished, zero triggers and 90 edges. Snapshot: `backups/bale_crm_2_t185_duplicate_domain_selection_pretest_2026-10-13.json`. Snapshot: `backups/bale_crm_2_t185_duplicate_domain_selection_pretest_2026-10-13.json`.
- **Synthetic fixture:** `User_ID=synthetic-t185`; required domains `["asset_catalog"]`; optional domains deliberately repeated as `["help_catalog","help_catalog","policy_catalog","help_catalog","policy_catalog"]`. Synthetic configuration exposed `asset_catalog`, `help_catalog` and `policy_catalog`, each with only a Name filter; no relation rules. TEMP Input went directly to Task Generator Agent and Agent output was terminal.
- **Execution 2477 PASS:** 2026-10-13T14:02:02.419Z–2026-10-13T14:02:05.885Z (3,466 ms). Task Generator Agent 3,120 ms; Groq model call 3,097 ms; token usage 1,049 prompt / 533 completion. Last executed node: Task Generator Agent. Output was valid JSON with exactly three ordered tasks: asset_catalog / required / Name “دفتر آبی A5”; help_catalog / optional / Name “ارسال فوری”; policy_catalog / optional / Name “بازگشت کالا”. `optional_domains` was exactly `["help_catalog","policy_catalog"]`. The upstream projection's Set-based normalization removed duplicate domain selections before the model call; no duplicate tasks/domains were emitted.
- Task Generator prompt, model and temperature were unchanged. No relation-filter node, lookup, downstream agent or external data path ran.
- Pre-cleanup snapshot: `backups/bale_crm_2_t185_execution2477_duplicate_domains_precleanup_2026-10-13.json`. Post-cleanup snapshot: `backups/bale_crm_2_t185_execution2477_duplicate_domains_postcleanup_2026-10-13.json`.
- **Cleanup/read-back PASS:** live version `815ccf87-5056-4010-a652-e50c7b661482`, updatedAt `2026-10-13T14:03:23.639Z`, 72 nodes, inactive/unpublished, zero triggers. The 90 live edges exactly match the pretest snapshot (no missing or extra edge). TEMP nodes disabled; original TEMP Input code and route to Identify Business restored; permanent `Merge3 → Task Generator Agent → Enforce Configured Relation Filters` chain restored. Task Generator Agent settings and prompt match pretest; model remains `openai/gpt-oss-120b` at temperature 0.1 with no dedicated token cap; Customer State 768 cap preserved; fail-closed Switch outputs 3/5 and disconnected Response Guard preserved. No real lookups, Sheets/CRM/Qdrant I/O, messages, publication or activation.
- **Next T-186:** test precedence where a domain appears in both required and optional Planner arrays. With synthetic required `asset_catalog` + `help_catalog`, optional `help_catalog` + `policy_catalog`, verify the duplicate `help_catalog` task resolves once as required and only `policy_catalog` remains in top-level `optional_domains`. Keep prompt/model/config fixed and output terminal.



## 8.56 T-186 — Required/optional overlap precedence (Execution 2478; 2026-10-13)

- Synthetic Planner arrays deliberately overlapped: required `["asset_catalog","help_catalog"]`; optional `["help_catalog","policy_catalog"]`. All three catalog domains had synthetic data sources, retrieval definitions, Name filters and result fields. No relation rules.
- **PASS:** Execution 2478 ran 2026-10-13T14:26:26.727Z–14:26:30.226Z (3,499 ms); Task Generator Agent call completed successfully, Groq model call took 2,697 ms and used 1,049 prompt / 638 completion tokens. Last node: Task Generator Agent. JSON output contained three unique tasks in order: asset_catalog|required / Name “دفتر آبی A5”; help_catalog|required / Name “ارسال فوری”; policy_catalog|optional / Name “بازگشت کالا”. Top-level `optional_domains=["policy_catalog"]`. The overlap was resolved using required-first role assignment in the existing input projection; help_catalog did not produce a duplicate task and did not remain optional.
- TEMP Input connected directly to Task Generator Agent; Agent output was terminal. Only TEMP Input, Task Generator Agent and Groq Chat Model2 ran. No relation enforcement, retrieval, downstream agents, or external data path ran. Task Generator prompt/model/temperature were unchanged.
- Snapshots: `backups/bale_crm_2_t186_required_optional_overlap_pretest_2026-10-13.json`; `backups/bale_crm_2_t186_execution2478_overlap_precleanup_2026-10-13.json`; `backups/bale_crm_2_t186_execution2478_overlap_postcleanup_2026-10-13.json`.
- **Cleanup/read-back PASS:** live version `7bdaa2dc-b5ce-4d4e-b734-c2dda809fae0`, updatedAt `2026-10-13T14:27:21.276Z`, 72 nodes, inactive/unpublished, zero triggers. The 90 edges matched the full pretest baseline with zero missing/extra. Both TEMP nodes disabled, original code and route restored, permanent Merge3 → Task Generator Agent → Enforce Configured Relation Filters chain restored. Agent parameters/prompt and model settings unchanged; Customer State cap 768 retained; fail-closed Switch outputs 3/5 intact; Response Guard disconnected from sender.
- No live lookup, customer data, Sheets/CRM/Qdrant I/O, outbound message, publication or activation.
- **Next T-187:** verify unconfigured selected domains are removed by the input projection before the Agent. Required `asset_catalog, ghost_catalog`; optional `policy_catalog, ghost_catalog`; configure only asset_catalog and policy_catalog. Expected two tasks and `optional_domains=["policy_catalog"]`. Keep prompt/model unchanged and output terminal.



## 8.57 T-187 — Omission of unconfigured selected domains (Execution 2479; 2026-10-13)

- Synthetic Planner plan: required `["asset_catalog","ghost_catalog"]`; optional `["policy_catalog","ghost_catalog"]`. Only asset_catalog and policy_catalog existed in `data_sources` and `domain_configs`.
- **PASS:** captured model input contained `selected_domains` only asset_catalog|required and policy_catalog|optional; `available_domains=["asset_catalog","policy_catalog"]`; ghost_catalog never reached the model. Output JSON contained exactly two tasks: asset_catalog|required with Name filter `دفتر سبز A4`; policy_catalog|optional with Name filter `ضمانت سه‌ماهه`; top-level `optional_domains=["policy_catalog"]`.
- Execution 2479 succeeded at 2026-10-13T14:40:19.173Z–14:40:22.373Z (3,200 ms). Task Generator runtime 3,000 ms; model 2,979 ms; 949 prompt / 604 completion tokens. Task Generator Agent was last executed; no downstream node ran.
- Snapshots: `backups/bale_crm_2_t187_unconfigured_domain_omission_pretest_2026-10-13.json`; `backups/bale_crm_2_t187_unconfigured_domain_omission_precleanup_2026-10-13.json`; `backups/bale_crm_2_t187_execution2479_unconfigured_domain_omission_postcleanup_2026-10-13.json`.
- **Cleanup/read-back PASS:** live version `1add1c7e-6086-447b-83c2-6640c02f8969`, 72 nodes, inactive/unpublished, zero triggers; all 90 edges and all node configurations match the pretest snapshot exactly. TEMP nodes/code/routes restored; Task Generator prompt/model unchanged; Customer State token cap 768, fail-closed Switch outputs and disconnected Response Guard preserved.
- Next T-188: verify that a domain present in configuration but missing all of `retrieval`, `record_id`, and `result_fields` is excluded from available/selected domains before the model call. Use only a synthetic fixture; keep Agent output terminal.

## 8.58 T-188 — Partial domain configuration readiness (Execution 2480; 2026-10-13)

- Synthetic Planner plan: required `["asset_catalog","service_catalog"]`; optional `["policy_catalog"]`. service_catalog existed in both `data_sources` and `domain_configs` and had a declared source, but the domain config had none of `retrieval`, `record_id`, or `result_fields`.
- **PASS:** Execution 2480 ran 2026-10-13T14:48:45.054Z–14:48:47.666Z (2,612 ms). Captured model input contained only asset_catalog|required and policy_catalog|optional; `available_domains=["asset_catalog","policy_catalog"]`. service_catalog was filtered before the model call. Output JSON contained exactly those two tasks; `optional_domains=["policy_catalog"]`.
- Task Generator runtime: 2,526 ms; model runtime: 2,509 ms; 943 prompt / 556 completion tokens. Task Generator Agent was the last node; no downstream node ran.
- Snapshots: `backups/bale_crm_2_t188_partial_domain_config_pretest_2026-10-13.json`; `backups/bale_crm_2_t188_execution2480_partial_domain_config_precleanup_2026-10-13.json`; `backups/bale_crm_2_t188_execution2480_partial_domain_config_postcleanup_2026-10-13.json`.
- **Cleanup/read-back PASS:** version `22ea72d8-bd4c-44ac-bcb2-b2809ba90556`, 72 nodes, 90 edges, inactive/unpublished; all nodes and edges match pretest exactly. TEMP nodes/code/routes restored; prompt/model, Customer State cap 768, fail-closed Switch routes and disconnected Response Guard preserved.
- Next T-189 tests the independent source-presence predicate: `orphan_catalog` has a complete retrieval-ready domain config but no entry in `data_sources` and no `domain_configs.orphan_catalog.source`; expected exclusion before the model call.

## 8.59 T-189 — Retrieval-ready domain without any source declaration (Execution 2481; 2026-10-13)

- Synthetic Planner plan: required `["asset_catalog","orphan_catalog"]`; optional `["policy_catalog"]`. orphan_catalog had record_id, retrieval, filter_fields, result_fields and task_types in domain_configs, but was absent from data_sources and had no `domain_configs.orphan_catalog.source`.
- **PASS:** Execution 2481 ran 2026-10-13T14:53:33.242Z–14:53:35.657Z (2,415 ms). Captured model input contained only asset_catalog|required and policy_catalog|optional, with available_domains limited to those configured source domains. orphan_catalog was excluded before the model call. Output JSON contained exactly those two tasks; `optional_domains=["policy_catalog"]`.
- Task Generator runtime 2,356 ms; model 2,335 ms; 940 prompt / 602 completion tokens. Last node: Task Generator Agent; no downstream node ran.
- Snapshots: `backups/bale_crm_2_t189_source_readiness_pretest_2026-10-13.json`; `backups/bale_crm_2_t189_execution2481_source_readiness_precleanup_2026-10-13.json`; `backups/bale_crm_2_t189_execution2481_source_readiness_postcleanup_2026-10-13.json`.
- **Cleanup/read-back PASS:** version `32a2e7b0-6dff-4e1e-b8ec-bb60fc14c6d4`, 72 nodes / 90 edges, inactive/unpublished; all nodes/edges match pretest exactly. TEMP nodes/code/routes restored; prompt/model, Customer State cap 768, fail-closed Switch routes and disconnected Response Guard preserved.
- Next T-190 tests the positive fallback branch: service_catalog absent from data_sources but present in domain_configs with `source` and complete retrieval configuration; expected to remain available.

## 8.60 T-190 — Configured-source fallback (Execution 2482; 2026-10-13)

- Synthetic plan: required `["asset_catalog","service_catalog"]`, optional `["policy_catalog"]`. service_catalog was omitted from `data_sources` but included in `domain_configs` with `source="synthetic_service_catalog"`, record_id, retrieval, filter_fields, result_fields and task_types.
- **Projection confirmed:** the recorded model prompt input contained `available_domains=["asset_catalog","service_catalog","policy_catalog"]` and selected_domains with asset_catalog|required, service_catalog|required, policy_catalog|optional. This confirms that `domain_configs[domain].source` qualifies as a source when data_sources lacks that domain.
- **End-to-end outcome BLOCKED, not PASS:** execution 2482 ended error at 2026-10-13T14:58:49.666Z (started 14:58:36.695Z). Groq returned `Client network socket disconnected before secure TLS connection was established` after three model subruns. No model output/tasks were produced; therefore actual task emission is not yet verified. No downstream node ran.
- Snapshots: `backups/bale_crm_2_t190_config_source_fallback_pretest_2026-10-13.json`; `backups/bale_crm_2_t190_execution2482_config_source_fallback_precleanup_2026-10-13.json`; `backups/bale_crm_2_t190_execution2482_config_source_fallback_postcleanup_2026-10-13.json`.
- **Cleanup/read-back PASS:** final version `14508a9c-7d5b-45e1-8d78-20c14c39f0cd`, 72 nodes, 90 edges, inactive/unpublished; all nodes/edges exactly match pretest. TEMP nodes/code/routes restored; prompt/model unchanged; Customer State cap 768; fail-closed routes and disconnected Response Guard preserved.
- Next: retry T-190 only after Groq connectivity recovers. Require a complete 3-task output to claim PASS; do not advance to T-191 first.

## 8.61 T-190 retry — Configured-source fallback fully verified (Execution 2483; 2026-10-13)

- The first run (Execution 2482) confirmed source fallback in the model input but was blocked by three Groq TLS failures and produced no tasks. It is retained as a failed attempt, not a test verdict.
- **PASS on retry / Execution 2483:** required `["asset_catalog","service_catalog"]`, optional `["policy_catalog"]`; service_catalog was omitted from data_sources but had `domain_configs.service_catalog.source="synthetic_service_catalog"` and a complete retrieval-ready config.
- Captured input included all three domains in `available_domains`, and selected_domains had asset_catalog|required, service_catalog|required, policy_catalog|optional. The model returned exactly three tasks, with Name filters `دفتر بنفش A4`, `خدمت تنظیم موتور`, and `سیاست گارانتی طلایی`. Top-level `optional_domains=["policy_catalog"]`.
- Execution 2483 ran 2026-10-13T15:25:13.303Z–15:25:36.625Z (23,322 ms); Task Generator runtime 22,518 ms including retries. Groq attempts 1 and 2 failed TLS; attempt 3 succeeded in 4,571 ms (1,018 prompt / 746 completion tokens). Task Generator Agent was last node; no downstream node ran.
- Retry snapshots: `backups/bale_crm_2_t190_retry_execution2483_config_source_fallback_precleanup_2026-10-13.json`; `backups/bale_crm_2_t190_retry_execution2483_config_source_fallback_postcleanup_2026-10-13.json`.
- **Cleanup/read-back PASS:** final version `b2508c58-bcbb-4da2-b093-d8d95cb757f0`, 72 nodes / 90 edges, inactive/unpublished; every node config and edge matches T-190 pretest. TEMP nodes/code/routes restored; prompt/model and Customer State cap 768 unchanged; fail-closed routes and disconnected Response Guard preserved.
- Next T-191 tests `data_sources.<domain>.source_name` while both `data_sources.<domain>.source` and `domain_configs.<domain>.source` are absent.

## 8.62 T-191 — data_sources.source_name fallback (Execution 2484 blocked; retry Execution 2485 PASS; 2026-10-13)

- Synthetic fixture: required `["asset_catalog","service_catalog"]`; optional `["policy_catalog"]`. service_catalog had `data_sources.service_catalog.source_name="synthetic_service_catalog"` only, with no `data_sources.service_catalog.source` and no `domain_configs.service_catalog.source`; domain config had complete retrieval readiness.
- **Attempt 1 / Execution 2484 — BLOCKED:** recorded model input included all three domains and correct roles, but all three Groq calls failed TLS; no output tasks were returned.
- **Retry / Execution 2485 — PASS:** same fixture, no prompt/model change. The first two model subruns failed TLS (3,776 ms and 3,454 ms); the third succeeded in 5,494 ms using 1,023 prompt / 814 completion tokens. Overall execution 24,148 ms, 2026-10-13T16:00:03.570Z–16:00:27.718Z. Last node: Task Generator Agent. Output JSON had exactly three tasks: asset_catalog|required / Name `دفتر بنفش A4`; service_catalog|required / Name `خدمت تنظیم موتور`; policy_catalog|optional / Name `سیاست گارانتی طلایی`. `optional_domains=["policy_catalog"]`.
- Snapshots: original run `backups/bale_crm_2_t191_source_name_fallback_pretest_2026-10-13.json`, `backups/bale_crm_2_t191_execution2484_source_name_fallback_precleanup_2026-10-13.json`, `backups/bale_crm_2_t191_execution2484_source_name_fallback_postcleanup_2026-10-13.json`; retry `backups/bale_crm_2_t191_retry_pretest_2026-10-13.json`, `backups/bale_crm_2_t191_retry_precleanup_2026-10-13.json`, `backups/bale_crm_2_t191_retry_execution2485_precleanup_2026-10-13.json`, `backups/bale_crm_2_t191_retry_execution2485_postcleanup_2026-10-13.json`.
- **Cleanup/read-back PASS:** final version `5fc366f7-0175-4a4a-8e06-1ab1c0f4cbe1`, updatedAt `2026-10-13T16:01:17.341Z`, 72 nodes / 90 edges, inactive/unpublished. Every edge and all node configurations match the retry pretest baseline. TEMP nodes disabled; original code/routes restored; permanent Merge3 → Task Generator → Enforce Configured Relation Filters restored. Prompt/model unchanged; Customer State cap 768; fail-closed Switch outputs 3/5 and disconnected Response Guard preserved.
- **Next T-192:** test the direct `data_sources[domain].source` fallback. service_catalog must have `data_sources.service_catalog.source="synthetic_service_catalog"` only, with no source_name and no `domain_configs.service_catalog.source`, while remaining retrieval-ready. Expect the same three-task output and `optional_domains=["policy_catalog"]`.


## 8.63 T-192 — data_sources.source fallback (Execution 2486; 2026-10-13)

- Synthetic plan: required `["asset_catalog","service_catalog"]`, optional `["policy_catalog"]`. `data_sources.service_catalog` contained only `source="synthetic_service_catalog"`; it had no `source_name`. `domain_configs.service_catalog` had complete retrieval readiness but no `source`.
- **PASS:** Execution 2486 ran 2026-10-13T16:07:18.074Z–16:07:30.581Z (12,507 ms). The model input preserved all three selected domains with roles asset|required, service|required, policy|optional. Groq attempt 1 failed TLS (4,011 ms); attempt 2 succeeded (3,017 ms; 1,023 prompt / 673 completion tokens).
- Output JSON contained exactly three tasks: asset_catalog|required with Name `دفتر نارنجی A4`; service_catalog|required with Name `خدمت سرویس دوره‌ای`; policy_catalog|optional with Name `سیاست ضمانت طلایی`. Top-level `optional_domains=["policy_catalog"]`. Last executed node: Task Generator Agent.
- Snapshots: `backups/bale_crm_2_t192_data_sources_source_fallback_pretest_2026-10-13.json`; `backups/bale_crm_2_t192_execution2486_data_sources_source_precleanup_2026-10-13.json`; `backups/bale_crm_2_t192_execution2486_data_sources_source_postrun_precleanup_2026-10-13.json`; `backups/bale_crm_2_t192_execution2486_data_sources_source_postcleanup_2026-10-13.json`.
- **Cleanup/read-back PASS:** final version `f9d5c552-0b58-4540-a09a-99d4416bf10f`, updatedAt `2026-10-13T16:08:02.198Z`, 72 nodes / 90 edges, inactive/unpublished; full graph and all node configs match pretest exactly. TEMP nodes/code/routes restored; prompt/model unchanged; Customer State cap 768; Switch outputs 3/5 fail-closed; Response Guard disconnected.
- Next T-193 tests blank source values: source_name and source both empty strings, config.source absent; expected service_catalog excluded before model input.

## 8.64 T-193 — Empty source values do not satisfy source gate (Execution 2487; 2026-10-13)

- Synthetic Planner: required `["asset_catalog","service_catalog"]`; optional `["policy_catalog"]`. service_catalog had a complete retrieval-ready config and a data_sources entry with `source_name=""` and `source=""`, with no `domain_configs.service_catalog.source`.
- **PASS:** Execution 2487 ran 2026-10-13T16:10:53.834Z–16:10:57.397Z (3,563 ms). Because both source strings were empty/falsy, service_catalog was omitted from the model input. Output JSON contained exactly asset_catalog|required (Name `دفتر نقره‌ای A4`) and policy_catalog|optional (Name `سیاست گارانتی طلایی`); `optional_domains=["policy_catalog"]`. Task Generator runtime 3,386 ms; 950 prompt / 655 completion tokens.
- Snapshots: `backups/bale_crm_2_t193_empty_source_truthiness_pretest_2026-10-13.json`; `backups/bale_crm_2_t193_execution2487_empty_source_truthiness_precleanup_2026-10-13.json`; `backups/bale_crm_2_t193_execution2487_empty_source_truthiness_postrun_precleanup_2026-10-13.json`; `backups/bale_crm_2_t193_execution2487_empty_source_truthiness_postcleanup_2026-10-13.json`.
- **Cleanup/read-back PASS:** final version `ba6e8db3-af24-45ad-87aa-4e5fd8cc36e8`, 72 nodes / 90 edges, inactive/unpublished; all graph edges and node configs equal pretest. TEMP nodes/code/routes restored; prompt/model unchanged; Customer State cap 768; fail-closed Switch routes intact; Response Guard disconnected.
- Next T-194 verifies the source-ready domain with only `record_id` as the readiness marker; current projection predicate treats `dc.record_id` as sufficient because the readiness check uses OR.


## 8.65 T-194 — record_id-only readiness marker (Execution 2488; 2026-10-13)

- Synthetic plan: required `["asset_catalog","service_catalog"]`, optional `["policy_catalog"]`. service_catalog had a nonempty `data_sources.service_catalog.source_name="synthetic_service_catalog"`; its domain config contained `record_id="Service_ID"`, filter_fields and task_types, but no retrieval, result_fields or config.source.
- **PASS:** Execution 2488 ran 2026-10-13T16:14:21.154Z–16:14:34.806Z (13,652 ms). The current availability predicate `dc.retrieval || dc.record_id || dc.result_fields` admitted the domain via record_id. Output contained exactly three tasks: asset_catalog|required (Name `دفتر فیروزه‌ای A4`), service_catalog|required (Name `خدمت تنظیم فرمان`), and policy_catalog|optional (Name `سیاست ضمانت طلایی`). `optional_domains=["policy_catalog"]`.
- Groq attempt 1 failed TLS (3,895 ms); attempt 2 succeeded (4,681 ms; 1,004 prompt / 645 completion tokens). Task Generator Agent was last node; no downstream nodes ran.
- Snapshots: `backups/bale_crm_2_t194_record_id_readiness_pretest_2026-10-13.json`; `backups/bale_crm_2_t194_execution2488_record_id_only_precleanup_2026-10-13.json`; `backups/bale_crm_2_t194_execution2488_record_id_only_postrun_precleanup_2026-10-13.json`; `backups/bale_crm_2_t194_execution2488_record_id_only_postcleanup_2026-10-13.json`.
- **Cleanup/read-back PASS:** final version `48d0613d-8ccc-4e96-bd5b-7eb4a4dcc590`, 72 nodes / 90 edges, inactive/unpublished; all node configs and graph connections exactly match pretest. TEMP nodes/code/routes restored; prompt/model unchanged; Customer State cap 768; fail-closed Switch outputs and disconnected Response Guard preserved.
- Next T-195 tests the retrieval-only branch of the readiness predicate, with record_id and result_fields both absent.

## 8.66 T-195 — Retrieval-only readiness marker (Execution 2489; 2026-10-13)

- Synthetic plan: required `["asset_catalog","service_catalog"]`; optional `["policy_catalog"]`. service_catalog had nonempty `data_sources.service_catalog.source_name="synthetic_service_catalog"`; its domain config had `retrieval:{mode:"synthetic_search"}`, filter_fields and task_types, but no record_id, result_fields or config.source.
- **Projection confirmed from recorded model messages:** every one of the three Groq subruns received `available_domains=["asset_catalog","service_catalog","policy_catalog"]` and selected_domains asset_catalog|required, service_catalog|required, policy_catalog|optional. The retrieval-only marker admitted service_catalog.
- **End-to-end blocked, not PASS:** Execution 2489 ran 2026-10-13T16:17:33.231Z–16:17:53.457Z (20,226 ms) and ended error. All three Groq subruns failed TLS (3,373 ms, 3,401 ms, 3,361 ms) before output tasks were returned. No task JSON was produced; no downstream node ran.
- Snapshots: `backups/bale_crm_2_t195_retrieval_only_readiness_pretest_2026-10-13.json`; `backups/bale_crm_2_t195_execution2489_retrieval_only_precleanup_2026-10-13.json`; `backups/bale_crm_2_t195_execution2489_retrieval_only_postrun_precleanup_2026-10-13.json`; `backups/bale_crm_2_t195_execution2489_retrieval_only_postcleanup_2026-10-13.json`.
- **Cleanup/read-back PASS:** version `b2de8a35-be17-4e66-a974-f616b4d0fd1f`, 72 nodes / 90 edges, inactive/unpublished; all node configurations and graph edges match pretest exactly. TEMP nodes/code/routes restored; prompt/model unchanged; Customer State cap 768; fail-closed Switch outputs and disconnected Response Guard preserved.
- Next action: retry the same T-195 fixture only after Groq TLS stabilizes. Do not change the predicate/prompt and do not proceed to T-196 before a valid three-task output.
