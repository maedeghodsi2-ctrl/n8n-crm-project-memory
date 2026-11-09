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
| 4641 | Final output-shape regression: candidate preserved the original event/customer context for internal downstream continuation and attached one PUBLIC result in a separate knowledge field; customer_context_forwarded_to_gemini=false. Its internal retrieval child execution was **4642**. |
| 4638, 4643 | Exact deletion of the synthetic Tenant B point after the positive candidate checks. |
| 4644 | Final Qdrant verifier PASS, all four indexes, healthy, queue drained, zero points. |

**Important:** execution 4641 is the final integration-candidate positive proof after preserving the original event; it invoked retrieval child execution **4642**.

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


## 8. Follow-up — nested sub-workflow testing and revised parent integration design (2026-11-08)

### 8.1 Diagnostic evidence

The manual-only PII harness was temporarily restored to its earlier wrapper version solely to distinguish the test execution routes, then restored to its baseline version.

| Execution | Route / result | Interpretation |
|---|---|---|
| 4646 | `test_workflow` ran the wrapper and invoked the inactive Candidate. Candidate's first Code node rejected the deliberately invalid gate with the expected `Only events that passed Lifecycle Event Contract Gate` error. | The test-workflow/manual-draft route can load and enter the inactive Candidate. This is an expected negative test, not a candidate logic failure. |
| 4648 | Same manual test route with a valid synthetic event. Candidate began, but its own Execute Workflow node failed while calling the inactive Retrieval child with `Workflow is not active and cannot be executed`. | The problem is the second nested sub-workflow level, not the Candidate's event validation or PII-safe query construction. It failed before Gemini embedding and before Qdrant search. No point write occurred. |
| 4641 → 4642 | Candidate itself was run directly as the manual root. Its direct Retrieval child completed successfully as an integrated execution, returned one Tenant-B PUBLIC result, and the Candidate attached it to the original event. | A single direct sub-workflow call from a manual root is proven. |
| 4609 | Earlier `execute_workflow` API attempt to call Candidate returned `Workflow is not active`. | This API route is not a reliable substitute for the dedicated test-workflow route when validating unpublished sub-workflows on this instance. |

This observed behavior is consistent with n8n's documented/source-level distinction between draft sub-workflows in manual runs and published sub-workflows in production runs. Current n8n source also documents propagation of the original root execution mode through nested sub-workflows; a source diff shows that propagation being added between n8n 2.45.7 and 2.46.4. The instance was previously observed as n8n 2.28.7, so do not assume it includes that later nested-mode behavior. References:
- n8n source: https://github.com/n8n-io/n8n/blob/master/packages/cli/src/workflow-execute-additional-data.ts
- Version comparison: https://fossies.org/diffs/n8n/2.45.7_vs_2.46.4/packages/cli/src/workflow-execute-additional-data.ts-diff.html
- n8n sub-workflow guide: https://docs.n8n.io/build/flow-logic/break-workflows-into-smaller-parts
- n8n Execute Sub-workflow reference: https://docs.n8n.io/integrations/builtin/core-nodes/n8n-nodes-base.executeworkflow

### 8.2 Architecture decision for the 468-node parent

**Do not put the six-node Lifecycle Integration Candidate between the main parent and the Retrieval workflow.** That creates an additional sub-workflow nesting level and fails on the observed unpublished/manual test path.

The preferred integration is to place the query-building and post-retrieval guard directly in the 468-node parent, with the Retrieval workflow as its only direct sub-workflow call:

`Resolve Business Config Version and Source`
→ privacy-safe query builder
→ eligibility branch
→ direct `Execute Workflow — Retrieve PUBLIC Business Knowledge`
→ PUBLIC / tenant / embedding-profile output guard
→ `Resolve Current Contact Permission (PII-Isolated)`

The current parent already produces the required upstream fields at the exact insertion point:
- `phase4_gate` from `Lifecycle Event Contract Gate`;
- verified `source` identity from the event;
- `phase4_config_resolution` from `Resolve Business Config Version and Source`;
- exact `business_id`, `event_id` and normalized `event_type`.

For a valid registry resolution (`status=registry_config_resolved`, `blocked=false`) or an explicitly marked synthetic fallback, the query builder will pass only the exact Business_ID, fixed event_type-derived query and bounded limit to Retrieval. It will not pass customer identifiers, names, contact routes, destinations, purchase items, transaction IDs, device details, signals or free text to Gemini.

For blocked, missing, duplicate or invalid Business Config resolution, the parent path must bypass retrieval and attach a structured `phase4_business_knowledge.status=skipped` result while preserving the original event and letting the existing parent fail-closed configuration/contact-eligibility logic continue. Do not throw an integration error that prevents the parent's own blocked-state handling.

The positive branch must retain the original event for downstream planning, append only sanitized PUBLIC results, and retain the audit assertion `customer_context_forwarded_to_gemini=false`.

### 8.3 Current state after diagnostics

- Main parent `4WbjLyw6AWo229Ym`: unchanged, 468 nodes, inactive, version `1970cfd0-6f8b-4045-8122-28b0209ff090`.
- Lifecycle Integration Candidate `1FjYFBA7k0IZAZ0Y`: unchanged, inactive, no activeVersionId.
- Retrieval `83sE08vRyxU28A8n`: unchanged, inactive, no activeVersionId.
- PII harness `7isFNLDN9bdDakmH`: restored to its empty-tenant baseline, inactive; current draft version `7185af44-7278-44fc-bbc0-99bc0dd67739`.
- No workflow was published or activated.
- The diagnostic positive test failed before Gemini/Qdrant; no temporary Qdrant point was created.
- No SMS or customer-facing action was triggered.

### 8.4 Next bounded engineering step

Create an isolated parent-integration candidate that exercises the **direct parent → Retrieval** pattern (not parent → Candidate → Retrieval), with both:
1. valid resolved Business Config → direct PUBLIC retrieval and output verification;
2. blocked/unresolved Business Config → structured skip and continued parent fail-closed handling.

Only after those two branches pass should the matching nodes/connections be applied to the main 468-node parent. Keep all workflows unpublished during the development tests. The top-level global `NEXT_ACTION.md` and `CURRENT_STATE.md` Phase-1-only owner override remain untouched.


## 8.5 Acceptance harness extension — two config branches (work in progress, 2026-11-08)

The inactive Candidate was extended to model the two behaviors required by the direct-parent integration design:

1. A positive eligibility branch: matching verified Business Config resolution (or explicitly synthetic fallback) sets `retrieval_eligible=true`, builds an event_type-only query and calls the read-only Retrieval child. Its result guard independently checks tenant ID and PUBLIC scope before attaching sanitized results.
2. A fail-closed branch: blocked, unresolved or mismatched Business Config sets `retrieval_eligible=false`; the IF node bypasses Retrieval and emits `phase4_business_knowledge.status="skipped"`, reason, empty results, and audit `retrieval_performed=false`. The original event remains available to downstream lifecycle handling.

To conform to n8n's one-Manual-Trigger validation rule, the temporary second manual trigger and its dedicated fixture node were removed. The harness now has **8 nodes** and a single Manual Trigger; the existing synthetic fixture Code node is intended to be switched between positive and blocked configurations for separate runs.

The node update that reduced the harness to one Manual Trigger succeeded (4 operations, resulting 8 nodes). The remaining Canvas top-level grouping warning was non-functional; a subsequent attempt to group the five integration stages failed twice due to MCP connection errors after the prescribed refresh/retry. No claim is made that grouping completed.

**Acceptance status:** these newly added positive/blocked branches have not yet been executed. The prior evidence remains:
- direct Candidate manual execution 4641 and Retrieval child 4642 passed before adding the eligibility IF/skip branch;
- wrapper nested retrieval attempt 4648 failed before Gemini/Qdrant because the unpublished Retrieval child could not be invoked from a second sub-workflow level;
- the newly added branch code is saved, but waits for n8n connectivity to return for positive and blocked acceptance runs.

No Workflow was published or activated, no parent nodes were changed, no Qdrant points were written, and no SMS was sent. The main 468-node parent remains unchanged.


## 9. Superseding update — Candidate acceptance and direct main-parent integration (2026-11-08)

This section supersedes the earlier statements in sections 5, 8.3, 8.4 and 8.5 that the main 468-node parent was unchanged and that the integration branches were still pending. Earlier diagnostic history remains valid as historical evidence; the current state is below.

### 9.1 Candidate query validation defect fixed

The first run of the new single-trigger Candidate harness (execution 4650) stopped before Retrieval because the event-type regex had an incorrectly escaped dot separator. The validator rejected the valid normalized identifier purchase.completed.

The regex was corrected to:
    /^[A-Za-z][A-Za-z0-9_-]*(?:\.[A-Za-z][A-Za-z0-9_-]*)*$/

Node schema validation passed before the update. The code now accepts dot-separated stable identifiers while continuing to reject unsupported characters.

### 9.2 Candidate acceptance results

The Candidate remains an 8-node inactive draft (1FjYFBA7k0IZAZ0Y). Its synthetic fixture was restored to the eligible positive state after the two runs.

| Execution | Scenario | Result | Evidence |
|---|---|---|---|
| 4650 | Initial positive fixture before regex fix | FAIL — expected harness discovery | Rejected purchase.completed before Retrieval. This exposed the regex defect; no external retrieval call occurred. |
| 4651 | Positive eligible synthetic config after regex fix | PASS | Direct Retrieval child ran successfully; output attested PUBLIC_ONLY, expected 3072-dimensional Gemini embedding profile, and output guard preserved the original event. Current collection had no matching point, so result_count=0. |
| 4641 → 4642 | Earlier positive Candidate run with synthetic PUBLIC Tenant B point | PASS | Retrieval child returned one tenant-matched PUBLIC result; Candidate attached the sanitized PUBLIC record, kept original event internally, and recorded customer_context_forwarded_to_gemini=false. |
| 4653 | Blocked Business Config synthetic fixture | PASS | IF false branch bypassed Retrieval; output status=skipped, reason=business_config_blocked, retrieval_performed=false; original event was preserved. |

