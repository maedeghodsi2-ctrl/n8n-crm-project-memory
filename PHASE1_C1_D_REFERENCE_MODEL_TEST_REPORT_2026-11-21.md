# Phase 1 — C1↔D Contract Reference-Model Test Report

**Date:** 2026-11-21  
**Operation IDs:** COORD-2026-11-21-P1-004 / P1-005 / P1-006 / P1-007  
**Evidence classification:** CI-EXECUTION-VERIFIED / SYNTHETIC-REFERENCE-MODEL / NOT_PRODUCTION_EVIDENCE  
**Status:** PASS_REFERENCE_MODEL_ONLY

## 1. Latest verified execution

The revised checked-in Node.js reference-model script was executed by the dedicated GitHub Actions workflow:

- Workflow: **P1D C1-D Reference Model (No I/O)**
- Run ID: **44889312059**
- Run URL: https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/actions/runs/44889312059
- Job ID: **136801429451** — Synthetic reference-model assertions
- Commit: **4ad7fb22ff9db4311eda4178b5def9bfd395ee06**
- Runtime setup: Node.js 22
- Run conclusion: **success**
- The fetched job log contains all 13 matrix case IDs and the aggregate values below.
- This run supersedes the earlier, smaller reference-model run 44889161324.

| Measure | Verified result |
|---|---:|
| Matrix case IDs represented | 13 / 13 |
| Synthetic scenarios | 31 / 31 passed |
| Assertions | 167 / 167 passed |
| Failed scenarios | 0 |
| Failed assertions | 0 |
| Provider / Outbox actions | 0 |

Fixture payload SHA-256 emitted by the executed script:
`ca3a37bfeddfc22926610249f75b28871336a2e1a0aeed505755698298a1c643`

## 2. Phase 4 review revisions addressed

All three revisions requested in Phase 4 review comment 7060509944 have been incorporated and observed in the CI log:

1. **P1D-X03 — actual Binding expiry:** added a fixed trusted `trusted_as_of` timestamp. The negative fixture places Binding, Config and Evidence in mutually overlapping windows that are all in the past relative to that timestamp. This isolates expiry-at-evaluation from mere interval non-overlap.
2. **P1D-X07 — effective-period item scope:** added `effective_period` to both requested and evidence scope. Added separate missing, mismatched and ambiguous effective-period scenarios.
3. **P1D-X10 — Writer field checks:** added four independent mutations for amount, unit_definition_id, denomination_display and locked_display. Each is independently rejected by the reference model.

Focused scenarios observed in the executed log:
- `binding_expired_with_overlapping_past_windows`
- `effective_period_scope_missing`
- `effective_period_scope_mismatch`
- `effective_period_scope_ambiguous`
- `writer_changes_amount_only`
- `writer_changes_unit_definition_id_only`
- `writer_changes_denomination_display_only`
- `writer_changes_locked_display_only`

## 3. Case coverage

| Matrix case | Synthetic scenarios | Assertions | Result |
|---|---:|---:|---|
| P1D-X01 — tenant / Binding mismatch | 1 | 5/5 | PASS (reference model) |
| P1D-X02 — wrong canonical domain | 1 | 5/5 | PASS (reference model) |
| P1D-X03 — pending / disabled / revoked / expired Binding | 4 | 20/20 | PASS (reference model) |
| P1D-X04 — pinned Money Unit identity mismatch | 1 | 5/5 | PASS (reference model) |
| P1D-X05 — source / schema / field provenance mismatch | 3 | 15/15 | PASS (reference model) |
| P1D-X06 — non-overlapping effective intervals | 1 | 5/5 | PASS (reference model) |
| P1D-X07 — freshness / SKU / variant / location / effective-period scope | 6 | 30/30 | PASS (reference model) |
| P1D-X08 — explicit zero vs null / missing amount | 3 | 16/16 | PASS (reference model) |
| P1D-X09 — decimal syntax / precision / negative amount | 4 | 20/20 | PASS (reference model) |
| P1D-X10 — Writer alters each locked price projection field | 4 | 24/24 | PASS (reference model) |
| P1D-X11 — valid price with out-of-stock status | 1 | 8/8 | PASS (reference model) |
| P1D-X12 — caller/model attempts to supply resource authority | 1 | 5/5 | PASS (reference model) |
| P1D-X13 — price fact does not grant SMS / Outbox / dispatch authority | 1 | 9/9 | PASS (reference model) |

## 4. Key negative assertions

- Invalid or mismatched tenant, Binding, domain, source provenance, Money Unit identity, effective interval, freshness or item scope creates no quoteable price fact in the tested model.
- Expired Binding is rejected even when Binding, Config and Evidence intervals overlap each other, because the common interval is already past at the trusted evaluation time.
- Missing, mismatched or ambiguous effective-period scope cannot produce a quoteable price fact.
- Null or missing amount is not coerced to zero; explicit textual zero is preserved.
- Decimal values are handled as text; this model rejects ambiguous separators, excessive precision, exponent syntax and negative ordinary-sale amounts.
- Each individual Writer field mutation (amount, unit_definition_id, denomination_display or locked_display) independently blocks the price claim.
- Valid price evidence does not turn an out-of-stock item into an orderable/purchasable item.
- Caller/model-provided tenant, Binding, workbook, tab, credential, source-principal or Qdrant locators are rejected as untrusted authority inputs.
- P1D-X13 preserves the valid price fact while all messaging permissions remain unknown/blocked; the model creates no Outbox intent and attempts no provider dispatch.

## 5. Reproducibility

Run from repository root:

    node tests/p1d_c1_d_contract_reference_model_v1.js

The same command is executed by the dedicated GitHub Actions workflow:
`.github/workflows/p1d-c1-d-reference-model-validation.yml`

The CI job uses repository checkout and Node.js 22 only. It has no PostgreSQL service and contains no n8n, source, Sheets, Qdrant, credential, Outbox or provider step.

## 6. Evidence boundary and limitations

All fixtures use synthetic tenant identifiers (BIZ-A, BIZ-B), synthetic Binding/Config/source references and synthetic amounts. No real business source or customer data was used.

Explicitly not performed:

- no n8n workflow read, edit, execution, activation or publication;
- no PostgreSQL connection, DDL, DML, migration, role or credential change;
- no Docker, host, volume, backup or restore operation;
- no Google Sheets/source read, Qdrant access or write;
- no SMS.ir, provider, sender, Outbox or dispatch operation;
- no LLM/model execution.

Production canonical domain key and source-field mapping remain dependent on the Platform Domain Catalog and the owner-approved source manifest. Freshness thresholds and production item-scope fields are also still open. This reference model does not close the C1 source-owner/read-permission gate, does not prove any live adapter implementation and does not authorize PostgreSQL integration. Any later PostgreSQL test requires a new explicit CLAIM and the separate Phase 1 stage lane only: n8n_pg_stage / n8n_migration_test / n8n_pg_stage_storage.

**Conclusion:** the pure reference model passed its revised dedicated CI execution (31 scenarios / 167 assertions). The implementation acceptance suite remains 0/13 until the actual deterministic adapter/Guard exists and is separately tested.
