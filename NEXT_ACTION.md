# NEXT ACTION — T-095 audit Answer System input projections

## Verified current state
- recorded_at_utc: 2026-10-11T16:52:05.585Z
- recorded_at_local: 2026-10-11T19:52:05.585+03:00 Europe/Helsinki
- Main workflow: `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`, versionId `629926f7-2822-44bf-8270-9d2f4c8b0730`, 71 nodes, inactive/unpublished, activeVersionId=null, triggerCount=0.
- TEMP Caller Test Trigger/Input disabled; Input restored to `تعویض روغن موتور برای پژو 206`. Temporary source-read nodes removed; temporary source-reader helper archived; Response Guard has no outgoing connection. No execution is running.
- Product price unit for pilot business A001 remains تومان through the existing temporary fallback; no business configuration sheet was written.

## Closed identifier issue — do not restart from scratch
- T-091 source read Execution 2304 directly confirmed 20 Product rows and headers: Product_ID, Name, Category, Price, Inventory, Brand, Car, Description. No SKU/Product_Code/Model_Code field exists.
- Product_ID 1016 is battery 55Ah for Peugeot 206, Brand=سپاهان, Price=3,200,000, Inventory=5. Exact code P-206-55 is not supported by the source; no mapping was invented.
- T-092 final exact-code test Execution 2346 passed the safe-response acceptance: the final answer preserves greeting, calls Product_ID 1016 a similar catalog record, includes price/inventory once, says P-206-55 is not confirmed, and is `partial` / `review_required`.
- T-093 Execution 2317 and T-094 Execution 2321 passed within their scope; mixed-case filter correction still returns only Peugeot 206 service IDs 2001/2002.

## T-095 objective
Audit each Answer System LLM Agent's role-specific input projection based on the already successful mixed-domain Execution 2321. Agents to inspect: Customer State & Style Analyst, CRM Question Prioritizer, Product Evidence Analyst, Service Evidence Analyst, Response Strategy Agent, Response Writer Agent.

1. Read execution 2321 node input/output payloads only for those six roles and their immediate context-builder nodes.
2. Measure rendered input/context size using character count only when the provider's actual token usage is unavailable; label it explicitly as a character-count proxy.
3. Identify duplicated or irrelevant fields versus fields required for that role. Do not remove evidence IDs/fields, retrieval status/coverage, configured currency, customer active-case/question state, or approved `ask_now`.
4. First deliver a read-only audit table with node name, relevant input sections, repeated/irrelevant sections, character count proxy and proposed minimal change. Do not implement changes until one concrete redundant projection is evidenced.
5. If a projection change is justified, back up the live draft, change one projection only, run one controlled mixed-domain regression, compare before/after character proxy and outputs, and preserve evidence/coverage/currency/question behavior.
6. Update CURRENT_STATE, TEST_INDEX, SESSION_LOG, NEXT_ACTION and SESSION_COORDINATION after results; read back each changed file.

## Guardrails
- Do not publish or activate `bale_crm 2`; do not connect Response Guard to a send node or send Bale messages.
- No Google Sheets/Qdrant/CRM writes during context audit.
- Do not change Product Indexer's inline Gemini key or Qdrant auth/network/TLS.
- Do not infer or write a product code mapping. A real P-206-55 source field requires an owner-approved schema/data change outside the current audit.

## References
- Mixed-domain baseline: Execution 2321 (T-094).
- Exact-code final regression: Execution 2346 (T-092 refinement).
- Source/schema report: `backups/bale_crm_2_t091_t094_source_and_guard_acceptance_2026-10-11.json`.
- Current workflow: https://desktop-60tp8ff.tail10f800.ts.net/workflow/5JoiNHqrA5YFLnYS
