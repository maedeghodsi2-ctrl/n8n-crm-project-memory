# T-420 — T-419 Prompt/Output Fixture Matrix Integrity Audit

**Date:** 2026-10-28  
**Status:** PASS_SCOPED_FIXTURE_MATRIX_INTEGRITY  
**Result:** 15/15 checks PASS

## Scope and result

T-420 checked the planned fixture matrix only. It confirms the matrix contains 14 uniquely identified cases, each with a nonempty Persian message and an expected contract; it checks for critical cases covering multiple facts, separate entities in the same domain, mixed product/service requests, unsupported facts, ambiguous follow-up, greeting bypass, valid-empty semantics, retrieval failure, and comparison linkage.

**All 15/15 integrity checks passed.** T-419 remains `PLANNED_NOT_EXECUTED`; this result does not claim an LLM pass, response-quality pass, or n8n runtime pass.

## Evidence

- Planned matrix: [T-419 prompt/output fixture JSON](../backups/t419_request_part_prompt_output_fixtures_2026-10-28.json)
- Reproducible script: [tests/t420_request_part_fixture_matrix_validator.js](../tests/t420_request_part_fixture_matrix_validator.js)
- Structured report: [backups/t420_request_part_fixture_matrix_audit_2026-10-28.json](../backups/t420_request_part_fixture_matrix_audit_2026-10-28.json)

## Limits and next gate

The tests inspect fixture structure and expected fields only; no model was asked to produce assignments, no current n8n prompt was edited, and no workflow or external service ran. When n8n and approved provider access recover, execute the fixtures in an isolated test setup and grade actual output against expectations. Physical fact/alias configuration and DATA-008/ID-001 approvals remain prerequisites.
