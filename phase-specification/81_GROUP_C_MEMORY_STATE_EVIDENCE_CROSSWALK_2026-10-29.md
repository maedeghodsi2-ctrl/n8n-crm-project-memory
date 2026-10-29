# Group C Memory / State Evidence Crosswalk — 2026-10-29

## Decision rule

Group C has scoped evidence for each listed behavior after T-426, but the Group is **not an end-to-end PASS**. T-388 is structural/projection evidence, T-390 includes narrow actual-LLM follow-up/clarification cases, and T-391/T-426 are in-memory contract simulations. The live main workflow does not demonstrate a complete load → answer → acknowledged delivery → durable state write-back cycle.

| Group C case | Accepted evidence | Scope status | Gap / constraint |
|---|---|---|---|
| C1: last five previous completed turns, paired roles, current inbound separate | T-388 executions 3008/3009; T-426 D5 separate-current-inbound check | PASS_SCOPED structural/context contract | Not main LLM path end-to-end |
| C2: last ten previous completed turns and truncation boundary | T-388 executions 3008/3009 | PASS_SCOPED structural/projection | 10 is comparison only; default baseline remains five exchanges; downstream prompt slices can clip more |
| C3: resolve clear recent follow-up from context | T-390 execution 3016, five-exchange reference resolved to `کارشناسی رنگ`, cited T002 | PASS_SCOPED actual LLM case | Specific tested fixture only; no guarantee for out-of-window referents |
| C4: ambiguous/out-of-window reference asks clarification | T-390 execution 3016, out-of-window / six-intervening-exchange cases asked clarification | PASS_SCOPED actual LLM case | No claim that 10 turns universally resolves references |
| C5: delivered explicit durable fact/preference with source/time/version/idempotency | T-391 `PERSIST-01`, `02`, `04`; 7/5/2 assertions respectively | PASS_SCOPED in-memory contract | No live store writes; physical schema pending owner Gemini reconciliation |
| C6: inference remains inferred and never overwrites explicit preference | T-391 `PERSIST-05`, 3 assertions | PASS_SCOPED in-memory contract | Does not prove actual LLM extraction labels facts correctly |
| C7: stale/conflicting preference preserves provenance/supersession | T-391 `PERSIST-06`; T-426 `C7-STALE-PREFERENCE-KEEPS-PROVENANCE` | PASS_SCOPED in-memory contract | Real time/freshness policy still requires owner-approved schema/source |
| C8: no memory/preferences leak across customer/business identities | T-391 `PERSIST-10`; T-395 multi-business identity/state-key contract | PASS_SCOPED contract evidence | Main workflow still has live lookup/config scoping defects; no integration claim |
| C9: missing history source vs valid empty vs retrieval error | T-426 three distinct `C9-HISTORY-*` cases, accepted execution 3444 | PASS_SCOPED contract, 3 assertions on state/count/error distinction | No real history source was queried |
| C10: current request overrides stale intent; opt-out remains hard constraint | T-426 `C10-CURRENT-INTENT-OVERRIDES-STALE-SUMMARY` and `C10-OPTOUT-STAYS-HARD-CONSTRAINT` | PASS_SCOPED deterministic policy contract | Phrase classifier is narrow synthetic contract code, not live semantic intent recognition |
| C11: thread summary rolls forward after each successfully delivered answer and removes obsolete pending work | T-391 `PERSIST-01`/`09` plus T-426 successful and failed delivery rollover cases | PASS_SCOPED in-memory transition contract | No live delivered-turn log or physical state write-back |
| C12: delivery acknowledgement gates persistence | T-391 `PERSIST-07`, `08`, `09`, `12`; T-426 failed-delivery no-rollover control | PASS_SCOPED in-memory contract | Acknowledgement is mocked; no real sender or durable write ran |

## T-426 accepted details

- Workflow `cMPJFL6dRGWSrtmq`, version `ebc6004e-662f-4f81-891a-fb3919c6e50b`, inactive/unpublished, four Code/Manual Trigger nodes, no credentials/I/O.
- Accepted execution **3444: 9/9 cases, 49/49 assertions PASS**.
- Initial execution 3443 failed six assertions in the failed-delivery case because the initial candidate's transition function lacked an explicit branch. That branch was added and read back; execution 3444 is the accepted run. The initial failure is archived/not counted as PASS.
- Spec: [80](80_T426_MEMORY_STATE_ROLLOVER_CONTRACT_2026-10-29.md). Execution JSON and sanitized graph are stored under `backups/t426_memory_state_rollover_*`.

## P3 closure decision

- **Scoped contract/fixture evidence for C1–C12 is represented across T-388/T-390/T-391/T-426.** Avoid replaying those cases wholesale.
- **P3 is not live integration complete:** no write-back node after `Response Guard` is currently proven, real physical mapping remains deferred, and delivery/state persistence is only mocked/in-memory in this test scope.
- Owner-controlled P4 Gemini reconciliation must settle `Customer_State`, `Conversation_Log`, customer/business/channel identity, duplicate headers, physical mappings and freshness policy before physical persistence, real-source R-278 or multi-business main-graph work can proceed.
- Until then retain the 5 prior completed-exchange baseline + current inbound separated; do not increase all agents to 10 by default; no send or data write.
