## Latest Phase 4 delta — PUBLIC-only indexing and lifecycle knowledge candidate (2026-11-08)

- Main indexer pZ2ToSqNSi4F1yNW v063f3ccc-36a0-4306-b666-ba14375d4b65 is inactive, 11 nodes. It indexes only Public_Business_Name and Business_Category; Brand_Tone and Approved_Facts_JSON are excluded. Internal-only source row is rejected before Gemini/Qdrant (4608/4618).
- Retrieval module 83sE08vRyxU28A8n v2264121f-b1ab-4a8c-9b01-da16015ee67c is inactive. Qdrant search filters by Business_ID + exact document profile + Privacy_Class=PUBLIC, with post-result checks.
- Primary collection has four keyword indexes, green/3072/Cosine, drained queue, zero points (final read-only verifier 4644).
- Lifecycle integration candidate 1FjYFBA7k0IZAZ0Y v914cb384-7f1d-4711-927c-549e83557885 is inactive, 6 nodes. It requires valid event gate, verified source, and a Business Config resolution matching event Business_ID; query text uses event_type only; original event is preserved for internal continuation; only PUBLIC business knowledge is appended separately.
- Candidate positive 4641; invalid event gate 4629; Business Config tenant mismatch 4634. Separate inactive wrapper call to candidate failed “Workflow is not active” in 4609; manual candidate path passed. Parent 468-node workflow remains unchanged.
- Detailed evidence: PHASE4_LIFECYCLE_KNOWLEDGE_PRIVACY_INTEGRATION_2026-11-08.md.
- Owner has deferred Header Auth setup until productization; source rows and Crosswalk permissions remain unresolved.

---

## Latest retrieval hardening delta — embedding-profile compatibility (2026-11-08)

- Retrieval module 83sE08vRyxU28A8n now filters Qdrant by exact Business_ID and exact document embedding profile gemini-embedding-001:RETRIEVAL_DOCUMENT:3072:v1.
- Post-result guard verifies Business_ID, model, task type, dimension and profile; query vector uses RETRIEVAL_QUERY at 3072.
- Regression after this change: Tenant A only 4578/4579, Tenant B only 4580/4581. Test records inserted 4576/4577 and deleted 4582/4583. Final verifier 4584 PASS, primary Qdrant collection empty.
- Retrieval workflow current version 89ba48b8-d9a6-4219-ab60-7431801b6639, 5 nodes, inactive. Harness N127GsCNriyXDYkJ version deeba405-e9f3-4ba3-8e82-710eabaef225, inactive, restored to unknown synthetic tenant.
- The retrieval module remains a standalone internal subworkflow, not yet integrated with the 468-node Phase 4 lifecycle parent. Next step is a privacy-approved query-construction contract and isolated lifecycle integration candidate.
- Main remains inactive; source permissions and profile data remain unresolved; Header Auth is deferred until productization.

Full test evidence: PHASE4_BUSINESS_KNOWLEDGE_RETRIEVAL_2026-11-08.md.

---

## Latest implementation delta — tenant-scoped Business Knowledge retrieval (2026-11-08)

- Added internal read-only subworkflow `83sE08vRyxU28A8n`, inactive, 5 nodes: requires Business_ID/query, Gemini `RETRIEVAL_QUERY` 3072, fixed Qdrant collection and mandatory exact `metadata.Business_ID` filter, post-hit Business_ID equality guard.
- Test harness `N127GsCNriyXDYkJ`, inactive, 3 nodes. A-only and B-only retrieval passed (4565/4566, 4567/4568); unknown tenant empty (4569/4570); missing Business_ID rejected before Gemini/Qdrant (4571/4572).
- Temporary records were deleted (4573/4574); final collection verifier 4575 PASS, points_count=0.
- Main indexer `pZ2ToSqNSi4F1yNW` draft `86fce92a-8601-4d41-a770-99d6b72568cd`, 11 nodes, inactive. Document-side embedding profile is `gemini-embedding-001:RETRIEVAL_DOCUMENT:3072:v1`; query side uses `RETRIEVAL_QUERY`.
- The 468-node lifecycle parent `4WbjLyw6AWo229Ym` is not yet wired to the new retrieval module. Next step is privacy-approved query construction and an isolated parent integration candidate; do not patch the parent directly yet.
- Business_Profile/Pilot_Business_Config remain empty; all 148 Crosswalk Read_Allowed flags false; INTERNAL profile fields have not been approved for external Gemini.
- Owner defers Header Auth to productization. Do not request key now; Main remains inactive. No live customer data or messages, and no Product/Service/Phase 1 workflows changed.

