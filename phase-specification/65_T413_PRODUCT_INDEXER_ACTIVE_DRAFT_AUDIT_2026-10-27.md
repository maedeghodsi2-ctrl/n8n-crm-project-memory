# T-413 — Exact Saved Product Indexer Active/Draft Loader Audit

**Date:** 2026-10-27  
**Status:** PASS_SCOPED_EXACT_SAVED_LOADER_CONTRACT  
**Scope:** Read-only saved source inspection plus local pure-transform tests. No Indexer workflow was executed in this audit.

## Current versions

The workflow **Product Indexer** (`HWl3w4iMas70Owsq`) is active. Its saved active version is `38f32a65-5c5e-456c-b565-893d197fc7e6` with 13 nodes. Its distinct draft is `72c9deb5-fc0b-44de-b9d5-60c51aa0511d` with 15 nodes. The two draft-only nodes are `Validate Product Search Request` and `Validate Service Search Request`. The draft must not be published wholesale merely to apply a one-line filter or mode fix.

## Exact-code contract test

Retrieved `Default Data Loader1` JavaScript from both the exact active version and the current draft, then evaluated the code as a pure transform against synthetic inputs in an isolated JavaScript runtime. **8/8 cases and 16/16 assertions PASS.** No n8n workflow, webhook, HTTP, Gemini or Qdrant node ran.

| Case | Saved active version | Current draft |
|---|---|---|
| Missing `mode` and `operation` | Defaults to `index` | Throws “Missing or invalid mode” |
| Unsupported `mode=lookup` | Falls through to `index` branch | Throws “Unsupported mode” |
| Persian-digit record ID | Preserves string `۱۲۳` | Normalizes to numeric `123` |
| Arabic-Indic record ID | Preserves string `١٢٣` | Normalizes to numeric `123` |
| Conflicting `mode=search`, `operation=index` | Uses `mode=search` | Throws conflicting-fields error |
| Valid explicit product search | `search/products` | `search/products` |
| Empty search query | Rejected | Rejected |
| Array-shaped filters | Passes through to search construction | Rejected as invalid filter shape |

## Historical upsert-path evidence — Execution 3267

Read-only run-data inspection of manual Execution **3267** (2026-10-25 17:49:59–17:50:03 UTC) shows:
- `Default Data Loader1` emitted `operation=index`, `domain=product`, `collection=products`, `Product_ID=987654`.
- `Product Operation Switch` ran.
- `HTTP Qdrant1` ran and its node execution status was `success`.

This is evidence that the historical run traversed the HTTP Qdrant upsert/write path. The returned execution output does **not** include an independent Qdrant read-after-write receipt, so persistent remote state is not claimed as verified. This historical operation was not performed during T-413.

Earlier Execution **3266** in the separate synthetic reproduction workflow passed 22/22 cases and 67/67 assertions with `externalIO=false`, `realHTTP=false`, and `qdrantWrites=false`; however, it tested the exact **draft** loader copy, not the active version, so it is not active-version safety proof.

## Release implications

1. **Treat active missing-mode → index fallback as a release blocker.** The public Product/Service query paths in the active version have no corresponding draft-only validator node in their route.
2. Keep active/draft separation. Do not publish the divergent 15-node draft wholesale.
3. Prepare an active-based, narrowly reviewed patch or candidate, and prove mode validation, invalid/conflicting mode blocking, exact Persian/Arabic-Indic ID filtering, and query-only webhook behavior in no-I/O tests before considering a separate release.
4. Do not execute the active Indexer, send `mode=index`, write Qdrant, or publish the current divergent draft while validating response logic.

## Evidence boundary

T-413 is a saved-source/pure-transform audit, not a live endpoint test. It proves the source-contract difference and the branch-selection/filter behavior for the tested inputs; it does not claim current remote Qdrant contents. The main `bale_crm 2` workflow remains separate and inactive/unpublished.


## Saved-code evidence

- Selected current active/draft nodes and relevant connections: [backups/product_indexer_active_draft_t413_selected_snapshot_2026-10-27.json](../backups/product_indexer_active_draft_t413_selected_snapshot_2026-10-27.json).
- A later synthetic route-policy candidate is documented separately in [T-414](66_T414_INDEXER_ROUTE_POLICY_CANDIDATE_2026-10-27.md); that candidate does not change this audit's finding that the live active workflow is unpatched.
