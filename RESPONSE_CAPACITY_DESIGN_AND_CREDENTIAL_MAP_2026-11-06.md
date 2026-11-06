# Response Capacity Design and Verified Credential Map — 2026-11-06

## Current implemented state

Main workflow: `bale_crm 2` (`5JoiNHqrA5YFLnYS`)
- Current draft version after credential reallocation: `1d12204a-7cb0-4a86-8ef3-930f0eda24bc`
- 70 nodes, 15 Groq model nodes, all model IDs currently `openai/gpt-oss-120b`.
- Inactive and unpublished; no main activation.
- Every one of its 15 model nodes now uses one of eight credentials that returned a real successful inference response in n8n.
- Six response-role model nodes each use a distinct working credential, matching the full synthetic T-086 run. The dedicated `filter builder` credential is also assigned to CRM Assist Query Builder.
- Main was not directly executed because its trigger is `When Executed by Another Workflow` and it is inactive. A 3-node manual caller was created, but execution 4212 confirmed n8n refuses to invoke the inactive subworkflow. The caller remains inactive and is only a manual synthetic harness.

## Credential map for all 15 main model nodes

| Main model node | Connected role | Credential |
|---|---|---|
| Groq Chat Model | Request Validator | Groq account |
| Groq Chat Model1 | Planner Agent | Groq account |
| Groq Chat Model2 | Task Generator Agent | task generator |
| Groq Chat product | Product Query Builder | qrok product api |
| Groq Chat crm | CRM Query Builder | qrok crm api |
| Groq Chat service | Service Query Builder | qrok service api |
| Groq Chat Model3 | CRM Dependency Check Agent | Groq CRM Dependency Check |
| Groq Chat CRM Assist | CRM Assist Query Builder | filter builder |
| Groq Chat CRM 2 | Resolution Agent | Groq Resolution Agent |
| Groq - Customer State [GPT-OSS-120B] | Customer State & Style Analyst | Groq account |
| Groq - CRM Questions [GPT-OSS-120B] | CRM Question Prioritizer | task generator |
| Groq - Product Evidence [GPT-OSS-120B] | Product Evidence Analyst | qrok product api |
| Groq - Service Evidence [GPT-OSS-120B] | Service Evidence Analyst | qrok service api |
| Groq - Response Strategy [GPT-OSS-120B] | Response Strategy Agent | Groq CRM Dependency Check |
| Groq - Response Writer [GPT-OSS-120B] | Response Writer Agent | Groq Resolution Agent |

The eight credential identities above had successful minimal n8n inference checks. The sixth dedicated answer-role credentials from the old mapping had returned `organization_restricted`; they were replaced only in main's six answer-role model nodes. The upstream nine nodes retained their previously successful credentials.

## Full six-role response path evidence

Isolated synthetic workflow: `TEMP T-086 Answer System Integration (synthetic)`
- ID: `pQKaLWyvJKUYJ0QJ`
- Version: `5a6e0da8-588e-4ad5-a4a1-bc39c9312817`
- 23 nodes, inactive
- Execution 4211: all six model nodes and all six agents succeeded; last node Response Guard; `guard.status=passed`.
- Product records with Inventory 4 and 7 were retained. The selected Service row's availability and 30-minute duration were retained; the unrelated 7-minute service distractor was not used.
- Provider usage: 7,859 prompt + 3,885 completion = **11,744 total tokens** for that synthetic multi-domain request.

## Model benchmark evidence

Existing manual-only no-I/O benchmark:
- Workflow `TEMP - Groq Model Benchmark (inactive)`, ID `vmGkabR135pTgfPi`.
- Execution 4214: GPT-OSS-20B, GPT-OSS-120B and Qwen 3.8 27B each completed all three synthetic cases (CRM prioritization, product evidence, response writing); 9/9 model calls succeeded.
- Total token usage by model:
  - GPT-OSS-20B: 1,897 tokens
  - GPT-OSS-120B: 1,821 tokens
  - Qwen 3.8 27B: 1,097 tokens
- Qwen was strongest on concise CRM reference interpretation and product evidence extraction in this small sample, and used the fewest tokens. Its sample Writer response added an unconfigured “contact our experts” suggestion, so it is not approved for Writer.
- GPT-OSS-20B asked two unnecessary follow-up questions in the CRM case, so it is not approved yet for CRM Question Prioritizer or Writer.
- Keep current GPT-OSS-120B production mapping until role-specific benchmark coverage is broader. Qwen is a candidate for isolated Product/Service Evidence trials, not yet a main-workflow change.

Current Groq docs show supported production models GPT-OSS 20B/120B and Qwen 3.8 27B. The 20B/120B models are both 131,072-context models, but the workflow's smaller context budgets still govern payload sizes. See:
- https://console.groq.com/docs/models
- https://console.groq.com/docs/deprecations

