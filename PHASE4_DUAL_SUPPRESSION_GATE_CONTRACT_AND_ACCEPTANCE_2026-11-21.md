## Current PostgreSQL privilege and Crypto v2 credential gates — 2026-11-21

- Live privilege probe execution 5640 confirms current credential CRM PostgreSQL - Local has SUPERUSER and BYPASSRLS, owns Inbox, can CREATE ROLE/DB/SCHEMA, and has DELETE/TRUNCATE as well as SELECT/INSERT/UPDATE. At least 12 inspected Phase 4 workflows bind it; all inactive.
- New operational workflows must use a least-privilege runtime role. A separate SELECT-only audit role is also specified. Drafts are linked in the current-state and next-action docs.
- Official n8n documentation confirms Crypto v2 HMAC uses the dedicated Crypto credential's Hmac Secret; V2 runtime source reads the crypto credential and calls createHmac. Exact documented parameters use SHA256 and HEX. The live operational `n8n_core` version was read-only rechecked as 2.45.7 on 2026-11-21; the local node type extractor is incomplete, so actual Crypto v2 credential binding and digest runtime remain unproven.
- Inactive test workflow wnHmGQaXwn0Y2Lwp contains two synthetic reference vectors and is configured to save no execution data. It is not yet credential-bound or runtime-tested.

---

## PostgreSQL-native Inbox CHECK expression test — 2026-11-21

- Executed the exact proposed token CHECK expression in a SELECT-only PostgreSQL CTE against 15 synthetic rows.
- Result: 15/15 expected outcomes, zero failed, including all-null legacy tuple and valid unmatched STOP tuple accepted, with all partial/malformed/identity-attached cases rejected.
- Execution 5637 of inactive audit workflow `2kRpcbVnRpxO6ncD`.
- No DDL/DML and no actual table constraint was created or validated.
- This is stronger than a local JavaScript truth table, but still not a full migration parse/apply test.

---

## Live PostgreSQL schema baseline — 2026-11-21

The actual live schema has now been checked with an inactive SELECT-only audit workflow. Snapshot: `PHASE4_POSTGRESQL_READ_ONLY_SCHEMA_AUDIT_2026-11-21.md`.

- Inbox table exists in schema phase4_smsir and currently has 22 columns.
- suppression_scope, recipient_token and key_version do not yet exist.
- suppression ledger table does not exist.
- No named raw phone/mobile/message columns were found.
- The existing command code check already accepts start_opt_in, stop_internal_opt_out, carrier_stop_11 and carrier_resubscribe_12.
- The proposed draft migration's provenance field destination_line_reference matches the live schema.
- Execution 5633 succeeded with SELECT-only information_schema and PostgreSQL catalog queries. No customer/receipt rows read; no database writes performed.

The additive migration and ledger creation remain blocked pending full backup/restore and Crypto v2 runtime/key custody approval.

---

# Phase 4 — Dual HMAC suppression gate contract and acceptance matrix

**Status:** Design / static acceptance only. No HMAC credential, SQL migration, ledger, processor, or outbound node has been implemented by this document.

## Purpose

Ensure an internal STOP received from a sender that has no matching CRM Contact Permission row remains effective if a matching contact row is created later. The proposed privacy-preserving mechanism stores only a business-scoped HMAC-SHA256 token, never the raw phone number or message.

One workflow installation belongs to one business only. No cross-business resolver or shared multi-tenant suppression table is introduced.

## Canonical token input

For the initial version, use one fixed dedicated HMAC key per business workflow installation and a non-secret key version label (initial example: k1).

Exact input:

`PH4|SUPPRESSION|v1|installation|{Configured_Business_ID}|sms|{Canonical_E164}`

