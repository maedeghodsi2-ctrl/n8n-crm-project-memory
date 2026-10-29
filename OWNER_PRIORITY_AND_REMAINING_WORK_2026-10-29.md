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
4. Physical Google Sheets/source-schema reconciliation using Gemini is intentionally deferred until after the current P1–P3 problems. The owner will perform that work with Gemini later. Keep the physical mapping open; do not guess column positions or claim it is complete.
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

### P3 — Customer memory, recent context and state rollover

**Task links:** roadmap Group C; `MEM-001`–`MEM-006`; `DATA-004`, `DATA-005`; `STATE-001`; `TONE-001`; relevant `CTX-001`–`CTX-003`.

**Existing evidence to reuse:**
- T-388 has scoped structural evidence for ordered 5- and 10-exchange windows; downstream agent prompt slices can still truncate the window.
- T-389 showed stale `Conversation_Summary`/`Current_State` can hide relevant alternatives; a larger raw window by itself did not reliably fix this.
- T-390 shows the last **5 completed exchanges** can resolve a near reference while an out-of-window referent should trigger clarification.
- These results do not prove state rollover, persistence, complete customer profile, preference lifecycle or the current main graph end-to-end.

**Next bounded work:**
1. Preserve the two-layer summary design: durable sourced `Memory_Summary` plus live `Conversation_Summary`/`Current_State`, in addition to the sliding `Recent_Turns` window.
2. Keep the 5 prior completed exchanges as baseline, each with customer message + paired assistant response; keep the current inbound message separate. Do not default every agent to 10 turns. Inspect each role's actual projection.
3. Define/test synthetic cases for explicit vs inferred preferences; source/time/version; stale and conflicting facts; supersession; clear vs ambiguous references; current intent overriding stale context; business/customer isolation; missing vs empty vs retrieval error; no duplicate turns on retry; compact summary retaining critical facts/provenance.
4. Test rolling summary and customer state updates in a no-I/O candidate. For delivery-dependent state semantics, use a **mocked** outcome in the harness only; do not build or invoke a live sender now.
5. Design `DATA-004/005` persistence/idempotency/failure reconciliation as a contract/harness, but defer any real physical Sheet writeback until the owner's later schema/identity stage. Never claim memory is persisted end-to-end while it is only in-memory or a mock.
6. Maintain the lightweight token guardrail throughout: actual current request always included, retrieve/forward only role-relevant fields, keep an agent's rendered input plus reserved output inside its configured limit, and use actual provider usage when available. If a cap/quota failure is reproduced, reduce the responsible role's projection/summary instead of increasing every agent's window.

**Done when:** synthetic memory/state cases pass their stated contracts, stale or ambiguous history causes clarification rather than guessing, summaries retain sourced facts, and the candidate makes no live writes. Physical persistence and customer-sheet integration remain explicitly pending DATA-008/ID-001.

### P4 — Owner-run physical source/schema reconciliation using Gemini (deferred)

**Task links:** `DATA-001`, `DATA-002`, `DATA-006`, `DATA-007`, `DATA-008`, `DATA-010`, `ID-001`, `SCOPE-001`, `CFG-001`; crosswalk documents 42/43 and field map 14.

The owner intends to complete this with Gemini **after P1–P3**. At that point reconcile the real tab inventory, exact ordered/duplicate headers, canonical Context shape, customer/business/channel identity bridge, source of truth and freshness policy. No original Sheet tabs should be edited just to fix a mapping report. This phase unlocks real-source R-278 cases, physical memory writes and multi-business scoping work.

### P5 — Additional required Phase 1 work after P1–P4

These remain in the repository's 62-task backlog and should not disappear just because they are not today's first three priorities:

- **R-276 / ANS-005 / QA-002:** isolate parent caller success/empty/error/transport behavior using child stubs with no live HTTP gateway. Current status remains PARTIAL/BLOCKED on the safe caller-mock boundary. Do not run the live parent or callers to bypass this.
- **R-278 / adapter:** after P4 provides a real approved non-Product/Service source, implement and test normalized source adapter behavior end-to-end; until then contract-only PASS does not close it.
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
