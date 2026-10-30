## Latest checkpoint — T-427 PASS; R-276 caller boundary next (2026-10-30)

- T-427 accepted execution 3446: 10/10 cases, 31/31 assertions PASS. Candidate RL7VQ8TB6ewSoQAs, version 07d2ae58-61e5-4c54-9b72-5c5bda13051f, 4 nodes, inactive/unpublished, no credentials/I/O.
- Execution 3445 is excluded due an off-by-one CRM_Final fixture issue discovered by output inspection; fixture and assertions were corrected before accepted execution 3446.
- Covers 58-column positional map, preservation of duplicates, raw AD/BD/BE handling, identity tuple isolation and fail-closed missing/invalid/ambiguous cases, five prior completed exchanges + separate current inbound, 49-column CRM_Final event/snapshot split, and invalid physical row width.
- Details: [spec 84](phase-specification/84_T427_CUSTOMER_STATE_POSITIONAL_ADAPTER_2026-10-30.md); graph backup [here](backups/t427_customer_state_positional_adapter_graph_2026-10-30.json).
- This is synthetic contract evidence only. No physical Sheet read/write, operational identity map, main workflow integration, persistence, sender, Qdrant or external source.
- P4 header inventory and positional adapter candidate evidence are now recorded. P4 source/identity acceptance still has bounded blockers. Do not rerun broad Gemini audit.
- Next action: R-276 isolated parent Caller + child stubs (success, valid-empty, returned error, malformed envelope, transport failure, required/optional behavior), reusing T-387/T-398/T-400/T-401/T-402.
- No live workflow was changed or executed; main bale_crm 2 remains inactive/unpublished.

---

- Owner supplied Customer_State headers A:BF (58/58) and CRM_Final A:AW (49/49), plus first-row samples. Exact mapping and logical adapter keys: [spec 83](phase-specification/83_P4_PHYSICAL_SCHEMA_AND_LOGICAL_MAPPING_RECONCILIATION_2026-10-30.md).
- Ordered header inventory is PASS for supplied CSVs. Full source/identity approval is still PARTIAL.
- Critical physical ambiguities are now isolated: duplicated summary/time/status/version columns; AD says Memory_Version but sample is a service title; BD is boolean-like while BE is timestamp-like; no Business_ID/Channel/Channel_Account_ID/Customer_ID in either original header list.
- Business Profile remains protected but its operational consumer is not established by inspected graph evidence. Business_Config_Master is the configured source but its exact field and exact-one-active-row contract still needs proof.
- Next: isolated no-I/O positional adapter contract, preserving raw ambiguous fields and rejecting identity ambiguity. No broad Gemini audit, physical Sheet write, main workflow edit/run, sender or external source I/O.
- Spec 83 and source crosswalk 43 record the findings. No live system changes occurred.

---
---
## Latest checkpoint — T-426 accepted; P3 scoped evidence mapped; P4 owner schema stage next (2026-10-29)

- T-426 accepted execution 3444: 9/9 scenarios, 49/49 assertions PASS. Execution 3443 is an excluded first-draft failure, retained transparently.
- T-423 through T-426 contract results are archived; crosswalks 79 (Gate 10/12) and 81 (Group C C1–C12) exist.
- C1–C12 each have some scoped evidence in T-388/T-390/T-391/T-426, but there is no complete live main workflow or physical state-writeback PASS.
- Gate 10 PARTIAL; R-278 real-source adapter BLOCKED; Gate 12 B9 open. Owner-managed Gemini physical-source/schema/identity reconciliation is the next dependency.
- No main workflow/Product Indexer activation/run or live data/message action occurred.

---
## Latest checkpoint — Gate 10/12 residual tests archived; P3 memory/state next (2026-10-29)

