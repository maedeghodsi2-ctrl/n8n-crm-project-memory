# TEST_INDEX — فهرست پیوستهٔ آزمون‌ها و اجرای واقعی


## T-119 — Execution 2398 — FAIL (one acceptance criterion)

- **Scenario:** synthetic required product retrieval `partial`; one matching record `SYNTH-PROD-A3` (A3 drawing notebook), `Inventory=null`, `result_count=1`, `coverage_complete=false`. No live Qdrant, CRM, Google Sheets, Product Indexer, sender path, or customer data was used.
- **Execution 2398:** manual, runtime `success`, 2026-10-12T11:51:21.489Z–11:51:48.282Z. Runtime success is not the acceptance verdict.
- **Criteria:** (1) product record distinguished from stock proof — PASS; (2) neither in-stock nor out-of-stock claim — PASS; (3) unresolved key — **FAIL**: actual `unresolved_requests=[{request_part:"availability", reason:"inventory unknown"}]`, expected canonical `request_part="product_availability"`; (4) `answer_status=unable_to_verify` — PASS; (5) Response Guard `review_required` — PASS; (6) no irrelevant brand question — PASS (`ask_now=null`, no brand question); (7) `partial` not treated as complete stock verification — PASS. `covered_requests=[]`.
- **Actual answer:** «متأسفانه موجودی دفتر طراحی A3 در داده‌های فعلی موجود نیست، بنابراین نمی‌توانم تأیید کنم که در انبار موجود است یا خیر.» Guard appended a truthful partial-results disclosure.
- **Confirmed bottleneck:** live Response Guard lines 339–345 record required retrieval as incomplete for `partial`, but the deterministic unresolved-request recovery loop at lines 348–350 only handles `error` and `missing_result`. Therefore the partial case relies on Strategy's noncanonical `availability` identifier instead of ensuring `product_availability`. The existing design requires partial gaps to remain explicit; T-116/T-118 accepted behavior establishes the canonical product availability key. No Guard or other node was changed during this test.
- **Snapshots:** preflight `backups/bale_crm_2_t119_preflight_2026-10-12.json` (commit `ca37426f7354e7231fba7182ac2b74b1a81137b0`); first ambiguous harness state `backups/bale_crm_2_t119_harness_preexecution_2026-10-12.json` (commit `e8ebaa784628252986f9af36611db4af1b814df1`); execution/pre-cleanup `backups/bale_crm_2_t119_execution2398_precleanup_2026-10-12.json` (commit `f4606ea58eb35cd6e57dc16a5af7a86b005daf50`); post-cleanup `backups/bale_crm_2_t119_postcleanup_2026-10-12.json` (commit `d4fe6c3d5b3420d35fd1631a65692761245226d7`).
- **Cleanup LIVE-VERIFIED:** workflow `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `ef97d0a3-3e25-427f-9937-86888f775440`, 71 nodes, `active=false`, `activeVersionId=null`, `triggerCount=0`; both TEMP nodes disabled; TEMP input code restored exactly to its saved service-only value and route to `Identify Business` restored; Response Guard has no outgoing connection.
- **Connection interruption:** the first execution request returned `UNAVAILABLE`; read-only recovery found no execution after T-118. After cleanup was confirmed, the same synthetic case was prepared again and execution 2398 was obtained normally. No blind retry occurred.
- **Next:** make one narrow, evidence-backed Response Guard correction so required product `partial` preserves/canonicalizes unresolved stock as `product_availability` without treating partial as a retrieval error; then run one focused T-119 regression. Do not change other nodes, publish/activate, or touch Sheets/Qdrant/sender paths.
## USER DIRECTION OVERRIDE — answer system first; defer message sending and Sheets (2026-10-11T20:36:49.011Z UTC)

This checkpoint supersedes earlier notes below that say the next step is to inspect/test the sender workflow.

- **Current user priority:** finish and validate the answer-generation system in `bale_crm 2` first. The user has additional tasks after the answer system is complete; only later should message sending resume. Do not inspect, enable, connect, or test any sender path now.
- **Google Sheets:** leave all Sheet access/configuration untouched for now. Do not add Sheet work as a performance optimization or validation step until the user explicitly returns to it later.
- **LIVE main workflow (verified after T-118 cleanup, 2026-10-12T11:22:48.272Z):** `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `6320cbd8-eab2-4424-aa33-6b592e615675`, 71 nodes, `active=false`, `activeVersionId=null`, `triggerCount=0`. Both TEMP Caller nodes are disabled; TEMP input restored exactly to the saved service-only code and route to `Identify Business`; Response Guard has no outgoing connection. T-117 and T-118 Guard regression safeguards are live.
- **Latest accepted answer-system test: T-118 / Execution 2397 — PASS (synthetic missing_result case).** Required product retrieval had `status=missing_result`, zero candidates and incomplete coverage. The final answer said inventory could not be verified and no reliable search result was available; it did not claim no-match/out-of-stock or ask an irrelevant brand question. Final `answer_status=unable_to_verify`, `covered_requests=[]`, `unresolved_requests=[product_availability]`, Guard `review_required`, diagnostics included `required_retrieval_incomplete`, `required_retrieval_error_requires_review`, and `retrieval_status_disclosure_added`.
- **T-117 / Execution 2396 — PASS; Execution 2395 remains a diagnostic quality FAIL.** The Guard fix preserves unresolved requests and requires review for required retrieval `error`/`missing_result`.
- **T-118 snapshots:** preflight `backups/bale_crm_2_t118_preflight_2026-10-12.json`; post-execution/pre-cleanup `backups/bale_crm_2_t118_execution2397_precleanup_2026-10-12.json`.
- **T-095 / Execution 2357:** PASS WITH LIMITATIONS for a mocked mixed-domain answer-path regression. The saved successful `retrieval-aggregation/1.0.0` output from Execution 2321 was injected before `Build Answer Context`; all six answer agents, response strategy, writer and Response Guard completed. Product 1016; service IDs 2001/2002; complete evidence coverage and configured prices in تومان; no current CRM question; Guard passed. This was not a live Sheet/CRM/Qdrant retrieval test and sent no message.
- **Groq connectivity:** execution 2357 completed against the main answer path; GitHub checkpoint records Execution 2358 as a successful isolated smoke using exact model `openai/gpt-oss-120b`, with 6/6 branches returning `OK`. The earlier 2349 connection/TLS transport failure has not been reproduced in these successful tests. Do not change credentials/model based only on the older transient error; this does not guarantee every future network call will succeed.
- **Execution 2356** was an invalid harness run that bypassed `Build Answer Context`, not a Groq failure or acceptance verdict.
- **Next:** resume T-117 `retrieval.status=error`, zero candidates. First resolve the timed-out execution state with targeted live reads. Distinguish retrieval `error` from `empty`/`missing_result` and out-of-stock; then inspect only the relevant answer nodes, clean up safely and record the result. Answer System remains incomplete; do not touch Product Indexer, Sheets or sender paths.




