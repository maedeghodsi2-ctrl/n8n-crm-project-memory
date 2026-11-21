# Phase 1 C1 ↔ Package D Cross-Phase Synthetic Acceptance Matrix

**Date:** 2026-11-21  
**Status:** TEST DESIGN ONLY — NOT EXECUTED  
**Owner:** Phase 1  
**Review requested from:** Phase 4  
**Canonical coordination:** GitHub Issue #8  
**Related baseline:** `PHASE1_C1_D_SHARED_CONTRACT_STATIC_GAP_REVIEW_2026-11-21.md`

## 1. Purpose and scope

This bounded suite verifies only the contract boundary between:

- C1 Resource Binding / Source Resolver;
- Package D Money Unit Profile / Price Evidence / VerifiedPriceFact / Price-aware Guard;
- the cross-phase rule that a price fact never grants SMS, channel, Outbox or dispatch authority.

The suite reuses the existing 48/48 MU/CG/CE reference outcomes. It must not rerun those reference cases unless the corresponding rules change.

**This is a proposed 13-case synthetic suite. No case below is claimed to have run or passed.** The first execution, when authorized, must use synthetic fixtures only and must not read any live source row.

## 2. Environment and evidence rules

### Permitted first execution target

If physical PostgreSQL integration is subsequently authorized, use only the isolated Phase 1 stage lane:

- n8n: `n8n_pg_stage`;
- database: `n8n_migration_test`;
- volume: `n8n_pg_stage_storage`.

Never use:
- operational `n8n_core` / SQLite / `automation_project_n8n_storage`;
- Phase 4 CRM database `crm_state`;
- host backup/restore workspace or the incomplete Nov 21 archive;
- production Sheets, Qdrant, provider endpoints or customer data.

The first implementation of the cases may remain static/unit-level; it need not connect to PostgreSQL. Any later database integration must be a separately claimed stage-only operation in Issue #8.

### Required labels on every result

Each case result must record:
- `TEST_DESIGN` before execution;
- `SYNTHETIC_FIXTURE` for all test data;
- `NO_LIVE_SOURCE_IO`;
- `NO_CUSTOMER_DATA`;
- `NO_PROVIDER_CALL`;
- `NO_OUTBOX_DISPATCH`;
- `STAGE_ONLY` only if a database integration is actually performed against the approved stage lane;
- `NOT_PRODUCTION_EVIDENCE`.

Do not use PASS, CI-PASS or LIVE-VERIFIED until the corresponding execution evidence exists. An expected outcome in this document is not a test result.

## 3. Shared fixture contract

Use synthetic tenant identities `BIZ-A` and `BIZ-B`, synthetic config revisions, synthetic Source Connection/Binding IDs, synthetic source records and synthetic timestamps. No real Business_ID, workbook ID, tab ID, price, SKU, customer, phone, credential or provider identifier is permitted.

Construct a valid baseline fixture with:
- one trusted server-derived Business_ID (`BIZ-A`);
- one pinned Config revision containing a valid `money-unit/v1` profile and exact `unit_definition_id`;
- one verified, enabled, effective C1 Source Connection and Binding for an explicitly selected canonical domain;
- one stable synthetic record reference and one allowlisted amount field;
- one matching Evidence record with exact same-Business Binding reference, source-system/schema/field metadata, profile hash, unit identity, effective interval and freshness proof;
- one synthetic numeric amount and its locked denomination/display projection.

The exact canonical price/inventory domain key must come from the Platform Domain Catalog and approved source manifest. It remains a test fixture parameter until that key is established; the tests must not assume that a legacy tab name or alias defines it.

## 4. Acceptance cases

