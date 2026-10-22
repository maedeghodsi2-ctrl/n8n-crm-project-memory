## Goal/task completeness baseline and Adapter fixture decision — 2026-10-22

- The full crosswalk is [36_GOAL_TASK_COMPLETENESS_AUDIT_2026-10-22.md](36_GOAL_TASK_COMPLETENESS_AUDIT_2026-10-22.md): all 19 listed goals G1–G19 are mapped to existing/new task IDs or explicit conditional/future/undefined statuses; backlog now contains 62 unique task IDs.
- The eight added tasks are SPEC-002 (documentation closure gate), SCOPE-001 (domain/source capability matrix), ID-001 (identity bridge), CFG-001 (business configuration semantics), ARCH-001 (multi-Agent role/orchestration/budget contract), DATA-010 (canonical context schema), QA-005 (compact corrected no-I/O regression), and PERF-002 (conditional scale benchmark). Drafts 37–41 define the logical contracts; [42](42_GATE1_READONLY_WORKFLOW_SOURCE_FINDINGS_2026-10-22.md) records inspected node constraints and [43](43_DATA_002_006_007_SOURCE_OF_TRUTH_CROSSWALK_DRAFT_2026-10-22.md) crosswalks sources to logical entities. None of these design additions claims implementation complete.
- Adapter fixture static audit: Execution 3125 / `FX-AUDIT-002`, 20 structural assertions (18 pass, 2 fail), 21 findings including 11 blockers, only FX-001…FX-008 available. Evidence: `backups/fx_adapter_fixture_audit_execution3125_2026-10-22.json`. It is not an Adapter runtime test.
- Decision: stop serial Gemini harvesting of FX-009…FX-018. Use T-396 as the initial contract baseline, settle DATA-010/ID-001 and run only QA-005's corrected gap cases when inputs exist. No repeated fixture read-back is required.
- Current implementation entry remains gated on Gate 1: DATA-008 non-destructive physical-header ambiguity resolution; DATA-006/002/007 source mapping; DATA-010 canonical schema; ID-001 identity rules; SCOPE-001 domain/source matrix. Main `bale_crm 2`, original Sheets, caller/sender, Qdrant and Product Indexer remain untouched under current constraints.

---

# Phase Completion Traceability — CRM Answer System, Persistence, Multi-business, Phase 2/4

**Updated:** 2026-10-22  
**Status:** Working traceability map, not a release-readiness statement.  
**Purpose:** Keep verified evidence, scoped synthetic passes, implementation gaps, owner actions and release gates in one place. New contract-harness passes must never be counted as live integration passes. The broader goal/task register is `22_MASTER_GOAL_AND_TASK_CLOSURE_PLAN.md`.

## 1. Non-negotiable execution boundaries
- Main workflow bale_crm 2 (ID 5JoiNHqrA5YFLnYS) remains inactive/unpublished and must not be executed as part of these isolated tests.
- No real customer messages, live sender, production caller, CRM/Google Sheets/DataTable write, Qdrant PUT/upsert or Product Indexer webhook call during answer-system contract tests.
- Product Indexer (HWl3w4iMas70Owsq) is currently active and has a reproduced fail-open mode gap. This risk is HIGH/open but intentionally deferred while Phase 1 answer/persistence behavior advances. Do not call missing/invalid mode or mode=index on the live endpoint; do not execute HTTP Qdrant1 PUT.
- All synthetic harnesses must remain inactive/unpublished, have no unintended I/O node and be post-run read back.
- An execution status of success is not sufficient. The expected business assertions and actual output are required.

## 2. Evidence classification
- **LIVE_VERIFIED:** read-only node/workflow metadata, active/draft versions, configured edges and code strings. Not equivalent to business-data correctness.
- **EXECUTION_VERIFIED_SCOPED:** an actual isolated synthetic harness execution produced its stated assertions. Does not prove the current main workflow or live storage.
- **DESIGN_ONLY:** proposed contract/acceptance not run.
- **BLOCKED/UNKNOWN:** required evidence cannot currently be obtained. Never reinterpret as PASS or FAIL without the missing evidence.

## 3. User goals to acceptance status

