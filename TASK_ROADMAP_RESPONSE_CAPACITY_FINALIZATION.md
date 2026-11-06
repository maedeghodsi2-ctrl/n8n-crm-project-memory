# Response Capacity & Phase 1 Completion Roadmap

Created: 2026-11-04
Project: bale_crm 2 / Response System Phase 1
Main workflow: 5JoiNHqrA5YFLnYS (bale_crm 2)
Current isolated candidate: grZVbshtRVbwmz89 (T-452–T-461 response/context candidate)

## Mission

Complete Phase 1 response generation with predictable context sizing, evidence-safe domain retrieval, multi-account credential capacity management, bounded parallelism, and measurable end-to-end reliability.

This is the single task register for the remaining work. Phase 2 customer-data extraction and post-response Sheet updates remain out of scope until Phase 1 is accepted.

## Credential distribution and capacity model

The owner confirmed that the Groq credentials available to this project map to separate Groq organizations and that this multi-account setup has already been tested. The architecture will use the existing credential pool as independently measured account-capacity units.

- Map every n8n Groq credential ID to its underlying Groq account/organization, project, model access, and account-specific limits.
- When the same n8n credential ID is attached to multiple model nodes or workflows, aggregate those calls against that credential's account capacity.
- Route each model call by role, supported model, current remaining capacity, latency, reliability, and workload priority. Do not assume one credential per agent; the scheduler can route several roles through a tested credential pool.
- Capture limits and usage per account from account settings and response headers, and track RPM/RPD/TPM/TPD plus ITPM/OTPM where available.
- Use existing credentials first. Decide whether any additional account or key is needed only after measuring demand and the current pool's effective capacity.

Official technical references:
- https://console.groq.com/docs/rate-limits
- https://console.groq.com/docs/projects
- https://console.groq.com/docs/model/openai/gpt-oss-120b

## Baseline and known limits

- Latest project checkpoint before this roadmap: T-461, isolated R01–R12 suite = 93/93 PASS_CANDIDATE.
- T-461 candidate had 15 nodes, was inactive, had a 12,000-character Writer context budget, and defaulted to R01. It is a synthetic/no-I/O candidate, not proof that main is wired.
- Live read on 2026-11-05: main is 70 nodes, inactive/unpublished; 15 Groq model nodes use 13 credential IDs, all GPT-OSS-120B.
- Completed full workflow-definition scan on 2026-11-05: all 105/105 accessible workflows were inspected. Across the full estate, 41 Groq model nodes appear in 11 workflows and use 14 distinct Groq credential IDs. The other 14 of the 28 stored Groq credentials are not attached to a model node in any of the 105 workflow definitions: grok n2–grok n14 plus filter builder. Treat these as unassigned workflow credentials available for planned use; they could still be referenced outside those workflow definitions.
- Isolated smoke executions 4165–4167 tested 12 distinct Groq credential IDs on GPT-OSS-20B/120B with a tiny “reply OK” prompt. All 12 returned HTTP 403, “Access denied. Please check your network settings.”
- Execution 4169 performed a fresh unauthenticated GET to https://api.groq.com/openai/v1/models from n8n. It returned HTTP 403 from Cloudflare with the same body and cf-ray: a5598a889f5d6051-ARN. Since the endpoint rejects even a request without a key, the current blocker is the n8n-to-Groq network/edge access path, not a key-specific authentication failure. This is not a 429 rate-limit response.
- The temporary smoke-test workflow was restored to version 621c425d-4a92-46ae-a505-b1dd3ee73e88, verified inactive, 14 nodes, without the temporary HTTP node, and with its original six role credentials/models. Main and T-461 candidate versions are unchanged.
- Known context pipeline limits from the latest candidate: Build Answer Context 17,000 characters; Planning 12,000; Writer 12,000. These are character budgets, not token budgets. The full path still has a five-pair prior-turn cap at the downstream stages.
- The source-side history, opt-out hard control, scoped Provider-acceptance rules, visibility policy, copied main Guard, and Writer-stage compaction have isolated regression evidence. Main integration and live Sheets duplicate-header semantics still need verification.
- Full n8n inventory completed on 2026-11-05: 105/105 workflow definitions and 39 accessible credentials (28 Groq) were reviewed. There are 41 Groq model nodes in 11 workflows using 14 distinct credentials. Fourteen stored Groq credentials are not referenced by any model node in these workflow definitions (grok n2–n13 plus grok n14 and filter builder).

