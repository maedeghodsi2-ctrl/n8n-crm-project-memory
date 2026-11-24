# Phase 4 — Inbound routing and HMAC handoff contract candidate — 2026-11-24

**Classification:** DOCS-ONLY DESIGN / LIVE METADATA REVIEW. NOT OWNER-APPROVED OR IMPLEMENTED.  
**Purpose:** Define a safe and explicit split between known-customer consent handling, unmatched internal STOP suppression, carrier/operator commands, and unrecognized input.

Related:
- `PHASE4_RESOLVER_DECISION_LOGIC_CORRECTION_CANDIDATE_2026-11-24.md`
- `PHASE4_HMAC_NODE_IO_AND_CALLER_ALLOWLIST_CHANGE_PLAN_2026-11-24.md`
- `database/functions/2026-11-24_phase4_suppression_episode_atomic_api_contract.md`
- `PHASE4_SUPPRESSION_LEDGER_LIFECYCLE_STATIC_GAP_REVIEW_2026-11-23.md`
- `PHASE4_SUPPRESSION_EPISODE_LIFECYCLE_REFERENCE_MODEL_EVIDENCE_2026-11-24.md`

## 1. Current graph observations

Read-only n8n metadata/code inspection of the following inactive workflows:
- Intake: `pTxJ40js8cVlNUTb` — `Phase 4 — SMS.ir Latest Inbound Intake (Manual / Locked)`;
- Resolver: `KVcYjDlzmSp90ebx` — `Phase 4 — SMS.ir Inbound Sender and Consent Resolver`;
- synthetic Processor: `FBj2RpyGHzu9bnmT`.

The current Resolver:
The current STOP route contains an additional validation gap: `Resolve Unique Inbound Sender Contact` computes `permission_verified` from the row's `Verified` and `Verification_Status` fields, but `Evaluate Inbound Command Eligibility` checks `sender_resolution.verified_identity` for the known STOP route. That latter flag only proves one row with Business_ID, Customer_ID and Recipient_Reference; it does not require `permission_verified=true`. The current Processor also requires exactly one matching Contact row but does not re-check its `Verified`/`Verification_Status` before the STOP mutation. A unique-but-unverified mapping must therefore be treated as a blocked/review state until its exact handling is owner-approved; it must not mutate CRM consent or be silently treated as a known verified customer.

- normalizes Iranian mobile formats and exact command text;
- resolves one verified inbound business line and yields an opaque `Provider_Line_Reference`;
- attempts exact sender matching against the business contact permission registry;
- routes a unique sender STOP to `stop_opt_out_candidate_ready`;
- routes a not-found sender STOP on a unique valid line to `stop_unmatched_sender_suppression`;
- routes ambiguous/missing/invalid line and invalid event cases to blocked statuses;
- for provider `11`, routes a distinct provider-stop branch; for `12`, leaves reactivation unverified and dispatch blocked;
- discards normalized mobile and does not currently emit an HMAC token or key version.

Current Intake copies the Resolver result into Inbox, setting sender/customer/consent/permission references to NULL when the sender is unmatched, and copies the opaque destination-line reference. However, its INSERT currently receives Business_ID from the Resolver's Data Table line row and uses `ON CONFLICT DO NOTHING`; it has no DB-resident immutable installation check or immutable provider-conflict comparison.

The synthetic Processor is customer/consent-bound and is not the unmatched-sender suppression worker. Do not extend its customer branch to implement unknown-sender STOP.

## 2. Required decision table

The following is the intended routing contract, aligned with the current resolver's candidate outputs. It is not an authorization to mutate or activate the graph.

| Normalized command / identity result | Required route | CRM/contact mutation | Suppression episode ledger |
|---|---|---|---|
| `stop_internal_opt_out` + unique verified sender/contact | Existing known-customer consent path; independently revalidate exact identity/permission evidence | Only the approved known-customer opt-out contract | No unknown-sender episode required |
| `stop_internal_opt_out` + sender not found + unique verified line + valid Iranian mobile | Dedicated unmatched internal STOP path | **None**; `customer_id=NULL`, no Consent/Contact lookup result is written | Yes; HMAC token + current approved key version; atomic Episode/Event/Inbox API |
| `stop_internal_opt_out` + exactly one contact candidate but `permission_verified=false` | Block/review; do not classify it as a verified known customer or as not-found | None; no Contact/Consent mutation | No automatic episode until owner defines this identity edge; block outbound while unresolved |
| `stop_internal_opt_out` + ambiguous sender | Fail closed / review | None | No episode is created from an ambiguous customer match |
| `stop_internal_opt_out` + missing, ambiguous, unverified or expired destination line | Block | None | No episode; installation scope cannot be established |
| Any command + invalid sender mobile / malformed event | Block as invalid | None | No token/episode |
| `carrier_stop_11` | Separate provider/operator 11 contract | No internal Consent grant or implicit CRM mutation | **Not** this internal STOP ledger unless owner/provider contract explicitly changes V1 boundary |
**Current graph mismatch:** Resolver labels mapped 11 as `apply_global_provider_suppression_and_block_dispatch`, but parent Intake treats `provider_stop_candidate` as actionable and sends it into the generic customer Processor; that Processor handles `carrier_stop_11` by mutating the matched Contact Consent flags. An unmapped 11 becomes `provider_stop_unmapped_sender`, which is not in the parent's actionable allowlist and is stored blocked. Neither branch currently implements an independent provider-global suppression ledger/API. No 11 behavior is approved for live use until SMS.ir/provider contract and an isolated state design settle this.

