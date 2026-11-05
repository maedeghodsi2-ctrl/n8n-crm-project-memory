# Response Capacity & Phase 1 Completion Roadmap

Created: 2026-11-04
Project: bale_crm 2 / Response System Phase 1
Main workflow: 5JoiNHqrA5YFLnYS (bale_crm 2)
Current isolated candidate: grZVbshtRVbwmz89 (T-452–T-461 response/context candidate)

## Mission

Complete Phase 1 response generation with predictable context sizing, evidence-safe domain retrieval, provider-compliant capacity management, bounded parallelism, and measurable end-to-end reliability.

This is the single task register for the remaining work. Phase 2 customer-data extraction and post-response Sheet updates remain out of scope until Phase 1 is accepted.

## Non-negotiable provider constraint

Groq's current Acceptable Use & Responsible AI Policy prohibits exceeding published rate limits or usage limitations by registering multiple accounts or orchestrating usage across multiple organizations. Therefore this project must NOT distribute one CRM workload across separate Groq organizations/accounts to aggregate their quotas unless Groq grants an explicit written exception for this workload.

Multiple API keys within one Groq organization do not create independent organization-level rate-limit buckets. Projects can have lower custom limits but cannot exceed their parent organization's limits. The production design will use one approved organization/contract capacity, an internal scheduler, request minimization, and a formal Groq quota/exception request if required.

Official references:
- https://console.groq.com/docs/legal/ai-policy
- https://console.groq.com/docs/rate-limits
- https://console.groq.com/docs/projects
- https://console.groq.com/docs/model/openai/gpt-oss-120b

## Baseline and known limits

- Latest project checkpoint before this roadmap: T-461, isolated R01–R12 suite = 93/93 PASS_CANDIDATE.
- T-461 candidate had 15 nodes, was inactive, had a 12,000-character Writer context budget, and defaulted to R01. It is a synthetic/no-I/O candidate, not proof that main is wired.
- Main workflow was last confirmed as 70 nodes, inactive/unpublished. No activation, publication, live message send, or real LLM test is authorized during this roadmap.
- Known context pipeline limits from the latest candidate: Build Answer Context 17,000 characters; Planning 12,000; Writer 12,000. These are character budgets, not token budgets. The full path still has a five-pair prior-turn cap at the downstream stages.
- The source-side history, opt-out hard control, scoped Provider-acceptance rules, visibility policy, copied main Guard, and Writer-stage compaction have isolated regression evidence. Main integration and live Sheets duplicate-header semantics still need verification.
- Current actual n8n credential inventory and per-node model/credential mapping have NOT been re-read in this session because the n8n MCP server returned UNAVAILABLE/connection failed. Do not guess how many Groq credentials exist, whether they are unused, or which account/organization owns them.

## Architecture target: conditional, not ten calls on every request

Keep deterministic pre-processing and guards outside the LLM quota. Retain six existing logical roles and add specialist roles only when the request requires them. Maximum target is ten logical specialist roles, but the normal request should invoke only the smallest relevant subset.

1. Customer State / CRM Context specialist.
2. CRM Questions, intent, priority and unresolved-fact specialist.
3. Conversation History Resolver (conditional: ambiguous references such as “the previous one”).
4. Product Fit / Compatibility Evidence specialist (only for product intent).
5. Product Price / Stock Evidence Verifier (conditional when prices/stock need fresh validation or sources conflict).
6. Service Fit / Service Evidence specialist (only for service intent).
7. Service Time / Availability Evidence Verifier (conditional when requested fields need validation or sources conflict).
8. Cross-domain Evidence Composer (conditional for product + service bundles/comparisons).
9. Response Strategy specialist.
10. Response Writer specialist.

The Response Guard, opt-out control, schema validation, evidence filtering, budget manager and rate scheduler stay deterministic. Do not add LLM agents merely to spend unused keys. A specialist is justified only when it reduces end-to-end error, latency or total tokens in measured tests.

## Numbered tasks

### T-464 — Restore n8n access and inventory the live response system
Status: BLOCKED — n8n MCP connection unavailable at roadmap creation.
Scope:
- Re-read n8n user preferences before any workflow edit.
- Inspect main and every relevant response subworkflow.
- Inventory actual Agent nodes, model IDs, model node connections, API credential names/IDs, and which credentials are assigned to which nodes. Never retrieve or print secret values.
- Build a credential ledger with safe labels: credential ID/name, credential type, owner/project metadata if available, verified Groq organization identity supplied by owner, plan/model, and approved workload. Do not infer different organizations from different credential names.
Acceptance:
- 100% of LLM nodes mapped to one approved credential label and model.
- Count of unused credentials and current six-agent/physical-node topology is verified from live n8n.
- Main version, active state, and candidate version recorded.
- No workflow modification in this task.