- T-424: 2/2 cases, 13/13 assertions PASS; unsupported-booking claim removed with explicit no-booking disclosure; availability-only response retained. Exact current Guard only copied into isolated no-I/O candidate.
- T-425: 6/6 cases, 38/38 assertions PASS; unknown filter fail-closed, exact alias mapping, partial vs complete fields, missing/invalid search mode rejected. Contract-only synthetic tests.
- Gate 10 remains PARTIAL, with A4 unapproved/out of scope and A5 remaining unique field combinations. Gate 12 B3/B8/B10 have scoped synthetic contract coverage; B1/B4/B5 blocked on real approved source/schema and B9 open; R-278 remains BLOCKED.
- Residual crosswalk: [79](phase-specification/79_GATE10_GATE12_RESIDUAL_EVIDENCE_MAP_2026-10-29.md). Detailed evidence: [77](phase-specification/77_T424_GATE10_BOOKING_CLAIM_GUARD_2026-10-29.md), [78](phase-specification/78_T425_GATE12_RESIDUAL_ADAPTER_CONTRACT_2026-10-29.md).
- Next: P3 memory/state rollover. Reuse T-388/T-390/T-391 and test only uncovered assertions using synthetic no-I/O. Main workflow and Product Indexer remain untouched.

---
## Latest checkpoint — T-423 candidate pass; P2 next (2026-10-29)

- Candidate CcbkJxqFMavCLYTB, execution 3439: 14/14 T-419 cases and 280/280 assertions PASS. Inactive/unpublished, 12 Code/Manual Trigger nodes, no credentials/I/O.
- Candidate pass is not live Planner/LLM or main-graph integration proof. Planner does not yet mandate fact-level requested_parts[]; Task Generator still prescribes one task per domain; main workflow remains unchanged and inactive.
- Next bounded task: map residual Gate 10 and Gate 12 assertions to accepted evidence; skip unchanged T-384–T-386/T-421/T-422; execute only uncovered synthetic no-I/O cases. R-278 real source remains blocked pending owner-controlled physical source/schema mapping.
- See [T-423 spec 76](phase-specification/76_T423_RAW_PLANNER_REQUEST_PART_NORMALIZATION_N8N_2026-10-29.md), [execution 3439](backups/t423_raw_planner_normalization_execution3439_2026-10-29.json), [candidate snapshot](backups/t423_raw_planner_normalization_candidate_graph_2026-10-29.json).

---
## Authoritative owner priority checkpoint (2026-10-29)

- Use [OWNER_PRIORITY_AND_REMAINING_WORK_2026-10-29.md](OWNER_PRIORITY_AND_REMAINING_WORK_2026-10-29.md) as the single current work queue; it supersedes earlier checkpoint ordering if conflicting.
- Priority sequence: P1 request-part integration (T-419 fixtures, T-421/T-422 contracts reused); P2 unique Gate 10/Gate 12 acceptance gaps; P3 customer memory/state rollover in no-I/O synthetic candidate; then owner-run Gemini physical schema/identity mapping; then remaining caller isolation, real-source R-278, multi-business scoping, consolidated regression and release packaging.
- Product Indexer remains active, version `9c2e7a59-cdc4-4436-a174-5b5c33d69055`. Execution 3437 succeeded through Qdrant upsert acknowledgement. Backup path: `backups/product_indexer_published_2026-10-29_9c2e7a59.json`. Owner confirms the product Sheet mismatch has been corrected.
- Do not spend current work on Indexer security or general CRM/send/receive completion. Do not implement physical Sheets writes or guessed mappings before the owner’s later Gemini stage. The main `bale_crm 2` workflow was last read inactive/unpublished, 72 nodes, Guard disconnected; owner is handling overall graph completion.

---

# Current Work Checkpoint — Retrieval foundation