| Goal | Current evidence / gap | Status | Required completion evidence |
|---|---|---|---|
| Generic multi-business operation | T-395 / Execution 3020 passed 10/10 cases and 30/30 assertions in-memory; main currently hardcodes A001, business profile selection takes first item, customer state filters User_ID only. | Contract pass scoped; implementation gap open | After actual tab schema is reconciled, implement Business_ID config resolution and composite business/customer key, then isolated integration regression. |
| Answer based on available business knowledge | Existing Product/Service Lookup route and response guard have scoped tests; official historic baseline was 15/18 goal groups with partial/blocking areas including R-276 and R-278. | Partial / needs remaining regression | Complete retrieval groups, multiple-domain questions, unresolved/error distinctions and evidence-field validation under synthetic end-to-end harness. |
| Customer-appropriate tone/style | Actual Groq probe T-389 found a fresh summary surfaced compared product options; stale context projections failed to surface both reliably. | Partial design finding | Test stable style decisions with current durable memory + summary, with token/runtime measurements. |
| Correctly identify customer status and react | Specialized state/strategy/guard paths exist, but live end-to-end status transition/persistence is not certified. | Partial | Positive/negative synthetic scenarios for new/returning, complaint suppression, open case, human handoff, opt-out, resolved question and retrieval error. |
| Long-term memory + rolling conversation summary + recent turns | T-388 checked 5/10 context shape; T-389 exposed role-specific prompt truncation; T-390 showed 5 complete exchanges can resolve near reference while out-of-window references should clarify. | Scoped evidence exists; end-to-end rollover open | Keep 5 completed message+answer exchanges as baseline; test summary/current-state rollover after confirmed delivery, projections per agent and clarification outside reliable window. |
| Store every required turn and update Customer_State safely | DATA-004/005 contract drafted; T-391 passed 12/12 cases and 48/48 assertions in an in-memory model. Main graph currently has no visible per-turn append/state-upsert path. T-396 / Execution 3021 is now verified in `TEST_INDEX.md` and `CURRENT_STATE.md`: 15/15 cases and 41/41 assertions passed in the synthetic adapter contract harness; it performed no Sheet read/write and does not prove physical tab/schema compatibility. | Model pass only; live write path not implemented/verified | T-396 is confirmed scoped contract evidence; next reconcile actual tabs (DATA-008), then finalize source/map and test an isolated persistence plan before main workflow changes. |
| Do not mark undelivered response as sent | T-391 modeled failed/unknown/pending delivery and persistence-only retry successfully. Current main has no configured outbound sender and no verified channel delivery acknowledgement. | Contract pass scoped; real delivery lifecycle not implemented | Per-channel delivery capability/reconciliation contract before any send activation. |
| Generalize across Telegram, Instagram, Bale and other channels | Channel identity map is defined logically; current main hardcodes business A001 and no verified channel-aware identity map is wired. | Design-only / implementation gap | Channel account/user → Customer_ID mapping, collision/non-merge tests and channel-specific idempotency/delivery receipt acceptance. |
| Product/service source-of-truth and accurate retrieval | Service Indexer inactive draft reads Bale_CRM_Test/Services and connects Gemini embedding → Qdrant services/points. Product Indexer active sheet node is disabled; product payload origin remains unknown. Qdrant is an index, not proven master. | Service draft path known; product source unresolved | Owner/source documentation; exact schema, uniqueness, freshness, update/reindex and stale-point policy. Do not run indexing while scope says no writes. |
| Fail-closed Product Indexer behavior | T-392 passed a proposed guard in-memory; T-393 reproduced missing/unsupported mode → operation=index in a copy of the active loader. No live PUT was executed. | HIGH/open; intentionally deferred | Separate authorization, exact active snapshot and inactive candidate, then mock-only acceptance for reject-before-PUT. Not a current next action. |
| Phase 2 deeper analysis after persistence | Phase 2 workflow is inactive. Current graph ends at a contract builder; history-record/upsert nodes are disconnected from that path. | Integration gap open | Connect only after Phase 1 commit contract is accepted; test idempotent analysis handoff, stale-event ordering and failure isolation. |
| Phase 4 pre-written post-purchase messages and follow-ups | Phase 4 workflow is inactive; queue/review/safety branches exist, but no sender was found in inspected graph. | Partial scaffolding only | Test trigger inputs across online/in-person purchase; policy/consent/opt-out, duplicate prevention, timing and review gate using synthetic records; real sender stays off until owner acceptance. |
| Avoid agent TPM/token overflow while keeping replies complete | T-389 measured selected calls and found stale context can cause omission; T-388 showed configured window does not guarantee agents receive full window because prompt expressions re-trim. Whole-workflow cost/latency has not been proven. | Partial measurement | Capture per-agent prompt/completion tokens, total token sum per turn, retries, latency and answer completeness on realistic multi-intent fixture; optimize projections based on measured contribution, not window length alone. |
| One-month synthetic business dataset | Gemini previously proposed 100–150 customers and scenarios, but existing data is only a test seed and current sheet inventory conflicts with n8n cached refs. | Proposal only | Finish DATA-008 first; then define coherent 30-day event timeline, catalog and customer histories with consistency checks before generating synthetic records. |
| Deliver a version the owner can manually test | REL-001/002 package and owner-acceptance gates remain open. | Not ready | Complete goals/backlog, isolated regressions, sanitised export/package, configuration checklist, expected fixtures, known limitations and rollback instructions; owner manually imports/tests, nothing auto-activated. |

## 4. Latest scoped test evidence