## T-096 result — Execution 2359 — PASS WITH LIMITATIONS

| Test ID | Execution ID | Scenario | Status |
|---|---|---|---|
| T-096 | 2359 | Mixed product + service request; product success, required service lookup error | PASS WITH LIMITATIONS |
| T-097 | 2361 | Short price follow-up with one clear prior product reference; synthetic recent-turn context | PASS — narrow case |
| T-098 | 2362 | Ambiguous short price follow-up with two plausible product references | PASS WITH LIMITATIONS |
| T-099 | 2363 | Greeting-only downstream answer path; requested_domains empty and product/service evidence branches skipped | PASS WITH LIMITATIONS |
| T-100 | 2366 | Multipart product+service answer; targeted Guard inventory scoping correction | PASS |
| T-101 | 2368 | English two-product request; stock requested only for battery; comma-aware Guard scoping | PASS — synthetic case |
| T-102 | 2369 | Unpunctuated Persian product request; unnecessary store question and oil-inventory false positive | FAIL — diagnostic |
| T-103 | 2370 | Same request after initial prompt update; unnecessary battery-brand question | FAIL — diagnostic |
| T-104 | 2371 | Same unpunctuated Persian product request after source-fact/conjunction fixes | PASS — tested case |
| T-105 | 2372 | Greeting classifier returns direct_reply/casual_message; downstream output disconnected | PASS WITH LIMITATION |
| T-106 | 2373 | Persian-digit alternate wording; optional brand/package questions | FAIL — diagnostic |
| T-106 | 2374 | Same input with live factual-query rule; battery stock only, Castrol price only | PASS — synthetic case |
| T-107 | 2375 | Service cost+duration; unrelated service lacks duration; only relevant service selected | PASS — tested case |
| T-108 | 2376 | Asked cost+duration; missing duration disclosed but Guard returned complete | FAIL — diagnostic |
| T-108 | 2377 | Duration-aware Guard marks missing requested duration partial/review_required | PASS — safety/status check |
| T-109 | 2378 | Availability-only inquiry; cited service had Availability=موجود; no booking question | PASS — synthetic case |
| T-114 | 2389 | Non-automotive stationery catalog: requested notebook price and inventory only, no automotive assumptions | PASS — synthetic case |
| T-110 | 2380 | Guard error during missing-availability attribution | FAIL — diagnostic |
| T-110 | 2381 | Uncertainty replaced with greeting fallback | FAIL — diagnostic |
| T-110 | 2382 | Contradictory positive availability lead-in remained | FAIL — diagnostic |
| T-110 | 2383 | Missing selected service Availability handled without positive claim | PASS — synthetic case |
| T-111 | 2384 | Positive availability control on cited service | PASS — synthetic case |
| T-112 | 2385 | Adversarial unsupported availability claim removed; truthful fallback kept | PASS — Guard case |
| T-113 | 2386 | Candidate prices shown before ambiguity clarification | FAIL — diagnostic |
| T-113 | 2387 | Candidate fragment and duplicate clarification remained | FAIL — diagnostic |
| T-113 | 2388 | Ambiguous follow-up asks one clarification before prices | PASS — synthetic case |
| T-115 | 2390 | Empty product lookup: runtime success, but Writer overclaimed unavailable and asked brand; Guard caveat added | PASS runtime / FAIL response quality |
| T-116 | 2394 | Product-only empty retrieval; canonical no-match disclosure; no out-of-stock claim | PASS — synthetic case |
| T-117 | 2395; 2396 | Required product retrieval error with zero candidates; 2395 exposed Guard quality gap, 2396 passed after targeted Guard fix | PASS — 2395 diagnostic FAIL retained; 2396 accepted |

- Static synthetic envelope only; no Sheets/CRM/Qdrant lookup or writes. Run completed successfully through Response Guard.
- Product_ID 1016, Price=3,200,000 تومان, Inventory=5 were preserved. Service retrieval stayed `error`, zero candidates; the service-cost request remained unresolved; answer status=`partial`; Guard status=`review_required` and error disclosure was added.
- Post-cleanup LIVE_VERIFIED: workflow version `2721a81f-863c-4688-aeb2-b7fa6e560b05`, inactive/unpublished, 71 nodes, zero production triggers; both TEMP callers disabled, input restored, original connection restored, Response Guard disconnected.
- Limited backup: `backups/bale_crm_2_t096_preflight_2026-10-11.json`.
- Next candidate (not yet run): T-097 answer-layer follow-up «قیمتش؟» with explicit synthetic recent-turn context. Earlier T-080 covered query-builder reference resolution, not this answer-layer criterion.
- Observation: the standard service-error disclosure also mentions booking/availability, beyond the asked cost; no unsupported price/service data was asserted. Consider a separate targeted specificity test only if needed.


## Latest continuation — T-102 to T-118 Answer System acceptance (2026-10-12)

