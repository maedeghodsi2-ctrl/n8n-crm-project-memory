## Latest remaining-test reconciliation — T-427/T-428/T-429 accepted; Group A–F status rechecked (2026-10-30)

- New consolidated review: [phase-specification/87_PHASE1_REMAINING_TESTS_RECONCILIATION_2026-10-30.md](phase-specification/87_PHASE1_REMAINING_TESTS_RECONCILIATION_2026-10-30.md).
- T-427 accepted: 10/10 cases, 31/31 assertions (physical positional map/identity fail-closed contract).
- T-428 accepted: 9/9 scenarios, 14/14 assertions using the actual n8n Execute Sub-workflow boundary with a synthetic child stub. R-276 remains PARTIAL because real infrastructure transport and live production child integration are not tested.
- T-429 accepted: 15/15 cases, 83/83 assertions (generic locale-digit/exact-ID/near-match contract). B9 is PASS_SCOPED; R-278 remains BLOCKED on real approved source/schema/provider filtering.
- Current Group map: A1/A2/A3 PASS_SCOPED, A4 OPEN/not authorized, A5 PARTIAL; B2/B3/B6/B7/B8/B9/B10 PASS_SCOPED and B1/B4/B5 BLOCKED on approved real source; C1–C12 each have scoped evidence but no end-to-end/durable write PASS; D1/D3/D7/D8 PARTIAL and D2/D4/D5/D6 OPEN; E has generic parent-child stub evidence but E5 real native transport failure and production caller branches remain untested; F1–F6 not yet accepted as an integrated suite.
- The historical 46-slot total is a planning estimate from before T-427/428/429, not a current outstanding-test count. Review 87 records at least 15 fully open named slots plus partial groups and cross-cutting schema/config/identity/persistence work; it does not imply exactly 15 n8n executions remain.
- **Next action:** GEN-002/CFG-001 synthetic no-I/O exact-one active Business_Config resolver. Do not guess physical Business_Config_Master headers or modify the Sheet/main graph.
- Fresh read-only n8n status: main bale_crm 2 version 2876a51e-a8f6-4a2e-ac2a-15fab14e4f51, 72 nodes, inactive, activeVersionId=null. T-427/428 parent+child/429 candidates remain inactive/unpublished with no credentials/no external-I/O nodes.

---

## Latest Group C checkpoint — T-426 accepted and C1–C12 evidence mapped (2026-10-29)

- T-426 accepted execution 3444: **9/9 cases, 49/49 assertions PASS** in an isolated in-memory contract candidate. Initial execution 3443 is excluded because the first test draft omitted the failed-delivery branch; the corrected version was read back and passed as 3444.
- Group C C1–C12 each have scoped evidence mapped across T-388/T-390/T-391/T-426; see [crosswalk 81](phase-specification/81_GROUP_C_MEMORY_STATE_EVIDENCE_CROSSWALK_2026-10-29.md). This is not an end-to-end or physical write-back PASS.
- T-426 spec 80: [memory state rollover](phase-specification/80_T426_MEMORY_STATE_ROLLOVER_CONTRACT_2026-10-29.md); accepted execution [3444](backups/t426_memory_state_rollover_execution3444_2026-10-29.json); sanitized candidate [graph](backups/t426_memory_state_rollover_candidate_graph_2026-10-29.json).
- P4 owner-run Gemini physical source/schema/identity reconciliation is the next dependency; physical persistence, real-source R-278 and main workflow write-back remain deferred until approval. No main workflow/Product Indexer was changed or executed.

---
## Latest gate evidence checkpoint — T-424/T-425 and residual crosswalk (2026-10-29)

- T-424: 2/2 Gate 10 A3 cases and 13/13 assertions PASS using an isolated copy of the exact current draft Response Guard. No booking action or real sender was used; A4 remains open/not-in-scope pending approved capability/action.
- T-425: 6/6 Gate 12 contract cases and 38/38 assertions PASS for unknown filter fail-closed, exact configured alias, partial-vs-complete source fields, and missing/invalid mode. T-387's earlier `mode=index` rejection was not repeated.
- Evidence crosswalk: [phase-specification/79_GATE10_GATE12_RESIDUAL_EVIDENCE_MAP_2026-10-29.md](phase-specification/79_GATE10_GATE12_RESIDUAL_EVIDENCE_MAP_2026-10-29.md). Gate 10 remains PARTIAL. Gate 12 real-source R-278 remains BLOCKED; B9 remains open.
- Continue P3 memory/state rollover; reuse T-388/T-390/T-391 and target uncovered assertions only. No main workflow or Product Indexer was changed or executed.

