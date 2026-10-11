# NEXT ACTION — T-095 audit Answer System input projection and size

## Verified live state
- Main workflow: bale_crm 2, ID 5JoiNHqrA5YFLnYS, versionId ae943831-65da-4f32-b73a-312554b8c61c, 71 nodes, inactive/unpublished, activeVersionId=null, triggerCount=0.
- All six Answer System model nodes use openai/gpt-oss-120b; Qwen is not used.
- TEMP Caller Test Trigger and TEMP Caller Test Input are disabled; input restored. Temporary source-read nodes are removed and the separate read-only helper workflow is archived. Response Guard has no outgoing connection.
- T-088 currency propagation passed on mixed-domain Execution 2287; T-089 product-only Execution 2292 passed; T-090 configured filter alias normalization Execution 2301 passed; T-093 normal product Execution 2317 passed; T-094 mixed product/service Execution 2321 passed.
- T-092 exact-code safeguard Execution 2314 marks P-206-55 partial/unresolved when source does not contain it, rewrites unsupported exact-match wording, and downgrades the corresponding CRM memory candidate to mentioned.
- Final sanitized snapshot: backups/bale_crm_2_t093_identifier_guard_final_2026-10-11.json.
- T-091–T-094 report: backups/bale_crm_2_t091_t094_source_and_guard_acceptance_2026-10-11.json.

## T-095 objective
Audit the actual input shape and approximate character volume of:
1. Customer State & Style Analyst
2. CRM Question Prioritizer
3. Product Evidence Analyst (when product is requested)
4. Service Evidence Analyst (when service is requested)
5. Response Strategy Agent
6. Response Writer Agent

## Procedure
1. Read node prompts and deterministic projection nodes; trace which source fields each role truly needs.
2. Use execution 2321 as the mixed-domain real-draft sample. Measure projected JSON character counts per role (character counts are proxies, not exact tokens) and identify repeated or unrelated context.
3. Do not remove role-critical facts, source evidence, current/deferred CRM questions, currency, coverage/error status or domain identifiers. An absent domain should receive a minimal skip object rather than the unrelated full dataset.
4. If a change is justified, back up the current inactive draft; change one projection at a time, validate and rerun the same mixed test.
5. Preserve current Toman formatting, exact-code uncertainty disclosure, service vehicle filters and evidence checks.

## Known source/schema limitation
- Product row 1016 contains only Product_ID, Name, Category, Price, Inventory, Brand, Car and Description. Source lacks a product/SKU/model-code field.
- Active Product Indexer metadata likewise lacks SKU/Product_Code/Model_Code. P-206-55 was not provided by the source. Do not invent it or change the Sheet until an authoritative mapping and target field exist.
- Product Indexer’s active-vs-draft mismatch and webhook configuration remain out of scope.

## Guardrails
- Keep bale_crm 2 inactive/unpublished.
- Do not connect Response Guard to a send node or send Bale messages.
- No Google Sheets, Qdrant or CRM writes during acceptance tests.
- Do not change Product Indexer’s inline Gemini key or Qdrant auth/network/TLS.
- Do not store secrets in project files.
- Toman remains a temporary workflow-level fallback only for business A001; explicit source price_currency_unit wins.

## Main workflow
https://desktop-60tp8ff.tail10f800.ts.net/workflow/5JoiNHqrA5YFLnYS
