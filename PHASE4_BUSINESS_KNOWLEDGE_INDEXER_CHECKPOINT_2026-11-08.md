# Phase 4 Business Knowledge Indexer — Checkpoint 2026-11-08

## Executive status

**Architecture implemented in an inactive n8n draft; real indexing remains blocked.**

The Phase 4 indexer follows the owner's Product Indexer pattern without changing Product Indexer:
1. One-time initial load: Manual Trigger → native Google Sheets read of `Business_Profile` → strict normalization/allowlist → Embedding → Qdrant PUT upsert.
2. Ongoing updates: POST Webhook → the same normalizer → route `upsert` or `delete`; upsert re-embeds and PUTs the stable point ID, delete removes only the exact point ID for the supplied `Business_ID`.
3. After the first successful real initial load, the intended next release step is to remove the Manual Trigger + Google Sheets read nodes and keep only the Webhook update path, as the owner described.

The workflow is **inactive/unpublished**. The Webhook endpoint is configured but not activated or connected to a verified Google Sheets on-edit Apps Script. Its current authentication is `none`; before activation it must be protected with an authenticated header/HMAC contract and the corresponding source-side secret. The path string is not an authentication control.

## Live n8n artifacts

### Main indexer

- Name: `Phase 4 — Business Knowledge Indexer (Initial Load + Live Webhook)`
- Workflow ID: `pZ2ToSqNSi4F1yNW`
- URL: https://desktop-60tp8ff.tail10f800.ts.net/workflow/pZ2ToSqNSi4F1yNW
- Latest versionId: `3ef3291d-e604-45a4-b1f6-7809f71a53f4`
- updatedAt: `2026-11-08T10:36:28.657Z`
- active: `false`
- Initial load source: Google Spreadsheet `1yP0RIszbpC1poyGEsdLu-POoGC3Hw4wesEA_W0Ej4PY`, tab `Business_Profile`.
- Live Webhook path: `/webhook/phase4-business-profile-sync-9c3bdb77-472d-4c9f-94d0-3a8aeab1e0d1`
- HTTP method: POST.
- Webhook auth: none (not safe to publish until replaced with authenticated header/HMAC).
- Gemini HTTP node currently uses existing credential `Google Gemini(PaLM) Api account 2`; its Google project API is disabled (see blockers below).
- Qdrant target: `phase4_business_knowledge`, never `products` or `services`.

### Strict content projection

The normalizer permits only these four fields from `Business_Profile`:
- `Public_Business_Name`
- `Business_Category`
- `Brand_Tone`
- `Approved_Facts_JSON`

It rejects non-`Business_Profile` webhook events, requires `Business_ID`, rejects unsupported operations and refuses an upsert if all permitted content fields are empty. Customer, purchase, service-history, event, contact-endpoint and contact-permission data are excluded.

Point identity is deterministic per business; content changes alter the content hash/source version but retain the same point ID so Qdrant PUT replaces the point rather than creating a duplicate. Delete events route to an exact-point-ID Qdrant DELETE. The ID function is a deterministic UUID-style hash; it is not claimed to be a standards-compliant UUIDv5 implementation.

## Source readiness and metadata

Evidence: executions 4473 and 4475, read-only.
- `Business_Profile`: 29 headers, **0 data rows**.
- `Pilot_Business_Config`: 20 headers, **0 data rows**.
- The spreadsheet has 29 tabs overall. This does not make all tabs indexable.
- Data Dictionary: 276 rows. Schema Crosswalk: 148 rows.
- Crosswalk permissions: 110 rows OPEN and 38 MAPPED, but **all 148 currently have Read_Allowed=false and Write_Allowed=false**. No source mapping is thereby authorized for indexing.
- The metadata workbook import itself succeeded previously (148 Crosswalk + 276 Dictionary rows). The Import Form's verifier was patched to ignore the technical `row_number` property; the destructive form was not rerun.

No real business knowledge content currently exists in the dedicated `Business_Profile` source tab. No actual point can be indexed until the owner provides genuine approved profile content in the canonical sheet. Do not invent business facts or use Customer/Purchase records as a substitute.

## Qdrant collection

- Collection: `phase4_business_knowledge`
- Setup workflow: `RWyKCcUJUofeIzDM` (inactive)
- Read-only verification workflow: `vlrh33QdJFwAWatZ` (inactive)
- Executions 4488, 4489 and 4499 confirm:
  - status green / healthy;
  - vector size 3072;
  - distance Cosine;
  - on-disk payload enabled;
  - keyword payload indexes `metadata.Business_ID` and `metadata.Document_ID`;
  - **points_count=0** and indexed_vectors_count=0.
