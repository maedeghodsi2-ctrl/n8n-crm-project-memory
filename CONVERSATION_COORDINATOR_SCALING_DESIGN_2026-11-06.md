# Conversation Coordinator & Scaling Design — 2026-11-06

Project: bale_crm 2 / Phase 1 response system
Main workflow: `5JoiNHqrA5YFLnYS`
Current main draft: `1d12204a-7cb0-4a86-8ef3-930f0eda24bc` (70 nodes, inactive/unpublished)
Status: Architecture proposal backed by current workflow inspection and synthetic concurrency probes. No coordinator implementation or production activation yet.

## Executive decision

**Do not duplicate the full workflow as the first scaling mechanism.** Keep one inbound gateway and one conversation coordinator, then allow multiple independent worker executions to process different conversations concurrently. Enforce one active lease per conversation so that messages within the same chat are ordered and never processed by two answer workers at once.

The target topology is:

```text
Channel webhook(s)
      |
      v
Inbound Gateway / Normalizer
      |
      | durable event insert + idempotency
      v
Conversation Inbox / Coordinator
      |
      | debounce, sequence, per-conversation lease
      v
Dispatcher / Worker Pool
      |
      +---- Worker execution A (conversation A)
      +---- Worker execution B (conversation B)
      +---- Worker execution C (conversation C)
      |
      v
Shared read services
  - Customer State / CRM Lookup (Google Sheets)
  - Product Lookup -> Product Indexer -> Gemini embedding -> Qdrant products
  - Service Lookup -> Product Indexer -> Gemini embedding -> Qdrant services
      |
      v
bale_crm 2 answer system
  - Customer State
  - CRM Question Prioritizer
  - Product Evidence (conditional)
  - Service Evidence (conditional)
  - Response Strategy
  - Response Writer
  - Response Guard
      |
      v
Response result (send path remains out of scope / inactive)
```

The coordinator and its durable store are shared by all worker copies, if copies are ever introduced. Workers must not have independent inboxes or independent locks.

## Why this architecture fits the current project

### Current n8n graph

- `bale_crm 2` has 70 nodes and 15 Groq model nodes.
- Its trigger is `When Executed by Another Workflow`; it is a sub-workflow and remains inactive/unpublished.
- The parent calls Product Lookup, Service Lookup and CRM Lookup sub-workflows.
- Product Lookup and Service Lookup call the same active `Product Indexer` webhooks (`product-search` / `service-search`).
- CRM Lookup reads `CRM_Final` from the same `Bale_CRM_Test` spreadsheet.
- Main also reads `Customer_State` and `Business_Config_Master`.
- The current Business Profile loader reads the Business_Config_Master tab without a per-row Business_ID filter in the Google Sheets node; the downstream Code node filters the returned rows against the trusted Business_ID. That means the full tab is loaded for each main execution today.

### The current concurrency evidence

- A 7-node temporary read-only harness started Product Lookup, Service Lookup and CRM Lookup from one manual execution (4252). All services returned successfully, but timestamps showed the three branches ran sequentially inside that single execution: Product, then Service, then CRM. Do not describe the branches in one execution as parallel based on this test.
- Three separate manual executions (4258, 4264, 4270) were started concurrently with unique synthetic customer IDs. All three completed successfully. Their execution intervals overlapped:
  - 4258: 05:12:47.966Z–05:12:54.856Z
  - 4264: 05:12:53.739Z–05:13:00.192Z
  - 4270: 05:12:57.994Z–05:13:04.694Z
- Their child Product, Service and CRM lookup executions also overlapped across different parent executions. For example, execution 4265 Product Lookup overlapped 4263 CRM Lookup; execution 4271 Product Lookup overlapped 4269 CRM Lookup.
- This is a **preliminary PASS for overlapping independent manual executions**, not a production concurrency or load-test result. n8n's production concurrency controls apply to trigger/webhook production executions and not to manual or sub-workflow executions. The active production setting and deployment mode of this n8n instance are not exposed by the current MCP read tools and remain unknown.

### Shared retrieval and data services

