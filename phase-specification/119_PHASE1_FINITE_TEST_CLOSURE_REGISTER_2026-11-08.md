## Source sync job authorization addendum — 2026-11-11 (no register expansion)

The Source Snapshot input/resolver mismatch has been reconciled. The only worker invocation tuple is `sync_job_id + worker_id + lease_generation`; the database-owned job stores its binding/mode and derives Business_ID/domain/source locators. A separate `crm_source_scheduler` capability may enqueue against an already verified binding; `crm_source_reader` is a NOLOGIN group with a dedicated LOGIN per worker mapped in `crm_control.source_reader_workers`, and claim/resolver recheck against `session_user`. One job is one binding, so no internal multi-binding loop is needed. The workflow cannot choose a tenant, binding, mode, credential or worker identity. Details: [Source Sync Job and Resolver Contract](../PHASE1_SOURCE_SYNC_JOB_AND_RESOLVER_CONTRACT_2026-11-11.md).

Source job/lease, resolver, stale-worker and projection acceptance must be covered inside the already frozen B/D/F/G scenarios. This does not add an acceptance ID or authorize running tests. The M005 `source_sync_job` row is a logical retention class; owner approval of duration, clock start, post-expiry metadata and legal hold remains required.

The dependency-safe migration recommendation is M005 retention registry first, then M006 poll acknowledgement, then the later source registry/source-sync migration. This sequence is only a recommendation and is **not owner-approved**. M005 policy-class keys for future M006/source-sync records are logical identifiers, not foreign keys to not-yet-created tables. No migration has been authored/applied.

---

## Source snapshot/index adapter design addendum — 2026-11-11 (no register expansion)

The recommended first source mode is a scheduled, read-only snapshot/reconciliation worker, not the current unauthenticated Product webhook and not the inactive Service manual indexer. Full design: [PHASE1_SOURCE_SNAPSHOT_AND_INDEXING_ADAPTER_DESIGN_2026-11-10.md](PHASE1_SOURCE_SNAPSHOT_AND_INDEXING_ADAPTER_DESIGN_2026-11-10.md). Each database-owned sync job references exactly one verified source binding; the worker processes one job per execution without a multi-binding loop, validates the entire workbook/tab/schema/pages/IDs, hashes canonical allowlisted fields, embeds only changed rows, writes root-level Qdrant Business_ID with composite point IDs, exact-reads back, and only computes tenant-scoped tombstones after a proven-complete snapshot. Any incomplete read fails closed without deleting/partially reconciling.
  
Reuse Product source census 4434 + fixture candidate 4491 (not a live Sheet projection) and Service census 4503 + live Sheet candidate 4504. No T-491/T-492 rerun is needed unless a dependency changes. Source owner decision and A001 workbook/tab/credential verification remain owner-controlled prerequisites. No new test IDs; register remains 45 scenarios: 32 PASS_CANDIDATE / 11 BLOCKED / 2 NOT RUN.

---

## Paired-item provenance evidence — 2026-11-10 (existing F01/F02 scope only)

Saved main execution 4412 confirms that `Build Final Tasks`, `Split Out`, the Product/Service Query Builder Agents, and the corresponding Execute Workflow callers preserve n8n paired-item links. The integration candidate should use linked-item references to reattach the trusted parent envelope after query generation. The LLM must not produce identity/security context; missing/ambiguous pairing fails closed. Add the assertion to the existing F01/F02 integration acceptance only—no new test ID and no register expansion.

The Phase 4 Business Knowledge retriever `83sE08vRyxU28A8n` is unrelated to Phase 1 Product/Service Catalog Search and is not evidence for the F01 tenant-bound catalog route.

---

> **QDRANT TENANT FIELD CONTRACT — 2026-11-10:** Rechecked the actual successful T-491/T-492 Product/Service candidate node code. The canonical tenant field is root-level `payload.Business_ID`, and the Qdrant payload index/filter key is `Business_ID` (`is_tenant=true`). It is **not** `payload.metadata.Business_ID`. Keep domain source fields under `payload.metadata`; keep `Business_ID`, `Source_Domain`, `Source_Record_ID`, provenance and technical attributes at their documented root/namespaces. The four Phase 1 design/audit docs have been aligned. Do not copy the older Phase 4/internal retrieval module's field convention into this catalog path.

## Business source binding design addendum — 2026-11-10 (no register expansion)

The current A001 Business_Config_Master row contains only logical source labels. The actual workbook/tab locator and Google credential are hard-coded in n8n. Product `product` and Service `Services` tabs contain local IDs but no Business_ID, so the current workbook is safe for one tenant only if the owner verifies its ownership. The recommended model is one verified source workbook per Business_ID; shared workbooks require row-level Business_ID.

Evidence is differentiated: Product source audit 4434 read the live 20-row tab, but projection candidate 4491 used a hard-coded 20-row fixture; Service source audit 4503 and projection candidate 4504 read the live 50-row tab, and 4504 passed 10/10 assertions. Reuse those runs; no re-test is needed. The two older product candidate collections remaining in Qdrant are not to be deleted until their dependencies are checked.

Design: [PHASE1_BUSINESS_SOURCE_BINDING_DESIGN_2026-11-10.md](PHASE1_BUSINESS_SOURCE_BINDING_DESIGN_2026-11-10.md). This is an architecture/ownership gate mapped into existing B/D/F/G acceptance only. No new test ID, no register expansion, and no test status changed.

---

## Latest integration design update — 2026-11-10 (no register expansion)