The regex correction is saved in the Candidate. The synthetic fixture is restored to:
status="synthetic_inline_config_fallback", source="synthetic_test_fixture", blocked=false.

### 9.3 Direct integration applied to the main lifecycle parent

The main parent was updated directly, avoiding the unsupported/unreliable parent → Candidate → Retrieval nested sub-workflow pattern.

Current intended path:

Resolve Business Config Version and Source
→ Build Privacy-Safe Business Knowledge Query
→ IF Business Config Eligible for PUBLIC Retrieval?

- True: Execute Workflow — Retrieve PUBLIC Business Knowledge → Verify and Attach PUBLIC Knowledge to Lifecycle Context
- False: Attach PUBLIC Knowledge Skipped Metadata

Both branches join:
Resolve Current Contact Permission (PII-Isolated)
→ the existing Build Lifecycle Run Manifest and the remaining lifecycle flow.

Five nodes were copied into the parent and wired directly. The existing Contact Permission node was moved on the canvas, but its function and its downstream connection remain. A new valid visual group was added:
PUBLIC Business Knowledge Retrieval Gate
with the five new nodes plus the common Contact Permission exit. The previous group became invalid after re-wiring because it had multiple external entries/exits and was removed by n8n; the replacement group was saved and read back successfully.

Current main parent:
- ID: 4WbjLyw6AWo229Ym
- Node count: 473 (was 468 before integration)
- Inactive; not published/activated
- Direct Retrieval node targets the existing read-only child 83sE08vRyxU28A8n
- No SMS sender or HTTP delivery path was connected by this change

### 9.4 Main parent positive integration run

Execution 4654 ran the existing Manual Test Trigger — Business Config Registry Positive on the inactive parent in manual mode.

Result: PASS (49 nodes executed; final verifier Verify Config Registry Test Cleanup succeeded).

Observed evidence:
- Synthetic registry record resolved as registry_config_resolved, version registry-test-v1, blocked=false.
- New Query Builder and IF branch ran.
- The direct parent Retrieval node invoked the existing read-only Retrieval child successfully.
- Retrieval returned privacy_scope="PUBLIC_ONLY", the expected query embedding profile gemini-embedding-001:RETRIEVAL_DOCUMENT:3072:v1, and no matching documents for this specific TEST Business_ID (result_count=0). This is an empty retrieval result, not a retrieval execution failure.
- The output carried audit customer_context_forwarded_to_gemini=false, retrieval_performed=true, and excluded-input-field count 11.
- PII-isolated Contact Permission subworkflow returned synthetic_inline_fallback, verified=true.
- The existing lifecycle plan continued. One synthetic queue action was inserted and read back; it was then deleted by exact Action_Candidate_ID and read back with zero leftovers.
- The synthetic Business Config Registry row was deleted and its cleanup verifier passed.
- Delivery remained not_sent; no SMS/provider send node was reached.

This establishes the direct main-parent → Retrieval call and continuation into the existing lifecycle flow under the valid synthetic registry case.

### 9.5 Main parent blocked-config branch diagnostic

Execution 4657 exercised the same parent trigger with the synthetic registry fixture temporarily set to Enabled=false.

The branch behavior itself was correct:
- Resolver returned blocked_invalid_registry_config, blocked=true, error business_config_registry_disabled.
- Query Builder returned retrieval_eligible=false, reason blocked_invalid_registry_config.
- IF false branch executed Attach PUBLIC Knowledge Skipped Metadata.
- Output set phase4_business_knowledge.status="skipped", reason blocked_invalid_registry_config, and audit retrieval_performed=false.
- Contact Permission ran successfully after the Skip branch.
- Final lifecycle output showed queue persistence not_applicable; no queue action was inserted.
- The synthetic registry row delete succeeded and read-back returned no matching row.

The overall execution status is ERROR, not PASS, because the legacy final node Verify Config Registry Test Cleanup is hard-coded for the positive scenario and asserts that the final config resolution must be registry_config_resolved. It therefore raised valid_registry_config_blocked after the intended negative branch had already completed. This is a test-harness expectation mismatch; it does not invalidate the observed skip-branch execution, but the full negative parent run has not yet earned a green end-to-end acceptance status.

After the run, the registry fixture Code node was restored to Enabled=true and the update validated and saved. Cleanup was confirmed by the successful empty read-back. No fixture row remains.

### 9.6 Current acceptance ledger and remaining work

| Area | Status |
|---|---|
| Candidate positive query/retrieval/guard | PASS |
| Candidate blocked-config skip | PASS |
| Candidate prior positive result containing one PUBLIC document | PASS (execution 4641 → 4642) |
| Main parent direct positive retrieval integration | PASS (execution 4654; empty result for test tenant) |
| Main parent blocked-config branch behavior | Proven by execution 4657, but not full PASS because positive-only cleanup verifier failed |
| Main parent blocked-config full green regression | 1 remaining acceptance test, requiring a negative-aware final verifier or isolated negative-specific verifier |

No extra Qdrant points were inserted during these latest parent runs. The positive parent test's one queue row and registry fixture were deleted and read back. The blocked parent test's registry row was deleted and read back. No SMS was sent. Candidate and parent remain inactive/unpublished.

### 9.7 Current scope and preserved limitations

- Main parent: 473 nodes, inactive.
- Candidate: 8 nodes, inactive.
- Retrieval child: unchanged, inactive.
- Main Business Knowledge indexer: unchanged, inactive.
- Qdrant collection remains read-only during these latest tests; no new point writes.
- The existing global Phase 1-only owner override in NEXT_ACTION.md and CURRENT_STATE.md remains untouched. This report records the separately user-directed Phase 4 work only.
- The eight unresolved SMS.ir provider gates listed in section 6 remain outstanding. Nothing in this integration work constitutes production SMS readiness.


## 10. Negative parent acceptance completed — scenario-aware verifier (2026-11-08)

This section supersedes the remaining-work statement in section 9.6. The blocked-config main-parent regression now has a green end-to-end acceptance run.

### 10.1 Verifier correction

The old Verify Config Registry Test Cleanup node was hard-coded to require registry_config_resolved, so it could only validate the enabled fixture. It was revised to derive the expected resolver outcome from the synthetic fixture's Enabled flag:

- Enabled=true → expect registry_config_resolved; reject pending_business_config.
- Enabled=false → expect blocked_invalid_registry_config; require pending_business_config.
- Both cases require exact synthetic registry-row cleanup (zero leftovers) and delivery_status=not_sent.

The node configuration passed validate_node_config before saving. This is a test-harness correction only; no production business logic, routing or dispatch node was changed.

### 10.2 End-to-end blocked-config parent acceptance

Execution 4659: **PASS**, status success, 35 nodes executed, final node Verify Config Registry Test Cleanup.

Evidence:
- Temporary synthetic registry fixture had Enabled=false.
- Resolver returned blocked_invalid_registry_config with business_config_registry_disabled.
- Query Builder set retrieval_eligible=false and skip_reason=blocked_invalid_registry_config.
- IF false branch executed Attach PUBLIC Knowledge Skipped Metadata; Retrieval node did not execute.
- Output phase4_business_knowledge.status=skipped, reason=blocked_invalid_registry_config, result_count=0; audit retrieval_performed=false and customer_context_forwarded_to_gemini=false.
- The flow continued into the PII-isolated Contact Permission Resolver successfully.
- Final lifecycle output was pending_business_config / blocked_or_no_action, queue persistence not_applicable, and delivery_status=not_sent.
- The synthetic Business Config Registry row was deleted; read-back returned no matching row.
- The updated verifier returned business_config_registry_test.status=passed, scenario=blocked_disabled_registry_config, leftover_count=0, real_send_performed=false.

After execution 4659, the synthetic fixture builder was restored to Enabled=true and validation plus workflow update succeeded.

### 10.3 Final Phase 4 integration acceptance ledger

| Acceptance case | Execution | Result |
|---|---:|---|
| Candidate eligible path, read-only Retrieval and output guard | 4651 | PASS (empty result set for this cleaned tenant) |
| Candidate blocked config bypasses Retrieval | 4653 | PASS |
| Candidate positive path returns one tenant-matched PUBLIC document | 4641 → 4642 | PASS |
| Main parent enabled registry config; direct Retrieval; lifecycle continuation and exact queue cleanup | 4654 | PASS |
| Main parent blocked registry config; Retrieval bypass; Contact Permission continuation; exact cleanup | 4659 | PASS |

The earlier execution 4657 remains a historical diagnostic run with the old positive-only verifier and is not counted as a pass. It was superseded by the branch-aware verifier and the successful 4659 run.

**Acceptance result: 4/4 current integration branch tests passed (two Candidate branch tests and two main-parent branch tests), plus the earlier positive one-PUBLIC-document retrieval proof.** The initial regex discovery (4650) and obsolete-verifier diagnostic (4657) are not counted as acceptance passes.

### 10.4 Restored final state

- Main parent 4WbjLyw6AWo229Ym: 473 nodes, inactive, draft version at final read-back 1a8c1370-2f16-4172-bf2b-ebc15936b4dd.
- Candidate 1FjYFBA7k0IZAZ0Y: 8 nodes, inactive, draft version at final read-back 1a7a1161-1998-4590-8c8e-2dbe544975e4.
- Parent synthetic Business Config Registry fixture restored to Enabled=true.
- PUBLIC Business Knowledge Retrieval Gate group exists and contains the five new stages plus the common Contact Permission exit.
- No workflows were activated or published. No SMS was sent. No new Qdrant point was written.
- The eight SMS.ir production/provider evidence gates remain outstanding; integration acceptance is not production-release approval.



