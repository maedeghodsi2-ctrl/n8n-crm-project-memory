# NEXT ACTION — T-280: full Service source/index reconciliation for one snapshot

## Latest verified state

T-279 PASS, Candidate D Execution 2595, 9/9 assertions. On the same fixed four-part synthetic T-267 request, provider-reported Writer `promptTokens` went from 4,382 (baseline Execution 2591) to 3,830 (Candidate D Execution 2595): 552 fewer tokens / 12.60%. Writer-context JSON size reduced from 10,194 to 7,702 characters (-24.45%). The answer kept the four values exactly once with correct field/domain evidence, correct configured units, complete status and Guard passed. Candidate A/B/C were diagnostic near-misses (<10%) and remain documented.

Cleanup PASS and live read-back exactly matches `backups/bale_crm_2_t279_execution2595_postcleanup_2026-10-15.json`: workflow `bale_crm 2` / `5JoiNHqrA5YFLnYS`, version `600eb1c8-c4db-4d9b-903e-a69a08ca1226`, inactive/unpublished, 72 nodes / 91 edges, zero triggers, TEMP nodes disabled, original test route restored, Knowledge Builder route restored, Response Guard disconnected. Intended Writer-context projection and T-275 Guard normalization remain; no temporary wiring remains.

## Objective — Retrieval Baseline area A

Reconcile Service source rows and Qdrant indexed points as one bounded snapshot. Existing records report 50 source rows / 50 points and IDs 2001–2050, but count equality alone is not sufficient to prove exact coverage.

## First action

Read the existing Service source/index snapshot artifacts and the current Service Lookup / Indexer workflow configurations. Identify the supported read-only source path, Qdrant collection/payload ID field and schema, and most recent paired snapshot boundary. Do not re-run Product IDs 1001–1020; they already passed. Do not change source rows, embeddings, indexed records, or workflow architecture.

## Definition of Done

- Record source row count, unique `Service_ID` set, Qdrant point count and unique indexed ID set for the same stated snapshot boundary.
- List missing IDs, extra IDs, duplicate IDs, and per-key-field mismatches; assert equality only when both sets and selected fields match.
- Validate the configured key fields from source/schema evidence instead of assuming field names.
- Capture timestamps/read paths and the actual returned data or immutable summaries; no mutation or upsert.
- Keep `bale_crm 2` inactive/unpublished and do not invoke any sending path.
- If either read-only dataset cannot be retrieved or a common snapshot boundary cannot be established, record the precise evidence gap and mark R-280 BLOCKED rather than inferring equality from counts.
