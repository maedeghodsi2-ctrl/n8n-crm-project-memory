# Phase 4 — Inbound Resolver synthetic-only caller allowlist — 2026-11-23

**Classification:** READ-ONLY LIVE WORKFLOW + READ-ONLY SQLite DEFINITION SCAN + SINGLE WORKFLOW-SETTING MUTATION + READ-BACK  
**Workflow:** Inbound Sender and Consent Resolver `KVcYjDlzmSp90ebx`  
**Status:** Allowlist corrected; Resolver remains inactive/unpublished.

## 1. Fresh caller inventory

The live workflow graph for Phase 4 — SMS.ir Latest Inbound Intake (Manual / Locked) `pTxJ40js8cVlNUTb` contains an enabled `Execute Workflow` node named `Resolve Each Inbound Message Without Retaining PII` pointing directly to Resolver `KVcYjDlzmSp90ebx`.

A read-only scan of all **277** `workflow_entity` definitions in `n8n_core` SQLite found exactly four direct callers:

| Workflow ID | Workflow | Decision |
|---|---|---|
| `JCFoBa08yPxjsoOF` | Phase 4 — Inbound Sender Resolver Acceptance | Allow: reviewed synthetic harness |
| `pTxJ40js8cVlNUTb` | Phase 4 — SMS.ir Latest Inbound Intake (Manual / Locked) | Keep blocked: production Intake, not yet released |
| `lC5csAysDViyTwMJ` | Phase 4 — Deprecated Duplicate Intake Draft (Do Not Use) | Keep blocked: deprecated duplicate |
| `ISWeJFRH6QF63oHG` | Phase 4 — Inbound Destination Line Routing Acceptance (Synthetic Only) | Allow: reviewed synthetic harness |

This scan inspected only stored workflow definition IDs/names and Execute Workflow target IDs. It did not inspect execution payloads or customer data.

## 2. Synthetic caller review

Both allowed acceptance harnesses were read in full from live n8n workflow definitions:

### `JCFoBa08yPxjsoOF` — Inbound Sender Resolver Acceptance
- 22 nodes, Manual Trigger only, inactive/unpublished.
- Uses fixed `TEST-BIZ-ONLY`, `TEST-CUST-*`, `TEST-REF-*`, and `TEST-INBOUND-*` fixtures.
- 13 DataTable nodes are fixture insert, acceptance evidence write, exact-tag cleanup and cleanup readback.
- No HTTP Request nodes, no credential references, no Postgres nodes, no provider API calls.
- Execution retention is disabled for manual/success/error/progress.

### `ISWeJFRH6QF63oHG` — Inbound Destination Line Routing Acceptance
- 18 nodes, Manual Trigger only, inactive/unpublished.
- Uses `TEST-LINE-BIZ-ONE`, `TEST-LINE-CUST-ONE`, `TEST-LINE-REF-ONE`, `TEST-LINE-*` synthetic fixtures.
- 10 DataTable nodes are synthetic fixture insert, exact-tag cleanup, cleanup readback, and acceptance evidence.
- No HTTP Request nodes, no credential references, no Postgres nodes, no provider API calls.
- Execution retention is disabled for manual/success/error/progress.

These two workflows remain unexecuted in this change. Their test rows and cleanup paths were inspected, not run.

## 3. Production Intake intentionally excluded

The real Intake `pTxJ40js8cVlNUTb` is inactive and manual-only. Its provider GET node `LOCKED — GET Latest Incoming SMS (Destructive Read)` remains disabled, but it also contains a live Postgres insert into Phase4 Inbox using the current high-privilege CRM PostgreSQL credential. Because no approved runtime role, inbox/ledger migration, HMAC tokenization or end-to-end persistence acceptance exists yet, this production Intake was deliberately **not** added to the caller allowlist. It remains blocked from calling the Resolver.

The deprecated duplicate `lC5csAysDViyTwMJ` remains blocked as well.

## 4. Change applied and read-back

A single workflow-setting update changed the Inbound Resolver `KVcYjDlzmSp90ebx` to:

- `callerPolicy = workflowsFromAList`
- `callerIds = JCFoBa08yPxjsoOF,ISWeJFRH6QF63oHG`

Immediate live n8n read-back confirms:
- `active=false`, `activeVersionId=null`
- `nodeCount=9` unchanged
- both exact allowlisted IDs retained
- manual/success/error/progress execution retention remains disabled.

No workflow execution or caller-denial acceptance test was run. The policy setting/read-back is verified; runtime authorization behavior has not yet been independently executed.

