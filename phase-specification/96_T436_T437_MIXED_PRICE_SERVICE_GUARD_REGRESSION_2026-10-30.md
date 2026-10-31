# T-436 / T-437 — Mixed Product Price, Service Availability/Duration, and explicit Service Price regression

**Date:** 2026-10-30 (America/Chicago project date)  
**Status:** Both targeted controls PASS by actual output review  
**Scope:** Isolated synthetic candidates only. No main-workflow mutation or external I/O.

## Shared patch under test

Both tests used the same 88,506-character Response Guard source from the isolated T-436 candidate. The narrow patch scopes requested Service Price rows separately from Service rows selected only for Availability/Duration. Product Price remains checked against Product evidence; Service Price is checked when the request clause explicitly names the Service or the Service task explicitly requests Price/Cost. Existing Service-only one-row fallback remains.

## T-436 — Negative Availability control

- Candidate workflow: `IwQkgqQhAqiAT0KU`
- Candidate version: `f9331e79-c94f-4698-b4f9-7471db1853a7`
- Execution: **3511**, manual, **n8n status success**
- Nodes: Manual Trigger + five Code nodes; inactive/unpublished; zero triggers; no credentials or external-I/O nodes.
- Fixture: Product `SYNTH-T436-P1` has Price=1,400,000 and no configured currency unit. Selected Service `SYNTH-T436-S1` has Duration=30 minutes but no Availability. The synthetic Writer incorrectly claimed that the Service was available.
- Actual Guard output:
  - unsupported Service Availability claim removed;
  - Product Price retained, with no invented currency;
  - selected Service Duration retained;
  - `covered_requests=["price","service_duration"]`;
  - exactly the expected `service_availability` and `price_currency_unit` unresolved items;
  - no false generic `price` unresolved item;
  - `answer_status=partial`, `guard.status=review_required`.
- **Result: PASS by complete output review.** The execution record does not contain a separate 14-assertion ledger; do not report this as 14/14.

## T-437 — Explicit Service Price positive regression

- Candidate workflow: `h4eX4E067KXzZeyr`
- Candidate version: `dc189cda-6051-4d68-9d6f-2fbb50230297`
- Execution: **3512**, manual, **n8n status success**
- Nodes: Manual Trigger + five Code nodes; inactive/unpublished; zero triggers; no credentials or external-I/O nodes.
- Fixture: one selected Service `SYNTH-T437-S1` has Price=250,000; trusted synthetic Business config supplies `price_currency_unit=تومان`; the request explicitly asks for the price of that named Service and the Service task mission explicitly requests Price.
- Actual Guard output:
  - Service Price claim retained exactly;
  - evidence remains attributed to `SYNTH-T437-S1.Price`;
  - `covered_requests=["price"]`, no unresolved requests;
  - answer remains complete;
  - `guard.status=passed`, including `configured_currency_applied_to_source_prices`.
- **Result: PASS by complete output review.**

## Combined conclusion

The targeted regression set now covers:
1. Product Price must not be rejected merely because a selected Service row used only for Availability/Duration lacks Price.
2. Product Price with missing Service Availability must preserve known Product Price and Service Duration while removing unsupported Availability.
3. A genuinely requested Service Price must still be validated and retained when the selected Service record contains Price.

This closes the specific cross-domain Price-scoping defect reproduced in T-434 for the tested fixtures. It does **not** prove every possible Gate 10 permutation or establish main-workflow integration.

## Integration boundary

- The patch remains candidate-only. Do not silently assume that the main `Response Guard` is updated.
- Before any integration, freshly read the main workflow/version and exact Guard source; compare the base source, snapshot the current node, and apply only the reviewed narrow patch if the owner-approved change path permits it.
- Keep `bale_crm 2` inactive/unpublished. No main execution, customer message, sender, Sheet/CRM/Customer_State/Conversation_Log/Qdrant write, HTTP call, or Product Indexer run occurred in these tests.


## Superseding integration update — 2026-10-31

The T-435 patch is no longer candidate-only: after fresh main readback and a full source diff, the exact reviewed narrow block was integrated into the inactive main `bale_crm 2` draft. Main Guard now matches this candidate source byte-for-byte (88,506 characters). The pre-integration Guard is backed up at `backups/bale_crm_2_response_guard_pre_T435_integration_2026-10-31.js`.

T-436 negative and T-437 explicit Service Price controls remain accepted. T-441 / Execution 3526 additionally passed 10/10 assertions through the current deterministic response projections and the exact integrated main Guard in a synthetic no-I/O harness. Main workflow was not executed or published. Full current integration/limitations: [Spec 99](99_RESPONSE_BUILDER_DRAFT_INTEGRATION_AND_ACCEPTANCE_2026-10-31.md).
