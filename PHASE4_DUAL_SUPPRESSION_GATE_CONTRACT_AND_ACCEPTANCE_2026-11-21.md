## Current PostgreSQL privilege and Crypto v2 credential gates — 2026-11-21

- Live privilege probe execution 5640 confirms current credential CRM PostgreSQL - Local has SUPERUSER and BYPASSRLS, owns Inbox, can CREATE ROLE/DB/SCHEMA, and has DELETE/TRUNCATE as well as SELECT/INSERT/UPDATE. At least 12 inspected Phase 4 workflows bind it; all inactive.
- New operational workflows must use a least-privilege runtime role. A separate SELECT-only audit role is also specified. Drafts are linked in the current-state and next-action docs.
- Official n8n documentation confirms Crypto v2 HMAC uses the dedicated Crypto credential's Hmac Secret; V2 runtime source reads the crypto credential and calls createHmac. Exact documented parameters use SHA256 and HEX. The local node type extractor is incomplete, but the feature is supported in recorded host version 2.28.7.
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
- The business ID is fixed by the verified inbound destination line in that installation, never resolved from the sender phone number.
- Both inbound and outbound paths must use the same canonical E.164 string before calculating HMAC.
- Initial release uses exactly one fixed key version. No automatic key rotation in the initial release.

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
- `clear`: HMAC computation succeeded, exact ledger query succeeded, all required keys are accessible, and zero active/unexpired rows matched.
- `blocked`: one or more active/unexpired rows matched.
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
4. Query the business-local suppression ledger for exact (Business_ID, internal_stop, sms, key_version, token), active/effective/unexpired.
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
4. Query the exact active/unexpired suppression key.
5. Return raw destination only when this JIT check is exactly `clear`; otherwise output no destination field at all.

The Sender Adapter remains locked, inactive, and its Sandbox/Production POST nodes disabled. JIT clearance is not authorization to activate sending.

## Key continuity and outage behavior

- Initial release uses one fixed key version per installation; no rotation.
- A future multi-version rotation must calculate and query every retained key version. Missing any retained key or an error at any version returns unavailable and blocks.
- Do not retire a key while any active/unexpired suppression record requires it.
- Suspected key loss/compromise blocks dispatch until recovery/re-tokenization is separately proven.
- Missing ledger, incomplete schema, missing readback, malformed HMAC, wrong business/scope, and ambiguous query all fail closed.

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

## Outstanding gates

1. Connect Desktop Commander to the Windows host.
2. Prove full `.n8n` backup and isolated restore.
3. Create disposable synthetic-only Crypto v2 credential through UI and prove HMAC-SHA256 runtime against the established synthetic vectors.
4. Owner-approved retention/deletion and key custody/recovery decision.
5. Apply the additive Inbox migration and create the Ledger only after all gates pass.
6. Build new operational Processor and then implement primary/JIT resolver changes.
7. Run actual n8n/PostgreSQL synthetic acceptance and cleanup tests.
8. No workflow activation, customer messages, or provider POST until all provider/consent/release gates pass.

