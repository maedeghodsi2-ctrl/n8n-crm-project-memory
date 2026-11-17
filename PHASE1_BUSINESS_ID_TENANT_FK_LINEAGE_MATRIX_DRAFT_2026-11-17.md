# Phase 1 — Business_ID Tenant Root and Foreign-Key Lineage Matrix

**Date:** 2026-11-17  
**Status:** STATIC SCHEMA REVIEW / DESIGN DRAFT — NOT IMPLEMENTED  
**Scope:** Current M001–M004 SQL drafts and planned Business Registry / M005 / M006 extensions.  
**Purpose:** Identify the actual tenant roots, inherited FK chains and additive constraints needed when the canonical Business Registry is introduced.

## 1. Finding

The present migration drafts do not contain a canonical Business Registry table. Three current tables carry Business_ID at tenant-root or repeated-scope level and need direct Business Registry reference review:

1. `crm_control.channel_accounts`
2. `crm_runtime.customer_state`
3. `crm_identity.identity_operations`

The rest of the current M001/M003 operational tables are mostly children whose tenant identity is inherited through composite FKs to one of these root entities or their descendants. The migration should strengthen these roots and preserve existing composite relationships; it should not add arbitrary redundant FKs to every table.

## 2. Current tenant root matrix

| Table | Business_ID representation | Current parent/constraint | Required Business Registry treatment |
|---|---|---|---|
| `crm_control.channel_accounts` (M001) | `business_id text NOT NULL`, part of composite primary key (business_id, channel, channel_account_id) | No FK to a business table exists in M001 | Add direct FK `business_id → business_registry.business_id` only after approved ID import/backfill and orphan preflight |
| `crm_runtime.customer_state` (M001) | PK (business_id, customer_id) | No FK to channel_accounts or a business table | Add direct FK to Business Registry. Customer state can exist without a channel account, but must not exist for an unregistered business |
| `crm_identity.identity_operations` (M004) | Stores business_id, channel, channel_account_id plus identity_id | FK `identity_id → customer_channel_identities.identity_id` only; no direct Business Registry FK and no FK tying repeated scope columns to identity_id | Add direct Business Registry FK and separately enforce identity/scope tuple consistency in an additive migration after preflight |

## 3. Child relationship lineage

### 3.1 Identity and conversation path

```text
business_registry
  └── channel_accounts
        ├── customer_channel_identities
        │     └── inbound_messages (identity reference + conversation reference)
        ├── conversation_state
        │     ├── inbound_messages
        │     │     ├── inbound_conflicts
        │     │     └── customer_state_events (also references customer_state)
        │     │            └── customer_state_event_conflicts
        │     ├── response_batches
        │     │     └── response_results
        │     │            └── response_result_conflicts
        │     ├── outbound_outbox
        │     │     ├── outbound_intent_conflicts
        │     │     └── outbound_delivery_receipts
        │     │            └── outbound_receipt_conflicts
        │     └── coordinator_events
        └── outbound_delivery_receipts
```

### 3.2 Customer-state path

```text
business_registry
  └── customer_state (business_id, customer_id)
        └── customer_state_events
              └── customer_state_event_conflicts
```

The inbound/customer-state event relation also binds each event to the corresponding inbound message and its Business_ID/Customer_ID. Keep that composite scope validation; the new Business Registry FK does not replace it.

### 3.3 Provider transport path (M003)

```text
business_registry
  └── channel_accounts
        ├── provider_update_cursors
        │     └── provider_update_batches
        │           └── provider_update_journal
        │                 └── provider_update_conflicts
        ├── provider_update_journal (also has channel-account FK)
        └── provider_update_operations
```

M003's cursor/journal/operation rows are already scoped through channel-account or cursor FKs. Once the channel-account FK is validated, that chain becomes transitively Business-Registry-backed. Do not duplicate direct Business Registry FKs on every provider child without an explicit reason.

## 4. M004 identity_operations consistency gap

The M004 `identity_operations` table contains:
- `business_id`
- `channel`
- `channel_account_id`
- `identity_id`

It has an FK on `identity_id` alone, but the current definition does not enforce that the repeated Business_ID/channel/account columns are the same values as the referenced identity row. A direct Business Registry FK proves only that the Business_ID exists; it does not prove that the operation belongs to that identity's tenant/account.