## 11. SMS.ir provider-gate research update (2026-11-08)

### 11.1 Evidence quality and access limitations

The official SMS.ir API documentation host (apidocs.sms.ir) timed out when opened through the research browser. The official status-code help page linked from the SMS.ir .NET SDK (app.sms.ir/developer/help/statusCode) was also inaccessible. The public GitHub repository IPeCompany/SmsPanelV2.DotNet links directly to the SMS.ir REST API document and exposes the supported SDK operations in its README. A separate community-maintained reference (marsxx2/sms-ir-api) explicitly states that it is unofficial and not affiliated with SMS.ir; it is used below only as secondary evidence for request/response details and numeric status-code meanings.

No account-specific API calls were completed in this research pass because the n8n MCP connection returned internal failures on repeated read-only workflow-detail requests. No n8n workflow was modified in this pass. No SMS send or sandbox send was run.

### 11.2 Current API methods visible in the SMS.ir .NET SDK

The SMS.ir-linked .NET SDK README demonstrates these API capabilities:
- Get one sent-message report by MessageId.
- Get today's sent-message report and archived sent-message reports.
- Get incoming-message reports for live, archive and latest.
- Get account credit and the available sender lines.

The same README shows that sent-message reports expose MessageId, LineNumber, Mobile, MessageText, SendDateTime, nullable DeliveryState and nullable DeliveryDateTime. It shows the receive live/archive/latest model with Mobile, receiving line, MessageText and ReceivedDateTime, but does not display ReceiveReturnId in those examples. This is a meaningful discrepancy against the community reference, which lists ReceiveReturnId for latest and archive but omits it in the live schema.

Evidence source:
- SMS.ir-linked official SDK repository/README: https://github.com/IPeCompany/SmsPanelV2.DotNet
- Community API reference (explicitly unofficial): https://github.com/marsxx2/sms-ir-api/blob/main/docs/smsir-full.md
- Community status-code table: https://github.com/marsxx2/sms-ir-api/blob/main/docs/smsir-full.md#6-status-tables

### 11.3 Pattern / template service-reminder gate

The secondary API reference describes POST /v1/send/verify as a template-based request requiring:
- mobile;
- numeric templateId;
- parameters array with named placeholder values;
- each parameter value capped at 25 characters;
- placeholders matched by their parameter names, excluding surrounding # delimiters.

It describes the Verify method as a pre-defined template with dynamic values, not arbitrary free text. The same reference documents the Sandbox default template as ID 123456 with only a #CODE# placeholder; Sandbox responses are simulated and are not stored in provider reports.

The secondary code table gives:
- 113: template not found;
- 114: parameter value exceeds 25 characters;
- 116: required template parameter missing;
- 117: submitted text not approved;
- 119: upgrade plan to use customized templates;
- 124: only OTP SMS currently permitted and submitted template not recognized as OTP.

These numeric meanings are **not yet independently confirmed against an accessible official status-code page**. However, they are consistent with the previously observed sandbox/production-contract diagnostics: 119 was associated by a secondary SDK with an upgrade requirement; 124 was treated as a separate OTP-template restriction.

Decision: do not assume the current account's Verify endpoint can send arbitrary after-sales/service reminders. It can only be considered after SMS.ir confirms that the account's production plan permits a non-OTP service-notification template, that the exact template has been approved, and that the intended sending line/type is eligible. The Sandbox default CODE template is not evidence of service-reminder eligibility.

### 11.4 لغو 11 — user opt-out semantics

A Tasnim report dated 29 Mehr 1402 (21 October 2023), quoting the CRA's communications deputy, states that informational messages sent from service short numbers must include the “لغو 11” suffix. It states that subscribers can send 11 to the same originating short number to stop future service-information messages and send 12 to that same number to re-subscribe.

Source: https://www.tasnimnews.ir/fa/news/1402/07/29/2975399/

Implementation consequence for Phase 4:
- opt-out must be scoped to the recipient and originating sender/line, not treated only as a global SMS.ir blacklist;
- inbound 11 must set a durable service-notification opt-out for the matching sender identity and block future queued/due service messages for that sender;
- inbound 12 may restore only the corresponding service-notification subscription and must be recorded as an explicit re-subscription event;
- a prior consent record must not override a later 11 opt-out;
- do not automatically append “لغو 11” to Verify template text until SMS.ir confirms whether the operator/provider appends it, whether the template itself must contain it, and whether this varies by line/method. Duplicate suffixing is also undesirable.

This report is secondary regulatory-news evidence rather than a direct current CRA circular or SMS.ir implementation specification. The exact current line/method treatment still requires SMS.ir account/support confirmation.

### 11.5 Receive polling and ReceiveReturnId

The secondary reference describes the receive endpoints as follows:
- /v1/receive/latest: each inbound message is retrievable only once and is marked read by retrieval; its example contains ReceiveReturnId.
- /v1/receive/live: today's received messages, including read and unread; the documented response shape does not list ReceiveReturnId.
- /v1/receive/archive: historical received messages, with ReceiveReturnId in the documented schema.

The SMS.ir-linked .NET SDK confirms GetLiveReceivesAsync, GetArchivedReceivesAsync and GetLatestReceivesAsync, but its README examples do not expose ReceiveReturnId on the shared received-message model. The exact current response shape therefore remains unresolved.

Decision: do not build a retrying ingestion process around /v1/receive/latest. Prefer /v1/receive/live for routine polling and /v1/receive/archive for reconciliation, using ReceiveReturnId when returned; until that field is confirmed in live responses, use a deterministic fingerprint over normalized sender mobile, receiving line, received timestamp and raw message content, and retain the original payload securely. Persist the inbound event before advancing any local cursor/watermark. The implementation must tolerate repeated pages and overlapping polling windows without applying the same 11/12 command twice.

### 11.6 Delivery evidence and webhook signature

The SMS.ir-linked SDK supports report polling by MessageId and today's/archive report queries. DeliveryState and DeliveryDateTime are part of the message-report model. The secondary reference maps DeliveryState values 1–8 to delivered, not delivered to handset, delivered to telecom, not delivered to telecom, delivered to operator, failed, blacklist and unknown. This mapping remains secondary evidence and must be confirmed with an actual SMS.ir report or accessible official documentation before it can drive business state.

Decision: prefer authenticated GET report polling keyed by stored provider MessageId as the initial SMS.ir delivery adapter. An API acceptance response or MessageId must never be treated as handset delivery. Only a verified delivery report should transition a message attempt to delivered. The accessible SMS.ir-linked SDK documentation describes polling; it does not provide a provider-signed callback contract. Therefore a provider webhook/callback is not a release dependency for the first integration and must not be trusted without a verified signature/authentication contract. The general Phase 4 delivery-receipt workflow can remain provider-neutral, but SMS.ir's initial adapter should not assume signed push notifications exist.

### 11.7 Sender-line eligibility

The SMS.ir-linked SDK exposes GetLinesAsync, and the API reference documents GET /v1/line as the list of lines available for sending. The secondary error table maps status 101 to an invalid sending line. Prior account diagnostics returned line numbers 10002155613464 and 30004505000017, but earlier Bulk/LikeToLike test attempts using configured values returned status 101.

Decision: sender selection must be based on a fresh, authenticated GET /v1/line result and then separately verified for the selected send method and message type. A line's presence in the account list is not by itself evidence that it is approved for Verify, Bulk or service-notification traffic. Never retry a 101 with arbitrary line substitutions.

### 11.8 Revised SMS.ir gate ledger

| Gate | Current finding | Status |
|---|---|---|
| 1. Service-reminder template eligibility | Verify requires pre-approved template + named parameters; account plan and non-OTP service-message entitlement not proven | OPEN |
| 2. لغو 11 suffix and opt-out behavior | Regulatory service-notification opt-out semantics identified; SMS.ir automatic suffix handling and per-line implementation unverified | PARTIAL / OPEN |
| 3. Inbound ReceiveReturnId | Latest/archive documented with ID in secondary reference; live payload/official SDK field discrepancy remains | PARTIAL / OPEN |
| 4. MessageId delivery reporting | Official SDK documents report-by-MessageId and live/archive polling methods; actual account report behavior not tested | PARTIAL |
| 5. Delivery callback signature/auth | No signed push contract found in the accessible SMS.ir-linked SDK/API references; choose polling for initial adapter | CLOSED BY DESIGN for initial polling adapter; do not build unverified callback trust |
| 6. Sender-line eligibility | GET /v1/line method exists; previous line attempts returned 101; per-method line eligibility not confirmed | PARTIAL / OPEN |
| 7. Production plan/template entitlement | Secondary codes 119 and 124 point to plan/pattern category restrictions; current account entitlement not proven | OPEN |
| 8. Status 124 exact handling | Secondary reference says OTP-only / non-OTP template not recognized; not yet validated against current account | PARTIAL / OPEN |

### 11.9 Next bounded work

1. Restore n8n MCP read access and inspect the existing SMS.ir Verify diagnostic workflow before any changes.
2. Run only authenticated read-only GET checks using the existing credential: /v1/credit, /v1/line, and — only if the returned synthetic/historical MessageId exists — GET /v1/send/{messageId}. Mask recipient/message data in evidence.
3. Inspect the existing sandbox Verify response and workflow input contract without invoking another send. Sandbox remains limited to simulation and the default OTP pattern unless the panel shows otherwise.
4. Prepare an exact support request for SMS.ir asking them to confirm production eligibility of a service-reminder pattern, plan entitlement, whether suffix لغو 11 is automatically appended on the selected line/method, the exact 11/12 inbound behavior, ReceiveReturnId schema for /receive/live, and official report/delivery-state semantics.
5. Keep the Phase 4 provider sender disconnected and all workflows inactive until the provider-specific contract is proven.

