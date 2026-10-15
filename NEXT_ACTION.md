# NEXT ACTION — T-282: exact structured-filter matrix using pinned retrieval responses

## Latest verified checkpoint

T-277 PASS, 35/35 across existing Executions 2602–2604, with post-cleanup parity confirmed. T-278 is BLOCKED for end-to-end additional-domain genericity: T-256 / Execution 2568 proves only terminal Enforcer alias mapping on a synthetic `policy_catalog` fixture. The read-only inventory found no existing non-Product/Service retrieval/index adapter; Product Indexer accepts product/service only. Evidence: `backups/bale_crm_2_t278_domain_adapter_inventory_2026-10-15.json`. Do not create a new adapter.

## Objective — Retrieval Baseline area C; Answer System gate 12

Test the existing Product Indexer’s query-filter construction in test mode with all HTTP nodes pinned. Do not modify or publish this active workflow, and ensure no HTTP request reaches the network.

## First action

Call `prepare_test_pin_data` for Product Indexer `HWl3w4iMas70Owsq`, then provide pin data for every trigger and HTTP Request node. Use the public query-only triggers `Product Search Webhook` and `Service Search Webhook`. Assert from raw runData that `Default Data Loader1` emitted the exact expected `filters` and `qdrant_filter.must` before the pinned Qdrant result is consumed.

## Test cases / Definition of Done

- Product: exact brand + category.
- Product: vehicle + numeric Price range aliases.
- Product: Product_ID string normalization + Inventory minimum.
- Service: exact vehicle + category.
- Service: aliases `model`, `service_type` and `related_product`.
- Service: exact `model`, `specification` and `availability`.
- Valid exact-filter no-match control with a pinned empty Qdrant result; confirm no broadening and parser count=0.
- Negative unsupported-domain control on the Product Search route; it must fail closed before HTTP.
- For every test, save raw execution and independent assertions. Pin HTTP Gemini, Qdrant search, Qdrant upsert, and all other HTTP nodes; never send a request live.
- Limitation: these runs prove query-builder/parser contracts only, not live Qdrant matching, ranking, or freshness.