## 2026-11-06 — Full six-agent fallback execution

- Full detail and token evidence: `T086_FULL_CHAIN_GROQ_FALLBACK_TEST_2026-11-06.md`.
- Main manual execution 4209 ended successfully at Request Validator, but `Current_User_Message` was empty; it selected direct_reply/casual_message and invoked only the first classifier. This is not a complete business-request/answer-path test.
- Original T-086 run 4210 used the dedicated response-role credentials and stopped at Customer State with `organization_restricted`. Prior independent matrix execution 4204 had already shown all six dedicated role credentials returning the same provider error.
- Updated only the isolated, inactive 23-node `TEMP T-086 Answer System Integration (synthetic)` candidate to use six distinct credentials already returning OK in smoke checks. Execution 4211 completed all six roles: Customer State, CRM Questions, Product Evidence, Service Evidence, Response Strategy, Response Writer. Every model node succeeded; final Response Guard passed.
- The synthetic answer correctly covered both product inventory records (4 and 7) and only the selected service row's availability and duration (30 minutes), ignoring the unrelated 7-minute service distractor.
- Execution 4211 provider usage: 7,859 prompt + 3,885 completion = **11,744 total tokens** across the six roles; single synthetic run only, not a throughput baseline.
- Verified fallback mapping: Customer State → `Groq account`; CRM Questions → `task generator`; Product Evidence → `qrok product api`; Service Evidence → `qrok service api`; Response Strategy → `Groq CRM Dependency Check`; Response Writer → `Groq Resolution Agent`.
- Attempted to transfer these six assignments into the main `bale_crm 2` nodes, but the update was blocked before application. Main remains unchanged at 70 nodes, inactive, version `65ad1952-07cc-4bc5-8c46-d093f8be3237`; the six main role nodes still hold the original dedicated credential assignments. The successful mapping currently exists only on the inactive synthetic T-086 candidate.
- T-086 remains inactive, 23 nodes, candidate version `5a6e0da8-588e-4ad5-a4a1-bc39c9312817`. No live Sheets/CRM/Qdrant writes, sender calls, or real customer messages occurred.

## Architecture target: dynamically sized, conditionally routed specialist system

There is no fixed count of ten. Start by measuring the six known logical roles and the actual physical LLM nodes. The final architecture may consolidate to fewer roles or expand beyond ten if evidence shows a real need and the approved capacity supports it. The target is the smallest architecture that meets quality, latency, and reliability requirements—not a target number of agents.

Potential responsibilities to keep separate only when useful:
1. Customer State / CRM Context.
2. CRM Questions, intent, priority and unresolved-fact detection.
3. Conversation History Resolver (only for ambiguous or multi-hop references).
4. Product Fit / Compatibility Evidence (product intent only).
5. Product Price / Stock Verifier (only when fresh validation or a source conflict requires it).
6. Service Fit / Service Evidence (service intent only).
7. Service Time / Availability Verifier (only when required fields need validation or sources conflict).
8. Cross-domain Evidence Composer (only for product + service bundles/comparisons).
9. Response Strategy.
10. Response Writer.
11+. Additional roles only where full-workflow profiling proves a distinct independent responsibility cannot be handled more safely/cheaply by deterministic code or an existing specialist.

These are candidate responsibilities, not a mandatory roster. Multiple responsibilities can be combined; a responsibility can be split when independent execution measurably helps. Each request invokes only the smallest relevant subset. Greetings bypass domain specialists. Product-only requests skip service specialists; service-only requests skip product specialists. Do not send the same large context to every role: pass a compact domain-specific slice and source references.

The inventory covers the main workflow, all called subworkflows, and adjacent project workflows that consume the same AI capacity (including Knowledge Builder / indexing / ingestion only where an LLM is actually called). Analyze cross-workflow concurrency and shared quota. Phase 1 response completion remains first priority; no Phase 2 extractor/persistence work. The Response Guard, opt-out, schema validation, evidence filtering, token accounting and rate scheduler remain deterministic wherever possible.

## Numbered tasks

