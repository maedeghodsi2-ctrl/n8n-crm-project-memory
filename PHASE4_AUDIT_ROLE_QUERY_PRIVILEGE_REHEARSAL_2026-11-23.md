# Phase 4 — Audit-role query privilege rehearsal — 2026-11-23

**Classification:** EXACT WORKFLOW SQL REHEARSAL UNDER SET ROLE + READ-ONLY TRANSACTION  
**Database:** `crm_state` / PostgreSQL 17.11  
**Workflow whose SQL was copied:** `2kRpcbVnRpxO6ncD` — Phase 4 — Read-only PostgreSQL Inbox Schema Audit

## 1. Purpose

Before a real n8n Audit credential exists, verify that the current least-privilege grant set is sufficient for the complete read-only schema audit query, without using the query's current bound `CRM PostgreSQL - Local` SUPERUSER privilege.

The audit workflow remains inactive and still has the legacy credential binding. This rehearsal tests the exact saved SQL text under the effective PostgreSQL role `phase4_smsir_audit` using `SET LOCAL ROLE`, inside an explicit read-only transaction.

## 2. Execution

- Read live workflow `2kRpcbVnRpxO6ncD`, node `Read PostgreSQL Inbox Schema Metadata (SELECT Only)`.
- Copied its exact 10,642-character query string; the query was inspected to contain one CTE plus one SELECT and no DDL/DML statement.
- Executed:
  - `BEGIN READ ONLY`
  - `SET LOCAL ROLE phase4_smsir_audit`
  - exact saved audit query
  - `ROLLBACK`
- The effective result's role preflight returned `current_user=phase4_smsir_audit`, `current_database=crm_state`, `transaction_read_only=on`.
- No workflow execution was invoked, no credential was rebound, no password was used and no row-level Inbox data was selected. The query reads schema/catalog metadata and evaluates its 15 synthetic proposed-CHECK inputs in a CTE.

## 3. Actual result

The exact query completed and returned one `audit` JSON result row.

### Role/privilege proof inside the query

- `current_user_is_superuser=false`
- `current_user_schema_owner=false`
- `schema_usage=true`
- `schema_create=false`
- `inbox_select=true`
- `inbox_insert=false`
- `inbox_update=false`
- `inbox_delete=false`
- `inbox_truncate=false`
- `database_create=false`
- `can_create_database=false`
- `can_create_role=false`
- `bypasses_row_level_security=false)
- No runtime or audit role memberships.
- Public schema USAGE/CREATE on `phase4_smsir` remained false.
- PostgreSQL reported schema and Inbox table exist; suppression ledger and Inbox token columns are still absent.
- The query returned the exact Inbox columns/constraints/index definitions and no named raw phone/message columns.

### Static CHECK-expression rehearsal within the query

The existing proposed suppression CHECK expression was evaluated against 15 synthetic CTE values:
- 15 cases
- 15 passed
- 0 failed
- all_passed=true

This tests PostgreSQL expression behavior under the audit role; it does not apply the CHECK constraint or create the suppression ledger.

## 4. Meaning and evidence limits

**PASS:** The exact read-only audit SQL can run under `phase4_smsir_audit` using only the intended metadata read access and Inbox SELECT privilege.

**Not yet proven:** Actual n8n PostgreSQL credential authentication, because both roles remain `NOLOGIN` and passwordless pending owner action. The workflow still has `CRM PostgreSQL - Local` bound; it was not rebound or executed in n8n.

This is a `SET ROLE` privilege rehearsal in one admin-established connection, not the final credential connection test.

## 5. Non-actions

- No n8n workflow was executed, activated, published or modified.
- No PostgreSQL role/privilege/credential was changed during this rehearsal.
- No passwords or secrets were created, read or emitted.
- No Inbox or customer row data was accessed.
- No DDL/DML, provider API, SMS, Phase 1 or Stage operation occurred.
- Transaction was explicitly READ ONLY and ended with ROLLBACK.

## 6. Next bounded step

The owner must set unique passwords out of band for both NOLOGIN roles. After confirmation, enable LOGIN in a controlled step, create the two named n8n Postgres credentials through n8n UI, and rebind only the read-only schema audit workflow first. Then perform the actual n8n credential connection test and verify write-denial behavior. Do not bulk-rebind the 19 workflows.
