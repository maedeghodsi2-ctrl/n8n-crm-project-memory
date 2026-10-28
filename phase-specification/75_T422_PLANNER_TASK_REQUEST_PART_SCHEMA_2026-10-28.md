# T-422 — Candidate Planner/Task Generator Schema and Request-Part Lineage

**Date:** 2026-10-28  
**Status:** `PASS_SCOPED_N8N_CANDIDATE_PLANNER_TASK_SCHEMA`  
**Accepted execution:** 3417

## Harness and result

- Workflow: [CRM T-422 Planner/Task Generator Candidate Contract — Synthetic No I/O](https://desktop-60tp8ff.tail10f800.ts.net/workflow/c1n0Ahv3DuLQWsl6)
- ID: `c1n0Ahv3DuLQWsl6`; version `fef4d5f2-df63-41c1-9d94-91c3e6f1671e`; 11 nodes.
- Post-run read-back: inactive/unpublished, no active version, no credentials and no I/O nodes.
- **Execution 3417 SUCCESS — 27/27 cases PASS; 124/124 assertions PASS.**

## Candidate schema being tested

A Planner assignment carries `request_assignment_id`, request text, owner domain, request kind, assignment status, and a `requested_parts` array. Each explicit part carries a distinct `request_part_id`, exact request span, requested fact key, `user_requested=true`, mapping status, and an unresolved reason when needed.

Each Task Generator task links to its assignment IDs and the explicit part IDs it can actually resolve. The CRM Dependency Check projection adds execution routing without dropping those links. The ledger then remains present through Build Final Tasks, Knowledge Builder, and Response Planning. Writer/Guard do not infer requested coverage from task role or a free-form string.

## Results by group

| Group | Cases | Result |
|---|---:|---|
| Mapped valid requests | 5 | Product, service, mixed domain, multiple facts, multiple entities remain distinct |
| Unresolved mapping | 4 | Unknown key, missing owner, explicit unresolved mapping and missing key are retained as unresolved; supported parts can still be answered |
| Retrieval/source failures | 4 | Retrieval error, valid-empty, field mismatch, missing provenance remain unresolved |
| Unrequested enrichment | 1 | Optional failure stays diagnostic-only |
| Fail-closed integrity | 13 | Missing/duplicate IDs, missing parts/links, lossy projection, free-form writer part and reordering are rejected |
| **Total** | **27** | **124/124 assertions PASS** |

## Key design clarification

If a requested fact cannot be mapped to a supported configured source field, the candidate preserves its `request_part_id` and request text but marks it `mapping_status=unresolved`, clears the unsupported fact key/source field, and records a bounded reason. It does **not** fabricate a field mapping or erase the request. Supported requested parts can still be answered; the overall turn stays partial until all explicit parts are resolved.

## Evidence and limits

- Source bundle: [`tests/t422_planner_task_candidate_contract_sources.json`](../tests/t422_planner_task_candidate_contract_sources.json)
- Structured report: [`backups/t422_planner_task_candidate_execution3417_2026-10-28.json`](../backups/t422_planner_task_candidate_execution3417_2026-10-28.json)
- This test uses deterministic synthetic Planner/Task Generator/Dependency output snapshots. **It does not run LLMs or verify LLM extraction accuracy** and does not change the current `bale_crm 2` graph. Its field dictionary is synthetic, not approved physical mapping.
- Main `bale_crm 2`, active Product Indexer, Google Sheets, CRM, Qdrant, sender and external services were untouched.

## Next gate

Use T-421/T-422 as contract baselines to design the additive Planner prompt/output change and Task Generator schema. The current prompt inputs need an explicit, bounded source-field dictionary for mapping requested facts; without it the model cannot prove a requested fact maps to a supported source field. Do not edit the main graph until the proposed fields/prompt change, field crosswalk, and LLM golden examples are reviewed. DATA-008/ID-001 and T-420 credential binding remain independent release blockers.
