# CURRENT STATE — n8n CRM

> نقطهٔ ادامهٔ مشترک برای هر چت. از این فایل و TEST_INDEX شروع کن؛ تاریخچهٔ کامل در صورت نیاز همیشه قابل خواندن است.

- Last update: 2026-10-11T16:31:38.474Z.
- Canonical repo: https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory
- Phase: **T-091 exact product-code grounding in progress.** Current Guard regression removed the unsupported attribution of P-206-55 to Product_ID 1016, but duplicate price/stock wording remains; exact code is not yet verified at source.
- Latest supporting regression: **Execution 2321 — success** through Response Guard for a 55Ah battery + oil-change service request. Product 1016 returned Price=3,200,000, Inventory=5; service IDs 2001/2002 returned Price=250,000, Duration=30 minutes and Availability=موجود. This did **not** test exact code P-206-55.
- Main workflow: `bale_crm 2` / ID=`5JoiNHqrA5YFLnYS` / versionId=`b21bdd75-f000-40ba-b47b-4cdbfdfee302` / 71 nodes / `active=false` / `activeVersionId=null` / `triggerCount=0` (LIVE_VERIFIED 2026-10-11T16:31:38.474Z).
- All six Answer System model nodes use `openai/gpt-oss-120b`: Customer State & Style; CRM Question Prioritizer; Product Evidence; Service Evidence; Response Strategy; Response Writer. Qwen is not used.
- All six dedicated Groq credentials were mapped to their role model nodes. T-085 Execution 2248 is a qualitative comparison of GPT-OSS-20B vs 120B; all 12 role/model calls succeeded, and 120B was selected for cleaner structured-output behavior in the sample. This is not a statistically robust benchmark.
- T-091 active operation: Response Guard output-detail dedup after Execution 2326. TEMP Caller Test Trigger/Input are currently enabled with exact input for P-206-55; no execution was running at 2026-10-11T16:31:38.474Z. After the retest, restore input and disable both nodes. Source row 1016 has not been directly read.
- T-091 evidence so far: executions 2310/2311 show semantic lookup returns Product_ID 1016 with fields Name=باتری 55 آمپر, Category=باتری, Price=3200000, Inventory=5, Brand=سپاهان, Car=پژو 206, Description=باتری 55 آمپر مناسب پژو 206; no exact code field is in the Qdrant result. Execution 2311's answer asserted P-206-55 as the battery model before adding a disclaimer; Guard marked partial/review_required, so this behavior needs a current-version retest.
- Product Indexer read-only source limitation: active versionId=`38f32a65-5c5e-456c-b565-893d197fc7e6`, draft versionId=`03fdb420-b7e7-425f-a3ea-3256cfdb0a4c`; Get row(s) in sheet is disabled. Default Data Loader explicitly outputs Product_ID, Name, Category, Price, Inventory, Brand, Car, Description and does not carry optional product-code aliases. Source row 1016 has **not** been directly read; code absence at source remains unproven.
- T-091 exact-code evidence: Execution 2310 Qdrant payload and Execution 2326 Product Lookup contain Product_ID=1016, Name=باتری 55 آمپر, Category=باتری, Price=3200000, Inventory=5, Brand=سپاهان, Car=پژو 206, Description=باتری 55 آمپر مناسب پژو 206; no exact product-code field is returned. Execution 2311 showed unsupported attribution before the current Guard behavior was retested. Execution 2326 did not attribute the candidate as confirmed P-206-55 and marked it partial/review_required, but repeated the price and inventory in adjacent sentences.
- Product Indexer inspected live: active versionId=`38f32a65-5c5e-456c-b565-893d197fc7e6`, draft versionId=`03fdb420-b7e7-425f-a3ea-3256cfdb0a4c`; the source-sheet read node is disabled. Default Data Loader explicitly projects known fields and has no product-code/model-code alias, so source-row presence is still unverified.
- Retrieval contract remains `RETRIEVAL_OUTPUT_CONTRACT.md`, `contract_version="retrieval-aggregation/1.0.0"`; `Knowledge Builder` is the fixed retrieval boundary.
- T-087 prompt/guard updates:
  - CRM `ask_now` output is normalized to null or the canonical object; deferred questions stay deferred and are not asked without authorization.
  - Booking date/time questions are suppressed unless source evidence explicitly confirms service availability.
  - Response Guard removes unsupported service-availability claims, tracks requested missing price/inventory/availability, avoids affirmative stock claims without a positive source inventory quantity, and appends status-specific disclosure for `empty`, `error`, `partial`, and `missing_result`.
  - Price values without an explicit unit produce `price_currency_unit` unresolved and `review_required`; missing price in any supplied record is tracked. Duplicate diagnostics are suppressed.
