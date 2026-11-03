# Phase 1 — Response Context, Durable Customer Memory and Model Capacity Architecture

**Date:** 2026-11-03  
**Scope:** Phase 1 response system only. Architecture and read-only verification; no production workflow edits, no Google Sheets changes, no live customer data, no provider messages, and no activation/publication.

## 1. Design decision

The response system must preserve long-term customer continuity without replaying the entire conversation history on every inbound message.

Use three distinct information layers:

1. **Recent conversation window:** normally 5 complete customer/assistant pairs; expand to 10 when the current request needs more continuity and the context budget permits; 15 is an exceptional tested upper bound, not the default.
2. **Durable customer memory:** compact, typed, sourced, versioned facts/preferences/needs, customer state, active cases, relevant purchase/service aggregates, unresolved questions, and conversation/memory summaries. This information survives the short recent-turn window.
3. **On-demand historical retrieval:** full history remains in CRM. Retrieve older interactions/events only when the current request makes them relevant; do not send raw full purchase, service, message, or CRM logs to every Agent.

Phase 2 analytical outputs are not executed in this task. Reserve an optional, provenance-bearing interface for future insights so Phase 2 can enrich the same customer context without requiring a redesign of Phase 1.

The current message and authoritative business/product/service evidence remain primary. Customer memory may personalize the answer but must never override source facts or promote inferences into confirmed facts.

## 2. Read-only main workflow snapshot

Workflow: `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`.

- Read-back on 2026-11-03: 70 nodes, version `65ad1952-07cc-4bc5-8c46-d093f8be3237`, inactive, `activeVersionId=null`.
- No main workflow execution or mutation was performed in this review.
- Six core response roles already exist:
  - Customer State & Style Analyst
  - CRM Question Prioritizer
  - Product Evidence Analyst
  - Service Evidence Analyst
  - Response Strategy Agent
  - Response Writer Agent
- Product and service evidence Agents are conditional. Customer-state and CRM-question analyses run in parallel; strategy and writer follow merged results.
- The main workflow contains 14 Agent nodes and 15 Groq Chat Model subnodes. It is not accurate to assume all 14 Agents run on every inbound message; the actual path depends on request classification, retrieval and conditional branches.
- Each of the six core Agents currently has a separate credential/model node in the main workflow, but those credentials are also assigned in the older synthetic T-086 integration workflow and the temporary credential smoke-test workflow. They are therefore not eligible as “unused elsewhere” credentials for new Agents.
- There are also duplicate assignments among older upstream nodes (for example, the old CRM query credential is attached to two model nodes, and the old Groq account credential is reused). New nodes should not perpetuate that pattern.

## 3. Existing durable-memory and context work

The main context path already reads structured customer state including profile, facts, preferences, needs, pain points, complaints, current state, purchase history, service history, active cases, recent turns, conversation summary, memory summary, customer insights, open questions, priority/buying signals, risk flags and automation state.

The current main `Build Answer Context` has deterministic character-based hard limits (17,000 chars for answer context, 12,000 for planning context and 12,000 for writer context), bounded fields and omission telemetry. The source still caps five turns at two points; the isolated T-447 candidate proves a validated 5/10/15 policy and metadata-preserving pair projection but is not yet integrated into main. Several Agent templates further reduce recent history by role (two turns for Customer State, three for CRM Question Prioritizer). Role-specific projections are a good architectural direction; do not pass all customer fields to every Agent.

**Important distinction:** these character caps are not provider token counts. They must be calibrated against actual prompt/completion usage, not treated as a reliable tokenizer.

The existing tests provide useful but incomplete evidence:

- T-444 / workflow `q1wzF45Iqcs76wOU`: rebased the context node to the exact current main `Build Answer Context` source (21,019 chars). Because the main node processes one inbound item per execution, the five fixture cases were run separately: executions **3888–3892**, with D2/D4/D5/D6 passing (**18/18 assertions**), and F4 rerun as **3893** after correcting the test assertion to accept either absent unrequested branches or empty arrays (**4/4 assertions**). Aggregate current-source regression: **5 cases / 22/22 assertions PASS**. Synthetic/no-I/O only; the fixture runner is left on index 0 and cases 0–4 are run one per execution.
- T-440 / workflow `9YtBr6w3u1TcNTCP`, execution 3520: 3/3 assertions passed for selecting five latest pairs and preserving both speakers/order. Its copied source remains stale; T-444 now supplies the current-source regression evidence for latest-five selection.
- T-426 / workflow `cMPJFL6dRGWSrtmq`: updated success gating from recipient delivery acknowledgment to a complete trusted provider-acceptance record (provider message ID, accepted timestamp and source reference). Recipient delivery/read stay independent and default unknown. Failed provider acceptance does not commit/roll forward. Final execution **3895: 9 cases / 51/51 assertions PASS**. Still a synthetic in-memory contract, not live persistence.
- T-446 / workflow `PYtUi2PulK0rvb0P`, execution **3896**: **18 cases / 65 assertions PASS_CANDIDATE**. It validates provider-accepted pair requirements (business/customer scope, Turn_ID, inbound ID, both message texts, provider_message_id, accepted timestamp and trusted acceptance source ref); failed/unknown/ambiguous sends and legacy unscoped text-only items are excluded; delivery/read remain independent; exact retries deduplicate; conflicting duplicates are rejected; 5/10/15 windows are policy-gated; long pairs consume more budget and retain original lengths, truncation flags and CRM/provider source references; relevant clipped pairs request full-text retrieval; oversized current inbound fails closed without shortening. Manual-only, 3 nodes, no credentials/external I/O, inactive.

These harnesses are synthetic in-memory tests. T-444 now tests the exact current main context code, but neither T-444 nor T-426 proves live Sheet mapping, physical persistence or main-workflow integration.

## 4. Recent-turn eligibility is a hard gate

Do not treat every legacy row in `Recent_Turns` as a valid assistant/customer pair.

The current main Context Builder slices and formats recent items, but read-only inspection did not establish a strict check for all of:
- scoped Business_ID / Customer_ID / Turn_ID;
- inbound message identity;
- both customer and assistant texts linked to the same turn;
- successful provider send acceptance;
- provider message ID, accepted timestamp and trusted acceptance source reference;
- retry/replay idempotency.

The Google Sheets audit already found legacy Recent_Turns entries without inbound-message IDs or provider-acceptance proof, and no trustworthy fixed-slot pair alignment. Exclude these from the canonical recent window until validated/migrated through an explicit adapter; do not silently treat historical text-only items as accepted pairs.

The newer Essential State Extractor v0.5/v0.7 contract defines a turn as eligible after successful provider acceptance (provider result + provider_message_id + send_accepted_at + trusted source reference). Recipient delivery and read are separate enrichment states and must not gate whether a provider-accepted conversation pair can enter context. Failed/unknown sends are excluded; ambiguous send timeouts are not blindly retried.

## 5. Durable memory and future analytical interface

The long-term state should preserve, where relevant:
- confirmed and customer-reported facts with explicit certainty/source distinction;
- preferences with status, timestamp, source turn and supersession history;
- recurring needs and current constraints;
- customer vehicle/product/service ownership or history only when supported by a trusted source or clearly labeled as customer-reported;
- purchase/service aggregates and last relevant events, with record references;
- active support/complaint/order cases, state and event lineage;
- open questions and their answered/deferred/suppressed lifecycle;
- conversation summary (current thread) separate from durable memory summary;
- optional customer insights/analysis with provenance, confidence, generated_at and model/version metadata.

Do not store an inferred attribute as a confirmed fact. A newer explicit preference can supersede an older one without deleting its provenance. Current explicit intent must override stale conversation summaries. A live request should use memory only when relevant; absence of an optional insight is not a reason to block an answer.

Phase 2 should later populate an optional analytics section under a versioned contract. Phase 1 may ignore missing analytics and should consume only insight fields relevant to the current request. Do not perform Phase 2 extraction or design the sheet schema around speculative future fields in this phase.

## 6. Current-source Context Builder candidate — T-447 (2026-11-03)