- HMAC algorithm: HMAC-SHA256.
- Output: lowercase 64-character HEX.
- `v1` is the input/domain format version; `k1` is the secret-key version label. They are not interchangeable.
- `Configured_Business_ID` is an immutable trusted installation setting established during owner-approved setup; it is not taken from inbound caller/provider input, the line registry, CRM customer lookup or an LLM.
- The verified inbound destination-line row must have `Business_ID === Configured_Business_ID` before it can resolve as `unique`. A missing, ambiguous or mismatched Business_ID returns blocked/unavailable and must not produce an HMAC token or actionable Inbox receipt.
- The line registry may identify the opaque line reference, but it does not choose or override the installation's Business_ID. Inbound command config, Inbox, suppression Ledger, Primary check, JIT check and Sender Adapter must all use the exact same fixed `Configured_Business_ID`.
- The HMAC scope uses this fixed Business_ID, never a dynamic line-row Business_ID.
- Both inbound and outbound paths must use the same canonical E.164 string before calculating HMAC.
- Initial release uses exactly one fixed key version. No automatic key rotation in the initial release.

## Live canonicalization parity gate — source audit 2026-11-21

**Classification:** READ-ONLY LIVE WORKFLOW SOURCE REVIEW + SYNTHETIC REFERENCE MODEL. This section records a current implementation gap; it is not a workflow acceptance result.

### Observed source mismatch

The saved workflows were read directly, without execution or mutation:

- Inbound Resolver KVcYjDlzmSp90ebx, node Normalize Inbound SMS and Command, version adb0f2e0-6d5a-4baf-943b-5d6d69875ccc: converts Persian/Arabic digits and accepted Iranian forms (+98, 0098, 98, 09, national 9) into canonical +98 plus ten national digits.
- Primary Contact Permission Resolver UHA5Hf6qOV9zJMOO, node Resolve and Minimize Contact Permission: currently validates SMS destination with a broad +E.164 regex and does not materialize the same canonical Iranian value before the future HMAC operation.
- JIT Recipient Resolver tMvw55ND8RGM1Uh2, node Resolve and Release Recipient Ephemerally: currently accepts either broad +E.164 or local 09xxxxxxxxx and returns the stored representation unchanged. It does not canonicalize it to the same +98 string as inbound.

**Status: PARITY_GAP_NOT_IMPLEMENTED.** Equivalent local/international representations of one SMS recipient can therefore produce different future HMAC input bytes unless Primary and JIT use the same canonicalizer as inbound. The canonical HMAC input contract is unchanged:
PH4|SUPPRESSION|v1|installation|{Configured_Business_ID}|sms|{Canonical_E164}.

### Required shared canonicalization semantics

Before any HMAC wiring, inbound, Primary and JIT must use the same deterministic function semantics and acceptance set:

1. Input must be a primitive string. Do not coerce arrays, objects or numbers into a plausible mobile.
2. Apply NFKC, then convert Persian and Arabic-Indic digits to ASCII.
3. Accept only the reviewed Iranian mobile representations: +989xxxxxxxxx, 00989xxxxxxxxx, 989xxxxxxxxx, 09xxxxxxxxx, or national 9xxxxxxxxx; optional spaces, one balanced parenthesis pair and hyphens are handled identically on all three paths.
4. Return exactly +98 plus the ten-digit national mobile beginning with 9. This exact canonical string is the only mobile value that may enter the HMAC input.
5. Reject foreign E.164, malformed plus/parentheses, unsupported punctuation, empty, invalid-length or otherwise ambiguous values. A rejection blocks the operation; no fallback to hashing the raw value.
6. Primary may use the canonical value only inside its PII-isolated resolver to calculate the suppression token. JIT may release a destination only after an exact same-Business suppression_check.status === 'clear'; the released representation must be the same canonical form, and must remain ephemeral.
7. No raw mobile, normalized mobile, HMAC input or token may be persisted or copied into durable execution logs.

### Synthetic parity model evidence

The isolated model file tests/phase4_mobile_canonicalization_parity_reference_model_v1.js was added and read back at blob 583e9b5575ab716b8c325a0db626673d0591bb2d.

GitHub Actions Run 44901435722, Job 136837976565: 10/10 scenarios, 54/54 assertions, zero failures. It covers accepted equivalent forms, inbound/outbound byte equality, token-input equality, idempotence, Persian/Arabic/NFKC digits, foreign E.164 rejection, malformed punctuation/plus/parentheses, invalid length/prefix and non-string rejection.

