# T-444 through T-464 — Response context, Guard regression and strict claim-evidence checkpoint (2026-10-31)

## Scope and safety

Accepted scoped deterministic evidence in this specification totals 16 test groups / 120 passing assertions: T-444–T-447, T-449–T-456, and T-461–T-464. Exploratory failures/partial runs T-448 and T-457–T-460 remain visible and are not counted as passes.

Only the response system was tested. The live main workflow `bale_crm 2` was never executed; after the isolated T-449 and T-461 verifications, its existing `Response Guard` Code-node parameter was updated twice by exact source-parity checks. No other main node or connection was changed. All new test candidates are Manual Trigger + Code-only, inactive/unpublished, with synthetic fixtures and mocked structured agent outputs. No Groq/provider call, HTTP, child workflow, Google Sheets, CRM, Qdrant, customer write, Indexer or sender path ran.

Main workflow baseline before the T-449 Guard integration: `5JoiNHqrA5YFLnYS`, version `7de0af93-5317-4be0-8514-aaa123cdb14b`, inactive/unpublished, 70 nodes / 74 edges. Post-T-449 read-back: version `375383d9-5267-4ad9-b23d-64eec304f427`. Final post-T-461 read-back: version `cd541957-83c8-48c2-a325-30aab54f1e02`, still inactive/unpublished (`activeVersionId=null`), 70 nodes / 78 connection edges. The final 91,638-character Guard is byte-for-byte equal to the final isolated candidate Guard. Pre-change source backup: `backups/bale_crm_2_response_guard_pre_T449_row_scoped_comparative_quality_2026-10-31.js` (88,506 characters).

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

## T-447 — Retrieval-error regression (PASS_SCOPED F3)

- Candidate `JLpDY9SJyhTOibIa`, version `7f03eb07-12bd-428b-af40-11b8dce5437a`; Execution **3534**, success: **7/7 assertions passed**.
- Required Product lookup error was not converted to a no-match/out-of-stock claim; Guard replaced the false no-match sentence with a retrieval-error disclosure, preserved legitimate historical purchase context, left current Price/Inventory unresolved, and required review.
- Synthetic fixture/mocked agents; no provider or external I/O.


## T-448 — Initial quality-claim probe found a Guard defect (FAIL; 2026-10-31)

- Candidate version `3729b0a2-cc3e-4234-a1f3-773399cdd756`; Execution **3535** completed, but the verifier returned **FAIL 6/9**.
- The Guard allowed an unsupported direct comparative-quality sentence despite no comparative evidence. It left the answer complete and Guard passed. This finding was retained as a failure; it was not hidden or counted as a pass.
- A broad intermediate candidate correction passed Execution 3536 (9/9), but review identified that generic or unrelated Quality_Rating/evidence could globally bypass the guard. That intermediate was tightened before final acceptance.

## T-449 — Strict row-scoped comparative-quality Guard (PASS_SCOPED; 2026-10-31)

- Candidate `JLpDY9SJyhTOibIa`, version `5ac047fc-61bd-4ea2-8e3c-2cfaeb9a730b`; Execution **3537**, **9/9 assertions passed**.
- Unsupported `کیفیت بالاتری دارد` sentence removed; supported Price and Inventory preserved; Guard moved to `partial / review_required`.
- Only a non-empty, explicitly cited comparison field (`comparative_recommendation`, `quality_comparison`, `quality_comparison_evidence`, or `comparative_quality_evidence`) on the same cited Product/Service row authorizes comparative wording.

## T-450 — Unrelated-row/generic-rating negative control (PASS_SCOPED; 2026-10-31)

- Candidate version `c0ae3efc-3ca4-4a04-baea-eeacb949fdc3`; Execution **3539**, **9/9 assertions passed**.
- Selected row's generic `Quality_Rating` and another unselected row's comparative field did not authorize a claim about the selected item. Price/Inventory remained; unsupported comparative sentence was removed.
- Execution 3538 was a fixture setup error (`longTurns` missing), corrected before the accepted 3539 run; it is not a Guard test result.

## T-451 — Positive evidence control (PASS_SCOPED; 2026-10-31)

- Candidate version `455c7fb5-1a1b-49a4-8c4e-f47da1121c66`; Execution **3540**, **5/5 assertions passed**.
- A selected record carried a non-empty `comparative_recommendation` field and the final evidence cited that exact field and exact row ID. The supported comparison remained; Guard passed and answer stayed complete.

## T-452 — Same-row but uncited comparative field negative control (PASS_SCOPED; 2026-10-31)

- Candidate version `c18cf920-b472-4fdc-b1ed-b262f8461f69`; Execution **3541**, **5/5 assertions passed**.
- Even though the selected row contained a comparative field, the final evidence ledger cited only Price/Inventory. The comparison sentence was removed; supported values remained; Guard required review.

## Main Guard integration and read-back

- Before editing main, the original exact 88,506-character main Guard was saved to `backups/bale_crm_2_response_guard_pre_T449_row_scoped_comparative_quality_2026-10-31.js` and re-read byte-for-byte.
- The candidate T-449 Guard was proven to equal the original main Guard with only the isolated quality section replaced. Exactly one operation then updated the main `Response Guard` node parameters.
- Post-write read-back: main version `375383d9-5267-4ad9-b23d-64eec304f427`, `active=false`, `activeVersionId=null`, 70 nodes / 74 edges; main Guard length 89,865 and exact equality with the candidate T-449 Guard. Main workflow was not executed, activated, or published.