- Product Lookup, Service Lookup and CRM Lookup are reusable shared services. Keep them shared for multiple worker copies of the same business.
- Product/Service search requests reach the same active Product Indexer. Searches embed each query using the configured Gemini embedding endpoint and then issue read-only Qdrant searches against `products` or `services`.
- The Product Indexer also has an indexing path that upserts Qdrant points. Do not duplicate its indexing writer merely to scale answer workers.
- Qdrant is suitable for independent read requests. However, concurrent writes to the same point need a deliberate ordering/idempotency strategy. Qdrant documents that simultaneous updates to one point can diverge across replicas when ordering is weak; `medium` or `strong` ordering can serialize writes where required.
- Current Product Indexer point IDs are the raw `Product_ID` or `Service_ID`. Current indexed metadata does not include a `Business_ID` filter, and the search filter construction does not add a business-tenant filter. This is acceptable only for the current single-business dataset assumption. It is **not ready for multiple different businesses sharing the same Qdrant collections** if record IDs can collide or tenant records can be mixed.

### Google Sheets

The same spreadsheet can be read by multiple workers, but it is not a transactional queue or lock manager. Official Sheets API quota documentation lists per-minute limits (300 read/write requests per project and 60 per user per project) and recommends a maximum of one concurrent request per spreadsheet per second in troubleshooting guidance. This can become a bottleneck when every message independently reads Business_Config_Master and Customer_State, and some messages also invoke CRM Lookup.

Design response:
- Debounce/batch messages before reading Customer_State and CRM_Final.
- Load Business_Config_Master once per business and cache it with a short, explicit TTL/version check; do not reload all rows for every message unless the cache is invalidated.
- Keep customer-specific state reads fresh at the start of each conversation batch.
- Invoke CRM Lookup only when planning says it is needed.
- When Phase 2 writes are eventually implemented, funnel them through a single persistence service/ordered write queue per spreadsheet and use batch writes/backoff. Phase 2 is still out of scope.

## Conversation Coordinator contract

### Canonical keys

- `conversation_key = Business_ID + Channel + canonical Customer_ID`
- `message_idempotency_key = Business_ID + Channel + Provider_Message_ID`
- `batch_key = conversation_key + first_message_sequence + last_message_sequence`

A message must not be keyed only by Customer_ID: one customer may exist in multiple businesses or channels.

### Durable inbound event

Recommended fields:

| Field | Purpose |
|---|---|
| Business_ID | Trusted tenant scope; never accepted from user-authored text |
| Channel | Bale, WhatsApp, Telegram, etc. |
| Customer_ID | Canonical sender/customer identifier |
| Provider_Message_ID | Provider's stable event/message ID |
| Provider_Event_At | Provider timestamp, when available |
| Received_At | Gateway receipt timestamp |
| Received_Sequence | Monotonic per-conversation ordering sequence |
| Message_Text / Payload_Ref | Content or durable reference to raw content |
| Event_Status | received, queued, claimed, processed, retry, dead_letter |
| Idempotency_Key | Unique key across provider retries |
| Batch_ID | Assigned conversation batch |
| Attempt_Count | Recovery and retry accounting |

The gateway must persist the event before acknowledging it upstream. Replayed provider events with the same idempotency key must not create another queue event.

### Conversation state and lock

Recommended state per `conversation_key`:

- `last_received_sequence`
- `last_processed_sequence`
- `pending_first_at`
- `pending_last_at`
- `next_run_at`
- `active_batch_id`
- `lease_token` (fencing token)
- `lease_until`
- `lease_heartbeat_at`
- `version`

The claim operation must be atomic. A worker may claim a conversation only when no unexpired lease exists. Every writeback from a worker must include the lease/fencing token so an expired worker cannot overwrite a newer worker's result. A timeout/recovery process may reclaim an expired lease and retry the pending batch.

The current n8n Data Table node supports get/insert/update/upsert operations, but the project has no Phase 1 inbound queue table and no confirmed unique constraint / compare-and-set contract for safe distributed locking. Do not treat a read-then-insert Data Table pattern as an atomic distributed lock. Prefer PostgreSQL transactions with unique constraints and conditional claim updates, or Redis with atomic lock/stream operations. The final store depends on the actual n8n hosting/runtime and available infrastructure confirmed in T-478.

### Debounce and batch rules

Do not fix a debounce interval by intuition. Test quiet windows of 0.5, 1.0, 1.5 and 2.0 seconds with a maximum batch wait of 3–5 seconds, then choose the smallest value that groups natural follow-ups without making answers feel slow.

