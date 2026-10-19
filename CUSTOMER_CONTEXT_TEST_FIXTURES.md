# Customer context test fixtures and caller-isolation review

Updated: 2026-10-19  
Status: design + synthetic fixtures only; no new n8n execution and no production workflow mutation.

## Target memory behavior clarified by project owner

- Do not replay the full transcript for a 100-turn customer.
- `Memory_Summary`: durable, sourced customer facts/preferences and summarized purchase/service history.
- `Conversation_Summary`: rolling status of the current thread, current question, decision state and open constraints.
- `Recent_Turns`: only the last few previous completed turns (each turn includes the inbound customer message and paired assistant response). Test a baseline of 5 and compare 10.
- Always pass the new inbound message separately so it cannot be lost to truncation.
- Update/commit summaries only after successful response-delivery acknowledgement; no real sender is used in these tests.

## Synthetic fixture files

- Excel test workbook: `CRM_Customer_Context_Test_Fixture.xlsx` (produced in the working chat; use the checked-in JSON below for cross-session continuity).
- Canonical JSON fixture: `fixtures/customer_context_two_layer_testdata_2026-10-19.json`.
- Three synthetic customers: 910001 for follow-up and history, 910002 for strict context isolation, 910003 for opt-out.
- Customer 910001 has T001–T012. T012 is the current unanswered inbound, while T007–T011 form the 5-prior-turn window and T002–T011 form the 10-prior-turn window.
- The fixture intentionally includes an ambiguous budget unit and explicit “no service request” constraint so summaries cannot turn ambiguity into fact or revive an old service intent.

## Read-only audit of the current answer workflow

Main workflow: `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`, draft version `f09ebfdb-9ca8-48b1-9ba0-89f4ad86c11a`; inactive and unpublished.

- `Load Customer State` reads the `Customer_State` tab with lookup column `User_ID` and `returnFirstMatch=true`.
- `Build Customer Context` expects JSON-shaped fields named `Profile`, `Facts`, `Preferences`, `Needs`, `Pain_Points`, `Complaints`, `Current_State`, `Purchase_History`, `Service_History`, `Active_Cases`, `Recent_Turns`, `Conversation_Summary`, `Memory_Summary`, `Customer_Insights`, `Open_Questions`, `Priority_Signals`, `Buying_Signals`, `Risk_Flags`, and `Automation_State`.
- The project-owner's first table is mostly flattened, and turn-specific fields coexist with customer-wide fields. Flat fields such as `Age`, `Gender`, `City`, `Purchase_Count`, `Last_Purchase`, `Service_Count`, `Last_Service`, `Likes`, `Dislikes` and `Opt_Out` are not automatically mapped into the nested objects. The code parses `Complaints` as an object, while the example schema shows an array. `Recent_Turns` is expected as JSON with an `items` array.
- The current builder uses `Recent_Turns.max_turns` when present, otherwise falls back to 20 turns. The Planner Agent's context projection takes only the latest 3; Customer State & Style Analyst takes the latest 2. These are different per-agent projections, not proof that the desired 5/10-turn policy is end-to-end. Test a controlled 5 vs 10 prior-turn window and measure tokens/correctness. A multi-row-per-user conversation log must not be the same query target as a one-row-per-user state snapshot when lookup returns the first match. Recommended shape: a one-row-per-customer `Customer_State` table plus a separate one-row-per-turn `Conversation_Log`, with an explicit mapping contract.
- Read-back found no write-back node downstream of `Response Guard` in this draft; updating summaries after each sent response is not yet implemented/proven in the main workflow.
- This is a mapping gap, not a reason to add every possible column to the sheet without a contract. Keep the current workflow inactive/unpublished until mapping and isolated tests pass.

## Caller issue — exact location and safe manual correction

Main workflow `bale_crm 2` has two product callers:
- `Call 'Product Lookup'`
- `Call 'Product Lookup'1`

Both target workflow ID `Sos2bwKzNFh1Bnoq` (Product Lookup), but current parameters read `workflowId.mode = id` and `workflowId.value = "=Sos2bwKzNFh1Bnoq"`. The leading `=` is an anomalous resource-locator value that should be reselected and verified in the UI; this inspection alone does not prove it caused a runtime failure.

The service callers are `Call 'Service Lookup'` and `Call 'Service Lookup'1`, both targeting `gONgzHHGqdCHDDge`.

Why R-276 remains PARTIAL: Product Lookup includes `HTTP Product Search Gateway` with a POST to the product-search webhook, and Service Lookup includes `HTTP Service Search Gateway` with a POST to the service-search webhook. Running the main parent/caller to test success, valid-empty, child error or transport failure could invoke those live HTTP routes. Current test tooling does not safely replace/pin the child workflow's returned values through those Execute Workflow calls.

Manual correction for the owner:
1. Open the **inactive draft** `bale_crm 2`.
2. In each of `Call 'Product Lookup'` and `Call 'Product Lookup'1`, use the workflow selector to reselect **Product Lookup** (prefer “From list” if available). Ensure the saved locator resolves to workflow ID `Sos2bwKzNFh1Bnoq` without a literal leading `=`, and the UI displays the correct workflow name.
3. Save the draft and re-open both node parameters to verify the stored target. Do not execute the main parent as a verification step.
4. For R-276 tests, create isolated Product Lookup / Service Lookup test stubs (Execute Workflow Trigger → deterministic Code return; no HTTP nodes) and repoint only a separate test-parent copy to those stubs. Test success, valid-empty, error, and transport-like failure there. Never temporarily repoint or run the real parent for a test.
5. Preserve the main workflow as inactive/unpublished. The helper test stubs must also remain inactive/unpublished unless a separately reviewed isolated trigger is required.

## Test inventory

The answer-system planning count is now 46 initial scenario slots: A=5, B=10, C=12, D=8, E=5, F=6. This is not a promise of 46 executions. T-387 supplied five synthetic adapter-contract results; all customer-memory cases and caller-isolation cases below remain planned until evidence exists.

### Group C — 12 customer memory/context scenarios

C1 order/role fidelity for last 5 prior turns; C2 10-turn boundary; C3 clear follow-up reference; C4 ambiguous reference clarification; C5 durable explicit preference update with source/time/version/idempotency; C6 inferred preference kept distinct; C7 stale/conflicting preference; C8 customer/tenant isolation; C9 missing vs empty vs error; C10 current intent override and opt-out; C11 rolling `Conversation_Summary`; C12 delivery-ack-gated persistence.

### Group D — 8 context/token scenarios

Provider-specific tokenizer; configured input/output budget; controlled 5 vs 10-turn comparison; relevance compaction; retain provenance-backed durable preferences after truncation; reserve output tokens; provider quota/rate errors; paired baseline/optimized comparison for answer correctness, evidence, tokens, latency and cost.

## Safety limits

No new executions were launched for this audit. No main workflow, Product Indexer, caller, sender, CRM/Sheets/Qdrant business-data writes or real messages were run. Do not run Product Indexer `mode=index`. R-276 remains PARTIAL until safe caller isolation passes. R-278 remains BLOCKED until a real approved non-Product/Service source and schema exist.