---
## Owner-priority override — current execution order (2026-10-29)

Read [OWNER_PRIORITY_AND_REMAINING_WORK_2026-10-29.md](OWNER_PRIORITY_AND_REMAINING_WORK_2026-10-29.md) before following older execution-order paragraphs in this historical roadmap. Owner-confirmed order is P1 request-part integration; P2 remaining unique Gate 10/Gate 12 acceptance gaps; P3 customer memory/state rollover; P4 owner-run Gemini source/schema/identity reconciliation after P1–P3; P5 other dependent tasks (R-276, real-source R-278, multi-business scoping, persistence integration, consolidated regression/release package).
- Existing T-421/T-422 are scoped synthetic contract passes, not main graph/LLM end-to-end completion. T-388/T-390 provide scoped recent-context evidence; prioritize summary/state rollover rather than enlarging every history window.
- Do not start security hardening, overall CRM graph/message receive/send completion, or broad cost/latency optimization during P1–P3. Keep the existing 5-exchange baseline and make sure each Agent remains within configured context/output limits.
- Physical Sheet field mapping remains deferred until after the owner performs the Gemini reconciliation. This means real-source R-278 and physical persistence cannot be falsely marked complete beforehand.


---

## Latest planning checkpoint — goal/task baseline and Gate 1 contracts (2026-10-22)

**The current planning register contains 19 goals and 62 unique task IDs.** The normalized goal-to-task crosswalk and Definition of Ready/Done are in [phase-specification/36_GOAL_TASK_COMPLETENESS_AUDIT_2026-10-22.md](phase-specification/36_GOAL_TASK_COMPLETENESS_AUDIT_2026-10-22.md); task details remain in [phase-specification/03_TASK_BACKLOG_AND_ACCEPTANCE.md](phase-specification/03_TASK_BACKLOG_AND_ACCEPTANCE.md). Eight task additions are SPEC-002, SCOPE-001, ID-001, CFG-001, ARCH-001, DATA-010, QA-005 and conditional PERF-002. This closes the documentation baseline only; implementation/release is not complete.

Five logical contract drafts exist for DATA-010, SCOPE-001, ID-001, CFG-001 and ARCH-001 (files 37–41 in `phase-specification/`). The directly inspected workflow constraints and physical/logical source crosswalk are in [42 — Read-only workflow/source findings](phase-specification/42_GATE1_READONLY_WORKFLOW_SOURCE_FINDINGS_2026-10-22.md) and [43 — DATA-002/006/007 source crosswalk](phase-specification/43_DATA_002_006_007_SOURCE_OF_TRUTH_CROSSWALK_DRAFT_2026-10-22.md).

**Decision to reduce repeated fixture work:** do not request FX-009–FX-018 from Gemini one pair at a time. FX-001–FX-008 revealed enough systemic expected-schema, identity, history-input and response-provenance defects. The static fixture audit at [Execution 3125](backups/fx_adapter_fixture_audit_execution3125_2026-10-22.json) is not Adapter runtime evidence.

**One-pass Gemini audit status (2026-10-23):** The owner returned the report; interpretation and recommended choices are in [46](phase-specification/46_GEMINI_ONE_PASS_AUDIT_INTERPRETATION_2026-10-23.md). Before treating DATA-006 inventory as complete, reconcile the 15-column mismatch (the reported V2 per-tab column counts sum to 229, while summary says 214) and the 9-vs-10 TEST-tab discrepancy. A narrow verification prompt is prepared; no original data tab may be edited. Do not request more FX fixtures serially.

**Current execution gate:** finish the non-destructive physical header/field and source-of-truth crosswalk (DATA-008/006/002/007), especially the repeated `Customer_State` headers; reconcile/approve the logical contracts; only then build one compact no-I/O QA-005 regression suite. The main workflow, original sheets, callers/senders, Qdrant and Product Indexer remain untouched and inactive/unpublished under the current test boundary.

---

# Answer System Completion Roadmap — Adapter, Customer Context, Token Budget