Synthetic workflow: `b9texs6ol4FFbeMb`, 4 nodes, manual-only, inactive, no credentials/external I/O. It contains the exact current main `Build Answer Context` source (21,019 chars) with a candidate patch at both previous five-turn caps:
- The input projection selects 5 by default, 10 only when `window_policy.reason=reference_unresolved`, and 15 only when `window_policy.reason=multi_hop_reference_chain`; all other expansion requests fall back to five with an explicit warning.
- The recursive `applyContextBudget` stage uses that same validated `windowLimit`, so it does not silently trim 10/15 back to five.
- Prior-turn excerpts and source references are retained without reapplying the main 160/120 character clipping. Original lengths, customer/assistant truncation flags, full-text retrieval indicator, trusted source refs and provider-acceptance metadata are passed into the context output.
- Missing `window_policy` is normalized to an empty object; the initial W04 execution 3906 exposed this runtime edge and W04 passed after fix in execution 3907.

Results:
- W01 window 10: execution 3903, 3/3 PASS_CANDIDATE.
- W02 window 15: execution 3904, 3/3 PASS_CANDIDATE.
- W03 unauthorized request falls back to 5: execution 3905, 2/2 PASS_CANDIDATE.
- W04 default remains 5 when policy absent: execution 3907, 2/2 PASS_CANDIDATE.
- W05 long prior messages preserve original lengths (950/720 chars), both truncation flags, trusted message/provider refs, full-text lookup flag, and no second silent clip: execution 3908, 6/6 PASS_CANDIDATE.
- Aggregate: **5 scenarios / 16/16 assertions PASS_CANDIDATE**.

This remains an isolated candidate. Main `bale_crm 2` was not changed or executed. T-447 does not replace T-446's pair-qualification responsibility; pair scope/acceptance must be validated before context mapping.

## 7. Durable customer memory projection — T-449 (2026-11-03)

Synthetic workflow `tHoQtL67MeOy5YMK`, 4 nodes, manual-only, inactive, no credentials/external I/O. It runs the T-447 current-source `Build Answer Context` candidate with multi-year-like customer memory fixture data:
- Customer-reported vehicle fact with original source turn/ref and certainty preserved.
- Three-service repeat pattern with service aggregate provenance.
- Four explicit customer preferences (direct tone, short length, price-first criterion, practical comparison style).
- Purchase aggregate and last order record reference; service aggregate and last service reference.
- One active support/order case.
- 15 accepted synthetic conversation pairs, with window sizes 5/10/15.
- Current explicit vehicle-change statement remains distinct from old customer-reported vehicle fact.
- Optional Phase 2 customer insight can be absent without blocking Phase 1 context construction.

Results: M01 execution 3923 (5-pair default) 6/6; M02 3987 (10 pairs) 6/6; M03 3926 (15 pairs) 6/6; M04 3927 (current statement versus old fact/provenance) 4/4; M05 3928 (missing optional Phase 2 insight) 3/3. Aggregate **5 scenarios / 25/25 assertions PASS_CANDIDATE**. An earlier execution 3925 also passed M02 6/6.

**Scope limitation:** these tests prove that supplied durable memory survives the current-source Context Builder projection and window clipping. They do not prove Sheets persistence, extractor correctness, conflict resolution across persisted updates, or that the downstream Strategy/Writer preserve expanded windows.

## 8. Downstream five-item cap found — T-450 gate (2026-11-03)

Read-only inspection of current main version `65ad1952-07cc-4bc5-8c46-d093f8be3237` found a further truncation after T-447:
- `Build Response Planning Context` recursively compacts `recent_turns.items` to a maximum of 5.
- `Build Response Writer Context` independently applies another maximum of 5.
Thus T-447's 10/15 pair window does not yet pass through the entire response path. The planning context otherwise carries customer facts, preferences, profile/current state, needs, purchase/service history, recent turns, metadata, open questions, active cases, summaries, business response preferences and Agent analyses. The writer context forwards selected customer facts/preferences/profile/current_state/needs, purchase/service history, recent turns, customer summary, active cases, customer analysis, evidence and strategy.

Do not patch main until an isolated T-450 harness proves both downstream context builders use the same validated policy (5 default; 10 for reference_unresolved; 15 for multi_hop_reference_chain; otherwise fallback 5) and preserve long-turn original lengths, truncation flags, full-text refs and provider acceptance metadata. Context budget omission telemetry must still reflect any dropped turn/field accurately. T-450 has not yet been created because n8n MCP access became unavailable during this review; no downstream code was modified.

