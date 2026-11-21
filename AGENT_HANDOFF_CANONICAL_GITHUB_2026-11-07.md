# Agent handoff — canonical GitHub source (2026-11-07)

The project owner has explicitly consolidated the n8n CRM project's GitHub source of truth.

## Mandatory destination
Use only:
- GitHub user: `maedeghodsi2-ctrl`
- Repository: [maedeghodsi2-ctrl/n8n-crm-project-memory](https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory)
- Connected account selection: the GitHub `Primary` connection for `maedeghodsi2-ctrl`.

## Do not use the old account for new work
- `emh7snew-boop/8n-parallel-workflow-project` is historical source material.
- Its tracked files are archived under `archive/emh7snew/8n-parallel-workflow-project/` in the canonical repository.
- Do not add commits, files, issues, PRs, notes or backups to the old repository.
- The old repository remains intact as a private archival source. No archive/permission/branch-protection setting was changed.
- If the canonical GitHub connection is unavailable, stop writes and ask the owner to reconnect the `maedeghodsi2-ctrl` account. Never fall back to `emh7snew-boop`.

## Required reading order for every agent
1. `AGENTS.md` — repository-wide entry instructions for all AI agents and project chats.
2. `README.md` — canonical account rule and mandatory conversation protocol.
3. `CHAT_RESPONSE_STATUS_PROTOCOL.md` — required final status tag for every response in every project chat.
4. `AI_RULES.md` — mandatory collaboration, debugging, and tool-use rules.
5. `SESSION_COORDINATION.md`, `CURRENT_STATE.md`, `TEST_INDEX.md`, and `NEXT_ACTION.md` — active operation, current checkpoint, test position, and next action.
6. `GITHUB_ACCOUNT_MIGRATION.md` and `ACCOUNT_BACKUP_MANIFEST_2026-11-07.md` — account migration and backup coverage.

