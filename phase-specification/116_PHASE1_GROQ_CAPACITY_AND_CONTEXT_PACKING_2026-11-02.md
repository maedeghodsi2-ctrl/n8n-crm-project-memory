## Follow-up — project and organization quota layers plus n8n Cloudflare 403 (2026-11-03)

Groq's current docs describe both project-level configurable model rate caps and an organization-wide ceiling. Project custom limits can only be lower than organization limits. ITPM/OTPM, when enabled, are enforced at organization level only. A future admission ledger must identify both Groq organization_id and project_id behind each n8n credential, enforce project/model caps plus the shared organization cap, and never assume one API key equals one independent quota. Official docs: https://console.groq.com/docs/rate-limits and https://console.groq.com/docs/projects.

**Credential verification is blocked at the network edge (2026-11-03):** unused credentials n2/n3/n4 and a previously working Groq account all returned HTTP 403 before inference. A no-auth GET from the n8n host to /openai/v1/models also returned Cloudflare 403, LAX, CF-Ray a54d0af388443050-LAX. Stop further credential probes until n8n's no-auth endpoint returns 401/2xx. This is not TPM usage evidence and does not prove those credentials are invalid. Full Phase 1 design and T-446 evidence are in phase-specification/117_PHASE1_RESPONSE_CONTEXT_MEMORY_AND_AGENT_CAPACITY_ARCHITECTURE_2026-11-03.md.

---

## Superseding correction — organization-aware quota and response architecture (2026-11-03)

This document's earlier **single 8,000 TPM organization-wide project assumption and global 6,000 TPM planning target are not universal defaults**. They describe one observed Groq organization/credential path only. Groq's current documentation says rate limits apply at the organization level; separate Groq organizations can therefore maintain separate buckets, while multiple API keys inside one organization share that organization's rate limit. Use organization-aware budgets after mapping each credential to its real Groq account/organization. See https://console.groq.com/docs/rate-limits and https://console.groq.com/docs/projects.

The prior v1.2/v1.3 global limiter remains in-memory candidate test logic only and must not be integrated unchanged. For the latest Phase 1 response-context, durable memory, credential-scan and model-benchmark architecture, see `phase-specification/117_PHASE1_RESPONSE_CONTEXT_MEMORY_AND_AGENT_CAPACITY_ARCHITECTURE_2026-11-03.md`. The six MCP-inaccessible workflows leave global unused-key verification incomplete.

---

# Phase 1 — Groq capacity limits, CRM context packing and admission policy

**Date:** 2026-11-02  
**Scope:** Phase 1 response path and Essential State Extractor only.  
**Status:** Synthetic packer PASS_CANDIDATE; large-state live Groq probe PASS_SYNTHETIC; eight-case throttled prompt suite execution 3883 blocked before inference (HTTP 403).  
**No physical writes:** Google Sheets untouched; main `bale_crm 2` untouched and inactive; no customer data or live messaging.

## 1. Model context limit versus organization rate limit

Current model: `openai/gpt-oss-120b`.

Official model specs:
- Context window: 131,072 tokens (input + output context).
- Maximum completion: 65,536 tokens.
- Developer-plan base rate limit listed for this model: 250K TPM / 1K RPM.
- The current organization encountered an explicit API rate-limit response identifying **8,000 TPM**, so that observed limit—not the model's 131K context window—is the immediate operating constraint.
- Groq's public rate-limit table shows the Free-plan base row for GPT-OSS-120B as 30 RPM, 1K RPD, 8K TPM and 200K TPD. The Console Limits page is authoritative for this particular organization and may differ.
- Limits apply at organization level; separate workflows and credentials tied to the same organization share the same organization-level limits.
- Some organizations have separate ITPM/OTPM caps; check the Limits page for an input/output breakdown.

Observed 429 from execution 3847:
- TPM cap: 8,000
- already used in window: 6,627
- request attempted: 1,603
- attempted total: 8,230
The request was correctly rejected. This is rate-limit evidence, not context-window overflow.

## 2. Prompt caching

GPT-OSS-120B supports automatic Groq prompt caching:
- exact matching prefixes are eligible;
- static system prompt, examples and schema should come first;
- variable customer/state data should come last;
- cached tokens do not count toward rate limits;
- cache expires after up to two hours without use;
- cache hits are not guaranteed, and parallel traffic can still exceed limits.

Therefore, static prompt prefixes must be stable. Do not inject customer IDs, timestamps, turn IDs or variable data before the reusable static system prompt. Continue to budget for cache misses.

## 3. Main workflow call-volume risk

The main workflow `bale_crm 2` is currently inactive and no production path was run in this exercise.

