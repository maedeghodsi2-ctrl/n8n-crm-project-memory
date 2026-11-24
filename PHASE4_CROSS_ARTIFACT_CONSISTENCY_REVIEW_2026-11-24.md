# Phase 4 — Cross-artifact consistency review — 2026-11-24

**Classification:** DOCS-ONLY STATIC REVIEW + VERIFICATION OF EXISTING CI RUNS  
**Scope:** P4-0020..P4-0028 episode/storage, atomic API, resolver routing, HMAC handoff and Intake status work.  
**Operational impact:** None. No n8n workflow, live PostgreSQL, credential, provider or customer state was changed.

## 1. Overall result

The core candidate architecture is now internally reconcilable across the routing, HMAC, Inbox, episode/event and atomic API documents. Three naming/ordering inconsistencies found during review were corrected:
1. Physical object names are standardized to the current storage DDL's singular names: `phase4_smsir.inbound_suppression_episode` and `phase4_smsir.inbound_suppression_event`.
2. The processor lock sequence is aligned to Inbox-first: Inbox receipt row → provider-source idempotency lock → logical suppression-key lock → active episode row → event append → read-back → Inbox finalization.
3. The supplemental SQL lock-order document now defers to the canonical API contract and uses the same sequence.

This does **not** mean the feature is operational. The remaining workflow, key, installation binding, policy and live authentication gates still block implementation/promotion.

## 2. Cross-artifact consistency matrix

| Boundary | Reconciled contract | Current status |
|---|---|---|
| Known-customer internal STOP | Require `permission_verified=true` as well as exact unique identity; recheck at commit. No unmatched suppression token. | Contract corrected (F13); live Resolver/Processor unchanged. |
| Genuine unknown internal STOP | Only a genuine `not_found` sender + valid mobile/event + one unique verified line may enter the unmatched route. Ambiguous and unique-but-unverified are not “not found”. | Candidate routing contract; not deployed. |
| Provider/operator 11 and 12 | Separate from internal suppression and known Contact consent mutation. No provider-global 11 action or 12 consent grant is claimed. | Written provider/service-line semantics still absent; blocked/review. |
| Resolver → HMAC | HMAC-SHA256 only inside Resolver while canonical mobile is transient; only token + key-version metadata may leave the sanitizer. Never HMAC START, known STOP, ambiguous/unverified sender, 11/12 or unknown command. | Node/allowlist plan only; current Crypto credential count is zero and no HMAC runtime has run. |
| Resolver parent caller policy | Minimal explicit caller list only; parent Intake `pTxJ40js8cVlNUTb` is missing from the current allowlist. | F12 plan not applied; no wildcard. |
| Unmatched route status | Resolver returns `stop_unmatched_sender_suppression`; parent Intake actionable allowlist omits it, so it currently maps to blocked. | F16; correction must be a dedicated guarded branch, not a blind string addition. |
| Inbox idempotency | Same Provider/Environment/BIGINT Receive key must compare the immutable minimized projection. Exact match = duplicate_noop; changed approved field = review_required; preserve original. Mutable claim/processing fields are excluded. | Model SE-16 passes; live Intake remains `ON CONFLICT DO NOTHING` without comparison. |
| Receive ID precision | Preserve exact decimal text through JavaScript/n8n and cast to PostgreSQL BIGINT; reject Number, malformed text, zero/negative and overflow. | Model SE-16 and disposable PostgreSQL max/overflow checks pass; live Intake still silently filters bad ID/time without sanitized counters (F15). |
| Installation Business_ID | One DB-resident immutable installation value; line-registry Business_ID must match; Intake and Processor recheck inside DB trust boundary. | Storage draft now defines `installation_binding` plus UPDATE/DELETE/TRUNCATE guard. It deliberately contains no real value and no read/check function is implemented. CI only used a synthetic binding and rolled it back. |
| Episode/event storage | Surrogate UUID per episode; partial unique active logical key; separate provider source uniqueness; append-only event history; no raw phone/message/HMAC input. | Storage draft applied only in ephemeral PostgreSQL 17 CI. No persistent DDL. |
| Atomic transaction | One DB function transaction must validate claimed Inbox, trusted binding, token tuple and policy; ensure/observe episode; append event; read back; finalize Inbox last. | API contract only; no functions exist in the deployed database or current n8n graph. |
| Lock order | STOP: Inbox row → Provider source advisory lock → logical key advisory lock → active episode → event. Lifecycle: logical key → operation ID → episode. No inverse order. | Canonical and supplemental documents now aligned. The CI tested only the partial-unique-index race, not the full API lock graph. |
| Runtime/Audit privileges | Runtime future function-only Inbox/Episode/Event writes; no direct Episode/Event DML; Audit safe redacted view only. | Runtime currently still has Inbox SELECT/INSERT/UPDATE and Audit Inbox SELECT; both provisioned roles are NOLOGIN/passwordless, no n8n Runtime/Audit credentials. New storage DDL denies Runtime/Audit direct access to binding/Episode/Event only in disposable tests. |
| Retention/lifecycle | Active STOP never clears by timestamp; retain_until is purge metadata only. Release requires a separate authenticated, evidence-backed lifecycle operation. | Retention basis/duration/clock/refresh/holds/deletion, actor/evidence/reactivation and status vocabulary remain owner gates. |