## 5. Current Phase 4 caller boundaries

- Main `4WbjLyw6AWo229Ym`: inactive.
- Primary Contact Permission Resolver `UHA5Hf6qOV9zJMOO`: `workflowsFromAList`; Main only.
- JIT Recipient Resolver `tMvw55ND8RGM1Uh2`: `workflowsFromAList`; Sender Adapter only.
- Sender Adapter `zYwfMU6WC4HgqDc2`: `workflowsFromAList`; Main only; both provider POST nodes remain disabled.
- Inbound Resolver `KVcYjDlzmSp90ebx`: `workflowsFromAList`; only the two reviewed synthetic acceptance harnesses. Real Intake remains blocked.

## 6. Non-actions / remaining gates

- No workflow node/graph changed; only the Inbound Resolver workflow settings changed.
- No workflow was run; no synthetic rows were inserted/deleted by this work.
- No SQL DDL/DML, credential, role/grant, key, database, Docker volume, provider, customer, SMS or send action occurred.
- No Phase 1 workflow or Stage resource was accessed or changed.
- HMAC Crypto v2 credential binding, Inbox HMAC columns, suppression Ledger, role separation, retention/lifecycle authority and provider release gates remain open.
- All Phase 4 workflows remain inactive/unpublished.

## 7. Next bounded action

Before enabling the production Intake caller, finish approved runtime/audit role setup and HMAC/suppression persistence gates, then test the real Intake-to-Resolver call only with controlled synthetic input and the provider GET node still disabled. Do not add the Intake ID to the allowlist before those conditions are met.


## 8. Synthetic caller acceptance after the allowlist change — 2026-11-23

After the exact two-harness allowlist was read back, both permitted manual acceptance workflows were run once to verify the actual subworkflow caller path:

### Inbound Destination Line Routing Acceptance — `ISWeJFRH6QF63oHG`
- Manual execution ID: `5665`.
- New acceptance evidence row (system row ID 7) in `Phase4_Inbound_Line_Routing_Acceptance`:
  - Status: `passed`
  - Test_Count=5, Passed=5, Failed=0
  - Cleanup_Status=`verified_clean`, Leftovers=0
  - Real_Provider_Called=false, Real_Send_Performed=false.
- Post-run readback: zero rows remain with `Source_System=synthetic-inbound-line-routing-test` in Inbound Line Registry, Contact Permissions and Business Config Registry.

### Inbound Sender Resolver Acceptance — `JCFoBa08yPxjsoOF`
- Manual execution ID: `5671`.
- New acceptance evidence row (system row ID 16) in `Phase4_Inbound_Sender_Resolver_Acceptance`:
  - Status: `passed`
  - Test_Count=27, Passed=27, Failed=0
  - Real_Provider_Called=false, Real_Contacts_Used=false
  - Raw_Phone_Persisted=false, Raw_Message_Persisted=false.
- Post-run readback: zero rows remain with `Source_System=synthetic-inbound-resolver-test` in Contact Permissions, Inbound Invitation Registry, Business Config Registry and Inbound Line Registry.

Both harnesses remain inactive/manual-only and all execution-data retention settings remain disabled. The MCP execution-detail read returned no execution payload/metadata after these runs, consistent with manual retention being off; acceptance evidence was instead verified from the intended DataTables. No provider API was called and no real customer data was used.

### Evidence-table identifier caveat

Both existing harnesses currently use a fixed `Test_Run_ID` string embedded in their code. Re-running the same harness therefore inserts a second evidence row with the same `Test_Run_ID`; the DataTable system row ID and timestamp distinguish the individual executions. Current rows are:
- Line routing: two rows for `PH4-INBOUND-LINE-ROUTING-2026-11-20-02` (system IDs 6 and 7); both PASS 5/5, latest cleanup verified clean.
- Sender resolver: two rows for `PH4-INBOUND-SENDER-RESOLVER-2026-11-20-07` (system IDs 15 and 16); both PASS 27/27.

This was not changed in this task; consider a future unique run identifier improvement before repeated acceptance cycles.

### Remaining authorization boundary

The real Intake `pTxJ40js8cVlNUTb` and deprecated duplicate `lC5csAysDViyTwMJ` were not allowlisted or executed. The Intake's provider GET remains disabled, but its Inbox Postgres write still uses the existing privileged CRM credential. It remains excluded until role separation and the HMAC/Inbox+Ledger release gates are complete. No caller-denial test was run for the excluded callers.
