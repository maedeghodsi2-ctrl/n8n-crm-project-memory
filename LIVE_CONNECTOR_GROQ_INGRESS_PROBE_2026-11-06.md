# Live connector, Groq and inbound-workflow probe — 2026-11-06

## Scope

Read-only discovery plus two manual synthetic executions. No workflow configuration was changed. The main workflow remains inactive and unpublished. No real inbound event, message send, Sheets/CRM write or Qdrant upsert was performed.

## Exact executions

### Execution 4397 — synthetic caller

- Workflow: `TEMP - bale_crm 2 Full Path Synthetic Caller (No Send)` (`lCfTwAxzAyiEV6eX`).
- Manual-only, inactive; three nodes.
- Sends one synthetic Peugeot 206 / 5W30 + service + purchase-history request to the actual `bale_crm 2` Execute Workflow Trigger.
- Caller execution started successfully and created integrated child execution 4398.

### Execution 4398 — actual main workflow

- Workflow: `bale_crm 2` (`5JoiNHqrA5YFLnYS`), 70 nodes; inactive, `activeVersionId=null`.
- Passed: `When Executed by Another Workflow`, `Identify Business`, `Prepare Customer Input`.
- Failed at `Load Customer State` after 32.585 seconds.
- Operation: Google Sheets `read`, spreadsheet `Bale_CRM_Test`, tab `Customer_State`, filtered by synthetic `User_ID`.
- Bound credential label: `Google Sheets account`.
- Exact error: `The credential "Google Sheets account" needs to be reconnected.`
- Error description says access could not be refreshed because the connected account revoked access, the refresh token expired, or account password/permissions changed. The node failure is `credential-invalid`, not a DNS timeout or Groq error.
- Groq nodes and Product/Service/CRM lookup children were not reached.
- The credential inventory also contains `Google Sheets account 2`; it was not substituted because equivalence/permissions were not verified.

## Execution 4399 — independent six-credential Groq smoke test

- Workflow: `TEMP - Groq Credential Smoke Test (inactive)` (`lTrzpy8mTuNLvcxP`), manual-only, 14 nodes.
- Prompt is synthetic: `Reply exactly OK and nothing else.`
- Intended branches: Customer State, CRM Questions, Product Evidence, Service Evidence, Response Strategy and Response Writer.
- Only the first branch ran before the workflow stopped:
  - Credential label: `Customer State`
  - Model: `openai/gpt-oss-20b`
  - Model node time: 2.642 seconds
  - Chain node time: 7.995 seconds
  - Exact error: `Forbidden - perhaps check your credentials?`
  - Description: `Access denied. Please check your network settings.`
- The other five branches have zero runs in execution 4399. They are **untested**, not passed or failed.
- The test harness currently fails fast on the first failed branch. Run each remaining credential independently, or make a narrow temporary harness change to continue after branch errors, only after the owner changes the VPN and the preference check is done.
- Groq model-catalog discovery returned model metadata with `verified=false`; it is not counted as credential/inference verification.

## Inbound workflow discovery

- Full workflow inventory returned 116 workflows; exactly two were active at the time of inspection:
  - `aliagha` (`M9OTPQfN80rooJ3j`): contains Bale webhook and image/AI processing, but no Execute Workflow node referencing `bale_crm 2`. It is not the CRM response caller.
  - `Product Indexer` (`HWl3w4iMas70Owsq`): active Product/Service indexing and search webhook workflow, with no Execute Workflow node referencing `bale_crm 2`.
- No active Production caller for `bale_crm 2` was identified in this inventory. The intended Bale CRM inbound adapter/provider payload remains unverified. Do not use `aliagha` as the CRM gateway.
- `bale_crm 2` remains a subworkflow beginning at `When Executed by Another Workflow`; the synthetic caller is a safe manual-only test harness, not the production gateway.

## Gate interpretation

- T-478: PARTIAL/BLOCKED — Docker is confirmed, but sanitized Compose/runtime facts remain missing; no active production caller was identified.
- T-479: PARTIAL — generic identity contract/simulation exists, but the real Bale provider payload and conversation/order keys are not mapped.
- T-489: PARTIAL PASS remains based on the separate read harness; this full-path run did not get beyond Customer_State, so it adds no lookup-success count.
- T-490: BLOCKED_AUTH for this main-path run — the bound Google Sheets OAuth credential needs reconnect. This is distinct from the earlier DNS/latency evidence and does not prove quota exhaustion.
- T-493: PARTIAL / NETWORK-ACCESS FAILURE OBSERVED — one dedicated Groq key/model returned 403 with the network-settings message; five other dedicated keys did not execute. Existing prior successful inference evidence for other credentials is not invalidated by this separate key result.
- T-499 remains the final test and release gate.