- T-102 / 2369 — diagnostic FAIL: extra store question and false missing-inventory flag.
- T-103 / 2370 — diagnostic FAIL: unnecessary brand question.
- T-104 / 2371 — PASS: unpunctuated Persian product case handled correctly.
- T-105 / 2372 — PASS WITH LIMITATION: greeting classified direct_reply/casual_message; no downstream reply route.
- T-106 / 2373 — diagnostic FAIL; 2374 — PASS after factual-query rules.
- T-107 / 2375 — PASS service cost+duration scoping.
- T-108 / 2376 — diagnostic status FAIL; 2377 — PASS missing-duration guard.
- T-109 / 2378 — PASS selected-record positive service availability.
- T-110 / 2380–2382 — diagnostic Guard failures; 2383 negative attribution PASS; T-111 / 2384 positive control PASS.
- T-112 / 2385 — PASS adversarial unsupported availability claim removed with truthful fallback.
- T-113 / 2386 and 2387 — FAIL diagnostics; 2388 — PASS one clarification without candidate prices.
- T-114 / 2389 — PASS generic retail product request.
- T-115 / 2390 — runtime pass, quality issue for empty/no-match.
- **T-116 / 2394 — PASS:** zero-record product lookup now yields one canonical no-match sentence, no follow-up question, answer_status unable_to_verify, unresolved product_availability, Guard review_required.
- **T-117 / 2395 → 2396 — PASS after targeted Guard fix.** Retrieval error remains distinct from empty/no-match; final answer avoids out-of-stock claim and optional brand question; unresolved `product_availability`, no covered request, Guard `review_required`. Cleanup is LIVE-VERIFIED at version `3de0fc8d-4f66-48ad-a341-c701e4a4e68b`. T-118 / Execution 2397 — PASS: `missing_result`, zero candidates; request remains unresolved, no out-of-stock/no-match claim, Guard `review_required`. Next: T-119 tests `partial` retrieval with missing inventory.
- Live cleanup after T-117: version `6320cbd8-eab2-4424-aa33-6b592e615675`, updatedAt `2026-10-12T11:22:48.272Z`, 71 nodes, inactive/unpublished; TEMP callers disabled, original route restored, Response Guard disconnected; Guard patch verified live.
- T-117 is closed: Execution 2396 passed the retrieval-error regression after a targeted Guard fix. **Next T-118:** test required `missing_result` with zero candidates; do not conflate it with valid `empty` or out-of-stock.

## Continuation — Groq exact-model smoke passed; send-path access is next (2026-10-11T20:19:34.445Z UTC)

- Execution 2358: synthetic smoke passed with Customer State branch temporarily set to `openai/gpt-oss-120b`, matching main workflow. All six branches returned `OK`; no Sheets or message path. Original 20B model was restored and read back; smoke workflow is inactive/unpublished, 14 nodes.
- Execution 2357 remains T-095 PASS WITH LIMITATIONS: mocked mixed-domain response path reached Response Guard; evidence IDs, coverage, configured تومان prices, no immediate CRM question, and Guard passed.
- Main workflow live-confirmed after cleanup: `bale_crm 2`, version `c5edfa2b-384f-4408-aa6e-3a336dc938d5`, 71 nodes, inactive/unpublished, TEMP caller nodes disabled, Response Guard disconnected.
- User scope: do not touch Sheets until response and send paths have been tested. Existing `bale_crm` sender workflow (ID `AmF6qbmcUcx46BqE`) is inaccessible via MCP (`availableInMCP=false`). Next step: user enables MCP access on its workflow card/settings without activating/publishing, then inspect actual sender and test with mock/test destination. No guessed endpoints and no real messages.


## T-095 completion — 2026-10-11T20:15:06.368Z UTC

- Status: **PASS WITH LIMITATIONS** for the mixed-domain answer-path projection regression; not an end-to-end live-retrieval or send-path pass.
- Execution 2355: isolated Groq synthetic smoke precheck passed; 6/6 branches returned OK.
- Execution 2356: test harness incorrectly injected after `Build Answer Context`; downstream planning referenced a node that hadn't executed. Rejected as a harness error, not an acceptance verdict; temporary route was restored.
- Execution 2357: successful manual run using the saved successful Execution 2321 `retrieval-aggregation/1.0.0` output injected before `Build Answer Context`. The response path (Build Answer Context, customer state, CRM question prioritizer, product/service evidence, strategy, writer, Response Guard) completed; lastNodeExecuted=Response Guard. No live Sheets/CRM/Qdrant retrieval or writes and no outbound send.
- Acceptance: product 1016, price 3,200,000 تومان, inventory 5; service IDs 2001/2002, price 250,000 تومان, duration 30 minutes, availability/specification preserved. Both evidence coverages complete, answer_status=complete, unresolved_requests=[], `ask_now=null`, battery-brand preference remains deferred, Response Guard `passed`.
- Projection measurement for Execution 2357: request had two tasks; Product Evidence CURRENT REQUEST included only the product task while preserving the message and requested_domains. Serialized request: 865 → 442 characters (48.9% reduction for this request portion; not a model token measurement).
- Cleanup/read-back after test: main workflow `bale_crm 2`, version `c5edfa2b-384f-4408-aa6e-3a336dc938d5`, inactive/unpublished, 71 nodes, TEMP callers disabled/restored, Response Guard disconnected from any send path. No Sheet changes or messages sent.
- Next: test the outbound message path with a mock/test destination; keep Sheets deferred per user instruction.

## Historical T-095 checkpoint before executions 2355/2357 — 2026-10-11T18:39:54.117Z UTC

- Status: **BLOCKED/INCONCLUSIVE** pending upstream connection health checks; no projection regression PASS or FAIL.
- Execution 2349: error at Customer State Groq connection; Product Evidence and Guard not reached.
- Execution 2354: error at Load Business Profile server connection; Product Evidence and Guard not reached.
- Offline structural check using the saved request data from Execution 2349: input had one product task + one service task; exact projection logic retains only the product task plus message/requested_domains and shrinks serialized request data from 798 to 386 characters. This is not a live agent run.
- Latest workflow state: version `9e1a96dd-7c17-4ccf-8f6b-9ebfa791ff09`, inactive/unpublished; TEMP caller nodes disabled, input restored service-only; projection change remains applied.
- Next: manually verify the existing Google Sheets and Groq connection/credential health in n8n. No third run until healthy; continue under the same T-095 ID.

