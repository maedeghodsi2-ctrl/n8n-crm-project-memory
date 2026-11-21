## PostgreSQL privilege separation and Crypto v2 runtime harness — 2026-11-21

- Live SELECT-only privilege execution 5640 establishes current CRM PostgreSQL - Local is a superuser with BYPASSRLS, Inbox ownership, CREATE ROLE/DB/SCHEMA, DELETE and TRUNCATE privileges. Never reuse it on a new operational worker.
- At least 12 inactive workflows are bound to it. Keep all inactive; the existing processor remains synthetic-only.
- Least-privilege roles and grants are specified in database/roles/2026-11-21_phase4_postgres_least_privilege_roles_draft.sql; do not execute before backup + restore.
- Crypto v2 contract verified from official n8n docs/releases and current upstream V2 source: dedicated credential type crypto with Hmac Secret; HMAC action reads credentials.hmacSecret and computes the digest using configured type/value/encoding. The earlier local version record was 2.28.7; the live operational `n8n_core` runtime was read-only rechecked as 2.45.7 on 2026-11-21.
- Local type summary omission is an extractor/schema-generation issue; the prior node config validator accepted the HMAC parameter shape. Real runtime still must pass the synthetic harness.
- Created separate inactive HMAC harness workflow wnHmGQaXwn0Y2Lwp; no credential bound, no execution run. Harness docs in PHASE4_CRYPTO_V2_HMAC_SYNTHETIC_HARNESS_2026-11-21.md.

---

## Dual suppression gate contract and static acceptance — 2026-11-21

A separate contract has been saved at `PHASE4_DUAL_SUPPRESSION_GATE_CONTRACT_AND_ACCEPTANCE_2026-11-21.md`.

- Defines one safe outward result only: `status=clear|blocked|unavailable`, fixed business ID, scope, key_version, checked_at, and zero/nonzero match count. No raw phone, HMAC input, token or message leaves the PII-isolated resolver.
- Primary check lives inside `UHA5Hf6qOV9zJMOO`; main `Verify Pre-Send Consent and Recipient` must require explicit clear before Attempt creation.
- JIT check lives inside `tMvw55ND8RGM1Uh2`; raw destination is returned only after exact JIT clear.
- Synthetic inline fallback is never a clear result.
- Canonical E.164 must be the same for inbound/outbound HMAC. Local 09 must be normalized before HMAC or rejected.
- Static acceptance matrix: 21/21 expected cases passed. This is pure local logic only, not n8n/PostgreSQL.
- Document explicitly records the remaining race window between the final JIT read and provider acceptance; no absolute zero-race claim.
- Provider 11/12 remain separate from internal STOP scope.

---

## Follow-up static checks and Sender Adapter privacy confirmation — 2026-11-21

- Rechecked the saved E.164 normalizer with 10 synthetic inputs: canonical +98, 00-prefixed international, country code without plus, national 09, national 9, Persian digits, Arabic digits, and three invalid forms. 10/10 returned the expected canonical +98 output or rejection.
- Rechecked the Inbox token-row invariant with 10 synthetic rows: all-NULL legacy tuple, valid unmatched STOP, missing token, missing key version, malformed token, wrong command, missing business, missing opaque line reference, attached customer identity, and attached sender reference. 10/10 expected outcomes.
- These are local logical checks, not n8n executions or PostgreSQL parse/application tests.
- Sender Adapter zYwfMU6WC4HgqDc2 was inspected read-only: inactive; saveExecutionProgress=false, saveManualExecutions=false, saveDataErrorExecution=none, saveDataSuccessExecution=none; Sandbox and Production HTTP POST nodes are both disabled; caller allowlist is restricted to main workflow 4WbjLyw6AWo229Ym. No adapter changes required.
- After the privacy settings update, the Ephemeral SMS Recipient Resolver tMvw55ND8RGM1Uh2 was confirmed inactive with manual, success, error and progress execution-data retention disabled. No tests rerun because the change affected settings only.
- The main flow's Operational Message Attempt contains Consent_Record_ID and Recipient_Reference, but no raw destination; the raw destination is resolved only inside the locked sender/ephemeral boundary immediately before dispatch. The JIT suppression lookup must remain inside that boundary before the raw destination leaves the ephemeral resolver.
- No SQL execution, credential creation, activation, or SMS/provider API call occurred.

---

## Live graph / PostgreSQL contract verification — 2026-11-21

### Actual Inbox schema verified from the existing setup workflow

Read-only inspection of workflow knOCl0GN6NsZSKzU ("Phase 4 — PostgreSQL Atomic Inbox Ledger Setup") confirms the existing table contract:

- Core receipt: provider_name, provider_environment, provider_receive_id, source_endpoint, received_at, command_code, processing_status, processing_attempt_count, last_error_code, first_seen_at, last_updated_at.
- Privacy-safe route/contact reference fields: sender_reference, destination_line_reference, business_id, customer_id, consent_record_id, permission_source_system, permission_source_record_id.
- Atomic claim: claim_token, claimed_by, claim_expires_at, processed_at.
- Setup verification explicitly checks that raw phone and raw message columns do not exist.
- destination_line_reference is the opaque Provider_Line_Reference from the unique verified inbound line registry. It is not the raw provider line number. Both SQL drafts now use this exact existing column name as the inbound line provenance field.

### Existing Resolver output and the outstanding Intake gap

Current saved Resolver version adb0f2e0-6d5a-4baf-943b-5d6d69875ccc was inspected read-only:

- Normalize Inbound SMS and Command canonicalizes supported Iranian mobile formats to +98 E.164 before lookup and discards raw input after matching.
- Resolve Unique Verified Inbound Business Line returns the unique fixed business_id and opaque destination_line_reference only after provider/environment/channel/purpose/enabled/verified/effective/provenance checks.
- Evaluate Inbound Command Eligibility currently returns the unknown STOP case as nested inbound_resolution.business_id; when the sender is unmatched but the inbound line is unique, it falls back to the verified line's business_line_resolution.business_id.
- Intake node Build PII-Minimized Idempotent Inbox Record reads this nested item.json.inbound_resolution object. Therefore the current saved source retains the business ID in the expected nested field; it is not top-level.
- The actual unresolved intake gap is its actionable allowlist: it includes known START/STOP and mapped provider STOP candidate statuses, but does not include stop_unmatched_sender_suppression or the future token-ready status. Therefore the unmatched STOP is still written with processing_status='blocked', not received. Keep this until Crypto returns a verified token and the Intake sanitization/validation contract is updated.

### Actual inbound caller boundary and processor separation

- The Intake's sub-workflow node calls Resolver KVcYjDlzmSp90ebx; the Resolver currently has callerPolicy='none'. Before an eventual controlled inbound release, authorize only the specific locked Intake workflow ID pTxJ40js8cVlNUTb (and only any separately approved synthetic acceptance caller) using an explicit caller allowlist. Do not widen to any or same-owner broadly.
- Search for Inbound Receipt Processor returns one workflow: FBj2RpyGHzu9bnmT, explicitly synthetic-only with hard-coded test receive IDs. It remains isolated and must not be repurposed.
- A new locked operational worker is required; it must branch unmatched STOP before Contact Permission/Invitation lookup, upsert suppression, exact-readback verify, then finalize the claimed Inbox row. Known sender START/STOP and provider 11/12 retain their separate command semantics.

### Actual outbound suppression insertion points

- Primary pre-Attempt location is the existing PII-isolated Contact Permission Resolver UHA5Hf6qOV9zJMOO, which currently reads the exact contact permission row and then strips the raw destination. Add transient HMAC and suppression-ledger lookup there; return only a safe suppression_check.status value (clear|blocked|unavailable).
- Existing main node Verify Pre-Send Consent and Recipient currently checks claim/permission/consent/destination readiness but does not require a suppression status. It must require explicit suppression_check.status === 'clear' before IF Pre-Send Gate Passed? can create Build Operational Message Attempt Before Send.
- Second check belongs in the JIT subworkflow tMvw55ND8RGM1Uh2 after reading the current contact row but before Resolve and Release Recipient Ephemerally returns the destination to the sender Adapter.
- Inbound normalization emits canonical Iranian E.164 +98.... The JIT resolver currently accepts both E.164 and local 09.... Before HMAC use, both paths must use the same canonical E.164 representation; either normalize the JIT row identically or fail closed on non-canonical values. Never hash different strings for the same mobile.

### Crypto v2 documentation discrepancy

The local get_node_types output for Crypto v2 documents action='hmac' but does not expose the HMAC-specific value, type, dataPropertyName, encoding, or credential secret fields in its TypeScript interface (these appear documented for hash/sign instead). A prior local config validator accepted the candidate HMAC parameter shape and rejected a missing value, but this is schema-level only. Actual credential binding and runtime digest still require an isolated synthetic runtime test; do not infer successful HMAC execution from the validator.

