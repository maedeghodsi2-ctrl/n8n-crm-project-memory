# T-423 — Raw Planner Normalization and Request-Part Lineage Candidate

Date: 2026-10-29
Status: PASS_SCOPED_N8N_RAW_PLANNER_NORMALIZATION_AND_LINEAGE
Workflow: CRM T-423 Raw Planner Normalization and Request-Part Lineage — Synthetic No I/O
Workflow ID: CcbkJxqFMavCLYTB
Version: 384d74ca-2a0e-426b-b472-07f118c5c98a
Execution: 3439, manual; 2026-10-29 04:22:33Z–04:22:37Z
SDK validation valid; post-creation read-back confirmed inactive/unpublished, 12 nodes, all Manual Trigger or Code, no credentials or I/O.

## Result
- 14/14 existing T-419 Persian fixture-shaped cases PASS.
- 280/280 assertions PASS; zero failing cases/assertions.
- No main workflow update/run. No LLM, Product/Service child workflow, sender, Sheets, CRM or Qdrant used.

## Case results
| Fixture | Required behavior | Result |
|---|---|---|
| FX419-01 | One product assignment, separate Price and Inventory parts | PASS |
| FX419-02 | Two product entities in one domain remain two assignment-linked tasks | PASS |
| FX419-03 | Product Price and Service Duration are on distinct tasks | PASS |
| FX419-04 | Service Availability and Duration are separately traceable | PASS |
| FX419-05 | Unsupported warranty mapping stays unresolved; no invented field | PASS |
| FX419-06 | Ambiguous “همون یکی” reference is unresolved and not task-linked | PASS |
| FX419-07 | Optional-domain task may still be user-requested | PASS |
| FX419-08 | True enrichment is explicit and unlinked from request parts | PASS |
| FX419-09 | Unconfigured online booking stays unresolved; no retrieval task | PASS |
| FX419-10 | Greeting-only creates no assignment/retrieval task | PASS |
| FX419-11 | Greeting plus an explicit product question still creates a task | PASS |
| FX419-12 | Valid-empty inventory is unresolved, not interpreted as out-of-stock | PASS |
| FX419-13 | Retrieval failure preserves failure_kind and error_code | PASS |
| FX419-14 | Two entities/four comparison parts remain distinct; unmapped Quality is unresolved | PASS |

## Candidate data flow
1. Synthetic Persian Planner-shaped proposal.
2. Deterministic normalizer assigns turn-local request_assignment_id and request_part_id; only maps the narrow fixture registry; unresolved mapping/entity/capability remains explicit.
3. One task per independently requested assignment, not one per domain.
4. Dependency projection preserves task links; Final Tasks, Knowledge Builder, Answer Context, Response Planning and Writer-shaped projection preserve the ordered ledger.
5. Synthetic retrieval distinguishes success, valid-empty, and retrieval error.
6. Guard-shaped checks verify per-part assignment/task ownership, exact ledger order at each stage, response partitioning, source-field provenance, unrequested enrichment markers, and error/empty handling.

## Narrow candidate-only field map
- Product: price → Price; inventory → Inventory.
- Service: duration → Duration; availability → Availability.
This is a synthetic contract registry only, not approval of physical Google Sheets columns. Owner-controlled Gemini/source-schema reconciliation remains deferred.

## Live prompt blockers observed
- Planner Agent preserves assignment-level request_assignments but does not require fact-level requested_parts[] output and stable part IDs.
- Task Generator Agent says to create exactly one task per selected domain; that conflicts with separate tasks for two independently requested entities in the same domain.
- Build Final Tasks does not currently preserve the complete proposed request-part ledger through all downstream projections.
- Main workflow bale_crm 2 was freshly read inactive/unpublished and was not edited. No live LLM call was made.

## Limitations
This is deterministic synthetic candidate evidence only. It does not prove actual Planner semantic extraction, live LLM output quality, main-graph integration, or production readiness. No production/main PASS is claimed.

## Next action
Proceed to P2: deduplicate Gate 10 and Gate 12 evidence before creating or executing new tests. Do not replay accepted T-384–T-386 or unchanged T-421/T-422. Keep real-source R-278 blocked pending the owner's later source/schema mapping.
