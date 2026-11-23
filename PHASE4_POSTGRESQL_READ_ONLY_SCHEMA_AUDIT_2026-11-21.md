## Latest role status — 2026-11-23 (P4-0012/P4-0013)

The proposed runtime/audit roles that were absent during the 2026-11-21 audit are now provisioned in `crm_state`:
- `phase4_smsir_runtime`: current state NOLOGIN/password unset; planned Inbox SELECT/INSERT/UPDATE only.
- `phase4_smsir_audit`: current state NOLOGIN/password unset; planned Inbox SELECT only.
- Both have no elevated flags or memberships; read-only privilege recheck confirms the expected allow/deny table.
- They were deliberately set to NOLOGIN because local and loopback PostgreSQL HBA entries use `trust`; enable LOGIN only after independent passwords are set out of band.
- No n8n credentials have been created and no existing workflow was rebound.

The original 2026-11-21 audit details below remain historical evidence for the pre-provisioning state. Latest report: `PHASE4_POSTGRES_LEAST_PRIVILEGE_ROLES_PROVISIONING_2026-11-23.md`.

---

## Role privilege preflight — execution 5641

- Current DB user: crm_app; DB: crm_state.
- crm_app is superuser and owner of the database and Phase 4 schema.
- Proposed roles phase4_smsir_runtime and phase4_smsir_audit are absent.
- No role memberships exist for those proposed names.
- PUBLIC CONNECT on crm_state is true; PUBLIC USAGE and CREATE on phase4_smsir are false.
- Updated role SQL grants CONNECT directly to both roles so the intended access does not depend on PUBLIC.
- The schema audit workflow is still bound to CRM PostgreSQL - Local (superuser). After the audit role and its n8n credential are created and validated, rebind the audit workflow to the limited audit credential.
- No role/password/grant changes were made.

---

## PostgreSQL role privilege and runtime credential review — execution 5640

A SELECT-only privilege probe was added to the read-only audit workflow and succeeded:

- PostgreSQL server: 17.11.
- transaction_read_only: off for the session.
- The credential "CRM PostgreSQL - Local" has rolsuper=true and rolbypassrls=true.
- It owns phase4_smsir.inbound_receipt_ledger.
- It can create databases, roles, and schema objects.
- It has SELECT/INSERT/UPDATE/DELETE/TRUNCATE on the Inbox table.
- The audit query did not use write privileges and performed no DDL/DML.

Read-only graph inspection confirms at least 12 inactive Phase 4/CRM workflows bind this credential, including Inbox setup, Blue confirmation ledger setup, atomic claim, synthetic-only Processor, diagnostic, test/cleanup workflows and read-only audits. All 12 inspected workflows are inactive. The only Processor found remains synthetic-only; do not repurpose it.

Security conclusion:
- Do not bind this superuser credential to any new operational Processor, Intake or sender path.
- Separate a restricted runtime role (SELECT/INSERT/UPDATE only on specific operational tables) from a SELECT-only audit role.
- Keep elevated administration for controlled schema setup/migrations only, after backup/restore evidence.
- Drafts are recorded at:
  - database/roles/2026-11-21_phase4_postgres_least_privilege_roles_draft.sql
  - PHASE4_POSTGRES_ROLE_SEPARATION_DESIGN_DRAFT_2026-11-21.md
- No roles or credentials were created; no grants were changed.

---

## Additional live PostgreSQL CHECK logic rehearsal — execution 5637

The same SELECT-only schema audit was extended with a PostgreSQL CTE evaluating the exact proposed Inbox CHECK expression against 15 synthetic values (no table writes, no row reads).

- 15 cases covered: legacy all-null token tuple, valid unmatched STOP tuple, missing scope/token, invalid token length, wrong command, blank Business_ID, blank destination_line_reference, customer/sender/consent/source references incorrectly attached, blank key_version, uppercase HEX.
- Actual PostgreSQL result: **15 passed, 0 failed, all_passed=true**.
- This proves PostgreSQL itself evaluates the proposed boolean CHECK expression as intended for those cases. It does not apply or validate an actual table constraint, nor parse/run the DDL migration.
- Execution mode manual, workflow remains inactive, no customer rows read and no database writes.

---

# Phase 4 — Live PostgreSQL Inbox Schema Audit

