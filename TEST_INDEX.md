## Latest checkpoint — T-339 PASS; known Inventory preserved under partial retrieval (2026-10-16)

- **T-339 / Execution 2694 — PASS, 18/18 assertions; exact main Response Guard staged in the isolated harness.** Inventory-only request; one visible synthetic row `SYNTH-T339-A` had `Inventory=4` and also `Price=89000`, but retrieval reported `partial`, coverage incomplete, with one synthetic omitted ID.
- The final answer preserved «موجودی ثبت‌شده دفتر طراحی A3 برابر با 4 عدد است.» and added the incomplete-results caveat. It did not volunteer 89000 or mention currency, did not describe the known inventory value as unconfirmed, and made no real-time availability claim. `covered_requests` contained inventory; `unresolved_requests=[]`; `answer_status=partial`, Guard `review_required`; evidence was only `SYNTH-T339-A.Inventory`.
- Cleanup verified exact restoration of the original harness fixture and reduced Guard. Harness remains inactive/unpublished, 23 nodes / 22 connection sources. Main `bale_crm 2` unchanged and inactive/unpublished at `d2e9bddd-c630-4732-a0ca-a5074acb78ac`; Product Indexer versions unchanged. No caller, HTTP/Qdrant, Sheets/CRM or sender node ran.
- Evidence: `backups/bale_crm_2_t339_inventory_only_partial_pretest_2026-10-16.json`; `backups/bale_crm_2_t339_inventory_only_partial_execution2694_2026-10-16.json`.

## Latest checkpoint — T-338 PASS; price-only request keeps Inventory out (2026-10-16)

- **T-338 / Execution 2693 — PASS, 17/17 assertions; exact main Response Guard staged in harness.** Complete synthetic retrieval contained `SYNTH-T338-A.Price=89000` and `Inventory=4`, no configured currency unit; user asked only for Price.
- Final answer: «قیمت دفتر طراحی A3: 89,000 (واحد پول در اطلاعات منبع مشخص نشده)». No currency was invented, Inventory was not volunteered, `covered_requests=["price"]`, only `price_currency_unit` unresolved, `answer_status=partial`, Guard `review_required`; evidence cites Price only. No availability claim or unrelated question.
- Cleanup restored original fixture and reduced harness Guard exactly; node/connection counts and inactive/unpublished state verified. Evidence: `backups/bale_crm_2_t338_pretest_snapshot_2026-10-16.json`; `backups/bale_crm_2_t338_price_only_missing_currency_execution2693_2026-10-16.json`.

## Latest checkpoint — T-337 PASS with main Guard; preliminary execution 2691 limited (2026-10-16)

- **T-337 / Execution 2692 — PASS, 16/16 assertions, exact main Response Guard.** Inventory-only request over `SYNTH-T337-A` with `Inventory=4`, `Price=89000` and no configured currency unit. Final answer only gave recorded inventory; price/currency were not mentioned; `covered_requests` contained inventory; unresolved and diagnostics were empty; answer complete, Guard passed; evidence correctly cites Inventory.
- Execution 2691 was a preliminary run of the same fixture with the reduced harness Guard. It is not the authoritative Guard acceptance result. The authoritative rerun has a dedicated pretest snapshot.
- Cleanup restored the exact prior fixture and reduced Guard. Harness inactive/unpublished, 23 nodes / 22 connection sources; main workflow unchanged and inactive/unpublished; Product Indexer unchanged. Evidence: `backups/bale_crm_2_t337_main_guard_rerun_pretest_2026-10-16.json`; `backups/bale_crm_2_t337_inventory_only_main_guard_execution2692_2026-10-16.json`. Execution 2691 summary is `backups/bale_crm_2_t337_inventory_only_missing_currency_execution2691_2026-10-16.json`.
- The earlier connector-outage/blocker note saying “T-337 did not start / no test result exists” is superseded by execution 2692 and must not be treated as current state.

## Latest checkpoint — T-336 PASS; missing Price leaves known Inventory intact (2026-10-16)

