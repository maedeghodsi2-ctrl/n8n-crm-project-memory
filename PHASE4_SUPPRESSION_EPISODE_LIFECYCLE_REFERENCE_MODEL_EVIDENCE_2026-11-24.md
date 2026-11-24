# Phase 4 — Suppression episode lifecycle reference model evidence — 2026-11-24

**Classification:** PASS — SYNTHETIC REFERENCE MODEL ONLY  
**Implementation state:** model and CI only; no PostgreSQL or n8n implementation.

## 1. GitHub Actions execution

- Workflow: `.github/workflows/phase4-suppression-episode-lifecycle-reference-model.yml`
- Model: `tests/phase4_suppression_episode_lifecycle_reference_model_v1.js`
- Model commit: `73b73bf0753bd5eba62d0b126ed06ff7a7ad72f6`
- Workflow run: **45325152176**
- Job: **138212848043**
- Head commit: `73b73bf0753bd5eba62d0b126ed06ff7a7ad72f6`
- Run conclusion: **success**
- Scenarios: **15/15 PASS**
- Assertions: **53 total, 0 failed**
- Run URL: https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/actions/runs/45325152176

A first CI run (45325049886) passed the initial 14/48 matrix. The second run is the accepted hardened revision and includes SE-15 plus stronger lifecycle-operation fingerprints; do not add both runs as cumulative cases.

## Latest cumulative reference-model CI snapshot — 2026-11-24

The latest unchanged model revision is run **45327626488**, job **138220909900**, success: **16/16 scenarios, 63 assertions, zero failures**.
- [Open latest model CI](https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/actions/runs/45327626488).
- This revision includes SE-16 exact Inbox ingress replay and BIGINT precision checks in addition to SE-01..SE-15.
- An intervening transient run failed because an old assertion still expected the former `inserted` outcome; the test fixture was corrected to expect `accepted_new`, and 45327626488 is the accepted result.
- A later SE-16 duplicate-registration experiment produced a non-authoritative 17/73 result and was removed. Do not report or combine it; the accepted model is 16/63.

## 2. Coverage

| Case | Verified model behavior |
|---|---|
| SE-01 | First STOP creates one active episode and one provider event |
| SE-02 | Same provider receive ID and exact source fingerprint is idempotent |
| SE-03 | New receive ID while active appends event, preserves first provenance/effective time and refreshes retention from the supplied approved test fixture |
| SE-04 | STOP after a separately authorized supersession creates a new episode; old episode remains superseded |
| SE-05 | Serialized/interleaved distinct STOP operations yield one active episode and two source events |
| SE-06 | Missing/unapproved retention policy or incomplete hold evaluation fails closed with no mutation |
| SE-07 | Active episode past retain-until remains blocked |
| SE-08 | Missing actor/evidence/policy/hold authorization blocks lifecycle transition |
| SE-09 | Generic STOP request cannot inject or overwrite lifecycle status |
| SE-10 | Exact lifecycle operation replay is idempotent |
| SE-11 | Same lifecycle operation ID with changed evidence, effective timestamp or authorization context is rejected |
| SE-12 | Reference API exposes no event-journal mutation/deletion operation |
| SE-13 | Business-scoped HMAC lookup does not cross-suppress another installation |
| SE-14 | Provider receive ID reused for a different logical token is rejected |
| SE-15 | Same provider receive tuple replayed with changed opaque line provenance is rejected |

## 3. Replay fingerprint contract

The hardened model requires exact provider replay identity to match:
- provider name + environment + receive ID;
- logical business/scope/channel/key-version/token;
- source endpoint;
- opaque destination-line reference;
- received timestamp.

The lifecycle operation fingerprint includes:
- episode ID and target status;
- authorization state;
- authenticated actor ID and class;
- reason and evidence reference;
- lifecycle policy and hold references/result;
- effective transition timestamp.

Conflicting reuse fails closed rather than returning a successful replay.

## 4. Evidence limits

This result proves only the deterministic behavior of a JavaScript in-memory reference model with a public synthetic test key and non-routable `+999` identifiers.

It does **not** prove:
- PostgreSQL partial unique-index enforcement, real transaction isolation, advisory-lock correctness, FK behavior, or concurrent transactions;
- immutable append-only behavior under database privileges or triggers;
- actual n8n Crypto v2 credential binding/runtime, credential encryption or recovery;
- approved retention duration/clock, legal holds, valid reactivation authority or owner authorization;
- live inbound resolver, Primary/JIT checks, Inbox processing, provider API or customer dispatch.

SE-05 is serialized/interleaved in-memory logic, **not** a live PostgreSQL concurrency test. SE-12 tests the reference API surface, **not** PostgreSQL grants. The policy dates/IDs are synthetic fixtures, not an owner retention policy.

## 5. Non-actions

