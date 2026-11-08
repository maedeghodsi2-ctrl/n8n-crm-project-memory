# Phase 4 — PUBLIC Knowledge, Privacy Guardrails, and Lifecycle Integration Candidate (2026-11-08)

## Executive result

**PASS — the Business Knowledge retrieval path is now restricted to PUBLIC content, the Main indexer excludes INTERNAL fields before Gemini, and an isolated lifecycle integration candidate preserves the original event while attaching only tenant-matched PUBLIC knowledge.**

The 468-node lifecycle parent remains unchanged. All candidate workflows remain inactive. No real customer or purchase records were used, no SMS was sent, and all test points were deleted before the final Qdrant audit.

## Current workflow inventory

| Role | Workflow ID | Draft version | Nodes | Active |
|---|---|---|---:|---|
| Main Business Knowledge indexer | pZ2ToSqNSi4F1yNW | 063f3ccc-36a0-4306-b666-ba14375d4b65 | 11 | No |
| Internal PUBLIC retrieval | 83sE08vRyxU28A8n | 2264121f-b1ab-4a8c-9b01-da16015ee67c | 5 | No |
| Lifecycle integration candidate | 1FjYFBA7k0IZAZ0Y | 914cb384-7f1d-4711-927c-549e83557885 | 6 | No |
| PII exclusion harness | 7isFNLDN9bdDakmH | 262ed145-94a0-40ba-971e-9dc36e54a72e | 5 | No |
| Collection verifier | vlrh33QdJFwAWatZ | 99c54139-a8eb-44f3-9cb0-b7a18c7806d6 | 3 | No |
| Ensure payload indexes | tcxyZ1A0YJRFCNXt | db610017-ccc0-4af9-9008-70d523ca8127 | 3 | No |
| Read-only index verifier | nNMahuTCo8nDmfLF | 29d2dca0-cab1-44e1-88df-f81651c08d2d | 3 | No |
| Existing lifecycle parent | 4WbjLyw6AWo229Ym | 1970cfd0-6f8b-4045-8122-28b0209ff090 | 468 | No |

The lifecycle integration candidate is a separate internal workflow with both an Execute Workflow Trigger and a manual-only synthetic test branch. The manual branch exercises the exact same query builder, retrieval child and output guard used by the callable path. It has not been connected to the 468-node parent.

## 1. Main indexer: PUBLIC-only allowlist

The Main Business_Profile indexer now allows only:
- Public_Business_Name
- Business_Category

It deliberately excludes:
- Brand_Tone
- Approved_Facts_JSON

These two fields are recorded by field name only in Excluded_Internal_Fields. Their values never enter pageContent, the Gemini request, or the Qdrant point payload content. The normalized point is marked PUBLIC. If a row has only excluded/internal fields and no non-empty PUBLIC field, the workflow stops before Gemini and Qdrant.

Evidence:
- **4608 PASS:** synthetic public name/category plus INTERNAL sentinel values. The normalizer included only the two PUBLIC fields, recorded both INTERNAL field names as excluded, did not include the sentinel strings in the text, obtained a real 3072-dimensional Gemini embedding and completed the Qdrant upsert.
- **4618 PASS (fail-closed negative):** an INTERNAL-only row failed at the normalizer with “No non-empty PUBLIC Business_Profile fields”. The Gemini and Qdrant nodes did not execute.

This narrows the old four-field candidate allowlist. No real INTERNAL field has been approved for external Gemini processing.

## 2. Qdrant query filters and payload indexes

Primary collection: `phase4_business_knowledge`.

Final accepted configuration:
- Green/healthy.
- 3072-dimensional Cosine vectors.
- Four keyword payload indexes:
  - `metadata.Business_ID`
  - `metadata.Document_ID`
  - `metadata.Embedding_Profile`
  - `metadata.Privacy_Class`
- Update queue drained.
- Zero points at the end of the test cycle.

Executions:
- **4603:** both additional index PUTs returned acknowledged; immediate GET was too early and omitted Privacy_Class while update_queue.length=1. No index PUT was repeated.
- **4604 PASS:** delayed GET proved both new indexes had propagated, all four keyword indexes present, healthy status, empty collection and drained queue.
- **4606 PASS:** the strengthened main read-only verifier checked all four indexes, 3072/Cosine, empty state and drained queue.
- **4644 PASS:** final post-cleanup re-verification with all four indexes, queue length zero and points_count=0.

The retrieval query now requires three exact conditions simultaneously:
1. requested Business_ID;
2. the fixed document embedding profile `gemini-embedding-001:RETRIEVAL_DOCUMENT:3072:v1`;
3. `Privacy_Class=PUBLIC`.

The response guard independently rechecks tenant, PUBLIC classification, model, task type, dimensions and embedding profile. No INTERNAL point is returned even if one were introduced by a future independent source.

## 3. Lifecycle integration candidate: privacy-safe event context

Candidate: `1FjYFBA7k0IZAZ0Y`, inactive, six nodes.

The query builder requires:
- exactly one event;
- `phase4_gate.valid=true`;
- verified source flags;
- a non-empty Business_ID, event ID and normalized event type;
- either a verified registry resolution whose Business_ID matches the event, or an explicitly synthetic inline-config fallback whose Business_ID matches the event.