### T-464 — Restore n8n access and inventory every relevant workflow/model call
Status: PASS for workflow-definition/model-node/credential inventory — all 105 accessible workflow definitions, 41 Groq model nodes across 11 workflows, 28 Groq credentials, 14 whole-estate referenced credential IDs, and 14 unassigned-in-estate credentials are mapped. Exact account metadata, limits, usage and overlapping execution load continue under T-465–T-467.
Scope:
- Re-read n8n user preferences before any workflow edit.
- Inspect the main workflow, every called subworkflow, and adjacent project workflows that consume Groq/model capacity; include Product Indexer, Knowledge Builder and ingestion paths only where they actually contain model calls. Full scan of all 105 currently accessible workflow definitions is complete; re-scan only when workflows are created/changed.
- Inventory every Agent/LLM node, model ID, model-node connection, API credential safe label/ID, assigned node(s), and cross-workflow concurrency. Never retrieve or print secret values.
- Inventory all currently idle credentials the owner already has, and any subsequently provisioned credentials. Verify organization and project identity from authoritative metadata; do not infer independent organizations from credential names or different API keys.
- Build a safe credential ledger: credential ID/name, type, account/organization/project, model access, limits, assigned workflow/nodes, workload role, and measured utilization. Record unknowns as unknown.
Acceptance:
- 100% of model calls in all 105 currently accessible workflow definitions mapped to a model and safe credential label (41 Groq model nodes across 11 workflows; 14 unique Groq credential IDs).
- All 28 stored Groq credentials classified as referenced by a model node (14) or unassigned in the workflow definitions (14); account/organization metadata and exact limits remain open under T-465.
- Per-workflow and shared-provider dependency map recorded, including any overlapping execution schedules.
- Main version/state and candidate version recorded.
- No production workflow was modified. The isolated TEMP smoke workflow was temporarily adjusted for independent branch testing, then restored and verified inactive with its original six credentials/models.

### T-465 — Confirm per-account capacity and account for idle/new credentials
Status: IN PROGRESS — authenticated n8n inference now reaches Groq. A 28-credential smoke matrix returned 8 OK and 20 HTTP 400 organization_restricted. More importantly, the six-role T-086 synthetic answer chain completed with six distinct already-working credentials (Execution 4211; all six model nodes succeeded; Guard passed). Exact account identities, Limits-page values, and applying the proven fallback mapping to main remain open.
Scope:
- Reconcile each credential with its designated Groq account/organization and project; distinguish separate credentials from repeated node assignments of the same credential.
- Historical diagnostic: execution 4169 returned Cloudflare 403 from n8n before the user's network correction. After the correction, authenticated inference executions 4204–4206 returned provider-level responses: successful OK for 8 credentials and organization_restricted for 20. Current evidence confirms the n8n request path reaches Groq; do not treat the old shared-egress diagnosis as the current blocker unless a new network error appears.
- For each credential, reconcile the Groq organization/account and project with authoritative account metadata; inspect organization status, model access and account Limits page. The 20 restricted credentials returned HTTP 400 code organization_restricted, not HTTP 429 rate limiting. Record unknown account mappings as unknown rather than inferring them from credential names.
- Read each account's available Limits page for every required model; capture RPM, RPD, TPM, TPD, and ITPM/OTPM where configured.
- Compare the available accounts by model support, capacity, latency, reliability, and utilization; assign roles to the best-fitting account pool.
- Do not ask the owner to create more keys until measured demand and the existing pool's effective capacity show what is needed.
Acceptance:
- Every existing and newly provisioned credential is classified by organization/project and intended workload without exposing its secret.
- Written account-by-account capacity and routing plan for the entire relevant workflow estate, with the common 403 access issue diagnosed or isolated.
- Exact per-model limits and model access recorded for every account used by the system.
- No reliance on generic public limits where the account Limits page differs.

### T-466 — Instrument every model call across the workflow estate
Status: NOT STARTED; depends on T-464 and T-465.
Scope:
- Record workflow/subworkflow, stage/node, model ID, request/correlation ID, prompt tokens, completion tokens, total tokens, latency, status code, retry count, and safe credential/project label.
- Capture rate-limit response headers: request/token limit, remaining/reset, and Retry-After on 429.
- Separate response generation, CRM reasoning, history, product, service, Knowledge Builder, indexing/ingestion and any other model-backed stages.
- Track simultaneous workflow executions and shared credential/project/organization use.
Acceptance:
- Every LLM invocation in synthetic tests produces a structured usage record.
- Per-node and per-workflow p50/p95/p99 token and latency measurements are available.
- No API secrets or unnecessary customer message contents are written into the metrics ledger.

