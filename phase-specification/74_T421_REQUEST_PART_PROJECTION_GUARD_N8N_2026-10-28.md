# T-421 — Request-Part Lineage and Projection Chain through Guard

**Date:** 2026-10-28  
**Status:** `PASS_SCOPED_N8N_SYNTHETIC_REQUEST_PART_PROJECTION`  
**Accepted execution:** 3405

## Harness and result

- Workflow: [CRM T-421 Request-Part Projection Chain — Synthetic No I/O](https://desktop-60tp8ff.tail10f800.ts.net/workflow/zxA9l9QWg9uCB2af)
- ID: `zxA9l9QWg9uCB2af`; version `62e06f22-0aff-4f79-82ed-406eb026b3e9`; 11 nodes.
- Post-run read-back: inactive/unpublished, no active version, no credentials and no external-I/O nodes.
- **Execution 3405 SUCCESS — 22/22 cases PASS; 80/80 assertions PASS.**

## Coverage

| Group | Cases | Acceptance |
|---|---:|---|
| Positive lineage | 4 | Product price+inventory, service duration+availability, mixed product/service, two entities in same domain |
| Fail-closed contract | 13 | Missing parts/owner/key, unmapped key, duplicate assignment/part IDs, lost task link, ledger dropped/changed, writer free-form part, duplicate writer part |
| Partial answerability | 4 | Retrieval error, valid empty, field mismatch and missing provenance remain unresolved instead of fabricated |
| Unrequested enrichment | 1 | Failure of an unrequested optional task is retained as diagnostic and does not block a supported requested answer |
| **Total** | **22** | **80/80 assertions PASS** |

## Verified contract behavior

The candidate uses different stable identifiers for `request_assignment_id` and `request_part_id`. Each task links to its owning assignment and explicit requested parts. The ledger and its order are preserved through the candidate Build Final Tasks, Knowledge Builder, Answer Context, Response Planning Context and Writer Context projections. Writer coverage is allowed only when the result matches the configured synthetic field and has a source record ID. Missing/error/empty/wrong-field/no-provenance cases stay unresolved. Guard rejects missing/duplicate/reordered parts, missing task links, free-form part strings and unsupported evidence.

## Evidence and limits

- Reproducible Code-node source bundle: [`tests/t421_request_part_projection_candidate_sources.json`](../tests/t421_request_part_projection_candidate_sources.json) (bundle SHA recorded in [report](../backups/t421_request_part_projection_execution3405_2026-10-28.json)).
- The route uses fully synthetic test fixtures. The Product/Service key-to-field map is a candidate map, not an approved physical source crosswalk.
- This is deterministic projection/Guard plumbing, **not** Planner/Task Generator/Strategy LLM semantic extraction and not proof the main graph carries these fields today.
- Main `bale_crm 2`, Product Indexer, Google Sheets, CRM, Qdrant, sender and all external services were untouched.

## Next gate

Use T-421 as the contract baseline to test a candidate Planner/Task Generator output schema against actual-shaped request examples. Require a separate assignment ID and a distinct part/fact key for each explicit requested answer component, and keep unsupported mappings unresolved. Validate the schema against the current prompt contracts before considering any main-graph change. DATA-008/ID-001 and the T-420 authentication credential gap remain independent release blockers.