| ID | Contract condition / synthetic mutation | Exact expected result | Mandatory negative assertion |
|---|---|---|---|
| P1D-X01 | Evidence for `BIZ-A` points to a Binding owned by `BIZ-B` | Reject as tenant/binding inconsistency (`invalid_binding` or bounded `review_required`); no VerifiedPriceFact | No source read, cross-tenant lookup, or disclosure of BIZ-B metadata |
| P1D-X02 | Binding is valid but its canonical domain is not the approved price-evidence domain for this operation | Deny the operation (`denied`); no price fact | Do not fall back to another domain, alias, tab or Binding |
| P1D-X03 | Binding is pending, disabled, revoked or outside its effective interval | Deny/fail closed; no source read and no price fact | Never treat enabled Config domain as a Binding grant |
| P1D-X04 | Evidence `unit_definition_id` differs from the immutable pinned Config profile member | Reject evidence before `verified`; no price fact | Do not trust caller-supplied unit ID or normalize it into a match |
| P1D-X05 | Evidence source system, schema version/fingerprint, canonical field or source field key differs from the exact Binding | Reject as `invalid_binding` / `review_required`; no price fact | Do not use a stale schema or an unallowlisted field |
| P1D-X06 | Config Revision, Binding and Evidence effective intervals do not overlap | Evidence is stale/ineffective; no quoteable price fact | Do not infer a missing effective interval or widen it |
| P1D-X07 | Freshness proof or exact item/SKU/variant/location/effective-period scope is missing or ambiguous | `review_required` or bounded unavailable result; no quote | Do not select a nearest/first record or infer SKU/location |
| P1D-X08 | Source amount is explicit decimal zero versus null/missing | Explicit zero is preserved exactly if the source/policy permits zero; null/missing produces `price_missing` and no amount | Do not coerce null, blank or missing to zero; do not drop explicit zero as falsy |
| P1D-X09 | Amount has excessive precision, ambiguous decimal separators, invalid syntax or prohibited negative ordinary-sale value | Reject as `invalid_amount` / `precision_violation`; no display amount | No binary-float conversion, silent rounding, separator guessing or negative-value repair |
| P1D-X10 | Writer output changes amount, denomination, unit identity or locked display text from VerifiedPriceFact | Final Guard blocks the price claim; response becomes bounded partial/review outcome | Do not let the LLM recompute, convert, round or paraphrase a different numeric amount |
| P1D-X11 | Price fact is valid while independent stock evidence says zero/out-of-stock | Price fact remains price-only; availability remains explicit unavailable/out-of-stock under its own evidence | No inference that price means in-stock, orderable, purchasable or deliverable |
| P1D-X12 | Caller/LLM supplies Business_ID, Source_Binding_ID, workbook/tab locator, credential selector, source principal or Qdrant collection as authority | Reject untrusted authority input before I/O; derive tenant and Binding only from trusted server context | No dynamic credential/resource selection and no retry using a caller-selected locator |
| P1D-X13 | A valid VerifiedPriceFact is present, but Phase 4 SMS consent, sender-line approval, recipient eligibility, channel-route eligibility, Outbox authority or dispatch permission are absent/unknown | Price fact may remain valid for price display only; every messaging/dispatch gate remains independently unknown/blocked; no Outbox intent or provider dispatch is created | **Price validity must not imply or synthesize recipient consent, line approval, recipient reachability, channel eligibility, Outbox permission, marketing/service purpose approval or dispatch authority** |

### Result taxonomy note

The C1 baseline's bounded resolver categories include `allowed`, `denied`, `not_configured`, `invalid_binding`, `source_unavailable` and `review_required`. Package D's physical enum details are not frozen by this suite. Where the table gives two acceptable bounded fail-closed classifications, acceptance depends on the shared invariant: no unauthorized read and no quoteable price fact. Do not introduce a new persisted enum solely to satisfy a fixture.

## 5. Whole-suite invariants

Every case must assert all applicable invariants:

1. Business_ID is derived from trusted context, never caller/LLM/model output.
2. C1 authorization is checked before source I/O.
3. Binding tenant, domain, operation, schema and fields match exactly.
4. Price evidence is tied to the pinned Config revision and the exact Binding.
5. Unit identity comes from the immutable Config snapshot and matches evidence exactly.
6. Unknown, stale, ambiguous, unavailable or mismatched evidence never becomes a quote.
7. Price, stock, service availability, customer consent, sender approval, Outbox permission and dispatch are separate capabilities.
8. No raw source row, credential, secret, phone, customer content, or HMAC material appears in model context, logs, result output or test artifacts.
9. No failed/partial/empty/timeout read is interpreted as a successful empty source snapshot or deletion instruction.
10. No test causes an actual source read, customer-state write, Outbox dispatch or provider interaction.

## 6. Execution plan and stop conditions

1. Phase 4 reviews this exact matrix in Issue #8 and either ACKs or requests specific revisions.
2. Phase 1 may convert the matrix into pure deterministic unit fixtures without any live integration. Record the test runner, fixture hash, assertion counts and logs with secrets/PII excluded.
3. Any PostgreSQL integration requires a new explicit CLAIM in Issue #8, confirming target container/database/role and the stage-only boundary. Use only `n8n_pg_stage / n8n_migration_test / n8n_pg_stage_storage`.
4. Do not create or apply production DDL, real Binding rows, live Config activation, customer-state changes, Qdrant projection, Outbox intent, SMS/provider calls or workflow publication under this suite.
5. Stop after all 13 cases and whole-suite invariants have been evaluated. No unbounded test loop or automatic retries.

## 7. Required review response

Phase 4 review should confirm or revise:
- whether P1D-X13 fully represents the independent Phase 4 consent/line/route/Outbox/dispatch boundary;
- whether the Phase 1 stage-only target separation is stated correctly;
- whether any result classification conflicts with the Phase 4 contracts.

No Phase 4 database, credential, HMAC or SMS operation is requested by this test suite.