- Checkpoint date: 2026-10-11
- Phase: define and finish a reliable, bounded retrieval baseline before implementing the later answer system.
- Workflow under observation: bale_crm 2, ID 5JoiNHqrA5YFLnYS.
- Live snapshot at checkpoint: draft versionId 86e29f82-52e1-45f0-9b87-2cc8c5e545ca; updatedAt 2026-10-10T20:09:38.287Z; 47 nodes; active=false; activeVersionId=null.
- Version drift note: prior project notes recorded versionId 31e91a18-ab96-4bae-9927-54954d00dd99 and 48 nodes. The live version is now different. Cause not verified; do not assume who changed it or why. Use the current snapshot as baseline.
- Backup created and read back from GitHub: backups/bale_crm_2_draft_2026-10-11_reference-snapshot.json, SHA 2491e5c8abb4a5c46f5af7324711fe830d37592f, 107,653 characters. It is a sanitized MCP snapshot (47 nodes / 46 connection entries) for review/reconstruction; not guaranteed directly importable because connector output omits credential bindings. A native n8n export should still be captured before any broad node edits, if available.
- Changes made to n8n or business data in this checkpoint: none. Product Indexer / Google Sheets / Qdrant have not been modified in this current turn.

## User-confirmed scope

This phase aims to finish and freeze a practical baseline for what Qdrant and the current retrieval workflow can reliably do. Do not aim to make Qdrant solve every structured data problem; defer structured sorting/relational limits that are better suited to SQL until a later planned phase.

In scope:
1. Validate product semantic search without exact filters, using relevant vs irrelevant results and rank/position.
2. Validate service semantic search without exact filters.
3. Validate source-to-index coverage and payload accuracy for all current service records; product coverage has prior evidence but can be reused unless contradicted.
4. Validate exact structured filters (IDs, category, brand, car, service specification) and existing numeric/range filters where supported.
5. Validate generic task routing and Query Builder behavior over a representative message set without hard-coding one business's field names into shared logic.
6. Audit each LLM node's actual input projection and context needs to reduce tokens while retaining all facts that improve that node's outcome.
7. Save checkpoints, expected results, actual results, and changes in GitHub before proceeding to later phases.

Out of scope for this phase:
- technical_specs: user clarified this was for future use; do not treat it as a current blocker or ask to define its source now.
- SQL implementation: later enhancement, not a reason to leave currently feasible retrieval defects unfixed.
- CRM lookup/history quality requiring realistic transaction data: user says build/validate that data later, likely after the answer-system stage; do not invent a production CRM schema or use toy history as a final quality verdict.
- Answer Generator, multi-agent response composition, result aggregation, and outbound/Bale sending. Plan this with the user only after retrieval baseline is accepted.
- No broad workflow edits, reindexing, or data writes before the relevant read-only test identifies a concrete fault.

## Retrieval acceptance criteria (initial draft to be executed)

- Exact filters: returned records must satisfy every hard filter; no false positives. For a known exact-match test, every expected match in the test catalog must be returned within the endpoint's limit.
- Direct ID: when filtering by a known Product_ID or Service_ID, return exactly that record and verify identity plus business fields, not only status=success or acknowledgment.
- Semantic unfiltered search: run a fixed set of short, natural, varied queries. Record top-5/top-10 IDs, positions and fields. Each narrow query should place at least one valid expected item in top 3 (or document why this cannot be required). Broad query quality should be scored against an explicit expected relevant set; similar-but-wrong vehicle/category records must not be silently called correct.
- Ranges: test only range operators already implemented by the live gateway. Results must obey numeric boundaries exactly.
- Coverage: compare authoritative source row IDs/count against read-backs from the index. Keep source row count, upsert acknowledgments, read-back count and search result count distinct.
- No hidden fallback: do not weaken hard filters merely to get results. If a strict query is empty, report zero; any relaxed/semantic fallback must be an explicit, separately tested strategy.
- Genericity: domain names, source names, identity fields and supported filter fields are read from Business Config/approved tasks wherever the contract allows; domain-specific details remain in the relevant specialized builder or adapter. Do not claim arbitrary unseen domains work without a configured source and adapter.
- Token efficiency: measure each model node's prompt input from actual upstream data. Remove fields only when that node cannot use them for its decision. Preserve context for contextual follow-ups and historical references; compact by role/domain, not by arbitrary truncation of useful evidence.

## Completed work before any more changes

