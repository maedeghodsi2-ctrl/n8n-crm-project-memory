# Phase 1 + Phase 4 Control-Plane API, Authorization and Acceptance Contract

**Date:** 2026-11-17  
**Status:** ENGINEERING CONTRACT DRAFT — NOT OWNER-APPROVED / NOT IMPLEMENTED  
**Scope:** Canonical Business Registry, channel-account administration, Phase 4 Business Config revisions, M005 retention controls, M006 polling and least-privilege authorization.  
**Purpose:** Turn the existing logical API and capability designs into one reviewable operation contract with explicit trust boundaries, atomicity, bounded outcomes and focused security tests. This document does not select physical PostgreSQL signatures, roles, credentials, schema objects or migration IDs.

## 1. Binding design rules

1. **A caller-supplied Business_ID is data, not proof of authority.** An administrative API may receive a Business_ID, but must independently authorize the authenticated principal for that business. Runtime tenant scope must be derived from the trusted verified channel/workflow binding, never from an LLM prompt, customer text or untrusted webhook body.
2. **One API call is one database transaction.** A multi-record state change either commits all required state, event, policy assignment and audit evidence or commits none. n8n must not attempt a transaction across multiple nodes.
3. **Actor identity is server-derived.** Database/session principal or an explicitly verified control-plane identity is authoritative. A free-form actor name, approver name, approval flag or evidence URL supplied by the caller is not an authorization credential. Approval/evidence references are required audit inputs where policy demands them, but cannot grant authority on their own.
4. **Idempotency is scoped and content-bound.** An exact retry returns the original committed result. Reuse of the same idempotency key with changed input returns a conflict/review outcome and never overwrites the first operation.
5. **Use exact function-signature permissions.** Revoke PUBLIC by default; grant only exact reviewed function signatures. No direct runtime or ordinary administrator table DML, no blanket future-function EXECUTE grant and no application role ownership/DDL.
6. **No database API performs network or model work.** No SQL function calls an LLM, Google Sheets, Qdrant, SMS.ir, Bale or another HTTP provider. External I/O is a separate adapter step after a durable, authorized database result.
7. **Configuration is not authorization.** Business Config JSON, data-source aliases, Enabled_Domains, response style, business policies and deployment metadata cannot grant source access, credentials, external-AI access, consent, provider entitlement, template eligibility or send permission.
8. **The three lifecycles stay independent:** Business lifecycle, Config revision lifecycle and dedicated-workflow deployment lifecycle. A transition in one does not silently mutate another.
9. **Customer permission stays independent.** Business suspension, reactivation, configuration revision or workflow deployment must not create, remove or override a contact's SMS choice. The inbound commands remain «شروع» (join) and «توقف» (stop).
10. **No hidden defaults.** Unknown actor, scope, lifecycle, policy, hold, timestamp basis, permission or provider outcome fails closed. No invented retention duration, default timezone, currency, role or migration sequence.

## 2. Authentication and context contract

| Context element | Trusted source | Prohibited substitute |
|---|---|---|
| Administrative actor | Authenticated DB/session principal or verified control-plane identity mapping | actor/username string in JSON, caller-selected role, LLM output |
| Business scope for admin operation | Explicit Business_ID plus a server-side authorization check for that actor | Business_ID alone, an evidence link, a Sheet row |
| Business scope for normal runtime | Verified channel-account binding and dedicated workflow's protected business binding | webhook body, customer message, model-selected tenant |
| Channel account identity | Provider/account verification evidence plus controlled secret binding | Provider token or account name from an LLM/caller |
| Approval | Authenticated approver principal plus required approval/evidence record | Boolean approved=true or a supplied approver name |
| Retention class | Fixed per-table/per-operation allowlist in the database contract | Caller-selected table name or arbitrary class string |
| Poll lease owner | Authenticated worker identity bound to the exact lease generation | caller-provided worker ID without ownership check |
| Config current revision | Control-plane current pointer under transaction/CAS | latest Sheet row, timestamp sort, lexicographic version comparison |

A separate business-specific workflow remains the processing target for each Business_ID. The central registry is the identity/lifecycle authority; it is not permission to collapse the design into one shared multi-tenant processing workflow.

## 3. Logical API catalogue