**Date:** 2026-11-21  
**Method:** n8n manual-only schema audit workflow, PostgreSQL SELECT metadata only  
**Workflow:** `2kRpcbVnRpxO6ncD` — Phase 4 — Read-only PostgreSQL Inbox Schema Audit  
**Execution:** `5633` — success  
**Workflow active:** false  
**Data rows read:** none; query reads PostgreSQL catalogs and information_schema only.

## Verified state

| Check | Live result |
|---|---|
| Schema `phase4_smsir` exists | Yes |
| Table `phase4_smsir.inbound_receipt_ledger` exists | Yes |
| Existing Inbox columns | 22 |
| Suppression Ledger table exists | No |
| Inbox token columns (suppression_scope, recipient_token, key_version) exist | No |
| Named raw phone/mobile/message columns in Inbox | None |
| Inbox primary key | Yes |
| Existing command code constraint | Validated |
| Existing processing status constraint | Validated |
| Existing provider environment constraint | Validated |
| Existing source endpoint constraint | Validated |
| Claimable and pending indexes | Both exist |

## Exact current Inbox columns

| Position | Column | PostgreSQL type | Nullable |
|---:|---|---|---|
| 1 | provider_name | text | No |
| 2 | provider_environment | text | No |
| 3 | provider_receive_id | bigint | No |
| 4 | source_endpoint | text | No |
| 5 | received_at | timestamp with time zone | No |
| 6 | sender_reference | text | Yes |
| 7 | destination_line_reference | text | Yes |
| 8 | command_code | text | No |
| 9 | processing_status | text | No |
| 10 | processing_attempt_count | integer | No |
| 11 | last_error_code | text | Yes |
| 12 | first_seen_at | timestamp with time zone | No |
| 13 | last_updated_at | timestamp with time zone | No |
| 14 | business_id | text | Yes |
| 15 | customer_id | text | Yes |
| 16 | consent_record_id | text | Yes |
| 17 | permission_source_system | text | Yes |
| 18 | permission_source_record_id | text | Yes |
| 19 | claim_token | text | Yes |
| 20 | claimed_by | text | Yes |
| 21 | claim_expires_at | timestamp with time zone | Yes |
| 22 | processed_at | timestamp with time zone | Yes |

## Existing validated constraints

- `inbound_receipt_ledger_command_code_check`: `start_opt_in`, `stop_internal_opt_out`, `carrier_stop_11`, `carrier_resubscribe_12`, `unrecognized`, `not_classified`.
- `inbound_receipt_ledger_pkey`: composite key `(provider_name, provider_environment, provider_receive_id)`.
- `inbound_receipt_ledger_processing_attempt_count_check`: count is non-negative.
- `inbound_receipt_ledger_processing_status_check`: `received`, `classified`, `processed`, `blocked`, `failed_retryable`, `failed_terminal`.
- `inbound_receipt_ledger_provider_environment_check`: `sandbox`, `production`.
- `inbound_receipt_ledger_source_endpoint_check`: `latest`, `live`, `archive`, `manual_test`.

All six constraints were reported as validated.

## Existing indexes

- `inbound_receipt_ledger_pkey` — unique primary-key index on provider name/environment/receive ID.
- `idx_inbound_receipt_ledger_pending` — pending and failed-retryable work ordered by status/first-seen time.
- `idx_inbound_receipt_ledger_claimable` — claimable and expired-claim recovery work.

## Migration compatibility conclusions

1. The draft Inbox migration targets the correct existing table and its real column names.
2. `destination_line_reference` is an existing nullable text field and is the opaque line reference field; the proposed token-bearing row constraint can require it to be non-empty only for rows carrying a token without changing existing rows.
3. The three new suppression fields are not present. The migration is an additive change.
4. The proposed internal STOP branch must leave `customer_id`, `sender_reference`, `consent_record_id`, `permission_source_system`, and `permission_source_record_id` NULL.
5. The current command CHECK already recognizes the final internal STOP code; no command-code migration is required for the HMAC handoff.

## Explicit non-actions

- No receipt rows were selected.
- No raw phone or message values were accessed.
- No DDL/DML was executed.
- No migration or table was applied/created.
- No HMAC credential was created and no HMAC runtime was executed.
- No workflow was activated.
- No SMS.ir API request or SMS send occurred.

## Next gate

The live schema now confirms the draft SQL's target contract. Do not apply the migration yet: full n8n backup + isolated restore and actual Crypto v2 HMAC credential/runtime proof remain mandatory. After those gates, use the additive Inbox migration and new Ledger draft, then independently verify the resulting constraints and indexes with this same read-only audit.