Updated: 2026-10-22
Status: planning baseline reconciled with 19 goals / 62 tasks; Gate 1 contracts remain in draft. A separate inactive contract-only adapter harness has been tested. No production retrieval adapter or main answer workflow change.

## Purpose and counting rule

This plan turns remaining answer-system work into bounded, testable work. A test case means one distinct scenario with a declared input, expected behavior, evidence checks, and cleanup/read-back where applicable. A negative/positive pair counts as two cases. One case may require more than one execution when testing setup, target, positive control, or cleanup. Counts are a planning estimate, not a claim that every possible input permutation is enumerated.

Existing official baseline remains 15/18 goal groups with scoped positive evidence; AS-10, AS-12 and Retrieval D remain PARTIAL. R-276 is PARTIAL; R-278 is BLOCKED. This is not production readiness.

## Latest checkpoint — T-390 validates the short-term conversation window (2026-10-20)

- **Design clarification:** keep a short rolling conversation window *in addition to* durable customer memory and a rolling conversation summary. The window's purpose is near-term reference resolution (e.g. “اون یکی”) rather than recovery of every old fact.
- The current `Recent_Turns` schema stores each completed turn as a customer message paired with its assistant response. Therefore, this roadmap defines the baseline as **5 prior completed exchanges**, not five single messages; compare 10 only where it adds measurable value.
- Evidence: `backups/bale_crm_2_t390_recent_reference_stability_5v10_2026-10-20.json`; isolated workflow `MKfXWXvbp8WydcLL`, Execution 3016, inactive and synthetic-only.
- Actual Groq result: when the explicit comparison between `معاینه فنی` and `کارشناسی رنگ` remained inside the 5-exchange window (T002–T006), the model resolved `اون یکی` to `کارشناسی رنگ` and cited T002. The current prompt projection limited to the last 2 turns asked for clarification instead.
- In a negative control where the comparison was outside the 5-turn window, the model correctly asked for clarification rather than guessing. In the 10-turn case, T001 was visible again but the model still chose clarification after six intervening exchanges. This demonstrates both the value of recent context and the need to fail closed for older/uncertain references; ten is not a guarantee.
- **Decision:** retain the 5-exchange window as a separate context layer. Do not remove it. Do not push 10 exchanges into every agent by default; target prompt projections/near-term reference resolution and test 1–5-exchange distance, out-of-window clarification, and summary support. Full current-main workflow remains unchanged and inactive.
- Token usage for the four final resolver calls: 603, 894, 640 and 869 tokens respectively. These are per resolver invocation, not total workflow cost. The larger 10-turn prompt did not improve this intentionally older/ambiguous case.

## Latest checkpoint — T-389 actual LLM probe (2026-10-20)

- A separate inactive synthetic workflow `CRM — Customer Context LLM Comparison (Synthetic)`, ID `vzcLr8GaMShgjSdU`, ran the actual `Customer State & Style Analyst` system prompt and current prompt expression through Groq `openai/gpt-oss-120b`. The main workflow and callers were not executed.
- Execution 3011 completed four cases with valid JSON at the main node's 768-token output cap; its fifth call was TPM-limited. Execution 3012 then completed `CANDIDATE_FULL_10_STALE` by itself. Execution 3010 used a 512-token cap and was excluded because all outputs were truncated.
- **CURRENT_5_FRESH passed as a scoped positive control:** actual Groq usage 1,161 prompt / 743 completion tokens, and the analyst surfaced a pending decision between Castrol 10W40 and Total 10W40.
- **CURRENT_5_STALE and CURRENT_10_STALE did not surface both names:** each used exactly 975 input tokens, because the current Analyst prompt sees only the last two turns regardless of builder window.
- Candidate full-window probe used 1,083 prompt tokens with 5 turns and 1,262 with 10 (179 more). The Analyst still did not explicitly include both options in its five relevant facts when summaries/current state were stale, even with T005 included in the 10-turn prompt. Therefore, larger raw history alone is not a proven fallback for this role.
- Result: `PARTIAL_DESIGN_FINDING`, not an end-to-end answer quality PASS. The main design priority is to keep `Conversation_Summary` and `Current_State` current and test that state rollover after each successfully delivered response. Do not add a third summary or increase the raw window yet. Detailed token/output evidence: `backups/bale_crm_2_t389_actual_llm_context_window_probe_2026-10-20.json`.
- Safety: synthetic inputs only, no CRM/Sheets/Qdrant writes, HTTP business gateway, real sender, parent caller, Product Indexer or `mode=index`; test workflow inactive.

