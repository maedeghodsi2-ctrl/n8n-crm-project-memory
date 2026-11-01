# Response Builder — finite closure plan T-474 through T-500

**Plan date:** 2026-11-01  
**Planning horizon:** T-500 is an illustrative upper planning horizon, not a mandatory test count or promise that 27 groups will all be needed.  
**Scope:** Complete the deterministic Response Builder / پاسخگو work only. No extraction, Customer_State persistence, CRM data writes, Product Indexer, or Phase 2.

## 1. Fixed endpoint and stop rule

The current accepted synthetic deterministic suite is **23 groups / 171 assertions PASS_SCOPED** through T-473. T-474 and T-475 are the two immediate unfinished D6 controls. This plan maps a bounded, provisional route from **T-474 through approximately T-500** (27 possible numbered groups). Stop earlier as soon as the predefined acceptance criteria are satisfied. T-500 is a review/closure checkpoint, not a requirement to invent or execute every numbered group.

- Do not append exploratory tests just because a new idea occurs. At the T-500 planning checkpoint, reconcile remaining evidence and blockers; any genuinely necessary additional work must be explicitly justified and agreed with the owner rather than silently extending the series.
- A failing test is a defect in its existing test group, not permission to extend the series. Fix the defect, rerun that same group, and count only its final accepted result once.
- If a genuinely new scope requirement is discovered, record it as an external change request and stop; do not silently add tests beyond T-500.
- Any rerun of a previously accepted group is a non-regression, not a new accepted group or extra count.
- Each group has a defined pass condition before execution. Do not relax assertions to force a pass.

## 2. Safe execution constraints

- All executable tests use the isolated candidate `JLpDY9SJyhTOibIa`, Manual Trigger plus Code-only synthetic fixtures, and mocked structured agent outputs.
- Never execute the production/main workflow `bale_crm 2` as a test harness; never publish or activate either workflow.
- Do not attempt live Groq/Agent execution or alternate routes around the host safety block observed at T-443.
- No real Telegram/Bale messages, Sheets, CRM, Qdrant, HTTP gateways, sender/transport, or customer writes.
- Before every mutation, read the live workflow version, take a GitHub snapshot, patch atomically, and read back exact changed code. After every execution, inspect the relevant execution data and verifier. After any ambiguous timeout, read-only recovery first; never replay a possibly applied write or execution.
- Main workflow remains inactive and unpublished. Do not connect Guard to a sender.

## 3. Fixed test register