No SMS was sent in this research update. No n8n workflow, credential, line, template or contact permission was changed.


## 12. SMS.ir live read-only account verification (2026-11-08)

### 12.1 Safe diagnostic workflow state

The existing diagnostic workflow `SMS.ir — Sandbox API Diagnostics` (ID `XHP7v96Yap1klDGw`) was changed into a read-only diagnostic path:

- Draft version at final read-back: `c4cf64b5-639b-4684-a7f9-cd04578dee32`.
- 14 nodes; workflow remains inactive/unpublished.
- The Sandbox Verify POST node is disabled and has no incoming connection. The positive account-preflight branch terminates at `IF Both account checks passed`; it cannot flow into the Verify/summary branch.
- A GET-only report lookup node was added for historical MessageID `89545112`, reusing the existing `sms.ir api sandbox` credential.
- Workflow execution-data retention is now set to `saveDataSuccessExecution=none`, `saveDataErrorExecution=none`, and `saveExecutionProgress=false`. Future runs retain metadata only, not response payloads.

The first diagnostic execution, **4661**, is not an acceptance pass. A disabled n8n node passes its input through, so the disabled POST node appeared in run data and the old downstream Set node incorrectly generated `accepted_by_sandbox` from the GET payload. No HTTP POST request was made, but the output label was misleading. The positive connection was removed before the next run.

### 12.2 Account GET evidence

| Execution | Request | HTTP / API result | Observed result |
|---|---|---|---|
| 4662 | GET `/v1/credit` | 200 / status 1 | Provider credit value: `165.3` |
| 4662 | GET `/v1/line` | 200 / status 1 | Lines returned: `10002155613464`, `30004505000017` |
| 4663 | GET `/v1/send/89545112` | 200 / status 1 | A report record was returned; MessageID, line, cost, DeliveryState and DeliveryDateTime fields were present. |

Execution **4662** is the clean GET-only preflight acceptance: both account reads succeeded and the last executed node was `IF Both account checks passed`. The POST node and all downstream Verify-result nodes were not executed.

The historical report returned for MessageID `89545112` contains an older SendDateTime of `2021-08-11T12:07:06Z`, a populated DeliveryDateTime and raw DeliveryState `1`. The recipient number and message text are intentionally omitted from this project record. This proves that authenticated report lookup works for this historical ID; it does **not** prove that this ID was generated by the current Sandbox run, that the same correlation works for a current Production send, or that DeliveryState `1` means handset delivery. The exact DeliveryState semantics remain unconfirmed against an accessible official SMS.ir source.

### 12.3 Revised provider-gate interpretation

- **Gate 4 — MessageId delivery reporting:** upgraded from untested/partial to **PARTIAL — account GET report lookup observed with HTTP 200 and a populated historical report**. Current-message correlation and official DeliveryState meanings remain unresolved.
- **Gate 6 — sender-line eligibility:** **PARTIAL — GET /v1/line is confirmed live for this account and returns two lines**. Eligibility of either line for Verify, Bulk, LikeToLike, and non-OTP service notifications remains unproven.
- **Gate 1 — service-reminder template eligibility:** OPEN.
- **Gate 2 — لغو 11 suffix and opt-out implementation:** PARTIAL / OPEN.
- **Gate 3 — inbound ReceiveReturnId schema:** PARTIAL / OPEN.
- **Gate 5 — signed callback authentication:** CLOSED BY DESIGN for the initial polling adapter only; this is not evidence that a provider callback signature exists.
- **Gate 7 — production plan/template entitlement:** OPEN.
- **Gate 8 — status 124 semantics:** PARTIAL / OPEN.

No request was made to `/v1/receive/live` because its response may contain real recipient numbers and message text; that payload should not be persisted until a safe data-minimization path is designed. No Verify POST, Sandbox send, Production send or real SMS was executed. No credential, sender line, contact permission, parent Phase 4 workflow or customer record was changed.

### 12.4 Execution-data retention caveat and owner action

Execution **4663** contains the unredacted provider report response in n8n execution history. The available n8n MCP actions in this session did not expose an execution-delete operation, so the record could not be deleted through the connector. The diagnostic workflow has now been configured not to retain execution payloads for future success or failure runs, but that setting does not retroactively remove execution 4663.

**Owner task:** delete execution **4663** from the n8n execution history for `SMS.ir — Sandbox API Diagnostics`. Do not share or export its raw response. All future report-lookups should use the metadata-only workflow retention setting unless a separate approved secure storage path is established.

The Main Phase 4 parent `4WbjLyw6AWo229Ym` remains at 473 nodes, inactive, version `1a8c1370-2f16-4172-bf2b-ebc15936b4dd`. No lifecycle workflow was modified in this pass.


## 13. SMS.ir support escalation and execution-record cleanup (2026-11-08)

### 13.1 Mailbox audit

Reviewed the existing Gmail conversation addressed to `info@sms.ir`:
- Original technical/regulatory request sent 2026-11-01.
- Two supplemental follow-ups sent later the same day.
- All three messages belong to the same thread.
- The thread contained only the three outbound messages; no inbound SMS.ir support response was present.
- Additional Gmail searches for messages from `sms.ir` and `info@sms.ir` returned no matching inbound threads. The latest mailbox search also did not surface an SMS.ir reply for the period after 2026-10-25.

Conclusion: as of this check on 2026-11-08, there was no recorded email response to the earlier questions. This is evidence about the connected Gmail mailbox only; it does not establish whether SMS.ir has a separate ticket or in-panel conversation.

### 13.2 Escalation sent

A reply was successfully sent in the existing thread to `info@sms.ir` on 2026-11-08 (Gmail message ID `1a1bc7d78b274382`; thread `1a195a4cb75892a4`). The follow-up:
- explicitly notes that the 2026-11-01 requests remain unanswered;
- asks SMS.ir to confirm receipt and escalation to the Web Service/API and, where needed, line/regulatory teams;
- requests a ticket/reference number and current status;
- prioritizes seven operational questions, asking first for answers to the four release-blocking topics: service-reminder/non-OTP eligibility, plan/template entitlement and error 119, sender-line / Sandbox 101 behavior, and the `لغو 11` suffix/opt-out behavior;
- also requests the inbound-receive contract, official DeliveryState semantics and status-code meanings;
- asks for a technical specialist or direct contact path;
- states that no Production SMS path will be enabled until these matters are clarified.

The email send operation returned a message ID and the existing thread ID, confirming the reply was submitted. This does not mean SMS.ir has read or answered it.

### 13.3 Public escalation route

The official SMS.ir Telegram channel search result lists the contact number `0212853` and the support bot `@XMA_SMSir_bot`. This is recorded as an alternative escalation route only; no phone call or Telegram message was placed in this pass.

Source: https://t.me/SMSir_official

### 13.4 Execution 4663 cleanup — completed by owner

The owner confirmed that execution `4663` was deleted from the n8n execution history. The reason for deletion was data minimization: the raw historical report response contained a recipient mobile number and message text. Deletion was **not** required for workflow correctness, did not change any workflow, test acceptance, credential, delivery state, or Phase 4 business logic. It removed the sensitive raw response from the execution history. The diagnostic workflow's metadata-only execution retention setting remains in place for future runs.

### 13.5 Current status and next gate

- Email follow-up submitted successfully; awaiting a provider response.
- No reply has yet been received or verified.
- Do not send another duplicate email until a reasonable response window passes or a new reply arrives.
- If no response is received, use the official SMS.ir support bot / phone channel above to request a ticket number and ask for the API/line specialist; record the outcome before any Production integration decision.
- The seven unresolved/partial provider gates remain open. No additional send tests are justified while the main blocker is provider clarification.

No SMS API send operation, Sandbox Verify request, Production send, phone call, or Telegram message was performed during this follow-up. No Phase 4 parent workflow, sender path, credentials, data, or customer record was changed.


## 14. SMS.ir Production credential live read-only verification (2026-11-08)

### 14.1 Credential discovery and isolation

The existing n8n credential was found by exact name:
- Name: `SMS.ir API Production`
- Type: `httpHeaderAuth`
- Credential ID: `DrCLVAK24iMwUJjM`
- Permission includes `credential:use`.
- The secret value was not retrieved or exposed.

A separate workflow was created in the personal project `Eren work <eren7work@gmail.com>`:
- Name: `SMS.ir — Production Read-only Diagnostics`
- Workflow ID: `krrvAmVY8jPOThVa`
- URL: https://desktop-60tp8ff.tail10f800.ts.net/workflow/krrvAmVY8jPOThVa
- Five nodes: one manual trigger, two HTTP GET nodes, and two sanitizing Set nodes.
- Two HTTP nodes explicitly reference the existing `SMS.ir API Production` credential.
- Two separate node groups identify the credit and sender-line checks.
- No POST, Verify, Bulk, LikeToLike, receive, message content, or send/report mutation endpoint is present.
- Workflow remains inactive/unpublished.

An initial create-time auto-assignment omission was detected before any execution. Both credential references were then explicitly assigned with n8n's `setNodeCredential` operation, and the full workflow was read back to confirm the exact credential ID/name on both HTTP nodes.

### 14.2 Live Production test evidence

Manual execution **4666** completed with status **success** on 2026-11-08:
- GET `/v1/credit`: HTTP 200, provider status 1, message "موفق", returned `data=10`.
- GET `/v1/line`: HTTP 200, provider status 1, message "موفق", returned exactly one sender line. The full line ID is kept out of this project report; its masked display is `50003••••531`.
- The sanitized result nodes independently evaluated `authenticated=true` for both checks.
- Response headers showed `x-rate-limit-remaining=19999` and a reset timestamp of `2026-11-08T23:00:00Z` on both requests. This is recorded as observed header data only, not as an interpretation of the provider's contractual rate-limit policy.