## Latest checkpoint — T-388 customer context window 5 vs 10 (2026-10-20)

- In an inactive no-I/O harness, the exact main `Build Customer Context` code passed 5-turn (Execution 3008) and 10-turn (Execution 3009) structural/window controls. Five retains T007–T011; ten retains T002–T011. Current inbound T012 stays separate. Evidence: `backups/bale_crm_2_t388_customer_context_window_5v10_2026-10-20.json`.
- Full context grew from 3,353 to 4,168 JSON characters (+815) in this synthetic example. This is character count only; actual provider tokens/cost were not measured.
- **Key finding:** the prompt sources later trim recent turns again: Planner Agent uses `slice(-3)`, Customer State & Style Analyst `slice(-2)`, CRM Question Prioritizer `slice(-3)`. With both configured windows, the same effective turns reach these role-specific projections (T009–T011 or T010–T011); a larger `Recent_Turns.max_turns` does not automatically give the models more context.
- Positive control: a current `Conversation_Summary` names both products being compared, so both names survive under either configured window. Negative control: when the summary and `Current_State` are stale, neither actual projection sees both names. Candidate simulation shows that forwarding all 10 turns would recover T005 (the 5-turn window would not), but this was not an LLM response test.
- Status: `PASS_SCOPED_CONTEXT_SHAPE_AND_PROJECTION`, not answer-quality/token end-to-end PASS. The answer-agent Groq credential note remains pending, no model call ran, and summary persistence after successful delivery remains unproven. C1/C2 have builder-level evidence only; integrated C3/D3 remain open.
- Decision for now: keep 5 turns as a test baseline, do not assume 10 helps without changing downstream prompt projection; prioritize validating rolling `Conversation_Summary` content. Only consider a separately compressed recent-window summary after testing summary freshness/failure or a configured 10-turn candidate through an authorized LLM path. Main workflow remains inactive/unpublished and unchanged by T-388.

## Important distinction: two different adapter concepts

1. **R-278 retrieval/domain adapter (not yet implemented):** lets the answer/retrieval path use a configured non-Product/Service domain through a declared input/output contract. This is the adapter relevant to Gate 12 / Retrieval D. The current Product Indexer is Product/Service-only; do not widen or publish its unsafe draft just to claim genericity.
2. **Existing Phase 3 experience-event store adapter contract:** workflow n8n crm phase 3, ID QVA20xGdHeAObG5P, contains Build Experience Store Adapter Contract (No I/O). It is an interface-only scaffold: no storage binding, no persistence, no live customer-history loading. It is not the missing R-278 retrieval adapter and does not prove answer-system conversation memory.

## Adapter design and implementation sequence

### A. Define the retrieval adapter contract before connecting it
Required logical input: schema_version, request_id, business_id, configured domain, query, optional typed filters, optional limit, and explicit mode=search.
Required normalized output: status (success, empty, error, unsupported_domain, invalid_request), domain, request_id, config_version, records with stable record_id/normalized fields/source_id/source_fields/retrieval metadata, errors with machine-readable codes, and coverage/unresolved fields.
Rules:
- Search-only by default; reject missing/invalid mode; no indexing/upsert path.
- Domain, collection, field aliases, relations, units and filter mapping come from reviewed configuration, never LLM guesses.
- Unknown domains/fields/aliases fail closed.
- Preserve record/source IDs, values, units, and provenance.
- Never map error to empty; never turn missing fields into negative claims.
- No writes or external source chosen until an approved non-Product/Service source and schema are identified.
- Use an isolated, inactive workflow and synthetic fixtures first. Do not call parent callers, publish, or alter Product Indexer/main answer workflow as part of the initial adapter build.

### B. Adapter readiness gate
Before creating a connected adapter workflow, inventory approved source candidates and confirm one concrete domain/schema exists. policy_catalog and asset_catalog are currently synthetic T-256 fixture domains, not proof of a real source/index. If no real source exists, implement and test only a contract/normalization harness; keep end-to-end R-278 BLOCKED rather than inventing data or claiming completion.

