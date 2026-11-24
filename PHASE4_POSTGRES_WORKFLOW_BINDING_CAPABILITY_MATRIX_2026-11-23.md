# Phase 4 — PostgreSQL workflow binding capability matrix — 2026-11-23

**Classification:** READ-ONLY LIVE n8n WORKFLOW-METADATA INVENTORY + DOCUMENTATION ONLY  
**Scope:** The 19 Phase 4 workflow definitions previously inventoried with the legacy `CRM PostgreSQL - Local` credential.  
**Purpose:** Prevent bulk credential rebinding and match each workflow class to the least-privilege PostgreSQL role it can safely use.

## 1. Fresh live inventory

All 19 workflow definitions were individually read from live n8n metadata in this review:

- 19 workflow definitions; 38 Postgres-node bindings in total.
- All 19 are `active=false` with `activeVersionId=null`.
- All 38 Postgres nodes still reference the same legacy credential ID `38xkogcNOEmMgzxQ` (`CRM PostgreSQL - Local`).
- No credential was created, changed, moved, shared, deleted or rebound.
- No workflow was executed, edited, activated or published.
- The n8n credential inventory currently exposes only that one PostgreSQL credential; it does not expose the planned `Phase4 PostgreSQL Runtime` or `Phase4 PostgreSQL Read Only Audit` credentials.

This is a metadata inventory, not an execution or data-row inspection. Query text was classified by the SQL operations and target relations saved in each live Postgres node.

## Credential destination project — fresh metadata check

- `search_projects` returned exactly one accessible project: `Eren work` (personal), project ID `tMufGxwGrR88hvA4`.
- `teamProjectsEnabled=false`; no team project is enabled on this instance.
- The existing `CRM PostgreSQL - Local` credential's `homeProject` is this same personal project.
- Workflow detail metadata does not expose each workflow's project ID, so this is not a direct per-workflow ownership assertion. However, it is the sole accessible project and the confirmed home project for the legacy credential used by these workflows.
- Create future Phase 4 Crypto and PostgreSQL credentials in this existing personal project so they can be shared with the workflows' credential scope. Do not create them in an unrelated workspace/project.

## 2. Role capability baseline

The latest PostgreSQL role-provisioning evidence (P4-0012 / P4-0017) records:

### `phase4_smsir_audit`
- Intended access: SELECT on `phase4_smsir.inbound_receipt_ledger` only.
- No INSERT, UPDATE, DELETE, TRUNCATE, schema CREATE, ownership, role membership or access to `inbound_action_confirmation`.

### `phase4_smsir_runtime`
- Intended access: SELECT, INSERT and UPDATE on `phase4_smsir.inbound_receipt_ledger` only.
- No DELETE, TRUNCATE, schema CREATE, ownership, role membership or access to `inbound_action_confirmation`.

Both roles were last documented as `NOLOGIN` with no password because local socket and loopback PostgreSQL HBA entries use `trust`; non-loopback connections use SCRAM-SHA-256. The owner must set separate passwords out of band before enabling LOGIN. A fresh direct host-side role read-back was attempted during this review but the Desktop Commander call timed out without returning output; therefore this report does not claim a new live role-state verification.

## 3. Binding classification

### A. Read-only Audit candidates — exactly four

These four queries read Inbox/catalog metadata and do not require Inbox write permissions:

| Workflow | ID | Live query shape | Planned role |
|---|---|---|---|
| Read-only PostgreSQL Inbox Schema Audit | `2kRpcbVnRpxO6ncD` | WITH / SELECT; catalog metadata and in-memory CHECK-expression CTE | Audit |
| CRM PostgreSQL Credential Smoke Test | `aZzUXoe9lZBk77sQ` | SELECT connection/database/version metadata | Audit |
| PostgreSQL Read-only Capability Check | `3AEW43jzap3P4GtM` | SELECT server/schema/privilege metadata | Audit |
| PostgreSQL Inbox Final Audit | `PDeBgsING5jMK1KJ` | SELECT aggregate/schema/index/privacy booleans | Audit |

Compatibility evidence in `PHASE4_AUDIT_ROLE_READONLY_WORKFLOW_COMPATIBILITY_2026-11-23.md` records that these four exact saved queries passed when rehearsed inside `BEGIN READ ONLY; SET LOCAL ROLE phase4_smsir_audit; ...; ROLLBACK;`. This proves SQL/grant compatibility under SET ROLE, not actual n8n credential authentication.

**First binding order after real credential creation:** re-read the exact query and workflow settings, bind only `2kRpcbVnRpxO6ncD` to the Audit credential, verify the read-only query, then issue a controlled write-denial probe using the same credential. Do not bulk-bind the other three before the first authentication and denial check succeeds.

### B. Operational Runtime candidates — exactly two, not yet authorized for binding

| Workflow | ID | Live query shape | Conditions before binding |
|---|---|---|---|
| SMS.ir Latest Inbound Intake (Manual / Locked) | `pTxJ40js8cVlNUTb` | WITH / INSERT / SELECT into Inbox | HMAC tokenization, Inbox/Ledger contract, intake boundary and full inbound release gates must pass |
| Atomic Inbound Receipt Claim (Lease) | `uTt310wBfXonVoVc` | WITH / SELECT / UPDATE on Inbox | Same persistence/recovery contract and explicit operational review |