- The final empty-state check is execution 4499, PASS.

The collection is separate from `products`, `services`, `phase4_indexer_test` and `phase4_indexer_test_autocreate`.

## Execution evidence

All times below are the n8n event times returned by the execution API.

| Execution | Result | What it proves / does not prove |
|---|---|---|
| 4470 | PASS | Google Sheets synthetic V1 read → Qdrant synthetic-vector PUT → same Sheet row V1→V2 → same point ID overwritten; read-back saw one V2 point, 3072 dimensions, no stale V1. **Synthetic vectors only; not real embedding-provider proof.** |
| 4476 | PASS | Two synthetic business tenants inserted; exact Business_ID filter returned only Tenant A; both test points were deleted by exact IDs and read-back returned zero. |
| 4485 | PASS | Initial-load path read the real Business_Profile tab; it returned zero data rows, so no embedding or Qdrant write occurred. |
| 4486 | PASS negative test | Webhook event naming `Customers` was rejected by the strict source-tab gate. |
| 4487 | BLOCKED | Synthetic Business_Profile upsert normalized correctly with four allowlisted fields and stable point ID; Gemini returned 403 because the API was disabled; Qdrant PUT did not run. |
| 4494 | PASS scoped | Delete event normalized and routed to exact-ID Qdrant DELETE; request completed for a non-existent synthetic test business ID. It proves route/API success, not deletion of a pre-existing business point. |
| 4496 | BLOCKED | Synthetic V2 upsert kept the same point ID and changed the content hash; Gemini again returned 403 before Qdrant PUT. |
| 4500 | PASS cleanup | Deleted exact synthetic `PH4-INDEX-TEST-001` point from `phase4_indexer_test_autocreate`; scroll read-back confirmed zero points for that Document_ID. |
| 4501 | PASS cleanup | Restored the synthetic fixture row in `Phase4_Indexer_Test_Fixtures` to V1 using exact Document_ID matching; read-back confirmed exactly one V1 row. |

Related Qdrant V1/V2 test workflow: `eYnuEprLAZLXJ9NN` (inactive). Tenant isolation workflow: `vgpNkmmSKozoZb80` (inactive). Fixture setup: `kVQ7zdXcJq3Vq15P` (inactive). Fixture restore: `WGspgcjtG0RVxeXA` (inactive). Exact V2 test-point cleanup: `DfUpfzkGQSW7RCgf` (inactive).

## Embedding provider blockers

No real provider is currently verified usable from the n8n runtime:
- Gemini credential 1: previously returned `User location is not supported for the API use`.
- Gemini credential 2: execution 4478 returned `SERVICE_DISABLED`; Google project `118658555246` has not enabled `generativelanguage.googleapis.com`.
- OpenAI `text-embedding-3-large`: execution 4465 returned `credit_balance_exhausted`.
- Groq embeddings probe: execution 4467 returned HTTP 403 network access denied.
- Local Ollama: execution 4468 could not reach `host.docker.internal:11434`.
- n8n Gateway credits: unavailable.

Gemini API activation URL for the existing second credential's project:
https://console.developers.google.com/apis/api/generativelanguage.googleapis.com/overview?project=118658555246

Enabling the Gemini API is only a prerequisite to re-test; it does not establish that the first Gemini credential's location restriction is resolved. Do not claim real embeddings, semantic quality or a successful real Business_Profile index until a real provider response with a validated 3072-dimensional vector and Qdrant read-back is obtained.

## Safety and scope

- Main Phase 4 indexer remains inactive/unpublished.
- No real customer rows, purchase rows, contact permissions, service history or endpoints were sent to Qdrant.
- No SMS.ir messages or other outbound messages were sent.
- No Phase 1, Product Indexer, Product sheet, `products` or `services` workflow/collection was modified.
- The temporary V1/V2 point has been removed; the fixture sheet has been restored to V1.
- The `phase4_business_knowledge` collection remains empty.

## Remaining work — single next action

**Owner prerequisite:** enable the Gemini API (`generativelanguage.googleapis.com`) for Google Cloud project `118658555246`, then report that it is enabled. Next agent action: rerun the tiny synthetic embedding probe with credential `Google Gemini(PaLM) Api account 2`; do not run the initial load until the provider probe passes.

After provider success:
1. Obtain genuine owner-approved Business_Profile row(s) in the canonical sheet; current source count is zero.
2. Run the one-time initial load, verify each point by exact Document_ID and Business_ID, and verify vector dimension/source version.
3. Connect the spreadsheet edit trigger to the Webhook using authenticated source-side requests; test row update and delete.
4. Once initial load is accepted, remove the Manual Trigger and Google Sheets read nodes; retain the authenticated Webhook-only runtime path.
5. Run a final read-only audit; keep workflow inactive until explicit release approval.

