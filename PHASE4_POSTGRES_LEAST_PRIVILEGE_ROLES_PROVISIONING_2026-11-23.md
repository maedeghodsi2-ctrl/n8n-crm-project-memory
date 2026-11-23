# Phase 4 — PostgreSQL least-privilege roles provisioned and verified — 2026-11-23

**Classification:** LIVE POSTGRESQL ROLE/GRANT DDL + READ-ONLY PRIVILEGE VERIFICATION + READ-ONLY n8n WORKFLOW BINDING INVENTORY  
**Database:** `crm_state` on `crm-postgres`  
**Schema:** `phase4_smsir`  
**n8n workflows:** no workflow/credential changes made.

## 1. Preflight

The earlier verified Online Backup API archive and isolated restore remained the selected recovery artifact. Before role DDL, a fresh read-only probe confirmed:
- `current_database() = crm_state`, current session role `crm_app`.
- `transaction_read_only=on` during the inventory probe.
- `crm_app` is SUPERUSER, CREATEDB, CREATEROLE, REPLICATION and BYPASSRLS; it owns `phase4_smsir` and the two existing tables.
- Both proposed roles were absent and no role membership rows existed for them.
- PUBLIC had no USAGE/CREATE on `phase4_smsir` and no direct privileges on either table.
- The target `phase4_smsir.inbound_receipt_ledger` exists.
- The existing Inbox has no sequence-backed primary key that would require a sequence grant; its primary key is the provider composite key.

The first preflight query used an invalid `PUBLIC` pseudo-role lookup and stopped before the later statements. It performed no DDL/DML. The corrected read-only query used ACL expansion and completed successfully before the provisioning step.

## 2. Provisioning performed

Executed the exact role/grant statements from `database/roles/2026-11-21_phase4_postgres_least_privilege_roles_draft.sql` in one transaction, with its fail-closed database/schema/table/role-existence preflight. The transaction committed successfully.

Created:

### `phase4_smsir_runtime`
- NOLOGIN (temporary until a password is set out of band), NOSUPERUSER, NOCREATEDB, NOCREATEROLE, NOINHERIT, NOREPLICATION, NOBYPASSRLS.
- Explicit CONNECT on `crm_state`.
- USAGE on schema `phase4_smsir`.
- SELECT, INSERT, UPDATE only on `phase4_smsir.inbound_receipt_ledger`.
- No DELETE, TRUNCATE, REFERENCES, TRIGGER, schema CREATE, table ownership, or membership.
- No grant on `inbound_action_confirmation`.
- No grant yet on the not-yet-created `inbound_suppression_ledger`.

### `phase4_smsir_audit`
- NOLOGIN (temporary until a password is set out of band), NOSUPERUSER, NOCREATEDB, NOCREATEROLE, NOINHERIT, NOREPLICATION, NOBYPASSRLS.
- Explicit CONNECT on `crm_state`.
- USAGE on schema `phase4_smsir`.
- SELECT only on `phase4_smsir.inbound_receipt_ledger`.
- No INSERT, UPDATE, DELETE, TRUNCATE, schema CREATE, ownership, or membership.
- No grant yet on the not-yet-created `inbound_suppression_ledger`.

Initially the draft created both roles with LOGIN, but a follow-up review of `pg_hba_file_rules` found local socket and loopback rules use `trust`, while non-loopback TCP uses `scram-sha-256`. Because no password exists yet, both roles were immediately hardened to `NOLOGIN` in a separate transaction. Read-back confirms `rolcanlogin=false` for both; `rolpassword IS NULL` remains true. Password values were never generated, read, printed or stored. After the owner sets each password out of band, enable LOGIN in a separate controlled step, then create and test the matching n8n credential. Until then, do not bind either role to a workflow.

## 3. Read-only verification results

Verification ran inside `BEGIN READ ONLY` and ended with `ROLLBACK`.