### T-467 — Establish the full-workflow bottleneck baseline
Status: NOT STARTED; depends on T-466.
Scope:
- Profile representative end-to-end workflow combinations, not only one response turn: greeting, CRM question, product-only, service-only, product+service, complaint, ambiguous history, long-history, scheduled/batch ingestion, Knowledge Builder and indexer runs when model-backed.
- Measure each workflow alone and under realistic overlap with other workflow executions.
- Rank bottlenecks by p95/p99 latency, prompt/completion tokens, total tokens per business operation, 429 frequency, retries, repeated context transfer and failure propagation.
- Identify whether the real bottleneck is tokens, request rate, daily limits, output rate, concurrency, model latency, payload size, n8n execution overhead, or serial dependencies.
Acceptance:
- Ranked full-workflow bottleneck list backed by measurements.
- Per-operation token budget and safe concurrency target derived from actual usage and account limits.
- No agent count or key count chosen by intuition alone.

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

### T-471 — Select and implement the evidence-based specialist topology
Status: NOT STARTED; depends on T-467 through T-470.
Scope:
- Decide which responsibilities should be consolidated, retained separately, or newly split based on T-467 measurements and failure analysis.
- Start with the current six logical roles as a baseline, not as an immutable count. Test fewer-role consolidation as well as additional conditional specialists.
- Consider History Resolver, Cross-domain Evidence Composer, Product Price/Stock Verifier and Service Time/Availability Verifier only where they reduce measurable errors or bottlenecks.
- There is no hard cap of ten. Any role beyond ten requires the same measured justification, approved capacity and reliability tests as any other role.
- Route by intent, missing evidence and cross-workflow demand; skip irrelevant model calls.
- Each specialist gets only a compact domain slice, schema, max output and source references.
Acceptance:
- The selected topology is the smallest tested arrangement that meets defined quality/latency/reliability targets; it may be fewer than, equal to, or greater than ten roles.
- Normal greeting bypasses product/service/history agents.
- Product-only requests do not invoke service agents; service-only requests do not invoke product agents.
- Every model call has an explicit reason, input/output cap, timeout and failure state.
- Adding a role must improve measured quality, resilience or latency enough to justify its token and scheduling cost.

### T-472 — Add a multi-account cross-workflow scheduler and bounded concurrency
Status: NOT STARTED; depends on T-465 and T-466.
Scope:
- Build a credential-aware scheduler across the separate Groq accounts configured for the CRM system, accounting for every workflow and subworkflow.
- Route calls by model capability, account availability, workload priority, latency, and reliability; do not assume one API key per agent.
- Reserve estimated input/output tokens and request slots for the selected credential before dispatch, then reconcile with measured usage and headers.
- Enforce RPM/RPD/TPM/TPD and ITPM/OTPM where configured for each account and project.
- Bound parallel fan-out and cross-workflow concurrency to prevent simultaneous bursts against the same credential/account.
- If an account is temporarily limited or unavailable, queue work or select another configured account that supports the same model and role.
Acceptance:
- Controlled load tests respect all applicable project and organization limits.
- Scheduler reconciles remaining/reset headers and prevents concurrent over-reservation.
- All workflow types use the same policy and priority rules.
- Requests are distributed across the configured credential pool according to measured capacity and task compatibility.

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
- No unresolved critical blocker, hidden budget overflow, unbounded model dispatch or unsupported claim.
- Final report includes tested capacity, supported concurrency, tokens per turn, failure behaviour, and rollback procedure.

## 2026-11-05 — post-network-fix Groq credential smoke results

