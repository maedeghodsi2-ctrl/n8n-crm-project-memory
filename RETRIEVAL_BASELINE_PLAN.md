# Retrieval Foundation — Bounded Test Plan

## Goal
Reach a trustworthy first baseline for current capabilities, before adding response generation. Test only things Qdrant/current adapters can reasonably do today; defer advanced relational/sorting needs to a later SQL phase.

## Work blocks

### Block A — source/index integrity (read only)
- Establish authoritative Service tab row count and Service_ID set.
- For each expected Service_ID, perform direct ID lookup and verify Service_ID, Name, Car, Category, Specification, Price, Duration and Availability against the source.
- Record source count, ID read-back count, and actual payload equality separately.
- Reuse prior Product evidence: all Product_ID 1001–1020 were read back and a brand=Castrol exact search returned 1004, 1005, 1008, 1009. Re-run only if new evidence contradicts it.

### Block B — product semantic retrieval (no exact filters)
Use actual natural-language queries with empty filters and log returned IDs plus rank:
1. «برای پژو 206 روغن موتور می‌خوام» — relevant set from current source: oil records for 206 (expected to prioritize 1001, 1004, 1005, 1006).
2. «فیلتر هوا برای پژو 405» — target 1013.
3. «باتری مناسب پراید» — target 1018.
4. «لنت ترمز جلو پژو 207» — target 1020.
5. «محصولات کاسترول» — relevant set 1004, 1005, 1008, 1009, judged by rank; because filters are empty, do not require an exact four-result count.
6. «برای سمند چه روغنی دارید؟» — target 1010.
For each query, capture top 10, mark relevant/irrelevant and verify no required source record is missing from the index. First diagnose; no prompt/embedding/top-k edits until a repeatable miss is isolated.

### Block C — exact filters / ranges (only supported operations)
- Exact product brand Castrol: expected IDs 1004, 1005, 1008, 1009.
- Product exact ID 1009: exactly ID 1009; verify price/inventory/brand/car.
- Product category + car: choose an unambiguous source combination and compare expected set.
- Numeric price range using the gateway's existing min/max aliases: verify every result obeys boundaries.
- Exact Service_ID, plus category + car + specification (known prior PASS: Service_ID 2002 for Peugeot 206 / 10W40).
- At least one service exact filter with a zero-match expectation, to verify hard filters are not weakened.
Do not test or implement SQL-only ordering/relational behavior in this block.

### Block D — generic planning / routing
Representative natural language:
- product request,
- service request,
- independent CRM history request (re-use Execution 2026 PASS),
- historical product/service reference (path can be evaluated, but identity correctness waits for realistic CRM records),
- short contextual follow-up if the saved conversation context resolves it,
- casual message (should not trigger retrieval).
Check route, selected domains, required/optional tasks, approved filters and final retrieval request. Do not count answer quality as a retrieval result.

### Block E — per-agent input / token budget audit
Read current prompt templates and inspect actual rendered inputs/outputs for the same scenarios above. For each LLM node record:
- decision that node must make;
- input fields it actually uses;
- currently received fields/size;
- candidate removals or compact projections;
- risk of losing useful context;
- one change and same-case retest if there is a demonstrated waste or TPM failure.
Potential nodes: Request Validator, Planner Agent, Task Generator Agent, CRM Dependency Check Agent, Product/Service/CRM Query Builders, CRM Assist Query Builder, Resolution Agent.
Important historical principle: do not run three searches plus three extra LLM analyses merely to resolve a filter; deterministic field-to-payload mapping should remain code/config where possible. A historical discussion explicitly warned against sending full customer context, all recent turns, business goals, indexer configs, and relation rules to a CRM query builder that only creates a CRM lookup.

## Acceptance / stop conditions
- No false positives in exact filters.
- Service index coverage verified against the entire authoritative source.
- Semantic test set has an explicit expected relevant set and recorded ranks; failures have isolated causes (missing source point, stale payload, bad embedding/document, query representation/ranking, or caller/parser issue).
- Token/TPM failures either reduced with a demonstrated input improvement or logged as provider quota, not confused with logic failure.
- No workflow publish, outbound message, or live data write.
- Completion report distinguishes PASS / PARTIAL / BLOCKED / NOT TESTED and lists what was not tested.


## Live progress as of 2026-10-11 (reuse existing executions)
- [x] Product source/index coverage: Product_IDs 1001–1020 independently read back in earlier documented tests.
- [x] Service source/index coverage: Service_IDs 2001–2050, 50/50 source-to-index parity, zero field mismatch (Execution 2102).
- [x] Product exact-filter smoke: query plus car/category/brand gives IDs 1004 and 1005 only (Execution 2153).
- [x] Service exact-filter smoke: car/category/related_product gives IDs 2002 and 2001 only (Execution 2147).
- [x] At least one no-filter product semantic query assessed (Execution 2152): useful candidates ranked first, but weak cross-constraint precision lower in top 10.
- [x] At least one no-filter service paraphrase assessed (Execution 2145): desired services rank first, but related services and other cars also enter top 10.
- [~] Caller/task-builder propagation: not currently validated; Execution 2151 had stale-looking Edit Fields output and a Planner provider rate-limit error. Needs resolution of input/pin state before changing prompts.
- [ ] Continue no-filter semantic queries for distinct product intents and evaluate rank against source truth; only then decide whether any embedding/text/top-k adjustment is justified.
- [ ] Inspect actual request payloads for the few LLM nodes that matter, then adjust one input projection at a time with a usable live test. Keep useful follow-up context; do not blindly remove customer context.
- [ ] Final acceptance report + proper restore-capable backup before the Answer System phase. The new JSON created this session is a sanitized reference snapshot, not a native restore guarantee.

- [ ] Run the no-filter product query «لنت ترمز جلو پژو 207» next; do not mark complete before reading execution output.

- [x] No-filter product query «لنت ترمز جلو پژو 207» (Execution 2156): target 1020 ranked #1, score .91259; similar vehicle-specific record 1019 ranked #2.

- [x] No-filter product query «برای سمند چه روغنی دارید؟» (Execution 2157): target 1010 ranked #1, score .83550; oils for other cars followed closely, supporting the need for exact filters for explicit vehicle constraints.

- [x] No-filter product query «روغن موتور برای پژو 206» (Execution 2158): 1001, 1006, 1004, 1005 occupy ranks 1–4, scores .83114, .80530, .80327, .80184.

- [x] Numeric price range (Execution 2159): min_price=1,000,000 / max_price=1,300,000 generated Qdrant Price range filters and returned only IDs 1006 (1,180,000) and 1005 (1,250,000), count=2.

- [x] Direct product ID filter (Execution 2160): Product_ID=1009 returns exactly one row with expected car/brand/price/inventory; qdrant_filter uses metadata.Product_ID exact match.

- [x] Numeric inventory range (Execution 2161): min_inventory=10/max_inventory=20 generated metadata.Inventory range and returned 10 IDs, all with inventory 10–20; no out-of-range values.