- Test notes:
  - Execution 2276: synthetic two-product case with numeric prices, Inventory null/absent and no quality evidence. Final output did not invent currency, stock, or quality comparison; Guard recorded currency, inventory and quality limitations; no current question was asked.
  - Execution 2277: synthetic service-only partial case with missing Price/Availability. Model initially asserted service availability, but Guard removed that unsupported claim, retained price/booking as unresolved, disclosed partial retrieval and marked review required.
  - Execution 2278: Inventory=0; answer correctly said zero/out of stock based on that supplied field; Guard passed.
  - Execution 2279: `missing_result`; Guard disclosed that no reliable result was received.
  - Execution 2280: `empty`; Guard stated no matching record was found and that this alone does not prove out-of-stock; deferred question was not asked.
  - Execution 2281: final regression after the last guard-code change; success through Response Guard. Diagnostics were deduplicated, inventory and currency were recorded as unresolved, quality remained unverified, and `ask_now=null` stayed question-free.
  - Early runs 2266/2268/2269/2270/2272 exposed intermediate defects; final fixes were verified in later runs as above.
- Final safety state: temporary T-087 nodes removed; main graph back to 71 nodes; TEMP caller test nodes remain disabled; `Response Guard` has no outgoing connection. Workflow is inactive/unpublished. No workflow publish/activation, outbound message, or Google Sheets/Qdrant/CRM writes occurred.
- User scope preserved: no changes to Product Indexer's inline Gemini key or Qdrant auth/network/TLS.
- Existing non-blocking disconnected `Edit Fields` warning remains.
- Final sanitized snapshot: `backups/bale_crm_2_t087_final_2026-10-11.json`.
- T-087 report: `backups/bale_crm_2_t087_edge_cases_2026-10-11.json`.
- Next action pointer: `NEXT_ACTION.md`. Historical test record: `TEST_INDEX.md`; full history: `SESSION_LOG.md`.

## آخرین تست‌های بسته‌شده

- **T-082 / Execution 2223 — PASS:** تجمیع هم‌زمان product و service؛ Product_ID 1004/1005 و Service_ID 2001/2002؛ هر دو status=success، `retrieval.status=complete` و `required_retrieval_complete=true`. شمارش خام پس از اصلاح mirror double-count درست است (۲ برای هر دامنه).
- **T-082 / Execution 2218 — initial run:** منطق آرایه‌ها و وضعیت درست بود اما مقدار `raw_result_count` در اثر دریافت دوبارهٔ همان آیتم از Merge دوبرابر شده بود؛ اصلاح شد و Execution 2223 به‌عنوان rerun پذیرفته شد.
- **T-083 / Execution 2228 — PASS:** فیلتر دقیق برند ساختگی، صفر نتیجهٔ معتبر؛ product status=empty، count=0، بدون issue.
- **T-084 / Execution 2231 — PASS:** خطای کنترل‌شدهٔ «Workflow does not exist» در Product Lookup به‌جای متوقف‌کردن workflow به aggregator رسید؛ product status=error، کلی status=failed، `required_retrieval_complete=false` و issue از نوع `lookup_error`. Workflow execution خودش success بود تا diagnostics قابل خواندن بماند. شناسهٔ زیرworkflow بلافاصله restore شد.
- **T-081 / Execution 2215 — PASS:** direct Product Query Builder regression؛ Product_ID 1004 رتبهٔ اول.

## قرارداد تجمیع و رفتار

