# Conversation / Shared Lookup Concurrency Probe — 2026-11-06

## Scope and safety

- Test workflow: `TEMP - Parallel Product Service CRM Read Test (Synthetic No Write)`
- Workflow ID: `OusnOnsv7jSUN4Oq`
- Verified final test-workflow state: 7 nodes, inactive, version `55b89cc7-d101-4356-97d8-50438060163d`.
- This harness uses a synthetic non-existent CRM customer ID (unique suffix per parent execution), Product Lookup and Service Lookup read-only calls, and CRM_Final read-only lookup. No Google Sheets writes, CRM writes, Qdrant upserts, messages or sender operations.
- Main `bale_crm 2` remains 70 nodes, inactive/unpublished, version `1d12204a-7cb0-4a86-8ef3-930f0eda24bc`.

## Architecture facts confirmed

- The harness and main workflow both use `executionOrder: v1`. n8n executes one branch to completion before the next branch in a single execution. Therefore the harness's Product → Service → CRM calls are sequential within each parent execution. This is not same-execution fan-out parallelism.
- Separate manual executions of the same harness can overlap. The test therefore measures cross-execution concurrency, not Production webhook concurrency.
- Product Lookup and Service Lookup both call the same active Product Indexer search webhooks; their Qdrant paths are read-only. The shared service is sufficient for same-business worker calls; no duplicate Product Indexer is needed for scaling reads.
- CRM Lookup calls the Google Sheets `CRM_Final` tab through the existing credential and workflow.

## Evidence

### 1. One parent execution

Execution `4252`:
- Product Lookup succeeded and returned two Castrol / Peugeot 206 product rows.
- Service Lookup succeeded and returned Service_ID `2001`, 5W30 oil-change service, availability `موجود`, duration `30 دقیقه`, price 250,000.
- CRM Lookup succeeded and returned zero rows for the synthetic non-existent customer ID.
- Child calls ran sequentially within the parent.

### 2. Three overlapping parent executions

Parents: `4276`, `4281`, `4287`.

| Parent | Start | End | Result |
|---|---|---|---|
| 4276 | 06:16:46.632 | 06:17:18.888 | ERROR |
| 4281 | 06:16:51.416 | 06:17:23.597 | ERROR |
| 4287 | 06:16:54.935 | 06:17:27.884 | SUCCESS |

The first two parent executions failed at CRM Lookup; the third succeeded. All Product Lookup and Service Lookup calls succeeded.

CRM child runs:
| Child execution | Start | End | Result |
|---|---|---|---|
| 4284 | 06:16:52.682 | 06:17:18.856 | ERROR — DNS server returned an error |
| 4290 | 06:16:56.347 | 06:17:23.575 | ERROR — DNS server returned an error |
| 4293 | 06:17:02.006 | 06:17:27.862 | SUCCESS |

The three CRM calls overlapped in time. The failure was a DNS/network-layer error surfaced by the Google Sheets node. It was **not** an observed Google Sheets 429 quota response, and this probe does not prove that quota or concurrency was the cause.

### 3. Single parent after the burst

Execution `4294` ran after the three-run test and succeeded:
- Product Lookup: 2,513 ms.
- Service Lookup: 2,046 ms.
- CRM Lookup: 3,376 ms.
- CRM result count: 0, expected for the synthetic ID.

This shows the same CRM path can succeed without overlap shortly after the DNS failures; it does not by itself distinguish transient DNS from concurrency-sensitive infrastructure behavior.

### 4. Two overlapping parent executions

Parents: `4300`, `4305`.

| Parent | Start | End | Result |
|---|---|---|---|
| 4300 | 06:23:11.216 | 06:23:43.698 | SUCCESS |
| 4305 | 06:23:14.896 | 06:23:43.718 | SUCCESS |

Their shared child runs:
| Domain | Child IDs | Start/end | Result |
|---|---|---|---|
| Product | 4301 / 4306 | 11.274–13.815 / 14.941–23.984 | 2/2 success; second run slower |
| Service | 4303 / 4308 | 13.870–33.468 / 24.030–25.888 | 2/2 success; overlap |
| CRM | 4310 / 4311 | 25.925–43.674 / 33.526–43.666 | 2/2 success; overlap |

The two CRM child executions overlapped and both completed successfully, but their latencies were high (approximately 17.7s and 10.1s). One service child execution also took approximately 19.6s while a second overlapping service execution completed in approximately 1.9s. This is strong evidence of variable latency, not a stable performance baseline.

## Retrieval quality note (T-492)

A read-only query for Castrol 5W30 / Peugeot 206 returned:
- Castrol 5W40, Product_ID 1005.
- Castrol 10W40, Product_ID 1004.

No exact 5W30 product record was returned. Do not claim either nearby grade as an exact 5W30 match. Keep T-492 FAIL until exact specification/alternative handling is fixed and retested.

The selected service result did correctly match 5W30 / Peugeot 206 with availability and 30-minute duration.

