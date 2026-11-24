# Phase 4 — HMAC node I/O and Resolver caller-allowlist change plan — 2026-11-24

**Classification:** IMPLEMENTATION PLAN ONLY — NO n8n CHANGES MADE.
**Scope:** The narrow Resolver child path for unmatched internal STOP and its parent Intake caller.

Related:
- PHASE4_RESOLVER_DECISION_LOGIC_CORRECTION_CANDIDATE_2026-11-24.md
- PHASE4_INBOUND_ROUTING_AND_HMAC_HANDOFF_CONTRACT_CANDIDATE_2026-11-24.md
- database/functions/2026-11-24_phase4_suppression_episode_atomic_api_contract.md
- PHASE4_SUPPRESSION_LEDGER_LIFECYCLE_STATIC_GAP_REVIEW_2026-11-23.md

## 1. Reusable exact Crypto node shape

Read-only inspection of inactive synthetic harness wnHmGQaXwn0Y2Lwp confirms its Crypto v2 node uses:

    {
      "action": "hmac",
      "binaryData": false,
      "type": "SHA256",
      "value": "={{ $json.hmac_input }}",
      "dataPropertyName": "recipient_token",
      "encoding": "hex"
    }

The node's credential binding is absent. A fresh list_credentials(type='crypto') returned **zero** accessible Crypto credentials. The synthetic HMAC harness still requires the owner-created **Phase4 HMAC Synthetic Test Only** credential before it can be exercised.

Do not invent a credential ID or treat the currently unbound harness as a passing n8n runtime test.

## 2. Proposed Resolver placement and branch

The Crypto node belongs inside Resolver KVcYjDlzmSp90ebx, not in parent Intake, because only the Resolver has access to the transient canonical mobile and the unique verified destination-line resolution.

Proposed narrow path:

1. Normalize Inbound SMS and Command produces transient canonical mobile, command, exact Provider receive ID and raw destination line number.
2. Existing line resolver yields business_line_resolution.status and the opaque line reference.
3. Existing sender resolver distinguishes verified-known, not-found, ambiguous and unverified mappings. Correct F13 first: known STOP must require permission_verified=true; unique-but-unverified is blocked/review.
4. The routing decision allows the HMAC path only for stop_unmatched_sender_suppression, where:
   - command is exact stop_internal_opt_out;
   - Iranian mobile normalization is valid;
   - Provider event ID/time are valid;
   - destination line is unique, enabled, verified and current;
   - sender state is genuinely not_found, not ambiguous or unique-but-unverified.
5. Build the fixed input:
   PH4|SUPPRESSION|v1|installation|<verified-line-Business_ID>|sms|<canonical-mobile>.
6. Crypto v2 HMAC-SHA256 node writes lowercase hex to recipient_token.
7. Immediately pass through a sanitizer node that removes hmac_input, normalized_mobile, canonical mobile, raw mobile, raw message, actual line number, and any transient lookup objects. It returns only the approved inbound_resolution, recipient_token, and key_version.
8. All other command branches bypass Crypto. No token is produced for START, carrier 11/12, known-customer STOP or unrecognized input.

The HMAC domain format version v1 is separate from the key-version metadata. Do not mix k1 into the HMAC input unless a separately reviewed format change says so.

## 3. Key-version metadata and credential mapping

The Crypto credential stores the HMAC secret; the key version is separate, non-secret metadata.

Before production use there must be an owner-controlled mapping that binds:
- the approved current write key version;
- its exact n8n Crypto credential;
- the retained lookup key versions required by the outbound dual-check contract;
- activation/retirement status and key-custody/recovery metadata.

Do not hard-code a production key version or assume k1 is approved merely because a synthetic test model names it. Do not use Phase4 HMAC Synthetic Test Only outside synthetic acceptance.

If key credential/version is absent, duplicated, mismatched or unavailable, Resolver must return an unavailable/blocked route and emit no token. No fallback to raw SHA-256, plaintext, an older unapproved key or an empty secret is allowed.

## 4. Safe parent Intake contract

The Resolver's returned parent payload for unmatched STOP may contain only:
- Provider name/environment/receive ID/source endpoint/received_at;
- command_code='stop_internal_opt_out';
- verified-line Business_ID pending a database-resident immutable installation ID comparison;
- opaque destination_line_reference;
- recipient_token and key_version;
- safe status/error and test/run correlation IDs that do not contain PII.

