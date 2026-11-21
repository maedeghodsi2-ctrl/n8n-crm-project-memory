# Phase 1 — C1↔D Contract Reference-Model Test Report

**Date:** 2026-11-21  
**Operation IDs:** COORD-2026-11-21-P1-004 / P1-005 / P1-006  
**Evidence classification:** CI-EXECUTION-VERIFIED / SYNTHETIC-REFERENCE-MODEL / NOT_PRODUCTION_EVIDENCE  
**Status:** PASS_REFERENCE_MODEL_ONLY

## 1. Verified execution result

The checked-in Node.js reference-model script was executed by the dedicated GitHub Actions workflow:

- Workflow: **P1D C1-D Reference Model (No I/O)**
- Run ID: **44889161324**
- Run URL: https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/actions/runs/44889161324
- Job ID: **136800967983** — Synthetic reference-model assertions
- Commit: `514ea62a25f43c4dc4a78c733f0c46f9c13ee68f`
- Runtime setup: Node.js 22
- Run conclusion: **success**
- The fetched job log contains all 13 matrix case IDs and the aggregate values below.

| Measure | Verified result |
|---|---:|
| Matrix case IDs represented | 13 / 13 |
| Synthetic scenarios | 25 / 25 passed |
| Assertions | 134 / 134 passed |
| Failed scenarios | 0 |
| Failed assertions | 0 |
| Provider / Outbox actions | 0 |

Fixture payload SHA-256 emitted by the executed script:
`a4188953e8078b4d708384ac8e448060b43974320536807d4fbfff655276c455`

## 2. Test classification — important limitation

This is a **reference-model result only**. The script encodes the intended contract decisions using synthetic fixtures. It does not import, call or verify an implemented C1 resolver, Package D evidence adapter, n8n workflow or final production Guard.

The original acceptance matrix therefore remains **TEST DESIGN ONLY — 0/13 implementation cases executed**. Do not interpret this reference-model CI run as implementation acceptance or a production-readiness result.

## 3. Case coverage

| Matrix case | Synthetic scenarios | Assertions | Result |
|---|---:|---:|---|
| P1D-X01 — tenant / Binding mismatch | 1 | 5/5 | PASS (reference model) |
| P1D-X02 — wrong canonical domain | 1 | 5/5 | PASS (reference model) |
| P1D-X03 — pending / disabled / revoked / expired Binding | 4 | 20/20 | PASS (reference model) |
| P1D-X04 — pinned Money Unit identity mismatch | 1 | 5/5 | PASS (reference model) |
| P1D-X05 — source / schema / field provenance mismatch | 3 | 15/15 | PASS (reference model) |
| P1D-X06 — non-overlapping effective intervals | 1 | 5/5 | PASS (reference model) |
| P1D-X07 — missing freshness / incomplete item scope | 3 | 15/15 | PASS (reference model) |
| P1D-X08 — explicit zero vs null / missing amount | 3 | 16/16 | PASS (reference model) |
| P1D-X09 — decimal syntax / precision / negative amount | 4 | 20/20 | PASS (reference model) |
| P1D-X10 — Writer alters locked price projection | 1 | 6/6 | PASS (reference model) |
| P1D-X11 — valid price with out-of-stock status | 1 | 8/8 | PASS (reference model) |
| P1D-X12 — caller/model attempts to supply resource authority | 1 | 5/5 | PASS (reference model) |
| P1D-X13 — price fact does not grant SMS / Outbox / dispatch authority | 1 | 9/9 | PASS (reference model) |

## 4. Key negative assertions

- Invalid or mismatched tenant, Binding, domain, source provenance, Money Unit identity, effective interval, freshness or item scope creates no quoteable price fact in the tested model.
- Null or missing amount is not coerced to zero; explicit textual zero is preserved.
- Decimal values are handled as text; this model rejects ambiguous separators, excessive precision, exponent syntax and negative ordinary-sale amounts.
- A Writer output that changes the locked amount or denomination/display is blocked by the model's Guard projection.
- Valid price evidence does not turn an out-of-stock item into an orderable/purchasable item.
- Caller/model-provided tenant, Binding, workbook, tab, credential, source-principal or Qdrant locators are rejected as untrusted authority inputs.
- P1D-X13 preserves the valid price fact while all messaging permissions remain unknown/blocked; the model creates no Outbox intent and attempts no provider dispatch.

## 5. Reproducibility

Run from repository root:

    node tests/p1d_c1_d_contract_reference_model_v1.js

The same command is executed by the dedicated GitHub Actions workflow. The CI job uses only repository checkout and Node.js 22; it has no PostgreSQL service and contains no n8n, source, Sheets, Qdrant, credential, Outbox or provider step.

The workflow is defined in:
`.github/workflows/p1d-c1-d-reference-model-validation.yml`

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

**Conclusion:** the pure reference model passed its dedicated CI execution (25 scenarios / 134 assertions). The implementation acceptance suite remains 0/13 until the actual deterministic adapter/Guard exists and is separately tested.