### SQL draft rebuild and integrity verification

- Rebuilt database/migrations/2026-11-21_phase4_inbox_hmac_token_columns_draft.sql cleanly against the actual Inbox columns. Token-bearing rows require all three token fields non-NULL, exact internal_stop, lowercase 64-hex, nonblank key_version/business_id/destination_line_reference, stop_internal_opt_out, and no Customer/sender/consent/source-permission references.
- Rebuilt database/schemas/2026-11-21_phase4_inbound_suppression_ledger_draft.sql with the actual provenance names: provider_name, provider_environment, source_endpoint, and opaque destination_line_reference; no phone/message columns.
- Re-read both saved files and passed 9 file-integrity checks (single migration COMMIT, complete 64-hex regex anchor, expected provenance field, no phone/message column additions, single ledger CREATE, etc.). This is text-integrity only. No PostgreSQL parser/server was available and no SQL was executed.

### Privacy setting changed

Workflow tMvw55ND8RGM1Uh2 remains inactive. Its saveManualExecutions setting was changed from true to false because it transiently handles the raw recipient destination. Execution-progress, success and error data saving remain false/none. No node logic, credentials, activation state, provider calls, or send behavior changed. This was a settings-only privacy hardening update; accepted workflow tests were not rerun.

---

## SQL draft review — null-safe Inbox CHECK and static invariant matrix — 2026-11-21

- The Inbox migration now explicitly requires `suppression_scope IS NOT NULL`, `recipient_token IS NOT NULL`, and `key_version IS NOT NULL` in the token-bearing branch. This avoids PostgreSQL CHECK's three-valued NULL behavior accidentally allowing a partially populated suppression tuple.
- Reviewed the token tuple invariant against 10 synthetic logical cases: legacy all-null row, valid unknown STOP row, missing token, missing scope, wrong token length, wrong command, customer identity accidentally attached, blank business, blank key version, and uppercase/noncanonical HEX. **10/10 logical cases matched the expected decision**.
- This is an application-side/static truth-table check only. No PostgreSQL parser/server was available in this environment (`psql` absent); actual SQL parse/application/constraint validation remains untested.
- Inbox migration draft: `database/migrations/2026-11-21_phase4_inbox_hmac_token_columns_draft.sql`.
- Suppression ledger schema draft: `database/schemas/2026-11-21_phase4_inbound_suppression_ledger_draft.sql`.
- Both files are explicitly marked DRAFT / DO NOT RUN until full backup+restore, actual Crypto v2 runtime, key custody/versioning, and retention approval. No SQL was executed.
- Ledger schema additionally requires positive ReceiveReturnId values and a non-empty opaque source-line reference; no phone/message fields exist.

### Operational Processor scope correction

The inbound processor found in the current Phase 4 graph is synthetic-only and hardcodes test ReceiveReturnIds. Therefore a future production Operational Processor must implement the full operational inbound contract (known START, known STOP, provider 11, provider 12 blocked, unmatched STOP suppression), rather than calling or widening the synthetic test Processor. No current live inbound worker has been confirmed. Keep the synthetic acceptance workflow isolated and immutable.

---

## HMAC key-version continuity and rotation safety — 2026-11-21

A token depends on the secret key. If a recipient was suppressed under key version k1 and the outbound workflow later computes only a k2 token, the old suppression row will not match. This is a direct bypass risk unless key-version continuity is explicit.

### Initial release rule

- Initial implementation is exactly one fixed HMAC key version per business workflow installation (for example `k1`), with a separate version label stored on every receipt and suppression row.
- The token input domain string has its own format version, distinct from the secret-key version:
  `PH4|SUPPRESSION|v1|installation|{Configured_Business_ID}|sms|{Canonical_E164}`.
- Do not rotate the HMAC secret as part of the initial Phase 4 release. Rotation is a separate controlled change and requires new acceptance evidence.
- The HMAC secret remains in the dedicated n8n Crypto credential; only the non-secret version label is stored in Inbox/Ledger.

### Planned rotation compatibility

If a future approved rotation adds k2 while suppression rows for k1 can still be active:
1. Inbound STOP writes a token under the current write version (k2) and records `key_version=k2`.
2. Every outbound check must derive the candidate token for the recipient under every retained key version (k1 and k2) and query each corresponding `(business_id, scope, channel, key_version, token)` key.
3. The result may be `clear` only if every required retained credential was accessible, every HMAC calculation succeeded, every ledger query succeeded, and none of the candidate tokens matched an active row.
4. If any retained key/credential is missing, locked, malformed, or cannot compute/read back, the entire dispatch is `unavailable` and blocked. Never fall back to only the newest key.
5. Retire an old key only after no suppression rows depending on it remain within the owner-approved retention period, and after the deletion/retirement is readback-audited. With no approved retention policy, retain the old version; do not guess an expiry.
6. If a key is suspected compromised or lost, block all customer dispatch for this workflow until a separately reviewed recovery/re-tokenization strategy is proven. Never silently drop old key versions or treat old-version rows as clear.

### Key-version acceptance additions

Before release, add synthetic cases:
- k1 active row matches while k2 is current → blocked.
- k2 active row matches → blocked.
- no match under all retained versions, all credentials and queries succeed → clear.
- any retained credential missing / HMAC failure → unavailable, blocked.
- any versioned ledger read error or readback ambiguity → unavailable, blocked.
- old key retirement attempted while any active suppression row depends on it, regardless of `Retain_Until` → rejected.

The initial release can pass only the single-version k1 path; it must still carry `key_version` explicitly so later changes cannot silently reinterpret token material.

---

## Exact inbound unmatched-STOP hand-off and Processor boundary — live graph readback 2026-11-21

This section records the verified gap between classification, Inbox insertion, claiming and the current synthetic Processor.

### Resolver output and HMAC insertion point

The inactive Resolver `KVcYjDlzmSp90ebx` currently strictly normalizes the inbound mobile, validates this installation's own destination line, resolves any Contact Permission match, and classifies exact unmatched `توقف` as:
- `status=stop_unmatched_sender_suppression`
- `action=no_customer_mutation`
- `command_code=stop_internal_opt_out`
- fixed installation `business_id` retained from the unique verified inbound line
- `customer_id=null`, `recipient_reference=null`.

No token/scope/key version is currently emitted. Add temporary HMAC input only in the final Resolver eligibility Code node, where `normalized_mobile` is still available in memory, and only when sender format, Receive ID, destination line and fixed Business_ID are valid. Then Crypto v2 HMAC SHA256/HEX with this workflow's dedicated credential, immediately followed by an allowlist sanitizer. Only `recipient_token`, `suppression_scope`, `key_version` and safe opaque metadata leave the Resolver; no phone, destination line number or HMAC input. Preserve current no-execution-data settings: success/error saving none, progress false, manual execution false.

### Inbox Builder currently blocks unmatched STOP

The inactive Intake `pTxJ40js8cVlNUTb` executes Resolver, then `Build PII-Minimized Idempotent Inbox Record`, then an atomic PostgreSQL insert. The Builder's allowed command set already includes `stop_internal_opt_out`, but its actionable status set excludes `stop_unmatched_sender_suppression`. Consequently it writes this receipt with `processing_status=blocked`, not `received`.

The Atomic Claim workflow only claims `received`, `failed_retryable`, or expired `classified` leases; it cannot claim `blocked`. This is currently fail-closed, but means token creation alone would not make unmatched STOP durable.

After the token handoff exists, the Builder may set unmatched STOP to `received` only if every condition is true:
- exact `stop_unmatched_sender_suppression` status and command `stop_internal_opt_out`;
- fixed installation Business_ID present;
- Customer_ID and sender_reference both NULL;
- `suppression_scope=internal_stop`;
- `recipient_token` is lowercase 64-character SHA256 HEX;
- `key_version` non-empty;
- destination line is uniquely verified and represented only by opaque line reference.
Otherwise retain `blocked` with a specific error such as `unmatched_stop_suppression_token_missing_or_invalid`.

### PostgreSQL Inbox schema extension

The existing `phase4_smsir.inbound_receipt_ledger` contract has a primary key on provider + environment + receive ID, nullable sender reference, fixed Business_ID/customer evidence columns, claim-token/lease columns, command vocabulary already updated to START/STOP/11/12, and statuses `received/classified/processed/blocked/failed_retryable/failed_terminal`. Its setup verification asserts there are no raw message-body or phone-number columns.

Add explicit columns `suppression_scope`, `recipient_token`, `key_version`; update the Intake insert SQL and the claimed-row readback SQL. Never overload `sender_reference`; for an unknown sender it remains NULL. Do not persist raw phone, message body, destination-line number, HMAC input or secret.

### Current Processor is not an operational worker

`FBj2RpyGHzu9bnmT` is explicitly named **Synthetic Acceptance Only — Not Live**. Its request validator accepts only five fixed synthetic Receive IDs and its caller policy only allows the acceptance harness `aU3vPUFBROQ6hmuY`. After claiming, it proceeds directly to `Read Current Contact Permission`, which cannot process a row with null Customer_ID / sender_reference.

