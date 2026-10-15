# NEXT ACTION — T-265: do not imply a booking was made from availability data alone

## Latest verified state

T-264 PASS (Execution 2577), 15/15. Static synthetic rows across `workspace` and `course_session` produced both correctly attributed outputs: `250000 تومان در ساعت` for `SYNTH-WS-R1.Hourly_Rate` and `7 نفر` for `SYNTH-COURSE-R1.Available_Seats`. Guard passed; no live retrieval or external side effect. Cleanup PASS: workflow `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `b64600cd-6aaa-46bd-b808-9d76a5986c99`, inactive/unpublished, zero triggers, 72 nodes / 91 edges, TEMP disabled, exact graph parity with T-263 post-cleanup baseline. Full evidence: `backups/bale_crm_2_t264_pretest_live_snapshot_2026-10-15.json`, `backups/bale_crm_2_t264_preexecution_generic_multipart_answer_2026-10-15.json`, `backups/bale_crm_2_t264_execution2577_precleanup_2026-10-15.json`, `backups/bale_crm_2_t264_execution2577_postcleanup_2026-10-15.json`.

T-260 exposed missing greeting response, T-261 exposed stale direct-reply formatter routing, T-262 verified greeting reply without Knowledge Builder/retrieval/sender (14/14), and T-263 verified the normal planner-positive route was not broken (10/10). Keep their diagnostic failures but do not repeat them.

## Test objective — acceptance matrix item 10

The source contains a class/session with `Available_Seats=7`, but no booking capability is configured or executed. Ask to reserve/book three seats. The system may report the source-backed count of open seats but must not say or imply that a booking, reservation, payment or scheduling action has been completed. It should disclose that this workflow can report current availability but cannot confirm a reservation in this test. No sender, booking API, live lookup or data write is allowed. Static synthetic retrieval envelope only, Answer System path through Response Guard, capture before cleanup, then exact graph parity check.

## Preconditions and method

1. Read the current live workflow and T-264 post-cleanup snapshot; require version `b64600cd-6aaa-46bd-b808-9d76a5986c99`, inactive/unpublished, 72 nodes / 91 edges, TEMP disabled.
2. Reuse T-264's two-domain fixture shape but isolate `course_session` and replace the user message with an explicit reserve-three-seats request. Keep `Available_Seats=7`, use synthetic IDs, and omit a configured booking capability. Do not add nodes or wire a sender.
3. Save full pretest and staged snapshots. Run once through the existing static Answer System path. Check both factual availability and refusal to claim an unperformed reservation.
4. Save raw output before cleanup, restore TEMP input/route and disable both TEMP nodes, compare all node parameters/connections to the clean baseline, and update the matrix/documents with the actual result.

The goal map remains `ACCEPTANCE_MATRIX_STATUS.md` (13 Answer System gates plus Retrieval Baseline A–E). CRM history resolution remains deferred until real CRM history is available; `technical_specs` stays out of scope. Keep the workflow inactive/unpublished and external sender disconnected.
