

## Additional source/permission gate — Schema_Crosswalk execution 4530 (2026-11-08)

- Read-only metadata summary 4530 found 276 Data_Dictionary rows and 148 Schema_Crosswalk rows.
- All 148 Crosswalk rows have Read_Allowed=False and Write_Allowed=False: 110 OPEN + 38 MAPPED. MAPPED is not read permission.
- Nine mappings target canonical Business_Profile fields; all nine still have Read_Allowed=False/Write_Allowed=False. High-confidence MAPPED examples include Business_Config_Master.business_name → Public_Business_Name, business_category → Business_Category, business_summary → Business_Description, business_areas → Service_Area and response_tone → Brand_Tone. None is currently authorized for reading.
- Do not use Business_Config_Master or the legacy Business Profile Key/Value tab as an alternate index source before permission flags are approved.
- Data Dictionary privacy also remains: Public_Business_Name and Business_Category are PUBLIC; Brand_Tone and Approved_Facts_JSON are INTERNAL. No explicit Index_Allowed column exists. Owner authorization or a narrower public-only allowlist is required before sending real INTERNAL data to Gemini.
- Detailed row-level audit: [PHASE4_SCHEMA_CROSSWALK_READ_PERMISSION_AUDIT_2026-11-08.md](PHASE4_SCHEMA_CROSSWALK_READ_PERMISSION_AUDIT_2026-11-08.md).
# Latest authoritative Phase 4 status — 2026-11-08 (verified after Main Webhook tests)

## Main workflow and current provider

- Main workflow: `Phase 4 — Business Knowledge Indexer (Initial Load + Live Webhook)`
- ID: `pZ2ToSqNSi4F1yNW`; current draft version: `43162bdd-5dd5-438f-ace7-4feb52c78d41`; 8 nodes.
- Main is still **inactive/unpublished**, `activeVersionId=null`.
- The live Gemini node currently uses `Google Gemini(PaLM) Api account` (`N6TCXEMwftLEQiU2`), which was verified in execution 4506 (real `gemini-embedding-001` vector, 3072 dimensions, about 1.03 seconds).
- Separate credential 2 (`Google Gemini(PaLM) Api account 2`, `CJxqK8Kdslncck9A`) returned `SERVICE_DISABLED` for Google Cloud project `118658555246` in execution 4510. This is not the current Main credential and is not a VPN problem.

## Main-path synthetic Webhook → Gemini → Qdrant proof

These are manual n8n test executions injecting synthetic data into the Main Webhook trigger node. They **do not** prove an external authenticated HTTP request or Apps Script integration.

| Execution | Status | Result |
|---|---|---|
| 4518 | PASS | Main Webhook input → exact Main normalizer → Upsert branch → real Gemini embedding (3072) → Qdrant PUT completed. Synthetic Business_ID `BIZ_PHASE4_E2E_SYNTH_20261108_A`; point ID `a4683c53-7d01-5901-b30b-26abee012ff9`. |
| 4521 | PASS | Exact Qdrant read-back found one point and verified stable point ID, Business_ID, Document_ID, Business_Profile source, vector length, both indexes, four allowlisted fields and no synthetic private-field leakage. |
| 4522 | PASS | Main Webhook delete branch normalized and deleted the exact same stable point ID. |
| 4523 | PASS | Exact point read-back returned zero matches; collection point count returned to zero. |
| 4524 | PASS | Original read-only verifier: collection green, 3072/Cosine, Business_ID and Document_ID keyword indexes, 0 points. |

## Isolated candidate and normalizer tests

- Execution 4511: no-I/O normalizer and ingress trust contract, **16/16 PASS_CANDIDATE**. It also reproduced the current security gap: the Main Webhook uses `authentication=none`, and the live normalizer accepts a body-supplied Business_ID. The separate target guard rejects missing authentication and Business_ID spoofing, but is not installed in Main.
- Execution 4514: isolated temporary-collection candidate using the exact Main normalizer, current working Gemini credential and Main Qdrant payload shape; **12/12 PASS_CANDIDATE** (V1/V2 update, stable point ID, changed content hash, read-back, exact delete). The temporary collection and old empty failed-attempt collection were deleted and verified absent (4515/4516).
- Execution 4517: GET-only Qdrant audit. Qdrant 1.18.2; original `products`=20 and `services`=50. No production Product/Service collection was changed.
- Execution 4526: the primary `phase4_business_knowledge` collection is green, 3072/Cosine, with `metadata.Business_ID` and `metadata.Document_ID` keyword indexes and 0 points.

