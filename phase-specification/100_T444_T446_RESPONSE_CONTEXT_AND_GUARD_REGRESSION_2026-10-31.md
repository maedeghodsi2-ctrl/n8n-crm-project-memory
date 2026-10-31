# T-444 through T-447 — Response context and Guard regression checkpoint (2026-10-31)

## Scope and safety

Only the response system was tested. The live main workflow `bale_crm 2` was not executed or edited. All new test candidates are Manual Trigger + Code-only, inactive/unpublished, with synthetic fixtures and mocked structured agent outputs. No Groq/provider call, HTTP, child workflow, Google Sheets, CRM, Qdrant, customer write, Indexer or sender path ran.

Main workflow baseline used: `5JoiNHqrA5YFLnYS`, version `7de0af93-5317-4be0-8514-aaa123cdb14b`, inactive/unpublished, 70 nodes / 74 edges.

## T-444 — Current main Build Answer Context projection (PASS_SCOPED)

- Candidate: `q1wzF45Iqcs76wOU`; Execution **3531**, success.
- **5 synthetic cases, 22/22 assertions passed**.
- Used the exact current main `Build Answer Context` source (9,505 characters); only the harness wrapper changed to run once per input item, preserving the transformation logic.
- D2 small-context shape: current request and requested source records retained; non-requested domains contained no source records.
- D4 bounded recent history: latest five paired customer/assistant turns retained in order; older turns outside the five-turn window excluded. This is window-bounding evidence, not semantic relevance ranking within the retained window.
- D5 provenance: confirmed vehicle fact, explicit style preference provenance, CRM purchase source and record reference, and compact memory summary preserved.
- D6 bounded projection: latest five turns; message-size caps; 20 fact keys; 12 returned product rows with 18 omitted rows explicitly reported; bounded needs/pain points/open questions/active cases; summary caps; current inbound preserved.
- F4 context isolation: non-requested CRM/general distractor rows did not enter returned knowledge records.
- **Limits:** this does not measure model tokens or prove an input/output budget. Character/array limits are not token limits. D2 and D6 remain OPEN for provider-token-budget acceptance; D4 remains scoped to the five-turn window, not semantic relevance filtering.

## T-445 — Mixed Product + Service + CRM history and distractor regression (PASS_SCOPED F1/F4)

- Candidate: `JLpDY9SJyhTOibIa`, tested version `63209daf-33cf-47b1-9dde-bd8ca1f41d5a`; Execution **3532**, success.
- **7/7 assertions passed**.
- Used exact current main code for Build Answer Context (9,505 chars), Build Response Planning Context (5,016), Build Response Writer Context (4,973), and Response Guard (88,506).
- A single synthetic request asked for a prior purchase, a product price, and a service's availability/duration. CRM, product and service evidence retained exact row-specific IDs and fields. Each of the four request parts appeared exactly once.
- Distractor product/service rows were present but not cited; wrong product price, unavailable service, unrelated vehicle and distractor duration did not appear in the answer.
- Configured price unit remained attached. Final answer was `complete`, Guard `passed`.
- **Limit:** strategy and writer outputs were deterministic mocks, so this is not proof of live LLM selection quality or native provider transport.

## T-446 — Partial service retrieval with useful history (PASS_SCOPED F2)

- Same candidate: `JLpDY9SJyhTOibIa`, tested version `489ac889-da93-4cd1-b4d2-9877d59c73b0`; Execution **3533**, success.
- **8/8 assertions passed**.
- Product price and source-backed service Availability were retained. Service Duration was absent from the selected row and remained unresolved; no duration value or evidence was invented.
- Prior confirmed vehicle/purchase context remained available. The Guard disclosed incomplete coverage and retained `partial / review_required`; no unapproved clarification question was added.
- **Limit:** this is synthetic response-level behavior with mocked agent outputs; no live catalogue lookup or provider call occurred.

## T-447 — Retrieval-error regression setup (BLOCKED / NOT RUN)

- The request to update the T-445 Code-only candidate for a required product retrieval-error fixture returned `UNAVAILABLE / Connection failed`.
- A subsequent read-only workflow/execution recovery call also returned `UNAVAILABLE`. The write's outcome is therefore unknown; do not assume it applied or failed and do not repeat it blindly.
- Last confirmed pre-update read-back: candidate `JLpDY9SJyhTOibIa`, version `489ac889-da93-4cd1-b4d2-9877d59c73b0`, inactive, 10 nodes, every node Manual Trigger or Code. Execution 3533 is the accepted T-446 result. No T-447 execution ID exists.
- **Next step:** when n8n access is available, read the candidate metadata, selected node sources and recent executions first. Only then reconcile whether the T-447 fixture/mocks/verifier update landed. Run T-447 only after that read-back confirms the complete intended source set and the candidate remains inactive/Code-only.

## Remaining response-only gates

- D1: provider-specific tokenizer measurement is not established for the current live prompt path.
- D2/D6: no approved numeric input/output budget and no near-limit reserve/degrade gate are present; capped projection tests do not substitute for this.
- D3/D4: five-turn bounding is tested; relevance ranking/compaction and live prompt retention of relevant facts still need authorized model-path evidence.
- D5: fact and preference provenance survives deterministic projection; model-level retention/use is not proven.
- D7: native provider rate/quota failure path not tested.
- D8: no same-input live-provider optimized-vs-baseline token/latency comparison.
- F1/F2/F4 have scoped deterministic evidence as above; F3 retrieval-error and F5 long-history positive/negative claim regression remain to be tested on a safe Code-only candidate after n8n recovery; F6 final release matrix/read-back remains open.
- T-443's live Groq execution was blocked by the host safety check before any Execution ID. Do not use an alternate route to bypass that block.
- Main workflow remains inactive/unpublished and untouched. Do not start data extraction, persistence, Phase 2, Product Indexer, caller/send paths or activation/publication.
