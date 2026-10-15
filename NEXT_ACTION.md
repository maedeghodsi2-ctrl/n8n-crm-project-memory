# NEXT ACTION — keep R-279 PARTIAL until a safe controlled comparison is possible

## Latest verified state (2026-10-15)

Main workflow `bale_crm 2` / `5JoiNHqrA5YFLnYS`: version `559539c0-c563-432d-8aca-3a7d1e2afb6d`, updated `2026-10-15T13:00:10.602Z`; inactive and unpublished, zero triggers, 72 nodes / 91 connections, both TEMP nodes disabled, original TEMP route restored, Response Guard disconnected. Full live node definitions and connections match the T-279 post-cleanup snapshot exactly. Candidate D's `Build Response Writer Context` remains the live code.

Audit: `backups/bale_crm_2_t279_t280_revalidation_2026-10-15.json`.

## Task dispositions

- **R-279 / T-279 — PARTIAL:** Candidate D / Execution 2595 has valid raw evidence: provider `promptTokens` 4,382→3,830 (−552; −12.60%), 9/9 candidate assertions, answer complete and Guard passed. But upstream LLM-generated fields within the Writer context vary across baseline and candidate runs; current pin preparation did not prove a supported way to freeze those outputs. Do not call the threshold controlled/closed until a safe frozen-output comparison isolates one code variable and checks tokenUsage plus all answer-quality assertions.
- **R-280 / T-280 — PASS (historical snapshot-bounded):** Execution 2102's source rows and Qdrant payloads were independently reconciled: 50 unique Service_IDs 2001–2050 per side, no missing/extra/duplicate IDs or point/payload ID mismatches, and 550 comparisons across 11 fields with zero mismatches. Read window was 2026-10-10; this is not current freshness. Do not rerun indexing or mutate rows/points.
- **R-276 / T-276 — PARTIAL:** Parent Execute Workflow calls aren't mocked by current pin preparation; may hit HTTP gateways.
- **R-278 / T-278 — BLOCKED:** No existing authorized non-Product/Service adapter.
- **R-281 / T-281 — PARTIAL:** No supported direct read-only Qdrant query route.
- **R-282 / T-282 — PARTIAL:** 52/52 pinned builder/parser assertions pass; live matching/no-match is unproven. Don't repeat the matrix unchanged.

## Next action

**No new runtime execution is authorized by the current safe routes.** If a supported harness becomes available that demonstrably freezes the relevant upstream pre-writer outputs for both baseline and candidate, re-read the live workflow and run a single-variable T-279 comparison with provider-reported prompt tokens, the fixed four-part answer, evidence IDs/fields, complete status, Guard passed and post-cleanup graph parity. Until then, retain PARTIAL and do not manufacture a PASS. R-280 is already complete for its historic snapshot; freshness requires a separately supported read-only paired route, not running Indexer mode.

Do not unpin HTTP nodes, invoke parent lookup callers, run Product Indexer search/index branches, write Sheets/CRM/Qdrant, activate/publish, or send messages. Genuine CRM history remains `DEFERRED`; `technical_specs` and production/external actions remain `OUT_OF_SCOPE`. Do not rerun accepted tests just to create activity.
