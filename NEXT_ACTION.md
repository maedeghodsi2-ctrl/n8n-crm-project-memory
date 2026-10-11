# NEXT ACTION — T-087: define price currency and finish edge-case checks

## Latest live workflow state
- Main workflow: `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`, versionId `0a629870-85a9-4a0c-931b-6a2e44b8c975`, 71 nodes, `active=false`, `activeVersionId=null`, `triggerCount=0`.
- All six Answer System model nodes currently use `openai/gpt-oss-120b`; Qwen is not used.
- All six dedicated Groq credentials passed the individual smoke test in Execution 2234. The role-by-role comparison Execution 2248 was 12/12 successful and favored 120B for cleaner structured answer behavior in the tested cases, but remains a qualitative one-pass benchmark.
- T-086 integration runs: 2235, 2238, 2249, 2252; latest run 2252 completed successfully through Response Guard. Product and service retrieval both returned complete evidence, all answer roles executed, and evidence IDs were checked.
- Final sanitized snapshot: `backups/bale_crm_2_t086_final_2026-10-11.json`. Model/credential/test report: `backups/bale_crm_2_groq_model_selection_2026-10-11.json`.
- Two TEMP caller nodes are disabled and the input was restored to the service-only example. There is no outgoing main connection from `Response Guard`. No outbound send or business-data write occurred.

## Immediate blocker: price currency is not specified
Observed source rows and `Business_Config_Master` currently provide numeric product/service `Price` values but no canonical currency-unit field. The assistant must not guess “تومان” or “ریال”. The deterministic Response Guard now correctly sets price-bearing answers to `answer_status=partial` and `guard.status=review_required` with diagnostic `currency_unit_unspecified_in_source`.

### T-087 plan
1. Confirm the canonical currency unit with the user/business owner; do not assume from magnitude or local convention.
2. After confirmation, choose a source-of-truth field (prefer a business-level `price_currency_unit` setting if every price in that business uses one currency; otherwise store currency beside each price in product/service records).
3. Read the configuration/rows first; do not write the Google Sheet until the user has supplied/confirmed the unit and the exact field/target is clear.
4. Propagate the explicit currency metadata into `Build Business Profile` and the Response Writer context so the Guard can validate rather than guess.
5. Re-run an equivalent mixed product/service request and verify displayed units are correct; Guard should no longer require currency review when unit is present.
6. Test edge cases (with mock/pinned data or test-only rows):
   - `ask_now=null`: no question in the reply even if deferred candidates exist.
   - Product inventory absent/null/0: no “in stock” claim.
   - Retrieval empty vs error vs missing/partial: status and customer disclosure remain distinct.
   - Product-only and service-only inputs: unused evidence branch is skipped and every explicit sub-question is covered.
   - Unsupported product/service quality comparison: removed/flagged; no source evidence means no recommendation that one grade is superior.
   - Evidence IDs remain backed by returned test records.
7. Record execution IDs and update this file, `CURRENT_STATE.md`, `TEST_INDEX.md`, and append evidence to `SESSION_LOG.md`.

## Model recommendation
- Keep `openai/gpt-oss-120b` across the six roles for now because the user prefers it and the latest six-role controlled smoke comparison found cleaner structured outputs in the tested cases. This is a provisional recommendation, not proof that 120B universally beats 20B.
- Official Groq catalog currently lists 120B at about half the throughput and twice the input/output price of 20B. If cost becomes the priority, re-evaluate lightweight roles such as Customer State with representative production-shaped tests before switching down.
- Do not bring Qwen back into the main workflow unless the user changes preference or later evidence supports it.

## Hard guardrails
- Keep `bale_crm 2` inactive/unpublished. Do not call `publish_workflow` or activate it.
- Do not connect `Response Guard` to a send node, send any Bale message, or write to Google Sheets, Qdrant or CRM during testing.
- User explicitly said not to change the Product Indexer's inline Gemini API key and not to change Qdrant authentication/network/TLS settings. Leave these untouched unless the user revises that instruction.
- Product Indexer’s separate draft-vs-active mismatch and webhook configuration are out of T-087 scope.
- No secrets in chat or checkpoints.
- Existing nonblocking disconnected `Edit Fields` warning remains; do not change it incidentally.

## Key workflows
- Main draft: https://desktop-60tp8ff.tail10f800.ts.net/workflow/5JoiNHqrA5YFLnYS
- Credential smoke workflow (inactive/manual-only): https://desktop-60tp8ff.tail10f800.ts.net/workflow/lTrzpy8mTuNLvcxP
- Older model smoke test (inactive/manual-only): https://desktop-60tp8ff.tail10f800.ts.net/workflow/vmGkabR135pTgfPi