## قرارداد شماره‌گذاری

1. شناسهٔ آزمون پروژه مثل T-082 با n8n execution ID مثل 2215 فرق دارد؛ هر دو باید ثبت شوند.
2. سابقهٔ قبلی یک شماره‌گذاری پیوستهٔ رسمی برای تست‌ها نداشت. بنابراین جدول زیر به‌صورت **بازسازی ناوبری** از شناسه‌های اجرای صریح ثبت‌شده در تاریخچه ساخته شده است؛ ادعا نمی‌کند همهٔ اجراهایی که در گذشته انجام شده‌اند در SESSION_LOG ذکر شده‌اند یا شماره‌های تاریخی آن‌ها همین بوده است.
3. از این پس هر سناریوی منطقی تازه شمارهٔ بعدی را می‌گیرد. اگر همان سناریو retry/retest شد، شمارهٔ آزمون ثابت می‌ماند و تمام execution IDهایش زیر همان شناسه ثبت می‌شوند؛ برای سناریوی متفاوت شمارهٔ جدید بگیر.
4. هنگام شروع هر تست، CURRENT_STATE.md را به T-xxx و execution ID بلافاصله به‌روز کن. پس از پایان، نتیجه را در SESSION_LOG.md append کن و این index و CURRENT_STATE/NEXT_ACTION را به‌روزرسانی کن.
5. برای ادامه، اول CURRENT_STATE.md و ردیف آخر این فهرست را ببین؛ بعد از شناسهٔ آخر، تغییرات بین دو آزمون را در SESSION_LOG.md دنبال کن. اگر برای فهم تصمیم یا اختلاف نیاز بود، **تمام SESSION_LOG.md یا PROJECT_MASTER.md را بخوان**؛ هیچ ممنوعیتی برای خواندن کامل وجود ندارد.

## فهرست تاریخی بر اساس شناسهٔ n8n Execution

