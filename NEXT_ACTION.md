# NEXT ACTION — T-246: Unicode/whitespace-equivalent duplicate aliases

## Latest state — T-245 PASS; conflicting aliases fail closed and cleanup verified (Execution 2556; 2026-10-14)

- Conflicting `Related_Product="قطعه مرتبط Z9"` and `related_product="قطعه مرتبط D2"` caused the expected Enforcer error instead of silently choosing one. PASS 6/6.
- Cleanup PASS at live version `2f1d5039-100a-4398-8e21-24762c05e851`, inactive/unpublished, 72 nodes / 90 edges, exact T-244 node/connection parity, TEMP disabled and original routes/code restored.
- Evidence: `backups/bale_crm_2_t245_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t245_preexecution_conflicting_aliases_2026-10-14.json`; `backups/bale_crm_2_t245_execution2556_precleanup_2026-10-14.json`; `backups/bale_crm_2_t245_execution2556_postcleanup_2026-10-14.json`.

## T-246 hypothesis and one-variable fixture

T-244 proved same-value aliases collapse; T-245 proved truly conflicting values fail closed. T-246 checks the boundary between those behaviors: two byte-different values that normalize to the same value must be treated as equivalent and not throw.

- Reuse the direct TEMP → Merge3 → Enforcer harness; keep Enforcer terminal.
- Keep `related_product="قطعه یدکی D2"` (Persian Yeh U+06CC) as the canonical key's value. Set only `Related_Product="قطعه يدکی D2"` (Arabic Yeh U+064A), with identical remaining words; this single field value differs before normalization but should normalize to the same string. Keep Category, Car, domain config, prompt, Enforcer code and graph logic unchanged.
- Expected: execution succeeds; output has exactly canonical `related_product`, `category`, `car` keys; no `Related_Product` duplicate remains; canonical value `قطعه یدکی D2` is preserved; no downstream retrieval/integration runs.
- Save the full pretest and pre-execution snapshots, check execution history first, then capture raw output before cleanup. Restore exact T-245 clean baseline; require 72 nodes / 90 connections, exact node/connection parity including If.main order, inactive/unpublished and TEMP disabled. Do not edit Enforcer code unless the assertion fails.
