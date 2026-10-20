# Customer context test fixtures and caller-isolation review

Updated: 2026-10-20  
Status: synthetic fixtures plus T-388 structural, T-389 context probe and T-390 recent-reference LLM evidence; no production workflow mutation.

## Target memory behavior clarified by project owner

- Do not replay the full transcript for a 100-turn customer.
- `Memory_Summary`: durable, sourced customer facts/preferences and summarized purchase/service history.
- `Conversation_Summary`: rolling status of the current thread, current question, decision state and open constraints.
- `Recent_Turns`: the recent-conversation continuity layer, distinct from durable memory and conversation summary. Each stored turn is one customer message paired with its assistant response; baseline is 5 completed exchanges, with 10 only as a comparison/fallback where tests show benefit.
- Always pass the new inbound message separately so it cannot be lost to truncation. Use the recent window for references like «اون یکی»; if evidence is outside the window or the referent remains unclear, ask for clarification.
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

## Caller status — owner verification supersedes the earlier locator hypothesis

The project owner manually tested `Call 'Product Lookup'` and `Call 'Product Lookup'1`, confirmed that both work, and replaced the existing code with the same code without reproducing a failure. Therefore, the earlier observation that the stored `workflowId.value` looked like `=Sos2bwKzNFh1Bnoq` is **not a confirmed defect**. Do not ask the owner to reselect or edit these nodes as a fix unless a future reproducible execution failure supplies new evidence.

R-276 remains PARTIAL for a different reason: this test interface does not safely pin/mock the returned values of the four parent Execute Workflow caller nodes. The actual Product Lookup and Service Lookup child workflows contain HTTP POST search gateways. Running the main parent to test an error/empty/success control could invoke those routes.

Safe way to complete R-276: create isolated Product Lookup / Service Lookup stub workflows (Execute Workflow Trigger → deterministic Code response, no HTTP nodes) and test them from a separate copied parent. Test success, valid-empty, child error and transport-like failure there. No real caller execution is needed to assert the behavior of the parent aggregator.

## T-390 — recent-reference stability test (2026-10-20)

- Inactive synthetic workflow: `CRM — Recent Reference Stability 5 vs 10 (Synthetic)`, ID `MKfXWXvbp8WydcLL`; final accepted Execution 3016. Evidence: `backups/bale_crm_2_t390_recent_reference_stability_5v10_2026-10-20.json`.
- Test context: the customer asks whether the business performs vehicle technical inspection and paint inspection, then several later turns ask only about technical inspection. Current inbound is `اون یکی چقدر طول می‌کشه؟`.
- Current prompt projection (only T005/T006) does not see the comparison and returns CLARIFY. The 5-exchange window (T002–T006) contains the comparison and correctly resolves to `کارشناسی رنگ`, evidence T002. This is direct evidence that recent context can help with short-term conversational continuity.
- Negative control: when the comparison is T001 and therefore outside the 5-exchange window, the model asks for clarification. In the 10-exchange case T001 is visible, but the model still asks for clarification after six intervening exchanges. Thus 10 does not guarantee recovery of older referents; that cautious result is preferable to guessing.
- Actual token usage for one resolver call: current 2 turns 603 total tokens; 5-turn resolved case 894; 5-turn out-of-window case 640; 10-turn older-reference case 869. These counts are for this resolver only, not the entire answer pipeline.
- Decision: **keep the recent-conversation layer**; do not conflate it with `Memory_Summary` or `Conversation_Summary`. Baseline remains 5 paired exchanges. Do not broadcast a 10-exchange prompt to all agents; test the actual reference-resolution projection, clarify when uncertain, and compare 10 only where a dedicated case shows value.

## T-389 — actual LLM context probe and token usage (2026-10-20)

- Separate inactive workflow: `CRM — Customer Context LLM Comparison (Synthetic)`, ID `vzcLr8GaMShgjSdU`, 4 nodes / 3 connection sources; currently inactive/unpublished. It used only synthetic customer 910001, not the live CRM or parent workflow.
- Copied the actual current `Customer State & Style Analyst` system message and prompt projection. Actual model: Groq `openai/gpt-oss-120b`; output cap 768 to match the main role's settings.
- `CURRENT_5_FRESH` is a scoped positive: prompt usage 1,161 tokens, completion 743 tokens, valid JSON; `known_relevant_facts` surfaced the pending choice between Castrol 10W40 and Total 10W40 from the accurate summary/state.
- With deliberately stale summaries, the actual main prompt projection produced 975 prompt tokens for both 5- and 10-turn builder settings. Both outputs classified the intent generically and omitted both product names because only the last two turns are passed to this role.
- Candidate full-window projection: 5 turns used 1,083 prompt tokens, 10 turns 1,262 (+179). However, the analyst still did not explicitly surface both product names in its five relevant facts even when the 10-turn prompt included T005. So it is unsafe to claim that widening history alone resolves the follow-up.
- Scope/status: `PARTIAL_DESIGN_FINDING`, not integrated answer-quality PASS. This role is an internal state analyst rather than the final answer writer, so omission from its top-five facts is a failure to surface the referent in this role's output, not proof every downstream component would fail.
- Execution 3010 (512 output tokens) is excluded because every generated answer was truncated. Execution 3011 completed four cases; its last case was hit by Groq's 8000 TPM limit. The fifth case was completed separately in execution 3012. Complete data: `backups/bale_crm_2_t389_actual_llm_context_window_probe_2026-10-20.json`.
- Decision: keep 5 turns as the baseline when the rolling `Conversation_Summary` and `Current_State` are current. Do not add a third summary or raise all raw windows yet; next test the reliability of rolling-summary/state updates after successful response delivery.

