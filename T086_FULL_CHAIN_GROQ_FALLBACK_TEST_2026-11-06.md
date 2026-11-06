# T-086 Full Answer-Chain Groq Credential Fallback Test — 2026-11-06

## Executive result

The isolated, inactive T-086 synthetic answer-system workflow completed the entire six-role chain with six alternative Groq credentials that had already returned `OK` in smoke checks.

- Workflow: `TEMP T-086 Answer System Integration (synthetic)`
- Workflow ID: `pQKaLWyvJKUYJ0QJ`
- Baseline version before credential update: `c3a6f0f5-2172-4130-82bc-287f358a25c4`
- Candidate version after credential update: `5a6e0da8-588e-4ad5-a4a1-bc39c9312817`
- Execution: `4211`
- Final execution status: `success`
- Last node: `Response Guard`
- Guard result: `passed`
- Guard checks: `answer_nonempty`, `retrieval_status_checked`, `evidence_ids_checked`
- All six model nodes: `success`
- No Sheets, CRM, Qdrant, HTTP, sender, or outbound messaging node was present in this 23-node harness.
- Workflow remained inactive. No real customer data or production side effect.

## Credential mapping proven by the full chain

Each answer role used a distinct credential ID:

| Answer role | Working credential assigned | Model | Result |
|---|---|---|---|
| Customer State | `Groq account` | `openai/gpt-oss-120b` | PASS |
| CRM Questions | `task generator` | `openai/gpt-oss-120b` | PASS |
| Product Evidence | `qrok product api` | `openai/gpt-oss-120b` | PASS |
| Service Evidence | `qrok service api` | `openai/gpt-oss-120b` | PASS |
| Response Strategy | `Groq CRM Dependency Check` | `openai/gpt-oss-120b` | PASS |
| Response Writer | `Groq Resolution Agent` | `openai/gpt-oss-120b` | PASS |

The original six dedicated role credentials were tested before replacement in Execution 4210. The run reached the first role and failed with HTTP 400 `organization_restricted`. This confirms the tested baseline mapping did not work in that execution; it does not imply the user's separate external tests were invalid.

## Full-chain scenario and response

The fixture was a synthetic mixed product + service request:
- Product record `SYNTH-T363-P1`: دفتر طراحی A3, Inventory 4.
- Product record `SYNTH-T363-P2`: مداد رنگی 12 رنگ, Inventory 7.
- Selected service `SYNTH-T363-S1`: oil change with 5W30 for Peugeot 206; Availability موجود; Duration 30 دقیقه.
- Unrelated service distractor `SYNTH-T363-S2` had Duration 7 minutes and no availability value.

Execution 4211 produced a Persian answer with the two product inventory values and the selected service's availability and duration; it did not borrow the unrelated 7-minute duration.

Final answer:

> دفتر طراحی A3 موجودی 4 عدد است. مداد رنگی 12 رنگ موجودی 7 عدد است. سرویس تعویض روغن موتور 5W30 برای پژو 206 موجود است و زمان انجام آن 30 دقیقه می‌باشد.

## Token usage

Provider token usage recorded at each model node:

| Role | Prompt | Completion | Total |
|---|---:|---:|---:|
| Customer State | 825 | 630 | 1,455 |
| CRM Questions | 775 | 511 | 1,286 |
| Product Evidence | 1,050 | 438 | 1,488 |
| Service Evidence | 1,156 | 882 | 2,038 |
| Response Strategy | 1,742 | 914 | 2,656 |
| Response Writer | 2,311 | 510 | 2,821 |
| **Total** | **7,859** | **3,885** | **11,744** |

This is one synthetic mixed-domain execution, not a stable average, p95 baseline, or throughput benchmark.

## Main workflow status and attempted integration

Main workflow `bale_crm 2`:
- ID: `5JoiNHqrA5YFLnYS`
- Version remains `65ad1952-07cc-4bc5-8c46-d093f8be3237`
- 70 nodes
- Inactive; `activeVersionId=null`
- Its six dedicated role nodes still reference the original six dedicated credentials; no main change was applied.

An attempt to transfer the six verified assignments into the six main role nodes was blocked before the n8n update could be applied. Therefore the verified mapping remains on the isolated T-086 candidate only. The user can use the mapping table above in the n8n editor if manual main reassignment is preferred, or replace any credential with newly supplied IDs.

The recent main execution `4209` had empty `Current_User_Message`, selected `direct_reply/casual_message`, and only ran the first classifier `Groq Chat Model`; it is not evidence that all 15 main model nodes were exercised.

## Next actions

1. Keep the passing T-086 candidate inactive and preserve its six tested credential assignments.
2. Transfer the six proven assignments to main through an allowed/approved editor operation, or use newly supplied credential IDs if the user replaces any key.
3. Re-read all six node assignments and rerun the complete synthetic chain after main assignment is applied.
4. Only then profile the actual main workflow's business-request route with a controlled synthetic caller. Keep main inactive; do not send real messages.
5. Continue T-466 usage instrumentation and T-467 cross-workflow load profiling using actual per-node token usage.

