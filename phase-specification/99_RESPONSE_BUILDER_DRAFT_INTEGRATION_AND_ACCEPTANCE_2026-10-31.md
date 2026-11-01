# Response Builder — Guard, Business Config, Subworkflow Entry, and Integrated Acceptance

**Date:** 2026-10-31  
**Main workflow:** `bale_crm 2` / `5JoiNHqrA5YFLnYS`  
**Latest main draft version after T-461:** `cd541957-83c8-48c2-a325-30aab54f1e02` (inactive/unpublished; 70 nodes / 78 edges)

## Owner scope boundary

This work is limited to the Response Builder / answer system. The data extraction/collection section has not been designed, coded, tested, or connected. After Response Builder completion, pause and wait for the owner's instructions for that section. Phase 2 remains frozen until all of Phase 1 is completed and formally finalized. This record does not authorize any Phase 2 activity.

## Main draft changes

### 1. Response Guard — T-435 patch integrated

- Preserved the exact old main Guard source at `backups/bale_crm_2_response_guard_pre_T435_integration_2026-10-31.js`.
- Applied only the narrow reviewed T-435 Price-row scoping change to the existing `Response Guard`.
- Post-readback: main Guard is **88,506 characters and byte-for-byte identical** to the tested T-435 candidate `1XGBAUywtPtuyt96` / version `6a470d0f-ed3b-455f-b04f-a1c09d3fc9ba`.
- Product Price is checked against Product rows. Service Price is checked when the request explicitly names the Service Price or the Service task asks for Price/Cost; the Service-only one-row fallback is preserved.
- The connection graph was not changed by this Guard patch.

### 2. Business Config adapter — strict exact-one active selection integrated

- The pre-change `Identify Business` and `Build Business Profile` code is preserved at `backups/bale_crm_2_business_config_nodes_pre_T438_integration_2026-10-31.json`.
- `Identify Business` now supplies a workflow/deployment-owned Business_ID (`A001` in this existing pilot instance); an inbound customer-supplied Business_ID is not trusted.
- `Build Business Profile` consumes all returned config rows and selects exactly one active row for the trusted ID. No match, duplicate active matches, malformed JSON, invalid booleans, missing required domain branches and unsupported configured domains fail closed.
- Explicit `false` values survive parsing. Existing `business_config` consumer output shape is preserved.
- The historic A001-only `تومان` fallback remains a pilot compatibility behavior and does not leak to other tenant IDs.

### 3. Subworkflow entry

- Added `When Executed by Another Workflow` as the real entry trigger, passthrough mode, connected to `Identify Business`.
- Removed the static `Edit Fields` input and the two old TEMP caller test nodes/connection.
- Pre-change entry boundary snapshot: `backups/bale_crm_2_entry_boundary_pre_execute_workflow_trigger_2026-10-31.json`.
- The Guard remains the terminal response node and returns the final answer object to its caller. No sender or post-response extraction branch was added.

### 4. Recent customer context window

- Updated `Build Answer Context` to project the latest **five complete customer/assistant turn pairs**, preserving turn IDs, ordering and both messages.
- The previous code is saved at `backups/bale_crm_2_build_answer_context_pre_recent_five_2026-10-31.js`.

## Accepted tests in this work

| Test | Execution | Result | Evidence |
|---|---:|---|---|
| T-436 negative mixed Price/Service Availability | 3511 | PASS by full output review | Guard removes unsupported availability, preserves Product Price + Service Duration, only correct unresolved parts remain |
| T-437 explicit Service Price positive | 3512 | PASS by full output review | Service.Price preserved and cited, configured unit used, Guard passed |
| T-438 strict Business Profile adapter | 3513 | 10/10 cases, 10/10 assertions PASS | Synthetic exact tenant selection, no-match/inactive/duplicate, strict parser and boolean controls |
| T-439 trusted ID + physical config adapter | 3514 | PASS | Synthetic rows for A001/B002; trusted A001 selected and existing business_config schema preserved |
| T-440 recent five paired turns | 3520 | 3/3 assertions PASS | Exact latest five pairs, correct chronological order, both customer and assistant text preserved |
| T-441 integrated deterministic response projections + exact Guard | 3526 | 10/10 assertions PASS | Mixed Product Price + Service Availability/Duration, no invented currency, exact evidence and correct partial/review state |

T-441 reuses the current main `Build Answer Context`, `Build Response Planning Context`, `Build Response Writer Context`, and exact current main `Response Guard`. It supplies synthetic retrieval data and mock structured agent outputs through Code nodes. It contains no HTTP Request, Google Sheets, Execute Workflow, webhook, Data Table, Qdrant or sender node. It verifies composition and Guard behavior, not live Groq execution or real provider transport.

## Latest main readback and safety

- Version: `7de0af93-5317-4be0-8514-aaa123cdb14b`
- Nodes: **70**
- Main edges: **74**
- `active=false`, `activeVersionId=null`, `triggerCount=0`
- Execute Workflow Trigger exists and points to `Identify Business`.
- No static `Edit Fields` or old `TEMP Caller Test*` nodes remain.
- Guard length: 88,506; exact match with T-435 accepted candidate; no outgoing connection.
- Main workflow was **not executed**. No fresh live Google Sheets read, HTTP/Product/Service/CRM child execution, Qdrant operation, real customer message, sender, CRM write, or storage write occurred.

