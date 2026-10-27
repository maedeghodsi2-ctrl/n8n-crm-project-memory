# T-406 — Planner request-part data-flow audit (2026-10-27)

**Status:** `PARTIAL_STATIC_FINDING_CURRENT_DRAFT_PARITY_BLOCKED`  
**Purpose:** Determine whether the saved Planner → Task Generator → final task context carries a stable mapping from each explicit user-requested answer part to the task/evidence that can resolve it.

## Evidence and freshness

- Read-only repository artifact inspected: [`backups/bale_crm_2_t233_pretest_live_snapshot_2026-10-14.json`](../backups/bale_crm_2_t233_pretest_live_snapshot_2026-10-14.json), captured 2026-10-14T20:58:43.772Z.
- Snapshot workflow: `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`, version `260f1654-e0d5-409b-af9c-0e773f595a96`, 72 nodes, inactive/unpublished.
- T-405 accepted contract evidence: [spec 57](57_T405_RETRIEVAL_STATUS_CONSUMER_PROJECTION_2026-10-26.md), [source](../tests/t405_retrieval_status_consumer_projection_node.js), [report](../backups/t405_retrieval_status_consumer_projection_execution3276_2026-10-26.json).
- **Freshness limit:** the snapshot is older than the main saved draft version recorded in the T-404/T-405 checkpoint (`2876a51e-a8f6-4a2e-ac2a-15fab14e4f51`). Read-only n8n `search_workflows` and `get_workflow_details` calls returned internal tool errors in this session. This audit does not claim that every inspected node still matches the current draft.

## Static findings from the saved snapshot

### 1. Planner produces assignment-level ownership, not a complete answer-part ledger

The Planner Agent system prompt asks for an object containing `planner_status`, `required_domains`, `optional_domains`, and `request_assignments`. Each assignment must contain:

- `request_text`
- `owner_domain`
- `request_kind` (`record_request` or `service_request`)
- `assignment_status` (`assigned` or `unresolved`)

The prompt asks for a separate assignment per independently requested record/service/action. It does **not require** a stable `request_assignment_id`, a field-level `request_part_id`, or the requested fact/attribute list. Therefore, this contract can help distinguish ownership of a product versus a service, but it cannot by itself prove that a request for both price and inventory has two separately traceable answer parts.

### 2. Task Generator's required output contract drops that assignment map

The Task Generator receives the Planner object in `planner_output`, with `required_domains` and `optional_domains` removed from the nested copy because they are projected separately. It is instructed to return only:

```json
{
  "tasks": [
    {
      "domain": "",
      "task_role": "",
      "task_type": "",
      "mission": "",
      "filters": {}
    }
  ],
  "optional_domains": []
}
```

It is also instructed to create exactly one task per selected, available domain. No request-part reference is required on a task. The downstream CRM Dependency Check output contract likewise returns only `tasks` and `optional_domains` while preserving task fields.

### 3. Build Final Tasks and downstream compact contexts do not reconstruct stable request-part ownership

In the inspected snapshot:

- `Build Final Tasks` parses Task Generator output and creates `planner_tasks` from `parsed.tasks`. Its returned context includes the original message and the tasks, but the code does not copy Planner `request_assignments` into the final context.
- `Knowledge Builder` reads `Build Final Tasks.planner_tasks`, produces normalized task summaries and emits `request.tasks` plus `request.requested_domains`; the return contract has no separate request-assignment/answer-part ledger.
- `Build Response Planning Context` forwards `request.tasks` and `requested_domains`, plus per-domain retrieval metadata. It does not create a stable request-part map.
- `Response Strategy Agent` requests `sections_to_cover[].request_part` as a string. The inspected schema does not require that string to be a stable ID linked to Planner's assignments or to a requested field key.
- T-405's synthetic fixtures provide `answer_parts` explicitly. The accepted T-405 result therefore proves the candidate semantic rule when that mapping exists; it does **not** prove that the live workflow currently generates or propagates the mapping.

## Conclusion

The archived graph shows a likely hand-off gap between assignment-level Planner intent and field-level answerability. An explicit request-part map appears to be absent from the required output contracts and from the compact context projection. **This is a static finding on the 2026-10-14 snapshot, not a confirmed defect in the current draft until live parity is re-read.**

No workflow was changed or executed for T-406. No LLM, caller/child workflow, Google Sheets, CRM, Qdrant, HTTP gateway, Product Indexer, or sender was invoked.

## Proposed additive contract (candidate only; not implemented)

Keep assignment identity separate from each requested answer part because one entity assignment can contain several explicit facts:

- `request_assignment_id`: stable within the current inbound turn; identifies a distinct entity/service/action request.
- `request_part_id`: stable within that same turn; identifies one explicit fact, attribute, action, or comparison part.
- `request_text`: short span from the current user message.
- `owner_domain`: exact configured domain or null when unresolved.
- `request_kind`: assignment-level `record_request` / `service_request` (retain current meanings).
- `requested_fact_key`: configuration-resolved semantic key for the requested fact/action; not an invented source column. Keep mapping unresolved if the configured data dictionary cannot support it.
- `user_requested`: explicit boolean; do not infer this from `task_role`.
- `mapping_status`: `assigned` / `unresolved`, with a bounded reason where unresolved.

Every task may reference one or more `request_assignment_id` values. Preserve the separate answer-part ledger through Build Final Tasks, Knowledge Builder, Build Answer Context, Build Response Planning Context, Strategy/Writer context and Guard without lossy stringification. Evidence and coverage must be evaluated per request part, not only per domain. If an explicit request part cannot be mapped, fail closed and do not fabricate an unresolved key.

Compatibility requirements:

1. Do not repurpose legacy `required_domains`, `optional_domains`, `task_role`, global `retrieval.status`, or `required_retrieval_complete`.
2. `task_role=optional` is not evidence that a task is unrequested.
3. A valid-empty retrieval can be complete as an execution but cannot support an absent fact.
4. A failed unrequested enrichment remains diagnostic; a failed explicitly requested part remains unresolved.
5. Preserve `source_status`, `failure_kind`, and `error_code` alongside legacy statuses across compact-context projections.
6. Keep one task per domain only if the mapping can still distinguish multiple entities/parts within that domain; otherwise, split tasks or introduce a verified assignment-to-record association rather than merging unrelated requests.

## Next gate

1. Regain read-only access and inspect current draft version `2876a51e-a8f6-4a2e-ac2a-15fab14e4f51` before treating the archived findings as current. Compare only the relevant nodes: Planner Agent, Task Generator Agent, CRM Dependency Check Agent, Build Final Tasks, Knowledge Builder, Build Answer Context, Build Response Planning Context, Response Strategy Agent, Build Response Writer Context, and Response Guard.
2. If the gap remains, create an isolated no-I/O candidate using exact-shaped synthetic fixtures derived from the current prompt/output contracts. Include product-only, service-only, mixed-domain requests, multiple facts for one entity, multiple entities in one domain, genuinely unrequested enrichment, unresolved owner, valid-empty, retrieval failure, duplicate IDs, and missing mapping.
3. Require a PASS for mapping preservation and fail-closed behavior, then perform a separate current-draft integration review. Do not edit the main workflow until the candidate passes and independent blockers DATA-008 (duplicate Customer_State headers) and ID-001 (authoritative operational identity source) have been resolved or explicitly scoped out for the proposed release.