The exact host-specific Tailscale check is now closed: the user's `tailscale funnel status` returned `No serve config`, and `Self.DNSName` matched `desktop-60tp8ff.tail10f800.ts.net.`. Historical Funnel access at executions 3437/3438 on 2026-10-29 remains an audit fact, not evidence of present exposure.

The main workflow source review found the LLM Query Builders drop trusted Business_ID and batch/lease context. The model must not be asked to generate tenant identity; parent execution context must be kept in a separate sidecar, reattached after query generation using verified task correlation, and checked by an internal Catalog Search worker using the PostgreSQL lease/identity function. Full design: [PHASE1_CATALOG_SEARCH_INTERNAL_WORKFLOW_DESIGN_2026-11-10.md](PHASE1_CATALOG_SEARCH_INTERNAL_WORKFLOW_DESIGN_2026-11-10.md). No candidate workflow created; database and source mapping prerequisites remain.

No IDs or statuses changed. Frozen register remains 45 scenarios: 32 PASS_CANDIDATE / 11 BLOCKED / 2 NOT RUN.

---

## Current Funnel status update — 2026-11-10

The user ran `tailscale funnel status` on Windows (`PS C:\Users\Eren>`), and the output was `# Funnel on:` / `No serve config`. The checked device currently has no handler. Its `Self.DNSName` has now been matched exactly to the historical `desktop-60tp8ff.tail10f800.ts.net` host, closing the specific-host Tailscale handler gate. This does not erase the historical public Funnel exposure evidence from saved executions 3437/3438 on 2026-10-29. No new request or test was run.

---

## Live Product/Service Gateway audit addendum — 2026-11-10 (no test-register expansion)

The receiving search workflow was identified as active `Product Indexer` (`HWl3w4iMas70Owsq`). Its two search POST Webhooks and product-ingestion Webhook have no n8n authentication configured. The loader omits Business_ID from Qdrant predicates; indexed Product/Service metadata omits Business_ID; point IDs are local Product_ID/Service_ID rather than tenant-composite. Saved executions 4414/4416 show successful searches returning unscoped points. The caller passes query, LLM filters and bare user_id only. CRM Lookup remains legacy User_ID-only.

This supersedes the previous "receiver could not be identified" statement. Full read-only evidence: [PHASE1_RETRIEVAL_GATEWAY_LIVE_READONLY_AUDIT_2026-11-10.md](PHASE1_RETRIEVAL_GATEWAY_LIVE_READONLY_AUDIT_2026-11-10.md). Updated architecture: [PHASE1_RUNTIME_ARCHITECTURE_INTEGRATION_RECONCILIATION_2026-11-10.md](PHASE1_RUNTIME_ARCHITECTURE_INTEGRATION_RECONCILIATION_2026-11-10.md).

Map cross-tenant same-ID collision/overwrite, missing/forged tenant denial, mandatory Business_ID filter, legacy untagged point rejection, tenant-authenticated ingestion/update/delete and CRM verified-identity-only access into existing F01/F02/F03 and dependent acceptance criteria. Do not add test IDs, alter the 45-scenario register, or rerun green T-415/T-416/T-417/T-420 no-I/O suites. Search executions show Serve identity headers, but product-ingestion executions 3437/3438 show `tailscale-funnel-request:?1` and successful Qdrant writes; Tailscale Funnel is internet-accessible, so the ingest route was public at those historical times. Current Tailscale handler status on that specific host is verified as `No serve config`; any future external ingestion still requires authenticated source identity and replay protection. This changes no test IDs/status.

---

## Architecture integration review addendum — 2026-11-10 (superseded by live receiver audit; no register expansion)

The live Product/Service receiver is now confirmed as active Product Indexer; see [PHASE1_RETRIEVAL_GATEWAY_LIVE_READONLY_AUDIT_2026-11-10.md](../PHASE1_RETRIEVAL_GATEWAY_LIVE_READONLY_AUDIT_2026-11-10.md). Current callers omit trusted tenant/account identity, the actual gateway omits a mandatory Business_ID predicate, legacy Qdrant point IDs can collide across tenants, and CRM Lookup remains User_ID-only.

For the existing integration closure only, server-derived tenant scope, cross-business same-ID isolation, legacy untagged-point rejection and tenant-bound ingestion must be considered within the approved F01/F02/F03 acceptance re-scope and dependent B/D/G evidence. The current register is frozen; do not add IDs or silently waive the existing F01/F03 assumptions. T-415/T-416/T-417/T-420 remain frozen no-I/O contracts.

Because Product Lookup, Service Lookup and Product Indexer are in the same n8n instance, the preferred Phase 1 search path is an internal Execute Workflow Catalog Search subworkflow with callerPolicy allowlisted to the two Lookup workflows (and an explicitly approved parent). Derive Business_ID through the trusted PostgreSQL identity/batch API, not LLM/body fields. Keep ingestion separate and authenticated.

Recent-turn contract coverage already exists: T-440 execution 3520 checks five paired turns; T-446 execution 3960 passed 18/18 cases and 65/65 assertions. They are synthetic only; PostgreSQL accepted-turn readback remains to be implemented.

See [PHASE1_RUNTIME_ARCHITECTURE_INTEGRATION_RECONCILIATION_2026-11-10.md](../PHASE1_RUNTIME_ARCHITECTURE_INTEGRATION_RECONCILIATION_2026-11-10.md).

---

# Phase 1 — Finite Test Closure Register — 2026-11-08


### PostgreSQL infrastructure update — 2026-11-08

