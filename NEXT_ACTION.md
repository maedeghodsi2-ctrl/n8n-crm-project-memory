# NEXT ACTION — T-229: test the existing relation-filter enforcement stage

## Latest state — T-228 partial pass; Task Generator drops mapped relation category/car; cleanup verified (Execution 2539; 2026-10-14)

- T-228 called Task Generator directly with a synthetic `service_catalog|required` payload and `request_kind="service_request"`. Actual model input included relation rule category `سرویس عمومی`, car `مدل X7`, allowed mappings, explicit related_product `قطعه مرتبط D2`, and conflicting relation default `کالای نمونه C1`.
- **12/14 assertions passed:** one service task, correct role, explicit related_product and empty optional_domains; category and car were omitted. This was reproduced without Planner/Merge3, so the immediate emission defect is inside Task Generator.
- Cleanup PASS at `51e96e7f-7590-4048-95ef-b202664e4946`, inactive/unpublished, 72 nodes / 90 edges, exact graph parity with T-227 baseline and TEMP nodes disabled/original routes restored.
- Evidence: `backups/bale_crm_2_t228_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t228_preexecution_task_generator_relation_filter_isolation_2026-10-14.json`; `backups/bale_crm_2_t228_execution2539_precleanup_2026-10-14.json`; `backups/bale_crm_2_t228_execution2539_postcleanup_2026-10-14.json`.

## T-229 hypothesis

An existing code node, `Enforce Configured Relation Filters`, is already directly downstream of Task Generator. Its code maps only allowed target aliases and currently selects a relation rule when `ruleScore` finds at least one rule value within normalized current message + task mission + filters. Under this fixture the explicit related_product `قطعه مرتبط D2` conflicts with the rule's default `کالای نمونه C1`; category/car values do not appear in the user message/Task Generator output. The candidate score may therefore be zero, preventing the existing deterministic enforcer from restoring category/car.

## T-229 execution plan

1. Re-read the live version, recent execution history, and T-228 cleanup snapshot; verify 72 nodes / 90 edges, inactive/unpublished, TEMP disabled and no T-229 execution. Save a full pretest snapshot.
2. Reuse the same synthetic service-only fixture and current approved prompts/models. Wire TEMP input to Planner and Merge3 input 0; keep Planner → Merge3 input 1, Merge3 → Task Generator and Task Generator → Enforcer. Disconnect only Enforcer → Merge4 so Enforcer output is terminal. No retrieval/integration downstream nodes may run.
3. Assert Planner output, Task Generator output, and Enforcer output independently. In particular, verify whether Enforcer adds `category="سرویس عمومی"` and `car="مدل X7"` while preserving explicit `related_product="قطعه مرتبط D2"` without taking the conflicting default `کالای نمونه C1`.
4. Do not edit code or prompts in T-229. If the enforcer fails to apply the non-conflicting target constraints, record its exact candidate-selection evidence and make one separate generic code-node change only in a later test.
5. Save pre-cleanup evidence, restore original TEMP code/routes and Enforcer → Merge4, disable TEMP nodes, verify 72 nodes / 90 edges and exact parity except the approved Planner prompt changes.

No real CRM/Sheets/Qdrant I/O, external messages, new nodes, activation or publication.