No new global T-number has been allocated here because the repository's existing T-491/T-492/T-499 sequence is a separate ongoing acceptance track; the Phase 4 executions above are recorded by their exact n8n execution IDs.


## Follow-up — Gemini VPN / embedding connectivity retest (2026-11-08)

### Outcome
- Execution **4507** (temporary workflow jpSFP1hu831qOocv, inactive) used Gemini Account 1, the credential that previously reported a location restriction.
- The live gemini-embedding-001:embedContent call succeeded. Read-back confirmed embedding.values exists, contains **3072** elements, and every value is finite. This matches the dedicated Qdrant collection's vector size.
- The probe used only synthetic diagnostic text. It did not write Google Sheets, Qdrant, CRM, or send messages.
- This confirms that the current n8n network route and Account 1 work. It does **not** prove the VPN caused the previous location error, so no VPN change is indicated while this path remains successful.
- Execution **4508** retested Gemini Account 2 (credential CJxqK8Kdslncck9A); the API returned HTTP 403 and stated that EmbedContent requests are blocked. This is separate from the successful Account 1 request.

### Main indexer credential update
- Main workflow pZ2ToSqNSi4F1yNW remains inactive/unpublished.
- Its node Gemini Embedding — Business Knowledge was changed from Account 2 to the tested Account 1 credential (N6TCXEMwftLEQiU2).
- Read-back confirmed the node now references Account 1. New draft version: 43162bdd-5dd5-438f-ace7-4feb52c78d41.
- The main graph has not yet been rerun end-to-end after the credential switch. The dedicated collection phase4_business_knowledge remains empty.

### Remaining release gates
1. Add genuine owner-approved rows to Business_Profile; it previously contained 0 data rows.
2. Replace Webhook authentication:none with authenticated header/HMAC validation and prove the Google Sheets change-trigger source sends authenticated requests.
3. Run one synthetic end-to-end upsert through the main inactive workflow, verify the exact Qdrant point, then delete that synthetic point and verify cleanup.
4. Run the initial load only after approved Business_Profile rows exist.
5. Keep the workflow inactive until all data, auth, and read-back checks pass.


## Latest authoritative Phase 4 checkpoint — 2026-11-08

Main workflow pZ2ToSqNSi4F1yNW remains inactive/unpublished, 8 nodes, version 43162bdd-5dd5-438f-ace7-4feb52c78d41. Its current Gemini credential is Google Gemini(PaLM) Api account, ID N6TCXEMwftLEQiU2.

Execution 4506 proved that this current credential reaches gemini-embedding-001 and returns a finite 3072-dimensional embedding in about 1.03 seconds.

Credential 2, Google Gemini(PaLM) Api account 2 (CJxqK8Kdslncck9A), was retested in execution 4510 and returns SERVICE_DISABLED for Google Cloud project 118658555246. This is optional repair if the second credential is retained as backup; it is not a VPN problem and does not block the currently configured Main credential.

Phase 4 normalizer + ingress trust contract execution 4511: 16/16 PASS_CANDIDATE. It confirms the four-field allowlist, stable point identity, content hash changes, safe delete routing, source-tab checks and fail-closed data checks. It also reproduces the live security gap: webhook authentication is none and the current normalizer accepts a body-supplied Business_ID. The intended server-bound tenant policy separately rejects missing authentication and Business_ID spoofing, but it is not installed in Main.

Phase 4 exact Main normalizer + real Gemini + Qdrant V1/V2/delete candidate execution 4514: 12/12 PASS_CANDIDATE. Two real finite 3072-dimensional embeddings; stable point ID across V1/V2; new content hash persisted; exact read-back; delete uses same point ID; delete read-back returns zero. All writes used only a temporary synthetic collection.

Execution 4515 verified the leftover failed-attempt collection had zero points; execution 4516 deleted that exact empty collection. Final GET-only Qdrant audit 4517 confirms Qdrant 1.18.2, products=20, services=50 and only the original Phase 4 collections remain.

Real release blockers are now source content and ingress security: Business_Profile has 0 data rows, Pilot_Business_Config has 0 rows, and the live webhook has authentication none. The production phase4_business_knowledge collection remains empty (last accepted empty-state audit 4499).

Keep Phase 4 Main inactive. Next steps: obtain genuine owner-approved Business_Profile content; implement authenticated header/HMAC source-to-webhook binding with server-trusted Business_ID; verify the Google Sheets on-edit sender; then run real initial load and update/delete read-back. Do not use customer or purchase rows as substitute knowledge.

