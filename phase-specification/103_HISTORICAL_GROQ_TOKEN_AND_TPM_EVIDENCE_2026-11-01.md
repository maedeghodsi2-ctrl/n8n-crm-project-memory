# Historical Groq token-usage and TPM evidence — T-389/T-390 (2026-11-01 review)

## Why this addendum exists

The previous acceptance summary understated existing historical provider evidence. The archived T-389/T-390 records contain successful real Groq calls, provider-reported prompt/completion token counts, a real 8,000-TPM limit event, and a separately successful continuation. They are useful evidence, but they are from isolated synthetic test harnesses dated 2026-10-20, not the current `bale_crm 2` prompts or a production caller.

## T-389 — historical actual Groq call measurements

Source record: `backups/bale_crm_2_t389_actual_llm_context_window_probe_2026-10-20.json`, blob SHA `57f942871dfad9dc2c2892f85b31c253693f319c`.

- Workflow `vzcLr8GaMShgjSdU`, isolated synthetic context comparison, 4 nodes, inactive/unpublished, model `openai/gpt-oss-120b`.
- Execution 3011 completed four Groq subcalls, then the fifth failed. Archived provider error: `Groq TPM limit 8000; used 6792, requested 2000`. The Agent node reported `The service is receiving too many requests from you`. Execution 3011 ended in error after about 8.1 seconds.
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

## What this changes in the acceptance matrix

- **D1 provider token measurement → PARTIAL, not OPEN.** Historical provider-reported usage exists for real Groq calls. Current main-agent prompt serialization/usage is not measured.
- **D2 numeric context/output budget → PARTIAL.** Historical input/output sizes and truncation at 512 completion tokens are known. No owner-approved per-agent production budget, total chain budget, or output reserve is established.
- **D3/D4 semantic relevance and old-turn handling → PARTIAL.** T-389/T-390 provide actual behavior evidence for stale summaries, 5-vs-10 windows and safe clarification, but do not validate the current main six-agent prompt chain.
- **D5 provenance/use → PARTIAL.** T-389 shows selected confirmed facts/preferences can appear in an actual Analyst output; current main prompt behavior and persisted history are not proven.
- **D7 native Groq rate/quota behavior → PARTIAL, not OPEN.** A real TPM limit event is recorded and a remaining case succeeded in a separate execution. There is no proof of an in-flow graceful response, bounded retry/backoff, or current-main handling.
- **D8 baseline/optimized comparison → PARTIAL.** Historical prompt-token comparisons exist, but this is not a same-input current-main before/after benchmark and has no cost/latency parity analysis.

## Current Groq documentation cross-check (accessed 2026-11-01)

- Groq's current Rate Limits documentation lists the Developer-plan base for `openai/gpt-oss-120b` as 30 RPM, 1K RPD, 8K TPM and 200K TPD. It states that limits apply at organization level and that exact current limits should be viewed in the account's Limits page; some organizations can also have separate ITPM/OTPM caps. It documents 429 and response headers including `retry-after`, `x-ratelimit-limit-tokens`, `x-ratelimit-remaining-tokens` and reset headers: https://console.groq.com/docs/rate-limits
- Groq's model page lists a 131,072-token context window and 65,536 maximum completion tokens for `openai/gpt-oss-120b`: https://console.groq.com/docs/models
- OpenAI's GPT-OSS model documentation identifies `o200k_harmony` as the GPT-OSS tokenizer: https://openai.com/index/introducing-gpt-oss/ and https://github.com/openai/harmony/blob/main/docs/format.md
- These are provider/model documentation, not confirmation of the user's current Groq organization tier or remaining quota. Historical T-389 error is direct evidence that the tested credential encountered an 8,000-TPM ceiling on 2026-10-20; the account's present exact limits still require account-side readout.

## Remaining boundary

T-443 attempted to run the current main agent prompts through the isolated harness but was blocked by the host safety check before an Execution ID. Do not route around that block. The historical T-389/T-390 executions do not substitute for a fresh current-prompt run, and no main workflow run, activation or publication is authorized.