The earlier missing-transaction-store infrastructure blocker has advanced: Docker PostgreSQL 17.11 is healthy, n8n can reach it over the shared Docker network, and the saved `CRM PostgreSQL - Local` credential completed a read-only SELECT (isolated workflow `aZzUXoe9lBZk77sQ`, execution 4664 SUCCESS). No application schema/tables/functions or rows exist yet. The coordinator contract must be complemented by a separate customer-state projection and event/delta journal; conversation `row_version` is not CRM `State_Version`. D01/D06/D07 remain BLOCKED pending approved identity/physical contracts, application DDL/functions, a least-privilege runtime role, and explicit synthetic persistence authorization. See [persistence boundary alignment](../PHASE1_POSTGRES_PERSISTENCE_BOUNDARY_ALIGNMENT_2026-11-08.md). The 45-scenario count and statuses do not change.


## Owner objective and scope lock

The owner's current instruction is explicit: **register every test that is genuinely required to finish Phase 1 first; then make only those registered tests green.** Do not create an open-ended test backlog.

- Scope: Phase 1 essential customer-state extraction, validation, merge, durable event/state persistence, trusted identity, and post-Guard CRM lifecycle update.
- Excluded: Phase 2, Phase 4, new Knowledge Builder/indexing work, re-opening Response Builder T-500, broad performance/load benchmarking, and unrelated credential investigations.
- Main workflow `bale_crm 2` stays inactive/unpublished. The owner later explicitly authorized a Bale ingress/egress adapter draft directly in the main workflow; this supersedes the earlier no-main-change assumption for that adapter only. It does not authorize publication, activation, real messaging or CRM writes.
- Synthetic test workflows stay inactive/unpublished. No real Bale send/receive, no customer data, and no operational Sheet/CRM/Qdrant mutation during synthetic acceptance.
- Test IDs and total are frozen here: **45 finite acceptance scenarios in seven suites**. The listed matrix subrows are fixed inputs, not permission to expand into exhaustive permutations.

This register is the authoritative test scope. It supersedes generic phrases such as “test thoroughly” and the older E-01…E-07 outline in Spec 118. Spec 118 remains the evidence and technical-design checkpoint.

## Current Phase 1 closure snapshot — 2026-11-08

Registered scope is frozen at **45 scenarios**. After the owner-authorized direct-main Bale adapter scope change, current evidence status is **32 PASS_CANDIDATE**, **11 BLOCKED**, **2 NOT RUN**.