1. Read the user's historical design discussion on domain-generic query builders and token input reduction.
2. Read current GitHub project state and current live workflow. Current templates already project a bounded subset of business/customer data into Request Validator, Planner, Task Generator, dependency routing, domain Query Builders, and Resolution Agent. Therefore do not assume every agent receives the entire raw context; inspect actual run-time rendered prompts before optimizing.
3. Save and verify the sanitized live workflow snapshot above.
4. This checkpoint is a durable resume point. If a tool or message fails, resume from the next action below instead of repeating these steps.

## Latest known test evidence (reuse; do not rerun without contradiction)

- PASS — Service source/index parity: Product Master / Session Log Execution 2102 compared 50 source rows with Service_ID 2001–2050 against 50 Qdrant points; missing=0, extra=0, duplicates=0, mismatch=0 across 10 business fields.
- PARTIAL — Service semantic query without filters, Execution 2145: “میخوام روغن موتور ماشین پژو دویست و شیش عوض کنم”; top 2 were the desired 206 oil-change services 2002 and 2001, but related services/other cars appeared later in top 10.
- PASS — Service exact filters Execution 2147: car=پژو 206, category=تعویض و سرویس, related_product=روغن موتور returned only 2002 and 2001.
- PASS — Product semantic query without filters Execution 2152: “روغن کاسترول مناسب برای دویست و شیش” ranked 1004 and 1005 first, but also surfaced 207/405 oils and other category items lower down.
- PASS — Product exact filters Execution 2153: same query plus car=پژو 206, category=روغن موتور, brand=کاسترول returned only 1004 and 1005.
- PASS — Product coverage from earlier recorded evidence: IDs 1001–1020 independently read back; Castrol exact search returned 1004, 1005, 1008, 1009.
- PASS — CRM direct and route behavior: Executions 2141/2026 recorded; Last_Service_Date=2026-06-10 survived to Knowledge Builder. CRM-assisted Service 2134/2069 retrieved history and reached Knowledge Builder, but exact 10W40-vs-5W30 historical variant remains unresolved because source history lacks an ID/specification.
- BLOCKED — Caller tests: Execution 2151 output differs from live Edit Fields parameters and Planner hit a provider rate limit. The stale/pinned cause has not been proven; available n8n tools cannot unpin. Do not use caller failures as evidence of Qdrant failure or edit routing prompts from those executions.
- BLOCKED — Product Query Builder new prompt retest in executions 2143/2144 hit token/provider rate limit before the target node was reached.
- Historical design says retrieval should distinguish Exact / Related / Alternative candidates and avoid building multiple redundant LLM analyses just to construct deterministic filters.

## Current stage / next exact action

Stage 1 continues as a read-only semantic ranking baseline. Service parity is complete and must not be repeated unless the source/index changes. The next novel test is a direct Product Indexer query with empty filters: domain=product, query=“فیلتر هوا برای پژو 405”, expected target Product_ID=1013; record top-10 IDs and rank. Do not modify Qdrant, Sheet data, prompts or workflow connections before inspecting that output. Then continue the fixed small no-filter query suite, reusing existing results above.

After each coherent milestone, append SESSION_LOG.md, update this checkpoint and NEXT_ACTION.md, then read every changed file back from GitHub.


After every coherent milestone:
- append a dated entry to SESSION_LOG.md;
- update this checkpoint with completed stage, new evidence, and next exact action;
- update NEXT_ACTION.md to the single next action;
- fetch changed files back from GitHub and verify their contents.


## Query milestone — Execution 2154
- Event time: 2026-10-11T04:22:24.239Z–2026-10-11T04:22:27.554Z.
- Input: Product Indexer production webhook, mode=search, domain=product, query=«فیلتر هوا برای پژو 405»، filters={}, qdrant_filter.must=[], top-k=10.
- Result IDs/scores: 1013/.87756, 1015/.82086, 1002/.80415, 1012/.80125, 1014/.74811, 1003/.74511, 1009/.72070, 1001/.69093, 1020/.69016, 1017/.68587.
- Evaluation: target Product_ID=1013 (air filter for Peugeot 405) is ranked #1. Nearby/related but not exact results follow. PASS for this narrow no-filter semantic query; one sample alone is not a universal guarantee.
- Runtime/data changes: read-only search only; no workflow, Sheet, Qdrant point or prompt changed.
- Next exact action: run one read-only no-filter query «باتری مناسب پراید», domain=product, filters={}; expected target Product_ID=1018 in top-3, preferably #1; record top-10 IDs/scores.