Read-only workflow inspection found:
- 14 AI Agent nodes;
- 15 Groq Chat Model subnodes/model nodes defined;
- six core answer-analysis/writing agents with these system prompt lengths (characters):
  - Customer State & Style Analyst: 1,282
  - CRM Question Prioritizer: 11,554
  - Product Evidence Analyst: 5,226
  - Service Evidence Analyst: 2,863
  - Response Strategy Agent: 7,102
  - Response Writer Agent: 9,463
- The six system prompts sum to 37,490 characters; the rough mixed-Persian heuristic of 2 chars/token yields about 18.7K tokens before dynamic data. This is only a static-prompt upper estimate, not an observed per-turn path; not every agent is necessarily invoked on every message, and cache hits can reduce repeat prompt cost.
- Before activation, trace exact executed agent paths for representative scenarios and capture actual token usage. If all six core agents run, a single 8K TPM organization cannot safely support those uncached prompt sizes in one minute.

## 4. Deterministic customer context packer

The isolated no-I/O harness gained `buildCustomerContextPack` and a conservative token-unit estimate:
- estimate = ceil(serialized characters / 2). This is a planning heuristic for mixed Persian/JSON, **not** a tokenizer or provider usage measurement.
- maximum dynamic context target: 2,000 estimated tokens.
- hard five-turn window; only complete provider-accepted pairs are eligible. Failed/unknown/legacy pairs are excluded.
- recent pairs are kept in chronological order, selecting the latest eligible items first.
- facts are filtered for stale/superseded/resolved values and ranked by relevance to the current message, including Persian/Arabic digit normalization.
- current request and open cases are retained with priority.
- full `CRM_Final`, raw purchase/service event histories, and complete catalog histories are never copied into the model context.
- old/unneeded lists are dropped with omission counts; the source CRM retains them.
- current message larger than its reserved 400-token heuristic budget fails closed and requests chunking/review. A current request that cannot fit its reserved budget also fails closed; no silent truncation of the core request.
- other fixed section budgets are provisional: assistant final response 200, current request 250, active cases 200, open questions 150, recent turns 600, facts 250, preferences 100, needs 100, memory summary 100, trusted references 100; the global dynamic cap is 2,000 and low-priority sections are trimmed first.

### Large synthetic profile stress result

Synthetic input contained:
- 1,000 facts;
- 100 preferences;
- 100 needs;
- 20 active cases;
- 20 open questions;
- 20 accepted recent-turn pairs;
- 500 purchase events;
- 300 service events;
- 1,000 CRM log rows.

Raw serialized customer state: 801,525 characters. After packing:
- 2 query-relevant facts;
- 1 preference;
- 1 need;
- 3 open cases;
- 2 open questions;
- 5 latest accepted recent turns;
- current request preserved;
- 998 old/unrelated facts, 99 preferences, 99 needs, 17 cases, 18 questions and 15 old turns omitted;
- raw purchase/service/CRM logs excluded;
- packed JSON: 3,460 characters;
- estimated dynamic context: 1,602 tokens;
- pack processable=true.

A one-call Groq test on this packed state succeeded:
- GPT-OSS-120B returned valid structured JSON;
- it kept the current product request and added an engine-type clarification/open question;
- source reference was allowlisted;
- existing vehicle facts were already present in state and were not duplicated.
This is a synthetic extraction behavior test, not proof of accuracy for arbitrary large customer rows.

## 5. Provisional Phase 1 input envelope

Until the real path is instrumented, use the following conservative admission policy for the extractor:
- Static extractor instructions and schema: approximately 1.6K heuristic tokens from the current 3,233-character system prompt.
- Dynamic customer context pack: maximum 2.0K estimated tokens.
- Target prompt input: about 3.6K estimated tokens, plus small serialization overhead.
- Output: current test cap remains 1,800 tokens; do not reduce to 500, because that produced an empty structured response. The expected JSON delta should remain compact; verify actual completion usage before choosing a lower cap.
- Oversized current inbound text: do not truncate; split/queue or mark review_required.
- Keep one extractor call per inbound turn. Do not use parallel extractor calls.
- Org-wide TPM target: no more than 6K tokens consumed per rolling minute across all Groq calls, leaving 2K headroom under the observed 8K limit. This is a conservative planning allocation, not an account setting. The response builder's other agent calls must be included in this global budget.
- Queue calls when budget is unavailable; use `retry-after` from 429, not blind immediate retries. Preserve inbound/assistant events and state_update_status=pending until the essential delta commits.
- Limit concurrency. No eight-case test batches at 350ms under 8K TPM.

The packer output and model request usage should be separately tracked:
- estimated_input_tokens (preflight heuristic);
- provider prompt_tokens;
- cached_tokens;
- completion_tokens;
- total_tokens;
- x-ratelimit-limit-tokens / remaining-tokens / reset-tokens where available;
- retry-after and error code.
The current LangChain Agent output does not yet expose confirmed provider usage fields in the inspected execution result; add usage instrumentation (direct API/HTTP wrapper or model tracing) before final production budget signoff.

