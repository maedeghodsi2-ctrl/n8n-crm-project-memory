# Conversation Coordinator, Scaling and Finalization Test Plan — T-478 to T-499

Created: 2026-11-06
Scope: Phase 1 response system only. Phase 2 extraction/persistence remains out of scope.
Main workflow: `bale_crm 2` — `5JoiNHqrA5YFLnYS`
Current main draft: `1d12204a-7cb0-4a86-8ef3-930f0eda24bc`, 70 nodes, inactive/unpublished.
Architecture design: `CONVERSATION_COORDINATOR_SCALING_DESIGN_2026-11-06.md`

## Finish line

**The test program ends at T-499.** No new test numbers will be added after T-499 unless a failed test discovers a specific defect that needs a narrowly scoped regression.

Phase 1 scaling/coordination is accepted only when:
1. Every accepted inbound event is durable and uniquely identified; duplicate provider deliveries do not create duplicate work.
2. Messages from the same `Business_ID + Channel + Customer_ID` are ordered and assigned to one active batch/lease at a time.
3. Different conversations can run in parallel up to the measured safe limit.
4. A message arriving during a running batch is not lost, appended to an already frozen context, or processed by two workers.
5. Worker crash/restart/timeout does not leave a conversation permanently locked or silently drop events.
6. Product, Service, CRM, Google Sheets and Qdrant calls remain correct under concurrency; rate-limit/backoff behavior is bounded.
7. The multi-message burst scenario below produces one coherent answer or clearly separated batches, with no repeated/contradictory answers.
8. All response regressions (evidence, price, inventory, service duration/availability, memory/history, opt-out, visibility and Guard) pass.
9. The actual n8n production concurrency/hosting mode is known, and the chosen scaling method fits that mode.
10. Main remains inactive until the final release review and the owner's explicit production approval.

Hard integrity thresholds:
- Lost accepted messages: **0**.
- Duplicate event processing: **0**.
- Two valid worker leases for one conversation: **0**.
- Cross-conversation/customer/business context contamination: **0**.
- Unsupported price, stock, compatibility, service availability or duration claims: **0**.
- An event may end in `processed`, `retry_pending`, or `dead_letter` with a reason; it must never silently disappear.

Performance thresholds:
- Start with 1, 2, 5 and 10 concurrent conversations; then ramp to 25 and 50 only if prior steps remain stable.
- Capture p50/p95/p99 end-to-end latency, per-node time/tokens, queue wait and retries.
- Set the final target latency and sustained throughput from T-478 runtime facts, T-494 telemetry and the owner's response-time requirement; do not invent a production SLA before the baseline exists.
- A test level passes when integrity thresholds remain zero, no unhandled 429/5xx/timeouts remain after the retry policy, and p95 latency meets the agreed target.

## Status legend

- PASS: evidence satisfies the full acceptance criteria.
- PARTIAL: some evidence exists, but the exact production/stress requirement is not yet proven.
- OPEN: not yet executed or missing a prerequisite.
- FAIL: an observed output violates the acceptance criteria and needs correction before later gate tests can pass.
- BLOCKED: the test cannot be performed until a specific infrastructure fact/permission is available.

## Existing evidence before T-478

| Evidence | Result | Interpretation |
|---|---|---|
| T-461 R01–R12 isolated suite | 93/93 PASS_CANDIDATE | Current memory, visibility and response-gate contracts have synthetic evidence; main wiring still has its own gate |
| T-086 execution 4211 | 6/6 answer roles ran; Response Guard passed; 11,744 tokens | Verified six-role candidate on six distinct tested Groq credentials |
| Main credential allocation | 15 model nodes / 8 verified credentials | Main draft now uses tested credential IDs; all 15 remain GPT-OSS-120B |
| Benchmark 4214 | GPT-OSS-20B, GPT-OSS-120B, Qwen 3.8 27B all answered 3 synthetic cases | Useful preliminary comparison; Qwen is not approved for Writer; GPT-OSS-120B remains baseline |
| One shared-read run 4252 | Product, Service, CRM all succeeded, but sequential inside the execution | Shared services work; same-execution branch parallelism is not proven |
| Three parent runs 4258/4264/4270 | All success; execution intervals overlap | Preliminary PASS for overlapping independent manual executions only |
| Three-parent stress run 4276/4281/4287 | Product 3/3 and Service 3/3 succeeded; CRM 1/3 succeeded and 2/3 failed with DNS errors during overlapping CRM child calls | Cross-execution overlap still works, but CRM reliability is unstable at this burst level |
| Sequential control 4294 | Product, Service and CRM all succeeded; CRM 3.376s | Sequential CRM recovered after DNS failures; not enough to diagnose root cause |
| Two-parent stress run 4300/4305 | Both parents succeeded; Product/Service/CRM child calls overlapped across parents; CRM took ~10.1s and ~17.7s | Preliminary 2-conversation PASS with high variable latency |
| Shared child runs 4259–4275 | All Product/Service/CRM calls succeeded; child calls overlapped across different parent executions | Preliminary PASS for shared lookup service under three overlapping manual parent runs |
| Product search query for 5W30 | Returned 5W40 and 10W40 products | FAIL for exact-specification relevance; do not claim 5W30 compatibility from those records |
| CRM Lookup synthetic ID | Returned 0 rows, read-only | Correct no-match behavior; CRM read latency varied substantially across runs |
| Runtime mode / production concurrency | Unknown via MCP | Must be inspected in the actual n8n hosting UI/runtime before choosing queue configuration |

## Numbered test register

### T-478 — Discover actual n8n hosting and runtime limits
Status: PARTIAL — owner confirmed self-hosted n8n on Docker. Exact n8n image/version, compose services, execution mode, DB type, Redis state, worker count/concurrency, webhook processor topology, binary storage and production concurrency setting are not exposed through current MCP tools and still require sanitized Docker runtime inspection.

Checks:
- Hosting classification is confirmed: self-hosted Docker.
- Record Docker Compose vs plain Docker Run, service names, n8n image/tag and exact n8n version/build.
- Record `EXECUTIONS_MODE` on main and workers: regular or queue.
- Record database type (PostgreSQL vs SQLite), PostgreSQL service/version and persistent volume.
- Record whether Redis exists, Redis version/persistence/password and the configured `QUEUE_BULL_REDIS_*` values (never reveal secrets).
- Record worker count, exact worker command and `--concurrency`, `N8N_CONCURRENCY_PRODUCTION_LIMIT`, webhook processor topology/load balancer and relevant plan/license constraints.
- Record whether filesystem binary storage is used; queue mode doesn't support filesystem binary storage for workflows that need binary persistence.
- Record host CPU/RAM and database connection pool if self-hosted.
- Record `N8N_ENCRYPTION_KEY` presence consistently across main/workers/webhook processors without disclosing its value; verify all instances use the same value.
- Record CPU/RAM limits per Docker service and PostgreSQL connection pool.
Acceptance:
- Docker self-hosting is confirmed and the exact image/version/services/DB/Redis/execution mode/worker topology/limits are evidenced.
- The team knows whether queue mode can be enabled without a database migration and whether binary storage needs a change.
- No environment setting is changed during this discovery test.
- No environment setting is changed during this discovery test.


### Docker-specific decision notes (added 2026-11-06)

- Preferred n8n scaling target, once verified: Queue Mode with one main instance, shared Redis, shared PostgreSQL, and initially one worker. Add worker containers only after T-494/T-497 establish the safe operating concurrency.
- n8n Queue Mode requires `EXECUTIONS_MODE=queue` on main and workers, Redis, and one shared n8n database. SQLite is not recommended for queue mode and distributed queue operation over SQLite is not supported.
- Main, workers and optional webhook processors must share the same `N8N_ENCRYPTION_KEY` and exact n8n version; never copy credential secrets into project notes.
- n8n worker concurrency defaults to 10; set explicitly after measuring DB connections, host CPU/RAM and provider capacity. n8n docs recommend worker concurrency 5 or higher and warn that too many workers/low concurrency can exhaust database connection pools.
- Webhook processors are a later optional scaling layer. Start with main + Redis + Postgres + one worker; only add webhook processors/load balancer if ingress is actually the bottleneck.
- Queue Mode does not replace the application Conversation Coordinator. We still need a durable app inbox, provider-message idempotency, FIFO sequence and atomic per-conversation lease/fencing token.
- If n8n uses filesystem binary data, confirm whether any workflow persists binary data before Queue Mode; filesystem binary mode is not supported for Queue Mode. S3-compatible external storage may be required if binary persistence is used.
- Do not create/modify Docker services until the current compose/run configuration and DB migration plan are reviewed.

### T-479 — Finalize canonical inbound-event and conversation-key contract
Status: PASS for design definition; implementation not started.

Checks:
- Conversation key is `Business_ID + Channel + canonical Customer_ID`.
- Event idempotency key is `Business_ID + Channel + Provider_Message_ID`.
- Preserve provider timestamp, received timestamp, provider message ID, sequence, raw text/payload reference and test/live marker.
- Business_ID comes from trusted workflow configuration/routing, not customer text.
Acceptance:
- The same provider message replay always resolves to the same idempotency key.
- Two businesses or channels cannot share a conversation lock accidentally.
- Missing provider IDs have a defined fallback key and a review/retry policy rather than silent acceptance.

### T-480 — Select and implement a durable Phase 1 inbound inbox
Status: OPEN; depends on T-478 and T-479.