## 6. Context Builder and model routing policy

Build one canonical customer context once, then produce small role-specific projections:
- Customer State: only state/style signals needed to classify customer and conversation stage, with minimal recent context.
- CRM Questions: current request, unresolved questions, relevant known facts, and recent pairs only where they clarify answers.
- Product/Service Evidence: current request + relevant source records; no unrelated customer history unless compatibility/preferences materially affect selection.
- Strategy: concise analyses, evidence coverage/status, key customer constraints and response preferences.
- Writer: approved strategy, selected evidence, approved question, response style and only the minimum customer facts needed to formulate the reply.

Use a dynamic recent window: 5 by default, 10 when tests show improved reference resolution, and 15 only as a bounded exceptional maximum. Keep current inbound message intact; never silently truncate the current request. If it cannot fit, chunk or mark for review.

Retrieve older records from CRM selectively by current request/fact key/time/entity. Do not pass full purchase/service histories or raw CRM logs into all six Agent prompts.

### Long-message and pair-budget policy

The current main projection clips older recent-turn text to 160 characters for the customer message and 120 for the assistant response. T-444 D6 verifies those limits, but the emitted pair does not currently carry an explicit per-side truncation flag or original length. This is a context-loss risk when an older long message contains a detail not captured in durable memory.

Before main integration, replace silent clipping with a token-aware policy:
- Preserve the untouched source transcript in CRM and carry a stable turn/message reference into the context projection.
- For every bounded excerpt, include original length/token estimate and an explicit `customer_message_truncated` / `assistant_response_truncated` indicator.
- Long/high-relevance turns consume more of the context budget; count them by estimated tokens rather than treating every turn as one equal-sized slot.
- When a clipped turn is relevant to the current request, retrieve the full source message by its trusted turn/message ID or create a bounded summary that retains provenance. Do not create a second Agent call per message.
- Drop older low-relevance turns before clipping the current relevant turn; never silently truncate the current inbound request.
- Keep the usual five-pair window as default; expand to 10 or exceptionally 15 only where references cannot be resolved from the five-pair context/summary and the token budget permits.

This is a design/test requirement, not an implemented change to `bale_crm 2`.


## 7. Groq credentials and quota policy

The n8n credential inventory contained 28 Groq credentials. The complete 93-workflow inventory scan is now readable after the user enabled MCP access to the six previously unavailable workflows. T-446 was subsequently added as a 94th workflow and contains no credentials.

- `grok n1` is assigned in Phase 2 workflow `z1ucdEDelWvLXR70`; it is not free.
- `grok n2` through `grok n14` were not found in any of the 93 original workflow definitions. They are globally unused within n8n workflow definitions and remain unassigned after diagnostics; API validity and Groq org/project mapping are still unknown.
- Six dedicated core credentials are already used in main, T-086 and the smoke-test workflow. `Groq account` is reused in several workflows including active `aliagha` and Phase 3/4/test workflows; it is not free.
- The six newly available definitions were legacy `bale_crm` (out of scope for changes), `aliagha`, `My workflow 2`, `My workflow`, `crm atoumation`, and `sheet update`.

**Quota correction:** Do not model rate limits per API key. Groq's rate-limit docs describe organization-level limits; the Projects docs also describe configurable per-project model caps, but those project caps cannot exceed the organization ceiling. ITPM/OTPM, when configured, are organization-level only. The correct admission model is (1) project/model-specific TPM/RPM caps where configured, (2) a shared organization-level ceiling across all projects/keys in that organization, and (3) organization-level ITPM/OTPM if enabled. Multiple API keys in one project do not create extra project quota, and multiple projects do not bypass the organization ceiling. Map each n8n credential to the real Groq Organization_ID and Project_ID before assigning capacity.

The user's reported 8,000 TPM is consistent with a Free-plan GPT-OSS base row in Groq's published rate-limit table, but it is only an observed/verified limit for the credential/account that returned the 429. Prior run evidence: 6,627 tokens already used + 1,603 requested = 8,230, rejected with 429. Do not apply that value to all accounts without evidence.

