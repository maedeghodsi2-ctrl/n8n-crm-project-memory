# T-401 — Legacy → DATA-010 Canonical → T-399 Compatibility Chain (2026-10-26)

**Status:** `PASS_SCOPED_SYNTHETIC_END_TO_END_CONTRACT` — contract chain only; no live integration.

## Final accepted execution

- **Execution 3269 — success**
- **14/14 cases PASS; 38/38 assertions PASS; 0 failures**
- Workflow: `CRM T-401 Legacy Canonical Compatibility Chain - Synthetic No I/O`
- Workflow ID: `xoW3rMBpUGLeeTE2`
- Version ID: `d12a0a40-55a0-4937-b722-be63146599ae`
- UTC run time: `2026-10-26T04:25:19.666Z` → `2026-10-26T04:25:19.781Z`
- Post-run read-back: inactive, `activeVersionId=null`, 2 nodes (Manual Trigger + Code), no credentials and no external-I/O node.
- Exact Code-node source: [t401_legacy_canonical_compatibility_chain_node.js](../tests/t401_legacy_canonical_compatibility_chain_node.js)
- Structured result: [t401_legacy_canonical_compatibility_execution3269_2026-10-26.json](../backups/t401_legacy_canonical_compatibility_execution3269_2026-10-26.json)
- [Open the isolated n8n harness](https://desktop-60tp8ff.tail10f800.ts.net/workflow/xoW3rMBpUGLeeTE2)

## What was composed

1. A synthetic flat legacy CRM row set and explicit identity bindings.
2. A newly specified legacy-flat → `crm.customer-context/1.0.0` envelope mapper based on the documented T-396 contract rules.
3. The exact projection helper from the T-399 compatibility test, mapping canonical envelope → current flat `Build Customer Context`-compatible input.
4. Assertions on both upstream mapping status and downstream projection behavior.

The harness did **not** call the T-396 or T-399 workflow as a subworkflow. The legacy mapper is a contract-compatible subset newly made explicit for this chain, not a claim that the T-396 implementation source was reused unchanged.

## Coverage and results

| Scenario | Result | What it proves in this harness |
|---|---|---|
| Valid end-to-end chain | PASS | Business_ID, canonical Customer_ID and platform User_ID remain distinct; current inbound IDs stay separate; five sourced/confirmed prior exchanges survive; facts are not inferred from insights; purchase/service snapshots stay non-authoritative; zero/false/Opt_Out survive |
| Same platform user across tenants | PASS | Rows scoped to another Business_ID do not leak into the selected context |
| Missing business / missing binding | PASS | Fails closed without a compatibility payload |
| Duplicate/ambiguous identity binding | PASS | Rejects instead of choosing the first mapping |
| Mixed scoped and unscoped rows | PASS | Rejects a source set with ambiguous scope |
| Legacy source without explicit single-business binding | PASS | Rejects unscoped source use |
| Confirmed single-business source binding | PASS | Allows scoped legacy use only with explicit binding and warning |
| Unresolved duplicate Customer_State header | PASS | Blocks before creating consumable context |
| Malformed field declared as JSON array | PASS | Rejects rather than silently coercing |
| Valid empty history | PASS | Empty recent history remains empty, not fabricated |
| Legacy `Response_Status=sent` without receipt | PASS | Delivery remains unknown and Last_Response_At is null |
| Wrong object type / bad identity / current inbound duplicate IDs | PASS | Type or identity errors fail closed; history rows matching current Turn_ID or Inbound_Message_ID are excluded |

## Important limitations

- This is **synthetic contract-chain evidence**, not production-adapter or main-workflow integration proof.
- No physical Google Sheet was read. The actual 49-column `CRM_Final` mapping remains a DATA-008/DATA-006 task.
- No physical `Customer_State` values or header positions were selected. Duplicate-header cases stay blocked.
- Identity bindings and delivery receipts were synthetic; no operational identity-map source or real delivery acknowledgement was tested.
- No Product/Service subworkflow, caller, gateway, HTTP, CRM, Google Sheets, Qdrant, Product Indexer, or message sender was invoked.
- Real provider token usage/latency was not measured; numeric performance targets remain open.

## Failed draft execution handling

Execution 3268 failed during the first draft due to a duplicate `CONTRACT` declaration. The error was confined to this inactive test harness and corrected before the accepted run. A subsequent tool connection failure was not retried until execution history was read back; no additional execution was present at that point. **Only Execution 3269 is counted as PASS.**

## Next gate

Do not integrate into `bale_crm 2`. Next inspect the T-400 retrieval-normalizer candidate and the T-398 caller/status results together, then create a single no-I/O regression report or mock-parent candidate that *uses the T-400 result contract* only if the exact Execute Sub-workflow boundary can be tested without the real gateway. If boundary safety cannot be proven, retain it as NOT TESTED rather than forcing execution. Physical source mapping, approved identity binding, and source freshness remain independent blockers.
