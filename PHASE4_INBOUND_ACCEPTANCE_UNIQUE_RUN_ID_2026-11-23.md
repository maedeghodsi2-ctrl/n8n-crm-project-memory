# Phase 4 — Unique per-execution IDs for inbound acceptance evidence — 2026-11-23

**Classification:** TWO INACTIVE SYNTHETIC WORKFLOW CODE-NODE FIXES + LIVE MANUAL ACCEPTANCE + EVIDENCE/CLEANUP READ-BACK  
**Scope:** test evidence identifiers only. No resolver logic, fixture values, provider calls or production path changed.

## 1. Defect

Both manual inbound acceptance workflows used a fixed `Test_Run_ID` literal in their summary Code nodes. Re-running a harness therefore created multiple acceptance rows with the same Test_Run_ID (the DataTable system row ID and timestamp were the only differentiators).

## 2. Change

n8n documentation confirms `$execution.id` is available inside Code nodes and contains the unique ID of the current workflow execution:
- https://docs.n8n.io/build/code-in-n8n/cookbook/built-in-methods-and-variables-examples/execution/
- https://docs.n8n.io/build/code-in-n8n/use-built-in-shortcuts/n8n-metadata/

Three Code-node configurations were schema-validated before mutation; all three returned valid=true.

### `ISWeJFRH6QF63oHG` — Inbound Destination Line Routing Acceptance
- Updated `Summarize Destination Line Routing Acceptance` to build `Test_Run_ID=PH4-INBOUND-LINE-ROUTING-<execution.id>`.
- Added a fail-closed guard if the execution ID is unavailable.
- Updated `Finalize Destination Line Routing Evidence` to reject missing Test_Run_ID instead of falling back to a fixed historical value.
- Two parameter operations applied; node count remained 18.
- New workflow version: `452871ba-ee1b-45d9-92a3-da5a2efa5b87`.

### `JCFoBa08yPxjsoOF` — Inbound Sender Resolver Acceptance
- Updated `Summarize Inbound Sender Resolver Tests` to build `Test_Run_ID=PH4-INBOUND-SENDER-RESOLVER-<execution.id>`.
- Added a fail-closed guard if the execution ID is unavailable.
- One parameter operation applied; node count remained 22.
- New workflow version: `5edb6cc3-5421-4328-89b4-53a4f9c9252b`.

No connections, triggers, fixtures, SQL, provider nodes or credential bindings changed. Both workflows remain inactive/manual-only, and manual/success/error/progress execution payload retention remains disabled.

## 3. Fresh acceptance after the code change

### Line Routing
- Manual execution ID: `5699`.
- New acceptance row system ID: `8`.
- Test_Run_ID: `PH4-INBOUND-LINE-ROUTING-5699`.
- Result: **5/5 PASS**, Failed=0.
- Cleanup_Status=`verified_clean`, Leftovers=0.
- Real_Provider_Called=false; Real_Send_Performed=false.

### Sender Resolver
- Manual execution ID: `5705`.
- New acceptance row system ID: `17`.
- Test_Run_ID: `PH4-INBOUND-SENDER-RESOLVER-5705`.
- Result: **27/27 PASS**, Failed=0.
- Real_Provider_Called=false; Real_Contacts_Used=false; Raw_Phone_Persisted=false; Raw_Message_Persisted=false.

### Cleanup verification

A post-run read-back found zero rows matching the two exact synthetic Source_System tags across all four relevant tables:

| Table | Remaining line-routing fixtures | Remaining sender-resolver fixtures |
|---|---:|---:|
| `Phase4_Inbound_Line_Registry` | 0 | 0 |
| `Phase4_Contact_Permissions` | 0 | 0 |
| `Phase4_Business_Config_Registry` | 0 | 0 |
| `Phase4_Inbound_Invitation_Registry` | n/a | 0 |

No raw execution payload was read; results were verified from the dedicated acceptance DataTables while manual execution retention was disabled.

## 4. Historical rows

Existing historical rows with the previous fixed IDs remain untouched. New runs now get distinct Test_Run_IDs based on the unique n8n execution ID; this prevents future duplicate evidence identifiers without rewriting old evidence.

## 5. Non-actions

- No production workflow was activated or published.
- The Inbound Resolver allowlist still includes only the two synthetic harnesses; real Intake and deprecated duplicate remain excluded.
- No provider GET/POST, SMS, real customer data, raw phone/message persistence, or customer mutation occurred.
- No Inbox/Ledger SQL DDL or DML, role, grant, credential, key, Docker, Phase 1 or Stage resource changed in this test-ID fix.
- Sender Adapter Sandbox and Production POST nodes remain disabled.

## 6. Next bounded gates

- PostgreSQL roles are provisioned but remain NOLOGIN/passwordless until independent out-of-band passwords are set; then enable LOGIN and create matching n8n Runtime/Audit credentials.
- The disposable synthetic Crypto v2 HMAC credential is still absent; actual HMAC Crypto runtime evidence remains pending its n8n UI creation.
- Retention/lifecycle/key custody and recovery decisions remain open before the Inbox token-column migration, suppression Ledger DDL or real Intake caller can be released.
