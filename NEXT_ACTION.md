# NEXT ACTION — T-245: conflicting aliases must fail closed

## Latest state — T-244 PASS and cleanup verified (Execution 2555; 2026-10-14)

- Enforcer canonicalized mixed-case aliases and collapsed `Related_Product` + `related_product` when their values normalized identically; category/car explicit values were preserved. PASS 14/14.
- Cleanup PASS at live version `f8f83667-013a-4493-a223-65afb1e741c9`, inactive/unpublished, 72 nodes / 90 edges, exact node/connection parity with T-243 baseline, TEMP disabled and original code/routes restored.
- Evidence: `backups/bale_crm_2_t244_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t244_preexecution_case_insensitive_alias_2026-10-14.json`; `backups/bale_crm_2_t244_execution2555_precleanup_2026-10-14.json`; `backups/bale_crm_2_t244_execution2555_postcleanup_2026-10-14.json`.

## T-245 hypothesis

When two filter keys canonicalize to the same allowed alias but have different normalized values, Enforcer must throw a clear conflict error and must not silently keep one value or proceed to downstream work. The current code already contains this guard; T-245 verifies it behaviorally.

## T-245 controlled test

1. Read live workflow and T-244 post-cleanup snapshot. Require live version `f8f83667-013a-4493-a223-65afb1e741c9`, 72 nodes / 90 edges, inactive/unpublished, TEMP disabled, latest execution 2555, and no T-245 execution.
2. Reuse the existing TEMP harness and the same synthetic service task. Change exactly one fixture value: `Related_Product="قطعه مرتبط Z9"`, while canonical `related_product="قطعه مرتبط D2"` remains. Leave Category, Car, domain configs, Enforcer code and graph logic untouched.
3. Route TEMP input → Merge3 → Enforcer only; keep Enforcer output terminal. Expected: execution fails at Enforcer with a conflict message for `service_catalog` alias `related_product`; no CRM/search/retrieval/integration node runs. A clear expected failure counts as PASS for the fail-closed contract.
4. Save the full pre-execution snapshot and raw error evidence before cleanup. Restore exact T-244 baseline code/routes and disable both TEMP nodes. Require 72 nodes / 90 connections, exact node/connection parity including If.main order, inactive/unpublished and guards intact; save post-cleanup snapshot. Do not edit production code unless the assertion fails.
