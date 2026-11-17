# Phase 1 — Business_ID Text Format and Business Lifecycle State Machine Candidate

**Date:** 2026-11-17  
**Status:** RECOMMENDED CANDIDATE — OWNER APPROVAL REQUIRED / NOT IMPLEMENTED  
**Purpose:** Reduce unresolved design variation for DEC-01 by proposing the minimum Business_ID and business lifecycle contract consistent with the existing schema and dedicated per-business workflow architecture.

## 1. Recommended Business_ID format

### Recommendation: preserve TEXT as the canonical type

All reviewed M001–M004 tenant-scoped tables use Business_ID as TEXT, and the existing A001 identifier is also text. Converting the canonical key to UUID or a numeric type would create broad FK/data migration cost without a demonstrated benefit.

Recommended contract:
- canonical type remains TEXT in PostgreSQL and Google Sheet reference columns;
- globally unique across the entire control plane;
- immutable after registration;
- opaque identifier, not a business name, channel, address, phone number or secret;
- allocated/imported only by trusted onboarding/control-plane operations;
- reject NULL, empty and whitespace-only values;
- do not silently trim, lowercase, uppercase, coerce numeric values or normalize a supplied ID into a different ID;
- compare exact canonical text under the chosen deterministic collation;
- legacy IDs already issued by an owner-approved source (e.g. A001) are imported unchanged after evidence-backed reconciliation;
- never create a Business Registry row by selecting distinct Business_ID strings out of operational tables.

The ID generation mechanism and accepted character/length pattern remain owner-approved details. A control-plane sequence/opaque generator may be used, but its exact prefix/format should not be invented in code or migration DDL.

### Why not UUID now

- The current SQL model already uses TEXT in composite primary/foreign keys.
- Business IDs such as A001 are already part of the design/history.
- Changing the type would require rewriting every existing tenant FK and all integrations, without solving the current missing-registry problem.
- TEXT preserves backwards compatibility while a separate registry establishes canonical issuance and uniqueness.

## 2. Candidate Business Registry row

Candidate logical columns (physical names remain subject to schema review):

| Field | Candidate definition |
|---|---|
| business_id | TEXT PRIMARY KEY, immutable |
| business_status | Controlled business lifecycle value; exact catalogue/enum owner-approved |
| lifecycle_version | BIGINT NOT NULL, monotonic CAS version |
| created_at | TIMESTAMPTZ server-generated UTC |
| updated_at | TIMESTAMPTZ server-generated UTC |
| lifecycle_changed_at | TIMESTAMPTZ server-generated UTC |
| creation_reference | Non-empty safe owner/onboarding evidence pointer; no secret |

Do not include profile/configuration fields, locale, timezone, currency, source IDs, OAuth principal, credential references, workflow refs, Qdrant collection names, customer data, consent, provider/template entitlements or retention durations in the identity root.

## 3. Recommended minimal Business_Status state machine

Candidate states:

| State | Meaning | Operational effect |
|---|---|---|
| REGISTERED | Canonical Business_ID has been created; onboarding may be in progress | Non-operational; no channel account may be enabled |
| ACTIVE | Business has passed required governance/onboarding checks and is eligible to request operations | Does not itself enable any channel account |
| SUSPENDED | Business operations are paused by an approved lifecycle action | All currently enabled channel accounts are disabled atomically; graceful drain rules apply |
| TERMINATED | Business deployment/account is permanently ended | Terminal state; channel accounts remain disabled; registry/identity history is retained according to approved policy |

These are candidate names and semantics only. They are not owner-approved enum values. Additional state such as PROVISIONING may be needed only if an explicit process distinction is demonstrated; avoid creating a large state machine without an operational need.

### Candidate transitions

| From | To | Candidate rule |
|---|---|---|
| REGISTERED | ACTIVE | Only after required Business Config, initial retention policies, channel/source/deployment prerequisites and explicit approval pass |
| REGISTERED | TERMINATED | Controlled cancellation of onboarding; retain canonical ID and evidence |
| ACTIVE | SUSPENDED | Audited suspension; atomically set all currently enabled channel accounts to disabled |
| ACTIVE | TERMINATED | Audited permanent closure; disable channel accounts, prevent reactivation and begin separate offboarding/retention process |
| SUSPENDED | ACTIVE | Explicit reactivation after readiness review; does not re-enable any channel account automatically |
| SUSPENDED | TERMINATED | Audited permanent closure |

TERMINATED has no outgoing transition. Physical deletion of a Business Registry row is not a normal lifecycle operation.

If the owner requires reactivation from termination, use a new Business_ID and an explicitly linked successor/deployment relationship rather than silently reusing the old tenant identity, unless a separate approved rule says otherwise.

## 4. Separation from channel enablement

