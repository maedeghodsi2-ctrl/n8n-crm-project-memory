# T-395 — Multi-business configuration and customer-state scoping (synthetic, no I/O)

**Status:** PASS_SCOPED_MULTI_BUSINESS_ROUTING_CONTRACT_SIMULATION  
**Purpose:** Validate the desired generic business-resolution contract and composite customer-state key using only in-memory synthetic fixtures.\n\n**Harness ID:** Mg3tTvUxhwo05eWQ  \n**Draft version:** 98d47ce3-c2a5-4ade-bdf2-61fcbfc6639c  \n**Live preflight:** active=false, activeVersionId=null, 3 nodes (Manual Trigger + 2 Code), no external I/O, no prior executions. This is not a run of bale_crm 2.

## Read-only findings that motivate this test
Main workflow bale_crm 2 (ID 5JoiNHqrA5YFLnYS) is inactive, draft c1c3005f-04cf-4aa6-9300-ceb612318b74, activeVersionId=null:
- Identify Business hardcodes business_id=A001.
- Load Business Profile points at Bale_CRM_Test / Business_Config_Master with no configured filter; Build Business Profile consumes only the first input item.
- Load Customer State points at Customer_State, filters on User_ID only, and returns first match. It does not scope by Business_ID.
- Merge Customer State uses combine-by-position.
These are configuration/code observations; no Google Sheets rows were read and the main workflow was not executed.

## Proposed contract
1. Business ID comes from an explicit trusted workflow/channel configuration, not a shared hard-coded value.
2. Resolve exactly one config row by Business_ID. Missing, unknown or duplicate matches fail closed; never choose the first row by default.
3. Resolve customer state by composite key (Business_ID, User_ID/Customer_ID).
4. No match in the requested business means a new-customer/no-state path; never return another business's state.
5. Duplicate state rows for a composite key are an ambiguity error.
6. Current inbound message/profile survives when state lookup returns no row.
7. Trim outer whitespace for IDs but do not silently case-fold them.
8. The harness models the required contract only. It does not prove the current main graph implements it.

## Synthetic matrix — 10 cases / 30 assertions expected

| Case | Scenario | Expected |
|---|---|---|
| MB-01 | Config rows shuffled; request selects A001 | Select exact A001 config, not first row |
| MB-02 | Request selects B002 | Select exact B002 config |
| MB-03 | Missing/blank Business_ID | Reject: business_id_required |
| MB-04 | Unknown Business_ID | Reject: business_config_not_found |
| MB-05 | Duplicate config rows for one Business_ID | Reject: business_config_ambiguous |
| MB-06 | Same User_ID exists in A001 and B002 | Return only state matching both IDs |
| MB-07 | A001 has no state but B002 has same User_ID | New-customer/no-state; no cross-business fallback |
| MB-08 | Duplicate state rows for composite key | Reject: customer_state_ambiguous |
| MB-09 | Missing User_ID | Reject identity lookup; select no row |
| MB-10 | IDs have outer whitespace | Trim then exact-match; preserve case |

Target is 10/10 cases and 30/30 assertions. Actual output is authoritative after execution.

## Safety and execution
- A separate inactive Manual Trigger + Code-only harness is required.
- Synthetic fixtures live entirely inside Code nodes. No Sheets, DataTable, CRM, Qdrant, HTTP, credentials, Execute Workflow caller or sender nodes.
- Use test mode and pin only the Manual Trigger.
- Read assertion results and post-run workflow metadata; confirm inactivity, no active version, unchanged graph, and no I/O nodes.
- Record actual execution ID/results after the run.
- A pass validates only the contract emulator, not bale_crm 2 or the current sheet schema.

## Scope
T-394 Product Indexer candidate work is deferred while Phase 1 response/persistence and multi-business behavior advance. INDEX-001 remains HIGH/open; no live Product Indexer endpoint or Qdrant PUT is allowed.


## Harness preflight (2026-10-21)
- Workflow ID Mg3tTvUxhwo05eWQ, version 98d47ce3-c2a5-4ade-bdf2-61fcbfc6639c.
- Nodes: Run Multi-business Routing Contract Matrix → Evaluate Synthetic Business Routing Cases → Verify Multi-business Routing Assertions.
- No HTTP, Sheets, DataTable, Qdrant, CRM, Execute Workflow, credential or sender nodes.
- prepare_test_pin_data indicates only the Manual Trigger needs pin data.
- This was the preflight state before Execution 3020; the actual result follows below.


## Actual result — Execution 3020 (2026-10-21)

- Status success; last node Verify Multi-business Routing Assertions.
- 10/10 cases passed; 30/30 assertions passed; zero failed assertions.
- The result is limited to the in-memory contract model. It does not prove the live main workflow is generic or that Google Sheets tabs exist.
- Post-run metadata: active=false, activeVersionId=null, unchanged version 98d47ce3-c2a5-4ade-bdf2-61fcbfc6639c, three nodes, no external I/O.
- Evidence: backups/multi_business_routing_t395_execution3020_2026-10-21.json.
