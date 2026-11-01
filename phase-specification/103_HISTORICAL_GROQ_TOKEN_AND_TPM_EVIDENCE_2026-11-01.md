# Historical Groq token-usage and TPM evidence — T-389/T-390 (2026-11-01 review)

## Why this addendum exists

The previous acceptance summary understated existing historical provider evidence. The archived T-389/T-390 records contain successful real Groq calls, provider-reported prompt/completion token counts, a real 8,000-TPM limit event, and a separately successful continuation. They are useful evidence, but they are from isolated synthetic test harnesses dated 2026-10-20, not the current `bale_crm 2` prompts or a production caller.

## T-389 — historical actual Groq call measurements

Source record: `backups/bale_crm_2_t389_actual_llm_context_window_probe_2026-10-20.json`, blob SHA `57f942871dfad9dc2c2892f85b31c253693f319c`.

- Workflow `vzcLr8GaMShgjSdU`, isolated synthetic context comparison, 4 nodes, inactive/unpublished, model `openai/gpt-oss-120b`.
- Execution 3011 completed four Groq subcalls, then the fifth failed with HTTP **429**, `type=tokens`, `code=rate_limit_exceeded`. Archived provider error: `service_tier=on_demand`, `TPM limit 8000; used 6792, requested 2000`, `Please try again in 5.94s`. The Agent node surfaced `The service is receiving too many requests from you`. Execution 3011 ended in error after about 8.1 seconds.
- Execution 3012 ran the remaining `CANDIDATE_FULL_10_STALE` case separately and succeeded in about 2.5 seconds.
- Accepted actual provider token usage by call:

| Case | Prompt tokens | Completion tokens | Total |
|---|---:|---:|---:|
| CURRENT_5_FRESH | 1,161 | 743 | 1,904 |
| CURRENT_5_STALE | 975 | 733 | 1,708 |
| CURRENT_10_STALE | 975 | 684 | 1,659 |
| CANDIDATE_FULL_5_STALE | 1,083 | 669 | 1,752 |
| CANDIDATE_FULL_10_STALE | 1,262 | 742 | 2,004 |

These are provider-reported token counts for one Customer State Analyst call each. They are not measurements of the current six-agent Response Builder chain. The comparison showed that increasing the full recent-turn window from 5 to 10 added 179 prompt tokens in this fixture (1,083 → 1,262) without recovering the missing option names in the Analyst's top-five facts.

- Execution 3010 had a 512-token completion cap; all five subcalls ended with `finish_reason=length` and were correctly excluded from quality grading. This proves that a cap can truncate output; it does not establish the correct production output reserve.

## T-390 — historical actual recent-reference calls

Source record: `backups/bale_crm_2_t390_recent_reference_stability_5v10_2026-10-20.json`, blob SHA `b08104db9a7c89617953284bae2181b4d291de48`.

- Isolated synthetic workflow `MKfXWXvbp8WydcLL`, model `openai/gpt-oss-120b`, Execution 3016, inactive/unpublished.
- The accepted calls reported 603, 894, 640 and 869 total tokens, respectively. The five-turn window correctly resolved a reference when the comparison remained inside the window; when the comparison was outside the window, the model asked for clarification rather than guessing.
- Prior 128/256-token attempts were truncated and excluded. The accepted run used a 512-token output cap.

## Current main model-node configuration audit (2026-11-01)

The n8n node type schema for `@n8n/n8n-nodes-langchain.lmChatGroq` v1 declares `options.maxTokensToSample` with a default of **4,096**. Read-only inspection of the six model subnodes attached to the current main response agents found:

| Agent | Explicit maxTokensToSample |
|---|---:|
| Customer State | 768 |
| CRM Questions | not set; node schema default 4,096 |
| Product Evidence | not set; node schema default 4,096 |
| Service Evidence | not set; node schema default 4,096 |
| Response Strategy | not set; node schema default 4,096 |
| Response Writer | not set; node schema default 4,096 |

The six agent nodes have no explicit node-level `retryOnFail`, `maxTries`, `waitBetweenTries`, or `onError` settings configured in their current read-back. This is not proof that no platform-level retry exists, but the graph has no explicit bounded rate-limit retry/backoff policy to verify. Customer State and CRM Question Prioritizer always feed the analysis merge. Product and Service analysts are conditional on the requested domains (their IF branches have skip paths). Strategy and Writer then run after the merge. Thus an inbound turn invokes approximately 4–6 model agents depending on requested domains.

**Implication:** D2/D7 cannot be closed by historical token counts alone. Five output caps still rely on a 4,096 default, while only Customer State uses the historically evaluated 768 cap. Do not change caps blindly: T-389 showed a 512 completion cap truncates outputs, and no role-specific completion-length distribution exists for the other five current agents. The next authorized implementation decision must define per-role output caps and TPM/concurrency policy, then validate them on an approved isolated provider path. T-443's host block remains binding; do not bypass it.

---

## What this changes in the acceptance matrix

- **D1 provider token measurement → PARTIAL, not OPEN.** Historical provider-reported usage exists for real Groq calls. Current main-agent prompt serialization/usage is not measured.
- **D2 numeric context/output budget → PARTIAL.** Historical input/output sizes and truncation at 512 completion tokens are known. Current main has only Customer State explicitly capped at 768; other five model nodes use the node schema's 4,096 default. No owner-approved per-agent/whole-chain budget or output reserve exists.
- **D3/D4 semantic relevance and old-turn handling → PARTIAL.** T-389/T-390 provide actual behavior evidence for stale summaries, 5-vs-10 windows and safe clarification, but do not validate the current main six-agent prompt chain.
- **D5 provenance/use → PARTIAL.** T-389 shows selected confirmed facts/preferences can appear in an actual Analyst output; current main prompt behavior and persisted history are not proven.
- **D7 native Groq rate/quota behavior → PARTIAL, not OPEN.** A real TPM limit event is recorded and a remaining case succeeded in a separate execution. The current six model nodes have no explicit retry/backoff/error settings; graceful current-main failure handling is not proven.
- **D8 baseline/optimized comparison → PARTIAL.** Historical prompt-token comparisons exist, but this is not a same-input current-main before/after benchmark and has no cost/latency parity analysis.