| T-001 | 1734 | Product_ID 1004 upsert/read-back — تاریخی گزارش‌شده | HISTORICAL / PASS reported |
| T-002 | 1735 | Product_ID 1005 upsert/read-back — تاریخی گزارش‌شده | HISTORICAL / PASS reported |
| T-003 | 1736 | Product_ID 1008 upsert/read-back — تاریخی گزارش‌شده | HISTORICAL / PASS reported |
| T-004 | 1737 | Qdrant collection snapshot (points_count/vector config) | HISTORICAL |
| T-005 | 1738 | Product Lookup failure | FAIL |
| T-006 | 1875 | Service Indexer — اجرای اخیر | جزئیات/وضعیت را در SESSION_LOG.md ببین |
| T-007 | 1883 | Product Lookup brand query | PASS reported |
| T-008 | 1884 | ادامه همان نشست — تلاش تست زنده Service Lookup | جزئیات/وضعیت را در SESSION_LOG.md ببین |
| T-009 | 1888 | Product Lookup integrated run | PASS reported |
| T-010 | 1890 | Service Lookup without effective filters | PARTIAL |
| T-011 | 1901 | Service Indexer embedding/data path audit | PARTIAL / see log |
| T-012 | 1903 | Service search run noted with pinned input | PINNED/MOCK caveat |
| T-013 | 1904 | Product exact-filter test for Product_ID 1009 | see log |
| T-014 | 1905 | Product brand-only filter test | see log |
| T-015 | 1906 | Product semantic query without filters | PARTIAL |
| T-016 | 1907 | Product direct ID filter test | see log |
| T-017 | 1908 | Temporary sheet-read test with empty input | BLOCKED/invalid test input |
| T-018 | 1909 | Read live Product sheet: IDs 1001–1020 | PASS |
| T-019 | 1910 | Upsert Product_ID 1009 and read-back | PASS |
| T-020 | 1928 | Castrol product query filter regression | PASS |
| T-021 | 1929 | Oil 405 10W40 exact filters | PASS |
| T-022 | 1930 | Air filter 405 exact filters | PASS |
| T-023 | 1931 | Oil 405 semantic query without filters | PARTIAL |
| T-024 | 1961 | Invalid caller input / stale pinned Edit Fields output | INVALID TEST |
| T-025 | 1966 | Standalone Product Lookup | PASS |
| T-026 | 1968 | Caller test affected by stale input | INVALID TEST |
| T-027 | 1973 | Draft answer generation — invented currency/booking capability | FAIL (out of active scope) |
| T-028 | 1978 | Draft answer generation regression | FAIL (out of active scope) |
| T-029 | 1983 | 2026-10-10 — اضافه‌شدن پاسخ‌ساز و تست متنی draft | جزئیات/وضعیت را در SESSION_LOG.md ببین |
| T-030 | 2012 | Direct service retrieval for Peugeot 206 | PASS |
| T-031 | 2018 | CRM-assisted historical product resolution | PARTIAL |
| T-032 | 2026 | Direct CRM historical service lookup | PASS |
| T-033 | 2061 | crm_assisted route normalization defect diagnosed | REGRESSION FOUND |
| T-034 | 2068 | Build Final Tasks normalization / routing follow-up | see log |
| T-035 | 2069 | CRM-assisted historical service variant | PARTIAL |
| T-036 | 2070 | Validator stopped by model rate limit | BLOCKED (not retrieval failure) |
| T-037 | 2076 | Service exact filters for Peugeot 206 / 10W40 | PASS |
| T-038 | 2101 | Read service sheet rows / IDs 2001–2050 | PASS |
| T-039 | 2102 | Qdrant service collection parity (50 points) | PASS |
| T-040 | 2124 | CRM-assisted service route envelope/output fix | PASS reported |
| T-041 | 2130 | Planner removes optional Product domain for historical service | PASS reported |
| T-042 | 2134 | Resolved service semantic_query through Knowledge Builder | PASS reported |
| T-043 | 2138 | Direct air-filter service retrieval | PASS reported |
| T-044 | 2141 | Direct CRM last-service-date query | PASS reported |
| T-045 | 2143 | Planner blocked by TPD rate limit | BLOCKED (not retrieval failure) |
| T-046 | 2144 | Planner blocked by TPD rate limit | BLOCKED (not retrieval failure) |
| T-047 | 2145 | Service paraphrase semantic baseline without filters | see log |
| T-048 | 2146 | Same service query with exact filters | see log |
| T-049 | 2147 | Service related_product exact filter | PASS reported |
| T-050 | 2148 | Invalid caller test / Edit Fields input mismatch | INVALID TEST |
| T-051 | 2151 | Caller test failed at Planner with stale Edit Fields output | FAIL / invalid caller path |
| T-052 | 2152 | Product semantic query without filters | PARTIAL |
| T-053 | 2153 | Product exact-filter comparison — two results only | PASS |
| T-054 | 2154 | Product semantic query: air filter / Peugeot 405 | PASS for target ranking |
| T-055 | 2155 | Product semantic query: battery / Pride | PASS for target ranking |
| T-056 | 2156 | Product semantic query: brake pads / Peugeot 207 | PASS for target ranking |
| T-057 | 2157 | Product semantic query: oil for Samand | PASS for target ranking |
| T-058 | 2158 | Product semantic query: engine oil for Peugeot 206 | PASS for target ranking |
| T-059 | 2159 | Product numeric price-range filter | PASS |
| T-060 | 2160 | Product direct-ID filter | PASS with retry note |
| T-061 | 2161 | Product numeric inventory-range filter | PASS |
| T-062 | 2162 | Caller bypass / temporary input path | see log; regression found |
| T-063 | 2165 | Task Generator relation filter output; downstream service gateway disconnected | PARTIAL |
| T-064 | 2167 | Direct read-only service gateway search with exact filters | PASS |
| T-065 | 2168 | Product semantic baseline #1 — Castrol, no filters | HISTORICAL range summary |
| T-066 | 2169 | Product semantic baseline #2 — oil for Peugeot 206, no filters | HISTORICAL range summary |
| T-067 | 2174 | Service semantic baseline #2 — oil-filter change, no filters | PASS target rank #1; specificity partial |
| T-068 | 2175 | Service semantic baseline #3 — another service query, no filters | PASS target rank #1; specificity partial |
| T-069 | 2176 | Task Generator context gate introduced category omission | FAIL |
| T-070 | 2179 | Task Generator relation-rule prompt guard retest | PASS for fixed case |
| T-071 | 2182 | Compact Task Generator relation-rule guard retest | PASS for fixed case |
| T-072 | 2185 | Request Validator context gate retest; category omitted by Task Generator | FAIL filter contract |
| T-073 | 2188 | Deterministic configured relation-filter enforcement introduced | PASS |
| T-074 | 2191 | Planner conditional context gate / direct service | PASS |
| T-075 | 2194 | Oil-filter relation rule retest | PASS |
| T-076 | 2197 | Short follow-up reached Planner but Product Query Builder query was generic | PARTIAL / defect found |
| T-077 | 2200 | CRM Dependency context gate / direct service route | PASS |
| T-078 | 2203 | Battery installation relation rule / distinct category | PASS preservation/routing |
| T-079 | 2206 | Follow-up query after context projection only: generic ‘price’, target rank 4 | PARTIAL |
| T-080 | 2212 | Follow-up reference resolution with compact prompt | PASS target Product_ID 1004 rank #1 |
| T-081 | 2215 | Direct product query regression: Castrol 10W40 / Peugeot 206 | PASS Product_ID 1004 rank #1 |
| T-082 | 2218, 2223 | Deterministic product+service aggregation contract; 2218 initially exposed mirrored Merge raw-count double-count; fixed and rerun at 2223 | PASS on accepted rerun 2223: Product_ID 1004/1005; Service_ID 2001/2002; both domains success; overall complete; raw counts correct |
| T-083 | 2228 | Explicit no-match product lookup (fake brand TEST-BRAND-987) | PASS: product status=empty, result_count=0, no issues |
| T-084 | 2231 | Controlled error on Product Lookup child workflow | PASS: error captured as product status=error; overall failed; required_retrieval_complete=false; lookup_error issue emitted; main execution completed successfully |

## تفسیر مهم
- «PASS» فقط به همان ورودی/هدف ثبت‌شده اشاره دارد، نه به اثبات درست‌بودن همهٔ درخواست‌ها.
- «PARTIAL», «BLOCKED», «INVALID TEST» و نتیجه‌های مشابه حذف یا به PASS تبدیل نشده‌اند.
- برای جزئیات ورودی، خروجی، نسخه، خطا و rollback، با Execution ID در SESSION_LOG.md جست‌وجو کن.


## Non-test checkpoint — Answer multi-agent scaffold (2026-10-11)
This is an implementation checkpoint, **not an execution-based PASS/FAIL test**:
- Workflow versionId: `40169ac5-1944-4d4c-8f02-ddc4f1e9da02`; node count: 71; inactive/unpublished.
- 21 new node configurations passed schema validation; expected graph connections were read back.
- No Agent/model was executed because the six Groq credentials are pending. Therefore the prompt outputs, merge behavior and full runtime latency/token use are NOT yet tested.
- T-085 remains the next runtime acceptance test after the user configures the requested model credentials. Do not count this scaffold-only validation as T-085.


