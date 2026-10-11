# NEXT ACTION — T-089 final single-domain Answer System acceptance

## Verified live state
- Main workflow: `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`, versionId `c68f8bff-dcc9-42b4-a5cf-957eab3939ec`, 71 nodes, inactive/unpublished, `activeVersionId=null`, `triggerCount=0`.
- All six Answer System model nodes use `openai/gpt-oss-120b`; Qwen is not used.
- TEMP Caller Test Trigger and TEMP Caller Test Input are disabled; input has been restored. Response Guard has no outgoing connection.
- Latest test: T-088 / Execution 2287, completed successfully through Response Guard. Currency formatting passed for the current pilot business. Output answer status was `clarification_required` because the CRM prioritizer approved one current question.
- T-088 report: `backups/bale_crm_2_t088_currency_test_2026-10-11.json`.
- Final sanitized workflow snapshot: `backups/bale_crm_2_t088_currency_final_2026-10-11.json`.

## T-088 result
- Current pilot `business_id=A001` uses `price_currency_unit="تومان"` as a temporary workflow-level override. An explicit `row.price_currency_unit` has precedence. Other businesses do not default to Toman.
- Live mixed product/service execution 2287 passed currency checks: product price 3,200,000 and service price 250,000 were formatted with تومان; no currency-unresolved diagnostic remained; Guard status was `passed`.
- Execution 2282 failed the currency acceptance criteria despite n8n execution success; it exposed currency being dropped in response planning. The missing propagation points and a second Guard check were fixed and retested in 2287.
- Separate limitation: retrieved product record 1016 is “باتری 55 آمپر” and does not contain the exact requested code `P-206-55`. The reply disclosed that the exact code could not be verified. This remains a catalog/evidence issue, not a currency issue.
- No Google Sheets/Qdrant/CRM writes, outbound messages or workflow publication occurred. Product Indexer Gemini key and Qdrant security/network/TLS settings remain untouched.
- Existing non-blocking disconnected `Edit Fields` warning remains.

## One next action
Complete T-089: run two draft-only live acceptance cases separately—(1) product-only price/inventory, (2) service-only price/availability/duration. Verify that configured prices consistently include تومان, absent fields are disclosed without invention, evidence IDs match the answer, and Guard status reflects only real limitations. Save results and restore/disable temporary caller nodes after each test.

## Guardrails
- Keep `bale_crm 2` inactive/unpublished.
- Never connect Response Guard to a send node during validation; do not send Bale messages.
- No Google Sheets, Qdrant or CRM writes during acceptance tests.
- Do not change Product Indexer's inline Gemini key or Qdrant auth/network/TLS.
- If the currency unit for A001 is moved into `Business_Config_Master.price_currency_unit`, do so only after the exact column/row write is explicitly approved. The current temporary override keeps that sheet unchanged.
- Do not store secrets in project files.

## Main workflow
https://desktop-60tp8ff.tail10f800.ts.net/workflow/5JoiNHqrA5YFLnYS
