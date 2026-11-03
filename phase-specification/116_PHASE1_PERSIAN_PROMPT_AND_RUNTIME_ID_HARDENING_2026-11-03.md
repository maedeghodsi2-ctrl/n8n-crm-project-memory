# Phase 1 Persian prompt quality and deterministic runtime IDs

**Date:** 2026-11-03  
**Scope:** Synthetic-only Persian LLM prompt evaluation and no-I/O extraction-envelope/merge contract hardening. No production workflow, Sheet, CRM, Qdrant, provider messaging or persistence write.

## 1. Groq reachability and credential findings

The network symptom is intermittent, and the credential paths do not behave identically:

- Dedicated `Groq - CRM Questions` credential, executions **3845** and earlier 3839: Groq returned HTTP 400 `organization_restricted` ("Organization has been restricted"). This is a provider/account organization restriction, not a token-per-minute response.
- `Customer State` credential, execution **3846**: same `organization_restricted` result.
- Separate `Groq account` credential, execution **3847**: the Groq Chat Model subnode succeeded, then the Agent request hit HTTP **429** with `rate_limit_exceeded`: GPT-OSS-120B, on_demand tier, **8,000 TPM** limit, 6,627 already used and 1,603 requested; response suggested retry after 1.725 seconds.
- The same separate credential subsequently completed isolated one-case inference successfully (P01, execution **3849**), but another two-case attempt (3850) received transient 403 network/access error. This supports intermittent network reachability plus distinct credential/org and TPM conditions; it does not establish a single global cause.
- Do not rotate keys or change main workflow credentials based on these observations. Never expose an API key in chat.

## 2. Persian extraction prompt results

Synthetic test workflow: `z2N88ZLolDp9z5N9`, six nodes, manual-only, inactive. Test calls used the separate `Groq account` credential temporarily and were restored afterward.

### Initial behavior results

- P01 vehicle model/year and oil-guidance need: PASS (3849).
- P02 customer-reported purchase + not delivered: initial behavioral miss (3851). The model wrote a request/need/order case but omitted the purchase event in `domain_interactions`.
- P03 open complaint/order issue: PASS (3852); assistant promise did not close the case.
- P04 explicit response tone and length preference: PASS (3853).
- P05 three-part Product/Inventory/Shipping request: PASS (3854).
- P06 praise event: PASS (3855).
- P07 vehicle correction 206→207: first inference attempt hit transient 403 (3856); retry passed and referenced the old fact ID (3858).
- P08 ambiguous "the other one" reference: PASS (3857).

### Prompt clarification and regression

Added a field-specific rule: an explicit customer statement that they bought/ordered/paid is a separate `purchase` interaction with both lifecycle and verification set to `customer_reported`; a delayed/non-arrival issue is a separate open case. Neither record may be promoted to source_verified or completed without authoritative evidence.

- P02 first retry 3859 hit transient 403; execution **3860** passed with both customer-reported purchase and separate open order issue.
- Regression batch **3861** passed P01–P04 (4/4).
- Regression batch **3862** passed P05–P08 (4/4).
- Thus all eight behavioral scenarios passed under the explicit purchase-vs-delivery clarification. These are synthetic prompt tests, not production acceptance.

### Final prompt hardening checks

Added instructions to keep human-readable text in the customer-message language and omit model-authored record IDs; the runtime owns IDs.

- P08 execution **3863**: Persian clarification question; no model-generated question ID; PASS.
- P02 execution **3864**: Persian case subject; purchase remains customer_reported; no model-generated IDs; PASS.
- P07 execution **3865**: correction carries only the exact existing `supersedes_fact_id`; no new model-generated fact ID; PASS.
- This final language/ID prompt revision was spot-checked on P02/P07/P08 only; a full eight-case regression under the final prompt revision remains open.

## 3. Synthetic candidate v0.7 — deterministic IDs

No-I/O harness: `bYak3Vn29dUg1oUA`, execution **3866**.

