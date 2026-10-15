# NEXT ACTION — T-253 (T-252 PASS; cleanup verified)

## Latest verified state

- T-251 exposed a scoring bug: an unsupported target-prefixed field whose value occurred in `User_Message` could affect relation-candidate ranking. T-251 was **PARTIAL FAIL, 8/9** (Execution 2563).
- T-252 applied the one-line allowlist check in the scoring branch and reran the exact T-251 fixture. **PASS, 9/9** (Execution 2564).
- Clean state: workflow `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`, version `31a30411-4be3-4013-84bd-9364c4c9f818`; inactive/unpublished, zero triggers, 72 nodes, 90 total edges; both TEMP nodes disabled. Exact connection parity with the clean T-250 baseline; only Enforcer code differs by the intended scoring guard.
- Evidence is recorded in the T-251/T-252 snapshot files listed in `CURRENT_STATE.md` and `SESSION_LOG.md`.

## T-253 candidate — inspect unsupported filters already present in `task.filters`

Hypothesis to test, not yet executed: Enforcer may leave an unsupported filter that was already present in upstream task output, because its canonicalization loop currently continues when no configured alias matches. Before staging, inspect `TEST_INDEX.md` and current live code to ensure this exact behavior is not already covered. If uncovered, use one synthetic unsupported task-filter key with known valid filters retained, a fresh full pretest snapshot, and the terminal TEMP → Merge3 → Enforcer harness. Do not change code unless actual output proves the behavior fails the intended contract.

## Project-finalization count

No finite total test count or global acceptance checklist is defined in the current project docs. Keep test scope incremental; do not infer that T-253 is the final test. A project-wide closeout should only be estimated after its acceptance gates are explicitly defined.

---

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
