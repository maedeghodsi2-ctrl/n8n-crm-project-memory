# New owner instruction — Phase 1 fast state extraction after T-500 (2026-11-02)

This is the current owner-directed scope. It supersedes earlier next-action ordering below only for the work now authorized.

- The deterministic Response Builder is complete/frozen at T-500.
- Finish the current Phase 1 by adding a lightweight Essential State Extractor and fast CRM customer-state update. The extractor uses the current inbound, the final Guard-approved response, the existing scoped customer state and only necessary source evidence.
- The minimum categories are: current request/parts, explicit needs, sourced facts, explicit/tentative preferences, open complaint/support cases, relevant purchase/service interactions with reported-vs-verified status, open questions and a compact conversation/memory roll-forward.
- Full-history extraction, deep customer analysis, behavior/marketing signals and enrichment belong to Phase 2, not this fast path.
- Phase 4 is a separate project track; it is outside this task and should not be read, changed or re-tested here.
- Follow [Spec 107](phase-specification/107_PHASE1_FAST_CUSTOMER_STATE_EXTRACTION_CONTRACT_2026-11-02.md). Order: logical schema freeze → physical column mapping → identity/config and duplicate semantics → synthetic extraction/merge/idempotency harness → isolated no-I/O implementation candidate → separate write-readiness decision.
- Owner's Business_Config_Master audit: 20 unique columns A:T, one data row. business_id exists; config_status is present but its valid enum and active semantics are not yet evidenced. greeting_enabled/emoji_enabled/offer_help are behavior toggles, not business-active status.
- Current main graph has Identify Business hardcoded to A001 and Load Customer State filtering only User_ID with returnFirstMatch. Customer_State duplicate headers and CRM_Final's mixed event/snapshot shape remain physical-write blockers. No Sheet/CRM write or main execution is permitted yet.
- Keep the five completed inbound/assistant exchanges plus the current inbound separate. Persist only facts with provenance; no inference overwrite, blind null-clears, duplicate turns, cross-channel identity merges or unconfirmed delivery claims.
- No Phase 2, Phase 4, Product Indexer, general receive/send completion or security-hardening scope is included.

---

# Owner-priority update — 2026-10-30

- T-427/T-428/T-429 remain accepted; T-430 is now accepted: 14/14 cases, 26/26 assertions for the synthetic exact-one active Business Config resolver (Execution 3479; spec 88).
- The logical GEN-002/CFG-001 selection rule is now PASS_SCOPED. This does not approve physical Business_Config_Master headers, an operational trusted Business_ID source or main-graph integration.
- Next bounded action: inspect only the existing Business_Config_Master 20-column ordered header row. No broad Gemini inventory pass, no new Sheets/tabs, no physical mapping guesses.
- Preserve all existing authorization limits: main workflow remains inactive/unpublished, no real sender/receiver, no live child/gateway, no Sheet/CRM/Qdrant writes, and Product Indexer remains untouched.
- Use [Phase 1 remaining evidence map 87](phase-specification/87_PHASE1_REMAINING_TESTS_RECONCILIATION_2026-10-30.md) for open acceptance slots and [T-430 spec 88](phase-specification/88_T430_CFG001_EXACT_ONE_ACTIVE_CONFIG_RESOLVER_2026-10-30.md) for the accepted resolver. Do not repeat T-427 through T-430 unchanged.

---
# Owner-Prioritized Work Queue — 2026-10-29

**Authority:** This is the current owner-confirmed order for work. It supersedes older "next action" sequences in historical checkpoints where they conflict with this ordering. Historical evidence and old task IDs remain valid; do not re-run already-passed tests just because the priority order changed.

## Current verified baseline

- Product Indexer `HWl3w4iMas70Owsq` is active and published at version `9c2e7a59-cdc4-4436-a174-5b5c33d69055`, 13 nodes.
- Successful real Apps Script → original UUID Webhook → validation → Loader → Gemini embedding → Qdrant upsert was recorded as execution `3437`. Product_ID `1001`; Qdrant returned `ok / acknowledged`, operation_id `53`. This confirms that one changed row was received and the upsert request acknowledged; it is not an independent read-after-write proof.
- Backup: `backups/product_indexer_published_2026-10-29_9c2e7a59.json`.
- The owner reports the inconsistent product row in the Sheet has now been corrected. Do not treat that inconsistency as still open unless new evidence says otherwise.
- Main workflow `bale_crm 2` (`5JoiNHqrA5YFLnYS`) was freshly read on 2026-10-29: 72 nodes, inactive, no published active version; `Response Guard` has no outgoing connection. The owner will handle general CRM graph completion and message receive/send paths separately. Do not treat those as the current work queue.
- No test/execution was launched while writing this plan.