| Check | Runtime | Audit |
|---|---:|---:|
| LOGIN | false (temporary NOLOGIN) | false (temporary NOLOGIN) |
| SUPERUSER | false | false |
| CREATEDB | false | false |
| CREATEROLE | false | false |
| REPLICATION | false | false |
| BYPASSRLS | false | false |
| INHERIT | false | false |
| Password not set | true | true |
| Any role membership | none | none |
| CONNECT on crm_state | true | true |
| USAGE on phase4_smsir | true | true |
| CREATE on phase4_smsir | false | false |
| SELECT on Inbox | true | true |
| INSERT on Inbox | true | false |
| UPDATE on Inbox | true | false |
| DELETE on Inbox | false | false |
| TRUNCATE on Inbox | false | false |
| SELECT on inbound_action_confirmation | false | false |

The pre-existing owner remains `crm_app`; the newly created roles do not own the schema/table. PUBLIC retains no direct schema/table privileges.

## 4. Fresh inventory of the existing n8n credential blast radius

A read-only SQLite scan inspected `workflow_entity` definitions for credential bindings named `CRM PostgreSQL - Local`:
- 277 workflow definitions scanned.
- 38 Postgres node bindings across 19 unique workflows.
- All 19 workflows were inactive at the time of scan.
- All 38 bindings pointed to credential ID `38xkogcNOEmMgzxQ`; no node was rebound.

| Workflow ID | Workflow | Planned credential class |
|---|---|---|
| `aZzUXoe9lZBk77sQ` | CRM PostgreSQL Credential Smoke Test | Audit/connection check after credential creation |
| `3AEW43jzap3P4GtM` | PostgreSQL Read-only Capability Check | Audit |
| `knOCl0GN6NsZSKzU` | PostgreSQL Atomic Inbox Ledger Setup | Admin-only DDL; keep on controlled admin path |
| `4zrqHBbUTuewsQiA` | Inbound Atomic Idempotency Acceptance | Synthetic test path; inspect cleanup/required privileges before any rebind |
| `s8h6dc2LWMVQj173` | Inbox Ledger Fixture Cleanup | Elevated/test cleanup; not runtime |
| `pTxJ40js8cVlNUTb` | SMS.ir Latest Inbound Intake | Runtime candidate only after HMAC, Intake and end-to-end release gates |
| `uTt310wBfXonVoVc` | Atomic Inbound Receipt Claim | Runtime candidate after query/caller acceptance review |
| `VAAtDFBor10Wf69L` | PostgreSQL Claim Lease Acceptance | Synthetic test; inspect fixture scope/cleanup before rebind |
| `bgolR60J8Y8nZJER` | Inbound Claim Lease Recovery Acceptance | Synthetic test; inspect fixture scope/cleanup before rebind |
| `lC5csAysDViyTwMJ` | Deprecated Duplicate Intake Draft | Deprecated; remain blocked and inactive |
| `PDeBgsING5jMK1KJ` | PostgreSQL Inbox Final Audit | Audit |
| `FBj2RpyGHzu9bnmT` | Inbound Receipt Processor (Synthetic Acceptance Only — Not Live) | Do not bind yet: current draft does not grant action-confirmation privileges |
| `aU3vPUFBROQ6hmuY` | Inbound Processor Acceptance (Synthetic Only) | Synthetic test/cleanup; currently uses DELETE; not runtime |
| `2dAXFgXQF32mH4Ed` | Inbound Processor Diagnostic (Read Only) | Audit |
| `EAlmreMsgrmXVgVv` | Inbound Processor Fixture Cleanup | Elevated/test cleanup; not runtime |
| `ruxQWDmdP9bsx6rN` | Blue Opt-Out Confirmation Ledger Setup | Admin-only DDL; keep out of runtime |
| `3c9Ttxrdb8npfLf2` | Blue Confirmation State Update | Admin-only schema change; keep out of runtime |
| `Z9K7dqlg8Pprn9w0` | Two-Step Blue Worker Test Seed | Synthetic test; inspect fixture scope/cleanup before rebind |
| `2kRpcbVnRpxO6ncD` | Read-only PostgreSQL Inbox Schema Audit | Audit; rebind to audit credential after its creation/connection test |