## Next actions

1. Owner changes VPN/network route; then rerun the Customer State Groq probe and individually test the five remaining role credentials. Report the exact failing role/model/credential label and error.
2. Owner reconnects the existing `Google Sheets account` OAuth credential in n8n. Do not silently substitute `Google Sheets account 2`.
3. Repeat synthetic caller 4397 only after Sheets auth is restored; inspect the full node path and verify which Groq roles actually execute.
4. Identify/design the intended inactive Bale CRM inbound adapter and map provider account, conversation/chat/thread ID, event/message ID and provider-native order key before building T-480/T-481.
5. Continue the existing test register; finish remains T-499.



---

## Retest after Google Sheets reconnect — 2026-11-06 (executions 4402–4404)

### Execution 4402 — dedicated Groq smoke retest
- Manual run of `TEMP - Groq Credential Smoke Test (inactive)`.
- First branch: credential label `Customer State`, model `openai/gpt-oss-20b`.
- Still failed: HTTP 403 / `Forbidden - perhaps check your credentials?`; description: `Access denied. Please check your network settings.`
- Model node time: 4.999s; chain node time: 5.653s.
- The harness is fail-fast; CRM Questions, Product Evidence, Service Evidence, Response Strategy and Response Writer branches did not run. They remain untested in this run.

### Execution 4403 — synthetic caller; Execution 4404 — actual main workflow
- Manual-only synthetic caller 4403 invoked inactive `bale_crm 2` as integrated child 4404.
- `Load Customer State`: SUCCESS, 3.919s. This confirms the previously expired/invalid `Google Sheets account` OAuth access was restored for the `Customer_State` read.
- `Load Business Profile`: SUCCESS, 3.198s. The `Business_Config_Master` read also succeeded.
- Main path then reached `Groq Chat Model`, credential label `Groq account`, model `openai/gpt-oss-120b`.
- Groq Model node returned two failed attempts: 0.746s and 6.095s. Both returned HTTP 403 / `Forbidden - perhaps check your credentials?`, description `Access denied. Please check your network settings.`
- `Request Validator` failed after 12.261s with the same Forbidden/network-settings error. Main execution 4404 and synthetic caller 4403 ended in error.
- The run did not progress to the rest of response agents or the Product/Service/CRM retrieval branches.

### Interpretation
- Google Sheets reconnect is VERIFIED WORKING for both `Customer_State` and `Business_Config_Master` in execution 4404.
- Groq access remains failing. The same 403/network-settings response occurred on two different credential records: the dedicated `Customer State` GPT-OSS-20B credential in 4402 and main `Groq account` GPT-OSS-120B credential in 4404. This strengthens the egress/network-path hypothesis, but does not prove VPN is the sole cause; credential-specific revocation/authorization remains a secondary possibility.
- Do not mark all Groq keys failed: the five other dedicated smoke branches and fourteen numbered keys were not executed.
- Do not rotate credentials or edit main routing yet. First change VPN/network route and retest one known failing credential; if the 403 persists on a different route, then inspect credential authorization/key status.
- Main `bale_crm 2` remains inactive/unpublished, 70 nodes; no workflow configuration, message send, Sheets/CRM write or Qdrant upsert occurred.
- Test finish line remains T-499; these are recorded executions, not new test numbers.



---

## VPN reroute recovery, Groq role verification and full-path synthetic run — 2026-11-07

### Execution 4407 — dedicated Customer State key
- Manual run of `TEMP - Groq Credential Smoke Test (inactive)`.
- Dedicated credential label `Customer State`, model `openai/gpt-oss-20b`.
- Network-style 403 changed to a different response: `Bad request - please check your parameters`; provider description: `Organization has been restricted. Please reach out to support if you believe this was in error.`
- This establishes that this specific separate credential/org is restricted according to the provider response. It is not the `Groq account` credential used for the main Customer State role.
- Harness stops after the first failed branch, so its other five dedicated credentials remain UNTESTED.

