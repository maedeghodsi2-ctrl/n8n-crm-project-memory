# Static Workflow Graph Audit — 2026-10-28

**Mode:** read-only graph analysis from saved snapshots. No n8n workflow was executed, tested, activated, published, or changed in this audit.

## Why findings are labelled by freshness

The current n8n server began returning internal/connection errors for `get_workflow_details` and `search_workflows` after earlier successful reads. Therefore, saved snapshots are evidence for the version/date they describe, not proof of current live parity. Draft edits must wait for fresh read-back.

## 1. Main `bale_crm 2`

| Item | Last fresh known live state | Snapshot used for static edge analysis |
|---|---|---|
| Workflow ID | `5JoiNHqrA5YFLnYS` | Same ID |
| Current saved draft | `2876a51e-a8f6-4a2e-ac2a-15fab14e4f51`, 72 nodes, inactive/unpublished on last successful read-back | `f09ebfdb-9ca8-48b1-9ba0-89f4ad86c11a`, captured 2026-10-19 |
| Edges / connection-source entries | Current full edge map could not be re-read after MCP errors | 91 edges / 71 connection-source entries in the 2026-10-19 snapshot |
| Dangling edge targets | Not currently verifiable | **0** unknown source/target names in snapshot |
| Flow-level concerns | Current graph parity is unverified | `Edit Fields` has no incoming edge yet outputs to `Identify Business`; it is unreachable from the only recorded trigger `TEMP Caller Test Trigger`. This likely represents an alternate/temporary input path, but must be rechecked live before deciding to connect or remove it. |
| Model subnodes | Must be evaluated separately from ordinary main-flow reachability | Groq chat-model nodes are AI subnodes wired to Agents through AI connection types; their lack of an ordinary trigger input is not, by itself, an orphan defect. |
| Main response sink | Last snapshot | `Response Guard` has no outgoing main-flow edge, consistent with it being the intended final node. Do not add a sender after it during this structural pass. |

**Structural interpretation:** the 2026-10-19 main snapshot has no dangling connection references. It does have one possible temporary/alternate input node that is not reachable from the recorded manual trigger. The current draft must be re-read before this is classified as a definite live defect. The main workflow currently has a temporary/manual entry in the recorded snapshot, not a confirmed release entrypoint. Confirm whether it is intended to be a callable child workflow or needs a real production trigger only after mapping its actual caller; do not invent a trigger type or sender.

## 2. Product Indexer active version vs draft

Current last successful read-back (2026-10-27):

| Version | Nodes | Edges | Connection-source entries | Dangling target references | Graph components |
|---|---:|---:|---:|---:|---:|
| Active `38f32a65-5c5e-456c-b565-893d197fc7e6` | 13 | 12 | 10 | 0 | 2 |
| Draft `72c9deb5-fc0b-44de-b9d5-60c51aa0511d` | 15 | 14 | 12 | 0 | 2 |

Expected independent webhook entrypoints do not need to connect to one another; the components here reflect two distinct purposes, not a malformed graph by definition.

### Component A — search/upsert processing

Active version:
`Webhook` + `Product Search Webhook` + `Service Search Webhook` → `Default Data Loader1` → `HTTP Gemini` and `Merge` → `Product Operation Switch` → search branch `HTTP Qdrant Product Search` → `Parse Product Search Results`, or index branch `HTTP Qdrant1` (PUT points).

Draft version adds:
`Product Search Webhook` → `Validate Product Search Request` → `Default Data Loader1` and `Service Search Webhook` → `Validate Service Search Request` → `Default Data Loader1`. The generic `Webhook` still goes directly into the Loader in the recorded draft, which means the draft also needs route/auth/ingestion-purpose review; the two added query validators alone do not secure every entrypoint.

### Component B — manual setup/product sheet read (structural gap)

Both active and draft snapshots show:
`When clicking ‘Execute workflow’` → `HTTP Request` (PUT creates the `products` collection) → `Get row(s) in sheet` (reads rows from the `product` tab).

The path stops after the sheet-read node. It has **no edge** into the embedding/loader/upsert component, so the sheet rows are not carried through that flow. This is a definite gap if the route's intended purpose is to ingest the product rows it reads.

**Do not fix this with a direct edge to the shared Loader.** The current draft requires explicit mode; the shared Loader is also reached by public webhooks, and its next stages include embedding and the Qdrant upsert path. The structural fix should add a separate, trusted ingestion-preparation node from the Sheet branch, set/validate product-domain and explicit authorized ingestion intent, and route it into the processing stage without allowing query-only webhook paths to reach the upsert branch. Confirm the exact field contract and connections from a fresh read-back before editing.