- **T-336 / Execution 2690 — PASS, 17/17 assertions, exact main Guard in harness.** One visible synthetic product row `SYNTH-T336-A` had no `Price` field but had `Inventory=4`; product retrieval was `partial`, coverage incomplete, upstream result_count=2.
- Final reply: «موجودی دفتر طراحی A3 ثبت‌شده ۴ عدد است. اطلاعات قیمت در داده‌های موجود موجود نیست.» followed by the incomplete-retrieval caveat. The known Inventory remained covered and attributed to `SYNTH-T336-A.Inventory`; canonical unresolved contained exactly `product_price`. No price, currency, out-of-stock claim, live-availability claim, or unrelated question was invented. `answer_status=partial`, Guard `review_required`.
- **Cleanup verified:** original fixture and reduced harness Guard restored exactly. Harness remains inactive/unpublished, 23 nodes / 22 connection sources; main `bale_crm 2` remains unchanged at `d2e9bddd-c630-4732-a0ca-a5074acb78ac`, inactive/unpublished. No external business-data I/O/caller/sender ran.
- Evidence: `backups/bale_crm_2_t336_pretest_snapshot_2026-10-16.json`, `backups/bale_crm_2_t336_main_guard_execution2690_2026-10-16.json`.
- T-335 PASS 17/17 remains: price=89000 and Inventory=4 remain covered under partial retrieval with only `price_currency_unit` unresolved. T-334 PASS 14/14 under complete retrieval. T-333 is only a reduced-harness diagnostic, not a main Guard defect.
- Gate 10 remains PARTIAL; R-276 remains PARTIAL; R-278 remains BLOCKED. Product Indexer active Persian/Arabic-Indic exact-ID filtering remains unresolved and draft remains unsafe to publish. No production-readiness claim.

## Latest checkpoint — T-335 PASS with main Guard; partial retrieval preserved known values (2026-10-16)

- **T-335 / Execution 2689 — PASS, 17/17 assertions.** Exact current main `Response Guard` code (70,388 chars) was staged temporarily in the isolated synthetic harness. Fixture had one visible product `SYNTH-T335-A` (`Price=89000`, `Inventory=4`), upstream product result_count=2, status `partial`, coverage incomplete, and no configured currency unit.
- Final answer preserved price 89000 without inventing تومان/ریال, explicitly stated the currency unit was unspecified, reported recorded inventory=4, and disclosed incomplete retrieval without describing the known Price/Inventory values themselves as unconfirmed. `covered_requests=["price","inventory"]`; only `price_currency_unit` remained unresolved; `answer_status=partial`; Guard `review_required`; evidence tied both fields to `SYNTH-T335-A`. No evidence-ID error or unrelated question/live-stock claim.
- **Cleanup verified:** exact original harness fixture and reduced Guard code were restored. Harness `pQKaLWyvJKUYJ0QJ` inactive/unpublished, 23 nodes / 22 connection sources; main `bale_crm 2` unchanged at `d2e9bddd-c630-4732-a0ca-a5074acb78ac`, inactive/unpublished. No main workflow, caller, HTTP/Qdrant/Sheets/CRM or sender ran.
- Evidence: `backups/bale_crm_2_t335_pretest_snapshot_2026-10-16.json` and `backups/bale_crm_2_t335_main_guard_execution2689_2026-10-16.json`.
- Prior T-333 remains `PARTIAL_HARNESS_DIAGNOSTIC_ONLY` because it used the reduced Guard; T-334 verified the same missing-currency case with complete retrieval using the main Guard (14/14). T-331 was an invalid-fixture attempt; corrected T-332 passed 14/14.
- Gate 10 remains PARTIAL; R-276 remains PARTIAL; R-278 remains BLOCKED. Product Indexer active locale-digit exact-ID filtering remains open and current draft remains unsafe to publish. No production-readiness claim.

## Latest checkpoint — T-334 PASS with main Guard; T-333 reduced-harness diagnostic (2026-10-16)