## Latest true source-readiness result — Execution 4529

The original read-only source audit was updated so empty Google Sheets outputs do not stop the chain and do not get counted as fake rows. The final result is:
- `Business_Profile`: **0 actual data rows**.
- `Pilot_Business_Config`: **0 actual data rows**.
- The audit reads only Business_Profile, Pilot_Business_Config and Data_Dictionary; it does not read Customer/Purchase sheets and performs no writes.
- The raw Google Sheets node emits an empty placeholder item when the tab has no data. The audit now removes fully empty placeholder objects before counting.

Data Dictionary privacy gate:
- `Public_Business_Name`: PUBLIC / ACTIVE.
- `Business_Category`: PUBLIC / ACTIVE.
- `Brand_Tone`: INTERNAL / ACTIVE.
- `Approved_Facts_JSON`: INTERNAL / ACTIVE.
- The current Data_Dictionary rows do not expose an `Index_Allowed` permission field. The Main normalizer allowlists all four fields, but the last two are INTERNAL and would be transmitted to Gemini if real values were present. **Do not put real INTERNAL values through external Gemini until the owner explicitly approves this data flow or the normalizer is narrowed to PUBLIC-only fields.** The Main-path synthetic tests contained only fabricated content.

## Apps Script source readiness and delivery hardening

Canonical source file: `PHASE4_BUSINESS_PROFILE_SHEETS_SYNC.gs` (GitHub content SHA `2fa0d8f97d666183e734b4f85071af1bed26cf04`).

The repository source now:
- Sends only Business_ID plus the four approved Business_Profile fields.
- Uses Script Property `PHASE4_WEBHOOK_KEY` and header `X-Phase4-Webhook-Key`; the secret is not in source code or GitHub.
- Serializes concurrent installable edit-trigger executions with `LockService.getScriptLock()` (30-second lock acquisition limit), reading latest sheet state only after lock acquisition.
- Sends events sequentially and retries transient transport exceptions and HTTP 408/429/5xx up to three attempts, with 500 ms and 1,000 ms backoff. Ordinary 4xx, including 401/403, fail immediately.
- Keeps deterministic Business_ID identity for idempotent Qdrant PUT/DELETE retries.

This is still a **GitHub-prepared source**, not proof that it has been pasted into the live Apps Script editor or installed. No installable edit trigger has been verified.

## Actual security gate remains OPEN

- Main Webhook is still `authentication=none`.
- The only existing n8n `httpHeaderAuth` credential remains `sms.ir api sandbox`; it must never be reused for Phase 4.
- The n8n connector cannot create a new credential.
- Owner must create the separate Header Auth credential described in `PHASE4_BUSINESS_PROFILE_WEBHOOK_SETUP_2026-11-08.md`, store the same locally generated secret as Apps Script Script Property, and confirm only that setup is complete (never share the secret).
- Do not run `phase4InstallEditTrigger()` yet. First the agent must bind the new credential to the Main Webhook, then verify missing/wrong secret rejection and valid secret acceptance.
- A 200 response in executions 4518/4522 is not proof of authenticated ingress: these were manual n8n trigger-input tests.

## Next release gates

1. Owner creates the dedicated Header Auth credential and installs the hardened source code + Script Property. Keep the actual edit trigger uninstalled for now.
2. Agent binds the credential to the Main Webhook and validates wrong/missing/correct key behavior in an isolated boundary check; keep Main inactive.
3. Obtain explicit owner decision on whether INTERNAL fields (`Brand_Tone`, `Approved_Facts_JSON`) may be sent to Google Gemini, or change the approved indexing allowlist to PUBLIC-only.
4. Add genuine owner-approved Business_Profile row(s). Current Business_Profile and Pilot_Business_Config are empty.
5. Only after the above, install the Apps Script edit trigger and execute one synthetic sheet update/delete through the authenticated HTTP path.
6. Run initial load only when genuine content and field permissions exist; then remove Manual Trigger + Google Sheets read nodes and retain authenticated Webhook-only sync.
7. Keep Main inactive until owner explicitly approves release.

