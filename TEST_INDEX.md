## Latest regression bundle — Response Guard field completeness (2026-10-16)

- T-329 / Execution 2684 — PASS, provider-backed final Guard: selected 6701 Availability answered; missing Duration disclosed; covered_requests only availability; exactly one canonical service_duration unresolved; partial/review_required and requested_service_duration_missing_from_source.
- T-328 / Execution 2683 — PASS, pinned actual Writer output: cleaned legacy covered duration from covered_requests when the selected service Duration is absent.
- T-327 / Execution 2682 — PARTIAL FAIL: the Guard correctly made Duration unresolved, but covered_requests still included duration. Fixed by T-328.
- T-326 / Execution 2681 — PASS, provider-backed complementary case: selected Duration 25 دقیقه retained; unrelated Availability not borrowed; service_availability unresolved once; partial/review_required.
- T-325 / Execution 2680 — PASS, pinned negative control: Availability-only question stayed complete even though selected Duration was absent.
- T-324 / Execution 2679 — PASS, canonical service_duration idempotence.
- T-323 / Execution 2678 — PASS, pinned complementary Availability-missing regression.
- T-322 / Execution 2676 — initial provider attempt blocked by EAI_AGAIN before Guard; subsequent T-326 used fresh provider outputs and passed the complementary scenario.
- T-321 / Execution 2675 — PASS, legacy duration to service_duration normalization.

All relevant pretest snapshots and execution evidence are in backups/answer_system_t321_* through answer_system_t329_*. Tests used the existing inactive synthetic harness only; no main workflow execution, business I/O, caller, sender or message occurred. Main Response Guard code is now in draft version d2e9bddd-c630-4732-a0ca-a5074acb78ac, not published.

## Next

Read-only compare Product Indexer active vs draft versions before any edit/release. Keep active 38f32a65-5c5e-456c-b565-893d197fc7e6 untouched; current draft 409272f2-39c5-4dca-a3a8-154cd040533f must not be published because PUT/upsert and routing differences are documented. No mode=index or writes.
