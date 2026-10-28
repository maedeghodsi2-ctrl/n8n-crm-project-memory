# T-419 — Request-Part Integration Contract and Prompt/Output Fixture Plan

**Date:** 2026-10-28  
**Status:** DESIGN_CANDIDATE_NOT_IMPLEMENTED  
**Scope:** An additive design and planned synthetic prompt/output fixture set. No main workflow change is authorized by this document.

## Current-draft evidence

The saved `bale_crm 2` draft has assignment-level `request_assignments` from Planner, while the Task Generator output contract is `tasks/optional_domains`. Build Final Tasks drops the Planner assignment map and Knowledge Builder does not create or preserve stable per-fact request-part IDs. This gap is confirmed in [T-406](58_T406_PLANNER_REQUEST_PART_DATAFLOW_AUDIT_2026-10-27.md).

## Proposed additive contract

### 1. Planner's semantic proposal

For each independently requested entity, service, action or comparison, Planner proposes one assignment containing `request_text`, `owner_domain_candidate`, `request_kind`, and `requested_parts[]`. Each part contains the short explicit `request_text` and a `requested_fact_candidate`. These are semantic candidates, not physical column names.

### 2. Deterministic normalization before Task Generator

- Assign `request_assignment_id` and `request_part_id` deterministically within the current inbound turn after validating the Planner result.
- Resolve a domain and fact candidate only against an approved per-domain fact/alias registry and field crosswalk.
- A resolved field uses `mapping_status=assigned` and a canonical `requested_fact_key`.
- An unsupported/ambiguous fact remains in the ledger as `user_requested=true`, `mapping_status=unresolved`, `requested_fact_key=null`, and a bounded `unresolved_reason`. Never invent a source column or turn the candidate text into an executable filter.
- An ambiguous entity reference stays unresolved and routes to clarification; do not choose the first matching record.
- A greeting/direct reply must not create retrieval tasks. A genuine user request after a greeting must still be extracted.

### 3. Task Generator and same-domain entities

Each task must include `task_id`, `request_assignment_id`, `request_part_ids[]`, plus the existing `domain`, `task_role`, `task_type`, `mission`, and `filters` fields.

- Distinct entities in one domain require separate assignment IDs and separately linked tasks.
- Several facts for one entity may share a task only when the same source record and retrieval operation can resolve those facts; the task must list each requested part ID.
- A fact without an approved mapping remains in the request ledger and must not be linked to a retrieval task.
- A task without request IDs is allowed only for explicit optional enrichment: `task_role=optional`, `request_link_status=unrequested_enrichment`, `user_requested=false`, and empty assignment/part links. `task_role=optional` alone does not mean unrequested.

### 4. Required propagation and validation

| Existing stage | Required candidate behavior |
|---|---|
| Planner Agent | Propose separate assignments and requested fact spans; do not invent physical field names. |
| Deterministic normalizer/mapper | Generate stable per-turn IDs and resolve only through approved config. Preserve unresolved parts. |
| Task Generator Agent | Emit assignment-linked tasks and explicit part IDs; split different entities even if they share a domain. |
| CRM Dependency Check Agent | Preserve task ID, assignment ID, part IDs and link status; never merge unrelated assignments. |
| Build Final Tasks | Retain the complete assignment/part ledger; reject missing, duplicate, orphan or cross-domain links. |
| Knowledge Builder | Preserve the ledger beside retrieval aggregation and preserve `source_status`, `failure_kind`, `error_code`, and valid-empty vs error. |
| Build Answer Context | Carry all explicit parts, IDs and unresolved reasons without lossy projection. |
| Build Response Planning Context | Preserve each part and its coverage status through compaction. |
| Response Strategy Agent | Reference a stable `request_part_id`, not just free-form request-part prose. |
| Build Response Writer Context | Provide the right evidence per part; unresolved parts have no factual answer. |
| Response Guard | Check every requested part, evidence ownership, unresolved status and unrelated-entity leakage. |

### 5. Per-part coverage rules

- `supported`: requires evidence refs tied to the correct record and field.
- `valid_empty`: retrieval succeeded with no matching row; it is not proof of `out_of_stock`.
- `retrieval_error`, `transport_error`, `malformed_result`: preserve `failure_kind` and `error_code`, and do not flatten to valid-empty.
- Unsupported capability or unresolved mapping remains explicitly unresolved and cannot produce a factual claim.
- A mixed response can answer supported parts while leaving unsupported parts unresolved.

## Planned synthetic prompt/output fixtures

The companion JSON file contains 14 planned Persian-language fixtures. It is fixture design only; these cases have **not** been run against an LLM or the current n8n graph.

Key required cases include one product requesting both price and inventory; two different product entities in the same domain; mixed product price and service duration; unknown warranty field; ambiguous follow-up; optional-but-requested service fact; true unrequested enrichment; greeting-only and greeting-plus-question; valid-empty inventory; retrieval failure; and multi-entity comparison.

## Dependencies and release gates

- `DATA-008`: the exact physical duplicate-header positions and original header order remain unverified; Google Sheets OAuth access is unusable.
- `ID-001`: authoritative Business/Channel/Account/Platform-to-Customer mapping is not physically approved.
- `DATA-010`, `DATA-002/006/007`, `CFG-001`, and `SCOPE-001`: canonical context, source mappings, identity scope and configured capability/fact registry need approval.
- T-418 is local synthetic contract evidence (30/30 cases, 60/60 assertions), not n8n runtime or natural-language extraction proof. See [spec 69](69_T418_REQUEST_PART_LINEAGE_V2_2026-10-28.md).
- T-417's candidate graph runtime attempt remains unverified because n8n MCP calls failed; see [spec 70](70_T417_ACTIVE_INDEXER_ROUTE_GRAPH_CANDIDATE_2026-10-28.md).

## Next gate

When n8n access recovers, read T-417 execution history first. Then run the T-418 contract in a separate inactive/unpublished no-I/O n8n harness with these actual-shaped fixture inputs and inspect task/link projections. Do not edit the main graph until the source-field registry, physical mappings and additive output contracts have been reviewed. Keep `bale_crm 2` inactive/unpublished until explicit release approval.