Checks:
- Select a durable store with a true unique key for inbound idempotency.
- Prefer PostgreSQL transactions/unique constraints or Redis atomic stream/lock primitives, depending on the runtime.
- Do not reuse Phase4 follow-up/receipt/attempt tables as an inbound message queue.
- Do not treat a read-then-insert Google Sheets or Data Table sequence as a guaranteed unique insert under concurrency.
Acceptance:
- Event insert is durable before upstream acknowledgement.
- Concurrent duplicate inserts for one idempotency key produce one canonical event.
- Queue survives n8n restart.
- No customer event is stored only in workflow memory.

### T-481 — Implement atomic per-conversation lease and fencing token
Status: OPEN; depends on T-480.

Checks:
- Atomic claim of a conversation by exactly one worker.
- Lease expiration and heartbeat/renewal.
- Fencing token required on every completion/update.
- A stale worker with an expired token cannot overwrite the newer worker's state.
Acceptance:
- 100 competing claim attempts for one conversation produce only one valid lease.
- A second worker sees the active lease and defers the conversation.
- Expired lease is reclaimable; a stale worker cannot commit after reclaim.

### T-482 — Implement debounce and multi-message batch builder
Status: OPEN; depends on T-480 and T-481.

Test quiet windows: 0.5, 1.0, 1.5 and 2.0 seconds; test maximum batch waits of 3 and 5 seconds.

Acceptance:
- Messages within the configured quiet window can be grouped into one ordered batch.
- Continuous new messages cannot postpone processing forever because the maximum batch wait is enforced.
- A greeting-only batch still follows the direct-reply bypass.
- A greeting plus a business request inside one window does not create unnecessary separate LLM runs.
- Original message IDs and sequence numbers remain attached to the batch.

### T-483 — Same-conversation ordering and follow-up resolution
Status: OPEN; depends on T-482.

Scenario:
1. `سلام`
2. `قیمت روغن کاسپین پراید با تعویض چقدره؟`
3. `گارانتی هم داره؟`
4. `ساعت کاری‌تون چطوریه؟`

Acceptance:
- The worker receives messages in provider/received order.
- `گارانتی هم داره؟` is resolved against the preceding product/service request, not unrelated history.
- Hours are answered only from configured business data; otherwise they remain unknown.
- The answer covers all request parts once, with correct evidence references.
- No separate or duplicate answer is created for a message already included in the batch.

### T-484 — Duplicate webhook delivery and replay idempotency
Status: OPEN; depends on T-480.

Checks:
- Replay the same provider message ID 2, 3 and 10 times.
- Replay after worker crash and after queue restart.
- Replay with the same idempotency key but conflicting payload and timestamp.
Acceptance:
- Same event creates one stored item and one batch membership.
- Same ID with conflicting payload is rejected/quarantined for review.
- No duplicate LLM job is generated for the same accepted event.

### T-485 — New message arriving while a conversation is already processing
Status: OPEN; depends on T-481 and T-482.

Checks:
- Freeze a batch watermark and start its worker.
- Send another message before the worker completes.
- Send another message between worker completion and lease release.
Acceptance:
- Messages after the watermark stay pending for the next batch.
- Completion/release performs an atomic pending-event check so no event can fall into a race window.
- No message is silently appended to a prompt that has already been generated.
- No second worker starts before the first lease is released or expired.

### T-486 — Worker crash, timeout and lease recovery
Status: OPEN; depends on T-481 and T-485.

Inject failures:
- Worker crashes immediately after claim.
- Worker crashes after context build.
- Worker times out during a model call.
- Worker finishes model output but fails before marking batch complete.
Acceptance:
- Lease expires or is explicitly released.
- Pending messages are reclaimed exactly once by a new valid lease.
- Attempt count and failure reason are recorded.
- A stale worker cannot commit over a later attempt.
- No automatic outbound send is performed during these tests.

### T-487 — Same-conversation serialization under high contention
Status: OPEN; depends on T-481.

Run 2, 5, 10 and 25 workers against the same conversation key.

Acceptance:
- Maximum valid active leases for that key is exactly 1.
- All events are assigned to a stable ordered sequence of batches.
- No duplicated or skipped message IDs.
- Lock recovery works after lease expiry.

### T-488 — Different-conversation production concurrency
Status: PARTIAL PASS — 4258/4264/4270 and 4300/4305 overlapped successfully; the additional 4276/4281/4287 burst showed two CRM DNS failures. This is still manual execution evidence; production-trigger behavior is not yet tested.

Checks:
- Run 1, 2, 5, 10, 25 and 50 distinct conversation keys.
- Use production Webhook/Trigger execution mode for the actual concurrency-cap test after T-478.
- Capture queue wait, execution duration, failures and provider request overlap.
Acceptance:
- Different conversations run concurrently up to the selected capacity.
- The configured n8n production concurrency or worker pool is not exceeded.
- Queueing is FIFO/fair enough to avoid one tenant monopolizing all workers.
- Same-conversation lock remains enforced independently of n8n's global concurrency cap.

### T-489 — Shared Product, Service and CRM lookup concurrency
Status: PARTIAL PASS — shared Product/Service/CRM children succeeded in the 4258–4270 and 4300/4305 overlapping parent batches; the 4276/4281/4287 batch had Product 3/3, Service 3/3, CRM 1/3 with two DNS errors. Branches within one parent still run sequentially.

Checks:
- Reuse the same Product Lookup, Service Lookup, CRM Lookup and Product Indexer services.
- Run many different conversations concurrently through the shared children.
- Confirm child execution IDs, timestamps, HTTP status and results.
- Determine whether product and service lookups should remain sequential per batch or be made asynchronous with a safe merge.
Acceptance:
- No child workflow is double-invoked for one task.
- All child requests return complete results or explicit errors.
- No cross-conversation data leakage.
- Shared services remain a single source of truth; no duplicate indexer is created.

### T-490 — Google Sheets read quota, latency and cache test
Status: PARTIAL / INVESTIGATE — CRM_Final synthetic lookup returned the expected 0 rows in successful runs. In the 3-parent overlap batch, 2/3 CRM child runs failed with `The DNS server returned an error, perhaps the server is offline`; a later sequential read passed in 3.376s. In a separate 2-parent overlap batch, both CRM reads passed but took ~10.1s and ~17.7s. No HTTP 429 or 503 was observed. This does not prove a Google Sheets quota cause; DNS, network, Google endpoint connectivity and load-related latency must be isolated. Business_Config_Master and Customer_State concurrency are still untested.

Checks:
- Test concurrent reads for `Business_Config_Master`, `Customer_State` and `CRM_Final` at 1, 2, 5, 10 and 25 conversations.
- Capture request latency and 429 responses.
- Add/validate business-config cache with an explicit TTL/version invalidation.
- Ensure Customer_State is read once per conversation batch, not once per individual incoming burst message.
- Use exponential backoff for time-based quota errors.
Acceptance:
- No stale Business_ID/config is used after cache version change.
- Each batch reads one consistent customer snapshot.
- 429s are retried with bounded backoff; no unbounded retry storm.
- No concurrent write test targets production rows; future writes use a separate tested persistence path.

### T-491 — Qdrant search, indexing and tenant-isolation gate
Status: PARTIAL — isolated Product candidate 4491 (10/10) and Service candidate 4504 (10/10) now verify actual Gemini→Qdrant embedding/upsert, tenant-scoped UUIDs, exact filters, idempotent replay and tenant-scoped delete. Actual authenticated webhook ingress and active Indexer integration remain OPEN.

Checks:
- Run concurrent read-only product/service searches against the shared `products` and `services` collections.
- In an isolated test collection, test simultaneous upserts to the same point ID and two updates with different versions.
- Verify `wait` and write-ordering behavior.
- Verify point ID namespacing and Business_ID payload/filter rules.
Current observed risk:
- Product Indexer uses raw Product_ID or Service_ID as the Qdrant point ID.
- Current indexed metadata/search filter lacks Business_ID.
Acceptance:
- Same-business shared reads do not cause data mutations.
- Simultaneous writes to one point have deterministic ordering/version behavior.
- If more than one business shares the collections, Business_ID is present and enforced on every search and upsert, or separate collections are used.
- No cross-business result can enter evidence.

### T-492 — Product specification/compatibility retrieval regression
Status: PARTIAL CANDIDATE / RELEASE FAIL — Product projection execution 4440 (20/20) and actual Gemini→Qdrant candidates 4491 Product (10/10) + 4504 Service (10/10) pass independently. Main Query Builder and active Indexer integration have not been performed; the release gate remains FAIL.

Checks:
- Query exact grade (5W30), nearby grades (5W40/10W40), brand, vehicle and request wording.
- Confirm Product Evidence distinguishes exact spec from similar products.
- Confirm product source schema includes the requested specification field if the business expects grade matching.
Acceptance:
- No 5W40 or 10W40 record is presented as an exact 5W30 match.
- Similar alternatives are labelled as alternatives and never silently treated as compatible.
- If no exact match exists, answer says no exact matching record was found or asks a relevant clarification.

### T-493 — Groq model/account pool and role-routing test
Status: FAIL for eight tested credentials / PARTIAL pool coverage — executions 4497/4498 tested six response-role credentials plus spare keys grok n1/n2; all eight returned `Organization has been restricted` on GPT-OSS-20B or GPT-OSS-120B. Spare keys grok n3–n14 remain untested. No dynamic scheduler is implemented.