Names below are **operation labels only**. They are not final SQL function names or signatures. Every proposed API needs a dedicated request/result schema, exact function signature, caller capability and migration/rollback coverage before implementation.

### 3.1 Business Registry

| Operation | Capability | Minimum inputs | Mandatory server checks | Atomic result / forbidden side effect |
|---|---|---|---|---|
| Register business / first-business bootstrap | Trusted onboarding administrator | Approved create/import mode, idempotency key, required approval/evidence references and initial Business_ID only where the approved import policy permits it | Authenticated issuer; allowed ID format/import; uniqueness; canonical registry; required active platform governance policy; full initial per-Business retention-policy set and class allowlist | One transaction creates the canonical Business row, initial policy assignments, platform governance audit and initial lifecycle event under its own active Business policy. If any prerequisite is missing, roll back all. Never accept LLM/customer/runtime registration. |
| Read business control status | Narrow admin/audit reader; optional bounded internal reader only if needed | Business_ID from authorized control-plane context | Existence, actor scope and field-level projection | Return minimum lifecycle and operational-gate fields only; no profile payload, credentials, source locators or full config history. |
| Transition business lifecycle | Separate lifecycle request/approval capability | Business_ID, expected lifecycle version, requested transition, reason, idempotency key and required approval/evidence reference | Authenticated requester/approver; approved state graph; current-state compare-and-swap; legal transition; applicable retention policy; unresolved-work constraints; lock order compatible with channel/poll/processing APIs | Current state + append-only lifecycle event + related account gates commit together. Stale version returns conflict. No direct status update, cascade deletion, consent update or config revision mutation. |

**Bootstrap sequencing rule:** before M005 exists, a Business Registry row imported for migration/preflight is non-operational. Do not expose a lifecycle transition or accept governed Business content without its approved M005 policy. The first operational onboarding after M005 must atomically create the Business row, initial Business policy set, platform governance audit and initial Business lifecycle event. There is no global retention fallback.

### 3.2 Channel-account administration

| Operation | Capability | Minimum inputs | Mandatory server checks | Result / forbidden side effect |
|---|---|---|---|---|
| Provision account | Channel-account administrator | Business_ID, channel/account identity evidence, controlled secret-reference binding, idempotency key | Business exists and is eligible; actor scope; verified provider/account evidence; uniqueness; no raw token in ordinary tables/logs | Account binding only. Provisioning does not make it verified or enabled. |
| Verify account | Separate verifier or approved channel administrator | Exact account reference, verification evidence, idempotency key | Business and account match; evidence is current and tied to exact provider account | Audited verification transition; no automatic enable. |
| Enable account | Explicit channel-enable authority | Exact Business_ID/account, readiness evidence, idempotency key | Business is ACTIVE; account is verified; credential binding is valid; required retention policies and feature/provider/template gates are active; no suspension/hold; explicit operator authorization | Enable only this account. Business reactivation never bulk-enables accounts. |
| Disable/retire account | Channel-account administrator or lifecycle transaction | Exact account, reason, idempotency key | Correct account scope; lifecycle/retirement rules; preserve provider outcome/receipt reconciliation | Disable/retire without resetting cursors, deleting history or changing customer consent. |

A Business-wide graceful suspension must disable all currently enabled channel accounts in the same transaction as its Business lifecycle update and lifecycle event. It must follow one global, documented lock order compatible with M006 account → poll cursor → M003 processing cursor. The exact registry/account lock sequence must be settled before SQL to avoid a new deadlock path.

Disabling an account blocks new admission/claims; it does not recall a network request already authorized or accepted by a provider. A pre-claimed outbound attempt may still settle. Keep ambiguous attempts as unknown; never report them cancelled or automatically resend them.

### 3.3 Business Config revision lifecycle

