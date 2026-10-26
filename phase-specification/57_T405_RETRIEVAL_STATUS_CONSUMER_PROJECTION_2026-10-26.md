# T-405 — Retrieval status consumer projection and request-part contract (2026-10-26)

**Status:** `PASS_SCOPED_SYNTHETIC_CONSUMER_PROJECTION_CONTRACT`. This is a contract-model test, not execution of main workflow consumers or an LLM.

## Final accepted run

- **Execution 3276 — success**
- **12/12 cases PASS; 42/42 assertions PASS; 0 failures**
- Workflow: `CRM T-405 Retrieval Status Consumer Projection Contract - Synthetic No I/O`
- ID: `9oZrIVrIa85UUade`; version ID: `df0bf501-0647-4d87-9e7f-a541db164233`
- Post-run read-back: inactive/unpublished, `activeVersionId=null`, 2 nodes, no credentials and no external-I/O node.
- Source code: [t405_retrieval_status_consumer_projection_node.js](../tests/t405_retrieval_status_consumer_projection_node.js)
- Report: [t405_retrieval_status_consumer_projection_execution3276_2026-10-26.json](../backups/t405_retrieval_status_consumer_projection_execution3276_2026-10-26.json)
- [Open the isolated n8n harness](https://desktop-60tp8ff.tail10f800.ts.net/workflow/9oZrIVrIa85UUade)

Execution 3275 is excluded from accepted evidence: its test condition compared the enum `requiredReadiness="ready"` to the boolean `required_retrieval_complete=true`. The condition was corrected to test these separate fields, and only Execution 3276 is counted.

## What was tested

| Scenario | Expected contract | Result |
|---|---|---|
| Required product success + optional service transport error, where service is explicitly requested | Global retrieval remains partial; required retrieval is ready; service availability remains unresolved; final answer partial | PASS |
| Required success + optional failure that is truly unrequested enrichment | Keep global diagnostic, do not add an unresolved user request part; answer may be complete on the explicitly requested parts | PASS |
| Required product error + optional service success | Optional result cannot substitute for failed required product evidence; answer partial if service part is supported, product part unresolved | PASS |
| Required valid-empty result | Search execution can be ready, but no record means requested fact remains unresolved and answer is unable_to_verify | PASS |
| Required missing result | Required readiness blocked; no result is fabricated | PASS |
| Invalid result schema and transport failure | Proposed additive projection preserves `source_status`, `failure_kind`, and `error_code` across compact-context layers | PASS |
| No explicit request-part mapping for an explicitly requested task | Status determination is blocked with a diagnostic; do not guess the user intent or the unresolved key | PASS |
| No required domains | Readiness is explicitly `no_required_domains`, not confused with evidence that required work completed | PASS |
| Mixed valid success + valid-empty attempts for the same required domain | Retrieval readiness and per-request-part answerability are evaluated separately | PASS |
| Current compact projection vs proposed projection | Confirms current mapping drops typed error metadata while proposed additive projection preserves it | PASS |

## Read-only source crosswalk behind the test

See [specification 56](56_RETRIEVAL_STATUS_CONSUMER_CROSSWALK_2026-10-26.md) for the exact consumer map of the main saved draft.

Key findings:
- `Build Answer Context` and `Build Response Planning Context` reconstruct search summaries using status, query, counts, IDs and error text; they do not currently retain typed `source_status/failure_kind/error_code` fields if such fields are added upstream.
- `Response Strategy Agent` receives top-level and domain metadata and says a requested domain that is partial/failed/truncated/incomplete cannot result in a complete answer.
- `Response Guard` deterministic retrieval recovery/disclosure loops filter by domain `required=true`; they do not independently reset a Strategy partial to complete.
- Therefore a task’s `task_role=optional` is **not** equivalent to “the customer did not request this answer part”. Explicit request-part mapping is required.

## Proposed additive contract

Do not remove or repurpose the current legacy status fields. Preserve:
- global diagnostic `retrieval.status`;
- `required_retrieval_complete` as a retrieval execution/coverage flag (not as a guarantee of final answer completeness);
- per-domain `status/required/coverage_complete/has_failures/counts`;
- per-search `source_status`, `failure_kind`, `error_code`, and bounded `error`;
- task-to-answer mapping: `task_id`, `domain`, `task_role`, `request_part_id`, `user_requested`, `retrieval_status`, and whether returned evidence supports the explicit requested fact.

Answerability should then be evaluated per explicit request part:
- If `user_requested=false`, a failed optional enrichment remains diagnostic only.
- If `user_requested=true` and its retrieval fails, the mapped request part remains unresolved regardless of task role.
- If retrieval is valid-empty, the retrieval attempt may be complete, but the requested fact remains unresolved because no record supports it.
- If the request-part mapping is missing for an explicitly requested task, stop and flag the mapping gap; do not invent an unresolved key.

This is a proposal verified in the synthetic model only; it has **not** been implemented in the main workflow.

## Limitations

- The test is a candidate semantic projection model. It does not execute `Build Answer Context`, `Build Response Planning Context`, actual Agent prompts, `Build Response Writer Context`, or `Response Guard`.
- No live LLM answer status was tested.
- No main workflow, real caller/child, Sheet, CRM, Qdrant, HTTP gateway, Product Indexer, or sender was invoked.
- Physical `CRM_Final` and duplicate `Customer_State` mappings remain unresolved.
- Provider token/latency budgets remain unmeasured and unapproved.

## Next gate

Read-only inspect the planner's generated tasks and identify an explicit, stable request-part mapping rule that can be tested against product-only, service-only, composite-request, and opportunistic-enrichment fixtures. Then build a separate no-I/O candidate projection test using actual-shaped synthetic Planner outputs. Do not edit the main Builder/Strategy/Writer/Guard until that candidate passes and the physical source/identity blockers are independently resolved.
