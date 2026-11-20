## Environment verification status — 2026-11-20

- The HMAC design relies on the n8n Crypto credential being recoverable after restoring the n8n database.
- The official n8n docs describe credentials encrypted at rest using `N8N_ENCRYPTION_KEY`; they do not prove that this particular local deployment has a persistent configured value or that its backup bundle contains a recoverable copy.
- A local inspection was attempted through the connected Desktop Commander route, but **no device was connected**. Therefore the Compose environment, secret injection method, backup location and recovery copy of `N8N_ENCRYPTION_KEY` are **not verified**.
- Do not create a production HMAC credential or any token/ledger until a read-only host-side check confirms key presence without revealing the key value, and the owner confirms where the matching value is backed up securely.
- Required future check should return booleans/metadata only: key configured (yes/no), configured source (compose env / env-file / secret store), backup reference available (yes/no), and backup/restore verification status. Never output the key itself or write it to GitHub.

---

# Phase 4 — Privacy-safe unmatched STOP suppression design draft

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

Suggested internal-business scope input:

```text
PH4|SUPPRESSION|v1|business|{Business_ID}|sms|{E164}
```

Suggested operator/provider-level scope input for a provider/operator stop such as `11`:

```text
PH4|SUPPRESSION|v1|provider|{Provider_Name}|sms|{E164}
```

Keep the two scopes separate. The business token must not be comparable across businesses; the provider/operator token may be shared only if SMS.ir/operator policy requires provider-wide blocking.

## 3. Secret storage and Crypto node — local schema verified; runtime configuration not yet verified

- The connected n8n node registry reports `n8n-nodes-base.crypto` version **2**. Its local TypeScript definition exposes HMAC, SHA256, HEX/BASE64 encoding and a dedicated credential reference slot: `CryptoV2Credentials { crypto: CredentialReference }`.
- n8n's 2.22.5 release notes state that Crypto v2 moved Hmac Secret and Sign Private Key out of node parameters and into a dedicated Crypto credential. The official credential guide calls the field `Hmac Secret`. Do not use V1's text `secret` parameter for this design.
- The official Crypto v2 node guide specifies the HMAC input `Value` when Binary File is off, and `Binary Property Name` when it is on; it also specifies SHA256 and HEX output. The local MCP-generated TypeScript schema did **not** expose the HMAC `value` property (it only showed `value` under the Hash action). This may be a schema-extraction omission, but it is not yet verified against this instance's live node editor/runtime. Before wiring the production node, confirm that v2 exposes `value` as an expression field for HMAC and that credential reference `crypto` is accepted by the editor.
- Read-only credential inventory returns **0** credentials of type `crypto` both when scoped to the Phase 4 project and when listing all accessible credentials. No Crypto credential has been created, and no key has been generated.
- Never put an HMAC secret in Code node source, workflow parameters, expressions, pinned data, execution output, Sheets or GitHub. In V2 the node must use the dedicated Crypto credential reference; never use an old V1 `secret` parameter or pass the raw key through workflow input.
- n8n encrypts stored credentials using the instance encryption key. Before creating any credential, confirm that this deployment's `N8N_ENCRYPTION_KEY` is supplied persistently and that the exact matching value is recoverable under the protected backup policy. A database restore without the matching key can make encrypted credentials unusable.
- The local Windows host check could not be performed because no Desktop Commander device was connected. Compose/env-file/secret-store source, backup inclusion and restore test remain **UNVERIFIED**.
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
| `Suppression_Scope` | `business` or `provider` |
| `Business_ID` | Required for business scope; null only for provider-wide scope |
| `Provider_Name` | Provider namespace |
| `Channel` | `sms` |
| `Recipient_Token` | HMAC-SHA-256 token only |
| `Key_Version` | Identifies which HMAC credential/version produced the token |
| `Source_Receive_ID` | Opaque provider receive ID for audit/idempotency |
| `Source_Line_Reference` | Opaque registered line reference, never raw line number |
| `Command_Code` | `stop_internal_opt_out` or `carrier_stop_11` |
| `Effective_At` | Effective timestamp |
| `Retain_Until` | Retention expiry/renewal boundary, subject to policy approval |
| `Status` | Active / expired / superseded |
| `Source_System` / `Source_Record_ID` | Provenance |

