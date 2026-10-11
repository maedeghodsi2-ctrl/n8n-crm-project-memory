# NEXT ACTION — finish T-087 currency configuration

## Verified live state
- Main workflow: `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`, versionId `40a6c881-8b3f-4cf2-9603-48fe1de6950e`, 71 nodes, `active=false`, `activeVersionId=null`, `triggerCount=0`.
- All six answer-system model nodes use `openai/gpt-oss-120b`; Qwen is not used.
- All temporary T-087 nodes were removed after the tests. `TEMP Caller Test Trigger` and `TEMP Caller Test Input` remain disabled. `Response Guard` has no outgoing connection.
- Final runtime regression after the latest Response Guard change: Execution 2281, success to Response Guard. No Google Sheets, Qdrant, CRM, lookup, HTTP, or send nodes were on the synthetic branch. No data writes or outbound sends occurred.
- Sanitized final snapshot: `backups/bale_crm_2_t087_final_2026-10-11.json`. Full T-087 edge-case report: `backups/bale_crm_2_t087_edge_cases_2026-10-11.json`.

## T-087 edge-case results
- Product records with numeric prices but absent/null inventory: no made-up stock status; inventory remains unresolved.
- Product Inventory=0: answer correctly said zero/out of stock because the source explicitly held `Inventory: 0`.
- Product quality comparison without quality evidence: no quality ranking asserted.
- Missing currency unit: prices are displayed without appending Toman/Rial; Guard marks `price_currency_unit` unresolved and response `partial/review_required`.
- Service record missing Price/Availability: Guard removes unsupported “service is available” wording and records price/booking as unresolved.
- `empty`, `error`, `partial`, and `missing_result` now lead to distinguishable disclosure; deferred questions remain unasked when `ask_now=null`.
- Execution 2281 retested the last Guard change. Remaining limitations: synthetic coverage is not exhaustive, and there are only one or a few runs per scenario.

## Required user input before currency work
The source rows and business configuration contain numeric Price values but do not declare a canonical currency unit. **Do not assume Toman or Rial.** Tell the user that current price-bearing replies correctly stay `partial/review_required` until the unit is explicit.

After the user confirms the actual unit:
1. Read the relevant business config and product/service price rows before writing anything.
2. If the same unit applies to every price in a business, add a business-level `price_currency_unit` setting and propagate it through `Build Business Profile`, `Knowledge Builder`, `Build Answer Context`, and the response writer/guard. If product and service prices use different units, the field needs to be recorded per domain/record instead.
3. Do not write a Google Sheet unless the user has explicitly confirmed the unit and exact target field/column/rows.
4. Re-run the final mixed product+service test and check the Guard no longer asks for currency review when metadata is present and correct.
5. Keep the main workflow inactive/unpublished; no send path, no CRM/Sheet/Qdrant writes during validation.

## Guardrails
- Do not publish/activate `bale_crm 2`.
- Do not connect `Response Guard` to a send node, send Bale messages, or write to Google Sheets, Qdrant or CRM during testing.
- User explicitly asked not to change Product Indexer's inline Gemini API key or Qdrant auth/network/TLS settings. Leave untouched.
- Product Indexer's separate draft-vs-active mismatch and webhook configuration are out of scope.
- Secrets must not be pasted in chat or stored in project checkpoints.
- Existing non-blocking disconnected `Edit Fields` warning remains.

## Main workflow
https://desktop-60tp8ff.tail10f800.ts.net/workflow/5JoiNHqrA5YFLnYS
