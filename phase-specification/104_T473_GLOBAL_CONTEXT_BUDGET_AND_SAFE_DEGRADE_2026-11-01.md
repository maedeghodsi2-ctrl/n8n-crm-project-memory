# T-473 — deterministic global context budget and safe degradation (2026-11-01)

**Scope:** isolated, inactive Manual Trigger + Code-only candidate `JLpDY9SJyhTOibIa`; no provider, Sheets, CRM, Qdrant, HTTP, parent caller or sender I/O.

## Implementation candidate

A candidate-only `applyContextBudget` stage was added at the end of each of the three projections:

- `Build Answer Context`: hard serialized JSON cap 17,000 characters.
- `Build Response Planning Context`: hard cap 12,000 characters.
- `Build Response Writer Context`: hard cap 12,000 characters.

Each output reports `response-context-budget/1.0.0`, cap, reserve, actual serialized size, pre-diagnostic size, compaction flag, omission count and bounded omission paths. A 1,000-character reserve is held inside each stage's hard cap. If a protected request/retrieval/evidence structure cannot be made to fit safely, the Code node throws before the downstream Agent rather than silently exceeding the limit.

The deterministic compactor caps oversized optional objects/arrays and descriptive strings, retains protected request/retrieval/source/evidence structures, and removes optional customer/business context branches only after key caps. The Answer Context also applies requested-domain filtering to `domain_catalog`, `data_dictionary`, and `field_semantics`, retaining global schema/rules and the requested domain while excluding unrequested domains.

Backups:
- `backups/bale_crm_2_d6_budget_pre_T473_candidate_2026-11-01.json`
- `backups/bale_crm_2_d6_budget_post_patch_pre_T473_stress_2026-11-01.json`

## Test evidence

| Execution | Result | Treatment |
|---:|---|---|
| 3569 | Code parse error, `Illegal return statement` from first wrapper draft | Excluded; repaired before execution 3570 |
| 3570 | T-464 positive Guard control, 5/5 | Accepted as non-regression only; not a new test group |
| 3571 | First oversized stress fixture exceeded Answer Context budget and failed closed at 137,657 chars | Initial stress-policy defect; not accepted |
| 3574 | T-473 stress run, 11/11 | Preliminary pass before final reserve/size telemetry refinement |
| 3576 | **T-473 PASS, 11/11** | Accepted final run after size telemetry and reserve refinement |

Execution 3576 produced:
- Answer Context: **15,184 chars / 17,000 cap**.
- Planning Context: **7,839 chars / 12,000 cap**.
- Writer Context: **7,828 chars / 12,000 cap**.
- Answer projection compacted a 121-key profile, 101-key preference map, 101-key state map and 120-key business/customer metadata maps with nested stress values. It reported **507 omitted keys/branches**.
- Preserved exact current request, Product domain/task, Product ID `SYNTH-T464-P1`, exact `comparative_recommendation` source field, global rules and requested Product definition, confirmed vehicle fact, explicit professional tone and latest five paired turns.
- Removed unrequested Service/workspace schema branches.
- Final Guard retained the source-backed comparison, `answer_status=complete`, Guard passed.
- No live provider or external I/O.

Accepted deterministic suite: **23 groups / 171 assertions PASS_SCOPED**. T-473 is one unique group; executions 3570 and 3574 are non-regression/preliminary runs and do not add groups.


## T-474/T-475 offline preflight — not accepted n8n executions

A pure-JavaScript preflight using the saved candidate helper exposed a defect in the first record-degrade implementation: `markDomain` updated the original input object instead of the compacted output clone. As a result, the retained rows could be reduced while retrieval metadata still appeared complete. This is a real contract defect; do not mark T-474 passed.

The corrected helper was then exercised in an offline JavaScript simulation (not n8n):
- A 12-row Product context compacted to 3 rows.
- `result_count=12`, `included_count=3`, `omitted_count=9`, `truncated=true`, domain status `partial`, overall retrieval status `partial`, and `required_retrieval_complete=false` were consistent.
- A 25,000-character protected current message failed closed at 25,364 serialized characters against a 17,000-character Answer Context cap.

This is only a local logic/preflight result. No T-474/T-475 n8n execution or candidate read-back was completed. The live candidate was being staged when n8n connection failures/timeout occurred; its current version and whether the attempted fixture/verifier update landed remain **UNKNOWN**. First recover by read-only live workflow inspection, then apply the corrected `markDomain` implementation to the candidate if absent. Do not execute or mutate main until candidate state is reconciled.

## T-474/T-475 offline logic preflight (NOT ACCEPTED as n8n tests; 2026-11-01)

- The live candidate was read at version `3e939650-972a-4aa6-87a4-f28c9583a9db`, inactive/unpublished, 10 nodes. Its T-474 fixture (`source_extra_` distractor fields) and T-474 verifier were present. At that read-back, the helper still referenced the original `root` input in `markDomain`. Exact targeted snapshot: `backups/bale_crm_2_t474_current_candidate_pre_ledger_fix_2026-11-01.json`.
- A subsequent backup + candidate patch attempt returned an n8n connection error after the backup was created. The current live candidate state after that ambiguous request is UNKNOWN; do not assume patch landed. Re-read before any mutation or execution.
- Corrected offline simulation changed `markDomain` to update the compacted output clone (`out`) consistently. Answer Context degraded 12 Product records to 3: result_count=12, included_count=3, omitted_count=9, truncated=true, domain/overall status=partial and required_retrieval_complete=false.
- The same offline simulation on Planning and Writer source_data contexts degraded 12 records to 1: source_record_count=12, record_count=1, omitted_count=11, domain status partial, overall retrieval partial, required_retrieval_complete=false.
- T-475 offline negative control: a 25,000-character protected current message failed closed before output at 29,756 serialized characters against a 12,000-character Planning Context cap. This is local JavaScript logic evidence, not an n8n execution.
- **No T-474/T-475 accepted n8n execution IDs exist.** Do not add these offline checks to the accepted test count. Main workflow was not touched.

## Remaining limitations / next actions

- T-473 proves deterministic character-budget compaction, not an exact provider-token limit. Character counts are not tokenizer counts.
- The record-array degrade branch and retrieval-count/partial-status reconciliation still require T-474.
- T-475 must prove that a protected request/source object that cannot fit fails closed before any Agent node.
- n8n connection became intermittently unavailable during attempted T-474 setup. The attempted update may or may not have completed; **do not retry the write or execute until a fresh workflow read establishes exact version and fixture state**. The last known fully read-back candidate version before that ambiguous call was `cc4d81dd-174f-44a5-9e5e-f71320ca959a`; this is not a current-state claim.
- Main `bale_crm 2` was not modified, executed or published for T-473. Last read-back remains `324105a6-55fb-40f4-a1ae-913474dedbbb`, inactive/unpublished, 70 nodes. The D6 helper has not yet been integrated into main.
