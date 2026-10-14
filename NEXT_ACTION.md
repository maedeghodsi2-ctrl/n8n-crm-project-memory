# NEXT ACTION — T-234: inverse relation-rule tie test (shared car, conflicting category)

## Latest state — T-233 PASS; tie logic emitted only common constraints; cleanup verified (Execution 2544; 2026-10-14)

- Two rules targeting service_catalog tied on the related_product relevance signal. They shared category `سرویس عمومی` but conflicted on car (`مدل X7` vs `مدل Y9`). Enforcer added the common category, preserved explicit `related_product="قطعه مرتبط D2"`, and left car absent.
- PASS 16/16 assertions. Only TEMP Trigger/Input, Merge3 and Enforcer ran; no model/retrieval/integration node ran.
- Cleanup PASS at `ec025ffe-fd43-4c9e-8db7-464e2bda5d1a`, inactive/unpublished, 72 nodes / 90 edges, exact node/connection parity with T-232 post-cleanup, If.main ordering exact, TEMP disabled and original routes/code restored.
- Evidence: `backups/bale_crm_2_t233_pretest_live_snapshot_2026-10-14.json`; `backups/bale_crm_2_t233_preexecution_relation_candidate_tie_2026-10-14.json`; `backups/bale_crm_2_t233_execution2544_precleanup_2026-10-14.json`; `backups/bale_crm_2_t233_execution2544_postcleanup_2026-10-14.json`.

## T-234 hypothesis

The T-233 case confirmed shared category/conflicting car behavior. T-234 is the inverse symmetry check: two equal-score rules share car `مدل X7` but conflict on category (`سرویس عمومی A` vs `سرویس عمومی B`). Enforcer should preserve explicit related_product D2, add shared car X7, and leave category absent instead of arbitrarily selecting either candidate.

## T-234 plan

1. Re-read live workflow, T-233 post-cleanup snapshot and execution history; confirm 72 nodes / 90 connections, inactive/unpublished, TEMP disabled, latest Execution 2544 and no T-234 execution.
2. Save a full live pretest snapshot.
3. Reuse the same synthetic Enforcer-only harness; change only the two category values in the relation-rule fixture so car values match and category values conflict. No Enforcer code, prompt, model, mapping, or graph logic changes.
4. Connect TEMP input to Merge3 inputs 0 and 1, Merge3 to Enforcer; disconnect all normal inputs and make Enforcer output terminal. Assert common car emitted, category omitted, explicit related_product retained and only synthetic nodes execute.
5. Save pre-cleanup evidence, restore exact T-233 baseline routes and TEMP code/state, compare all nodes/connections, require 72 nodes / 90 edges and inactive/unpublished. Save post-cleanup snapshot. No production code change unless this inverse case exposes a separate defect.