This inventory is broader than the 12-workflow snapshot recorded in the 2026-11-21 role draft. The current scan is the newer 19-workflow/38-node baseline. It inspects workflow definitions and credential metadata only, not execution payloads or row data.

### Binding plan boundary

Do not bulk-rebind all 19 workflows.

- The two DDL/setup workflows and the constraint-update workflow remain on a controlled admin path; they are inactive and must not be run as part of this provisioning step.
- The schema-audit, diagnostic, final-audit, capability-check and credential-smoke paths should use the audit role after its password and n8n credential exist.
- The production Intake and atomic claim/worker paths are runtime candidates only after suppression HMAC, ledger persistence/readback and their operational contracts pass.
- Existing synthetic seed/cleanup harnesses that need DELETE must not be pointed at the runtime role (which correctly lacks DELETE). Keep them inactive and separately review a narrowly scoped test/cleanup approach.
- The synthetic Processor must not be rebound to runtime until its use of `inbound_action_confirmation` has been reviewed and explicit least-privilege permissions are designed.
- The deprecated duplicate Intake remains blocked.

## 5. Non-actions

- No password was set and no n8n Postgres credential was created or modified.
- No workflow node, credential binding, activation state, or provider route was changed.
- No table/schema/index/function DDL or application DML was executed; only the two role definitions, CONNECT grants, schema USAGE grants and Inbox table grants described above were applied.
- No Inbox rows, customer records, raw phone/message data or suppression token were read or changed.
- No provider GET/POST, SMS, customer dispatch, Phase 1 resource or n8n Stage resource was changed.
- No Docker container was stopped/restarted/recreated/reconfigured.

## Authentication detail confirmed — 2026-11-23

A fresh PostgreSQL configuration read returned:
- `password_encryption = scram-sha-256`
- HBA local socket rules: `trust`
- HBA loopback host rules (127.0.0.1 / ::1): `trust`
- Non-loopback host rule: `scram-sha-256`
- No HBA parsing errors.

This confirms that setting each role password out of band will store a SCRAM-SHA-256 verifier compatible with the non-loopback n8n-to-Postgres host rule. Keep both roles `NOLOGIN` until the separate passwords are set.

Suggested interactive operator flow (passwords are typed only at the psql prompts, not into the shell command/history):
```powershell
docker exec -it crm-postgres psql -U crm_app -d crm_state
\\password phase4_smsir_runtime
\\password phase4_smsir_audit
\\q
```

Use two independent strong passwords. Do not paste either password into ChatGPT, GitHub, a SQL query, environment variable, command argument or workflow. After the operator confirms only that both are set, enable LOGIN in a controlled transaction and verify the password fields are non-NULL without reading their contents.

---

## 6. Next bounded action

Both roles are currently `NOLOGIN` with no password. This is intentional because the live HBA configuration uses `trust` for local/loopback connections and `scram-sha-256` for non-loopback TCP.

1. Set separate strong passwords out of band using pgAdmin's secure role UI or interactive psql `\\password`; never paste either password into chat, GitHub or an n8n Code/Postgres query. Keep both roles NOLOGIN.
2. After the owner confirms both passwords are set, enable LOGIN for both roles in a separate controlled SQL transaction and verify only `rolcanlogin=true` / `rolpassword IS NOT NULL`, without reading password values.
3. In n8n UI, create two PostgreSQL credentials named `Phase4 PostgreSQL Runtime` and `Phase4 PostgreSQL Read Only Audit`, using the existing connection endpoint/database/SSL settings but their respective role names and independently set passwords.
4. Once the credentials exist, list them through n8n metadata and bind only the read-only schema audit workflow `2kRpcbVnRpxO6ncD` to the audit credential; verify read-only SQL succeeds and confirm writes are denied.
5. Then plan limited runtime credential bindings per workflow; do not rebind Intake, Sender, Processor or test cleanup until their specific gates pass.
