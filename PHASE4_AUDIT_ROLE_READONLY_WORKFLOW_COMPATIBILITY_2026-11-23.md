# Phase 4 — Audit-role read-only workflow compatibility matrix — 2026-11-23

**Classification:** EXACT STORED POSTGRES SQL REHEARSAL UNDER `SET ROLE phase4_smsir_audit` + `BEGIN READ ONLY`  
**Database:** `crm_state`, PostgreSQL 17.11  
**Role:** `phase4_smsir_audit` (NOLOGIN, no password; tested only by role switch inside the existing admin connection)

## 1. Purpose

Determine which existing inactive Phase 4/PostgreSQL workflows can use the planned read-only Audit credential once the owner sets passwords and the actual n8n credential is created.

This matrix does not modify workflow bindings and does not grant additional privileges.

## 2. Queries executed under Audit

Three exact SQL queries were copied from their live n8n workflow definitions and executed with:
`BEGIN READ ONLY; SET LOCAL ROLE phase4_smsir_audit; <exact SELECT>; ROLLBACK;`

| Workflow | ID | Query type | Result |
|---|---|---|---|
| CRM PostgreSQL Credential Smoke Test | `aZzUXoe9lZBk77sQ` | SELECT current DB/user/version/size and dblink presence | PASS |
| PostgreSQL Read-only Capability Check | `3AEW43jzap3P4GtM` | SELECT server version, Phase4 schema and CREATE capability | PASS |
| PostgreSQL Inbox Final Audit | `PDeBgsING5jMK1KJ` | SELECT Inbox aggregate count, PK/index existence and privacy-column booleans | PASS |
| Read-only PostgreSQL Inbox Schema Audit | `2kRpcbVnRpxO6ncD` | Full 10,642-character schema/catalog audit and 15-case CHECK CTE | PASS (separately recorded in `PHASE4_AUDIT_ROLE_QUERY_PRIVILEGE_REHEARSAL_2026-11-23.md`) |

Selected returned values:
- Effective `current_user=phase4_smsir_audit`.
- Database `crm_state`, server PostgreSQL 17.11.
- Inbox Final Audit: row count=0, primary key present, pending index present, named message/phone columns absent, synthetic fixture count=0.
- Schema audit's 15-case CTE: 15/15 PASS, failed=0.
- All transactions were explicitly read-only and rolled back.

## 3. Expected-denial boundary

The workflow `Phase 4 — Inbound Processor Diagnostic (Read Only)` (`2dAXFgXQF32mH4Ed`) reads both:
- `phase4_smsir.inbound_receipt_ledger`
- `phase4_smsir.inbound_action_confirmation`

Its exact saved SELECT was tested under `phase4_smsir_audit` in a read-only transaction. PostgreSQL returned:
`ERROR: permission denied for table inbound_action_confirmation`

This is an **expected denial**, not an error to fix by widening the Audit role. The table is intentionally outside its grant set. Keep this workflow on its current controlled path, or design a separate narrowly scoped diagnostic role/table policy if this diagnostic is later required. Do not grant broad action-confirmation SELECT to Audit without a separate review.

## 4. Current credential/authentication boundary

- Both roles are provisioned but `NOLOGIN` and passwordless because local/loopback PostgreSQL HBA entries use `trust`; non-loopback TCP uses `scram-sha-256`.
- No n8n Postgres credentials named `Phase4 PostgreSQL Runtime` or `Phase4 PostgreSQL Read Only Audit` exist yet.
- The workflows tested above remain bound to `CRM PostgreSQL - Local` (the current n8n credential metadata), and all remain inactive.
- These rehearsals use `SET ROLE` within an existing admin-established connection; they do not prove a real network login or n8n credential connection.
- After independent role passwords are set out of band, enable LOGIN in a controlled step, create the matching n8n credentials, and test actual n8n connection/SELECT/write-denial before changing the schema-audit binding.

## 5. Non-actions

- No workflow was executed, activated, published, or modified.
- No credential was created, rebound or deleted.
- No additional table grants/role memberships were created.
- No table data, Inbox receipt/customer row, phone, message, or suppression token was read or changed.
- No DDL/DML, provider API, SMS, Phase 1 resource, n8n Stage resource or Docker configuration changed.

## 6. Binding recommendations (not yet applied)

- Safe read-only Audit candidates after actual n8n credential test: `2kRpcbVnRpxO6ncD`, `aZzUXoe9lZBk77sQ`, `3AEW43jzap3P4GtM`, and `PDeBgsING5jMK1KJ`, subject to confirming their execution/retention settings and re-reading each live query immediately before rebinding.
- Exclude `2dAXFgXQF32mH4Ed` from the Audit credential unless a separately reviewed privilege design grants only the specific read it needs.
- Keep DDL/setup workflows on a controlled admin route.
- Do not bind synthetic cleanup requiring DELETE to Runtime.
- Operational Intake/claim paths remain blocked until HMAC tokenization and Inbox+Ledger persistence/recovery gates pass.
- The synthetic Processor remains separate; it accesses `inbound_action_confirmation` and has not been approved for Runtime.