Checks:
- Test all credentials in actual target roles with the assigned model and representative prompt.
- Measure per-credential request rate, token rate, latency, error and retry.
- Route each model call based on role compatibility, live remaining capacity, latency and reliability.
- Avoid duplicate calls and credential hotspots caused by repeated use of the same ID.
Acceptance:
- Every assigned model node has a verified working credential for its exact model.
- Credential pool usage is aggregated by credential/account identity.
- Failed accounts are isolated and replaced only after an actual n8n inference test.
- Role-level fallback does not change prompts or model semantics without a regression test.

### T-494 — Token and latency instrumentation for all model calls
Status: OPEN; aligns with existing T-466.

Checks:
- Capture workflow/node, model, credential safe label, execution/correlation ID, prompt/completion/total tokens, latency, status, retry count and available rate-limit headers.
- Compute p50/p95/p99 by role and end-to-end operation.
- Store only operational metadata, not raw customer messages or API secrets.
Acceptance:
- Every model call in representative synthetic paths produces a telemetry record.
- Costs/usage can be attributed to role and safe credential label.
- Metrics reveal skipped conditional agents separately from failed model calls.

### T-495 — Backpressure, retry, timeout and partial-failure handling
Status: OPEN.

Inject:
- Groq 429, provider timeout and 5xx.
- Gemini embedding timeout/429.
- Qdrant timeout/5xx.
- Google Sheets 429/timeout.
- One optional domain fails while another succeeds.
Acceptance:
- Bounded exponential backoff with jitter and provider Retry-After where available.
- No duplicate batch claim or duplicate event processing during retry.
- Required retrieval failures are clearly separated from “no match”.
- Partial response contains only supported fields; no guessed answer.
- Queue pressure causes bounded waiting/backpressure, not uncontrolled fan-out.

### T-496 — Worker pool vs cloned-workflow comparison
Status: OPEN; depends on T-478, T-488 and T-493.

Compare:
1. One main workflow with concurrent independent executions.
2. Shared coordinator + multiple worker executions.
3. A small number of fixed-credential worker workflow copies (only if dynamic credential assignment in one workflow is not adequate).
Acceptance:
- Choose the simplest topology that produces a measured throughput/latency improvement.
- Clones must share the same inbox, conversation lease, customer state, product/service lookup and Qdrant search service.
- Do not clone Product Indexer or CRM Lookup for same-business capacity.
- Every worker clone has explicit workflow IDs, credential map, version and rollback plan.
- If clones do not improve measured throughput or create extra failure surfaces, reject them.

### T-497 — Burst load ramp across distinct conversations
Status: OPEN; depends on T-488 to T-495.

Ramp: 1 → 2 → 5 → 10 → 25 → 50 simultaneous conversations, each with a 3–4 message burst.

Acceptance:
- Zero lost events, zero duplicate event processing, zero cross-conversation leakage.
- One active lease per conversation.
- No unhandled 429/5xx/timeouts after bounded retry.
- p95 latency meets the agreed target at the chosen supported concurrency.
- Record the highest stable concurrency and the first failure/saturation boundary.

### T-498 — Soak, restart and recovery
Status: OPEN; depends on T-497.

Checks:
- 30-minute and 60-minute sustained run at the chosen operating concurrency.
- Restart n8n/worker while events are queued and while a lease is active.
- Kill a worker with a partial batch and verify lease expiry/reclaim.
- Confirm queue and conversation state survive restart.
Acceptance:
- Zero lost messages.
- No permanently orphaned leases.
- Dead-letter records have actionable failure codes.
- No growing queue backlog without an alert/scale decision.

### T-499 — Full multi-message Phase 1 regression and release gate
Status: OPEN; final test. No release before this passes.

Run:
- Greeting-only.
- Product-only.
- Service-only.
- Product + service.
- CRM history reference / follow-up.
- The four-message burst scenario in T-483.
- Complaint / no-sales.
- Opt-Out.
- Unconfirmed assistant delivery visibility.
- Long context with 5/10/15 history policy.
- Retrieval partial/error/no-match cases.
Acceptance:
- All existing response Guard/evidence/history/Opt-Out/visibility regressions pass.
- Correct one-response-per-batch behavior and no duplicate/reordered message.
- All tests T-478 through T-498 are PASS or closed with a documented non-applicable reason.
- A final main workflow readback, backup and version diff is reviewed.
- Main remains inactive until the owner explicitly approves production activation and live-message testing.

## Known infrastructure facts still required for implementation

- Docker self-hosting is now confirmed by the owner. Exact Docker Compose services/image tag, n8n version, runtime mode and production concurrency cap still need sanitized host inspection (T-478).
- Whether a durable PostgreSQL or Redis instance is available for an atomic inbox/lease store. The visible n8n credential inventory did not list PostgreSQL/Redis credentials, but this does not prove those services are absent from the host infrastructure.
- Actual Google Sheets API quota project/user identity and measured current request rates.
- Actual Qdrant deployment mode (single node vs cluster) and collection configuration; do not assume replicated-cluster semantics without checking.

## What has already been tested

- 4252: one manual run invoked Product Lookup, Service Lookup and CRM Lookup successfully; branch order was sequential inside the execution.
- 4276/4281/4287: three overlapping manual parent executions; Product 3/3 and Service 3/3 success; CRM 1/3 success and 2/3 DNS failures. CRM child calls overlapped in time.
- 4294: sequential control after the failed burst; all three lookup children succeeded, CRM read completed in 3.376s.
- 4300/4305: two overlapping manual parent executions; both succeeded. CRM children overlapped and took ~10.1s/~17.7s; Product/Service children also succeeded with highly variable latency.
- Detailed evidence: `CONVERSATION_CONCURRENCY_PROBE_2026-11-06.md`.
- 4258/4264/4270: three manual runs with different synthetic conversation IDs overlapped and all succeeded.
- 4259/4261/4263, 4265/4267/4269, 4271/4273/4275: nine child lookups succeeded across those three manual executions; timestamps show cross-execution overlap.
- 5W30 exact specification retrieval currently fails its precision expectation (T-492).
- These are preliminary synthetic probes, not a production load test. n8n's own concurrency docs explicitly distinguish manual/sub-workflow executions from Production-trigger concurrency control.

## Official references

- n8n Queue Mode: https://docs.n8n.io/hosting/scaling/queue-mode/
- n8n self-hosted concurrency control: https://docs.n8n.io/hosting/scaling/concurrency-control/
- n8n Cloud concurrency: https://docs.n8n.io/manage-cloud/concurrency/
- Google Sheets quotas: https://developers.google.com/workspace/sheets/api/limits
- Google Sheets per-spreadsheet concurrency guidance: https://developers.google.com/workspace/sheets/api/troubleshoot-api-errors
- Qdrant consistency and write ordering: https://qdrant.tech/documentation/scaling/consistency-guarantees/
- Qdrant point upsert/update modes: https://qdrant.tech/documentation/manage-data/points/


---

## Follow-up test results — 2026-11-06 (executions 4349–4390)

### New 3-way overlapping manual batch
- Parents 4349, 4353, 4360 all completed successfully.
- Each ran Product Lookup, Service Lookup and CRM Lookup successfully.
- Time intervals overlapped three-at-once; this is a stronger manual cross-execution result.
- Product node times: 4.852s, 3.775s, 4.226s.
- Service node times: 5.771s, 3.192s, 4.959s.
- CRM node times: 11.394s, 9.707s, 5.062s.

### Five submitted executions
- Parents 4367, 4373, 4378, 4384, 4390 all completed successfully.
- Their intervals were staggered; the maximum observed overlap was two. This is not a 5-concurrent PASS.
- Product: 5/5; Service: 5/5; CRM: 5/5.
- New-run CRM latency range across both batches: 4.27–11.394s. Previous DNS errors are not explained; no quota/429 conclusion is justified.

### Updated gate interpretation
- T-488: remains PARTIAL PASS — three-way overlapping manual executions passed; production-trigger concurrency and larger real overlap remain untested.
- T-489: PARTIAL PASS strengthened — shared lookup paths completed successfully in the new 3-way batch and five staggered runs; same-execution branches are still sequential.
- T-490: remains PARTIAL — latest eight CRM reads succeeded, but earlier DNS failures and variable latency require diagnosis; no 429 was observed in this new batch.
- T-491: FAIL for multi-business shared data isolation based on live source inspection. Qdrant point IDs/payload and search filters lack Business_ID; CRM Lookup filters User_ID only.
- T-492: FAIL confirmed in all eight new runs. The 5W30 request returned 5W40 and 10W40 candidates in every run. The service lookup's 5W30 result, 30-minute duration and available status were correct.
- T-478: PARTIAL — Docker self-hosting confirmed; exact runtime/Compose details still missing.
- T-480–T-487 remain OPEN/BLOCKED because no durable inbox/coordinator/atomic lease is implemented yet.


---

## Contract simulation results and revised architecture gates — 2026-11-06

### T-479 — Canonical event/conversation identity and ordering contract
Status: PASS_CONTRACT_SIMULATION (11-case suite; adapter and PostgreSQL verification still open).
Passed:
- same provider message ID is unique only within tenant+channel+provider-account namespace;
- same customer on two channels is isolated;
- two conversations in one business are independent;
- provider-native order key is used when available; DB receipt sequence is fallback;
- duplicate event does not create a second pending record.