- **T-333 / Execution 2687 — PARTIAL_HARNESS_DIAGNOSTIC_ONLY.** The reduced 7,177-character harness Guard preserved Price=89000, Inventory=4, and explicitly said the currency unit was unknown; however it left `unresolved_requests=[]` while adding `currency_unit_unspecified_in_source`. Because that reduced Guard is not the live main Guard, this was not attributed to `bale_crm 2`. Evidence: `backups/bale_crm_2_t333_pretest_snapshot_2026-10-16.json` and `backups/bale_crm_2_t333_reduced_harness_diagnostic_execution2687_2026-10-16.json`.
- **T-334 / Execution 2688 — PASS, 14/14 assertions, actual main Guard.** Copied the exact current main `Response Guard` code (70,388 chars) into the existing isolated synthetic harness temporarily. On a complete synthetic product retrieval with `Price=89000`, `Inventory=4`, and no currency unit, the final answer preserved the numeric price without inventing تومان/ریال, stated the unit was unspecified, and reported the recorded inventory count. Final: `answer_status=partial`, `covered_requests=["price","inventory"]`, only `price_currency_unit` unresolved, `guard.status=review_required`, evidence tied to `SYNTH-T334-A.Price` and `SYNTH-T334-A.Inventory`, no `evidence_id_not_found`.
- **Cleanup verified:** restored the exact original harness fixture and reduced Guard code. Harness `pQKaLWyvJKUYJ0QJ` remains inactive/unpublished, 23 nodes / 22 connection sources (version `b8d39ea8-7c18-46cd-91e1-07b4c7331c6a`). Main `bale_crm 2` is unchanged at draft `d2e9bddd-c630-4732-a0ca-a5074acb78ac`, inactive/unpublished; Product Indexer unchanged. No main workflow execution, live caller, HTTP/Qdrant/Sheets/CRM business-data I/O or sender ran.
- **T-331 / Execution 2685 — INVALID_FIXTURE_NOT_COUNTED:** the fixture incorrectly wrapped `knowledge.service` as an object; `Build Answer Context` expects an array. Corrected T-332 subsequently passed 14/14. Do not treat T-331 as a Guard regression.
- Evidence for T-334: `backups/bale_crm_2_t334_main_guard_pretest_snapshot_2026-10-16.json` and `backups/bale_crm_2_t334_main_guard_execution2688_2026-10-16.json`.
- Scope remains limited: Answer System Gate 10 remains PARTIAL; R-276 remains PARTIAL; R-278 remains BLOCKED. Product Indexer active Persian/Arabic-Indic exact-ID filtering gap remains open and current draft remains unsafe to publish. No production-readiness claim.

## Latest checkpoint — T-332 PASS; T-331 invalid fixture (2026-10-16)

- **T-331 / Execution 2685 — INVALID_FIXTURE_NOT_COUNTED.** The synthetic fixture mistakenly supplied `knowledge.service` as an object; `Build Answer Context` expects an array of service rows, so its output carried zero service records and the Service Evidence Analyst reported no records. The resulting `evidence_id_not_found` is not evidence of a Guard bug. No Guard code was changed.
- **T-332 / Execution 2686 — PASS, 14/14 assertions.** Corrected the fixture shape to `knowledge.service: [row, ...]` and repeated the same positive control. Service_ID 6801 (matching Peugeot 206 5W30 oil-change record) has `Duration=30 دقیقه` and `Availability=موجود`; unrelated 6802 intentionally has conflicting fields. Build Answer Context received both records; Service Evidence Analyst returned both, Strategy/Writer selected only 6801, and the final answer was: «سرویس تعویض روغن موتور با روغن 5W30 برای پژو 206 موجود است و زمان انجام آن 30 دقیقه می‌باشد.»
- Guard result: `answer_status=complete`, `covered_requests=["availability_and_duration"]`, `unresolved_requests=[]`, evidence only for record 6801 with `Availability` and `Duration`, `diagnostics=[]`, `guard.status=passed`. No booking or service-completion claim; no HTTP/Qdrant/Sheets/CRM I/O, caller, webhook or sender node executed.
- **Cleanup verified:** the exact original `T-086 Synthetic Fixture` code was restored. Synthetic harness `pQKaLWyvJKUYJ0QJ` is inactive/unpublished, 23 nodes / 22 connection sources (version `f8d94708-f80b-44cb-b36d-9b6a204c0f47`). Main `bale_crm 2` remains unchanged at draft `d2e9bddd-c630-4732-a0ca-a5074acb78ac`, inactive/unpublished; Product Indexer untouched.
- Evidence: `backups/bale_crm_2_t331_pretest_snapshot_2026-10-16.json`, `backups/bale_crm_2_t331_invalid_fixture_execution2685_2026-10-16.json`, `backups/bale_crm_2_t332_pretest_snapshot_2026-10-16.json`, `backups/bale_crm_2_t332_corrected_fixture_execution2686_2026-10-16.json`.
- Scope remains limited: T-332 closes only this synthetic positive-control case. Answer System Gate 10 remains PARTIAL; R-276 remains PARTIAL; R-278 remains BLOCKED. Product Indexer active Persian/Arabic-Indic exact-ID filtering gap remains unresolved and the current draft remains unsafe to publish. No production-readiness claim.

