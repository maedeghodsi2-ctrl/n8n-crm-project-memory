# NEXT ACTION — T-267: four-part configured-domain answer with low duplication

## Latest verified state

T-266 PASS (Execution 2579), 16/16. On a static synthetic course-session request to reserve three seats with booking/reservation/payment/scheduling all disabled, Response Guard preserved the source-backed `Available_Seats=7`, disclosed that this workflow cannot register a reservation and no reservation was made, left `booking_request` unresolved, set `partial/review_required`, and emitted `unsupported_booking_action_not_supported`. No booking API, lookup, sender or external write ran.

Cleanup PASS: workflow `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `803b63c7-ef76-4456-9c65-09ce840370e7`, 72 nodes / 91 edges, inactive/unpublished, both TEMP nodes disabled, exact connection parity with T-265 baseline; only intended Response Guard code differs. Evidence: four `backups/bale_crm_2_t266_*` snapshots.

T-265's 12/14 failure is retained as diagnostic evidence; T-266 corrected it on the exact same input. T-264 already passed a two-part workspace/course_session answer (15/15). Do not repeat either.

## Objective — acceptance matrix item 11

Extend the successful two-part test to **four explicitly requested fields across the same two configured domains** to probe full-part coverage and duplication: workspace `Hourly_Rate` and `Capacity`, plus course-session `Available_Seats` and `Starts_At`. Use static synthetic rows, no lookup or writes. Require all four fields present with their field-defined units/meaning, per-domain evidence IDs and field traceability, no conflating total capacity with available seats, no redundant duplicate claims, `answer_status=complete`, Guard passed. If date/time value is already phrased as Persian local time in the source, preserve it rather than inventing or converting timezone.

## Procedure

1. Read live workflow and T-266 post-cleanup snapshot; require current version `803b63c7-ef76-4456-9c65-09ce840370e7`, inactive/unpublished, 72 nodes / 91 edges, TEMP disabled.
2. Reuse T-264 fixture shape and values, and make only the four-field test request/source-contract changes. Static synthetic envelope should be routed directly to Build Answer Context; Knowledge Builder disconnected; Response Guard output remains disconnected.
3. Save fresh full pretest and staged snapshots, run once, evaluate output and field-level attribution, save raw evidence, clean TEMP routing/input, and compare all graph connections/nodes to the T-266 clean baseline while retaining the Guard patch.
4. Update the 13-gate acceptance matrix and NEXT_ACTION based on actual results; do not declare completion from one passing variant.