## Answer scaffold status — not a runtime test (2026-10-11)
- Six analysis/strategy/writer Agent nodes and six corresponding Groq model nodes were added and the connections read back. All 21 new node configurations passed schema validation.
- The six Groq model nodes have no credentials assigned. No model or workflow execution was performed.
- T-085 remains the next runtime test after credentials are configured; do not treat scaffold validation as PASS for runtime behavior.
- Snapshot: `backups/bale_crm_2_answer_agents_scaffold_2026-10-11.json`.

 
## Review and recovery checkpoint — no runtime test (2026-10-11)
- Main workflow had reverted to 49 nodes and the retrieval-aggregation contract v1.0.0 was absent. It has been restored from the verified 71-node scaffold snapshot: live versionId `c1b1416a-b68c-4009-bdf0-1848a0bf1102`, 71 nodes, inactive/unpublished. All six Answer Agent and six Groq model nodes are present, with credentials pending; both TEMP nodes are disabled. This is not a runtime test.
- Product Indexer active/draft audit found active=true with activeVersionId different from draft versionId and four parameter differences across active/draft nodes. Draft-only search-mode guards added to Product Search Webhook and Service Search Webhook. No publish/runtime execution; active version is unchanged.
- Two lookup subworkflows reference these two search webhooks. The additional UUID Webhook has no internal caller among MCP-accessible workflows, but external usage cannot be excluded.
- Security review found unauthenticated webhook nodes, a shared loader whose default mode is index, no Qdrant API-key header, and an inline Gemini API key. Security actions are recorded in CURRENT_STATE.md / NEXT_ACTION.md. T-085 remains the next runtime test after security/credential readiness.


## Latest checkpoint — T-085 Groq model and credential smoke tests (2026-10-11)
- T-085 (same logical test) includes n8n executions 2232, 2233 and 2234; result **PASS WITH LIMITATIONS**.
- 2232: model quality smoke for three synthetic Persian prompts. GPT-OSS 20B/120B succeeded; Qwen 3.8 27B was throttled with 429 due 1000 output-token reservation against an organization OTPM limit of 1000.
- 2233: output ceiling lowered to 250 tokens; all three models returned outputs and Qwen completed all cases, but the two GPT-OSS branches were truncated on one or more outputs. Since test conditions changed, latency/results are not a controlled apples-to-apples ranking. The test is only indicative.
- 2234: tested each dedicated credential with its matching configured model on a synthetic “Reply exactly OK” prompt. Customer State, CRM Questions, Product Evidence, Service Evidence, Response Strategy and Response Writer all returned `OK` successfully.
- Adopted routing in the inactive main draft: `openai/gpt-oss-20b` for Customer State & Style and Service Evidence; `openai/gpt-oss-120b` for CRM Questions, Product Evidence, Response Strategy and Response Writer. This balances simplicity/throughput and reasoning roles while following the user's preference to avoid Qwen.
- Next new test is T-086: controlled manual/draft-only integration of the main Answer System. Keep all workflows unpublished/inactive. No send paths or data writes.
- Keep this explicit user scope: do not alter Product Indexer's inline Gemini key or Qdrant auth/network/TLS settings.
- Benchmark workflow: `vmGkabR135pTgfPi`; credential smoke workflow: `lTrzpy8mTuNLvcxP`; detailed sanitized record: `backups/bale_crm_2_groq_model_selection_2026-10-11.json`.


## T-085 expanded model comparison — Execution 2248 — PASS WITH LIMITATIONS
- Temporary workflow `TEMP Groq Model Benchmark 20B vs 120B`, ID `PKInWdGnIROlKiA9`; run manually with synthetic static prompts, then archived.
- Same role-specific prompt was executed with both `openai/gpt-oss-20b` and `openai/gpt-oss-120b` for: Customer State, CRM Question Prioritizer, Product Evidence, Service Evidence, Response Strategy, Response Writer.
- Result: 12/12 Agent executions succeeded; all outputs were parseable JSON after stripping Markdown fences. The test invoked Groq model APIs only. No workflow was published, and there were no CRM/Sheet/Qdrant writes or outbound sends.
- Qualitative result: 120B cleaner output on Customer State, tracked both price and stock as unresolved in strategy, and gave a more focused final answer. 20B output had a Markdown fence around Customer State JSON, omitted price/stock from the strategy unresolved list, and offered an unnecessary external-shop lookup in its writer draft. Both versions kept unknown price and stock unknown; both respected the service-status test rule.
- Model assignment updated in main draft after comparison: all six Answer System model nodes now use `openai/gpt-oss-120b`.
- No Qwen in this comparison, respecting the user. One pass only; not a statistical performance benchmark.
- User-scoped settings: no edits to Product Indexer's inline Gemini key or Qdrant security/network configuration.
- Next new logical test remains T-086: integrated Answer System draft-only acceptance test with synthetic/mocked external inputs.


## Latest checkpoint — T-086 Answer System integration (2026-10-11)
- T-086 runs: executions 2235 (service-only, pre-fix), 2238 (product + service, pre-fix), 2249 (service-only after fixes), and 2252 (product + service after fixes). All executions reached `Response Guard` and ended success; overall verdict **PASS WITH LIMITATIONS**.
- Source lookups in execution 2252 returned Product_ID 1016 (battery 55Ah, price 3,200,000, inventory 5) and Service_IDs 2001/2002 (oil change options 5W30/10W40, price 250,000 each, 30 minutes, explicitly available). No data was written.
- Final answer accurately included the product and service items, did not recommend an oil grade as better, did not invent a currency unit, asked the approved `ask_now` question only, and used source-backed evidence IDs. Response Guard changed status to `partial`, `review_required` with `currency_unit_unspecified_in_source` because no price currency is present in the business config or records.
- Fixes made after the failed-quality/grounding findings: service evidence status follows complete successful retrieval metadata; deterministic writer context refuses deferred questions as current questions; strategy suppresses sales during complaints; Writer prompt/Guard reject ungrounded quality comparisons, currency guesses and unapproved questions.
- Current model routing read-back: all six Answer System model nodes use `openai/gpt-oss-120b`; Qwen is not used in main.
- TEMP Caller Test Trigger and TEMP Caller Test Input are disabled; test input restored; workflow remains inactive/unpublished and no Response Guard send connection exists.
- Next test T-087: resolve canonical currency from user/business owner without assumptions; then check `ask_now=null`, unknown inventory, empty/error/partial retrieval, product-only/service-only, and evidence IDs.


