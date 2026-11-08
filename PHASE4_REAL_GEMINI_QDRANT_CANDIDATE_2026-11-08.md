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