## Explicit owner scope decisions

1. Do **not** spend current work on Indexer/Webhook security review or security hardening. These are deferred by owner scope, **not marked resolved**.
2. Do **not** take over general CRM completion or message receiving/sending. The owner will handle that part, and delivery integrations are a later stage after the response system is ready.
3. The immediate engineering priorities are: **(P1) request-part / multi-part answer contract integration; (P2) remaining answer acceptance tests, especially Gate 10 and Gate 12; (P3) customer memory and state rollover.**
4. P1–P3 candidate-contract work is complete for this bounded pass. The owner has supplied a 35-CSV export inventory; use spec 82 and do not repeat broad Gemini inventory. Export counts are reconciled, but live Spreadsheet identity/tab count and exact Customer_State header semantics remain unverified. Keep physical mappings open.
5. Token work should be pragmatic for now: ensure each agent stays within its own input/output/context limits; do not start a broad token-cost/latency optimization project unless a real cap/quota failure or an evidence-backed prompt problem requires it. Keep the existing 5-completed-exchange baseline; do not feed 10 turns to every agent by default.

## Ordered queue

### P1 — Request-part lineage candidate stage: T-423 PASS_SCOPED; main integration remains open

Task links: ANS-006; T-419 design/fixtures; T-421/T-422; ANS-001, ANS-003, ANS-004 where needed.

Evidence reused / new result:
- T-419 supplies 14 Persian fixtures; this is a fixture/contract source, not an actual LLM run.
- T-421: 22/22 cases and 80/80 assertions; T-422: 27/27 cases and 124/124 assertions. Do not repeat unchanged.
- T-423 / Execution 3439: 14/14 fixture-shaped cases and 280/280 assertions PASS in independent candidate CcbkJxqFMavCLYTB, version 384d74ca-2a0e-426b-b472-07f118c5c98a, inactive/unpublished, 12 Code/Manual Trigger nodes, no credentials/I/O. Spec 76; execution JSON and graph snapshot are archived in phase-specification/ and backups/.

What T-423 established:
- Deterministic local assignment/part IDs are created from synthetic Planner-shaped proposals.
- Only the narrow candidate registry keys are mapped; unknown warranty/quality facts and ambiguous references stay unresolved and do not create retrieval links.
- Different same-domain entities have distinct tasks; optional-but-requested stays user-requested; true enrichment is explicitly unlinked.
- Part IDs/order survive Dependency → Final Tasks → Knowledge Builder → Answer Context → Planning → Writer/Guard-shaped projection; supported facts must carry source-field provenance.
- Valid-empty is not out-of-stock; retrieval failure keeps its failure kind and error code.

Still open — do not mark P1 as a live/main PASS:
- Current live Planner prompt does not require a fact-level requested_parts[] output.
- Current live Task Generator says exactly one task per selected domain, conflicting with separate tasks for independent same-domain entities.
- Current main Build Final Tasks flow does not yet preserve an approved full request-part ledger through downstream nodes.
- T-423 did not call an LLM and did not touch the main workflow. Candidate aliases Price, Inventory, Duration and Availability are synthetic fixtures, not owner-approved physical Google Sheets mappings. Main-graph implementation requires a later explicitly authorized stage and fresh read-back.

Candidate-stage done: archived the deterministic normalization/lineage candidate with complete PASS evidence and limitations. Proceed to P2 acceptance-evidence mapping now; retain actual LLM/main integration as open.

### P2 — Residual Gate 10 / Gate 12 acceptance evidence mapped; some goals remain open

**Crosswalk:** `phase-specification/79_GATE10_GATE12_RESIDUAL_EVIDENCE_MAP_2026-10-29.md`.

**New scoped candidate results:**
- **T-424 / executions 3440–3441:** 2/2 cases and 13/13 assertions PASS against a copy of the exact current draft Response Guard. Unsupported booking-success claim becomes an evidence-limited capacity response plus explicit no-booking disclosure, `booking_request` unresolved, `partial / review_required`; availability-only positive control remains complete/passed. Candidate only, no main edits, no booking action/sender.
- **T-425 / execution 3442:** 6/6 cases and 38/38 assertions PASS. Unknown filter fails closed without returning decoy rows; configured filter alias maps exactly; partial fields preserve available values and flag only missing Owner; complete control succeeds; missing and invalid search mode are rejected with no records. Candidate is synthetic no-I/O only.