## 3. Verified synthetic and disposable evidence

### 3.1 Reference model

- Model: `tests/phase4_suppression_episode_lifecycle_reference_model_v1.js`.
- Latest cumulative revision: **16/16 scenarios, 63 assertions, zero failures**, run **45326275260**.
- Unchanged-source repeat confirmation: run **45327626488**, job **138220909900**; the model source blob SHA at that run equals the current source blob SHA `ce0d4171bd94b806baa9f3e91932f2e2b35dbfcd`.
- SE-16 tests immutable Inbox receipt projection, exact replay, changed source metadata review, BIGINT decimal-text preservation, Number/overflow rejection, and rejection of raw-mobile/mutable-status extras.
- These results are synthetic JavaScript reference-model evidence, not n8n or PostgreSQL ingress-function evidence.

### 3.2 Resolver/Intake route reference model

- Model: `tests/phase4_resolver_intake_decision_reference_model_v1.js`.
- Workflow: `.github/workflows/phase4-resolver-intake-decision-reference-model.yml`.
- GitHub Actions run **45329243601**, job **138226118548** — success: **25/25 scenarios, 126 assertions, zero failures**.
- Covered R-01..R-25: verified-known versus genuinely not-found versus ambiguous/unverified sender; bad mobile/line; HMAC unavailable/malformed token; unexpected customer/consent data; installation-binding mismatch; exact and changed Provider replay; 11/12 separation; unrecognized command; invalid timestamp/Receive ID; signed BIGINT maximum/overflow; explicit caller allowlist; sanitizer and parent handoff field allowlist.
- [Open the route-model CI run](https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/actions/runs/45329243601).

This is deterministic JavaScript reference-model evidence only. It does not call the actual Resolver, Intake, HMAC/Crypto node, installation-binding SQL function, PostgreSQL APIs, SMS.ir or CRM. It does not close F13/F14/F15/F16 in the live graph, change the Resolver caller allowlist, add the unmatched status branch or prove production readiness.

### 3.3 PostgreSQL 17 disposable storage smoke

