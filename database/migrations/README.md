# Migration 001 — Phase 1 canonical PostgreSQL schema

**Status: design draft only; not applied.**

Files:
- `001_phase1_canonical_runtime_schema.sql` — baseline relational schema.
- `001_phase1_canonical_runtime_schema.rollback.sql` — explicit reverse-order rollback.

## What this migration establishes
- Trusted tenant/channel-account registry and scoped provider identity map.
- One durable inbox: `crm_runtime.inbound_messages`.
- One conversation sequencing/lease row: `crm_runtime.conversation_state`.
- Deduplicated inbound conflict journal.
- Immutable response batch/result separation.
- Versioned customer-state projection and append-only state-delta journal.
- Separate outbound intent/provider outcome lifecycle.

## Deliberately not included
- No application of SQL to the live or synthetic database.
- No login roles, passwords, n8n credentials, secrets, provider tokens, grants or workflow changes.
- No stored procedures/functions yet. The atomic API must be designed and tested separately:
  `accept_inbound_message`, `claim_due_conversation_batch`,
  `heartbeat_conversation_lease`, `commit_customer_state_delta`,
  `create_outbound_intent`, `claim_outbound_intent`,
  `record_provider_outcome`, `record_delivery_receipt`.
- No legacy Google Sheets import or write-back. The resolved legacy-column policy remains fail-closed and read-only.
- No assumption that provider message ID alone is a stable idempotency key.

## Mandatory review items before approval
1. Resolve the nullable composite identity foreign-key behavior for unresolved participants. The current DDL includes an explicit review note and must not be considered production-ready until validated.
2. Decide whether provider account credentials are referenced by an opaque secret-manager reference or a separately provisioned n8n credential ID. Never store tokens in this table.
3. Validate retention/partitioning, payload minimization, PII deletion, and index choices against actual volume.
4. Define exact status transitions and atomic function signatures/locking order.
5. Compute the migration checksum using the documented normalized-file procedure: hash the complete file with the 64-zero sentinel unchanged, then replace only that sentinel with the resulting digest. Recompute if any other byte changes.
6. Run parser/DDL validation and rollback rehearsal on a disposable PostgreSQL 17 database, then test duplicate, conflict, concurrency, lease fencing, state-version race, and ambiguous provider outcomes.
7. Use a dedicated non-superuser migration identity and a separate least-privilege runtime identity. Do not use bootstrap `crm_app` in workflows.

## Execution policy
No migration should be applied until the owner explicitly approves the isolated synthetic target, backup, exact migration checksum, rollback plan, and write scope. Main workflow `bale_crm 2` remains inactive/unpublished.