Evidence boundary: PASS_SYNTHETIC_REFERENCE_MODEL_ONLY. This proves the pure model, not the deployed inbound/Primary/JIT functions. The live workflow mismatch remains open; no HMAC Crypto node or actual suppression ledger lookup is currently wired into those paths.

### Implementation stop gate

The live resolver changes are not authorized in this documentation claim. The owner-approved runtime preservation rule for operational n8n_core remains in force, and a complete current n8n volume backup plus isolated restore is not yet proven. After those gates are closed, a separate Phase4 CLAIM must implement the shared canonicalizer in the three PII-isolated paths and run isolated no-send resolver tests covering the same NORM-01..NORM-10 cases. Only after that implementation evidence may HMAC wiring be considered. No workflow activation, POST, recipient dispatch or production send is permitted by a canonicalization pass.

## Safe resolver result contract

A resolver must never return the HMAC input, raw/canonical mobile, raw provider line number, message text, or recipient token to its parent workflow.

The only allowed outward check result is:

```json
{
  "status": "clear | blocked | unavailable",
  "business_id": "the fixed business id",
  "suppression_scope": "internal_stop",
  "key_version": "k1",
  "checked_at": "ISO-8601 timestamp",
  "ledger_match_count": 0
}
```

Interpretation:
- `clear`: HMAC computation succeeded, exact ledger query succeeded, all required keys are accessible, and zero active suppression rows matched. Data-retention deadlines are not used as consent or suppression expiry.
- `blocked`: one or more active suppression rows matched, regardless of whether a data-retention deadline has passed.
- `unavailable`: missing table, missing credential, malformed token/version, crypto error, query failure, ambiguous readback, missing required key version, or any uncertainty.
- Only exact `clear` permits the corresponding stage to continue. Missing property, unknown state, `not_applicable`, synthetic fallback, or stale result is not clear.
- For a `clear` result, `ledger_match_count` must be exactly zero.
- Return no recipient_token, key material, phone/mobile, destination number, message text, HMAC input or database row.

## Inbound flow — unmatched internal STOP

Current known graph and required change:

1. Intake reads SMS.ir receipt transiently; no provider line number, phone, or message is persisted.
2. Existing Resolver canonicalizes the sender, resolves the exact destination line and obtains a unique verified `Business_ID` plus opaque `destination_line_reference`.
3. Existing command resolver returns `stop_unmatched_sender_suppression` only for exact `توقف`, a unique verified inbound line, and no matching contact permission.
4. A dedicated Crypto v2 HMAC step is allowed to run only on that exact status and command. The canonical sender number is read from the normalizer's in-memory node output, never copied to the durable resolver output.
5. A post-HMAC sanitizer emits only:
   - provider/environment/receive ID/source endpoint/received time;
   - fixed Business_ID;
   - suppression_scope = internal_stop;
   - recipient_token (64 lowercase HEX);
   - key_version;
   - opaque destination_line_reference;
   - null customer_id, sender_reference, consent_record_id, permission_source_system, permission_source_record_id;
   - a token-ready status.
6. Intake must accept only the exact token-ready status after revalidating every required field. It must not accept the pre-token status as actionable. Any absent/malformed value stays blocked.
7. The Inbox insert persists the token metadata beside the receipt. It never persists raw input or HMAC input.

Caller boundary:
- Resolver currently has callerPolicy=none. Before release, change to an explicit allowlist containing only locked Intake workflow `pTxJ40js8cVlNUTb` and separately reviewed synthetic harnesses if strictly required. Never use callerPolicy=any or broad same-owner permission.

Processor:
- Existing `FBj2RpyGHzu9bnmT` remains synthetic-only and immutable.
- Create a new operational Processor after the gates pass.
- Claim receipt atomically, then branch the unmatched internal STOP token-ready receipt before any Contact Permission or Invitation lookup.
- Idempotently upsert the exact composite token key to the business-local ledger.
- Read back the exact business/scope/channel/key-version/token key and verify one active row.
- Only after successful readback, finalize the Inbox receipt under its original claim token.
- On any failure, do not mark processed. Release/retry only under the already designed claim-lease rules; never drop the token or customer safety state.
- Known START/STOP continue the existing customer permission path. Provider/operator 11 and 12 are not re-labelled as internal STOP and are not written under the internal_stop scope.