The role's recorded SELECT/INSERT/UPDATE grants are structurally compatible with these query shapes, but this is **not** permission to bind them now. The actual n8n credential login, HMAC path, suppression-ledger DDL, lease/recovery semantics and end-to-end release gates are still incomplete.

### C. Admin-only DDL workflows — three

| Workflow | ID | Live query shape |
|---|---|---|
| PostgreSQL Atomic Inbox Ledger Setup | `knOCl0GN6NsZSKzU` | CREATE / ALTER / DROP / UPDATE / SELECT |
| Blue Opt-Out Confirmation Ledger Setup | `ruxQWDmdP9bsx6rN` | CREATE / SELECT |
| Blue Confirmation State Update | `3c9Ttxrdb8npfLf2` | ALTER / DROP / SELECT |

Keep these on a separate controlled admin route. Do not bind them to Runtime or Audit; do not execute them as part of credential provisioning.

### D. Synthetic acceptance / processor / diagnostic workflows — nine

These need individual test-only privilege and fixture review; do not bulk-bind to Runtime or Audit.

| Workflow | ID | Observed SQL requirement / boundary |
|---|---|---|
| PostgreSQL Inbound Atomic Idempotency Acceptance | `4zrqHBbUTuewsQiA` | WITH / UPDATE / SELECT against Inbox |
| PostgreSQL Inbox Ledger Fixture Cleanup | `s8h6dc2LWMVQj173` | DELETE + SELECT; not compatible with Runtime's no-DELETE grant |
| PostgreSQL Claim Lease Acceptance | `VAAtDFBor10Wf69L` | INSERT synthetic Inbox fixture |
| Inbound Claim Lease Recovery Acceptance | `bgolR60J8Y8nZJER` | UPDATE synthetic lease fixture |
| Inbound Receipt Processor (Synthetic Acceptance Only — Not Live) | `FBj2RpyGHzu9bnmT` | Reads/updates Inbox and also accesses `inbound_action_confirmation`; Runtime/Audit intentionally lack that table grant |
| Inbound Processor Acceptance (Synthetic Only) | `aU3vPUFBROQ6hmuY` | INSERT / SELECT / DELETE across Inbox and `inbound_action_confirmation` |
| Inbound Processor Diagnostic (Read Only) | `2dAXFgXQF32mH4Ed` | SELECTs Inbox and `inbound_action_confirmation`; expected Audit-role denial is correct |
| Inbound Processor Fixture Cleanup | `EAlmreMsgrmXVgVv` | DELETE across Inbox and `inbound_action_confirmation` |
| Two-Step Blue Worker Test Seed | `Z9K7dqlg8Pprn9w0` | INSERT synthetic Inbox fixtures |

Important boundary: the diagnostic workflow `2dAXFgXQF32mH4Ed` must remain excluded from the Audit credential. The exact stored query was rehearsed under Audit and correctly failed with `permission denied for table inbound_action_confirmation`. Do not widen Audit's grants to make this diagnostic pass. The Processor and its seed/cleanup harnesses require a separately reviewed, narrowly scoped design; do not grant Runtime or Audit broad access to action confirmations or DELETE.

### E. Deprecated duplicate Intake — one

- `Phase 4 — Deprecated Duplicate Intake Draft (Do Not Use)`, ID `lC5csAysDViyTwMJ`.
- Contains the same INSERT-style Intake path but is explicitly deprecated.
- Keep blocked, inactive and unbound; do not use as a fallback.

## 4. Exact reconciliation

| Classification | Workflow count |
|---|---:|
| Read-only Audit candidates | 4 |
| Runtime candidates, pending release gates | 2 |
| Admin-only DDL | 3 |
| Synthetic acceptance / processor / diagnostic | 9 |
| Deprecated duplicate | 1 |
| **Total** | **19** |

All 38 Postgres-node credential bindings remain on the legacy credential. The classification changes no live privileges and does not itself constitute a binding plan approval.

## 5. Next bounded sequence

1. Owner sets separate strong passwords out of band for `phase4_smsir_runtime` and `phase4_smsir_audit`; no password is shared in chat, shell arguments/history, SQL output, GitHub or workflow data.
2. After owner confirmation, enable LOGIN in a controlled transaction and verify only boolean/non-NULL password-configured state; never print verifier contents.
3. Owner creates the two n8n UI PostgreSQL credentials using the correct role names, database endpoint and SSL settings. Confirm project placement and metadata without exposing secrets.
4. Bind only the schema-audit workflow first; verify actual n8n authentication, SELECT success and write denial.
5. Only after the Audit check succeeds, consider the other three read-only bindings one by one.
6. Keep the Runtime candidates, synthetic Processor, all DELETE cleanup, all DDL and deprecated Intake unbound until their distinct release/privilege conditions are met.
7. Continue the separate Crypto v2 HMAC test with a disposable synthetic Crypto credential; it is still absent from live credential metadata. Do not implement Inbox/Ledger DDL or enable customer dispatch before the retention/lifecycle/key-custody decisions are approved.

## 6. Non-actions

- No workflow, node, credential binding, active version, trigger, table or row was changed.
- No n8n workflow was executed or published.
- No SQL was executed by this metadata inventory; no DB row, customer data, phone, message or HMAC token was read.
- No credential secret or password verifier was read.
- No PostgreSQL role/grant, schema, index or table was modified.
- No provider GET/POST, SMS, customer dispatch, container restart, migration/cutover, Phase 1 or Stage resource was touched.

