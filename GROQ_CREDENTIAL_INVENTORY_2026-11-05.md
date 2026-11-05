# Groq Credential and Model-Node Inventory

**Snapshot:** 2026-11-05  
**n8n workflow catalog:** 105/105 definitions inspected  
**Credential catalog:** 39 accessible credentials, including 28 Groq API credentials  
**Model-node footprint:** 41 Groq model nodes across 11 workflows, assigned to 14 distinct Groq credential IDs

This is a safe inventory only. It contains n8n credential IDs and labels, never API-key values.

## 1. Credential-to-workflow mapping

| Groq credential | n8n credential ID | Groq model nodes | Workflow assignments |
|---|---|---:|---|
| Groq account | `XitntUZhvnTfxNny` | 15 | `bale_crm 2` (2), `aliagha` (3), `n8n crm phase 3` (1), `n8n crm phase 4` (3), `Phase 1 Persian Essential Extractor` (1), `TEMP - Groq Model Benchmark` (3), `CRM — Customer Context LLM Comparison` (1), `CRM — Recent Reference Stability 5 vs 10` (1) |
| grok n1 | `QxZWu1CZDEPTZxMv` | 1 | `n8n crm phase 2` (1) |
| task generator | `eVWhxItZ0Marao0o` | 1 | `bale_crm 2` (1) |
| qrok product api | `b9Jg17D8fUYIk1YZ` | 1 | `bale_crm 2` (1) |
| qrok crm api | `AhitAQE3698074wZ` | 2 | `bale_crm 2` (2) |
| qrok service api | `kegXPFWlDCa01rFN` | 1 | `bale_crm 2` (1) |
| Groq CRM Dependency Check | `IubbEVABV6wZPaWM` | 1 | `bale_crm 2` (1) |
| Groq Resolution Agent | `1bOUwleiME5SKvTF` | 1 | `bale_crm 2` (1) |
| Customer State | `Qy8fFd88yYh3RvKh` | 3 | `bale_crm 2` (1), `TEMP - Groq Credential Smoke Test` (1), `TEMP T-086 Answer System Integration` (1) |
| Groq - CRM Questions | `2oEtLyy3nkKONwRP` | 3 | `bale_crm 2` (1), `TEMP - Groq Credential Smoke Test` (1), `TEMP T-086 Answer System Integration` (1) |
| Groq - Product Evidence | `GEp8kYdUYsFMYJ6V` | 3 | `bale_crm 2` (1), `TEMP - Groq Credential Smoke Test` (1), `TEMP T-086 Answer System Integration` (1) |
| Groq - Service Evidence | `MUUAQmIvNyWcKre5` | 3 | `bale_crm 2` (1), `TEMP - Groq Credential Smoke Test` (1), `TEMP T-086 Answer System Integration` (1) |
| Groq - Response Strategy | `fXfjAkCLKehBaZWz` | 3 | `bale_crm 2` (1), `TEMP - Groq Credential Smoke Test` (1), `TEMP T-086 Answer System Integration` (1) |
| Groq - Response Writer | `1duU5x85Res9oByY` | 3 | `bale_crm 2` (1), `TEMP - Groq Credential Smoke Test` (1), `TEMP T-086 Answer System Integration` (1) |

**Reconciliation:** 15 + 1 + 1 + 1 + 2 + 1 + 1 + 1 + (6 × 3) = **41 model nodes**. The 14 rows above represent the 14 distinct credential IDs referenced by Groq model nodes in the scanned workflow catalog.

## 2. Main response workflow: exact 15-node model mapping

All 15 model nodes in `bale_crm 2` are configured as `openai/gpt-oss-120b`. The model-to-agent links are:

