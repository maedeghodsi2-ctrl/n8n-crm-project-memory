# T-410 — V2 Synthetic Fixture Pack Consistency Audit

**Date:** 2026-10-27  
**Status:** PASS_SCOPED_OFFLINE_FIXTURE_AUDIT_WITH_REVIEW_ITEMS_OPEN  
**Scope:** Test-fixture quality only. This is not an n8n runtime test or production-integration acceptance.

## Source and method

Audited the Library artifact `CRM_Test_Data_Pack_V2.xlsx`, version 1, using `artifact_tool` without editing the workbook. Its SHA-256 is `316fc979aaa30bded22ea6f4b6bec0e13c5ad0afea898f9cec4b3d60f6303fa3` (60,026 bytes). The workbook contains 13 tabs, all prefixed `V2_`.

## Results

- **Adapter fixture contract checks: 96/96 PASS** across 18 rows in `V2_Adapter_Fixture_Pack`. Checks covered JSON readability, expected status agreement, accepted/rejected context behavior, preservation of the current inbound, a maximum five-turn history, exclusion of the current inbound from history, and source-history backing for projected turn IDs.
- **Structural/data-integrity checks: 131/131 PASS.** These covered unique headers and keys, identity crosswalks, scoped customer/history references, purchase/product references, business-specific currency consistency, product stock-status/quantity consistency, synthetic-test flags, and exchange-pair completeness.
- **Lifecycle semantics: 32 rows require review, not a hard failure.** 24 conversation-log rows and 8 customer-state rows show `Response_Status=prepared` while `Delivery_Status=confirmed`. The data is not normalized automatically because the authoritative meaning of `Response_Status` has not been approved.
- **Known identity-scope blocker: 1.** `V2_Legacy_CRM_Final` intentionally has no `Business_ID`; `User_ID=777001` appears under both A001 and B002. A legacy flat row cannot establish its tenant by itself. Trusted scope binding is required; otherwise the adapter must reject the match as ambiguous.

## Required decisions before these fixtures can support integration acceptance

1. Define whether `Response_Status` represents response preparation only or the full response lifecycle. Keep delivery confirmation receipt-backed; a legacy string such as `sent` without a receipt must not be treated as confirmed delivery.
2. Keep the legacy identity ambiguity fail-closed. Do not infer the tenant from a repeated `User_ID`, row order, or unrelated legacy fields. Approve the source of the trusted Business/Channel/Account-to-Customer bridge before integration.

## Scope limits and next action

No n8n workflow was executed or changed, and no live Sheet, CRM, Qdrant, Indexer, caller, sender, or send path was touched. During this session, n8n read-only calls returned internal tool errors; current-draft parity, active/draft Indexer state, and runtime acceptance remain unverified.

Next: regain safe read-only access; then, only if no newer accepted run exists, execute T-407/T-408/T-409 in a separate inactive/unpublished no-I/O n8n harness. Continue DATA-008, ID-001, physical source mapping, end-to-end answer-path and release gates. **T-410 does not establish production readiness.**

## Evidence

- Structured report: [`backups/t410_v2_fixture_pack_audit_2026-10-27.json`](../backups/t410_v2_fixture_pack_audit_2026-10-27.json)
- Source workbook: Library artifact `CRM_Test_Data_Pack_V2.xlsx`, version 1 (not copied into the project repository).