This is direct live evidence that the stored Production key is accepted by the credit and line endpoints and that these two read-only API operations work.

### 14.3 What this proves — and what it does not

**Proven:**
- Production credential can authenticate to SMS.ir.
- The Production account credit endpoint is accessible and returned value 10 (the response did not specify a unit in the field).
- The Production line endpoint is accessible and returns one line for the account.
- Production line inventory differs from previous Sandbox output, which returned two line entries.

**Not proven:**
- The returned line is eligible for Verify, Bulk, LikeToLike, or service-notification traffic.
- The account is entitled to non-OTP service reminders or customized Production patterns.
- The `لغو 11` suffix is automatically appended or that 11/12 behavior is enabled for this line/method.
- A real message is accepted, billed, routed or delivered to a handset.
- DeliveryState semantics or inbound receive semantics.

No SMS, Sandbox Verify, POST request, or message send was performed. No customer, contact, purchase, lifecycle parent, or sender workflow was modified. The Phase 4 parent remains outside the Production diagnostic workflow.

### 14.4 Current next work

1. Keep the Production diagnostic workflow manual-only and inactive; reuse it only for additional approved read-only checks.
2. Compare the actual Production line ID/type from the user's SMS.ir panel with the API result if needed, without assuming capability from inventory alone.
3. Continue designing the provider-neutral message lifecycle and consent/opt-out safety boundaries.
4. Await provider confirmation for non-OTP service template eligibility, required plan, and per-line/method behavior before any send test.
5. No Production send should be attempted until its exact template, intended recipient, content, cost and line are known and the user gives explicit approval.

The diagnostic workflow's success execution stores account preflight response data (credit and sender-line inventory); the line ID is shown masked in this report. No recipient mobile number or message text was requested or returned by these two endpoints.


## 15. Due-worker safety acceptance — expanded synthetic matrix (2026-11-08)

### 15.1 Due action fail-closed matrix

Execution **4667**, triggered through `Manual Test Trigger — Due Worker Safety Matrix`, completed successfully.

Assertions:
- 19 synthetic rows were presented to the classifier; 17 were due and the expected 17 were observed.
- The matrix covered due action baseline, mandatory human review, missing draft, missing consent reference, invalid scheduled timestamp, invalid source provenance, revoked consent, stale permission/contact context, recipient channel mismatch, valid SMS context, valid email context and malformed email destination.
- Every due candidate was required to remain ineligible for sending, with `real_send_performed=false` and `Delivery_Status=not_sent`.
- The future-only row was retained and the already-delivered/non-queued row was ignored.
- No queue mutation, contact lookup, provider request or message send occurred in this isolated fixture branch.

Final verifier: `worker_gate_test.status=passed`, observed_due_count=17, expected_due_count=17, errors=[].

### 15.2 Future-only / no-due scan

Execution **4668**, triggered through `Manual Test Trigger — Due Worker Future-Only Scan`, completed successfully.

Assertions:
- Two synthetic rows scanned.
- Zero due actions.
- One future queued action retained.
- One already-delivered/non-queued action ignored.
- No queue mutation and no send.

Final verifier: `synthetic_no_due_test.status=passed`, errors=[].

These are separate unit-level synthetic proofs; neither activated the scheduler or touched persistent queue records.

## 16. Main-parent end-to-end dispatch dry-run — synthetic only (2026-11-08)

### 16.1 Exact test fixture

Before setup, the Phase 4 operational tables were read and confirmed empty: Follow-up Action Queue, Message Attempts, Delivery Receipts, Contact Permissions and Business Config Registry all had zero rows.

One synthetic due action was inserted for `Business_ID=TEST-LIVE-DUE-DISPATCH`, with exactly one matching:
- Follow-up queue action and provenance row;
- granted, verified, unexpired synthetic SMS contact permission and fake test destination;
- enabled/verified synthetic Business Config containing SMS.ir provider metadata but explicitly retaining `dispatch_enabled=false`, `live_send_enabled=false`, `non_otp_service_template_approved=false`, and `line_method_eligibility_verified=false`.

No real recipient, customer record, purchase record, business profile, API key, live line identifier or real message content was used.

### 16.2 Actual parent-path run

Execution **4669** invoked the actual parent `4WbjLyw6AWo229Ym` Schedule Trigger in manual mode. The parent itself remained inactive.

All of these stages succeeded on the same real parent path:
1. Read the synthetic pending queue row.
2. Read the matching Business Config Registry row.
3. Resolve current contact permission through the dedicated PII-isolated Contact Permission Resolver.
4. Attach the current contact and config snapshot.
5. Classify the due action.
6. Acquire the conditional dispatch claim and verify exact claim-token readback.
7. Re-resolve contact permission immediately before dispatch.
8. Pass the pre-send consent/recipient validation for the synthetic granted permission.
9. Persist the operational Message Attempt before any provider request and verify it by exact read-back.
10. Finalize using the explicit `no_sender_finalization_only` mode.
11. Mark the Attempt blocked before send, release the queue claim, and verify both records by read-back.

The final checks were exact:
- `eligible_to_send=false`
- `eligible_for_no_send_finalization=true`
- `pre_send_gate.eligible=true`, terminal mode `no_sender_finalization_only`
- Attempt: `verified_no_send`, `Attempt_Status=blocked_before_send`
- Queue: `verified_fail_closed`, `Action_Status=blocked_dispatch_dependencies_missing`
- `Delivery_Status=not_sent`
- Empty `Request_Started_At`, `Request_Finished_At`, and `Provider_Message_ID`
- `real_send_performed=false`

The no-send reasons remained explicit: sender identity missing, no n8n sender credential binding on the parent path, credential binding not verified, and no outbound provider sender node configured. The successful dry-run must not be described as a provider-send test or production delivery pass.

### 16.3 Exact cleanup and operational table audit

Execution **4672**, using the pre-existing exact synthetic fixture cleanup path, deleted the queue, contact-permission, Business Config and Attempt rows and verified each deletion.

Final cleanup verifier:
- `status=verified_clean`
- queue_leftovers=0
- contact_leftovers=0
- config_leftovers=0
- attempt_leftovers=0
- errors=[]

A separate post-cleanup table read confirmed all five operational tables were empty again:
- Phase4_Followup_Action_Queue: 0
- Phase4_Message_Attempts: 0
- Phase4_Delivery_Receipts: 0
- Phase4_Contact_Permissions: 0
- Phase4_Business_Config_Registry: 0

No synthetic fixture remains. No real data was touched and no SMS API request was made during executions 4667–4672.

## 17. Production boundary metadata and diagnostic retention (2026-11-08)

### 17.1 Parent boundary evidence refreshed

The disconnected informational Set node in the main parent was renamed:
`SMS.ir — Phase 4 Outbound Boundary (Production Read-only / Send Locked)`.

Its metadata now reflects:
- Production credential read-only preflight passed in execution 4666: GET credit and GET line returned HTTP 200 / API status 1.
- Observed account credit data=10 (the response field did not specify a unit).
- One Production sender line was returned, displayed only as `50003••••531` in this report.
- Method/line eligibility remains not verified.
- Non-OTP service template entitlement and `لغو 11` behavior remain pending SMS.ir confirmation.
- Dispatch and live-send remain explicitly false.
- Connection remains read-only verified, sender disconnected, Production locked pending provider eligibility and explicit approval.

The node has **no incoming or outgoing connections**. It is metadata only and does not participate in execution. The parent remains 473 nodes and inactive; the metadata edit did not add or connect any provider sender node. Final parent draft version after this metadata update: `f865b37f-7f0a-462c-a3e1-7310eaaa3388`.

### 17.2 Production diagnostic retention tightened

The separate `SMS.ir — Production Read-only Diagnostics` workflow remains five nodes and inactive. Its success and error execution payload retention are now both `none`, with progress saving disabled; manual execution metadata remains available. This avoids persisting raw account response payloads, including full sender-line identifiers, in future diagnostic runs. The existing historical execution 4666 was not deleted by this setting.

### 17.3 Acceptance tally and remaining production gate

Additional Phase 4 work in this cycle:
- 2/2 Production account GET checks succeeded (credit and line).
- 2/2 synthetic due-worker behavior tests passed (4667, 4668).
- 1/1 actual main-parent no-send dry-run passed (4669).
- 1/1 exact synthetic cleanup and read-back passed (4672).
- All operational tables returned to zero rows.
- No workflow was published or activated, no real SMS or HTTP POST was sent, and the Phase 4 parent has no outbound sender node.

The current critical production blocker remains the provider-specific authorization/contract, not the internal queue/consent/no-send pipeline. The seven SMS.ir account/provider gates already listed in section 11.8 remain open or partial. The next useful engineering step is a full negative-path main-parent acceptance using a revoked/expired contact permission, followed by provider confirmation before implementing any live sender adapter. Do not repeat the successful positive no-send scenario unless its implementation changes.


## 18. Main-parent opt-out / revoked-consent negative-path acceptance (2026-11-08)

### 18.1 Synthetic revoked-consent fixture

The same exact isolated synthetic test identities were recreated after the prior dry-run cleanup:
- one due queue action under `TEST-LIVE-DUE-DISPATCH`;
- one verified synthetic contact-permission row with `Opt_Out=true`;
- one matching valid synthetic Business Config row.
- The row still had a granted consent-status field to ensure that the explicit `Opt_Out=true` flag itself is sufficient to block the action.

The synthetic fixture used only the fake recipient and synthetic source identities. The Production SMS.ir credential and sender line were not referenced.

### 18.2 Actual parent negative-path execution

Execution **4673** invoked the actual parent Schedule Trigger in manual mode and completed successfully. The PII-isolated Contact Permission Resolver returned a blocked current permission context. The parent classifier produced:
- `target_action_status=blocked_current_contact_context_invalid`;
- `eligible_to_claim=false`;
- `current_contact_context_status=invalid`;
- explicit reason `current_opt_out_or_suppression_active`, along with current-contact lookup/recipient verification failures.