## T-388 — customer context window 5 vs 10 (PASS_SCOPED; no model execution)

- Isolated inactive workflow: `CRM — Customer Context Window 5 vs 10 (No I/O)`, ID `CAfDOOECfyg9IkTc`, currently 8 nodes / 6 connection sources.
- It runs the exact current `Build Customer Context` code copied from main draft version `c1c3005f-04cf-4aa6-9300-ceb612318b74` against synthetic windows. Authoritative final executions: 3008 (5 turns), 3009 (10 turns); both success. Evidence: `backups/bale_crm_2_t388_customer_context_window_5v10_2026-10-20.json`.
- Five-turn window: T007–T011; context JSON 3,353 characters; recent-turn JSON 854 characters. Ten-turn window: T002–T011; context JSON 4,168 characters; recent-turn JSON 1,667 characters. The inbound T012 remains separate. The 10-turn state adds 815 characters to the complete context in this fixture; these are **character counts, not token counts**.
- Current prompt source clips the Planner Agent to 3 recent turns and the Customer State & Style Analyst to 2; CRM Question Prioritizer also uses 3. Thus the actual effective turn IDs were T009–T011 for Planner and T010–T011 for Customer State Analyst in both configured windows. The projected context character counts were identical between 5 and 10 for those roles.
- Positive control: when `Conversation_Summary` contains the comparison entities Castrol and Total, both are available to the tested prompt projections with either window.
- Negative control: when both summaries and `Current_State` no longer contain the compared entities, neither current prompt projection has both entity names, even in the 10-turn configuration, because T005 is dropped by `slice(-3)` / `slice(-2)`.
- Candidate fallback simulation: if the configured full window were forwarded, 5 turns still cannot recover Total (T005 is outside the window), while 10 turns does recover both names from T005. This is a projection simulation, not an LLM response test.
- **Limitations:** no answer was generated by the LLM, no provider token usage was measured, and rolling summary persistence after a successful send is still not implemented/proven. The current Groq answer-agent nodes have a pending-credential note; do not report T-388 as a quality/token end-to-end PASS.
- Conclusion: 5 is a reasonable starting window only when the rolling `Conversation_Summary` is kept current. Ten raw turns costs more context and still does not protect against stale summaries under the current 2/3-turn prompt caps. The next design question is reliable `Conversation_Summary` update versus changing prompt projection limits; no main workflow change was made.

## Test inventory

The answer-system planning count is now 46 initial scenario slots: A=5, B=10, C=12, D=8, E=5, F=6. This is not a promise of 46 executions. T-387 supplied five synthetic adapter-contract results; all customer-memory cases and caller-isolation cases below remain planned until evidence exists.

### Group C — 12 customer memory/context scenarios

C1 order/role fidelity for last 5 prior turns; C2 10-turn boundary; C3 clear follow-up reference; C4 ambiguous reference clarification; C5 durable explicit preference update with source/time/version/idempotency; C6 inferred preference kept distinct; C7 stale/conflicting preference; C8 customer/tenant isolation; C9 missing vs empty vs error; C10 current intent override and opt-out; C11 rolling `Conversation_Summary`; C12 delivery-ack-gated persistence.

### Group D — 8 context/token scenarios

Provider-specific tokenizer; configured input/output budget; controlled 5 vs 10-turn comparison; relevance compaction; retain provenance-backed durable preferences after truncation; reserve output tokens; provider quota/rate errors; paired baseline/optimized comparison for answer correctness, evidence, tokens, latency and cost.

## Safety limits

No new executions were launched for this audit. No main workflow, Product Indexer, caller, sender, CRM/Sheets/Qdrant business-data writes or real messages were run. Do not run Product Indexer `mode=index`. R-276 remains PARTIAL until safe caller isolation passes. R-278 remains BLOCKED until a real approved non-Product/Service source and schema exist.
