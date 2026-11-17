# Phase 1 — Business Lifecycle Operational Enforcement and Drain Contract

**Date:** 2026-11-17  
**Status:** STATIC REVIEW + DESIGN DRAFT — OWNER APPROVAL REQUIRED / NOT IMPLEMENTED  
**Scope:** How canonical Business Registry lifecycle is enforced through existing M001–M004 runtime APIs.  
**Purpose:** Ensure Business_Status is an effective control, not just a descriptive field, and define suspension/resumption behavior without editing frozen migrations.

## 1. Executive finding

The current M001–M004 runtime does not read a canonical Business Registry status because that registry table is not yet present. Operational admission and delivery are primarily controlled by `crm_control.channel_accounts.enabled` plus account/identity verification.

A read-only source review confirms these existing behaviors:

| Existing path | Behavior when account is disabled | Result |
|---|---|---|
| M002 `accept_inbound_message` | Exact duplicate can return `duplicate_noop`; a new inbound is rejected | New input stops; idempotent replay remains safe |
| M002 `resolve_inbound_identity` | Requires enabled + verified account before resolving identity-review inbound | No new identity-review work is released |
| M002 `claim_due_conversation_batch` | Does not open a new batch while disabled; an already active batch may still be reclaimed/continued | Previously accepted work can drain; new batch admission stops |
| M002 `read_customer_state_for_inbound` / `commit_customer_state_delta` | Uses existing verified identity and active batch/lease; no direct enabled check found in the inspected code | An already claimed batch can complete internal state processing |
| M002 `commit_response_result` | Active lease and Guard/state checks; no direct enabled check found | Already claimed work may complete its immutable result |
| M002 `create_outbound_intent` | May create a pending intent from an eligible completed response result; no direct enabled check found | A pending intent may be staged while sends are paused |
| M002 `claim_outbound_intent` | Requires enabled + verified account | No new outbound send claim while disabled |
| M002 `record_provider_outcome` | Requires verified account but is not gated on enabled in the inspected path | Final/late provider outcome can still be reconciled |
| M002 `record_delivery_receipt` | Requires verified account but is not gated on enabled | Late delivery/read receipts can still be recorded |
| M003 `record_provider_update` | Exact duplicate/conflict replay is resolved idempotently; a new Update is rejected when account disabled | No new provider journal content is accepted; replay remains safe |
| M003 `claim_provider_update_batch` | Requires enabled + verified account | New provider processing batch is stopped |
| M004 identity operator APIs | Primarily verify channel account identity, not operational enabled status | Identity administration may still be possible while delivery is paused; this requires an explicit governance choice |

This is a static review of committed SQL drafts. It does not establish live database state or prove unreviewed/provider adapter behavior.

## 2. Recommended default: graceful business suspension

For owner review, prefer a **graceful suspension/admission-stop** policy rather than an automatic hard cancellation of all in-flight work.

On a business transition into the approved suspended state, a single transaction should:
1. Lock the canonical Business Registry row and verify the expected current lifecycle revision/state.
2. Lock all relevant `channel_accounts` rows for that Business_ID in deterministic channel/account order.
3. Set all currently enabled account rows to `enabled=false`; do not alter `verification_status`, provider identity, credential binding or prior configuration.
4. Append the lifecycle event and update Business_Status in the same transaction.
5. Commit only if both the lifecycle state and all channel admission flags are updated successfully.

Expected effect through existing API behavior:
- no new inbound event is accepted (exact duplicate replay remains idempotent);
- no new provider Update is journaled (exact duplicate replay remains idempotent);
- no new conversation/provider batch is claimed;
- no new outbound intent is claimed for sending;
- already claimed conversation work may finish its deterministic CRM state/result steps;
- pending outbox intents remain unsent until explicit reactivation/account enable;
- attempting/unknown provider sends are not assumed cancelled; their outcome/receipt APIs remain usable;
- delivery/read receipts and provider outcomes can still reconcile after suspension.

This is a recommendation, not an owner-approved suspension policy.

## 3. Why suspension must not directly delete or rewrite operational history