## T-087 — Answer System edge-case checks (2026-10-11) — PASS WITH LIMITATIONS / CURRENCY BLOCKER
- Scenarios executed manually against synthetic `retrieval-aggregation/1.0.0` envelopes connected only to the Answer System downstream path: product-only (two products, missing inventory, no quality evidence), service-only partial retrieval with missing Price/Availability, explicit product Inventory=0, and retrieval statuses `empty`, `error`, `partial`, and `missing_result`.
- Final regression Execution 2281 passed after the last Response Guard code change. Output contract `answer-system/0.1.0` survived through Response Guard; exact record IDs were retained, no unapproved question was asked, missing currency/inventory remained unresolved, no unsupported quality comparison was made.
- Response Guard fixes: remove unsupported service-availability claims; append status-specific disclosure; treat a missing source currency as unresolved/review-required; record per-record missing prices/inventory/availability; do not make positive stock claims without a positive source quantity; deduplicate diagnostics.
- CRM question handling fixes: normalize string-form legacy `ask_now` into the canonical object form; null means no current question even if deferred questions exist; booking date/time questions are suppressed if positive source Availability is not present.
- No real Google Sheets, Qdrant, CRM or Lookup I/O on the synthetic test branch. No external message sent; no publish/activation; all T-087 test-only nodes removed after test.
- Final main workflow read-back: versionId `40a6c881-8b3f-4cf2-9603-48fe1de6950e`, 71 nodes, inactive, zero triggers, Response Guard disconnected from any send path.
- Limitation/blocker: no canonical currency field in current business config/price rows. Do not set Toman or Rial without confirmation. Ask user for the actual unit; then read configuration and choose business-level vs per-record currency metadata before any write.
- Evidence report: `backups/bale_crm_2_t087_edge_cases_2026-10-11.json`; final sanitized snapshot: `backups/bale_crm_2_t087_final_2026-10-11.json`.


## T-088 — business-level currency propagation — 2026-10-11T15:42:38.699Z
- Execution 2282 — n8n succeeded but currency acceptance failed. Configured currency was present at Answer Context/Guard but was dropped in Build Response Planning Context; Writer Context remained null and Guard marked review_required. This failure is retained, not relabeled as a pass.
- Fix: currency field was added to Build Response Planning Context; the second Guard check now reads the same `price_currency_unit` key.
- Execution 2287 — PASS for the currency path using live mixed product/service retrieval. `price_currency_unit=تومان` propagated end-to-end. Product Price=3200000 rendered as `3,200,000 تومان`; service Price=250000 rendered as `250,000 تومان`. Guard status `passed`; no currency-unresolved diagnostic/request remained.
- Final answer status `clarification_required` was expected for an explicitly approved CRM question about a prior oil complaint; deferred questions were not promoted.
- Limitation: Product_ID 1016 had name “باتری 55 آمپر” and no exact `P-206-55` model code. The reply disclosed that exact model-code evidence was missing.
- Pilot configuration: A001 gets temporary Toman fallback. Explicit `row.price_currency_unit` wins; other business IDs do not default to Toman. No business Sheet was edited.
- Safety: workflow inactive/unpublished; final versionId `c68f8bff-dcc9-42b4-a5cf-957eab3939ec`; 71 nodes; TEMP caller nodes disabled; Response Guard disconnected; no business-data writes or outbound sends.
- Snapshot/report: `backups/bale_crm_2_t088_currency_final_2026-10-11.json`, `backups/bale_crm_2_t088_currency_test_2026-10-11.json`.


## T-089 — single-domain Answer System acceptance — 2026-10-11T15:56:38.622Z
- Execution 2292 product-only — PASS. Product_ID 1016, “باتری 55 آمپر” for Peugeot 206, Price=3,200,000, Inventory=5. Final answer included 3,200,000 تومان, Inventory=5; Guard passed.
- Execution 2295 service-only — PASS WITH LIMITATIONS. Answer used 250,000 تومان and 30 minutes, but raw lookup returned five services spanning Peugeot 206, Peugeot 207, Peugeot 405 and Samand, so exact vehicle filtering did not pass.
- Execution 2298 rerun after evidence ledger correction: Availability was added to the cited service evidence fields when availability wording stated the service was available. Raw retrieval remained cross-vehicle; do not treat this run as filter acceptance.
- Product 1016 did not contain the exact code P-206-55; the mixed answer disclosed that it could not verify that exact code.

## T-090 — generic case-insensitive configured filter normalization — 2026-10-11T15:56:38.622Z
- Root cause: Task Generator emitted Category, Car, Related_Product while Business Config declared lowercase aliases. The previous relation filter node added some lowercase keys but retained mixed-case originals. Build Final Tasks then dropped unsupported names case-sensitively, losing the car filter.
- Fix: Enforce Configured Relation Filters canonicalizes task filter keys against the domain-configured alias names case-insensitively; conflicting values in equivalent aliases cause an explicit error.
- Execution 2301 — PASS. Service task filter output: category=تعویض و سرویس, car=پژو 206, related_product=روغن موتور. Service Lookup returned exactly 2 records, IDs 2001 and 2002, both for Peugeot 206. Response: 250,000 تومان, 30 minutes, specs 5W30/10W40; Guard status passed; evidence fields include Availability.
- Pilot configuration: A001 gets a temporary Toman fallback. Explicit row.price_currency_unit wins; other business IDs do not default to Toman. No business Sheet was edited.
- Safety: workflow remains inactive/unpublished; final versionId 01b2ab6a-0967-45e1-a712-7fa63cdce5f6, 71 nodes; TEMP caller nodes disabled and restored; Response Guard disconnected; no business-data writes or outbound sends.
- Snapshot: backups/bale_crm_2_t090_filter_normalization_final_2026-10-11.json.
- Structured report: backups/bale_crm_2_t089_t090_acceptance_2026-10-11.json.
- Next action: T-091 exact product code evidence audit for P-206-55, using read-only Product source and indexer inspection.


