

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

# Phase 4 — Real Gemini + Main Normalizer + Qdrant candidate and ingress contract — 2026-11-08

## Current Main workflow state

- Main: `Phase 4 — Business Knowledge Indexer (Initial Load + Live Webhook)`.
- ID: `pZ2ToSqNSi4F1yNW`.
- Current live version: `43162bdd-5dd5-438f-ace7-4feb52c78d41`.
- 8 nodes; inactive; `activeVersionId=null`.
- Current Gemini node credential is `Google Gemini(PaLM) Api account` (ID `N6TCXEMwftLEQiU2`), which returned a real 3072-dimensional embedding in execution 4506 (about 1.03 s).
- The separate credential `Google Gemini(PaLM) Api account 2` (ID `CJxqK8Kdslncck9A`) was re-tested in execution 4510 and returned Google `SERVICE_DISABLED` for project `118658555246`. This does not block the currently configured Main credential; it matters only if the second credential is retained as a backup. Enabling the API for project 118658555246 remains optional maintenance for that credential.

## Execution 4511 — Business_Profile normalizer and ingress-trust contract

- Workflow: `zY1oXoCAP2VKDQBW`, 2 nodes, inactive/manual-only, code-only / no I/O.
- Result: **16/16 PASS_CANDIDATE**.
- Verified the exact live Main normalizer behaviors:
  1. Business_Profile initial upsert accepts a Business_ID.
  2. Only the four approved fields are indexed: Public_Business_Name, Business_Category, Brand_Tone, Approved_Facts_JSON.
  3. Phone/customer-history/purchase-record fields are excluded.
  4. Stable point ID remains constant for the same Business_ID.
  5. Content changes produce a new hash while retaining the same point ID.
  6. Privacy_Class becomes INTERNAL when Brand_Tone or Approved_Facts_JSON is included.
  7. Only the Business_Profile source tab is accepted.
  8. Missing Business_ID, empty approved content and unsupported operation are rejected.
  9. Delete from initial sheet load is rejected; delete through the Business_Profile webhook resolves to the same point ID as upsert.
- **Security finding reproduced:** the current live webhook has `authentication=none`; the current normalizer accepts a body-provided Business_ID such as `ATTACKER_TENANT`. The harness reproduced this as a passing “current behavior” assertion to make the gap explicit.
- Candidate ingress policy separately passed: missing/unbound authentication is blocked, body-supplied Business_ID spoofing is rejected, and the trusted server-side Business_ID is bound into the normalized event.
- The candidate guard is not installed in Main. Do not activate the webhook until an authenticated header/HMAC contract and source-side implementation are proven.

## Execution 4514 — Actual Gemini + exact Main normalizer + Qdrant candidate

- Workflow: `AuCFqCf9s7C8HQ3e`, 24 nodes, inactive/manual-only.
- Uses the exact JavaScript body copied from Main's `Normalize Approved Business Profile` node.
- Uses the same Gemini credential now configured in Main (`Google Gemini(PaLM) Api account`, ID `N6TCXEMwftLEQiU2`).
- Uses the exact Main embedding API/body format and Qdrant payload shape.
- Writes only to temporary collection `phase4_business_knowledge_smoke_20261108_4513_retry`.
- Synthetic Business_ID: `PH4-VPN-4513`; synthetic content only. No source Sheet data is read or changed.

### 12/12 assertions passed

1. V1 Gemini embedding is finite and 3072-dimensional.
2. V2 Gemini embedding is finite and 3072-dimensional.
3. `metadata.Business_ID` and `metadata.Document_ID` keyword indexes exist.
4. V1 read-back finds exactly one point.
5. V1 payload contains the four approved profile fields and no phone/customer-history leakage.
6. V2 read-back finds exactly one point.
7. V1 and V2 reuse the exact same stable point ID.
8. Content hash changes V1→V2 and read-back matches the V2 hash/source version.
9. V2 pageContent contains the updated content.
10. The normalized Business_Profile delete event resolves to the exact same point ID as upsert.
11. Exact delete removes the test point; read-back returns zero.
12. The temporary collection is deleted.

The first attempt (Execution 4513) did not reach Gemini because the test candidate had inserted Qdrant setup nodes between the normalizer and Gemini while leaving the original `$json.text` expression unchanged. The HTTP body was corrected to reference the Normalizer node output explicitly. The first attempt's collection was empty; it was separately audited in execution 4515 and removed in 4516.

## Cleanup and final Qdrant read-back

- Execution 4515: the old leftover collection `phase4_business_knowledge_smoke_20261108_4513` was independently verified at 0 points and 0 scroll rows.
- Execution 4516: that exact empty collection was deleted; read-back confirmed it is absent.
- Execution 4517: GET-only Qdrant audit succeeded. Qdrant 1.18.2; original `products`=20 and `services`=50; collections now include only:
  - `phase4_business_knowledge`
  - `phase4_indexer_test`
  - `phase4_indexer_test_autocreate`
  - `phase4_metadata`
  - `products`
  - `services`
- The primary Phase 4 collection was not a target of the candidate. The prior accepted empty-state read-back for `phase4_business_knowledge` remains execution 4499 (0 points).

## Source readiness and release limits remain

- `Business_Profile` still had 0 data rows in read-only source audit 4473/4475; `Pilot_Business_Config` also had 0 rows.
- No real business content may be invented or sourced from Customer/Purchase tabs.
- No actual indexing of a real Business_Profile row occurred.
- The live webhook still has `authentication=none` and has not been activated or linked to a verified sheet on-edit script.
- Main remains inactive/unpublished. No real customer or sender path was executed.

## Next work

1. Obtain genuine owner-approved Business_Profile content in the canonical sheet. Until at least one approved row exists, initial load has nothing valid to index.
2. Design and implement authenticated source-to-webhook binding (HMAC or an equivalently strong per-source/per-tenant authentication contract). Derive or validate Business_ID server-side; never trust the body field alone.
3. Verify the source-side Google Sheets edit trigger and its authenticated request implementation without exposing the signing secret in GitHub.
4. After both prerequisites, run a real initial load with the currently working Gemini credential and exact read-back by Business_ID/Document_ID.
5. Keep Phase 4 Main inactive until explicit release approval.