- Added deterministic runtime ID injection for facts, needs, preferences, requests, request parts, cases, open questions, domain interactions and feedback events.
- IDs are derived from trusted business/customer/turn scope plus stable item keys; exact matching IDs from trusted current state are preserved.
- Model-supplied IDs are overwritten. `supersedes_fact_id` is accepted only when it exists in the trusted current-state facts.
- Three new tests cover model-ID replacement, same-turn replay idempotency, and preservation of existing IDs / rejection of forged supersedes references.
- Execution **3866**: **56/56 cases / 131/131 assertions PASS_CANDIDATE**.
- No external I/O, LLM/provider calls, Sheets reads/writes, main-workflow changes, activation or publication. This is candidate-only evidence, not production validation.

## 4. Workflow restoration and scope

- Persian probe was restored to baseline version `fcedf595-ae54-4f73-92ae-207ddaf1d0dd`, six nodes, original eight-case synthetic fixture, `openai/gpt-oss-120b`, 1,800 max output tokens, dedicated `Groq - CRM Questions` credential; `active=false`, `activeVersionId=null`.
- Main `bale_crm 2` remains version `65ad1952-07cc-4bc5-8c46-d093f8be3237`, 70 nodes, inactive/unpublished, untouched.
- No real messages, provider sends/receives, customer data writes, Google Sheets/Qdrant I/O, or Phase 2/4 work.

## 5. Next actions

1. Resolve the dedicated Groq credential's `organization_restricted` condition with the authorized Groq organization owner/support, or explicitly approve a different credential for the intended runtime. The separate Groq account is usable at times but has an observed 8K TPM cap and intermittent 403s.
2. Reapply the purchase-vs-delivery, language-preservation and runtime-ID prompt rules to the isolated test workflow, then run the full eight-case regression under that final prompt version.
3. Wire the tested deterministic ID injector into a production-shaped, still-isolated adapter only after confirming trusted current state is supplied to the validator. Keep main workflow untouched until explicit integration authorization.
4. Finish physical mapping and persistence/concurrency design before any Sheet write. No activation/publication, real send/receive, Phase 2 or Phase 4.


## Final strict-prompt regression completed — 2026-11-03

The final prompt revision combines the three corrections: (1) purchase-report event separate from delivery case, (2) preserve the customer's source language for human-readable values, and (3) omit model-generated record IDs, leaving IDs to deterministic runtime code.

- Execution **3867** passed P01–P04 (4/4): vehicle model/year and oil-guidance request; customer-reported purchase separated from open delivery case; complaint remains open; explicit response tone/length preferences.
- Execution **3868** passed P05–P08 (4/4): all three request parts preserved; praise feedback; vehicle correction includes only trusted `supersedes_fact_id`; ambiguous reference produces a Persian clarification question.
- All eight passed structured-output parse, root/delta contract, trusted source refs, no forbidden fields and expected behavior. Human-readable strings stayed Persian where generated; model-authored IDs were omitted. The deterministic v0.7 validator adds IDs.
- These are synthetic Groq prompt-quality results executed with the separate `Groq account` credential. Do not attribute them to the dedicated `Groq - CRM Questions` credential, which earlier returned `organization_restricted`.
- After testing, the Persian workflow was restored to baseline version **2ef6ceed-4837-44f4-820e-2f129e7c0609**, 6 nodes, 8 cases, dedicated credential `Groq - CRM Questions`, GPT-OSS-120B, maxTokens 1800, inactive/unpublished.
- Candidate v0.7 remains version **675f5f01-1dd8-4110-b751-43c2eb43db28**, 2 nodes, inactive/unpublished, 56/56 cases / 131/131 assertions PASS_CANDIDATE (execution 3866).
- Main `bale_crm 2` remains version **65ad1952-07cc-4bc5-8c46-d093f8be3237**, 70 nodes, inactive/unpublished, unchanged.

### Status change
The final strict prompt regression is now **CLOSED (8/8 synthetic cases)**. The dedicated credential's organization restriction, production-shaped runtime integration, physical mapping, and persistence/concurrency design remain OPEN. No Sheet/provider I/O, main workflow execution, activation/publication, Phase 2 or Phase 4.