The canonical key set and contract are in the design v1.1 section. A real adapter must verify which channel field provides Provider_Conversation_ID and Provider_Message_ID.

### T-482 — Debounce/batch policy
Status: PASS_CONTRACT_SIMULATION / OPEN_IMPLEMENTATION.
- Contract-tested quiet window: 1.5s.
- Contract-tested maximum wait: 4.0s from first pending event.
- A batch freezes on watermark; messages arriving afterward remain pending.
- These are candidate parameters only; live webhook timing and user-response feel must set final values.

### T-483 — Four-message burst contract
Status: PASS_CONTRACT_SIMULATION / OPEN_LIVE_ADAPTER.
- Greeting + product/service price request + warranty follow-up + opening-hours question formed one ordered batch when all events arrived inside quiet/max-wait bounds.
- If the first greeting batch freezes first, later business messages form a second batch; the greeting is not repeated.
- Real provider delivery ordering and context lineage need live adapter tests.

### Contract-only assertions
11/11 deterministic assertions passed:
1. duplicate message is not inserted a second time;
2. four inbound messages become one ordered batch;
3. post-watermark arrival remains in next batch;
4. same-conversation second worker cannot claim;
5. another conversation can be claimed simultaneously;
6. stale worker completion is rejected after fencing token advances;
7. same provider message ID is isolated by Business_ID;
8. same participant ID on a different channel maps to a different conversation;
9. max-wait forces a batch despite continuous incoming messages;
10. provider sequence can restore ordering when events arrive out of order;
11. unique batch id allows only one response intent.

### Runtime design revision
- Queue Mode is not mandatory for the first coordinator implementation.
- Keep regular Docker mode if measured production concurrency/resource tests pass; configure a deliberate production concurrency cap.
- Use Queue Mode + Redis + persistent DB + worker pool as horizontal scale-out only when required.
- Durable PostgreSQL inbox/lease remains mandatory in either n8n mode; Redis queue is not the app's source of truth.
- In Queue Mode, confirm non-SQLite DB and binary storage compatibility. Filesystem binary mode is not supported there.

No n8n workflow or Docker configuration was changed for the contract simulation. T-480/T-481 remain OPEN because no durable inbox or atomic PostgreSQL lease has been implemented.


---

## PostgreSQL schema/atomic transaction design — 2026-11-06

New design artifact: CONVERSATION_COORDINATOR_POSTGRES_CONTRACT_V1_2026-11-06.md (commit 7839c01b7d355c60fa7c67830e0c7c86b5ca093e).

- T-478 PARTIAL/BLOCKED: Docker confirmed, but Compose/runtime and actual database/Redis details are unknown. n8n detail reads for active inbound candidate timed out; exact Bale trigger and payload contract remain unknown.
- T-479 PARTIAL: logical tenant/conversation/customer/idempotency/order contract documented and simulation passed, but provider-specific Bale field mapping is unverified.
- T-480 SPEC_READY / OPEN_IMPLEMENTATION: application schema, durable inbound event, dedupe and sequencing contract defined; no PostgreSQL deployment/migration applied.
- T-481 SPEC_READY / OPEN_IMPLEMENTATION: atomic lease generation, heartbeat, reclaim and stale-worker fencing contract defined; no live transaction test or implementation.
- Database atomicity test requirements:
  1. duplicate concurrent receives produce one inbound row;
  2. distinct concurrent receives to one conversation receive unique monotonic sequences;
  3. two dispatchers cannot claim the same conversation;
  4. different conversations can be claimed in parallel;
  5. lease expiry/reclaim advances generation and fences old worker;
  6. one response result per batch via UNIQUE(batch_id).
- T-482/T-483 remain contract-simulation PASS only; live debounce/Batch webhook timing is still open.
- Queue Mode is conditional scale-out, not mandatory for first deployment. Regular Docker mode remains eligible if Production-trigger concurrency/resource tests meet target.


---

## Additional T-486 crash/reclaim simulation — 2026-11-06

- T-486: PASS_CONTRACT_SIMULATION (6/6) / OPEN_RUNTIME.
- Simulated worker crash after freezing batch B1 at watermark sequence 1.
- Event sequence 2 arrived during processing and stayed pending.
- After lease expiry, recovery reclaimed B1 with the same batch ID and watermark, incrementing lease generation from 1 to 2.
- Former worker generation 1 was unable to commit.
- Recovery worker generation 2 created exactly one result for B1.
- Duplicate completion was rejected; sequence 2 moved to a new batch B2.
- This is not proof of database-level atomicity or real n8n process recovery; T-480/T-481 SQL implementation and T-498 Docker restart test remain open.


---

## Latest live connector and ingress check — 2026-11-06

Detailed evidence: `LIVE_CONNECTOR_GROQ_INGRESS_PROBE_2026-11-06.md`.

- Execution 4397 (inactive synthetic caller) successfully invoked the actual inactive `bale_crm 2` as child Execution 4398. Main passed trigger, business identification and customer-input preparation, then failed at `Load Customer State`: the bound Google Sheets OAuth credential `Google Sheets account` needs reconnection. n8n identifies this as credential-invalid / refresh-token or account-access failure, not a Google Sheets quota/DNS failure. No Groq or lookup node was reached.
- Execution 4399 (inactive independent Groq smoke test) failed on its first branch only: `Customer State`, `openai/gpt-oss-20b`, returned HTTP 403 / Forbidden with `Access denied. Please check your network settings.` Only this first credential was tested; the other five branches did not run because the harness stops on first failure. Model-catalog discovery has `verified=false` and is not counted as inference proof.
- Full inventory: 116 workflows, two active. `aliagha` has a Bale webhook but does not call `bale_crm 2`; it is a separate image/AI workflow. `Product Indexer` is a separate search/index workflow and does not call the main response workflow. No active Production caller for `bale_crm 2` was identified.
- T-478 remains PARTIAL/BLOCKED (Docker confirmed; Compose/runtime facts and actual CRM inbound adapter missing).
- T-479 remains PARTIAL (generic identity contract exists; live provider field mapping remains open).
- T-489 remains PARTIAL PASS based only on the separate read harness; full-path 4398 did not reach lookups.
- T-490 is additionally BLOCKED_AUTH in the full-path test until the existing `Google Sheets account` OAuth credential is reconnected; do not silently substitute `Google Sheets account 2`.
- T-493 remains PARTIAL with one observed 403/network-access failure for the dedicated Customer State credential; five smoke branches were not executed. The result is not sufficient to label all Groq keys down.
- The user was notified to change the VPN/network route before further Groq tests. After that, rerun Customer State and the five remaining role keys independently.
- Main `bale_crm 2` remains inactive/unpublished, 70 nodes, version `1d12204a-7cb0-4a86-8ef3-930f0eda24bc`; no workflow configuration or business data was changed. Finish line remains T-499.



---

## Retest after Google Sheets reconnect — 2026-11-06 (executions 4402–4404)

### Execution 4402 — dedicated Groq smoke retest
- Manual run of `TEMP - Groq Credential Smoke Test (inactive)`.
- First branch: credential label `Customer State`, model `openai/gpt-oss-20b`.
- Still failed: HTTP 403 / `Forbidden - perhaps check your credentials?`; description: `Access denied. Please check your network settings.`
- Model node time: 4.999s; chain node time: 5.653s.
- The harness is fail-fast; CRM Questions, Product Evidence, Service Evidence, Response Strategy and Response Writer branches did not run. They remain untested in this run.

### Execution 4403 — synthetic caller; Execution 4404 — actual main workflow
- Manual-only synthetic caller 4403 invoked inactive `bale_crm 2` as integrated child 4404.
- `Load Customer State`: SUCCESS, 3.919s. This confirms the previously expired/invalid `Google Sheets account` OAuth access was restored for the `Customer_State` read.
- `Load Business Profile`: SUCCESS, 3.198s. The `Business_Config_Master` read also succeeded.
- Main path then reached `Groq Chat Model`, credential label `Groq account`, model `openai/gpt-oss-120b`.
- Groq Model node returned two failed attempts: 0.746s and 6.095s. Both returned HTTP 403 / `Forbidden - perhaps check your credentials?`, description `Access denied. Please check your network settings.`
- `Request Validator` failed after 12.261s with the same Forbidden/network-settings error. Main execution 4404 and synthetic caller 4403 ended in error.
- The run did not progress to the rest of response agents or the Product/Service/CRM retrieval branches.

### Interpretation
- Google Sheets reconnect is VERIFIED WORKING for both `Customer_State` and `Business_Config_Master` in execution 4404.
- Groq access remains failing. The same 403/network-settings response occurred on two different credential records: the dedicated `Customer State` GPT-OSS-20B credential in 4402 and main `Groq account` GPT-OSS-120B credential in 4404. This strengthens the egress/network-path hypothesis, but does not prove VPN is the sole cause; credential-specific revocation/authorization remains a secondary possibility.
- Do not mark all Groq keys failed: the five other dedicated smoke branches and fourteen numbered keys were not executed.
- Do not rotate credentials or edit main routing yet. First change VPN/network route and retest one known failing credential; if the 403 persists on a different route, then inspect credential authorization/key status.
- Main `bale_crm 2` remains inactive/unpublished, 70 nodes; no workflow configuration, message send, Sheets/CRM write or Qdrant upsert occurred.
- Test finish line remains T-499; these are recorded executions, not new test numbers.



---

