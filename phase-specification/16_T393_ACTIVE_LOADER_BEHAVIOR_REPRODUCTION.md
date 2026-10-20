# T-393 — Active loader behavior reproduction (synthetic, no I/O)

**Status:** PREPARED / NOT EXECUTED  
**Workflow:** CRM — Active Loader Behavior Reproduction (Synthetic, No I/O)  
**ID:** zq98yBnqpyG2hLv1  
**Version:** bf3a1cf7-6d92-4687-b42f-4634b465a858  
**Source:** exact JavaScript from Default Data Loader1 in the active Product Indexer version 38f32a65-5c5e-456c-b565-893d197fc7e6, read-only copied into a Code node (7,537 characters).

## Boundary and preflight
Harness read-back confirms active=false, activeVersionId=null, four nodes (Manual Trigger + 3 Code), no HTTP, Webhook, Sheets, DataTable, Qdrant, CRM or sender node, and no prior executions. The active Product Indexer itself is not executed or modified.

## Cases — expected 4 cases / 24 assertions
1. LOADER-01_MISSING_MODE: synthetic product-shaped input without mode/operation. Reproduce whether current code emits operation=index.
2. LOADER-02_UNSUPPORTED_MODE: mode=lookup. Reproduce whether current code emits operation=index.
3. LOADER-03_PRODUCT_SEARCH: explicit mode=search; expected operation=search, domain=product, collection=products.
4. LOADER-04_SERVICE_SEARCH: explicit mode=search and domain=service; expected operation=search, domain=service, collection=services.

Each case checks output presence, operation, domain, collection, no external I/O, plus either fail-open reproduction (cases 1–2) or valid-search behavior (cases 3–4).

## Run protocol
Re-read the harness and active source version before test; stop if either differs. Use prepare_test_pin_data and test_workflow on this harness only, trigger name Run Active Loader Behavior Reproduction, pin the Manual Trigger only. Inspect Verify Active Loader Behavior output; do not judge by execution status alone. Re-read the harness after test, preserve actual execution and assertion details in a JSON evidence file, update TEST_INDEX/SESSION_LOG/CURRENT_STATE/NEXT_ACTION/SESSION_COORDINATION, and read back.

## Interpretation
A pass reproduces the current active loader's payload behavior in-memory; it does not call or fix the active workflow. If missing/unsupported mode produces index payload, INDEX-001 remains a HIGH/open fail-closed risk. No Product Indexer endpoint, live mode=index request, HTTP Qdrant1 PUT, or write is allowed in T-393.
