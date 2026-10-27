# T-408 — Planner-to-request-part mapper candidate (2026-10-27)

**Status:** `PASS_SCOPED_LOCAL_SYNTHETIC_PLANNER_MAPPING`  
**Scope:** pure JavaScript model with synthetic Planner output, tasks and domain fact registries. No n8n workflow, LLM, live source, network, or external I/O was invoked.

## Accepted result
- **18/18 cases PASS, 0 failures**.
- Source: [`tests/t408_planner_to_request_part_mapper_candidate.js`](../tests/t408_planner_to_request_part_mapper_candidate.js).
- Report: [`backups/t408_planner_request_part_mapping_2026-10-27.json`](../backups/t408_planner_request_part_mapping_2026-10-27.json).
- Prior gate: [T-406 static audit](58_T406_PLANNER_REQUEST_PART_DATAFLOW_AUDIT_2026-10-27.md); [T-407 lineage contract](59_T407_REQUEST_PART_LINEAGE_CONTRACT_CANDIDATE_2026-10-27.md).

## Candidate behavior
The mapper starts with explicit Planner assignments and explicit requested-part entries. It deterministically supplies turn-local assignment/part/task identifiers when omitted, links assignments to the single task for their configured domain, and preserves per-part `requested_fact_key` and `user_requested` semantics. Domain-specific allowed semantic fact keys are supplied by a proposed configuration contract `supported_fact_keys`; unsupported or unknown keys fail closed.

A task in `optional_domains` without a corresponding explicit user request does not create a request part and is marked `request_link_status=unrequested_enrichment` plus `user_requested=false`. It remains a diagnostic enrichment warning and receives `request_link_status=unrequested_enrichment` plus `user_requested=false` so downstream lineage validation can distinguish it from a broken link. If a request part exists in an optional domain, the part is still marked user-requested. This avoids conflating `task_role=optional` with “not requested”.

## Cases covered
- Current-style Planner assignment without a requested-parts list: block, do not guess.
- One fact, multiple facts for one entity, mixed product/service assignments.
- Requested part in an optional domain versus unrequested optional enrichment.
- Missing/unresolved owner, unconfigured domain, unsupported or missing fact key.
- Duplicate assignment/part IDs and domain/task ambiguity.
- Missing task for an assignment, task-role mismatch, owner mismatch.
- Deterministic ID assignment when source IDs are absent.

The output shape is reconciled with T-407: mapped tasks carry `request_link_status=mapped` and `user_requested=true`; optional enrichment without a request assignment carries `unrequested_enrichment` and `false`. The chain-level regression is recorded in [T-409](61_T409_PLANNER_LINEAGE_CHAIN_2026-10-27.md).

## Limits
This is a synthetic candidate only. In particular, `requested_parts` on Planner assignments and `supported_fact_keys` in domain configuration are **proposed contract fields**, not verified fields in the main workflow. The candidate does not test natural-language extraction, whether an LLM reliably creates these parts, field-level evidence sufficiency, or Response Strategy/Writer/Guard behavior. It assumes one task per selected domain, based on the archived 2026-10-14 Task Generator prompt; current-draft parity is not verified.

Read-only n8n MCP calls `get_workflow_details` and `search_executions` failed internally again on 2026-10-27. Therefore this result must not be counted as an n8n execution or integration PASS.

## Next gate
1. When n8n read-only access returns, verify only the relevant nodes and prompts in current `bale_crm 2` before any changes.
2. If the static gap persists, build a separate inactive/unpublished no-I/O n8n harness using actual-shaped Planner/Task Generator output and run both T-407 and T-408 cases.
3. Expand test fixtures to product-only, service-only, composite requests, multiple entities in one domain, multiple fact requests per entity, unsupported owner/domain, optional enrichment, retrieval empty/error and lost projections.
4. Do not promote candidate fields into the main graph until the isolated n8n suite passes and DATA-008 / ID-001 / physical source mapping are resolved or explicitly scoped.

No main workflow, caller, child, Sheet, CRM, Qdrant, gateway, Product Indexer, or send path was changed or executed.