- Dedicated report: `GROQ_CREDENTIAL_SMOKE_TEST_2026-11-05.md`.
- Executions 4204–4206 tested all 28 distinct accessible Groq credentials with a tiny synthetic “Reply exactly OK and nothing else” request on GPT-OSS-120B. Result: **8/28 PASS** with exact `OK`; **20/28** returned HTTP 400 `organization_restricted`; no network 403 and no 429 appeared in these runs.
- Seven successful credentials already appear in main workflow nodes: `Groq account`, `task generator`, `qrok product api`, `qrok crm api`, `qrok service api`, `Groq CRM Dependency Check`, and `Groq Resolution Agent`. The eighth, `filter builder`, is not assigned to a model node in `bale_crm 2`.
- The six dedicated answer-role credentials (`Customer State`, `Groq - CRM Questions`, `Groq - Product Evidence`, `Groq - Service Evidence`, `Groq - Response Strategy`, `Groq - Response Writer`) all returned `organization_restricted`. Customer State and Service Evidence were additionally retested with the exact GPT-OSS-120B model configured in main (execution 4208); both remained restricted.
- The other 14 non-main credentials `grok n1`–`grok n14` also returned `organization_restricted`; `filter builder` returned `OK`.
- Temporary smoke workflow restored to original 14-node baseline and verified inactive; final restored version `ffa3d0b8-d6d5-4d4e-acbe-3a5ae93f70e2`. Main `bale_crm 2` remains unchanged at 70 nodes, inactive, version `65ad1952-07cc-4bc5-8c46-d093f8be3237`. No customer data, production workflow, sender, Sheet, CRM or Qdrant was touched.
- T-465 next: reconcile account identity and Limits-page evidence for all credentials; resolve the 20 organization-restricted credentials before assigning them. T-466/T-467 remain instrumentation and full-estate load profiling.

## 2026-11-06 — Conversation coordinator and scale test program (T-478–T-499)

Design and fixed endpoint:
- Architecture: `CONVERSATION_COORDINATOR_SCALING_DESIGN_2026-11-06.md`.
- Full test register with acceptance criteria and explicit finish line at T-499: `CONVERSATION_COORDINATOR_TEST_PLAN_T478_T499_2026-11-06.md`.
- T-499 is the planned final test. Do not add more test numbers unless a failed test requires a narrowly scoped regression.

Current architecture decision:
- Do not duplicate the full parent workflow as the initial scaling strategy.
- Use one inbound gateway + durable per-message inbox/idempotency + conversation coordinator + per-conversation atomic lease/fencing token + multiple independent worker executions.
- Different conversations may run concurrently; messages belonging to one conversation must be ordered and serialized into bounded batches.
- Reuse shared Product Lookup, Service Lookup, CRM Lookup, Product Indexer and Qdrant read services for same-business worker copies. Do not copy the Indexer/lookup services to scale same-business worker capacity.
- A separate clone per worker is only a fallback after T-496 proves it beats shared worker executions and every clone shares the same inbox/lease store.
- Multi-business use of shared Qdrant collections is not yet safe: current Product Indexer payload/search path has no Business_ID filter and point IDs are raw Product_ID/Service_ID. Tenant isolation must be implemented and tested before another business shares those collections.
- Google Sheets is a shared read source, not an inbox/lock service. Business_Config_Master is read without a row filter at the Google Sheets node and later filtered in Code; Customer_State is read per customer; CRM_Final is read only through CRM Lookup. Cache business config by Business_ID/version and avoid repeated reads per message batch.
- Main remains inactive/unpublished. No main activation, live messages, sender call, Sheet write, CRM write or Qdrant upsert occurred in the new probes. Phase 2 remains out of scope.

Verified tests and observations:
- Execution 4252 (one manual parent run): Product Lookup, Service Lookup and CRM Lookup all succeeded; timestamps show these child calls ran sequentially within the one parent execution, not in parallel.
- Product query for Castrol 5W30 / Peugeot 206 returned two Castrol rows with grades 5W40 and 10W40. This is a precision failure; do not claim an exact 5W30 match. Track under T-492 and fix before scale acceptance.
- Service query returned Service_ID 2001, 5W30 oil change, availability موجود, duration 30 minutes and price 250,000.
- CRM query against a deliberately synthetic non-existent ID returned zero rows, as expected.
- Executions 4258, 4264 and 4270 were separate manual executions with unique synthetic IDs. Their intervals overlap and all three succeeded. Child Product/Service/CRM executions also overlap across the three parents and all succeeded.
- This proves preliminary overlap of independent manual executions at three conversations only. It does not prove production-trigger concurrency capacity; n8n production concurrency differs from manual and sub-workflow execution behavior.
- Initial read latency was variable; CRM lookup took 7.885s in execution 4252 and ~2.7–3.0s in later overlapping runs. These samples are not a statistically valid latency baseline.
- The temporary 7-node harness `OusnOnsv7jSUN4Oq` is a manual-only, inactive synthetic read test; it is not a production coordinator.