It must not contain:
- raw or canonical mobile;
- raw message text or command text;
- actual destination line number;
- hmac_input;
- HMAC secret or credential fields;
- customer_id, sender reference, consent record or permission-source data for an unmatched sender.

Parent node Build PII-Minimized Idempotent Inbox Record must verify that the two token fields are present only for the unmatched internal STOP branch and that all customer/consent fields are NULL. It must not fabricate suppression_scope; set the fixed internal STOP scope only after route validation. If migration remains unapplied, do not silently discard the token fields or claim the suppression feature is active.

The eventual Intake database API must independently check immutable installation Business_ID and exact Provider conflict fingerprint; Resolver output alone is not authoritative.

## 5. Caller allowlist change plan (not applied)

Current Resolver:
- callerPolicy=workflowsFromAList;
- callerIds=JCFoBa08yPxjsoOF,ISWeJFRH6QF63oHG.

Existing allowed callers:
- JCFoBa08yPxjsoOF — Inbound Sender Resolver Acceptance;
- ISWeJFRH6QF63oHG — Inbound Destination Line Routing Acceptance (Synthetic Only).

Intake parent:
- pTxJ40js8cVlNUTb — SMS.ir Latest Inbound Intake (Manual / Locked);
- its Execute Workflow node calls Resolver ID KVcYjDlzmSp90ebx;
- parent ID is currently absent from Resolver callerIds.

Minimal intended allowlist after a future approved config change:
JCFoBa08yPxjsoOF,ISWeJFRH6QF63oHG,pTxJ40js8cVlNUTb.

Do not use an all-workflows policy or wildcard. Before changing settings:
1. read current user/project preferences and fresh full Resolver/Intake graphs;
2. confirm both workflows are still inactive and no unexpected version drift exists;
3. update only Resolver callerIds, preserving callerPolicy;
4. read back and verify exactly the intended three IDs;
5. run only the isolated synthetic caller test, then verify no real provider request and exact fixture cleanup.

No settings are to be changed until the planned synthetic credential/runtime and route test dependencies are ready. This is a plan, not an instruction to activate or run destructive Intake.

## 6. Execution-data minimization

Current read-back shows both Resolver and parent Intake have:
- saveExecutionProgress=false;
- saveManualExecutions=false;
- saveDataErrorExecution='none';
- saveDataSuccessExecution='none'.

These values must remain unchanged during the planned synthetic HMAC/caller test and be re-read before any run. The test should return only boolean pass/fail, vector case labels and counts; never input/mobile/token/secret.

## 7. Synthetic acceptance sequence

1. Owner creates disposable synthetic Crypto credential through the n8n UI using the documented public fixture value. It must not be used in production.
2. Inspect the unbound harness, bind only the synthetic credential, execute once manually, verify exact vector equality, and delete the synthetic credential through the UI afterward. No secret should be read back or logged.
3. Add isolated route fixtures for unmatched, verified-known, unique-unverified, ambiguous, invalid-line and carrier 11/12 cases.
4. Only after read-back and caller allowlist minimal update, test Resolver → HMAC → sanitizer → parent handoff using non-routable +999 mobile fixtures.
5. Verify that the parent output contains only token/key version and approved metadata, and no canonical/raw mobile, message text, line number or HMAC input.
6. No live Intake GET, no Provider API, no production DB writes, no actual SMS send.

## 8. Open gates

- Synthetic Crypto credential currently absent; no Crypto credentials are available through n8n metadata.
- Production HMAC credential and key-version/retained-key registry are not approved.
- Business_ID immutable DB binding and Intake conflict API are not implemented.
- HMAC token columns/migration are still unapplied.
- PostgreSQL Runtime/Audit login credentials and actual n8n authentication tests remain open.
- Resolver caller allowlist excludes Intake.
- F13 unique-but-unverified contact routing must be corrected before this branch can be tested.
- Retention/reactivation/key custody policies remain owner decisions.
- Carrier/operator 11 semantics and approved provider line class/content/tariff evidence remain open.

## 9. Non-actions

No n8n settings, workflow nodes, credentials or connections were changed. No test was executed. No HMAC was computed. No database or provider was accessed or modified. No customer dispatch, activation/publication, migration/cutover, or Phase 1/Stage change occurred.