## Primary outbound gate — before Operational Message Attempt creation

Existing insertion point:
- PII-isolated Contact Permission Resolver `UHA5Hf6qOV9zJMOO`.
- It reads the exact Contact Permission row, checks unique identity/consent/expiry, and then strips the raw destination.

Required internal order:
1. Exactly one current Contact Permission row must be identified for the Business_ID, Customer_ID and SMS channel.
2. Normalize `Recipient_Destination` to the same canonical Iranian E.164 format used inbound.
3. Generate HMAC inside the PII-isolated resolver with the installation key.
4. Query the business-local suppression ledger for the exact (Business_ID, internal_stop, sms, key_version, token) where the suppression lifecycle is active and effective. Do not filter an active STOP out merely because `retain_until` has passed.
5. Sanitize the response and return the safe `suppression_check` object only.

The main workflow node `Verify Pre-Send Consent and Recipient` must require:
- current Contact Permission is verified and fresh;
- exact business/customer/channel identity;
- consent is granted and not opted out/suppressed;
- adapter/template/send preflight is satisfied;
- `suppression_check.status === 'clear'`;
- suppression business/scope/key_version match the installation;
- zero ledger matches and a fresh check timestamp.

It must block before `Build Operational Message Attempt Before Send` for blocked, unavailable, missing, unknown, stale, wrong-business, wrong-scope, wrong-version or malformed suppression results.

The existing synthetic inline fallback in the Contact Permission Resolver does not perform HMAC or ledger lookup. It must never be treated as `clear`; the main pre-Attempt gate must reject it for operational dispatch.

## JIT outbound gate — immediately before raw destination release

Existing insertion point:
- Ephemeral SMS Recipient Resolver `tMvw55ND8RGM1Uh2`.
- It reads the current Contact Permission row and then releases `recipient_destination` to the locked Sender Adapter.

Required internal order:
1. Re-read and verify exactly one current contact permission row.
2. Canonicalize the destination to the exact E.164 format used inbound and at the primary gate. A local `09...` representation must not be hashed as a different identity; normalize it before HMAC or fail closed.
3. Generate HMAC under the same fixed installation key/version.
4. Query the exact active/effective suppression key. `retain_until` is a data-retention deadline, not an opt-out expiry.
5. Return raw destination only when this JIT check is exactly `clear`; otherwise output no destination field at all.

The Sender Adapter remains locked, inactive, and its Sandbox/Production POST nodes disabled. JIT clearance is not authorization to activate sending.

## Key continuity and outage behavior

- Initial release uses one fixed key version per installation; no rotation.
- A future multi-version rotation must calculate and query every retained key version. Missing any retained key or an error at any version returns unavailable and blocks.
- Do not retire a key while any active suppression record requires it, including a row whose data-retention deadline is under review.
- Suspected key loss/compromise blocks dispatch until recovery/re-tokenization is separately proven.
- Missing ledger, incomplete schema, missing readback, malformed HMAC, wrong business/scope, and ambiguous query all fail closed.

## Suppression effectiveness versus data retention — required lifecycle gate

The ledger's `retain_until` is a data-retention/purge deadline. It is **not** a consent grant, an opt-in event, or an automatic expiry of the user's STOP.

- An active matching STOP remains blocking even when `retain_until` is at or before the current database time. A past retention deadline must never make the outbound lookup return `clear`.
- If an active row is past its retention deadline but no approved reactivation/purge transition exists, return `unavailable` (and block dispatch) or `blocked`; do not ignore the row.
- A future `expired` or `superseded` status must be set only by a separately approved lifecycle operation with authenticated actor, explicit evidence, idempotency and retention/hold checks. A timestamp alone cannot set these statuses.
- A later `شروع`/opt-in may end suppression only through that approved reactivation process. It must not bypass, overwrite or delete the old STOP record merely because a new Contact Permission row appears.
- A repeated STOP must not set `status='active'` while preserving a stale past `retain_until`. The upsert must atomically obtain the current approved retention rule and refresh the deadline, or fail closed if no active policy exists.
- Until the owner approves a retention duration, clock start, legal/business basis, hold rules, reactivation semantics and deletion behavior, the physical ledger and purge lifecycle remain blocked. Do not invent an indefinite or finite period.