## Latest scoped Guard regression update — T-453–T-464 (2026-10-31)

- T-453 ambiguity clarification 6/6; T-454 unapproved/deferred CRM question 7/7; T-455 open-complaint sales suppression 7/7; T-456 greeting-only 7/7.
- T-457–T-460 are preserved exploratory failures/partial results. They exposed unselected-row evidence leakage, Persian comparative wording detection, and stale `covered_requests` after claim removal.
- T-461 negative control and coverage reconciliation 5/5; T-462 explicit selected-row comparison positive control 5/5; T-463 unrequested comparison suppression 6/6; T-464 final Guard selected-row positive control 5/5.
- Final main Guard is 91,638 chars, byte-for-byte equal to isolated T-464 candidate Guard; main read-back version `cd541957-83c8-48c2-a325-30aab54f1e02`, inactive/unpublished, 70 nodes / 78 edges. Pre-T-461 Guard backup: `backups/bale_crm_2_response_guard_pre_T461_selected_comparative_coverage_2026-10-31.js`.
- See [Spec 100](phase-specification/100_T444_T446_RESPONSE_CONTEXT_AND_GUARD_REGRESSION_2026-10-31.md) and [Test Index](TEST_INDEX.md).

## Remaining response-system blockers / boundaries — do not hide these

1. **Live config verification:** T-438/T-439 use synthetic fixtures and the archived A001 row / previously audited 20-column schema. No fresh Google Sheets read proved the current active row count, duplicate status, or current physical values. The Google Sheets node still fetches the config sheet before the strict adapter filters by trusted Business_ID. Do not describe live sheet state as freshly verified.
2. **Tenant deployment:** the current pilot workflow uses deployment-scoped `A001`. A separate business instance must receive its own trusted ID from its provisioning configuration; inbound customer payload must never select the tenant.
3. **Customer memory lookup:** existing `Load Customer State` remains a pre-answer lookup using `User_ID` alone. The operational canonical tenant/customer identity bridge is not proven. Treat historical/personalized state as limited until the owner later directs the separate data-collection section; do not implement that section now.
4. **Caller / provider transport:** the Execute Workflow Trigger boundary now exists, and T-428 passed a synthetic parent/child stub boundary. Actual parent integration to this main workflow and native Product/Service provider network timeouts are still not proved (R-276 PARTIAL). Do not run live child gateway calls to force a pass.
5. **Additional domains:** R-278 remains BLOCKED for any extra domain requiring a non-Product/Service source adapter. The responder can only claim domains with configured and approved source adapters. No generic extra-domain adapter was created.
6. **Gate 10:** the specific mixed Product Price + missing currency + Service field intersection has now passed negative (T-436) and integrated positive (T-441) controls; explicit Service Price also passed (T-437). This is scoped evidence, not every Cartesian combination. Booking action/capability remains unsupported and must not be claimed (A4 not authorized).
7. **Whole-model performance and integrated real-LLM suite:** D1–D8 are not fully closed. T-444–T-464 add deterministic context, error contract, claim-safety and ambiguity evidence; they still do not prove provider token counts, native Groq rate/quota behavior, semantic relevance quality, live history retention or same-input optimized-vs-baseline latency. T-443 remained blocked before an Execution ID. Do not claim production performance or full F1–F6 completion.

## Release decision

**Status: RESPONSE BUILDER DRAFT — CORE CORRECTIONS INTEGRATED; NOT YET PRODUCTION-READY / NOT APPROVED FOR PUBLICATION.**

The exact Guard defect, strict synthetic Business Config adapter, subworkflow input boundary and recent-five projection are integrated in the inactive main draft and have targeted acceptance evidence. Do not activate or publish. Close only the remaining response-system blockers that can be safely verified without live business-data/sender effects. Keep data extraction/collection paused for owner instruction and keep Phase 2 frozen until all of Phase 1 is finalized.


## T-443 — attempted actual Groq Agent chain check (not executed; preserve as blocked)

- The isolated `TEMP T-086 Answer System Integration (synthetic)` harness was inspected: 23 nodes / 21 edges, inactive/unpublished, no HTTP, Google Sheets, Execute Workflow, webhook, Data Table, Qdrant or sender node. It contains six Groq GPT-OSS-120B model subnodes and six Response Builder agents.
- Prior to the probe, exact current main deterministic context/Guard code and exact current main agent prompts/model settings were staged into that isolated harness with a synthetic-only Persian product/service request. The changed original Code-node source and original agent/model parameters were backed up at:
  - `backups/temp_t086_answer_harness_pre_T443_code_snapshot_2026-10-31.js`
  - `backups/temp_t086_agent_prompts_and_models_pre_T443_2026-10-31.json`
- The manual execution request was blocked by the host safety check before any Execution ID was returned. No provider execution is confirmed; T-443 is **BLOCKED / NOT RUN**, not PASS and not a product failure.
- The harness was then restored from both backups. Fresh readback confirms original Code-node lengths (fixture 4,388; Build Answer Context 4,219; Planning Context 1,888; Writer Context 2,384; Guard 78,979), 23 nodes / 21 edges, inactive/unpublished, and no external I/O nodes. The original last accepted harness execution remains 2953; no new execution is counted.
- Do not attempt to bypass the host safety block. The deterministic current-main response projections + exact Guard remain covered by T-441 / Execution 3526 (10/10); actual Groq-provider execution with the current main prompts remains unverified.

