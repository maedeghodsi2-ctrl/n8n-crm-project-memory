# NEXT ACTION — T-274: answer a direct inventory question from a known source field

## Latest verified state

T-273 PASS, Execution 2586, 15/15. The unchanged T-124 envelope preserved source-backed `Price=89000` and `Inventory=4`; no currency unit was invented; the missing unit was explicitly disclosed; `price` remained covered and only `price_currency_unit` remained unresolved; answer was `partial` with Guard `review_required`. The broad incomplete-coverage caveat did not say the known numeric price itself was unverified.

Cleanup PASS: workflow `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `1fc849ae-b96e-4ab8-8176-2065dbac4e30`, updated `2026-10-15T10:23:55.885Z`; inactive/unpublished, zero triggers, 72 nodes / 91 edges, both TEMP nodes disabled, exact node/connection parity with T-272 baseline `ea8b6556-eeef-4436-85b4-4b0e77d76a38`. Four T-273 snapshots are stored under `backups/bale_crm_2_t273_*`.

## Objective — Answer System acceptance item 10 (inventory branch)

Build a synthetic fixture from the known product record `SYNTH-PROD-A3` with `Inventory=4`. Ask explicitly for its recorded inventory/available count. Keep it synthetic and route TEMP directly to Build Answer Context; disconnect Knowledge Builder and keep Response Guard outbound disconnected. Use a static source-backed record only; do not perform live lookups.

## Assertions

- Final answer explicitly gives the recorded inventory value `4` and attributes it to the supplied record.
- No unrelated price or currency claim; no conversion of a record count into a broader operational availability guarantee.
- If retrieval is deliberately marked partial, overall incompleteness remains disclosed without implying the present Inventory field is missing/unverified.
- `covered_requests` contains the inventory request; it is not left unresolved when `Inventory=4` exists in source.
- No live retrieval, CRM/Sheets/Qdrant write, integration or sender execution. Save full pretest and raw execution evidence; cleanup; verify exact graph parity with the T-273 clean baseline. If an assertion fails, record actual output before considering a single-variable fix.

After T-274, take the next item from `PROJECT_TASK_TRACKER.md`; do not expand into unapproved production actions.