## T-330 — PASS, read-only Product Indexer active/draft reconciliation (2026-10-16)

- Active `38f32a65-5c5e-456c-b565-893d197fc7e6` has 13 nodes; draft `409272f2-39c5-4dca-a3a8-154cd040533f` has 15. No mutation or execution occurred.
- Draft differences include a 9,998-char generalized Loader vs 7,537-char active Loader; distinct HTTP Qdrant1 PUT/upsert URL/body; Webhook `responseData` settings; two draft-only request validators and changed routing; three cosmetic node positions.
- Decision: current draft remains unpublished and unchanged. Building a safe active-based candidate would exceed the narrow current scope and alter additional code/connections; active Persian/Arabic-Indic ID filter gap remains open.
- Evidence: `backups/product_indexer_active_draft_reconciliation_audit_t330_2026-10-16.json`.
- Full exact-restoration snapshot of both live versions: `backups/product_indexer_active_draft_full_snapshot_2026-10-16.json` (active 13 nodes + draft 15 nodes, including definitions, connections and node groups). The snapshot itself was read-back verified; it records that no n8n change or execution occurred.

## Response Guard verification bundle — T-321–T-329

- T-321 / Execution 2675 PASS: canonical service_duration unresolved and review_required.
- T-323 / Execution 2678 PASS: pinned complementary Availability-missing regression.
- T-324 / Execution 2679 PASS: canonical unresolved idempotence.
- T-325 / Execution 2680 PASS: missing Duration does not downgrade Availability-only requests.
- T-326 / Execution 2681 PASS: provider-backed complementary regression.
- T-327 / Execution 2682 PARTIAL FAIL: found covered/unresolved ledger conflict.
- T-328 / Execution 2683 PASS: tested covered_requests cleanup with pinned actual Writer output.
- T-329 / Execution 2684 PASS: provider-backed final Guard confirms one canonical service_duration, covered ledger excludes it, partial/review_required.
- T-322 / Execution 2676 initially failed before Guard because of Groq DNS; later complementary coverage passed on T-326/Execution 2681.
- Evidence files: `backups/answer_system_t321_guard_canonicalization_execution2675_2026-10-16.json`, `backups/answer_system_t323_pinned_complementary_guard_execution2678_2026-10-16.json`, `backups/answer_system_t324_canonical_duration_idempotence_execution2679_2026-10-16.json`, `backups/answer_system_t325_unrequested_duration_negative_control_execution2680_2026-10-16.json`, `backups/answer_system_t326_provider_regression_execution2681_2026-10-16.json`, `backups/answer_system_t327_provider_duration_missing_execution2682_2026-10-16.json`, `backups/answer_system_t328_covered_duration_cleanup_execution2683_2026-10-16.json`, `backups/answer_system_t329_final_guard_provider_e2e_execution2684_2026-10-16.json`.

**Safety boundary:** main `bale_crm 2` remains inactive/unpublished; Product Indexer active version untouched; current Product Indexer draft not published; no main workflow run, caller, sender or business-data write. R-276 remains PARTIAL and R-278 BLOCKED.
