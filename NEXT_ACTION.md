# NEXT ACTION — T-251 (T-250 PASS; clean baseline restored)

## Latest state — T-250 PASS and cleanup verified (Execution 2562; 2026-10-15)

- Single fixture delta from exact T-249 blueprint: added `SERVICE_CATALOG_UNRECOGNIZED_FIELD="SHOULD_NOT_APPEAR"` to the existing relation rule; all known values and other fixture settings were preserved.
- PASS 9/9 checks. Enforcer emitted exactly one `service_catalog|required` task, preserving explicit `related_product="قطعه مرتبط D2"` and canonical `category="سرویس عمومی"`, `car="مدل X7"`; unknown field and all unsupported filters were absent.
- Execution 2562 succeeded; only TEMP Trigger/Input, Merge3 and Enforcer ran; Enforcer terminal. No retrieval/integration or external side effects. No code change needed.
- Cleanup PASS at `3aed1ccf-1821-4c89-b9ee-3d469b1c24dc`: inactive/unpublished, 72 nodes, triggerCount=0, both TEMP nodes disabled, original fixture code/routes restored, exact canonical node/connection parity with T-249 clean baseline, fail-closed Switch outputs 3/5 and disconnected Response Guard output preserved.
- Evidence: `backups/bale_crm_2_t250_pretest_live_snapshot_2026-10-15.json`; `backups/bale_crm_2_t250_execution2562_precleanup_2026-10-15.json`; `backups/bale_crm_2_t250_execution2562_postcleanup_2026-10-15.json`.

## T-251 guidance

Before choosing the next test, inspect current live workflow and recent executions plus the existing test index/design. Select one generic, minimal hypothesis not already covered by T-243/T-250; preserve one-variable isolation, synthetic-only data, a fresh full snapshot before any mutation, terminal Enforcer harness, raw execution evidence, cleanup, and exact graph parity. Do not change Enforcer code unless a test demonstrates a failure.

---

# NEXT ACTION — T-250: reject unsupported target-prefixed relation fields

## Latest state — T-249 PASS and cleanup verified (Execution 2561; 2026-10-14)

- Exact saved synthetic T249 fixture ran as Execution 2561. Uppercase target-prefixed `SERVICE_CATALOG_CATEGORY` and `SERVICE_CATALOG_CAR` mapped to canonical `category` and `car`; explicit `related_product="قطعه مرتبط D2"` was preserved. All 10 fixture-blueprint assertions passed. Execution stopped at Enforce Configured Relation Filters; no downstream node ran.
- An earlier related Execution 2560 used stale T244 identity in its fixture. Its matching alias output is separately recorded, but it is not used as the official T249 result.
- Cleanup PASS at version `8a74984b-7325-45ec-9ab0-0aec92476c37`: inactive/unpublished, 72 nodes / 90 edges, exact node and connection parity with clean baseline, TEMP disabled, original TEMP code and routes restored, If.main order restored, Switch outputs 3 and 5 fail-closed, Response Guard outbound disconnected.
- Snapshots: `backups/bale_crm_2_t249_resume_pretest_clean_snapshot_2026-10-14.json`; `backups/bale_crm_2_t249_preexecution_case_insensitive_target_prefix_2026-10-14.json`; `backups/bale_crm_2_t249_execution2561_precleanup_2026-10-14.json`; `backups/bale_crm_2_t249_execution2561_postcleanup_2026-10-14.json`.

## T-250 hypothesis and single-variable test

T-249 shows supported uppercase target-prefixed keys map correctly. Next test the fail-closed side of the same generic mapping: one unsupported target-prefixed key such as `SERVICE_CATALOG_UNRECOGNIZED_FIELD="SHOULD_NOT_APPEAR"` should be ignored rather than injected as a filter, while known keys and the explicit `related_product` remain intact.

- Fixture: exact T249 synthetic service task, with the same allowed filter fields and explicit `related_product="قطعه مرتبط D2"`; add one unsupported uppercase target-prefixed rule key only.
- Expected: exactly one `service_catalog|required` task; preserve `related_product`; add canonical `category` and `car` only if their configured rule values remain present in this test fixture; no `SERVICE_CATALOG_UNRECOGNIZED_FIELD` or any unsupported key in output. The strongest isolation is to keep the T249 category/car values and add the unknown key as the sole fixture delta.
- No Enforcer code change unless this test disproves fail-closed behavior.
- Before staging, reread live workflow `5JoiNHqrA5YFLnYS` and executions; require current version `8a74984b-7325-45ec-9ab0-0aec92476c37`, 72 nodes / 90 edges, inactive/unpublished and both TEMP nodes disabled. Save a fresh full pretest snapshot, then use only the existing TEMP → Merge3 inputs 0/1 → Enforcer terminal harness.
- Save full actual input/output evidence before cleanup. Restore exact clean baseline and verify node/connection parity, `If.main` order, both TEMP nodes disabled, 72 nodes / 90 edges, inactive/unpublished, Switch outputs 3/5 fail-closed, and Response Guard outbound disconnected. If the live state or execution history differs, stop and reconcile before any change.
