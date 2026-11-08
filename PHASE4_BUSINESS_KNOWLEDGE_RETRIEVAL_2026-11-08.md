# Phase 4 — Business Knowledge Retrieval Subworkflow (2026-11-08)

## Executive result

**PASS — a reusable, internal, read-only Business Knowledge retrieval subworkflow has been created and tenant-isolation tested with synthetic records.**

The module accepts a mandatory `business_id`, `query_text`, and optional result limit (default 5, maximum 10). It:
1. validates the request and refuses a missing Business_ID;
2. creates a Gemini `gemini-embedding-001` query vector using `RETRIEVAL_QUERY` at 3072 dimensions;
3. performs Qdrant search in the fixed collection `phase4_business_knowledge` with a mandatory exact `metadata.Business_ID` filter;
4. verifies each returned point's Business_ID again in a post-search guard;
5. returns a bounded metadata/content result shape. The subworkflow has no Qdrant write operation.

The document indexer now uses `RETRIEVAL_DOCUMENT` at the same model/dimension. This query/document task pairing is required for retrieval-oriented embeddings; Google documents these task types for the two sides of retrieval.

## Created workflows

### Internal read-only retrieval module
- Name: `Phase 4 — Business Knowledge Retrieval (Read Only)`
- ID: `83sE08vRyxU28A8n`
- URL: https://desktop-60tp8ff.tail10f800.ts.net/workflow/83sE08vRyxU28A8n
- Version: `a5ca276b-4208-44f3-807e-9468f5b6adfa`
- Nodes: 5
- Active: **false**
- Trigger: internal `Execute Workflow Trigger` (not a public Webhook).
- Gemini credential: existing, verified Account 1 `N6TCXEMwftLEQiU2`.
- Qdrant search is read-only.

### Manual synthetic test harness
- Name: `Phase 4 — Business Knowledge Retrieval Test Harness`
- ID: `N127GsCNriyXDYkJ`
- URL: https://desktop-60tp8ff.tail10f800.ts.net/workflow/N127GsCNriyXDYkJ
- Version: `fc378558-5bbc-4934-8ecc-ea2c1353e7a9`
- Nodes: 3
- Active: **false**
- Restored after testing to a harmless query using an unmapped synthetic Business_ID, so the expected result is empty after fixture cleanup.

Both workflows are in project `Eren work` (`tMufGxwGrR88hvA4`). The retrieval subworkflow is not yet wired into the existing 468-node lifecycle parent `4WbjLyw6AWo229Ym`; that integration is intentionally deferred until the query-context contract and source/data permissions are approved. No live parent workflow was modified.

## Synthetic test data and evidence

Two test-only records were inserted into the primary collection using the Main indexer, each with PUBLIC fields only and real 3072-dimensional Gemini `RETRIEVAL_DOCUMENT` embeddings:

- Tenant A: `BIZ_PHASE4_RETRIEVAL_SYNTH_A` — Synthetic A Workshop; oil-change and battery service for compact cars. Insert execution 4563; point ID `27c98898-0f60-538a-b9a5-14002518e6d2`.
- Tenant B: `BIZ_PHASE4_RETRIEVAL_SYNTH_B` — Synthetic B Motorcycle Center; motorcycle tire replacement and engine repair. Insert execution 4564; point ID `2ac98d51-0e60-51f7-bca5-18b92418e53f`.

| Parent execution | Child execution | Result |
|---|---|---|
| 4565 | 4566 | Tenant A query returned exactly one record, for A only; score about 0.702. No B content appeared. |
| 4567 | 4568 | Tenant B query returned exactly one record, for B only; score about 0.757. No A content appeared. |
| 4569 | 4570 | Unmapped synthetic Business_ID returned `status=empty`, result_count=0. No cross-tenant fallback. |
| 4571 | 4572 | Request without Business_ID failed at `Validate Business Knowledge Search Request` before Gemini or Qdrant search. |

## Cleanup and final safety verification

- Main Webhook exact Delete for Tenant A: execution **4573**, Qdrant operation completed.
- Main Webhook exact Delete for Tenant B: execution **4574**, Qdrant operation completed.
- Final read-only collection verifier: execution **4575**, PASS.
- Primary collection `phase4_business_knowledge`: green/healthy, 3072/Cosine, both keyword indexes present, **points_count=0**.
- Both synthetic tenant points are removed. No test records remain in Qdrant.
- No real Business_Profile data, customer/purchase/contact/permission rows or outbound messages were used.
- No SMS was sent. No Phase 1, Product Indexer, Products collection or Services collection was modified.