## 6. Recommendations for scaling

1. First compress the largest static prompts, especially CRM Question Prioritizer and Response Writer, while keeping critical safety rules and schemas.
2. Keep static prefix stable and place customer-specific state last to maximize cache hits. Caching is a benefit, not a capacity guarantee.
3. Use the deterministic packer + query-relevant fact selection; retrieval should select relevant facts rather than simply take the newest N.
4. Establish an organization-wide token budget/queue that accounts for all actually invoked Groq nodes and credentials.
5. If production concurrency cannot fit under 8K TPM, evaluate the Groq Developer plan. The published Developer-plan table lists 250K TPM / 1K RPM for GPT-OSS-120B; the actual account Limits page and any plan/org restrictions must be checked before assuming those values.
6. Do not use Groq Batch for the synchronous answer path; batch is for asynchronous jobs. It may be considered for later offline enrichment only, outside this Phase 1 task.

## 7. Candidate evidence

- Candidate v0.9, execution 3871: 67/67 cases / 160 assertions PASS_CANDIDATE.
- Candidate v1.0, execution 3872: 68/68 cases / 165 assertions PASS_CANDIDATE.
- Candidate v1.1, execution 3877: 69/69 cases / 167 assertions PASS_CANDIDATE.
- Large-state Groq probe executions 3874–3882: single synthetic requests succeeded when using the alternate Groq account credential and the packed context. The dedicated `Groq - CRM Questions` credential returned `organization_restricted` in these latest tests; the alternate `Groq account` credential is the one used for the successful stress call.
- Eight-scenario prompt regression execution 3883 was launched with batch size 1 and 18-second spacing to stay within observed TPM. Its final result must be recorded after completion.

No Sheets writes, main workflow execution, activation/publication, live customer data, send/receive, Phase 2 or Phase 4.


## Final test status update — execution 3883

- Execution 3883 was completed and failed at the first Groq Agent call with HTTP 403 `Access denied. Please check your network settings.` No inference/output and no case-quality scoring occurred.
- This is separate from large-state single-request execution 3882, which succeeded with the synthetic packed profile. Do not claim the eight-case prompt suite passed.
- Probe remains inactive and restored to the eight-case suite with 18-second spacing and the alternate existing Groq account credential.


## Follow-up — measured usage and rolling TPM admission candidate v1.2 (2026-11-03)

- Read successful large-state Groq execution 3882 at node level. Exact provider usage: **2,248 prompt tokens + 780 completion tokens = 3,028 total tokens**. Agent tracing confirms the same values; cached_tokens were not exposed.
- Preflight estimate was **1,810 tokens**, 438 below actual prompt usage. The synthetic context pack itself estimated 1,602 dynamic tokens; the difference includes static prompt/schema and tokenization variance. One sample is insufficient to calibrate a production estimator.
- Upgraded isolated no-I/O harness to **candidate v1.2**. Added deterministic organization-wide rolling 60-second TPM admission logic with a 6,000 TPM planning target under the observed 8,000 TPM ceiling, 1.25 input-estimate safety factor, reservation of configured max completion, accounting for in-flight reservations, queue decisions, and reconciliation from actual provider usage. Cached tokens are subtracted only when reported by provider; missing usage leaves reservation held and fails closed.
- Execution **3884 PASS_CANDIDATE: 74/74 cases / 177/177 assertions**. Includes reservation headroom, concurrent in-flight reservation, actual usage reconciliation/cached-token handling, missing-usage fail-closed, and oversized single-call rejection.
- This is a tested deterministic policy helper only. It is **not yet a shared/atomic live rate limiter**: persistence, cross-worker locking, reservation expiry/recovery, real rate-limit headers, provider 429 retry-after handling, and exact usage capture across all Response Builder agents remain open.
- Main workflow bale_crm 2 remains inactive/unmodified. Persian prompt workflow remains inactive. No Sheets writes, live messaging, publication or activation.


## Reservation lifecycle hardening — candidate v1.3 / execution 3886

- Review of the v1.2 budget helper found an unsafe edge case: pending reservations were being pruned after 60 seconds even if provider usage had not been reconciled. A slow or interrupted request could therefore be undercounted.
- Candidate v1.3 keeps in-flight reservations until explicit provider-usage reconciliation. If a reservation remains unresolved for more than 120 seconds, it is marked stale and new reservations fail closed for manual recovery. Rolling 60-second pruning applies only to completed usage events.
- First test run 3885 exposed an incorrect fixture threshold (the fixture did not actually exceed the 6K target); the fixture was corrected, not the policy.
- Final execution **3886 PASS_CANDIDATE: 76/76 cases / 181/181 assertions**.
- This remains a deterministic in-memory helper. Durable shared ledger, atomic locking, crash-safe lease recovery, and live integration remain unimplemented.