The false branch of `IF Live Dispatch Preflight Verified?` updated the queue row to `blocked_current_contact_context_invalid`; its exact read-back passed. The final worker result was:
- `worker_status=due_actions_safely_blocked`;
- due_action_count=1;
- readback_count=1;
- blocked_action_candidate_ids contained the exact synthetic action;
- verification_errors=[] and `real_send_performed=false`.

Before cleanup, a separate table read confirmed:
- queue row count=1 and status `blocked_current_contact_context_invalid`;
- Message Attempts count=0;
- Delivery Receipts count=0.
The path never reached claim acquisition, Attempt creation, or any provider sender node.

### 18.3 Cleanup and final table state

Execution **4675** used the exact synthetic cleanup workflow and completed successfully:
- queue, contact-permission, Business Config and Attempt exact deletes each succeeded;
- `Verify Interrupted Synthetic Due Fixture Cleanup` returned `verified_clean`;
- queue_leftovers=0, contact_leftovers=0, config_leftovers=0, attempt_leftovers=0, errors=[].

A final independent read of all five Phase 4 operational tables confirmed:
- Follow-up Action Queue: 0 rows
- Message Attempts: 0 rows
- Delivery Receipts: 0 rows
- Contact Permissions: 0 rows
- Business Config Registry: 0 rows

No synthetic fixture remains.

### 18.4 Updated safety acceptance tally

The main-parent dry-run acceptance now has:
- **Positive no-send path:** execution 4669 — passed through claim, fresh permission recheck, pre-send gate, persisted Attempt, no-sender finalization and queue/attempt read-backs; no provider request.
- **Revoked/opt-out negative path:** execution 4673 — blocked before claim; exact queue read-back passed; zero Attempts and zero Receipts.
- **Future-only/no-due path:** execution 4668 — passed; no queue mutation.
- **Due-worker safety matrix:** execution 4667 — passed, 17 expected/observed due candidates, all non-send.
- **Cleanup after positive path:** execution 4672 — exact cleanup verified.
- **Cleanup after opt-out path:** execution 4675 — exact cleanup verified.

Current parent draft is still inactive, 473 nodes, version `f865b37f-7f0a-462c-a3e1-7310eaaa3388`. The Production metadata boundary remains disconnected with both dispatch flags false. The Production read-only diagnostic workflow is inactive and retains no success/error payloads for future executions.

These are internal/synthetic acceptance passes, **not** real customer or SMS field tests. Real-world pilot remains blocked by the outstanding SMS.ir service-message/template/line/opt-out/provider-report gates and by the absence of a configured, approved outbound sender. No real SMS or HTTP POST was performed.


## 19. Provider method-selection and regulatory constraint review (2026-11-08)

### 19.1 Distinguish the two SMS.ir transport families

A fresh review of the accessible non-official SMS.ir Panel V2 API reference indicates a material difference between the two likely send families:

- `POST /v1/send/bulk` and `POST /v1/send/likeToLike` are described as ordinary text dispatch using an account sender line and recipient list(s). The same non-official reference warns that if the line is not activated/classified as a service line, messages to recipients who have blocked promotional SMS may not be delivered.
- `POST /v1/send/verify` is described as a parameterized, pre-approved template method. The guide describes it as suitable for verification/confirmation codes and certain high-priority transactional contexts; examples include purchase invoice-type messages. This description does **not** establish that every post-purchase reminder, maintenance reminder, availability notification or marketing-adjacent lifecycle message is approved for the endpoint.

Sources:
- Non-official, explicitly independent guide (not affiliated with SMS.ir): https://github.com/marsxx2/sms-ir-api/blob/main/docs/smsir-full.md
- Independent Panel V2 API notes cross-checking a Postman collection: https://github.com/ali-toghiani/sms-ir-mcp/blob/main/docs/API.md

These sources are secondary technical evidence, not current provider approval or a replacement for SMS.ir's official account-specific confirmation. The provider's official API documentation host and developer status-code page remained inaccessible during this pass.

### 19.2 Regulatory permission and opt-out

A report dated 28 May 2025 reproduces comments by the deputy head of the CRA consumer-protection directorate referring to Resolution 270-3:
- bulk advertising, information and value-added messages may not be sent without obtaining the subscriber's prior permission;
- service-information messages from service shortcodes must include `لغو ۱۱`;
- sending `11` to the same originating shortcode stops further service-information messages;
- sending `12` to that same shortcode can re-enable service-information subscription.

Source: Didban Iran, 2025-05-28, https://www.didbaniran.ir/بخش-اقتصادی-4/222351-ارسال-پیامک-تبلیغاتی-و-اطلاع‌رسانی-بدون-اجازه-ممنوع-است
This is a secondary report quoting a CRA official, not the original resolution text. It is useful supporting evidence but the provider must still confirm its actual line/method handling and current implementation.

Implementation consequences for Phase 4:
1. Keep consent as an explicit source-backed permission record; no provider route may infer permission from possession of a phone number or past purchase.
2. Treat an inbound `11` as a hard opt-out for the originating service shortcode/subscription. It must override an earlier grant.
3. Do not treat a `12` reply as sufficient on its own unless the source/line context and a valid customer resubscription event can be linked and recorded.
4. Keep opt-out state channel- and originating-line/service-scope-aware in the provider adapter; the generic internal suppression gate remains fail closed.
5. Ensure any legally required opt-out suffix is appended exactly once and included in the provider-approved template/message configuration; do not assume automatic suffix insertion.

### 19.3 Method selection decision for the first pilot

The current pilot candidate should remain **service/transactional-only**, not promotional:
- First preference, pending written SMS.ir approval: the provider's approved service-message path with a verified service sender identity and exact template contract.
- If SMS.ir confirms `verify` is the approved service-notification method for the precise reminder use case, implement a strict template/parameter renderer and validate every parameter length and required placeholder before request creation.
- Do not route free-text reminders through `bulk` or `likeToLike` solely because a Production sender number appears in `GET /v1/line`; line presence is not proof of service activation or delivery-method entitlement.
- No Production send is justified by the current read-only GET evidence. Continue to block until the provider confirms the method, line, service classification, suffix behavior, permitted content, plan entitlement and report contract.

### 19.4 Provider mailbox status rechecked

On 2026-11-08, Gmail was rechecked:
- The existing thread `1a195a4cb75892a4` contains four outbound messages, including the follow-up sent on 2026-11-08.
- No SMS.ir inbound reply was returned by a recent inbound-only search.
- No duplicate follow-up was sent in this pass; the most recent escalation had only been sent earlier on 2026-11-08.

This mailbox check does not establish whether a separate in-panel ticket exists.

### 19.5 Next bounded internal acceptance work

Once n8n MCP connectivity is restored:
1. Run the actual parent due-worker path with a synthetic contact permission whose `Valid_Until` is in the past (and otherwise previously granted/current), and prove it blocks before claim/Attempt.
2. Run the same test with two active contact-permission rows for the same Business_ID/Customer_ID/Channel; prove ambiguity fails closed.
3. Reuse exact cleanup and confirm all five operational tables return to zero.
4. Do not repeat already-passed positive no-send or explicit Opt_Out tests unless relevant logic changes.

Current n8n MCP access timed out twice on the second read attempt in this pass. No n8n workflow, table, credential or execution was changed after those timeouts. The only new work in this pass was read-only research and this report update.

## 20. Additional third-party implementation evidence and pilot method boundary (2026-11-08)

A recent third-party implementation example dated 19 Mehr 1405 (11 October 2026) describes sending a WooCommerce order confirmation through SMS.ir using an approved template and variables, over a service line. This is useful evidence that at least one implementer uses the template-based service path for a narrowly scoped purchase confirmation; it is **not** provider confirmation that arbitrary lifecycle reminders or every account can use the same route.

Source: Anjir Auto, https://anjirauto.com/blog/پیامک-تأیید-سفارش-ووکامرس-sms-ir

A separate integration provider's current documentation describes a distinction between template-based SMS.ir service messaging and free-text campaign/automation paths, and notes that service-line activation/approval is handled by the provider/regulatory/operator process. This is secondary provider-integration evidence only:
https://hodhodhub.app/integrations/smsir

### Decision for Phase 4 message classes

Do not collapse every lifecycle notification into one SMS method.

| Phase 4 message class | Potential route | Release condition |
|---|---|---|
| Immediate purchase/order confirmation | Approved Verify/template route is a plausible candidate | SMS.ir confirms exact template category, eligible sender line and production plan |
| Appointment/service reminder with fixed wording and a few dynamic fields | Approved service template may be a candidate | SMS.ir explicitly approves this reminder class and its placeholders; opt-out handling confirmed |
| Long or free-form post-purchase advisory / availability message | Bulk/LikeToLike only if the sender line and content are approved for this traffic | Confirm service-line classification, recipient blocking behavior and required opt-out suffix; otherwise do not send |
| Promotional/cross-sell message | Outside the first Phase 4 release | Separate opt-in and regulatory approval; never infer from post-purchase permission |

A row returned by GET /v1/line identifies a line available to the API, but does not expose enough evidence to classify it as a service/transactional line or to prove eligibility for each sending method. Therefore the only safe current state for the returned Production line is `available_in_account; service_classification_unverified`.

The first real-world pilot must use a narrow, provider-approved transactional template and a specifically authorized test recipient. It must not begin with arbitrary customer reminders or free-text bulk dispatch.

This decision narrows the provider confirmation request: the first question to SMS.ir should be whether the exact intended purchase confirmation/service-reminder templates can be sent by POST /v1/send/verify under the current Production account and its one returned line, with the mandated opt-out suffix handled correctly. Only after that answer should other lifecycle message classes be evaluated.