| Operation | Capability | Minimum inputs | Mandatory server checks | Result / forbidden side effect |
|---|---|---|---|---|
| Create draft revision | Config editor | Business_ID from trusted admin context, expected current Revision_ID, complete proposed snapshot, idempotency key | Editor authority; exact Business scope; expected-current CAS; JSON schema/version checks; field ownership/provenance; active M005 snapshot + audit policy | Append a new immutable DRAFT candidate. Cannot change current pointer or self-approve. |
| Validate revision | Config validator | Exact Revision_ID and schema versions | Deterministic field and nested-JSON validation; required source evidence; timezone/currency completeness where relevant; policy boundary checks | Validation evidence/result only. Does not approve, activate or grant permissions. |
| Approve revision | Separate Config approver | Exact Revision_ID, reason and approval/evidence reference | Approver authority; separation-of-duties check; unchanged snapshot hash; Business eligibility; M005 audit policy | Append approval event; no content mutation. |
| Activate revision | Config activator, separate from editor by default | Exact approved Revision_ID, expected current pointer, effective/expiry instants and idempotency key | Approved/validated state; schema compatibility; CAS; valid time interval; required business policy classes; lifecycle/deployment prerequisites | Atomically switch one current pointer and append lifecycle/audit evidence. The old revision remains immutable and becomes non-current only within this commit. |
| Roll back to prior settings | Config approver/activator | Intact prior snapshot reference, expected current pointer, reason and approval | Prior snapshot not redacted/held; current pointer CAS; current policy active | Create a new revision based on the intact prior snapshot. Never rewrite history or make an old revision current by editing it. |
| Read current Config projection | Narrow runtime reader | Business scope derived from trusted workflow/account binding | Business active/eligible; pointer resolves to one approved, effective, unexpired revision; fixed projection allowlist | Return only required business settings. No draft, history, secrets, arbitrary resource selectors or permission fields. |
| Read Config audit/history | Restricted audit reader | Exact Business_ID and bounded revision/event filter | Reader purpose/scope; payload minimization; hold/retention status | Return bounded metadata/evidence projection; full snapshots remain excluded by default. |

The revision state vocabulary (DRAFT/VALIDATED/APPROVED/ACTIVE/SUPERSEDED/REJECTED/CANCELLED) remains a candidate, not an approved enum. Effective_At and Expires_At are evaluated as UTC instants independently from revision status. Current Sheet rows are projections/staging only; they are not an atomic CAS authority. A Sheet projection failure is reconciled from the committed control-plane pointer and must not overwrite it.

### 3.4 M005 retention operations

| Operation | Capability | Mandatory boundary |
|---|---|---|
| Bootstrap Platform retention policy | Platform retention administrator through owner-approved M005 bootstrap | Explicit policy values and approval evidence; separate Platform namespace; no fake Business_ID |
| Create/approve new Business policy version | Restricted Business retention-policy administrator | Exact Business_ID + fixed record_class; immutable policy version; positive owner-approved duration, clock start, disposition and hold semantics |
| Resolve policy for a governed write | Fixed database resolver used by the owning insert API | Fixed table-to-class allowlist; exact Business_ID + record_class + approved active policy; full composite FK; no caller-selected table or class |
| Claim/execute Business purge | Dedicated Business retention executor | Exact Business scope + policy version; expiry; hold check; current-pointer/in-flight-reference exclusions; bounded batch and idempotent audit |
| Administer Platform governance retention | Separate Platform retention administrator/executor | Platform class only; separate Platform policy and resolver; no tenant content fallback or cross-purge |
| Read retention audit | Restricted audit reader | Bounded projection; no policy mutation or purge authority |

Business policy rows must be keyed and assigned by the full tuple (policy_id, Business_ID, record_class); a simple policy UUID FK is insufficient. Platform governance uses its own policy namespace and composite assignment. A missing, inactive, expired, unapproved or wrong-scope policy fails closed. Unknown legal-hold state is treated as held. Purge must never remove a current Config snapshot, unresolved activation/rollback reference or content with active/unknown hold. A redacted snapshot is not a rollback source.

M005 record-class names must use the canonical catalog. In particular, the sole candidate key for sanitized poll failures is **provider_poll_failure_detail**; do not create a second **provider_poll_failure** key. Platform **retention_governance_audit** is Platform-scoped, not a tenant class.

### 3.5 M006 provider poll operations

The M006 Bale design remains provisional. Its current logical API proposal is:

| Operation | Provisional capability assignment in existing design | Required contract |
|---|---|---|
| Claim poll lease | Poll runtime (currently listed as crm_runtime; owner may choose a narrower poller principal) | Exact verified + enabled account; singleton lease; increment generation; return local safe-ack and next offset; if already leased return poller_busy. |
| Heartbeat poll lease | Poll runtime | Exact owner + generation + unexpired lease; refuse extension after account disablement. |
| Advance safe-ack | Poll runtime | Exact owner + generation; every numeric Update ID in the proposed contiguous prefix has a durable M003 journal row or the exact immutable conflict evidence required by the contract; do not wait for CRM business processing to become terminal; refuse advance after account disablement. |
| Record poll failure | Poll runtime | Sanitized, allowlisted metadata only; exact lease generation and request offset = safe_ack + 1; same replay key increments occurrence telemetry; new failure moves account to review_hold, invalidates lease and never advances safe-ack. A diagnostic for a request already issued under a valid lease may need to be recorded after suspension; preserve this narrowly scoped exception without permitting another poll or acknowledgement. |
| Resolve poll failure | Provider-ingress operator (current M006 draft lists crm_migrator; do not grant automatically without owner review) | Resolve one exact failure with retry_same_offset only; authenticated actor/reason/evidence; no active lease; retain safe-ack unchanged; clear hold only when all failures for that offset are resolved. |
| Release poll lease | Poll runtime | Exact owner + generation; allowed after account disablement because release makes no provider request and advances no cursor. |
| Resolve a numeric ingress gap | Coordinated provider-ingress operator | One transaction locks account → M006 poll cursor → M003 processing cursor; verifies both cursors, leases/batches and durable journal range; updates both cursor domains and both audit ledgers atomically. Never grant M003-only gap advancement as a bypass. |
| Resolve non-gap poll review event | Provider-ingress operator | Narrow wrapper for explicitly approved ignore_review_event / accept_original_conflict actions; not a numeric gap or offset-skip API. |

M006 safe-ack and M003 processing cursor remain different watermarks. A durable journal/conflict record can be safe to acknowledge while downstream CRM dispatch is still pending. The safe-ack represents local safe-to-confirm on the next provider request, not proof that Bale has already received that confirmation. A lease already used for an in-flight HTTP request cannot recall that request; after suspension the poller must stop, must not write a new M003 Update or advance safe-ack, and may only record a permitted sanitized failure and release/expire the exact lease.

The unmanifested file **database/migrations/005_phase1_provider_update_poll_state.sql** remains a legacy artifact, not part of the approved migration chain. Its read function derives offset from the M003 processing cursor and blocks on pending CRM work. Do not execute, manifest, rename to M006 or transplant it. Preserve it unchanged pending owner disposition; re-author any needed read operation against M006 safe-ack.

## 4. Capability and grant separation

Capability labels below are logical boundaries, not approved PostgreSQL role names.

| Existing or proposed principal/capability | Allowed scope | Must not receive by default |
|---|---|---|
| crm_owner (existing NOLOGIN object owner) | Own schemas/objects under migration execution | Workflow LOGIN, customer processing, provider calls or daily admin activity |
| crm_migrator (existing controlled deploy/operator principal) | Existing deployment path and the exact existing M003/M004 operator functions | General Business lifecycle, Config editing/approval, channel enablement, M005 purge or Platform retention admin |
| crm_runtime (existing workflow principal) | Exact M002 runtime functions, seven M003 provider-journal runtime functions and bounded M004 inbound-review listing | Direct table DML/DDL; registration/lifecycle/config writes; identity operator; retention administration/purge; poll failure resolution or numeric gap disposition |
| Business onboarding | Controlled Business registration/bootstrap | Config approval, channel enablement, purge |
| Business lifecycle requester / approver | Request and approve only the approved Business transitions; split request/approval by default | Config revision content edit, consent, provider credentials, purge |
| Channel-account provisioner / verifier / enabler | Exact account lifecycle APIs | Business_ID issuance, Config activation, consent, arbitrary secret read |
| Config editor | Create/validate draft; bounded draft read | Approve/activate, edit active history, direct ledger writes |
| Config approver / activator | Approve/activate approved immutable revisions | Mutate draft snapshot, issue Business_ID, source-resource grant |
| Runtime Config reader | Exact current-config projection for one trusted Business context | Draft/history/snapshot access, secrets, direct table SELECT |
| Business retention executor | Bounded purge/redaction under an already approved policy | Policy creation/approval, Business lifecycle/config/account writes |
| Platform retention administrator | Platform policy/bootstrap/governance audit | Business content policy fallback or tenant content purge |
| Poll runtime | M006 lease/journal/safe-ack runtime functions only | Poll-failure adjudication, gap skip, Business/Config administration |
| Provider-ingress operator | Exact M006 failure/review/gap disposition operations | Schema DDL, general Business administration, Config approval, customer-state editing |
| Audit reader | Minimum approved audit projection | Any mutation, content purge or secret access |

