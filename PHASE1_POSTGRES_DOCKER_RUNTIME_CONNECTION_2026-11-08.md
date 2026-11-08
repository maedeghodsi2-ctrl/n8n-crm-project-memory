# Phase 1 — PostgreSQL Docker Runtime and n8n Credential Verification
Date: 2026-11-08
Status: **Infrastructure provisioned; read-only connection verified; transactional acceptance not yet run.**

## Scope and safety
This is a Phase 1 infrastructure checkpoint only. Phase 2 and Phase 4 remain out of scope. Main workflow `bale_crm 2` remains unchanged, inactive and unpublished. No live send/receive, Google Sheets writes, CRM writes, Qdrant writes, or production-message execution occurred.

The owner explicitly decided **not to move** the database to `D:\\database`. Keep the current Docker named volume; do not create a file-based SQL migration or relocate the volume.

## Docker runtime
- Compose project: `D:\\automation_project`
- Compose file: `D:\\automation_project\\docker-compose.yml`
- PostgreSQL service/container: `crm-postgres`
- Image: `postgres:17-alpine`
- Observed server version: **17.11**
- Database: `crm_state`
- Bootstrap database user: `crm_app`
- Internal port: `5432`; no host/public port is published.
- Docker network: `automation_project_local_automation_net`
- Persistent named volume: `automation_project_crm_postgres_data`
- Health check: `healthy`
- `pg_isready -U crm_app -d crm_state`: `accepting connections`
- TCP test from `n8n_core` to `crm-postgres:5432`: PASS.

The data remains on the current Docker named volume. It was not relocated to a Windows folder. Do not delete unused/old volumes.

## n8n credential
- Name: `CRM PostgreSQL - Local`
- Type: `postgres`
- Credential ID: `38xkogcNOEmMgzxQ`
- Stored in the user's personal n8n project.
- The credential is listed by n8n and was successfully bound to a dedicated isolated read-only test workflow.

Do not store or print the credential password in GitHub, workflow code, or reports.

## Read-only n8n connection test
- Workflow: `CRM PostgreSQL Credential Smoke Test`
- Workflow ID: `aZzUXoe9lZBk77sQ`
- Latest workflow version ID after the read-only diagnostic-query extension: `591eeaf3-9c64-4271-b1da-e218605ab1b8`
- Nodes: Manual Trigger → Postgres Execute Query
- Workflow state: inactive/unpublished.
- Execution: **4664 — success**.
- Query was read-only and returned:
  - `database_name = crm_state`
  - `database_user = crm_app`
  - `server_address = 172.18.0.4/32`
  - `server_version = 17.11`
- Postgres node execution time: 347 ms.

This proves that the saved credential can authenticate and execute a SELECT query from n8n to the Docker PostgreSQL service. It does **not** prove the schema, table constraints, transactional functions, row-level locking, conditional state commit, idempotency conflict handling, crash recovery, or persistence acceptance scenarios.

## Important privilege boundary
The initial Compose configuration uses `POSTGRES_USER=crm_app`. With the official PostgreSQL image initialization behavior, this is the initial bootstrap/superuser role, not yet a least-privilege workflow runtime role. Do not attach this bootstrap credential to the main customer workflow or use it for regular application operations. After identity and canonical event/state schemas are approved, create a narrowly privileged runtime role (and, if useful, a separate schema owner/migration role), then create a separate n8n credential and verify its grants.

## Read-only PostgreSQL capacity and privilege baseline — execution 4665

The isolated n8n Postgres SELECT was expanded to inspect server settings and connected-role flags. Execution **4665 SUCCESS** returned:
- `max_connections = 100`
- `shared_buffers = 128MB`
- `database_size = 7518 kB` at inspection time
- `crm_app.rolsuper = true`, `rolcreatedb = true`, `rolcreaterole = true`

This confirms that `crm_app` is a bootstrap/superuser role. It is suitable only for local bootstrap/administration and isolated setup, not normal customer workflow operations. Preserve this finding: before connecting application workflows, create a least-privilege runtime role, grant only the approved `crm_runtime` schema/table/function permissions, create a new n8n credential for that role, and test it. No database objects or rows were created by execution 4665.

## Read-only ingress/identity boundary inspection — 2026-11-08

- Main `bale_crm 2` was read again: unchanged version `1d12204a-7cb0-4a86-8ef3-930f0eda24bc`, 70 nodes, inactive/unpublished.
- Its only trigger is `When Executed by Another Workflow` with `inputSource=passthrough`; it does not establish or authenticate the upstream envelope itself.
- `Identify Business` still assigns hard-coded deployment constant `A001`.
- `Load Customer State` still searches Google Sheets `Customer_State` by `User_ID` and returns the first match. This is not a canonical tenant/channel-account/customer identity mapping.
- The only other active workflow matching a possible Bale ingress clue is `aliagha` (`M9OTPQfN80rooJ3j`, 32 nodes). It contains Bale Webhook triggers and direct AI/HTTP paths but no Execute Workflow node linking it to `bale_crm 2`. It was inspected read-only only; it was not executed or changed. Do not assume it is the CRM's caller without owner confirmation.
- Therefore the live caller / trusted ingress source and exact Business_ID + Channel + Channel_Account_ID + Platform_User_ID → Customer_ID mapping remain unresolved. No provider identity fields were inferred from the separate workflow.

## What was not done
- No application schema or CRM tables created.
- No synthetic or real application rows written.
- No D-suite transactional acceptance test run.
- No Google Sheets, Qdrant, CRM, or main-workflow edits.
- n8n and Qdrant containers were not restarted by the PostgreSQL setup.
- No main workflow was activated or published.

## Next bounded Phase 1 actions
1. Resolve the trusted `Business_ID/Channel/Channel_Account_ID/Platform_User_ID → Customer_ID` source.
2. Resolve the nine duplicate physical-column writer/consumer rules and BD/BE consent/opt-out meanings.
3. Approve the canonical event append schema; do not repurpose legacy `CRM_Final` as a canonical event log without an explicit migration/append contract.
4. Reconcile the existing PostgreSQL logical contract with those decisions; create schema/tables and least-privilege roles only after the contract is frozen.
5. Run the already-registered D01/D06/D07 transactional cases once against the isolated synthetic target after write authorization. G01–G03 still require explicit isolated-target/write approval. Do not add new test IDs or repeat green candidates.

The frozen 45-scenario status remains **33 PASS_CANDIDATE / 9 BLOCKED / 3 NOT RUN**. Provisioning the database resolves the previous “no available application PostgreSQL service/credential” infrastructure blocker, but does not itself change any test to PASS.