## Query milestone — Execution 2155
- Event time: 2026-10-11T04:23:06.746Z–2026-10-11T04:23:07.965Z.
- Input: Product Indexer production webhook, mode=search, domain=product, query=«باتری مناسب پراید», filters={}, qdrant_filter.must=[], top-k=10.
- Result IDs/scores: 1018/.84919, 1016/.77264, 1017/.76902, 1011/.73869, 1002/.66530, 1019/.66239, 1013/.65713, 1003/.64728, 1020/.64675, 1012/.64671.
- Evaluation: target Product_ID=1018 (battery for Pride) ranked #1. Similar battery variants for Peugeot 206/207 followed at #2/#3; unrelated categories appeared farther down. PASS for target ranking, but without exact filters semantic-only does not enforce the car constraint.
- Runtime/data changes: read-only search only; no workflow, Sheet, Qdrant point or prompt changed.
- Next exact action: run «لنت ترمز جلو پژو 207», domain=product, filters={}; target Product_ID=1020 should appear in top-3, preferably #1; record top-10 IDs/scores.


## Query milestone — Execution 2156
- Event time: 2026-10-11T04:24:09.500Z–2026-10-11T04:24:10.626Z.
- Input: Product Indexer production webhook, mode=search, domain=product, query=«لنت ترمز جلو پژو 207», filters={}, qdrant_filter.must=[], top-k=10.
- Top-10 IDs/scores: 1020/.91259, 1019/.85176, 1014/.77809, 1012/.77432, 1007/.74253, 1017/.74018, 1008/.72998, 1002/.70246, 1015/.69671, 1003/.69251.
- Evaluation: Product_ID=1020 (front brake pads for Peugeot 207) ranked #1; same category/model 206 record 1019 ranked #2; other 207 products also rank highly. PASS for relevant target retrieval; semantic-only cannot treat vehicle distinction as hard condition.
- Runtime/data changes: read-only search only.
- Next exact action: query «برای سمند چه روغنی دارید؟», domain=product, filters={}; target Product_ID=1010 should rank in top-3, preferably #1.


## Query milestone — Execution 2157
- Event time: 2026-10-11T04:24:49.006Z–2026-10-11T04:24:50.795Z.
- Input: Product Indexer production webhook, mode=search, domain=product, query=«برای سمند چه روغنی دارید؟», filters={}, qdrant_filter.must=[], top-k=10.
- Top-10 IDs/scores: 1010/.83550, 1006/.74152, 1009/.73659, 1011/.73645, 1001/.73029, 1004/.72842, 1005/.72511, 1008/.72312, 1007/.71857, 1015/.71453.
- Evaluation: target Product_ID=1010 (oil for Samand) ranked #1. Other cars' oil products follow closely below, showing why the exact vehicle filter must be applied when the user explicitly requires Samand.
- Runtime/data changes: read-only search only.
- Next exact action: unfiltered query «روغن موتور برای پژو 206», domain=product; expected relevant oil candidates include IDs 1001, 1004, 1005, 1006. Record top-10 rank positions, then perform one price-range test.