### Execution 4409 — actual main workflow with child workflows inactive
- Synthetic caller 4408 invoked main child execution 4409.
- Customer_State and Business_Config_Master reads succeeded.
- Main model credentials returned successful GPT-OSS-120B inference for:
  - `Groq account` (validator and planner model nodes);
  - `task generator`;
  - `Groq CRM Dependency Check`;
  - `qrok product api`.
- Execution then stopped at `Call 'Product Lookup'` because the Product Lookup subworkflow was inactive and n8n returned `Workflow is not active and cannot be executed.`
- This was a subworkflow lifecycle problem, not a Groq failure.

### Execution 4410 — complete six-role answer-core check
- Manual run of inactive `TEMP T-086 Answer System Integration (synthetic)`.
- Entire isolated answer core completed successfully: 21/21 nodes passed, including six GPT-OSS-120B role nodes, Strategy, Writer and Response Guard.
- The six actual main credential labels used in the candidate were:
  - Customer State → `Groq account`;
  - CRM Questions → `task generator`;
  - Product Evidence → `qrok product api`;
  - Service Evidence → `qrok service api`;
  - Response Strategy → `Groq CRM Dependency Check`;
  - Response Writer → `Groq Resolution Agent`.
- This is the strongest current Groq role verification and supersedes the implication that Groq as a whole was still unavailable. The separate dedicated `Customer State` credential (execution 4407) is restricted, but it is not required by the current main model map.

### Execution 4412 — complete actual main workflow with synthetic input
- Manual-only caller execution 4411 invoked the actual inactive main workflow as integrated child 4412.
- For this test only, three read-only child workflows were temporarily published so Execute Workflow nodes could call them:
  - Product Lookup (`Sos2bwKzNFh1Bnoq`);
  - Service Lookup (`gONgzHHGqdCHDDge`);
  - CRM Lookup (`gYngKOS3UiiGj9l2`).
