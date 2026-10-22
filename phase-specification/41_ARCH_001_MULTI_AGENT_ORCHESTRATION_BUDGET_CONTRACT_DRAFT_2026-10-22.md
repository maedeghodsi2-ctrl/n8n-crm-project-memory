# ARCH-001 — Multi-Agent Orchestration, Evidence Boundaries and Budget Contract (Draft) — 2026-10-22

**Status:** DRAFT_CREATED; model/provider quotas and measurable performance thresholds remain to be verified from current provider usage and workload.  
**Priority:** MUST / Phase 1 design.  
**Dependencies:** ANS-001, ANS-002/003/004/006, SCOPE-001, DATA-010, TOK-001/002/003, PERF-001, QA-002.  
**Owner preference recorded in project scope:** specialist multi-agent architecture is preferred over one monolithic answer node; Groq is the preferred provider unless controlled measurement gives a reason to change. Historical TPM observations are not treated as current provider guarantees.

## 1. Design principle

Use multiple focused agents where separate reasoning reduces omission, increases evidence quality or supports parallelism. Do not create an Agent for every small deterministic transform: routing, normalization, deduplication, scope enforcement, field validation and evidence aggregation should stay deterministic where possible.

The goal is not “as many agents as possible.” The architecture must be a controlled graph with:
- non-overlapping role contracts;
- explicit request/context/evidence schemas;
- domain-scoped retrieval;
- predictable failure handling;
- minimal per-role prompt projection;
- measured per-call and total-turn token/latency/quality;
- one final writer and a deterministic Response Guard;
- no state/delivery claims made by an agent without evidence.

## 2. Proposed logical role map

Logical role names below are stable design responsibilities. Existing node names may differ; do not rename/re-wire the main workflow as a side effect of this draft.

| Logical role | Work owned | Required input projection | Required output contract | May do | Must not do |
|---|---|---|---|---|---|
| 0. Inbound Validator / Identity Resolver | Validate shape, trusted Business_ID, channel/user binding and idempotency identity | Current inbound envelope + trusted connector/workflow binding + config reference | accepted/rejected scope envelope, diagnostic codes | Reject invalid/ambiguous scope before reading customer data | Infer a tenant from text; pick first config; expose another tenant's context |
| 1. Customer Context Builder (deterministic) | Normalize current customer state and history to DATA-010 contract | Valid scope + source-backed context records + current inbound | Canonical Customer Context envelope/projection + provenance/warnings | Parse/validate known fields, dedupe current inbound, limit recent history | Generate facts, invent prior turns, decide delivery success, infer source authority |
| 2. Customer State & Style Analyst | Summarize customer status, supported style preferences, unresolved situation and potential handoff | Minimal durable memory + conversation summary/current state + up to five completed prior exchanges + current inbound separately | Structured state/style analysis with source refs and explicit/inferred/unknown label | Recommend style/status/clarification/handoff based on evidence | Turn inferred preference into permanent explicit fact; override opt-out or business policy |
| 3. CRM Questions Agent | Find answerable/previously answered customer-history questions and identify relevant memory updates | CRM retrieval evidence + customer context projection + explicit request tasks | Covered/unresolved CRM subquestions, candidate updates with source refs, unresolved reason | Use scoped history to answer history-related requests | Treat absent data as false/never happened; update storage itself |
| 4. Request Planner / Task Decomposer | Split one/multi-part request into required domain tasks, preserve exact filters | Current inbound + business capabilities/config + minimal context | `planner_tasks[]`: domain, task_type, mission, filters, required fields and source requirements | Produce explicit fan-out plan, preserve all requested parts | Fabricate a domain source, drop explicit filter silently, decide a source succeeded |
| 5a. Product Evidence Resolver | Retrieve/normalize product records and relevant fields | Product task + approved business-scoped lookup parameters | Product records, source refs, result state (found/empty/error/unsupported), missing fields | Report exact supported price/unit/stock/compatibility fields | Write/index records, infer stock from another product or stale/free-text evidence |
| 5b. Service Evidence Resolver | Retrieve/normalize service records and relevant fields | Service task + approved business-scoped lookup parameters | Service records, source refs, result state, missing fields | Report supported availability/duration/prerequisites | Borrow duration/status from another service or equate missing with unavailable |
| 5c. Other Domain Adapter (only when registered) | Retrieve approved technical/general/other domain source | Domain registry and task schema with allowlisted source | Same normalized result/evidence contract as domain adapters | Serve only configured/tested domains | Assume a general/technical source exists because planner enum includes it |
| 6. Knowledge Builder (deterministic aggregator) | Merge lookup outputs, preserve statuses and avoid duplicate records | Raw outputs + planned tasks + node execution metadata | Single evidence/knowledge envelope plus retrieval diagnostics per task/domain | Deduplicate by stable record/source key, count results, attach source IDs | Generate customer-facing claims or turn execution failures into empty success |
| 7. Response Strategy Agent | Decide which requested parts can be answered, partial/clarification approach and response ordering | Current request, customer-state analysis, planner tasks, evidence/unresolved envelope | Structured coverage strategy and response constraints | Prioritize supported facts, identify unknown/error parts, recommend clarification | Fill gaps with plausible claims; suppress a valid unanswered sub-question without policy |
| 8. Response Writer | Compose natural-language answer aligned to every covered/unresolved subtask and business style | Minimal projection of strategy, evidence, source refs and approved style | Valid structured answer: answer, answer_status, covered_requests, unresolved_requests, evidence, clarification/handoff fields | Answer supported parts; clearly label what cannot be confirmed | Conduct retrieval, invent prices/stock/durations, claim delivery, create or persist CRM updates |
| 9. Response Guard (deterministic) | Validate structure, evidence-to-claim support, completeness, units, status and unsafe claims | Writer JSON + original planned requests + evidence + business configuration | pass/blocked with concrete diagnostics; corrected/suppressed claim outputs by explicit rules | Block malformed or unsupported claims, check all planned subquestions, preserve unknown/error distinction | Invent evidence or replace grounded uncertainty with a default greeting |
| 10. Delivery adapter (future authorized channel task) | Deliver only under explicit channel consent/authorization and return receipt/status | Guard-passed answer + identity/config/contact permission + idempotency | provider receipt and lifecycle status | Return confirmed/failed/unknown according to provider evidence | Run during current isolated tests or represent prepared as delivered |
| 11. Persistence/Memory Committer (future implementation task) | Append turn and update state/summaries with safe versions/idempotency | Current turn, final response, delivery receipt, provenance and before/after state | persistence result/version and diagnostics | Commit history; roll summary/state forward only according to approved lifecycle | Call sender again to retry a state write; record sent without delivery evidence |