Additional acceptance scenarios required before implementation (not yet executed):
1. Active matching row with `retain_until <= database_now` never yields `clear`.
2. A new STOP replay after a past retention deadline either refreshes `retain_until` from an approved policy atomically or fails closed; it cannot retain the stale deadline.
3. Generic upsert cannot change `active` to `expired`/`superseded` or vice versa without the authorized lifecycle operation.
4. A START/opt-in without the approved reactivation evidence leaves the previous STOP effective.
5. Key retirement remains blocked while any active STOP row still depends on that version, irrespective of retention cleanup scheduling.

## Concurrency boundary

The dual check reduces the interval in which an old permission snapshot can dispatch after a STOP, but there is still an unavoidable race between the final database read and the external provider accepting a send. The first implementation must state this honestly. Do not claim an absolute zero-race guarantee unless a later implementation proves a shared synchronization/serialization protocol that covers receipt processing and provider submission without losing receipts or deadlocking the sender. The JIT read must be as close as practical to the provider request.

## Static acceptance matrix — 21 cases

A local pure-logic acceptance function was checked against these cases. It is not an n8n workflow or PostgreSQL test.

| # | Scenario | Expected |
|---:|---|---|
| 1 | Both primary and JIT checks are clear for same business/scope/key | Destination released |
| 2 | Primary sees active matching internal STOP | Block |
| 3 | Primary ledger read unavailable | Block |
| 4 | JIT sees active matching internal STOP | Block; no destination field |
| 5 | JIT ledger read unavailable | Block; no destination field |
| 6 | Primary result missing | Block |
| 7 | JIT result missing | Block |
| 8 | Unknown status string | Block |
| 9 | Primary business ID differs | Block |
| 10 | JIT business ID differs | Block |
| 11 | Old/incorrect key version | Block |
| 12 | Wrong suppression scope | Block |
| 13 | Check timestamp missing/invalid | Block |
| 14 | Status says clear but match count is nonzero | Block |
| 15 | Synthetic inline fallback without HMAC lookup | Block |
| 16 | Retained credential unavailable | Block |
| 17 | Primary result leaks recipient_token | Block |
| 18 | JIT result leaks recipient_destination in the check object | Block |
| 19 | JIT result leaks HMAC input | Block |
| 20 | Outbound destination is local 09 rather than canonical E.164 at the HMAC boundary | Block until canonicalized |
| 21 | Ambiguous suppression ledger readback | Block |

**Result:** 21/21 expected outcomes passed in a local static model. No real phone number, credential, database or provider was used.

### Additional installation-scope acceptance cases — required, not yet implemented or executed

| # | Scenario | Expected |
|---:|---|---|
| 22 / BS-01 | Verified line row Business_ID equals immutable Configured_Business_ID | Eligible for the later isolated HMAC path |
| 23 / BS-02 | Verified line row belongs to a different Business_ID | Block before HMAC token generation; no actionable Inbox receipt |
| 24 / BS-04 | Two different verified line references both belong to the same Configured_Business_ID | Same Business suppression scope; exact fixed ID preserved |
| 25 / BS-05 | Caller/provider/line-row value attempts to override Configured_Business_ID | Ignore untrusted value and block on mismatch |
| 26 / BS-06 | Primary or JIT suppression evidence carries a Business_ID different from Configured_Business_ID | Block; no recipient destination release |
| 27 / BS-03 | Configured_Business_ID is missing, blank or ambiguous | Block before any line can resolve unique; no HMAC input/token or actionable Inbox receipt |
| 28 / BS-07 | Inbox or Ledger scope attempts to use the line-row Business_ID rather than the fixed installation ID | Reject before Inbox actionability or Ledger persistence |

Cases 22–28 cover all seven installation-scope conditions BS-01..BS-07 and are specification-only. The existing 21/21 local static result does not cover any of these additions. No updated model/CI/implementation run is claimed.


