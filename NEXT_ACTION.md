# NEXT ACTION — resume only when a safe residual test route exists

## Latest verified state (2026-10-15)

Main workflow `bale_crm 2` / `5JoiNHqrA5YFLnYS`: version `c01d0f3b-583b-4afd-86ba-aa779cdac66d`, updated `2026-10-15T18:06:03.026Z`; inactive and unpublished, `activeVersionId=null`, zero triggers, 72 nodes / 91 connections, both TEMP nodes disabled, original TEMP route restored and Response Guard disconnected. Every node definition and canonicalized connection edge matches the controlled pretest graph exactly. Candidate D remains the live `Build Response Writer Context` code.

Audit: `backups/bale_crm_2_t279_t280_revalidation_2026-10-15.json`.

## Task dispositions

- **R-279 / T-279 — PASS (scoped controlled comparison):** Baseline Execution 2614 `promptTokens=4,419`; Candidate D Execution 2615 `promptTokens=3,830`; 589 fewer tokens / 13.3288% reduction. The runs used the same pinned `Build Response Planning Context` and `Response Strategy Agent` outputs, model and temperature; only `Build Response Writer Context.parameters.jsCode` changed. The four requested facts, source IDs/fields and units, `answer_status=complete`, empty unresolved requests and Guard `passed` were preserved. Quality ledgers pass 10/10 on both sides. Raw artifacts and cleanup parity are in the controlled T-279 backup files.
- **R-280 / T-280 — PASS (historical snapshot-bounded):** Execution 2102 independently reconciled 50 unique `Service_ID`s 2001–2050 per side, no missing/extra/duplicate IDs or point/payload ID mismatch, 550 field comparisons and zero mismatches. Read window was 2026-10-10; current freshness is not claimed. Do not rerun indexing or mutate source/index records.
- **R-276 / T-276 — PARTIAL:** Parent Execute Workflow calls are not safely mocked by current pin preparation and may reach HTTP gateways. Wait for a supported mock/pin isolation method.
- **R-278 / T-278 — BLOCKED:** No existing authorized non-Product/Service adapter was found.
- **R-281 / T-281 — PARTIAL:** Broader live semantic ranking needs a supported direct read-only Qdrant query route.
- **R-282 / T-282 — PARTIAL:** Pinned builder/parser assertions pass 52/52, but live Qdrant matching/no-match remains unproven. Do not rerun the same pinned matrix unchanged.

## Next action

**No new runtime execution is safe with the currently exposed routes.** R-279 and R-280 are complete within their stated scopes. Continue with R-276 only after a supported mock/pin harness demonstrably prevents child HTTP calls, or with R-281/R-282 after a direct read-only Qdrant route is established. Until then, preserve the current statuses and do not manufacture completion evidence.

Do not invoke parent lookup callers with live gateways, run Product/Service Indexer in search/write mode, write Sheets/CRM/Qdrant, activate or publish, or send messages. Genuine CRM history stays `DEFERRED`; `technical_specs` and production/external actions remain `OUT_OF_SCOPE`. Do not replay accepted tests just to create activity.
