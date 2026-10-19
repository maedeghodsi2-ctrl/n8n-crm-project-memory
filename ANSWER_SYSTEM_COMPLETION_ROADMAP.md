# Answer System Completion Roadmap — Adapter, Customer Context, Token Budget

Updated: 2026-10-19
Status: planning baseline; a separate inactive contract-only adapter harness has been created and tested. No production retrieval adapter or answer workflow change.

## Purpose and counting rule

This plan turns remaining answer-system work into bounded, testable work. A test case means one distinct scenario with a declared input, expected behavior, evidence checks, and cleanup/read-back where applicable. A negative/positive pair counts as two cases. One case may require more than one execution when testing setup, target, positive control, or cleanup. Counts are a planning estimate, not a claim that every possible input permutation is enumerated.

Existing official baseline remains 15/18 goal groups with scoped positive evidence; AS-10, AS-12 and Retrieval D remain PARTIAL. R-276 is PARTIAL; R-278 is BLOCKED. This is not production readiness.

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

**Not yet proven end-to-end:** current answer-system evidence does not establish that the live answer path automatically loads the last 5 or 10 messages, a complete long-term customer profile, past behavior, or durable preferences. Prior narrow follow-up tests cover specific synthetic reference/history shapes only. The Phase 3 event-analysis scaffold builds a compact context for one event and explicitly does not load customer-wide history or persist events.

Before using historical context, define separate sources and trust levels:
- Recent conversation window (e.g. last 5 or 10 messages plus current message), with chronology and speaker roles.
- Durable customer facts/preferences only when sourced, timestamped, and attributable.
- CRM/business facts from authorized records, distinct from inferred preferences.
- Explicit distinction among stated, inferred, stale, conflicting, and unknown facts.
- Opt-out/consent and tenant/business/customer boundaries; never retrieve another customer's context.
- Summaries must retain source/message references and avoid turning model inferences into facts.

Do not blindly append 5–10 full messages plus all profile/history to every model call. Use staged retrieval and a token budget: current request and intent first; fetch only relevant recent messages/profile facts; compact old history into a sourced summary; reserve output tokens; estimate/count tokens with the actual provider tokenizer when available; log context size, truncation, and omitted sources. Character count alone is not a token count. No universal token savings claim until measured.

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

### Group C — Recent conversation, customer behavior, and preference context: 10 cases
- C1. Last 5 messages are ordered correctly and speaker roles are preserved.
- C2. Last 10 messages are ordered correctly; truncation boundary is explicit.
- C3. Follow-up refers to a known entity in recent history and resolves correctly.
- C4. Ambiguous/multiple possible referents triggers clarification, not guessing.
- C5. Durable explicit preference is retrieved with source and timestamp.
- C6. Inferred preference remains labeled as inference and never becomes a stated fact.
- C7. Stale or contradicted preference is surfaced as conflicting/stale, not silently treated as current.
- C8. Customer A history/preferences never leak into customer B or another business/tenant.
- C9. Missing history source / connector error is distinct from genuinely empty history.
- C10. Current message overrides older preference when the user explicitly changes their request; opt-out/consent boundaries are respected.
Status: these are NOT established as a full end-to-end suite today. First confirm the actual history source/schema and authorization. Use synthetic fixtures until approved data access exists.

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
| C. Conversation/customer context | 10 | Not established end-to-end; history source and access boundaries must be defined |
| D. Token budget / context quality | 8 | Requires provider-specific token counting and representative fixtures |
| E. Caller/transport error isolation | 5 | Blocked until safe caller mock/isolation exists |
| F. Integrated regression/release gates | 6 | Runs after prerequisite groups |
| **Total initial minimum** | **44** | Planning estimate; excludes already accepted tests and all out-of-scope delivery/write tests |

The 44 are scenario slots, not 44 guaranteed n8n executions. T-387 has now produced scoped contract evidence for five scenarios, leaving at most 39 unclosed slots before artifact-level deduplication; some may be retired after checking accepted artifacts. The five T-387 scenarios do not close real-source B1/B4/B5 or R-278. Additional cases are added only for newly discovered defects or materially new configurations.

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