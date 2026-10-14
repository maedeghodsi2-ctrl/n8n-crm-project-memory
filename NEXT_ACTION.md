# NEXT ACTION — T-247: zero-width and repeated-whitespace normalization

## Latest state — T-246 PASS and cleanup verified (Execution 2557; 2026-10-14)

- Arabic Yeh U+064A and Persian Yeh U+06CC variants normalized to equivalent values; Enforcer collapsed the duplicate aliases and preserved the canonical value. PASS 13/13.
- Cleanup PASS at version `1527061f-fd49-4ae4-bec7-b54ce67bd8a0`, inactive/unpublished, 72 nodes / 90 edges, exact node/connection parity with T-245 baseline, TEMP disabled and original code/routes restored.
- Evidence: `backups/bale_crm_2_t246_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t246_preexecution_unicode_alias_equivalence_2026-10-14.json`; `backups/bale_crm_2_t246_execution2557_precleanup_2026-10-14.json`; `backups/bale_crm_2_t246_execution2557_postcleanup_2026-10-14.json`.

## T-247 hypothesis and controlled fixture

The remaining normalization transformations explicitly coded in Enforcer include replacing zero-width characters with spaces, collapsing repeated whitespace, and trimming. T-247 checks that these transformations also permit equivalent duplicate values.

- Reuse the same synthetic one-task TEMP → Merge3 → Enforcer harness.
- Canonical `related_product="قطعه یدکی D2"`; alias `Related_Product="قطعه\u200B یدکی   D2"` (zero-width space plus repeated whitespace). These should normalize identically.
- Leave Category, Car, domain config, Enforcer code and graph logic unchanged.
- Expected: successful Enforcer output with exactly canonical `related_product`, `category`, `car` keys, canonical related_product value retained and no duplicate/unsupported keys.
- Save pretest and pre-execution snapshots, check latest execution before launch, capture output before cleanup, and restore exact T-246 baseline (72 nodes / 90 edges, inactive/unpublished, TEMP disabled, exact graph order/parity). No production code edit unless the test fails.