Detailed report: `PHASE4_BUSINESS_KNOWLEDGE_RETRIEVAL_2026-11-08.md`.

---

## Latest implementation delta — content-hash dedupe and owner auth deferral (2026-11-08)

This addendum supersedes older version/status statements below where they conflict.

- Main Phase 4 workflow `pZ2ToSqNSi4F1yNW` is now an 11-node inactive draft `f77c808b-604c-4b41-afa4-f4873508e172`.
- Upsert path: normalize → exact Qdrant point read → compare stored `metadata.Content_Hash` → skip unchanged or embed + PUT stable ID when new/changed. Delete remains a separate exact-ID branch.
- Candidate and Main regression evidence: candidate 4547/4549/4550/4551; cleanup 4552; Main 4554/4555/4556/4557; final empty verifier 4558. Detailed report: `PHASE4_CONTENT_HASH_DEDUPE_CANDIDATE_2026-11-08.md`.
- Hash check is sequential GET→IF→Gemini→PUT, not a transactional distributed lock under concurrent independent webhook executions.
- Owner explicitly deferred the separate Header Auth credential/Script Property until final productization. It is not a current development task. This does not make the unauthenticated webhook secure; Main must remain inactive and must not be used for live business/customer data or public release.
- Business_Profile/Pilot_Business_Config still have 0 data rows. Schema_Crosswalk Read_Allowed and Write_Allowed are false for all 148 rows. Do not send real INTERNAL fields to Gemini without explicit owner authorization or a narrower public-only projection.
- Main production collection ends this test cycle healthy and empty; no customer records or messages, and no Product/Service/Phase 1 paths were modified.

### Next engineering action
Inspect Phase 4 downstream consumers and define the tenant-scoped, read-only Business Knowledge retrieval contract (mandatory `Business_ID` filter). Do not run initial load until genuine, permission-approved Business_Profile rows exist.

---

# Phase 4 Target Architecture Baseline v1 — 2026-11-08

**Status:** Recommended architecture baseline for the Business Knowledge Indexer. This is a documentation decision only. No live workflow, Apps Script project, Google Sheet, credential, or Qdrant collection was changed by this architecture review.

## 1. Decision summary

1. Keep **one shared indexing processor** for all business-profile documents. Do not clone the complete indexing workflow per customer. Tenant-specific ingress identity must converge into the same validated processing path.
2. Separate source authentication, tenant identity, source-read permission, AI/index permission, and privacy classification. A mapped field is not an authorized field.
3. Use the same deterministic normalization and projection contract for initial load and live updates. Do not maintain two subtly different implementations.
4. Treat a Qdrant acknowledgement as an accepted write operation, not the end of verification. Release tests require exact read-back and delete-absence checks.
5. Keep the Main workflow inactive until authentication, tenant binding, field permissions, source readiness, and end-to-end sync are accepted.
6. Finish the bounded pilot acceptance below before adding scale features. Do not keep expanding test numbers indefinitely.

## 2. Target logical architecture

### A. Contract and permission registry

The Data Dictionary is the source of truth for field definitions and privacy classes. The Schema_Crosswalk describes how physical source columns map to canonical fields; it does not grant access.