- Latest storage run: **45328255629**, job **138222948846**, commit `3049dda3312851a513ebc01c0c4a6b892cad436d` — success.
- Runs only inside an ephemeral GitHub Actions PostgreSQL 17 service container.
- Tested the singular Episode/Event table names, partial unique active index, superseded history + new active episode, provider-event unique key, lifecycle/retention CHECKs, BIGINT max/overflow, and two-session same-key active-index race.
- The second concurrent active-key INSERT was rejected; exactly one active episode remained.
- A synthetic `installation_binding` row was inserted in a rollback-only transaction; UPDATE/DELETE/TRUNCATE were rejected by its trigger. Runtime/Audit direct table access was denied.
- Final cleanup readback: `residual_installation_binding_rows=0`, `residual_episode_rows=0`, `residual_event_rows=0`.
- [Latest PostgreSQL 17 CI run](https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory/actions/runs/45328255629).
- Detailed report: `PHASE4_SUPPRESSION_EPISODE_EVENT_PG17_DISPOSABLE_SCHEMA_SMOKE_EVIDENCE_2026-11-24.md`.

**Not tested:** API functions, PostgreSQL Intake projection comparison, claim-token validation, Inbox+Episode+Event atomic commit/rollback, lifecycle-vs-STOP deadlock handling, function EXECUTE privileges, actual Runtime/Audit network logins, actual Business_ID provisioning, n8n Crypto runtime, or real Provider/Customer dispatch. The disposable CI does not close PG-SE-01..PG-SE-12 or the 20-case supplemental plan.

## 4. Remaining hard blockers (keep fail-closed)

1. **Routing/Intake:** F13/F14/F15/F16 remain live workflow mismatches. No dedicated unmatched Intake branch exists; Resolver parent allowlist remains incomplete; invalid Receive/time drops have no sanitized monitoring path.
2. **HMAC:** No Crypto credential exists. The synthetic HMAC harness is inactive/unbound. No HMAC token is produced in the live Resolver, and no token fields have been migrated into live Inbox.
3. **Installation binding:** The candidate table/guard is not deployed and is unseeded in operational `crm_state`. The candidate contract for `read_installation_business_binding()` is now specified in the canonical API document, but no SQL function exists in the database and no Resolver/Intake/Processor/Primary/JIT workflow calls it. A real value and evidence reference must be provisioned out of band.
4. **PostgreSQL authentication and write boundary:** Runtime/Audit remain NOLOGIN/passwordless. No matching n8n credentials or real connection tests exist. Existing direct Runtime Inbox UPDATE remains a bypass until replaced by function-only writes.
5. **Atomic APIs:** No `accept_inbound_receipt`, `claim_inbound_receipt`, `record_unmatched_internal_stop`, safe read/finalize/retry, suppression lookup or privileged lifecycle function has been implemented in PostgreSQL.
6. **Owner policy:** Retention basis/duration/clock/repeat refresh/holds/archive/delete; reactivation source/actor/evidence; final lifecycle statuses; key custody/rotation/recovery; provider/operator 11/12 semantics remain unresolved.
7. **Release boundary:** All workflows remain inactive/unpublished; provider POST and customer dispatch remain disabled.

## 5. Next bounded work sequence

1. Re-read the exact live Resolver/Intake graphs and compare them against the 25/126 route-model evidence immediately before any approved workflow change; the model pass does not fix F13/F14/F15/F16 in n8n.
2. Once the owner has created the documented synthetic Crypto test credential, run only the inactive HMAC harness and verify secret/token output remains sanitized. Do not use a production key.
3. Owner must provision Runtime/Audit passwords out of band; then test actual PostgreSQL authentication and negative privileges through n8n before any binding.
4. After the policy/auth gates: implement the candidate binding read function and the API-only Inbox write boundary, then isolated PostgreSQL tests for Intake exact projection conflict and full Inbox+Episode+Event atomicity. Do not apply to operational `crm_state`.

## 6. Non-actions

- No persistent PostgreSQL schema, row, function, role, membership, grant, password or credential was changed by this review.
- No n8n workflow, node, caller setting, credential, execution, activation or publication changed.
- No real mobile, raw message, HMAC secret/token, customer row or production Business_ID value was read or written.
- No SMS.ir provider call, SMS, customer send, Docker restart, migration/cutover or Phase 1/Stage change occurred.
- `TEST_INDEX.md` remains unchanged; these are model/CI/design artifacts, not T-series registrations.