| Test | Actual result | What it establishes | What it does not establish |
|---|---|---|---|
| T-388 | PASS_SCOPED_CONTEXT_SHAPE_AND_PROJECTION | Five/ten stored recent exchanges can be shaped as expected. | Answer quality or full-window delivery to every agent. |
| T-389 | PARTIAL_DESIGN_FINDING | Actual Groq prompt-projection behavior/token samples; fresh summaries help. | Full answer-system completeness or end-to-end token budget. |
| T-390 | PASS_SCOPED_RECENT_WINDOW_VALUE_WITH_SAFE_CLARIFICATION | Five completed exchanges improved near reference resolution; older/uncertain reference prompts clarification. | Long-term recall or full main workflow integration. |
| T-391 / Execution 3017 | PASS_SCOPED_IN_MEMORY_CONTRACT_SIMULATION; 12/12 cases, 48/48 assertions | Proposed persistence/idempotency/delivery-gated update contract in memory. | Live Google Sheets write path or channel delivery. |
| T-392 / Execution 3018 | PASS_SCOPED_SYNTHETIC_FAIL_CLOSED_GUARD_CONTRACT; 14/14 cases, 51/51 assertions | Proposed validator contract in memory. | Safety of active Product Indexer. |
| T-393 / Execution 3019 | PASS_SCOPED_ACTIVE_LOADER_BEHAVIOR_REPRODUCTION; 4/4 cases, 24/24 assertions | Copy of active loader creates index payload for missing/unsupported mode; valid searches stay on search branch. | Actual live Qdrant write. |
| T-395 / Execution 3020 | PASS_SCOPED_MULTI_BUSINESS_ROUTING_CONTRACT_SIMULATION; 10/10 cases, 30/30 assertions | Intended business configuration/state isolation contract in memory. | Correctness of live main nodes. |
| T-396 / Execution 3021 | PASS_SCOPED_LEGACY_CUSTOMER_CONTEXT_ADAPTER_CONTRACT_SIMULATION; 15/15 cases, 41/41 assertions | Synthetic adapter contract covers legacy-row normalization, provenance and status-value distinctions without I/O. | Live Sheet reads/writes, physical tabs/headers, or main workflow integration. |

## 5. Dependency-ordered remaining work

### Gate 0 — reconcile physical schema and data source
1. T-396 / Execution 3021 is recovered and verified; do not rerun it solely to resolve the former tool error. Its result is scoped to the synthetic adapter contract.
2. Prompt #26 has since returned owner-provided ordered headers for the reported original tabs. DATA-008 remains partial for a different reason: the supplied Customer_State list repeats nine header names (ten extra occurrences), contradicting the report's claim of zero duplicates, and the physical node-to-column crosswalk is unverified. See 27_GEMINI_HEADER_RECONCILIATION_FINDINGS_2026-10-21.md and 42_GATE1_READONLY_WORKFLOW_SOURCE_FINDINGS_2026-10-22.md. Do not rerun #25/#26 by default and do not edit/map the original Customer_State tab by header name.
3. Update DATA-006/007/009 based on evidence; do not alter the sheet or assume the tab inventory.

### Gate 1 — finalise logical/physical adapter mapping
4. Confirm source-of-truth and field meanings for Business_Config_Master, Customer_State, Conversation_Log/CRM_Final legacy rows, Services and Product catalog.
5. Specify exact upsert/append keys, current-state merge policy, provenance, timestamp semantics and delivery lifecycle.
6. Confirm Google Sheets can meet idempotency/concurrency/reconciliation requirements; if not, assess a more atomic store as a separate decision. Do not add SQL merely as a search optimisation without a separate benchmark.

### Gate 2 — safe Phase 1 implementation planning
7. Draft node-level changes as a versioned diff; do not edit main workflow until contracts and schema mapping are accepted.
8. Use isolated fixtures/mock storage to test business routing, log append/upsert, summary rollover only after confirmed delivery, retry and no cross-business leak.
9. Re-run relevant regressions: multiple intents/domains, retrieval error vs unknown data, explicit preference conflict, complaint/handoff, opt-out and token/latency budget.

### Gate 3 — Phase 2/4 integration and owner release
10. Phase 2 starts only after durable commit is confirmed; no out-of-order/stale analysis can overwrite latest customer state.
11. Phase 4 queue is tested independently with synthetic triggers and explicit consent/suppression; sender remains disabled until owner approves.
12. Prepare sanitised test bundle and owner manual acceptance. No workflow is activated automatically.

## 6. Current next action

The goal/task register is in `22_MASTER_GOAL_AND_TASK_CLOSURE_PLAN.md`; the full G1–G19 / 62-task crosswalk is in `36_GOAL_TASK_COMPLETENESS_AUDIT_2026-10-22.md`. T-396 / Execution 3021 remains confirmed scoped contract evidence (15/15 cases, 41/41 assertions). Prompt #26 has already returned owner-provided ordered headers, but the Customer_State duplicate-header contradiction remains unresolved and QA row-level assertions are still only reported by Gemini. Current DATA-008 status is `ORDERED_HEADERS_REPORTED; CUSTOMER_STATE_DUPLICATE_HEADER_CONFLICT_OPEN; PHYSICAL_N8N_CROSSWALK_NOT_VERIFIED`; DATA-003 remains `SYNTHETIC_LAYER_AND_QA_REPORTED_PASS_47_OF_47; EVIDENCE_ITEMIZATION_PENDING`. Do not issue another header prompt by default. Continue the Gate 1 crosswalk in docs 42/43, and do not change any original Sheet or n8n mapping until the ambiguity is resolved.