## VPN reroute recovery, Groq role verification and full-path synthetic run — 2026-11-07

### Execution 4407 — dedicated Customer State key
- Manual run of `TEMP - Groq Credential Smoke Test (inactive)`.
- Dedicated credential label `Customer State`, model `openai/gpt-oss-20b`.
- Network-style 403 changed to a different response: `Bad request - please check your parameters`; provider description: `Organization has been restricted. Please reach out to support if you believe this was in error.`
- This establishes that this specific separate credential/org is restricted according to the provider response. It is not the `Groq account` credential used for the main Customer State role.
- Harness stops after the first failed branch, so its other five dedicated credentials remain UNTESTED.

### Execution 4409 — actual main workflow with child workflows inactive
- Synthetic caller 4408 invoked main child execution 4409.
- Customer_State and Business_Config_Master reads succeeded.
- Main model credentials returned successful GPT-OSS-120B inference for:
  - `Groq account` (validator and planner model nodes);
  - `task generator`;
  - `Groq CRM Dependency Check`;
  - `qrok product api`.
- Execution then stopped at `Call 'Product Lookup'` because the Product Lookup subworkflow was inactive and n8n returned `Workflow is not active and cannot be executed.`
- This was a subworkflow lifecycle problem, not a Groq failure.

### Execution 4410 — complete six-role answer-core check
- Manual run of inactive `TEMP T-086 Answer System Integration (synthetic)`.
- Entire isolated answer core completed successfully: 21/21 nodes passed, including six GPT-OSS-120B role nodes, Strategy, Writer and Response Guard.
- The six actual main credential labels used in the candidate were:
  - Customer State → `Groq account`;
  - CRM Questions → `task generator`;
  - Product Evidence → `qrok product api`;
  - Service Evidence → `qrok service api`;
  - Response Strategy → `Groq CRM Dependency Check`;
  - Response Writer → `Groq Resolution Agent`.
- This is the strongest current Groq role verification and supersedes the implication that Groq as a whole was still unavailable. The separate dedicated `Customer State` credential (execution 4407) is restricted, but it is not required by the current main model map.

### Execution 4412 — complete actual main workflow with synthetic input
- Manual-only caller execution 4411 invoked the actual inactive main workflow as integrated child 4412.
- For this test only, three read-only child workflows were temporarily published so Execute Workflow nodes could call them:
  - Product Lookup (`Sos2bwKzNFh1Bnoq`);
  - Service Lookup (`gONgzHHGqdCHDDge`);
  - CRM Lookup (`gYngKOS3UiiGj9l2`).