## Latest adapter checkpoint — T-387 PASS_SCOPED (2026-10-19)\n\nA separate two-node workflow, CRM — Retrieval Adapter Contract Harness (No I/O), ID hXNzSjTUojpkMHDL, was created inactive and validated. Executions 2977–2981 passed five synthetic contract scenarios: valid normalized record, unsupported domain fail-closed, valid empty, source error kept distinct from empty, and rejection of mode=index. It reports no source I/O/writes/indexing. Artifact: backups/bale_crm_2_t387_retrieval_adapter_contract_harness_2026-10-19.json.\n\n**Limit:** this is a contract normalizer only. It does not query a real source and is not end-to-end R-278 completion. R-278 remains BLOCKED until an approved non-Product/Service source and schema exist.\n\n## Customer history, preferences, and token-budget assessment

**Project-owner target behavior clarified (2026-10-19): two summaries, not full-history replay.**
- `Memory_Summary` is the durable, sourced customer memory: important stable facts, purchases/services and explicit preferences; retain source, timestamp, explicit/inferred/stale status and memory version.
- `Conversation_Summary` is a compact live summary of the current thread: active question/task, decision state, current constraints and what remains unresolved.
- `Recent_Turns` is a sliding window of a few previous **completed turns** (each turn has an inbound message and its paired response); start with 5 and compare 10 under a measured token budget.
- The current inbound message is passed separately and must always be included. Do not load all historical messages on every turn.
- Candidate state is committed only after a successful response-delivery acknowledgement. If delivery fails, do not label the response as sent or store it as a delivered assistant turn. Test this via a mock, never a real sender.

**Read-only schema/workflow audit (2026-10-19):** main draft `bale_crm 2` (`5JoiNHqrA5YFLnYS`, inactive/unpublished) reads the `Customer_State` tab with `returnFirstMatch=true`. `Build Customer Context` parses nested JSON fields named `Profile`, `Facts`, `Preferences`, `Current_State`, `Purchase_History`, `Service_History`, `Recent_Turns`, `Automation_State`, etc. The project-owner's first schema is mostly flattened and also contains per-turn fields. Flat fields such as Age/Gender/City, Purchase_Count/Last_Purchase, Service_Count/Last_Service and Opt_Out are not automatically merged into those nested objects by the current builder. A repeated-User_ID turn log also cannot be treated as the one-row state table when the lookup returns only the first match. Proposed test shape: one customer snapshot per row in `Customer_State`, a separate `Conversation_Log` with one row per turn, and an explicit mapper/JSON contract before production use. `Build Customer Context` uses `Recent_Turns.max_turns` but defaults to 20 when missing; the `Planner Agent` projection uses the last 3 turns and `Customer State & Style Analyst` uses the last 2. These are not yet a validated context policy, so compare a deliberate 5-turn baseline with 10 turns and measure tokens/answer parity. The current main graph has no outgoing connection from `Response Guard`; a customer-state write-back after the response is not present/proven in this workflow.

**Not yet proven end-to-end:** current answer-system evidence does not establish that the live answer path automatically loads a deliberate last-5 or last-10 completed-turn window, a complete long-term customer profile, past behavior, or durable preferences. Prior narrow follow-up tests cover specific synthetic reference/history shapes only. The Phase 3 event-analysis scaffold builds a compact context for one event and explicitly does not load customer-wide history or persist events.

Before using historical context, define separate sources and trust levels:
- Recent conversation window (e.g. last 5 or 10 prior completed turns, with the current inbound message separate), with chronology and speaker roles.
- Durable customer facts/preferences only when sourced, timestamped, and attributable.
- CRM/business facts from authorized records, distinct from inferred preferences.
- Explicit distinction among stated, inferred, stale, conflicting, and unknown facts.
- Opt-out/consent and tenant/business/customer boundaries; never retrieve another customer's context.
- Summaries must retain source/message references and avoid turning model inferences into facts.

Do not blindly append 5–10 full turns plus all profile/history to every model call. Use staged retrieval and a token budget: current request and intent first; fetch only relevant recent messages/profile facts; compact old history into a sourced summary; reserve output tokens; estimate/count tokens with the actual provider tokenizer when available; log context size, truncation, and omitted sources. Character count alone is not a token count. No universal token savings claim until measured.

## Remaining answer-system test inventory