### T-465 — Confirm compliant Groq capacity and obtain the approved capacity path
Status: NOT STARTED; depends on T-464.
Scope:
- Reconcile each intended credential with its actual organization and project.
- Do not create a cross-organization quota pool or fallback route to evade rate limits.
- Select one approved production organization/project for the CRM workload, or obtain a written Groq exception/higher-capacity agreement before any multi-organization arrangement.
- Read exact organization Limits pages for the actual model(s); capture RPM, RPD, TPM, TPD, and ITPM/OTPM if configured.
Acceptance:
- A documented provider-approved capacity plan.
- Exact per-model limits and model access recorded for the chosen production organization.
- No reliance on public generic limits when the organization Limits page differs.

### T-466 — Instrument every model call and measure the real workload
Status: NOT STARTED; depends on T-464 and T-465.
Scope:
- Record model ID, stage/node, request ID, prompt tokens, completion tokens, total tokens, latency, status code, retry count, and safe credential label.
- Capture rate-limit response headers: limit/remaining/reset for requests and tokens, plus Retry-After on 429.
- Separate planning, writing, history resolution, product, service, CRM and review usage.
Acceptance:
- Every LLM invocation in a synthetic test produces a structured usage record.
- Per-node p50/p95/p99 token and latency measurements are available.
- No API secrets or customer message contents are written into the metrics ledger.

### T-467 — Establish a true bottleneck baseline
Status: NOT STARTED; depends on T-466.
Scope:
- Run representative synthetic workloads: greeting, CRM question, product-only, service-only, product+service, complaint, ambiguous history reference, and long-history case.
- Identify the top bottlenecks by p95 latency, prompt tokens, completion tokens, 429 frequency, retries, and duplicate context transfer.
Acceptance:
- Ranked bottleneck list with measured evidence, not node-count guesses.
- Establish per-turn token budget and concurrency target from actual measurements.

### T-468 — Create one canonical response-context contract and dynamic budget allocator
Status: NOT STARTED; depends on T-467.
Scope:
- Normalize request, customer state, CRM facts, product evidence, service evidence, history pairs, provenance, unresolved questions and delivery visibility into one canonical schema.
- Keep current Writer character limit as an interim guard, but use actual model token counts as the authoritative token budget.
- Add explicit reserves for fixed prompts, schemas, model output and safety/guard instructions.
- History policy: 5 complete prior pairs by default; 10 when a reference remains unresolved; 15 only for a multi-hop reference chain and only when the full payload fits.
- Never silently truncate the current customer message, hard opt-out, critical source refs, evidence status, or visibility policy.
Acceptance:
- Same window policy enforced at Builder, Planning and Writer; no downstream accidental five-pair clipping when the chosen window is ten/fifteen.
- 5/10/15 tests pass end-to-end.
- Oversized payloads emit an explicit compaction report; if still over budget, fail closed with a safe recovery state.

### T-469 — Slim and parallelize Product Evidence safely
Status: NOT STARTED; depends on T-468.
Scope:
- Keep deterministic product retrieval separate from LLM reasoning.
- Run independent product retrieval steps in parallel only when they do not duplicate the same search.
- Return a compact top-ranked set with Product_ID, exact fit, price/unit, stock, updated_at and source_ref.
- Separate retrieval failed from no product exists and stock unknown.
Acceptance:
- Product-only and product+service test suites pass.
- No unsupported compatibility, price or inventory statement.
- Payload contains only relevant records and source IDs, not the whole product sheet.

### T-470 — Slim and parallelize Service Evidence safely
Status: NOT STARTED; depends on T-468.
Scope:
- Keep deterministic service retrieval separate from LLM reasoning.
- Run independent service retrieval in parallel only when it does not duplicate a lookup.
- Return compact service candidates with Service_ID, vehicle/product fit, price, duration, availability, prerequisites, updated_at and source_ref.
- Distinguish retrieval failure, no service match, and unknown availability.
Acceptance:
- Service-only and product+service tests pass.
- No unsupported duration, price, availability or service-status statement.
- Payload includes only relevant services and evidence provenance.

### T-471 — Implement the conditional 8–10 specialist architecture
Status: NOT STARTED; depends on T-467 through T-470.
Scope:
- Preserve the six existing logical roles.
- Add History Resolver and Cross-domain Evidence Composer first as conditional specialists.
- Add Product Price/Stock Verifier and Service Time/Availability Verifier only if baseline tests show the work is not reliably handled by deterministic source checks or existing domain specialists.
- Route by intent and missing evidence; skip irrelevant agents.
- Do not send the same full 12K context to every agent. Each specialist gets only its own domain slice and references.
Acceptance:
- 8-role design is tested first; 10-role maximum is enabled only if it improves quality or latency without exceeding the approved token budget.
- Normal greeting bypasses product/service/history agents.
- Product-only requests do not invoke service agents; service-only requests do not invoke product agents.
- Every specialist has a strict output schema, max output, timeout and error state.