The M006 design currently proposes crm_runtime for poll execution and crm_migrator for selected poll-operator actions. That is an existing draft assignment, not an approved grant. Before M006 DDL, owner review must decide whether a dedicated poll runtime and provider-ingress operator identity are required. Regardless of that decision, no M006 function may receive a broad or implicit grant.

The capability matrix and this API contract must be reviewed together. Never infer that a currently existing principal should receive a new function simply because it already has EXECUTE on a neighboring function group.

## 5. Bounded result and error behavior

Every API must define stable, non-sensitive result codes. Candidate categories include:

- success: created, updated, approved, activated, disabled, released;
- safe replay: duplicate_noop with the original operation identifier/result;
- stale/concurrency: version_conflict, stale_lease, poller_busy;
- policy/lifecycle gate: blocked, policy_missing, policy_inactive, invalid_transition, hold_active, business_ineligible;
- trust/scope: unauthorized, not_found_or_out_of_scope, account_not_verified, wrong_business_or_class;
- review: review_required, review_hold, unresolved_reference.

Do not return secrets, raw provider errors, raw inbound payloads or unrestricted row contents. Distinguish a known rejection from an uncertain external outcome. Never convert an uncertain send/poll result to cancelled or safe-to-retry by assumption.

## 6. Focused authorization and API acceptance cases

The identifiers below are **local proposed case labels for this contract only**. They are not additions to or replacements for the frozen Phase 1/Phase 4 acceptance register. Run them only after owner approval and in a disposable PostgreSQL target.

| Case | Scenario | Required pass condition |
|---|---|---|
| API-01 | Runtime/LLM/customer attempts Business registration or lifecycle transition | Denied; no row/event/policy changes |
| API-02 | Runtime body supplies another Business_ID | Resolver ignores it; trusted account/workflow binding controls scope; no cross-business read/write |
| API-03 | First Business bootstrap with missing platform or Business policy | Entire transaction rolls back; no partially operational Business or lifecycle event |
| API-04 | Exact retry and changed-payload reuse of registration/lifecycle idempotency key | Exact retry returns original result; changed payload returns conflict/review and creates no second event |
| API-05 | Two lifecycle transitions use the same expected lifecycle version | One wins; the other returns stale conflict; one current state and one corresponding event |
| API-06 | Graceful suspension races with new inbound/provider/batch/outbound/poll claims | New admissions/claims are fenced according to the approved drain contract; pre-claimed work is not falsely marked cancelled |
| API-07 | Business reactivation after suspension | Business may become eligible, but every channel account remains disabled until separately verified and explicitly enabled |
| API-08 | Business suspension/reactivation or Config change while a contact has opted out | Contact «توقف» remains effective; no consent or invitation state is modified |
| API-09 | Channel-account enable with unverified account, inactive Business or missing feature/policy gate | Enable is rejected; enabled remains false |
| API-10 | Config editor attempts approve/activate; approver attempts snapshot mutation; stale current pointer activation | Each unauthorized action is denied; stale CAS loses; immutable snapshot/hash remains unchanged |
| API-11 | Runtime Config reader requests draft, history, secrets or another Business | Only the approved current projection for the trusted Business is returned; all other reads denied |
| API-12 | Assign Business A policy to Business B row or correct Business with wrong record_class | Composite FK/resolver rejects the assignment |
| API-13 | Business content references Platform policy or Platform audit references Business policy | Both rejected; no fallback, fake Business_ID or cross-scope resolution |
| API-14 | Missing/inactive policy, unknown legal hold, current Config pointer or unresolved activation/rollback during purge | Purge fails closed and writes no content redaction |
| API-15 | M006 safe-ack prefix is durable in M003 journal while CRM dispatch remains pending | Safe-ack may advance only through contiguous durable evidence; it does not wait for M003 terminal processing |
| API-16 | Account becomes disabled after poll lease claim | Heartbeat and safe-ack fail; exact lease release still works; no next poll starts |
| API-17 | Poll request already in flight returns malformed page after suspension | Only sanitized exact-generation failure handling is permitted; safe-ack unchanged; no second request |
| API-18 | M003/M006 numeric gap resolution | One coordinated transaction changes both cursors and audit rows, or neither; M003-only bypass is denied |
| API-19 | Runtime/migrator attempts direct table DML or unapproved function EXECUTE | Denied on all protected tables/helpers; grants enumerate exact signatures; no PUBLIC or blanket future-function access |
| API-20 | Unmanifested legacy poll-state SQL enters runner/CI or is treated as M005 | Manifest/preflight rejects it; approved M005 remains retention-only and M006 remains independent safe-ack |
| API-21 | Rollback with durable Business, Config, policy or audit references | Rollback refuses destructive drop and reports exact dependency; no CASCADE deletion |