| Main-workflow model node | Connected agent | Credential | Model |
|---|---|---|---|
| Groq Chat Model | Request Validator | Groq account | GPT-OSS-120B |
| Groq Chat Model1 | Planner Agent | Groq account | GPT-OSS-120B |
| Groq Chat Model2 | Task Generator Agent | task generator | GPT-OSS-120B |
| Groq Chat product | Agent 1: Product Query Builder | qrok product api | GPT-OSS-120B |
| Groq Chat crm | Agent 3: CRM Query Builder | qrok crm api | GPT-OSS-120B |
| Groq Chat service | Agent 2: Service Query Builder | qrok service api | GPT-OSS-120B |
| Groq Chat Model3 | CRM Dependency Check Agent | Groq CRM Dependency Check | GPT-OSS-120B |
| Groq Chat CRM Assist | CRM Assist Query Builder | qrok crm api | GPT-OSS-120B |
| Groq Chat CRM 2 | Resolution Agent | Groq Resolution Agent | GPT-OSS-120B |
| Groq - Customer State [GPT-OSS-120B] | Customer State & Style Analyst | Customer State | GPT-OSS-120B |
| Groq - CRM Questions [GPT-OSS-120B] | CRM Question Prioritizer | Groq - CRM Questions | GPT-OSS-120B |
| Groq - Product Evidence [GPT-OSS-120B] | Product Evidence Analyst | Groq - Product Evidence | GPT-OSS-120B |
| Groq - Service Evidence [GPT-OSS-120B] | Service Evidence Analyst | Groq - Service Evidence | GPT-OSS-120B |
| Groq - Response Strategy [GPT-OSS-120B] | Response Strategy Agent | Groq - Response Strategy | GPT-OSS-120B |
| Groq - Response Writer [GPT-OSS-120B] | Response Writer Agent | Groq - Response Writer | GPT-OSS-120B |

This is the important initial model-tiering candidate: 9 request/planning/query agents plus the six response roles all point at the same 120B model. Do not assume every one runs for every request; inspect branch conditions and execution traces before counting calls per customer turn.

## 3. Prompt-size and routing hot spots in the main workflow

A read-only inspection of the 15 model consumers found these largest configured system-message lengths:

| Stage | Configured system-message characters | Configured prompt-field characters |
|---|---:|---:|
| CRM Question Prioritizer | 11,554 | 3,129 |
| Response Writer Agent | 9,463 | 150 |
| Response Strategy Agent | 7,102 | 130 |
| Task Generator Agent | 6,820 | 5,650 |
| Product Evidence Analyst | 5,226 | 945 |
| Planner Agent | 5,090 | 3,030 |
| Resolution Agent (Chain LLM) | 1,489 | 4,248 |

The static system-message configuration across all 15 model consumers is approximately 58,271 characters; configured prompt fields add approximately 30,489 characters. These are character-length proxies, not tokenizer output or actual runtime payload sizes. Many fields are expressions and resolve dynamically, and branch conditions mean not every consumer runs on every request.

Observed routing:
- Request Validator receives the merged request; Planner is downstream of an IF branch; Task Generator follows the Planner merge.
- Product, Service, CRM, and CRM Assist query-builder stages are selected through the main Switch outputs.
- Customer State and CRM Questions receive the same Build Answer Context output as parallel analyses.
- Product Evidence and Service Evidence are gated separately by IF Product Requested and IF Service Requested.
- Response Strategy and Response Writer are downstream of the analysis/response-context build.
- Resolution Agent is a Chain LLM node downstream of the CRM Assist lookup result.

**Initial optimization priorities:** benchmark prompt reduction and 20B/Qwen-vs-120B tier assignment first for CRM Questions, Writer, Strategy, Task Generator, Product Evidence and Planner. Do not change model assignments until a comparative quality/latency/token test can run after the current 403 access problem is resolved. Preserve branch-level conditional invocation and keep parsing, opt-out, source validation, evidence filtering, and guards deterministic.

## 4. Current hot spots and actual active footprint

- `Groq account` is the most reused single credential: 15 model nodes across eight workflows. It is assigned to two main-workflow nodes and is also present in active `aliagha` (three nodes). Its other reviewed assignments are in inactive Phase 3/Phase 4, Phase 1 Persian extractor, benchmark, and two context test workflows.
- The main response workflow has 15 model-node attachments, all GPT-OSS-120B. The first optimization comparison should be a measured 20B/Qwen-vs-120B tier test per role, not an automatic model downgrade.
- Six dedicated response-role credentials are each referenced in the main workflow, the six-node TEMP smoke test, and the six-node inactive T-086 integration candidate.
- Among the 11 workflows with Groq model nodes, only `aliagha` is active at this snapshot. Main `bale_crm 2` remains inactive. Active `Product Indexer` contains no Groq model node.
- Workflow activation does not prove recent model traffic: `aliagha` currently has no execution records returned by the inspected n8n execution query. Runtime token and latency data still need instrumentation.

## 2. Groq credentials not assigned to a model node in the 105 workflows

These 14 credentials exist in the n8n credential inventory but are not referenced by any Groq model node in the 105 workflow definitions inspected:

| Credential | n8n credential ID |
|---|---|
| grok n2 | `0lVbZT4TZw5wb1Av` |
| grok n3 | `DUSMSZLrWLqqr6bh` |
| grok n4 | `J4okGx4KRmwUR9j7` |
| grok n5 | `nfiBGvTZNve46dlV` |
| grok n6 | `ZX1a4AbNxD1KlHFE` |
| grok n7 | `xolyNYpODSG8zGFN` |
| grok n8 | `LPVCNutBk8jIvFm8` |
| grok n9 | `J4wxAIx8WXzPjaNX` |
| grok n10 | `fr9I6LKIidE6eSiA` |
| grok n11 | `iwmkRTcFf5DK3XFL` |
| grok n12 | `au1p2RyjdwIjHygE` |
| grok n13 | `leSl26w9MIoRUq0N` |
| grok n14 | `n56WFoN9L0sh3EhY` |
| filter builder | `SSvPCmcc5stdSrVx` |

These are unassigned in the scanned n8n workflow catalog. This does not imply that they are unused by an external application or integration outside these workflow definitions.

## 3. Workflows with Groq model nodes

| Workflow | Status at scan | Groq model nodes | Notes |
|---|---|---:|---|
| `bale_crm 2` | Inactive | 15 | All 15 model nodes use `openai/gpt-oss-120b`; 13 distinct credentials |
| `aliagha` | Active | 3 | Also contains two Google Gemini model nodes; its three Groq nodes share `Groq account` |
| `n8n crm phase 2` | Inactive | 1 | Uses `grok n1` |
| `n8n crm phase 3` | Inactive | 1 | Uses `Groq account` |
| `n8n crm phase 4` | Inactive | 3 | Uses `Groq account` |
| `Phase 1 Persian Essential Extractor` | Inactive | 1 | Uses `Groq account` |
| `TEMP - Groq Credential Smoke Test` | Inactive | 6 | Six dedicated answer-role credentials; restored to baseline after testing |
| `TEMP - Groq Model Benchmark` | Inactive | 3 | Uses `Groq account`; model comparison probe |
| `CRM — Customer Context LLM Comparison` | Inactive | 1 | Uses `Groq account` |
| `CRM — Recent Reference Stability 5 vs 10` | Inactive | 1 | Uses `Groq account` |
| `TEMP T-086 Answer System Integration` | Inactive | 6 | Synthetic candidate; uses the six dedicated answer-role credentials |

Other notable checks: active `Product Indexer` has no Groq model node. `CRM Lookup`, `Product Lookup`, `Service Lookup`, and `Service Indexer` have no Groq model nodes. The old `bale_crm` workflow is out of the response-system scope and has no Groq model nodes in its four-node definition.

## 6. Live connectivity diagnostic

- Executions 4165–4167 tested 12 distinct Groq credential IDs with minimal prompts across GPT-OSS-20B and GPT-OSS-120B. All returned HTTP 403 with `Access denied. Please check your network settings.`
- Execution 4169 sent an unauthenticated GET to `https://api.groq.com/openai/v1/models` from the n8n host. It also returned HTTP 403 from Cloudflare, with `cf-ray=a5598a889f5d6051-ARN`. No API key was sent in this test.
- Best-supported current diagnosis: the n8n outbound/Cloudflare path is rejecting requests before credential authentication. This is not a 429 rate-limit result. Compare the same unauthenticated URL from the user's local network; if local access produces an authentication challenge while n8n remains Cloudflare 403, investigate the n8n egress route.
- The isolated TEMP smoke workflow was restored to version `621c425d-4a92-46ae-a505-b1dd3ee73e88`, inactive, 14 nodes, with its original six credentials/models, no HTTP probe, and all six LLM branches enabled.
- Main `bale_crm 2` remains version `65ad1952-07cc-4bc5-8c46-d093f8be3237`, inactive, 70 nodes. T-461 candidate remains version `a058a1ce-b14f-4a5b-9ff7-5cfb0e813df9`, inactive, 15 nodes.
- No production workflow, customer data, Sheets, CRM, Qdrant, message sender, or real customer message was changed or used.

## 7. Next tasks

1. Complete T-465: compare local and n8n access to the no-auth Groq models endpoint, then record account/model permission and rate-limit settings after egress access is restored.
2. Complete T-466–T-467: add measured token, latency, error, retry and execution-overlap records per model node and credential.
3. Use the unassigned 14-credential pool in the capacity/role fit matrix. Do not add agent calls merely to consume idle credentials.
4. Select the smallest effective specialist topology under T-471; use conditional routing and compact role-specific projections.
5. Keep main inactive until isolated integration and Phase 1 release gates pass.
