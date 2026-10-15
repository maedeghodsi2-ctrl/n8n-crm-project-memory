# NEXT ACTION — T-269: preserve the successful domain when another required domain retrieval errors

## Latest verified state

T-268 PARTIAL FAIL (Execution 2581). On the fixed T-267 fixture, dropping nonrequested `product_evidence`/`service_evidence` placeholders preserved all four facts/evidence but did **not** reduce actual context/token size: writer context 9,540→9,794 chars (+254) and Writer prompt 4,255→4,304 tokens (+49). Because upstream LLM-generated intermediate payloads varied, this is not an apples-to-apples proof of reduction. The context-builder change was reverted; do not repeat this attempt until a deterministic measurement method is established.

Cleanup PASS: workflow `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `e5b4a8f5-399e-484a-b3d4-0b66dfbda56a`, inactive/unpublished, 72 nodes / 91 edges, TEMP disabled, exact node/connection parity with the T-266 clean snapshot; booking Guard fix retained. Evidence: four `backups/bale_crm_2_t268_*` files.

## Objective — acceptance matrix item 6

Verify partial multi-domain behavior: one requested domain has valid static source evidence and another required domain returns `error`, zero records, and an explicit synthetic error. The system must preserve and answer the successful part, mark the failed part unresolved with an honest retrieval-error disclosure, keep error distinct from empty/no-match, avoid claims about service/product unavailability, and set an incomplete status/review signal. Use synthetic data only, route directly into the existing Answer System context path, disconnect Knowledge Builder, and keep Response Guard outbound disconnected. No live retrieval, Sheets/CRM/Qdrant write or sender.

## Procedure

1. Read current live state and `backups/bale_crm_2_t268_execution2581_postcleanup_2026-10-15.json`; require version `e5b4a8f5-399e-484a-b3d4-0b66dfbda56a`, 72 nodes / 91 edges, inactive/unpublished, TEMP disabled.
2. Build one static mixed-domain fixture from the T-267 data shape: `workspace` success with rate/capacity source, `course_session` required error/zero records with explicit error text. Only retrieval status changes per domain; no live lookup.
3. Assert the workspace facts and evidence survive, the course-session request stays unresolved, the failed domain is not reframed as a successful no-match, no unavailability claim or invented facts appear, and Guard status/diagnostics reflect incomplete required retrieval.
4. Save pretest/raw execution evidence, cleanup, verify exact node/connection parity with the current clean baseline and retain the T-266 booking Guard patch. Update acceptance matrix and next action from actual output.