## Live workflow wiring audit — 2026-11-21

**Classification:** READ-ONLY LIVE WORKFLOW CHECK. Workflow definitions were fetched from the connected n8n API; none was executed or modified.

The dual HMAC logic above is currently a **design contract, not an implemented dispatch gate**.

### Primary parent path

- Parent: n8n crm phase 4 (4WbjLyw6AWo229Ym), version a5de0ada-11c6-4f27-9a95-6a3b7179e244, inactive.
- Recheck Contact Permission Before Dispatch (PII-Isolated) calls only Phase 4 — Contact Permission Resolver (UHA5Hf6qOV9zJMOO).
- Verify Pre-Send Consent and Recipient checks the unique/fresh Contact Permission row, consent status/age, route.opt_out and route.suppressed, sender readiness and a valid recipient reference. It does not require a suppression_check result or query the HMAC ledger.
- Therefore the current parent can prove only current Contact Permission/consent state. Its inline suppressed field is not the global unknown-sender STOP ledger.

### JIT and Sender Adapter path

- JIT resolver: Phase 4 — Ephemeral SMS Recipient Resolver (Locked) (tMvw55ND8RGM1Uh2), inactive. Its current nodes re-read Contact Permission and return the destination ephemerally; no HMAC or suppression-ledger query is present.
- Sender Adapter: Phase 4 — SMS.ir Outbound Sender Adapter (Locked) (zYwfMU6WC4HgqDc2), version bfb8bb9b-27cd-4bb6-bb72-fd74fdaeeeb5, inactive.
- Validate Outbound Attempt, Consent and Provider Contract requires consent granted and opt_out_active === false; it also consumes outbound_sender_registry_blocking_reasons. It does not require a verified primary/JIT HMAC suppression result or query the ledger.
- Both POST SMS.ir Sandbox Send — DISABLED and POST SMS.ir Production Send — DISABLED nodes are explicitly disabled. Hard Lock — Send Authorization Forced False sets manual_send_authorized=false.

### HMAC workflow inventory

- The only workflow found by name/description search for HMAC is the inactive synthetic harness wnHmGQaXwn0Y2Lwp; it has two non-phone test vectors, no bound Crypto credential and no successful HMAC runtime execution.
- Workflow search for suppression and recipient token returns no operational workflow. No separate Primary or JIT HMAC suppression gate is currently wired.
- Contact Permission suppressed/opt-out fields, the HMAC harness itself, or a caller-supplied suppression_check.status='clear' must never be treated as an actual ledger-backed gate.

### Required implementation boundary

1. A future PII-isolated suppression resolver must normalize the same canonical Iranian E.164 identity used by inbound STOP, calculate HMAC internally, read the tenant-scoped ledger, and return only a sanitized status (never the token or raw HMAC input).
2. The Primary check must be obtained from that internal resolver and required by the main parent before Build Operational Message Attempt Before Send; missing, stale, mismatched or unavailable status blocks before Attempt creation.
3. The JIT check must run inside the locked destination resolver immediately before raw destination release; raw destination must be omitted unless the ledger-backed result is exactly clear.
4. The Sender Adapter must reject absent/unverified primary and JIT evidence. A caller-supplied clear object or Contact Permission suppressed=false is not authority.
5. All of this remains blocked pending full backup + isolated restore, separate HMAC key custody/recovery, retention/audit policy and owner-approved role/table gates. Then run isolated synthetic tests and cleanup before any separate activation/production approval.

No workflow was activated or edited, no node was executed, no database/credential/secret/provider request occurred, and no recipient destination was exposed by this audit.

## Inbound unmatched internal STOP wiring audit — 2026-11-21

**Classification:** READ-ONLY LIVE WORKFLOW CHECK. The Resolver and Intake workflow definitions were fetched only; neither workflow nor the manual GET trigger was executed.

### Resolver behavior