The following is the initial minimum suite for closing known gaps and validating history/token concerns. Cases are intentionally scoped; expand only when a case exposes a defect or a source/config adds new behavior.

### Group A — Gate 10 field truth and claim safety: 5 new cases
- A1. Missing Availability with valid Duration; no positive availability wording (negative).
- A2. Same fixture with explicit Availability; supported wording retained (positive control).
- A3. Missing booking capability; never claim booking/reservation/payment is possible (negative).
- A4. Explicit supported capability field; answer only that capability and preserve its source (positive control).
- A5. Currency/price/inventory/duration combination with one or more missing fields; preserve each valid field independently and keep only truly missing fields unresolved.
T-384–T-386 already cover important row-level and alternate Availability wording; do not replay them unchanged. A1/A2 are only needed if their exact variant is not already covered by accepted artifacts.

### Group B — Retrieval adapter contract and domain genericity: 10 cases
- B1. Valid configured non-Product/Service domain maps to correct source/collection and returns correct ID/fields.
- B2. Unsupported domain fails closed before any I/O.
- B3. Unknown field alias/filter is rejected or removed according to the declared contract; never silently broaden search.
- B4. Exact ID filter returns only the exact record.
- B5. Relation mapping uses configured target/field, preserves target IDs and units.
- B6. Empty search is reported as valid empty, not error.
- B7. Source/transport failure is error, not empty/no-match.
- B8. Partial records preserve available facts and mark missing requested facts unresolved.
- B9. Persian/Arabic-Indic and Latin identifier normalization matches only the intended record; negative near-match control.
- B10. Explicit mode=search is required; missing/invalid mode rejects before I/O; assert no PUT/upsert/index path.
Dependency: B1/B4/B5 cannot be end-to-end PASS until a real approved non-Product/Service source/index adapter and schema exist. Contract-only synthetic tests do not close R-278.

### Group C — Two-layer customer memory, recent turns, and preference context: 12 cases
- C1. Last 5 **previous completed turns** are ordered correctly; customer and paired assistant response remain linked; current inbound message is separate and always present.
- C2. Last 10 previous completed turns are ordered correctly; the truncation boundary is explicit, with no off-by-one or duplicate current turn.
- C3. A follow-up resolves from the current thread summary/recent-turn window when the referent is clear.
- C4. Ambiguous or competing referents trigger clarification, not guessing.
- C5. Explicit durable customer facts/preferences update `Memory_Summary` and structured fields after a successfully delivered response, with source Turn_ID, timestamp, version and idempotency; no duplicate fact.
- C6. Inferred preference remains labeled as inference and never becomes a stated fact.
- C7. Stale or contradicted preference is surfaced as conflicting/stale or superseded with provenance, not silently treated as current.
- C8. Customer A history/preferences never leak into customer B or another business/tenant.
- C9. Missing history source / retrieval error is distinct from a valid empty history result.
- C10. Current message overrides older intent when explicit; opt-out/contact boundaries remain hard constraints.
- C11. `Conversation_Summary` rolls forward after each successfully delivered answer: current task, decision state, pending question and active constraints stay accurate; resolved obsolete items are removed.
- C12. Persistence is gated by delivery acknowledgement: success can append the paired response and update state; failure must not mark the reply as sent or persist an undelivered reply as delivered.
Status: these cases are not established as a full end-to-end suite today. Use the synthetic fixture first; no complete history is replayed. The recent-turn window is configurable (baseline 5 prior completed turns, compare 10), while the current inbound request remains separate and mandatory.

### Group D — Context selection, token budget, and answer quality: 8 cases
- D1. Token count is measured using the selected provider/tokenizer; character count is not mislabeled as tokens.
- D2. Small context stays within configured input/output budget.
- D3. Long 10-message history is compacted/truncated by relevance while retaining the current request and key facts.
- D4. Irrelevant old messages are excluded from the prompt.
- D5. Relevant preference/history fact is retained after compaction with provenance.
- D6. Near-budget request reserves output tokens and degrades safely rather than exceeding provider limits.
- D7. Provider rate/quota failure produces a safe fallback/review status, not fabricated facts.
- D8. Fixed-input baseline vs optimized context comparison: answer correctness/evidence unchanged while measured input tokens and latency/cost are reported.
No fixed savings percentage is pre-assumed; T-279's 13.3288% reduction applies only to its controlled four-part fixture.

