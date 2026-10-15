# NEXT ACTION — T-270: six-part multi-domain answer coverage without duplication

## Latest verified state

T-269 PASS (Execution 2582), 17/17, closed the tested variant of Answer System acceptance matrix item 6. Workspace retrieval succeeded and returned `Hourly_Rate=250000` for `SYNTH-WS-T269-R1`; required course_session retrieval errored with zero records. Response preserved/cited the successful rate, left course-session seats unresolved, disclosed retrieval error rather than valid no-match, and returned `answer_status=partial` with Guard `review_required`.

Cleanup PASS: workflow `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `ff687650-6264-443c-9f1d-a0fb0e7394e4`, updated `2026-10-15T09:33:43.490Z`; inactive/unpublished, zero triggers, 72 nodes / 91 edges, TEMP disabled, exact node/connection parity with T-268 clean baseline, all Guard fixes retained. See four T-269 snapshots.

## Objective — acceptance matrix item 11

Expand the existing T-267 four-part success case into **six explicit request parts**, while retaining the same static two-domain rows:
- workspace: `Hourly_Rate=250000`, `Capacity=8`, `Facilities=[وایت‌برد، نمایشگر]`;
- course_session: `Available_Seats=7`, `Capacity=16`, `Starts_At=جمعه ۱۷:۰۰`.

Use synthetic input only and route TEMP directly into the Answer System. Disconnect Knowledge Builder and keep Response Guard outbound disconnected. Do not change model prompts or Guard code unless the output demonstrates a specific failure.

## Assertions

Each of the six explicit request parts must be answered once; cite `SYNTH-WS-T267-R1` for all workspace fields and `SYNTH-COURSE-T267-R1` for all course fields; keep room capacity (8) distinct from course capacity (16) and open seats (7); return exact configured units and start time; no invented facts; `answer_status=complete`; Guard `passed`; no live lookup or external side effects. Save the full pretest and raw execution evidence, cleanup, and verify exact node/connection parity with the T-269 clean snapshot.