| ID | Planned test | Required pass condition |
|---|---|---|
| **T-474** | Record-array degradation and ledger reconciliation across Answer, Planning and Writer contexts | After record trimming, source result count, actual included count, omitted count, truncation flags and per-domain/overall partial status agree with the emitted output. Required retrieval cannot remain complete after evidence rows are dropped. |
| **T-475** | Protected-content overflow hard fail | A protected request/source structure that cannot fit the hard cap raises a deterministic fail-closed error before any downstream mock Agent/Writer executes. No silent truncation of protected content. |
| **T-476** | Exact cap boundary controls | Below-cap payload passes; payload crossing the hard limit fails closed; diagnostics are included in measured serialized size. No cap arithmetic off-by-one. |
| **T-477** | Required vs optional domain trimming | Required-domain status and evidence are never mislabeled complete after trimming; optional/non-requested branches can be removed without contaminating requested-domain coverage. |
| **T-478** | Multi-domain ledger integrity | Product, Service, CRM/history and any other supported requested domains retain independent result/included/omitted counts and status; one domain's omissions do not alter another domain's ledger. |
| **T-479** | Empty and zero-record retrieval semantics | A genuine zero-record/no-match remains distinct from a source retrieval error and is not mislabeled as budget truncation. |
| **T-480** | Retrieval-error preservation under budget pressure | Source failure/timeout/error metadata survives compaction and is not rewritten as no-match or successful partial retrieval. |
| **T-481** | Evidence identity and provenance survival | The selected record ID, exact cited source field, provenance and source identity survive safe compaction, or the affected claim is marked unresolved. No cross-row evidence joins. |
| **T-482** | Global schema/rules preservation | Required global rules, schema version, data dictionary and field semantics survive while unrequested domain branches are filtered. |
| **T-483** | High-value customer context and recent-turn preservation | Confirmed vehicle/facts, explicit preferences, customer state and the defined recent paired-turn window remain available; optional older/noisy fields are compacted with diagnostics. |
| **T-484** | Omission-diagnostic integrity | Every intentional omission is auditable by path/reason/count; diagnostics do not claim rows were preserved when absent, and do not create duplicate omission counts across mirrored structures. |
| **T-485** | Final serialized-size accounting at all three stages | Answer, Planning and Writer caps are checked after all diagnostics/ledger fields are attached; emitted sizes remain within 17,000 / 12,000 / 12,000 characters respectively. |
| **T-486** | Answer Context integrated regression | Existing T-444/T-466 semantics still hold with D6 enabled: requested-domain scoping, essential request/facts, source provenance and bounded recent history are preserved. |
| **T-487** | Planning Context integrated regression | Strategy receives only requested-domain source material with accurate record/coverage ledgers and global rules; no unrelated domain noise or unsupported facts are introduced. |
| **T-488** | Writer Context integrated regression | Writer receives only authorized supported evidence, approved question/strategy context, correct partial flags and exact evidence identity; no omitted source is represented as available. |
| **T-489** | Guard handling of partial/degraded retrieval | Guard never marks an answer complete or a request covered solely from omitted/truncated required evidence. Appropriate unresolved/review state is retained. |
| **T-490** | Guard positive control after safe compaction | A selected source record and its exact explicit cited field that survive compaction continue to support the allowed answer. |
| **T-491** | Comparative-claim negative control after compaction | Unselected rows, unrelated quality fields, uncited same-row fields or distractors cannot support a comparative claim; coverage is synchronized after suppression. |
| **T-492** | Clarification and CRM ask-now authorization regression | Ambiguous product references suppress candidate prices/stock; only explicitly authorized ask-now questions can be asked. Deferred questions are not invented or promoted. |
| **T-493** | Greeting and open-complaint safety regression | Greeting-only remains direct/safe; open complaints suppress upsell/sales pressure; no unsupported evidence or follow-up is added. |
| **T-494** | Mixed Product + Service + purchase-history integration regression | Correctly scoped multi-domain facts and historical context survive with source identity; Service/CRM distractors cannot leak into unrelated Product claims. |
| **T-495** | Full pre-integration deterministic regression bundle | Final candidate context nodes and Guard pass the fixed critical regression bundle from T-444–T-494; previously accepted groups remain non-regressions and are not recounted as new groups. |
| **T-496** | Narrow D6 integration into main | After T-474–T-495 pass and after a pre-change snapshot, integrate only the exact tested Answer/Planning/Writer context code into main. No agent prompt, credentials, graph route, sender, Guard, or external-I/O changes. |
| **T-497** | Main workflow static safety/read-back audit | Exact changed node code matches the tested candidate; main remains inactive/unpublished; Guard remains terminal/disconnected; no extra nodes/edges or external I/O paths are introduced. |
| **T-498** | Post-integration isolated mirror regression | Mirror exact integrated context code in the isolated candidate and rerun the critical deterministic D6/Guard matrix; verify the same outputs and hard limits. Do not execute main. |
| **T-499** | Final acceptance matrix reconciliation | Every planned group T-474–T-498 is marked PASS/FAIL/BLOCKED with execution evidence; totals reconcile without counting reruns or offline simulations; all residual non-deterministic/release blockers are explicitly listed. |
| **T-500** | Final closure test and freeze | One final fixed synthetic end-to-end run plus a static main read-back passes the defined critical assertions; final code hashes, versions, backups, test counts and open external blockers are recorded. On pass, mark **Response Builder deterministic scope complete** and stop the sequence at T-500. |

## 4. What “complete at T-500” means

Passing T-500 closes the **deterministic Response Builder scope**: the requested-domain context preparation, safe character-budgeting/degradation, mocked strategy/writer composition, final Guard behavior and the tested main-code integration are frozen with reproducible evidence.

It does **not** automatically mean production release approval. Existing external gates remain separate unless independently evidenced:
- Live current-main Groq token/latency and native Agent retry behavior (D1/D2/D7/D8 remain partial; T-443 provider probe was blocked before an execution ID and must not be bypassed).
- Semantic relevance behavior of the actual current live model chain (D3–D5 partial).
- Native caller/transport, live tenant/customer identity isolation, Business Config uniqueness, successful-delivery persistence and real end-to-end runtime (F6/R-276 partial).
- R-278 additional-domain schema remains blocked until a real source is approved.
- No booking/action capability is authorized.
- No extraction/data-collection or Phase 2 work is included.

These known release blockers must be visible in the final T-500 report, not turned into an unlimited tail of new synthetic tests.

## 5. Current immediate blocker and next action

On 2026-11-01 the candidate was last successfully read at version `3e939650-972a-4aa6-87a4-f28c9583a9db`, inactive/unpublished, 10 nodes. T-474 fixture and verifier were present, but the ledger helper still referenced the original input rather than the compacted output. A pre-fix snapshot was saved at:

`backups/bale_crm_2_t474_current_candidate_pre_ledger_fix_2026-11-01.json`

The later patch request had ambiguous completion. The corrected `markDomain(out)` behavior was independently simulated for all three contexts and produced accurate ledgers (Answer 12→3; Planning/Writer 12→1) and protected-overflow fail-closed behavior. Those checks are **offline-only, not accepted n8n executions**.

Most recent access attempts in this continuation returned `UNAVAILABLE / Connection failed` for the candidate and main workflow. The next executable step is read-only candidate recovery, verify current version/helper, then continue T-474. Do not replay the timed-out patch blindly.

## 6. Counting rule

Current accepted baseline entering this plan: **23 groups / 171 assertions PASS_SCOPED**. Planned additions are at most 27 unique groups (T-474…T-500); the final number of assertions will be the sum of the actual predeclared assertions in groups that pass. No expected total is fabricated in advance. Offline simulations, exploratory failures, setup/cleanup checks and reruns do not inflate the accepted count.