Business_Status is only one gate. Keep separate:
- Business_Status: business eligibility in the canonical registry;
- channel_accounts.enabled: one exact provider/channel account operational enablement;
- channel_accounts.verification_status: provider identity verification;
- business config revision status: approval/effectivity of one configuration snapshot;
- workflow deployment lifecycle: state of the dedicated workflow bundle;
- M005 retention policy state: whether each required content class may accept writes;
- per-contact consent/permission: whether an individual recipient may be contacted;
- Provider/template/line entitlement: whether the chosen message operation is permitted.

A Business becoming ACTIVE does not make all channels, sources, credentials, templates, workflows or recipients automatically eligible.

## 5. Suspension and termination behavior

Recommended suspension policy remains GRACEFUL_DRAIN:
- disable all currently enabled channel accounts in the same transaction as the Business_Status transition;
- block new inbound/new provider Update/new conversation or provider batch/new outbound claim;
- exact replay remains idempotent;
- already active conversation work may drain according to existing M002 leases;
- a send already claimed as attempting may still reach the provider; do not say it is cancelled;
- pending outbound intent stays held;
- provider outcomes/receipts remain reconcilable;
- contact permission/consent state is not modified.

Termination should also disable all channel accounts and prevent reactivation. It does not automatically purge customer state, configuration snapshots, provider identifiers, source data, Qdrant or audit. Offboarding, source disconnection, external deletion, retention and customer erasure remain separate audited operations.

Hard-stop semantics require a different sender/poller dispatch fence and multi-API lease-fencing changes; account disablement alone cannot promise cancellation of a pre-claimed provider request.

## 6. Relationship to dedicated business workflows

The Business Registry provides a central control-plane identity and lifecycle record only.

For each Business_ID:
- reusable templates remain centrally versioned;
- a dedicated workflow bundle is materialized for that Business_ID;
- business profile/config, channel accounts, source bindings and credentials are independently bound;
- shared n8n execution infrastructure remains the default capacity layer;
- one shared multi-tenant processing workflow is not introduced by this registry;
- one separate n8n installation per business is not required by default.

## 7. Migration and API implications

If approved:
- retain TEXT for Business_ID in the new registry;
- add FK from channel_accounts, customer_state and identity_operations to the registry using non-cascading delete behavior;
- add identity_operations composite tuple consistency FK in a later additive migration; M004 remains frozen;
- create exact registration/read/lifecycle transition APIs;
- lifecycle transition uses expected lifecycle_version CAS and appends the matching Business-scoped audit event under M005 policy;
- channel enable is a separate exact API that requires Business_Status eligible and full readiness;
- reactivation does not auto-enable channels;
- no direct runtime table DML/DDL; exact function-level grants only.

Potential working migration identifier for discussion: 004a_business_registry (after M004 and before M005). This is only a naming suggestion to avoid renumbering reserved M005/M006; do not use it until the migration owner explicitly approves the identifier and updates all manifest/checksum/CI/rollback files.

## 8. Targeted tests after approval

1. Business_ID TEXT exact-match semantics; blank values rejected; no silent trim/case/numeric coercion.
2. A001 can be imported unchanged with approval evidence.
3. Duplicate Business_ID registration is blocked; exact idempotency retry returns original result.
4. Business_ID cannot be updated or deleted through normal APIs.
5. Invalid state values/transitions are rejected.
6. REGISTERED business cannot enable channel accounts.
7. ACTIVE business can enable only the exact approved/verified account after readiness.
8. SUSPENDED transition disables all currently enabled accounts atomically.
9. Reactivation leaves all accounts disabled until separately enabled.
10. TERMINATED is terminal and cannot be reactivated.
11. Status transition expected-version CAS prevents concurrent stale updates.
12. Lifecycle event and Business_Status update commit atomically with exact M005 policy assignment.
13. Runtime cannot register or change business lifecycle.
14. No status operation changes contact permission/consent or Business Config revision status.

These are candidate tests, not existing PASS evidence.

## 9. Owner decisions required

- Accept TEXT as canonical type and preserve legacy IDs such as A001 unchanged, or request a different ID model.
- Approve the exact Business_ID generation/import authority and allowed text format.
- Accept or change the four candidate Business_Status states and transition table.
- Approve GRACEFUL_DRAIN vs HARD_STOP and whether TERMINATED is terminal.
- Clarify Business_Profile GLOBAL vs Pilot_Business_Config BUSINESS_SCOPED scope semantics separately.
- Approve a migration identifier; 004a is only a suggestion.

No owner decision is presumed.

## 10. Current state

Design candidate only. No migration, SQL, table, Business_ID, registry row, FK, index, role/grant, Google Sheet, Data_Dictionary, Crosswalk, workflow, credential, Provider/SMS operation, Qdrant, Docker or runtime state was changed.