For real events, only `registry_config_resolved` with `blocked=false` is accepted. The synthetic fallback is restricted to explicitly marked TEST fixtures. A Business Config Business_ID mismatch stops before retrieval.

The natural-language retrieval query is built from the normalized event_type only, with fixed conservative instructions. It does not use:
- customer ID or first name;
- phone, email, recipient or contact-route values;
- item names or purchased device models;
- transaction IDs;
- customer interests/signals;
- event free text, notes or prompt-injection content.

Business_ID is passed as a separate exact tenant filter, not blended into the natural-language query.

The retrieval subworkflow accepts only the validated Business_ID, bounded query text and result limit; it does not forward the original event object to Gemini. The candidate then preserves the full original event for the downstream lifecycle planner and adds a separate `phase4_business_knowledge` field containing only validated PUBLIC results. A small audit object records that customer context was not forwarded to Gemini.

## 4. Lifecycle candidate tests

| Execution | Outcome |
|---|---|
| 4609 | Wrapper attempted to invoke an inactive candidate and received “Workflow is not active”. No production path was activated. A manual-only branch was added to exercise the exact candidate directly. |
| 4611 | PII sentinel harness positive path; query included only event_type-derived text, retrieval returned PUBLIC data, audit said customer_context_forwarded_to_gemini=false. |
| 4613 | Invalid lifecycle gate rejected before retrieval. |
| 4615 | Unverified source identity rejected before retrieval. |
| 4616 | Unknown synthetic Business_ID returned empty, with no tenant fallback. |
| 4618 | Main indexer INTERNAL-only negative test rejected before Gemini/Qdrant. |
| 4627 | Lifecycle candidate retrieved only the PUBLIC result for Tenant B using event_type-only query. |
| 4629 | Candidate invalid lifecycle gate rejected before retrieval. |
| 4632 | Valid synthetic config resolution was accepted; tenant had already been cleaned, so retrieval returned empty. |
| 4634 | Business Config resolution with a mismatched Business_ID rejected before retrieval. |
| 4636 | Candidate positive path with valid matching synthetic config resolution retrieved one PUBLIC Tenant B record. |
| 4641 | Final output-shape regression: candidate preserved the original event/customer context for internal downstream continuation and attached one PUBLIC result in a separate knowledge field; customer_context_forwarded_to_gemini=false. Child retrieval 4642 was not the recorded child for this final execution; authoritative child execution is **4642 only if the parent run-data metadata records it**. |
| 4638, 4643 | Exact deletion of the synthetic Tenant B point after the positive candidate checks. |
| 4644 | Final Qdrant verifier PASS, all four indexes, healthy, queue drained, zero points. |

**Important:** execution 4641 is the final integration-candidate positive proof after preserving the original event. The matching retrieval child execution ID should be read from the parent execution metadata in n8n if a precise child reference is required; the main candidate output itself is a successful read-back.

## 5. Known integration limitation

The integration candidate has not yet been wired into the 468-node lifecycle parent `4WbjLyw6AWo229Ym`. The parent is still the unchanged 468-node inactive draft `1970cfd0-6f8b-4045-8122-28b0209ff090`.

A separate inactive-wrapper call into the candidate returned “Workflow is not active” in execution 4609. The exact candidate itself has since been exercised successfully through its manual branch, including the real internal retrieval child. Do not claim the parent-to-candidate callability or actual parent integration has passed. It remains a bounded next acceptance step, to be tested in an isolated parent candidate before touching the 468-node parent.

## 6. Remaining independent gates

1. **Parent integration:** wire the tested candidate into an isolated copy/branch of the lifecycle flow at a point after event and Business Config resolution, preserve downstream context, and prove no scheduling, queue, draft or sender behavior changes unexpectedly.
2. **Source identity / webhook:** the Main indexer's live webhook still has authentication `none`, and its body-supplied source identity has not been cryptographically bound to the tenant. The owner has deferred the separate Header Auth key until productization. Do not activate Main for live data. This is accepted only as a temporary development limitation, not a security pass.
3. **Source readiness:** Business_Profile and Pilot_Business_Config were previously audited with zero actual data rows. All 148 Schema_Crosswalk rows have Read_Allowed=false and Write_Allowed=false; MAPPED is not permission.
4. **Real content:** obtain genuine owner-approved PUBLIC Business_Profile content and an approved source-read path before any initial load.
5. **SMS.ir:** the local synthetic provider contract suite has 60/60 PASS (execution 4164), but 8 provider gates remain unresolved. Sandbox account preflight/Verify simulation does not prove real line eligibility, production template acceptance or handset delivery. No live SMS has been sent.
6. **Production release:** only after authenticated tenant identity, data permissions, real source read-back, parent integration regression, SMS.ir production delivery evidence and explicit release approval.

## 7. Scope note

This report documents a user-requested Phase 4 engineering continuation only. At the time of this write, the top of the shared global `NEXT_ACTION.md` and `CURRENT_STATE.md` contains a newer owner-directed Phase 1-only scope override. Those two global files were deliberately left unchanged rather than overwriting that other active scope. No Phase 1 work was performed here.

No Phase 1, Product Indexer, Products collection, Services collection, customer data or real outbound-message path was modified.