**Gate 10:**
- A1/A2: reuse T-380 and T-382–T-386 scoped row-level Availability results; no unchanged reruns.
- A3: T-424 provides scoped unsupported booking-success claim coverage.
- A4: remains open/not in approved scope until a real booking action and its source/capability contract are explicitly approved/configured. Availability/capacity is not a reservation.
- A5: partial. T-334–T-339 and later tests cover multiple currency/price/inventory/Duration cases; only genuinely new combinations may be added.
- Goal-level Gate 10 remains PARTIAL; no production readiness claim.

**Gate 12 / R-278:**
- B2/B6/B7 reuse T-387 contract-only evidence. B3/B8/B10 have new scoped synthetic contract coverage in T-425 (T-387's earlier `mode=index` case was not repeated).
- B1/B4/B5 remain BLOCKED on owner-approved real non-Product/Service source/schema. B9 locale-digit and near-match contract gap remains OPEN.
- R-278 remains BLOCKED for end-to-end generic adapter. `policy_catalog` and aliases in synthetic contracts do not imply a real source exists.

**Candidate stage done:** archive T-424/T-425, update the evidence crosswalk, and advance to P3. Do not rerun accepted tests unchanged or touch the main workflow, Product Indexer, real messages, sender, or data writes.

### P3 — Memory/state rollover scoped contracts covered; live integration remains open

**Crosswalk:** `phase-specification/81_GROUP_C_MEMORY_STATE_EVIDENCE_CROSSWALK_2026-10-29.md`.

**T-426 / accepted Execution 3444:** 9/9 cases and 49/49 assertions PASS in an inactive/unpublished 4-node in-memory no-I/O candidate. Initial Execution 3443 is excluded and archived: the first draft did not contain an explicit failed-delivery transition branch; after that branch was added/read back, 3444 passed.

**Deduplicated Group C evidence:**
- C1/C2 recent windows and per-role projection reuse T-388 (structural, not end-to-end); C3/C4 clear follow-up and safe clarification reuse T-390's narrow actual-LLM cases.
- C5/C6/C7 conflict/C8 business isolation/C12 delivery gate reuse T-391 (12/12, 48/48 in-memory contract). T-426 adds stale preference provenance, missing vs empty vs error history, explicit current intent versus stale thread summary, opt-out vs inbound-response distinction, successful conversation-summary roll-forward, failed-delivery no-rollover, and durable memory after recent-window clipping.
- T-426's small phrase classifier is deterministic fixture logic, not a live semantic-classification result; delivery acknowledgement is mocked.

**P3 scoped completion:** all C1–C12 have some mapped scoped evidence across T-388/T-390/T-391/T-426; no unchanged tests should be replayed. This does **not** establish complete Group C end-to-end PASS: main graph currently has no proven write-back downstream of `Response Guard`, no live sender or durable state write ran, and physical schema mappings remain deferred.

**After P3:** proceed to the owner-led P4 Gemini reconciliation. Do not implement real physical writes or guess mappings before approved tab/column/identity crosswalk. Keep the five completed exchanges as baseline plus separate current inbound; no global increase to ten turns.

### P4 — Ordered headers + positional adapter contract recorded

The owner supplied all ordered headers for Customer_State (58) and CRM_Final (49), with one-row samples. Complete map: [spec 83](phase-specification/83_P4_PHYSICAL_SCHEMA_AND_LOGICAL_MAPPING_RECONCILIATION_2026-10-30.md).

**T-427 accepted:** execution 3446, 10/10 cases and 31/31 assertions PASS in inactive/unpublished no-I/O candidate RL7VQ8TB6ewSoQAs (4 Manual Trigger/Code nodes). It verifies physical positional mapping, duplicate-field preservation, raw handling of AD/BD/BE, scoped identity matching and fail-closed rejection, five prior completed exchanges with current inbound separate, CRM_Final event/snapshot projection and invalid row-width rejection. Spec [84](phase-specification/84_T427_CUSTOMER_STATE_POSITIONAL_ADAPTER_2026-10-30.md); graph backup [here](backups/t427_customer_state_positional_adapter_graph_2026-10-30.json). Execution 3445 is excluded for a first fixture off-by-one discovered and fixed before 3446.

**P4 status:** ordered header inventory and isolated positional-adapter contract now have scoped PASS evidence. Full source/identity approval remains PARTIAL. Keep unresolved: duplicate-column writer precedence, AD semantic name, BD/BE consent semantics, Business_Config_Master active-row/physical key map, identity-map source ownership and catalog freshness. No broad Gemini audit or new Sheet required.


### P5 — Additional required Phase 1 work after P1–P4

These remain in the repository's 62-task backlog and should not disappear just because they are not today's first three priorities:

- **R-276 / ANS-005 / QA-002:** T-428 accepted scoped parent Caller + synthetic child-stub boundary (Execution 3458: 9/9 cases, 14/14 assertions PASS). Actual n8n Execute Sub-workflow normal/error output routing, correlation preservation, success/empty/application/transport-envelope/malformed/missing cases, required/optional readiness and child runtime error are covered. **R-276 remains PARTIAL overall** because actual provider/network transport failure and live production child integration were not tested.
- **R-278 / adapter:** still BLOCKED on an owner-approved real non-Product/Service source/schema. T-429 adds scoped B9 generic locale-digit normalization/exact-ID/near-match evidence (15/15 cases, 83/83 assertions PASS) but does not prove a provider filter or close the real-source adapter. B1/B4/B5 and source ownership remain blocked.
- **GEN-001/GEN-002/GEN-003 + ID-001:** complete multi-business configuration and customer-state scoping so the graph does not hard-code A001 or select state only by User_ID/first row. Requires approved source/identity mapping and isolated regression.
- **DATA-004/DATA-005 + QA-005:** finish persistence/idempotency/error reconciliation against the approved canonical schema; use synthetic fixtures and mock outcomes first.
- **SCOPE-001/CFG-001/ARCH-001:** finalize approved domain/source/capability matrix, business-specific config (currency/unit/tone/locale) and Agent role/context contract once mappings/owner decisions are available.
- **RET-001 / retrieval baseline:** keep the existing Qdrant baseline and scoped filter/ranking passes; consider SQL only if a fixed controlled benchmark demonstrates a material quality/latency/cost improvement. No speculative SQL migration.
- **QA-003 / REL-001:** consolidate non-duplicative regressions, rollback/read-back evidence and a sanitized owner test package after the preceding tasks reach acceptance.

### Deferred / not on the current work queue

- Indexer/Webhook security hardening (`SEC-001`, `INDEX-001/002`) is explicitly deferred by the owner for this work phase; it is not thereby resolved.
- General CRM graph completion and any real message receive/send path, channel adapter rollout (`CHN-001/002/003`), and release activation beyond the already-active Product Indexer are owner/later-stage scope.
- Phase 2 analytics (`PH2-001/002/003`), Phase 4 purchase/template delivery (`PH4-001/002/003`), Phase 3 (undefined), `technical_specs`, and conditional `PERF-002) scale benchmarks remain later/conditional unless the owner reprioritizes them.
- Do not widen the current effort into a broad token-cost/latency benchmark. The active token requirement for P1–P3 is simply: no agent hits its configured model context/output ceiling and any observed quota errors are handled explicitly.

## Operating rules for this queue

- Work one bounded task/defect at a time; reuse accepted evidence and do not rerun unchanged PASS cases.
- Freshly read the live workflow before any edit. Prefer isolated candidates/no-I/O tests before narrowly scoped integration.
- No live main workflow execution, real sender, Google Sheets/CRM writes, Product Indexer tests, or Qdrant writes are authorized by this plan. Product Indexer remains active at the already verified version unless the owner changes that decision.
- At each completed batch, update `TEST_INDEX.md`, `CURRENT_STATE.md`, `NEXT_ACTION.md`, `SESSION_LOG.md` and this plan. Never label contract-only simulation as end-to-end or production PASS.

## Canonical references

- [Answer System Completion Roadmap](ANSWER_SYSTEM_COMPLETION_ROADMAP.md)
- [Task backlog and acceptance criteria](phase-specification/03_TASK_BACKLOG_AND_ACCEPTANCE.md)
- [Goal/task completeness audit](phase-specification/36_GOAL_TASK_COMPLETENESS_AUDIT_2026-10-22.md)
- [Phase test matrix](phase-specification/10_PHASE1_TEST_STATUS_AND_NEXT_MATRIX.md)
- [Canonical test index](TEST_INDEX.md)
- [Current state](CURRENT_STATE.md)
- [Next action](NEXT_ACTION.md)
