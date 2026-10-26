# Read-only retrieval status consumer crosswalk — main draft (2026-10-26)

**Workflow read:** `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`, saved draft version `2876a51e-a8f6-4a2e-ac2a-15fab14e4f51`, 72 nodes, inactive/unpublished.  
**Scope:** saved node code, parameters and connections only. No workflow execution or mutation.

## Consumer map

| Consumer | What it receives | Status behavior visible in saved source | Finding |
|---|---|---|---|
| Knowledge Builder | Raw retrieval outputs from the configured caller nodes | Builds per-domain `status`, `required`, `coverage_complete`, `has_failures`, `searches`, `errors`; creates top-level `retrieval.status`, `required_retrieval_complete`, requested/required/successful/partial/failed domain lists | Current attempt parser maps an error object to generic `error`; array shape determines `success/empty`, but `count=0` without the required array is currently also treated as empty. `failed_domains` only includes `error/missing_result`, not `partial`. |
| Build Answer Context | KB aggregation object and domain knowledge arrays | Preserves top-level `retrieval.status` and `required_retrieval_complete`; projects each domain's `status`, `required`, `coverage_complete`, `has_failures`, counts, truncation and bounded searches | In the explicit search-object projection, it preserves status/query/counts/IDs/error text but drops additive `source_status`, `failure_kind`, and `error_code` if those were added upstream. It also omits the top-level successful/partial/failed domain lists. |
| Product Evidence Analyst | Product request/tasks, `retrieval.domains.product`, `knowledge.product` | Uses the domain-specific status as the source of retrieval status; instructed to report partial/error/missing/truncation honestly; distinguishes field-level missing attributes from retrieval failure | No top-level global status is explicitly passed in its user prompt. Domain metadata is the operative input. |
| Service Evidence Analyst | Request/business context, `retrieval.domains.service`, `knowledge.service` | Uses service-specific status and `coverage_complete`; explicitly must not invent partial status when supplied status/coverage are complete | Per-domain status is the operative input, not the top-level status. |
| CRM Question Prioritizer | Request/context, product/service source records, selected product status/count and service status | Direct factual queries should not ask an unrelated question merely because retrieval is partial; empty product results suppress current questions and preserve unresolved request | It receives selected product/service status, not the explicit `required_retrieval_complete` flag or the complete all-domain status object in the current user prompt. |
| Build Response Planning Context | Answer Context object and analyses | Rebuilds compact domain metadata and passes top-level `retrieval.status`, `required_retrieval_complete`, requested domains, per-domain `required/coverage_complete/has_failures`, plus issues into Strategy context and generic source data | Its per-search projection also reconstructs search items with status/query/counts/truncation/record IDs/error text, discarding typed error cause/code fields if upstream had them. |
| Response Strategy Agent | Full serialized Response Planning Context | Has a generic source-coverage rule: when **a requested domain** is partial, failed, truncated or incomplete, response status cannot be complete; preserve supported facts but mark affected parts unresolved | This rule is broader than the deterministic Guard’s required-domain check. An optional-but-requested domain failure can still lead Strategy to set response status partial/unable-to-verify even if all required-domain checks pass. |
| Build Response Writer Context | Strategy result plus planning context | Passes through `retrieval` and `source_data`, along with per-domain record/evidence context, without introducing a separate readiness field | Does not independently reconcile global retrieval status against required readiness. |
| Response Writer Agent | Full serialized writer context | Must disclose real gaps when retrieval is empty/partial/error/missing, copy Strategy unresolved requests unless evidence actually resolves them, and stay grounded | It receives both global and per-domain retrieval metadata; no rule in the inspected prompt gives `required_retrieval_complete=true` precedence over requested optional-domain errors. |
| Response Guard | Writer JSON plus writer context | Direct retrieval recovery/disclosure loops are guarded by `if (!m.required) continue`; required `error/missing_result` creates unresolved parts; required `partial/error/missing_result` or incomplete coverage downgrades complete to partial. There is no read of the top-level `ctx.retrieval.status` in the inspected Guard code path | Deterministic recovery is domain/required scoped. The Guard does not itself reset a Strategy/Writer partial status to complete just because every required domain succeeded. It also does not add its own disclosure for a failed optional domain; the Writer/Strategy may already have reported it. |

## Status fields that currently reach the Strategy path

The saved Build Response Planning Context output contains:
- top-level `retrieval.status`;
- top-level `retrieval.required_retrieval_complete`;
- `retrieval.requested_domains`;
- per-domain `status`, `requested`, `required`, `coverage_complete`, `has_failures`, result/included/omitted counts, truncation and searches;
- `retrieval.issues`;
- `source_data.domains[domain].retrieval` with domain-specific coverage metadata and source records.

It does **not** currently materialize a distinct enum such as `answer_readiness=ready|partial|blocked|no_required_domains`. Any such enum is still a proposed contract, not an existing production field.

## Corrected interpretation of T-404

T-404 proves only the aggregate contract model:
- global retrieval status can be partial when an optional retrieval attempt fails;
- required-retrieval-complete can independently remain true;
- the Guard’s deterministic required-domain recovery path does not create a required unresolved part solely for optional failure.

T-404 does **not** prove the final answer remains `complete` in that case. The Strategy prompt’s generic coverage rule can still treat a failed optional-but-requested domain as an answer coverage gap, and the Writer receives that same status context. Therefore optional failure policy must be applied with awareness of the Planner’s semantic distinction between “optional to the main task” and “requested as an additional part”.

## Additive metadata proposal (not implemented)

Keep existing status values for compatibility, but each attempt should carry:
- `status`: legacy consumer category `success|empty|error|missing_result`;
- `source_status`: normalized T-400 state;
- `failure_kind`: application/transport/schema/request/unknown classification or null;
- `error_code`: stable machine code or null;
- `error`: bounded human-readable text, never stack/credential/raw payload.

Pass these fields through Build Answer Context and Build Response Planning Context without lossy object-to-string coercion. Do not change current top-level retrieval status semantics solely to fix metadata loss. If a separate `answer_readiness` field is introduced, define its rule over actual explicit request parts, not only a global retrieval status or the presence of any optional task.

## Next acceptance gate

Create a no-I/O consumer-projection regression with cases for:
1. optional failed domain, required domain successful, but optional task is explicitly part of the requested answer;
2. opportunistic optional enrichment that is not a user-requested answer part (only if the Planner contract can represent this distinction);
3. required error with optional success;
4. global partial with all required domain coverage complete;
5. missing/transport/schema error metadata survives both compact projections.

Expected final answer status cannot be asserted from T-404 alone; compare the exact Strategy/Writer/Guard contract on synthetic contexts. Keep main `bale_crm 2` unchanged until this passes and any policy change is separately accepted.

## Safety

No main workflow, Agent, Guard, caller, child workflow, Sheet, CRM, Qdrant, HTTP gateway, Product Indexer, sender or live customer data was executed or changed in this read-only crosswalk.