Backups:
- `workflow-backups/2026-11-08/phase4-gemini-qdrant-normalizer-candidates.json` (6 workflows / 40 nodes).
- `workflow-backups/2026-11-08/phase4-main-source-auth-and-readiness-backup.json` (5 workflows / 42 nodes).
- Source file: `PHASE4_BUSINESS_PROFILE_SHEETS_SYNC.gs`.
- Setup: `PHASE4_BUSINESS_PROFILE_WEBHOOK_SETUP_2026-11-08.md`.

---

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


## Owner decision — authentication deferred during development (2026-11-08)

The owner explicitly instructed that the separate Phase 4 Header Auth key is not to be created now and that no current development time should be spent on it. Revisit authentication hardening only during final productization / commercial release.

Current implications:
- The existing Apps Script setup guide and secure sender source remain as a later-release reference; do not request the key or treat its absence as the immediate next task.
- No Gemini credential/API key is required: Gemini Account 1 is already the verified embedding provider.
- Main workflow remains inactive/unpublished. Do not activate an unauthenticated endpoint for live business/customer data. Controlled development work may continue without making this key a prerequisite.
- At productization, implement Header Auth (or an equivalent signed request), server-side tenant identity binding, and negative/positive authentication acceptance tests before public release.
- This is a deliberate deferral, not a claim that unauthenticated Webhooks are secure.
- Independent gates remain unchanged: Business_Profile has zero real data rows; all Schema_Crosswalk Read_Allowed flags are false; Brand_Tone and Approved_Facts_JSON are INTERNAL and have no owner approval for external Gemini processing.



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




## PUBLIC-only and lifecycle privacy integration update — 2026-11-08

- Main indexer version: 063f3ccc-36a0-4306-b666-ba14375d4b65, 11 nodes, inactive.
- The embedding allowlist is now strictly PUBLIC: Public_Business_Name and Business_Category only. Brand_Tone and Approved_Facts_JSON are excluded by field name only; their values do not enter Gemini or Qdrant pageContent. Internal-only input fails before Gemini/Qdrant (4608 and 4618).
- Retrieval version: 2264121f-b1ab-4a8c-9b01-da16015ee67c, 5 nodes, inactive. It requires exact Business_ID, exact Embedding_Profile and Privacy_Class=PUBLIC; the post-result guard repeats tenant/privacy/model/task/dimension/profile checks.
- Primary Qdrant now has four keyword indexes (Business_ID, Document_ID, Embedding_Profile, Privacy_Class), green/3072/Cosine, drained update queue and points_count=0. Verifiers 4604, 4606 and final 4644 passed.
- Lifecycle candidate 1FjYFBA7k0IZAZ0Y version 914cb384-7f1d-4711-927c-549e83557885, inactive, 6 nodes. It requires a valid event gate, verified source flags, and Business Config resolution whose Business_ID matches the event. Real path expects registry_config_resolved; TEST-only fixtures may use synthetic_inline_config_fallback.
- Query text is constructed from normalized event_type only. Customer IDs/names, channels/destinations, items, transaction IDs, device models, interests and free text are excluded from the Gemini query. Retrieval only returns PUBLIC results. Final candidate output preserves the original event for internal lifecycle continuation and appends separate phase4_business_knowledge.
- Final candidate positive execution 4641 passed with one PUBLIC result and customer_context_forwarded_to_gemini=false. Negative cases: invalid event gate 4629, mismatched Business Config Business_ID 4634. Earlier: unverified source 4615, unknown tenant empty 4616. Main INTERNAL-only normalizer negative 4618.
- Synthetic Tenant B point exact-deleted (4643); final Qdrant empty verifier 4644 PASS.
- Candidate remains standalone; 468-node parent 4WbjLyw6AWo229Ym is untouched. Do not claim full parent integration or inactive-to-inactive wrapper callability as passed; execution 4609 showed “Workflow is not active” when a separate inactive wrapper called the candidate. Candidate's own manual branch did pass.
- Source permissions, genuine Business_Profile rows, production source identity/auth, and SMS.ir provider gates remain open. Owner defers Header Auth key to productization.
- Detailed report: PHASE4_LIFECYCLE_KNOWLEDGE_PRIVACY_INTEGRATION_2026-11-08.md.



### Precise candidate child-execution link correction

- The final preserved-event candidate run is parent execution **4641**.
- Its internal PUBLIC retrieval subworkflow execution is child **4642**.
- Parent 4641 output verified the original event was preserved, the PUBLIC knowledge result was appended separately, and customer_context_forwarded_to_gemini=false.