Test statuses:
- T-478 BLOCKED/UNKNOWN — actual n8n hosting plan/runtime mode, version, DB/Redis, worker count and production concurrency cap are not exposed by current MCP reads. Must discover before choosing queue/worker topology.
- T-479 PASS for design contract — canonical conversation key and event idempotency key are specified. Implementation pending.
- T-480–T-487 OPEN — durable inbox, atomic lease/fencing, debounce, same-conversation sequencing, idempotency/replay, late-message handling, recovery and same-conversation contention.
- T-488 PARTIAL PASS — three overlapping manual executions; Production webhook/trigger concurrency still not tested.
- T-489 PARTIAL PASS — shared Product/Service/CRM lookup calls succeed and overlap across different parent executions; same-parent branches are sequential.
- T-490 PARTIAL — Sheet reads work for the synthetic test; quota, sustained concurrency and config cache not measured.
- T-491 OPEN — Qdrant concurrent search/upsert ordering and tenant isolation remain to test.
- T-492 FAIL — exact 5W30 query returned 5W40 and 10W40; correct Product specification filtering/ranking before load testing.
- T-493 PARTIAL — 15 main model nodes use eight verified Groq credentials; dynamic pool routing not implemented.
- T-494–T-499 OPEN — model telemetry, backpressure/retries, worker-vs-clone comparison, load ramp, soak/restart/recovery and final end-to-end release gate.
- The fixed T-478–T-499 test plan contains detailed checks and exact acceptance criteria; it is the authoritative checklist. Do not mark a test PASS based on a manual probe when its acceptance calls for Production mode or load evidence.

## Completion definition

Phase 1 is complete only when:
- T-464 through T-499 are all PASS or formally closed with an approved non-applicable rationale.
- The effective capacity and exact model limits of every configured Groq account/project are known across the relevant workflow estate.
- The n8n-to-Groq egress path is reachable; every required credential has a successful minimal model-list or inference verification, or a documented account-specific permission diagnosis.
- Every model call is inventoried and its model/credential/project assignment is verified.
- The agent count is measurement-driven rather than fixed at ten; it may be lower or higher if tests and approved capacity justify it.
- Idle/new credentials are mapped to their separate accounts and tested before assignment; repeated use of one credential ID is counted against that same account.
- The dynamic history 5/10/15 policy works end-to-end under the same token/character budget.
- Domain specialists are conditionally routed and do not receive irrelevant full context.
- Over-limit requests compact predictably or fail closed.
- 429/timeouts/partial failures are handled without duplicate or unsupported replies.
- Actual main Writer and Guard enforce response-visibility and Opt_Out policies.
- T-499 is the final test gate. Main remains inactive until explicit production approval.


## 2026-11-06 — repeated conversation concurrency / CRM read probe

- Detailed ledger: `CONVERSATION_CONCURRENCY_PROBE_2026-11-06.md`; authoritative numbered tests remain T-478 through T-499, final test T-499.
- Additional three-parent overlap run 4276/4281/4287: Product 3/3 and Service 3/3 succeeded; CRM 1/3 succeeded and 2/3 failed with DNS errors in Google Sheets Load CRM Records. CRM child executions overlapped.
- Sequential control 4294 succeeded across Product/Service/CRM; CRM 3.376s.
- Additional two-parent overlap 4300/4305: both parents succeeded; CRM child executions overlapped and succeeded but took ~10.1s and ~17.7s. Product/Service also succeeded with variable latency.
- No HTTP 429/503 observed. The DNS errors are not proof of a Sheets quota limit; isolate DNS/network and API quota separately.
- T-488 remains PARTIAL PASS (manual only; production-trigger mode unknown). T-489 remains PARTIAL PASS (shared services work; serial branch order within one execution). T-490 remains PARTIAL / INVESTIGATE (CRM read intermittent DNS failures and highly variable latency; Business_Config_Master and Customer_State concurrency not tested). T-492 remains FAIL (exact 5W30 match not retrieved).
- Do not duplicate shared Product Lookup, Service Lookup or Product Indexer based on these tests. Resolve CRM read stability and the runtime/queue topology before scaling further.