### T-472 — Add a compliant rate scheduler and bounded concurrency
Status: NOT STARTED; depends on T-465 and T-466.
Scope:
- One organization-aware token/request scheduler for the approved CRM organization.
- Reserve estimated input/output tokens before dispatch, then reconcile with measured usage.
- Enforce RPM/RPD/TPM/TPD and ITPM/OTPM when configured.
- Bound parallel fan-out; prevent simultaneous agents from bursting above the organization budget.
- Projects may be used for legitimate workload isolation/observability, but cannot increase the organization's ceiling.
Acceptance:
- Controlled load test does not intentionally exceed published limits.
- Scheduler uses remaining/reset headers and prevents concurrent over-reservation.
- No cross-organization routing to aggregate quotas.

### T-473 — Make retries, timeouts and partial failures predictable
Status: NOT STARTED; depends on T-472.
Scope:
- Respect Retry-After for 429; exponential backoff with jitter for transient errors.
- Retry only appropriate transient failures; do not retry invalid credentials, invalid schemas or non-retryable 4xx.
- Use idempotency/trace IDs so retried work does not duplicate messages or side effects.
- Define graceful degradation when one domain agent fails: answer only supported portions, ask a focused follow-up, or return a safe unavailable state.
Acceptance:
- Simulated 429, timeout, 5xx, malformed JSON and missing evidence all have deterministic outcomes.
- No invented stock/price/service facts; no duplicate outbound response.

### T-474 — Integrate the Writer visibility policy and deterministic response guard
Status: NOT STARTED; depends on T-468 and T-473.
Scope:
- Carry prior assistant-response visibility into the actual Writer prompt: only assistant_response_customer_visible=true may be treated as customer-visible.
- Keep unconfirmed/not_delivered assistant text from being described as seen/read/received.
- Enforce Opt_Out before any model call and before Writer/sender.
- Keep exact source provenance and Guard checks.
Acceptance:
- Unknown delivery, failed delivery and delivered receipt produce three distinct test outcomes.
- Opt_Out blocks all Writer/sender branches.
- Guard rejects unsupported evidence and schema/status mismatches.

### T-475 — Add observability, cost and capacity dashboard
Status: NOT STARTED; depends on T-466 and T-472.
Scope:
- Aggregate safe per-stage metrics: tokens, latency, request counts, error counts, 429s, compaction counts, dropped fields and overflow counts.
- Show remaining/reset rate headers as available.
- Avoid logging API key secrets or unnecessary customer PII.
Acceptance:
- A single synthetic execution can be traced across every specialist with one correlation ID.
- Bottlenecks are visible and can be compared before/after optimization.

### T-476 — Complete end-to-end synthetic load and quality tests
Status: NOT STARTED; depends on T-468 through T-475.
Scope:
- Test 5, 10 and 15 history pairs; short and maximum-sized source records; all relevant domain combinations.
- Test concurrent synthetic requests at increasing safe concurrency (1, 2, 5, then higher only within the approved quota).
- Test long-running and partial-failure paths.
- Do not send real messages or write production Sheets/CRM/Qdrant data.
Acceptance:
- All contract, opt-out, evidence, context and guard tests pass.
- No silent truncation or context overflow.
- Rate limits are respected; no uncontrolled 429/retry storm.
- p95 latency and tokens per turn meet the target established in T-467.

### T-477 — Reviewed main integration, backup and Phase 1 completion gate
Status: NOT STARTED; depends on T-476.
Scope:
- Apply reviewed changes to main only after isolated candidate passes and live source schema is confirmed.
- Capture before/after versions and backups.
- Keep main inactive/unpublished until the owner explicitly approves production activation.
- Phase 2 remains out of scope.
Acceptance:
- Main and candidate parity tests pass.
- Product, service, CRM, history, Opt_Out, Writer visibility and Guard paths pass.
- No unresolved critical blocker, hidden budget overflow, quota-policy workaround or unsupported claim.
- Final report includes tested capacity, supported concurrency, tokens per turn, failure behaviour, and rollback procedure.

## Completion definition

Phase 1 is complete only when:
- T-464 through T-477 are all PASS or formally closed with an approved non-applicable rationale.
- Groq capacity use is compliant and exact organization limits are known.
- Every LLM node is inventoried and its credential assignment is verified.
- The dynamic history 5/10/15 policy works end-to-end under the same token/character budget.
- Domain specialists are conditionally routed and do not receive irrelevant full context.
- Over-limit requests compact predictably or fail closed.
- 429/timeouts/partial failures are handled without duplicate or unsupported replies.
- Actual main Writer and Guard enforce response-visibility and Opt_Out policies.
- Main remains inactive until explicit production approval.