Suspension should not:
- delete queued inbound messages, provider journal rows, customer states, response results or outbox intents;
- rewrite terminal outcomes or set ambiguous provider attempts to cancelled/failed;
- reset provider cursors, conversation sequences, State_Version, idempotency keys or lease generations without a separately designed operation;
- revoke channel identity mappings merely because the business is suspended;
- delete source bindings, credentials or workflow deployment references;
- purge configuration snapshots or lifecycle audit events.

Suspension is a lifecycle/operational admission control. Retention, identity revocation, source disconnection, config retirement and deployment teardown are independent audited operations.

## 4. Active work and drain semantics — explicit owner choice

The current M002 APIs intentionally allow an already active conversation batch to be reclaimed even when its account is disabled. State read/commit and Guard result commits depend on the exact current identity and active lease, rather than the account enabled flag. This supports controlled completion of work accepted before suspension.

The owner must choose one of:

| Option | Semantics | Consequence |
|---|---|---|
| **GRACEFUL_DRAIN** (recommended) | Stop new admission and new sends; permit already claimed work to reach a safe terminal CRM result; do not create a provider send claim while disabled | Existing processing may still update CRM state after suspension, but no new customer message or outbound send starts |
| **HARD_STOP** | Stop/fence all active conversation/provider leases immediately and prevent further reads/commits/results | Requires additive replacement/hardening of multiple M002/M003 functions, explicit treatment of committed vs uncommitted state deltas and outbox intents, and new recovery tests; it is not achieved by setting `enabled=false` alone |

Do not describe `enabled=false` as a hard stop. It is a new-admission/new-send gate with existing-batch drain behavior.

For GRACEFUL_DRAIN, define whether:
- a currently active batch may continue across a suspension;
- an existing retry-scheduled batch may be reclaimed while disabled (the present query allows active batch reclaim);
- an identity-review item remains blocked until account re-enabled;
- a pending outbound intent created by a batch that finished during suspension is held pending until account re-enabled;
- any accepted but unclaimed inbound rows remain queued until account re-enabled.

The present SQL makes the latter three largely consistent with account-enabled gates, but exact lifecycle wording and owner acceptance remain required.

## 5. Reactivation must not silently re-enable individual channel accounts

A dangerous shortcut would be: set Business_Status back to active and set every channel_accounts.enabled=true.

That would accidentally reactivate accounts that were independently disabled before the business-wide suspension.

Recommended rule:
- Reactivating Business_Status does not automatically enable any channel account.
- Business-level active means the business is eligible to request approved operations, not that every provider account is enabled.
- Each channel account remains disabled until a separate exact channel-account enable operation validates that the business is active, the account identity is still verified, the relevant retention policies are active, the credential/source/template gates are satisfied, and the operator authorizes that account.
- If multiple accounts are available, enable only the explicitly selected account(s). Never restore previous `enabled=true` flags from a stale snapshot without a fresh verification.

This makes Business_Status and Channel_Account_Enabled distinct but composable gates.

## 6. Business enablement readiness contract

A business must not become operational merely because its Business_Status has a candidate active value.

Before any channel account can be enabled, a readiness resolver should verify at least:
1. Canonical Business Registry row exists and is lifecycle-eligible.
2. Business_ID matches the verified channel-account provisioning context.
3. The provider account identity has been verified independently.
4. Required M005 per-business retention policy classes exist, are owner-approved and active for the adapter/feature bundle.
5. Business configuration has exactly one approved current revision and is within its Effective_At/Expires_At interval.
6. The dedicated business workflow bundle has an approved pinned version and remains inactive until its own release gate passes.
7. The selected source bindings/credentials and other resources are independently authorized where that channel/feature needs them.
8. No unresolved high-risk review/hold blocks account enablement.
9. Exact actor/approval evidence and idempotency key are present.

The readiness contract must return bounded reason codes, not raw source/customer/provider data. It must not mark configs, credentials, sources or provider templates as approved merely because the Business Registry is active.

## 7. Transaction locking and deadlock avoidance

A business-wide suspension touches the Business Registry and multiple channel account rows. Future APIs that read Business_Status should use one documented lock order.