## Proposed topology (no fixed number ten)

Retain the six answer responsibilities already proven:
1. Customer State / Style.
2. CRM Question Prioritizer.
3. Product Evidence (conditional on product intent).
4. Service Evidence (conditional on service intent).
5. Response Strategy.
6. Response Writer.

Retain the nine upstream roles currently present:
- Request Validator and Planner.
- Task Generator.
- Product, Service and CRM Query Builders.
- CRM Dependency Check.
- CRM Assist Query Builder.
- Resolution Agent.

This is 15 physical Groq model nodes in the current main workflow, not a mandatory 15-agent target. The six answer roles already have separate credential identities in the verified mapping. The product and service evidence roles are independently conditional; the current topology bypasses irrelevant evidence agents. Greetings should remain a direct-reply bypass.

Do not add History Resolver, Cross-Domain Evidence Composer, or separate price/stock/service-time verifier merely to increase agent count. Add them only when profiling reveals a concrete failure or quality gap. The architecture can later consolidate or expand based on evidence.

## Capacity and context policy

- One synthetic mixed-domain answer run used 11,744 tokens across the six answer roles. Do not extrapolate this single case into p95 or production capacity.
- Continue measuring per-node prompt/completion/total tokens, latency, response code and retry.
- Candidate T-461's 5/10/15 history window and compaction tests passed 93/93 synthetic assertions. Main integration of that context/adapter policy remains a separate gate.
- Keep role prompts domain-limited. Product-only skips Service Evidence; Service-only skips Product Evidence; casual messages bypass the six answer agents.
- Current workflow should avoid sending the same full context to every role; each role receives only its own projected prompt.


## 2026-11-06 credential-map refinement

- After the six successful response-role assignments, the known-good `filter builder` credential was assigned to `Groq Chat CRM Assist` because its role is CRM filter/query construction.
- Final readback: 15 model nodes, 8 distinct verified credential IDs, all GPT-OSS-120B; main version `1d12204a-7cb0-4a86-8ef3-930f0eda24bc`, 70 nodes, inactive/unpublished.
- The six answer-role credentials remain six distinct working identities; upstream CRM Assist now uses the eighth verified credential and no longer shares `qrok crm api`.
- Retested spare `grok n1` using Qwen 3.8 27B (execution 4215); it still returned `organization_restricted`. The TEMP smoke test workflow was restored to its 14-node inactive baseline, final version `56a8f752-8620-4d10-b12b-91656c2a1574`.
- The previous 14-key batch attempt was blocked before request dispatch. Do not count that as a new result; only existing individual execution outcomes are evidence.


## 2026-11-06 — Qwen Product Evidence full-chain experiment (not accepted)

- T-086 was temporarily changed so only Product Evidence used `qwen/qwen3.8-27b`; the other five answer roles remained GPT-OSS-120B.
- Execution 4216 reached Response Guard and completed with Guard status passed, but the final planning/writer context did not retain the requested product evidence; the answer marked both product inventory items as unverified and answered only the selected service. Therefore this run is **not** accepted as a Product Evidence role pass, despite the model request returning a response.
- Keep GPT-OSS-120B on Product Evidence and Service Evidence in main until a corrected test proves both requested product records flow through the Qwen branch and remain source-backed at Guard.
- n8n version history records a restore event `d6d7ba1b-8519-4c8f-8c99-c5a8afb98400` restoring the T-086 six-agent fallback credential assignment from baseline `5a6e0da8-588e-4ad5-a4a1-bc39c9312817`. Main `bale_crm 2` was not changed by this experiment.

## Remaining execution boundary

- The actual main subworkflow cannot be executed by MCP while inactive; manual caller execution 4212 returned `Workflow is not active and cannot be executed.`
- No main activation/publishing was performed.
- Temporary manual caller `TEMP - bale_crm 2 Full Path Synthetic Caller (No Send)` remains inactive; its purpose is to test the actual subworkflow boundary after an approved test window.
- Temporary Groq smoke workflow was restored to 14 nodes and inactive, final version `56a8f752-8620-4d10-b12b-91656c2a1574`.
- No real customer messages, outbound sends, CRM/Sheet/Qdrant writes or Phase 2 work occurred.

## Next actions

1. Finish T-466 instrumentation for every Groq model node across the workflow estate.
2. Complete T-467 profiling with realistic role routing and representative request shapes; establish p50/p95/p99 tokens and latency.
3. Extend benchmark cases to Service Evidence, CRM Question Prioritizer, Response Strategy and Writer under the actual production prompts.
4. Only then decide whether to move selected roles to GPT-OSS-20B or Qwen 3.8 27B, or add conditional specialist roles.
5. Keep `bale_crm 2` inactive until a reviewed synthetic end-to-end main test and release approval.