A previous in-memory candidate v1.2/v1.3 admission helper used one global 6K target under an 8K ceiling. It is test logic only and must not be integrated as-is. Refactor to separate organization buckets, optionally a project sub-limit under the org ceiling; reserve input + max output, account for in-flight calls, reconcile actual prompt/completion/cached usage, persist atomic reservations across workers, and honor `retry-after` / `x-ratelimit-*` headers.

Official references:
- Groq rate limits and headers: https://console.groq.com/docs/rate-limits
- Groq projects and project limits (project caps cannot exceed organization ceilings): https://console.groq.com/docs/projects
- GPT-OSS-20B model capabilities/limits: https://console.groq.com/docs/model/openai/gpt-oss-20b
- GPT-OSS-120B model capabilities/limits: https://console.groq.com/docs/model/openai/gpt-oss-120b
- Groq strict structured outputs support for both GPT-OSS variants: https://console.groq.com/docs/structured-outputs

## 8. Model selection and scaling — test before committing

All 15 main model nodes currently use `openai/gpt-oss-120b`. Do not automatically assume every role needs 120B.

Benchmark 20B vs 120B using matched synthetic inputs and the same schemas:
- Candidate lower-cost/faster roles to test first: simple customer-state classification, CRM question prioritization, product/service evidence extraction.
- Candidate roles to keep on 120B unless proven otherwise: complex strategy, ambiguous reference resolution and Persian response writing.
- This is a hypothesis only. Promote 20B only if it meets the exact role's factuality, completeness, Persian language, source-provenance and JSON-schema assertions at materially better latency/capacity.
- Both GPT-OSS variants document 131,072 context and 65,536 max output. Groq's model pages advertise about 1,000 tokens/sec for 20B and 500 tokens/sec for 120B. Actual end-to-end latency in this workflow must be measured; model token speed is not the whole path.
- Prefer GPT-OSS if it meets requirements. Avoid adding Qwen absent a demonstrated capability gap and owner approval.

First compress redundant static prompt text and set realistic per-Agent completion caps. Keep reusable static instructions/schema at the front and variable customer data last for prompt-cache eligibility; treat cache hits as a benefit, not a guarantee.

## 9. Canonical customer-state field shape and T-451 correction gate — 2026-11-03

Read-only comparison against the user's Library fixture `CRM_Customer_Context_Test_Fixture.xlsx` found the reference input contract:
- `Purchase_History` is a nested JSON object using `purchase_count`, `last_purchase_date`, `last_purchase`, `favorite_products`, and `favorite_categories`.
- `Service_History` is a nested JSON object using `service_count`, `last_service_date`, `last_service`, and `frequent_services`.
- The current main Customer State / CRM Question Agent projections explicitly read `purchase_count` and `service_count`, plus `last_purchase`, `favorite_products/favorite_categories`, and `last_service/frequent_services`.
- The T-449 synthetic fixture used `total_count` for the two aggregates. Its 25/25 result proves those supplied objects survived Context Builder, but does not prove the canonical count keys reach Agent projections. Do not count T-449 as a pass for canonical purchase/service count wiring.
- The fixture's Field_Mapping sheet also states that the first flattened Customer_State column design needs nesting adapters for purchase/service history and other grouped fields; current Build Customer Context directly parses nested JSON fields and does not merge flat purchase/service columns automatically.
- The current Bale_CRM_Test export has 58 Customer_State columns and one row, but the exact full physical header/value mapping was not surfaced in the November 2 text audit. Treat the physical mapping as unverified, not as an empty source and not as a schema-change request.

**T-451 required before any memory integration:** use canonical `purchase_count` and `service_count` in the synthetic fixture; pass through Build Customer Context, Build Answer Context, Planning Context, and Writer Context; assert exact canonical keys and source refs reach the relevant Agent projections. Add a mapping matrix from actual Customer_State headers to nested input fields; distinguish direct JSON columns, flat fields requiring a deterministic adapter, duplicate/legacy columns to ignore, and missing fields. Do not change the sheet until the mapping is complete and approved.

