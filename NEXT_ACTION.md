# NEXT ACTION — T-244: Enforcer case-insensitive alias canonicalization

## Latest state — T-243 PASS; unsupported relation fields are filtered out; cleanup complete (Execution 2554; 2026-10-14)

- The winning relation candidate supplied allowed category/car constraints plus unsupported `service_catalog_unmapped="غیرمجاز Q8"`; two lower candidates had only related_* signals.
- PASS 23/23. Enforcer kept explicit `related_product="قطعه مرتبط D2"`, applied winner category/car, and excluded both `service_catalog_unmapped` and any invented `unmapped` alias.
- Cleanup PASS at `014897f4-dc78-4bb4-83f8-83eada5b58b6`, inactive/unpublished, 72 nodes / 90 edges, exact baseline parity with T-242, TEMP disabled and original routes restored.
- Evidence: `backups/bale_crm_2_t243_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t243_preexecution_relation_alias_allowlist_2026-10-14.json`; `backups/bale_crm_2_t243_execution2554_precleanup_2026-10-14.json`; `backups/bale_crm_2_t243_execution2554_postcleanup_2026-10-14.json`.

## Hypothesis

The existing Enforcer canonicalizes filter keys case-insensitively against the target domain's allowed aliases and collapses duplicate variants when values normalize identically. Test this branch directly with synthetic input: mixed-case `Related_Product`, `Category` and `Car` aliases plus a duplicate canonical `related_product` carrying the same normalized value. It should return canonical keys only, preserve values, and not add any disallowed key.

## Plan

1. Read live workflow and T-243 post-cleanup snapshot. Require version `014897f4-dc78-4bb4-83f8-83eada5b58b6`, 72 nodes / 90 connections, inactive/unpublished, TEMP disabled and latest Execution 2554. Check for existing T-244 execution and save a full pretest snapshot.
2. Reuse TEMP input → Merge3 → Enforcer only; provide a synthetic prebuilt Task Generator JSON output with one service task whose filters contain `Related_Product="قطعه مرتبط D2"`, `related_product="قطعه مرتبط D2"`, `Category="سرویس صریح U4"`, `Car="مدل صریح V8"`. Keep domain config aliases as `related_product`, `category`, `car`; no new nodes and no model/retrieval nodes.
3. Keep Enforcer output terminal. Assert canonical filter keys exactly `related_product`, `category`, `car`; duplicate same-value related_product is collapsed, all values preserved, no raw-case duplicates or unsupported keys, one task/roles unchanged.
4. Save pre-cleanup evidence; restore exact T-243 baseline TEMP code/state/routes, verify 72 nodes / 90 connections and exact node/connection parity including If.main order, inactive/unpublished and guards unchanged; save post-cleanup snapshot. No production code edits unless this assertion reproduces a defect.