| `carrier_resubscribe_12` | Verification-required, dispatch remains blocked | No automatic consent grant | No automatic episode release |
| `start_opt_in` | Existing pre-consent invitation and evidence path | Only after explicit verified consent gates | Never treated as release of an internal STOP by timestamp |
| unrecognized / not classified | Record safe outcome only; no automatic customer mutation | None | None |

An ambiguous sender must never be collapsed into `not_found`. A missing or unverified destination line must not be treated as a valid business scope.

## 3. PII-minimized I/O boundary

### Stage A — Provider extraction (transient only)

May transiently read:
- mobile sender value;
- actual destination line number;
- raw command/message text;
- provider/environment/receive ID/source endpoint/received time.

These values exist only long enough to normalize and route. Raw message and actual sender/destination numbers must not enter Inbox, suppression tables, CRM sheets, execution logs or parent workflow output.

### Stage B — Canonicalization and line/sender resolution (Resolver child)

- Normalize the Iranian sender mobile to one canonical `+98...` value in memory.
- Normalize exact command text; only recognized exact `شروع`, `توقف`, `11`, `12` have their locked meanings.
- Resolve the exact destination line through one unique verified active line registry record.
- Return only an opaque `destination_line_reference`, never the actual provider line number.
- Resolve sender identity without converting ambiguous/missing results to a known customer.
- Determine unmatched internal STOP only when the sender is not found and the line/event/mobile checks are valid.

### Stage C — HMAC creation for unmatched internal STOP only

For the unmatched STOP branch, while canonical mobile is still transient inside the Resolver:
- invoke the approved n8n Crypto v2 HMAC-SHA256 operation using an independently managed key credential and fixed approved key version;
- use the frozen domain-separated canonical input contract; no raw phone or HMAC secret may enter SQL, a Code node, log or parent output;
- return only `recipient_token` (lowercase 64-hex) and `key_version` to the narrow Intake handoff;
- discard canonical mobile immediately after the HMAC node;
- do not create a token for unrelated commands unless a separate approved requirement exists.

The HMAC step must not silently fall back to a raw hash, a different key version, a missing key or a token from another installation. Any Crypto/key error means unavailable/blocked and no suppression Inbox completion.

### Stage D — Parent Intake handoff

For an unmatched internal STOP, permitted output fields are limited to:
- provider name/environment/receive ID/source endpoint/received timestamp;
- fixed command code `stop_internal_opt_out`;
- validated installation Business_ID only after the DB binding check;
- opaque destination-line reference;
- HMAC token + key version;
- processing state/error codes.

The following fields must be NULL/absent:
- `customer_id`;
- `sender_reference` when it represents a known contact reference;
- `consent_record_id`;
- `permission_source_system`;
- `permission_source_record_id`.

Never include raw/canonical mobile, destination line number, command text, raw message body, HMAC input, key secret or unrelated CRM row data.

The downstream suppression Processor receives only the exact Inbox provider key, its valid claim tuple, key version and token. It reads source/line/Business_ID fields from the Inbox row inside PostgreSQL and invokes the atomic function. It does not receive the mobile number.

## 4. Business_ID and provider idempotency gates at Intake

Before Inbox INSERT:
1. read the expected installation Business_ID from an owner-controlled immutable database binding;
2. require the verified destination-line row's Business_ID to equal that exact installation ID;
3. reject before insertion on mismatch or missing binding;
4. preserve provider Receive ID as exact BIGINT decimal digits (no JavaScript Number/float/scientific notation);
5. on a provider-key conflict, compare immutable source metadata; exact replay only when identical, otherwise return a privacy-safe conflict.

A resolver Data Table's Business_ID is a routing assertion, not the immutable authority. The Runtime role's direct INSERT grant must not bypass this check. Preferred approach is a SECURITY DEFINER `accept_inbound_receipt` function; an independently reviewed trusted trigger/constraint is an alternative.

### F10 storage evidence refinement — 2026-11-24

A database-side installation binding storage candidate now exists in `database/schemas/2026-11-24_phase4_suppression_episode_event_draft.sql`:
- singleton `installation_binding` row keyed by `business_id`;
- no real value inserted by the DDL;
- UPDATE/DELETE/TRUNCATE guard triggers;
- no direct Runtime/Audit table access.