- یک خروجی با envelope پایدار `request`, `business`, `customer`, `retrieval`, `knowledge` ساخته می‌شود.
- آرایه‌های داده فقط در `knowledge.<domain>` هستند؛ `retrieval.domains.<domain>` فقط وضعیت، task/search metadata، شمارنده و خطا را نگه می‌دارد.
- وضعیت domain می‌تواند `not_requested`, `success`, `empty`, `error`, `missing_result`, `partial`, یا `unexpected_result` باشد؛ empty با error/missing یکی نیست.
- شش Execute Workflow lookup call برای ادامه‌دادن روی error و خروجی‌دادن هنگام نبود item پیکربندی شده‌اند. مسیر خطا به‌صورت کنترل‌شده روی Product Lookup واقعاً تست شده؛ پنج call دیگر جداگانه با خطای تزریقی تست نشده‌اند.
- رکوردهای تکراری از payload نهایی حذف می‌شوند؛ شمارش raw از تکرار همان execution item که صرفاً از Merge دوباره دیده می‌شود دوباره افزایش نمی‌یابد.
- Relation filter از business config می‌آید؛ اگر match پیکربندی‌شده پیدا نشود، safeguard قدیمی نتایج خدمات را یک‌باره حذف نمی‌کند.

## سلامت پایه و محدودیت‌ها

- Product coverage: PASS برای IDs 1001–1020 در snapshot خوانده‌شده.
- Service source/Qdrant parity: PASS برای IDs 2001–2050 در snapshot Execution 2101/2102.
- Semantic ranking روی smoke set: PASS برای رتبهٔ هدف در queryهای آزموده‌شده؛ specificity بدون فیلتر PARTIAL.
- Relation rules: PASS روی سه مثال؛ generic support برای domainهای آینده اثبات نشده.
- Product follow-up + direct query: PASS برای نمونه‌های ثبت‌شده، نه تمام follow-upها.
- Token savings فقط با character-count proxy سنجیده شده، نه token count دقیق.
- CRM-assisted با تاریخچهٔ واقعی مشتری DEFERRED؛ `technical_specs` خارج از محدودهٔ فعال است.
- هشدار غیرمسدودکنندهٔ disconnected `Edit Fields` همچنان وجود دارد؛ در این مرحله تغییر نکرد.



## Answer System checkpoint — Draft v0.1 recorded
- Updated: 2026-10-11T06:39:21.249Z UTC; local 2026-10-11T09:39:21.249+03:00 Europe/Helsinki.
- Phase: Answer System goals and architecture documented; implementation has not yet changed n8n.
- Design file: `ANSWER_SYSTEM_DESIGN.md` v0.1. It specifies factual grounding, all-question coverage, correct handling of success/empty/error/partial/missing, generic business configuration, context projections, token measurement, a bounded acceptance suite, and staged implementation.
- Retrieval baseline is already closed to its documented bounds: T-082/2223 multi-domain aggregation PASS; T-083/2228 empty-result handling PASS; T-084/2231 controlled lookup-error reporting PASS. Product IDs 1001–1020 and service IDs 2001–2050 parity are documented; do not re-run them without contradictory evidence.
- Prior context optimization: Task Generator fixed-case combined character proxy 5403→4662 (−13.7%); Product Query Builder systemMessage 2233→1445 (−35.3%) with target rank #1 in Execution 2212. These are character proxies, not exact token usage.
- User constraints: current Qdrant semantic limits accepted; structured SQL improvements are future scope. `technical_specs` is future scope. Real-history CRM Lookup validation is deferred until real CRM history data is ready. Give each AI node enough task-relevant input without passing unrelated full payloads or deleting useful context.
- Preflight now verified live: workflow versionId=3283a019-01b6-4264-b67a-12f5823058ed, updatedAt=2026-10-11T06:14:36.275Z, 50 nodes, active=false, activeVersionId=null; sanitized backup `backups/bale_crm_2_retrieval_aggregation_v1_2026-10-11.json` has the same versionId and node_count=50 (GitHub blob SHA 369ac2ba484cfd5e69236b2c12af87d61311b4eb). No workflow write occurred. Next: add and test only deterministic answer-context projection in the inactive draft before adding the first Answer Agent. No publish, outbound send, or business-data writes.
- Resume rule: if interrupted, continue from this checkpoint and `NEXT_ACTION.md`; do not re-audit retrieval or recreate its aggregator.