The intended existing logical roles from the project design—Customer State, CRM Questions, Product Evidence, Service Evidence, Response Strategy and Response Writer—are preserved. Knowledge Builder and Guard remain deterministic. This matrix does not require every row to be a separate language-model node; the implementation plan may use a Code node or sub-workflow when that is safer.

## 3. Orchestration and dependencies

1. **Sequential preconditions:** inbound validation → trusted business/channel binding → config validation → identity resolution → context projection. If any scope precondition fails, downstream Agents and retrieval do not run.
2. **Request planning:** produce all request sub-tasks with stable task IDs, explicit user filters and required evidence fields.
3. **Parallelizable work:** independent Customer State/Style analysis and CRM questions analysis may run in parallel with domain retrieval when inputs are already available and none requires another branch's result. Product/Service/registered domain lookups may run in parallel per planned task after scope+filters are fixed.
4. **Deterministic fan-in:** Knowledge Builder waits for the declared branches, records per-task statuses, deduplicates records using stable keys and preserves successful evidence even if another domain errors. Missing output from a branch is not silently classified as a valid empty result.
5. **Response planning/writing:** Response Strategy runs after required evidence has returned or timed out; Writer receives a minimal bounded projection, not the full raw retrieval payload or a full 100-message transcript.
6. **Final validation:** Writer → Response Guard is sequential; only a Guard-passed response may be considered ready for any separately authorized delivery adapter.
7. **Delivery and commit are later gates:** no real sending or persistence is part of this contract draft. In a later authorized implementation, delivered status requires a provider receipt/approved confirmation; memory rollover/write handling follows DATA-004/005/010.
8. **Deadline/failure rules:** each branch declares timeout, retry and output contract; the whole turn must stop or degrade safely after configured limits. A failed adapter cannot be papered over as `found=false`.
9. **No uncontrolled fan-out:** planner tasks must be de-duplicated and domain calls bounded by configured maximum concurrency/call count. When a request exceeds budget, prioritize or partially answer transparently rather than spin unbounded model calls.

## 4. Shared structured contracts

### Planner task (illustrative)

```json
{
  "task_id": "TASK-SYN-001",
  "domain": "product",
  "task_type": "lookup",
  "mission": "Find the requested product and the exact fields needed to answer price and stock",
  "filters": {"product_name": "synthetic item", "Business_ID": "BIZ_SYN_A"},
  "required_fields": ["Product_ID", "Price", "price_currency_unit", "Stock_Status"],
  "source_requirements": {"approved_source_required": true, "freshness_required_for": ["Stock_Status"]}
}
```

### Domain result state

Every lookup task must have one explicit result state such as:
- `FOUND`: one or more scoped valid records with source refs;
- `VALID_EMPTY`: the source ran successfully and returned zero relevant records;
- `SOURCE_ERROR`: timeout/HTTP/credential/parser/provider error with diagnostic;
- `UNSUPPORTED`: no configured approved source/adapter for the requested domain;
- `INVALID_RESULT`: response does not satisfy the agreed schema;
- `BLOCKED_SCOPE`: business/customer/domain filter is not safe or valid.

These states are not interchangeable. A timeout is not “out of stock”; an unsupported source is not “no records found.”

### Response writer output