### Group E — Caller-level error/empty and transport failure: 5 cases
- E1. Product parent caller: success vs valid-empty.
- E2. Product parent caller: error vs valid-empty.
- E3. Service parent caller: success vs valid-empty.
- E4. Service parent caller: error vs valid-empty.
- E5. Native transport/socket timeout/failure stays an error and does not become no-match/unavailability.
Status: R-276 PARTIAL because the current test interface does not safely pin the four parent Execute Workflow caller outputs; child lookups include live HTTP POST gateways. Do not run callers until supported safe isolation/mocking or a separately authorized isolated harness exists. No real caller execution in this plan.

### Group F — Integrated answer regression and release gates: 6 cases
- F1. Product + service + history context: all explicit request parts covered once, with row-specific source attribution.
- F2. Partial retrieval + useful historical context: keep valid sourced facts and disclose missing evidence.
- F3. Retrieval error + historical context: history cannot mask the failed live lookup or create a false no-match.
- F4. Mixed-domain response with unrelated/distractor record: no cross-row/domain leakage.
- F5. Long-history token-budget case plus positive/negative claim controls.
- F6. Full regression on the declared supported domain/config matrix, with graph/version read-back and cleanup parity.
These are integration cases after Groups B–E have viable test fixtures; do not run them against the live parent/caller path under current safety constraints.

## Planning count

| Group | New minimum cases | Status / dependency |
|---|---:|---|
| A. Gate 10 remaining truth/capability cases | 5 | Some may be retired as already covered after artifact-level deduplication |
| B. Retrieval adapter / genericity | 10 | T-387 covers five synthetic contract scenarios; real-source B1/B4/B5 remain blocked, and the other cases require artifact-level review |
| C. Two-layer customer memory and recent context | 12 | Not established end-to-end; schema mapping, source and delivery-gated persistence must be defined |
| D. Token budget / context quality | 8 | Requires provider-specific token counting and representative fixtures |
| E. Caller/transport error isolation | 5 | Blocked until safe caller mock/isolation exists |
| F. Integrated regression/release gates | 6 | Runs after prerequisite groups |
| **Total initial minimum** | **46** | Planning estimate; excludes already accepted tests and all out-of-scope delivery/write tests |

The 46 are scenario slots, not 46 guaranteed n8n executions. T-387 has produced scoped contract evidence for five scenarios, leaving at most 41 unclosed slots before artifact-level deduplication; some may be retired after checking accepted artifacts. The five T-387 scenarios do not close real-source B1/B4/B5 or R-278. Additional cases are added only for newly discovered defects or materially new configurations.

## Execution order and exit criteria

1. Read-only inventory of real source adapters, configuration, customer-history source, and relevant schemas.
2. Freeze this plan and record which A cases are genuinely new after artifact-level deduplication.
3. Define adapter input/output contract and implement an isolated, inactive, no-write contract harness; validate B2/B3/B6/B7/B8/B10 first.
4. Select one approved real domain/source before attempting B1/B4/B5; otherwise keep R-278 BLOCKED.
5. Define authorized history source and privacy/tenant rules; implement synthetic C tests before any real customer data.
6. Add provider-token counting and budget enforcement, then run D tests.
7. Resolve R-276 safe caller-mocking prerequisite before E tests.
8. Run F integration tests only after prerequisites pass.
9. Update evidence artifacts, TEST_INDEX, CURRENT_STATE, NEXT_ACTION, and roadmap after each bounded test batch.
10. Production/release readiness remains a separate decision. Do not activate/publish the main workflow, send messages, write CRM/Sheets/Qdrant, or use Product Indexer mode=index as part of this plan.

## Current baseline and references

- Last verified main answer workflow after T-386: bale_crm 2 / 5JoiNHqrA5YFLnYS, version f09ebfdb-9ca8-48b1-9ba0-89f4ad86c11a, inactive/unpublished.
- Isolated answer harness: pQKaLWyvJKUYJ0QJ, inactive/unpublished and restored after T-386.
- Product Indexer: HWl3w4iMas70Owsq; active version remains 38f32a65-5c5e-456c-b565-893d197fc7e6. Its draft must not be published wholesale to apply unrelated fixes.
- Existing Phase 3 event-store contract scaffold: QVA20xGdHeAObG5P, inactive, no persistence; not the R-278 adapter.\n- T-387 retrieval adapter contract harness: hXNzSjTUojpkMHDL, inactive/no-I/O, five synthetic contract scenarios PASS_SCOPED.
- Official scoped closeout: BASE_PHASE_ACCEPTANCE_CLOSEOUT.md.
- Continuation pointer: NEXT_ACTION.md.