Do not relax that synthetic allowlist or its identity checks. A separately controlled operational Processor is required. Its unmatched-stop branch must execute after a valid active claim and before Contact Permission read; verify null customer/reference plus fixed Business_ID and token fields; upsert the business-local suppression ledger idempotently; read back the exact row and verify token/scope/version/source Receive ID; then finalize the receipt under the same active claim. Persistence/readback failure must not finalize as processed. The known-contact path remains unchanged.

### Current privacy settings

Resolver, Intake, Atomic Claim, Synthetic Processor and Contact Permission Resolver currently have progress saving disabled and success/error execution-data saving set to none. Preserve those settings around Crypto nodes. Ephemeral Recipient Resolver has success/error data saving none and progress false; manual execution saving is enabled, so keep its tests on synthetic non-phone fixtures only.

### Current state

- Unknown STOP recognition: PASS.
- HMAC token creation: NOT IMPLEMENTED.
- Inbox handoff/claimability: CURRENTLY BLOCKED BY DESIGN.
- Operational no-customer Processor: NOT IMPLEMENTED.
- Durable ledger and two outbound checks: NOT IMPLEMENTED.
- Customer dispatch: BLOCKED.

No workflow, table, SQL object or credential changed during this graph inspection.

---

## Inbound HMAC data path and operational processor boundary — verified graph readback 2026-11-21

### Current inbound Resolver behavior

The current Resolver `KVcYjDlzmSp90ebx` is inactive, caller policy none, and has:
1. `Normalize Inbound SMS and Command` — strict Iranian mobile canonicalization, exact command classification and transient `normalized_mobile`.
2. Local inbound line registry lookup + `Resolve Unique Verified Inbound Business Line` — one verified destination line for this workflow; returns one fixed `business_id`.
3. Contact Permission lookup by exact normalized mobile + the one Business_ID.
4. `Resolve Unique Inbound Sender Contact` — resolves known contact, else for unmatched sender returns no Customer_ID/Recipient_Reference.
5. Invitation and command config checks.
6. `Evaluate Inbound Command Eligibility` — exact unmatched `توقف` returns `status=stop_unmatched_sender_suppression`, `action=no_customer_mutation`, retains the Business_ID from the unique local inbound line, keeps Customer_ID/Recipient_Reference null, and emits no phone or message content.

The raw/canonical mobile still exists only as transient data inside this Resolver. Its workflow settings are explicitly:
- `saveExecutionProgress=false`
- `saveManualExecutions=false`
- `saveDataErrorExecution=none`
- `saveDataSuccessExecution=none`.

### Current Inbox handoff behavior

Intake `pTxJ40js8cVlNUTb` is inactive and has the same execution-data saving controls disabled. Its current sequence:
`Parse Exact 64-bit Receive IDs and Split Messages` → call Resolver → `Build PII-Minimized Idempotent Inbox Record` → atomic PostgreSQL insert.

The current record-builder marks only these states actionable:
- `start_opt_in_candidate_ready`
- `stop_opt_out_candidate_ready`
- `stop_internal_opt_out_candidate_ready`
- `provider_stop_candidate`.

The existing `stop_unmatched_sender_suppression` is **not** actionable. It is therefore written as `processing_status=blocked` today, with no token. The builder currently inserts only the existing inbox fields: provider/environment/receive ID, command, status, opaque sender/line refs, Business_ID/Customer_ID/consent refs and error code. It has no `recipient_token`, `suppression_scope` or `key_version` handoff.

### Existing processor is a test harness dependency, NOT a production worker

- `FBj2RpyGHzu9bnmT` is explicitly `Inbound Receipt Processor (Synthetic Acceptance Only — Not Live)`.
- Its first node hardcodes five synthetic production-environment ReceiveReturnIds (900000001201–900000001205) and drops every other ID.
- Its caller policy is `workflowsFromSameOwner` with only caller `aU3vPUFBROQ6hmuY` (the Synthetic Processor Acceptance harness).
- It is inactive, saves no success/error/manual execution data, and is designed only to prove synthetic known-contact mutations and claims.
- Do **not** add the unmatched STOP production branch to this harness or widen its caller allowlist. Keep all previously accepted synthetic tests immutable unless their test implementation needs a narrow correction.
- There is currently no separately identified operational inbound receipt worker in the Phase 4 workflow search. Intake does not call an operational processor after inserting receipts.

### Required new privacy-safe handoff

1. In the Resolver, exact unmatched STOP can become a HMAC-ready status only after all of these are true: normalized Iranian mobile accepted; exact command is `توقف`; this workflow's destination line resolves uniquely and is verified; the workflow's one fixed Business_ID is available; Crypto credential/key version is available; HMAC succeeds.
2. Compute HMAC while `normalized_mobile` is still transient. The HMAC Value receives a deterministic scope string built from the single fixed Business_ID and canonical +98 number. Do not include message text, receive ID or destination line number in the token input.
3. The Crypto node input item should carry only the minimum required expression input. Since the input string itself contains the phone, rely on the Resolver's already-verified execution retention settings (no success/error/manual data, no progress) and keep those settings when adding the node. Never pin data or save a manual execution with a real phone. Synthetic vectors use non-phone identifiers.
4. Immediately after Crypto, sanitize/allowlist output. The Resolver output to Intake must contain only:
   - `inbound_resolution.status=stop_unmatched_sender_suppression_token_ready`
   - action indicating unmatched-stop ledger persistence only (not CRM mutation)
   - the fixed `business_id`
   - `suppression_scope=internal_stop`
   - `recipient_token` (64 lowercase HEX chars)
   - `key_version`
   - provider/environment/receive ID/time and opaque destination-line reference
   - `customer_id=null`, `recipient_reference=null`
   - explicit no-raw-PII safety metadata.
   It must contain no `normalized_mobile`, sender phone, line number, message text or HMAC input.
5. Any Crypto/credential/key-version/line/Business_ID error returns a blocked resolver status with no token and no customer mutation. Intake must persist as blocked, not actionable.
6. Intake should mark the unmatched STOP as processable only when token format, scope, key version, Business_ID and resolver status are all verified. Otherwise retain `processing_status=blocked`.

### Required inbox schema additions (design only; not applied)

The existing `phase4_smsir.inbound_receipt_ledger` was created by workflow `knOCl0GN6NsZSKzU`. It already has a composite primary key on provider/environment/receive ID; it includes Business_ID/Customer_ID/Consent refs, sender and destination-line references, lease/claim fields, command code, processing state and timestamps. It intentionally has no raw message or raw-phone columns.

Add only explicit token handoff columns:
- `suppression_scope TEXT`
- `recipient_token TEXT` (with an exact lowercase 64-hex CHECK constraint).
- `key_version TEXT`.