- All three publish calls succeeded. After execution 4412 reported `success`, unpublish calls for all three workflows also returned `success`.
- A final read-back of active flags was attempted but MCP again returned `UNAVAILABLE`; the unpublish tool calls succeeded, but final active-state read-back remains pending. Main was never published or activated.
- Main path read Customer_State successfully (3.921s) and Business_Config_Master successfully (3.211s in this run's preceding comparison; exact 4412 node detail was not fully retrievable because the execution response was truncated, but the completed workflow result confirms both profile/context construction paths reached the answer stage).
- Product lookup returned four source records: exact 5W30 products 1001 and 1006, plus 5W40 and 10W40 distractors 1005 and 1004. Product Evidence included 1001/1006 only, but flagged incomplete coverage (2/4 included) and conflicting price/inventory values.
- Service lookup returned Service_ID 2001 (5W30, 30 minutes, available) and 2002 (10W40). Service Evidence selected the matching 5W30 record for the answer.
- Synthetic CRM history returned no record for the artificial User_ID; the Response Strategy correctly left recent_purchase unresolved.
- Response Writer created a partial answer (not a false complete answer); Response Guard passed with checks for nonempty answer, configured price currency, retrieval status and evidence IDs.
- The full main synthetic execution completed with status `success`. No real message send or Sheets/CRM write or Qdrant upsert occurred.

### Gate updates
- T-493: PASS for the six actual main role credentials in the isolated answer core (21/21); main live path also confirmed multiple main GPT-OSS-120B calls. The separate dedicated `Customer State` credential is restricted and should not be used as a substitute for main `Groq account`.
- T-490: Sheets connectivity/auth recovery confirmed; two key profile reads succeed, though latency can vary materially (3.2–3.9s in prior full-path test, 17.8s/8.8s in run 4406). Continue latency/quota telemetry later.
- T-492: still FAIL at retrieval precision. The search returns 5W40/10W40 distractors for exact 5W30; answer-stage filtering suppresses them, but retrieval must be fixed before acceptance.
- T-478/T-479: provider-specific live Bale CRM inbound gateway remains undiscovered; no active Production caller for `bale_crm 2` was found.
- Main `bale_crm 2` remains inactive/unpublished, 70 nodes, version `1d12204a-7cb0-4a86-8ef3-930f0eda24bc`.
- MCP final child-active-state read-back was unavailable after the successful unpublish calls; verify it at the next connector recovery before any further full-path test.
- Test end remains T-499. No new test number added.



---

## Verified full Main execution and cleanup read-back — 2026-11-07

### Execution 4411 / 4412
- Synthetic caller 4411: SUCCESS, manual-only; no sender node and no persistent write.
- Actual `bale_crm 2` child 4412: SUCCESS, integrated run, 03:12:55.512Z–03:14:03.291Z.
- Main and caller did not remain active: Main is still inactive/unpublished. Final status read-back confirms:
  - Product Lookup (`Sos2bwKzNFh1Bnoq`): `active=false`, `activeVersionId=null`.
  - Service Lookup (`gONgzHHGqdCHDDge`): `active=false`, `activeVersionId=null`.
  - CRM Lookup (`gYngKOS3UiiGj9l2`): `active=false`, `activeVersionId=null`.
  - Main `bale_crm 2` (`5JoiNHqrA5YFLnYS`): `active=false`, `activeVersionId=null`, 70 nodes, version `1d12204a-7cb0-4a86-8ef3-930f0eda24bc`.
- All three child workflows were temporarily published only for 4412, and the three unpublish calls succeeded. Independent read-back now confirms all three are inactive again.

### Exact 4412 read-only retrieval and answer evidence
- `Load Customer State`: SUCCESS, 3.921s; synthetic ID returned no row (expected).
- `Load Business Profile`: SUCCESS, 3.211s.
- Product Lookup: SUCCESS, 14.264s; returned 4 rows: 1001 (5W30), 1006 (5W30), 1005 (5W40), 1004 (10W40).
- Service Lookup: SUCCESS, 2.095s; returned 2001 (5W30, 30 minutes, available) and 2002 (10W40).
- CRM Lookup: SUCCESS, 2.155s; no customer record for the synthetic ID.
- All 7 Groq model nodes reached in this particular main execution succeeded:
  - Groq Chat Model 1.804s
  - Groq Chat Model1 3.047s
  - Groq Chat Model2 3.607s
  - Groq Chat Model3 1.500s
  - Groq Chat product 1.414s
  - Groq Chat crm 1.445s
  - Groq Chat service 9.773s
- Response Writer Agent: SUCCESS, 3.118s.
- Response Guard: SUCCESS, 1.080s. It confirmed nonempty answer, currency applied to source prices, retrieval status checked, and evidence IDs checked.
- Final answer status was honestly `partial`: the customer purchase-history request stayed unresolved because the synthetic customer had no CRM row.
- Product Evidence included only exact 5W30 product IDs 1001 and 1006, and Service Evidence selected exact 5W30 service ID 2001. The Writer did not present the 5W40/10W40 distractors as exact 5W30 items.

### Remaining quality defect (do not mark resolved)
- T-492 remains FAIL at the retrieval precision layer. Product Lookup still returns 5W40 and 10W40 distractors in a 5W30 query. Evidence filtering prevented them appearing in the customer answer, but source retrieval is still imprecise.
- Product evidence also recorded incomplete candidate coverage (2 included of 4 matching/search rows) and conflicting price/inventory across the two exact-grade candidates; the final answer disclosed two distinct options and their source values, without inventing a preferred winner.
- Service source also returned an unrelated 10W40 service row, but Service Evidence selected the 5W30 row only.
- Therefore full-path execution PASS does **not** mean product search precision or overall Phase 1 release is complete.

### Gate interpretation
- T-489: strengthened to PASS for one synthetic full Main read path (Product, Service, CRM all reached successfully); prior scale/concurrency status remains partial.
- T-490: Google Sheets auth/read path recovered and passed for Customer_State, Business_Config_Master and CRM_Final synthetic lookup; latency and concurrent quota/soak tests remain open.
- T-493: six role credentials used by the actual answer-core map passed in T-086 execution 4410 (21/21 nodes), and seven Groq nodes reached in actual Main execution 4412 also passed.
- Separate credential `Customer State` in the fail-fast smoke harness remains provider-restricted; it is not the `Groq account` credential used for the Main Customer State role.
- T-478/T-479 remain open for the intended real Bale CRM inbound adapter and Docker runtime/Compose evidence.
- Final finish line remains T-499. No new test number was created.
- No message was sent; no Sheets/CRM write or Qdrant upsert occurred.