## Guardrails

- Workflow غیرفعال و منتشرنشده بماند؛ طراحی پاسخ‌گو آغاز شده، اما هنوز نود پاسخ‌گو ساخته نشده است.
- هر پیاده‌سازی فقط در draft و پس از read-back نسخهٔ زنده و snapshot sanitized انجام شود؛ هر بار یک تغییر، یک تست.
- هیچ پیام واقعی Bale ارسال نشود و هیچ write به Google Sheets/Qdrant/CRM جز با برنامهٔ مشخص و تأییدشده انجام نشود.
- CRM واقعی، technical_specs و SQL در محدودهٔ این گام نیستند.


## Latest checkpoint — CRM-aware multi-agent response scaffold (2026-10-11)
- Live workflow read-back: `bale_crm 2`, ID=`5JoiNHqrA5YFLnYS`, versionId=`40169ac5-1944-4d4c-8f02-ddc4f1e9da02`, **71 nodes**, `active=false`, `activeVersionId=null`, `triggerCount=0`.
- Added deterministic `Build Answer Context` after `Knowledge Builder`, 6 named Agent nodes, 6 named Groq Chat Model nodes, conditional product/service analysis branches, a 4-input parallel-analyses merge, deterministic context-builder nodes and deterministic `Response Guard`.
- Parallel analysis roles: Customer State & Style; CRM Question Prioritizer; Product Evidence (runs only when product requested); Service Evidence (runs only when service requested). Then Response Strategy Agent and one Response Writer Agent.
- All 21 new node configurations passed `validate_node_config`. Main graph connections were read back and matched the expected topology. No node execution has been run.
- **Credentials pending:** all six new Groq Chat Model nodes have no credential assigned. Wait for user-side credential setup before any execution; API secrets must be entered in n8n Credentials, not pasted in chat.
- No Send/Bale connection. No workflow publication/activation, no external message sent, and no Google Sheets/Qdrant/CRM writes.
- CRM Question Prioritizer proposes at most one material current question, recognizes direct answers to open questions and emits structured update candidates. These are not yet written back to the customer sheet; sheet writeback needs a schema-aware follow-on step.
- Survey/satisfaction collection and proactive follow-up/lifecycle automation explicitly remain a later separate phase.
- Snapshot: `backups/bale_crm_2_answer_agents_scaffold_2026-10-11.json` (sanitized; no credentials/execution history; not guaranteed importable).
- Next action: user configures Groq credentials for the named model nodes; then verify model availability and run a controlled draft-only test. Do not publish or send.

 
## Corrected live checkpoint — 2026-10-11 (supersedes stale workflow pointer)
- Main workflow `bale_crm 2` now read back as versionId=`c1b1416a-b68c-4009-bdf0-1848a0bf1102`, 71 nodes, inactive, `activeVersionId=null`, zero triggers. The previous read had 49 nodes, did not contain the Answer System, used the old 5,923-character Knowledge Builder, and had both TEMP test nodes enabled. That state was backed up to `backups/bale_crm_2_live_pre_recovery_49nodes_2026-10-11.json`, then restored from the prior verified scaffold snapshot. Current read-back confirms the retrieval aggregation contract, Enforce Configured Relation Filters, all six Agent nodes, all six Groq model nodes and both TEMP nodes disabled.
- Schema validation: all 21 answer-scaffold/model/guard node configs pass. The main workflow remains inactive/unpublished and no Response Guard -> Send connection exists. Groq model credentials are still absent; no Answer Agent runtime test was executed. T-085 remains unrun.
- Product Indexer draft is versionId=`03fdb420-b7e7-425f-a3ea-3256cfdb0a4c`, active=true, activeVersionId=`38f32a65-5c5e-456c-b565-893d197fc7e6`, 15 draft nodes, 3 webhook triggers. The active and draft versions differ in four node parameters: Default Data Loader1, HTTP Qdrant1, Product Search Webhook and Service Search Webhook. Do not assume the draft's recent changes are serving production.
- Added two draft-only validation nodes so the product-search and service-search webhook routes accept only `mode=search`; schema validation passed. Because the workflow's published version remains unchanged and active, these guards are not yet in production. No publish/activation occurred.
- Product Lookup and Service Lookup explicitly call `/webhook/product-search` and `/webhook/service-search`; these are live dependencies and must not be deleted as test inputs. The extra UUID webhook has no caller reference among workflows available to MCP, but an external ingestion client is not ruled out, so it was not disabled.
- Important security finding: the active Product Indexer has no authentication configured on its three webhook nodes. A recorded production webhook request carried a Tailscale Funnel marker. The loader chooses `index` by default if neither mode nor operation is specified, and both search and index routes share the same loader/switch; therefore the public search endpoints must be protected from indexing requests before the guarded draft is published. The UUID indexing webhook also needs authentication or an explicit decision to disable it.
- Important security finding: the `HTTP Gemini` node stores an inline `x-goog-api-key` value in its parameters. Do not copy it to other locations or paste it in chat; revoke/rotate it in Google AI Studio / Google Cloud and replace the inline key with a protected credential-based setup. The secret is not included in the snapshot.
- Qdrant is accessed using HTTP REST on `host.docker.internal:6333`; HTTP REST itself is supported, but requests currently contain no Qdrant authentication header. Verify Qdrant binds only to a trusted/private interface and is not publicly reachable. For multi-host/production access, configure authentication and TLS as recommended by Qdrant.
- Product Indexer audit backup: `backups/product_indexer_draft_search_guards_2026-10-11.json` (current draft plus active-version graph, secrets redacted).