## 9. Required tests before any production-shaped integration

1. Rebase T-444/T-440 tests on the exact current main Context Builder source, or make a single shared module/tested source artifact to avoid stale copies.
2. Reconcile T-426 turn commit semantics to provider acceptance; keep delivery/read as independent metadata.
3. Add tests for recent-window 5/10/15, exact ordering, incomplete pairs, missing IDs, cross-customer/business contamination, failed/unknown send, ambiguous timeout, provider-accepted-but-not-delivered and later delivery enrichment.
4. Test durable memory across many turns: older facts survive recent-window clipping; preference updates supersede with provenance; customer-reported purchase is distinct from delivery status; active cases remain open absent authoritative completion; stale summaries yield to current explicit requests.
6. Add long-message tests: bounded excerpts must carry original-length/truncation metadata and trusted source references; long relevant messages consume more of the token budget; retrieve full text only when relevant; never silently truncate the current inbound request.
7. Add relevance-retrieval tests for old CRM interactions and purchase/service events. Confirm retrieval error vs valid empty vs missing source remains distinct.
8. Instrument every invoked model node with prompt_tokens, completion_tokens, total_tokens, cached_tokens if exposed, model ID, credential/account identity (non-secret), elapsed time, retry-after and rate-limit headers.
9. Trace real per-scenario Agent call paths using isolated synthetic tests, one provider call at a time initially. Do not infer all 14 Agents execute per message.
10. Benchmark GPT-OSS-20B vs 120B per role; compare case-level quality, schema validity, provenance, latency, tokens and errors.
11. Establish org-aware atomic quota reservations only after credential-to-Groq-account mapping is confirmed.
12. Only after these pass, propose production-shaped adapter integration. Physical Sheet mapping and concurrency/idempotent persistence remain separate approval gates.

## 10. Groq provider reachability blocker — 2026-11-03

An isolated single-branch probe of three currently unused credentials and one previously working credential reached the same HTTP 403 before model inference:
- execution 3897, grok n2, GPT-OSS-20B, 23 estimated input tokens: 403;
- execution 3898, grok n3, same request/model: 403;
- execution 3899, grok n4, same request/model: 403;
- execution 3900, previously working Groq account, same request/model: 403.

Then a public, unauthenticated GET from the n8n host to https://api.groq.com/openai/v1/models (no API key or authorization header) returned:
- HTTP **403 Forbidden**;
- body: Access denied. Please check your network settings.
- response header server: cloudflare, edge LAX;
- Cloudflare trace cf-ray: a54d0af388443050-LAX;
- execution **3902**.

This confirms the denial occurs at the network/edge path before API-key authentication. It is not evidence of TPM exhaustion, model-quality failure, or proof that the unused keys are invalid. Public status aggregators reported Groq API and GPT-OSS-20B/120B operational on 2026-11-03, so this does not resemble a broad model outage; it remains an n8n-egress/IP/Cloudflare policy or routing issue until independently diagnosed. Do not spend more calls testing n2–n14 until the unauthenticated endpoint returns 401/2xx from n8n. Use the CF-Ray ID and timestamp with Groq support/network administrator; compare the same endpoint from the user's local network without posting any API key in chat.

The temporary smoke-test workflow lTrzpy8mTuNLvcxP has been restored to its original 14-node, six-branch, inactive baseline. Its first model node again uses Customer State; all six original credential branches are enabled. The temporary reachability node was removed. No n2/n3/n4 credential remains assigned in any workflow.

## 11. Current stopping point and safety

No new Agents or model nodes were created in this review. No credentials were reassigned. No model nodes or prompts in main were changed. No execution of `bale_crm 2`, Sheet, CRM, Qdrant or provider I/O occurred. No activation/publication occurred.

The next engineering work is (1) resolve the n8n-to-Groq Cloudflare 403 egress block; (2) once the unauthenticated endpoint returns 401/2xx, test n2–n14 one at a time and capture model/project/org limits; (3) instrument and benchmark 20B vs 120B per core role; and (4) integrate the T-446 pair adapter only after physical source mapping and persistence/concurrency gates. No new Groq keys are required for now; 13 unused credential candidates already exist.