Disposable PostgreSQL 17 run **45329221460**, job **138226058902**, passed the synthetic binding readback, mutation-guard and Runtime/Audit access-denial checks; final residual binding/Episode/Event rows were zero. Evidence: `PHASE4_SUPPRESSION_EPISODE_EVENT_PG17_DISPOSABLE_SCHEMA_SMOKE_EVIDENCE_2026-11-24.md`.

This does **not** implement the live Resolver/Intake guard. There is no real operational binding row, no `read_installation_business_binding()` function, and no Resolver caller/Intake/Processor/Primary/JIT integration yet. Keep F10 OPEN; do not treat a Data Table Business_ID as the immutable installation authority.

## 5. Subworkflow caller allowlist

The Resolver's current settings are:
- `callerPolicy = workflowsFromAList`;
- `callerIds = JCFoBa08yPxjsoOF, ISWeJFRH6QF63oHG`.

Those IDs resolve to:
- `JCFoBa08yPxjsoOF`: `Phase 4 — Inbound Sender Resolver Acceptance`;
- `ISWeJFRH6QF63oHG`: `Phase 4 — Inbound Destination Line Routing Acceptance (Synthetic Only)`.

The current Intake parent `pTxJ40js8cVlNUTb` is not present in the Resolver caller allowlist, although its Execute Workflow node calls Resolver ID `KVcYjDlzmSp90ebx`.

This is a metadata-level caller-policy mismatch. No execution was attempted, so do not label it as an observed runtime error. Before any authorized synthetic invocation or live Intake test, explicitly review the allowlist, add only the intended caller(s), and read back the resulting policy. Do not broaden it to all workflows.

## 6. Execution-data retention

The current metadata for both Intake and Resolver has:
- `saveExecutionProgress=false`;
- `saveManualExecutions=false`;
- `saveDataErrorExecution='none'`;
- `saveDataSuccessExecution='none'`.

Keep and re-verify these settings before any test that processes a real or synthetic phone. They reduce saved execution-data exposure but do not authorize raw PII persistence or replace minimization. Any synthetic test must use non-routable fixtures only.

## 7. Required tests before promotion

| Test | Expected proof |
|---|---|
| ROUTE-01 | Known verified sender STOP routes to known-customer path; no unmatched episode token emitted |
| ROUTE-02 | Unknown sender + unique verified line + valid mobile routes to suppression path with customer/consent fields NULL |
| ROUTE-03 | Ambiguous sender never becomes unmatched |
| ROUTE-03b | One contact candidate exists but permission mapping is not verified; block/review, no customer mutation, no automatic ledger episode |
| ROUTE-04 | Invalid/missing/unverified line blocks and creates no suppression token |
| ROUTE-05 | Invalid mobile/event blocks before HMAC |
| ROUTE-05b | Invalid/missing/out-of-range Receive ID or invalid received_at never inserts an Inbox row; report only a sanitized drop count/reason, or document explicit intentional discard |
| ROUTE-06 | HMAC token matches frozen synthetic vector and key version; only token/key version leave Resolver |
| ROUTE-07 | Crypto/key failure fails closed and never emits a clear/processed outcome |
| ROUTE-08 | Carrier 11 remains separate from internal STOP ledger |
| ROUTE-08b | Carrier 11 mapped/unmapped sender cases are proven against written provider rules; neither is sent through the customer-consent path as a substitute for provider-global suppression |
| ROUTE-09 | Carrier 12 never releases active STOP or grants consent |
| ROUTE-09b | Carrier 12 remains blocked/review and cannot update an internal suppression episode or CRM consent; verify no lifecycle-release function is called |
| ROUTE-10 | Unrecognized command produces no automatic customer mutation |
| ROUTE-11 | DB installation Business_ID mismatch is rejected before Inbox insert |
| ROUTE-12 | Provider tuple exact replay is idempotent; conflicting immutable metadata returns conflict |
| ROUTE-13 | Intended parent caller is allowlisted; unlisted workflow caller is denied |
| ROUTE-14 | Execution-data saving remains disabled in parent and child |
| ROUTE-15 | Internal STOP processing never reads/writes CRM Contact/Consent or `inbound_action_confirmation` |

These are proposed acceptance cases, not executed tests or T-series passes. Use synthetic non-routable mobile strings and a disposable PostgreSQL 17 database; no provider API or customer send.

## 8. Non-actions

- No n8n workflow, node, caller allowlist or credential was changed or executed.
- No HMAC operation or real credential was invoked/created.
- No PostgreSQL DDL/DML, role/grant, table, row or Business_ID binding changed.
- No provider request, SMS/customer send, activation/publication or Phase 1/Stage change occurred.