## T-453 — Ambiguous product reference clarification (PASS_SCOPED; Execution 3542, 6/6)

Two plausible 10W40 variants were returned. Guard kept the approved clarification verbatim, suppressed candidate prices/stock, did not cover the ambiguous product request and retained `clarification_required`.

## T-454 — CRM question authorization (PASS_SCOPED; Execution 3543, 7/7)

CRM `ask_now=null`; a vehicle-year question was only deferred. Strategy/writer attempted to ask it anyway. Writer context and Guard removed the unapproved question; supported price remained, result `partial / review_required`.

## T-455 — Open-complaint sales suppression (PASS_SCOPED; Execution 3544, 7/7)

An open complaint forced final writer-context `sales_intensity=none` despite a high-sales strategy. Factual price remained; no upsell/offer; Guard passed.

## T-456 — Greeting-only direct reply (PASS_SCOPED; Execution 3546, 7/7)

The unapproved follow-up was removed; the short safe greeting `سلام، خوش آمدید.` remained; no retrieval evidence or CRM clarification was fabricated. Execution 3545 was only a verifier expectation mismatch and is excluded.

## T-457 through T-460 — Comparative-claim defects found during hardening (not accepted)

- T-457 / Execution 3547: **FAIL 3/5**. An unselected row's comparison field was incorrectly allowed to support a claim before final evidence cleanup.
- T-458 / Execution 3548: **FAIL 3/5**. Strategy selected-ID check alone did not close the Persian wording variant.
- T-459 / Execution 3549: **FAIL 3/5**. Grouped record IDs could not establish which row a shared field belonged to; claim detector still did not match the phrase.
- T-460 / Execution 3550: **4/5**. Persian comparative wording was removed, but stale quality coverage remained.
- These failures were retained; fixes are covered by T-461–T-464 below.

## T-461 — Final negative control and coverage reconciliation (PASS_SCOPED; Execution 3551, 5/5)

Unselected-row comparative sentence removed, selected Product.Price retained, quality removed from `covered_requests`, and quality added to `unresolved_requests` only when the user actually asked for comparison.

## T-462 — Positive control for exact cited selected row (PASS_SCOPED; Execution 3552, 5/5)

A single selected row with a non-empty `comparative_recommendation` and evidence citing that exact one ID/field kept the comparison covered; answer complete and Guard passed.

## T-463 — Unrequested comparison cannot leak into answer/coverage (PASS_SCOPED; corrected Execution 3554, 6/6)

Price-only request; writer added a comparison using a second/unselected row. Guard removed the comparison and unselected evidence, retained price, and did not enqueue a quality follow-up because quality was never requested. Execution 3553 fixture mismatch is excluded; corrected fixture at 3554 passed.

## T-464 — Positive control on the final Guard (PASS_SCOPED; Execution 3555, 5/5)

After the final strict one-ID, selected-row, cited-field and coverage rules, an explicitly cited `comparative_recommendation` on the exact selected row remained valid; `quality_comparison` stayed covered, Guard passed.

## Final Guard integration after T-461

- Before the second main Guard update, the exact 89,865-character main Guard (post-T-449 version) was backed up and re-read byte-for-byte at `backups/bale_crm_2_response_guard_pre_T461_selected_comparative_coverage_2026-10-31.js`; GitHub content SHA `0e63c1a968d85bdc6796cee6f0971ef73793df28`.
- The final candidate Guard was checked against main: code outside the isolated quality/evidence/coverage block was identical. Only `Response Guard` JavaScript parameters were updated.
- Main read-back: version `cd541957-83c8-48c2-a325-30aab54f1e02`, `active=false`, `activeVersionId=null`, 70 nodes / 78 edges. Final Guard is 91,638 chars and byte-for-byte equal to the isolated candidate Guard. The main workflow was not executed, enabled or published.

## Remaining response-only gates

- D1: provider-specific tokenizer measurement is not established for the current live prompt path.
- D2/D6: no approved numeric input/output budget and no near-limit reserve/degrade gate are present; capped projection tests do not substitute for this.
- D3/D4: five-turn bounding is tested; relevance ranking/compaction and live prompt retention of relevant facts still need authorized model-path evidence.
- D5: fact and preference provenance survives deterministic projection; model-level retention/use is not proven.
- D7: native provider rate/quota failure path not tested.
- D8: no same-input live-provider optimized-vs-baseline token/latency comparison.
- F1/F2/F3/F4/F5 now have scoped deterministic evidence through T-445–T-452. F5 includes unsupported direct comparison removal, unrelated-row and uncited-field negative controls, and an explicit same-row cited-field positive control. F6 final release matrix/read-back remains open.
- T-443's live Groq execution was blocked by the host safety check before any Execution ID. Do not use an alternate route to bypass that block.
- Main workflow remains inactive/unpublished; only its Response Guard Code parameter was updated as documented above. Do not start data extraction, persistence, Phase 2, Product Indexer, caller/send paths or activation/publication.