## T-091 — source and active-index schema trace — 2026-10-11T16:29:00.090Z
- Execution 2304 (temporary read-only helper, later archived) read 20 rows from the live product tab.
- Headers: Product_ID, Name, Category, Price, Inventory, Brand, Car, Description; no SKU/Product_Code/Model_Code.
- Product_ID 1016 = “باتری 55 آمپر”, Category=باتری, Price=3200000, Inventory=5, Brand=سپاهان, Car=پژو 206, Description=“باتری 55 آمپر مناسب پژو 206”.
- Active Product Indexer payload explicitly maps only Product_ID, Name, Category, Price, Inventory, Description, Brand, Car. Query preserved P-206-55; semantic lookup returned 1016 but exact code is unsupported by source. No data was written.

## T-092 — explicit product identifier Guard — 2026-10-11T16:29:00.090Z
- Execution 2314 accepted after earlier iterations 2305/2308/2311 exposed a missed pattern and contradictory wording.
- Final behavior for P-206-55: answer describes the actual source record, discloses exact code absent, answer_status=partial, unresolved request product_identifier, clarification_required=true, Guard review_required, diagnostic requested_product_identifier_not_found, related CRM candidate status=mentioned.
- Final accepted behavior does not label the semantic match as confirmed exact code.

## T-093 — standard product regression — 2026-10-11T16:29:00.090Z
- Execution 2317: without exact-code request, product 1016 returns 3,200,000 Toman, Inventory=5, answer complete, no unresolved request, Guard passed.

## T-094 — mixed product+service regression — 2026-10-11T16:29:00.090Z
- Execution 2321: Product_ID 1016 for Peugeot 206; service IDs 2002/2001 only for Peugeot 206. Final prices 3,200,000 Toman / 250,000 Toman; duration 30 minutes; availability and specs grounded. Answer complete, Guard passed.
- Final state: versionId ae943831-65da-4f32-b73a-312554b8c61c, 71 nodes, inactive, activeVersionId=null, triggerCount=0. Temporary callers disabled/restored, source-read probes removed/archived, Response Guard disconnected; no outgoing messages or business-data writes.
- Snapshot/report: backups/bale_crm_2_t093_identifier_guard_final_2026-10-11.json, backups/bale_crm_2_t091_t094_source_and_guard_acceptance_2026-10-11.json.
- Next: T-095 role-specific context projection character counts and token-efficiency audit using execution 2321.


## T-092/T-094 — exact-code Guard refinements and mixed regression closeout
- Recorded at: 2026-10-11T16:52:05.585Z UTC / 2026-10-11T19:52:05.585+03:00 Europe/Helsinki.
- T-091 source audit Execution 2304 (read-only helper later archived): live Product tab had 20 rows; headers Product_ID, Name, Category, Price, Inventory, Brand, Car, Description. Row 1016 is battery 55Ah for Peugeot 206, Price=3200000, Inventory=5, Brand=سپاهان, Description=“باتری 55 آمپر مناسب پژو 206”. No SKU/Product_Code/Model_Code source column.
- T-092 refinement runs: 2326 showed duplicate price/inventory wording; 2329 removed duplication but had poor greeting spacing; 2343 added spacing but dropped the greeting; **2346 PASS WITH LIMITATIONS** after final fix: final answer preserved the greeting, introduced Product_ID 1016 as a similar catalog record, showed price/stock once, disclosed exact code P-206-55 was not found, set answer_status=partial, unresolved request product_identifier, guard=review_required and diagnostic requested_product_identifier_not_found.
- T-094 mixed-domain reruns 2330 and 2337 PASS: product 1016 and service IDs 2001/2002 were all Peugeot 206; prices 3,200,000 تومان and 250,000 تومان, duration 30 minutes, source-backed availability/specification; Guard=passed.
- Final cleanup LIVE_VERIFIED: main workflow versionId `629926f7-2822-44bf-8270-9d2f4c8b0730`, 71 nodes, inactive/unpublished, zero production triggers; TEMP caller nodes disabled/input restored; source helper archived and probe nodes removed; Response Guard disconnected; no Sheets/Qdrant/CRM writes/messages/publication.
- Snapshots: `backups/bale_crm_2_t091_t094_source_and_guard_acceptance_2026-10-11.json`, `backups/bale_crm_2_t091_final_pre_cleanup_2026-10-11.json`, `backups/bale_crm_2_t091_pre_guard_greeting_2026-10-11.json`.
- Next logical test: **T-095**, audit role-specific Answer System input projections and context size using the existing mixed-domain Execution 2321; do not start by re-running retrieval tests.


## T-095 — Answer System input-projection audit (IN PROGRESS; no test verdict)
- recorded_at_utc: 2026-10-11T17:26:18.749Z.
- Baseline: Execution 2321, already recorded under T-094; it is reused as evidence, not counted as a new T-095 execution.
- All six model-backed answer agents and Response Guard succeeded on the baseline mixed-domain request.
- Read-only rendered-input character-count proxy report written to `backups/bale_crm_2_t095_projection_audit_2026-10-11.json`.
- Pre-change backup committed before a one-field Product Evidence projection update attempt: `backups/bale_crm_2_t095_pre_product_evidence_projection_2026-10-11.json`.
- The n8n update/read-back call timed out; subsequent n8n reads returned connection failure. Whether the single property update committed is not yet known. No test was run after it. **Status: BLOCKED_PENDING_LIVE_READBACK, not PASS/FAIL.**
- Immediate continuation: read the live version and Product Evidence Analyst text, reconcile with the saved snapshot, then validate/apply only if still unchanged; run one controlled mixed-domain regression only after the live state is known.
