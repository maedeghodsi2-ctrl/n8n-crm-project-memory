# T-465–T-470 — Response context stress and requested-domain scope (2026-11-01)

**Scope:** deterministic synthetic regression only. No live Groq calls, external retrieval, Sheets, CRM, Qdrant, parent caller, or sender.

## Main workflow integration

Main workflow `bale_crm 2` / `5JoiNHqrA5YFLnYS` was read before mutation at version `cd541957-83c8-48c2-a325-30aab54f1e02`, inactive and unpublished, 70 nodes. Two exact Code-node JavaScript parameters were updated after candidate-only tests:

- `Build Answer Context`: now takes domain keys from the current request's `requested_domains` only, rather than merging every key present in retrieval/knowledge.
- `Build Response Planning Context`: likewise scopes domain coverage/source projections to the requested domains and scopes `domain_catalog`, `data_dictionary`, and `field_semantics` branches while retaining supported global metadata.

Fresh main read-back after integration: version `bee2f300-2cd1-4fb0-9e9f-37d4d3744609`, inactive, `activeVersionId=null`, 70 nodes, 69 connection-source keys, `Response Guard` still terminal with no outgoing connection. Build Answer Context is 9,382 characters, Planning Context 5,730, Writer Context 4,973, and Guard 91,638. The Guard, Writer Context and all graph connections were unchanged. Only the two intended Code-node parameters changed.

Pre-change backup of the three response context Code-node sources:
`backups/bale_crm_2_response_context_pre_T466_domain_scope_2026-11-01.json`
GitHub commit `67b693e5262fc28be987d64b706e7cad1a5d49a9`.

## Test record

| Test | Execution | Result | Assertions | Coverage |
|---|---:|---|---:|---|
| T-465 | 3556 | Invalid verifier wiring; excluded | — | The first verifier read the final response item instead of Build Answer Context. |
| T-465 corrected | 3557 | PASS_CONTEXT_STRESS_CHARACTERIZATION | 6/6 | Five recent paired turns, per-turn text caps, last-20 recursive arrays, first-20 fact keys, raw-payload exclusion, confirmed vehicle fact retained. |
| T-466 pre-fix | 3558 | Expected defect reproduction | 2/6 | One-domain request leaked unrequested service/CRM/technical metadata into downstream planning context. |
| T-466 corrected | 3559 | PASS_REQUESTED_DOMAIN_METADATA_SCOPE | 6/6 | Product-only request retained complete Product definition, excluded Service/CRM/Technical Specs from all scoped maps/source data; planning context fell from 7,287 to 4,035 characters. |
| T-467 | 3560 | PASS_MIXED_REQUESTED_DOMAIN_METADATA_SCOPE | 7/7 | Product+Service retained; CRM/Technical Specs removed; both source definitions complete. |
| T-468 | 3561 | PASS_WRITER_CONTEXT_DOMAIN_SCOPE | 6/6 | The final Writer Context preserved both requested domains and no unrequested domain data. |
| T-469 | 3562 | PASS_ALL_SUPPORTED_DOMAIN_SCOPE | 9/9 | Product, Service, CRM and Technical Specs all retained when all four were requested, through Strategy and Writer context. |
| T-470 | 3563 | PASS_GLOBAL_METADATA_PRESERVATION | 9/9 | One-domain request preserved schema_version/global_rules/version/global metadata while removing unrequested domain branches, including an unsupported workspace branch. |
| T-464 regression rerun | 3564 | PASS_FINAL_GUARD_EXPLICIT_SELECTED_ROW_COMPARISON | 5/5 | Existing selected-row comparison positive control remained complete and Guard-passed after the context change. |

Accepted new unique test groups T-466–T-470: **5 groups / 37 assertions**. T-465 is a separate diagnostic characterization, not included in that total. T-464 Execution 3564 is a regression rerun of an already accepted test group and does not increase the unique group/assertion count.

Combined with the previous accepted set T-444–T-447, T-449–T-456, and T-461–T-464, the current accepted scoped deterministic suite is **21 test groups / 157 assertions PASS_SCOPED**. Historical failures and pre-fix defect-reproduction executions remain excluded.

## D6 characterization — not closed

T-465's synthetic stress fixture produced a 378,873-character Build Answer Context JSON object despite the existing string/array/fact caps. The synthetic case included oversized nested profile/preferences/current-state/business/customer metadata objects. It exposed the absence of a global serialized-size budget and a maximum object-key strategy. This is a diagnostic, not an approved token budget and not a provider token measurement. D6 remains OPEN and D1/D2 remain unproven. Do not equate character counts with tokens.

## Backups and cleanup

- T-464 candidate baseline (fixture + verifier): `backups/bale_crm_2_t464_candidate_pre_T465_2026-11-01.json`; commit `1806d28d0548e2bdfbc8ba6d380589768d51bae1`.
- T-466 pre-change node backup: `backups/bale_crm_2_response_context_pre_T466_domain_scope_2026-11-01.json`; commit above.
- T-466 candidate after scope patch: `backups/bale_crm_2_t466_candidate_post_domain_scope_pre_T467_2026-11-01.json`; commit `371d735ccb3bd37c16bbf2bc65a929c24f78dd14`.
- T-468 candidate backup: `backups/bale_crm_2_t468_candidate_post_writer_scope_pre_T469_2026-11-01.json`; commit `140e2b7fe7e29842a1706a431260206adb0146fe`.
- T-469 candidate backup: `backups/bale_crm_2_t469_candidate_all_domains_pre_T470_2026-11-01.json`; commit `eec62d27336382ee5f0b70182c969c817a3c06a4`.

The isolated candidate was restored to the T-464 fixture/verifier baseline and re-read: version `72484bad-7dfe-46e4-9abe-b5c918e8c17e`, inactive/unpublished, 10 Manual Trigger + Code-only nodes, exact context and Guard source parity with main. Main was not executed, activated or published.

## Remaining release position

- D1 provider-specific token count: OPEN; no exact tokenizer count from the selected provider.
- D2 approved numeric input/output budget: PARTIAL.
- D3/D4 semantic relevance selection and within-window relevance: PARTIAL.
- D5 live use/persistence of provenance: PARTIAL.
- D6 global size budget, output reserve and degrade: OPEN.
- D7 native Groq rate/quota/transport failure: OPEN. T-443 was blocked before an Execution ID; do not route around the host safety block.
- D8 same-input live baseline/optimized token, latency and cost comparison: OPEN.
- F1–F5: PASS_SCOPED; F6 remains OPEN. R-276 remains PARTIAL, R-278 BLOCKED pending a real approved source/schema.
- Live Business Config row uniqueness, tenant/customer key isolation, native parent/caller integration, delivery-gated persistence and booking are not proven/authorized.
- Main remains inactive/unpublished. Product Indexer, extraction/data collection, CRM persistence and Phase 2 remain untouched.

**Next safe work:** read-only recheck main/candidate and continue synthetic-only context-size safeguards or acceptance tests. No live provider bypass and no main workflow execution.