The current Guard has a structured `answer-system/0.1.0`-style envelope with `answer`, `answer_status`, `covered_requests`, `unresolved_requests`, `evidence`, `clarification_required`, `diagnostics` and `crm_updates` candidates. This remains a compatibility reference; final task/claim/evidence structures must be versioned and reconciled under ANS-001/003/004/006. Writer's evidence refs must resolve to Knowledge Builder/source refs and each requested subtask must be covered or explicitly unresolved.

## 5. Token, latency, quota and quality contract

Do not hard-code a historical provider TPM number as current truth. ARCH-001 is complete only when current account/model limits are verified, or an explicit not-available limit is recorded with a conservative operating cap.

Record per LLM call where the provider returns it:
- logical role, model/provider ID and version;
- prompt/input tokens, completion/output tokens and total tokens;
- latency and finish reason;
- retry count, status/error code, rate-limit/quota indication;
- whether output parsed and which assertions/evidence coverage passed.

Measure per-turn aggregate:
- sum of all LLM input/output tokens, including retries;
- total latency and critical-path latency;
- answer coverage and unsupported-claim rate;
- clarification/handoff correctness;
- missing/contradictory evidence handling;
- safe-degradation behaviour during quota/timeout/error.

Character count may be used as a proxy only when explicitly labelled a proxy. Numeric targets for latency/token/cost are not invented here: capture a fixed-workload baseline first, then set thresholds with the owner.

## 6. Context projection / memory policy

- Long-term `Memory_Summary`, rolling `Conversation_Summary/Current_State`, five recent completed exchanges and the current inbound are distinct inputs.
- The recent window baseline is **five prior completed customer+assistant exchanges**, chronological and with provenance; 10 turns is comparison-only unless it proves a measurable benefit.
- Current inbound is a separate field and must never be duplicated in Recent_Turns.
- Each role receives only the fields it needs; not all five exchanges are sent to every Agent by default. Per-role projection must be documented and measured.
- References outside reliable recent context should cause a targeted clarification when durable memory does not resolve them; do not force a guess.
- Customer/style inference stays labelled inferred/unknown, not written back as explicit fact. Opt-out and business policy are never delegated to an LLM to override.

## 7. Failure, retry and fallback policy

- Malformed structured output: reject/repair once only if configured; if still invalid, safe fallback with a diagnostic. Do not drop Response Guard to save tokens.
- Rate limit/TPM: follow provider retry-after/backoff if supplied; otherwise use bounded configured retry policy. On exhausted quota, return a safe partial/clarification result only from already verified evidence; never replace missing evidence with a guess.
- Retrieval timeout: task state is `SOURCE_ERROR`, not `VALID_EMPTY`.
- One domain fails while another succeeds: preserve verified evidence from the successful domain, mark failed subtask unresolved, and avoid statements about the failed source.
- Strategy/Writer failure: do not synthesize an answer from unvalidated raw records. Apply a defined safe response/clarification policy with diagnostics.
- Guard blocked: no delivery or persistence claim; no CRM memory roll-forward.
- Persistence failure after future confirmed delivery: retry persistence only. Never re-run the sender to fix a write.
- Every retry carries a scoped idempotency key and is visible in diagnostics/usage metrics.

## 8. Acceptance criteria

1. Every logical role has a distinct input/output contract, source responsibilities and prohibited behaviours.
2. Domain adapters are called only for configured domains after business+customer scope passes.
3. Parallel branches cannot multiply or cross-wire input items; output is merged with source IDs and per-task status.
4. Successful empty, error, unsupported, blocked scope and malformed result are distinguishable in the final evidence envelope.
5. Every planned sub-request is either evidenced/covered or present in unresolved requests with reason.
6. Response Writer has no authority to assert unsupported facts and Response Guard is always the last answer-validation stage.
7. Current inbound is kept separate from memory/history; five completed exchanges are baseline; role projections are measured.
8. Actual provider quotas/models are verified and a controlled fixed-workload baseline records tokens, latency and quality.
9. Rate-limit, timeout, malformed output and branch failure have a tested bounded safe fallback.
10. No LLM Agent writes sheets/state or sends a real message during Phase 1 contract tests.
11. Any extra Agent or parallel branch must prove positive quality/latency/completeness value over the simpler design; otherwise keep deterministic logic.
12. The integrated no-I/O suite records actual outputs and business assertions and keeps all harnesses inactive/unpublished.

## 9. Open decisions and scope guard

- Exact first-release channel order remains open; the channel-neutral architecture is required before any channel connector rollout.
- Current model/provider availability and quotas must be verified when the authorized provider-usage task is run; historical 8000 TPM notes are not a contract.
- Exact domain enablement comes from SCOPE-001 and CFG-001, not from the existence of planner enums.
- Agent names may follow the existing workflow's conventions, but responsibility boundaries and structured output contracts must not be merged into one opaque response node.
- This draft changes documentation only. It does not change node count, agent order, prompts, credentials, workflow active status, Sheets, senders or Qdrant.