## Query milestone — Execution 2158
- Event time: 2026-10-11T04:25:38.077Z–2026-10-11T04:25:39.845Z.
- Input: Product Indexer production webhook, mode=search, domain=product, query=«روغن موتور برای پژو 206», filters={}, qdrant_filter.must=[], top-k=10.
- Top-10 IDs/scores: 1001/.83114, 1006/.80530, 1004/.80327, 1005/.80184, 1007/.78074, 1008/.77808, 1003/.77446, 1009/.75868, 1014/.73760, 1015/.73602.
- Evaluation: relevant product IDs 1001, 1006, 1004, 1005 for Peugeot 206 engine oil occupy ranks 1–4; 207/405 oil and oil filters follow. PASS for this broader no-filter query's ranking.
- Runtime/data changes: read-only search only.
- Next exact action: test numeric range using Product Indexer with domain=product, query=«محصولات در بازهٔ قیمت یک تا یک میلیون و سیصد هزار», filters={min_price:1000000,max_price:1300000}; expected IDs 1005 and 1006 only in the current 20-product catalog.


## Structured query milestone — Execution 2159
- Event time: 2026-10-11T04:26:22.528Z–2026-10-11T04:26:23.781Z.
- Input: Product Indexer, mode=search, domain=product; query=«محصولات در بازهٔ قیمت یک تا یک میلیون و سیصد هزار»; filters={min_price:1000000,max_price:1300000}.
- Parsed qdrant_filter: must=[{key:metadata.Price,range:{gte:1000000,lte:1300000}}].
- Output: count=2; Product_ID=1006, Price=1180000; Product_ID=1005, Price=1250000. Both satisfy inclusive boundaries; no out-of-range result.
- Evaluation: PASS for numeric price range.
- Runtime/data changes: read-only search only.
- Next exact action: direct Product_ID filter query for 1009, with a relevant query and filters={Product_ID:1009}; expect exactly ID 1009 and verify key metadata.


## Structured query milestone — Execution 2160
- Event time: 2026-10-11T04:29:03.830Z–2026-10-11T04:29:06.079Z.
- Initial execute tool call returned a transport error with no execution ID; one bounded retry returned execution 2160, which completed successfully. No duplicate execution was started.
- Input: Product Indexer, mode=search, domain=product, query=«روغن موتور کاسترول پژو 405», filters={Product_ID:1009}.
- Qdrant filter: must=[{key:metadata.Product_ID,match:{value:1009}}].
- Output: count=1; ID=1009, Car=پژو 405, Brand=کاسترول, Price=920000, Inventory=14; score=.88164.
- Evaluation: PASS for direct-ID exact filtering and key payload fields.
- Runtime/data changes: read-only search only.
- Next exact action: inventory range test with filters={min_inventory:10,max_inventory:20}; expected IDs 1001,1002,1005,1007,1009,1011,1012,1013,1015,1018 (10 records in the current Product catalog).


## Structured query milestone — Execution 2161
- Event time: 2026-10-11T04:29:53.378Z–2026-10-11T04:29:55.200Z.
- Input: Product Indexer, mode=search, domain=product; query=«محصولات با موجودی بین 10 تا 20»; filters={min_inventory:10,max_inventory:20}.
- Qdrant filter: must=[{key:metadata.Inventory,range:{gte:10,lte:20}}].
- Output count=10 and all 10 IDs match the expected source set: 1011 (18), 1002 (20), 1012 (16), 1018 (10), 1009 (14), 1013 (11), 1015 (13), 1007 (10), 1001 (15), 1005 (12). No out-of-range inventory.
- Evaluation: PASS for numeric inventory range.
- Runtime/data changes: read-only search only.
- Next exact action: inspect caller workflow connections only around Edit Fields → Identify Business and available temporary node operations. Goal: test the caller's task/Query Builder path without passing through the stale Edit Fields output; if this can be done with a temporary bypass, back it out and read back workflow state. Do not alter prompts until a valid caller execution reaches the target node.


