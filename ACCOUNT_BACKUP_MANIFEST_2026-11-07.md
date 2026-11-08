# Account and workflow backup manifest — 2026-11-07

## Canonical destination
- GitHub account: `maedeghodsi2-ctrl`
- Private repository: [n8n-crm-project-memory](https://github.com/maedeghodsi2-ctrl/n8n-crm-project-memory)
- All future project documentation, test evidence and backups must be written here.
- Historical GitHub source account: `emh7snew-boop`; its source repository is retained as an archival copy under `archive/emh7snew/8n-parallel-workflow-project/`.

## n8n source snapshot
- Connected n8n project ID: `tMufGxwGrR88hvA4`.
- Export method: read-only full workflow-detail reads and read-only Data Table reads.
- Backup date: 2026-11-07.
- No n8n workflow, credential, table, project, activation or runtime setting was modified during this export.

## Current workflow definitions

### Phase 1 — 9 workflows / 116 nodes
File: [phase-1-workflows-live-complete.json](workflow-backups/2026-11-07/phase-1-workflows-live-complete.json)

Contains:
- `bale_crm 2` — 70 nodes, inactive, version `1d12204a-7cb0-4a86-8ef3-930f0eda24bc`.
- Legacy `bale_crm` — 4 nodes, inactive.
- Product Lookup — 4 nodes, inactive.
- Service Lookup — 4 nodes, inactive.
- CRM Lookup — 4 nodes, inactive.
- Product Indexer — 13 nodes, **active**, version `9c2e7a59-cdc4-4436-a174-5b5c33d69055`.
- Service Indexer — 9 nodes, inactive.
- Two explicitly named Phase 1 synthetic extractor harnesses — 8 nodes total, inactive.

### Phase 4 — 22 workflows / 653 nodes
Core bundle: [phase-4-core-workflows-live.json](workflow-backups/2026-11-07/phase-4-core-workflows-live.json)
- Main `n8n crm phase 4` — 468 nodes, inactive, version `1970cfd0-6f8b-4045-8122-28b0209ff090`.
- Recovery Worker — 28 nodes, inactive.
- Recovery Inspector — 6 nodes, inactive.
- Core total: 502 nodes.

Support bundles:
- [Support part 1 — 10 workflows / 101 nodes](workflow-backups/2026-11-07/phase-4-support-workflows-live-part-1.json)
- [Support part 2 — 9 workflows / 50 nodes](workflow-backups/2026-11-07/phase-4-support-workflows-live-part-2.json)

The Phase 4 support export includes the Contact Permission Resolver, synthetic/diagnostic workflows and the four SMS.ir support/test workflows. All 22 Phase 4 workflows were read successfully. None was active at export time.

### Backup total
- Phase 1: 9 workflows / 116 nodes.
- Phase 4: 22 workflows / 653 nodes.
- Total: **31 workflows / 769 nodes**.
- The older 7-workflow Phase 1 and 22-workflow Phase 4 bundles remain in place as historical snapshots; the new files are the newer live read-back.

## n8n Data Tables — complete read snapshot
File: [Data Table schemas and row-count manifest](account-backups/2026-11-07/data-tables/data-table-schema-and-row-manifest.json)

Eight tables were found:
- `Phase4_Message_Attempts`: 0 rows.
- `Phase4_Followup_Action_Queue`: 0 rows.
- `Phase4_Delivery_Receipts`: 0 rows.
- `Phase4_Manual_Recovery_Queue`: 0 rows.
- `Phase4_Business_Config_Registry`: 0 rows.
- `Phase4_Contact_Permissions`: 0 rows.
- `Phase2_Analysis_History`: 0 rows.
- `Workflow_Backups_2026_10_09`: **704 rows**.

All 704 rows in the non-empty backup table were exported as eight ordered page files:
- [Page 01 — IDs 1–100](account-backups/2026-11-07/data-tables/workflow-backups-rows-01.json)
- [Page 02 — IDs 101–200](account-backups/2026-11-07/data-tables/workflow-backups-rows-02.json)
- [Page 03 — IDs 201–300](account-backups/2026-11-07/data-tables/workflow-backups-rows-03.json)
- [Page 04 — IDs 301–400](account-backups/2026-11-07/data-tables/workflow-backups-rows-04.json)
- [Page 05 — IDs 401–500](account-backups/2026-11-07/data-tables/workflow-backups-rows-05.json)
- [Page 06 — IDs 501–600](account-backups/2026-11-07/data-tables/workflow-backups-rows-06.json)
- [Page 07 — IDs 601–700](account-backups/2026-11-07/data-tables/workflow-backups-rows-07.json)
- [Page 08 — IDs 701–704](account-backups/2026-11-07/data-tables/workflow-backups-rows-08.json)

Read-back verification: 704/704 rows, 704 unique row IDs, contiguous range 1–704, no duplicate or missing ID.

## Credential inventory
- [Credential metadata inventory](account-backups/2026-11-07/credentials/credential-metadata-inventory.json)
- 39 credential metadata records (ID, display name, type and project reference).
- Secret values, API keys, refresh tokens, passwords and private keys were not exported. Credential references are not equivalent to portable credentials; they must be recreated/reconnected securely in any new n8n instance.

## GitHub source repository archive
- Source: `emh7snew-boop/8n-parallel-workflow-project`, private; this was the only repository returned for the linked source account.
- Destination archive: `archive/emh7snew/8n-parallel-workflow-project/`.
- The 4 source tracked files and nested research documents were copied with matching Git blob SHAs; the final README redirect was then synchronized to the archived README.
- Source GitHub metadata archive: `archive/emh7snew/8n-parallel-workflow-project/git-history/`.
  - 114 commit metadata records across the only branch, `main`.
  - 2 open Issues, including both comments on Issue #2.
  - 0 pull requests and 0 releases.
  - Repository metadata and branch listing captured.
- Source remains private and intact. One final README redirect commit was added so agents entering the old repository are sent to the canonical destination. No archive flag, branch protection, permission or access setting was changed.

## What this backup does not contain
This is a workflow-definition and n8n Data Table backup, not a byte-for-byte image of the Docker/n8n host. It does **not** include:
- n8n execution history and full execution input/output payloads;
- actual secret material for credentials, environment variables or encryption keys;
- Google Sheets workbook contents or Google Drive files;
- Qdrant collection contents, vectors or snapshots;
- PostgreSQL/Docker volumes, filesystem binary data, Redis state or container configuration;
- Full Git commit object database (commit metadata is archived, but not Git objects/trees/pack files), repository settings, GitHub Actions secrets, and any external account resources.

Do not claim these excluded systems are backed up. A full host/database backup requires a separate controlled export of the relevant Docker volumes and external services. Do not restore/import or activate any workflow from these JSON snapshots without the owner's explicit instruction.


## Additional T-491/T-492 diagnostic and candidate workflow snapshots — 2026-11-07

These are separate from the base Phase 1/Phase 4 backup counts above:
- `workflow-backups/2026-11-07/t491-t492-qdrant-candidates-and-cleanup.json`: 4 manual-only inactive workflows / 30 nodes.
- `workflow-backups/2026-11-07/t491-t492-product-projection-candidate-and-cleanup.json`: 2 manual-only inactive workflows / 18 nodes.
- Total additional snapshots: 6 workflows / 48 nodes.
- The Product projection candidate wrote only to a temporary collection that was deleted; post-cleanup GET read-back confirms the original `products` (20 points) and `services` (50 points) collections remain unchanged.
- These are diagnostic/test snapshots, not instructions to import, publish or activate them.
- Results and limitations: `T491_T492_PRODUCT_INDEX_PROJECTION_CANDIDATE_RESULTS_2026-11-07.md`.


## Additional Phase 1 T-491/T-492/T-493 test workflows — 2026-11-08

- Bundle: [Gemini/Qdrant and Groq smoke-test candidates](workflow-backups/2026-11-08/t491-t492-gemini-qdrant-and-groq-smoke-candidates.json).
- 6 inactive/manual-only workflows / 62 nodes:
  - Actual Product Indexer-compatible Gemini → isolated Qdrant candidate (23 nodes).
  - Exact candidate cleanup (4 nodes).
  - Leftover collection read-only audit (7 nodes).
  - Exact leftover collection cleanup (5 nodes).
  - Earlier target collection read-only audit (5 nodes).
  - Groq credential smoke test (18 nodes).
- Credential secret values are not included; only credential ID/name references remain in the workflow definitions.
- The actual Product candidate's temporary Qdrant collection was deleted. Post-run GET-only audit 4502 confirms the original Product and Service collections remain 20 and 50 points and unchanged.
- All six diagnostic workflows are inactive. Do not import, publish or activate from this snapshot without owner approval.
- Execution evidence: Product candidate 4491 (10/10 PASS_CANDIDATE), Qdrant audit 4502, Groq smoke tests 4497/4498 (8 credentials returned Organization has been restricted).
- Full reports: T491_T492_PRODUCT_INDEX_PROJECTION_CANDIDATE_RESULTS_2026-11-07.md and GROQ_CREDENTIAL_ORGANIZATION_RESTRICTION_SMOKE_TEST_2026-11-08.md.


## Additional Service candidate workflow snapshot — 2026-11-08

- Bundle: `workflow-backups/2026-11-08/t491-t492-service-gemini-qdrant-candidate.json`.
- 2 inactive/manual-only workflows / 27 nodes: read-only Services source audit (3 nodes) and actual Service Indexer-compatible Gemini/Qdrant candidate (24 nodes).
- Credential metadata only; no API secret values included.
- Candidate Execution 4504 wrote only to a temporary collection, then deleted it. Post-run audit 4505 confirms original products/services remain 20/50 points and unchanged; Phase 4 collections untouched.
- Do not import, publish or activate these workflow snapshots without owner approval.
- Full candidate report: `T492_SERVICE_INDEXER_GEMINI_QDRANT_CANDIDATE_2026-11-08.md`.


Additional Phase 4 candidate bundle — 2026-11-08

workflow-backups/2026-11-08/phase4-gemini-qdrant-normalizer-candidates.json contains 6 inactive/manual-only workflows / 40 nodes: Gemini credential tests, normalizer/trust contract, real Qdrant V1/V2/delete candidate and exact audit/cleanup workflows.
Credential secrets are not stored; only workflow credential references remain.
Executions 4511 and 4514 passed 16/16 and 12/12 candidate checks. Temporary collection data was deleted. The Main Phase 4 workflow and production collection remain unchanged.
Full evidence: PHASE4_REAL_GEMINI_QDRANT_CANDIDATE_2026-11-08.md.

## Phase 4 Main/source/auth readiness backup — 2026-11-08

- `workflow-backups/2026-11-08/phase4-main-source-auth-and-readiness-backup.json`: 5 workflows / 42 nodes:
  - Phase 4 Main (8 nodes; inactive/unpublished).
  - Business_Profile source-readiness audit (5 nodes; inactive/read-only).
  - Business Knowledge collection verifier (3 nodes; inactive/read-only).
  - Normalizer/ingress trust contract (2 nodes; inactive/no I/O).
  - Real Gemini/Qdrant V1/V2/delete candidate (24 nodes; inactive/manual-only).
- Separate related bundle: `workflow-backups/2026-11-08/phase4-gemini-qdrant-normalizer-candidates.json` (6 workflows / 40 nodes).
- Apps Script source is stored as `PHASE4_BUSINESS_PROFILE_SHEETS_SYNC.gs`; it contains no secret. It has script-lock and bounded-retry hardening but is not installed in the live Apps Script project.
- Production/main workflow and original Qdrant collections remain unchanged; Main stays inactive.
