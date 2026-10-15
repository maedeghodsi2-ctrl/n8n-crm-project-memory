# NEXT ACTION — T-272: end-to-end regression for partial/truncated product coverage

## Latest verified state

T-271 PASS, Execution 2584, 21/21 assertions. One long Persian request asked for eight source-backed fields across workspace and course_session. Each was answered once with correct evidence/units; capacity 8, course capacity 16, open seats 7 remained distinct, exact start time preserved, answer complete and Guard passed.

Cleanup PASS: `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `2b0f762a-f8d4-4e1f-b273-0a546b691a0c`, updated `2026-10-15T09:46:32.564Z`; inactive/unpublished, zero triggers, 72 nodes / 91 edges, TEMP disabled, exact node/connection parity with the T-270 clean baseline. Four T-271 snapshots hold the evidence.

## Objective — integrate the T-143 coverage fixes

The stored T-142/T-143 synthetic fixture represents six matching product records, five visible rows with Price=89000, one omitted record, and `retrieval.status=partial`, `truncated=true`. In Execution 2427 Product Evidence correctly flagged `incomplete_coverage`, but CRM asked an unrelated brand question and Strategy marked the answer complete. T-144 suppressed the unrelated CRM question; T-145 corrected Strategy's treatment of `incomplete_coverage`.

T-272 replays that exact fixture on today's answer path **without changing any prompt or node code**. Assert: the unrelated brand question is absent; the omitted record's price is not invented; response disclosure says coverage is incomplete; answer status is not complete; the missing/omitted part remains unresolved or clearly reviewable; Guard is `review_required`; exact visible source IDs and visible price values remain grounded. Product Evidence must still report 6 matched, 5 included, 1 omitted, truncated/partial.

First inspect the exact stored fixture and compare current live state with the T-271 clean snapshot. Use TEMP directly into the existing Answer System; disconnect Knowledge Builder and keep Response Guard outbound disconnected. Do not execute live retrieval or external writes. Save a fresh pretest, run once, capture raw result, cleanup, and verify exact node/connection parity.