In addition to the focused cases above, use two-session tests for lifecycle CAS, first-business bootstrap idempotency, suspension versus poll lease claim, config activation CAS, and M003/M006 coordinated gap resolution. Do not rerun already-passed M002/M003/M004 fixtures unless a specific dependency change invalidates them.

## 7. Implementation order and release gates

1. **Owner authority gate:** approve Business_ID issuer/import rules, lifecycle graph/approvers, graceful vs hard suspension, channel-account authorities, Config editor/approver separation, store/current-pointer model, exact retained fields and Platform/Business policy ownership.
2. **Privilege gate:** settle authenticated actor mapping, capability-to-principal mapping, M006 poll runtime/operator split, exact API signatures and exact grants. Keep crm_owner NOLOGIN and preserve the current M001–M004 contract.
3. **Migration identity gate:** owner resolves the unmanifested migration-005 file, approves the new additive Business Registry migration ID and freezes the explicit apply/rollback/checksum/CI sequence. Never auto-discover it.
4. **Business Registry gate:** run a preflight against an approved disposable PostgreSQL target; validate all three tenant roots (channel_accounts, customer_state, identity_operations), exact identity composite scope, duplicate/orphan handling and rollback refusal. Additive only; M001–M004 stay frozen.
5. **M005 gate:** approve every canonical Business and Platform record class, duration, clock start, expiry action, metadata retention, legal hold, bootstrap values and composite assignments. Then validate Business/Platform isolation, first-business atomic bootstrap and purge denial paths.
6. **Config API gate:** only after store/current-pointer, versioning, nested JSON schemas, approver authority and M005 snapshot/audit policies are approved. Sheet is a projection/staging surface, not a multi-write transaction.
7. **M006 gate:** only after M005 policy keys are active and poll bootstrap/cutover baseline, M003/M006 cursor coordination, lossless Update ID parsing, lease fencing, failure diagnostics and provider mode are approved and tested.
8. **Dedicated workflow release gate:** materialize one business-specific workflow bundle from the approved revision only after Business, account, source, retention, Config and deployment gates pass. Keep all external sending/inbound registration inactive until its separate provider release authorization is satisfied.

## 8. Owner decisions still open

- Trusted Business_ID issuer, import authority, allowed ID format and first-business evidence.
- Exact Business lifecycle states, transition graph, request/approval authorities, termination semantics and suspension mode.
- Global lock order for Business registry, channel accounts, M006 poll cursor and M003 processing cursor.
- Channel account provision/verification/enable authority and required readiness evidence.
- Config canonical store, revision states, schema versions, expected-current pointer, time validity and approval separation.
- Business vs Platform retention class allowlists, positive durations, clock starts, expiry actions, holds, retained metadata and bootstrap approval.
- Physical principal/role names, actor mapping, credentials, memberships, M006 poll runtime and provider-ingress operator split.
- Disposition of the unmanifested migration-005 SQL and the approved additive Business Registry migration identifier.
- M006 stream baseline/cutover source and provider polling permission.

## 9. Source contracts and evidence boundary

This contract reconciles, but does not supersede:

- PHASE1_BUSINESS_REGISTRY_AND_PHASE4_CONFIG_LEAST_PRIVILEGE_CAPABILITY_MATRIX_DRAFT_2026-11-17.md
- PHASE4_CANONICAL_BUSINESS_REGISTRY_API_AND_MIGRATION_PREFLIGHT_DRAFT_2026-11-17.md
- PHASE4_BUSINESS_CONFIG_REVISION_LIFECYCLE_AND_HISTORY_DRAFT_2026-11-17.md
- PHASE4_BUSINESS_CONFIG_HISTORY_M005_RETENTION_AND_ROLE_ALIGNMENT_DRAFT_2026-11-17.md
- PHASE1_M005_CANONICAL_RETENTION_RECORD_CLASS_CATALOG_DRAFT_2026-11-17.md
- PHASE1_M005_RETENTION_POLICY_ASSIGNMENT_COMPOSITE_FK_AND_TENANT_ISOLATION_DRAFT_2026-11-17.md
- PHASE1_BALE_POLL_ACK_CURSOR_006_DESIGN_2026-11-10.md
- PHASE1_BUSINESS_LIFECYCLE_OPERATIONAL_ENFORCEMENT_AND_DRAIN_CONTRACT_DRAFT_2026-11-17.md
- PHASE1_ADDITIVE_BUSINESS_REGISTRY_MIGRATION_RELEASE_ENGINEERING_CHECKLIST_DRAFT_2026-11-17.md
- database/functions/002_phase1_atomic_runtime_api_contract.md
- database/functions/003_provider_update_ordering_api_contract.md
- database/functions/004_identity_lifecycle_api_contract.md

**Evidence boundary:** Static repository contract reconciliation only. No live PostgreSQL query, SQL authoring/execution, schema or role/grant change, migration-manifest edit, Sheet or Crosswalk mutation, n8n workflow/credential change, customer-data access, Qdrant write, SMS.ir/Bale/provider request, Docker change or runtime operation occurred. No new acceptance test was executed. All candidate API names, physical role assignments, lifecycle values and test cases remain draft-only until owner approval.


## 10. Interaction model clarification — questionnaire-only business respondent

The business owner/respondent is not an API principal, platform user or approver. The adopted initial model is questionnaire-only: no external business-owner login, panel, API, Google Sheets access, PostgreSQL access, n8n access, credential access or role is provisioned. The platform operator sends a versioned question list, receives answers and converts them into a proposed business-specific configuration within the fixed platform framework.

All API operations in this contract are internal control-plane/adapter operations. No respondent can call registration, lifecycle, channel, Config, retention, polling or deployment APIs. A respondent confirmation only verifies business facts/preferences; it is not approval of privileges, source permissions, consent exceptions, retention controls, provider eligibility or production release.

Reclassify references to "owner decisions" for onboarding as:
- business facts/preferences → collect through the questionnaire and map to bounded Config fields;
- operator setup → perform internally after actual source/provider verification;
- platform security/governance → decide internally under fixed policies;
- implementation architecture → platform-owner/engineering decision.

See `PHASE1_PHASE4_BUSINESS_INTAKE_QUESTIONNAIRE_AND_INTERNAL_DECISION_GOVERNANCE_FRAMEWORK_DRAFT_2026-11-17.md`. This clarification supersedes any implication that a business owner needs direct access or must approve technical APIs. Platform governance and implementation decisions remain internal and are not inferred from respondent answers.


## 11. Intake-to-Sheets mapping reference

The v1 question bank is mapped to the verified existing `Pilot_Business_Config` 20-field inventory in `PHASE1_PHASE4_QUESTIONNAIRE_TO_BUSINESS_SHEETS_FIELD_MAPPING_MATRIX_DRAFT_2026-11-17.md`. The mapping intentionally leaves unsupported or ambiguous inputs in the internal Intake Decision Packet until an approved schema exists. Business_Profile remains semantic-only until the exact 29 current headers are selected and read during operator setup. This avoids guessed field names and prevents channel/source requests from becoming permissions.


## 12. Bounded respondent inputs

Business respondent input must follow BUSINESS_INTAKE_QUESTIONNAIRE_FA_V2_BOUNDED_2026-11-17.md and PHASE1_PHASE4_BOUNDED_BUSINESS_INTAKE_SCHEMA_AND_VALIDATION_RULES_DRAFT_2026-11-17.md: fixed option catalogues, bounded multi-selects, structured repeat groups, character limits, numeric bounds and time steps. Free text outside an explicitly defined review note is rejected. "Other" creates an internal review item and cannot mutate an allowlist, schema or permission. Platform contact-time/frequency/safety limits remain non-overridable and may be stricter than the respondent's preference.