Recommended lock order for all new lifecycle-aware APIs:
1. canonical Business Registry row;
2. channel-account rows in deterministic order;
3. conversation/provider cursor/batch state;
4. affected inbound/outbox/identity/config rows, using the established M001–M004 internal order.

Suspension:
- acquires the Business Registry row FOR UPDATE;
- locks account rows FOR UPDATE in stable key order;
- updates enabled flags and lifecycle row/event within one transaction;
- does not reach into conversation/outbox tables to rewrite work for the recommended GRACEFUL_DRAIN option.

Do not add a function that locks channel_accounts and then tries to acquire the Business Registry row if other new functions lock Business Registry first. The old M001–M004 functions do not lock Business Registry because it does not yet exist; future replacements/wrappers must follow one order consistently.

A new migration must prove concurrent suspend vs account-enable, suspend vs inbound acceptance, suspend vs new batch claim, and suspend vs outbound claim under PostgreSQL 17 two-session tests.

## 8. Impact on frozen M001–M004 and implementation strategy

Do not edit M001–M004 or change their checksums.

For the recommended GRACEFUL_DRAIN behavior, an additive Business Registry migration can enforce the business-level state change by atomically disabling all channel accounts. Existing gates in M002/M003 then provide most of the admission and send blocking without rewriting the core functions.

However, all future account provisioning/enabling APIs must require the Business Registry to be lifecycle-eligible. Otherwise an operator could re-enable a channel account under a suspended business.

A separate additive API should:
- register the business and later permit controlled lifecycle transitions;
- suspend the business and disable currently enabled channel accounts in one transaction;
- change Business_Status to active without auto-enabling accounts;
- enable one explicitly selected channel account only after readiness checks;
- return current operational status as Business_Status + account flags + verified identity, not a single misleading boolean.

For HARD_STOP, this approach is not enough. Existing active-batch reclaim and commit APIs would need a separately reviewed additive replacement or fencing guard across every affected function. Do not assume an account flag alone can revoke an already-issued lease.

## 9. New targeted synthetic tests — not existing PASS evidence

After owner approval and additive migration design, add only these business-lifecycle regressions:

1. Suspended Business_ID cannot register/enable a new channel account.
2. Suspend transaction sets every previously enabled account to false and leaves already-disabled accounts unchanged.
3. Any failure in lifecycle audit or account disable causes the entire suspension transaction to roll back.
4. New inbound is rejected after suspension; exact prior duplicate remains duplicate_noop.
5. New M003 Update is rejected after suspension; exact duplicate remains duplicate_noop.
6. New conversation and provider batches are not claimed after suspension.
7. An already active conversation batch behaves exactly according to the approved GRACEFUL_DRAIN or HARD_STOP choice.
8. No new outbound intent is claimed for sending after suspension.
9. An already attempting/unknown send is not silently cancelled; later provider outcome and delivery/read receipts can still be reconciled.
10. Reactivating Business_Status does not enable any channel account.
11. Independently disabled channel account remains disabled through business suspension/reactivation.
12. An explicit channel account enable is rejected unless the business is lifecycle-eligible and exact readiness gates pass.
13. Concurrent suspend vs account-enable is serialized; no channel account ends enabled under a suspended business.
14. Concurrent suspend vs inbound/batch/outbound claim obeys one lock order and produces no partially enabled state.
15. Runtime cannot call business suspend/reactivate or mutate channel-account enabled flags directly.

These tests are additions to a future migration-specific harness. They do not change the frozen 45-scenario register and do not authorize rerunning unrelated accepted test suites.

## 10. Owner decisions to record

- Exact Business_Status enum and transition authority.
- GRACEFUL_DRAIN vs HARD_STOP.
- Whether already claimed batches may complete and whether retry-scheduled active batches can be reclaimed.
- Whether existing pending outbox intents are held until re-enabled or explicitly cancelled through a separate audited action.
- Whether identity administration is allowed while business is suspended.
- Exact channel-account enable/readiness conditions and per-account approval authority.
- Whether business-level lifecycle event audit is appended in M005 or through a separately approved platform bootstrap mechanism.

