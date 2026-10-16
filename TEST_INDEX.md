## Latest diagnostic — T-319 service availability present / Duration missing (Execution 2673; 2026-10-16)

- **Status: DIAGNOSTIC FAIL on the stale synthetic harness Guard; not evidence of a regression in the main workflow.**
- Correct behavior: selected Service_ID 6701 Availability was answered; Duration was not invented or borrowed from unrelated Service_ID 6702; evidence cited only 6701.Availability; answer status was partial; no booking/price/upsell/question was added.
- Failed assertions: unresolved was left as `request_part=duration` rather than canonical `service_duration`; the synthetic harness Guard status was `passed` rather than `review_required`.
- Cause observed after execution: existing harness Guard code is 7,177 characters and does not contain the latest main-workflow requested-service-Duration completeness rule; current `bale_crm 2` Guard is 69,065 characters. Main workflow was not changed or executed.
- Cleanup passed: original fixture restored exactly, graph/node metadata unchanged, harness inactive/unpublished, no HTTP/Sheets/Qdrant/caller/sender nodes. No business-data reads/writes or messages.
- Evidence: `backups/answer_system_t319_harness_execution2673_2026-10-16.json`; pretest snapshot: `backups/answer_system_t319_harness_pretest_snapshot_2026-10-16.json`.

## Next test — T-320 existing main Guard parity (NOT EXECUTED)

- Hypothesis: running the current main `Response Guard` implementation against the same synthetic T-319 context will normalize the missing requested Duration to exactly one canonical `service_duration` unresolved item and set Guard `review_required`, while preserving the correct availability answer and blocking the unrelated 6702 duration.
- Safe method: before staging, snapshot both Guard code versions and fixture parameters; replace only the existing harness fixture code and existing Guard code temporarily; execute once; inspect Guard/writer evidence; restore both original code strings exactly and verify unchanged graph, inactive state, and `activeVersionId=null`.
- Prohibitions unchanged: do not change/run `bale_crm 2`, call any lookup/CRM/Sheets/Qdrant route, write data, add nodes, publish any workflow, or invoke a sender.
