# DATA-008 — Duplicate Customer_State header consumer crosswalk (read-only) — 2026-10-23

**Status:** READ_ONLY_GRAPH_CROSSWALK; physical source semantics are still BLOCKED.  
**Workflow inspected:** bale_crm 2, ID 5JoiNHqrA5YFLnYS, saved draft version 2876a51e-a8f6-4a2e-ac2a-15fab14e4f51, 72 nodes, active=false, activeVersionId=null.  
**Source evidence:** current workflow node configuration/code read through n8n read-only detail. Physical column positions are GEMINI-REPORT from the owner; sheet rows were not read in this step.

## 1. Exact reported duplicate groups and observed main-graph consumer

| Repeated header | Reported column positions | Literal consumer found in saved main graph | Current code use | Mapping decision |
|---|---|---|---|---|
| Updated_At | E (5), BF (58) | No literal reference found across 72 node parameter/config payloads | Not directly referenced by Build Customer Context | **BLOCKED** — absence of literal reference does not prove the field is unused outside this workflow |
| Conversation_Summary | Q (17), AG (33) | Build Customer Context | Reads input as a direct scalar fallback, then emits summaries.conversation_summary | **BLOCKED** — consumer is known; physical source column/value is not |
| Memory_Summary | R (18), AH (34) | Build Customer Context | Reads input as a direct scalar fallback, then emits summaries.memory_summary | **BLOCKED** — consumer is known; physical source column/value is not |
| Customer_Insights | S (19), AI (35) | Build Customer Context | Copies input to summaries.customer_insights | **BLOCKED** — consumer is known; physical source column/value and intended logical type are not confirmed |
| Last_Message_At | Y (25), AV (48) | Build Customer Context | Copies to metadata.last_message_at, defaulting absent/nullish to null | **BLOCKED** — source column remains ambiguous |
| Last_Response_At | Z (26), AW (49) | Build Customer Context | Copies to metadata.last_response_at, defaulting absent/nullish to null | **BLOCKED** — field is a timestamp projection, not delivery acknowledgement |
| Processing_Status | AA (27), AY (51) | Build Customer Context | Copies to metadata.processing_status | **BLOCKED** — source column/enum semantics remain ambiguous |
| Response_Status | AB (28), AZ (52) | Build Customer Context | Copies to metadata.response_status | **BLOCKED** — literal status is not transformed into reliable Delivery_Status/receipt evidence |
| Memory_Version | AC (29), AD (30), AX (50) | Build Customer Context | Copies input.Memory_Version to metadata.memory_version | **BLOCKED** — three physical candidates; no source column can be chosen from name alone |

The positions and duplicate counts above come from the provided Gemini report. The consumer scan confirms where a matching field name occurs in the current saved workflow; it does **not** establish which physical duplicate value the Google Sheets node returns when headers collide. No cell values have been read or repeated here.

## 2. Additional current-code blockers found in the same read-only inspection

- **Tenant scope:** Load Customer State filters only on User_ID and has returnFirstMatch=true; no Business_ID filter is configured in that node.
- **Default recent window:** Build Customer Context computes maxRecentTurns as Number(Recent_Turns.max_turns || 20), so absent/zero config can silently default to 20 rather than the agreed five completed exchanges.
- **History projection loss:** recent items are reduced to turn_id, customer_message, assistant_response and created_at. Inbound_Message_ID, Delivery_Status and source references are not retained in this projection.
- **No current-inbound de-duplication at this node:** the code slices the supplied Recent_Turns array and does not exclude matching current Turn_ID or Inbound_Message_ID before projecting.
- **Identity-status mismatch:** output User_ID may be chosen from Current_User_ID or User_ID, but customer_exists checks input.User_ID specifically. Customer_ID is not preserved by the current output.
- **Value-state collapse:** safeJsonParse replaces null/undefined/empty string and malformed JSON with the supplied fallback; ensureObject/ensureArray collapse type mismatch to {} / []. This can hide differences that DATA-010 requires preserving for relevant behavior.
- **Delivery semantics:** Response_Status is copied as legacy metadata; the current builder does not establish confirmed delivery from a receipt in this code path.

These are findings from saved code/config, not claims about an actual execution. No node, workflow, sheet, endpoint or live record was executed or changed.

## 3. Decisions

1. **No physical column selection now.** Do not rename/delete columns, map by repeated header alone, or infer that first/last occurrence is correct.
2. **Keep the original Sheet unchanged.** If exact physical values are needed later, first approve a safe read-only method that preserves column position without exposing row content, or plan a new normalized data contract and migration separately.
3. **Build the next isolated harness against explicit synthetic canonical objects and stub retrieval results.** Test missing/ambiguous scope, duplicate field aliases, five-turn selection, source errors, legacy delivery, and projection type preservation without calling the current Sheet node, Product/Service children or live gateways.
4. **Integration remains gated.** Only after the physical crosswalk and candidate projection pass should any separate integration candidate be considered. Main bale_crm 2 remains inactive/unpublished.

## 4. Evidence labels

- **GRAPH-READ:** saved workflow version and node configuration/source code.
- **GEMINI-REPORT:** duplicate header names and column positions.
- **NOT TESTED:** actual Google Sheets duplicate-header serialization, row values, runtime adapter behavior, and cross-tenant enforcement by live retrieval gateways.