## 21. Provider-neutral message-template contract and first-message readiness (2026-11-08)

### 21.1 Design principle

Do not embed customer-facing copy in the lifecycle classifier, queue worker, provider adapter, or LLM system prompt. The lifecycle engine emits an approved internal message intent; a separate business-owned template registry resolves the exact approved content contract for that event, channel, locale and provider.

The internal contract is provider-neutral. Provider-specific identifiers, parameter rules, sender identity, opt-out suffix handling and approval states belong to the provider adapter/configuration layer. This prevents SMS.ir-specific assumptions from leaking into other channels or providers.

### 21.2 Proposed registry record

Proposed logical record (not yet created as an n8n Data Table):

| Field | Purpose |
|---|---|
| Message_Template_Key | Stable internal identifier for a business message class and version |
| Business_ID | Business/tenant owner; never infer from a global default |
| Message_Class | Narrow purpose, e.g. purchase_confirmation, appointment_reminder, maintenance_reminder, availability_notice, feedback_request |
| Trigger_Event_Type | Event or lifecycle rule allowed to select this message |
| Channel | sms, email, WhatsApp, etc. |
| Locale | Language/locale selected for this customer/business |
| Content_Mode | approved_provider_template or controlled_free_text |
| Provider_Name / Provider_Environment | Adapter and environment binding |
| Provider_Template_ID / Provider_Template_Version | Provider's immutable template identity/version where supported |
| Approval_Status / Approval_Reference | draft, pending_provider, approved, rejected, expired, with auditable evidence |
| Parameter_Schema_JSON | Named parameter allowlist, type, required flag, max length, formatting and source mapping |
| Opt_Out_Policy_Reference | Provider/line-specific opt-out rule and whether suffix is provider-added or part of approved content |
| Effective_At / Expires_At / Enabled | Time-bounded, explicit activation |
| Source_System / Source_Record_ID / Verified / Verification_Status | Provenance of business/provider approval |
| Config_Version / Updated_At | Versioning and change audit |

Reject ambiguous matches. A template is selectable only when exactly one enabled, effective, verified record matches Business_ID + Message_Class + Trigger_Event_Type + Channel + Locale + Provider Environment. Missing, duplicate, expired, unverified, or provider-rejected configuration fails closed.

### 21.3 Runtime rendering contract

1. Resolve the current business configuration and exactly one matching template record.
2. Verify the template approval status and provider/line/method/environment binding before rendering.
3. Resolve each named parameter from an explicitly mapped, verified source field; do not allow an LLM to invent or add placeholders.
4. Reject unknown parameters, missing required parameters, stale source facts, invalid formatting, over-length values and untrusted HTML/URLs. Do not truncate values silently; require a deterministic safe formatter or block.
5. Persist an immutable rendered-content hash/version and the parameter names (not unnecessary PII values) alongside the Attempt audit record before a provider request.
6. Apply the exact provider-approved opt-out behavior once. The adapter must distinguish provider auto-appended suffix from suffix already included in the approved template; duplicate or missing suffix is a pre-send block.
7. The provider adapter may call a sending method only after all business, permission, recipient, template, line, plan and safety checks pass.
8. Treat provider acceptance/MessageId as accepted_by_provider, not delivered. Delivery is only assigned after a verified provider report or a trusted receipt contract.

For SMS.ir Verify, secondary API references describe numeric TemplateId plus named Parameters and a maximum 25-character parameter value. Because the official API documentation is inaccessible and this limit has not been confirmed for the user's account/current API version, make max length a provider-template schema value validated from the authoritative approved template contract rather than a universal CRM constant. Sources: https://github.com/marsxx2/sms-ir-api/blob/main/docs/smsir-full.md and https://github.com/goldis-platform/SmsProvidersSdk.

### 21.4 Message-class release boundaries

| Initial message class | Runtime treatment |
|---|---|
| Purchase/order confirmation | First pilot candidate only after SMS.ir confirms a specific approved template and eligible line/method |
| Appointment confirmation/reminder | Separate provider-approved template; verify appointment identity, time zone, reschedule/cancel state immediately before send |
| Maintenance/service reminder | Separate use-case approval and template; source due-date/product/service facts must be verified |
| Product/service availability notice | No send until the business confirms current availability and a channel-specific permission/expectation |
| Review/feedback request | Separate post-purchase policy and contact-frequency cap; not bundled into the first confirmation pilot |
| Promotional/cross-sell | Explicitly outside the first pilot; separate marketing permission and regulatory approval required |

Do not reuse a purchase-confirmation template for maintenance reminders merely because the same provider endpoint can technically deliver both. Provider acceptance of a technical endpoint does not prove authorization for the business purpose.

### 21.5 Information to obtain from the user — only when content design begins

No user input is required for the current technical acceptance tests. When the first-message/template design stage is reached, ask once for the minimum business-specific facts required to draft the initial set:

- Which first event should create the first customer-facing message (purchase completed, order confirmed, appointment booked, or another event)?
- What must the message communicate, and which factual values may be included (business name, product/service, order or appointment reference, dates, location, contact path)?
- What should the customer do next (no action, confirm, book, reply, call, visit, etc.)?
- Which language(s), tone and sender/business identity should be used?
- Which exact customer/business destination and contact route should the message point to, if any?
- What frequency/cooldown or quiet-hour policy is desired for that message class?

Do not ask for API keys or secrets in chat. Do not ask the user to supply a provider template ID until the template has been created/approved in the provider panel or SMS.ir confirms the applicable route. Keep drafts labeled as drafts until content, provider approval and release criteria are complete.

### 21.6 Current implementation status

This contract is documented as the next implementation unit only. It has not been added to the main parent workflow or Data Tables yet. That work should begin after the remaining two internal permission edge-case tests pass and the SMS.ir transport method/plan/line prerequisites are confirmed. The user explicitly asked to be prompted for message/content details when that stage is reached; do not request those details earlier.

Current n8n connector status during this pass: initial read-only call timed out; one retry after five seconds failed internally. No workflow, credential, execution, or table was modified in this pass. The next n8n actions remain: expired-contact permission test; duplicate-active-contact ambiguity test; exact synthetic cleanup; zero-row audit of all five operational tables.
## 22. SMS.ir SDK contract cross-check — template-bound sender identity (2026-11-08)

### 22.1 Vendor SDK request signatures

The SMS.ir-maintainer GitHub organization publishes an API client package described as the SMS.ir Panel V2 .NET SDK. Its README examples show:
- Verify: `VerifySendAsync(mobile, templateId, parameters)` — no lineNumber argument in the method signature or Verify request example.
- Bulk: `BulkSendAsync(lineNumber, messageText, mobiles, sendDateTime)` — lineNumber is explicitly supplied.
- Like-to-Like: `LikeToLikeSendAsync(lineNumber, messageTexts, mobiles, sendDateTime)` — lineNumber is explicitly supplied.
- The SDK exposes current credit, lines, individual message reports, live reports and archived reports.

Sources:
- SMS.ir-maintainer SDK README: https://github.com/IPeCompany/SmsPanelV2.DotNet
- SMS.ir-maintainer SDK implementation: https://github.com/IPeCompany/SmsPanelV2.DotNetFramework/blob/main/IPE.SmsIrClient/SmsIr.cs

### 22.2 Architecture implication

For Verify, the provider request itself does not appear to select the sender line. Therefore the template identity/approval configuration must resolve the actual sender/service route in the SMS.ir account. The successful Production `GET /v1/line` result proves one line is listed on the account but does not prove that a specific Verify template uses that line or that the line/template is approved for the target post-purchase message class.

For Bulk and Like-to-Like, the caller must select a line number. The previous Sandbox HTTP 101 errors cannot be generalized to the Production line, but Production line presence alone also cannot justify a send attempt. No live POST is warranted until method entitlement and business-purpose approval are known.

### 22.3 Add these exact provider questions to the release checklist

1. For a specific approved Verify Template_ID, which sender line and service classification are bound to that template in this Production account?
2. Can the same approved template be used for purchase confirmation and recurring/dated service reminders, or must each distinct business purpose have a separately approved template?
3. Does the current Production plan permit custom service templates for non-OTP transactional messages?
4. Is the required opt-out text appended by the provider to a Verify message on the template's service route, or must it be included in the approved template body?
5. For Bulk/LikeToLike, is the one line returned by Production `GET /v1/line` enabled for those methods, and is it an approved service line or only a promotional sender?

This narrows the first pilot implementation to a provider-approved Verify template only if SMS.ir explicitly confirms the intended use case and template-to-line binding. Do not add a lineNumber input to the Verify adapter because the vendor SDK request contract does not expose one.

## 23. Remaining contact-permission edge-case tests — exact fixture and acceptance criteria (2026-11-08)

The two outstanding internal tests are fully specified; they have not yet been executed because n8n MCP returned one timeout and one internal failure after the required five-second retry.

### 23.1 Expired but previously granted contact permission

Fixture: one synthetic due queue row; one enabled/verified matching synthetic Business Config row; one synthetic Contact Permissions row with matching Business_ID, Customer_ID and Channel, Consent_Status=granted, Opt_Out=false, Suppressed=false, Verified=true, Verification_Status=verified, Effective_At in the past, Checked_At current, and Valid_Until in the past. The source identity remains synthetic and unique.

Expected resolver output must be blocked because the validity window has expired (expected resolver reason: `current_contact_permission_expired_or_valid_until_missing`). Expected parent outcome: `blocked_current_contact_context_invalid`, `eligible_to_claim=false`; no claim token, no operational Attempt, no provider call, no Receipt, and Delivery_Status remains `not_sent`. Exact queue read-back must verify the block. Then use the pre-existing synthetic cleanup path and require zero leftovers.

### 23.2 Duplicate active contact-permission rows