## Archived source-account metadata
- Source GitHub repo: private `emh7snew-boop/8n-parallel-workflow-project`; one branch (`main`), 114 commit metadata records, two open Issues (Issue #2 has two comments), zero PRs, zero releases.
- Exported records live under `archive/emh7snew/8n-parallel-workflow-project/git-history/`.
- The old repository README now contains a final redirect banner to this canonical repository; do not write to the old account again.

## Backup pointers
- Phase 1 current live bundle: `workflow-backups/2026-11-07/phase-1-workflows-live-complete.json` (9 workflows / 116 nodes).
- Phase 4 current live bundles: `workflow-backups/2026-11-07/phase-4-core-workflows-live.json`, `phase-4-support-workflows-live-part-1.json`, and `phase-4-support-workflows-live-part-2.json` (22 workflows / 653 nodes).
- All 8 n8n Data Table schemas and row counts: `account-backups/2026-11-07/data-tables/data-table-schema-and-row-manifest.json`.
- Complete exported Data Table rows: `account-backups/2026-11-07/data-tables/workflow-backups-rows-01.json` through `workflow-backups-rows-08.json` (704/704 rows).
- Credential metadata only: `account-backups/2026-11-07/credentials/credential-metadata-inventory.json`. Secret values are intentionally absent.
- GitHub source history metadata and Issue text/comments: `archive/emh7snew/8n-parallel-workflow-project/git-history/`.

## Latest T-491/T-492 continuation checkpoint (2026-11-07)
- Full result: `T491_T492_PRODUCT_INDEX_PROJECTION_CANDIDATE_RESULTS_2026-11-07.md`.
- Contract: `T491_T492_QDRANT_TENANT_EXACT_ATTRIBUTE_CONTRACT_2026-11-07.md`.
- Candidate workflow snapshots: `workflow-backups/2026-11-07/t491-t492-qdrant-candidates-and-cleanup.json` (4 workflows / 30 nodes) and `workflow-backups/2026-11-07/t491-t492-product-projection-candidate-and-cleanup.json` (2 workflows / 18 nodes).
- Execution 4440 is 20/20 PASS_CANDIDATE on a temporary Product projection collection, and execution 4442 confirms the original products/services counts remain 20/50 after cleanup.
- T-491 remains PARTIAL / RELEASE OPEN; T-492 remains PARTIAL CANDIDATE / RELEASE FAIL because the live Indexer/Main were not integrated.
- Next action: qualify trusted Business_ID origin at the real Product ingestion webhook, then build an isolated copy of the actual Indexer graph. Do not change the active Product Indexer or production Qdrant collections yet.

## Preserve runtime safety
- These are snapshots, not instructions to import, replace, publish or activate workflows.
- At backup time, `bale_crm 2` and Phase 4 Main/Recovery Worker/Inspector were inactive.
- `Product Indexer` was active at export time; preserve that live state unless the owner directs otherwise.
- No workflow/data-table runtime changes were made to create this backup.
- Never put API keys, passwords, refresh tokens, encryption keys or real customer destinations in GitHub.


## Latest continuation checkpoint — 2026-11-08

- Actual Product Indexer-compatible Gemini → Qdrant candidate: workflow `CuCAeG5EzjEAeI50`, Execution 4491, 10/10 PASS_CANDIDATE; 21 embeddings; exact filters 5/5; replay idempotence and tenant-scoped deletion passed. Temporary collection cleaned.
- Post-run Qdrant audit Execution 4502 confirms existing products=20 and services=50 unchanged, both without Business_ID indexes. Phase 4 collections were not changed.
- Groq smoke test workflow `lTrzpy8mTuNLvcxP`, Executions 4497/4498: 8/8 tested credentials returned Organization has been restricted; 12 spares (grok n3-n14) are not tested. Escalate through Groq Console/Support; do not treat as VPN/DNS error.
- T-491 remains PARTIAL / RELEASE OPEN; T-492 PARTIAL CANDIDATE / RELEASE FAIL; T-493 currently fails for the eight tested credentials and has incomplete spare-pool coverage.
- Reports: `T491_T492_PRODUCT_INDEX_PROJECTION_CANDIDATE_RESULTS_2026-11-07.md`, `GROQ_CREDENTIAL_ORGANIZATION_RESTRICTION_SMOKE_TEST_2026-11-08.md`.
- Additional workflow backup: `workflow-backups/2026-11-08/t491-t492-gemini-qdrant-and-groq-smoke-candidates.json` (6 workflows / 62 nodes).
- Live `Product Indexer` remains active/unchanged; Main `bale_crm 2` remains inactive/unchanged. All new candidates remain inactive.

Next: qualify live Apps Script → Product Ingestion Webhook authentication/tenant source, build authenticated isolated Product and Service Indexer candidates, regress Main exact-spec query path, and resolve Groq organization restriction. Final test remains T-499.


## Latest 2026-11-08 Service candidate checkpoint

- Product candidate Execution 4491: 10/10 PASS_CANDIDATE with 21 real Gemini embeddings, exact filters, upsert replay and scoped delete.
- Service audit Execution 4503: 50 rows; explicit Specification is heterogeneous (5W30/10W40/Ah/brake position/standard/blank).
- Service candidate Execution 4504: 10/10 PASS_CANDIDATE with 51 real Gemini embeddings, tenant + metadata.Specification indexes, exact filters, idempotent upsert replay and scoped delete.
- Post-run Qdrant audit 4505 confirms original products=20/services=50 and no production tenant indexes. Phase 4 collections were not changed.
- Groq smoke 4497/4498: all 8 tested keys (six role + grok n1/n2) returned Organization has been restricted; remaining n3-n14 untested.
- T-491 remains PARTIAL / RELEASE OPEN; T-492 remains PARTIAL CANDIDATE / RELEASE FAIL; T-493 fails for the eight tested credentials / pool coverage partial.
- Service workflow backup: `workflow-backups/2026-11-08/t491-t492-service-gemini-qdrant-candidate.json` (2 workflows / 27 nodes).
- Full report: `T492_SERVICE_INDEXER_GEMINI_QDRANT_CANDIDATE_2026-11-08.md`.

Next: qualify Apps Script auth/tenant mapping, build authenticated isolated Indexer integrations, fix Main exact-spec query path, review Groq restriction, continue through T-499.


## Phase 4 continuation — real Gemini + exact Main normalizer + Qdrant V1/V2/delete (2026-11-08)

Live Main pZ2ToSqNSi4F1yNW remains inactive on version 43162bdd-5dd5-438f-ace7-4feb52c78d41 and currently uses Gemini Account 1 N6TCXEMwftLEQiU2. Execution 4506 returned a real finite 3072-dimensional embedding.

Credential 2 CJxqK8Kdslncck9A returned SERVICE_DISABLED for Google Cloud project 118658555246 in execution 4510; this is optional backup credential repair, not a VPN fault for the currently configured Main.

Execution 4511: 16/16 PASS_CANDIDATE for exact Business_Profile normalizer and ingress trust contract. The live webhook authentication:none/body Business_ID gap was reproduced; a target server-bound tenant guard blocks missing auth and spoof mismatch, but is not installed.

Execution 4514: 12/12 PASS_CANDIDATE for exact Main normalizer + two live Gemini embeddings + Qdrant V1/V2 replacement + exact delete. The V1/V2 point ID stayed constant while Content_Hash changed; exact delete returned zero on read-back. Only synthetic Business_ID PH4-VPN-4513 was used.

Executions 4515/4516 audited and removed the prior empty failed-attempt collection. Execution 4517 confirmed Qdrant 1.18.2, products=20, services=50 and only original collections remain.

Backup: workflow-backups/2026-11-08/phase4-gemini-qdrant-normalizer-candidates.json (6 workflows / 40 nodes). Report: PHASE4_REAL_GEMINI_QDRANT_CANDIDATE_2026-11-08.md.

Current real blockers: Business_Profile contains 0 approved rows; the live webhook has authentication:none; the source-side Google Sheets on-edit sender is unverified. Main remains inactive; do not invent business facts or activate the webhook.

Next: owner-approved Business_Profile row(s), authenticated source-to-webhook tenant binding, verified source-side sender, then a real initial load and update/delete read-back.