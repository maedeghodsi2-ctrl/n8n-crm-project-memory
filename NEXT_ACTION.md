## Latest response-only checkpoint — T-444 through T-464; strict Guard fully reconciled (2026-10-31)

- **Accepted deterministic evidence:** 16 test groups / 120 assertions PASS_SCOPED across T-444–T-447, T-449–T-456, and T-461–T-464. Exploratory failures T-448 and T-457–T-460 remain explicitly documented; never count them as passes.
- T-453 ambiguity: one approved clarification, no candidate price/stock leakage, 6/6.
- T-454 CRM ask-now gate: deferred/unapproved question removed; 7/7.
- T-455 open complaint suppresses sales intensity; 7/7.
- T-456 greeting-only safe response; 7/7.
- T-461/T-463 ensure removed comparative claims are removed from coverage (and are not added to unresolved when unrequested); T-462/T-464 prove a properly cited comparison on exactly one Strategy-selected row remains valid.
- Detailed execution/version record: [Test Index](TEST_INDEX.md); regression spec [100](phase-specification/100_T444_T446_RESPONSE_CONTEXT_AND_GUARD_REGRESSION_2026-10-31.md).

### Main `bale_crm 2` post-T-461 Guard integration
- Last confirmed read-back: main ID `5JoiNHqrA5YFLnYS`, version `cd541957-83c8-48c2-a325-30aab54f1e02`, `active=false`, `activeVersionId=null`, 70 nodes / 78 connection edges.
- `Response Guard` is byte-for-byte identical to isolated candidate `JLpDY9SJyhTOibIa` / version `50a169b0-5dac-4a5b-8d47-5eb71f7f2b9c` (pre-final T-464 fixture revision), Guard source length 91,638 chars. Only that Code-node's JavaScript parameter was updated; no connections/nodes otherwise intentionally changed.
- Pre-T-461 Guard backup: `backups/bale_crm_2_response_guard_pre_T461_selected_comparative_coverage_2026-10-31.js`, 89,865 chars, GitHub content SHA `0e63c1a968d85bdc6796cee6f0971ef73793df28`.
- Main graph has not been executed, activated or published. Do not run it: it can invoke live Sheets and Product/Service/CRM child gateways.

### Still open — Response Builder is not yet ready for release
- **D1/D2/D6/D8:** provider tokenizer, approved numeric input/output budgets, reserve/degrade near limits, and same-input baseline/optimized latency-cost comparison remain unproved. Array/string limits are not token counts.
- **D3/D4/D5:** five-turn projection and provenance preservation passed, but semantic relevance ranking/compaction and actual model retention/use of preferences/history are unproved.
- **D7 / T-443:** native Groq rate/quota/transport behavior is not verified; T-443 was blocked before an Execution ID. Do not route around that host block. Safe synthetic error-contract tests may continue, but must be labeled synthetic.
- **F6:** deterministic matrix coverage is improved, but release reconciliation of supported-domain/config matrix and production parent caller is still open.
- **R-276:** actual parent integration and native Product/Service provider transport remain PARTIAL. **R-278:** extra domains remain blocked pending an approved real source/schema.
- Live Business Config row/duplicate verification, trusted per-deployment tenant ID, canonical tenant+customer identity (current Customer State lookup uses User_ID alone), live source mappings, caller branches, and delivery-gated turn persistence remain unproven.
- Main inactive/unpublished. No Product Indexer, extractor, Customer_State writes, CRM persistence, post-response data collection or Phase 2 work.

**Next action:** continue only safe Response Builder tests that do not call the main graph or live providers; attempt read-only n8n recovery when the connection returns. Then assemble final acceptance matrix with explicit external blockers. Stop after the Response Builder boundary and wait for the owner's instructions for data extraction; do not start it proactively.

---