## Current Groq documentation cross-check (accessed 2026-11-01)

- Groq's current Rate Limits documentation lists the Developer-plan base for `openai/gpt-oss-120b` as 30 RPM, 1K RPD, 8K TPM and 200K TPD. It states that limits apply at organization level and that exact current limits should be viewed in the account's Limits page; some organizations can also have separate ITPM/OTPM caps. It documents 429 and response headers including `retry-after`, `x-ratelimit-limit-tokens`, `x-ratelimit-remaining-tokens` and reset headers: https://console.groq.com/docs/rate-limits
- Groq's model page lists a 131,072-token context window and 65,536 maximum completion tokens for `openai/gpt-oss-120b`: https://console.groq.com/docs/models
- OpenAI's GPT-OSS model documentation identifies `o200k_harmony` as the GPT-OSS tokenizer: https://openai.com/index/introducing-gpt-oss/ and https://github.com/openai/harmony/blob/main/docs/format.md
- These are provider/model documentation, not confirmation of the user's current Groq organization tier or remaining quota. Historical T-389 error is direct evidence that the tested credential encountered an 8,000-TPM ceiling on 2026-10-20; the account's present exact limits still require account-side readout.

## Current bounded Agent retry configuration (2026-11-01)

After backing up the six original Agent settings at `backups/bale_crm_2_agent_retry_settings_pre_rate_limit_patch_2026-11-01.json` (GitHub commit `5bba19d660f59e484f1768fcc5f8917576bb4ece`), the main workflow was updated:

- New main version: `324105a6-55fb-40f4-a1ae-913474dedbbb`; inactive, unpublished, 70 nodes.
- All six response Agent nodes now have `retryOnFail=true`, `maxTries=3`, `waitBetweenTries=5000`, `onError=stopWorkflow`.
- This allows one initial attempt plus at most two retries, each after a fixed 5-second interval. If all three attempts fail, the node stops the workflow rather than passing an absent analysis downstream.
- Read-back verified all six settings. No agent execution, main workflow run, activation or publication was performed.

The historical 429 described a 5.94-second retry delay. The n8n setting's maximum single wait is 5 seconds, so the first retry may be early; if it fails again, the next retry is after another 5 seconds. This is bounded protection, not adaptive Retry-After handling. Because the first wait is 5 seconds—shorter than the observed 5.94-second delay—the first retry may fail again; the second wait brings the next attempt to 10 seconds after the original failure. A live provider run is still blocked by the T-443 host safety restriction, so do not label this retry mechanism operationally proven. D7 remains PARTIAL.

---

## T-471 — bounded retry timing characterization (2026-11-01)

- Before the probe, the isolated T-464 candidate fixture/verifier were read-back matched to the GitHub backup and the workflow was confirmed inactive/unpublished.
- `Verify F1 F4 Assertions` was temporarily configured to throw a deterministic error with `retryOnFail=true`, `maxTries=3`, `waitBetweenTries=5000`, `onError=stopWorkflow`.
- Execution 3565 ended with the intentional error after **10,053 ms**. This duration is consistent with two 5-second retry waits, but n8n exposed one final runData record only; an exact three-attempt count cannot be asserted. Result: **PARTIAL generic Code-node retry timing characterization**, not proof of Agent/Groq retries.
- Cleanup restored exact T-464 fixture/verifier source. Candidate read-back: version `cff49437-fa1a-426b-b7ec-db1a6a1b1174`, inactive/unpublished, 10 Code-only nodes. Its verifier uses retry disabled and default-equivalent settings. T-464 Execution 3566 then passed 5/5.
- Current main version `324105a6-55fb-40f4-a1ae-913474dedbbb` retains the six Agent retry settings described above. No main workflow or live Groq call was run. D7 remains PARTIAL.

---

## T-472 — synthetic fail-closed downstream routing check (2026-11-01)

- Candidate `JLpDY9SJyhTOibIa` was read inactive/unpublished at the restored T-464 baseline, then temporarily given a downstream Code sentinel and a deterministic error in `Verify F1 F4 Assertions`. The verifier was set to the same bounded policy used on the main Agent nodes: 3 total tries, 5,000 ms waits, stop on exhaustion.
- Execution **3567** ended `error` after **10,020 ms**. The last executed node was the verifier; the downstream sentinel did not appear in runData. Three scoped assertions passed: failure surfaced, execution stopped at verifier, and downstream sentinel did not execute.
- The execution payload exposes one final runData entry only. The elapsed time is consistent with retry waits but does not independently prove the exact number of attempts. This validates generic Code-node fail-closed routing only, not LangChain Agent or Groq retry behavior. D7 remains PARTIAL.
- Cleanup restored the exact T-464 verifier JavaScript and pre-test settings, removed the sentinel and connection, and read back candidate version `3a78ac97-5676-414c-b9c2-d3ec506372d1`, inactive/unpublished, 10 Code-only nodes. No main workflow or provider execution occurred.

## Remaining boundary

T-443 attempted to run the current main agent prompts through the isolated harness but was blocked by the host safety check before an Execution ID. Do not route around that block. The historical T-389/T-390 executions do not substitute for a fresh current-prompt run, and no main workflow run, activation or publication is authorized.