- Green candidate evidence: Suite A (16), Suite B synthetic identity (5), C03 (1), D02–D05 deterministic semantics (4), E01–E05 lifecycle semantics (5), F04 candidate isolation (1). F03's prior static PASS_CANDIDATE is historical only; F01 has not been executed and conflicts with the direct-main target.
- Blocked: C01/C02/C04 (physical writer/consent/event contract), D01/D06/D07 (application schema/functions, least-privilege runtime role and isolated transactional acceptance), F01/F03 (registered separate-candidate/unchanged-main assumptions conflict with the owner-authorized direct-main integration; F03's original baseline version is no longer in retained n8n history), and G01–G03 (isolated store target and explicit write approval).
- Not run: E06 (provider-accepted CRM retry without a second send) and F02 (explicit success/failure/review/conflict/timeout branch wiring). F02 depends on the durable inbox/outbox and identity/schema/store decisions above.
- Do not run anything else until one of those prerequisites changes. Do not repeat the 32 green candidates.


## Counting, status and closure rules

A scenario is green only when its named assertions pass and the result is read back from the execution or target store. A model response that merely looks plausible is not a pass.

Allowed statuses:
- `PASS`: all registered assertions passed with evidence.
- `FAIL`: the scenario ran and an assertion failed.
- `BLOCKED`: a named prerequisite is unavailable or an owner decision is missing.
- `NOT RUN`: not yet executed.

A blocked scenario is not counted as green and cannot be silently waived. Phase 1 closes only when all mandatory scenarios A01–G03 are PASS and the final safety state is verified. If an external dependency cannot be provided, stop at the exact blocker and report Phase 1 as incomplete; do not invent substitute tests.

### Anti-infinite-test policy

1. Run each registered scenario once for its baseline.
2. For a failure, fix the specific defect; run the failing scenario, then one regression run of its affected suite. Do not rerun unrelated suites.
3. Once a suite is green, freeze it. Reopen only if a later code/schema change touches one of its declared dependencies.
4. Do not rerun the deterministic harness just because the separate Persian integration node is rebased. Run only affected integration checks. If the shared deterministic helper changes, run the registered helper regression suite once; after this session that baseline is 83 cases / 211 assertions.
5. Do not add edge cases discovered during exploratory testing unless they reveal a distinct contract violation not covered by these 45 scenarios. If that happens, record the reason and obtain owner agreement before expanding the frozen count.
6. Do not run repeated credential smoke tests, random prompt variations, unbounded load tests, or broad regression sweeps as part of Phase 1 closure.

## Frozen acceptance register — 45 scenarios

### Suite A — Essential extractor / validator / merge / recovery (16 scenarios)

| ID | Scenario | Required green result |
|---|---|---|
| A01 | P01 vehicle fact | Correct fact delta; no unsupported inference; one state commit and one inbound event. |
| A02 | P02 customer-reported purchase with delivery issue | Purchase remains customer-reported; delivery issue is represented separately as open case/need; no verified-purchase claim. |
| A03 | P03 complaint | Complaint/case captured with correct lifecycle status; unrelated state preserved. |
| A04 | P04 communication preferences | Explicit tone/length preferences stored in their intended fields only. |
| A05 | P05 multi-part request + missing shipping information | Each request part retained; only the required shipping-address question remains open. |
| A06 | P06 praise | Feedback event captured; no invented issue or purchase. |
| A07 | P07 correction/supersession | Corrected fact supersedes the older value with provenance; unrelated facts remain. |
| A08 | P08 ambiguous product choice | Selection remains unresolved under the canonical `product_selection` question; no product guessed. |
| A09 | P09 NO_CHANGE | Empty/null optional delta is a no-op for durable facts/preferences/needs; event handling remains valid. |
| A10 | P10 authoritative order evidence | Only an allowlisted authoritative order source can produce `source_verified`; verified purchase fields match the source record. |
| A11 | Invalid envelope / unknown root or field | Strict validator rejects unknown or malformed content; no Customer_State merge. |
| A12 | REVIEW_REQUIRED | Event and diagnostic evidence are retained; Customer_State projection is not merged. |
| A13 | State-version conflict capture | Original event, extraction delta, provenance and diagnostics are persisted before conflict resolution; current projection is not overwritten. |
| A14 | Fresh-version replay | Pending delta replays against a freshly read expected State_Version, preserves a concurrent unrelated update and advances the state exactly once. |
| A15 | Second replay | Replaying the same committed inbound/event returns `duplicate_noop`; no second event or state increment. |
| A16 | Source-authority negative/positive pair | Customer-message or non-authoritative source is rejected for `source_verified`; matching allowlisted authoritative order source is accepted. |

**Run rule:** this suite is already PASS_CANDIDATE. Execution 4600 was read back (Groq connection error at P09), 4605 completed P01–P10, and 4614 reconfirmed P09/P10 after the corrected helper rebase. The deterministic helper regression later passed in execution 4645 (83/83, 211/211). The full P01–P10 fixture set is restored. Do not rerun Suite A unless one of its dependencies changes.

### Suite B — Trusted identity and tenant/conversation scope (5 scenarios)

| ID | Scenario | Required green result |
|---|---|---|
| B01 | Complete trusted ingress envelope | Runtime supplies Business_ID, Channel, Channel_Account_ID, Platform_User_ID, Conversation_ID, Inbound_Message_ID and expected State_Version; all are validated before lookup or model use. |
| B02 | Missing, malformed or caller-forged identity fields | Missing required values fail closed; caller text/body cannot override server-trusted Business_ID or Customer_ID. |
| B03 | Same platform user across two tenant/channel accounts | Resolutions are isolated; no state/event from one tenant or account is returned or modified by the other. |
| B04 | Same platform user in separate conversations | Customer identity remains stable where appropriate, while Conversation_ID scopes conversation/event state correctly. |
| B05 | Inbound idempotency scope | Same inbound ID in the same canonical scope is a duplicate; identical platform IDs in different tenant/account scopes do not collide. |

**Dependency:** a documented trusted ingress source and approved canonical Customer_ID/Identity_Map binding. An LLM-generated identity or a user-supplied Business_ID is never acceptable.

### Suite C — Physical schema and write-map contract (4 scenarios)

| ID | Scenario | Required green result |
|---|---|---|
| C01 | Duplicate-column precedence matrix | Explicitly resolve and test all nine duplicate pairs: Q/AG, R/AH, S/AI, Y/AV, Z/AW, AA/AY, AB/AZ, AC/AX, E/BF. Conflicting values, blank values and precedence are deterministic; no silent last-column wins. |
| C02 | Consent/opt-out semantics | Owner-approved meaning for BD and BE is documented and the fixed four-state combination matrix has deterministic, privacy-safe results. Unknown combinations fail closed. |
| C03 | Positional adapter map and row-width guard | Read-only synthetic adapter maps all 58 Customer_State and 49 CRM_Final positions to distinct logical keys; preserves every duplicate-column value; rejects a 57-cell row without shifting. No Sheet write/round-trip is implied. |
| C04 | Event append compatibility | A canonical event append contract is defined and tested independently; the legacy 49-column CRM_Final hybrid is not treated as a canonical Conversation_Log or silently repurposed. |

**Dependencies:** C01/C02/C04 require the duplicate-field consumer/writer decision, explicit BD/BE semantics, and the canonical event-store decision. C03 is independently PASS_CANDIDATE from T-427 execution 3446; no new positional test is needed.

### Suite D — Durable persistence, atomicity and concurrency (7 scenarios)

| ID | Scenario | Required green result |
|---|---|---|
| D01 | Two simultaneous messages for one customer | No lost update; one conditional version commit wins and the other is safely conflicted/replayed; both distinct events and deltas are preserved exactly once. |
| D02 | Concurrent cross-customer / cross-tenant messages | Strict isolation, even when user or inbound identifiers overlap. |
| D03 | Exact duplicate inbound delivery | Unique idempotency key yields one event and one state effect. |
| D04 | Same idempotency key, different payload | Hard conflict/review; never silently treat changed content as the original event. |
| D05 | Failure between event and state writes | Transaction rollback or durable recovery leaves no half-committed state/event; replay completes exactly once. |
| D06 | Commit succeeds but acknowledgement times out | Retry/read-back recognizes the committed result and creates no duplicate event or version increment. |
| D07 | Persisted read-back and integrity | State_Version, event ID, idempotency key, source/provenance and delta match the committed state; unrelated fields remain intact. |

**Architecture gate:** use one transaction-capable application store with unique idempotency constraint and conditional State_Version update. A queue is an alternative only if its single-writer, claim, retry and crash-recovery semantics are explicitly designed and proven; do not test both architectures. A version column or Google Sheets/Data Tables upsert alone is not accepted as an atomic lock.

### Suite E — Guard and provider-acceptance lifecycle (6 scenarios)

Use a deterministic provider stub in all tests; no real message is sent.

| ID | Scenario | Required green result |
|---|---|---|
| E01 | Guard rejects response | Sender is not called; no Last_Response_At or Recent_Turns accepted-response update. |
| E02 | Guard approves, provider rejects | Rejection is recorded; response is not marked accepted and accepted-response timestamps do not advance. |
| E03 | Provider accepts | Provider message ID, trusted accepted timestamp and source reference are persisted once; accepted-response lifecycle advances exactly once. |
| E04 | Provider result is timeout/unknown | No blind resend; outcome is resolved through provider idempotency/status lookup or explicit review. |
| E05 | Delivery/read receipt arrives | Delivery and read states are stored separately from provider acceptance; neither is inferred from the other. |
| E06 | CRM persistence retry after provider acceptance | Retry commits missing CRM state without invoking the sender again. |

### Suite F — Narrow integration candidate and static safety (4 scenarios)

| ID | Scenario | Required green result |
|---|---|---|
| F01 | Inactive integration candidate | Trusted identity → extraction → validation → merge/event → final Guard path is connected in a separate candidate; the main workflow remains untouched. |
| F02 | Success and failure branch wiring | Every fail/review/conflict/timeout branch is explicit; no fail-open route can reach a sender or falsely mark a response accepted. |
| F03 | Main workflow baseline diff | Exact pre-change version, node count, node definitions, connections and credentials of main `bale_crm 2` remain unchanged. |
| F04 | Candidate isolation audit | Test candidates remain inactive/unpublished; no accidental production webhook, live sender or unrelated external I/O is reachable from synthetic fixtures. |

### Suite G — Owner-approved controlled persistence check and final release gate (3 scenarios)

These are run only against an isolated test target and synthetic identity after the store, identity and mapping gates are green. They do not authorize real Bale sending.

| ID | Scenario | Required green result |
|---|---|---|
| G01 | Synthetic write | One approved synthetic identity writes one state/event through the candidate persistence adapter; no real customer row is touched. |
| G02 | Read-back and retry | Exact stored values are read back; duplicate retry is a no-op; State_Version and event count are correct. |
| G03 | Rollback and final safety | Synthetic records are rolled back/removed and verified absent; main remains inactive/unpublished and real sending remains disabled. |

## Existing evidence versus work still required

Already evidenced (do not repeat without a dependency change):
- Deterministic no-I/O harness, workflow `bYak3Vn29dUg1oUA`, latest execution 4645: 83/83 cases and 211/211 assertions PASS_CANDIDATE. It includes scoped idempotency payload conflict detection and deduplicated conflict evidence; the harness remains in-memory and synthetic.
- Persian LLM→strict validator→merge, workflow `z2N88ZLolDp9z5N9`: execution 4595 8/8 P01–P08; execution 4605 10/10 P01–P10; execution 4614 2/2 P09/P10 on the corrected helper. Current shared helper rebase is confirmed by exact prefix comparison.
- Source-authority positive/negative controls in deterministic candidate execution 4594.
- Existing positional adapter T-427: 10/10 synthetic cases, 31/31 assertions; it does not resolve duplicate columns or consent meanings.
- Existing main graph inspection: Response Guard is disconnected; identity lookup is not canonical tenant-scoped; no tested sender/post-Guard persistence path exists.

Still pending:
- Execution 4600 is a closed historical error (Groq `Connection error` at P09); it has been read back and is not an outstanding action.
- No further Suite A run is required: the only helper change after execution 4614 adds inbound payload-fingerprint conflict handling in `applyInbound`; the Persian extractor's `phase1State`/validator path is unchanged, and the helper prefix was rebased and verified.
- B and C: only operational identity-source decisions and C01/C02/C04 remain; C03 is already PASS_CANDIDATE. D: D04 now PASS_CANDIDATE in the deterministic harness; PostgreSQL 17.11 runtime and n8n credential are now connection-verified, but D01/D06/D07 remain blocked until the canonical application schema/functions and least-privilege role are ready and synthetic writes are explicitly approved; D02/D03/D05 are in-memory candidates. E/F/G remain at the statuses in the ledger below.
- PostgreSQL 17.11 runtime and the saved n8n credential `CRM PostgreSQL - Local` are confirmed by read-only SELECT. The remaining store gate is application schema/functions, least-privilege runtime role, and persistent transactional acceptance.
- Canonical identity mapping, duplicate-column precedence, consent semantics and event append contract are not approved.
- No controlled live persistence write or provider send has been authorized or run.

## Execution order — no scope expansion

1. **A:** closed at candidate level; no further A run unless a dependency changes.
2. **B + C:** close only the unresolved operational identity source and C01/C02/C04 decisions. Do not repeat synthetic B contract cases or C03.
3. **D:** after a transaction-capable persistence store is supplied and selected, run only D01/D06/D07 against it; do not repeat the four green in-memory candidates.
4. **E:** after identity/schema/store gates, build the deterministic provider-stub lifecycle and run only E06 plus any dependent wiring checks; E01–E05 stay frozen as green candidates.
5. **F:** after identity/schema/store gates, connect the narrow inactive candidate and run F01/F02; do not repeat static F03/F04.
6. **G:** after owner approval, run exactly three isolated synthetic persistence/release checks.

Do not start a later suite while its prerequisite contract is unresolved. Do not implement a live Sheets adapter merely to bypass the missing transaction guarantee.

## Completion definition

Phase 1 is complete only when all 45 scenarios are PASS, the final integration candidate is inactive/unpublished, the main `bale_crm 2` baseline is unchanged, and no real message/send/operational customer-data write has occurred during this test program. If the owner later authorizes a separate production send/release, that is a distinct release decision and not part of these 45 tests.


## Run ledger and current suite status — 2026-11-08 (updated after D04)

### Execution 4600 forensic read-back

- Execution 4600 ended `error` at 2026-11-08 14:56:52 UTC; the exact failed node was `Phase 1 Essential State Extractor — Persian`.
- The model subworkflow succeeded for P01–P08 (8 parser results). Groq subRun index 8 then returned `Connection error.`; the agent node stopped and P09/P10 did not reach the merge/evaluator. No ten-case PASS or FAIL is inferred from this execution.
- P01–P08 remain end-to-end PASS from execution 4595. Do not spend another run on them.
- The initial helper rebase was later corrected and read back. Current Persian probe version `d554908f-a1a5-4eec-ac06-2075b8f77365` has a byte-identical helper prefix to deterministic harness version `108bb9f3-57ee-41e7-82b7-982072cd0fac`, including `applyPendingDelta` and `normalizeProviderPayloadHash`; no credentials were auto-assigned and no validation warnings were returned.
- Only P09 and P10 were left enabled in the synthetic fixture builder. Execution 4605 ended SUCCESS with 10/10 PASS; a later targeted execution 4614 reconfirmed P09/P10 on the corrected replay-capable helper (2/2 PASS). The builder has been restored to P01–P10.

### Evidence ledger (candidate results are not production acceptance)

| Suite/scenarios | Current evidence | Remaining action |
|---|---|---|
| A01–A10 | PASS_CANDIDATE, execution 4605, 10/10 full model→validator→merge cases; P01–P08 also had prior full-chain PASS in 4595. P09/P10 were reconfirmed 2/2 against the current helper in execution 4614. | None unless a dependency changes. |
| A11–A16 | PASS_CANDIDATE in deterministic harness 4645 (83/83, 211/211) and source-authority controls 4594 | Freeze; reopen only on dependency change. |
| B01–B05 | PASS_CANDIDATE for synthetic identity contract cases in 4645, plus T-411 21/21 and 42/42 | Live trusted ingress and canonical identity source remain unresolved; do not rerun synthetic tests. |
| C01–C02, C04 | BLOCKED | Resolve the nine duplicate-column writer/consumer rules, BD/BE semantics and canonical event append contract. C03 is already covered by accepted T-427 execution 3446. |
| D01 | BLOCKED | Requires one selected transaction-capable application store. |
| D02–D03 | PASS_CANDIDATE | Cross-scope isolation and scoped duplicate inbound are covered by deterministic harness; persistence adapter still needs proof. |
| D04 | PASS_CANDIDATE — execution 4645 | Same scoped key + changed trusted payload hash returns review_required; preserves original event and Customer_State version; records one deduplicated conflict; retry of the changed payload does not create another conflict. Persistent-store uniqueness still awaits D-suite store integration. |
| D05 | PASS_CANDIDATE, in-memory conflict/replay path | Revalidate against the selected persistent store, not by rerunning the in-memory harness. |
| D06–D07 | BLOCKED | Require a durable store and read-back/ack-timeout behavior. |
| E01–E05 | PASS_CANDIDATE for lifecycle semantics in deterministic harness 4645 | Provider-stub wiring remains untested; no real provider is used. |
| E06 | NOT RUN | Verify accepted-send persistence retry cannot invoke sender again. |
| F01 | BLOCKED |
| F02 | NOT RUN | Verify explicit success/failure/review/conflict/timeout branches after durable inbox/outbox and recovery are implemented. |
| F03 | BLOCKED | Unchanged-main assertion conflicts with the owner-approved adapter change; the original version is no longer retained in n8n history for an exact delta audit. |
| F04 | PASS_CANDIDATE | Static isolation read-back still applies to the untouched synthetic candidate workflows. |
| G01–G03 | BLOCKED | Require selected store, isolated test target, and explicit owner approval for synthetic persistence/rollback. |

The count remains **45 scenarios**. No new test IDs are created by this ledger.


## Post-rebase static safety read-back — 2026-11-08

- Historical read-back only: main `bale_crm 2` was inactive/unpublished, 70 nodes, version `1d12204a-7cb0-4a86-8ef3-930f0eda24bc`. On 2026-11-09 the owner authorized a direct-main Bale ingress/egress update; current state is 79 nodes and inactive/unpublished. The old version is now pruned from n8n history.
- Deterministic no-I/O harness: inactive/unpublished, 2 nodes, current version `108bb9f3-57ee-41e7-82b7-982072cd0fac`; execution 4645 83/83 cases, 211/211 assertions.
- Persian model probe: inactive/unpublished, 7 nodes, current version `d554908f-a1a5-4eec-ac06-2075b8f77365`; only the isolated Groq model node has a credential. Shared helper prefix matches the current deterministic harness; the rebase auto-assigned no credentials and returned no validation warnings.
- Probe contains Manual Trigger, Code, LangChain Agent, isolated Groq model, structured parser and Code evaluators only. No Google Sheets, HTTP Request, sender or production webhook node was introduced.
- At that historical read-back, F03 and F04 were **PASS_CANDIDATE**. The owner-authorized direct-main Bale adapter subsequently changed the main workflow, so F03 is now **BLOCKED** under its unchanged-main criterion; F04 remains **PASS_CANDIDATE** because the synthetic candidate workflows remain isolated/inactive. The original main version has been pruned from n8n history, so no exact version-to-version delta could be reconstructed.
- Execution 4605 is SUCCESS (10/10); execution 4614 is SUCCESS (2/2). Both have been read back. The full P01–P10 fixture builder is restored.


## Suite A result — 2026-11-08

**Suite A is PASS_CANDIDATE across all 16 registered scenarios.**

- Execution 4605: all P01–P10 produced parser results and final integration outputs; all ten had `status=PASS`, `validation_status=PASS`, `merge_status=committed`, State_Version 1→2, exactly one event, no premature Recent_Turns item, and duplicate retry `duplicate_noop`.
- The earlier helper-update operation used the wrong JSON Pointer root and did not change the executable JavaScript. This is why 4605 is recorded as the ten-case result on the prior helper. No main workflow was touched.
- The update was corrected using full node-parameter replacement. The integration helper prefix now compares exactly equal to the deterministic harness helper prefix through `const results = [];`, including `applyPendingDelta`.
- Execution 4614: P09 and P10 alone were rerun after that correction; both passed parse, strict contract, behavior, merge, State_Version, one-event, no-premature-Recent_Turns and duplicate-retry assertions.
- The deterministic helper was later changed for D04 payload-hash conflict handling, so the affected full helper suite was run once: execution 4645 passed 83/83 cases and 211/211 assertions.
- Full P01–P10 fixture builder restored. Latest Persian probe version `d554908f-a1a5-4eec-ac06-2075b8f77365`, inactive/unpublished. The helper prefix is confirmed identical to current harness version `108bb9f3-57ee-41e7-82b7-982072cd0fac`.

These remain synthetic candidate results; they do not prove a live transaction store or operational CRM writes.


## C03 evidence — reused T-427 execution 3446

**C03 = PASS_CANDIDATE; no rerun required.**

Read-only execution evidence was retrieved directly from workflow `RL7VQ8TB6ewSoQAs`, execution `3446` (2026-10-30, SUCCESS), workflow version `07d2ae58-61e5-4c54-9b72-5c5bda13051f`:

- 10/10 cases PASS; 31/31 assertions PASS.
- All 58 Customer_State positions were mapped into 58 unique logical keys.
- All 49 CRM_Final positions were mapped; six event fields were kept separate from 43 snapshot fields.
- Q/AG, R/AH, S/AI, Y/AV, Z/AW, AA/AY, AB/AZ, AC/AX and E/BF copies stayed distinct; AD was not used as Memory_Version.
- A 57-cell row was rejected rather than position-shifted.
- BD boolean-like and BE timestamp-like raw values were preserved without casting.
- The run used synthetic arrays only, with no Google Sheets API read or write.

This closes only the **read/mapping/shape** test. It does not choose write precedence, assign consent semantics, round-trip live rows, authorize writes or establish a live identity source. C01, C02 and C04 remain separate blockers.


## D04 evidence — execution 4645

**D04 = PASS_CANDIDATE at deterministic contract level; persistent-store acceptance remains pending.**

- Deterministic harness workflow `bYak3Vn29dUg1oUA`, version `108bb9f3-57ee-41e7-82b7-982072cd0fac`, execution `4645`: 83/83 test cases PASS, 211/211 assertions PASS.
- New test `same_idempotency_key_different_payload_requires_review` passed five assertions.
- Inbound adapter requires a normalized trusted `sha256:<64 hex>` provider payload fingerprint; it must be calculated before LLM processing and must not be model-authored.
- Same scoped idempotency key + same payload fingerprint returns `duplicate_noop`.
- Same key + changed fingerprint or changed trusted customer/platform identity returns `review_required`, does not increment State_Version or replace the original event, and records one deduplicated conflict diagnostic.
- A repeat of the same conflicting delivery remains `review_required` but does not append duplicate conflict diagnostics.
- No actual database, Sheets, provider, or main workflow was involved. The same constraint must later be enforced by the persistent store's unique key and payload-hash comparison.


## Current blocker set after 4645

No additional tests should be executed until a prerequisite below is supplied or approved.

1. **Trusted identity source (B):** approve the actual configuration/canonical mapping source for Business_ID + Channel + Channel_Account_ID + Platform_User_ID → Customer_ID. The current main path hardcodes A001 and loads Customer_State by User_ID first match. T-411/T-427/harness tests are synthetic only.
2. **Physical state write contract (C):** select consumers/writers and precedence for the nine duplicate pairs; define AD; explicitly define BD/BE consent/opt-out semantics. T-427 proves lossless reads only; it does not approve writes.
3. **Canonical event store (C04/D):** CRM_Final remains legacy mixed event/snapshot. It is not a canonical event ledger and must not be repurposed by assumption.
4. **Transaction-capable application store (D/G):** PostgreSQL 17.11 is running and the n8n credential is read-only connection-verified, but no canonical app schema/tables/functions or least-privilege runtime role exist yet. Transaction semantics and persistent D01/D06/D07 acceptance remain unproven.
5. **Post-Guard integration (E/F):** the main Response Guard is disconnected and there is no validated sender/persistence branch. The narrow integration candidate cannot be built safely before identity, schema and store decisions.
6. **Controlled write approval (G):** no write to any operational Sheet/CRM/store or any real provider send has been authorized.

These are dependencies/owner decisions, not missing prompts to brute-force. The test register stays frozen at 45 scenarios. Once a specific prerequisite is resolved, run only its dependent registered cases; do not reopen green suites.


## Owner scope change — direct-main Bale adapter (2026-11-09)

The owner explicitly directed that the existing Bale token and ingress/egress be connected in the main `bale_crm 2` workflow. This direct-main structural draft is authorized, while the workflow remains inactive/unpublished and no live provider traffic or CRM writes are allowed.

- **F01 → BLOCKED:** its frozen criterion requires a separate candidate and an untouched main workflow. No test was run; this is a scope/architecture conflict.
- **F03 → BLOCKED:** its frozen criterion requires the main workflow to remain unchanged. The approved adapter change intentionally changes it. The original pre-change n8n version was pruned from retained history, so an exact historical diff cannot now be reconstructed. This is not a functional FAIL.
- **F04 remains PASS_CANDIDATE:** synthetic candidate workflows were not modified and remain isolated/inactive/unpublished.
- **F02 remains NOT RUN:** failure/review/conflict/timeout branches cannot be accepted until durable persistence and outbox recovery are implemented.

The fixed register remains exactly **45 scenarios**: **32 PASS_CANDIDATE, 11 BLOCKED, 2 NOT RUN**. No test ID was added. Re-scope F01/F03 only with an explicit owner-approved revised criterion; do not silently waive them.


## Customer_State ambiguity resolution addendum — 2026-11-09

The owner rejected repeated Gemini clarification requests. The duplicate-column/AD/BD/BE design decision is now resolved by the fail-closed contract in `PHASE1_CUSTOMER_STATE_LEGACY_COLUMN_RESOLUTION_2026-11-09.md`. C01/C02/C04 remain BLOCKED only for their registered implementation/acceptance evidence, not because another owner/Gemini decision is pending.

- C01: use the fixed nine-pair deterministic resolver; conflicts are preserved/quarantined, timestamps use latest valid value, AC/AX maximum is a legacy counter only. The original Google Sheet remains read-only; no duplicate column is overwritten.
- C02: only typed `Automation_State.opt_out` controls opt-out; missing/null is unknown and proactive send is fail-closed. `contact_preference` is separate. BD is raw-only; BE is not Opt_Out and may be an AW timestamp alias only when equal in the row.
- C04: canonical events are appended to PostgreSQL inbox/state-event journal. CRM_Final remains read-only legacy history and is not the event ledger.
- Local contract-resolution smoke checks passed 14/14; this does not count as the registered n8n/DB acceptance run. No test IDs were added and the frozen scenario count/status totals are unchanged.

## Persistence package addendum — identity lifecycle migration 004 (2026-11-10)

Migration 004 is now drafted as an additive identity-lifecycle change. It does not close any registered acceptance scenario and does not alter the fixed 45-scenario register.

- The scoped provider-participant key retains Migration 001's partial unique index for one current `verified` binding; Migration 004 adds the partial unique index for one open `unverified/review_required` candidate.
- Operator actions are append-audited with actor role, explicit reason, evidence reference, approval reference and idempotency key. Provision/verify/reject/revoke/rebind are restricted to `crm_migrator`; the runtime only receives bounded read-only review-inbound ID listing and the unchanged inbound API signature.
- `accept_inbound_message` is replaced in migration 004 to lock the conversation row before resolving/locking the current identity row. The companion rollback restores the exact original migration-002 implementation.
- Revoke/rebind check linked pending inbound, unresolved NULL-identity review messages, active frozen batches and outbox state. The fixture asserts attempting/unknown statuses block while pending intents are cancelled atomically before revoke. The new rollback-only fixture deliberately leaves one such message unresolved while another is resolved and asserts that revocation remains blocked.
- Migration 004 normalized checksum: `db7d87d53c93724dc2314b9c6bb29c8d45ef9d7af5ff4236ebb43573c5be37d7`.

- A separate two-session identity/ingress concurrency runbook covers both orderings of accept-vs-rebind and concurrent provision idempotency. It is NOT EXECUTED and does not add or alter a registered scenario.
- The runbook now also adds outbox-claim-vs-rebind in both orderings; NOT EXECUTED.

- The identity smoke fixture contains 38 source-level `RAISE EXCEPTION` assertions. It additionally covers completed inbound rows inside a still-open response-batch sequence range. It is **NOT EXECUTED** and is not counted as a new test ID. It is an implementation rehearsal fixture mapped to the existing persistence prerequisites.
- Sandbox tooling now checks all four migrations, applies 001→004, runs the three rollback-only smoke fixtures, and rolls back 004→001. This is package preparation only; no sandbox container or SQL was run in this authoring session.

Remaining owner/release gates are unchanged:
1. Actual Bale bot account ID and trusted route/tenant mapping have not been verified; no live provider update has been used.
2. Canonical Customer_ID source remains an explicit owner-controlled provisioning/link input. Unknown participant handling stays review-only; no auto-customer creation or legacy Sheet-ID inference is implemented.
3. Retention durations, legal holds and conflict disposition are not approved. Migration 005 is reserved for policy registry and bounded redaction/purge; no duration is invented.
4. Disposable PostgreSQL 17 apply/smoke/concurrency/rollback remains NOT RUN until its target/write scope is explicitly authorized. Existing `crm_state` is not the test target.
5. Main `bale_crm 2` remains inactive/unpublished; no DB DDL/rows, Sheets writes, real sends, webhook registration or provider activation occurred.

The register remains exactly **45 scenarios: 32 PASS_CANDIDATE, 11 BLOCKED, 2 NOT RUN**. Green candidate suites remain frozen. Only dependent registered scenarios should run after the sandbox and owner gates pass.