Add a check constraint so either all three are null, or scope is exactly `internal_stop`, token matches lowercase 64-char HEX, and key version is non-empty. For a token-bearing unmatched STOP receipt, also require:
- `command_code='stop_internal_opt_out'`
- `business_id` is non-empty
- `customer_id IS NULL`
- `sender_reference IS NULL)
- `consent_record_id IS NULL)
- `permission_source_system IS NULL`
- `permission_source_record_id IS NULL).

Do not put the raw phone, canonical number, text, Crypto secret or HMAC input in this table.

### Dedicated suppression ledger (design only; not created)

Candidate: `phase4_smsir.inbound_suppression_ledger`. One table in this workflow's isolated operational database; not a cross-business lookup service. Suggested explicit fields:
- business_id (fixed installation Business_ID)
- suppression_scope (`internal_stop`)
- channel (`sms`)
- key_version
- recipient_token (lowercase 64-char HEX)
- status (`active`, `expired`, `superseded`)
- effective_at, retain_until (retention decision remains pending)
- source_provider, source_environment
- first_source_receive_id, last_source_receive_id
- opaque source_line_reference
- created_at, updated_at.

Unique idempotency key: `business_id + suppression_scope + channel + key_version + recipient_token`. Repeated receipt IDs are already deduplicated by Inbox PK; a later STOP for the same token should be an idempotent upsert preserving first-seen audit fields and updating last-seen metadata. Do not store a raw phone or message text. Do not create this table until retention, key custodian/recovery and runtime Crypto are approved and proven.

### Operational processor must be a distinct workflow

Create a new locked operational Processor only after the gates pass. It should not reuse/widen `FBj2RpyGHzu9bnmT`:
- Claim one receipt using the existing atomic claim pattern.
- Read all receipt columns including token/scope/key version.
- Before any Contact Permission lookup, branch:
  - unmatched STOP + null Customer_ID + null sender reference + verified Business_ID + valid token fields → upsert suppression ledger, read exact row back, verify exact one active row, then finalize receipt as processed;
  - known sender → existing known-contact START/STOP path;
  - invalid/incomplete token → blocked/retryable, no fallback to customer mutation.
- Receipt finalization is permitted only after ledger readback verifies exact row and claim is still valid.
- The live worker must have its own strict caller policy and operational intake/worker trigger arrangement. The test harness remains restricted to the test caller and inactive.

### Current integration state

No table or column was created. No workflow was changed. The Resolver, Intake, test Processor, test harness and atomic claim remain inactive. Provider POSTs remain disabled.

---

## Exact outbound pre-Attempt and just-in-time integration points — graph readback 2026-11-21

This section supersedes earlier wording that placed the primary outbound suppression check only in the Sender Adapter "before Attempt creation". The live graph shows the Main workflow creates and persists its operational Attempt before invoking the Adapter.

### Verified current graph

**Main Phase 4** `4WbjLyw6AWo229Ym` (inactive, 504 nodes):
`IF Live Dispatch Claim Verified?`
→ `Recheck Contact Permission Before Dispatch (PII-Isolated)`
→ child `Phase 4 — Contact Permission Resolver` (`UHA5Hf6qOV9zJMOO`)
→ `Verify Pre-Send Consent and Recipient`
→ `IF Pre-Send Gate Passed?`
→ `Build Operational Message Attempt Before Send`
→ `Insert Operational Message Attempt Before Send`
→ `Read Back Operational Message Attempt`
→ `Verify Operational Attempt Persistence`
→ `IF Operational Attempt Persisted?`
→ `IF Provider Sender Runtime Ready After Attempt?`
→ `Execute SMS.ir Outbound Sender Adapter` (`zYwfMU6WC4HgqDc2`).

The Main workflow currently creates the Attempt only after the pre-send consent/recipient gate passes. The exact recipient HMAC check must therefore be included in that pre-Attempt gate.

**Contact Permission Resolver** `UHA5Hf6qOV9zJMOO` (inactive, 3 nodes):
`Execute Workflow Trigger`
→ `Read Current Contact Permission`
→ `Resolve and Minimize Contact Permission`.

Its final Code node currently reads `Recipient_Destination` from the permission row, validates it, then explicitly deletes `recipient_destination`, `Recipient_Destination` and `destination` before returning a minimized snapshot to Main. This is the narrowest primary integration point: compute canonical recipient HMAC from the unique verified row, query the one installation's suppression ledger, and pass only a decision/status to Main before PII is discarded.

**Ephemeral SMS Recipient Resolver** `tMvw55ND8RGM1Uh2` (inactive, 8 nodes):
`Execute Workflow Trigger — Outbound Recipient Lookup`
→ `Read Current Contact Permission — Dispatch`
→ `Resolve and Release Recipient Ephemerally`.

This final node currently validates the same permission row and returns the phone destination only transiently to the Sender Adapter. It is the correct location for a second, just-in-time suppression lookup immediately before provider request construction. It must return a fail-closed suppression status and no usable destination on a positive suppression match or any lookup/Crypto failure.

**Sender Adapter** `zYwfMU6WC4HgqDc2` (inactive, 60 nodes):
the parent-handoff branch resolves the outbound line, calls the ephemeral recipient resolver, then validates the attempt/consent/provider contract and reaches the static send lock. Both provider POST nodes are disabled. Keep the adapter's current static send lock and disabled POSTs unchanged.

### Required two-point control

1. **Primary pre-Attempt guard:** in `UHA5Hf6qOV9zJMOO`, after exact one-row permission resolution and before `Resolve and Minimize Contact Permission` discards the phone, compute the fixed-installation HMAC token and query this business workflow's suppression ledger. Return only `suppression_check.status` (e.g. `clear`, `blocked`, `unavailable`), scope and safe evidence reference. Main's `Verify Pre-Send Consent and Recipient` must require exactly `clear`; missing/unknown/unavailable status means pre-send gate false, so no operational Attempt is created.
2. **Just-in-time sender guard:** in `tMvw55ND8RGM1Uh2`, recompute the same canonical token from the current Contact Permission destination and read the same ledger immediately before returning the ephemeral destination to the Adapter. Any active match, stale permission, ambiguous row, Credential error, Crypto error, missing key version, ledger error or readback uncertainty returns no sendable destination and a typed blocked status. Adapter's outbound validator must require explicit `clear` before either provider POST path can be considered.
3. **Inbound creation and processing remain separate:** inbound Resolver `KVcYjDlzmSp90ebx` creates the token only for exact unmatched `توقف` before raw number is discarded; Processor `FBj2RpyGHzu9bnmT` has a dedicated no-customer branch after active claim but before `Read Current Contact Permission`, persists/readbacks the idempotent suppression ledger row, and only then finalizes the receipt.
4. All three paths use the one fixed Business_ID set during this one business workflow's manual setup and the same key version. No runtime tenant selection or cross-workflow search.

### Why two outbound checks are not redundant

The primary guard prevents the system from creating an operational Attempt for a recipient already suppressed at the time of pre-send permission verification. The just-in-time guard catches an unmatched STOP received after that first check but before the provider POST. If the latter blocks after an Attempt exists, Main/Adapter must finalize it as blocked-before-provider, never retry, and retain no claim of sending. This closes the time-of-check/time-of-use gap.

### Important implementation constraints

- Use the existing one-business installation context; do not create a new tenant resolver or second copy of business configuration.
- Do not move raw phone or HMAC input into the Main workflow, Attempt table, or execution evidence. HMAC and ledger lookup occur inside the PII-isolated child workflow(s); only safe decision metadata escapes.
- A missing suppression ledger must not be interpreted as "clear". Before the table is provisioned and verified, outbound dispatch remains blocked.
- The Sender Adapter receives an existing Parent Attempt; it is too late to use the Adapter alone as the primary pre-Attempt guard.
- This is graph inspection/design only. No workflow nodes, credentials, tables, or connections were changed.

---

## Local n8n HMAC schema validation and release lock recheck — 2026-11-21

- n8n connector access returned. Project preference lookup succeeded and reported no saved instance/user/project preferences; no workflow write was required.
- Read the installed n8n node type definition for `n8n-nodes-base.crypto` v2. The generated TypeScript declaration shows `action`, `binaryData`, and the credential reference, but its visible displayOptions for `value`, `type`, `dataPropertyName`, and `encoding` are incomplete/inconsistent for HMAC compared with official docs.
- Tested the complete candidate node configuration through the instance's read-only `validate_node_config`:
  - HMAC + `binaryData=false` + expression-based `value` + SHA256 + output property + HEX: **1/1 VALID**.
  - Negative control without `value`: **rejected as expected**, exact validation error `Required field "parameters.value" is missing. Expected string.`
- This proves the installed node's configuration validator recognizes HMAC Value and accepts the proposed parameter shape. It does **not** prove Credential creation, editor rendering, actual cryptographic runtime output, or that the installed Crypto operation binds the dedicated Hmac Secret credential correctly.
- Credential inventory: type `crypto` = **0** in the Phase 4 project and **0** across all accessible credentials. No create-credential action is exposed through the current n8n tool set. No credential was created.
- Phase 4 workflow safety recheck: search returned **101** workflows matching "Phase 4"; all 101 are inactive. Main workflow `4WbjLyw6AWo229Ym` is inactive (504 nodes); Resolver `KVcYjDlzmSp90ebx` is inactive/unpublished (9 nodes, 0 triggers); Sender Adapter `zYwfMU6WC4HgqDc2` is inactive/unpublished (60 nodes), and both Sandbox and Production POST nodes remain disabled. HMAC suppression table search returned zero tables.
- The host preflight script remains unexecuted, but a read-only host inventory was subsequently completed on 2026-11-21 after Desktop Commander connected. It confirmed n8n 2.45.7, the live `.n8n` volume inventory and the historical/incomplete backup status; no full backup was created and no isolated restore was performed.
- The read-only script was hardened: it no longer captures the full `docker inspect` environment (which could contain the encryption key). It requests only container status/mount metadata and evaluates environment-key presence inside the container, returning only a boolean token. Latest script content SHA: `4f5c88ea7036409dcdf8cdf50abb1da4546e7f55`. It has not been run or PowerShell-parser-tested on the Windows host.
- No workflow execution/test, customer record write, provider API call, or real SMS occurred in this checkpoint.

**Current gate:** HMAC parameter schema validation = PASS (static only); Crypto credential + runtime = NOT TESTED; durable unmatched STOP ledger = NOT IMPLEMENTED; customer dispatch remains BLOCKED.

---

## Exact SQLite backup/restore requirements — verified against current official n8n docs — 2026-11-21

This addendum refines the generic "back up .n8n plus deployment config" wording above.

### Full backup contents for this deployment

The current official n8n Backup and Restore guide says:
- A complete backup of the default SQLite deployment includes the **entire .n8n user folder**. It contains the `config` file (with the credential encryption key) and the SQLite database; if filesystem storage modes are used, it also contains binary and execution data.
- For Docker, the .n8n folder is the persistent volume mounted at `/home/node/.n8n`.
- With SQLite, stop n8n before copying the .n8n folder. Copying while SQLite is being written may create an inconsistent backup. If n8n cannot be stopped, use a consistent SQLite snapshot tool.
- If a custom `N8N_ENCRYPTION_KEY` is supplied through deployment environment, the matching value must be preserved in protected deployment configuration. Do not output or store it in GitHub.
- CLI `--backup` exports include workflows and credentials only; they omit users/roles, execution history/logs, variables and instance settings (including the encryption key). They are not a full-instance recovery backup.

Official source:
https://docs.n8n.io/deploy/host-n8n/keep-n8n-running/backup-and-restore/

### Applying this to the recorded Windows/Docker install

Recorded deployment facts:
- Container: `n8n_core`
- Historical n8n version note: `2.28.7`; superseded by read-only live check `2.45.7` on 2026-11-21
- Named volume: `automation_project_n8n_storage`
- Mount target: `/home/node/.n8n`
- Database: SQLite
- Prior backup directory: `D:\\n8n_backups\\n8n_20261101_214814`
- Prior backup notes establish a container image tar and rollback image tag, but they do **not** establish that the complete named volume/.n8n contents were backed up consistently. This is still **UNVERIFIED**; do not treat the image archive as a full n8n instance backup.

### Required recovery verification

Before creating any Crypto credential:
1. Inspect the existing backup directory and identify whether it contains a complete volume snapshot including both `config` and `database.sqlite`; record filenames/sizes and presence only, never contents of `config`.
2. Check whether the current deployment actually supplies a custom `N8N_ENCRYPTION_KEY` via Compose/env/secret manager; report only presence and source, never its value. If absent, the key should be the one in the .n8n config file.
3. Before a fresh backup, use either a planned n8n stop and full-volume copy, or a documented consistent SQLite backup method. Do not stop the running production instance without a coordinated maintenance window.
4. Restore the full .n8n data into an isolated, disconnected test container on a separate volume and verify the DB opens and a harmless existing credential can be decrypted without exposing its value. Never mount the production volume into the test container read/write.
5. Confirm the rollback image and Compose config match the restore plan. Keep custom environment settings separate and protected.

A read-only host and archive inventory has since been performed on 2026-11-21. It did not create a full backup or prove an isolated restore; the recovery gate remains open.

### CLI backup limitation

Do not accept `n8n export:workflow --backup` plus `n8n export:credentials --backup` as proof of full disaster recovery. These are migration/export copies only. Do not use `--decrypted` credential exports for this HMAC work; that would create plaintext secrets and is unnecessary.

---

## Official n8n Crypto v2 contract and key-recovery clarification — 2026-11-20

This addendum supersedes the earlier uncertainty about whether HMAC exposes a Value parameter in Crypto v2. It does not replace the required live UI/runtime check.

### Documented Crypto v2 configuration

- Official n8n Crypto node documentation explicitly defines HMAC Value when Binary File is off; if binary mode is on, use Binary Property Name.
- HMAC Type supports SHA256; Property Name selects the output JSON property; Encoding supports HEX.
- Official Crypto credential documentation identifies Hmac Secret as the credential field used by the HMAC action.
- n8n 2.22.5 release notes explicitly state Crypto v2 moved Hmac Secret out of node parameters into a dedicated Crypto credential. The legacy V1 text parameter named secret is not the V2 design.
- Expected test-node shape once UI/runtime access returns: Action=HMAC; Binary File=false; Value = expression referencing the temporary hmac_input field (for example, the n8n expression form ={{$json.hmac_input}}); Type=SHA256; Property Name=recipient_token; Encoding=HEX; credential type=Crypto. The exact UI label/name and serialized parameter values must be read back from the installed instance before accepting the node.
- The prior MCP-generated schema omission of HMAC value is a metadata/schema-extraction gap relative to the official docs, not evidence that the actual v2 node lacks the field. Runtime and credential binding remain unproven locally.

Official sources:
- https://docs.n8n.io/integrations/builtin/core-nodes/n8n-nodes-base.crypto/
- https://docs.n8n.io/integrations/builtin/credentials/crypto/
- https://github.com/n8n-io/n8n-docs/blob/main/docs/changelog/release-notes.md (Crypto v2 credential change, n8n 2.22.5)

### Instance encryption key and recoverable backup

- n8n's official setup guide states that, unless a custom N8N_ENCRYPTION_KEY is supplied, n8n generates a random instance key on first launch and saves it in ~/.n8n; credentials are encrypted using this key before database storage.
- The deployment context for this instance is Docker with the named volume automation_project_n8n_storage mounted at /home/node/.n8n, with SQLite stored in that directory. Therefore the next host audit must inspect metadata only from the mounted .n8n directory/config and the deployment environment; it must not print or copy key material.
- n8n's backup/restore guidance says a restored database or credential export cannot decrypt without the matching key. Workflow/credential CLI exports do not include instance settings/key material; a full SQLite restore needs the original .n8n folder (including its config and database) and the deployment configuration. A custom environment-supplied key must be preserved separately in a protected secret store/backup.
- A container image archive alone is not an instance backup. The previous host backup folder must be inspected to confirm whether it contains a consistent snapshot of the full named volume and deployment configuration; that has not been verified.
- Keep the HMAC secret independent from the n8n instance encryption key. Never reuse one as the other.

Official sources:
- https://docs.n8n.io/deploy/host-n8n/configure-n8n/basic-configuration/configuration-examples/set-a-custom-encryption-key
- https://docs.n8n.io/deploy/host-n8n/keep-n8n-running/backup-and-restore

### Version-specific caution

- The earlier recorded local version was 2.28.7; the current operational runtime was read-only rechecked as n8n 2.45.7 on 2026-11-21. The version-specific caution in the official rotation documentation concerns earlier releases before 2.40.3. Do not enable N8N_ENV_FEAT_ENCRYPTION_KEY_ROTATION as part of this Phase 4 HMAC task. No instance-encryption-key rotation is needed to create or use the dedicated Crypto credential.
- Do not change the instance encryption key or replace the existing .n8n config. First verify the current source, full backup, and isolated restore capability.

Official source:
- https://docs.n8n.io/deploy/host-n8n/configure-n8n/security/rotate-encryption-keys/

### Safe preflight acceptance list

Before creating even a disposable credential:
1. Verify the local instance version and identify whether the key comes from the .n8n/config file or a deployment environment/secret store; record only presence and source, never the value.
2. Confirm a recent, consistent backup includes the full named .n8n volume (automation_project_n8n_storage) and Compose/deployment configuration.
3. Confirm a restore drill can start an isolated copy and decrypt a harmless existing credential without modifying production or revealing its value.
4. Obtain owner agreement on custody, access, backup and retention for a separate HMAC secret.
5. Only then create a disposable synthetic Crypto credential through the UI, verify the HMAC Value field and crypto binding, and run synthetic reference vectors with execution data saving disabled.
6. Keep production HMAC secret, suppression ledger and outbound gate implementation blocked until the synthetic runtime and later-contact suppression acceptance both pass.

### Resolver normalization status correction

The earlier §5.2 paragraph describing the then-current replace(/\D/g,"") normalizer as still needing replacement is historical and is superseded by the final implementation dated 2026-11-20:
- strict canonicalizer accepts only explicit Iranian mobile forms, Persian/Arabic digits and permitted separators;
- arbitrary letters/junk, multiple plus signs, extensions, foreign/short forms are rejected;
- final single-business Resolver execution 5589 passed 27/27; post-change line routing execution 5583 passed 5/5.
The current Resolver normalization is accepted for the synthetic contract. Do not repeat those suites without relevant code changes. The HMAC Crypto integration, credential recoverability and durable suppression remain unimplemented.

---

## Latest single-business architecture and test evidence — 2026-11-20

- The owner clarified the deployment model: **one workflow per business**, each with its own Google Drive/storage connection and manual setup. One fixed Business_ID is entered during that setup. There is no runtime customer-to-business lookup, tenant selection, or search across another business workflow.
- The Resolver's inbound line registry is a local check for the line(s) registered to this workflow. All configured line rows in one deployment must carry the same fixed Business_ID; a different business does not exist inside this workflow's data scope.
- The Resolver acceptance harness was simplified from several synthetic Business_ID values to **one** `TEST-BIZ-ONLY`, one inbound line and one business command configuration. The ambiguous recipient test uses two different contact rows with the same recipient number inside that one business.
- Final strict canonicalization Resolver execution **5589**, acceptance row **id 15**, `PH4-INBOUND-SENDER-RESOLVER-2026-11-20-07`: **27/27 PASS**.
- The post-canonicalizer line-routing run **5583**, acceptance row **id 6**, `PH4-INBOUND-LINE-ROUTING-2026-11-20-02`: **5/5 PASS**, also using one business.
- Strict mobile normalization accepts documented Iranian forms and Persian/Arabic digits, rejects letters/multiple plus/extensions/short numbers. The HMAC identity uses the Business_ID fixed at installation, not a value selected by customer lookup.
- Resolver and test harnesses are inactive/unpublished; Resolver caller policy is `none`. Contact, invitation, line and config fixture tables read back zero after tests.
- These results supersede earlier multi-business synthetic Resolver fixtures and the earlier draft language that described runtime business discovery.

---

## Environment verification status — 2026-11-20

- The HMAC design relies on the n8n Crypto credential being recoverable after restoring the n8n database.
- The official n8n docs describe credentials encrypted at rest using `N8N_ENCRYPTION_KEY`; they do not prove that this particular local deployment has a persistent configured value or that its backup bundle contains a recoverable copy.
- A subsequent read-only inspection through the connected Desktop Commander confirmed the running container has no `N8N_ENCRYPTION_KEY` environment variable and the persistent `/home/node/.n8n/config` contains a non-empty `encryptionKey` (value never read or exposed). The Compose file exists without a literal `N8N_ENCRYPTION_KEY` reference; `.env` exists but was not read. Backup recovery of that config key and an isolated restore remain **UNVERIFIED**.
- Do not create a production HMAC credential or any token/ledger until a read-only host-side check confirms key presence without revealing the key value, and the owner confirms where the matching value is backed up securely.
- Required future check should return booleans/metadata only: key configured (yes/no), configured source (compose env / env-file / secret store), backup reference available (yes/no), and backup/restore verification status. Never output the key itself or write it to GitHub.

---

# Phase 4 — Privacy-safe unmatched STOP suppression design draft

## Architecture clarification — one workflow per business (supersedes any multi-business interpretation)
### Single-Business installation identity guard

The design is strictly one workflow installation per Business. The immutable trusted Configured_Business_ID comes from owner-approved installation configuration; it is not discovered from the sender, provider payload, line registry, customer match or model output.

The current read-only Resolver source does not yet enforce this equality: Resolve Unique Verified Inbound Business Line accepts any single verified line row with a non-empty Business_ID and returns that value. Therefore the current source does not prove the single-Business invariant even though the architecture document states it.

Before an inbound line can resolve as unique, require the line row's Business_ID to equal the immutable Configured_Business_ID. A mismatch, missing setting or ambiguous config must fail closed before HMAC generation and before an actionable Inbox receipt. The fixed ID must then be used consistently by command config, Inbox, Ledger, Primary, JIT and Sender Adapter. The line row may supply only its validated opaque line reference, not authority to override the installation tenant.

This guard is not implemented in the current workflow and no line-registry data was inspected during the audit.


Each deployed Phase 4 workflow belongs to **one business only**. The business has its own workflow, its own Google Drive account/storage connection, and its own manual initial setup. During that setup, one fixed `Business_ID` and that installation's SMS.ir line/configuration are recorded.

Runtime behavior must therefore be simple:
- The workflow never searches across businesses, selects a tenant, or asks which business a customer belongs to.
- A customer is handled only inside the one business workflow and storage account in which the workflow was deployed.
- The fixed `Business_ID` is immutable installation configuration, not a per-message discovery result. Inbound line validation must explicitly require every eligible line row's `Business_ID` to equal that fixed setting; merely returning the line row's own `Business_ID` does not enforce the one-Business boundary.
- Internal STOP suppression is scoped to this one deployment/business. Outbound lookup uses the same fixed installation identity.
- Do not build cross-business token comparison, multi-tenant routing, a provider-wide suppression namespace, or extra tenant-resolution layers unless the owner explicitly changes this architecture.



**Date:** 2026-11-20  
**Status:** Design proposal only — NOT approved or implemented  
**Scope:** Persisting a `توقف` event for an inbound sender who cannot yet be mapped to a CRM customer, without storing the sender's raw phone number.

## 1. Why a separate gate is needed

The inbound Resolver now classifies exact `توقف` before customer identity lookup. For a known sender it returns `stop_opt_out_candidate_ready`; the Inbound Receipt Processor has a synthetic 10/10 contract proving immediate revocation/suppression on a known Contact Permission row.

For a sender not found in Contact Permissions, the Resolver returns:
- `status=stop_unmatched_sender_suppression`
- `action=no_customer_mutation`
- no Customer_ID / Recipient_Reference
- no raw number or message in the returned output

The intake builder keeps this outcome blocked. This prevents an unknown sender from creating a customer or granting permissions, but it does not create a durable lookup key that a future outbound attempt can compare. Therefore, this status is a recognized STOP candidate, **not proof of durable suppression for future sends**.

Do not mark unknown-sender internal STOP as operationally applied until this gap is closed.

## 2. Proposed identity token

Use keyed HMAC-SHA-256, not plain SHA-256.

Canonicalization:
1. Convert the inbound sender to canonical E.164 in memory (for this provider, normalized `+98...` form).
2. Compose a deterministic, versioned scope string.
3. Compute HMAC-SHA-256 using an n8n Crypto credential.
4. Persist only the token, never the raw number or message text.

The single-business installation has one fixed `Business_ID`, supplied during manual setup. The internal STOP token input is:

```text
PH4|SUPPRESSION|v1|installation|{Configured_Business_ID}|sms|{Canonical_E164}
```

The configured Business_ID is not discovered from the customer, and no other business IDs are searched. Use one HMAC credential and one suppression ledger for this business workflow. The command `11` remains distinct from `توقف`; do not create a provider-wide cross-installation token scope unless SMS.ir/operator explicitly requires it and the owner later approves that separate design.

## 3. Secret storage and Crypto node — local schema verified; runtime configuration not yet verified

- The connected n8n node registry reports `n8n-nodes-base.crypto` version **2**. Its local TypeScript definition exposes HMAC, SHA256, HEX/BASE64 encoding and a dedicated credential reference slot: `CryptoV2Credentials { crypto: CredentialReference }`.
- n8n's 2.22.5 release notes state that Crypto v2 moved Hmac Secret and Sign Private Key out of node parameters and into a dedicated Crypto credential. The official credential guide calls the field `Hmac Secret`. Do not use V1's text `secret` parameter for this design.
- The official Crypto v2 node guide specifies the HMAC input `Value` when Binary File is off, and `Binary Property Name` when it is on; it also specifies SHA256 and HEX output. The local MCP-generated TypeScript schema did **not** expose the HMAC `value` property (it only showed `value` under the Hash action). This may be a schema-extraction omission, but it is not yet verified against this instance's live node editor/runtime. Before wiring the production node, confirm that v2 exposes `value` as an expression field for HMAC and that credential reference `crypto` is accepted by the editor.
- Read-only credential inventory returns **0** credentials of type `crypto` both when scoped to the Phase 4 project and when listing all accessible credentials. No Crypto credential has been created, and no key has been generated.
- Never put an HMAC secret in Code node source, workflow parameters, expressions, pinned data, execution output, Sheets or GitHub. In V2 the node must use the dedicated Crypto credential reference; never use an old V1 `secret` parameter or pass the raw key through workflow input.
- n8n encrypts stored credentials using the instance encryption key. Before creating any credential, confirm that this deployment's `N8N_ENCRYPTION_KEY` is supplied persistently and that the exact matching value is recoverable under the protected backup policy. A database restore without the matching key can make encrypted credentials unusable.
- The Windows host was later reached for a read-only check: n8n 2.45.7 runs from `automation_project_n8n_storage`; `.n8n/config` contains the instance encryption key and has mode 600. The matching key is not in the active container environment. No new full backup or isolated restore was performed; recovery remains **UNVERIFIED**.
- Generate/store the HMAC secret only through the owner's approved secret-management path. Define custodian, access policy, rotation/versioning, recovery and retention before creating the credential.

References:
- https://docs.n8n.io/integrations/builtin/credentials/crypto/
- https://docs.n8n.io/integrations/builtin/core-nodes/n8n-nodes-base.crypto/
- https://docs.n8n.io/hosting/configuration/configuration-examples/encryption-key/
- https://github.com/n8n-io/n8n-docs/blob/main/docs/changelog/release-notes.md (n8n 2.22.5 Crypto v2 credential change)

## 4. Proposed logical ledger — not created

Candidate table: `Phase4_Inbound_Suppression_Ledger`.

| Field | Purpose |
|---|---|
| `Suppression_ID` | Stable record identifier |
| `Suppression_Scope` | Fixed value `internal_stop` for this business workflow |
| `Business_ID` | The one Business_ID fixed during this workflow's initial setup; never selected per message |
| `Provider_Name` | `SMS.ir` audit metadata; not a tenant/scope selector |
| `Channel` | `sms` |
| `Recipient_Token` | HMAC-SHA-256 token only |
| `Key_Version` | Identifies which HMAC credential/version produced the token |
| `Source_Receive_ID` | Opaque provider receive ID for audit/idempotency |
| `Source_Line_Reference` | Opaque registered line reference, never raw line number |
| `Command_Code` | `stop_internal_opt_out` only; provider/operator `11`/`12` are outside `internal_stop` and require their separately approved provider-policy path |
| `Effective_At` | Effective timestamp |
| `Retain_Until` | Data-retention/purge deadline only; it is not a STOP expiry, opt-in, or send-permission signal |

Lifecycle clarification: an active matching internal STOP remains blocking even after its retention deadline. A past `Retain_Until` must not make an outbound resolver return `clear`. If an active row is due for retention but no approved reactivation/purge transition exists, return blocked/unavailable. A later `شروع` may end suppression only through an explicit approved reactivation with authenticated actor and evidence. A repeated STOP must refresh its retention deadline atomically from an approved policy or fail closed; it must not reactivate while carrying a stale past deadline. The `expired`/`superseded` statuses require explicit authorized lifecycle transitions, not a timestamp-only or generic upsert.
| `Status` | Active / expired / superseded |
| `Source_System` / `Source_Record_ID` | Provenance |

Suggested uniqueness/idempotency scope within this one deployment:
- `Suppression_Scope + Business_ID + Channel + Key_Version + Recipient_Token`
- The table/database and credential are dedicated to the one deployed business workflow. Do not add cross-business lookup or provider-wide uniqueness logic.

No raw phone, message body, customer name or destination-line number is stored. The opaque receive ID and line reference are audit references, not substitutes for the token.

## 5. Required processing rules

1. The workflow's one fixed Business_ID is supplied during its manual initial setup. No runtime business selection, customer-to-business matching, or cross-workflow search is performed.
2. Validate that the inbound destination matches this installation's own registered inbound line; missing, ambiguous, disabled or unverified line fails closed. This is a local line check, not business discovery.
3. Exact `توقف` for a known customer continues through the existing Contact Permission immediate opt-out path.
4. Exact `توقف` for an unknown sender creates an installation-scoped HMAC suppression candidate using the same fixed Business_ID. It does not create a CRM customer or grant consent.
5. Exact `11` remains a distinct provider/operator command. Keep it in the existing per-installation command path; do not introduce provider-wide, cross-installation suppression unless SMS.ir/operator confirms that requirement and the owner separately approves it.
6. Exact `12` never clears internal STOP or grants CRM consent. Re-activation requires provider/operator verification plus the separately approved CRM permission flow.
7. Exact `شروع` must not clear an existing suppression token; it remains subject to the existing invitation/prior-consent and provider reactivation gates.
8. Outbound dispatch computes the same token for a candidate recipient using this workflow's fixed Business_ID and checks this installation's active suppression ledger before creating an Attempt. Any credential, key-version, lookup or ledger failure blocks dispatch.
9. Suppression checks remain independent from message class and SMS.ir line eligibility. Passing one does not imply the other.

### 5.1 Concrete integration point in the existing Phase 4 workflows

The current graph has this order:

`SMS.ir latest receipt → Parse → Normalize Inbound SMS and Command → Validate this workflow's configured inbound line → Resolve Inbound Sender Contact inside this workflow's own Contact_Permissions → Evaluate Inbound Command Eligibility → Build PII-Minimized Inbox Record → Insert into inbound_receipt_ledger → Claim / Processor`.

This is one workflow for one business. Its Business_ID is fixed during manual setup. The inbound line check verifies the line registered for that installation; it does not discover which business a customer belongs to and does not search other business workflows.

The Resolver runs before raw mobile is discarded from the minimized receipt. It is therefore the correct place to compute the HMAC; do not try to reconstruct identity later from `sender_reference` because an unmatched sender has no CRM recipient reference.

Verified change already made: for `stop_unmatched_sender_suppression`, the Resolver preserves the one installation's Business_ID while keeping `Customer_ID=null` and `Recipient_Reference=null`. A synthetic Resolver acceptance confirmed this without customer creation or raw PII output. This is installation-context preservation only, not suppression persistence.

Planned node/data flow (not implemented):
1. In `Evaluate Inbound Command Eligibility`, emit a temporary HMAC input only when `status=stop_unmatched_sender_suppression`, the inbound line is valid for this installation, and the fixed configured Business_ID exists. The canonical HMAC input is `PH4|SUPPRESSION|v1|installation|{Configured_Business_ID}|sms|{canonical_E164}`.
2. Immediately run Crypto v2 HMAC SHA256/HEX using this workflow's dedicated Crypto credential. The HMAC input must come from the temporary item field, not a static literal. Do not create the token for malformed mobiles, an invalid line, `شروع`, unrecognized text or `11/12` until a separate operator-policy decision is documented.
3. Immediately follow the HMAC node with a sanitizing Code node that builds a strict allowlist output. It must discard `normalized_mobile`, raw mobile, destination line number and the temporary HMAC input; retain only `Business_ID`, `Suppression_Scope`, `Recipient_Token`, `Key_Version`, `Provider_Receive_ID`, command/status and opaque line reference. Never log the intermediate item.
4. Add explicit columns to `phase4_smsir.inbound_receipt_ledger` for the token, scope and key version, or define another atomic hand-off table. Do not overload `sender_reference`, which is the existing CRM opaque reference and must stay null for an unknown sender.
5. In the Processor, branch after an active claim but **before** `Read Current Contact Permission` when the claimed row is an unmatched STOP with a verified business scope and token. Upsert the suppression ledger using a unique idempotency constraint, read the exact row back, and finalize the inbox receipt only after token persistence is verified. If any persistence/readback/claim condition fails, leave the receipt blocked/retryable under the claim policy and block outbound.
6. In the Sender Adapter for this same business workflow, compute the token with the same fixed Business_ID and candidate SMS recipient. Query this workflow's suppression ledger before creating the outbound Attempt. The check is fail-closed: unavailable credential, missing key version, Crypto error, missing ledger, query error or ambiguous active rows means **no Attempt and no send**.
7. Keep the existing Contact Permission mutation for known STOP senders. The HMAC ledger is the additional unmatched-sender control. Keep `11` as a distinct command in this workflow; do not build provider-wide or cross-business scope.

The Processor currently expects a verified Customer_ID and a unique Contact Permission row before its contact mutation code. An unmatched STOP must therefore get a dedicated no-customer branch; do not weaken the existing contact identity checks to make it pass.

### 5.2 Strict mobile canonicalization is required before HMAC

The current Resolver normalizer maps Persian/Arabic digits and uses `replace(/\\D/g,"")`. This is acceptable for the existing synthetic contract cases but is too permissive as the final HMAC identity canonicalizer because arbitrary unexpected characters can be silently stripped.

Before any production token:
- Map only the documented Persian/Arabic digits to ASCII.
- Permit only explicitly agreed formatting characters (for example, a single leading `+`, ASCII/Persian/Arabic digits, spaces, parentheses and hyphens); reject all letters, extensions, extra plus signs and other punctuation.
- After removing only permitted separators, accept only explicitly enumerated Iranian mobile forms: `+989xxxxxxxxx`, `00989xxxxxxxxx`, `989xxxxxxxxx`, `09xxxxxxxxx`, and (only if SMS.ir actually returns it) `9xxxxxxxxx`.
- Canonicalize every accepted form to `+98` plus the same ten-digit national mobile suffix. Do not guess country codes or add fuzzy repair.
- The output value may exist only transiently for HMAC calculation. Persist only the HMAC token. Reject malformed input before creating a token.
- Add positive tests for every accepted format/digit set and negative tests for letters, embedded junk, multiple plus signs, extensions, extra/short digits, foreign country codes and ambiguous formats. Verify that all accepted forms for the same number produce the same token.

### 5.3 HMAC vector verification status

The five test vectors in §7.1 were independently recomputed with the standard HMAC-SHA-256 implementation and match their recorded HEX values. This verifies the reference arithmetic and UTF-8/input-scope definition only. It does **not** prove the local n8n Crypto v2 node's runtime configuration, credential binding, UI field mapping, or encryption-key recovery.

## 6. Key rotation and retention

HMAC tokens cannot be re-keyed from the old token alone. A future rotation plan must therefore:
- keep old key versions available for lookup for at least the full retention period of their tokens;
- during a controlled rotation window, compute/check both the old and new token versions;
- write both versions for new events while the dual-key window is active;
- retire the old key only after all records using it have expired or an approved migration has produced new tokens from a legitimate source of the normalized recipient value;
- audit key-version availability on restore before allowing any outbound send.

The exact retention duration, who can read/manage the credential, and global-vs-business operator-stop scope are owner/provider policy decisions. Do not invent them.

## 7. Synthetic acceptance cases required before use

- Unknown sender exact `توقف` creates only an installation-scoped token in this business workflow; no CRM customer or Contact Permission is fabricated.
- Future outbound recipient with the same canonical number in this same workflow computes the same token and is blocked.
- Accepted mobile formats and Persian/Arabic digit variants that canonicalize to the same E.164 number produce the same token.
- A different recipient number produces a different token.
- Duplicate provider receive ID is idempotent; conflicting ID/payload is blocked.
- `11` and `12` remain separate command outcomes; neither silently clears an active internal STOP token.
- Exact `شروع` cannot clear suppression without the approved reactivation process.
- Missing/invalid line mapping does not guess a business.
- Missing HMAC credential, missing key-version support, Crypto node failure and suppression-table read error all fail closed.
- A verified inbound line whose Business_ID differs from the fixed installation Business_ID is blocked before HMAC generation and does not create an actionable Inbox receipt.
- Two different lines with the same fixed Business_ID share that Business suppression scope; a line row or caller cannot override the configured ID.
- Primary/JIT suppression evidence for a different Business_ID blocks before Attempt creation or destination release.
- Raw phone, raw message text, HMAC secret and destination-line number are absent from persisted rows, workflow outputs and test execution evidence.
- Rotation test proves lookups remain effective for every non-expired key version.

### 7.1 Deterministic HMAC test vectors (synthetic only)

These vectors are for a future isolated acceptance harness only. The test key is public synthetic fixture material and **must never be reused as a production key**. The test phone-like inputs are identifiers only and must never be sent to a provider.

Test-only HMAC Secret:
```text
PH4-SYNTHETIC-ONLY-NOT-A-PRODUCTION-SECRET-2026
```

Algorithm: HMAC-SHA-256  
Output encoding: lowercase HEX  
Input encoding: UTF-8  
Canonical inputs and expected output:

| Case | Exact input string | Expected HEX |
|---|---|---|
| One installation + same identity (first write) | `PH4|SUPPRESSION|v1|installation|INSTALL-TEST-01|sms|+999000000001` | `01e7245c5ac8c93a87526a525a51b6053d0d5cc870007ed6da428c14487ad4bc` |
| Same installation + same identity (repeat lookup) | `PH4|SUPPRESSION|v1|installation|INSTALL-TEST-01|sms|+999000000001` | `01e7245c5ac8c93a87526a525a51b6053d0d5cc870007ed6da428c14487ad4bc` |
| Same installation + same identity, alternate accepted formatting | `PH4|SUPPRESSION|v1|installation|INSTALL-TEST-01|sms|+999000000001` | `01e7245c5ac8c93a87526a525a51b6053d0d5cc870007ed6da428c14487ad4bc` |
| Same installation, different recipient | `PH4|SUPPRESSION|v1|installation|INSTALL-TEST-01|sms|+999000000002` | `7e6b022cf973c46a2394aaa72b151530198defb8f0ad9a6c579732492574dea7` |

Expected assertions:
- Repeating the same canonical input under the same installation key returns the identical 64-character HEX token.
- Different accepted phone formatting must be normalized to the same canonical E.164 input before HMAC and therefore returns the same token.
- A different canonical recipient returns a different token.
- No runtime customer-to-business lookup or cross-workflow token comparison exists in this architecture.
- The node output contains only the token; the input phone-like identifier must not be written to a table or emitted by a downstream output.
- The test must run with execution data saving disabled and must not call any SMS.ir endpoint.

These are algorithmic reference values computed for the synthetic fixture key. They do **not** validate the live n8n Crypto credential binding, credential encryption/recovery, HMAC node runtime, or the production key.

## 8. Approval and implementation gates

Do not create the table, credential, Crypto nodes, outbound lookup nodes or data migrations until these are resolved:
1. **Secret custody:** approved owner, creation method, encrypted backup/recovery of `N8N_ENCRYPTION_KEY`, credential access policy and restore test.
2. **Retention:** exact `Retain_Until` policy and legal/business basis for internal STOP and provider/operator STOP records.
3. **Scope:** internal STOP is local to this one business installation. Keep `11` separate; do not implement provider-wide/cross-installation scope without written SMS.ir/operator evidence and explicit owner approval.
4. **Installation configuration:** confirm the single fixed Business_ID and this workflow's own inbound line during manual setup. Runtime logic must not infer a business from the customer or search other business workflows.
5. **Release tests:** run the above synthetic suite and independent outbound pre-send suppression lookup acceptance before any customer dispatch.

**Current decision:** keep customer sending blocked. Exact unknown-sender `توقف` classification = PASS; durable privacy-safe future-send suppression = NOT IMPLEMENTED / RELEASE BLOCKED.


---

## Single-Business installation identity guard — required before any HMAC wiring

**Status:** design requirement confirmed by read-only source inspection on 2026-11-21. No workflow or line-registry data has been changed or read.

The HMAC namespace is installation-scoped, not selected by the inbound line row. The deployment contract is one workflow installation per Business_ID. The inbound line registry validates which registered destination line received the message; it does not choose the Business_ID for that installation.

### Fixed installation authority

- Each installation must have exactly one immutable, trusted `Configured_Business_ID`, established through the protected deployment/setup process.
- It must not be derived from SMS/provider input, the line-registry row, sender/customer matching, a request body, an LLM, or a caller-selected workflow input.
- The mechanism that physically stores/protects this non-secret value is a deployment/configuration decision; until the value is provisioned and read back as one fixed ID, HMAC token generation is unavailable and remains blocked.
- All line rows configured in this installation must belong to the same fixed Business_ID. More than one Business_ID in one installation is not supported by this V1 contract.

### Mandatory inbound resolver comparison

The current saved Resolver `KVcYjDlzmSp90ebx`, version `adb0f2e0-6d5a-4baf-943b-5d6d69875ccc`, was read-only inspected on 2026-11-21. Its `Resolve Unique Verified Inbound Business Line` node checks that the matching row has a non-empty Business_ID, then returns that row's value. It does **not** compare the value to an immutable installation Business_ID. `Evaluate Inbound Command Eligibility` then uses the line-row Business_ID to choose command configuration and to populate the Inbox scope.

This is a design gap, not evidence that a mismatched row currently exists; the actual line-registry values were not read.

Before a line can return `status=unique`, the Resolver must:
1. Obtain the one trusted `Configured_Business_ID` from the protected installation configuration.
2. Validate the exact SMS.ir provider/environment/channel/purpose, enabled/verified/effective/provenance rules already required for the line.
3. Require the exact matching line row's `Business_ID === Configured_Business_ID`.
4. Return `unique` only if the comparison passes. Missing configured ID, missing line Business_ID, mismatch, ambiguous line or unavailable trusted configuration returns a blocked/unavailable status. It must not produce a HMAC input/token or an actionable Inbox receipt.
5. Use `Configured_Business_ID`—not a fresh value copied from the line row—to select the inbound command config and populate the eventual Inbox/ledger business scope after the equality check.
6. Keep the exact opaque `destination_line_reference` from the verified line row as provenance only. It cannot override or widen the installation Business scope.

The same immutable value must be used in the HMAC input, inbound suppression ledger key, Primary outbound check, JIT check and Sender Adapter validation. Each safe `suppression_check.business_id` must equal it. A missing or different Business_ID at any stage is not `clear` and must prevent raw destination release or dispatch.

### Required additional synthetic acceptance cases

These are specification-only additions; existing historical 27/27 resolver tests and 5/5 line-routing tests used one synthetic business and do not cover this new mismatch boundary. Do not rerun them unless implementation changes.

| Case | Input condition | Required result |
|---|---|---|
| BS-01 | Exact verified line row Business_ID equals the fixed Configured_Business_ID | Line may resolve unique; HMAC scope uses the fixed ID |
| BS-02 | Exact verified line row belongs to another Business_ID | Block before command config selection, HMAC, token creation or actionable Inbox receipt |
| BS-03 | Configured_Business_ID is missing, blank or ambiguous | Block; no line can become unique and no token is produced |
| BS-04 | Two different verified line references both belong to the same configured Business_ID | Both stay inside the same installation suppression scope; only line provenance differs |
| BS-05 | Caller/provider/line-row/customer/LLM attempts to override Configured_Business_ID | Ignore untrusted value; mismatch or unavailable config blocks |
| BS-06 | Primary or JIT suppression evidence returns a Business_ID different from Configured_Business_ID | Block; no raw recipient destination is released |
| BS-07 | Inbox business scope or ledger write attempts to use the line-row value rather than the fixed installation ID | Reject before Inbox actionability or ledger persistence |

A multi-Business installation would require a separate approved architecture with explicit tenant-key/domain separation, trusted routing and acceptance tests. Do not silently broaden this V1 single-business installation model.

**Release condition:** do not wire or enable HMAC until the fixed installation Business_ID is provisioned, read back, compared at the inbound line resolver, and covered by the new synthetic mismatch cases. No line data, workflow, database, credential, host or provider operation is authorized by this design note.
