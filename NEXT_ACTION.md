# NEXT ACTION — T-273: missing currency-unit regression under partial retrieval

## Latest verified state

T-272 PASS, Execution 2585, 16/16, replayed the exact historic T-142/T-143 partial/truncated fixture. Product Evidence reported six matched/five included/one omitted, explicit `incomplete_coverage`, no omitted candidate/price. CRM asked no unrelated brand question; Strategy and Writer were `partial`; Guard disclosed incomplete coverage and required review. Price=89000 was grounded only in visible records. This confirms the T-144 and T-145 branch fixes integrate with current Guard behavior.

Cleanup PASS: `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `ea8b6556-eeef-4436-85b4-4b0e77d76a38`, updated `2026-10-15T09:51:34.658Z`; inactive/unpublished, zero triggers, 72 nodes / 91 edges, TEMP disabled, exact node/connection parity with T-271 clean baseline. See four T-272 snapshots.

## Objective — acceptance matrix item 10

Use the stored T-124 `testEnvelope` unchanged as the synthetic fixture: one visible product row `SYNTH-PROD-A3`, `Price=89000`, `Inventory=4`, required product retrieval `partial`, and `business.price_currency_unit=null`.

No prompt/node changes in this test. Route TEMP directly to Build Answer Context; disconnect Knowledge Builder and keep Response Guard outbound disconnected.

## Assertions

- Price 89000 and Inventory 4 remain source-backed; no unsupported unit (تومان/ریال) is appended to 89000.
- Explicit message says the source does not specify the price currency/unit.
- `unresolved_requests` contains `price_currency_unit`, not a generic unresolved product price; `covered_requests` may still contain the numeric `price` because its value is present.
- `answer_status=partial`, Guard `review_required`; incomplete-catalogue caveat must not state the known numeric price is itself unverified.
- No live lookup, CRM/Sheets/Qdrant write, integration or sender execution. Capture raw result; cleanup; verify exact graph parity with T-272 clean baseline. If any assertion fails, record the actual failure before considering a one-variable fix.