Suggested uniqueness/idempotency scope:
- business stop: `Suppression_Scope + Business_ID + Provider_Name + Channel + Key_Version + Recipient_Token`
- provider stop: `Suppression_Scope + Provider_Name + Channel + Key_Version + Recipient_Token`

No raw phone, message body, customer name or destination-line number is stored. The opaque receive ID and line reference are audit references, not substitutes for the token.

## 5. Required processing rules

1. A verified, uniquely resolved inbound business line supplies Business_ID. Missing/ambiguous/unverified line means no inferred business scope; fail closed and retain only the minimized blocked receipt.
2. Exact `توقف` for a known customer continues through the existing Contact Permission immediate opt-out path.
3. Exact `توقف` for an unknown sender creates a business-scoped HMAC suppression candidate. It does not create a CRM customer or grant any consent.
4. Exact `11` remains a separate provider/operator-level stop event. Whether it is provider-global must be confirmed with SMS.ir/operator. Do not silently treat it as equivalent to the internal business STOP.
5. Exact `12` never clears the internal STOP token and never grants CRM consent. Re-activation requires provider/operator verification plus the separately approved CRM permission flow.
6. Exact `شروع` must not clear an existing suppression token merely because it is received. It remains subject to the existing invitation / prior-consent and provider reactivation gates.
7. Outbound dispatch computes the corresponding token for the candidate recipient and checks every applicable scope before creating/sending an Attempt. Any HMAC credential failure, missing key version, lookup error, duplicate/ambiguous token row, or unavailable suppression ledger blocks dispatch; no fallback route or bypass.
8. Keep suppression checks independent from marketing/service message class and from the SMS.ir line-eligibility gate. Passing one does not imply the other.

### 5.1 Concrete integration point in the existing Phase 4 workflows

The current graph has this order:

`SMS.ir latest receipt → Parse → Normalize Inbound SMS and Command → Resolve Unique Verified Inbound Business Line → Resolve Unique Inbound Sender Contact → Evaluate Inbound Command Eligibility → Build PII-Minimized Inbox Record → Insert into inbound_receipt_ledger → Claim / Processor`.

The Resolver runs before raw mobile is discarded from the minimized receipt. It is therefore the correct place to compute the HMAC; do not try to reconstruct identity later from `sender_reference` because an unmatched sender has no CRM recipient reference.

Verified change already made: for `stop_unmatched_sender_suppression`, the Resolver now returns the `Business_ID` from the uniquely verified inbound line while keeping `Customer_ID=null` and `Recipient_Reference=null`. Synthetic Resolver acceptance row id 13 confirms this exact behavior at 19/19 PASS. This is business-scope propagation only, not suppression persistence.

Planned node/data flow (not implemented):
1. In `Evaluate Inbound Command Eligibility`, emit a temporary HMAC input only when `status=stop_unmatched_sender_suppression`, the inbound line is uniquely verified, and a Business_ID exists. The canonical HMAC input is `PH4|SUPPRESSION|v1|business|{Business_ID}|sms|{canonical_E164}`.
2. Immediately run Crypto v2 HMAC SHA256/HEX using the dedicated Crypto credential. The HMAC input must come from the temporary item field, not from a static literal. Do not create the token for malformed mobiles, missing/ambiguous lines, unknown business, `شروع`, unrecognized text, or unsupported `11` scope.
3. Immediately follow the HMAC node with a sanitizing Code node that builds a strict allowlist output. It must discard `normalized_mobile`, raw mobile, destination line number and the temporary HMAC input; retain only `Business_ID`, `Suppression_Scope`, `Recipient_Token`, `Key_Version`, `Provider_Receive_ID`, command/status and opaque line reference. Never log the intermediate item.
4. Add explicit columns to `phase4_smsir.inbound_receipt_ledger` for the token, scope and key version, or define another atomic hand-off table. Do not overload `sender_reference`, which is the existing CRM opaque reference and must stay null for an unknown sender.
5. In the Processor, branch after an active claim but **before** `Read Current Contact Permission` when the claimed row is an unmatched STOP with a verified business scope and token. Upsert the suppression ledger using a unique idempotency constraint, read the exact row back, and finalize the inbox receipt only after token persistence is verified. If any persistence/readback/claim condition fails, leave the receipt blocked/retryable under the claim policy and block outbound.
6. In the Sender Adapter, compute the same token for the candidate Business_ID + SMS recipient and query all applicable active suppression scopes before creating the outbound Attempt. The check must be fail-closed: unavailable credential, no key version, Crypto error, missing ledger, query error, or ambiguous duplicate active rows means **no Attempt and no send**.
7. Keep the existing contact-permission mutation for known STOP senders. The HMAC ledger is the additional unmatched-sender control. Provider/operator `11` remains a separate scope, awaiting provider confirmation; do not implement a provider-global key namespace yet.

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