## Crosswalk update — owner requirements and tests T-388–T-390 (2026-10-20)

The canonical phase requirement and release gate mapping is in phase-specification/09_REQUIREMENTS_TRACEABILITY_AND_RELEASE_PLAN.md. A test-status crosswalk that maps Groups A–F, prior T evidence, current gaps and a safe next candidate is maintained in phase-specification/10_PHASE1_TEST_STATUS_AND_NEXT_MATRIX.md.

- T-388 supports scoped structural cases C1/C2; it does not prove memory persistence or full answer quality.
- T-389 is a partial LLM/context design finding; stale Conversation_Summary/Current_State can hide important alternatives, so state rollover is a high-value next gap.
- T-390 supports scoped recent reference resolution and safe clarification, not all reference forms.
- Do not replay T-384–T-386 unchanged. R-276 remains PARTIAL and R-278 remains BLOCKED. Use only isolated synthetic tests; the next candidate is design-first and is not an executed T-391 yet.
- 46 scenario slots remain planning inventory rather than guaranteed new executions. Reconcile accepted artifacts before adding new executions.


## T-391 crosswalk — persistence contract emulator (2026-10-20)

- Execution 3017, new inactive workflow 1Qlh7sSD3eaBrbNv, 12/12 cases and 48/48 assertions PASS_SCOPED_IN_MEMORY_CONTRACT_SIMULATION.
- Supports the proposed status semantics and idempotency policy as a pure model; does not validate actual storage integration.
- Next data task: DATA-006 canonical map of the 49 reported CRM_Final headers. Keep DATA-004 implementation gap open until a no-I/O adapter simulation is followed by an authorized isolated integration test that can safely mock persistence.
- Evidence artifact: backups/crm_persistence_contract_harness_t391_execution3017_2026-10-20.json.


## T-393 active loader reproduction (2026-10-20)

T-393 / Execution 3019 reproduced the current active loader behavior in an isolated copy: missing mode and mode=lookup both output operation=index payloads; explicit product/service search returned operation=search. 4/4 cases and 24/24 assertions passed; no HTTP or Qdrant call occurred. INDEX-001 remains HIGH/open because this does not fix or exercise the active graph. Evidence: backups/product_indexer_loader_t393_execution3019_2026-10-20.json.


## INDEX-001 fail-closed candidate design (2026-10-21)

T-393 reproduced the active loader's malformed-mode payload behavior in an isolated code-copy harness. Design-only mitigation is documented in phase-specification/17_INDEXER_FAIL_CLOSED_CANDIDATE_DESIGN.md. No active/draft Product Indexer was changed and no candidate was created. Continue read-only source-of-truth and Service Indexer inspection before deciding whether to build a candidate. T-394 remains unexecuted.


## Service Indexer source path verified read-only (2026-10-21)

Service Indexer draft mEad1xwhDxR63Mmg reads Bale_CRM_Test / Services, builds an embedding representation and connects to Qdrant services/points. It is inactive with no active version and has not been run. The Product Indexer active graph's Google Sheets node for tab product is disabled; product payload source remains unresolved. These facts refine DATA-007 but do not complete it.


## Current traceability checkpoint (2026-10-21)
Consolidated goal/status/test/dependency matrix: phase-specification/21_PHASE_COMPLETION_TRACEABILITY.md. T-395 is a scoped contract pass. The previous T-396 tool-error note was superseded by verified Execution 3021: 15/15 cases and 41/41 assertions passed in the inactive synthetic no-I/O adapter harness. This remains contract-only evidence; physical Sheet schema and main workflow integration remain unverified. Current Gate 1 source crosswalk is in phase-specification/42_GATE1_READONLY_WORKFLOW_SOURCE_FINDINGS_2026-10-22.md and phase-specification/43_DATA_002_006_007_SOURCE_OF_TRUTH_CROSSWALK_DRAFT_2026-10-22.md.
