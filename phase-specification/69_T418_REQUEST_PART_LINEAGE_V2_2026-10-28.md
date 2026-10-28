# T-418 — Request-Part Lineage v2: Per-Assignment Tasks and Unresolved-Part Preservation

**Date:** 2026-10-28  
**Status:** PASS_SCOPED_LOCAL_SYNTHETIC_REQUEST_PART_V2  
**Result:** 30/30 cases, 60/60 assertions PASS

## Why this candidate exists

The current saved `bale_crm 2` draft lacks stable per-fact request-part lineage; a task-per-domain contract can merge multiple distinct entities that happen to share a domain. T-418 tests an additive contract: every task declares the assignment and exact explicit answer-part IDs it can resolve.

## Candidate contract

- Generate stable `request_assignment_id` and `request_part_id` values within the inbound turn before Task Generator runs; pass those IDs forward as inputs that the Task Generator must retain.
- One task can cover multiple facts for the same assignment. Distinct entities in the same domain need separate assignment IDs and separately linked tasks.
- A supported `requested_fact_key` must exist in the configured fact registry for the domain. A missing/unsupported key stays in the ledger as `mapping_status=unresolved`, `requested_fact_key=null`, with a bounded reason; it does not become a retrieval filter or fabricated column.
- Every assigned part must link to exactly one task with the same assignment and domain. Missing, duplicate, orphan, unresolved-part, or cross-domain task links fail closed.
- Unresolved parts remain explicit and cannot be routed to retrieval or promoted to supported claims.
- `task_role=optional` is not the user-intent flag. Unrequested enrichment requires explicit `request_link_status=unrequested_enrichment`, `user_requested=false`, and zero assignment/part links.
- The final compact context must preserve request-part IDs, mapping state, unresolved reason, ordering and task-part links.
- Coverage is assessed per part: supported claims need evidence; valid-empty cannot become out-of-stock; retrieval errors must retain `failure_kind` and `error_code`; unresolved capability/mapping gaps remain unanswered.

## Test results

The 30 synthetic cases cover single and multiple facts, mixed domains, distinct entities in one domain, unsupported facts, unknown owner, unresolved assignment, malformed/duplicate IDs, missing/incorrect links, cross-domain links, unrequested enrichment, projection loss/mutation, valid-empty semantics, retrieval failures and evidence-bound supported claims.

The local JavaScript run accepted **30/30 cases and 60/60 assertions** with no failures.

## Boundaries and next gate

- Source: [`tests/t418_request_part_v2_contract.js`](../tests/t418_request_part_v2_contract.js)
- Report: [`backups/t418_request_part_v2_contract_2026-10-28.json`](../backups/t418_request_part_v2_contract_2026-10-28.json)

This remains **local synthetic contract evidence**—not n8n runtime, LLM fact-extraction validation, approved physical domain field mapping, or integration with the main graph. The fact registry is synthetic. No workflow, Sheet, CRM, Qdrant, sender or external service was changed or called.

Next: port the contract to an isolated no-I/O n8n harness when n8n observability recovers; test actual-shaped prompts and a deterministic route through Task Generator, Build Final Tasks, Knowledge Builder, both compact contexts, Strategy/Writer context and Guard. Do not edit the main graph until physical field mapping and the additive schema are reviewed.