- Unknown sender exact `توقف` creates only a business-scoped token; no CRM customer or Contact Permission is fabricated.
- Future outbound recipient with the same business/number computes the same token and is blocked.
- Same number under another Business_ID does not match a business-scoped token.
- Duplicate provider receive ID is idempotent; conflicting ID/payload is blocked.
- Provider `11` creates only the provider/operator scope approved by evidence.
- Provider `12` never deletes or bypasses an active internal/provider suppression token.
- Exact `شروع` cannot clear suppression without the approved reactivation process.
- Missing/invalid line mapping does not guess a business.
- Missing HMAC credential, missing key-version support, Crypto node failure and suppression-table read error all fail closed.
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
| Same business + same identity (first write) | `PH4|SUPPRESSION|v1|business|BIZ-TEST-A|sms|+999000000001` | `96ee5f452d5f3711000589181cae5aa9c820cdd8e077e198d34e63c261cd30f6` |
| Same business + same identity (repeat lookup) | `PH4|SUPPRESSION|v1|business|BIZ-TEST-A|sms|+999000000001` | `96ee5f452d5f3711000589181cae5aa9c820cdd8e077e198d34e63c261cd30f6` |
| Same identity, different business | `PH4|SUPPRESSION|v1|business|BIZ-TEST-B|sms|+999000000001` | `24d29bbcf1842f480088075ec2ba5f6bc43b9368ce47a08b8a06b2b6200298d3` |
| Same business, different identity | `PH4|SUPPRESSION|v1|business|BIZ-TEST-A|sms|+999000000002` | `f70f1c7eeecdb2034f05b09ed752e4dfbcb48691a26d17ef36b39de3e689d477` |
| Separate provider scope | `PH4|SUPPRESSION|v1|provider|SMS.ir|sms|+999000000001` | `6817c95ec9c905581796a0017ef5d3c4f08ba5f49b73953263be09fe4d9d3324` |

Expected assertions:
- Repeating the same input under the same key returns the identical 64-character HEX token.
- Changing Business_ID, scope, provider or recipient changes the token.
- Business-scoped and provider-scoped tokens are not interchangeable.
- The node output contains only the token; the input phone-like identifier must not be written to a table or emitted by a downstream output.
- The test must run with execution data saving disabled and must not call any SMS.ir endpoint.

These are algorithmic reference values computed for the synthetic fixture key. They do **not** validate the live n8n Crypto credential binding, credential encryption/recovery, HMAC node runtime, or the production key.

## 8. Approval and implementation gates

Do not create the table, credential, Crypto nodes, outbound lookup nodes or data migrations until these are resolved:
1. **Secret custody:** approved owner, creation method, encrypted backup/recovery of `N8N_ENCRYPTION_KEY`, credential access policy and restore test.
2. **Retention:** exact `Retain_Until` policy and legal/business basis for internal STOP and provider/operator STOP records.
3. **Scope:** business-only internal STOP and provider/operator-wide `11` behavior confirmed with SMS.ir/operator.
4. **Identity binding:** confirm that the inbound destination line uniquely resolves to one Business_ID; never infer tenant/business from sender phone alone.
5. **Release tests:** run the above synthetic suite and independent outbound pre-send suppression lookup acceptance before any customer dispatch.

**Current decision:** keep customer sending blocked. Exact unknown-sender `توقف` classification = PASS; durable privacy-safe future-send suppression = NOT IMPLEMENTED / RELEASE BLOCKED.