1. Every inbound message is persisted immediately with a sequence and idempotency key.
2. The coordinator schedules the conversation after the configured quiet window.
3. When a worker claims a batch, it freezes a sequence watermark (for example, all pending events through sequence 104).
4. The worker builds one current request from those messages in order, while retaining original message IDs and timing metadata.
5. Any message arriving after the watermark stays pending for the next batch; it is never appended to a context already being processed.
6. The worker completes only against its current batch ID and lease token, releases the lease, and then checks for pending events before exiting.
7. If only a greeting is present after the quiet period, the existing direct-reply bypass may be used. If a business request arrives within the same debounce window, the system should prefer one business response over a separate greeting plus business response.
8. If a later message arrives after the greeting response is already committed, it becomes the next batch and is processed normally.

### Required behavior for the example burst

Incoming messages:

1. `سلام`
2. `قیمت روغن کاسپین پراید با تعویض چقدره؟`
3. `گارانتی هم داره؟`
4. `ساعت کاری‌تون چطوریه؟`

Expected:
- All four events are persisted exactly once and ordered.
- If all arrive within the debounce window, the coordinator can create one batch containing all four, with the last three linked to the first product/service request where appropriate.
- If message 1 is already answered before messages 2–4 arrive, messages 2–4 form a second batch; the worker must not reprocess message 1.
- `گارانتی هم داره؟` must resolve against the correct product/service context from the preceding message and not an unrelated product from stale history.
- Opening hours must be answered from configured business information or remain explicitly unknown; never inferred.
- At no point may two workers hold a valid lease for the same conversation.

## Scale decision: one workflow vs duplicates

| Option | Decision | Reason |
|---|---|---|
| One inbound gateway + many concurrent workflow executions | Preferred first | Keeps one idempotency and ordering boundary while different conversations run in separate executions |
| n8n Queue Mode + multiple workers | Preferred self-hosted scale path if runtime supports it | n8n's documented scaling path; worker count/concurrency can be tuned |
| Duplicate the entire parent workflow for the same business | Not the first choice | Duplicates configuration and maintenance but continues calling shared child workflows unless references are changed; does not solve same-conversation ordering |
| Clone all Product/Service/CRM sub-workflows | Not recommended for same business | Causes duplicate maintenance and risk of divergent search/write behavior; shared read services are desirable |
| One dedicated worker workflow per credential/account | Possible later, after profiling | Lets a central dispatcher assign a role to a tested key pool, but all workers must share the same conversation lock and state store |
| Duplicate the whole stack for a different business | Only after tenant-isolation gates | Current Qdrant payload/search path lacks Business_ID scoping; Google Sheet configuration/data also needs verified tenant scoping |

### Same business copies

For multiple copies serving the same business, they should share:
- the same inbound inbox and conversation coordinator,
- the same Google Sheets workbook and customer state,
- the same Product Lookup / Service Lookup / CRM Lookup sub-workflows,
- the same Product Indexer and Qdrant collections,
- the same idempotency and per-conversation lease store.

Only the worker/model execution capacity should scale. If model credentials are assigned by workflow node, the dispatcher may choose among a small set of fixed-credential worker copies. Do not create independent inbound triggers for each copy; a single gateway must select the worker.

### Different businesses in the future

Before onboarding another business into the shared Qdrant collections:
- Add trusted `Business_ID` to every product/service Qdrant payload and every search filter.
- Prevent cross-business point-ID collisions: use tenant-namespaced point IDs or separate collections.
- Add `Business_ID` filtering to every Sheets read, CRM lookup and cache key.
- Test that no result from another business can enter Product Evidence or Service Evidence.
- Only then decide whether business-specific copies are needed. A shared worker template is still the default.

## Capacity runtime choice

The current n8n instance's execution mode, hosting plan, production concurrency limit, worker count, Redis state and database type are not exposed by the available MCP tools.

- If self-hosted: evaluate queue mode with Redis + PostgreSQL and a worker pool. n8n documents a worker concurrency default of 10 and recommends worker concurrency of 5 or higher, subject to the database connection pool and workload.
- If n8n Cloud: concurrency is determined by the plan; queue mode/worker configuration is available only for Cloud Enterprise through n8n. The instance plan and concurrency cap must be read from the n8n UI.
- In both cases, n8n's native production concurrency cap is not a replacement for a per-conversation lease: it limits executions globally, not duplicate work for one customer.

