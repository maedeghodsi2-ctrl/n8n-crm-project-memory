# Workflow Structure and Release-Preparation Pass — 2026-10-28

**Working mode:** structure-only; no tests, no workflow execution, no publication/activation, no external I/O.

## User's current decision

The current goal is **not** to test answer quality or execute the system yet. First make the workflows orderly and structurally connected so that the user can review a coherent release candidate. After structure is ready, report known functional risks/blockers and let the user decide whether to publish. Do not publish or activate on the user's behalf.

## Confirmed scope and safety

- Main workflow: `bale_crm 2`, ID `5JoiNHqrA5YFLnYS`; last successful read-back version `2876a51e-a8f6-4a2e-ac2a-15fab14e4f51`, 72 nodes, inactive/unpublished.
- Product Indexer: ID `HWl3w4iMas70Owsq`; last successful read-back showed active version `38f32a65-5c5e-456c-b565-893d197fc7e6` with 13 nodes and a distinct 15-node draft `72c9deb5-fc0b-44de-b9d5-60c51aa0511d`.
- The previous read-back for the main workflow and Indexer succeeded earlier in the session, but subsequent n8n read-only calls began returning internal tool errors. **Do not use the previous snapshots to overwrite a potentially newer live draft.** Structural edits are paused until fresh read-back works.
- The main workflow must stay inactive/unpublished. Do not activate or publish the Indexer draft. Do not run any workflow or node, including manual triggers; do not test LLMs/response paths; do not call HTTP/Gemini/Qdrant, sender, caller or child workflow; do not read/write Google Sheets or CRM in this phase.

## Detailed Product Indexer target wiring

The route-by-route connection proposal is in [PRODUCT_INDEXER_TARGET_GRAPH_PLAN_2026-10-28.md](PRODUCT_INDEXER_TARGET_GRAPH_PLAN_2026-10-28.md). The key rule is to connect the manual product-sheet route through a separate explicit ingestion-preparation node; do not wire the Sheet reader directly into the shared Loader, because that Loader is also reached from webhooks and may reach the upsert branch.

## Static graph audit results (read-only snapshots)

See the detailed [Static Workflow Graph Audit](WORKFLOW_GRAPH_AUDIT_2026-10-28.md). Key findings: the historical main snapshot has no dangling targets but one potentially temporary/unreachable `Edit Fields` input; Product Indexer active and draft both have a second manual setup/read component that ends after reading product rows; the saved T-420 candidate graph is fully connected but lacks a bound Header Auth credential and is only a sentinel candidate. These are snapshot-based findings; current n8n read-back is still unavailable, so no workflow mutations are safe yet.

## Static structural finding already established

### Product Indexer graph (based on last successful read-back)

The active 13-node graph has two logically separate clusters:
1. Query/embedding cluster: three webhook entries feed `Default Data Loader1`, then embedding + `Merge` + `Product Operation Switch`; the switch routes search to `HTTP Qdrant Product Search` and then `Parse Product Search Results`, or indexing to `HTTP Qdrant1` (PUT points).
2. Manual setup/read cluster: `When clicking ‘Execute workflow’` → `HTTP Request` (PUT creates the products collection) → `Get row(s) in sheet` (reads the product tab), and then the recorded graph ends. There is no edge from the Sheet read into the loader/embedding/upsert cluster.

The second cluster is an identifiable **structural flow gap** if the intended purpose is to ingest the rows it just read: the graph reads product rows but never connects them to embedding/upsert processing. However, it is not safe simply to add a direct edge: the current draft loader requires explicit mode, and a connection into the shared loader could expose an indexing/upsert path to webhook-originated input. The correct structural candidate must add a **trusted, explicit ingestion-preparation/routing node** on the manual Sheets branch and keep query-only webhook routes incapable of reaching `HTTP Qdrant1`. This must be implemented and read back in a draft only; do not execute it.

Other confirmed structural difference: the draft adds `Validate Product Search Request` and `Validate Service Search Request`, routing their respective search webhooks through them before the shared loader. The active workflow lacks these nodes. Do not publish the divergent draft wholesale.

## Structure-only completion sequence

1. Restore current read-only n8n access and inventory every in-scope workflow by ID/name/version/activity. Do not infer the full workflow list from the previous partial search response.
2. For each in-scope workflow, build a static graph audit: nodes, connection edges, triggers, sinks, invalid/missing targets, disconnected components, unreachable nodes, switch/IF output branches, and child-workflow references. Treat each independently invoked trigger and intentional utility route as its own expected graph component; never connect nodes just to achieve a single connected component.
3. Main `bale_crm 2`: map all 72 nodes against intended response flow and current subworkflow calls. Record every disconnected node/branch. Make only unambiguous draft connection/layout/name/description changes after exact read-back.
4. Product Indexer: first design the explicit manual-ingestion route. Keep its ingestion route separate from Product Search and Service Search. Preserve all three webhook entry points and response endpoints. Make route connectivity clear, and do not publish the current divergent draft.
5. Inspect each referenced child workflow in read-only mode. Do not execute it. Connect orphaned internal nodes only where the input/output contract and intended route are unambiguous. Keep side-effect endpoints explicitly downstream of guarded routes.
6. Arrange nodes left-to-right by trigger → validation/normalization → processing → external service → parsing/response; use readable names/grouping and avoid decorative rewrites of working logic. Do not rename nodes that are referenced by expressions unless all references can be reviewed.
7. Re-read every changed draft and compare versions/connections. Verify only by saved-state inspection, not by running tests. The result of this step is a **structurally prepared release candidate**, not a verified working/production release.
8. Prepare a final user decision memo: structural issues closed, remaining disconnected/intentional components, known functional risks from existing evidence, credentials/configuration issues, active-vs-draft differences, external I/O/send/persistence boundaries, rollback considerations and remaining tests the user may later authorize. Then stop and let the user decide whether to publish.

## Immediate blocker

As of the last attempt, current n8n `get_workflow_details` and `search_workflows` calls were failing internally. Earlier successful snapshots are available but are not sufficient to safely mutate the current draft after an access interruption. Retry read-only only; no write or execution until fresh read-back is available.

## Explicit completion criteria

- Every intended path has a documented trigger-to-end route.
- No unexplained orphan/disconnected node or unhandled Switch/IF branch remains.
- Search route and index/upsert route are structurally separated.
- Every workflow-to-workflow reference resolves to the intended workflow; no retired workflow is substituted.
- Main response path remains disconnected from real sender/customer writes during release preparation.
- Every changed workflow is read back, diffed and left in draft; no workflow is activated/published.
- The user receives an honest list of unresolved functional risks before deciding publication.


## Known workflow inventory from saved evidence

The static inventory currently identifies `bale_crm 2` (`5JoiNHqrA5YFLnYS`), Product Indexer (`HWl3w4iMas70Owsq`), an inactive Service Indexer (`mEad1xwhDxR63Mmg`) sharing the generic UUID webhook path, Product Lookup (`Sos2bwKzNFh1Bnoq`), Service Lookup (`gONgzHHGqdCHDDge`), T-417 candidate (`SKpifO3CrybYwciz`, post-attempt state unknown), T-420 route candidate (`43exUcsOdxr8DDYT`, no credential bound), and evidence-only T-412/T-414 harnesses. This is a partial inventory because instance-wide `search_workflows` currently fails internally; the generic CRM Lookup ID and any other callers still require a fresh read-only list/details scan.

**No further system tests, harness executions or webhook calls are to be run under the user's current instruction.** T-417's unverified execution history should be reviewed only as a read-only metadata lookup if access returns; no retry or replay is authorized in this phase.