The contract must distinguish at least:
- `Read_Allowed`: whether the source adapter/indexer may read the source field.
- `Index_Allowed`: whether the field may be included in the vector text/payload and processed by the configured embedding provider.
- `Write_Allowed`: whether a workflow may write the field back to its source.
- `Privacy_Class`: classification such as PUBLIC or INTERNAL.
- `Allowed_Processors` (or equivalent): which external processors/providers may receive the field.

Do not infer `Index_Allowed` from `Read_Allowed`, `Mapping_Status=MAPPED`, `Status=ACTIVE`, or a field name containing “Approved”. The present Data Dictionary has no explicit `Index_Allowed` field. The current audit found all 148 Schema_Crosswalk rows have both Read_Allowed and Write_Allowed false. Public_Business_Name and Business_Category are PUBLIC; Brand_Tone and Approved_Facts_JSON are INTERNAL. Real INTERNAL values must not be sent to Gemini until the owner explicitly authorizes that processing or the projection is narrowed to approved PUBLIC fields.

### B. Source adapter — Google Sheets / Apps Script

The canonical `Business_Profile` tab is the only source for this indexer. Customer, Purchase, contact, service-history, and operational CRM rows are not substitute knowledge sources.

The installable edit-trigger adapter:
- validates the expected spreadsheet and source tab;
- requires unique Business_ID and exactly one occurrence of each configured header;
- reads only the explicitly permitted fields;
- creates an upsert when approved content exists and an exact delete when all approved content fields are cleared;
- serializes concurrent trigger executions with a script-wide LockService lock;
- retries only transient HTTP failures a bounded number of times;
- stores the secret in Script Properties, never in source code or GitHub.

The current repository Apps Script source has the lock and bounded retry, but it is not installed in the live Apps Script project. The installable trigger is not confirmed.

**Reliability boundary:** the current source has no durable outbox. Its retry policy is bounded, not guaranteed delivery. For the pilot, use explicit failure visibility plus a controlled manual re-sync/reconciliation path. Before high-volume production, add a durable outbox/retry mechanism with event IDs, attempt state, dead-letter visibility, and periodic reconciliation. Do not describe the current script as exactly-once delivery.

### C. Authenticated ingress and trusted tenant binding

The live n8n Webhook currently uses `authentication=none`; its random path is not an authentication control. The current normalizer accepts Business_ID from the request body. Both facts must be corrected before activation.

**Pilot rule:** use a dedicated Header Auth credential for the canonical source. The credential value is generated locally, stored in n8n Credentials and Apps Script Script Properties, and never shared in chat or committed to GitHub. Bind the credential to the Webhook and prove missing/wrong credentials are rejected.

Authentication alone is not the tenant-binding rule. After authenticating the source, resolve its allowed Business_ID (or explicit allowed Business_ID set) from server-controlled configuration. Require the submitted Business_ID to match that mapping; preferably set the trusted ID in server-side workflow context and use that value downstream. Reject a body-supplied ID that is absent from or mismatched with the source mapping. Never let customer text, an LLM result, or an unauthenticated caller choose the tenant.

**Multi-tenant extension:** maintain a server-controlled Source/Tenant registry mapping an authenticated source identity to its allowed tenant IDs, source tabs, and field permissions. Tenant-specific authenticated ingress routes/credentials may converge into the same shared processor. At larger scale, a trusted gateway can validate per-tenant credentials and inject an immutable source/tenant identity before forwarding to n8n. Do not solve tenant scale by copying the full indexing and retrieval workflows for every customer.

The event contract should be versioned and include at least:
- `schema_version`
- `event_id` (stable across retries)
- authenticated `source_id`
- `source_tab`
- `operation` (`upsert` or `delete`)
- `Business_ID` (validated against the source/tenant mapping)
- `record_version` or `content_hash`
- `record` containing only permitted fields

Reject unsupported schema versions, source tabs, operations, tenant identities, duplicate/missing IDs, and empty upserts. Do not log secrets or full INTERNAL source content.

### D. Shared deterministic processing path

Both initial load and webhook events must converge on the same processing contract:

1. authenticate and establish trusted source/tenant context;
2. validate the event envelope and field permissions;
3. normalize field values and build the canonical document text;
4. calculate a deterministic document point ID and content hash;
5. route delete to exact-point deletion, or upsert to embedding and Qdrant;
6. return a bounded, explicit result including event ID, operation, tenant/document identifiers, content hash, and provider/Qdrant outcome.

For unchanged content, the mature design should detect a matching content hash and skip a duplicate embedding call. This optimization is not implemented or tested in the current Main workflow and must be introduced only in an isolated candidate.

The current point-ID function is a deterministic UUID-shaped hash; it is **not** claimed to be a standards-compliant UUIDv5. Preserve its current identity contract during the pilot unless a separately tested migration is approved.

### E. Embedding and Qdrant projection

The verified Main credential currently returns a real 3072-dimensional embedding. The target collection is `phase4_business_knowledge`, configured for 3072 dimensions/Cosine, with keyword indexes for `metadata.Business_ID` and `metadata.Document_ID`.

Use one stable point ID per business-profile document. An upsert to an existing Qdrant point ID replaces that point, which supports safe replay of the same event; still verify the exact point and payload after writes. Deletes must target the exact point ID resolved from the trusted tenant and document identity, never an unrestricted collection filter.

Qdrant references:
- Upsert replaces an existing point with the same ID: https://api.qdrant.tech/v-1-18-x/api-reference/points/upsert-points
- Point management, IDs, deletes, and idempotent upsert behavior: https://qdrant.tech/documentation/manage-data/points/

### F. Initial load and steady state

**Initial load:** Manual Trigger → read the canonical Business_Profile tab → validate each row using the same permission and tenant rules → shared normalizer → embedding → Qdrant upsert → exact read-back and source-to-index count reconciliation.

**Steady state:** authenticated Apps Script edit event → trusted tenant binding → shared validator/normalizer → exact upsert or delete → response/acknowledgement → source-side delivery status/reconciliation.

After the genuine initial load is accepted, remove the Manual Trigger and Google Sheets initial-read nodes from the runtime workflow. Retain the authenticated webhook update path. Do not run initial load while the source contains no genuine owner-approved rows.

## 3. Current implementation versus target

| Area | Live/repository state on 2026-11-08 | Required before release |
|---|---|---|
| Main workflow | 8 nodes; inactive; unpublished | Keep inactive until all gates pass |
| Webhook authentication | none | Dedicated Header Auth; prove missing/wrong/valid behavior |
| Tenant identity | normalizer reads Business_ID from body | Server-controlled source-to-tenant mapping and mismatch rejection |
| Source content | Business_Profile has 0 actual rows; Pilot_Business_Config has 0 | Genuine owner-approved rows |
| Field permissions | all 148 Crosswalk rows Read_Allowed=false and Write_Allowed=false; no Index_Allowed field | Explicit owner-approved read/index permissions |
| Apps Script | hardened source exists in GitHub only | Paste into canonical Apps Script project; set Script Property; verify installable trigger only after auth passes |
| Retry | lock + bounded transient retries | Pilot manual recovery; durable outbox/reconciliation before high-volume use |
| Gemini | current Main credential verified, 3072 dimensions | Keep current credential; optional secondary credential repair is not a release blocker |
| Qdrant | primary collection healthy/empty; 3072/Cosine; tenant/document keyword indexes | One real approved row end-to-end, read-back, update and delete absence |

## 4. Evidence already accepted

- Execution 4511: normalizer/ingress contract 16/16 PASS_CANDIDATE; it reproduced the current webhook-auth and body-supplied Business_ID gaps.
- Execution 4514: isolated exact Main normalizer + real Gemini + temporary Qdrant V1/V2/delete candidate, 12/12 PASS_CANDIDATE; temporary collection cleaned.
- Executions 4518, 4521, 4522, 4523, 4524: synthetic input through the current Main Webhook path, real 3072-dimensional embedding, Qdrant upsert/read-back/delete/absence, and final empty-state verifier all passed.
- Execution 4529: Business_Profile and Pilot_Business_Config each have zero actual data rows.
- Execution 4530: all 148 Schema_Crosswalk rows have Read_Allowed=false and Write_Allowed=false; MAPPED does not authorize reading.