- All three publish calls succeeded. After execution 4412 reported `success`, unpublish calls for all three workflows also returned `success`.
- A final read-back of active flags was attempted but MCP again returned `UNAVAILABLE`; the unpublish tool calls succeeded, but final active-state read-back remains pending. Main was never published or activated.
- Main path read Customer_State successfully (3.921s) and Business_Config_Master successfully (3.211s in this run's preceding comparison; exact 4412 node detail was not fully retrievable because the execution response was truncated, but the completed workflow result confirms both profile/context construction paths reached the answer stage).
- Product lookup returned four source records: exact 5W30 products 1001 and 1006, plus 5W40 and 10W40 distractors 1005 and 1004. Product Evidence included 1001/1006 only, but flagged incomplete coverage (2/4 included) and conflicting price/inventory values.
- Service lookup returned Service_ID 2001 (5W30, 30 minutes, available) and 2002 (10W40). Service Evidence selected the matching 5W30 record for the answer.
- Synthetic CRM history returned no record for the artificial User_ID; the Response Strategy correctly left recent_purchase unresolved.
- Response Writer created a partial answer (not a false complete answer); Response Guard passed with checks for nonempty answer, configured price currency, retrieval status and evidence IDs.
- The full main synthetic execution completed with status `success`. No real message send or Sheets/CRM write or Qdrant upsert occurred.

### Gate updates
- T-493: PASS for the six actual main role credentials in the isolated answer core (21/21); main live path also confirmed multiple main GPT-OSS-120B calls. The separate dedicated `Customer State` credential is restricted and should not be used as a substitute for main `Groq account`.
- T-490: Sheets connectivity/auth recovery confirmed; two key profile reads succeed, though latency can vary materially (3.2–3.9s in prior full-path test, 17.8s/8.8s in run 4406). Continue latency/quota telemetry later.
- T-492: still FAIL at retrieval precision. The search returns 5W40/10W40 distractors for exact 5W30; answer-stage filtering suppresses them, but retrieval must be fixed before acceptance.
- T-478/T-479: provider-specific live Bale CRM inbound gateway remains undiscovered; no active Production caller for `bale_crm 2` was found.
- Main `bale_crm 2` remains inactive/unpublished, 70 nodes, version `1d12204a-7cb0-4a86-8ef3-930f0eda24bc`.
- MCP final child-active-state read-back was unavailable after the successful unpublish calls; verify it at the next connector recovery before any further full-path test.
- Test end remains T-499. No new test number added.



---

## Verified full Main execution and cleanup read-back — 2026-11-07

### Execution 4411 / 4412
- Synthetic caller 4411: SUCCESS, manual-only; no sender node and no persistent write.
- Actual `bale_crm 2` child 4412: SUCCESS, integrated run, 03:12:55.512Z–03:14:03.291Z.
- Main and caller did not remain active: Main is still inactive/unpublished. Final status read-back confirms:
  - Product Lookup (`Sos2bwKzNFh1Bnoq`): `active=false`, `activeVersionId=null`.
  - Service Lookup (`gONgzHHGqdCHDDge`): `active=false`, `activeVersionId=null`.
  - CRM Lookup (`gYngKOS3UiiGj9l2`): `active=false`, `activeVersionId=null`.
  - Main `bale_crm 2` (`5JoiNHqrA5YFLnYS`): `active=false`, `activeVersionId=null`, 70 nodes, version `1d12204a-7cb0-4a86-8ef3-930f0eda24bc`.
- All three child workflows were temporarily published only for 4412, and the three unpublish calls succeeded. Independent read-back now confirms all three are inactive again.

### Exact 4412 read-only retrieval and answer evidence
- `Load Customer State`: SUCCESS, 3.921s; synthetic ID returned no row (expected).
- `Load Business Profile`: SUCCESS, 3.211s.
- Product Lookup: SUCCESS, 14.264s; returned 4 rows: 1001 (5W30), 1006 (5W30), 1005 (5W40), 1004 (10W40).
- Service Lookup: SUCCESS, 2.095s; returned 2001 (5W30, 30 minutes, available) and 2002 (10W40).
- CRM Lookup: SUCCESS, 2.155s; no customer record for the synthetic ID.
- All 7 Groq model nodes reached in this particular main execution succeeded:
  - Groq Chat Model 1.804s
  - Groq Chat Model1 3.047s
  - Groq Chat Model2 3.607s
  - Groq Chat Model3 1.500s
  - Groq Chat product 1.414s
  - Groq Chat crm 1.445s
  - Groq Chat service 9.773s
- Response Writer Agent: SUCCESS, 3.118s.
- Response Guard: SUCCESS, 1.080s. It confirmed nonempty answer, currency applied to source prices, retrieval status checked, and evidence IDs checked.
- Final answer status was honestly `partial`: the customer purchase-history request stayed unresolved because the synthetic customer had no CRM row.
- Product Evidence included only exact 5W30 product IDs 1001 and 1006, and Service Evidence selected exact 5W30 service ID 2001. The Writer did not present the 5W40/10W40 distractors as exact 5W30 items.

### Remaining quality defect (do not mark resolved)
- T-492 remains FAIL at the retrieval precision layer. Product Lookup still returns 5W40 and 10W40 distractors in a 5W30 query. Evidence filtering prevented them appearing in the customer answer, but source retrieval is still imprecise.
- Product evidence also recorded incomplete candidate coverage (2 included of 4 matching/search rows) and conflicting price/inventory across the two exact-grade candidates; the final answer disclosed two distinct options and their source values, without inventing a preferred winner.
- Service source also returned an unrelated 10W40 service row, but Service Evidence selected the 5W30 row only.
- Therefore full-path execution PASS does **not** mean product search precision or overall Phase 1 release is complete.

### Gate interpretation
- T-489: strengthened to PASS for one synthetic full Main read path (Product, Service, CRM all reached successfully); prior scale/concurrency status remains partial.
- T-490: Google Sheets auth/read path recovered and passed for Customer_State, Business_Config_Master and CRM_Final synthetic lookup; latency and concurrent quota/soak tests remain open.
- T-493: six role credentials used by the actual answer-core map passed in T-086 execution 4410 (21/21 nodes), and seven Groq nodes reached in actual Main execution 4412 also passed.
- Separate credential `Customer State` in the fail-fast smoke harness remains provider-restricted; it is not the `Groq account` credential used for the Main Customer State role.
- T-478/T-479 remain open for the intended real Bale CRM inbound adapter and Docker runtime/Compose evidence.
- Final finish line remains T-499. No new test number was created.
- No message was sent; no Sheets/CRM write or Qdrant upsert occurred.



---

## T-492 direct search-path root-cause proof — 2026-11-07

Detailed report: `T492_PRODUCT_SERVICE_SPEC_FILTER_ROOT_CAUSE_2026-11-07.md`.

- Execution 4412 main Query Builder output omitted strict specification filters in both domains:
  - Product: query text contains 5W30, filters only category + car.
  - Service: query text contains 5W30, filters category + car + related_product; no specification.
- Execution 4418 direct read-only Product Indexer Service Search with `filters.specification=5W30` PASS: Default Data Loader produced exact `metadata.Specification=5W30` Qdrant match; only Service_ID 2001 was returned, and 10W40 Service_ID 2002 was excluded.
- Execution 4419 direct read-only Product Search with `filters.specification=5W30` FAIL: Product Data Loader silently discarded the specification filter, emitted only Car+Category to Qdrant, and returned 1006 (5W30), 1001 (5W30), 1005 (5W40), and 1004 (10W40). Parser returned all four without post-filtering.
- Root cause confirmed:
  - Service backend already supports specification; query builder fails to send it.
  - Product backend lacks a structured product Specification field/filter in both ingestion metadata and search path; query builder also omits it.
- Candidate fix direction only (not deployed): deterministic exact-attribute extraction; require Service filters.specification; add configurable canonical exact-attribute metadata for Product (source field or controlled extraction from Name/Description); enforce Qdrant exact match + deterministic post-filter; reindex affected product points; retain semantic behavior for requests without strict specification.
- No workflow configuration, sheet, Qdrant point or customer data was changed. T-492 remains FAIL pending candidate implementation/regression. No new test number added.



---

## Isolated exact-specification contract candidate — Execution 4420 (2026-11-07)

- Candidate workflow: `CRM T-492 Exact Specification Contract — Synthetic No I/O` (`EfGsj16PbKy3dTPX`), 2 nodes, manual-only, inactive/unpublished.
- Execution 4420 completed SUCCESS in 147 ms with **12/12 assertions PASS_CANDIDATE**.
- Covered:
  1. plain 5W30 normalization;
  2. hyphenated 5W-30 normalization;
  3. Persian-digit ۵W۳۰ normalization;
  4. extraction of one requested exact grade;
  5. detection of explicit multi-grade comparison;
  6. exact Product results 1001 and 1006 only;
  7. exclusion of wrong grades 1005 (5W40) and 1004 (10W40);
  8. fail-closed behavior for missing specification (1099) and conflicting specification (1098);
  9. exact Service result 2001 only;
  10. no silent fallback when exact 0W20 has no matching result;
  11. semantic retrieval unchanged when the request has no exact specification;
  12. explicit comparison retains only the two requested grades.
- No Google Sheets, HTTP, Gemini, Qdrant, database, sender or customer data operations occur in this candidate.
- This is a deterministic in-memory contract pass only. It does **not** yet fix or prove the active Product Indexer/main workflow. T-492 remains FAIL until the exact-attribute logic is integrated into isolated Product/Service query and retrieval candidate paths, reindexed where needed, and the direct Qdrant regressions pass.
- Candidate remains inactive; Main and all three shared lookup child workflows remain inactive.


---

## Expanded query-normalization and filter-plan candidate — Execution 4421 (2026-11-07)

- Candidate workflow `EfGsj16PbKy3dTPX` was expanded from 12 to 16 assertions, then run manually as Execution 4421.
- Execution 4421: SUCCESS, **16/16 PASS_CANDIDATE**, zero failures; approximately 160 ms.
- Four new checks directly model the observed Query Builder defect:
  1. Product Query Builder text includes 5W30 but filters omit it → deterministic normalizer adds `filters.specification=5W30`; Product backend plan requires exact post-filter.
  2. Service Query Builder text includes 5W30 but filters omit it → normalizer adds `filters.specification=5W30` and builds Qdrant `metadata.Specification=5W30`.
  3. Query says 5W30 while model filter says 5W40 → fail closed with `request_filter_conflict`.
  4. Explicit 5W30 vs 5W40 comparison remains a two-spec comparison and is not collapsed to one grade.
- The preceding 12 assertions continue to pass: grade extraction/normalization, exact Product/Service matches, mismatch/unknown/ambiguous exclusion, no-match no-fallback, no-spec semantic behavior, and explicit comparison filtering.
- Workflow remains inactive/unpublished (2 nodes), manual-only. No HTTP, Sheets, Gemini, Qdrant, database or sender I/O.
- Execution 4421 supersedes the earlier 12-assertion revision 4420; do not add 12+16 as a cumulative total. Latest accepted candidate matrix is 16/16.
- This remains a contract candidate only. T-492 remains FAIL until the exact-attribute normalizer and Product/Service retrieval logic are integrated into an isolated copy of the real paths and direct Qdrant regressions pass.



---

## Actual Qdrant read-only Product candidate — Execution 4423 (2026-11-07)

- Candidate workflow: `CRM T-492 Product Search + Exact Spec Filter — Read Only Candidate` (`IrzZTVpsncdMiv2t`), 5 nodes, manual-only, inactive/unpublished.
- Execution 4422 first attempt failed only at Gemini embedding with a DNS resolution error. No Qdrant request was made in that attempt.
- Execution 4423 retry completed SUCCESS across all five nodes:
  - Prepare Exact Product Query: SUCCESS.
  - Gemini embedding: SUCCESS, 3.629s, 3072-dimensional vector.
  - Qdrant Search against the existing `products` collection: SUCCESS, 398ms; returned four points.
  - Exact-spec post-filter: SUCCESS, 38ms.
- Raw Qdrant rows:
  - 1006 — 5W30, score 0.89480996;
  - 1001 — 5W30, score 0.8931551;
  - 1005 — 5W40, score 0.85168666;
  - 1004 — 10W40, score 0.81815124.
- Candidate output:
  - exact_matches_found;
  - exact IDs retained: 1006 and 1001;
  - excluded 1005 as specification_mismatch (5W40);
  - excluded 1004 as specification_mismatch (10W40).
- The candidate used Gemini embedding + Qdrant `POST /collections/products/points/search` only. No index/upsert, Sheet read/write, CRM lookup/write, customer send, or Main workflow invocation occurred.
- Candidate remains inactive/unpublished. The active Product Indexer and Main workflow were not changed.
- T-492 interpretation:
  - exact Product retrieval with post-filter: PASS_CANDIDATE on actual Qdrant data;
  - Service exact Qdrant filter: PASS on 4418 when `Specification=5W30` is passed;
  - Query Builder omission of Specification still requires deterministic normalization in an isolated Main/Lookup integration candidate;
  - active Product Indexer still drops Product `filters.specification`, so T-492 is **not finally closed**.
- A transient Gemini DNS error in 4422 recovered immediately in 4423; do not mark Groq/Gemini credentials invalid from that single error.
- No test number added; final finish line remains T-499.



---

## Product Query Builder omission repair + actual Qdrant read — Execution 4425 (2026-11-07)

- Updated read-only candidate `IrzZTVpsncdMiv2t` so the preparation node now starts with the exact Product Query Builder output shape captured in actual Main execution 4412:
  - query: `price and inventory of 5W30 motor oil for Peugeot 206`
  - model filters: category + car only; no specification.
- Deterministic normalizer extracted `5W30` from the query and added `filters.specification=5W30`, preserving the original model filters separately and selecting `qdrant_broad_search_then_exact_post_filter`.
- Execution 4424 proved the normalizer successfully produced the correct specification filter, but Gemini embedding hit a transient DNS failure.
- Execution 4425 retry: full 5-node candidate SUCCESS:
  - Normalizer: PASS; `filters.specification=5W30`.
  - Gemini embedding: PASS, 3072 dimensions, 64.713s.
  - Qdrant Product search: PASS, 1.047s, four live Product points returned (1001, 1006, 1005, 1004).
  - Exact post-filter: PASS, 96ms.
- Final exact set: 1001 and 1006 (both 5W30).
- Excluded: 1005 as 5W40 specification_mismatch; 1004 as 10W40 specification_mismatch.
- No external writes, index/upsert, Sheets, CRM, sender or Main invocation. Candidate stays inactive.
- This is strong actual-data candidate proof for Product query normalization + Qdrant search + deterministic post-filter. It does not change active Product Indexer or Main; T-492 remains open pending isolated Service integration and promotion/regression review.


---

## T-492 real Product/Service read-only candidate integration — executions 4426–4430 (2026-11-07)

### Product candidate — workflow `IrzZTVpsncdMiv2t`
- Five-node manual-only candidate; inactive/unpublished; existing Google Gemini API credential attached to the embedding node.
- Its input fixture mirrors the actual Product Query Builder output observed in Main 4412: query text includes 5W30, while model-produced filters contain only Category + Car and omit specification.
- Deterministic normalizer extracted `5W30` from the query and added `filters.specification=5W30`; candidate backend plan is broad semantic Qdrant retrieval followed by exact deterministic post-filter.
- Execution 4426 SUCCESS:
  - Gemini embedding created (3072 dimensions; this particular call was unusually slow at 56.783s).
  - Qdrant Product collection returned 4 raw candidates: 1001/1006 (5W30), 1005 (5W40), 1004 (10W40).
  - Post-filter kept only 1001 and 1006; excluded 1005 as specification_mismatch (5W40) and 1004 as specification_mismatch (10W40).
- Product execution 4429 was a second independent control after a transient Google location error in Service execution 4428: Gemini embedding succeeded in 1.475s, Qdrant returned 4 candidates, post-filter again returned only IDs 1001/1006 and excluded 1005/1004.
- Candidate used live Gemini embedding and read-only Qdrant Product search against the existing collection. It did not write/reindex any point.

### Service candidate — workflow `13jmQ3UgtImmlCK0`
- Five-node manual-only candidate; inactive/unpublished; existing Google Gemini API credential attached to its embedding node.
- Its input fixture mirrors actual Service Query Builder output observed in Main 4412: query text includes 5W30, while model-produced filters contain Category + Car + Related_Product and omit Specification.
- Deterministic normalizer extracted `5W30` and added `filters.specification=5W30`; Qdrant filter uses exact `metadata.Specification = 5W30`.
- Execution 4428 initially failed before Qdrant with HTTP 400 / `FAILED_PRECONDITION` / `User location is not supported for the API use.` from Gemini embedding.
- A nearby Product control (4429) succeeded with the same Gemini credential/endpoint, and Service rerun 4430 also succeeded. Therefore 4428 is logged as a transient/non-deterministic Google API location response, not proof that the new VPN route is persistently unsupported.
- Execution 4430 SUCCESS:
  - Gemini embedding dimension 3072, 1.030s.
  - Qdrant Service collection exact filter returned only Service_ID 2001, Specification 5W30; Service_ID 2002 (10W40) was excluded.
  - Post-verifier confirmed one exact result, 30-minute duration and available status.
- Candidate used live Gemini embedding and read-only Qdrant Service search. It did not write/reindex any point.

### Exact workflow state read-back after tests
All seven relevant workflows were read individually; each is `active=false` and `activeVersionId=null`:
- Main `bale_crm 2` (`5JoiNHqrA5YFLnYS`), 70 nodes, version `1d12204a-7cb0-4a86-8ef3-930f0eda24bc`.
- Product Lookup (`Sos2bwKzNFh1Bnoq`), 4 nodes.
- Service Lookup (`gONgzHHGqdCHDDge`), 4 nodes.
- CRM Lookup (`gYngKOS3UiiGj9l2`), 4 nodes.
- Synthetic contract candidate (`EfGsj16PbKy3dTPX`), 2 nodes.
- Product Qdrant read candidate (`IrzZTVpsncdMiv2t`), 5 nodes.
- Service Qdrant read candidate (`13jmQ3UgtImmlCK0`), 5 nodes.

### T-492 status and limitations
- Synthetic exact-spec contract remains 16/16 PASS_CANDIDATE (Execution 4421).
- Product real-Qdrant read + deterministic post-filter: PASS_CANDIDATE (4426 and 4429).
- Service real-Qdrant exact Specification filter and verifier: PASS_CANDIDATE (4430; 4418 prior direct positive test).
- This is not yet an operational code fix. Active Product Indexer and Main were not modified. T-492 remains FAIL pending controlled integration into an isolated copy of the real query and retrieval paths plus regression.
- Product's current collection has no structured Specification metadata; the candidate infers grade from Name/Description after a broad top-50 Qdrant search. This worked on current data but large-collection recall and records ranked below top-50 remain open. Before release, consider a configured structured product attribute + reindex strategy, preserving source provenance and safe no-spec semantic retrieval.
- The candidate query-builder outputs are deterministic fixtures shaped from the real Main 4412 model outputs, not new LLM inference calls. Real Gemini embedding and Qdrant search were executed.
- No Google Sheets write, CRM write, Qdrant upsert, indexing operation, outbound send, or customer event processing occurred.
- Main and all three lookup children remain inactive. Final test remains T-499; no test number was added.



---

## Product collection census and exact-grade live Qdrant matrix — executions 4431–4432 (2026-11-07)

### Execution 4431 — full scroll census for Peugeot 206 motor oil
- Workflow: `CRM T-492 Product Grade Census — Qdrant Read Only` (`BorpF12MRt52iUi6`), 4 nodes, manual-only, inactive.
- Qdrant `points/scroll` with exact payload filter `metadata.Car=پژو 206` + `metadata.Category=روغن موتور`, limit 200, `with_payload=true`, `with_vector=false`.
- Execution SUCCESS; returned all 4 records and `next_page_offset=null`, so the filtered census is complete.
- Records:
  - Product_ID 1001 — 5W30, توتال.
  - Product_ID 1006 — 5W30, الف.
  - Product_ID 1005 — 5W40, کاسترول.
  - Product_ID 1004 — 10W40, کاسترول.
- Grade distribution: 5W30 = 2; 5W40 = 1; 10W40 = 1; no missing/ambiguous grade in this four-record slice.
- This confirms that the Product candidate's limit 50 broad retrieval covered the entire current Peugeot 206 motor-oil subset (4/4). It does not prove the same for every car/business or larger collections.

### Execution 4432 — live Qdrant census grade regression
- Same inactive 4-node census workflow, expanded with five deterministic assertions over the actual scroll result.
- Execution SUCCESS, **5/5 PASS_CANDIDATE**:
  1. exact 5W30 → IDs 1001 and 1006;
  2. exact 5W40 → ID 1005;
  3. exact 10W40 → ID 1004;
  4. explicit 5W30 + 5W40 comparison → IDs 1001, 1005 and 1006;
  5. exact 0W20 → empty result, with no semantic fallback.
- This is a live-Qdrant read-only candidate regression, not a Sheet/Indexer update.

### All relevant workflow states rechecked
At the end of 4432, all eight relevant workflows were read individually; every one was `active=false` and `activeVersionId=null`:
- `bale_crm 2` — 70 nodes, unchanged version `1d12204a-7cb0-4a86-8ef3-930f0eda24bc`.
- Product Lookup, Service Lookup, CRM Lookup — all inactive.
- Contract candidate (`EfGsj16PbKy3dTPX`), Product search candidate (`IrzZTVpsncdMiv2t`), Service search candidate (`13jmQ3UgtImmlCK0`), and Product census candidate (`BorpF12MRt52iUi6`) — all inactive.

### Current T-492 assessment
- Deterministic exact-spec contract: 16/16 PASS_CANDIDATE (4421).
- Product real Qdrant search + exact post-filter: 4426 and 4429 PASS_CANDIDATE (two exact results, two wrong-grade exclusions).
- Service real Qdrant exact Specification filter: 4430 PASS_CANDIDATE (only Service_ID 2001).
- Complete Product subset census and actual-data grade matrix: 4431 complete; 4432 5/5 PASS_CANDIDATE.
- The transient Google Gemini 400 location response in 4428 was followed by successful Product embedding in 4429 and Service embedding in 4430; it is not currently classified as a persistent VPN/location outage.
- **T-492 remains FAIL as a release gate** because active Product Indexer/Main were not modified and no integrated candidate with the real Query Builder nodes has been regression-tested end-to-end. Current Product exact filtering infers the grade from Name/Description after top-50 semantic retrieval; the current filtered subset is completely covered, but scale/general-business recall is still open.
- Before reindex/production integration, inspect the actual Product Sheet column contract and choose a stable normalized technical-spec field or a configurable domain-specific extractor. Keep unknown/multiple contradictory specifications fail-closed.
- All work was read-only with respect to business data: no Sheets writes, Qdrant upserts, indexing runs, CRM writes, customer message sends, or real inbound events.
- Finish line remains T-499; no additional test numbers were introduced.



---

## Actual Product source-tab audit — executions 4433–4434 (2026-11-07)

### Execution 4433 — Product schema audit
- Inactive 3-node workflow: `CRM T-492 Product Sheet Schema Audit — Read Only` (`4IuVHs0qIaiL3C0U`).
- Reused the existing `Google Sheets account` OAuth credential, workbook `Bale_CRM_Test`, tab `product`.
- Read succeeded in 2.281s; no write operation.
- Tab has 20 rows (n8n includes `row_number`) and exactly these business-data columns:
  `Product_ID, Name, Category, Price, Inventory, Brand, Car, Description`.
- No explicit `Specification`, `Grade`, `Viscosity`, or technical-spec field exists in the current source sheet.

### Execution 4434 — full 20-row technical-grade classification
- Read succeeded in 1.849s, 20 rows, then deterministic extraction ran over every product Name and Description.
- Grade distribution:
  - 5W30: 3 products.
  - 10W40: 5 products.
  - 5W40: 1 product.
  - No viscosity grade found: 11 products.
- The 9 viscosity-grade records are the oil-motor products; the other 11 records are filters, batteries and brake pads where viscosity grade is not applicable.
- Each of the 9 oil products has exactly one normalized grade found in Name and/or Description; no conflicting-grade oil row was seen in this dataset.
- No price/inventory/customer PII was included in the audit output. Read-only only.

### Data-model conclusion for T-492
- Adding `filters.specification` alone cannot work for Product because the source sheet has no structured Specification column and the active Product Indexer ingestion payload does not currently create a structured exact-spec field.
- For this current dataset, a deterministic index-time derived attribute can be safely populated from Name/Description:
  `technical_attributes.viscosity_grade = 5W30 | 5W40 | 10W40`.
- This should be generic/configurable, not a hard-coded oil-only field for every business: Business_Config_Master should define the attribute key, applicable product categories, source fields, extraction/normalization rule, and fail-closed behavior. For domains with a real source column, explicit source value should take precedence over derived text.
- Recommended Qdrant payload projection for candidate work:
  - preserve source fields and values unchanged;
  - add normalized exact attributes and provenance (which source fields supported extraction);
  - represent `unknown` and `ambiguous` separately; neither qualifies as an exact match;
  - add Business_ID tenant boundary as required by separate T-491 fix.
- Avoid adding a new Product sheet column or performing a reindex until the combined T-491 tenant-safe identity/payload contract is agreed and tested in an isolated candidate.
- Product source schema audit candidate remains inactive; no source cells or Qdrant points changed.



---

## Qdrant tenant and Product exact-attribute projection candidate — 2026-11-07 (executions 4435, 4437–4442)

### Live Qdrant environment (4435 and post-cleanup 4442)
- Qdrant is version 1.18.2, commit `44ad62f8cd69642be5afa6441612525e24a0d063`.
- Existing `products` collection is green with 20 points; existing `services` is green with 50 points. Both use 3072-dimensional Cosine vectors, and both have empty payload schemas (no Business_ID or exact-attribute payload indexes).
- Execution 4442 repeated the GET-only audit after test cleanup and returned identical point counts/configuration. No existing collection was modified.

### T-491 isolated Qdrant candidate (4437–4439)
- Workflow `fRahUBqNxik3zh46`, 15 nodes, inactive/manual-only.
- Created temporary Product and Service collections, tenant keyword payload indexes (`Business_ID`, `is_tenant=true`) and exact-attribute keyword indexes.
- Execution 4437 passed 12/12 candidate assertions on synthetic two-tenant Product and Service data, including same raw IDs across tenants, UUIDv5 separation, four exact tenant-scoped reads, unknown/ambiguous exclusion and candidate-code fail-closed/spoof controls.
- Execution 4438 independently read back persisted payload schema: 4/4 PASS.
- Execution 4439 deleted both exact temporary collections; collection list returned only `products` and `services`.
- The candidate tenant/spoof controls do not constitute a live gateway/authentication or mutation-boundary test.

### T-492 + T-491 Product projection candidate on actual source-shaped rows (4440–4442)
- Candidate workflow `8aztzX0f0u0RLUNm`, 14 nodes, inactive/manual-only.
- Uses 20 Product row values from read-only Sheet audit 4433 (no Price/Inventory), plus synthetic controls for unknown, ambiguous, explicit-vs-text conflict, Persian digits, hyphenated grade and same Product_ID in another tenant.
- Execution 4440 passed **20/20 PASS_CANDIDATE** against a temporary Qdrant collection:
  - exact A001 / Peugeot 206 / motor_oil 5W30: 1001, 1006, 1100, 1101, 1102;
  - 5W40: 1005 only;
  - 10W40 in A001: 1004 only;
  - 10W40 in BIZ_B_TEST: Product_ID 1001 only;
  - 0W20: no results, no fallback;
  - tenant A scroll: 25/25 A001 points, no B tenant point;
  - IDs 1099/1098 (unknown/ambiguous) had no exact technical attribute;
  - trusted A001 survived an untrusted request-body Business_ID=BIZ_B_TEST and untrusted attribute=10W40.
- Candidate configuration extension is `domain_configs.technical_specs.attributes.product[]` (attribute key, applicability categories, explicit/derived source fields, extractor/normalizer ID and strict-search flag). This is candidate-only; the live Business_Config_Master Sheet was not changed.
- Execution 4441 deleted only `products_t491_t492_projection_20261107`; read-back showed only the two original collections.
- Execution 4442 confirmed original counts remain products=20 and services=50 with empty payload schemas.

### Current gate interpretation
- T-491 remains PARTIAL / RELEASE OPEN: tenant-index capability, UUIDv5 identity and search isolation have candidate proof. Actual ingestion webhook's trusted Business_ID source, live Indexer integration, tenant-scoped update/delete, concurrent write ordering and idempotent re-upsert are still open.
- T-492 remains PARTIAL CANDIDATE / RELEASE FAIL: exact projection passed 20/20 in isolated Qdrant, but the active Product Indexer and Main Query Builder were not changed. Execution 4412 still shows Product Query Builder omits the requested specification; active Product Indexer still lacks Product exact-attribute filtering.
- `Product Indexer` remains active on version `9c2e7a59-cdc4-4436-a174-5b5c33d69055`; no edits were made. `bale_crm 2` remains inactive on version `1d12204a-7cb0-4a86-8ef3-930f0eda24bc`.
- Detailed result/evidence: [T491_T492_PRODUCT_INDEX_PROJECTION_CANDIDATE_RESULTS_2026-11-07.md](T491_T492_PRODUCT_INDEX_PROJECTION_CANDIDATE_RESULTS_2026-11-07.md).
- Test finish line remains T-499; no additional test numbers were introduced.


---

## Follow-up T-491/T-492 actual Gemini → Qdrant candidate and T-493 credential health — 2026-11-08

- T-491/T-492 candidate workflow `CuCAeG5EzjEAeI50`, 23 nodes, inactive/manual-only; execution **4491** completed successfully.
- 20 read-only audited Product rows plus one synthetic BIZ_B_TEST duplicate of Product_ID 1001 passed through the actual Gemini `embedContent` API using the existing Google Gemini credential. 21 vectors, each 3072 dimensions, were produced.
- Candidate created its own temporary 3072/Cosine Qdrant collection with Business_ID keyword/`is_tenant=true` and exact-grade keyword indexes; projected 21 UUIDv5 points.
- Same 21 points were upserted twice; point count remained 21. Exact filter matrix **5/5 PASS**: 5W30 → 1001/1006; 5W40 → 1005; 10W40 → 1004; 0W20 → empty; B tenant duplicate ID 1001 → BIZ_B_TEST only.
- A scroll=20, B scroll=1; deleting A001/1001 left BIZ_B_TEST/1001 intact. Candidate assertions **10/10 PASS_CANDIDATE**.
- The first collection create attempt exposed a 21-item fan-out; Create Collection was changed to executeOnce=true. Successful run then created one collection and performed the intended 21 embedding calls.
- Execution 4491 cleaned its temporary collection. Prior empty leftovers audited by 4492 and deleted by 4493. Post-test Qdrant GET audit 4502: Qdrant 1.18.2; original products=20 and services=50, both payload schemas empty/no tenant index; Phase 4 collections were present and untouched.
- This proves real Gemini embedding and isolated Qdrant projection/upsert/filter/mutation behavior only. It does not test authenticated Apps Script webhook ingress, active Product Indexer graph or Main integration. Exact searches used a stored product vector and structured filters; this is not semantic recall benchmarking.
- T-491 remains PARTIAL / RELEASE OPEN; T-492 remains PARTIAL CANDIDATE / RELEASE FAIL.

### T-493 — Groq organization restriction result

- Inactive smoke workflow `lTrzpy8mTuNLvcxP`, 18 nodes.
- Execution 4497: six role credentials all failed with `Organization has been restricted. Please reach out to support if you believe this was in error.`
- Execution 4498: spare credentials `grok n1` and `grok n2` failed with the same response.
- Eight tested credentials total; both GPT-OSS-20B and GPT-OSS-120B were tested. No DNS/timeouts/429 signal appeared. This is not a VPN/network troubleshooting signal.
- Remaining spare keys `grok n3`–`grok n14` are untested. T-493 remains open/failed for tested credentials; full pool health is unknown.
- Groq model permission errors are distinct documented responses; exact organization restriction should be escalated through Groq Console/Support. Evidence and guidance: [Groq credential restriction report](GROQ_CREDENTIAL_ORGANIZATION_RESTRICTION_SMOKE_TEST_2026-11-08.md).

### New test workflow backups

- `workflow-backups/2026-11-08/t491-t492-gemini-qdrant-and-groq-smoke-candidates.json`: 6 manual-only inactive workflows / 62 nodes. Credential metadata only, no secrets.


## T-491/T-492 Service actual Gemini → Qdrant candidate — Execution 4504 (2026-11-08)

- Read-only Services source audit 4503: 50 rows; explicit Specification field exists, with heterogeneous values: 5W30 (2), 10W40 (3), blanks (6), battery ratings (55Ah/50Ah/66Ah), brake positions (جلو/عقب) and استاندارد. Preserve Specification as a generic explicit exact value; do not hard-code all services to viscosity_grade.
- Candidate workflow `UL4lYU1r5HlSncFR`, 24 nodes, inactive/manual-only; actual Service source read + 51 real Gemini 3072-dim embeddings + isolated Qdrant.
- Execution 4504: **10/10 PASS_CANDIDATE**. Business_ID keyword/is_tenant=true and metadata.Specification keyword indexes; 51 UUIDv5 points; upsert replay count remained 51.
- Exact search matrix 5/5: A001 Peugeot 206 5W30 → Service_ID 2001; A001 Peugeot 207 5W30 → 2003; A001 Peugeot 206 10W40 → 2002; 0W20 → empty; BIZ_B_TEST duplicate Service_ID 2001 → B only.
- Tenant A scroll 50 points and tenant B 1 point. A-scoped deletion of Service_ID 2001 preserved B's same-ID point. Temporary collection removed.
- Post-run GET-only Qdrant audit 4505 confirms original products=20/services=50 unchanged, both empty payload schema/no Business_ID index; Phase 4 collections untouched.
- Full report: [T492_SERVICE_INDEXER_GEMINI_QDRANT_CANDIDATE_2026-11-08.md](T492_SERVICE_INDEXER_GEMINI_QDRANT_CANDIDATE_2026-11-08.md).
- T-491 remains PARTIAL / RELEASE OPEN; T-492 remains PARTIAL CANDIDATE / RELEASE FAIL because no authenticated ingress nor active Product/Service Indexer/Main integration has been deployed.