A candidate additive correction (not SQL to apply yet) is:
1. ensure `customer_channel_identities` has a unique candidate key over `(identity_id, business_id, channel, channel_account_id)` (identity_id is already a PK, but the composite unique key is needed as an FK target);
2. add a composite FK from `identity_operations(identity_id, business_id, channel, channel_account_id)` to that candidate key;
3. preflight every existing identity_operations row for exact tuple match and stop on any mismatch;
4. preserve the existing identity_id-only FK only if redundant-FK policy/rollback review says it is useful; otherwise replace it in the additive migration with an exact reversible change.

Do not edit M004. Any correction must be additive, checksum-safe, rollback-guarded and covered by a targeted synthetic negative test proving a mismatched tenant tuple is rejected.

## 5. Future registry / M005 / M006 relationship map

| Future object | Expected Business_ID authority check |
|---|---|
| `crm_control.business_registry` | Canonical root; immutable Business_ID primary key |
| `crm_control.business_lifecycle_events` | Direct FK to Business Registry; retention assignment under `business_lifecycle_audit` policy |
| `crm_control.retention_policies` (M005) | Direct FK to Business Registry; unique Business_ID + record_class + policy_version; no orphan policy rows |
| `crm_control.retention_holds` / targets (M005) | Hold Business_ID must resolve to Business Registry; target must be validated against an exact allowed entity/scope |
| `crm_control.retention_purge_runs` (M005) | Per-business run must FK to Business Registry; platform-scoped runs require a separately explicit platform scope rather than a fake Business_ID |
| M006 poll cursors/failures/operations | Account scope derives from verified channel_accounts and each record class must carry its exact M005 policy reference |
| Later source connections/bindings/sync jobs | Direct Business Registry FK; source binding must also be constrained to a source connection with the same Business_ID |
| Phase 4 config revision ledger | Direct Business Registry FK; one revision history stream per canonical Business_ID |

No table name/constraint/index or SQL migration is authorized by this matrix.

## 6. Preflight queries/checklist (read-only in approved sandbox only)

Before any FK is added:
- Inspect the migration ledger/checksum state; do not infer live DB contents from repository SQL.
- Count rows and distinct Business_IDs independently in channel_accounts, customer_state and identity_operations.
- Test NULL/empty/whitespace and malformed IDs against the owner-approved ID format.
- Compare distinct tenant IDs with the owner-approved onboarding/import list; do not treat operational rows as an authority to create businesses.
- For identity_operations, left-join by identity_id and compare the repeated business/channel/account tuple against the referenced identity row.
- Inspect dependent-table row counts/constraints; report only bounded aggregate and sanitized orphan/mismatch counts.
- Stop on any orphan, duplicate, malformed ID or cross-tenant tuple mismatch.
- Apply FKs only after the approved business registry rows exist and every preflight discrepancy is resolved.

No live database read or write was performed in this design review.

## 7. Required negative tests after approval

1. channel_accounts insert with unknown Business_ID is rejected.
2. customer_state insert with unknown Business_ID is rejected even when no channel account exists.
3. identity_operations insert with unknown Business_ID is rejected.
4. identity_operations whose identity_id belongs to a different Business_ID/channel/account is rejected.
5. child records remain subject to their existing composite FK constraints after registry FK addition.
6. registry rollback refuses if channel/customer/identity/audit/policy rows still reference it.
7. M005 retention policy and hold targets cannot reference a non-existent Business_ID.
8. M006 poll data cannot be accepted without the verified channel-account chain and exact retention policy.

These are proposed targeted tests, not existing PASS evidence.

## 8. Current state

Static read-only schema review only. No M001–M004 files were edited; no new migration, registry table, FK, index, data backfill, role/grant, Sheet value, workflow, credential, Qdrant object, Provider/SMS call, Docker change or runtime mutation occurred.

## 9. Source files reviewed

- `database/migrations/001_phase1_canonical_runtime_schema.sql`
- `database/migrations/003_phase1_provider_update_ordering.sql`
- `database/migrations/004_phase1_identity_lifecycle.sql`
- `PHASE1_BUSINESS_DEPLOYMENT_CONFIGURATION_CONTRACT_2026-11-11.md`
- `PHASE1_BUSINESS_SOURCE_BINDING_DESIGN_2026-11-10.md`
- `PHASE1_M005_RETENTION_OWNER_DECISION_MATRIX_2026-11-10.md`
- `PHASE1_RETENTION_005_SCHEMA_AND_PURGE_DESIGN_2026-11-10.md`
- `PHASE4_DEC01_CANONICAL_BUSINESS_REGISTRY_GAP_AND_CONTRACT_DRAFT_2026-11-17.md`