Reports: PHASE4_REAL_GEMINI_QDRANT_CANDIDATE_2026-11-08.md and PHASE4_GEMINI_CREDENTIAL_2_SMOKE_TEST_2026-11-08.md.
Workflow bundle: workflow-backups/2026-11-08/phase4-gemini-qdrant-normalizer-candidates.json (6 workflows / 40 nodes).


## Latest continuation — main webhook end-to-end proof and cleanup (2026-11-08)

### Exact main-workflow test
Main workflow `pZ2ToSqNSi4F1yNW` is still inactive/unpublished, current draft version `43162bdd-5dd5-438f-ace7-4feb52c78d41`. Its embedding node references the tested Gemini Account 1 credential.

A unique synthetic-only Business_Profile event was executed through the actual main Webhook path:

| Execution | Result | Evidence |
|---|---|---|
| 4518 | PASS | Main Webhook → normalizer → If route → Gemini → Qdrant PUT. Gemini returned 3072-dim embedding; Qdrant upsert response was `completed`. Synthetic Business_ID `BIZ_PHASE4_E2E_SYNTH_20261108_A`, Document_ID `BUSINESS_PROFILE:BIZ_PHASE4_E2E_SYNTH_20261108_A`, point ID `a4683c53-7d01-5901-b30b-26abee012ff9`. |
| 4521 | PASS | Temporary read-only scroll against the exact point in `phase4_business_knowledge`: exactly one point; stable ID, Business_ID, Document_ID, Source_Tab, 3072 finite vector, both keyword indexes and all four allowlisted fields verified; no private-field leak. |
| 4522 | PASS | Main Webhook delete route → exact Qdrant point DELETE; operation completed. |
| 4523 | PASS | Exact point read-back returned zero matches and collection points_count returned to 0. |
| 4524 | PASS | Original read-only collection verifier restored and re-run: green, vector size 3072, Cosine, both metadata keyword indexes, points_count=0. |

The temporary scroll node/code was removed from verifier workflow `vlrh33QdJFwAWatZ`; read-back confirms it is restored to its original 3-node, read-only graph. The main production collection is empty. No Customer, Purchase, SMS, Product or Service data/collections were used or modified.

Separate candidate workflow `AuCFqCf9s7C8HQ3e`, execution 4514, already passed 12/12 V1/V2/delete assertions with two real Gemini embeddings in a temporary collection; its test collection was deleted.

### Prepared but not yet connected — source-side webhook sender
- Added `PHASE4_BUSINESS_PROFILE_SHEETS_SYNC.gs`: allowlisted installable Google Sheets edit-trigger sender. It sends Business_ID plus only the four approved fields; blanking all four content fields issues the exact delete event; duplicate Business_ID is rejected. It does not transmit other columns.
- Added `PHASE4_BUSINESS_PROFILE_WEBHOOK_SETUP_2026-11-08.md`: one-time setup instructions and owner task.
- Google Apps Script must use an installable edit trigger for authorized URL Fetch. Script/API edits do not fire edit triggers; physical row deletion cannot provide the old row values reliably, so clear the four approved content fields first to trigger the explicit Qdrant delete.
- The n8n connector can list and assign existing credentials but does not expose credential creation. The only existing `httpHeaderAuth` credential is the SMS.ir sandbox credential and must not be reused. The main Webhook is still `authentication:none`; do not activate it.
- Owner must create a separate n8n Header Auth credential named `Phase4 Business Profile Webhook Auth` with header name `X-Phase4-Webhook-Key` and a locally generated random secret, then store the same secret as Apps Script Script Property `PHASE4_WEBHOOK_KEY`. Do not share the secret in chat or commit it.
- Do not install/enable the Apps Script trigger until the agent binds the new credential to the n8n Webhook and completes the isolated auth check.

### Current gates
1. **PASS:** main-path synthetic embedding + Qdrant upsert, read-back, exact delete and empty-state verification.
2. **OWNER ACTION REQUIRED:** create the separate Header Auth credential and add the prepared Apps Script source/property (instructions in `PHASE4_BUSINESS_PROFILE_WEBHOOK_SETUP_2026-11-08.md`).
3. **OPEN:** bind credential, verify invalid/missing key rejected and valid key accepted, then create installable edit trigger and test one synthetic sheet edit/update/delete.
4. **OPEN:** Business_Profile still has 0 data rows; obtain genuine owner-approved profile content before any initial load.
5. **OPEN:** after initial-load acceptance, remove Manual Trigger + Google Sheets read path and retain the authenticated Webhook-only runtime.
6. Main indexer and all outbound messaging workflows remain inactive; no production SMS has been sent.