## Latest checkpoint — Groq credentials and model choice (2026-10-11T12:50:30Z)
- Live read-back after model routing: main workflow versionId=`990155a5-a9bd-495a-9122-b4c09ba9ab77`, 71 nodes, inactive/unpublished, no active version or production triggers.
- Six named Groq credential assignments were applied to the six matching model nodes. Separate credential smoke workflow `lTrzpy8mTuNLvcxP`, execution 2234, independently verified all six exact credentials against their chosen model IDs; all six returned exactly `OK`.
- Model comparison workflow `vmGkabR135pTgfPi`: execution 2232 showed correct CRM routing and fact boundaries for GPT-OSS-20B/120B, but Qwen hit 429 due the 1000-token output reservation. Execution 2233 reduced the cap to 250 so all three returned outputs; this truncated GPT-OSS results and is not suitable for a fair speed ranking. Model routing decision is practical and provisional: GPT-OSS-120B for CRM prioritization, product evidence, strategy and writing; GPT-OSS-20B for customer-state/style and service evidence.
- T-085 is marked PASS WITH LIMITATIONS for dedicated credential availability and benchmark smoke coverage; T-086 is the next new logical test: controlled main-draft integration only.
- The temporary benchmark and credential smoke workflows remain inactive/manual-only. No user-facing sends, production activation, or business-data writes were performed.
- User specifically instructed not to change the Gemini key and Qdrant security/configuration; these remain untouched.


