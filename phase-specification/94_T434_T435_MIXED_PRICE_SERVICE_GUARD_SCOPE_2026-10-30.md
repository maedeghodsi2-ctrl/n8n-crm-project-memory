# T-434 / T-435 — Mixed Product Price + Service Fields: Current Guard Scope Reproduction and Candidate Fix

**Date:** 2026-10-30  
**Scope:** Gate 10 A5 cross-domain price/currency and selected-service field intersection  
**Main workflow under observation:** `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`, version `2876a51e-a8f6-4a2e-ac2a-15fab14e4f51`  
**Main workflow mutation:** none

## 1. Why this test was added

Spec 93 found that T-334–T-356 include Product-only Price/Inventory tests and several mixed Inventory+Service tests, but no accepted artifact for a mixed request that asks Product Price (with no configured currency unit) alongside Service Availability and Duration.

A six-node no-I/O candidate was created using the **exact current main Response Guard source** (87,261 characters) and deterministic context-shaped fixtures. Its Code/Manual Trigger topology contained no credentials, Groq, Sheets, CRM, Qdrant, HTTP, caller or sender nodes.

## 2. T-434 — exact current Guard reproduction

- Candidate: `GmrJ9z5XGYxiQtPQ`
- Version: `34b4ca3e-e1cd-4953-9123-96d69fd33770`
- Execution: **3509**, workflow status success; output review **FAIL_SCOPED_PRICE_SELECTION**.
- Fixture: one Product row `SYNTH-T434-P1` with `Price=1400000`; one selected Service row `SYNTH-T434-S1` with positive `Availability=موجود` and `Duration=30 دقیقه`, but no Service `Price`; request explicitly asked Product Price plus Service Availability and Duration.
- The exact current Guard removed the unsupported currency label and retained both Service facts, but returned both `price_currency_unit` **and an incorrect generic `price` unresolved item**. It also removed `price` from `covered_requests`, despite the Product Price value being present and cited.
- This is not accepted coverage. It reproduces a cross-domain scope defect in the current Guard.

### Root cause found in the exact current Guard source

The existing code builds `requestedPriceRows` by concatenating:

```js
const requestedPriceRows=[
  ...scopedRowsForAttribute(sourceProducts,"product",priceAttributePattern),
  ...scopedRowsForAttribute(sourceServices,"service",priceAttributePattern)
];
```

When no Service-specific Price clause names the Service row, `scopedRowsForAttribute` can fall back to IDs from all selected evidence. Because the Service row is selected for Availability/Duration, it is included in the Price completeness check. Its absent `Price` is incorrectly interpreted as a missing requested price, even though the price clause identifies the Product.

## 3. T-435 — narrow isolated candidate correction

- Candidate: `1XGBAUywtPtuyt96`
- Version: `6a470d0f-ed3b-455f-b04f-a1c09d3fc9ba`
- Execution: **3510**, workflow status success; output review **PASS_SCOPED_POSITIVE_CONTROL**.
- Six nodes (Manual Trigger + five Code nodes), inactive/unpublished, no credentials or external I/O.
- Uses the exact current Guard code plus a narrow candidate-only Price scope change:
  - Product Price rows continue to be scoped to Product requests.
  - Service Price rows are included when a request clause explicitly names the selected Service, or a Service task explicitly requests Price/Cost.
  - The selected single Service fallback remains available for a Service-only request when there is exactly one source row.
  - A Service row selected only for Availability/Duration is not treated as a Price request.
- Accepted output review:
  - Product Price `1,400,000` retained.
  - `تومان` removed and source-unit uncertainty disclosed; no currency guessed.
  - Service Availability and Duration retained from the selected Service row.
  - `covered_requests` retained `price`, `service_availability`, `service_duration`.
  - Only `price_currency_unit` remained unresolved; no false generic `price` unresolved item.
  - Answer `partial`, Guard `review_required`, as expected when the unit is absent.

This is **scoped positive-control evidence for the candidate patch**, not proof of all service-price phrasing or a main-workflow patch. The candidate was not promoted or installed in `bale_crm 2`.

## 4. T-436 — negative control candidate created, execution unconfirmed

- Candidate: `IwQkgqQhAqiAT0KU`
- Pre-run version: `f9331e79-c94f-4698-b4f9-7471db1853a7`
- Six nodes, Manual Trigger + Code only; pre-run readback confirmed inactive/unpublished, no credentials or external-I/O nodes.
- Fixture: Product Price present, currency unit absent; selected Service Duration present but Availability absent. Writer-shaped fixture intentionally claims the Service is available.
- Intended assertions: Guard removes the unsupported affirmative Availability claim, keeps the selected Service Duration and Product Price, marks `service_availability` and `price_currency_unit` unresolved, and does **not** add the generic `price` unresolved item.
- Execution attempt did not return an Execution ID. The n8n connection failed, then failed again after the required single five-second retry. **No execution status is confirmed; T-436 is NOT counted as PASS or FAIL.** Do not state that this negative control executed.

## 5. Current status and boundaries

- T-434: exact-current-Guard defect reproduced (scoped fail).
- T-435: candidate-only positive control passed by output inspection.
- T-436: candidate exists, execution unconfirmed due tool connection failure.
- Gate 10 A5 remains **PARTIAL**.
- The patch exists only in T-435/T-436 isolated candidates. No main graph node, prompt, version or connection was changed.
- The main workflow remains the last verified version `2876a51e-a8f6-4a2e-ac2a-15fab14e4f51`, inactive/unpublished, 72 nodes, activeVersionId null, triggerCount 0.
- No Sheet/Gemini audit was repeated; no live Sheet, CRM, Customer_State, Qdrant, HTTP, live child, Product Indexer, sender or customer-message I/O was performed.

## 6. Next actions

1. Once n8n read/execute connectivity is restored, run T-436 once and inspect the final Guard output. Do not count it before an Execution ID and node output exist.
2. Add one complementary service-price control: a Service-only request (one selected Service) or an explicitly named Service Price task, to confirm that real requested Service Price is still checked after the scope correction.
3. If both controls pass, retain the fix as a reviewed candidate. Do not automatically patch the main workflow; first compare current graph version/readback and complete the agreed release change review.
4. Preserve T-334–T-356 and T-433 accepted artifacts; do not rerun them unchanged.