## Current test evidence

| Execution | Purpose | Result |
|---|---|---|
| 4252 | One execution, Product + Service + CRM shared reads | All successful; the branches ran sequentially inside the same execution. Product search returned 5W40 and 10W40 for a 5W30 query; Service returned a 5W30 match; CRM returned 0 rows for synthetic ID. |
| 4258 | First independent synthetic conversation | Success |
| 4264 | Second independent synthetic conversation started while 4258 was still active | Success; execution interval overlaps 4258 |
| 4270 | Third independent synthetic conversation started while 4264 was still active | Success; execution interval overlaps 4264 |
| 4259/4261/4263, 4265/4267/4269, 4271/4273/4275 | Product/Service/CRM child reads across the three parent executions | All succeeded; individual lookup services overlapped across independent parent executions |

These were manual executions. They prove that independent executions can overlap at this test scale, but they do not establish the production webhook concurrency cap or the maximum stable number of conversations.

## Safety boundary

- Main `bale_crm 2` remains inactive/unpublished.
- No real customer message, outbound send, or production data write was used.
- Product Indexer was only queried through its read/search routes. No Qdrant upsert route was called.
- Phase 2 customer-memory extraction/persistence remains out of scope.
- Temporary test workflow `OusnOnsv7jSUN4Oq` is manual-only and inactive after tests. It should be deleted or archived only after its evidence is indexed and the user approves cleanup; do not activate it for production.
- Existing Phase4 follow-up, receipt and attempt tables are not being repurposed as an inbound chat queue.

## Official references

- n8n Queue Mode: https://docs.n8n.io/hosting/scaling/queue-mode/
- n8n self-hosted concurrency control: https://docs.n8n.io/hosting/scaling/concurrency-control/
- n8n Cloud concurrency: https://docs.n8n.io/manage-cloud/concurrency/
- Google Sheets API quotas: https://developers.google.com/workspace/sheets/api/limits
- Google Sheets troubleshooting / per-spreadsheet concurrency: https://developers.google.com/workspace/sheets/api/troubleshoot-api-errors
- Qdrant consistency guarantees and write ordering: https://qdrant.tech/documentation/scaling/consistency-guarantees/
- Qdrant point upsert/update modes: https://qdrant.tech/documentation/manage-data/points/


## Supplemental live probe — 2026-11-06 (executions 4276–4311)

Detailed ledger: `CONVERSATION_CONCURRENCY_PROBE_2026-11-06.md`.

- Three independent manual parent runs 4276/4281/4287 overlapped. Product and Service lookup children all succeeded; two of three concurrent CRM_Final reads failed at the Google Sheets node with a DNS resolution error, while one succeeded. The CRM child calls overlapped.
- A sequential control execution 4294 immediately afterward succeeded on all three shared services; CRM lookup took 3.376 seconds and returned zero rows for the synthetic non-existent ID.
- A later two-parent overlap test 4300/4305 completed both parents successfully. Two CRM child executions overlapped and both succeeded, but took approximately 10.1 and 17.7 seconds. Product/Service reads also succeeded but their latency was highly variable.
- No 429 or 503 response appeared in these runs. Do not label the DNS failures a Google Sheets quota issue without separate evidence.
- Current classification: cross-execution overlap is proven at small manual-test levels; Google Sheets CRM read reliability/latency needs work before raising concurrency. The actual production-trigger cap, queue mode and worker topology remain unknown.
- Within each parent, Product → Service → CRM still executes sequentially because of the workflow's execution order. This adds per-request serial latency even though different parent executions can overlap.




## Docker deployment decision (2026-11-06)

Owner confirmed the n8n instance is self-hosted with Docker. Exact image version, Compose layout, database type and Redis/worker state have not yet been inspected through MCP.

### Recommended rollout topology

**Stage 0 — inspect existing Docker deployment; make no changes.**
- Capture service names, n8n image/tag/version, current command, volume mounts, environment variable names and non-secret values, database type/version, Redis presence, CPU/RAM limits and restart policy.
- Never expose `N8N_ENCRYPTION_KEY`, DB passwords, Redis password, API keys or OAuth client secrets. Only verify whether the encryption key is consistently configured across roles.
- Determine whether current n8n uses PostgreSQL or SQLite and whether any workflow persists binary data.