- No n8n workflow or credential was created, bound, changed or executed.
- No PostgreSQL connection, table, row, DDL/DML, role or grant was accessed or changed by the model.
- No live mobile, customer row, raw message, production token, secret or provider endpoint was accessed.
- No SMS/customer send, workflow activation/publication, migration/cutover or Phase 1/Stage change occurred.

## 6. Next engineering gate

Translate the episode/event candidate into a reviewed SQL/privilege contract before any DDL:
1. partial unique active-episode index and provider-source idempotency uniqueness;
2. atomic locking/order and transaction/readback semantics for same-token STOP and same-receive replay;
3. event journal append-only enforcement and separate authorized lifecycle transition path;
4. column/function privileges so Runtime cannot directly alter lifecycle status and Audit remains read-only;
5. owner-approved retention/reactivation policy before retain-until calculation or status release;
6. isolated PostgreSQL integration/concurrency tests only after role credentials and explicit schema approval are ready.



## Hardened Inbox ingress replay model update — 2026-11-24

A later model revision added SE-16 for the existing Intake INSERT ... ON CONFLICT DO NOTHING gap:
- First minimized receipt is accepted once.
- Exact same provider/environment/Receive BIGINT and exact same approved minimized projection returns duplicate_noop.
- Same provider key with changed line reference (and by the same field-comparison rule, other accepted projection fields) returns review_required with changed field names only; it does not mutate the original receipt.
- Receive ID remains exact decimal text; PostgreSQL BIGINT maximum is accepted, JavaScript Number input and BIGINT overflow are rejected.
- Unknown/unapproved extra fields such as raw mobile are rejected.

Latest CI:
- Run **45326032272**, job **138215743458**, success.
- **16/16 scenarios, 62 assertions, zero failures**.
- [Open latest CI run](https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/actions/runs/45326032272).

Run 45325152176 (15/53) remains valid historical evidence for the preceding matrix but is superseded by the latest cumulative model revision. Do not add results from multiple runs together.

This remains a synthetic in-memory reference model. It does not test the actual PostgreSQL Intake function, database transaction, Inbox grants, or n8n execution.



## Immutable ingress projection refinement — latest CI — 2026-11-24

A follow-up review clarified that replay comparison must use immutable receipt-ingress fields only. Mutable processing state (processing_status, attempts, error code, claim token/owner/expiry, processed_at and updated timestamp) is excluded, because it changes after ingestion and must not make an exact provider replay appear conflicting.

The reference model was tightened:
- Ingress projection contains only approved immutable source, command, business/opaque-line, identity-provenance and optional token metadata.
- Unapproved fields such as rawMobile and processingStatus are rejected at this ingress function boundary.
- Exact replay remains duplicate_noop after a prior processing-state transition (the model stores the immutable projection separately from mutable row state).
- Conflicting immutable fields return review_required with field names only; the original projection is unchanged.

Latest GitHub Actions run:
- Run **45326275260**, job **138216510741** — success.
- **16/16 scenarios, 63 assertions, zero failures.**
- [Open latest CI run](https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/actions/runs/45326275260).

This run supersedes runs 45326032272 (16/62) and 45325152176 (15/53) for the latest model revision. Do not add results across runs.

Evidence remains synthetic in-memory only, not a real PostgreSQL ingress function, transaction, role/grant or n8n workflow test.



## Repeat confirmation and PostgreSQL storage smoke — 2026-11-24

The current model source was rerun unchanged after the preceding 16/63 acceptance:
- GitHub Actions run **45327626488**, job **138220909900** — success.
- Same source blob SHA at the run commit and current model: `ce0d4171bd94b806baa9f3e91932f2e2b35dbfcd`.
- **16/16 scenarios, 63 assertions, zero failures.**
- [Open repeat-confirmation run](https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/actions/runs/45327626488).

This is a repeat confirmation of the same model revision, **not an additional 16 scenarios or 63 new assertions**. The previous 16/63 run 45326275260 remains valid; do not aggregate the two.

A separate disposable PostgreSQL 17 storage-schema smoke then passed:
- Run **45327871708**, job **138221707616** — success.
- The two-session concurrency test observed exactly one active episode for the same logical key; the second INSERT was rejected by the partial unique active index.
- Runtime/Audit direct table privilege denials passed for the disposable roles; rollback readback showed zero residual episode rows and zero residual event rows.
- Detailed report: `PHASE4_SUPPRESSION_EPISODE_EVENT_PG17_DISPOSABLE_SCHEMA_SMOKE_EVIDENCE_2026-11-24.md`.
- [Open PostgreSQL 17 disposable run](https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/actions/runs/45327871708).

The PostgreSQL result is **storage/index/selected base-table privilege evidence only**. It does not execute a SECURITY DEFINER API function or atomically finalize Inbox+Episode+Event, and it does not validate actual Runtime/Audit network login, n8n, HMAC Crypto v2, retention, lifecycle authority or provider/customer dispatch.