## Existing Main indexer state

- Main indexer: `pZ2ToSqNSi4F1yNW`
- Current draft version: `86fce92a-8601-4d41-a770-99d6b72568cd`
- Nodes: 11
- Active: **false / unpublished**.
- Document embeddings are tagged with model `gemini-embedding-001`, task `RETRIEVAL_DOCUMENT`, dimension 3072, and profile `gemini-embedding-001:RETRIEVAL_DOCUMENT:3072:v1`.
- Content hash includes the embedding profile so a future model/task/dimension change invalidates old vectors.
- Sequential unchanged-content dedupe remains integrated; identical replays skip Gemini. Concurrent simultaneous requests are not transactionally serialized at Qdrant level.

## Remaining independent gates

- `Business_Profile` and `Pilot_Business_Config` still have zero real data rows.
- All 148 `Schema_Crosswalk` rows remain `Read_Allowed=false` and `Write_Allowed=false`; MAPPED does not imply permission.
- `Brand_Tone` and `Approved_Facts_JSON` are INTERNAL and have no owner approval for external Gemini processing. Do not send real values until permission is approved or the projection is narrowed.
- The owner has deferred the separate Webhook Header Auth key until final productization. Do not request it now. Main remains inactive; the unauthenticated webhook is a temporary dev limitation, not a security pass.
- The retrieval subworkflow returns content when called, but the lifecycle parent has not been connected to it yet. Integration requires an explicit query-context rule and a decision about which event context may be sent to Gemini.

## Next engineering action

Define the precise, privacy-approved query construction contract from a Phase 4 event (without blindly forwarding customer PII), then build an isolated lifecycle integration candidate that calls this read-only retrieval subworkflow with the event's trusted Business_ID. Keep the 468-node parent unchanged until the candidate passes. Real initial load remains blocked until source permissions and owner-approved profile data exist.

Evidence is indexed by exact n8n execution IDs; no new global T-number was assigned.


## Embedding-profile compatibility hardening — 2026-11-08

After the first retrieval-isolation pass, the search contract was tightened to prevent mixing vectors built under a different model/task/dimension profile.

Current retrieval workflow:
- ID 83sE08vRyxU28A8n
- Current draft version: 89ba48b8-d9a6-4219-ab60-7431801b6639
- 5 nodes, inactive/unpublished.
- The Qdrant search must now satisfy both:
  - metadata.Business_ID == requested Business_ID
  - metadata.Embedding_Profile == gemini-embedding-001:RETRIEVAL_DOCUMENT:3072:v1
- The post-result guard independently verifies:
  - exact requested Business_ID;
  - Embedding_Model = gemini-embedding-001;
  - Embedding_Task_Type = RETRIEVAL_DOCUMENT;
  - Embedding_Dimensions = 3072;
  - exact Embedding_Profile.
- Output includes model/task/dimensions/profile metadata, and the query response explicitly declares its compatible document profile.

Regression after the additional profile filter:
- Execution 4576: synthetic Tenant A inserted with actual 3072-dimensional RETRIEVAL_DOCUMENT embedding and expected profile payload.
- Execution 4577: synthetic Tenant B inserted with the same compatible profile.
- Execution 4578 / child 4579: A-only search returned exactly A and the expected profile.
- Execution 4580 / child 4581: B-only search returned exactly B and the expected profile.
- Execution 4582 and 4583: exact A/B point deletions completed.
- Execution 4584: final read-only verifier PASS; primary collection healthy, 3072/Cosine, both keyword indexes present, points_count=0.

Final manual harness state:
- N127GsCNriyXDYkJ, 3 nodes, inactive, version deeba405-e9f3-4ba3-8e82-710eabaef225.
- Its test input was restored to an unmapped synthetic Business_ID and should return an empty result after cleanup.

No production data was indexed, no customer/purchase rows were read, no outbound messages were sent, and the lifecycle parent remains unchanged. This module is still not integrated with the 468-node parent. The source/data-permission and query-context privacy gates remain open.