- Resolver: Phase 4 — SMS.ir Inbound Sender and Consent Resolver (KVcYjDlzmSp90ebx), version adb0f2e0-6d5a-4baf-943b-5d6d69875ccc, inactive.
- It normalizes inbound Iranian mobile input to canonical +98 E.164 inside the Resolver, validates the exact destination line and resolves the line's Business_ID.
- For the Persian STOP command from an unknown sender on one unique verified line, it returns status stop_unmatched_sender_suppression and action no_customer_mutation.
- It preserves the Business_ID from the validated destination line and the opaque destination_line_reference, while customer_id, recipient_reference and permission references remain null. Its output flags raw mobile/message/line number as not exposed or persisted.
- The internal command remains command_code=stop_internal_opt_out. Carrier 11/12 are classified separately and must not be merged into the internal_stop HMAC namespace.

### Intake behavior

- Intake: Phase 4 — SMS.ir Latest Inbound Intake (Manual / Locked) (pTxJ40js8cVlNUTb), version ff1398df-61f4-44ef-9b03-855d3aff1f62, inactive/manual-only.
- The latest-receive GET node is explicitly disabled; this audit did not fetch provider messages.
- Build PII-Minimized Idempotent Inbox Record treats stop_unmatched_sender_suppression as non-actionable: processing_status=blocked and last_error_code=stop_unmatched_sender_suppression. It still creates the idempotent Inbox receipt keyed by provider receive ID.
- The stored Inbox record contains the verified Business_ID and opaque destination_line_reference; raw mobile, normalized mobile, raw message text, and numeric destination line are discarded.
- The current Inbox INSERT does not supply suppression_scope, recipient_token or key_version and does not upsert the separate suppression ledger. Therefore no durable HMAC suppression token is created by the current intake path.
- The current Postgres node uses the existing CRM PostgreSQL - Local credential, previously observed as a highly privileged SUPERUSER/BYPASSRLS principal. Do not reuse that credential for new HMAC/ledger writes; create and verify a dedicated least-privilege role only after owner-approved backup, role and retention gates.

### Required future inbound persistence contract

1. The PII-isolated Resolver must calculate the HMAC from the canonicalized number before it discards the raw mobile; the token must never be returned to a general parent or written to execution logs.
2. It must return only the verified Business_ID, opaque line reference, fixed internal_stop scope, token, key_version and safe metadata. Unknown/ambiguous destination line must not generate a business-scoped suppression token.
3. Inbox receipt persistence and active suppression-ledger upsert must be atomic/idempotent, or use an explicit recoverable pending state whose failure continues to block. A successful Inbox insert without the matching suppression record is not acceptance.
4. The current blocked status must not be silently promoted to actionable until token creation, Ledger persistence and read-back are all proven.
5. Repeated provider receive IDs are idempotent; a new receive ID for the same STOP must safely refresh retention only under an approved policy and must not leave an active record with a stale retain_until.
6. Carrier/provider 11/12 remain separate from internal_stop and wait for provider-specific semantics.

No workflow was edited or executed; no provider GET, database write, SQL, credential/role change, host/volume operation or send occurred.

## Outstanding gates

1. **Still open:** prove a complete .n8n full-volume backup and isolated restore; host connectivity has been re-established, but no new backup/restore proof exists.
2. Owner-approved HMAC key custody/recovery, retention/deletion, audit redaction/hold policy and key-version continuity.
3. Only after gates 1–2, create the disposable synthetic-only Crypto v2 credential through UI and prove HMAC-SHA256 runtime against the established synthetic vectors.
4. Only after backup/restore, key and retention gates, apply the reviewed additive Inbox migration and create the Ledger with restricted roles/credentials; extend the Inbox insert for token metadata and perform an atomic/idempotent Inbox + Ledger persistence/read-back.
5. Build and test the PII-isolated HMAC Resolver; persist unknown-sender internal STOP safely before raw mobile is discarded; wire the Primary check into the parent before Attempt creation and the JIT check immediately before raw destination release; make the Sender Adapter require both.
6. Run actual n8n/PostgreSQL synthetic acceptance, race/concurrency, failure, partial-persistence recovery, cleanup and read-back tests.
7. Separately verify SMS.ir account/line/message-purpose/template/recipient approval and operator 11/12 treatment.
8. No workflow activation, customer messages, or provider POST until every backup, key, retention, inbound persistence, primary/JIT suppression, sender, consent and provider release gate passes.