**Stage 1 — n8n Queue Mode (only after Stage 0 review).**
- One main n8n service for editor/API/scheduler and initial webhook ingress.
- One Redis service for n8n execution queue.
- One PostgreSQL service/database for n8n's own execution/workflow database.
- One n8n worker container using exactly the same n8n image/version, same environment and same `N8N_ENCRYPTION_KEY`.
- Set `EXECUTIONS_MODE=queue` consistently on main and workers, configure `QUEUE_BULL_REDIS_HOST/PORT`, and set a measured worker `--concurrency`.
- Start with one worker. Add worker replicas only when load testing shows sustained queue wait and the host/database/Groq/Google/Qdrant capacity can support them.
- Do not add webhook processors or multi-main initially. They are later optional layers if ingress/main becomes a measured bottleneck.
- Queue Mode requires Redis and a shared database. SQLite is not recommended for queue mode and distributed execution over SQLite is not supported.
- If a workflow persists binary data using filesystem storage, do not switch to Queue Mode until that workflow is migrated to a supported shared storage arrangement such as S3-compatible external storage.

**Stage 2 — application-level Conversation Coordinator (separate from n8n's own execution queue).**
- Use a durable application PostgreSQL database/schema (preferably a separate database, even if on the same PostgreSQL server as n8n; never write to n8n's internal tables).
- `inbound_events`: unique constraint over `(business_id, channel, provider_message_id)`, payload hash, provider timestamp, received timestamp, sequence, status, attempt count, created/updated timestamps.
- `conversation_state`: primary key over `(business_id, channel, canonical_customer_id)`; `next_sequence`, debounce deadline, max-wait deadline, active batch ID, lease owner, lease expiry, monotonically increasing fencing token, last completed sequence.
- `conversation_batches`: batch ID, conversation key, first/last event sequence, immutable event ID list or range, status, attempt count, lease token, error code, created/started/completed timestamps.
- Inbox insert and dedupe occur transactionally before acknowledging inbound webhook.
- Dispatcher claims a due conversation using a PostgreSQL transaction and `SELECT ... FOR UPDATE SKIP LOCKED` (or an equivalent single atomic claim), increments fencing token, and grants one lease.
- Worker reads an immutable batch snapshot. Completion and lease release happen in one transaction. If new events arrived after the batch watermark, the dispatcher immediately schedules the next batch.
- Every worker result/state transition includes the fencing token; a stale worker cannot commit after its lease expires or another worker takes over.
- Use an outbox for future message sending if/when send integration is reintroduced. Sending stays out of scope during Phase 1.

### Important distinction

n8n Queue Mode controls **workflow execution scheduling across the instance**. It does not guarantee one active AI response per customer conversation, deduplicate provider webhooks, or combine rapid messages. The application-level inbox/lease coordinator is still required. The two queues solve different problems and should be measured independently.

### Capacity behavior

- Different conversations: run in parallel up to min(worker capacity, DB capacity, provider limits, Google Sheets safe read rate, Qdrant capacity).
- One conversation: one active lease, ordered batches; new messages while processing remain pending for the next batch.
- Product/Service Qdrant reads may share one read-only service. Indexing/upserts remain a distinct write path with tenant-aware IDs and ordering.
- Google Sheets remains a source of CRM/business data, not a queue or lock store. Cache business config; fetch one customer snapshot per batch; bound CRM read concurrency and add retries for transient network/DNS/429/5xx.
- Do not clone Product Indexer or lookup workflows for throughput. T-496 compares shared workers to fixed-credential worker copies only after queue/coordination correctness is proven.

### Facts still needed from Docker

- Compose file or sanitized `docker compose config` output showing service names, image tags, commands, volumes and environment variable names/non-secret values.
- n8n version, database type/version, Redis version/presence, worker count, `EXECUTIONS_MODE`, `N8N_CONCURRENCY_PRODUCTION_LIMIT`, worker `--concurrency`, and host CPU/RAM.
- Whether any workflow uses binary-data filesystem storage.
- No values of passwords, API keys, encryption keys or OAuth secrets should be shared.
