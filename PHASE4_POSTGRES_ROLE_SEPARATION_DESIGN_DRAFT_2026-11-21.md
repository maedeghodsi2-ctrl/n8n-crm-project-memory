## Latest implementation status — 2026-11-23 (P4-0012/P4-0013)

The two roles in this design were provisioned in `crm_state` and their grants verified. Current auth state is deliberately **NOLOGIN with no password** until the owner sets independent passwords out of band:
- `phase4_smsir_runtime`: SELECT/INSERT/UPDATE only on Inbox; no DELETE/TRUNCATE/CREATE; no `inbound_action_confirmation`.
- `phase4_smsir_audit`: SELECT only on Inbox.
- Both NOSUPERUSER/NOCREATEDB/NOCREATEROLE/NOREPLICATION/NOBYPASSRLS/NOINHERIT, no memberships.

A follow-up `pg_hba_file_rules` audit found local socket and loopback rules use `trust`; remote TCP uses `scram-sha-256`. Both roles were therefore changed from LOGIN to NOLOGIN immediately after provisioning, to prevent passwordless local/loopback authentication. Read-only verification confirms `rolcanlogin=false` and `rolpassword IS NULL`.

No n8n Postgres credentials were created, and no workflow binding was changed. The latest read-only n8n inventory found the old `CRM PostgreSQL - Local` credential on 38 nodes across 19 inactive workflows. See `PHASE4_POSTGRES_LEAST_PRIVILEGE_ROLES_PROVISIONING_2026-11-23.md` for the current inventory and exact results.

The 2026-11-21 live audit below is historical evidence from before role provisioning; its statement that the two roles were absent is superseded by this update.

---

## Role-collision and membership preflight — execution 5641

The read-only preflight confirmed:
- Current DB user is crm_app and current DB is crm_state.
- crm_app is a superuser and owner of database/Phase 4 schema.
- phase4_smsir_runtime does not exist; phase4_smsir_audit does not exist.
- No role membership rows exist for either proposed role because they are absent.
- PUBLIC has CONNECT on crm_state, but no USAGE/CREATE on phase4_smsir.
- The SQL draft now explicitly grants CONNECT to each proposed role; it does not rely on PUBLIC CONNECT.
- This was SELECT-only; no role or grant changes were performed.

The read-only schema audit workflow itself still has the current superuser credential attached. After the audit role is created and validated, rebind this workflow to the audit credential; do not continue routine audits with the admin credential.

---

# Phase 4 — PostgreSQL role separation and least-privilege design

**Status:** Design draft only. No role, credential, grant, or live database setting was changed.

## Live privilege finding

Read-only execution 5640 of the schema audit workflow returned:
- PostgreSQL 17.11.
- transaction_read_only=off for the current session.
- The current n8n credential has SUPERUSER=true and BYPASSRLS=true.
- It owns the Phase 4 Inbox table.
- It can create roles, databases and schema objects.
- It has SELECT, INSERT, UPDATE, DELETE and TRUNCATE on the Inbox table.

The audit query used none of those write permissions; it only read schema/catalog metadata. No DDL/DML ran.

## Workflows found using CRM PostgreSQL - Local

At least these 12 inactive Phase 4/CRM workflows bind the same credential:
- Phase 4 — PostgreSQL Atomic Inbox Ledger Setup (knOCl0GN6NsZSKzU)
- Phase 4 — Blue Opt-Out Confirmation Ledger Setup (ruxQWDmdP9bsx6rN)
- Phase 4 — Atomic Inbound Receipt Claim (Lease) (uTt310wBfXonVoVc)
- Phase 4 — Inbound Receipt Processor (Synthetic Acceptance Only — Not Live) (FBj2RpyGHzu9bnmT)
- Phase 4 — Inbound Processor Diagnostic (Read Only) (2dAXFgXQF32mH4Ed)
- Phase 4 — PostgreSQL Inbox Final Audit (PDeBgsING5jMK1KJ)
- Phase 4 — PostgreSQL Claim Lease Acceptance (VAAtDFBor10Wf69L)
- Phase 4 — PostgreSQL Inbound Atomic Idempotency Acceptance (4zrqHBbUTuewsQiA)
- Phase 4 — PostgreSQL Inbox Ledger Fixture Cleanup (s8h6dc2LWMVQj173)
- Phase 4 — PostgreSQL Read-only Capability Check (3AEW43jzap3P4GtM)
- CRM PostgreSQL Credential Smoke Test (aZzUXoe9lZBk77sQ)
- Phase 4 — Read-only PostgreSQL Inbox Schema Audit (2kRpcbVnRpxO6ncD)

All 12 inspected workflows are inactive. The atomic claim is allowlisted to the synthetic-only Processor. The only Processor found is itself synthetic-only. Keep it unchanged. No production Phase 4 workflow is currently published to use this database route. Do not activate any of them during credential hardening.

## Required split

### Runtime role

Proposed PostgreSQL login role: phase4_smsir_runtime.

Allowed:
- CONNECT to the Phase 4 database.
- USAGE on schema phase4_smsir.
- SELECT, INSERT, UPDATE on inbound_receipt_ledger.
- After it exists, SELECT, INSERT, UPDATE on inbound_suppression_ledger.

Not allowed:
- SUPERUSER, BYPASSRLS, CREATEDB, CREATEROLE, REPLICATION.
- CREATE on schema/database.
- DELETE or TRUNCATE on operational tables.
- ALTER/DROP, table ownership, or membership that restores elevated rights.

Do not grant access to inbound_action_confirmation yet. The only Processor found using that table is synthetic-only. Add permissions only after the future operational worker is reviewed and proves it needs that table.

### Read-only audit role

Proposed login role: phase4_smsir_audit.

Allowed:
- CONNECT to the database.
- USAGE on schema phase4_smsir.
- SELECT on Inbox and suppression ledger for schema audit visibility (the audit query itself reads metadata only).

Not allowed:
- INSERT, UPDATE, DELETE, TRUNCATE, CREATE, DDL, role management, SUPERUSER or BYPASSRLS.

### Migration/admin credential

Keep elevated administration separate and used only for explicit, reviewed setup/migrations after backup + restore evidence. Never bind the admin credential to the operational Processor, Intake or sender path.

## Password handling

The SQL draft intentionally creates roles without passwords. Set passwords through pgAdmin's secure role UI or psql's interactive \password command. Never paste a role password into GitHub, a Code node, a Postgres query string, execution data, or chat.

Then create separate n8n PostgreSQL credentials:
- Phase4 PostgreSQL Runtime
- Phase4 PostgreSQL Read Only Audit

The connector does not expose credential creation here; attach credentials by their real IDs after they are created. Do not invent credential IDs.

## Verification gates

1. Prove complete n8n volume/DB backup and isolated restore.
2. Create both roles and set passwords out of band.
3. Verify the runtime role can SELECT/INSERT/UPDATE only on intended tables and cannot DELETE/TRUNCATE/CREATE or bypass RLS.
4. Verify audit role SELECT succeeds but all write privileges are false.
5. Create n8n credentials and test a connection with each.
6. Rebind runtime Processor/Intake/claim paths to Runtime; read-only audit uses Audit; setup/migrations stay on the reviewed admin path.
7. Re-run acceptance and verify no operational branch retains an admin credential.
8. Keep all workflows inactive and provider POST nodes disabled until the full Phase 4 release gate passes.

## SQL draft

See database/roles/2026-11-21_phase4_postgres_least_privilege_roles_draft.sql.
