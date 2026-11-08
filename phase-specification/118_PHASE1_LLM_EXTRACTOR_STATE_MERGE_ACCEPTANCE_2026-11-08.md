# Phase 1 — Persian Essential Extractor, State Merge and Recovery Candidate — 2026-11-08

 
> **Current acceptance authority:** the owner requires all necessary Phase 1 tests to be registered before further test runs. The finite scope is frozen at **45 scenarios across seven suites (A–G)** in [Spec 119 — Finite Test Closure Register](phase-specification/119_PHASE1_FINITE_TEST_CLOSURE_REGISTER_2026-11-08.md). Execute only those tests; use the pass/fail/block/anti-retest rules in Spec 119. The older E-01…E-07 list below is historical grouping only and must not expand the register.


## Owner-directed scope

This checkpoint supersedes older next-action wording for this continuation: **finish Phase 1 only**. Keep Phase 2 and Phase 4 out of scope. The Response Builder T-500 deterministic scope remains frozen; do not reopen its test matrix.

No production activation/publication, no real Bale send/receive, no Google Sheets/CRM/Qdrant reads or writes, and no changes to the main `bale_crm 2` workflow were made in this work.

## Candidate workflows and separation

- Main `bale_crm 2`: workflow ID `5JoiNHqrA5YFLnYS`. Read-only inspection only. It remains inactive/unpublished; no main nodes, connections or credentials were modified.
- Deterministic Phase 1 harness: workflow ID `bYak3Vn29dUg1oUA`. Manual Trigger + Code only; no credentials, Sheets, HTTP, provider or main-workflow calls; remains inactive/unpublished.
- Persian Groq prompt + strict-validator/merge probe: workflow ID `z2N88ZLolDp9z5N9`. Synthetic cases only; manual-only; seven-node candidate; no external I/O; remains inactive/unpublished. The working isolated credential is `Groq Resolution Agent`; the main workflow's credentials were not changed.

## Accepted candidate evidence (keep groups separate from T-500)

### Persian model extraction

- Execution 4546: one synthetic Persian vehicle-fact case passed parser, prompt-contract and expected-behavior assertions using `Groq Resolution Agent`.
- Execution 4585: eight synthetic Persian cases passed **8/8 parse, 8/8 prompt-contract and 8/8 expected-behavior checks** after clarifying customer-reported purchase versus non-delivery.
- Execution 4595: the full **eight-case LLM → strict envelope validator → deterministic merge** chain passed **8/8 cases**. Each case had a valid contract, a committed state projection, a version increment, one event, no premature Recent_Turns entry, and an idempotent same-inbound retry (`duplicate_noop`).
- Cases covered: vehicle fact, customer-reported purchase awaiting delivery, open complaint, explicit communication preferences, multi-part request with missing shipping information, praise, correction/supersession of a vehicle fact, and ambiguous selection between two product options.
- Execution 4600: extended ten-case matrix added `NO_CHANGE` preservation and an authoritative order-record purchase. It was started after the structured parser was made nullable for optional delta fields. The last observed status before the n8n MCP connection failed was `running`; **do not start a replacement run until execution 4600 is read back**. The outcome is pending, not PASS.

### Deterministic envelope, merge, provenance and recovery

- Execution 3886: earlier Phase 1 no-I/O candidate v1.3: **76/76 cases, 181/181 assertions PASS_CANDIDATE** (superseded by later focused regression additions; do not add counts together).
- Execution 4587: after TDD on the mismatch between the model-owned delta schema and merge consumer, **77/77 cases, 188/188 assertions PASS_CANDIDATE**. This aligned `active_cases`, `open_questions`, `feedback_event`, `conversation_summary_update` and `memory_summary_update` with the actual Customer_State projection and State_Version accounting.
- Execution 4594: added authoritative source negative and positive controls: a customer-message source cannot verify a purchase; an authoritative order source can. **79/79 cases, 191/191 assertions PASS_CANDIDATE**.
- Execution 4599: added event-delta preservation on version conflict and a `REVIEW_REQUIRED` no-merge gate. **81/81 cases, 200/200 assertions PASS_CANDIDATE**.
- Execution 4602: added `applyPendingDelta` replay after state-version conflict, preserving the original event, re-merging against a fresh expected version, and returning `duplicate_noop` on a second replay. **82/82 cases, 206/206 assertions PASS_CANDIDATE**.
- Red/green history: 4586 exposed the active-case/question/feedback/summary merge gap; 4587 passed it. 4590 exposed the authoritative-interaction trust gap; 4592/4594 passed it. 4598 exposed missing event delta / review gate; 4599 passed. 4601 exposed missing replay; 4602 passed.
- These are synthetic in-memory candidate results, **not** accepted production tests, live persistence, or end-to-end Sheet verification.

## Corrections incorporated