## Conclusions

1. **Cross-execution overlap is proven for manual runs.** This is a preliminary pass for separate independent conversations, not a Production webhook capacity test.
2. **Within one execution, the existing branch structure is sequential.** Product, Service and CRM calls do not execute in parallel merely because they are separate branches in the canvas.
3. **Qdrant-backed Product/Service read calls succeeded in the probes**, but latency varied sharply under overlap.
4. **CRM/Google Sheets read path is not yet stable under burst conditions.** Two of three overlapping CRM reads failed with DNS errors; two overlapping CRM reads in a later two-run batch succeeded but were slow; a sequential read succeeded.
5. No evidence from this run supports creating full copies of Product Lookup, Service Lookup, CRM Lookup or Product Indexer. Continue with shared services and address CRM stability before increasing load.
6. Do not infer a Sheets quota problem from DNS errors. T-490 must separately measure 429/503/quota headers and isolate network/DNS errors.

## T-478–T-499 status impact

- T-488: PARTIAL PASS — two and three overlapping manual parent executions were observed; the latest three-run probe had two CRM branch errors. Production-trigger concurrency remains untested.
- T-489: PARTIAL PASS — shared Qdrant Product/Service and CRM lookup sub-workflows are called successfully, with some overlapping child executions. One child service had variable latency; CRM reliability/latency are tracked under T-490.
- T-490: PARTIAL / NEEDS INVESTIGATION — sequential CRM read succeeded; 2/3 CRM reads failed with DNS errors in one overlapping batch; 2/2 overlapped CRM reads succeeded in another batch but were slow. No 429 was observed. Need isolate DNS, add bounded retry/backoff, and measure API quotas/latency.
- T-492: FAIL — exact 5W30 product match not returned.
- T-478 remains BLOCKED/UNKNOWN — instance hosting mode, version, Redis/DB, worker count and production concurrency cap cannot be read from current MCP tools.
- T-480 onward remain OPEN until durable inbox, atomic lease/fencing and coordinator implementation exist.

## Official technical references

- n8n execution order: https://docs.n8n.io/build/flow-logic/understand-execution-order/
- n8n self-hosted concurrency: https://docs.n8n.io/deploy/host-n8n/configure-n8n/scaling/control-concurrency
- n8n queue mode: https://docs.n8n.io/deploy/host-n8n/configure-n8n/scaling/enable-queue-mode
- Google Sheets quotas: https://developers.google.com/workspace/sheets/api/limits
- Google Sheets concurrency troubleshooting: https://developers.google.com/workspace/sheets/api/troubleshoot-api-errors
- Qdrant consistency guarantees: https://qdrant.tech/documentation/scaling/consistency-guarantees/


---

## Follow-up evidence — three-way and five-submission batch (2026-11-06)

### Three simultaneous manual executions
| Execution | Start UTC | End UTC | Result |
|---|---|---|---|
| 4349 | 11:42:15.479 | 11:42:37.993 | SUCCESS |
| 4353 | 11:42:21.051 | 11:42:37.911 | SUCCESS |
| 4360 | 11:42:26.993 | 11:42:41.314 | SUCCESS |

The intervals overlap with a maximum concurrency of three. All Product Lookup, Service Lookup and CRM Lookup child executions succeeded.

Per-run child times:
| Execution | Product | Service | CRM |
|---|---:|---:|---:|
| 4349 | 4.852s | 5.771s | 11.394s |
| 4353 | 3.775s | 3.192s | 9.707s |
| 4360 | 4.226s | 4.959s | 5.062s |

### Five submitted manual executions
| Execution | Start UTC | End UTC | Result |
|---|---|---|---|
| 4367 | 11:44:42.757 | 11:44:58.144 | SUCCESS |
| 4373 | 11:44:55.449 | 11:45:08.476 | SUCCESS |
| 4378 | 11:45:02.963 | 11:45:18.144 | SUCCESS |
| 4384 | 11:45:11.995 | 11:45:23.246 | SUCCESS |
| 4390 | 11:45:17.803 | 11:45:30.243 | SUCCESS |

All five completed, but timestamps show that the maximum overlap was two, not five. These are five successful submissions, not proof of five-way concurrency.

### Read result and quality
- Product Lookup returned the same two records in all eight runs: Product_ID 1005, Castrol 5W40 for Peugeot 206; Product_ID 1004, Castrol 10W40 for Peugeot 206. The requested exact grade was 5W30. T-492 remains FAIL.
- Service Lookup returned Service_ID 2001: oil-change service for 5W30, availability موجود, duration 30 دقیقه.
- CRM Lookup returned zero records for the deliberately nonexistent synthetic IDs, as expected.
- All eight parent executions and all 24 lookup child calls succeeded in this new test set. CRM latency ranged 4.27–11.394s. Previous isolated DNS failures remain an unresolved reliability signal.

No message sending, CRM/Sheets write, Qdrant upsert or production activation occurred. Harness remains inactive.
