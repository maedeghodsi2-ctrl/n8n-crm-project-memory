# Phase 4 — Content-Hash Dedupe Candidate and Main Integration (2026-11-08)

## Executive result

**PASS — sequential duplicate upsert suppression is implemented in the inactive Main draft and verified with synthetic data.**

The indexer now checks the exact Qdrant point for the normalized `Business_ID` before invoking Gemini:
- If the stored `metadata.Content_Hash` equals the newly normalized `Content_Hash`, it returns `skipped_unchanged` and does not call Gemini.
- If the point is absent or its content hash differs, it calls the current working Gemini Account 1 credential, validates the real 3072-dimensional finite vector, and Qdrant PUTs the same deterministic point ID.
- The existing Delete branch remains separate and unchanged.

This avoids repeat embedding calls for sequential duplicate events and reduces unnecessary provider usage. It is **not** a distributed atomic lock: concurrent independent requests can both read an old/missing hash before either writes. Do not claim the GET→IF→Gemini→PUT sequence guarantees exactly one embedding under concurrent webhook executions. A durable lease/outbox would be a later scale/reliability improvement if required.

## Live workflow changes

Main workflow:
- Name: `Phase 4 — Business Knowledge Indexer (Initial Load + Live Webhook)`
- ID: `pZ2ToSqNSi4F1yNW`
- URL: https://desktop-60tp8ff.tail10f800.ts.net/workflow/pZ2ToSqNSi4F1yNW
- Updated draft version: `f77c808b-604c-4b41-afa4-f4873508e172`
- Node count: 11
- **active=false / unpublished**.

New/modified path:
1. `Route Delete vs Upsert` — delete branch continues to exact-point Qdrant DELETE.
2. Upsert branch → `Read Existing Business Point Before Embedding` — exact ID lookup with payload and no vector.
3. `Content Hash Unchanged?` — compares existing `metadata.Content_Hash` with the hash from the same paired normalized record.
4. True → `Skip Duplicate Without Gemini` (returns `embedding_invoked:false`).
5. False → existing Gemini embedding node → existing Qdrant PUT stable point ID.

Gemini node JSON body now reads the paired item from `Normalize Approved Business Profile`, so the inserted lookup node does not replace the original business text. Qdrant PUT continues to use the same paired normalizer data and the actual embedding output.

No workflow was published or activated. No sheet, credential, Product/Service workflow, or live CRM data was changed.

## Candidate workflow and test collection

Isolated candidate workflow:
- ID: `7uCXU7Z3doPbrtOY`
- URL: https://desktop-60tp8ff.tail10f800.ts.net/workflow/7uCXU7Z3doPbrtOY
- Draft version at final check: `5c782480-9f71-48e7-a881-979d2140b416`
- 23 nodes, inactive.
- Uses the existing Gemini Account 1 credential `N6TCXEMwftLEQiU2`.
- Temporary collection: `phase4_business_knowledge_dedupe_candidate_20261108`.

Candidate acceptance:
| Execution | Result | Evidence |
|---|---|---|
| 4544 | PASS | Delayed read-back: temporary collection green, 3072/Cosine, both Business_ID and Document_ID keyword indexes present, zero points. |
| 4547 | PASS | First V1 event: real Gemini embedding, Qdrant upsert and read-back; stable point ID `96848b0e-1937-52e4-8115-2d16a1319fcc`; 3072 finite dimensions. |
| 4549 | PASS | Exact V1 replay: `skipped_unchanged`, `embedding_invoked:false`; Gemini node did not execute. |
| 4550 | PASS | V2 content change: Gemini called, same stable point ID retained, new Content_Hash `283ca7d4-d204-58b2-9efd-9c1caa01203a`, one matching point read back with 3072 finite dimensions. |
| 4551 | PASS | Exact V2 replay: `skipped_unchanged`, `embedding_invoked:false`; Gemini node did not execute. |
| 4552 | PASS | Exact temporary collection deleted; Qdrant collection list confirmed it absent. |

Setup notes: execution 4540 exposed asynchronous payload-index propagation (the immediate check ran before the second index became visible); the delayed read-only check 4544 passed. Execution 4545 exposed a malformed candidate JSON expression before Gemini was called; it was corrected by matching the known-working Main request structure. No production data was involved.

## Main workflow regression after integration

| Execution | Result | Evidence |
|---|---|---|
| 4554 | PASS | Main Webhook trigger path, synthetic V1 → exact Qdrant lookup found no point → real Gemini 3072-dim embedding → Qdrant PUT completed. |
| 4555 | PASS | Main exact V1 replay → exact Content_Hash match → `skipped_unchanged`; Gemini and Qdrant PUT nodes did not execute. |
| 4556 | PASS | Main V2 change → stored old hash differed → real Gemini embedding → Qdrant PUT completed using the same point ID. |
| 4557 | PASS | Main Delete branch → exact point ID DELETE completed. |
| 4558 | PASS | Final original read-only verifier: `phase4_business_knowledge` healthy, 3072/Cosine, both indexes present, `points_count=0`. |

The main-path synthetic Business_ID was `BIZ_PHASE4_HASH_MAIN_SYNTH_20261108_B`; it used only the two PUBLIC fields `Public_Business_Name` and `Business_Category`. Its exact point was deleted before completion.

## Current release and safety state

- Main Phase 4 indexer remains inactive/unpublished.
- Main Qdrant collection `phase4_business_knowledge` is healthy and empty; execution 4558 is the final read-only proof.
- Candidate Qdrant collection was deleted and verified absent.
- No real Business_Profile rows were indexed; latest source audit still found 0 rows in Business_Profile and 0 in Pilot_Business_Config.
- No customer/purchase/contact/permission data entered this candidate.
- No SMS or outbound message was sent.
- No Phase 1, Product Indexer, Products collection or Services collection was modified.
- Owner explicitly deferred the separate Header Auth credential and Script Property until final productization. Do not request that key or spend current development time on it. The Main Webhook still has authentication `none`; this is a temporary development limitation, not a security pass. Do not activate it for live customer/business data or public production use.
- Data permission remains independent: all 148 Schema_Crosswalk rows have Read_Allowed=false and Write_Allowed=false; PUBLIC name/category were used only in synthetic regression. Do not send real INTERNAL fields Brand_Tone or Approved_Facts_JSON to Gemini until owner authorization or a PUBLIC-only projection is chosen.

## Next bounded work

1. Inspect the existing Phase 4 consumers and define how they should retrieve business knowledge from `phase4_business_knowledge` with a mandatory Business_ID filter; keep the lookup path read-only and tenant-scoped.
2. Resolve the source/data permission decision and obtain genuine owner-approved Business_Profile rows before initial load.
3. Keep authentication, signed source-to-webhook identity binding and corresponding acceptance tests on the final productization checklist, per the owner's decision.
4. Only after approved real source rows and permission decisions exist, run initial load and exact read-back; then remove the initial-load Manual Trigger + Google Sheets read path and retain the reviewed live update path.

No new global T-number is assigned here; evidence is indexed by the exact n8n execution IDs above.