1. Purchases reported by the customer remain `customer_reported` unless an allowlisted authoritative order/transaction source verifies them. A delivery problem is stored separately as an open case or active need.
2. The validator now enforces `authoritative=true` for any `domain_interactions.verification_status=source_verified`, not just for sourced facts.
3. The merge consumer now persists active cases, open questions, feedback events and both summary-update aliases; these fields participate in state-version comparison.
4. Inbound events preserve the extraction delta, provenance, warnings and diagnostics before conflict checks. `REVIEW_REQUIRED` and `FAILED` preserve the event but do not merge into current state.
5. A conflict/retry-pending event can be replayed against a fresh state version without inserting a second event; replay after commit is idempotent.
6. `NO_CHANGE` is treated as event/lifecycle handling with an empty durable delta; null/empty optional parser fields remain no-op, not clear operations.

## Provider credential finding

The six core response-role credentials and spare keys `grok n1` through `grok n14` returned the explicit Groq organization-restriction error during isolated smoke checks. `Groq Resolution Agent` succeeded on a synthetic prompt and is used only by the inactive Phase 1 probe. The reason for the organization restriction is not established by the API error; do not infer billing, ToS or geolocation causes. Do not change the main workflow's role credentials as part of this checkpoint.

## Physical and production integration gates — still OPEN

### Identity and lookup scope

- The inspected main workflow still has a deployment-owned `A001` Business_ID constant and reads `Customer_State` by `User_ID` with first-match behavior.
- The original operational `Customer_State` / `CRM_Final` exports do not contain the complete canonical tenant/channel/customer identity key. There is no approved operational Identity_Map / Customer_ID source.
- A Phase 1 write path must receive trusted `Business_ID`, `Channel`, `Channel_Account_ID`, `Platform_User_ID`, `Conversation_ID`, `Inbound_Message_ID` and expected State_Version from the ingress/runtime, not from the LLM or message text.

### Physical mapping

- Spec 83 enumerates the 58 `Customer_State` and 49 `CRM_Final` CSV column positions; T-427 tested positional mapping synthetically (10/10 cases, 31/31 assertions).
- Duplicate Customer_State columns remain unresolved for write precedence: Q/AG, R/AH, S/AI, Y/AV, Z/AW, AA/AY, AB/AZ, AC/AX and E/BF. AD is explicitly not Memory_Version. BD/BE consent/opt-out semantics remain ambiguous.
- CRM_Final is a hybrid historical event + snapshot table, not a canonical tenant-scoped Conversation_Log. Do not append canonical events into its 49-column legacy shape without a reviewed migration/append contract.
- No Sheet column, tab, protected range or cell was changed.

### Persistence and concurrency