Fixture: one synthetic due queue row; one matching synthetic Business Config row; two otherwise valid/active/verified Contact Permissions rows with the same Business_ID + Customer_ID + Channel, both granted and not opted out. Use the same synthetic Source_Record_ID on both duplicate rows so the existing exact cleanup predicate removes both, while the table's physical row IDs remain distinct.

Expected resolver result: ambiguous, because exactly one matching current contact-permission record is required. Expected parent outcome: `blocked_current_contact_context_invalid`, `eligible_to_claim=false`; no claim token, no Attempt, no Receipt, and `Delivery_Status=not_sent`. Verify exact queue read-back, then exact cleanup of both permission rows and all other fixtures.

### 23.3 Pass criteria for each test

- Parent is still inactive; execute its actual Schedule Trigger manually, as with executions 4669 and 4673.
- Exactly one due synthetic queue action is processed.
- Queue row is blocked with exact expected status and no active/retained claim token.
- Attempt table contains zero rows for the synthetic Action_Candidate_ID.
- Receipt table contains zero rows for the synthetic Business_ID/Action_Candidate_ID.
- No SMS HTTP POST or live send occurs.
- Existing exact cleanup workflow returns `verified_clean` with zero queue/contact/config/attempt leftovers.
- Independent read of all five operational tables confirms zero rows.

Do not rerun the already accepted positive no-send, future-only, due-worker matrix or explicit Opt_Out tests unless the implementation changes.
## 24. Remaining permission edge-case tests completed after n8n access recovery (2026-11-09)

### 24.1 Expired previously-granted permission — actual parent path

Before the test, the parent remained inactive (473 nodes) and all five operational tables were empty.

One synthetic due queue action, one verified synthetic Business Config row, and one matching contact-permission row were inserted. The contact row was otherwise valid and explicitly had Consent_Status=granted, Opt_Out=false, Suppressed=false, Verified=true, Verification_Status=verified, an Effective_At in the past and a current Checked_At; only Valid_Until was deliberately set in the past.

Parent execution **4676** completed through the actual Schedule Trigger path. The PII-isolated resolver returned match_count=1 and the exact error `current_contact_permission_expired_or_valid_until_missing`, with verified=false and validity_window_verified=false. The parent classifier set `target_action_status=blocked_current_contact_context_invalid` and `eligible_to_claim=false`; the exact queue read-back passed. No claim token, Attempt, Receipt, provider request or message send was created.

Cleanup execution **4678** used the existing cleanup branch temporarily retargeted to this exact synthetic fixture. All four delete nodes and all four read-back nodes succeeded; the verifier returned `verified_clean` with zero queue/contact/config/attempt leftovers. The temporary cleanup filters and verifier code were then restored to their original standard fixture IDs and read back as restored.

### 24.2 Duplicate active permission rows — actual parent path

One synthetic due queue action, one verified synthetic Business Config row, and **two** otherwise valid, active, verified, granted, non-opted-out Contact Permissions rows were inserted for the same Business_ID + Customer_ID + Channel. Both permission rows deliberately shared the same synthetic Source_Record_ID so the standard exact cleanup predicate could remove both; they remained distinct physical table rows.

Parent execution **4679** completed through the actual Schedule Trigger path. The PII-isolated Contact Permission Resolver found exactly two matches and returned the exact error `current_contact_permission_ambiguous`, match_count=2, verified=false. The parent classifier set `target_action_status=blocked_current_contact_context_invalid` and `eligible_to_claim=false`. Exact queue read-back showed the blocked status, an empty Dispatch_Claim_Token, and no Provider_Message_ID. Before cleanup, separate reads confirmed zero Attempt rows and zero Receipt rows for the fixture.

Cleanup execution **4681** used the standard, restored exact cleanup branch. Each delete and each read-back node succeeded; the cleanup verifier returned `verified_clean`, with queue_leftovers=0, contact_leftovers=0, config_leftovers=0, attempt_leftovers=0, errors=[]. Both duplicate contact rows were removed because they shared the exact synthetic source identity.

### 24.3 Final independent state audit

After both tests and cleanups, independent reads of all five operational tables returned zero rows:
- Phase4_Followup_Action_Queue: 0
- Phase4_Message_Attempts: 0
- Phase4_Delivery_Receipts: 0
- Phase4_Contact_Permissions: 0
- Phase4_Business_Config_Registry: 0

The exact standard cleanup filter values were read back and confirmed restored. The main parent remains inactive, has 473 nodes, and its current draft version is `36f3b964-282b-424f-a1e2-839831f43066`. No provider credentials, SMS HTTP POST, real message, real customer or production line were used during either test.

### 24.4 Internal permission test matrix status

The two remaining previously-open contact-permission edge cases are now **2/2 passed**: expired validity and duplicate/ambiguous active records. Combined with the earlier explicit Opt_Out negative path, this proves the main parent's current permission resolver fails closed for explicit opt-out, expired validity, and ambiguous duplicates. This does not prove legal/provider eligibility for SMS.ir or real delivery.

Current internal next steps should move away from further repetitive permission tests and toward the provider-approved message-template contract and the remaining release controls (template approval, service-line binding, plan/method eligibility, opt-out suffix behavior, delivery report semantics, pilot authorization). The user should only be asked for business-specific first-message content when that template-design stage is actually reached.
## 25. Message Template Registry and strict Resolver — implementation and acceptance (2026-11-09)

### 25.1 Registry created

Created an empty n8n Data Table in the Phase 4 personal project:
- Name: `Phase4_Message_Template_Registry`
- Table ID: `0zoXTkcnglyQoQNK`
- 30 columns cover: stable template key, Business_ID, message class, trigger event type, channel, locale, content mode/body, provider/environment/method, provider template ID/version, sender identity and line references, approval status/reference, parameter schema JSON, provider constraints JSON, opt-out policy, fallback policy, effective/expiry dates, enabled/provenance/verification/config version and update timestamp.
- The table was intentionally left empty after acceptance; no real message text, provider template ID, service route or customer-facing content was invented.

### 25.2 Private resolver workflow created

Created `Phase 4 — Message Template Resolver`:
- Workflow ID: `4l2JbTOmHPWlC0hV`
- URL: https://desktop-60tp8ff.tail10f800.ts.net/workflow/4l2JbTOmHPWlC0hV
- Three nodes: Execute Workflow Trigger (accept all input), Data Table read filtered by Business_ID with alwaysOutputData, and deterministic resolver Code node.
- Workflow remains inactive and has no HTTP/provider sender node.

Request requires exact values for Business_ID, Message_Class, Trigger_Event_Type, Channel, Locale, Provider_Name and Provider_Environment. The resolver requires exactly one exact match and rejects missing or ambiguous matches. A unique candidate must also pass enabled/verified/provenance/version/effective-window/provider-approval/approval-reference checks, valid parameter-schema JSON with an array of unique named parameters, provider-constraints JSON, content-mode/provider-method validation, sender identity/line binding rules, SMS opt-out policy reference and explicit `do_not_fallback` policy. For approved provider templates it requires Provider_Template_ID, Provider_Template_Version and Sender_Identity_Reference; Bulk/LikeToLike require an explicit Sender_Line_Reference. A rejected case returns `selected_template=null`, `real_send_performed=false` and `delivery_status=not_sent`.

### 25.3 Five-case resolver acceptance

Created and executed a manual-only synthetic harness:
- Workflow: `Phase 4 — Message Template Resolver Acceptance`
- ID: `GR6TR0BxiKxVJDL4`
- Execution: **4682**
- Outcome: harness verifier `template_resolver_acceptance.status=passed`, cases=5, errors=[].

Observed cases:
| Case | Expected and observed result |
|---|---|
| Unique approved template | `verified`, selected `TEMPLATE-VALID-001` |
| Pending/unapproved template | `blocked_template_not_eligible`, approval errors present |
| Two exact matching templates | `blocked_template_ambiguous`, match_count=2 |
| Expired template | `blocked_template_not_eligible`, expiry error present |
| No exact template | `blocked_template_not_found`, match_count=0 |

All five outputs retained `real_send_performed=false` and `delivery_status=not_sent`. No SMS API request or real customer data was used.

### 25.4 Synthetic fixture cleanup

Created `Phase 4 — Template Fixture Cleanup` (ID `osvoE13CNn6qraOW`), four nodes, manual-only and inactive. Its delete predicate is restricted to `Source_System=synthetic-test` AND `Source_Record_ID LIKE TEST-TEMPLATE-%`, followed by a matching read-back verifier.

Execution **4688** completed successfully: five synthetic template rows were deleted; the read-back and verifier returned `verified_clean`, leftovers=0, and `real_template_records_untouched=true`. An independent Data Table read confirmed `Phase4_Message_Template_Registry` contains zero rows.

### 25.5 Final workflow states and remaining integration step

- Parent `n8n crm phase 4` remains inactive, 473 nodes, version `36f3b964-282b-424f-a1e2-839831f43066`.
- Message Template Resolver remains inactive, 3 nodes.
- Acceptance harness remains inactive, 4 nodes.
- Template cleanup workflow remains inactive, 4 nodes.
- Registry is empty pending the real business message design and provider-approved template references.

The resolver is implemented and independently accepted; it has **not yet been connected to the main parent dispatch path**. The integration should be performed after the user supplies the initial message class/content/locale facts and SMS.ir confirms the actual approved template ID, provider environment, Verify-vs-other method, sender-route binding, and suffix/opt-out behavior. Do not activate or publish any workflow or create a real template row based on synthetic examples.

### 25.6 Updated work status

- Remaining contact-permission internal edge-case tests: 2/2 passed in section 24.
- New message-template resolver acceptance: 5/5 passed in execution 4682.
- New template fixture cleanup: 1/1 passed in execution 4688.
- Template registry independent post-cleanup count: 0.
- No live SMS, no provider POST, no workflow activation, and no production dispatch.