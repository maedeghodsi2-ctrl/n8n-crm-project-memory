# NEXT ACTION — T-091 trace exact product-code evidence

## Verified live state
- Main workflow: bale_crm 2, ID 5JoiNHqrA5YFLnYS, versionId 01b2ab6a-0967-45e1-a712-7fa63cdce5f6, 71 nodes, inactive/unpublished, activeVersionId=null, triggerCount=0.
- All six Answer System model nodes use openai/gpt-oss-120b; Qwen is not used.
- TEMP Caller Test Trigger and TEMP Caller Test Input are disabled; the input is restored. Response Guard has no outgoing connection.
- T-088 currency propagation passed on mixed product+service execution 2287.
- T-089 product-only execution 2292 passed: product 1016 / battery 55Ah / 3,200,000 تومان / Inventory=5 / Guard=passed.
- T-090 execution 2301 passed: mixed-case Task Generator filter keys were canonicalized generically using domain-configured aliases; Service Lookup returned only IDs 2001 and 2002 for Peugeot 206, and the final answer used 250,000 تومان and 30 minutes with Guard=passed.
- Structured test report: backups/bale_crm_2_t089_t090_acceptance_2026-10-11.json.
- Final sanitized snapshot: backups/bale_crm_2_t090_filter_normalization_final_2026-10-11.json.

## T-091 objective — exact product model/code trace
A mixed test requested product code P-206-55, but the matching lookup record was Product_ID 1016, named “باتری 55 آمپر”, with description “باتری 55 آمپر مناسب پژو 206”; the exact code was not present in the source evidence passed to the answer. The answer properly disclosed that the code could not be verified.

1. Read the current Product source row for Product_ID 1016 and neighboring schema/column names using read-only access.
2. Inspect the Product Indexer metadata field list and stored point payload for 1016 to see whether a model/code field exists in source but is omitted from indexing, or is absent at source.
3. Inspect the live Product Lookup request/result for P-206-55 and distinguish semantic similarity from exact-code confirmation.
4. Record the evidence-backed root cause and decide the smallest fix. Do not create an unverified code mapping or write to Google Sheets/Qdrant without an explicit target and evidence.
5. Re-test the exact-code request and one normal product-only query; preserve the current working Toman and vehicle-filter behaviors.

## T-089/T-090 conclusions
- Currency propagation works for the current A001 pilot using the temporary تومان fallback; explicit row.price_currency_unit takes precedence. Other business IDs do not default to Toman. Google Sheets was not modified.
- Configured-filter key casing is now normalized generically. The T-090 service case returned two Peugeot 206 rows instead of five vehicles.
- Service evidence now includes the source Availability field when grounded availability is stated.
- Existing non-blocking disconnected Edit Fields warning remains.

## Guardrails
- Keep bale_crm 2 inactive/unpublished.
- Do not connect Response Guard to a send node or send Bale messages.
- No Google Sheets, Qdrant or CRM writes during read-only tracing / validation.
- Do not change Product Indexer's inline Gemini key or Qdrant auth/network/TLS.
- Do not store secrets in project files.
- If the temporary currency override is moved into Business_Config_Master.price_currency_unit, do so only after the exact column and target row are explicitly approved.

## Main workflow
https://desktop-60tp8ff.tail10f800.ts.net/workflow/5JoiNHqrA5YFLnYS
