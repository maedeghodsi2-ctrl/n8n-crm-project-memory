# T-426 — Memory State Rollover and History Distinction Contract

Date: 2026-10-29
Status: PASS_SCOPED_MEMORY_STATE_ROLLOVER_CONTRACT
Workflow: CRM T-426 Memory State Rollover and History Distinctions — Synthetic No I/O
Workflow ID: cMPJFL6dRGWSrtmq
Accepted version: ebc6004e-662f-4f81-891a-fb3919c6e50b
Accepted execution: 3444
Initial draft execution 3443: FAIL and excluded from acceptance. It exposed a missing test-harness branch for the failed-delivery fixture; the branch was added, read back, and execution 3444 then passed. The historical failed run is not counted as acceptance evidence.

## Result
- 9/9 cases PASS; 49/49 assertions PASS; zero failed assertions in accepted execution 3444.
- Candidate: inactive/unpublished, 4 Manual Trigger/Code nodes, no credentials or I/O.
- Contract-only deterministic in-memory tests. No live LLM, main workflow, source connector, sender, storage write, Product Indexer, Sheets, CRM, DataTable or Qdrant was used.

## Case coverage
| Case | Behavior checked | Result |
|---|---|---|
| C9-HISTORY-SOURCE-MISSING | Missing history source classified distinctly, not silently as empty | PASS |
| C9-HISTORY-VALID-EMPTY | Successful history result with zero rows is `valid_empty` | PASS |
| C9-HISTORY-RETRIEVAL-ERROR | History error keeps error state and `history_timeout` code | PASS |
| C10-CURRENT-INTENT-OVERRIDES-STALE-SUMMARY | Explicit current “no service; oil price only” overrides stale service-intent and pending question | PASS |
| C10-OPTOUT-STAYS-HARD-CONSTRAINT | Current inbound answer remains allowed while automated follow-up remains suppressed by opt-out | PASS |
| C11-ROLL-FORWARD-AFTER-DELIVERY | Mocked successful acknowledgement increments version once, appends a paired turn, keeps last five exchanges, rolls Conversation_Summary, preserves active constraints and durable sourced facts | PASS |
| C11-FAILED-DELIVERY-NO-ROLLOVER | Failed acknowledgement preserves old summary, recent history, memory provenance and version; current inbound remains pending | PASS |
| D5-DURABLE-PREFERENCE-SURVIVES-RECENT-WINDOW | Explicit durable preference sourced at T006 remains in projected context although recent window is T007–T011; ambiguous budget currency stays unknown; T012 remains separate | PASS |
| C7-STALE-PREFERENCE-KEEPS-PROVENANCE | Stale preference is retained as superseded with old source; new explicit preference carries current Turn_ID and state version increments once | PASS |

## Deduplication against accepted evidence
- Reused without rerunning: T-388 structural 5/10-window projection; T-389 stale summary/full-window probe (partial design finding); T-390 actual model follow-up/clarification (scoped result); T-391 persistence contract (12 cases/48 assertions) for delivery gate/idempotency/explicit vs inferred/explicit conflict/business isolation/field semantics.
- T-426 intentionally did not repeat those cases unchanged. It adds distinct state labels for missing/empty/error history, current-intent versus stale thread state, precise opt-out semantics for proactive follow-up, summary contents/paired-window roll-forward and stale preference provenance.

## Limitations
- Deterministic in-memory contract; no provider/LLM was invoked. The current-intent case uses a small explicit phrase classifier to assert precedence; this is not a general semantic-classification quality test.
- A mock delivery acknowledgement does not prove real messaging or persistence integration. Physical Sheet mapping and durable writes remain deferred until owner-run Gemini/schema reconciliation.
- This does not prove main-workflow integration or production readiness.

## Next action
Continue P3 only for genuinely uncovered memory/context acceptance assertions. Compare the C1–C12 inventory to T-388/T-390/T-391/T-426; keep D1/D2/D6/D7/D8 conditional on provider token/quota need. Do not increase all agents from five to ten exchanges and do not run send/persistence paths.
