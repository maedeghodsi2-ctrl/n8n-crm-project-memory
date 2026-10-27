# T-412 — Request-Part Lineage Candidate in Isolated n8n Harness

**Date:** 2026-10-27  
**Status:** PASS_SCOPED_N8N_SYNTHETIC_REQUEST_PART_LINEAGE  
**Accepted execution:** 3278

## Harness and safety

- Workflow: [CRM T-412 Request-Part Lineage — Synthetic No I/O](https://desktop-60tp8ff.tail10f800.ts.net/workflow/2djHdiCAgo2X2xhc)
- ID: `2djHdiCAgo2X2xhc`; final version: `3dc36953-275d-42d6-b786-7fd3c4b4ce75`.
- Exactly two nodes: Manual Trigger and Code. No credentials, network, HTTP, Sheets, CRM, Qdrant, caller, child workflow or sender.
- Post-run read-back: `active=false`, `activeVersionId=null`, two nodes, no credentials/I/O.
- Execution 3277 is excluded: the harness assertion expected a particular diagnostic label for a lossy final projection. The validator correctly returned `PART_SET_OR_ORDER_NOT_PRESERVED`; the assertion was corrected and the accepted run is Execution 3278.

## Result

**45/45 candidate cases PASS** across the three committed suites, plus **4/4 current-contract integration checks PASS**:

| Suite/check | Result |
|---|---:|
| T-407 lineage validator | 18/18 |
| T-408 Planner-to-request-part mapper | 18/18 |
| T-409 mapper → lineage validator chain | 9/9 |
| Current-shaped Planner without `requested_parts` | Correctly blocked |
| Additive candidate with separate price + inventory parts | Correctly maps two parts |
| Candidate lineage through final context | PASS |
| Lossy final projection | Correctly blocked |

The current-shaped Planner fixture lacks `requested_parts`, so the candidate mapper fails closed with `ASSIGNMENT_PARTS_MISSING`. Adding two explicitly requested facts creates two distinct request-part records linked to the same assignment; the validator accepts the intact context and blocks a lossy projection.

## Limits

This is actual **n8n runtime evidence for the isolated synthetic harness**, not the main workflow, a live LLM extraction test or production integration. It proves that the candidate contract is runnable and rejects missing/lost mappings; it does not implement the proposed fields in `bale_crm 2`.

## Next gate

Use the fresh current-draft audit (version `2876a51e-a8f6-4a2e-ac2a-15fab14e4f51`) to prepare an additive integration candidate only after separate design review: stable per-assignment ID, per-requested-fact `request_part_id`/fact key, task links, explicit unrequested-enrichment marker, and fail-closed projection through the Knowledge Builder, answer-planning context and final Guard. Do not edit the main workflow until the candidate fields/prompt contract and tests are agreed. The main workflow remains inactive/unpublished.


## Reproducible harness source

- Code-node source copied from the final isolated harness after execution: [tests/t412_request_part_lineage_n8n_harness.js](../tests/t412_request_part_lineage_n8n_harness.js).
