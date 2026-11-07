# Groq credential pool inventory — 2026-11-06

## Inventory snapshot

A read-only `list_credentials(type="groqApi")` returned **28 Groq API credential entries** visible in the current n8n personal project. This is an inventory snapshot only; visibility does not establish that a key is valid, has quota, is allowed from the current network route, or can invoke every listed model.

### Numbered account pool (14)

- `grok n1`
- `grok n2`
- `grok n3`
- `grok n4`
- `grok n5`
- `grok n6`
- `grok n7`
- `grok n8`
- `grok n9`
- `grok n10`
- `grok n11`
- `grok n12`
- `grok n13`
- `grok n14`

None of these 14 numbered credential labels is referenced by the current 70-node `bale_crm 2` graph. Each remains UNTESTED in a real inference call in this probe sequence.

### Role/function credentials (14)

- `Groq account`
- `task generator`
- `qrok product api`
- `qrok crm api`
- `qrok service api`
- `Groq CRM Dependency Check`
- `filter builder`
- `Groq Resolution Agent`
- `Customer State`
- `Groq - CRM Questions`
- `Groq - Product Evidence`
- `Groq - Service Evidence`
- `Groq - Response Strategy`
- `Groq - Response Writer`

The first eight are the eight distinct credentials currently referenced by the 15 Groq model nodes in `bale_crm 2`. The latter six are dedicated role credentials referenced by the independent inactive smoke-test workflow.

## Current model assignment evidence

### Main workflow

All 15 model nodes in `bale_crm 2` are configured for `openai/gpt-oss-120b`. The eight credential labels actually used by the main graph are the first eight in the functional list above. Earlier synthetic response tests provide successful inference evidence for the mapped main credential set; this session did not repeat each of those eight individually.

### Dedicated six-role smoke workflow

- Customer State → `openai/gpt-oss-20b`
- CRM Questions → `openai/gpt-oss-120b`
- Product Evidence → `openai/gpt-oss-120b`
- Service Evidence → `openai/gpt-oss-20b`
- Response Strategy → `openai/gpt-oss-120b`
- Response Writer → `openai/gpt-oss-120b`

Execution 4399 ran only the first role:
- Customer State / `openai/gpt-oss-20b` returned 403 Forbidden, with `Access denied. Please check your network settings.`
- Remaining five role branches did not execute because the workflow failed fast. Their status is UNTESTED.

The model-catalog tool returned `verified=false`; its list of model IDs is not evidence that the credential passed an inference call.

## Capacity-planning implications

- Do not assume 28 healthy accounts from the credential count.
- Do not automatically allocate one key per workflow copy or one key per business.
- First isolate network/egress by retesting the failed Customer State credential after the owner's VPN/network change.
- Test the remaining dedicated role credentials individually (or in an error-tolerant isolated harness), then test the 14 numbered `grok n1`–`grok n14` keys one at a time with a small synthetic prompt.
- Only keys with successful real inference should enter the available pool. Then measure rate limits, RPM/TPM, latency, error rates and model compatibility before assigning role capacity.
- Keep the main workflow's 15 node assignments unchanged until the pool is measured and an explicit routing change is designed and regression-tested.

## No changes

No API secrets were read or stored in this inventory. No credential was edited, deleted, tested by rotation, or substituted. No n8n workflow was changed. Main `bale_crm 2` remains inactive.


## Retest after VPN route change — 2026-11-07

- Main credential `Groq account` / GPT-OSS-120B successfully returned inference in the actual main path (execution 4409) and was part of the successful full six-role answer-core run 4410.
- The six main answer roles using these main credential assignments all passed in execution 4410, 21/21 nodes overall: `Groq account`, `task generator`, `qrok product api`, `qrok service api`, `Groq CRM Dependency Check`, `Groq Resolution Agent`.
- Actual main workflow synthetic end-to-end execution 4412 finished `success` and reached Response Guard. It required temporary publish of three internal read-only subworkflows; unpublish calls for all three returned success afterward. Final active-flag read-back is pending n8n MCP recovery.
- Dedicated credential label `Customer State` is a different credential from the main Customer State role. In execution 4407 it received the provider response `Organization has been restricted. Please reach out to support if you believe this was in error.` Do not count it as a failed main credential, and do not use it as a substitute for `Groq account`.
- The five other dedicated smoke-test credentials (`Groq - CRM Questions`, `Groq - Product Evidence`, `Groq - Service Evidence`, `Groq - Response Strategy`, `Groq - Response Writer`) remain UNTESTED in that separate harness because it fails fast on the restricted Customer State key.
- The fourteen numbered credentials `grok n1`–`grok n14` remain UNTESTED by live inference.
- The other two legacy credentials in the main eight-key inventory (`qrok crm api` and `filter builder`) were not separately isolated in the T-086 six-role execution. Their exact node-level status in 4412 could not be retrieved because n8n MCP timed out; keep them as NOT_SEPARATELY_VERIFIED until the execution log can be read.
- Model catalog metadata with `verified=false` remains non-evidence of successful inference.


## Full actual Main path — execution 4412 (2026-11-07)

- The current main workflow's six logical answer roles passed 21/21 in synthetic T-086 execution 4410.
- In actual main execution 4412, all seven reached Groq Chat model nodes succeeded: base Groq Chat Model (1.804s), Model1 (3.047s), Model2 (3.607s), Model3 (1.500s), Groq Chat product (1.414s), Groq Chat crm (1.445s), Groq Chat service (9.773s). The Response Writer then passed at 3.118s and Guard at 1.080s.
- This is real n8n inference evidence after the VPN route change. It is not merely model-catalog discovery.
- The dedicated `Customer State` credential (GPT-OSS-20B) returned `Organization has been restricted` in execution 4407, but it is not the main Customer State role credential. Main's `Groq account` credential succeeded.
- The five other dedicated smoke credentials and fourteen numbered `grok n1`–`grok n14` credentials are still UNTESTED by the fail-fast separate harness.
- `qrok crm api` and `filter builder` are not independently certified from the isolated T-086 six-role pass; retain their exact execution-level status as NOT_SEPARATELY_VERIFIED until needed by the extended CRM path.
