# T-407 — Request-part lineage contract candidate (2026-10-27)

**Status:** `PASS_SCOPED_LOCAL_SYNTHETIC_LINEAGE_CONTRACT`  
**Run scope:** local pure-JavaScript contract model only; no n8n, LLM, network, live workflow, or external I/O. **Not an n8n execution or production integration PASS.**

## Accepted local result

- 18/18 cases PASS; 0 failures.
- Report: [`backups/t407_local_request_part_lineage_contract_2026-10-27.json`](../backups/t407_local_request_part_lineage_contract_2026-10-27.json).
- T-406 static audit: [spec 58](58_T406_PLANNER_REQUEST_PART_DATAFLOW_AUDIT_2026-10-27.md).
- Latest prior accepted n8n result remains T-405 / Execution 3276: 12/12 synthetic harness cases and 42/42 assertions PASS.

## What the candidate contract checks

The validator models three linked levels without claiming that these fields currently exist in production:

1. **Planner assignment:** `request_assignment_id`, `request_text`, `owner_domain`, `request_kind`, `assignment_status`.
2. **Explicit requested answer part:** `request_part_id`, `request_assignment_id`, `owner_domain`, `request_text`, `requested_fact_key`, `user_requested`, `mapping_status`.
3. **Task linkage:** stable `task_id`, `domain`, and `request_assignment_ids`, preserved through the final compact context.

One assignment can have multiple distinct parts, such as price and inventory. An optional task can still represent an explicitly user-requested part. Multiple assignments in the same domain can be linked to one task only through an explicit assignment list; the validator does not infer that relation from similar text.

## Cases covered

| Case | Result |
|---|---|
| Legacy contract without request-part ledger is rejected | PASS |
| One valid part | PASS |
| Two facts for one entity remain separate | PASS |
| Mixed-domain assignments remain linked | PASS |
| Missing or duplicate request-part ID | PASS |
| Assignment/part owner mismatch | PASS |
| Orphan assignment reference | PASS |
| Missing task-to-assignment link | PASS |
| Projection drops a part or task link | PASS |
| Duplicate assignment ID | PASS |
| Unresolved owner / missing fact key | PASS |
| Optional task may still be user-requested | PASS |
| Multiple assignments in the same domain explicitly linked | PASS |
| Explicitly marked unrequested optional enrichment without a part link | PASS |
| Empty optional link without the explicit enrichment marker is rejected | PASS |

## Optional-enrichment contract reconciliation

A task with no `request_assignment_ids` is accepted only when it is optional and explicitly carries `request_link_status=unrequested_enrichment` plus `user_requested=false`. Missing links without those exact markers fail closed. This distinction allows genuinely opportunistic enrichment to remain diagnostic without manufacturing a user-requested part, while preserving explicitly requested optional tasks as mapped/user-requested.

## Interpretation and limits

This PASS is limited to the proposed schema and lineage integrity checks. It does **not** extract requested facts from natural language, prove that a fact is answerable from returned records, test actual Strategy/Writer/Guard behavior, or prove the live Planner and Task Generator produce these fields. In particular, the candidate field names must not be added to the main workflow based only on this test.

The most recent saved workflow snapshot inspected for T-406 is from 2026-10-14 and predates the main version recorded in the 2026-10-26 checkpoint. Current-draft parity could not be checked because both `search_workflows` and `get_workflow_details` returned internal n8n MCP errors in this session.

## Next gate

1. Retry read-only retrieval of only the relevant nodes from current `bale_crm 2`; no main workflow execution/edit.
2. If current-draft parity confirms the lineage gap, port the candidate into a separate inactive/unpublished no-I/O n8n harness and run the same integrity matrix there.
3. Extend acceptance with actual-shaped Planner outputs for product-only, service-only, price+inventory, mixed product/service, multiple entities in the same domain, an explicitly requested optional addition, genuinely unrequested enrichment, unresolved owner, valid-empty retrieval, retrieval failure, duplicate/missing IDs, and a missing request-part mapping.
4. Require the isolated n8n candidate to pass and perform read-back before considering any main-graph integration.
5. DATA-008 (duplicate `Customer_State` headers), ID-001 (authoritative operational identity), physical source mapping, and approved token/latency/cost budgets remain separate release gates.

No production workflow, caller, child workflow, source data, gateway, Indexer, or send path was changed or executed.