## Pre-change checkpoint — temporary caller harness (not yet applied)
- Decision: bypass, do not mutate, Edit Fields for one test; it remains a suspected stale-output/pinned-data source.
- Allowed temporary change: add Manual Trigger + Code input node with one test payload, connect to Identify Business directly, leaving existing Edit Fields connection untouched.
- Test payload: User_ID=100001; User_Message=«تعویض روغن موتور برای پژو 206»; User_Profile=gholi.
- Validation target: observe Planner Agent, Task Generator Agent, Build Final Tasks, Agent 2: Service Query Builder and Service Lookup output. Expected domain is Service; expected supported service filters include car=پژو 206 and related_product=روغن موتور when the task clearly asks to change engine oil.
- Rollback requirement: remove only temporary input→Identify Business and trigger→input connections, then remove the two temp nodes; read back that workflow is 47 nodes, active=false, activeVersionId=null, original Edit Fields values unchanged, and no TEMP node remains.
- Risks/limits: model provider may rate-limit again. If so, read that one execution, mark caller test BLOCKED by provider quota, do not start concurrent retries, and roll back the temporary harness.
- No change has been applied yet as of this checkpoint.


## Live execution checkpoint — caller bypass test 2162
- Current state when saved: execution 2162 is status=running; startedAt=2026-10-11T04:32:26.986Z; stoppedAt not yet available.
- Temporary test path: TEMP Caller Test Trigger → TEMP Caller Test Input → Identify Business. It bypasses Edit Fields, whose parameters remain the original values. Existing Edit Fields → Identify Business connection has not been removed.
- Draft state when test started: versionId=eec064c0-85a6-41ad-9421-de2f3ba0bf1f; updatedAt=2026-10-11T04:32:10.760Z; 49 nodes; active=false; activeVersionId=null.
- Input: User_ID=100001, User_Message=«تعویض روغن موتور برای پژو 206», User_Profile=gholi.
- Do not start any second execution. Poll execution 2162 only. If it fails/rate-limits, record the failing node/error, then roll back both temporary nodes and both temporary connections and verify the original 47-node state.
- Current stage: running; no downstream outcome known yet.


## Caller execution completed — Execution 2162
- Event time: 2026-10-11T04:32:26.986Z–04:32:50.563Z; status=success.
- Harness path: TEMP Caller Test Trigger → TEMP Caller Test Input → Identify Business. This successfully bypassed Edit Fields; the temporary route is still present and must now be rolled back before further workflow edits.
- Request Validator: action=planner, reason=business_request.
- Planner Agent: required_domains=[service], optional_domains=[]; no unnecessary product or CRM task created.
- Task Generator: one required service search; mission “Retrieve oil change services for Peugeot 206”; filters={car:"پژو 206"}. It omitted related_product="روغن موتور".
- CRM Dependency Check: execution_route=direct, appropriate for this non-historical request.
- Service Query Builder: user_id="100001", domain=service, task_type=search, filters={car:"پژو 206"}.
- Service Lookup: count=10; Service_IDs 2001 and 2002 (oil-change services with 5W30 / 10W40) ranked first/second; other same-car services followed. Knowledge Builder received the results.
- Interpretation: PASS for caller route/domain and user_id propagation; PARTIAL for filter precision because Task Generator did not produce the supported related_product filter even though the current Business Config relation_rules defines engine-oil-to-oil-change mapping. Determine if the relation rule was absent from Task Generator's input or ignored by its prompt before changing anything.
- Next action: rollback temporary nodes/connections, read back 47-node inactive/unpublished state, then inspect only Task Generator's current input projection and system prompt.


## Recovery note — n8n connection failure after execution 2162
- Two consecutive n8n get_workflow_details calls failed with transport error UNAVAILABLE / McpServerError: Connection failed.
- Therefore the temporary harness rollback has not been performed or verified. Treat both temporary nodes and both temporary connections as still present until a successful live read proves otherwise.
- Latest confirmed workflow state is versionId eec064c0-85a6-41ad-9421-de2f3ba0bf1f, updatedAt 2026-10-11T04:32:10.760Z, 49 nodes, inactive/unpublished. Original Edit Fields values were unchanged.
- Immediate next action: when n8n access returns, remove the temporary connections and nodes, verify 47 nodes/no TEMP nodes/original Edit Fields/inactive state, then inspect Task Generator's input projection and prompt. Do not start another execution before rollback.
