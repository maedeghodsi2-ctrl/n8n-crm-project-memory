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

### P2 — Finish the remaining acceptance gates, especially Gate 10 and Gate 12

**Task links:** Answer System `AS-10/Gate 10`, `AS-12/Gate 12`; roadmap Group A and Group B; `ANS-002`, `ANS-003`, `ANS-004`; Retrieval `R-278` only to the extent its source prerequisite permits.

**Gate 10 — evidence/claim correctness:**
- First map existing accepted executions to exact acceptance assertions and deduplicate. Do not replay T-384–T-386 or other unchanged PASS evidence.
- Close genuinely uncovered field combinations: explicit vs missing Availability; valid Duration when Availability is missing; independent treatment of Price/currency/Inventory/Duration; true empty vs retrieval error; partial data; selected-row attribution; no borrowing fields from unrelated records; no unsupported booking/capability claims unless the capability is in the approved response scope.
- Use a paired positive/negative control where one is needed. Preserve `valid-empty`, `missing field`, `retrieval error`, `unsupported request` as distinct states.
- Acceptance requires field-level evidence, correct covered/unresolved ledger, correct answer status and Guard result—not merely n8n execution status `success`.

**Gate 12 — genericity / extra-domain contract:**
- Review contract behavior that can be tested with existing synthetic fixtures: unsupported domain fails closed; configured aliases/filters are not silently broadened; source error is not empty; field provenance remains intact; request mode stays explicit.
- **Keep real-source R-278 subcases blocked** until an approved non-Product/Service business domain/source/schema is available. The existing T-387 harness is contract-only and must not be described as end-to-end adapter completion.
- Do not fabricate a real domain source to force Gate 12 to PASS. After the later source-schema/Gemini stage, revisit R-278 end-to-end cases.

**Done when:** exact residual cases are listed with expected/actual/assertion evidence; Gate 10 residuals close; Gate 12 closes only for supported contract behavior and states the real-source dependency honestly. Record each gate as scoped PASS/PARTIAL/BLOCKED.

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