## Latest checkpoint — T-086 Answer System integration and grounding fixes (2026-10-11T13:20:30Z)
- Main live read-back: versionId=`0a629870-85a9-4a0c-931b-6a2e44b8c975`, 71 nodes, inactive/unpublished, activeVersionId=null, triggerCount=0.
- Current main-draft model routing read back as all six nodes = `openai/gpt-oss-120b`; all six roles remain wired to their matching Agent. No Qwen in main.
- Execution 2235 (service-only) passed through Guard but exposed ungrounded claims about high quality and preference for 5W30. Fixed downstream prompts/guard rules.
- Execution 2238 (product + service) passed through Guard but exposed inaccurate Service Evidence status=partial despite full coverage, invented currency “ریال”, and a current question copied from deferred candidates. Fixed the evidence status rule; deterministic writer context now passes only the exact `ask_now` question; Writer/Guard prohibit ungrounded comparisons and currency guesses.
- Execution 2249 (service-only after first fixes): Service Evidence returned success 2/2 and writer emitted prices with explicit unknown currency, with no unsupported grade recommendation.
- Execution 2252 (product + service after final fixes) success, final node Response Guard. Product 1016 / price 3,200,000 / inventory 5; Services 2001 and 2002 / price 250,000 / 30 minutes / explicit availability / grades 5W30 and 10W40. Both domain retrievals completed, all answer roles executed, and evidence IDs matched. Since no currency unit exists in source/config, Guard correctly set answer_status=partial, guard.status=review_required, diagnostic currency_unit_unspecified_in_source. This is a safe limitation, not a guessed currency.
- Source and configuration were only read; no business rows changed. No outbound message, workflow publish/activation, Sheet/Qdrant/CRM write. TEMP caller nodes were disabled and input restored after the tests.
- Backups:
  - `backups/bale_crm_2_t086_pre_fixes_2026-10-11.json` — pre-fix (version `e3610279-f009-45d0-825a-21a440f711b5`).
  - `backups/bale_crm_2_t086_after_evidence_fix_2026-10-11.json` — after service-status fix, before final deterministic writer/guard amendments.
  - `backups/bale_crm_2_t086_final_2026-10-11.json` — final live draft snapshot (version `0a629870-85a9-4a0c-931b-6a2e44b8c975`), sanitized and not guaranteed importable.
- Next logical test: T-087, resolve official currency-unit configuration (ask user/business owner; do not assume), then verify price formatting and edge cases for ask_now null, no stock, empty/error/partial retrieval.


## Latest checkpoint — T-088 currency propagation (supersedes earlier T-087 currency blocker)
- Updated: 2026-10-11T15:42:38.699Z.
- Test verdict: **PASS WITH LIMITATIONS for the currency path**. Execution 2287 succeeded through Response Guard after the initial acceptance failure in Execution 2282 exposed two missing currency-propagation points.
- Current main workflow: `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`, versionId `c68f8bff-dcc9-42b4-a5cf-957eab3939ec`, 71 nodes, `active=false`, `activeVersionId=null`, `triggerCount=0`.
- Currency: business `A001` is temporarily configured to use `تومان`. An explicit `row.price_currency_unit` value takes precedence. This fallback is scoped only to A001; other businesses are not defaulted to Toman. No Google Sheet was changed.
- Verified propagation path: Build Business Profile → Knowledge Builder → Build Answer Context → Build Response Planning Context → Build Response Writer Context → Response Guard. On Execution 2287, the product price 3,200,000 and service price 250,000 were emitted as `3,200,000 تومان` and `250,000 تومان`. No currency-unresolved diagnostic remained and Guard status was `passed`.
- Output status was `clarification_required` because the CRM prioritizer approved one question about a previous oil complaint; it was not a currency failure. The retrieved battery record did not contain exact model code `P-206-55`, and the answer disclosed that limitation.
- Execution 2282 is retained as a failed acceptance attempt even though n8n itself returned success: writer context lacked the unit and Guard still marked currency unresolved. Two fixes were applied and the scenario was rerun as 2287.
- Final live safety state: 71 nodes; workflow inactive/unpublished; no production triggers; TEMP caller trigger/input disabled and input code restored; Response Guard has no outgoing connection. No Google Sheets/Qdrant/CRM writes and no outbound message occurred. Product Indexer Gemini key and Qdrant auth/network/TLS were unchanged.
- Snapshots/reports: `backups/bale_crm_2_pre_t088_currency_2026-10-11.json`, `backups/bale_crm_2_t088_currency_final_2026-10-11.json`, and `backups/bale_crm_2_t088_currency_test_2026-10-11.json`.
- Next action: **T-089 — live draft-only product-only and service-only acceptance tests**, then summarize any remaining blockers before discussing activation.


