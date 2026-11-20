# Phase 4 — SMS.ir atomic Attempt claim probe
**Date:** 2026-11-20  
**Scope:** Synthetic-only conditional claim race on one fake Attempt row. No SMS.ir send, inbound read, report call, customer access or live dispatch.

## Purpose
The existing Sender Adapter accepts `claim_verified=true` as an input assertion. That assertion alone is not proof of atomic reservation. This probe tested whether the current n8n Data Table conditional Update behaves as a single-winner status transition when two independent executions overlap.

## Harnesses
- Worker workflow: `Phase 4 — Synthetic Atomic Attempt Claim Probe (No Provider I/O)`, ID `CNtPAKOIcULj1abQ`, inactive.
- Orchestrator: `Phase 4 — Synthetic Atomic Claim Race Orchestrator (No Provider I/O)`, ID `lHIfeEX3dAreAmbV`, inactive.
- Shared table: `Phase4_Message_Attempts`, ID `GGkGEg92l0bmNjRI`.
- Worker uses an 8-second wait gate, then one conditional Data Table Update with all of:
  - exact Attempt_ID
  - exact Business_ID
  - exact Action_Candidate_ID
  - `Attempt_Status=prepared_before_send`
  - `Is_Synthetic_Test=true`
- The update transitions to `reserved_for_dispatch` and assigns the caller's synthetic Claim_Token.
- A separate orchestrator launched two child executions with `waitForSubWorkflow=false`, then waited 12 seconds, read the result, deleted the exact synthetic row, and checked cleanup.
- Child caller policy is restricted to the exact orchestrator workflow ID; both workflows remain inactive/unpublished.

## Run 1 — sequential duplicate (NOT concurrency evidence)
- Worker A execution 5179 updated one row.
- Worker B execution 5180 started only after Worker A had completed; its update matched zero rows.
- This was only sequential duplicate blocking, not a concurrency test.
- Cleanup execution 5181 deleted one row and read back zero remaining.

## Run 2 — overlapping conditional Update execution windows
- Orchestrator execution **5182**: SUCCESS.
- Worker A child execution **5183**: SUCCESS.
- Worker B child execution **5184**: SUCCESS.
- Both child executions were active in overlapping time windows:
  - Worker A overall: 2026-11-20T09:41:58.033Z → 09:42:15.679Z.
  - Worker B overall: 2026-11-20T09:41:59.565Z → 09:42:16.302Z.
- The Data Table CAS Update node windows themselves overlapped:
  - Worker A: 2026-11-20T09:42:10.031Z → 09:42:14.660Z.
  - Worker B: 2026-11-20T09:42:12.207Z → 09:42:15.189Z.
  - Calculated node-execution overlap: **2,453 ms**.
- Worker A: conditional Update returned the exact row (row ID 1), status became `reserved_for_dispatch`, Claim_Token became `TEST-CLAIM-TOKEN-A-RACE-02`; worker output `updated_row_count=1`, `claim_result=claimed_once`.
- Worker B: conditional Update returned an empty item (no matching row); worker output `updated_row_count=0`, `claim_result=no_row_claimed`.
- Only one claim token was stored. No second reservation was observed.

## Cleanup and data handling
- Orchestrator deleted the exact synthetic row after reading the result.
- The final readback contained no row; an independent table read after the execution returned count **0**.
- One parent read node received two items and therefore returned the same physical row twice in the parent execution output. Both copies carried the same Data Table row ID (1); this was an output duplication caused by per-item node execution, not two stored rows. The parent harness was then updated to use execute-once settings for the post-launch wait/read/delete/readback stages.
- No real phone number, customer record, contact-consent row, provider credential value, message body or live provider identifier was used.
- No provider API was called. No SMS was sent. No sender POST node or send lock was changed. No workflow was activated or published.

## Result and limits
**Scoped empirical result: PASS — exactly one conditional Update won in one overlapping two-worker execution race on one pre-existing synthetic row in this n8n deployment.**

This is stronger than the earlier sequential test, but it is not a universal concurrency guarantee. One sample does not prove behavior across all database failure modes, multiple n8n replicas, simultaneous row creation, duplicate Authorization_ID inserts, or every possible retry/timeout boundary. It also does not prove the end-to-end owner authorization envelope or atomic reservation is integrated into the real Sender Adapter.

The production Sender Adapter still has:
- immutable `manual_send_authorized=false` hard lock;
- Sandbox and Production POST nodes disabled;
- no real owner-device test authorization;
- no method-specific approved provider route/plan/cost-cap evidence;
- no verified end-to-end one-time authorization + Attempt linkage.

Therefore **live dispatch remains blocked**. This probe must not be used as authority to open the send lock.

## Next exact action
Resolve account-specific eligibility for a one-recipient Production Bulk request: sender line type/authorization for the proposed one-time test content, plan entitlement, and known one-message cost/maximum charge. Then design the one-time owner authorization + durable Attempt binding into the sender path, retaining the hard lock until its separate acceptance evidence passes.