## 11. Evidence reviewed

- M002 `accept_inbound_message`, `resolve_inbound_identity`, `claim_due_conversation_batch`, `read_customer_state_for_inbound`, `commit_customer_state_delta`, `commit_response_result`, `create_outbound_intent`, `claim_outbound_intent`, `record_provider_outcome`, `record_delivery_receipt`.
- M003 `record_provider_update`, `claim_provider_update_batch`.
- M004 `provision_customer_identity`, `verify_customer_identity`, `revoke_customer_identity`, `rebind_customer_identity`, `list_identity_review_inbounds`.
- `PHASE1_BUSINESS_DEPLOYMENT_CONFIGURATION_CONTRACT_2026-11-11.md`.
- `PHASE1_BUSINESS_TEMPLATE_INSTANCE_AND_SCALING_DESIGN_2026-11-11.md`.
- `PHASE4_CANONICAL_BUSINESS_REGISTRY_API_AND_MIGRATION_PREFLIGHT_DRAFT_2026-11-17.md`.
- `PHASE1_BUSINESS_REGISTRY_MIGRATION_ORDER_AND_M005_BOOTSTRAP_CONTRACT_DRAFT_2026-11-17.md`.

## 12. Current state

Static review and design only. No migration, SQL, table, FK, role/grant, channel-account flag, Business_Status row, Sheet, workflow, credential, Qdrant, Provider/SMS setting, Docker or runtime state was changed. No lifecycle enum or suspension policy was approved.


## 13. M006 polling gate added to graceful suspension

The provisional M006 poll design must follow the same channel-account enabled gate as M002/M003:
- poll lease claim requires account verified + enabled;
- heartbeat must not renew after disablement;
- safe-ack must not advance while disabled, even for already durable page rows; those rows replay as duplicate_noop after reactivation;
- exact lease release remains allowed while disabled;
- a getUpdates request already in flight may return after suspension, but new Update journal writes are rejected by M003 and no safe-ack may advance; the adapter then stops without issuing another request.

This requirement is now recorded in the provisional M006 design addendum. No M006 SQL or API exists yet, so it must be implemented in its first approved version rather than patched into live code.


## 14. Suspension race semantics — outbound and polling work already claimed

The `claim_outbound_intent` API is the authorization boundary for one outbound attempt: it sets the outbox row to `attempting` and returns the payload to the sender. Its transaction finishes before the external HTTP request. Therefore a business suspension can serialize against the database claim, but it cannot retract an attempt that was already claimed before the suspension transaction committed. That worker may still issue the provider request after the business is marked suspended.

The contract must say:
- No new outbound claim may commit after suspension.
- Any attempt already in `attempting` when suspension commits is an in-flight/previously authorized attempt. It may still reach the provider; do not describe it as cancelled or guarantee zero further sends at the instant of suspension.
- Keep the attempt in its existing outcome path. A timeout or unclear result remains `unknown`; do not automatically resend or change it to `cancelled` because of business suspension.
- Continue accepting the exact provider outcome and delivery/read receipt for that attempt while the account is disabled.
- Pending (not yet attempting) intents remain held and cannot be claimed until a separately authorized channel re-enable.

The M006 poll lease has the same pattern: a getUpdates request whose lease was claimed before suspension may still be in flight or may be issued by that already-authorized execution. After suspension, no new poll lease/heartbeat/safe-ack may proceed; a new Update journal write is rejected by M003, and the adapter must stop. An unacknowledged provider page can safely replay after reactivation.

If the owner requires a stronger guarantee than GRACEFUL_DRAIN — e.g. no provider request may begin after the suspension commit — a simple account flag is insufficient. A separate sender/poller dispatch fence must coordinate the final pre-network authorization with the suspension transaction and define what happens when the external request is already sent or its outcome is unknown. Even then, a request already accepted by the provider cannot be recalled unless the provider offers a separately verified cancellation operation. Do not invent such an API.

This race does not alter customer-level consent/opt-out state. Business suspension, channel-account enablement and individual contact permission remain separate controls.
