# NEXT ACTION — T-249: case-insensitive target-prefixed relation-key mapping

## Latest state — T-248 PASS; NFKC full-width aliases collapse; cleanup verified (Execution 2559; 2026-10-14)

- `Related_Product="قطعه یدکی Ｄ２"` normalized to the canonical `related_product="قطعه یدکی D2"`. PASS 13/13.
- Cleanup PASS at version `f9241767-8092-47a8-a445-49dc039d3dec`, inactive/unpublished, 72 nodes / 90 edges, exact T-247 node/connection parity, TEMP disabled and original code/routes restored.
- Evidence: `backups/bale_crm_2_t248_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t248_preexecution_nfkc_fullwidth_alias_2026-10-14.json`; `backups/bale_crm_2_t248_execution2559_precleanup_2026-10-14.json`; `backups/bale_crm_2_t248_execution2559_postcleanup_2026-10-14.json`.

## T-249 hypothesis and controlled test

The existing `mapRuleFieldToAlias` lowercases the field key and target-domain prefix before matching the allowed alias. Test this branch directly with a prebuilt synthetic service task containing only explicit `related_product="قطعه مرتبط D2"`, and one applicable relation rule whose constraint keys are uppercase `SERVICE_CATALOG_CATEGORY` and `SERVICE_CATALOG_CAR`. Their values should map to allowed aliases `category` and `car`.

Expected: Enforcer adds the two configured target constraints as canonical `category` and `car`, preserves explicit `related_product`, emits no uppercase/raw rule keys or unsupported fields, and stops before downstream work. Do not change Enforcer code unless this test fails.

Before staging, read the live T-248 baseline, check that no T-249 execution exists, and save the full pretest snapshot. Reuse only the existing TEMP → Merge3 → Enforcer harness. Save full pre-execution and pre-cleanup evidence, then restore exact T-248 baseline and verify 72 nodes / 90 connections, exact If.main order and graph parity, inactive/unpublished, TEMP disabled, and guards intact.
