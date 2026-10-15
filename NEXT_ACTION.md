# NEXT ACTION — T-249: case-insensitive target-prefixed relation-key mapping

## Status — BLOCKED before staging: n8n MCP read operations failing internally (2026-10-14)

T-248 is the last verified live checkpoint: version `f9241767-8092-47a8-a445-49dc039d3dec`, 72 nodes / 90 edges, inactive/unpublished, TEMP disabled. The persisted T-249 pretest snapshot records no prior T-249 execution, but current live state/history could not be reread because `get_workflow_details`, `search_executions`, and `search_workflows` returned internal tool errors. No workflow writes or executions were attempted.

Exact fixture blueprint: `backups/bale_crm_2_t249_fixture_blueprint_2026-10-14.json`.

## T-249 hypothesis and controlled test

The existing `mapRuleFieldToAlias` lowercases the field key and target-domain prefix before matching the allowed alias. Test this branch with a synthetic service task containing only explicit `related_product="قطعه مرتبط D2"`, and one applicable relation rule with uppercase target-prefixed constraint keys `SERVICE_CATALOG_CATEGORY="سرویس عمومی"` and `SERVICE_CATALOG_CAR="مدل X7"`.

Expected: Enforcer adds canonical `category="سرویس عمومی"` and `car="مدل X7"`, preserves `related_product="قطعه مرتبط D2"`, emits no uppercase/raw rule keys or unsupported fields, and stops before downstream work. Do not change Enforcer code unless this test fails.

## Resume protocol

1. Retry `get_workflow_details` and `search_executions` for workflow `5JoiNHqrA5YFLnYS`. The saved snapshot is only a baseline reference, not proof of present live state.
2. Confirm no new execution since 2559 and that live still matches the clean baseline: version `f9241767-8092-47a8-a445-49dc039d3dec`, 72 nodes / 90 edges, inactive/unpublished, TEMP disabled and baseline routes restored.
3. If reads work and baseline matches, stage only the saved synthetic fixture in the existing TEMP → Merge3 (inputs 0 and 1) → Enforcer harness; disconnect the normal TEMP route and Enforcer downstream route; save a full pre-execution snapshot and re-read fixture, code, routes and execution history before executing.
4. Save actual input/output evidence, then restore exact T-249 baseline and verify full node/connection parity, If.main order, 72 nodes / 90 edges, TEMP disabled, inactive/unpublished, Switch outputs 3 and 5 fail-closed, and Response Guard outbound disconnected.
5. If live reads still fail, stop before any write/run and keep the workflow unchanged.