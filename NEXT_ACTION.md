# NEXT ACTION — T-248: NFKC compatibility normalization of full-width Latin/numeric characters

## Latest state — T-247 PASS; zero-width/repeated whitespace aliases normalize equivalently (Execution 2558; 2026-10-14)

- `Related_Product="قطعه​ یدکی   D2"` normalized equal to `related_product="قطعه یدکی D2"`. PASS 13/13.
- Cleanup PASS at version `d2199fab-c524-4a3a-a125-72feb3c27ec3`, inactive/unpublished, 72 nodes / 90 edges, exact T-246 node/connection parity, TEMP disabled and original routes/code restored.
- Evidence: `backups/bale_crm_2_t247_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t247_preexecution_zero_width_whitespace_2026-10-14.json`; `backups/bale_crm_2_t247_execution2558_precleanup_2026-10-14.json`; `backups/bale_crm_2_t247_execution2558_postcleanup_2026-10-14.json`.

## T-248 hypothesis and test

Enforcer's `normalize` applies NFKC before alias-conflict comparison. Verify compatibility normalization by using `related_product="قطعه یدکی D2"` and `Related_Product="قطعه یدکی Ｄ２"` (full-width U+FF24/U+FF12 for D2). Both should normalize equivalently, collapse into one canonical alias and preserve the existing canonical key value.

Reuse the existing direct TEMP → Merge3 → Enforcer harness. Change only the two values that form the test's equivalent alias pair; leave category, car, configs, Enforcer code and routing logic unchanged. Expected output: exactly canonical `related_product`, `category`, `car` keys, no raw case variants, original canonical value preserved, and no downstream nodes.

Save the clean pretest and full pre-execution snapshots after checking execution history. Capture output before cleanup; restore exact T-247 baseline and verify 72 nodes / 90 edges, exact node/connection parity including If.main order, inactive/unpublished, TEMP disabled and guards intact.