## Latest checkpoint — T-089/T-090 single-domain acceptance and filter-key normalization
- Updated: 2026-10-11T15:56:38.622Z.
- T-089 product-only Execution 2292 passed: Product_ID 1016, battery 55Ah for Peugeot 206, Price 3,200,000, Inventory 5; answer used 3,200,000 تومان, and Guard passed.
- T-089 service-only Executions 2295/2298 exposed that the final answer was correct but raw service lookup returned IDs 2001–2005 across Peugeot 206, Peugeot 207, Peugeot 405 and Samand. Task Generator emitted filter keys with mixed casing (Category, Car, Related_Product). The previous relation normalizer added some lowercase keys, but Build Final Tasks later dropped unsupported mixed-case keys and lost the car constraint.
- Fix in Enforce Configured Relation Filters: case-insensitive filter key canonicalization against the exact aliases configured per domain. Conflicting duplicate aliases now throw explicitly rather than silently choosing a value.
- T-090 Execution 2301 passed: normalized service filters retained category=تعویض و سرویس, car=پژو 206, related_product=روغن موتور; Service Lookup returned exactly two records, IDs 2001 and 2002, both for Peugeot 206. Answer: 250,000 تومان, 30 minutes, two grades 5W30/10W40 available; Response Guard status passed and evidence fields included Availability.
- T-089/T-090 structured report: backups/bale_crm_2_t089_t090_acceptance_2026-10-11.json.
- Final sanitized snapshot after cleanup: backups/bale_crm_2_t090_filter_normalization_final_2026-10-11.json.
- Final live workflow: bale_crm 2, versionId 01b2ab6a-0967-45e1-a712-7fa63cdce5f6, 71 nodes, inactive/unpublished, no production triggers; TEMP caller nodes disabled, input restored, Response Guard disconnected. No Sheets/Qdrant/CRM writes, no outgoing customer messages, no publish/activation.
- Currency remains a temporary pilot fallback only for business A001; explicit row.price_currency_unit takes precedence. No business configuration sheet was edited.
- Remaining issue: Product_ID 1016 does not provide exact source evidence for code P-206-55. Next action is T-091, tracing that code through the source row, indexer metadata, and lookup output without inventing an alias.


## Latest checkpoint — T-091 through T-094 (supersedes the T-090 next-action pointer)
- Updated: 2026-10-11T16:29:00.090Z.
- T-091 source audit: live read-only Google Sheets execution 2304 returned 20 product rows. Headers are Product_ID, Name, Category, Price, Inventory, Brand, Car, Description. Product_ID 1016 is “باتری 55 آمپر”, Price=3200000, Inventory=5, Brand=سپاهان, Car=پژو 206, Description=“باتری 55 آمپر مناسب پژو 206”. There is no SKU/Product_Code/Model_Code column.
- The active Product Indexer payload carries only Product_ID, Name, Category, Price, Inventory, Description, Brand, Car; no exact-code metadata. The query for P-206-55 was preserved upstream; returned record 1016 is a semantic match, not proof of that code.
- T-092 Execution 2314: when explicit identifier P-206-55 was absent from source, Guard rewrote unsupported exact-match wording to the actual candidate record, marked answer partial, recorded unresolved product_identifier, set clarification_required=true and guard review_required, and downgraded the associated CRM memory candidate to mentioned.
- T-093 Execution 2317 PASS: normal battery query without explicit code returned 3,200,000 تومان and inventory 5; answer complete and Guard passed.
- T-094 Execution 2321 PASS: product lookup returned Product_ID 1016 for Peugeot 206; service lookup returned only Service_IDs 2002 and 2001 for the same car. Final answer used 3,200,000 تومان, 250,000 تومان, duration 30 minutes and source-backed availability/specifications. Guard passed, no unresolved request.
- Do not invent a value for P-206-55; source/index schema lacks an authoritative exact-code field.
- Currency pilot remains A001 → تومان, with explicit row.price_currency_unit taking precedence. No Google Sheet has been modified.
- Final sanitized snapshot: backups/bale_crm_2_t093_identifier_guard_final_2026-10-11.json; structured report: backups/bale_crm_2_t091_t094_source_and_guard_acceptance_2026-10-11.json.
- Final live workflow: bale_crm 2, versionId ae943831-65da-4f32-b73a-312554b8c61c, 71 nodes, inactive/unpublished, no production triggers; caller test nodes disabled/input restored, temporary source probes removed/archived, Response Guard disconnected. No Sheets/Qdrant/CRM writes or outgoing messages.
- Next: T-095 audit each Answer System agent’s input projection and character volume from execution 2321; reduce only demonstrably irrelevant context while preserving evidence.