These are synthetic/manual-trigger proofs. They do not prove external HTTP authentication, installed Apps Script integration, real owner-approved content, or release readiness.

## 5. Bounded remaining acceptance sequence

Do not start the following until the owner prerequisites are complete. Use one synthetic Business_Profile record only; do not send customer or purchase data.

1. **A1 — Auth boundary:** missing key rejected; wrong key rejected; correct key accepted. Keep Main inactive and prevent the test from reaching Qdrant.
2. **A2 — Tenant binding:** correct authenticated source + mapped Business_ID accepted; mismatched/unmapped Business_ID rejected before embedding or Qdrant.
3. **A3 — Source trigger:** confirm the canonical Apps Script code and Script Property are installed; install exactly one onEdit trigger only after A1/A2 pass.
4. **A4 — End-to-end upsert:** one synthetic row edit through Apps Script → authenticated Webhook → Gemini → Qdrant; verify exact stable point ID, tenant, document ID, approved fields and vector dimensions by read-back.
5. **A5 — V2 update and replay:** edit the same row; verify the point ID remains stable, content hash changes, no duplicate point appears, and replay of the same event is safe.
6. **A6 — Delete:** clear all permitted content fields while retaining Business_ID; verify exact point deletion and read-back absence.
7. **A7 — Failure/concurrency recovery:** bounded timeout/429/5xx retry, non-retryable 401/403, concurrent edits, duplicate Business_ID rejection, and explicit re-sync/reconciliation behavior. Do not claim durable recovery until an outbox exists.
8. **A8 — Initial-load parity and cutover readiness:** only after genuine approved rows exist, compare source row count/IDs/content hashes with Qdrant read-back; then remove Manual Trigger/Google Sheets read path in a reviewed draft and verify webhook-only topology.

**Pilot stop point:** A1–A8 pass with the approved source data, exact read-back, delete absence, tenant isolation, and no test residue. Then stop for explicit owner release approval. Do not activate/publish automatically. Query-time retrieval integration, high-volume outbox, and broader multi-tenant gateway are later scope, not hidden extensions of this pilot.

## 6. Owner gates before the next execution

1. Create the dedicated n8n Header Auth credential and put the same locally generated secret in Apps Script Script Properties. Do not disclose the secret.
2. Paste the current repository Apps Script file into the canonical spreadsheet project, but do not install the edit trigger yet.
3. Decide whether Brand_Tone and Approved_Facts_JSON may be processed by Google Gemini, or approve a PUBLIC-only indexing projection.
4. Provide genuine owner-approved Business_Profile row(s); current source tabs are empty.

Once those gates are done, the next agent action is A1/A2. No n8n workflow mutation is required before the owner confirms the credential exists.

## 7. Safety and implementation references

- Live Main workflow: `pZ2ToSqNSi4F1yNW`, draft version `43162bdd-5dd5-438f-ace7-4feb52c78d41`, inactive/unpublished.
- Main workflow remains separate from `bale_crm 2`; no changes to Phase 1 response path or Product/Service Indexers are authorized by this Phase 4 plan.
- Apps Script source: `PHASE4_BUSINESS_PROFILE_SHEETS_SYNC.gs`.
- Owner setup: `PHASE4_BUSINESS_PROFILE_WEBHOOK_SETUP_2026-11-08.md`.
- Crosswalk audit: `PHASE4_SCHEMA_CROSSWALK_READ_PERMISSION_AUDIT_2026-11-08.md`.
- Google Apps Script LockService and installable trigger references:
  - https://developers.google.com/apps-script/reference/lock/lock-service
  - https://developers.google.com/apps-script/guides/triggers/installable
- n8n Webhook credential methods include Basic, Header, JWT, and None:
  - https://docs.n8n.io/integrations/builtin/credentials/webhook/
