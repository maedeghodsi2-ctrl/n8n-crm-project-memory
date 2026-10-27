# T-418 — Search Route Filter Hardening on the T-417 Candidate

**Date:** 2026-10-27  
**Status:** PASS_SCOPED_N8N_NO_IO_SEARCH_ROUTE_FILTER_HARDENING  
**Accepted executions:** 3363 (product, 18/18) and 3364 (service, 15/15)

## Relationship to T-417

T-417 first established that unique product/service candidate webhook paths were wired to separate policy validators (15/15 cases and 30/30 assertions in version `45eff5e3-870a-4bfd-aa4d-a9c9ff00234d`). T-418 hardened those same two Code nodes in the same inactive four-node candidate workflow; the new version is `e573275d-b4bb-4ef0-bb75-df5cdd294fca`. The original T-417 result remains a historical graph-topology baseline.

## Result

**33/33 cases PASS** in successful n8n manual executions with synthetic pinned inputs.

| Candidate route | Execution | Cases | Result |
|---|---:|---:|---|
| Product | 3363 | 18 | PASS |
| Service | 3364 | 15 | PASS |

Both routes:
- Require explicit `mode=search`; reject `index`, missing/unsupported modes and conflicting `mode/operation`.
- Fix the server-side domain and collection for the chosen route; reject caller overrides and empty queries.
- Reject malformed filter containers, object-valued exact filters, invalid IDs and conflicting ID aliases.
- Normalize Persian and Arabic-Indic numeric identifiers to numbers, while preserving nonnumeric string IDs.
- Reject unknown filter fields instead of silently dropping them. Product numeric fields/ranges are validated, including Persian/Arabic-Indic numbers and aliases.
- Return `externalIO=false` and `qdrantWrite=false`.

## Safety read-back

Workflow [CRM T-417 Active-Based Search Route Candidate — No I/O](https://desktop-60tp8ff.tail10f800.ts.net/workflow/7AhfVC7Cow8n818j): version `e573275d-b4bb-4ef0-bb75-df5cdd294fca`, four nodes, `active=false`, `activeVersionId=null`, no credentials and no external-I/O nodes. No live webhook request, active Indexer execution, Qdrant write, or main `bale_crm 2` mutation occurred.

## Release limitations

1. The candidate contains only webhook + Code validation. It is not connected to an embedding step, Switch, Qdrant search, or result parser; therefore it is not end-to-end retrieval proof.
2. Both candidate webhook nodes currently specify `authentication=none`. Do not activate or publish them until a trusted authentication/source policy is agreed and tested.
3. The live Product Indexer active version remains unchanged and divergent from its saved draft. T-418 does not authorize publication of either version.
4. Keep ingestion separate. A search route must never reach an upsert/write node.

## Evidence

- Exact current Code-node source snapshots: [tests/t417_active_based_search_route_nodes.js](../tests/t417_active_based_search_route_nodes.js)
- Structured report: [backups/t418_search_route_filter_hardening_2026-10-27.json](../backups/t418_search_route_filter_hardening_2026-10-27.json)
- Original graph-topology baseline: [T-417 spec 70](70_T417_ACTIVE_BASED_SEARCH_ROUTE_CANDIDATE_2026-10-27.md)

## Next gate

Create a separate inactive/unpublished candidate that connects the validated product/service routes through a Switch matching the current active Indexer, where the search branch reaches an in-memory sentinel and the index branch reaches a block sentinel. Prove with synthetic pinned data that valid route cases execute only the search sentinel, invalid inputs do not reach either I/O branch, and an explicit index probe is blocked by the sentinel. Do not add Qdrant/HTTP or activate webhooks yet.
