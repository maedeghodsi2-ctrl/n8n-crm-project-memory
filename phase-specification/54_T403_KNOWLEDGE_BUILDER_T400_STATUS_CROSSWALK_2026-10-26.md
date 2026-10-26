# T-403 — Knowledge Builder ↔ T-400 retrieval status crosswalk (2026-10-26)

**Status:** `PASS_SCOPED_SYNTHETIC_KB_STATUS_MAPPING`. The saved main workflow was inspected read-only; candidate mapping rules were tested in a separate in-memory harness. No main node was changed or executed.

## Final accepted run

- Execution **3272**, status success.
- **17/17 scenarios PASS; 20/20 assertions PASS; 0 failures.**
- Harness: [CRM T-403 Knowledge Builder Status Mapping Contract — Synthetic No I/O](https://desktop-60tp8ff.tail10f800.ts.net/workflow/1tWmK0AyiS8xkgd1)
- Workflow ID: `1tWmK0AyiS8xkgd1`; version: `69ed7e1c-22b2-4faa-b3e1-a3d749405b54`; post-run inactive, `activeVersionId=null`, 2 nodes, no credentials and no external I/O.
- Exact code: [t403_knowledge_builder_status_mapping_node.js](../tests/t403_knowledge_builder_status_mapping_node.js)
- Result: [t403_knowledge_builder_status_mapping_execution3272_2026-10-26.json](../backups/t403_knowledge_builder_status_mapping_execution3272_2026-10-26.json)

## Read-only findings from main `bale_crm 2`

Inspected saved version `2876a51e-a8f6-4a2e-ac2a-15fab14e4f51`, 72 nodes, inactive and unpublished.

1. `Knowledge Builder.extractError()` converts an error object to message/description/name/JSON string. It does not preserve a structured code or typed cause through that helper.
2. `recordAttempt()` currently sets an attempt to `error` whenever `extractError()` returns a message; otherwise an array is `success` or `empty`; otherwise `count=0` becomes `empty`; other missing arrays become `missing_result`.
3. Thus the existing code loses the distinction between `application_error` and `transport_error`, and it can classify `count=0` without a valid `products[]/services[]` array as `empty`.
4. The returned `retrieval.domains[domain]` has the legacy status plus `has_failures`, `coverage_complete`, `searches`, `errors`, and result counts. `searches` retains `error` as text, but currently has no dedicated `source_status`, `failure_kind`, or `error_code`.
5. The top-level `retrieval.failed_domains` includes legacy `error` and `missing_result`. `required_retrieval_complete` is calculated only from required tasks/domains, whereas top-level `overallStatus` uses failures from every requested domain. Therefore an optional-domain failure can make overall status `partial` or `failed` even if every required domain succeeded. That is a policy question to validate, not automatically a defect.
6. `Build Answer Context` carries each domain's `status`, `required`, `coverage_complete`, `has_failures` and counts into the compact context. It serializes each search error as a bounded string, so typed failure details would need an explicit field-preserving projection. The downstream `Response Guard` has recovery handling for required domains whose status is `error` or `missing_result`, adding deterministic unresolved parts from the message. It does not currently have a branch for native T-400 statuses such as `transport_error` or `invalid_result_schema`.

## Proposed compatibility crosswalk (not implemented)

| T-400 normalized status | Legacy attempt status for current consumers | Additional metadata to preserve | Behavior |
|---|---|---|---|
| `success` | `success` | `source_status=success`; error metadata null | Preserve valid rows and record IDs |
| `empty` | `empty` | `source_status=empty`; error metadata null | Valid only when a real, correctly typed domain array exists and is empty |
| `application_error` | `error` | `source_status`, `failure_kind=application_error`, `error_code`, message | Fail closed; no result rows consumed |
| `transport_error` | `error` | `source_status`, `failure_kind=transport_error`, `error_code`, message | Fail closed; distinguish from application error |
| `missing_result` | `missing_result` | `source_status=missing_result`, code/message | Never infer empty from count alone |
| `invalid_result_schema` | `error` | `source_status`, `failure_kind=invalid_result_schema`, code/message | Reject malformed/wrong-typed result |
| `invalid_request` | `error` | `source_status`, `failure_kind=invalid_request`, code/message | Reject unsupported domain/request |
| Unknown future status | `error` | `source_status` as received, `failure_kind=unknown_normalized_status`, stable code | Fail closed; no rows consumed |

This preserves the legacy statuses used by current downstream logic while retaining the richer error taxonomy as additive fields. It is only a proposed contract; no code in the main workflow was modified.

## Evidence from T-403

The synthetic suite also confirmed:
- application and transport failures keep legacy status `error`, but their `failure_kind` and `error_code` stay distinct;
- required failures map to `has_failures=true`, no usable records, and a deterministic unresolved request part;
- valid `empty` stays distinct from `missing_result`;
- mixed success + error yields `partial` for the domain and retains the failure details;
- fewer outputs than tasks is a coverage failure;
- no task/no attempt stays `not_requested`;
- an unknown status fails closed.

## Decisions still open

1. **Optional failure policy:** should a failed optional query only populate diagnostics, or should it set global `retrieval.status=partial`? The current code treats any requested-domain failure as contributing to overall status, even if `required_retrieval_complete=true`.
2. **Typed failure fields:** add source status/cause/code as additive diagnostics in a candidate, or only persist them in attempt-level `searches`? Preferred default is attempt-level fields plus compact domain-level failure summaries, without duplicating payloads.
3. **Downstream compact projection:** `Build Answer Context` currently reduces search errors to text. Preserve `failure_kind`/code in a compact diagnostic object for Guard/Writer, without passing stack traces or large payloads.
4. **Caller boundary:** T-398 tested mock subworkflow envelopes, but it is not a runtime test of production Product/Service children or gateway. T-402 is a bridge contract model, not their integration.

## Safety and next gate

No main workflow, Execute Sub-workflow caller, Product/Service child, Sheet, CRM, Qdrant, gateway, sender or Product Indexer was executed or changed. Main workflow remains inactive/unpublished.

Next: build a smaller synthetic aggregation matrix for required-versus-optional error policy and the additive error metadata projection, then decide the default policy from explicit acceptance assertions. Keep any code candidate separate; production integration remains gated by physical source mapping and safe caller-boundary verification.