### Other release blockers are not edge defects

- Active Indexer is 13 nodes and has no two draft-only query validators. Draft is 15 nodes and changes more than just those validators, including the upsert URL/body; do not publish it wholesale.
- Last tested contract sources show active missing/unsupported mode can fall into the index branch and Persian/Arabic-Indic record IDs are not normalized. These are known functional/security risks to report later, not a reason to run tests during this pass.
- The old generic UUID `Webhook` purpose/source/auth is not sufficiently established for release; keep it separate from query-only routes until its caller and authorization are known.

## 3. T-420 authenticated search-route candidate (saved read-back 2026-10-28)

| Item | Result |
|---|---|
| Workflow | `43exUcsOdxr8DDYT`, version `a20a398a-56a6-4aa8-b378-544c094a9fed` |
| Nodes / edges / components | 9 nodes / 8 edges / 1 component |
| Dangling connection targets | 0 |
| Flow-level orphan nodes | 0; three roots are intentional separate entrypoints: Product Webhook, Service Webhook, and a Manual synthetic index probe |
| Route shape | Product Webhook → fixed Product route policy → Switch; Service Webhook → fixed Service route policy → Switch; search branch to in-memory Search Sentinel; index branch to in-memory Block Sentinel. The manual probe also goes through the Switch. |
| Authentication | Webhooks are configured for Header Auth, but neither has a credential bound in the saved read-back. Therefore endpoint authentication is NOT release-ready. |
| Functional status | This is a no-I/O candidate/sentinel graph; it is not the production retrieval or ingestion workflow and should not replace the Indexer. |

Do not run or change this candidate during the current structure-only phase. It is a useful graph reference for route separation but still has credential/entrypoint decisions outstanding.

## 4. Candidate and workflow housekeeping

- T-417 candidate `SKpifO3CrybYwciz` had a 13-node topology in its last pre-run read-back; its execution/post-run state is explicitly unknown because MCP calls failed. Treat it as **unverified**, do not archive/delete it, and do not retry its test while the user has paused tests.
- T-412 and T-414 are inactive, Code-only candidate workflows with saved sources/results; they are documentation/contract artifacts, not production workflows. Leave them inactive and identify them clearly as candidates; do not publish them.
- The old `bale_crm` workflow remains out of scope and must not be modified.
- No attempt was made to join separate triggers into one component merely to make the graph appear connected. A workflow can correctly contain multiple independent trigger roots when each has a documented purpose.

## 5. Next structural work (no tests)

1. Restore only read-only n8n visibility and inventory every relevant workflow by exact ID/name/version/activity. Do not edit from a stale snapshot.
2. Re-read the current main workflow and each intended child/utility workflow. For each, classify every independent root, terminal node, AI subnode, disabled node, disconnected node and branch.
3. For main `bale_crm 2`, verify whether `Edit Fields` is still an alternate temporary entrypoint and whether the main trigger is intended only for manual harnessing. Map actual callers before replacing/adding a production trigger.
4. For Product Indexer draft, prepare an explicit ingestion route for the product Sheet reader; keep it distinct from all search-only webhook paths. Review the route map before any mutation.
5. Review node positions/names/groupings and child-workflow references after the connection map is settled. Rename only when all expressions/references are confirmed.
6. Apply reviewed, draft-only structural edits in small batches; read back and diff the saved graph after each batch. No workflow execution, functional tests, publication or activation.
7. At completion, provide the user a publication decision report: structural paths now connected, intentional independent roots, residual connection/credential problems, known functional risks, and the later tests/decisions required. The user decides whether to publish.

## Evidence references

- [Product Indexer selected active/draft snapshot (2026-10-27)](backups/product_indexer_active_draft_t413_selected_snapshot_2026-10-27.json)
- [Product Indexer full active/draft snapshot (2026-10-16)](backups/product_indexer_active_draft_full_snapshot_2026-10-16.json)
- [Main workflow saved snapshot (2026-10-19)](backups/bale_crm_2_t386_live_recheck_pretest_snapshot_2026-10-19.json)
- [T-420 saved candidate graph read-back (2026-10-28)](backups/t420_authenticated_search_route_nodes_2026-10-28.json)
- [Structure-only release-preparation instructions](WORKFLOW_STRUCTURE_RELEASE_PREP_2026-10-28.md)