- PostgreSQL 17.11 is now deployed as Docker service `crm-postgres`; n8n credential `CRM PostgreSQL - Local` passed a read-only SELECT in isolated workflow `aZzUXoe9lZBk77sQ` (execution 4664). Read-only execution 4665 confirmed `crm_app` is a superuser/bootstrap role (`rolsuper=true`), `max_connections=100`, and `shared_buffers=128MB`. No application schema/table/function/row has been created. A separate least-privilege runtime role and credential are required before normal workflow use. See [runtime report](../PHASE1_POSTGRES_DOCKER_RUNTIME_CONNECTION_2026-11-08.md) and [persistence boundary alignment](../PHASE1_POSTGRES_PERSISTENCE_BOUNDARY_ALIGNMENT_2026-11-08.md).
- n8n Data Table upsert is documented as match-and-update-or-insert. The docs also warn that reads during concurrent table mutations can return inconsistent snapshots; no transaction / unique-key / compare-and-set contract has been demonstrated for the required multi-record State + event update. See [official row operations](https://docs.n8n.io/integrations/builtin/core-nodes/n8n-nodes-base.datatable/rows/) and [Data Tables limitations](https://docs.n8n.io/build/work-with-data/data-tables/).
- Self-hosted `N8N_CONCURRENCY_PRODUCTION_LIMIT` applies to production webhook/trigger executions; it excludes manual and sub-workflow executions. It is not a per-customer lock for the existing Execute Workflow child boundary. See [official concurrency control](https://docs.n8n.io/hosting/scaling/concurrency-control/).
- A version column alone is not an atomic lock. Production state writes require either a transactional application store with a unique idempotency key and conditional version update, or a separately proven single-writer queue whose enqueue, claim, retry and recovery semantics are themselves concurrency-safe.

### Response and delivery lifecycle

- The inspected main graph has Response Guard as a disconnected terminal, with no proven sender branch or post-Guard persistence path.
- A prepared/Guard-approved response is not a provider-accepted send. `Last_Response_At` / Recent_Turns must only advance when the approved delivery policy has trusted send acceptance (provider message ID, accepted timestamp and source reference); recipient delivery/read remain independent optional states.
- No real send or delivery callback was tested.

## Finite remaining Phase 1 acceptance register

1. **E-01 — ten-case LLM + strict validator + state merge:** pending read-back of execution 4600; if its status is still running, wait for that same execution, do not duplicate it. If it completed, inspect all ten case outputs and merge results.
2. **E-02 — rebase the Persian integration node to the latest deterministic helper containing `applyPendingDelta`; rerun the same ten fixtures once** and verify all validator, state-version, no-premature-Recent_Turns, and duplicate/replay assertions.
3. **E-03 — final static/read-back audit:** confirm both candidate workflows remain inactive/unpublished, no credentials were auto-assigned to no-I/O harness nodes, the main workflow version/graph is unchanged, and no external I/O node was introduced into the probes.
4. **E-04 — persistence decision and concurrency harness (historical grouping; Spec 119 is authoritative):** PostgreSQL 17.11 runtime and n8n connectivity are now verified. Complete the separated coordinator + customer-state/event schema, atomic state-version commit/replay functions, and least-privilege runtime role before the registered D01/D06/D07 transactional checks. The companion [persistence boundary alignment](../PHASE1_POSTGRES_PERSISTENCE_BOUNDARY_ALIGNMENT_2026-11-08.md) explains why coordinator `row_version` is distinct from CRM `State_Version`.
5. **E-05 — trusted identity + physical write map:** resolve the live ingress envelope, Business_ID/Customer_ID binding, duplicate-column precedence, consent/opt-out semantics, and the event append format. No production Sheet write before this is approved and tested.
6. **E-06 — narrow main integration candidate:** only after E-01 to E-05 pass, integrate the extractor after the final Guard into an inactive candidate, with independent state-update status and no send replay on persistence retry. Test exact node/connection diff against the frozen main snapshot.
7. **E-07 — final release gate:** owner-approved live read/write test with synthetic/test identity only, read-back, rollback and proof that real send/receive remains disabled until separately authorized.

No unbounded test loop: stop once E-01 to E-07 pass. If a required identity, DB or source is unavailable, keep the workflow inactive and report the exact blocker rather than widening scope.

## Safety and completion status

**Phase 1 extraction/merge candidate: substantial PASS_CANDIDATE evidence. Phase 1 production integration: NOT COMPLETE / NOT APPROVED.** The response builder remains T-500-frozen. Phase 2 and Phase 4 were not inspected or changed. No customer data or live messages were read, written or sent.

## Session continuation addendum — n8n read-back interruption

After this checkpoint was created, one more read-back attempt for Persian probe execution **4600** failed with n8n MCP `UNAVAILABLE: Connection failed`. A second reattempt was not made. Therefore:
- Execution 4600 remains **PENDING READ-BACK / OUTCOME UNKNOWN**. Its last observed status before the MCP outage was `running`.
- Do not start another ten-case run or infer PASS/FAIL until 4600 is read from n8n execution history.
- The latest read-back of the Persian probe before that outage showed 10 fixtures, 7 nodes, `Groq Resolution Agent`, and `active=false / activeVersionId=null`. The latest n8n version ID at that point was `2f7dcef9-f015-4829-990f-0aceca24ee82`.
- Deterministic harness execution 4602 remains verified: **82/82 cases, 206/206 assertions PASS_CANDIDATE**, with `applyPendingDelta` conflict replay and second replay idempotency.
- Main `bale_crm 2` was not executed or modified. No Sheet/CRM writes, no live sends, and no activation/publication occurred.
- Resume with one bounded `get_workflow_execution` for workflow `z2N88ZLolDp9z5N9`, execution `4600`. If completed, inspect all ten outputs and integration merge rows. If still running, continue polling that exact execution only.


## Session continuation addendum — targeted P09/P10 rerun (2026-11-08)

Execution 4600 was read back successfully and ended in `error`, not running: the Groq model subRun for P09 returned `Connection error.` after P01–P08 produced parser results. P10 did not execute and no validator/merge outputs from this run were produced. P01–P08 remain PASS from execution 4595, so they will not be repeated. The integration helper was rebased to deterministic harness version `083481ad-6e49-4347-a8ef-32b5ffad0583`, including `applyPendingDelta`, and the builder was narrowed to P09/P10 only. Targeted execution 4605 is now the sole pending model execution. See Spec 119 run ledger.


## Session continuation addendum — Suite A candidate green (2026-11-08)

Execution 4605 completed all ten P01–P10 cases: each reached the validator/merge node and returned PASS. The earlier attempt to update node JavaScript through `setNodeParameter /parameters/jsCode` only created a nested parameter and did not update the executable code; this has been corrected with `updateNodeParameters` replacement. Execution 4614 then ran only P09/P10 after the helper rebase and both passed. The integration helper prefix now matches the deterministic harness prefix exactly, including `applyPendingDelta`; the full ten-case builder was restored. Suite A is PASS_CANDIDATE; see Spec 119.
