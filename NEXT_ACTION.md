# NEXT ACTION — T-268: controlled context-size reduction with answer-quality non-regression

## Latest verified state

T-267 PASS (Execution 2580), 20/20, extended the T-264 two-part test to four explicit fields across `workspace` and `course_session`. Output: `250000 تومان در ساعت`, `8 نفر` total room capacity, `7 نفر` open course seats, and `جمعه ۱۷:۰۰` start time. Each value appeared once, source IDs/fields were correctly attributed, Guard passed, and no live lookup/write ran.

Cleanup PASS: workflow `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `dfb0a9a2-563b-43ec-a2d5-0f118dab836d`, 72 nodes / 91 edges, inactive/unpublished, zero triggers, both TEMP nodes disabled, exact node/connection parity with T-266 clean snapshot. T-266 booking-capability Guard change remains intact. Full evidence is in the four `backups/bale_crm_2_t267_*` files.

## Objective — acceptance matrix item 13

Establish a **controlled before/after context-size comparison with a fixed synthetic multi-domain fixture**. Existing reports primarily use character-count proxies and do not fully establish answer-quality non-regression. First inspect the recorded T-2191/T-2200/T-2197/T-2212 optimization cases, current `Build Response Planning Context` and `Build Response Writer Context` inputs, and provider tokenUsage in recent executions. Select only one safe, reversible context field/representation to reduce, and explicitly protect evidence IDs/fields, all requested parts, unresolved requests, CRM-relevant memory and business capabilities. Reuse one fixed fixture and the same expected-output assertions before and after; no live retrieval, external writes or sender. Do not change a prompt until the baseline measurements and exact target field are proven.

## Procedure

1. Read current workflow and T-267 clean snapshot; require live version `dfb0a9a2-563b-43ec-a2d5-0f118dab836d`, inactive/unpublished, 72 nodes / 91 edges, TEMP disabled.
2. Retrieve exact historical context-reduction snapshots and current input item shapes/tokenUsage; calculate baseline prompt/input sizes and output-quality assertions from fixed evidence.
3. If a clearly redundant, nonessential context field is established, snapshot, reduce only that one field/representation, rerun the fixed synthetic answer fixture and compare size plus all response/evidence assertions. Otherwise record an audit-only block/partial result and do not make speculative edits.
4. Save raw evidence, cleanup, verify exact graph parity and retain the T-266 capability Guard. Update matrix only with what the comparison supports.
